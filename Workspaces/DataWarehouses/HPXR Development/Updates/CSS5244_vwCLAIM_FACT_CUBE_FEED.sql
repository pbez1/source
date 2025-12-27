USE [HPXR]
GO

IF EXISTS(SELECT * FROM sys.views
WHERE name = 'vwCLAIM_FACT_CUBE_FEED' AND
schema_id = SCHEMA_ID('dbo'))
DROP VIEW dbo.vwCLAIM_FACT_CUBE_FEED
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[vwCLAIM_FACT_CUBE_FEED]
AS
/******************************************************************************************************
Created by: Carol Rucker
Created on: 12/15/2015
Purpose:	View to feed the Enterprise Cube that filters for the 
			required SERV_FROM_DT_KEY and adds the keys used in the cube.
Edits:
*******************************************************************************************************
02/19/2016 car: Changed view to use new CLAIM_FACT_KEY that was added to the CLAIM_FACT table.
*******************************************************************************************************/

SELECT 
	   cf.[CLAIM_ID]
      ,cf.[CLAIM_NUM]
	  ,cf.[CLAIM_FACT_KEY]
	  --- Keeping the column name so there are fewer edits
	  --- needed in the cube
	  ,CLAIM_ID_CLAIM_NUM_INT = cf.[CLAIM_FACT_KEY] 
	  ,CLAIM_ID_CLAIM_KEY_INT = CAST(HASHBYTES('SHA1', CONVERT (varchar,cf.CLAIM_ID) + CONVERT (varchar,cf.CLAIM_KEY)) AS BIGINT)
      ,cf.[MEM_KEY]
      ,cf.[SUB_KEY]
      ,cf.[GRP_SUBGRP_KEY]
      ,cf.[PROD_KEY]
      ,cf.[DIAG_KEY]
      ,cf.[PROC_KEY]
      ,cf.[SERV_FROM_DT_KEY]
      ,cf.[SERV_TO_DT_KEY] 
      ,cf.[PD_DT_KEY]
      ,cf.[LO_SERV_DT_KEY]
      ,cf.[HI_SERV_DT_KEY]
      ,cf.[RCVD_DT_KEY]
      ,cf.[LST_ACTN_DT_KEY]
      ,cf.[INPUT_DT_KEY]
      ,cf.[STS_DT_KEY]
      ,cf.[CLEAN_CLAIM_DT_KEY]
      ,cf.[ADJST_DT_KEY]
      ,cf.[FST_01_STS_DT_KEY]
      ,cf.[LATST_WORKFLOW_DT_KEY]
      ,cf.[ACCIDENT_DT_KEY]
      ,cf.[PROCESSED_DT_KEY]
      ,cf.[CLAIM_KEY]
      ,cf.[PAYEE_PROV_KEY]
      ,cf.[SERV_PROV_KEY]
      ,cf.[PCP_PROV_KEY]
      ,cf.[REF_PROV_KEY]
      ,cf.[SERV_KEY]
      ,cf.[PLAN_KEY]
      ,cf.[HOSPITAL_KEY]
      ,cf.[CLASS_KEY]
      ,cf.[REV_KEY]
      ,cf.[LOB_KEY]
      ,cf.[CLAIM_IND_KEY]
      ,cf.[CLAIM_LINE_KEY]
      ,cf.[DRUG_KEY]
      ,cf.[DRG_KEY]
      ,cf.[TRADG_PARTNR_KEY]
      ,cf.[USER_KEY]
      ,cf.[PRICING_KEY]
      ,cf.[SRVC_CAT_KEY]
      ,cf.[CLAIM_CNT]
      ,cf.[HDR_IND]
      ,cf.[PAT_PD_AMT]
      ,cf.[PROV_PD_AMT]
      ,cf.[CORRECTED_CLAIM_ID]
      ,cf.[ADJSTD_CLAIM_ID]
      ,cf.[CREATED_FROM_CLAIM_ID]
      ,cf.[DED_AMT]
      ,cf.[PROV_NTWK_ID]
      ,cf.[MICRFLM_ID]
      ,cf.[CLAIM_PD_AMT]
      ,cf.[CLAIM_COPAY_AMT]
      ,cf.[CLAIM_COIN_AMT]
      ,cf.[CLAIM_CHRGD_AMT]
      ,cf.[HDR_COB_AMT]
      ,cf.[HDR_LOS_DAYS_NUM]
      ,cf.[HDR_TOT_CHRGD_AMT]
      ,cf.[HDR_TOT_PAYBL_AMT]
      ,cf.[CLAIM_BAT_ID]
      ,cf.[COB_AMT]
      ,cf.[CNSDR_CHRG_AMT]
      ,cf.[DISC_AMT]
      ,cf.[RSK_WTHD_AMT]
      ,cf.[SPLS_DISC_AMT]
      ,cf.[PROV_ADDR_TYPE_CD]
      ,cf.[PAT_ACCT_NUM]
      ,cf.[OTH_INS_PD_AMT]
      ,cf.[ALWD_UNITS_OF_SERV_NUM]
      ,cf.[UNITS_OF_SERV_NUM]
      ,cf.[CLAIM_DSALWD_AMT]
      ,cf.[CLAIM_ALWD_AMT]
      ,cf.[RISK_POOL_ID]
      ,cf.[EDI_REF_NUM]
      ,cf.[EOB_OTH_ADDR_COUNT]
      ,cf.[ADMIN_FEE_AMT]
      ,cf.[ADJ_PD_DT_KEY]
      ,cf.[ADJ_CLAIM_ALWD_AMT]
      ,cf.[ADJ_CLAIM_CHRGD_AMT]
      ,cf.[ADJ_CLAIM_COIN_AMT]
      ,cf.[ADJ_CLAIM_COPAY_AMT]
      ,cf.[ADJ_CLAIM_DSALWD_AMT]
      ,cf.[ADJ_CLAIM_PD_AMT]
      ,cf.[ADJ_CNSDR_CHRG_AMT]
      ,cf.[ADJ_DED_AMT]
      ,cf.[ADJ_DISC_AMT]
      ,cf.[ADJ_PAT_PD_AMT]
      ,cf.[ADJ_PROV_PD_AMT]
      ,cf.[ADJ_RSK_WTHD_AMT]
      ,cf.[ADJ_UNITS_OF_SERV_NUM]
      ,cf.[INS_AUDIT_KEY]
      ,cf.[UPD_AUDIT_KEY]
      ,cf.[ADJ_ALWD_UNITS_OF_SERV_NUM]
      ,cf.[PAT_TOT_LIAB_AMT]
      ,cf.[PAT_LIAB_DSALWD_AMT]
      ,cf.[ADJ_PAT_TOT_LIAB_AMT]
      ,cf.[ADJ_PAT_LIAB_DSALWD_AMT]
      ,cf.[RXCLAIMLINE_KEY]
      ,cf.[ORIG_CLAIM_PD_AMT]
      ,cf.[ADJ_ORIG_CLAIM_PD_AMT]
      ,cf.[ADJ_COB_AMT]
      ,cf.[ORIG_SRVC_CAT_KEY]
      ,cf.[COB_CHG_AMT]
      ,cf.[ADJ_COB_CHG_AMT]
      ,cf.[ORIG_RSK_WTHD_AMT]
      ,cf.[ADJ_ORIG_RSK_WTHD_AMT]
      ,cf.[BUS_SEG_KEY]
      ,cf.[MEDICAID_KEY]
	  ,Incurred_DT_KEY = cf.[SERV_FROM_DT_KEY]
	  ,PaidCurrDate = 
                  CASE WHEN cf.PD_DT_KEY = 0 
				  THEN CONVERT(varchar(8), getdate(), 112) 
				  WHEN cf.PD_DT_KEY = 17530101 
				  THEN CONVERT(varchar(8), getdate(), 112) 
                  ELSE cf.PD_DT_KEY END 
	  ,CLAIM_ID_10 = LEFT(cf.CLAIM_ID, 10)
  FROM [HPXR].[dbo].[CLAIM_FACT] cf WITH (NOLOCK)
  WHERE cf.[SERV_FROM_DT_KEY] >= 20090101


GO


