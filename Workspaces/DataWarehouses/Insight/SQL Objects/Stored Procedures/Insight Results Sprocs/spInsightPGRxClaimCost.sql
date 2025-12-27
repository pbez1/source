USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGRxClaimCost') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGRxClaimCost
    IF OBJECT_ID('dbo.spInsightPGRxClaimCost') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGRxClaimCost >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGRxClaimCost >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date:  2017-03-10
Description:  Returns Member allowed, paid, billed and completed versions of each for pharmacy claims for loading into Insight
Insight Process Group:  ??????????????????????
Insight Names, Instances:
	Rx Billed Amount	
		by Member
	Rx Allowed Amount
		by Member
	Rx Paid Amount
		by Member
	Rx Completed Billed Amount		
		by Member
	Rx Completed Allowed Amount
		by Member
	Rx Completed Paid Amount
		by Member

Change Log:
Date		User			Description of Change
2017-03-10	Jeff Stevens	Created sproc
2017-03-15	Jeff Stevens	Added paid thru param, and queries for termed members with $ amounts
2017-03-16	James Hanson	Removed NETWORK_ID and PROV_ADDRESS_ID - these fields are not being used at this time. We likely will 
							add these in in 2018 or beyond but the way we have to identify them in here may be different.
2017-03-17	James Hanson	Added Period Qualifer Date. Set as @pdEndDate.
2017-03-24	Jeff Stevens	Added completed paid insight
2017-03-28	Jeff Stevens	Added exclusion for denied claims
2017-03-29	Jeff Stevens	Added amount billed, completed billed, and completed allowed insights
2017-04-03	Jeff Stevens	Added status 81 and 89, switched to using ADJ dollar amounts
2017-04-04	James Hanson	Adding exlcusion for Dummy Groups Members for "Claims Sendbacks"
2017-04-04	James Hanson	Changed sproc name since we have added Billed and Completed factors, made more generic
2017-04-19	James Hanson	Removing Rx Completed Claims Insights as Completion factors don't apply and aren't needed
2017-05-08	James Hanson	Added exclusion for members of another sendback group: ,'GS999999'	--Send Back Group
2017-05-15	James Hanson	All numerical results need to be converted to a decimal(18,4) to prevent truncation and force rounding
							Making the necessary changes
