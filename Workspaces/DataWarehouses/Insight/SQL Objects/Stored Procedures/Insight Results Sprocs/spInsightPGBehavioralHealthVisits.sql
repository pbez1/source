USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGBehavioralHealthVisits') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGBehavioralHealthVisits
    IF OBJECT_ID('dbo.spInsightPGBehavioralHealthVisits') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGBehavioralHealthVisits >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGBehavioralHealthVisits >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date: 2019-05-22
Description: Returns Behavioral Health Visits
Insight Process Group: Behavioral Health Visits
Insight Names, Instances:
	Behavioral Health Visits - COB Claims Excluded
		by Member
	Behavioral Health Visits - COB Claims Included
		by Member
	Completed Behavioral Health Visits - COB Claims Excluded
		by Member
	Completed Behavioral Health Visits - COB Claims Included
		by Member
	Last Behavioral Health Visit - COB Claims Excluded
		by Member
	Last Behavioral Health Visit - COB Claims Included
		by Member

Change Log:
Date			User				Description of Change
2019-05-22	Jeff Stevens	Created initial sproc
2019-06-04	Jeff Stevens	Added cpt/hcpcs codes to pick up COB claims from OTHER table
2019-06-05	Jeff Stevens	Updated INSIGHT_DEF_SYSID assignments in the output
2019-06-06	Jeff Stevens	Updated to count distinct service dates
2019-07-10	Jeff Stevens	Excluding developmental screening codes 96110, 96111, 96112, 96113, and 96127
2019-09-18	Jeff Stevens	Added identity RecordID field to #visits to address last visit date duplicates
***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGBehavioralHealthVisits '01/01/2019','01/31/2019','03/31/2019','Month'

