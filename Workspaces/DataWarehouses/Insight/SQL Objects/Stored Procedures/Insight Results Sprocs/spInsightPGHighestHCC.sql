USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGHighestHCC') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGHighestHCC
    IF OBJECT_ID('dbo.spInsightPGHighestHCC') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGHighestHCC >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE spInsightPGHighestHCC >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Kevin Stine
Create Date: 10/25/2018
Description: Pulls in the highest HCC for a member (if it exists) and the risk contribution percentages that the member has on their 
	verisk score.
Insight Process Group: HCC
Insight Names, Instances:
	Highest HCC - Highest HCC
		by Member
	Highest HCC - Risk Contribution Blood Disorder 
		by Member
	Highest HCC - Risk Contribution Cardiovascular 
		by Member
	Highest HCC - Risk Contribution Development Disability
		by Member
	Highest HCC - Risk Contribution Diabetes
		by Member
	Highest HCC - Risk Contribution Gastrointenstinal 
		by Member
	Highest HCC - Risk Contribution Hepatobiliary
		by Member
	Highest HCC - Risk Contribution Infections
		by Member
	Highest HCC - Risk Contribution Metabolic
		by Member
	Highest HCC - Risk Contribution Musculoskeletal
		by Member
	Highest HCC - Risk Contribution Neonates
		by Member
	Highest HCC - Risk Contribution Neoplasms
		by Member
	Highest HCC - Risk Contribution Neurological
		by Member
	Highest HCC - Risk Contribution Other Conditions
		by Member
	Highest HCC - Risk Contribution Pregnancy
		by Member
	Highest HCC - Risk Contribution Psychiatric
		by Member
	Highest HCC - Risk Contribution Respiratory
		by Member
	Highest HCC - Risk Contribution Substance Abuse
		by Member
	Highest HCC - Risk Contribution Trauma
		by Member
	Highest HCC - Risk Contribution Urinary System
		by Member
 
Change Log:
Date			User			Description of Change
10/29/2018		Kevin Stine		Created initial sproc

***********************************************************************************************************************************/

/* Test Script */
--exec dbo.spInsightPGHighestHCC '9/1/2018', '9/30/2018', '11/30/2018', 'Month'

CREATE PROCEDURE dbo.spInsightPGHighestHCC
	@incBeginDate datetime, 
	@incEndDate datetime,
	@pdEndDate datetime, 
	@periodCode varchar(25)
