USE HPXR
GO

IF EXISTS (SELECT * FROM sys.objects WHERE type = 'V' AND name = 'vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_MEMBERS')
DROP VIEW dbo.vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_MEMBERS
GO
-- SELECT * FROM dbo.vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_MEMBERS
CREATE VIEW dbo.vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_MEMBERS
AS

/******************************************************************

View: dbo.vwRPT_ASO_STOP_LOSS_SINGLE_SOURCE_MEMBERS
Created On: 10/21/2016
Created By: Kelsang Milob

Purpose: View of RPT_ASO_STOP_LOSS_SINGLE_SOURCE_MEMBERS applying PHI security

Revisions:
-- -------------------------------------------------
Date			Revised By			Revision
-----------------------------------------------

******************************************************************/

SELECT [POLICY_ID]
      ,[GROUP_ID]
      ,[GROUP_NAME]
	 ,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FIRST_NAME
			WHEN GROUP_ID = 'G0020040' THEN '***phi***'
			ELSE [MEMBER_ID]
		END as [MEMBER_ID]
	 ,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FIRST_NAME
			WHEN GROUP_ID = 'G0020040' THEN '***phi***'
			ELSE [LAST_NAME]
		END as [LAST_NAME]
	 ,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FIRST_NAME
			WHEN GROUP_ID = 'G0020040' THEN '***phi***'
			ELSE [FIRST_NAME]
		END as FIRST_NAME
      ,[RELATION]
      ,[TERMS]
      ,[PRODUCTS]
      ,[BEGIN_INCURRED]
      ,[END_INCURRED]
      ,[BEGIN_PAID]
      ,[END_PAID]
      ,[STOP_LOSS_AMOUNT]
      ,[MEDICAL_RX_PAID_AMOUNT]
      ,[ADMIN_FEES]
      ,[OUTSTANDING_REFUNDS_IN_THIS_PAID_PERIOD]
      ,[OUTSTANDING_REFUNDS_FROM_PREVIOUS_PAID_PERIODS]
      ,[REFUNDS_RECEIVED_IN_THIS_PAID_PERIOD]
      ,[PAID_AMOUNT_OVER_SPEC]
      ,[BLANK]
      ,[RECENT_PAID_AMOUNT1]
      ,[RECENT_PAID_AMOUNT2]
      ,[RECENT_PAID_AMOUNT3]
      ,[TOTAL_RECENT_PAID_AMOUNT]
      ,[REFRESH_DATE]
  FROM [HPXR].[dbo].[RPT_ASO_STOP_LOSS_SINGLE_SOURCE_MEMBERS]