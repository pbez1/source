
-- ===================================================================
-- HPXR Schema Update script: CCS2179_HPXR_SequestrationLogic.SQL
-- Purpose: To add Sequestration 2% logic to HPXR CLAIM_FACT ETL for medicare
--		* Adding/populating 2 new columns to house original risk withhold
--		* Assessing and removing sequestration 2% amounts from 
--		  current CLAIM_FACT med medicare claims 
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	4/26/2013		Created
-- Pilsworth	4/27/2013		Ready for QA Testing
-- Pilsworth	4/29/2013		Ready for Prod
-- ===================================================================


USE HPXR
GO

-- Adding/populating 2 new columns to house original risk withhold
ALTER TABLE dbo.CLAIM_FACT
ADD ORIG_RSK_WTHD_AMT money null
GO
ALTER TABLE dbo.CLAIM_FACT
ADD ADJ_ORIG_RSK_WTHD_AMT money null
GO
UPDATE dbo.CLAIM_FACT
SET ORIG_RSK_WTHD_AMT = RSK_WTHD_AMT,
	ADJ_ORIG_RSK_WTHD_AMT = ADJ_RSK_WTHD_AMT
GO

-- Assessing and removing sequestration 2% amounts from current CLAIM_FACT med medicare claims 
-- NOTE!!  This part should be run at off hours in prod and the Claims Adj ETL needs to run after this script!

-- Create Temp Table of target claims and sequester withhold amount
--Drop Table #SEQ2PCT
Select Distinct
	CLCL.CLCL_ID
	,CDML.CDML_SEQ_NO
	--,GRGR.CICI_ID
	--,CLCL.CLCL_CL_TYPE
	--,CLCL.CLCL_CL_SUB_TYPE
	--,CLCL.CSPD_CAT
	--,CLCL.CLCL_CUR_STS
	--,CDML.CDML_CUR_STS
	--,CDML.CDML_FROM_DT
	--,CDML.CDML_ALLOW
	--,CDML.CDML_COPAY_AMT
	--,CDML.CDML_COINS_AMT
	--,CDML.CDML_DED_AMT
	,CDML.CDML_PAID_AMT
	,CDML.CDML_RISK_WH_AMT
	,AGAG.AGAG_RWH_PCT
	,CASE
		WHEN AGAG.AGAG_RWH_PCT = 2.00 THEN CDML.CDML_RISK_WH_AMT
		WHEN AGAG.AGAG_RWH_PCT = 11.80 THEN ROUND(.02 * CDML.CDML_PAID_AMT,2)
		ELSE 0
	 END AS SEQUESTER_WH_AMT
Into #SEQ2PCT
From 
	FACETS.dbo.CMC_CLCL_CLAIM AS CLCL
		Inner Join FACETS.dbo.CMC_GRGR_GROUP AS GRGR ON CLCL.GRGR_CK = GRGR.GRGR_CK
		Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CDML ON CLCL.CLCL_ID = CDML.CLCL_ID
		Left Join FACETS.dbo.CMC_AGAG_AGREEMENT AS AGAG ON CLCL.AGAG_ID = AGAG.AGAG_ID AND CLCL.CLCL_LOW_SVC_DT Between AGAG.AGAG_EFF_DT And AGAG.AGAG_TERM_DT
		--Left Join FACETS.dbo.CMC_AGAG_AGREEMENT AS AGAG 
		--	ON CLCL.AGAG_ID = AGAG.AGAG_ID 
		--		AND CLCL.CLCL_LOW_SVC_DT <= AGAG.AGAG_TERM_DT
		--		AND CLCL.CLCL_HIGH_SVC_DT >= AGAG.AGAG_EFF_DT
Where
	GRGR.CICI_ID = 'GA'
	AND CLCL.CLCL_CL_TYPE = 'M'
	AND CLCL.CSPD_CAT <> 'K'
	AND CDML.CDML_FROM_DT >= '4/1/2013'
	AND CDML.CDML_RISK_WH_AMT > 0 
Order By AGAG.AGAG_RWH_PCT DESC

-- Select Count(*) From #SEQ2PCT 
-- Select * From #SEQ2PCT 
-- Prod 63467
-- QA ?
-- Dev 0

-- Updating HPXR CLAIM_FACT columns
Update CF
Set
	CLAIM_PD_AMT = CF.CLAIM_PD_AMT - S.SEQUESTER_WH_AMT
	,ADJ_CLAIM_PD_AMT = CF.CLAIM_PD_AMT - S.SEQUESTER_WH_AMT
	,RSK_WTHD_AMT = CF.RSK_WTHD_AMT - S.SEQUESTER_WH_AMT
	,ADJ_RSK_WTHD_AMT = CF.RSK_WTHD_AMT - S.SEQUESTER_WH_AMT
From 
	dbo.CLAIM_FACT AS CF
	Inner Join #SEQ2PCT AS S
		ON CF.CLAIM_ID = S.CLCL_ID
			AND CF.CLAIM_NUM = S.CDML_SEQ_NO

-- Testing:
--Select
--	CF.CLAIM_ID
--	,CF.CLAIM_NUM
--	,CF.CLAIM_PD_AMT
--	,CF.ORIG_CLAIM_PD_AMT
--	,CF.RSK_WTHD_AMT
--	,CF.ORIG_RSK_WTHD_AMT
--	,S.AGAG_RWH_PCT
--	,S.SEQUESTER_WH_AMT
--	,CF.INS_AUDIT_KEY
--	,CF.UPD_AUDIT_KEY
--From 
--	dbo.CLAIM_FACT AS CF
--	Inner Join #SEQ2PCT AS S
--		ON CF.CLAIM_ID = S.CLCL_ID
--			AND CF.CLAIM_NUM = S.CDML_SEQ_NO
--Where
--	CF.CLAIM_ID IN ('137088351300','137088653700')

--Select * From stage.