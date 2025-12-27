
/*

Script: CCS3081_DRUG_DIM.SQL
Developer:  Jody Pilsworth
Date:  2/13/2014

Purpose:  Script to Add FACETS.dbo.aaCaremarkRxClaimDetail.GenericProductID to DRUG_DIM

*/

Use HPXR
GO

Alter Table dbo.DRUG_DIM 
ADD GENERIC_PRODUCT_ID varchar(20) NULL
GO

Update dbo.DRUG_DIM 
Set GENERIC_PRODUCT_ID = ''	-- Unknown
GO


/*
Testing:
Select * From dbo.DRUG_DIM 

Select * From FACETS.dbo.aaCaremarkRxClaimDetail Where GenericProductID is not null or GenericProductID = ''

*/
