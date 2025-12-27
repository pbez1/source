
-- ===================================================================
-- HPXR Schema Update script: HPXR_Add_New_PDE_Table_Fields.SQL
-- Purpose: To add several new fields to the CMS PDE Detail SQL Objects
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	4/15/2013		Created; Impacts PDE:
--									* stage.CMS_DBC_PACKAGE_DETAIL
--									* stage.CMS_DDPS_RF_DETAIL
--									* stage.CMS_DDPS_SF_DETAIL
--
-- ===================================================================


USE HPXR
GO

-- Clearing out the target and dependent stage PDE tables
TRUNCATE TABLE stage.CMS_DBC_CONTRACT_SUMMARY
TRUNCATE TABLE stage.CMS_DBC_PACKAGE_SUMMARY
TRUNCATE TABLE stage.CMS_DBC_PACKAGE_DETAIL
TRUNCATE TABLE stage.CMS_DDPS_SF_SUMMARY
TRUNCATE TABLE stage.CMS_DDPS_SF_BATCH_SUMMARY
TRUNCATE TABLE stage.CMS_DDPS_SF_DETAIL
TRUNCATE TABLE stage.CMS_DDPS_RF_SUMMARY
TRUNCATE TABLE stage.CMS_DDPS_RF_BATCH_SUMMARY
TRUNCATE TABLE stage.CMS_DDPS_RF_DETAIL
GO

-- Alter Table stage.CMS_DDPS_SF_DETAIL
ALTER TABLE stage.CMS_DDPS_SF_DETAIL
ADD 
	BATCH_SEQUENCE_NUM varchar(7) NOT NULL
	,CONTRACT_NUM varchar(5) NOT NULL
	,PBP_ID varchar(3) NOT NULL
GO

-- Alter Table stage.CMS_DDPS_RF_DETAIL
ALTER TABLE stage.CMS_DDPS_RF_DETAIL
ADD 
	BATCH_SEQUENCE_NUM varchar(7) NOT NULL
	,CONTRACT_NUM varchar(5) NOT NULL
	,PBP_ID varchar(3) NOT NULL
GO

-- Alter Table stage.CMS_DBC_PACKAGE_DETAIL
ALTER TABLE stage.CMS_DBC_PACKAGE_DETAIL
ADD 
	PACKAGE_SEQUENCE_NUM varchar(7) NOT NULL
	,CONTRACT_NUM varchar(5) NOT NULL
	,PBP_ID varchar(3) NOT NULL
GO

