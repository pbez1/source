use HPXR
GO

--add new column to RXCLAIMLINE_FACT
--used to distinguish the actual CLCL_ID
ALTER TABLE dbo.RXCLAIMLINE_FACT
ADD FULL_CLAIM_ID varchar(20)
GO

UPDATE dbo.RXCLAIMLINE_FACT
set FULL_CLAIM_ID = ''
GO

--select top 100 * from RXCLAIMLINE_DIM



