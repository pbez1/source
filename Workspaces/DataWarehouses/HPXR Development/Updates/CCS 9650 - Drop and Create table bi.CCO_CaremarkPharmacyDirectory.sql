USE [AUX_DATA]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP TABLE IF EXISTS [bi].[CCO_CaremarkPharmacyDirectory]
GO



CREATE TABLE [bi].[CCO_CaremarkPharmacyDirectory](
	NCPDP varchar(7) NOT NULL
	,NPI varchar(10) NULL
	,PharmacyName varchar(50) NULL
	,Address varchar(100) NULL
	,City varchar(30) NULL
	,State varchar(2) NULL
	,Zip varchar(9) NULL
	,County varchar(30) NULL
	,Email varchar(50) NULL
	,Phone varchar(13) NULL
	,Fax varchar(13) NULL
	,TTY varchar(3) NULL
	,PharmacyType varchar(25) NULL
	,WebsiteURL varchar(100) NULL
	,CulturalCompetenceTrainingFlag varchar(1) NULL
	,HoursOfOperation varchar(500) NULL
	,[24HR_Flag] varchar(1) NULL
	,StateLicenseNumber varchar(15) NULL
	,HandicapAccessibleFlag varchar(1) NULL
	,Language1 varchar(20) NULL
	,Language2 varchar(20) NULL
	,Language3 varchar(20) NULL
	,Language4 varchar(20) NULL
	,Language5 varchar(20) NULL
	,GroupType varchar(1) NULL
	,GroupName varchar(50) NULL
	,DeliveryServices varchar(1) NULL
	,VaccinesFlag varchar(1) NULL
	,PublicTransportationAccess varchar(1) NULL
	,DME varchar(1) NULL
	,EffDate date NULL
	,TaxID varchar(9) NULL
	,TaxonomyCode varchar(19) NULL
	,ProviderMedicaidID varchar(20) NULL
	,InitialOrRecredentialing varchar(1) NULL
	,CredentialingDate date NULL
	,FileName varchar(500) NOT NULL
	,FileLoadDateTime datetime NOT NULL

 ,CONSTRAINT [PK_CCO_CaremarkPharmacyDirectory] PRIMARY KEY CLUSTERED 
(
	NCPDP ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO