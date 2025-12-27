USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGPrimaryCareWellnessVisits') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGPrimaryCareWellnessVisits
    IF OBJECT_ID('dbo.spInsightPGPrimaryCareWellnessVisits') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGPrimaryCareWellnessVisits >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGPrimaryCareWellnessVisits >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date: 2017-08-04
Description: Return PCP and PCP Group Visits for Active Members
Insight Process Group: PCP Visits
Insight Names, Instances:
	Primary Care Visits - COB Claims Excluded
		by Member
	Primary Care Visits - COB Claims Included
		by Member
	Wellness Visits - COB Claims Excluded
		by Member
	Wellness Visits - COB Claims Included
		by Member
	Completed Primary Care Visits - COB Claims Excluded
		by Member
	Completed Primary Care Visits - COB Claims Included
		by Member
	Completed Wellness Visits - COB Claims Excluded
		by Member
	Completed Wellness Visits - COB Claims Included
		by Member
	Last Primary Care Visit - COB Claims Excluded
		by Member
	Last Primary Care Visit - COB Claims Included
		by Member
	Last Wellness Visit - COB Claims Excluded
		by Member
	Last Wellness Visit - COB Claims Included
		by Member

Change Log:
Date			User				Description of Change
2017-08-04	Jeff Stevens	Created initial sproc
2017-08-11	Jeff Stevens	Restructured to capture primary care and wellness visits when the service provider is not the PCP
2017-08-16	Jeff Stevens	Separating PCP and PCP Group visits to a different sproc
2017-12-29	James Hanson	Updating code to not load records with a 0 result
2018-04-10	James Hanson	Removed STS_CD exclusions of 81 and 89 as we have determined that we want to bring in converted claims to get back to early 2015 data
2018-08-15	Kevin Stine		Added last wellness visit measures & last primary care visit measure
2018-10-09	James Hanson	Changed the Period Begin Date on the "Last Visit" measures to use @incBeginDate... since we look back 12 months on Last Visit metrics
2019-01-09	Jeff Stevens	Fixed field order when appending to #wellnessVisits12
2018-01-29	James Hanson	Removed @incBeginDate filter - we will be running the 12 month Last visit by passing 12 month date spans now (change becuase we want to store measures with 12 month periods now)
2019-02-13	James Hanson	Added logic to exclude certain measures for being ran for certain ranges (periods)

***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGPrimaryCareWellnessVisits '01/01/2018','12/31/2018','12/31/2018','12 Months'

