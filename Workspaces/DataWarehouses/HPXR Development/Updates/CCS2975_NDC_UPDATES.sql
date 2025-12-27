
/*

Script: CCS2975_NDC_UPDATES.SQL
Developer:  Jody Pilsworth
Date:  1/22/2014

Purpose:  Script to update the NDC Caremark Stage table to include 
		  the new spcialy drug indicator fields extracted from Patrick

*/

Use HPXR
GO

Alter Table stage.CAREMARK_NDC_AHFS
Add SPECIALTY_DRUG_IND char(1) Null
GO

Update stage.CAREMARK_NDC_AHFS
Set SPECIALTY_DRUG_IND = 'U'	-- Unknown
GO

Alter Table dbo.DRUG_DIM 
ADD SPECIALTY_DRUG_IND char(1) NULL
GO

Update dbo.DRUG_DIM 
Set SPECIALTY_DRUG_IND = 'U'	-- Unknown
GO


/*
Testing:
Select * From stage.CAREMARK_NDC_AHFS Where NDC_CLEAN_DESC IS NULL 
Select * From stage.CAREMARK_NDC_AHFS Where NDC_DESC IS NULL 
Select * From stage.CAREMARK_NDC_AHFS Where LOAD_DT > '8/25/2013'
Select * From stage.CAREMARK_NDC_AHFS Where NDC_DESC <> NDC_CLEAN_DESC
Select * From dbo.DRUG_DIM Where NDC_DESC <> NDC_CLEAN_DESC
Select * From dbo.DRUG_DIM Where (NDC_DESC <> '' AND NDC_DESC IS NOT NULL) And (NDC_CLEAN_DESC = '' OR NDC_CLEAN_DESC IS NULL)
Select * From dbo.DRUG_DIM Where NDC_DESC = '' OR NDC_DESC IS NULL
Select * From dbo.DRUG_DIM Where NDC_CLEAN_DESC = '' OR NDC_CLEAN_DESC IS NULL


-- Checking on Records with NDC but no Description
Select NDC_CODE Into #NDC_Missing_Desc From dbo.DRUG_DIM Where NDC_DESC IS NULL
Select * From stage.CAREMARK_NDC_AHFS Where NDC_CODE IN (Select NDC_CODE From #NDC_Missing_Desc)
Select * From PSE.dbo.ClaimRx Where NDC IN (Select NDC_CODE From #NDC_Missing_Desc)
Select * From FACETS.dbo.NWX_NDCD_NDC_CODE Where NDCD_NDC_CODE IN (Select NDC_CODE From #NDC_Missing_Desc)
Select * From FACETS.dbo.aaCaremarkRxClaimDetail Where ProductID IN (Select NDC_CODE From #NDC_Missing_Desc)
Select * From FACETS.dbo.aaESIBillingPharmacyClaim Where NDC IN (Select NDC_CODE From #NDC_Missing_Desc)
Select * From FACETS.dbo.aaESIClaimsConverted Where ndc_no IN (Select NDC_CODE From #NDC_Missing_Desc)

-- Qry showing that missing ProductNames are not an issue
Select * From FACETS.dbo.aaCaremarkRxClaimDetail Where ProductName  is null or ProductName = ''

-- Looking for items missing drug name/desc
Select * From stage.CAREMARK_NDC_AHFS Where NDC_CODE = '00143308701'
Select * From PSE.dbo.ClaimRx Where NDC = '00143308701'
Select * From FACETS.dbo.NWX_NDCD_NDC_CODE Where NDCD_NDC_CODE = '00143308701'
Select * From FACETS.dbo.aaCaremarkRxClaimDetail Where ProductID = '00143308701'
Select * From FACETS.dbo.aaESIBillingPharmacyClaim Where NDC = '00143308701'
Select * From FACETS.dbo.aaESIClaimsConverted Where ndc_no = '00143308701'

*/
