USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGUrgentCare') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGUrgentCare
    IF OBJECT_ID('dbo.spInsightPGUrgentCare') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGUrgentCare >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGUrgentCare >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date: 2017-05-05
Description: Return Urgent Care Visits for Active Members (includes a result of 0 when no UC vists) and Termed Members with > 0 visits
Insight Process Group: Urgent Care
Insight Names, Instances:
	Urgent Care Visits - COB Claims Excluded
		by Member
	Urgent Care Visits - COB Claims Included
		by Member
	Completed Urgent Care Visits - COB Claims Excluded
		by Member
	Completed Urgent Care Visits - COB Claims Included
		by Member
	Last Urgent Care Visit - COB Claims Excluded
		by Member
	Last Urgent Care Visit - COB Claims Included
		by Member

Change Log:
Date		User			Description of Change
2017-05-05	Jeff Stevens	Created initial sproc
2017-05-10	Jeff Stevens	Adding remaining INSIGHT_DEF_SYSID assignments
2017-05-15	James Hanson	All numerical results need to be converted to a decimal(18,4) to prevent truncation and force rounding
							Making the necessary changes
2017-07-25	James Hanson	Added exclusion for GRP_ID G0035890. This is the-PacificSource Contraceptive Benefit group which is not a real group and shoudl be excluded from results.
2017-07-28	James Hanson	Adding PROD_DIM and CLASS_PLAN_DIM values (null so ETL will look them up)
2017-12-29	James Hanson	Updating code to not load records with a 0 result
2018-04-10	James Hanson	Removed STS_CD exclusions of 81 and 89 as we have determined that we want to bring in converted claims to get back to early 2015 data
2018-08-15	Kevin Stine		Added measures for last urgent care visit
2018-10-09	James Hanson	Changed the Period Begin Date on the "Last Visit" measures to use @incBeginDate12... since we look back 12 months on Last Visit metrics

***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGUrgentCare '2/1/2017','2/28/2017','4/30/2017','Month'