CREATE PROCEDURE dbo.spInsightPGBehavioralHealthVisits
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @incBeginDate datetime = '01/01/2018'
	--	,@incEndDate datetime = '12/31/2018'
	--	,@pdEndDate datetime = '03/31/2019'
	--	,@periodCode varchar(25) = '12 Months'


	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/


	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	drop table if exists #claimids
	drop table if exists #visits
	drop table if exists #cf
		
	create table #claimids
		(claim_no varchar(20) primary key
		,COB bit)

	create table #visits
		(RecordID int identity (1,1) primary key
		,MEM_KEY int
		,BUS_SEG_1 varchar(255)
		,YEAR_MONTH int
		,SERV_DATE_VALUE datetime
		,SERV_PROV_KEY int
		,CLAIM_ALWD_AMT money
		,COB_flag bit
		,LastVisitFlag bit
		,COB_LastVisitFlag bit)

	create table #cf
		(LOB varchar(50)
		,SERVICE_YRMO int
		,ACTUAL_AMT money
		,ESTIMATED_AMT money
		,COMP_FACT float)


	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	-- Behavioral health visit ClaimIDs from PHYS SAS table
	insert into #claimids
		(claim_no
		,COB)
	select phys.claim_no
		,0
	from ANALYTICS_DATA.dbo.PHYS phys
	where phys.service_dt between @incBeginDate and @incEndDate
		and phys.payment_dt <= @pdEndDate
		and phys.Level_2 = 'MH/CD'
		and phys.ER not in (1,2)
		and phys.pos_code not in ('20','23','24')
		and phys.cpt_hcpcs not in ('96110','96111','96112','96113','96127')  -- Exclude developmental screening codes
		--and phys.STS_CD not in ('81','89')
		and phys.billed >= 0		--exclude reversal records
		and phys.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	union
	-- Behavioral health visit ClaimIDs from OP SAS table
	select op.claim_no
		,0
	from ANALYTICS_DATA.dbo.OP op
	where op.service_dt between @incBeginDate and @incEndDate
		and op.payment_dt <= @pdEndDate
		and op.Level_2 = 'MH/CD'
		and op.ER not in (1,2)
		and op.pos_code not in ('20','23','24')
		and op.cpt_hcpcs not in ('96110','96111','96112','96113','96127')  -- Exclude developmental screening codes
		--and op.STS_CD not in ('81','89')
		and op.billed >= 0		--exclude reversal records
		and op.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	union
	-- COB behavioral health visit ClaimIDs from OTHER SAS table
	select oth.claim_no
		,1
	from ANALYTICS_DATA.dbo.OTHER oth
	where oth.service_dt between @incBeginDate and @incEndDate
		and oth.payment_dt <= @pdEndDate
		and (oth.cpt_hcpcs between '90785' and '90792'		-- cpts from Patrick's xwalk that indicate Level_2 = MH/CD
			or oth.cpt_hcpcs between '90801' and '90899'
			--or oth.cpt_hcpcs between '96100' and '96146'
			or oth.cpt_hcpcs between '96100' and '96109'  -- Exclude developmental screening codes
			or oth.cpt_hcpcs between '96114' and '96126'
			or oth.cpt_hcpcs between '96128' and '96146'
			or oth.cpt_hcpcs between '97151' and '97158'
			or oth.cpt_hcpcs between '99484' and '99484'
			or oth.cpt_hcpcs between '99492' and '99494'
			or oth.cpt_hcpcs between 'G0176' and 'G0177'
			or oth.cpt_hcpcs between 'G0396' and 'G0397'
			or oth.cpt_hcpcs between 'G0409' and 'G0411'
			or oth.cpt_hcpcs between 'G0502' and 'G0504'
			or oth.cpt_hcpcs between 'G0512' and 'G0512'
			or oth.cpt_hcpcs between 'G2011' and 'G2011'
			or oth.cpt_hcpcs between 'G8402' and 'G8402'
			or oth.cpt_hcpcs between 'G8453' and 'G8453'
			or oth.cpt_hcpcs between 'H0001' and 'H0040'
			or oth.cpt_hcpcs between 'H0046' and 'H0050'
			or oth.cpt_hcpcs between 'H1010' and 'H2037'
			or oth.cpt_hcpcs between 'M0064' and 'M0064'
			or oth.cpt_hcpcs between 'S9475' and 'S9485'
			or oth.cpt_hcpcs between 'T1011' and 'T1011'
			or oth.cpt_hcpcs between 'T1012' and 'T1012'
			or oth.cpt_hcpcs between 'T1040' and 'T1041')
		and oth.ER not in (1,2)
		and oth.pos_code not in ('20','23','24')
		and oth.Level_1 in ('COB','Medicare')
		--and oth.STS_CD not in ('81','89')
		and oth.billed >= 0		--exclude reversal records
		and oth.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)

	-- Behavioral health visits from HPXR using ClaimIDs from SAS
	insert into #visits
		(MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,SERV_DATE_VALUE
		,SERV_PROV_KEY
		,CLAIM_ALWD_AMT
		,COB_flag
		,LastVisitFlag
		,COB_LastVisitFlag)
	select cf.MEM_KEY
		,bsd.BUS_SEG_1
		,dt.YEAR_MONTH
		,dt.DATE_VALUE
		,cf.SERV_PROV_KEY
		,sum(cf.CLAIM_ALWD_AMT)
		,cl.COB
		,0
		,0
	from HPXR.dbo.CLAIM_FACT cf
		inner join HPXR.dbo.CLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
		inner join HPXR.dbo.CLAIM_IND_DIM cid
			on cf.CLAIM_IND_KEY = cid.CLAIM_IND_KEY
		inner join HPXR.dbo.PRODUCT_DIM pd
			on cf.PROD_KEY = pd.PROD_KEY
		inner join HPXR.dbo.BUS_SEG_DIM bsd
			on cf.BUS_SEG_KEY = bsd.BUS_SEG_KEY
		inner join HPXR.dbo.GROUP_SUBGRP_DIM g
			on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
		inner join HPXR.dbo.DATE_DIM dt
			on cf.SERV_FROM_DT_KEY = dt.DT_KEY
		inner join HPXR.dbo.DATE_DIM pdt
			on cf.PD_DT_KEY = pdt.DT_KEY
		inner join #claimids cl							-- Claim IDs from SAS behavioral health visit claims
			on cf.CLAIM_ID = cl.claim_no
	where dt.DATE_VALUE between @incBeginDate and @incEndDate
		and pdt.DATE_VALUE <= @pdEndDate
		and pd.PROD_CAT_CD = 'M'						-- Medical Only
		--and cd.STS_CD in ('02','81','89','91')		-- Processed and adjusted claims
		and cid.CLAIM_LINE_DENY_IND = 'N'			-- Exclude denied claims
		and cd.REVERSAL_IND = 'N'	--Exclude Reversal Records
		and g.GRP_ID not in
				('G9999999'		--Dummy Group Claims Sendbacks
				,'GA999999'		--Dummy Government Claims Sendbacks
				,'NK999999'		--Dummy Medicaid Claims Sendbacks
				,'GS999999'		--Send Back Group
				,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	group by cf.MEM_KEY
		,bsd.BUS_SEG_1
		,dt.YEAR_MONTH
		,dt.DATE_VALUE
		,cf.SERV_PROV_KEY
		,cl.COB
		
	-- For 12 month runs, flag the most recent behavioral health visit
	if @periodCode = '12 Months'
		begin

			-- COB claims excluded
			;with cte as
			(
					select v.RecordID
						--,v.MEM_KEY
						--,v.SERV_DATE_VALUE
						--,v.SERV_PROV_KEY
						,row_number() over(partition by v.MEM_KEY order by v.SERV_DATE_VALUE desc, v.CLAIM_ALWD_AMT desc, prov.PROV_NAME, v.RecordID) as ROW_NUM
					from #visits v
						inner join HPXR.dbo.PROVIDER_DIM prov
							on v.SERV_PROV_KEY = prov.PROV_KEY
					where v.COB_flag = 0
			)
			update v
			set v.LastVisitFlag = 1
			from #visits v
				inner join cte cte
					on v.RecordID = cte.RecordID
						--and v.SERV_DATE_VALUE = cte.SERV_DATE_VALUE
						--and v.SERV_PROV_KEY = cte.SERV_PROV_KEY
			where cte.ROW_NUM = 1
				and v.COB_flag = 0
		
			--  COB claim included
			;with cte as
			(
					select RecordID
						--,v.MEM_KEY
						--,v.SERV_DATE_VALUE
						--,v.SERV_PROV_KEY
						,row_number() over(partition by v.MEM_KEY order by v.SERV_DATE_VALUE desc, v.CLAIM_ALWD_AMT desc, prov.PROV_NAME, v.RecordID) as ROW_NUM
					from #visits v
						inner join HPXR.dbo.PROVIDER_DIM prov
							on v.SERV_PROV_KEY = prov.PROV_KEY
			)
			update v
			set v.COB_LastVisitFlag = 1
			from #visits v
				inner join cte cte
					on v.RecordID = cte.RecordID
						--and v.SERV_DATE_VALUE = cte.SERV_DATE_VALUE
						--and v.SERV_PROV_KEY = cte.SERV_PROV_KEY
			where cte.ROW_NUM = 1
		
		end
	
	-- Completion factors by service month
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
		and LOB in ('Commercial','Medicare','Medicaid')
		and FACTOR_TYPE = 'All'


	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/

	/*********************************************************************************************
	Behavioral Health Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Behavioral Health Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		287 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),count(distinct vis.SERV_DATE_VALUE)) as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
	where vis.COB_flag = 0   -- COB claims excluded
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Behavioral Health Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Behavioral Health Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Behavioral Health Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Behavioral Health Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		288 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),count(distinct vis.SERV_DATE_VALUE)) as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
	where @periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Behavioral Health Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Behavioral Health Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed Behavioral Health Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed Behavioral Health Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		289 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),count(distinct vis.SERV_DATE_VALUE)/max(isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where vis.COB_flag = 0   -- COB claims excluded
		and @periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Behavioral Health Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Behavioral Health Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed Behavioral Health Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed Behavioral Health Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		290 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),count(distinct vis.SERV_DATE_VALUE)/max(isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where @periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Behavioral Health Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Behavioral Health Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last Behavioral Health Visit - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Last Behavioral Health Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		291 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,prov.PROV_NAME + ' - ' + prov.PRIM_SPEC_DESC as RESULT_TEXT
		,vis.SERV_DATE_VALUE as RESULT_DATE
		,null as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join HPXR.dbo.PROVIDER_DIM prov
			on vis.SERV_PROV_KEY = prov.PROV_KEY
	where vis.COB_flag = 0   -- COB claims excluded
		and @periodCode = '12 Months'
		and vis.LastVisitFlag = 1

	/***********************************************************
	END Last Behavioral Health Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Behavioral Health Visit - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Last Behavioral Health Visit - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Last Behavioral Health Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		292 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,prov.PROV_NAME + ' - ' + prov.PRIM_SPEC_DESC as RESULT_TEXT
		,vis.SERV_DATE_VALUE as RESULT_DATE
		,null as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join HPXR.dbo.PROVIDER_DIM prov
			on vis.SERV_PROV_KEY = prov.PROV_KEY
	where @periodCode = '12 Months'
		and vis.COB_LastVisitFlag = 1

	/***********************************************************
	END Last Behavioral Health Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Behavioral Health Visit - COB Claims Included
	*********************************************************************************************/


	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/
	
	drop table if exists #claimids
	drop table if exists #visits
	drop table if exists #cf


END
GO

 IF OBJECT_ID('dbo.spInsightPGBehavioralHealthVisits') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGBehavioralHealthVisits >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGBehavioralHealthVisits >>>'
GO
