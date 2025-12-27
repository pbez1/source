
USE HPXR 
GO

-- Adding Facets.PRPR.PRPR_CL_EFT_IND to PROVIDER_DIM
-- ==================================================

Alter Table dbo.PROVIDER_DIM
Add CLAIM_EFT_CD varchar(10) NULL
GO
Alter Table dbo.PROVIDER_DIM
Add CLAIM_EFT_DESC varchar(100) NULL
GO

-- Updating New Field
-- =====================

Update dbo.PROVIDER_DIM
Set CLAIM_EFT_CD = PRPR.PRPR_CL_EFT_IND,
	CLAIM_EFT_DESC = C.CODE_DESC
From 
	dbo.PROVIDER_DIM AS PD
	  Inner Join FACETS.dbo.CMC_PRPR_PROV AS PRPR
		ON PD.PROV_SRCKEY = PRPR.PRPR_ID
	  Left Join dbo.CODE_MGT AS C
		ON PRPR.PRPR_CL_EFT_IND = C.CODE_VALUE
			AND C.CODE_TYPE = 'CMC_PRPR_PROV'
			AND C.CODE_CATEGORY = 'PRPR_CL_EFT_IND'
GO
Update dbo.PROVIDER_DIM
Set CLAIM_EFT_DESC = 'None'
Where CLAIM_EFT_CD = '' OR CLAIM_EFT_CD IS NULL
GO

-- Testing Breakout:
-- =====================

Print ''
Print 'HPXR Code_Mgt Code and Descriptions'
Print '======================================='
Select CODE_TYPE,CODE_CATEGORY,CODE_VALUE,CODE_DESC
From CODE_MGT
Where CODE_TYPE = 'CMC_PRPR_PROV'
	AND CODE_CATEGORY = 'PRPR_CL_EFT_IND'
Print '======================================='
Print ''

Print ''
Print 'Facets PRPR.PRPR_CL_EFT_IND Breakout'
Print '======================================='
Select PRPR_CL_EFT_IND, Count(*)
From FACETS.dbo.CMC_PRPR_PROV
Group By PRPR_CL_EFT_IND
Print '======================================='
Print ''

Print ''
Print 'HPXR CLAIM_EFT_CD Breakout'
Print '======================================='
Select CLAIM_EFT_CD, CLAIM_EFT_DESC, Count(*)
From HPXR.dbo.PROVIDER_DIM
Group By CLAIM_EFT_CD, CLAIM_EFT_DESC
Print '======================================='
Print ''

