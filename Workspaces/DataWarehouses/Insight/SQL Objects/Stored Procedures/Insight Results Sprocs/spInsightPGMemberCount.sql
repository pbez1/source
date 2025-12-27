USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGMemberCount') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGMemberCount
    IF OBJECT_ID('dbo.spInsightPGMemberCount') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGMemberCount >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGMemberCount >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	James Hanson
Create Date:  2017-02-10
Description:  Returns Member Count and Exposure info for loading into Insight
Insight Process Group:  ??????????????
Insight Names, Instances:
	Member Count - Medical
		by Member
	Member Count - Rx
		by Member
	Member Exposure - Medical
		by Member
	Member Exposure - Rx
		by Member

Change Log:
Date		User			Description of Change
2017-02-10	James Hanson	Created Sproc for POC Testing
2017-03-08	Jeff Stevens	Added Member Exposure Insight
2017-03-09	James Hanson	Adding in Appropriate IDS
2017-03-10	Jeff Stevens	Updated Member Count section to use spInsightGetActiveMembers
2017-03-14	Jeff Stevens	Added exclusion for Medicare plans that don't have rx
2017-03-16	James Hanson	Removed NETWORK_ID and PROV_ADDRESS_ID - these fields are not being used at this time. We likely will 
							add these in in 2018 or beyond but the way we have to identify them in here may be different.
2017-04-04	James Hanson	Adding exlcusion for Dummy Groups Members for "Claims Sendbacks"
2017-05-08	James Hanson	Added exclusion for members of another sendback group: ,'GS999999'	--Send Back Group
2017-05-15	James Hanson	All numerical results need to be converted to a decimal(18,4) to prevent truncation and force rounding
							Making the necessary changes
2017-07-11	James Hanson	Adding in a new Insight Measure for Member Counts based on the last day of the month
2017-07-25	James Hanson	Added exclusion for GRP_ID G0035890. This is the-PacificSource Contraceptive Benefit group which is not a real group and shoudl be excluded from results.
2017-07-28	James Hanson	Adding PROD_DIM and CLASS_PLAN_DIM values (null so ETL will look them up)
2019-01-29	James Hanson	Adding logic to exclude Member Counts from non Single Month Periods becuase it doesn't really make much sense

***********************************************************************************************************************************/

--Test Script
--exec spInsightPGMemberCount '1/1/2018','12/31/2018','12 Months'

CREATE PROCEDURE dbo.spInsightPGMemberCount
	@covBeginDate datetime
	,@covEndDate datetime
	,@periodCode varchar(25)
