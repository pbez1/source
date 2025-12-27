
-- Widening HPXR Taarget field due to the impending widening 
-- of the Source PSE.dbo.ClaimRx.RxNumber field
-- from varchar(7) to varchar(15)

ALTER TABLE HPXR.dbo.RXCLAIMLINE_FACT
ALTER COLUMN PRESCRIPTIONID varchar(20)
GO

ALTER TABLE HPXR.stage.ClaimRx
ALTER COLUMN RxNumber varchar(15)
GO

