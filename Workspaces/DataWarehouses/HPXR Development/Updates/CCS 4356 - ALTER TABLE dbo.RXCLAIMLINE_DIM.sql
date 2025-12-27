use HPXR
GO

--add new column to RXCLAIMLINE_DIM
--used to distinguish adjustment records between claims
ALTER TABLE dbo.RXCLAIMLINE_DIM
ADD DS_ADJ_ID varchar(2)
GO

UPDATE dbo.RXCLAIMLINE_DIM
set DS_ADJ_ID = ''
GO

--select top 100 * from RXCLAIMLINE_DIM