AS
BEGIN
	SET NOCOUNT ON;


	/***********************************************************
	Temp tables
	***********************************************************/

	if object_id('tempdb..#medmem') is not null drop table #medmem
	if object_id('tempdb..#rxmem')  is not null drop table #rxmem

	create table #medmem
		(MEM_KEY int primary key)

	create table #rxmem
		(MEM_KEY int primary key)

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	
	-- Members with medical coverage in date range
	insert into #medmem
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers
		@covBeginDate,
		@covEndDate,
		'M'	-- Medical Only

	-- Members with rx coverage in date range
	insert into #rxmem
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers
		@covBeginDate,
		@covEndDate,
		'K'	-- Rx Only

	/*********************************************************************************************************
	Begin Insight Inserts INTO stage.INSIGHT_RESULTS
	*********************************************************************************************************/

	/*********************************************************************************************
	Member Count - Medical - Any Day
	*********************************************************************************************/
	/***********************************************************
	Member Count - Medical - Any Day - by Member
	***********************************************************/

	select distinct
		3 as INSIGHT_DEF_SYSID
		,1 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@covEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@covBeginDate as [PERIOD_START_DATE]
		,@covEndDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),1) as [RESULT_NBR]
	from #medmem medmem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on medmem.MEM_KEY = mem.MEM_KEY
	where
		@periodCode = 'Month'	--Only load if Period is Month... member counts don't make much sense at levels like year or multiple months
	/***********************************************************
	End Member Count - Medical - Any Day - by Member
	***********************************************************/
	/*********************************************************************************************
	End Member Count - Medical - Any Day
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Member Count - Rx - Any Day
	*********************************************************************************************/
	/***********************************************************
	Member Count - Rx - Any Day - by Member
	***********************************************************/

	select distinct
		4 as INSIGHT_DEF_SYSID
		,1 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@covEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@covBeginDate as [PERIOD_START_DATE]
		,@covEndDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),1) as [RESULT_NBR]
	from #rxmem rxmem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on rxmem.MEM_KEY = mem.MEM_KEY
	where
		@periodCode = 'Month'	--Only load if Period is Month... member counts don't make much sense at levels like year or multiple months
	/***********************************************************
	End Member Count - Rx - Any Day - by Member
	***********************************************************/
	/*********************************************************************************************
	End Member Count - Rx - Any Day
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Member Exposure - Medical
	*********************************************************************************************/
	/***********************************************************
	Member Exposure - Medical - by Member
	***********************************************************/

	select
		1 as INSIGHT_DEF_SYSID
		,1 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@covEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@covBeginDate as [PERIOD_START_DATE]
		,@covEndDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(mmf.MEM_CNT)) as [RESULT_NBR]
	from HPXR.dbo.MEMBER_MONTH_FACT mmf
		join HPXR.dbo.vwMEMBER_DIM mem
			on mmf.MEM_KEY = mem.MEM_KEY
		join HPXR.dbo.PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join HPXR.dbo.DATE_DIM monthEffDt
			on mmf.MONTH_EFF_DT_KEY = monthEffDt.DT_KEY
		join HPXR.dbo.DATE_DIM monthEndDt
			on mmf.MONTH_TERM_DT_KEY = monthEndDt.DT_KEY
		join HPXR.dbo.GROUP_SUBGRP_DIM g
			on mmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where monthEffDt.DATE_VALUE <= @covEndDate
		and monthEndDt.DATE_VALUE >= @covBeginDate
		and prd.PROD_CAT_CD = 'M'	-- Medical Only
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
	group by 
		isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Member Exposure - Medical - by Member
	***********************************************************/
	/*********************************************************************************************
	End Member Exposure - Medical
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Member Exposure - Rx
	*********************************************************************************************/
	/***********************************************************
	Member Exposure - Rx - by Member
	***********************************************************/

	select
		2 as INSIGHT_DEF_SYSID
		,1 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@covEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@covBeginDate as [PERIOD_START_DATE]
		,@covEndDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(mmf.MEM_CNT)) as [RESULT_NBR]
	from HPXR.dbo.MEMBER_MONTH_FACT mmf
		join HPXR.dbo.vwMEMBER_DIM mem
			on mmf.MEM_KEY = mem.MEM_KEY
		join HPXR.dbo.PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join HPXR.dbo.DATE_DIM monthEffDt
			on mmf.MONTH_EFF_DT_KEY = monthEffDt.DT_KEY
		join HPXR.dbo.DATE_DIM monthEndDt
			on mmf.MONTH_TERM_DT_KEY = monthEndDt.DT_KEY
		join HPXR.dbo.GROUP_SUBGRP_DIM g
			on mmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where monthEffDt.DATE_VALUE <= @covEndDate
		and monthEndDt.DATE_VALUE >= @covBeginDate
		and prd.PROD_CAT_CD = 'K'	-- Rx Only
		and prd.PROD_ID not like 'AR000%'  -- Exclude Medicare plans that don't have rx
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
	group by 
		isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Member Exposure - Rx - by Member
	***********************************************************/
	/*********************************************************************************************
	End Member Exposure - Rx
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Member Count - Medical - Last Day of Month
	*********************************************************************************************/
	/***********************************************************
	Member Count - Medical - Last Day of Month - by Member
	***********************************************************/

	select
		76 as INSIGHT_DEF_SYSID
		,1 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@covEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@covBeginDate as [PERIOD_START_DATE]
		,@covEndDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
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
		,count(mem.MEM_SRCKEY) as [RESULT_NBR]
	from HPXR.dbo.MEMBER_MONTH_FACT mmf
		join HPXR.dbo.vwMEMBER_DIM mem
			on mmf.MEM_KEY = mem.MEM_KEY
		join HPXR.dbo.PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join HPXR.dbo.DATE_DIM monthEffDt
			on mmf.MONTH_EFF_DT_KEY = monthEffDt.DT_KEY
		join HPXR.dbo.DATE_DIM monthEndDt
			on mmf.MONTH_TERM_DT_KEY = monthEndDt.DT_KEY
		join HPXR.dbo.GROUP_SUBGRP_DIM g
			on mmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where monthEffDt.DATE_VALUE <= @covEndDate
		and monthEndDt.DATE_VALUE >= @covBeginDate
		and monthEndDt.LAST_DAY_IN_MONTH = 1	--makes sure they have coverage on last day of month
		and prd.PROD_CAT_CD = 'M'	-- Medical Only
		and
		@periodCode = 'Month'	--Only load if Period is Month... member counts don't make much sense at levels like year or multiple months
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
	group by 
		isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Member Count - Medical - Last Day of Month - by Member
	***********************************************************/
	/*********************************************************************************************
	End Member Count - Medical - Last Day of Month
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Member Count - Rx - Last Day of Month
	*********************************************************************************************/
	/***********************************************************
	Member Count - Rx - Last Day of Month - by Member
	***********************************************************/

	select
		77 as INSIGHT_DEF_SYSID
		,1 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@covEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@covBeginDate as [PERIOD_START_DATE]
		,@covEndDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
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
		,count(mem.MEM_SRCKEY) as [RESULT_NBR]
	from HPXR.dbo.MEMBER_MONTH_FACT mmf
		join HPXR.dbo.vwMEMBER_DIM mem
			on mmf.MEM_KEY = mem.MEM_KEY
		join HPXR.dbo.PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join HPXR.dbo.DATE_DIM monthEffDt
			on mmf.MONTH_EFF_DT_KEY = monthEffDt.DT_KEY
		join HPXR.dbo.DATE_DIM monthEndDt
			on mmf.MONTH_TERM_DT_KEY = monthEndDt.DT_KEY
		join HPXR.dbo.GROUP_SUBGRP_DIM g
			on mmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where 
		monthEffDt.DATE_VALUE <= @covEndDate
		and monthEndDt.DATE_VALUE >= @covBeginDate
		and monthEndDt.LAST_DAY_IN_MONTH = 1	--makes sure they have coverage on last day of month
		and prd.PROD_CAT_CD = 'K'	-- Rx Only
		and prd.PROD_ID not like 'AR000%'  -- Exclude Medicare plans that don't have rx
		and
		@periodCode = 'Month'	--Only load if Period is Month... member counts don't make much sense at levels like year or multiple months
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
	group by 
		isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	End Member Count - Rx - Last Day of Month - by Member
	***********************************************************/
	/*********************************************************************************************
	End Member Count - Rx - Last Day of Month
	*********************************************************************************************/

	-- Drop temp tables
	if object_id('tempdb..#medmem') is not null drop table #medmem
	if object_id('tempdb..#rxmem')  is not null drop table #rxmem


END
GO

 IF OBJECT_ID('dbo.spInsightPGMemberCount') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGMemberCount >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGMemberCount >>>'
GO
