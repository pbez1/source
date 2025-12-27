
--====================================================================
-- Script: CCS2015_ClaimFact_Table_Modifications.sql
-- Develop Date: 2/21/2013
-- Developer: Jody Pilsworth
-- 
-- Change Log:
-- Date			Developer	Description
-------------------------------------------------------------
-- 02/21/2013	JEP			Created; Adding Facets CDCB.CDCB_ADJ_AMT to HPXR CLAIM_FACT
-- 02/22/2013	JEP			Added Update segments
-- 02/26/2013	JEP			Amended Update segments to account for null comparisons
-- 
--====================================================================


USE HPXR
GO

-- Mapping:
--CMC_CDCB_LI_COB.CDCB_ADJ_AMT      >>>         CLAIM_FACT.COB_CHG_AMT / ADJ_COB_CHG_AMT
--CMC_CDDC_DNLI_COB. CDDC_ADJ_AMT   >>>         CLAIM_FACT.COB_CHG_AMT / ADJ_COB_CHG_AMT


-- Adding New Fields
ALTER TABLE dbo.CLAIM_FACT
ADD 
	COB_CHG_AMT money NULL
	,ADJ_COB_CHG_AMT money NULL
GO

-- Updating for Dental
SELECT 'Dental COB Adjustment Update Started = ' + CONVERT(varchar(50),GetDate())
GO
UPDATE CF
SET COB_CHG_AMT = CDDC_ADJ_AMT
	,ADJ_COB_CHG_AMT = CDDC_ADJ_AMT
FROM HPXR.dbo.CLAIM_FACT AS CF
	Inner Join FACETS.dbo.CMC_CDDC_DNLI_COB AS CDDC 
		ON CF.CLAIM_ID = CDDC.CLCL_ID
			AND CF.CLAIM_NUM = CDDC.CDDL_SEQ_NO
GO
SELECT 'Dental COB Adjustment Update Completed = ' + CONVERT(varchar(50),GetDate())
GO

-- Updating for Medical
SELECT 'Medical COB Adjustment Update Started = ' + CONVERT(varchar(50),GetDate())
GO
UPDATE CF
SET COB_CHG_AMT = CDCB_ADJ_AMT
	,ADJ_COB_CHG_AMT = CDCB_ADJ_AMT
FROM HPXR.dbo.CLAIM_FACT AS CF
	Inner Join FACETS.dbo.CMC_CDCB_LI_COB AS CDCB 
		ON CF.CLAIM_ID = CDCB.CLCL_ID
			AND CF.CLAIM_NUM = CDCB.CDML_SEQ_NO
GO
SELECT 'Medical COB Adjustment Update Completed = ' + CONVERT(varchar(50),GetDate())
GO

-- =================================================

-- Fixing Dental COB Amount Assignment:

-- Updating for Dental
SELECT 'Dental COB Amount Update Started = ' + CONVERT(varchar(50),GetDate())
GO
UPDATE CF
SET COB_AMT = CDDC_COB_AMT
	,ADJ_COB_AMT = CDDC_COB_AMT
FROM HPXR.dbo.CLAIM_FACT AS CF
	Inner Join FACETS.dbo.CMC_CDDC_DNLI_COB AS CDDC 
		ON CF.CLAIM_ID = CDDC.CLCL_ID
			AND CF.CLAIM_NUM = CDDC.CDDL_SEQ_NO
WHERE 	
	CF.COB_AMT <> CDDC.CDDC_COB_AMT 
	OR (CF.COB_AMT IS NULL AND CDDC.CDDC_COB_AMT IS NOT NULL) 
GO
SELECT 'Dental COB Amount Update Completed = ' + CONVERT(varchar(50),GetDate())
GO

-- Fixing Medical COB Amount Assignment:
-- Updating for Medical
SELECT 'Medical COB Amount Update Started = ' + CONVERT(varchar(50),GetDate())
GO
UPDATE CF
SET COB_AMT = CDCB_COB_AMT
	,ADJ_COB_AMT = CDCB_COB_AMT
FROM HPXR.dbo.CLAIM_FACT AS CF
	Inner Join FACETS.dbo.CMC_CDCB_LI_COB AS CDCB 
		ON CF.CLAIM_ID = CDCB.CLCL_ID
			AND CF.CLAIM_NUM = CDCB.CDML_SEQ_NO
WHERE 
	CF.COB_AMT <> CDCB.CDCB_COB_AMT
	OR (CF.COB_AMT IS NULL AND CDCB.CDCB_COB_AMT IS NOT NULL) 
GO
SELECT 'Medical COB Amount Update Completed = ' + CONVERT(varchar(50),GetDate())
GO


-- =================================================

-- Testing 

--Medical:  Select * From FACETS.dbo.CMC_CLCL_CLAIM
--Dental:  Select * From FACETS.dbo.CMC_CDCB_LI_COB
--Select CLCL.CLCL_ID,CLCB.*
--From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
--	Inner Join FACETS.dbo.CMCV_CLCB_BASE AS CLCB ON CLCL.CLCL_ID = CLCB.CLCL_ID
--Where CLCB.CLCB_COB_AMT <> 0

-- Checking Medical Updates
--Select CF.CLAIM_ID,CF.CLAIM_NUM,CF.COB_AMT,CF.COB_CHG_AMT,CDCB.CDCB_COB_AMT,CDCB.CDCB_ADJ_AMT
--FROM HPXR.dbo.CLAIM_FACT AS CF
--	Inner Join FACETS.dbo.CMC_CDCB_LI_COB AS CDCB 
--		ON CF.CLAIM_ID = CDCB.CLCL_ID
--			AND CF.CLAIM_NUM = CDCB.CDML_SEQ_NO
--WHERE CF.COB_AMT <> CDCB.CDCB_COB_AMT OR CF.COB_CHG_AMT <> CDCB.CDCB_ADJ_AMT
-- Checking Dental Updates
--Select CF.CLAIM_ID,CF.CLAIM_NUM,CF.COB_AMT,CF.COB_CHG_AMT,CDDC.CDDC_COB_AMT,CDDC.CDDC_ADJ_AMT
--FROM HPXR.dbo.CLAIM_FACT AS CF
--	Inner Join FACETS.dbo.CMC_CDDC_DNLI_COB AS CDDC 
--		ON CF.CLAIM_ID = CDDC.CLCL_ID
--			AND CF.CLAIM_NUM = CDDC.CDDL_SEQ_NO
--WHERE CF.COB_AMT <> CDDC.CDDC_COB_AMT OR CF.COB_CHG_AMT <> CDDC.CDDC_ADJ_AMT
