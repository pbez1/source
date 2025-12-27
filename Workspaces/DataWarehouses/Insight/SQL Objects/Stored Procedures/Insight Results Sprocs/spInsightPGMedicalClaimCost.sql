USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spInsightPGMedicalClaimCost]    Script Date: 12/29/2017 3:17:11 PM ******/
DROP PROCEDURE IF EXISTS [dbo].[spInsightPGMedicalClaimCost]
GO

/****** Object:  StoredProcedure [dbo].[spInsightPGMedicalClaimCost]    Script Date: 12/29/2017 3:17:11 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date:  2017-03-09
Description:  Returns Member allowed, paid amounts, billed and Completed versions of each for medical claims for loading into Insight
Insight Process Group:  Medical Claim Costs
Insight Names, Instances:
	Medical Billed Amount - COB Claims Excluded							
		by Member
	Medical Allowed Amount - COB Claims Excluded							
		by Member
	Medical Paid Amount - COB Claims Excluded							
		by Member
	Medical Completed Billed Amount - COB Claims Excluded							
		by Member
	Medical Completed Allowed Amount - COB Claims Excluded							
		by Member
	Medical Completed Paid Amount - COB Claims Excluded							
		by Member

	Medical Billed Amount - COB Claims Included	(Medicaid Only)						
		by Member
	Medical Allowed Amount - COB Claims Included (Medicaid Only)							
		by Member
	Medical Paid Amount - COB Claims Included (Medicaid Only)							
		by Member
	Medical Completed Billed Amount - COB Claims Included (Medicaid Only)							
		by Member
	Medical Completed Allowed Amount - COB Claims Included (Medicaid Only)							
		by Member
	Medical Completed Paid Amount - COB Claims Included (Medicaid Only)						
		by Member

Change Log:
Date		User			Description of Change
2017-03-09	Jeff Stevens	Created sproc
2017-03-15	Jeff Stevens	Added paid thru param, and queries for termed members with $ amounts
2017-03-16	James Hanson	Removed NETWORK_ID and PROV_ADDRESS_ID - these fields are not being used at this time. We likely will 
							add these in in 2018 or beyond but the way we have to identify them in here may be different.
2017-03-17	James Hanson	Added Period Qualifer Date. Set as @pdEndDate.
2017-03-24	Jeff Stevens	Added completed paid insight
2017-03-28	Jeff Stevens	Added exclusion for denied claims, switched from BUS_LINE to BUS_SEG_1 for LOB
2017-03-29	Jeff Stevens	Added amount billed, completed billed, and completed allowed insights
2017-04-03	Jeff Stevens	Added status 81 and 89, switched to using ADJ dollar amounts
2017-04-04	James Hanson	Adding exlcusion for Dummy Groups Members for "Claims Sendbacks"
2017-04-04	James Hanson	Changed sproc name since we have added Billed and Completed factors, made more generic
2017-04-19	James Hanson	Splitting existing Insights into two versions - COB Claims Included and COB Claims Excluded
							COB Included only applies to Medicaid LOB
							Completed versions will also be split
2017-05-08	James Hanson	Added exclusion for members of another sendback group: ,'GS999999'	--Send Back Group
2017-05-15	James Hanson	All numerical results need to be converted to a decimal(18,4) to prevent truncation and force rounding
							Making the necessary changes
2017-06-07	James Hanson	During QA Patrick found that we were not including denied adjustments. This is an issue in how we are excluding
							denied claim lines. We need to include all adjustments even if denied (except Rx - on Rx we don't consider any lines denied)
2017-06-30	James Hanson	Added isnull(field,'') statements to denied claims logic
2017-07-11	James Hanson	Changed logic to include termed members with amounts < 0 as well (instead of just > 0)
2017-07-25	James Hanson	Added exclusion for GRP_ID G0035890. This is the-PacificSource Contraceptive Benefit group which is not a real group and shoudl be excluded from results.
2017-07-28	James Hanson	Adding PROD_DIM and CLASS_PLAN_DIM values (null so ETL will look them up)
2017-12-29	James Hanson	Updating code to not load records with a 0 result
2019-02-13	James Hanson	Added logic to exclude certain measures for being ran for certain ranges (periods)
***********************************************************************************************************************************/

