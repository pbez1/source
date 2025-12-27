
-- =========================================================
-- TSQL to update CLAIM_FACT records where 
-- DRUG_KEY needs to be reset
--
-- Jody Pilsworth // 2/24/2011
--  ** Note - works best to set SSMS SQL Results to Text
-- =========================================================

IF OBJECT_ID('tempdb.dbo.#TempUpdate') IS NOT NULL
	DROP TABLE #TempUpdate

Create Table #TempUpdate
(
	CLAIM_ID varchar(25) Null
	,DRUG_KEY integer Null
	,NDC varchar(12) Null
	,NDC_CODE varchar(12) Null
)

-- Creating temp table to update from due to collation conflict between PSE and HPXR
Insert Into #TempUpdate
Select 
	RF.CLAIM_ID,RF.DRUG_KEY,RX.NDC,DD.NDC_CODE 
From 
	dbo.RXCLAIMLINE_FACT AS RF
		Inner Join PSE.dbo.ClaimRx AS RX
			ON RF.CLAIM_ID = RX.CLCL_ID
		Inner Join dbo.DRUG_DIM AS DD
			ON RF.DRUG_KEY = DD.DRUG_KEY

-- Update SQL:
Update dbo.RXCLAIMLINE_FACT
Set 
	DRUG_KEY = DD.DRUG_KEY
From 
	dbo.RXCLAIMLINE_FACT AS RF
		Inner Join (Select * From #TempUpdate Where NDC <> NDC_CODE) AS U
			ON RF.CLAIM_ID = U.CLAIM_ID
		Inner Join dbo.DRUG_DIM AS DD
			ON U.NDC = DD.NDC_CODE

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


-- =============================================
-- Testing:

--Select *
--From #TempUpdate
--Where NDC <> NDC_CODE

--Select RF.CLAIM_ID,U.DRUG_KEY,DD.DRUG_KEY
--From 
--	dbo.RXCLAIMLINE_FACT AS RF
--		Inner Join (Select * From #TempUpdate Where NDC <> NDC_CODE) AS U
--			ON RF.CLAIM_ID = U.CLAIM_ID
--		Inner Join dbo.DRUG_DIM AS DD
--			ON U.NDC = DD.NDC_CODE
 
