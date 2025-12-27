

-- ===================================================================
-- HPXR Schema Update script: CCS2496_IBNR_CompletionFactor.SQL
-- Purpose: To add IBNR Completion Factor Data for use in AUA qtrly reporting
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	8/15/2013		Created
-- Pilsworth	8/16/2013		Added Foreign Key
-- Pilsworth	10/21/2013		Corrected Foreign Key
--
-- ===================================================================

USE HPXR
GO

IF OBJECT_ID('dbo.IBNR_COMPLETION_FACTOR') IS NOT NULL Drop Table dbo.IBNR_COMPLETION_FACTOR;
GO
CREATE TABLE dbo.IBNR_COMPLETION_FACTOR
(
    IBNR_KEY          bigint NOT NULL,
    IBNR_DT_KEY       int NOT NULL,
    IBNR_YEARMONTH    int NOT NULL,
    IBNR_COMM_MED     decimal(18,7),
    IBNR_COMM_DEN     decimal(18,7),
    IBNR_MCARE        decimal(18,7),
    IBNR_OR_MCARE     decimal(18,7),
    IBNR_ID_MCARE     decimal(18,7),
    IBNR_OR_MCAID     decimal(18,7),
    IBNR_OR_MT_INDV    decimal(18,7),
    IBNR_OR_MT_GRP    decimal(18,7),
    IBNR_OR_SMALL_GRP decimal(18,7),
    IBNR_OR_LARGE_GRP decimal(18,7),
    IBNR_OR_INDV       decimal(18,7),
    IBNR_OR_HKC       decimal(18,7),
    IBNR_MT_SMALL_GRP decimal(18,7),
    IBNR_MT_LARGE_GRP decimal(18,7),
    IBNR_MT_INDV       decimal(18,7),
    IBNR_ID_INDV       decimal(18,7),
    IBNR_ID_GRP       decimal(18,7),
    IBNR_ID_SMALL_GRP decimal(18,7),
    IBNR_ID_LARGE_GRP decimal(18,7),
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,	
	CONSTRAINT PK_IBNR_COMPLETION_FACTOR PRIMARY KEY CLUSTERED (IBNR_KEY ASC)
);
GO

CREATE UNIQUE INDEX AK_IBNR_COMPLETION_FACTOR ON IBNR_COMPLETION_FACTOR (IBNR_DT_KEY  ASC)
GO

ALTER TABLE dbo.IBNR_COMPLETION_FACTOR
	ADD CONSTRAINT IBNR_DT_FK FOREIGN KEY (IBNR_DT_KEY) REFERENCES DATE_DIM(DT_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

-- Testing:  Select * From dbo.IBNR_COMPLETION_FACTOR