--Test Script
--exec spInsightPGMedicalClaimCost '1/1/2018','12/31/2018','12/31/2018','12 Months'

CREATE PROCEDURE [dbo].[spInsightPGMedicalClaimCost]
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @incBeginDate datetime = '01/01/2016'
	--	,@incEndDate datetime = '03/31/2016'
	--	,@pdEndDate datetime = '03/31/2016'
	--	,@periodCode varchar(25) = 'Quarter'


	/***********************************************************
	Temp tables
	***********************************************************/

	--if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#activememMedicaid') is not null drop table #activememMedicaid
	if object_id('tempdb..#claims')    is not null drop table #claims
	if object_id('tempdb..#cf')        is not null drop table #cf

	--create table #activemem
	--	(MEM_KEY int primary key)

	--create table #activememMedicaid
	--	(MEM_KEY int primary key)

	create table #claims
		(MEM_KEY int
		,BUS_SEG_1 varchar(255)
		,SERV_YEAR_MONTH int
		,ADJ_CLAIM_CHRGD_AMT money
		,ADJ_CLAIM_ALWD_AMT money
		,ADJ_CLAIM_PD_AMT money
		,ADJ_COB_AMT money
		,COB_IND bit)
	
	create table #cf
		(LOB varchar(50)
		,SERVICE_YRMO int
		,ACTUAL_AMT money
		,ESTIMATED_AMT money
		,COMP_FACT float)

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	
	-- Members with medical coverage in date range
	--insert into #activemem
	--	(MEM_KEY)
	--exec HPXR.dbo.spInsightGetActiveMembers
	--	@incBeginDate,
	--	@incEndDate,
	--	'M'	-- Medical Only

	--Active Medicaid Members
	--insert into #activememMedicaid
	--select am.MEM_KEY
	--from #activemem am
	--	join MEMBER_DIM mem
	--		on am.MEM_KEY = mem.MEM_KEY
	--where
	--	mem.GRP_ID like 'NK%'	--Medicaid Groups

	-- Medical claim billed, allowed, and paid amount totals by member by month
	insert into #claims
		(MEM_KEY
		,BUS_SEG_1
		,SERV_YEAR_MONTH
		,ADJ_CLAIM_CHRGD_AMT
		,ADJ_CLAIM_ALWD_AMT
		,ADJ_CLAIM_PD_AMT
		,ADJ_COB_AMT
		,COB_IND)
	select cf.MEM_KEY
		,bsd.BUS_SEG_1
		,dt.YEAR_MONTH
		,sum(cf.ADJ_CLAIM_CHRGD_AMT)
		,sum(cf.ADJ_CLAIM_ALWD_AMT)
		,sum(cf.ADJ_CLAIM_PD_AMT)
		,sum(cf.ADJ_COB_AMT)
		,case
			when rtrim(isnull(cd.COB_TYPE_CD,'')) = ''
				then 0
			else 1
		end as COB_IND

	from HPXR.dbo.CLAIM_FACT cf
		inner join HPXR.dbo.CLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
		inner join HPXR.dbo.CLAIM_IND_DIM cid
			on cf.CLAIM_IND_KEY = cid.CLAIM_IND_KEY
		inner join HPXR.dbo.PRODUCT_DIM pd
			on cf.PROD_KEY = pd.PROD_KEY
		inner join HPXR.dbo.BUS_SEG_DIM bsd
			on cf.BUS_SEG_KEY = bsd.BUS_SEG_KEY
		inner join HPXR.dbo.DATE_DIM dt
			on cf.SERV_FROM_DT_KEY = dt.DT_KEY
		inner join HPXR.dbo.DATE_DIM pdt
			on cf.PD_DT_KEY = pdt.DT_KEY
		join HPXR.dbo.GROUP_SUBGRP_DIM g
			on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where dt.DATE_VALUE between @incBeginDate and @incEndDate
		and pdt.DATE_VALUE <= @pdEndDate
		and pd.PROD_CAT_CD = 'M'						-- Medical Only
		and cd.STS_CD in ('02','81','89','91')		-- Processed and adjusted claims
		and --return any non denied claim lines (based on allowed <> 0 or paid <> 0) and any claim associated with other claims
			(
				cid.CLAIM_LINE_DENY_IND = 'N'			-- Exclude denied claims (this is based off the allowed amount)
				OR
				cf.CLAIM_PD_AMT <> 0	--paid amount is not zero (using the non adjusted version otherwise this doesn't work)
				OR
				isnull(cf.CREATED_FROM_CLAIM_ID,'') <> ''	--this claim is an adjustment
				OR
				isnull(cf.ADJSTD_CLAIM_ID,'') <> ''	--this claim has been adjusted
				OR
				isnull(cf.CORRECTED_CLAIM_ID,'') <> ''	--this claim was created from another claim (a way they did adjustments on converted claims)
					
			)
		and
		--exclude Claims Sendback members - not actual members
		g.GRP_ID not in
		(
			'G9999999'	--Dummy Group Claims Sendbacks
			,'GA999999'	--Dummy Government Claims Sendbacks
			,'NK999999'	--Dummy Medicaid Claims Sendbacks
			,'GS999999'	--Send Back Group
			,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
		)
	group by cf.MEM_KEY
		,bsd.BUS_SEG_1
		,dt.YEAR_MONTH
		,case
			when rtrim(isnull(cd.COB_TYPE_CD,'')) = ''
				then 0
			else 1
		end

	-- Completion factors by month
	insert into #cf
		(LOB
		,SERVICE_YRMO
		,ACTUAL_AMT
		,ESTIMATED_AMT
		,COMP_FACT)
	select LOB
		,SERVICE_YRMO
		,ACTUAL_AMT
		,ESTIMATED_AMT
		,ACTUAL_AMT/ESTIMATED_AMT
	from HPXR.dbo.RPT_COMPLETION_FACTORS
	where SERVICE_YRMO between convert(int,convert(char(6),@incBeginDate,112)) and convert(int,convert(char(6),@incEndDate,112))
		and PAID_THROUGH_YRMO = convert(int,convert(char(6),@pdEndDate,112))
		and FACTOR_TYPE = 'All'

	/*********************************************************************************************************
	Begin Insight Inserts INTO stage.INSIGHT_RESULTS
	*********************************************************************************************************/

	/*********************************************************************************************
	Medical Billed Amount - COB Claim Excluded
	*********************************************************************************************/
	/***********************************************************
	Medical Billed Amount - COB Claim Excluded - by Member
	***********************************************************/

	--select
	--	44 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_CHRGD_AMT,0))) as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--		and COB_IND = 0
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		44 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_CHRGD_AMT)) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
	where c.ADJ_CLAIM_CHRGD_AMT <> 0
		and COB_IND = 0
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Medical Billed Amount - COB Claim Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Medical Billed Amount - COB Claim Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Allowed Amount - COB Claim Excluded
	*********************************************************************************************/
	/***********************************************************
	Medical Allowed Amount - COB Claim Excluded - by Member
	***********************************************************/

	--select
	--	6 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_ALWD_AMT,0))) as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--		and COB_IND = 0
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		6 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_ALWD_AMT)) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
	where c.ADJ_CLAIM_ALWD_AMT <> 0
		and COB_IND = 0
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Medical Allowed Amount - COB Claim Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Medical Allowed Amount - COB Claim Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Paid Amount - COB Claim Excluded
	*********************************************************************************************/
	/***********************************************************
	Medical Paid Amount - COB Claim Excluded - by Member
	***********************************************************/

	--select
	--	10 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_PD_AMT,0))) as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--		and COB_IND = 0
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		10 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_PD_AMT)) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
	where c.ADJ_CLAIM_PD_AMT <> 0
		and COB_IND = 0
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Medical Paid Amount - COB Claim Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Medical Paid Amount - COB Claim Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Completed Billed Amount - COB Claim Excluded
	*********************************************************************************************/
	/***********************************************************
	Medical Completed Billed Amount - COB Claim Excluded - by Member
	***********************************************************/
	
	--select
	--	47 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,6 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_CHRGD_AMT,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--		and COB_IND = 0
	--	left join #cf cf
	--		on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
	--			and c.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		47 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,6 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_CHRGD_AMT/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
				and c.BUS_SEG_1 = cf.LOB
	where c.ADJ_CLAIM_CHRGD_AMT <> 0
		and COB_IND = 0
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	
	/***********************************************************
	End Medical Completed Billed Amount - COB Claim Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Medical Completed Billed Amount - COB Claim Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Completed Allowed Amount - COB Claim Excluded
	*********************************************************************************************/
	/***********************************************************
	Medical Completed Allowed Amount - COB Claim Excluded - by Member
	***********************************************************/
	
	--select
	--	35 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,6 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_ALWD_AMT,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--		and COB_IND = 0
	--	left join #cf cf
	--		on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
	--			and c.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		35 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,6 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_ALWD_AMT/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
				and c.BUS_SEG_1 = cf.LOB
	where c.ADJ_CLAIM_ALWD_AMT <> 0
		and COB_IND = 0
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	
	/***********************************************************
	End Medical Completed Allowed Amount - COB Claim Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Medical Completed Allowed Amount - COB Claim Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Completed Paid Amount - COB Claim Excluded
	*********************************************************************************************/
	/***********************************************************
	Medical Completed Paid Amount - COB Claim Excluded - by Member
	***********************************************************/
	
	--select
	--	28 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,6 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_PD_AMT,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--		and COB_IND = 0
	--	left join #cf cf
	--		on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
	--			and c.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		28 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,6 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_PD_AMT/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
				and c.BUS_SEG_1 = cf.LOB
	where c.ADJ_CLAIM_PD_AMT <> 0
		and COB_IND = 0
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	
	/***********************************************************
	End Medical Completed Paid Amount - COB Claim Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Medical Completed Paid Amount - COB Claim Excluded
	*********************************************************************************************/
	UNION ALL

	
	--COB Included, Medicaid Only
	/*********************************************************************************************
	Medical Billed Amount - COB Claims Included
	(Medicaid Only)
	*********************************************************************************************/
	/***********************************************************
	Medical Billed Amount - COB Claims Included - by Member
	(Medicaid Only)
	***********************************************************/

	--select
	--	54 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_CHRGD_AMT,0))) as [RESULT_NBR]
	--from #activememMedicaid actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		54 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_CHRGD_AMT)) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
	where c.ADJ_CLAIM_CHRGD_AMT <> 0
		and c.BUS_SEG_1 = 'Medicaid'
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Medical Billed Amount - COB Claims Included - by Member
	(Medicaid Only)
	***********************************************************/
	/*********************************************************************************************
	End Medical Billed Amount - COB Claims Included
	(Medicaid Only)
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Allowed Amount - COB Claims Included
	(Medicaid Only)
	*********************************************************************************************/
	/***********************************************************
	Medical Allowed Amount - COB Claims Included - by Member
	(Medicaid Only)
	***********************************************************/

	--select
	--	50 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_ALWD_AMT,0)) + sum(isnull(c.ADJ_COB_AMT,0))) as [RESULT_NBR]
	--from #activememMedicaid actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		50 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_ALWD_AMT) + sum(isnull(c.ADJ_COB_AMT,0))) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
	where c.ADJ_CLAIM_ALWD_AMT+isnull(c.ADJ_COB_AMT,0) <> 0
		and c.BUS_SEG_1 = 'Medicaid'
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Medical Allowed Amount - COB Claims Included - by Member
	(Medicaid Only)
	***********************************************************/
	/*********************************************************************************************
	End Medical Allowed Amount - COB Claims Included
	(Medicaid Only)
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Paid Amount - COB Claims Included
	(Medicaid Only)
	*********************************************************************************************/
	/***********************************************************
	Medical Paid Amount - COB Claims Included - by Member
	(Medicaid Only
	***********************************************************/

	--select
	--	51 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_PD_AMT,0)) + sum(isnull(c.ADJ_COB_AMT,0))) as [RESULT_NBR]
	--from #activememMedicaid actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		51 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_PD_AMT) + sum(isnull(c.ADJ_COB_AMT,0))) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
	where c.ADJ_CLAIM_PD_AMT+isnull(c.ADJ_COB_AMT,0) <> 0
		and c.BUS_SEG_1 = 'Medicaid'
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Medical Paid Amount - COB Claims Included - by Member
	(Medicaid Only
	***********************************************************/
	/*********************************************************************************************
	End Medical Paid Amount - COB Claims Included
	(Medicaid Only
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Completed Billed Amount - COB Claims Included
	(Medicaid Only
	*********************************************************************************************/
	/***********************************************************
	Medical Completed Billed Amount - COB Claims Included - by Member
	(Medicaid Only
	***********************************************************/
	
	--select
	--	55 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,6 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(c.ADJ_CLAIM_CHRGD_AMT,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activememMedicaid actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--	left join #cf cf
	--		on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
	--			and c.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		55 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,6 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(c.ADJ_CLAIM_CHRGD_AMT/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
				and c.BUS_SEG_1 = cf.LOB
	where c.ADJ_CLAIM_CHRGD_AMT <> 0
		and c.BUS_SEG_1 = 'Medicaid'
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	
	/***********************************************************
	End Medical Completed Billed Amount - COB Claims Included - by Member
	(Medicaid Only
	***********************************************************/
	/*********************************************************************************************
	End Medical Completed Billed Amount - COB Claims Included
	(Medicaid Only
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Completed Allowed Amount - COB Claims Included
	(Medicaid Only
	*********************************************************************************************/
	/***********************************************************
	Medical Completed Allowed Amount - COB Claims Included - by Member
	(Medicaid Only
	***********************************************************/
	
	--select
	--	53 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,6 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(
	--		(
	--			isnull(c.ADJ_CLAIM_ALWD_AMT,0)+isnull(c.ADJ_COB_AMT,0)
	--		)
	--		/isnull(cf.COMP_FACT,1)
	--	)) as [RESULT_NBR]
	--from #activememMedicaid actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--	left join #cf cf
	--		on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
	--			and c.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		53 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,6 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(
			(
				isnull(c.ADJ_CLAIM_ALWD_AMT,0)+isnull(c.ADJ_COB_AMT,0)
			)
			/isnull(cf.COMP_FACT,1)
		)) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
				and c.BUS_SEG_1 = cf.LOB
	where c.ADJ_CLAIM_ALWD_AMT+isnull(c.ADJ_COB_AMT,0) <> 0
		and c.BUS_SEG_1 = 'Medicaid'
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	
	/***********************************************************
	End Medical Completed Allowed Amount - COB Claims Included - by Member
	(Medicaid Only
	***********************************************************/
	/*********************************************************************************************
	End Medical Completed Allowed Amount - COB Claims Included
	(Medicaid Only
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Medical Completed Paid Amount - COB Claims Included
	(Medicaid Only
	*********************************************************************************************/
	/***********************************************************
	Medical Completed Paid Amount - COB Claims Included - by Member
	(Medicaid Only
	***********************************************************/
	
	--select
	--	52 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,6 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(
	--		(
	--			isnull(c.ADJ_CLAIM_PD_AMT,0)+isnull(c.ADJ_COB_AMT,0)
	--		)
	--		/isnull(cf.COMP_FACT,1)
	--	)) as [RESULT_NBR]
		
	--from #activememMedicaid actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--	left join #cf cf
	--		on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
	--			and c.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Termed members with claims $$
	select
		52 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,6 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(
			(
				isnull(c.ADJ_CLAIM_PD_AMT,0)+isnull(c.ADJ_COB_AMT,0)
			)
			/isnull(cf.COMP_FACT,1)
		)) as [RESULT_NBR]
		
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on c.SERV_YEAR_MONTH = cf.SERVICE_YRMO
				and c.BUS_SEG_1 = cf.LOB
	where c.ADJ_CLAIM_PD_AMT+isnull(c.ADJ_COB_AMT,0) <> 0
		and c.BUS_SEG_1 = 'Medicaid'
		and @periodCode not in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	
	/***********************************************************
	End Medical Completed Paid Amount - COB Claims Included - by Member
	(Medicaid Only
	***********************************************************/
	/*********************************************************************************************
	End Medical Completed Paid Amount - COB Claims Included
	(Medicaid Only
	*********************************************************************************************/


	-- Drop temp tables
	--if object_id('tempdb..#activemem') is not null drop table #activemem
	--if object_id('tempdb..#activememMedicaid') is not null drop table #activememMedicaid
	if object_id('tempdb..#claims')    is not null drop table #claims
	if object_id('tempdb..#cf')        is not null drop table #cf


END
GO


