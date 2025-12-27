
/*

Script: CCS2528_NDC_UPDATES.SQL
Developer:  Jody Pilsworth
Date:  8/26/2013

Purpose:  Script to update the NDC Caremark Stage table to include new fields extracted from Patrick

*/

Use HPXR
GO

Alter Table stage.CAREMARK_NDC_AHFS
Add NDC_CLEAN_DESC varchar(100) Null
GO

Alter Table stage.CAREMARK_NDC_AHFS
Add NDC9_CODE varchar(20) Null
GO

Update stage.CAREMARK_NDC_AHFS
Set NDC_CLEAN_DESC = NDC_DESC,NDC9_CODE = ''
GO

--Alter Table stage.CAREMARK_NDC_AHFS
--Alter Column NDC_CLEAN_DESC varchar(100) Null
--GO

--Alter Table stage.CAREMARK_NDC_AHFS
--Alter Column NDC9_CODE varchar(20) Null
--GO

Alter Table dbo.DRUG_DIM 
ADD NDC9_CODE Varchar(20) NULL
GO

Alter Table dbo.DRUG_DIM 
ADD NDC_CLEAN_DESC Varchar(100) NULL
GO

Update dbo.DRUG_DIM 
Set NDC_DESC = ''
Where NDC_DESC IS NULL
GO

Update dbo.DRUG_DIM 
Set NDC_CLEAN_DESC = NDC_DESC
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
