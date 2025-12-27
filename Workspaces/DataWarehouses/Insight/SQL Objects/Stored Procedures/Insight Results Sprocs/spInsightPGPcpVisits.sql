USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGPcpVisits') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGPcpVisits
    IF OBJECT_ID('dbo.spInsightPGPcpVisits') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGPcpVisits >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGPcpVisits >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date: 2017-08-04
Description: Return PCP and PCP Group Visit Counts for Active Members
Insight Process Group: PCP Visits
Insight Names, Instances:
	PCP Visits - COB Claims Excluded
		by Member
	PCP Visits - COB Claims Included
		by Member
	PCP Group Visits - COB Claims Excluded
		by Member
	PCP Group Visits - COB Claims Included
		by Member
	Completed PCP Visits - COB Claims Excluded
		by Member
	Completed PCP Visits - COB Claims Included
		by Member
	Completed PCP Group Visits - COB Claims Excluded
		by Member
	Completed PCP Group Visits - COB Claims Included
		by Member
	Last PCP Visit - COB Claims Excluded
		by Member
	Last PCP Visit - COB Claims Included
		by Member
	Last PCP Group Visit - COB Claims Excluded
		by Member
	Last PCP Group Visit - COB Claims Included
		by Member

Change Log:
Date			User				Description of Change
2017-08-04	Jeff Stevens	Created initial sproc
2017-08-11	Jeff Stevens	Restructured to capture primary care and wellness visits when the service provider is not the PCP
2017-08-16	Jeff Stevens	Separating primary care and wellness visits to a different sproc
2017-08-16	James Hanson	Removed NETWORK_ID and PROV_ADDRESS_ID - these fields were deprecated
2017-12-29	James Hanson	Updating code to not load records with a 0 result
2018-01-31	Jeff Stevens	Added Last PCP Group visit date Insights
2018-02-15	Jeff Stevens	Split out PCP visit logic into separate stored procedure spInsightGetPcpVisits to support 12 month look back for last PCP group visit
2018-08-15	Kevin Stine		Added last PCP visit measures & updated the incBeginDate12 from using pdEndDate -> incEndDate
2018-01-29	James Hanson	Removed @incBeginDate filter - we will be running the 12 month Last visit by passing 12 month date spans now (change becuase we want to store measures with 12 month periods now)
2019-02-13	James Hanson	Added logic to exclude certain measures for being ran for certain ranges (periods) 

***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGPcpVisits '1/01/2018','12/31/2018','12/31/2018','12 Months'

