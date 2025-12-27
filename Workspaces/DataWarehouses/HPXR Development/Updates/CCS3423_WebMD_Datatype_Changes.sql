

-- ===================================================================
-- HPXR Schema Update script: CCS3423_WebMD_Datatype_Changes.SQL
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	5/19/2014		Created
--
-- ===================================================================

USE HPXR
GO

ALTER TABLE dbo.WEBMD_HQ
ALTER COLUMN TotalCholesterolLevel decimal(18,6) null
GO

ALTER TABLE dbo.WEBMD_HQ
ALTER COLUMN TriglycerideLevel decimal(18,6) null
GO


-- Testing:  Select * From dbo.IBNR_COMPLETION_FACTOR