USE HPXR
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGNYUEDAlgorithm') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGNYUEDAlgorithm
    IF OBJECT_ID('dbo.spInsightPGNYUEDAlgorithm') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGNYUEDAlgorithm >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGNYUEDAlgorithm >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date:  2018-06-26
Description:  Gathers the NYU Avoidable ED Visit Algorithm probabilities
Insight Process Group:  NYU ED Algorithm
Insight Names, Instances:

		NYU ED Algorithm - ED Care Needed Not Preventable/Avoidable - by Member
		NYU ED Algorithm - ED Care Needed Preventable/Avoidable - by Member
		NYU ED Algorithm - Emergent Primary Care Treatable - by Member
		NYU ED Algorithm - Non-Emergent - by Member
		NYU ED Algorithm - Alcohol - by Member
		NYU ED Algorithm - Drug - by Member
		NYU ED Algorithm - Injury - by Member
		NYU ED Algorithm - Psych - by Member
		NYU ED Algorithm - Unclassified - by Member

Change Log:
Date			User				Description of Change
2018-06-26	Jeff Stevens	Created Sproc
2018-09-04	Jeff Stevens	Expanded probability fields in temp tables from decimal(3,2) to (16,15) to match the updated NYU probability table
2018-10-03	Jeff Stevens	Added @pdEndDate as PERIOD_QLFR_DATE in output
***********************************************************************************************************************************/

--Test Script
--exec spInsightPGNYUEDAlgorithm '12/01/2017','12/31/2017','03/31/2018','Month'

