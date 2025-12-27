
-- Claim_Fact COB Modifications:
-- =============================

--New Adjustment Fields:
--ADJ_COB_AMT

-- Claim_Fact Field Additions
-- ==========================
Alter Table HPXR.dbo.CLAIM_FACT
Add ADJ_COB_AMT money null
GO


-- Updates to Claim_Fact Fields
-- =============================

-- Set to Zero
Update HPXR.dbo.CLAIM_FACT
Set COB_AMT = 0,
	ADJ_COB_AMT = 0
GO

-- Set to Facets CDCB values where exist
Update HPXR.dbo.CLAIM_FACT
Set COB_AMT = F.CDCB_COB_AMT,
	ADJ_COB_AMT = F.CDCB_COB_AMT
--Select CF.CLAIM_ID,CF.CLAIM_NUM,CF.COB_AMT,F.CDCB_COB_AMT
From HPXR.dbo.CLAIM_FACT AS CF
	Inner Join FACETS.dbo.CMC_CDCB_LI_COB AS F ON CF.CLAIM_ID = F.CLCL_ID AND CF.CLAIM_NUM = F.CDML_SEQ_NO AND F.CDCB_COB_AMT > 0.00
GO


-- Creating table to compare pre/post; 
-- Can delete after initial testing
-- ==================================

Select 
	CLAIM_ID
	,CLAIM_NUM
	,CLAIM_KEY
	,ADJ_PD_DT_KEY
	,ADJ_CLAIM_ALWD_AMT
	,ADJ_CLAIM_CHRGD_AMT
	,ADJ_CLAIM_COIN_AMT
	,ADJ_CLAIM_COPAY_AMT
	,ADJ_CLAIM_DSALWD_AMT
	,ADJ_CLAIM_PD_AMT
	,ADJ_CNSDR_CHRG_AMT
	,ADJ_DED_AMT
	,ADJ_DISC_AMT
	,ADJ_PAT_PD_AMT
	,ADJ_PROV_PD_AMT
	,ADJ_RSK_WTHD_AMT
	,ADJ_UNITS_OF_SERV_NUM
	,ADJ_ALWD_UNITS_OF_SERV_NUM
	,ADJ_PAT_TOT_LIAB_AMT
	,ADJ_PAT_LIAB_DSALWD_AMT
	,ADJ_ORIG_CLAIM_PD_AMT
	,ADJ_COB_AMT
Into 
	HPXR.dbo.ZZ_CLAIM_FACT_ADJ_TEST
From 
	HPXR.dbo.CLAIM_FACT AS CF
		Inner Join
			(
			  Select Distinct CLAIM_ID AS ADJ_CLAIM_ID
			  From
			  	(
			  	-- Adjusted To CLAIM_ID
				Select Distinct CORRECTED_CLAIM_ID AS CLAIM_ID From HPXR.dbo.CLAIM_FACT Where CORRECTED_CLAIM_ID <> ''
				Union
				--Adjusted From CLAIM_ID
				Select Distinct ADJSTD_CLAIM_ID AS CLAIM_ID From HPXR.dbo.CLAIM_FACT Where ADJSTD_CLAIM_ID <> ''
				Union 
				-- Created From ID
				Select Distinct CREATED_FROM_CLAIM_ID AS CLAIM_ID From HPXR.dbo.CLAIM_FACT Where CREATED_FROM_CLAIM_ID <> ''
				) AS A 
			) AS ADJ
			ON ADJ.ADJ_CLAIM_ID = CF.CLAIM_ID
GO

