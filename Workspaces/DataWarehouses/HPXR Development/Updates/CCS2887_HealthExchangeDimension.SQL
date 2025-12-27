
/*

Script: CCS2887_HealthExchangeDimension.SQL
Developer:  Jody Pilsworth
Date:  12/24/2013

Purpose:  Script to create the HPXR Health Exchange Dimension 
		  and to add foreign keys to appropriate Face tables

		  Add MEES/MESU data tyo Eligibility Dim/Fact

		  Add the BILL_GRP_ID key directly to the billing fact tables (BILLING_FACT, PaidBasisBILLING_FACT, ACCOUNTING_FACT, and RECEIPT_FACT

Health Exchange Dim (SCD Type 2):
•	Grain/Columns
	o	Exchange Channel  ID/NAME  (Ex. CO, FEDEX)
	o	Exchange ID/NAME  (Ex. ORHX,IDHX,MTHX)
	o	Exchange Plan ID/NAME  (Ex. HIOS ID = 60597ID0150003-01)
	o	Exchange Network ID/NAME  (Ex. IDN002/BrightPath)
	o	Exchange Metal CD/NAME  (Ex. Bronze, Silver, Gold)
	o	Exchange Plan Type CD/DESC  (Ex. I/Individual, G/Group)
	o	Exchange In/Out CD/DESC  (Ex. I/In, O/Out))
	o	Exchange Sponsor Type CD/DESC  (Ex. I/Individual, G/Small Group) – Dup data??
	o	Row Start/End Date
	o	Row Current Indicator CD/NAME

Change Log:
12/24/2013	JEP	Created
01/07/2014	JEP	Commented out start and endate fields, and the current indicator
01/08/2014	JEP	Add HIX_KEY and FK to ELIGIBILITY_FACT
01/10/2014	JEP	Added Exchange fields to PRODUCT_DIM

*/

USE HPXR
GO

IF OBJECT_ID('dbo.HEALTH_EXCHANGE_DIM') IS NOT NULL Drop Table dbo.HEALTH_EXCHANGE_DIM;
GO
CREATE TABLE dbo.HEALTH_EXCHANGE_DIM
(
	HIX_KEY						INTEGER NOT NULL Primary Key,
	HIX_ID						VARCHAR(20) NOT NULL, 
	HIX_NAME					VARCHAR(100) NOT NULL, 
	HIX_CHANNEL_ID				VARCHAR(20) NOT NULL, 
	HIX_CHANNEL_NAME			VARCHAR(100) NOT NULL, 
	HIX_PLAN_ID					VARCHAR(20) NOT NULL, 
	HIX_PLAN_NAME				VARCHAR(100) NOT NULL, 
	HIX_NETWORK_ID				VARCHAR(20) NOT NULL, 
	HIX_NETWORK_NAME			VARCHAR(100) NOT NULL, 
	HIX_METAL_CD				VARCHAR(20) NOT NULL, 
	HIX_METAL_DESC				VARCHAR(100) NOT NULL, 
	HIX_PLAN_TYPE_CD			VARCHAR(20) NOT NULL, 
	HIX_PLAN_TYPE_DESC			VARCHAR(100) NOT NULL, 
	HIX_IN_OUT_CD				VARCHAR(20) NOT NULL, 
	HIX_IN_OUT_DESC				VARCHAR(100) NOT NULL, 
	HIX_SPONSOR_TYPE_CD			VARCHAR(20) NOT NULL, 
	HIX_SPONSOR_TYPE_DESC		VARCHAR(100) NOT NULL, 
	--HIX_START_DT				DATETIME NOT NULL,
	--HIX_END_DT					DATETIME NOT NULL,
	--HIX_CURRENT_IND				CHAR(1) NOT NULL,
	INS_AUDIT_KEY				INTEGER NOT NULL,
	UPD_AUDIT_KEY				INTEGER NOT NULL		
)
GO

-- ===================================================================================
-- Query to populate initial record (remember to add to sproc - PR_LOAD_DEFAULT_ROWS):
-- ===================================================================================

