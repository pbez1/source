USE [HPXR]
GO

/****** Object:  View [dbo].[vwMIPI_INSIGHT_FACT_DAL_ONE_PAGE_MEMBER]    Script Date: 10/17/2018 12:45:16 PM ******/
DROP VIEW IF EXISTS [dbo].[vwMIPI_INSIGHT_FACT_DAL_ONE_PAGE_MEMBER]
GO

/****** Object:  View [dbo].[,[IK_]    Script Date: 10/17/2018 12:45:16 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/*
Change Log:
Date			Developer			Change Notes
2019-03-11		James Hanson		Create New View for Tableau Hyper support

*/

--select top 1000 * from [vwMIPI_INSIGHT_FACT_DAL_ONE_PAGE_MEMBER]

CREATE VIEW [dbo].[vwMIPI_INSIGHT_FACT_DAL_ONE_PAGE_MEMBER] AS 
	select 
		[INSIGHT_FACT_DAL_ONE_PAGE_MEMBER_KEY]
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
		--,[IFK_Medical Member Month Exposure (Month)]
		--,[IK_Medical Member Month Exposure (Month)]
		,[Medical Member Count - Any Day (Month)]
		--,[IFK_Medical Member Count - Any Day (Month)]
		--,[IK_Medical Member Count - Any Day (Month)]
		,[DxCG Risk Score 56 Modified (12 Months)] as [Modified Verisk Risk Score (Snapshot)]	--Override with new Risk Score to avoid having to make immediate changes to Tableau
		--,[IFK_Modified Verisk Risk Score (Snapshot)]
		--,[IK_Modified Verisk Risk Score (Snapshot)]
		,[DxCG Risk Score 56 (12 Months)] as [Verisk Risk Score (Snapshot)]	--Override with new Risk Score to avoid having to make immediate changes to Tableau
		--,[IFK_Verisk Risk Score (Snapshot)]
		--,[IK_Verisk Risk Score (Snapshot)]
		,[DxCG Risk Score 56 Stratification (12 Months)] as [Risk Stratification (Snapshot)]	--Override with new Risk Score to avoid having to make immediate changes to Tableau
		--,[IFK_Risk Stratification (Snapshot)]
		--,[IK_Risk Stratification (Snapshot)]
		,[Completed ED Visits - COB Claims Included (Month)]
		,[Completed ED Visits - COB Claims Included Projection (Month)]
		--,[IFK_Completed ED Visits - COB Claims Included (Month)]
		--,[IK_Completed ED Visits - COB Claims Included (Month)]
		,[Completed IP Admits - COB Claims Excluded (Month)]
		,[Completed IP Admits - COB Claims Excluded Projection (Month)]
		--,[IFK_Completed IP Admits - COB Claims Excluded (Month)]
		--,[IK_Completed IP Admits - COB Claims Excluded (Month)]
		,[Medical Completed Allowed Amount - COB Claims Excluded (Month)]
		--,[IFK_Medical Completed Allowed Amount - COB Claims Excluded (Month)]
		--,[IK_Medical Completed Allowed Amount - COB Claims Excluded (Month)]
		,[Rx + Medical Completed Allowed Amount - COB Claims Excluded (Month)]
		--,[IFK_Rx + Medical Completed Allowed Amount - COB Claims Excluded (Month)]
		--,[IK_Rx + Medical Completed Allowed Amount - COB Claims Excluded (Month)]
		,[Rx Allowed Amount (Month)]
		--,[IFK_Rx Allowed Amount (Month)]
		--,[IK_Rx Allowed Amount (Month)]
		,[Rx + Medical Completed Allowed + COB Paid Amount - COB Claims Included (Month)]
		--,[IFK_Rx + Medical Completed Allowed + COB Paid Amount - COB Claims Included (Month)]
		--,[IK_Rx + Medical Completed Allowed + COB Paid Amount - COB Claims Included (Month)]
		,[Completed IP Days - COB Claims Excluded (Month)]
		,[Completed IP Days - COB Claims Excluded Projection (Month)]
		--,[IFK_Completed IP Days - COB Claims Excluded (Month)]
		--,[IK_Completed IP Days - COB Claims Excluded (Month)]
		,[DxCG Risk Score 56 Modified (12 Months)]
		--,[IFK_DxCG Risk Score 56 Modified (12 Months)]
		--,[IK_DxCG Risk Score 56 Modified (12 Months)]
		,[DxCG Risk Score 56 (12 Months)]
		--,[IFK_DxCG Risk Score 56 (12 Months)]
		--,[IK_DxCG Risk Score 56 (12 Months)]
		,[DxCG Risk Score 56 Stratification (12 Months)]
		--,[IFK_DxCG Risk Score 56 Stratification (12 Months)]
		--,[IK_DxCG Risk Score 56 Stratification (12 Months)]
		,[Completed Behavioral Health Visits - COB Claims Excluded (Month)]
		--,[IFK_Completed Behavioral Health Visits - COB Claims Excluded (Month)]
		--,[IK_Completed Behavioral Health Visits - COB Claims Excluded (Month)]
		,[Completed Behavioral Health Visits - COB Claims Included (Month)]
		--,[IFK_Completed Behavioral Health Visits - COB Claims Included (Month)]
		--,[IK_Completed Behavioral Health Visits - COB Claims Included (Month)]
		,[Completed Specialist Office Visits - COB Claims Excluded (Month)]
		--,[IFK_Completed Specialist Office Visits - COB Claims Excluded (Month)]
		--,[IK_Completed Specialist Office Visits - COB Claims Excluded (Month)]
		,[Completed Specialist Office Visits - COB Claims Included (Month)]
		--,[IFK_Completed Specialist Office Visits - COB Claims Included (Month)]
		--,[IK_Completed Specialist Office Visits - COB Claims Included (Month)]
		,[Dental Visits - COB Claims Excluded (Month)]
		--,[IFK_Dental Visits - COB Claims Excluded (Month)]
		--,[IK_Dental Visits - COB Claims Excluded (Month)]
	from HPXR.dbo.INSIGHT_FACT_DAL_ONE_PAGE_MEMBER



