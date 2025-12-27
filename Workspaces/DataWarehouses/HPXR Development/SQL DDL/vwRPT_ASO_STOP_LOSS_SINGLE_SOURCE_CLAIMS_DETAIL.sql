USE HPXR
GO

IF EXISTS (SELECT * FROM sys.objects WHERE type = 'V' AND name = 'vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_CLAIMS_DETAIL')
DROP VIEW dbo.vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_CLAIMS_DETAIL
GO
-- SELECT * FROM dbo.vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_CLAIMS_DETAIL
CREATE VIEW dbo.vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_CLAIMS_DETAIL
AS

/******************************************************************

View: dbo.vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_CLAIMS_DETAIL
Created On: 10/21/2016
Created By: Kelsang Milob

Purpose: View of RPT_ASO_STOP_LOSS_SINGLE_SOURCE_CLAIMS_DETAIL applying PHI security

Revisions:
-- -------------------------------------------------
Date			Revised By			Revision
-----------------------------------------------

******************************************************************/
SELECT 
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FIRST_NAME
			WHEN [GRP_ID] = 'G0020040' THEN '***phi***'
			ELSE [MEM_DERIVED_ID]
		END AS [MEM_DERIVED_ID]
	 ,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FIRST_NAME
			WHEN [GRP_ID]  = 'G0020040' THEN '***phi***'
			ELSE [LAST_NAME]
		END as [LAST_NAME]
	 ,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FIRST_NAME
			WHEN [GRP_ID] = 'G0020040' THEN '***phi***'
			ELSE [FIRST_NAME]
		END as FIRST_NAME
      ,[POLICY_NUM]
      ,[GRP_ID]
      ,[GRP_SUBGRP_KEY]
      ,[CLAIM_ID]
      ,[CLAIM_NUM]
      ,[HDR_IND]
      ,[STS_CD]
      ,[SERV_FROM_DT_KEY]
      ,[SERV_TO_DT_KEY]
      ,[RCVD_DT_KEY]
      ,[PD_DT_KEY]
      ,[PROV_NAME]
      ,[IN_OUT_NTWK_CD]
      ,[DIAG_CD]
      ,[DIAG_CD_DESC]
      ,[PROC_CD_REV_CD]
      ,[PROC_REV_DESC]
      ,[POS_CD]
      ,[POS_DESC]
      ,[MAJOR_SRVC_CAT_DESC]
      ,[MINOR_SRVC_CAT_DESC]
      ,[ADJ_CLAIM_CHRGD_AMT]
      ,[ADJ_CLAIM_ALWD_AMT]
      ,[ADJ_CLAIM_PD_AMT]
      ,[CHK_NUM]
      ,[REISSUE_DT]
      ,[CHK_CUR_STS_DESC]
      ,[PAYEE_TYPE]
      ,[PAYEE_NAME]
      ,[FUND_ID]
      ,[CAP_AMT]
      ,[CAP_ADJ]
      ,[REFUND_USE_DT]
      ,[REFUND_AMT]
      ,[OUTSTANDING_AMT]
      ,[PAID_THRU_DATE]
      ,[REFRESH_DATE]
  FROM [HPXR].[dbo].[RPT_ASO_STOP_LOSS_SINGLE_SOURCE_CLAIMS_DETAIL]