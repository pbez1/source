USE HPXR
GO
-- Bumped HEDIS_PSE_ClaimRx.RxNumber to varchar(15)
ALTER TABLE HEDIS_PSE_ClaimRx
ALTER COLUMN RxNumber varchar(15) NULL
GO