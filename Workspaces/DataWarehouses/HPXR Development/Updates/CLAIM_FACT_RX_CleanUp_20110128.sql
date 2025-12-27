
USE HPXR
GO

-- =========================================================
-- TSQL to update CLAIM_FACT records where 
-- DRUG_KEY and RXCLAIMLINE_KEY have not been set correctly
--
-- Jody Pilsworth // 1/28/2011
--  ** Note - works best to set SSMS SQL Results to Text
-- =========================================================

-- Record Count to Update:
Print ''
Print 'CLAIM_FACT Records to Update'
Print '----------------------------'
Select 
	Count(CF.CLAIM_ID) AS 'RecordCountToUpdate'
From 
	dbo.CLAIM_FACT AS CF
		Inner Join dbo.RXCLAIMLINE_FACT AS RF
			ON CF.CLAIM_ID = RF.CLAIM_ID
Where
	CF.DRUG_KEY <> RF.DRUG_KEY
	OR CF.RXCLAIMLINE_KEY <> RF.RXCLAIMLINE_KEY
Print '----------------------------'
Print ''

-- Update SQL:
Print ''
Print 'CLAIM_FACT Records Updated'
Print '--------------------------'
Update dbo.CLAIM_FACT
Set 
	DRUG_KEY = RF.DRUG_KEY,
	RXCLAIMLINE_KEY = RF.RXCLAIMLINE_KEY
From 
	dbo.CLAIM_FACT AS CF
		Inner Join dbo.RXCLAIMLINE_FACT AS RF
			ON CF.CLAIM_ID = RF.CLAIM_ID
Where
	CF.DRUG_KEY <> RF.DRUG_KEY
	OR CF.RXCLAIMLINE_KEY <> RF.RXCLAIMLINE_KEY
Print '--------------------------'


-- ================================================

-- Testing:

--Select 
--	CF.CLAIM_ID
--	,CF.CLAIM_NUM
--	,CF.DRUG_KEY
--	,CF.RXCLAIMLINE_KEY
--	,RF.DRUG_KEY
--	,RF.RXCLAIMLINE_KEY
--From 
--	dbo.CLAIM_FACT AS CF
--		Inner Join dbo.RXCLAIMLINE_FACT AS RF
--			ON CF.CLAIM_ID = RF.CLAIM_ID
--Where
--	CF.DRUG_KEY <> RF.DRUG_KEY
--	OR CF.RXCLAIMLINE_KEY <> RF.RXCLAIMLINE_KEY

-- PineDV\Reporting = 19379
-- AspenQA2 = 19850