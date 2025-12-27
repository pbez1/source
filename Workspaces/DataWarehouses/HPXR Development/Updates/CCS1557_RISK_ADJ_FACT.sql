
USE HPXR
GO

-- RISK_ADJ_FACT Changes:
ALTER TABLE dbo.RISK_ADJ_FACT
ADD PAID_DT_KEY integer NULL
GO
UPDATE dbo.RISK_ADJ_FACT
SET PAID_DT_KEY = 0
GO
ALTER TABLE dbo.RISK_ADJ_FACT
ALTER COLUMN PAID_DT_KEY integer NOT NULL
GO
ALTER TABLE dbo.RISK_ADJ_FACT
ADD PAID_YRMO integer NULL
GO

--========================================================================

-- Testing:

--Select
--	S.CMS_FILE_NAME
--	,S.CONTRACT_NUM
--	,S.RUN_DT
--	,S.PAYMENT_YRMO
--	,S.RECORD_COUNT AS SubmittedRecordCount
--	,Count(D.CMS_FILE_NAME) AS LoadedRecordCount 
--	,S.RECORD_COUNT - Count(D.CMS_FILE_NAME) AS RecordCountDifference 
--From 
--	stage.CMS_HCCMODD_SUMMARY AS S
--		Inner Join stage.CMS_HCCMODD AS D ON S.CMS_FILE_NAME = D.CMS_FILE_NAME
--Group By 
--	S.CMS_FILE_NAME
--	,S.CONTRACT_NUM
--	,S.RUN_DT
--	,S.PAYMENT_YRMO
--	,S.RECORD_COUNT
--Order By
--	S.CMS_FILE_NAME

--Select * From dbo.DATE_DIM
