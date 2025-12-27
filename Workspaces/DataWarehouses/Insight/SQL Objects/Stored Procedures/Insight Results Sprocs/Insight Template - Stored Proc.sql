USE [HPXR]
GO


--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPG<ProcessGroup>') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPG<ProcessGroup>
    IF OBJECT_ID('dbo.spInsightPG<ProcessGroup>') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPG<ProcessGroup> >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPG<ProcessGroup> >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/***********************************************************************************************************************************
Author:	<User Name>
Create Date: <Date>
Description: <Description>
Insight Process Group: <Insight Process Group>
Insight Names, Instances:
	<Insight Name 1>
		<Insight Instance 1>
		<Insight Instance 2>
		<Insight Instance ...>
	<Insight Name 2>
		<Insight Instance 1>
		<Insight Instance 2>
		<Insight Instance ...>
	<Insight Name ...>
		<Insight Instance ...>

Change Log:
Date		User			Description of Change
<Date>		<User>			<Description>

***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPG<ProcessGroup> Parms

CREATE PROCEDURE dbo.spInsightPG<ProcessGroup>
	--<Parms> --Should Include: Period Start and End Dates, Qualifier Date and Period Code
AS
BEGIN
	SET NOCOUNT ON;

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	
	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/
	
	/*********************************************************************************************
	<Insight Name>
	*********************************************************************************************/
	--Insert Insight Pre Insert Logic Here

	/***********************************************************
	<Insight Name> - <Insight Instance 1>
	***********************************************************/
	--Insert Insight Instance Insert Logic Here
	/*
	Result Format:
	Field Name							Data Type			NULL\NOT NULL			NOTES
	INSIGHT_DEF_SYSID					bigint				NOT NULL				Insight ID
	INSIGHT_INST_DEF_SYSID				bigint				NOT	NULL				Insight Instance ID
	INSIGHT_DATA_SRC_SYSID				bigint				NOT	NULL				Data Source ID - original data source
	INSIGHT_INTERMED_DATA_SRC_SYSID		bigint				NOT	NULL				Data Source ID - data queried from
	REPORT_YEARMO						int					NOT	NULL				Report YearMonth
	PERIOD_CODE							varchar(25)			NOT	NULL				Period Code - should be passed in as parameter
	PERIOD_START_DATE					datetime			NOT	NULL				Period Start Date - should be passed in as parameter
	PERIOD_END_DATE						datetime			NOT	NULL				Period End Date - should be passed in as parameter
	PERIOD_QLFR_DATE					datetime			NULL					Period Qualifier Date - should be passed in as parameter
	PROV_ID								varchar(20)			NULL					Provider ID (PRPR_ID\PROV_SRCKEY) - leave NULL if Provider Lvl = NA, set to -1 when Provider is Unknown
	PROV_GRP_ID							varchar(20)			NULL					Provider Group ID (PRPR_ID\PROV_SRCKEY) - leave NULL if Provider Lvl NA or if we want the ETL To populate (default), -1 if unknown
	MEM_ID								varchar(20)			NULL					Facets Member ID (MEME_CK\MEM_SRCKEY) - leave NULL if Member Lvl = NA, set to -1 when Member is Unknown
	PCP_ASS_PROV_ID						varchar(20)			NULL					Assigned PCP Provider ID (PRPR_ID\PROV_SRCKEY) - leave NULL if Provider Lvl NA or if we want the ETL To populate (default), -1 if unknown
	PCP_GRP_ASS_PROV_ID					varchar(20)			NULL					Assigned PCP Provider Group ID (PRPR_ID\PROV_SRCKEY) - leave NULL if Provider Lvl NA or if we want the ETL To populate (default), -1 if unknown
	PCP_ATT_PROV_ID						varchar(20)			NULL					Attributed PCP Provider ID (PRPR_ID\PROV_SRCKEY) - leave NULL if Provider Lvl NA or if we want the ETL To populate (default), -1 if unknown
	PCP_GRP_ATT_PROV_ID					varchar(20)			NULL					Attributed PCP Provider Group ID (PRPR_ID\PROV_SRCKEY) - leave NULL if Provider Lvl NA or if we want the ETL To populate (default), -1 if unknown
	PDP_ASS_PROV_ID						varchar(20)			NULL					Primary Dental Provider ID (PRPR_ID\PROV_SRCKEY) - leave NULL if Provider Lvl NA or if we want the ETL To populate (default), -1 if unknown
	PDP_GRP_ASS_PROV_ID					varchar(20)			NULL					Primary Dental Provider Group ID (PRPR_ID\PROV_SRCKEY) - leave NULL if ProviderLvl  NA or if we want the ETL To populate (default), -1 if unknown
	PMHP_ASS_PROV_ID					varchar(20)			NULL					Primary Mental Health Provider ID (PRPR_ID\PROV_SRCKEY) - leave NULL if Provider Lvl NA or if we want the ETL To populate (default), -1 if unknown
	PMHP_GRP_ASS_PROV_ID				varchar(20)			NULL					Primary Mental Health Provider Group ID (PRPR_ID\PROV_SRCKEY) - leave NULL if Provider Lvl NA or if we want the ETL To populate (default), -1 if unknown
	PROD_ID								varchar(8)			NULL					Product ID (PDPD_ID/PROD_ID) - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown.
	PROD_CAT_CD							varchar(1)			NULL					PROD_CAT_CD (CSPD_CAT)  - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown.
	CLASS_PLAN_ID						varchar(8)			NULL					Class Plan ID (CSPI_ID/CLASS_PLAN_ID) - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown.
	GRP_ID								varchar(20)			NULL					Member Group ID (GRP_ID) - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown. Must be populated when SUBGRP_ID is.
	SUBGRP_ID							varchar(20)			NULL					Member SubGroup ID (GRP_ID) - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown Must be populated when GRP_ID is.
	BUS_SEG_1							varchar(255)		NULL					Business Segment 1 - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown. BS 1-5 must all be populated if any are.
	BUS_SEG_2							varchar(255)		NULL					Business Segment 2 - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown. BS 1-5 must all be populated if any are.
	BUS_SEG_3							varchar(255)		NULL					Business Segment 3 - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown. BS 1-5 must all be populated if any are.
	BUS_SEG_4							varchar(255)		NULL					Business Segment 4 - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown. BS 1-5 must all be populated if any are.
	BUS_SEG_5							varchar(255)		NULL					Business Segment 5 - leave NULL if Member Lvl NA or if we want the ETL To populate (default), -1 if unknown. BS 1-5 must all be populated if any are.
	INSIGHT_SUB_CAT_1_VAL				varchar(255)		NULL					Insight Sub Category Level 1 Value
	INSIGHT_SUB_CAT_2_VAL				varchar(255)		NULL					Insight Sub Category Level 2 Value
	INSIGHT_SUB_CAT_3_VAL				varchar(255)		NULL					Insight Sub Category Level 3 Value
	INSIGHT_SUB_CAT_4_VAL				varchar(255)		NULL					Insight Sub Category Level 4 Value
	INSIGHT_SUB_CAT_5_VAL				varchar(255)		NULL					Insight Sub Category Level 5 Value
	RESULT_NUM							decimal(18,4)		NULL					Result Numerator Value - must be poulated when RESULT_DEN is.
	RESULT_DEN							decimal(18,4)		NULL					Result Denominator Value -must be poulated when RESULT_NUM is.
	RESULT_TEXT							varchar(100)		NULL					Result Text Value 
	RESULT_DATE							datetime			NULL					Result Date Value  
	RESULT_NBR							decimal(18,4)		NULL					Result Number Value 

	*/

	/***********************************************************
	END <Insight Name> - <Insight Instance 1>
	***********************************************************/

	/***********************************************************
	<Insight Name> - <Insight Instance 2>
	***********************************************************/
	--Insert Insight Instance Insert Logic Here

	/***********************************************************
	END <Insight Name> - <Insight Instance 2>
	***********************************************************/

	/***********************************************************
	<Insight Name> - <Insight Instance ...>
	***********************************************************/
	--Insert Insight Instance Insert Logic Here

	/***********************************************************
	END <Insight Name> - <Insight Instance ...>
	***********************************************************/

	/*********************************************************************************************
	END <Insight Name>
	*********************************************************************************************/
	/************************************************************************************************************************/

	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/
END
GO

 IF OBJECT_ID('dbo.spInsightPG<ProcessGroup>') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPG<ProcessGroup>>>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPG<ProcessGroup>>>>'
GO