CREATE PROCEDURE dbo.spInsightPGNYUEDAlgorithm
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
	--	,@pdEndDate datetime = '05/31/2018'
	--	,@periodCode varchar(25) = 'Month'


	/***********************************************************
	Temp tables
	***********************************************************/

	drop table if exists #nyu
	drop table if exists #summary
	
	create table #nyu
		(MEM_DERIVED_ID varchar(25)
		,MEM_SRCKEY varchar(20)
		,service_dt date
		,Primary_Dx varchar(10)
		,ICD_Version char(2)
		,ED_CareNeeded_NotPreventable decimal(16,15)
		,ED_CareNeeded_Prevent_Avoidable decimal(16,15)
		,Emergent_PC_Treatable decimal(16,15)
		,Non_Emergent decimal(16,15)
		,Alcohol decimal(16,15)
		,Drug decimal(16,15)
		,Injury decimal(16,15)
		,Psych decimal(16,15)
		,Unclassified decimal(16,15))

	create table #summary
		(MEM_SRCKEY varchar(20)
		,ED_CareNeeded_NotPreventable decimal(18,4)
		,ED_CareNeeded_Prevent_Avoidable decimal(18,4)
		,Emergent_PC_Treatable decimal(18,4)
		,Non_Emergent decimal(18,4)
		,Alcohol decimal(18,4)
		,Drug decimal(18,4)
		,Injury decimal(18,4)
		,Psych decimal(18,4)
		,Unclassified decimal(18,4)
		,EdVisCount tinyint)


	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/
	
	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	-- ED visit dates and NYU probabilities for appropriate time period and runout
	insert into #nyu
		(MEM_DERIVED_ID
		,MEM_SRCKEY
		,service_dt
		,Primary_Dx
		,ICD_Version
		,ED_CareNeeded_NotPreventable
		,ED_CareNeeded_Prevent_Avoidable
		,Emergent_PC_Treatable
		,Non_Emergent
		,Alcohol
		,Drug
		,Injury
		,Psych
		,Unclassified)
	select
		ed.MEM_DERIVED_ID
		,ed.MEM_SRCKEY
		,ed.service_dt
		,ed.Primary_Dx
		,ed.ICD_Version
		,isnull(nyu.ED_CareNeeded_NotPreventable,0)
		,isnull(nyu.ED_CareNeeded_Prevent_Avoidable,0)
		,isnull(nyu.Emergent_PC_Treatable,0)
		,isnull(nyu.Non_Emergent,0)
		,isnull(nyu.Alcohol,0)
		,isnull(nyu.Drug,0)
		,isnull(nyu.Injury,0)
		,isnull(nyu.Psych,0)
		,isnull(nyu.Unclassified,1)
	from AUX_DATA.bi.NYU_EDclaims ed
		left join ANALYTICS_ADHOC.dbo.ED_NYU_Algorithms_ICD nyu
			on ed.Primary_Dx = nyu.ICD_Code
				and ed.ICD_Version = nyu.ICD_Version
	where ed.service_dt between @incBeginDate and @incEndDate
		and ed.payment_dt <= @pdEndDate
		and ed.IsPrimaryClaim = 1   -- In the event there are multiple claims for a member/DOS, this is the "primary"

	-- Summarize ED visits to member level
	insert into #summary
		(MEM_SRCKEY
		,ED_CareNeeded_NotPreventable
		,ED_CareNeeded_Prevent_Avoidable
		,Emergent_PC_Treatable
		,Non_Emergent
		,Alcohol
		,Drug
		,Injury
		,Psych
		,Unclassified
		,EdVisCount)
	select MEM_SRCKEY
		,round(sum(ED_CareNeeded_NotPreventable),4)
		,round(sum(ED_CareNeeded_Prevent_Avoidable),4)
		,round(sum(Emergent_PC_Treatable),4)
		,round(sum(Non_Emergent),4)
		,round(sum(Alcohol),4)
		,round(sum(Drug),4)
		,round(sum(Injury),4)
		,round(sum(Psych),4)
		,round(sum(Unclassified),4)
		,count(*)
	from #nyu
	group by MEM_SRCKEY


	/*********************************************************************************************************
	Begin Insight Return data for ETL load INTO stage.INSIGHT_RESULTS
	*********************************************************************************************************/
	
	/*********************************************************************************************
	NYU ED Algorithm - ED Care Needed Not Preventable/Avoidable
	*********************************************************************************************/
	/***********************************************************
	NYU ED Algorithm - ED Care Needed Not Preventable/Avoidable - by Member
	***********************************************************/

	select
		222 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]		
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
		,ED_CareNeeded_NotPreventable as [RESULT_NUM]	
		,EdVisCount as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #summary

	/***********************************************************
	End NYU ED Algorithm - ED Care Needed Not Preventable/Avoidable - by Member
	***********************************************************/
	/*********************************************************************************************
	End NYU ED Algorithm - ED Care Needed Not Preventable/Avoidable
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	NYU ED Algorithm - ED Care Needed Preventable/Avoidable
	*********************************************************************************************/
	/***********************************************************
	NYU ED Algorithm - ED Care Needed Preventable/Avoidable - by Member
	***********************************************************/

	select
		223 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]		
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
		,ED_CareNeeded_Prevent_Avoidable as [RESULT_NUM]	
		,EdVisCount as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #summary

	/***********************************************************
	End NYU ED Algorithm - ED Care Needed Preventable/Avoidable - by Member
	***********************************************************/
	/*********************************************************************************************
	End NYU ED Algorithm - ED Care Needed Preventable/Avoidable
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	NYU ED Algorithm - Emergent Primary Care Treatable
	*********************************************************************************************/
	/***********************************************************
	NYU ED Algorithm - Emergent Primary Care Treatable - by Member
	***********************************************************/

	select
		224 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]		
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
		,Emergent_PC_Treatable as [RESULT_NUM]	
		,EdVisCount as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #summary

	/***********************************************************
	End NYU ED Algorithm - Emergent Primary Care Treatable - by Member
	***********************************************************/
	/*********************************************************************************************
	End NYU ED Algorithm - Emergent Primary Care Treatable
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	NYU ED Algorithm - Non-Emergent
	*********************************************************************************************/
	/***********************************************************
	NYU ED Algorithm - Non-Emergent - by Member
	***********************************************************/

	select
		225 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]		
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
		,Non_Emergent as [RESULT_NUM]	
		,EdVisCount as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #summary

	/***********************************************************
	End NYU ED Algorithm - Non-Emergent - by Member
	***********************************************************/
	/*********************************************************************************************
	End NYU ED Algorithm - Non-Emergent
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	NYU ED Algorithm - Alcohol
	*********************************************************************************************/
	/***********************************************************
	NYU ED Algorithm - Alcohol - by Member
	***********************************************************/

	select
		226 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]		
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
		,Alcohol as [RESULT_NUM]	
		,EdVisCount as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #summary

	/***********************************************************
	End NYU ED Algorithm - Alcohol - by Member
	***********************************************************/
	/*********************************************************************************************
	End NYU ED Algorithm - Alcohol
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	NYU ED Algorithm - Drug
	*********************************************************************************************/
	/***********************************************************
	NYU ED Algorithm - Drug - by Member
	***********************************************************/

	select
		227 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]		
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
		,Drug as [RESULT_NUM]	
		,EdVisCount as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #summary

	/***********************************************************
	End NYU ED Algorithm - Drug - by Member
	***********************************************************/
	/*********************************************************************************************
	End NYU ED Algorithm - Drug
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	NYU ED Algorithm - Injury
	*********************************************************************************************/
	/***********************************************************
	NYU ED Algorithm - Injury - by Member
	***********************************************************/

	select
		228 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]		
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
		,Injury as [RESULT_NUM]	
		,EdVisCount as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #summary

	/***********************************************************
	End NYU ED Algorithm - Injury - by Member
	***********************************************************/
	/*********************************************************************************************
	End NYU ED Algorithm - Injury
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	NYU ED Algorithm - Psych
	*********************************************************************************************/
	/***********************************************************
	NYU ED Algorithm - Psych - by Member
	***********************************************************/

	select
		229 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]		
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
		,Psych as [RESULT_NUM]	
		,EdVisCount as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #summary

	/***********************************************************
	End NYU ED Algorithm - Psych - by Member
	***********************************************************/
	/*********************************************************************************************
	End NYU ED Algorithm - Psych
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	NYU ED Algorithm - Unclassified
	*********************************************************************************************/
	/***********************************************************
	NYU ED Algorithm - Unclassified - by Member
	***********************************************************/

	select
		230 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]		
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
		,Unclassified as [RESULT_NUM]	
		,EdVisCount as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #summary

	/***********************************************************
	End NYU ED Algorithm - Unclassified - by Member
	***********************************************************/
	/*********************************************************************************************
	End NYU ED Algorithm - Unclassified
	*********************************************************************************************/


	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/

	drop table if exists #nyu
	drop table if exists #summary


END
GO

 IF OBJECT_ID('dbo.spInsightPGNYUEDAlgorithm') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGNYUEDAlgorithm >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGNYUEDAlgorithm >>>'
GO