AS
BEGIN
	SET NOCOUNT ON;

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/* FOR TESTING 
	declare @incBeginDate datetime = '9/1/2018'
	declare @incEndDate datetime = '9/30/2018'
	declare @pdEndDate datetime = '11/30/2018'
	declare @periodCode varchar(25) = 'Month'
	*/

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	drop table if exists #activeMembers
	drop table if exists #activeHCC

	create table #activeMembers
		(MEM_KEY int primary key)

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	-- Members with medical coverage in date range
	insert into #activeMembers
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers	@incBeginDate, @incEndDate, 'M'	-- Medical Only

	select 
		md.MEM_SRCKEY, 
		hcc.highest_hcc,
		hcc.P_Cont_blood_disorder,
		hcc.P_Cont_Cardiovascular,
		hcc.P_Cont_Development_Disability, 
		hcc.P_Cont_Diabetes, 
		hcc.P_Cont_Gastrointestinal, 
		hcc.P_Cont_Hepatobiliary, 
		hcc.P_Cont_Infections,
		hcc.P_Cont_Metabolic, 
		hcc.P_Cont_Musculoskeletal, 
		hcc.P_Cont_Neonates, 
		hcc.P_Cont_Neoplasms, 
		hcc.P_Cont_Neurological, 
		hcc.P_Cont_Other_Conditions, 
		hcc.P_Cont_Pregnancy, 
		hcc.P_Cont_Psychiatric, 
		hcc.P_Cont_Respiratory, 
		hcc.P_Cont_Substance_Abuse, 
		hcc.P_Cont_Trauma, 
		hcc.P_Cont_Urinary_system
	--into #activeHCC
	from #activeMembers activeMem
		inner join HPXR.dbo.vwMEMBER_DIM md on activeMem.MEM_KEY = md.MEM_KEY
		inner join AUX_DATA.bi.Highest_HCC hcc on md.MEM_DERIVED_ID = left(hcc.member_no, 9) + '-' + right(hcc.member_no, 2)
	where 
		hcc.highest_hcc is not null
		and hcc.PAID_THROUGH = @pdEndDate

	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/
	
	/*********************************************************************************************
	Highest HCC
	*********************************************************************************************/

	/***********************************************************
	Highest HCC - Risk Contribution Blood Disorder
	***********************************************************/
	select 
		0 as INSIGHT_DEF_SYSID,
		0 as INSIGHT_INST_DEF_SYSID,
		0 as INSIGHT_DATA_SRC_SYSID,
		0 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		hcc.highest_hcc as RESULT_TEXT,
		null as RESULT_DATE,
		null as RESULT_NBR
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Blood Disorder
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Blood Disorder
	***********************************************************/
	select 
		0 as INSIGHT_DEF_SYSID,
		0 as INSIGHT_INST_DEF_SYSID,
		0 as INSIGHT_DATA_SRC_SYSID,
		0 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_blood_disorder
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Blood Disorder
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Cardiovascular
	***********************************************************/
	select 
		1 as INSIGHT_DEF_SYSID,
		1 as INSIGHT_INST_DEF_SYSID,
		1 as INSIGHT_DATA_SRC_SYSID,
		1 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Cardiovascular
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Cardiovascular
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Development Disability
	***********************************************************/
	select 
		2 as INSIGHT_DEF_SYSID,
		2 as INSIGHT_INST_DEF_SYSID,
		2 as INSIGHT_DATA_SRC_SYSID,
		2 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Development_Disability
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Development Disability
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Diabetes
	***********************************************************/
	select 
		3 as INSIGHT_DEF_SYSID,
		3 as INSIGHT_INST_DEF_SYSID,
		3 as INSIGHT_DATA_SRC_SYSID,
		3 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Diabetes
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Diabetes
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Gastrointestinal
	***********************************************************/
	select 
		4 as INSIGHT_DEF_SYSID,
		4 as INSIGHT_INST_DEF_SYSID,
		4 as INSIGHT_DATA_SRC_SYSID,
		4 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Gastrointestinal
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Gastrointestinal
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Hepatobiliary
	***********************************************************/
	select 
		5 as INSIGHT_DEF_SYSID,
		5 as INSIGHT_INST_DEF_SYSID,
		5 as INSIGHT_DATA_SRC_SYSID,
		5 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Hepatobiliary
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Hepatobiliary
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Infections
	***********************************************************/
	select 
		6 as INSIGHT_DEF_SYSID,
		6 as INSIGHT_INST_DEF_SYSID,
		6 as INSIGHT_DATA_SRC_SYSID,
		6 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Infections
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Infections
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Metabolic
	***********************************************************/
	select 
		7 as INSIGHT_DEF_SYSID,
		7 as INSIGHT_INST_DEF_SYSID,
		7 as INSIGHT_DATA_SRC_SYSID,
		7 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Metabolic
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Metabolic
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Musculoskeletal
	***********************************************************/
	select 
		8 as INSIGHT_DEF_SYSID,
		8 as INSIGHT_INST_DEF_SYSID,
		8 as INSIGHT_DATA_SRC_SYSID,
		8 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Musculoskeletal
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Musculoskeletal
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Neonates
	***********************************************************/
	select 
		9 as INSIGHT_DEF_SYSID,
		9 as INSIGHT_INST_DEF_SYSID,
		9 as INSIGHT_DATA_SRC_SYSID,
		9 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Neonates
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Neonates
	***********************************************************/
	
	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Neoplasms
	***********************************************************/
	select 
		10 as INSIGHT_DEF_SYSID,
		10 as INSIGHT_INST_DEF_SYSID,
		10 as INSIGHT_DATA_SRC_SYSID,
		10 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Neoplasms
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Neoplasms
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Neurological
	***********************************************************/
	select 
		11 as INSIGHT_DEF_SYSID,
		11 as INSIGHT_INST_DEF_SYSID,
		11 as INSIGHT_DATA_SRC_SYSID,
		11 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Neurological
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Neurological
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Other Conditions
	***********************************************************/
	select 
		12 as INSIGHT_DEF_SYSID,
		12 as INSIGHT_INST_DEF_SYSID,
		12 as INSIGHT_DATA_SRC_SYSID,
		12 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Other_Conditions
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Other Conditions
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Pregnancy
	***********************************************************/
	select 
		13 as INSIGHT_DEF_SYSID,
		13 as INSIGHT_INST_DEF_SYSID,
		13 as INSIGHT_DATA_SRC_SYSID,
		13 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Pregnancy
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Pregnancy
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Psychiatric
	***********************************************************/
	select 
		14 as INSIGHT_DEF_SYSID,
		14 as INSIGHT_INST_DEF_SYSID,
		14 as INSIGHT_DATA_SRC_SYSID,
		14 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Psychiatric
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Psychiatric
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Respiratory
	***********************************************************/
	select 
		15 as INSIGHT_DEF_SYSID,
		15 as INSIGHT_INST_DEF_SYSID,
		15 as INSIGHT_DATA_SRC_SYSID,
		15 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Respiratory
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Respiratory
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Substance Abuse
	***********************************************************/
	select 
		16 as INSIGHT_DEF_SYSID,
		16 as INSIGHT_INST_DEF_SYSID,
		16 as INSIGHT_DATA_SRC_SYSID,
		16 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Substance_Abuse
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Substance Abuse
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Trauma
	***********************************************************/
	select 
		17 as INSIGHT_DEF_SYSID,
		17 as INSIGHT_INST_DEF_SYSID,
		17 as INSIGHT_DATA_SRC_SYSID,
		17 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Trauma
	from #activeHCC hcc

	/***********************************************************
	END Highest HCC - Risk Contribution Trauma
	***********************************************************/

	UNION ALL

	/***********************************************************
	Highest HCC - Risk Contribution Urinary System
	***********************************************************/
	select 
		18 as INSIGHT_DEF_SYSID,
		18 as INSIGHT_INST_DEF_SYSID,
		18 as INSIGHT_DATA_SRC_SYSID,
		18 as INSIGHT_INTERMED_DATA_SRC_SYSID,
		convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
		null as PERIOD_CODE,
		@incBeginDate as [PERIOD_START_DATE],
		@incEndDate as [PERIOD_END_DATE],
		null as PERIOD_QLFR_DATE,
		null as PROV_ID,
		null as PROV_GRP_ID,
		isnull(hcc.MEM_SRCKEY,-1) as MEM_ID,
		null as PCP_ASS_PROV_ID,
		null as PCP_GRP_ASS_PROV_ID,
		null as PCP_ATT_PROV_ID,
		null as PCP_GRP_ATT_PROV_ID,
		null as PDP_ASS_PROV_ID,
		null as PDP_GRP_ASS_PROV_ID,
		null as PMHP_ASS_PROV_ID,
		null as PMHP_GRP_ASS_PROV_ID,
		null as PROD_ID,
		null as CLASS_PLAN_ID,
		null as GRP_ID,
		null as SUBGRP_ID,
		null as BUS_SEG_1,
		null as BUS_SEG_2,
		null as BUS_SEG_3,
		null as BUS_SEG_4,
		null as BUS_SEG_5,
		null as INSIGHT_SUB_CAT_1_VAL,
		null as INSIGHT_SUB_CAT_2_VAL,
		null as INSIGHT_SUB_CAT_3_VAL,
		null as INSIGHT_SUB_CAT_4_VAL,
		null as INSIGHT_SUB_CAT_5_VAL,
		null as RESULT_NUM,
		null as RESULT_DEN,
		null as RESULT_TEXT,
		null as RESULT_DATE,
		hcc.P_Cont_Urinary_system
	from #activeHCC hcc
		
	/***********************************************************
	END Highest HCC - Risk Contribution Urinary System
	***********************************************************/

	/*********************************************************************************************
	END Highest HCC
	*********************************************************************************************/
	/************************************************************************************************************************/

	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/

	drop table #activeHCC
	drop table #activeMembers

END
GO

IF OBJECT_ID('dbo.spInsightPGHighestHCC') IS NOT NULL
	PRINT '<<< CREATED PROCEDURE dbo.spInsightPGHighestHCC>>>'
	ELSE
		PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGHighestHCC>>>'
GO