DECLARE
    @v_default_code 		VARCHAR(100),
    @v_default_code_short 	VARCHAR(100),
    @v_default_code_tiny 	VARCHAR(100),
    @v_default_date 		VARCHAR(100),
    @v_default_desc 		VARCHAR(100),
    @v_default_date_key 	VARCHAR(100),
    @v_default_eff_date 	VARCHAR(100),
    @v_default_eff_dt_key 	VARCHAR(100),
    @v_default_int 			VARCHAR(100),
    @v_default_name 		VARCHAR(100),
    @v_default_srckey 		VARCHAR(100),
    @v_default_term_date 	VARCHAR(100),
    @v_default_term_dt_key 	VARCHAR(100)

SELECT @v_default_code = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE'
SELECT @v_default_code_short = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE_SHORT'
SELECT @v_default_code_tiny = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE_TINY'
SELECT @v_default_date = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DATE'
SELECT @v_default_desc = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DESC'
SELECT @v_default_date_key = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DT_KEY'
SELECT @v_default_eff_date = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_EFF_DATE'
SELECT @v_default_eff_dt_key = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_EFF_DT_KEY'
SELECT @v_default_int = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_INT'
SELECT @v_default_name = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_NAME'
SELECT @v_default_srckey = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_SRCKEY'
SELECT @v_default_term_date = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_TERM_DATE'
SELECT @v_default_term_dt_key = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_TERM_DT_KEY'

IF (SELECT COUNT(*) FROM dbo.HEALTH_EXCHANGE_DIM WHERE HIX_KEY = 0) = 0
	BEGIN
		INSERT INTO dbo.HEALTH_EXCHANGE_DIM
		(
			HIX_KEY
			,HIX_ID
			,HIX_NAME
			,HIX_CHANNEL_ID
			,HIX_CHANNEL_NAME
			,HIX_PLAN_ID
			,HIX_PLAN_NAME
			,HIX_NETWORK_ID
			,HIX_NETWORK_NAME
			,HIX_METAL_CD
			,HIX_METAL_DESC
			,HIX_PLAN_TYPE_CD
			,HIX_PLAN_TYPE_DESC
			,HIX_IN_OUT_CD
			,HIX_IN_OUT_DESC
			,HIX_SPONSOR_TYPE_CD
			,HIX_SPONSOR_TYPE_DESC
			--,HIX_START_DT
			--,HIX_END_DT
			--,HIX_CURRENT_IND
			,INS_AUDIT_KEY
			,UPD_AUDIT_KEY
		)
		VALUES
		(
			0      --HIX_KEY
			,@v_default_code    --HIX_ID
			,@v_default_name    --HIX_NAME
			,@v_default_code_short    --HIX_CHANNEL_ID
			,@v_default_name    --HIX_CHANNEL_NAME
			,@v_default_code    --HIX_PLAN_ID
			,@v_default_name    --HIX_PLAN_NAME
			,@v_default_code_short    --HIX_NETWORK_ID
			,@v_default_name    --HIX_NETWORK_NAME
			,@v_default_code_tiny    --HIX_METAL_CD
			,@v_default_desc    --HIX_METAL_DESC
			,@v_default_code_tiny    --HIX_PLAN_TYPE_CD
			,@v_default_desc    --HIX_PLAN_TYPE_DESC
			,@v_default_code_tiny    --HIX_IN_OUT_CD
			,@v_default_desc    --HIX_IN_OUT_DESC
			,@v_default_code_tiny    --HIX_SPONSOR_TYPE_CD
			,@v_default_desc    --HIX_SPONSOR_TYPE_DESC
			--,@v_default_eff_date    --HIX_START_DT
			--,'12/31/9999'    --HIX_END_DT
			--,@v_default_code_tiny    --HIX_CURRENT_IND
			,0     --INS_AUDIT_KEY
			,0	   --UPD_AUDIT_KEY
		)
	
	
	END 
GO


-- ADD HIX_KEY to Eligibility Fact
-- ===============================

ALTER TABLE dbo.ELIGIBILITY_FACT
ADD HIX_KEY integer NULL
GO
UPDATE dbo.ELIGIBILITY_FACT
SET HIX_KEY = 0
GO
ALTER TABLE dbo.ELIGIBILITY_FACT
ALTER COLUMN HIX_KEY integer NOT NULL
GO
ALTER TABLE dbo.ELIGIBILITY_FACT
ADD CONSTRAINT  ELGTYFACT_HIX_KEY_FK FOREIGN KEY (HIX_KEY) REFERENCES HEALTH_EXCHANGE_DIM(HIX_KEY)
go