CREATE PROCEDURE dbo.spInsightPGPcpVisits
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Paid through
	,@periodCode  varchar(25)  -- Period qualifier
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @incBeginDate datetime = '12/01/2017'
	--	,@incEndDate datetime = '12/31/2017'
	--	,@pdEndDate datetime = '03/31/2018'
	--	,@periodCode varchar(25) = 'Month'


	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	-- Additional date parameter to represent 12 months prior to report end date for last PCP group visit date Insights
	--declare @incBeginDate datetime = dateadd(yy,-1,dateadd(dd,1,@incEndDate))

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	drop table if exists #activemem
	drop table if exists #pcpvis
	drop table if exists #pcpvis12
	drop table if exists #viscounts
	drop table if exists #lastPcpVis
	drop table if exists #lastPcpGrpVis
	drop table if exists #cf

	create table #activemem
		(MEM_KEY int primary key)

	create table #pcpvis
		(MEM_KEY int
		,BUS_SEG_1 varchar(255)
		,YEAR_MONTH int
		,SERV_DATE_VALUE datetime
		,COBFlag bit
		,PcpVisFlag tinyint
		,PcpGrpVisFlag tinyint)

	create table #pcpvis12
		(MEM_KEY int
		,BUS_SEG_1 varchar(255)
		,YEAR_MONTH int
		,SERV_DATE_VALUE datetime
		,COBFlag bit
		,PcpVisFlag tinyint
		,PcpGrpVisFlag tinyint)

	create table #viscounts
		(MEM_KEY int
		,BUS_SEG_1 varchar(255)
		,YEAR_MONTH int
		,COBFlag bit
		,PcpVisCount tinyint
		,PcpGrpVisCount tinyint)

	create table #lastPcpVis
		(MEM_KEY int
		,COBFlag bit
		,LastPcpVisDt datetime)

	create table #lastPcpGrpVis
		(MEM_KEY int
		,COBFlag bit
		,LastPcpGrpVisDt datetime)

	create table #cf
		(LOB varchar(50)
		,SERVICE_YRMO int
		,ACTUAL_AMT money
		,ESTIMATED_AMT money
		,COMP_FACT float)


	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	-- Members with medical coverage in date range
	insert into #activemem
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers
		@incBeginDate,
		@incEndDate,
		'M'	-- Medical Only

	-- PCP visits
	insert into #pcpvis
		(MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,SERV_DATE_VALUE
		,COBFlag
		,PcpVisFlag
		,PcpGrpVisFlag)
	exec HPXR.dbo.spInsightGetPcpVisits
		@incBeginDate
		,@incEndDate
		,@pdEndDate

	-- Summarize visit counts to member and YearMonth level
	insert into #viscounts
		(MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,COBFlag
		,PcpVisCount
		,PcpGrpVisCount)
	select MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,COBFlag
		,sum(PcpVisFlag)
		,sum(PcpGrpVisFlag)
	from #pcpvis
	group by MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,COBFlag

	-- PCP visits for 12 months to support last PCP group visit date
	insert into #pcpvis12
		(MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,SERV_DATE_VALUE
		,COBFlag
		,PcpVisFlag
		,PcpGrpVisFlag)
	exec HPXR.dbo.spInsightGetPcpVisits
		@incBeginDate
		,@incEndDate
		,@pdEndDate

	-- Isolate last PCP visit date from the previous 12 months
	insert into #lastPcpVis
		(MEM_KEY
		,COBFlag
		,LastPcpVisDt)
	select MEM_KEY
		,COBFlag
		,max(SERV_DATE_VALUE)
	from #pcpvis12
	where PcpVisFlag = 1
	group by MEM_KEY
		,COBFlag

	-- Isolate last PCP group visit date from the previous 12 months
	insert into #lastPcpGrpVis
		(MEM_KEY
		,COBFlag
		,LastPcpGrpVisDt)
	select MEM_KEY
		,COBFlag
		,max(SERV_DATE_VALUE)
	from #pcpvis12
	where PcpGrpVisFlag = 1
	group by MEM_KEY
		,COBFlag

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
	from HPXR.dbo.RPT_COMPLETION_FACTORS with (nolock)
	where SERVICE_YRMO between convert(int,convert(char(6),@incBeginDate,112)) and convert(int,convert(char(6),@incEndDate,112))
		and PAID_THROUGH_YRMO = convert(int,convert(char(6),@pdEndDate,112))
		and LOB in ('Commercial','Medicare','Medicaid')
		and FACTOR_TYPE = 'All'


	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/

	/*********************************************************************************************
	PCP Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	PCP Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- PCP Visits for all active members, set to 0 if no visits
	select
		81 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PcpVisCount,0))) as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		left join #viscounts vis
			on actMem.MEM_KEY = vis.MEM_KEY
				and vis.COBFlag = 0   -- COB claims excluded
	group by isnull(mem.MEM_SRCKEY,-1)
	having sum(isnull(vis.PcpVisCount,0)) <> 0
	
	/***********************************************************
	END PCP Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END PCP Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	PCP Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	PCP Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- PCP Visits for all active members, set to 0 if no visits
	select
		82 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PcpVisCount,0))) as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		left join #viscounts vis
			on actMem.MEM_KEY = vis.MEM_KEY
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	having sum(isnull(vis.PcpVisCount,0)) <> 0

	/***********************************************************
	END PCP Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END PCP Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	PCP Group Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	PCP Group Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- PCP Group Visits for all active members, set to 0 if no visits
	select
		18 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PcpGrpVisCount,0))) as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		left join #viscounts vis
			on actMem.MEM_KEY = vis.MEM_KEY
				and vis.COBFlag = 0   -- COB claims excluded
	group by isnull(mem.MEM_SRCKEY,-1)
	having sum(isnull(vis.PcpGrpVisCount,0)) <> 0

	/***********************************************************
	END PCP Group Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END PCP Group Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	PCP Group Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	PCP Group Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- PCP Group Visits for all active members, set to 0 if no visits
	select
		83 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PcpGrpVisCount,0))) as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		left join #viscounts vis
			on actMem.MEM_KEY = vis.MEM_KEY
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	having sum(isnull(vis.PcpGrpVisCount,0)) <> 0

	/***********************************************************
	END PCP Group Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END PCP Group Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed PCP Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed PCP Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Completed PCP Visits for all active members, set to 0 if no visits
	select
		84 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PcpVisCount,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		left join #viscounts vis
			on actMem.MEM_KEY = vis.MEM_KEY
				and vis.COBFlag = 0   -- COB claims excluded
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	having sum(isnull(vis.PcpVisCount,0)) <> 0

	/***********************************************************
	END Completed PCP Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed PCP Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed PCP Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed PCP Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Completed PCP Visits for all active members, set to 0 if no visits
	select
		85 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PcpVisCount,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		left join #viscounts vis
			on actMem.MEM_KEY = vis.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	having sum(isnull(vis.PcpVisCount,0)) <> 0

	/***********************************************************
	END Completed PCP Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed PCP Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed PCP Group Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed PCP Group Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Completed PCP Group Visits for all active members, set to 0 if no visits
	select
		25 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PcpGrpVisCount,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		left join #viscounts vis
			on actMem.MEM_KEY = vis.MEM_KEY
				and vis.COBFlag = 0   -- COB claims excluded
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	having sum(isnull(vis.PcpGrpVisCount,0)) <> 0

	/***********************************************************
	END Completed PCP Group Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed PCP Group Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed PCP Group Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed PCP Group Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Completed PCP Group Visits for all active members, set to 0 if no visits
	select
		86 as INSIGHT_DEF_SYSID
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
		,convert(decimal(18,4),sum(isnull(vis.PcpGrpVisCount,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		left join #viscounts vis
			on actMem.MEM_KEY = vis.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
	having sum(isnull(vis.PcpGrpVisCount,0)) <> 0

	/***********************************************************
	END Completed PCP Group Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed PCP Group Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last PCP Visit - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Last PCP Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Last PCP Visit, COB claims excluded
	select
		231 as INSIGHT_DEF_SYSID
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
		,max(vis.LastPcpVisDt) as RESULT_DATE
		,null as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		inner join #lastPcpVis vis
			on actMem.MEM_KEY = vis.MEM_KEY
	where vis.COBFlag = 0   -- COB claims excluded
		and
		@periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last PCP Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last PCP Visit - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Last PCP Visit - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Last PCP Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Last PCP Visit, COB claims included
	select
		232 as INSIGHT_DEF_SYSID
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
		,max(vis.LastPcpVisDt) as RESULT_DATE
		,null as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		inner join #lastPcpVis vis
			on actMem.MEM_KEY = vis.MEM_KEY
	where
		@periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last PCP Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last PCP Visit - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last PCP Group Visit - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Last PCP Group Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Last PCP Group Visit, COB claims excluded
	select
		130 as INSIGHT_DEF_SYSID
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
		,max(vis.LastPcpGrpVisDt) as RESULT_DATE
		,null as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		inner join #lastPcpGrpVis vis
			on actMem.MEM_KEY = vis.MEM_KEY
	where vis.COBFlag = 0   -- COB claims excluded
		and
		@periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last PCP Group Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last PCP Group Visit - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last PCP Group Visit - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Last PCP Group Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Last PCP Group Visit, COB claims included
	select
		131 as INSIGHT_DEF_SYSID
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
		,max(vis.LastPcpGrpVisDt) as RESULT_DATE
		,null as [RESULT_NBR]
	from #activemem actMem
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on actMem.MEM_KEY = mem.MEM_KEY
		inner join #lastPcpGrpVis vis
			on actMem.MEM_KEY = vis.MEM_KEY
	where
		@periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last PCP Group Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last PCP Group Visit - COB Claims Excluded
	*********************************************************************************************/


	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/

	drop table if exists #activemem
	drop table if exists #pcpvis
	drop table if exists #pcpvis12
	drop table if exists #viscounts
	drop table if exists #lastPcpVis
	drop table if exists #lastPcpGrpVis
	drop table if exists #cf


END
GO

 IF OBJECT_ID('dbo.spInsightPGPcpVisits') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGPcpVisits >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGPcpVisits >>>'
GO
