Use HPXR
GO

--PVF10023

-- Assessing the Impact
--Select * From HPXR.dbo.PRODUCT_DIM Where PROD_ID IN ('PVF10023')
--PROD_KEY	PROD_ID	PROD_DESC	PROD_CAT_CD	PROD_CAT_DESC
--638672	PVF10023	Vision 10/150;0709		
--651642	PVF10023	Vision 10/150;0709	K	Pharmacy
--639257	PVF10023	Vision 10/150;0709	V	Vision Product

--Select 'PRODUCT_DIM',PROD_KEY,Count(*) From PRODUCT_DIM Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'ACCOUNTING_FACT',PROD_KEY,Count(*) From ACCOUNTING_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'ALT_FUND_FACT',PROD_KEY,Count(*) From ALT_FUND_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'AUTHORIZATION_FACT',PROD_KEY,Count(*) From AUTHORIZATION_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'BENEFIT_SUMM',PROD_KEY,Count(*) From BENEFIT_SUMM Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'BILLING_FACT',DETAIL_LVL_CD,PROD_KEY,Count(*) From BILLING_FACT Where PROD_KEY IN (651642) Group By DETAIL_LVL_CD,PROD_KEY Order By DETAIL_LVL_CD,PROD_KEY
--Select 'CAPITATION_FACT',PROD_KEY,Count(*) From CAPITATION_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'CLAIM_FACT',PROD_KEY,Count(*) From CLAIM_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'COMMISSION_FACT',PROD_KEY,Count(*) From COMMISSION_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'CUSTSERV_FACT',PROD_KEY,Count(*) From CUSTSERV_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'ELIG_MO_FACT',PROD_KEY,Count(*) From ELIG_MO_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'ELIGIBILITY_FACT',PROD_KEY,Count(*) From ELIGIBILITY_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--Select 'PaidBasisBILLING_FACT',PROD_KEY,Count(*) From PaidBasisBILLING_FACT Where PROD_KEY IN (651642) Group By PROD_KEY Order By PROD_KEY
--GO

-- Assessing all discrepencies:
--Select PROD_KEY,PROD_ID, PROD_DESC, PROD_CAT_CD, PROD_CAT_DESC
--From dbo.PRODUCT_DIM
--Where PROD_ID IN (Select PROD_ID From dbo.PRODUCT_DIM Where PROD_CAT_CD <> '' Group By PROD_ID Having Count(PROD_ID)>1) AND PROD_ID <> '' AND PROD_CAT_CD <> ''
--Order By PROD_ID, PROD_CAT_CD
--GO

-- Generic Update Statement
--Update dbo.
--Set PROD_KEY = 
--Where PROD_KEY = 


-- Issue: Need to swap PROD_KEY 650301 for 648453 and then Delete PRODUCT_DIM record with PROD_KEY = 650301

-- Update to Correct Keys
Update dbo.ACCOUNTING_FACT	-- 18743 prodQA records, 0 Prod records
Set PROD_KEY = 639257
Where PROD_KEY = 651642
GO
Update dbo.BILLING_FACT	-- 75322 prodQA records, 75317 prod records
Set PROD_KEY = 639257
Where PROD_KEY = 651642
GO
Update dbo.PaidBasisBILLING_FACT    -- 92870 prodQA records, 96166 prod records
Set PROD_KEY = 639257
Where PROD_KEY = 651642
GO
--Update dbo.CAPITATION_FACT	-- 166 prod records
--Set PROD_KEY = 639257
--Where PROD_KEY = 651642
--GO
--Update dbo.ELIG_MO_FACT	-- 8 prod records
--Set PROD_KEY = 633908
--Where PROD_KEY = 630357
--GO
--Update dbo.ELIG_MO_FACT	-- 1 prod record
--Set PROD_KEY = 634137
--Where PROD_KEY = 634136
--GO
--Update dbo.ELIGIBILITY_FACT	-- 8 prod records
--Set PROD_KEY = 633908
--Where PROD_KEY = 630357
--GO
--Update dbo.ELIGIBILITY_FACT	-- 4 prod records
--Set PROD_KEY = 634137
--Where PROD_KEY = 634136
--GO

--Delete dbo.ELIG_MO_FACT	-- 9 prod records
--Where PROD_KEY IN (630357,634136)
--GO
--Delete dbo.ELIGIBILITY_FACT	-- 12 prod records
--Where PROD_KEY IN (630357,634136)
--GO


-- Delete Inaccurate Entries
Delete dbo.PRODUCT_DIM
Where PROD_KEY IN (651642)
GO