CREATE PROCEDURE dbo.spInsightPGPrimaryCareWellnessVisits
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @incBeginDate datetime = '10/01/2018'
	--	,@incEndDate datetime = '10/31/2018'
	--	,@pdEndDate datetime = '12/31/2018'
	--	,@periodCode varchar(25) = 'Month'


	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	-- Additional date parameter to represent 12 months prior to report end date for last PCP group visit date Insights
	--declare @incBeginDate datetime = dateadd(yy,-1,dateadd(dd,1,@incEndDate))

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	drop table if exists #cf
	drop table if exists #visCounts
	drop table if exists #wellnessVisits
	drop table if exists #wellnessVisits12
		
	create table #wellnessVisits (
		MEM_KEY int,
		BUS_SEG_1 varchar(255),
		YEAR_MONTH int,
		SERV_DATE_VALUE datetime,
		PrimCareVis tinyint,
		WellnessVis tinyint,
		COB bit
	)

	create table #wellnessVisits12 (
		MEM_KEY int,
		BUS_SEG_1 varchar(255),
		YEAR_MONTH int,
		SERV_DATE_VALUE datetime,
		PrimCareVis tinyint,
		WellnessVis tinyint,
		COB bit
	)

	create table #visCounts (
		MEM_KEY int,
		BUS_SEG_1 varchar(255),
		YEAR_MONTH int,
		COB bit,
		PrimCareVis tinyint,
		WellnessVis tinyint
	)

	create table #cf (
		LOB varchar(50),
		SERVICE_YRMO int,
		ACTUAL_AMT money,
		ESTIMATED_AMT money,
		COMP_FACT float
	)


	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	
	-- Primary care and wellness visits
	insert into #wellnessVisits (
		MEM_KEY, 
		BUS_SEG_1, 
		YEAR_MONTH, 
		SERV_DATE_VALUE, 
		PrimCareVis, 
		WellnessVis, 
		COB
	)
	exec HPXR.dbo.spInsightGetPrimaryCareWellnessVisits
		@incBeginDate, 
		@incEndDate, 
		@pdEndDate

	-- Summarize visit counts to YearMonth level
	insert into #visCounts (
		MEM_KEY,
		BUS_SEG_1,
		YEAR_MONTH,
		COB,
		PrimCareVis,
		WellnessVis
	)
	select MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,COB
		,sum(PrimCareVis)
		,sum(WellnessVis)
	from #wellnessVisits
	group by MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,COB

	-- Primary care and wellness visits for the last 12 months for last visit date series
	insert into #wellnessVisits12 (
		MEM_KEY, 
		BUS_SEG_1, 
		YEAR_MONTH, 
		SERV_DATE_VALUE, 
		PrimCareVis, 
		WellnessVis, 
		COB
	) 
	exec HPXR.dbo.spInsightGetPrimaryCareWellnessVisits
		@incBeginDate,
		@incEndDate, 
		@pdEndDate

	-- PCP visit completion factors by service month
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
	Primary Care Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Primary Care Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Primary Care Visits for all active members, set to 0 if no visits
	--select
	--	88 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,14 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_GRP_ASS_PROV_ID
	--	,null as PCP_ATT_PROV_ID
	--	,null as PCP_GRP_ATT_PROV_ID
	--	,null as PDP_ASS_PROV_ID
	--	,null as PDP_GRP_ASS_PROV_ID
	--	,null as PMHP_ASS_PROV_ID
	--	,null as PMHP_GRP_ASS_PROV_ID
	--	,null as PROD_ID
	--	,null as CLASS_PLAN_ID
	--	,null as GRP_ID
	--	,null as SUBGRP_ID
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as INSIGHT_SUB_CAT_1_VAL
	--	,null as INSIGHT_SUB_CAT_2_VAL
	--	,null as INSIGHT_SUB_CAT_3_VAL
	--	,null as INSIGHT_SUB_CAT_4_VAL
	--	,null as INSIGHT_SUB_CAT_5_VAL
	--	,null as RESULT_NUM
	--	,null as RESULT_DEN
	--	,null as RESULT_TEXT
	--	,null as RESULT_DATE
	--	,convert(decimal(18,4),sum(isnull(vis.PrimCareVis,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #viscounts vis
	--		on actMem.MEM_KEY = vis.MEM_KEY
	--			and vis.COB = 0   -- COB claims excluded
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Primary Care Visits for non-active members
	select
		88 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(vis.PrimCareVis)) as [RESULT_NBR]
	from #visCounts vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
	where vis.PrimCareVis > 0
		and vis.COB = 0   -- COB claims excluded
		
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Primary Care Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Primary Care Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Primary Care Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Primary Care Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Primary Care Visits for all active members, set to 0 if no visits
	--select
	--	89 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,14 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_GRP_ASS_PROV_ID
	--	,null as PCP_ATT_PROV_ID
	--	,null as PCP_GRP_ATT_PROV_ID
	--	,null as PDP_ASS_PROV_ID
	--	,null as PDP_GRP_ASS_PROV_ID
	--	,null as PMHP_ASS_PROV_ID
	--	,null as PMHP_GRP_ASS_PROV_ID
	--	,null as PROD_ID
	--	,null as CLASS_PLAN_ID
	--	,null as GRP_ID
	--	,null as SUBGRP_ID
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as INSIGHT_SUB_CAT_1_VAL
	--	,null as INSIGHT_SUB_CAT_2_VAL
	--	,null as INSIGHT_SUB_CAT_3_VAL
	--	,null as INSIGHT_SUB_CAT_4_VAL
	--	,null as INSIGHT_SUB_CAT_5_VAL
	--	,null as RESULT_NUM
	--	,null as RESULT_DEN
	--	,null as RESULT_TEXT
	--	,null as RESULT_DATE
	--	,convert(decimal(18,4),sum(isnull(vis.PrimCareVis,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #viscounts vis
	--		on actMem.MEM_KEY = vis.MEM_KEY
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Primary Care Visits for non-active members
	select
		89 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(vis.PrimCareVis)) as [RESULT_NBR]
	from #visCounts vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
	where vis.PrimCareVis > 0
		and 
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Primary Care Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Primary Care Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Wellness Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Wellness Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Wellness Visits for all active members, set to 0 if no visits
	--select
	--	33 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,14 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_GRP_ASS_PROV_ID
	--	,null as PCP_ATT_PROV_ID
	--	,null as PCP_GRP_ATT_PROV_ID
	--	,null as PDP_ASS_PROV_ID
	--	,null as PDP_GRP_ASS_PROV_ID
	--	,null as PMHP_ASS_PROV_ID
	--	,null as PMHP_GRP_ASS_PROV_ID
	--	,null as PROD_ID
	--	,null as CLASS_PLAN_ID
	--	,null as GRP_ID
	--	,null as SUBGRP_ID
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as INSIGHT_SUB_CAT_1_VAL
	--	,null as INSIGHT_SUB_CAT_2_VAL
	--	,null as INSIGHT_SUB_CAT_3_VAL
	--	,null as INSIGHT_SUB_CAT_4_VAL
	--	,null as INSIGHT_SUB_CAT_5_VAL
	--	,null as RESULT_NUM
	--	,null as RESULT_DEN
	--	,null as RESULT_TEXT
	--	,null as RESULT_DATE
	--	,convert(decimal(18,4),sum(isnull(vis.WellnessVis,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #viscounts vis
	--		on actMem.MEM_KEY = vis.MEM_KEY
	--			and vis.COB = 0   -- COB claims excluded
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Wellness Visits for non-active members
	select
		33 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(vis.WellnessVis)) as [RESULT_NBR]
	from #visCounts vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
	where vis.WellnessVis > 0
		and vis.COB = 0   -- COB claims excluded
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Wellness Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Wellness Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Wellness Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Wellness Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Wellness Visits for all active members, set to 0 if no visits
	--select
	--	87 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,14 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_GRP_ASS_PROV_ID
	--	,null as PCP_ATT_PROV_ID
	--	,null as PCP_GRP_ATT_PROV_ID
	--	,null as PDP_ASS_PROV_ID
	--	,null as PDP_GRP_ASS_PROV_ID
	--	,null as PMHP_ASS_PROV_ID
	--	,null as PMHP_GRP_ASS_PROV_ID
	--	,null as PROD_ID
	--	,null as CLASS_PLAN_ID
	--	,null as GRP_ID
	--	,null as SUBGRP_ID
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as INSIGHT_SUB_CAT_1_VAL
	--	,null as INSIGHT_SUB_CAT_2_VAL
	--	,null as INSIGHT_SUB_CAT_3_VAL
	--	,null as INSIGHT_SUB_CAT_4_VAL
	--	,null as INSIGHT_SUB_CAT_5_VAL
	--	,null as RESULT_NUM
	--	,null as RESULT_DEN
	--	,null as RESULT_TEXT
	--	,null as RESULT_DATE
	--	,convert(decimal(18,4),sum(isnull(vis.WellnessVis,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #viscounts vis
	--		on actMem.MEM_KEY = vis.MEM_KEY
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Wellness Visits for non-active members
	select
		87 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(vis.WellnessVis)) as [RESULT_NBR]
	from #visCounts vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
	where vis.WellnessVis > 0
		and 
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Wellness Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Wellness Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed Primary Care Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed Primary Care Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Completed Primary Care Visits for all active members, set to 0 if no visits
	--select
	--	92 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,14 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_GRP_ASS_PROV_ID
	--	,null as PCP_ATT_PROV_ID
	--	,null as PCP_GRP_ATT_PROV_ID
	--	,null as PDP_ASS_PROV_ID
	--	,null as PDP_GRP_ASS_PROV_ID
	--	,null as PMHP_ASS_PROV_ID
	--	,null as PMHP_GRP_ASS_PROV_ID
	--	,null as PROD_ID
	--	,null as CLASS_PLAN_ID
	--	,null as GRP_ID
	--	,null as SUBGRP_ID
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as INSIGHT_SUB_CAT_1_VAL
	--	,null as INSIGHT_SUB_CAT_2_VAL
	--	,null as INSIGHT_SUB_CAT_3_VAL
	--	,null as INSIGHT_SUB_CAT_4_VAL
	--	,null as INSIGHT_SUB_CAT_5_VAL
	--	,null as RESULT_NUM
	--	,null as RESULT_DEN
	--	,null as RESULT_TEXT
	--	,null as RESULT_DATE
	--	,convert(decimal(18,4),sum(isnull(vis.PrimCareVis,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #viscounts vis
	--		on actMem.MEM_KEY = vis.MEM_KEY
	--			and vis.COB = 0   -- COB claims excluded
	--	left join #cf cf
	--		on vis.YEAR_MONTH = cf.SERVICE_YRMO
	--			and vis.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed Primary Care Visits for non-active members
	select
		92 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PrimCareVis,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #visCounts vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where vis.PrimCareVis > 0
		and vis.COB = 0   -- COB claims excluded
		and 
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Primary Care Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Primary Care Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed Primary Care Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed Primary Care Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Completed Primary Care Visits for all active members, set to 0 if no visits
	--select
	--	93 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,14 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_GRP_ASS_PROV_ID
	--	,null as PCP_ATT_PROV_ID
	--	,null as PCP_GRP_ATT_PROV_ID
	--	,null as PDP_ASS_PROV_ID
	--	,null as PDP_GRP_ASS_PROV_ID
	--	,null as PMHP_ASS_PROV_ID
	--	,null as PMHP_GRP_ASS_PROV_ID
	--	,null as PROD_ID
	--	,null as CLASS_PLAN_ID
	--	,null as GRP_ID
	--	,null as SUBGRP_ID
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as INSIGHT_SUB_CAT_1_VAL
	--	,null as INSIGHT_SUB_CAT_2_VAL
	--	,null as INSIGHT_SUB_CAT_3_VAL
	--	,null as INSIGHT_SUB_CAT_4_VAL
	--	,null as INSIGHT_SUB_CAT_5_VAL
	--	,null as RESULT_NUM
	--	,null as RESULT_DEN
	--	,null as RESULT_TEXT
	--	,null as RESULT_DATE
	--	,convert(decimal(18,4),sum(isnull(vis.PrimCareVis,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #viscounts vis
	--		on actMem.MEM_KEY = vis.MEM_KEY
	--	left join #cf cf
	--		on vis.YEAR_MONTH = cf.SERVICE_YRMO
	--			and vis.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed Primary Care Visits for non-active members
	select
		93 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PrimCareVis,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #visCounts vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where vis.PrimCareVis > 0
		and 
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Primary Care Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Primary Care Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed Wellness Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed Wellness Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Completed Wellness Visits for all active members, set to 0 if no visits
	--select
	--	90 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,14 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_GRP_ASS_PROV_ID
	--	,null as PCP_ATT_PROV_ID
	--	,null as PCP_GRP_ATT_PROV_ID
	--	,null as PDP_ASS_PROV_ID
	--	,null as PDP_GRP_ASS_PROV_ID
	--	,null as PMHP_ASS_PROV_ID
	--	,null as PMHP_GRP_ASS_PROV_ID
	--	,null as PROD_ID
	--	,null as CLASS_PLAN_ID
	--	,null as GRP_ID
	--	,null as SUBGRP_ID
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as INSIGHT_SUB_CAT_1_VAL
	--	,null as INSIGHT_SUB_CAT_2_VAL
	--	,null as INSIGHT_SUB_CAT_3_VAL
	--	,null as INSIGHT_SUB_CAT_4_VAL
	--	,null as INSIGHT_SUB_CAT_5_VAL
	--	,null as RESULT_NUM
	--	,null as RESULT_DEN
	--	,null as RESULT_TEXT
	--	,null as RESULT_DATE
	--	,convert(decimal(18,4),sum(isnull(vis.WellnessVis,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #viscounts vis
	--		on actMem.MEM_KEY = vis.MEM_KEY
	--			and vis.COB = 0   -- COB claims excluded
	--	left join #cf cf
	--		on vis.YEAR_MONTH = cf.SERVICE_YRMO
	--			and vis.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed Wellness Visits for non-active members
	select
		90 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.WellnessVis,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #visCounts vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where vis.WellnessVis > 0
		and vis.COB = 0   -- COB claims excluded
		and 
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Wellness Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Wellness Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed Wellness Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed Wellness Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Completed Wellness Visits for all active members, set to 0 if no visits
	--select
	--	91 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,14 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_GRP_ASS_PROV_ID
	--	,null as PCP_ATT_PROV_ID
	--	,null as PCP_GRP_ATT_PROV_ID
	--	,null as PDP_ASS_PROV_ID
	--	,null as PDP_GRP_ASS_PROV_ID
	--	,null as PMHP_ASS_PROV_ID
	--	,null as PMHP_GRP_ASS_PROV_ID
	--	,null as PROD_ID
	--	,null as CLASS_PLAN_ID
	--	,null as GRP_ID
	--	,null as SUBGRP_ID
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as INSIGHT_SUB_CAT_1_VAL
	--	,null as INSIGHT_SUB_CAT_2_VAL
	--	,null as INSIGHT_SUB_CAT_3_VAL
	--	,null as INSIGHT_SUB_CAT_4_VAL
	--	,null as INSIGHT_SUB_CAT_5_VAL
	--	,null as RESULT_NUM
	--	,null as RESULT_DEN
	--	,null as RESULT_TEXT
	--	,null as RESULT_DATE
	--	,convert(decimal(18,4),sum(isnull(vis.WellnessVis,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #viscounts vis
	--		on actMem.MEM_KEY = vis.MEM_KEY
	--	left join #cf cf
	--		on vis.YEAR_MONTH = cf.SERVICE_YRMO
	--			and vis.BUS_SEG_1 = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed Wellness Visits for non-active members
	select
		91 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.WellnessVis,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #visCounts vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where vis.WellnessVis > 0
		and 
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Wellness Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Wellness Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last Primary Care Visit - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Last Primary Care Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		233 as INSIGHT_DEF_SYSID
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
		,null as RESULT_TEXT
		,max(vis.SERV_DATE_VALUE) as RESULT_DATE
		,null as [RESULT_NBR]
	from #wellnessVisits12 vis
		inner join HPXR.dbo.vwMEMBER_DIM mem on vis.MEM_KEY = mem.MEM_KEY
	where vis.PrimCareVis = 1
		and vis.COB = 0   -- COB claims excluded
		and @periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last Primary Care Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Primary Care Visit - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Last Primary Care Visit - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Last Primary Care Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		234 as INSIGHT_DEF_SYSID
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
		,null as RESULT_TEXT
		,max(vis.SERV_DATE_VALUE) as RESULT_DATE
		,null as [RESULT_NBR]
	from #wellnessVisits12 vis
		inner join HPXR.dbo.vwMEMBER_DIM mem on vis.MEM_KEY = mem.MEM_KEY
	where vis.PrimCareVis = 1
		and @periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last Primary Care Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Primary Care Visit - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last Wellness Visit - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Last Wellness Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		235 as INSIGHT_DEF_SYSID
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
		,null as RESULT_TEXT
		,max(vis.SERV_DATE_VALUE) as RESULT_DATE
		,null as [RESULT_NBR]
	from #wellnessVisits12 vis
		inner join HPXR.dbo.vwMEMBER_DIM mem on vis.MEM_KEY = mem.MEM_KEY
	where vis.WellnessVis = 1
		and vis.COB = 0   -- COB claims excluded
		and @periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last Wellness Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Wellness Visit - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Last Wellness Visit - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Last Wellness Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		236 as INSIGHT_DEF_SYSID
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
		,null as RESULT_TEXT
		,max(vis.SERV_DATE_VALUE) as RESULT_DATE
		,null as [RESULT_NBR]
	from #wellnessVisits12 vis
		inner join HPXR.dbo.vwMEMBER_DIM mem on vis.MEM_KEY = mem.MEM_KEY
	where vis.WellnessVis = 1
		and @periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last Wellness Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Wellness Visit - COB Claims Included
	*********************************************************************************************/


	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/
	
	drop table if exists #cf
	drop table if exists #visCounts
	drop table if exists #wellnessVisits
	drop table if exists #wellnessVisits12


END
GO

 IF OBJECT_ID('dbo.spInsightPGPrimaryCareWellnessVisits') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGPrimaryCareWellnessVisits >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGPrimaryCareWellnessVisits >>>'
GO
