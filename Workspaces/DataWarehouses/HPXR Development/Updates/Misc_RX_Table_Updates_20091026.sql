
-- Updating/Truncating so conversion doesn't fail
Update dbo.RXCLAIMLINE_FACT
Set AWP_AMT = 0
Where AWP_AMT > 0
GO

Truncate Table stage.ClaimRx
GO

-- Change RXCLAIMLINE_FACT
Alter Table dbo.RXCLAIMLINE_FACT
Alter Column AWP_AMT decimal(9,5)
GO

-- Change stage.ClaimRx
Alter Table stage.ClaimRx
Alter Column AverageWholesalePrice decimal(9,5)
GO