-- Testing:  Select * From dbo.ELIGIBILITY_FACT


-- Adding PRODUCT_DIM Exchange Fields
-- ==================================

ALTER TABLE dbo.PRODUCT_DIM
ADD HIX_METAL_CD VARCHAR(20) NULL 
ALTER TABLE dbo.PRODUCT_DIM
ADD HIX_METAL_DESC VARCHAR(100) NULL 
ALTER TABLE dbo.PRODUCT_DIM
ADD HIX_PLAN_ID VARCHAR(20) NULL
GO
UPDATE dbo.PRODUCT_DIM
SET HIX_METAL_CD = ''
    ,HIX_METAL_DESC = ''
	,HIX_PLAN_ID = ''
GO
ALTER TABLE dbo.PRODUCT_DIM
ALTER COLUMN HIX_METAL_CD VARCHAR(20) NOT NULL 
ALTER TABLE dbo.PRODUCT_DIM
ALTER COLUMN HIX_METAL_DESC VARCHAR(100) NOT NULL 
ALTER TABLE dbo.PRODUCT_DIM
ALTER COLUMN HIX_PLAN_ID VARCHAR(20) NOT NULL
GO
UPDATE dbo.PRODUCT_DIM
SET MKTG_PROD_DESC = ''
WHERE MKTG_PROD_DESC IS NULL
GO
ALTER TABLE dbo.PRODUCT_DIM
ALTER COLUMN MKTG_PROD_DESC VARCHAR(100) NOT NULL
GO


-- Testing: Select * From dbo.PRODUCT_DIM Where MKTG_PROD_DESC is null



-- Select * From dbo.HEALTH_EXCHANGE_DIM

--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE_SHORT'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE_TINY'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DATE'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DESC'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DT_KEY'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_EFF_DATE'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_EFF_DT_KEY'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_INT'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_NAME'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_SRCKEY'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_TERM_DATE'
--SELECT PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_TERM_DT_KEY'


-- ========================================
-- Testing the new dimension table Sources:
-- ========================================

-- Channel and Exchange descriptions
--Select *
--From FACETS.dbo.CMC_ENCH_DESC
--Select *
--From FACETS.dbo.CMC_ENEX_DESC

--Select 

--From 
--	(
--		Select Distinct [ExchangeID],[ExchangeNetworkID],[ExchangeNetworkName],[EffectiveDt],[TermDt]	
--		From [dbo].[aaExchangeNetworkXwalk]
--	)

--	(
--		Select Distinct ,,,,,
--		From [dbo].[aaExchangeNetworkPlanXwalk]
--	)


--Select * From [dbo].[aaExchangePlanXwalk]

--Select 
--	EPX.*
--	,ENPX.*
--	,ENX.*
--From 
--	[dbo].[aaExchangePlanXwalk] AS EPX
--	--FULL OUTER JOIN [dbo].[aaExchangeNetworkPlanXwalk] AS ENPX
--	LEFT JOIN [dbo].[aaExchangeNetworkPlanXwalk] AS ENPX
--		ON EPX.[ExchangeID] = ENPX.[ExchangeID]
--			AND EPX.[ExchangePlanID] = ENPX.[ExchangePlanID]
--			AND EPX.[EffectiveDt] <= ENPX.[TermDt]
--			AND EPX.[TermDt] >= ENPX.[EffectiveDt]
--	--LEFT JOIN [dbo].[aaExchangeNetworkXwalk] AS ENX
--	LEFT JOIN (Select Distinct [ExchangeID],[ExchangeNetworkID],[ExchangeNetworkName],[EffectiveDt],[TermDt] From [dbo].[aaExchangeNetworkXwalk]) AS ENX
--		ON ENPX.[ExchangeID] = ENX.[ExchangeID]
--			AND ENPX.[ExchangeNetworkID] = ENX.[ExchangeNetworkID]
--			AND ENPX.[EffectiveDt] <= ENX.[TermDt]
--			AND ENPX.[TermDt] >= ENX.[EffectiveDt]




