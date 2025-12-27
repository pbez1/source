USE [HPXR]
GO

-- ==============================================================================
-- New Table: SERVICE_CATEGORY_DIM
-- * Ultimately replace SERVICE_CAT_DIM and SERVICE_DIM
-- * Reflect FACETS.SEDS and AUA Risk Pool Service Categories (SCAT)
-- * Type 2 and 3 SCD components
-- * Business Rules:
--	1. One SESE_ID can be mapped to just one SCAT code for a defined time period
--	2. One SCAT code can be mapped to 1/many SESE_IDs
-- ==============================================================================
--IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[SERVICE_CATEGORY_DIM]') AND type in (N'U'))
--DROP TABLE dbo.SERVICE_CATEGORY_DIM
--GO
--CREATE TABLE dbo.SERVICE_CATEGORY_DIM
--(
--	SERV_CAT_KEY int NOT NULL,					-- Surrogate key
--	SERV_CD varchar(10) NOT NULL,				-- SEDS.SESE_ID
--	SERV_DESC varchar(100) NULL,				-- SEDS.SESE_DESC
--	SERV_CLM_TYPE_CD varchar(10) NULL,			-- HPXR Derived (M = Medical, D = Dental)
--	SERV_CLM_TYPE_DESC varchar(100) NULL,		-- HPXR Derived (M = Medical, D = Dental)
--	SERV_CAT_CD varchar(10) NOT NULL,			-- Current SCAT Category Code (Major Category)
--	SERV_CAT_DESC varchar(100) NULL,			-- Current SCAT Category Code Description (Major Category)
--	SERV_SUBCAT_CD varchar(10) NOT NULL,		-- Current SCAT Subcategory Code (Minor Category)
--	SERV_SUBCAT_DESC varchar(100) NULL,			-- Current SCAT Subcategory Code Description (Minor Category)
--	START_DT datetime NOT NULL,					-- Type 2 SCD Start date of record (store without time)
--	END_DT datetime NOT NULL,					-- Type 2 SCD End date of record (store without time)
--	MODIFY_DT datetime NOT NULL,				-- Type 2 SCD date of modification
--	MODIFY_REASON_CD varchar(10) NULL,			-- Type 2 SCD modification reason code, Need to define
--	MODIFY_REASON_DESC varchar(100) NULL,		-- Type 2 SCD modification reason description, Need to define
--	CURRENT_IND char(1) NOT NULL,				-- Y/N indicator of current SESE_ID to SCAT mapping record
--	ORIG_SERV_CAT_KEY int NOT NULL,				-- Original assigned surrogate key
--	ORIG_SERV_CAT_CD varchar(10) NOT NULL,		-- Type 3 SCD Original SCAT Category Code (Major Category)
--	ORIG_SERV_CAT_DESC varchar(100) NULL,		-- Type 3 SCD Original SCAT Category Code Description (Major Category)
--	ORIG_SERV_SUBCAT_CD varchar(10) NOT NULL,	-- Type 3 SCD Original SCAT Subcategory Code (Minor Category)
--	ORIG_SERV_SUBCAT_DESC varchar(100) NULL,	-- Type 3 SCD Original SCAT Subcategory Code Description (Minor Category)
--	INS_AUDIT_KEY int NOT NULL,
--	UPD_AUDIT_KEY int NOT NULL,
-- CONSTRAINT SERVICE_CATEGORY_DIM_PK PRIMARY KEY CLUSTERED (SERV_CAT_KEY ASC)		-- Note that AK Alternate key is = SERV_CD,EFF_DT,TERM_DT
--) 
--GO

-- ==============================================================================
-- New Stage Table: stage.CDC_SEDS_SCAT
-- * Reflect FACETS.SEDS and AUA Risk Pool Service Categories (SCAT)
-- * Type 2 and 3 SCD components
-- * Business Rules:
--	1. One SESE_ID can be mapped to just one SCAT code for a defined time period
--	2. One SCAT code can be mapped to 1/many SESE_IDs
-- ==============================================================================
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CDC_SEDS_SCAT]') AND type in (N'U'))
DROP TABLE stage.CDC_SEDS_SCAT
GO
CREATE TABLE stage.CDC_SEDS_SCAT
(
	--SERV_CAT_KEY int NOT NULL,					-- Surrogate key
	SERV_CD varchar(10) NOT NULL,				-- SEDS.SESE_ID
	SERV_DESC varchar(100) NULL,				-- SEDS.SESE_DESC
	SERV_CLM_TYPE_CD varchar(10) NULL,			-- HPXR Derived (M = Medical, D = Dental)
	SERV_CLM_TYPE_DESC varchar(100) NULL,		-- HPXR Derived (M = Medical, D = Dental)
	SERV_CAT_CD varchar(10) NOT NULL,			-- Current SCAT Category Code (Major Category)
	SERV_CAT_DESC varchar(100) NULL,			-- Current SCAT Category Code Description (Major Category)
	SERV_SUBCAT_CD varchar(10) NOT NULL,		-- Current SCAT Subcategory Code (Minor Category)
	SERV_SUBCAT_DESC varchar(100) NULL,			-- Current SCAT Subcategory Code Description (Minor Category)
	START_DT datetime NOT NULL,					-- Type 2 SCD Start date of record (store without time)
	END_DT datetime NOT NULL,					-- Type 2 SCD End date of record (store without time)
	MODIFY_DT datetime NOT NULL,				-- Type 2 SCD date of modification
	--MODIFY_REASON_CD varchar(10) NULL,			-- Type 2 SCD modification reason code, Need to define
	--MODIFY_REASON_DESC varchar(100) NULL,		-- Type 2 SCD modification reason description, Need to define
	CURRENT_IND char(1) NOT NULL,				-- Y/N indicator of current SESE_ID to SCAT mapping record
	--ORIG_SERV_CAT_KEY int NOT NULL,				-- Original assigned surrogate key
	ORIG_SERV_CAT_CD varchar(10) NOT NULL,		-- Type 3 SCD Original SCAT Category Code (Major Category)
	ORIG_SERV_CAT_DESC varchar(100) NULL,		-- Type 3 SCD Original SCAT Category Code Description (Major Category)
	ORIG_SERV_SUBCAT_CD varchar(10) NOT NULL,	-- Type 3 SCD Original SCAT Subcategory Code (Minor Category)
	ORIG_SERV_SUBCAT_DESC varchar(100) NULL,	-- Type 3 SCD Original SCAT Subcategory Code Description (Minor Category)
	--INS_AUDIT_KEY int NOT NULL,
	--UPD_AUDIT_KEY int NOT NULL,
 CONSTRAINT PK_CDC_SEDS_SCAT PRIMARY KEY CLUSTERED (SERV_CD,START_DT ASC)		
) 
GO


-- Testing:

--Truncate Table stage.CDC_SEDS_SCAT

--Select *
--From stage.CDC_SEDS_SCAT
--Where SERV_CD = '1100'
