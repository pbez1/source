
-- Adding new fields to stage.ClaimRx due to CCS-431
ALTER TABLE stage.ClaimRx
ADD 
	AverageWholesalePrice DECIMAL(9,5),		-- 10/28/2009 Changed from Money datatype
	PharmacyIDCode VARCHAR(2),
	PharmacyID VARCHAR(15),
	PrescriberQualifier VARCHAR(2),
	PrescriberNumber VARCHAR(15)
GO

