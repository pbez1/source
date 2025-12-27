
-- ===================================================================
-- HPXR Schema Update script: CCS2663_CompletionFactor_Modifications.SQL
-- Purpose: To add IBNR Summary SUMMARY Completion Factor Data for use in AUA qtrly reporting
--			And to modify existing IBNR_COMPLETION_FACTOR table with change date/by
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	10/21/2013		Created
--
-- ===================================================================

USE HPXR
GO

-- Adding Change Fields to IBNR_COMPLETION_FACTOR
ALTER TABLE dbo.IBNR_COMPLETION_FACTOR
ADD ENTER_DT_KEY integer NULL
GO
ALTER TABLE dbo.IBNR_COMPLETION_FACTOR
ADD ENTER_DT datetime NULL
GO
ALTER TABLE dbo.IBNR_COMPLETION_FACTOR
ADD ENTER_BY_USER varchar(100) NULL
GO
ALTER TABLE dbo.IBNR_COMPLETION_FACTOR
ADD MODIFY_DT_KEY integer NULL
GO
ALTER TABLE dbo.IBNR_COMPLETION_FACTOR
ADD MODIFY_DT datetime NULL
GO
ALTER TABLE dbo.IBNR_COMPLETION_FACTOR
ADD MODIFY_BY_USER varchar(100) NULL
GO

-- Corrections to IBNR_COMPLETION_FACTOR:
ALTER TABLE dbo.IBNR_COMPLETION_FACTOR
	DROP CONSTRAINT IBNR_DT_KEY_FK 
GO
ALTER TABLE dbo.IBNR_COMPLETION_FACTOR
	ADD CONSTRAINT IBNR_DT_FK FOREIGN KEY (IBNR_DT_KEY) REFERENCES DATE_DIM(DT_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO


-- Creating new Summary IBNR Completion Factor Table
IF OBJECT_ID('dbo.IBNR_SUMMARY_COMPLETION_FACTOR') IS NOT NULL Drop Table dbo.IBNR_SUMMARY_COMPLETION_FACTOR;
GO
CREATE TABLE dbo.IBNR_SUMMARY_COMPLETION_FACTOR
(
    IBNR_SUMMARY_KEY          bigint NOT NULL,
    IBNR_SUMMARY_CODE       varchar(100) NOT NULL,
    IBNR_SUMMARY_NAME		varchar(100) NOT NULL,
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
	ENTER_DT_KEY integer,
	ENTER_DT datetime,
	ENTER_BY_USER varchar(100),
	MODIFY_DT_KEY integer,
	MODIFY_DT datetime,
	MODIFY_BY_USER varchar(100),
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,	
	CONSTRAINT PK_IBNR_SUMMARY_COMPLETION_FACTOR PRIMARY KEY CLUSTERED (IBNR_SUMMARY_KEY ASC)
);
GO

CREATE UNIQUE INDEX AK_IBNR_SUMMARY_COMPLETION_FACTOR ON IBNR_SUMMARY_COMPLETION_FACTOR (IBNR_SUMMARY_CODE ASC)
GO

ALTER TABLE dbo.IBNR_SUMMARY_COMPLETION_FACTOR
	ADD CONSTRAINT ENTER_DT_FK FOREIGN KEY (ENTER_DT_KEY) REFERENCES DATE_DIM(DT_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE dbo.IBNR_SUMMARY_COMPLETION_FACTOR
	ADD CONSTRAINT MODIFY_DT_FK FOREIGN KEY (MODIFY_DT_KEY) REFERENCES DATE_DIM(DT_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO


-- =============================================================================

/*

Testing:  

Select * From dbo.IBNR_COMPLETION_FACTOR

Select * From dbo.IBNR_SUMMARY_COMPLETION_FACTOR


*/