CREATE PROCEDURE dbo.spInsightPGUrgentCare
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
	,@periodCode  varchar(25)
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

	-- Additional date parameter to represent 12 months prior to report end date for last urgent care visit date Insights
	declare @incBeginDate12 datetime = dateadd(yy,-1,dateadd(dd,1,@incEndDate))

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	drop table if exists #UCdates 
	drop table if exists #UCdates12
	drop table if exists #UCcounts 
	drop table if exists #cf 
		
	create table #UCdates
		(MEM_DERIVED_ID varchar(25)
		,LOB varchar(25)
		,service_dt date
		,service_ym int
		,COB bit)

	create table #UCdates12 (
		MEM_DERIVED_ID varchar(25), 
		LOB varchar(25), 
		service_dt date, 
		service_ym int, 
		COB bit
	)

	create table #UCcounts (
		MEM_DERIVED_ID varchar(25),
		LOB varchar(25),
		service_ym int,
		UC_Cob tinyint,
		UC_NoCob tinyint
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
	
	-- Urgent care visits
	insert into #UCdates (
		MEM_DERIVED_ID, 
		LOB, 
		service_dt, 
		service_ym, 
		COB
	)
	exec HPXR.dbo.spInsightGetUrgentCareVisits
		@incBeginDate, 
		@incEndDate, 
		@pdEndDate

	-- Summarize all iterations of urgent care visit counts by member by month
	insert into #UCcounts
		(MEM_DERIVED_ID
		,LOB
		,service_ym
		,UC_Cob
		,UC_NoCob)
	select UC_Cob.MEM_DERIVED_ID
		,UC_Cob.LOB
		,UC_Cob.service_ym
		,UC_Cob.UC_Cob							-- UC visits with COB
		,UC_NoCob.UC_NoCob					-- UC visits without COB
	from (
				select MEM_DERIVED_ID, LOB, service_ym, count(distinct service_dt) as UC_Cob		-- UC visits with COB
				from #UCdates
				group by MEM_DERIVED_ID, LOB, service_ym) UC_Cob
		left join (
				select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as UC_NoCob		-- UC visits without COB
				from #UCdates
				where COB = 0
				group by MEM_DERIVED_ID, service_ym) UC_NoCob
			on UC_Cob.MEM_DERIVED_ID = UC_NoCob.MEM_DERIVED_ID and UC_Cob.service_ym = UC_NoCob.service_ym

	-- Urgent care visits for the last 12 months for last visit date series
	insert into #UCdates12 (
		MEM_DERIVED_ID, 
		LOB, 
		service_dt, 
		service_ym, 
		COB
	)
	exec HPXR.dbo.spInsightGetUrgentCareVisits
		@incBeginDate12, 
		@incEndDate, 
		@pdEndDate

	-- UC completion factors by service month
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
		and rtrim(LOB)+rtrim(FACTOR_TYPE) in ('CommercialNon-Inpatient','MedicareNon-Inpatient','MedicaidAll')


	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/

	/*********************************************************************************************
	Urgent Care Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Urgent Care Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Urgent Care Visits for all active members, set to 0 if no visits
	--select
	--	70 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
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
	--	,convert(decimal(18,4),sum(isnull(uc.UC_NoCob,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #UCcounts uc
	--		on mem.MEM_DERIVED_ID = uc.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Urgent Care Visits for non-active members
	select
		70 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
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
		,convert(decimal(18,4),sum(isnull(uc.UC_NoCob,0))) as [RESULT_NBR]
	from #UCcounts uc
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on uc.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	--	left join #activemem actMem
	--		on mem.MEM_KEY = actMem.MEM_KEY
	--where actMem.MEM_KEY is null	--ensures that active member records are not returned
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Urgent Care Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Urgent Care Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL
	
	/*********************************************************************************************
	Urgent Care Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Urgent Care Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Urgent Care Visits for all active members, set to 0 if no visits
	--select
	--	19 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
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
	--	,convert(decimal(18,4),sum(isnull(uc.UC_Cob,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #UCcounts uc
	--		on mem.MEM_DERIVED_ID = uc.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Urgent Care Visits for non-active members
	select
		19 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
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
		,convert(decimal(18,4),sum(isnull(uc.UC_Cob,0))) as [RESULT_NBR]
	from #UCcounts uc
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on uc.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Urgent Care Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Urgent Care Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL
	
	/*********************************************************************************************
	Completed Urgent Care Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed Urgent Care Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Completed Urgent Care Visits for all active members, set to 0 if no visits
	--select
	--	71 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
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
	--	,convert(decimal(18,4),sum(isnull(uc.UC_NoCob,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #UCcounts uc
	--		on mem.MEM_DERIVED_ID = uc.MEM_DERIVED_ID
	--	left join #cf cf
	--		on uc.service_ym = cf.SERVICE_YRMO
	--			and uc.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed Urgent Care Visits for non-active members
	select
		71 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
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
		,convert(decimal(18,4),sum(isnull(uc.UC_NoCob,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #UCcounts uc
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on mem.MEM_DERIVED_ID = uc.MEM_DERIVED_ID
		left join #cf cf
			on uc.service_ym = cf.SERVICE_YRMO
				and uc.LOB = cf.LOB
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Urgent Care Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Urgent Care Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed Urgent Care Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed Urgent Care Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Completed Urgent Care Visits for all active members, set to 0 if no visits
	--select
	--	26 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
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
	--	,convert(decimal(18,4),sum(isnull(uc.UC_Cob,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #UCcounts uc
	--		on mem.MEM_DERIVED_ID = uc.MEM_DERIVED_ID
	--	left join #cf cf
	--		on uc.service_ym = cf.SERVICE_YRMO
	--			and uc.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed Urgent Care Visits for non-active members
	select
		26 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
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
		,convert(decimal(18,4),sum(isnull(uc.UC_Cob,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #UCcounts uc
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on uc.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #cf cf
			on uc.service_ym = cf.SERVICE_YRMO
				and uc.LOB = cf.LOB
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Urgent Care Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Urgent Care Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last Urgent Care Visit - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Last Urgent Care Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		237 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'Rolling Year' as PERIOD_CODE
		,@incBeginDate12 as [PERIOD_START_DATE]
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
		,max(uc.service_dt) as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #UCdates12 uc
		inner join HPXR.dbo.vwMEMBER_DIM mem on uc.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where uc.COB = 0   -- COB claims excluded
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last Urgent Care Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Urgent Care Visit - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last Urgent Care Visit - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Last Urgent Care Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		238 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'Rolling Year' as PERIOD_CODE
		,@incBeginDate12 as [PERIOD_START_DATE]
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
		,max(uc.service_dt) as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #UCdates12 uc
		inner join HPXR.dbo.vwMEMBER_DIM mem on uc.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last Urgent Care Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Urgent Care Visit - COB Claims Included
	*********************************************************************************************/

	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/
	
	drop table if exists #UCdates 
	drop table if exists #UCdates12
	drop table if exists #UCcounts 
	drop table if exists #cf


END
GO

 IF OBJECT_ID('dbo.spInsightPGUrgentCare') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGUrgentCare >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGUrgentCare >>>'
GO
