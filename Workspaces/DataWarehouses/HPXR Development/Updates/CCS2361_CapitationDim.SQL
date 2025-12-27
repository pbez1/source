
-- ===================================================================
-- HPXR Schema Update script: CCS2361_CapitationGroup.SQL
-- Purpose: To Modify Capitation Dim to include new fields for use with ASO admin fee reporting
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	6/28/2013		Created
-- Pilsworth	7/8/2013		Modified Cap Dim Schema
-- Pilsworth	7/10/2013		Added in default Cap Dim Record
--
-- ===================================================================


USE HPXR
GO

-- Creating Backup of tables for comparison purposes
Select *
Into dbo.CAPITATION_DIM_BACKUP_CCS2361
From dbo.CAPITATION_DIM
GO
Select *
Into dbo.CAPITATION_FACT_BACKUP_CCS2361
From dbo.CAPITATION_FACT
GO

-- Truncating Fact table to be able to recreate Dim table
TRUNCATE TABLE dbo.CAPITATION_FACT
GO

-- Dropping Constraint
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_CAP_AUDIT]') AND parent_object_id = OBJECT_ID(N'[dbo].[CAPITATION_FACT]'))
ALTER TABLE [dbo].[CAPITATION_FACT] DROP CONSTRAINT [FK_CAP_AUDIT]
GO

-- Recreating CAPITATION_DIM table
IF OBJECT_ID('dbo.CAPITATION_DIM') IS NOT NULL Drop Table dbo.CAPITATION_DIM
GO
CREATE TABLE dbo.CAPITATION_DIM
(
	CAP_KEY int NOT NULL,
	PMT_METH_CODE varchar(10) NULL,
	PMT_METH_DESC varchar(50) NULL,
	CAP_TYPE_CODE varchar(10) NULL,
	CAP_TYPE_DESC varchar(50) NULL,
	RETRO_CODE varchar(10) NULL,
	RETRO_DESC varchar(50) NULL,
	CAP_MODIFIER_CODE varchar(10) NULL,
	CAP_MODIFIER_DESC varchar(50) NULL,
	CAP_MEM_REL_CODE varchar(10) NULL,
	CAP_MEM_REL_DESC varchar(50) NULL,			-- Moved Location
	FUND_RATE_IND char(1) NULL,					-- Moved Location
	FUND_ID varchar(20) NULL,					-- Added New
	FUND_DESC varchar(100) NULL,				-- Moved from original location
	SCHEDULE_ID varchar(20) NULL,				-- Added New
	SCHEDULE_DESC varchar(100) NULL,			-- Added New
	SCHEDULE_FUND_DESC varchar(100) NULL,		-- Added New
	RPC_INCLUDE_CODE varchar(20) NULL,			-- Added New
	RPC_INCLUDE_DESC varchar(100) NULL,			-- Added New
	RPC_RPT_CATEGORY_CODE varchar(20) NULL,		-- Added New
	RPC_RPT_CATEGORY_DESC varchar(100) NULL,	-- Added New
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,	
 CONSTRAINT CAPITATION_DIM_PK PRIMARY KEY CLUSTERED (CAP_KEY ASC)	-- Renamed!!
)
GO

-- Readding Constraint
ALTER TABLE [dbo].[CAPITATION_FACT] ADD CONSTRAINT [FK_CAP_AUDIT] FOREIGN KEY([CAP_KEY])
REFERENCES [dbo].[CAPITATION_DIM] ([CAP_KEY])
GO

-- Testing:  Select * From dbo.CAPITATION_DIM

-- Adding in Default Dim Record
IF (SELECT COUNT(*) FROM dbo.CAPITATION_DIM WHERE CAP_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.CAPITATION_DIM
      (
		CAP_KEY
		,PMT_METH_CODE
		,PMT_METH_DESC
		,CAP_TYPE_CODE
		,CAP_TYPE_DESC
		,RETRO_CODE
		,RETRO_DESC
		,CAP_MODIFIER_CODE
		,CAP_MODIFIER_DESC
		,CAP_MEM_REL_CODE
		,CAP_MEM_REL_DESC
		,FUND_RATE_IND
		,FUND_ID
		,FUND_DESC
		,SCHEDULE_ID
		,SCHEDULE_DESC
		,SCHEDULE_FUND_DESC
		,RPC_INCLUDE_CODE
		,RPC_INCLUDE_DESC
		,RPC_RPT_CATEGORY_CODE
		,RPC_RPT_CATEGORY_DESC
		,INS_AUDIT_KEY
		,UPD_AUDIT_KEY
	   ) 
    VALUES
       (
		0
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, 0
		, 0
       )
END
GO

