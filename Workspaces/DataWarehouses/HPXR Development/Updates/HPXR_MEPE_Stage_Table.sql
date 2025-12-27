
--====================================================================
-- Script: HPXR_MEPE_Stage_Table.sql
-- Develop Date: 12/19/2012
-- Developer: Jody Pilsworth
-- 
-- Change Log:
-- Date			Developer	Description
-------------------------------------------------------------
-- 12/19/2012	JEP			Created, added stage.ZZ_MEPE_ACTION
-- 01/06/2012	JEP			Changed PK for stage.CMC_MEPE_PRCS_ELIG
-- 
--====================================================================

USE HPXR
GO

-- Drop and Recreate stage.CMC_MEPE_PRCS_ELIG
-- ============================================

IF OBJECT_ID('stage.CMC_MEPE_PRCS_ELIG') IS NOT NULL
DROP TABLE stage.CMC_MEPE_PRCS_ELIG
GO

SET ANSI_NULLS OFF
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO

CREATE TABLE stage.CMC_MEPE_PRCS_ELIG
(
	MEME_CK int NOT NULL,
	CSPD_CAT char(1) NOT NULL,
	MEPE_EFF_DT datetime NOT NULL,
	MEPE_TERM_DT datetime NOT NULL,
	MEPE_CREATE_DTM datetime NOT NULL,
	CSCS_ID char(4) NOT NULL,
	GRGR_CK int NOT NULL,
	SGSG_CK int NOT NULL,
	CSPI_ID char(8) NOT NULL,
	PDPD_ID char(8) NOT NULL,
	MEPE_ELIG_IND char(1) NOT NULL,
	EXCD_ID char(3) NOT NULL,
	MEPE_MCTR_RSN char(4) NOT NULL,
	MEPE_SYS_INEL_CD char(4) NOT NULL,
	MEPE_FI char(1) NOT NULL,
	MEPE_ELIG_OVR_IND char(1) NOT NULL,
	MEPE_HAS_MEDX_IND char(1) NOT NULL,
	MEPE_HAS_WARN_CD char(1) NOT NULL,
	MEPE_PRCS_STS char(2) NOT NULL,
	MEPE_SOURCE char(1) NOT NULL,
	MEPE_PLAN_ENTRY_DT datetime NOT NULL,
	MEPE_LOCK_TOKEN smallint NOT NULL,
	HPXR_LOAD_DT datetime NOT NULL,
	HPXR_MODIFY_DT datetime NOT NULL,
	FACETS_DELETE_IND char(1) NOT NULL,
	FACETS_DELETE_DT datetime NULL,
	--MEPE_HASH_KEY varchar(32) NOT NULL,
 CONSTRAINT PK_CMC_MEPE_PRCS_ELIG PRIMARY KEY CLUSTERED 
(
	MEME_CK ASC,
	CSPD_CAT ASC,
	MEPE_EFF_DT ASC
)
)
GO

SET ANSI_PADDING OFF
GO

--CREATE INDEX IX_CMC_MEPE_PRCS_ELIG_MEPE_HASH_KEY
--ON stage.CMC_MEPE_PRCS_ELIG (MEPE_HASH_KEY ASC)
--GO



-- Drop and Recreate stage.ZZ_MEPE_ACTION
-- ======================================

IF OBJECT_ID('stage.ZZ_MEPE_ACTION') IS NOT NULL
DROP TABLE stage.ZZ_MEPE_ACTION
GO

SET ANSI_NULLS OFF
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO

CREATE TABLE stage.ZZ_MEPE_ACTION
(
	-- Facets
	F_MEME_CK int NULL,
	F_CSPD_CAT char(1) NULL,
	F_MEPE_EFF_DT datetime NULL,
	F_MEPE_TERM_DT datetime NULL,
	F_MEPE_CREATE_DTM datetime NULL,
	F_CSCS_ID char(4) NULL,
	F_GRGR_CK int NULL,
	F_SGSG_CK int NULL,
	F_CSPI_ID char(8) NULL,
	F_PDPD_ID char(8) NULL,
	F_MEPE_ELIG_IND char(1) NULL,
	F_EXCD_ID char(3) NULL,
	F_MEPE_MCTR_RSN char(4) NULL,
	F_MEPE_SYS_INEL_CD char(4) NULL,
	F_MEPE_FI char(1) NULL,
	F_MEPE_ELIG_OVR_IND char(1) NULL,
	F_MEPE_HAS_MEDX_IND char(1) NULL,
	F_MEPE_HAS_WARN_CD char(1) NULL,
	F_MEPE_PRCS_STS char(2) NULL,
	F_MEPE_SOURCE char(1) NULL,
	F_MEPE_PLAN_ENTRY_DT datetime NULL,
	F_MEPE_LOCK_TOKEN smallint NULL,
	-- HPXR Stage
	H_MEME_CK int NULL,
	H_CSPD_CAT char(1) NULL,
	H_MEPE_EFF_DT datetime NULL,
	H_MEPE_CREATE_DTM datetime NULL,
	--H_MEPE_HASH_KEY varchar(32) NULL,
	H_ACTION_CD varchar(7) NOT NULL,
	H_ACTION_DT datetime NOT NULL
)
GO