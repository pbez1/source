
-- ===================================================================
-- HPXR Schema Update script: CCS2296_DiagnosisDim_NewColumn.SQL
-- Purpose: To add New Report Rollup column to Diagnosis Dim
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	6/3/2013		Created
-- ===================================================================

USE HPXR
GO

-- Adding New Column
ALTER TABLE dbo.DIAGNOSIS_DIM
ADD PRIM_DIAG_LEVEL_1 varchar(100) NULL
GO

-- Setting New Column to Space
UPDATE dbo.DIAGNOSIS_DIM
SET PRIM_DIAG_LEVEL_1 = ''
GO

