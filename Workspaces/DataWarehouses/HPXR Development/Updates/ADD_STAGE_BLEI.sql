
--====================================================================
-- Script: ADD_STAGE_BLEI.sql
-- Develop Date: 11/5/2012
-- Developer: Jody Pilsworth
-- 
-- Change Log:
-- Date			Developer	Description
-------------------------------------------------------------
-- 11/5/2012	JEP			Created
-- 11/6/2012	JEP			Ready for QA (keeping in HPXR for now)
--====================================================================

USE HPXR
GO

IF OBJECT_ID('[stage].[CMC_BLEI_ENTY_INFO]') IS NOT NULL
DROP TABLE [stage].[CMC_BLEI_ENTY_INFO]
GO

CREATE TABLE [stage].[CMC_BLEI_ENTY_INFO]
(
	BLEI_CK int NOT NULL,
	BLEI_BILL_LEVEL char(1) NOT NULL,
	BLEI_BILL_LEVEL_CK int NOT NULL,
	BLEI_NET_DUE money NOT NULL,
	BLEI_NET_ALLOC_SUSP money NOT NULL,
	BLEI_LST_BL_DUE_DT datetime NOT NULL,
	BLEI_LST_BL_END_DT datetime NOT NULL,
	BLEI_LST_APRV_DT datetime NOT NULL,
	BLEI_LST_PD_DUE_DT datetime NOT NULL,
	BLEI_LST_TL_DUE_DT datetime NOT NULL,
	BLEI_LST_RC_DUE_DT datetime NOT NULL,
	BLEI_LAST_BILL_DTM datetime NOT NULL,
	BLEI_MULT_BL_DUE datetime NOT NULL,
	BLEI_MULT_BL_END datetime NOT NULL,
	BLEI_BILL_BAT_STS char(2) NOT NULL,
	BLEI_MAN_TO_DUE_DT datetime NOT NULL,
	BLEI_PCS_STS char(1) NOT NULL,
	BLEI_SUSPND_BL_IND char(1) NOT NULL,
	BLEI_LST_ARCH_DT datetime NOT NULL,
	BLEI_RECON_IND char(1) NOT NULL,
	BLEI_ELIG_UPD_IND char(1) NOT NULL,
	BLEI_SBSR_IND char(1) NOT NULL,
	BLEI_TOL_METH char(1) NOT NULL,
	BLEI_REMIT_TOL_AMT money NOT NULL,
	BLEI_REMIT_TOL_PCT int NOT NULL,
	BLEI_AUTORECON_IND char(1) NOT NULL,
	BLEI_LOCK_TOKEN smallint NOT NULL,
	ATXR_SOURCE_ID datetime NOT NULL,
	SYS_LAST_UPD_DTM datetime NULL,
	SYS_USUS_ID varchar(48) NULL,
	SYS_DBUSER_ID varchar(48) NULL,
	CURRENT_IND char(1) Not Null,		-- Y/N
	LOAD_DT datetime Not Null,			-- Date record inserted into HPXR
	MODIFY_DT datetime Not Null,
--	FACETS_CHANGE_DT datetime Not Null,
	COVERAGE_START_DT datetime Not Null,
	COVERAGE_END_DT datetime Not Null,
--	BLEI_HASH_KEY varchar(32) Null
 CONSTRAINT PK_STAGE_BLEI PRIMARY KEY CLUSTERED 
(
	BLEI_CK ASC,
	COVERAGE_START_DT ASC
)
)
GO