2017-06-07	James Hanson	During QA Patrick found that we were not including denied adjustments. This is an issue in how we are excluding
							denied claim lines. We need to include all adjustments even if denied (except Rx - on Rx we don't consider any lines denied)
							As such I am going to include all Rx claim lines even if they are denied.
2017-07-11	James Hanson	Changed logic to include termed members with amounts < 0 as well (instead of just > 0)
2017-07-25	James Hanson	Added exclusion for GRP_ID G0035890. This is the-PacificSource Contraceptive Benefit group which is not a real group and shoudl be excluded from results.
2017-07-28	James Hanson	Adding PROD_DIM and CLASS_PLAN_DIM values (null so ETL will look them up)
2017-12-29	James Hanson	Updating code to not load records with a 0 result
2018-02-02	James Hanson	Fixed issue caused on the 12/29 update which ended up combing the class plan id and grp id fields into one... blew up the ETL needless to say
2019-02-13	James Hanson	Added logic to exclude certain measures for being ran for certain ranges (periods)
***********************************************************************************************************************************/

--Test Script
--exec spInsightPGRxClaimCost '1/1/2018','12/31/2018','12/31/2018','12 Months'

CREATE PROCEDURE dbo.spInsightPGRxClaimCost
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

	if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#claims')    is not null drop table #claims

	create table #activemem
		(MEM_KEY int primary key)

	create table #claims
		(MEM_KEY int primary key
		,ADJ_CLAIM_CHRGD_AMT money
		,ADJ_CLAIM_ALWD_AMT money
		,ADJ_CLAIM_PD_AMT money)

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	-- Members with pharmacy coverage in date range
	insert into #activemem
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers
		@incBeginDate,
		@incEndDate,
		'K'	-- Rx Only

	-- Pharmacy claim billed, allowed, and paid amount totals by member by month
	insert into #claims
		(MEM_KEY
		,ADJ_CLAIM_CHRGD_AMT
		,ADJ_CLAIM_ALWD_AMT
		,ADJ_CLAIM_PD_AMT)
	select cf.MEM_KEY
		,sum(cf.ADJ_CLAIM_CHRGD_AMT)
		,sum(cf.ADJ_CLAIM_ALWD_AMT)
		,sum(cf.ADJ_CLAIM_PD_AMT)
	from HPXR.dbo.CLAIM_FACT cf
		inner join HPXR.dbo.CLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
		inner join HPXR.dbo.CLAIM_IND_DIM cid
			on cf.CLAIM_IND_KEY = cid.CLAIM_IND_KEY
		inner join HPXR.dbo.PRODUCT_DIM pd
			on cf.PROD_KEY = pd.PROD_KEY
		inner join HPXR.dbo.DATE_DIM dt
			on cf.SERV_FROM_DT_KEY = dt.DT_KEY
		inner join HPXR.dbo.DATE_DIM pdt
			on cf.PD_DT_KEY = pdt.DT_KEY
		join HPXR.dbo.GROUP_SUBGRP_DIM g
			on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where dt.DATE_VALUE between @incBeginDate and @incEndDate
		and pdt.DATE_VALUE <= @pdEndDate
		and pd.PROD_CAT_CD = 'K'						-- Rx Only
		and cd.STS_CD in ('02','81','89','91')		-- Processed and adjusted claims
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

	/*********************************************************************************************************
	Begin Insight Inserts INTO stage.INSIGHT_RESULTS
	*********************************************************************************************************/

	/*********************************************************************************************
	Rx Billed Amount
	*********************************************************************************************/
	/***********************************************************
	Rx Billed Amount - by Member
	***********************************************************/

	--select
	--	43 as INSIGHT_DEF_SYSID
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]]	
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
	--	,convert(decimal(18,4),isnull(c.ADJ_CLAIM_CHRGD_AMT,0)) as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--union all
	-- Termed members with claims $$
	select
		43 as INSIGHT_DEF_SYSID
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
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]	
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
		,convert(decimal(18,4),c.ADJ_CLAIM_CHRGD_AMT) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
	where c.ADJ_CLAIM_CHRGD_AMT <> 0
		and
		@periodCode not in ('12 Months')
	
	/***********************************************************
	End Rx Billed Amount - by Member
	***********************************************************/
	/*********************************************************************************************
	End Rx Billed Amount
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Rx Allowed Amount
	*********************************************************************************************/
	/***********************************************************
	Rx Allowed Amount - by Member
	***********************************************************/

	--select
	--	5 as INSIGHT_DEF_SYSID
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]]	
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
	--	,convert(decimal(18,4),isnull(c.ADJ_CLAIM_ALWD_AMT,0)) as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--union all
	-- Termed members with claims $$
	select
		5 as INSIGHT_DEF_SYSID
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
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]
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
		,convert(decimal(18,4),c.ADJ_CLAIM_ALWD_AMT) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
	where c.ADJ_CLAIM_ALWD_AMT <> 0
	
	/***********************************************************
	End Rx Allowed Amount - by Member
	***********************************************************/
	/*********************************************************************************************
	End Rx Allowed Amount
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Rx Paid Amount
	*********************************************************************************************/
	/***********************************************************
	Rx Paid Amount - by Member
	***********************************************************/

	--select
	--	9 as INSIGHT_DEF_SYSID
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]]	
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
	--	,convert(decimal(18,4),isnull(c.ADJ_CLAIM_PD_AMT,0)) as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #claims c
	--		on actmem.MEM_KEY = c.MEM_KEY
	--union all
	-- Termed members with claims $$
	select
		9 as INSIGHT_DEF_SYSID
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
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]	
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
		,convert(decimal(18,4),c.ADJ_CLAIM_PD_AMT) as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
	where c.ADJ_CLAIM_PD_AMT <> 0
		and
		@periodCode not in ('12 Months')
	/***********************************************************
	End Rx Paid Amount - by Member
	***********************************************************/
	/*********************************************************************************************
	End Rx Paid Amount
	*********************************************************************************************/

	/*
	UNION ALL
	
	/*********************************************************************************************
	Rx Completed Billed Amount
	*********************************************************************************************/
	/***********************************************************
	Rx Completed Billed Amount - by Member
	***********************************************************/

	select
		46 as INSIGHT_DEF_SYSID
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
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]]	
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
		,isnull(c.ADJ_CLAIM_CHRGD_AMT,0) as [RESULT_NBR]
	from #activemem actmem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actmem.MEM_KEY = mem.MEM_KEY
		left join #claims c
			on actmem.MEM_KEY = c.MEM_KEY
	union all
	-- Termed members with claims $$
	select
		46 as INSIGHT_DEF_SYSID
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
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]]	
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
		,c.ADJ_CLAIM_CHRGD_AMT as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
		left join #activemem actmem
			on c.MEM_KEY = actmem.MEM_KEY
	where c.ADJ_CLAIM_CHRGD_AMT <> 0
		and actmem.MEM_KEY is null   -- Not an active member

	/***********************************************************
	End Rx Completed Billed Amount - by Member
	***********************************************************/
	/*********************************************************************************************
	End Rx Completed Billed Amount
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Rx Completed Allowed Amount
	*********************************************************************************************/
	/***********************************************************
	Rx Completed Allowed Amount - by Member
	***********************************************************/

	select
		34 as INSIGHT_DEF_SYSID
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
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]]	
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
		,isnull(c.ADJ_CLAIM_ALWD_AMT,0) as [RESULT_NBR]
	from #activemem actmem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actmem.MEM_KEY = mem.MEM_KEY
		left join #claims c
			on actmem.MEM_KEY = c.MEM_KEY
	union all
	-- Termed members with claims $$
	select
		34 as INSIGHT_DEF_SYSID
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
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]]	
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
		,c.ADJ_CLAIM_ALWD_AMT as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
		left join #activemem actmem
			on c.MEM_KEY = actmem.MEM_KEY
	where c.ADJ_CLAIM_ALWD_AMT <> 0
		and actmem.MEM_KEY is null   -- Not an active member

	/***********************************************************
	End Rx Completed Allowed Amount - by Member
	***********************************************************/
	/*********************************************************************************************
	End Rx Completed Allowed Amount
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Rx Completed Paid Amount
	*********************************************************************************************/
	/***********************************************************
	Rx Completed Paid Amount - by Member
	***********************************************************/

	select
		27 as INSIGHT_DEF_SYSID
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
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]]	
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
		,isnull(c.ADJ_CLAIM_PD_AMT,0) as [RESULT_NBR]
	from #activemem actmem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actmem.MEM_KEY = mem.MEM_KEY
		left join #claims c
			on actmem.MEM_KEY = c.MEM_KEY
	union all
	-- Termed members with claims $$
	select
		27 as INSIGHT_DEF_SYSID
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
		,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]]	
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
		,c.ADJ_CLAIM_PD_AMT as [RESULT_NBR]
	from #claims c
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on c.MEM_KEY = mem.MEM_KEY
		left join #activemem actmem
			on c.MEM_KEY = actmem.MEM_KEY
	where c.ADJ_CLAIM_PD_AMT <> 0
		and actmem.MEM_KEY is null   -- Not an active member

	/***********************************************************
	End Rx Completed Paid Amount - by Member
	***********************************************************/
	/*********************************************************************************************
	End Rx Completed Paid Amount
	*********************************************************************************************/
	*/

	-- Drop temp tables
	if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#claims')    is not null drop table #claims


END
GO

 IF OBJECT_ID('dbo.spInsightPGRxClaimCost') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGRxClaimCost >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGRxClaimCost >>>'
GO
