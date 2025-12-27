
-- ==============================================================================
-- Changes to HPXR stage.ClaimRx and dbo.RXCLAIMLINE_FACT/DIM for Caremark Issues
-- ==============================================================================

USE HPXR
GO

-- Create RXCLAIMLINE_FACT/DIM Table Backups for comparison
Declare @SQL nvarchar(500)
Select @SQL = ' Select *'
Select @SQL = @SQL + ' Into dbo.RXCLAIMLINE_FACT_' + Rtrim(Ltrim(Convert(varchar(23),GetDate(),112))) + '_'
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),1,2) + '_'	-- Hour
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),4,2) + '_'	-- Minute
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),7,2)		-- Seconds
Select @SQL = @SQL + ' From dbo.RXCLAIMLINE_FACT'
Execute sp_executesql @SQL
Select @SQL = ''
Select @SQL = ' Select *'
Select @SQL = @SQL + ' Into dbo.RXCLAIMLINE_DIM_' + Rtrim(Ltrim(Convert(varchar(23),GetDate(),112))) + '_'
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),1,2) + '_'	-- Hour
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),4,2) + '_'	-- Minute
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),7,2)		-- Seconds
Select @SQL = @SQL + ' From dbo.RXCLAIMLINE_DIM'
Execute sp_executesql @SQL
GO

-- Truncating Data from Target Fact Table
Truncate Table dbo.RXCLAIMLINE_FACT
GO

-- Select * From dbo.RXCLAIMLINE_FACT

-- ====================================================================

-- New Field Added to the Source PSE.dbo.ClaimRx per HelpDesk ISSUE=58840
-- Caremark reversals not being reflected in Facets or the 'Termed Pharmacy Eligibility' report in Cognos
ALTER TABLE stage.ClaimRx
ADD ProcessStatus char(2) NULL
GO

-- ====================================================================

/*
 RXCLAIMLINE_FACT New Fields
    * CARDHOLDER_ID varchar(20) NOT NULL  >> Degenerate Dimension Sourced from ClaimRx.CardHolderId
    * REFERENCE_ID varchar(20) NOT NULL  >> Degenerate Dimension Sourced from ClaimRx.DocumentNumber
    * DATA_SOURCE_ID varchar(50) NOT NULL
		- Informatica assigned MD5 Hash Key entry that will reflect a unique key to the data source
		- Used for inserts and updates (should speed up and make it easier to integrate in multiple PBM data - i.e. ESI and Caremark)
 RXCLAIMLINE_DIM New Fields
	* DATA_SOURCE_CD varchar(10) NOT NULL
		* CAREMARK_1
		* ESI_1
		* ESI_2
	* DATA_SOURCE_DESC varchar(100) NOT NULL
		* Caremark PacificSource (CAREMARK_1)
		* ExpressScripts PacificSource Medicare (ESI_1)
		* ExpressScripts PacificSource Administrators (ESI_2)
*/

-- Degenerate ID
ALTER TABLE dbo.RXCLAIMLINE_FACT
ADD CARDHOLDER_ID varchar(20) NOT NULL
GO

-- Degenerate ID
ALTER TABLE dbo.RXCLAIMLINE_FACT
ADD REFERENCE_ID varchar(20) NOT NULL
GO

-- New Dim fields to segment the PBM data source
ALTER TABLE dbo.RXCLAIMLINE_DIM
ADD DATA_SOURCE_CD varchar(10) NULL, DATA_SOURCE_DESC varchar(100) NULL
GO
Update dbo.RXCLAIMLINE_DIM Set DATA_SOURCE_CD = 'CAREMARK_1'
Update dbo.RXCLAIMLINE_DIM Set DATA_SOURCE_DESC = 'Caremark PacificSource'
GO
ALTER TABLE dbo.RXCLAIMLINE_DIM
ALTER COLUMN DATA_SOURCE_CD varchar(10) NOT NULL
GO
ALTER TABLE dbo.RXCLAIMLINE_DIM
ALTER COLUMN DATA_SOURCE_DESC varchar(100) NOT NULL
GO

-- MD5 Hash Key to aid ETL Incremental Updates from multiple PBMs
ALTER TABLE dbo.RXCLAIMLINE_FACT
ADD DATA_SOURCE_ID varchar(50) NOT NULL
GO
--Update dbo.RXCLAIMLINE_FACT Set DATA_SOURCE_ID = ''
--GO
--ALTER TABLE dbo.RXCLAIMLINE_FACT
--ALTER COLUMN DATA_SOURCE_ID varchar(50) NOT NULL
--GO

