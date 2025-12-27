USE [AUX_DATA]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP TABLE IF EXISTS [bi].[CCO_DCO_RosterProviders]
GO



CREATE TABLE [bi].[CCO_DCO_RosterProviders](
	FirstName varchar(100)
	,LastName varchar(100)
	,Taxonomy varchar(10)
	,ProvCat varchar(2)
	,ServCat varchar(4)
	,NPI varchar(10)
	,TIN varchar(10)
	,DMAP_ID varchar(9)
	,CredentialDate date
	,Language1 varchar(20)
	,Language2 varchar(20)
	,Language3 varchar(20)
	,GroupName varchar(50)
	,AddressLine1 varchar(100)
	,AddressLine2 varchar(100)
	,City varchar(30)
	,Zip varchar(10)
	,County varchar(30)
	,StateCode varchar(2)
	,Phone varchar(10)
	,MaxCapacity	int
	,CurrentCapacity int
	,AcceptingNewPatientsFlag  varchar(1)
	,NetworkStatus varchar(2)
	,FileName varchar(500) NOT NULL
	,FileLoadDateTime datetime NOT NULL

 ,CONSTRAINT [PK_CCO_DCO_RosterProviders] PRIMARY KEY CLUSTERED 
(
	NPI ASC
	,TIN
	,ProvCat
	,ServCat
	--,FirstName
	--,LastName
	,GroupName
	,AddressLine1
	,FileName
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO