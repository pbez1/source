USE [HPXR]
GO

/****** Object:  View [dbo].[vwMIPI_INSIGHT_FACT_DAL_HS_MEMBER]    Script Date: 10/17/2018 12:45:16 PM ******/
DROP VIEW IF EXISTS [dbo].[vwMIPI_INSIGHT_FACT_DAL_HS_MEMBER]
GO

/****** Object:  View [dbo].[vwMIPI_INSIGHT_FACT_DAL_HS_MEMBER]    Script Date: 10/17/2018 12:45:16 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/*
Change Log:
Date			Developer			Change Notes
2019-03-11		James Hanson		Create New View for Tableau Hyper support
*/

--select top 1000 * from [vwMIPI_INSIGHT_FACT_DAL_HS_MEMBER]

CREATE VIEW [dbo].[vwMIPI_INSIGHT_FACT_DAL_HS_MEMBER] AS 
	select 
		[INSIGHT_FACT_DAL_MEMBER_PROFILE_MEMBER_KEY]
		,[REPORT_YEARMO]
		,[PERIOD_END_DT_KEY]
		,[MIN_PERIOD_QLFR_DT_KEY]
		,[MAX_PERIOD_QLFR_DT_KEY]
		,[INSIGHT_MEM_ATT_KEY]
		,[INSIGHT_PROV_ATT_KEY]
		,[PROV_KEY]
		,[PROV_GRP_PROV_KEY]
		,[SUPER_GRP_PROV_KEY]
		,[MEM_KEY]
		,[MED_PROD_KEY]
		,[PLAN_KEY]
		,[GRP_SUBGRP_KEY]
		,[BUS_SEG_SHORT_KEY]
		,[MEDICAID_KEY]
		,[PCP_ASGN_PROV_KEY]
		,[PCP_ASGN_GRP_PROV_KEY]
		,[PCP_ASGN_SUPER_GRP_PROV_KEY]
		,PCP_ASGN_IPA_PROV_KEY
		,[PCP_ATT_PROV_KEY]
		,[PCP_ATT_GRP_PROV_KEY]
		,[PCP_ATT_SUPER_GRP_PROV_KEY]
		,PCP_ATT_IPA_PROV_KEY
		,[PCP_FINAL_PROV_KEY]
		,[PCP_FINAL_GRP_PROV_KEY]
		,[PCP_FINAL_SUPER_GRP_PROV_KEY]
		,PCP_FINAL_IPA_PROV_KEY
		,[PDP_ASGN_PROV_KEY]
		,[PDP_ASGN_GRP_PROV_KEY]
		,[PDP_ASGN_SUPER_GRP_PROV_KEY]
		,PDP_ASGN_IPA_PROV_KEY
		,[PMHP_ASGN_PROV_KEY]
		,[PMHP_ASGN_GRP_PROV_KEY]
		,[PMHP_ASGN_SUPER_GRP_PROV_KEY]
		,PMHP_ASGN_IPA_PROV_KEY
		,[MAX_PRD_QLFR_DT_IND]
		,[IS_CURRENT_IND]

		,[Medical Member Month Exposure (Month)]
		,[Medical Member Month Exposure (12 Months)]
		,[PCP Visits - COB Claims Excluded (Month)]
		,[PCP Visits - COB Claims Excluded (3 Months)]
		,[PCP Visits - COB Claims Excluded (6 Months)]
		,[PCP Visits - COB Claims Excluded (12 Months)]
		
		,[PCP Group Visits - COB Claims Excluded (Month)]
		,[PCP Group Visits - COB Claims Excluded (3 Months)]
		,[PCP Group Visits - COB Claims Excluded (6 Months)]
		,[PCP Group Visits - COB Claims Excluded (12 Months)]
		,[Primary Care Visits - COB Claims Excluded (Month)]
		,[Primary Care Visits - COB Claims Excluded (12 Months)]
		,[Specialist Office Visits - COB Claims Excluded (12 Months)]
		,[Specialist Office Visits - COB Claims Excluded (6 Months)]
		,[Specialist Office Visits - COB Claims Excluded (3 Months)]
		,[Specialist Office Visits - COB Claims Excluded (Month)]
		,[Completed Specialist Office Visits - COB Claims Excluded (Month)]
		,[Wellness Visits - COB Claims Excluded (Month)]
		,[Wellness Visits - COB Claims Excluded (12 Months)]
		,[ED Visits - COB Claims Included (Month)]
		,[ED Visits - COB Claims Included (3 Months)]
		,[ED Visits - COB Claims Included (6 Months)]
		,[ED Visits - COB Claims Included (12 Months)]
		,[Completed ED Visits - COB Claims Included (Month)]
		,[IP Admits - COB Claims Excluded (Month)]
		,[IP Admits - COB Claims Excluded (3 Months)]
		,[IP Admits - COB Claims Excluded (6 Months)]
		,[IP Admits - COB Claims Excluded (12 Months)]
		,[Completed IP Admits - COB Claims Excluded (Month)]
	from HPXR.dbo.INSIGHT_FACT_DAL_MEMBER_PROFILE_MEMBER