-- Dropping old PK and Adding New
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[RXCLAIMLINE_FACT]') AND name = N'RXCLAIMLINE_FACT_PK')
ALTER TABLE [dbo].[RXCLAIMLINE_FACT] DROP CONSTRAINT [RXCLAIMLINE_FACT_PK]
GO
ALTER TABLE [dbo].[RXCLAIMLINE_FACT] ADD  CONSTRAINT [RXCLAIMLINE_FACT_PK] PRIMARY KEY CLUSTERED ([DATA_SOURCE_ID] ASC)
GO

-- CLAIM_FACT Updates (waiting on Pam for preference)
--Alter Table dbo.CLAIM_FACT Drop Column RXCLAIMLINE_KEY
--Update dbo.CLAIM_FACT Set RXCLAIMLINE_KEY = 0
GO

-- Add Field to PSE table (only for dev testing)
--ALTER TABLE PSE.dbo.ClaimRx ADD ProcessStatus char(2) NULL


-- Cleanup of RXCLAIMLINE_FACT
-- ===========================

-- Dropping and Recreating Indexes
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[RXCLAIMLINE_FACT]') AND name = N'XIF10RXCLAIMLINE_FACT')
DROP INDEX [XIF10RXCLAIMLINE_FACT] ON [dbo].[RXCLAIMLINE_FACT] WITH ( ONLINE = OFF )
GO
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[RXCLAIMLINE_FACT]') AND name = N'XIF11RXCLAIMLINE_FACT')
DROP INDEX [XIF11RXCLAIMLINE_FACT] ON [dbo].[RXCLAIMLINE_FACT] WITH ( ONLINE = OFF )
GO
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[RXCLAIMLINE_FACT]') AND name = N'XIF3RXCLAIMLINE_FACT')
DROP INDEX [XIF3RXCLAIMLINE_FACT] ON [dbo].[RXCLAIMLINE_FACT] WITH ( ONLINE = OFF )
GO
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[RXCLAIMLINE_FACT]') AND name = N'XIF6RXCLAIMLINE_FACT')
DROP INDEX [XIF6RXCLAIMLINE_FACT] ON [dbo].[RXCLAIMLINE_FACT] WITH ( ONLINE = OFF )
GO
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[RXCLAIMLINE_FACT]') AND name = N'XIF7RXCLAIMLINE_FACT')
DROP INDEX [XIF7RXCLAIMLINE_FACT] ON [dbo].[RXCLAIMLINE_FACT] WITH ( ONLINE = OFF )
GO
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[RXCLAIMLINE_FACT]') AND name = N'XIF8RXCLAIMLINE_FACT')
DROP INDEX [XIF8RXCLAIMLINE_FACT] ON [dbo].[RXCLAIMLINE_FACT] WITH ( ONLINE = OFF )
GO
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[RXCLAIMLINE_FACT]') AND name = N'XIF9RXCLAIMLINE_FACT')
DROP INDEX [XIF9RXCLAIMLINE_FACT] ON [dbo].[RXCLAIMLINE_FACT] WITH ( ONLINE = OFF )
GO
CREATE INDEX XIF1RXCLAIMLINE_FACT ON dbo.RXCLAIMLINE_FACT
(
	DRUG_KEY  ASC
)
go
CREATE INDEX XIF2RXCLAIMLINE_FACT ON dbo.RXCLAIMLINE_FACT
(
	RXCLAIMLINE_KEY  ASC
)
go
CREATE INDEX XIF3RXCLAIMLINE_FACT ON dbo.RXCLAIMLINE_FACT
(
	RXFILLEDDATEKEY  ASC
)
go
CREATE INDEX XIF4RXCLAIMLINE_FACT ON dbo.RXCLAIMLINE_FACT
(
	CLAIMPAIDDATEKEY  ASC
)
go
CREATE INDEX XIF5RXCLAIMLINE_FACT ON dbo.RXCLAIMLINE_FACT
(
	GRP_SUBGRP_KEY  ASC
)
go
CREATE INDEX XIF6RXCLAIMLINE_FACT ON dbo.RXCLAIMLINE_FACT
(
	PROV_KEY  ASC
)
go
CREATE INDEX XIF7RXCLAIMLINE_FACT ON dbo.RXCLAIMLINE_FACT
(
	MEM_KEY  ASC
)
go
CREATE INDEX XIF8RXCLAIMLINE_FACT ON dbo.RXCLAIMLINE_FACT
(
	CLAIM_ID  ASC
)
go

-- Dropping old constraint
IF  EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N'[DF_RXCLAIMLINE_KEY]') AND type = 'D')
BEGIN
ALTER TABLE [dbo].[RXCLAIMLINE_FACT] DROP CONSTRAINT [DF_RXCLAIMLINE_KEY]
END
GO

