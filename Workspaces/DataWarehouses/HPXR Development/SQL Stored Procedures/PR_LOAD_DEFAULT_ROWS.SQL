USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[PR_LOAD_DEFAULT_ROWS]    Script Date: 8/15/2016 8:11:10 AM ******/
DROP PROCEDURE [dbo].[PR_LOAD_DEFAULT_ROWS]
GO

/****** Object:  StoredProcedure [dbo].[PR_LOAD_DEFAULT_ROWS]    Script Date: 8/15/2016 8:11:10 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[PR_LOAD_DEFAULT_ROWS]
-- exec PR_LOAD_DEFAULT_ROWS
AS

-- ==========================================================================
-- Name: PR_LOAD_DEFAULT_ROWS.SQL
-- Auth: Stefan Estus (TriZetto)
-- Date: 08/23/2006
-- Desc: Stored procedure to truncate/delete HPXR tables used in the ETL load.
--
-- Mods:
-- Auth:        Date:       Desc:
-- Estus        08/23/2006  Creation.
-- Estus        10/11/2006  Added CHECK_DIM and PAYEE_DIM.
-- Estus        10/12/2006  Added REDUCTION_DIM and GROUP_ADMIN_DIM
-- Estus        10/20/2006  Made changes for COMMENT_DIM.
-- Estus        10/24/2006  Removed 1753 entry and put in Dates.dat.
--                          Added PCP_DIM.
-- Estus        12/06/2006  Changed for HPXRv431.5.10s.
-- Estus        12/28/2006  Changed for HPXRv431.5.11s.
-- Estus        01/08/2007  Changed for HPXRv431.5.12s.
-- Estus        02/17/2007  Changed for HPXRv431.5.13s.
-- Frueh        04/11/2007  Changed for HPXRv431.5.16s.
-- Estus        05/09/2007  Changed for HPXRv431.5.18s.
-- Frueh        06/18/2007  Changed for HPXRv431.5.23s.(with PSE descriptions)
-- Pilsworth    02/12/2008  Changed for HPXRv431.5.26s.
-- Pilsworth    03/21/2008  Changed for HPXRv431.5.27s.
-- Pilsworth    04/24/2008  Changed for HPXRv431.5.28s.
--							* Modified BILLING_DIM
-- Pilsworth    04/28/2008  Changed for HPXRv431.5.28s.
--							* Added SUB_EMPLOYMENT
-- Pilsworth    05/09/2008  Changed for HPXRv431.5.28s.
--							* Added dbo.ALT_FUND_DIM and dbo.AFA_BILLING_DIM
-- Pilsworth    05/13/2008  Changed for HPXRv431.5.28s.
--							* Added dbo.ACCUMULATOR_DIM
-- Pilsworth    05/14/2008  Changed for HPXRv431.5.28s.
--							* Modified dbo.CAPITATION_DIM
-- Pilsworth    02/05/2009  Modified dbo.DRG_DIM
-- Pilsworth    07/27/2009  Modified dbo.CLAIM_LINE_DIM
-- Pilsworth	08/12/2009	Modified dbo.USER_DIM
-- Pilsworth	09/16/2009	Commented out dbo.RXCLAIMPROFILE_DIM and dbo.RX_CLAIM_IND_DIM
--							Added dbo.RXCLAIMLINE_DIM
-- Pilsworth	10/08/2009	Modified dbo.MEMBER_DIM, added EMAIL and PRIVACY_IND
-- Pilsworth	10/28/2009	Modified and added to entries for ClaimRx descriptions
-- Pilsworth	11/05/2009	Modified LETTER_DIM to add LETTER_TYPE_DESC; Modified RXCLAIMLINE_DIM to add 3 new fields
-- Pilsworth	03/17/2010	Commented out dbo.DISALLOW_ITEM_BRIDGE
-- Pilsworth	06/12/2010	Modified Commission/Claim/Member Dim for added fields
-- Pilsworth	09/21/2010	Updated GROUP_SUBGRP_DIM for new field(s)
-- Pilsworth	10/09/2010	Updated DRUG_DIM for new fields and one dropped field
-- Pilsworth	11/30/2010	Updated DRUG_DIM for new field (DRUG_CLASS_DESC)
-- Pilsworth	12/03/2010	Commented out dbo.PROVIDER_NETWORK_DIM
-- Pilsworth	02/10/2011	Added dbo.PROVIDER_DIM new fields CLAIM_EFT_CD/CLAIM_EFT_DESC
-- Pilsworth	03/24/2011	Added new Medicare tables and modified MEMBER_DIM
-- Pilsworth	04/05/2011	Commented out medicate additions until they get promoted
-- Pilsworth	04/06/2011	UnComment Medicare additions for ProjectQA Deployment
-- Pilsworth	04/14/2011	Changed CODE_MGT entry for 'ClaimRx', 'ClaimType', 'RV', 'Reversals'
-- Pilsworth	04/29/2011	Added new Area fields for GROUP_SUBGRP_DIM and LINEOFBUS_DIM
-- Pilsworth	07/07/2011	Added new fields for RXCLAIMLINE_DIM
-- Pilsworth	08/28/2011	Added new ESI Rx Entries
-- Pilsworth	08/30/2011	Modified DRUG_DIM for new field
-- Pilsworth	09/02/2011	Added new entries for ClaimRx CODE_MGT entries
-- Pilsworth	09/20/2011	Added PHARMACY_STORE_DIM
-- Pilsworth	11/11/2011	Added entry for new field to COMMENT_DIM.INDIVIDUAL_ONLY_IND char(1) NULL
-- Pilsworth	01/24/2012	Added MEMBER_DIM.MASTER_MEM_ID
-- James Hanson	04/04/2012	Added PROVIDER_DIM.TAXONOMY_CD
-- Pilsworth	04/23/2012	Modified DIAGNOSIS_DIM, added default DIAG_CD_DESC
-- James Hanson	06/12/2012	Updated GROUP_SUBGRP_DIM for new field(s)
-- Pilsworth	06/18/2012	Modify DIAGNOSIS_DIM to accomodate Facets 5 Upgrade elements:
							--1. Remove DIAG_CD_TYPE_CD
							--2. Add DIAG_TYPE_CD varchar(10)
							--3. Add DIAG_TYPE_DESC varchar(100)
							--4. Add DIAG_TYPE_IND varchar(10)
-- Pilsworth	12/11/2012	Modify RISK_ADJ_DIM and Added new RISK_FACTOR_DIM entries
-- James Hanson	01/23/2013	Added in Codes for New Caremark Pal format that don't map to old Caremark format
-- Pilsworth	02/05/2013	Added default row population for dbo.TIER_DIM
-- Pilsworth	02/12/2013	Commented out default row population for RISK_ADJ_DIM, RISK_FACTOR_DIM, dbo.TIER_DIM temporarily for Caremark deployment to prod
-- Pilsworth	02/14/2013	UnCommented out default row population for RISK_ADJ_DIM, dbo.TIER_DIM, and added new fields to COMMISSION_DIM for ProdQA deployments
-- Pilsworth	02/21/2013	Added new fields to MEMBER_DIM default row (CCS1989)
-- Pilsworth	02/26/2013	Commented out default row population for RISK_ADJ_DIM, RISK_FACTOR_DIM, TIER_DIM temporarily for deployment to prod
-- Pilsworth	03/04/2013	For ProdQA - UnCommented out default row population for RISK_ADJ_DIM, dbo.TIER_DIM
-- Pilsworth	05/29/2013	Commented out default row population for RISK_ADJ_DIM (changed to earlier version), RISK_FACTOR_DIM, TIER_DIM temporarily for deployment to prod
-- Pilsworth	06/05/2013	For ProdQA - UnCommented out default row population for RISK_ADJ_DIM (changed to current version), RISK_FACTOR_DIM, TIER_DIM
-- Pilsworth	07/03/2013	Added DIAGNOSIS_DIM.PRIM_DIAG_LEVEL_1  
-- Pilsworth	07/10/2013	Added new fields for CAPITATION_DIM
-- Pilsworth	07/16/2013	Backed out default row population for RISK_ADJ_DIM (changed to earlier version), RISK_FACTOR_DIM, TIER_DIM, and DIAGNOSIS_DIM temporarily for deployment to prod
-- Pilsworth	07/16/2013	CCS1858 for Prod - Reapplying changes for RISK_ADJ_DIM, RISK_FACTOR_DIM, TIER_DIM.  
--							Note leaving DIAGNOSIS_DIM change out temporarily still for deployment to prod
-- Pilsworth	10/07/2013	Re-Added DIAGNOSIS_DIM.PRIM_DIAG_LEVEL_1  
-- Pilsworth	01/01/2014	Modified PRODUCT_DIM for new Exchange fields,
--							Added HEALTH_EXCHANGE_DIM  
-- Pilsworth	01/22/2014	Added new fields for DRUG_DIM  
-- Pilsworth	04/17/2014	Added new fields for DIAGNOSIS_DIM  
-- Hanson		06/09/2015	Adding default rows for MEDICAID_DIM
-- Pilsworth	09/21/2015	Added new tables for EMR Optum
-- Hanson		11/02/2015	Adjusting\Adding additional EMR tables
-- Hanson		04/15/2016	Adding in default rows for SERVICE_AREA_DIM
-- Hanson		04/27/2016	Adding in Default Rows for Prior AUth related tables
-- Pilsworth	08/14/2016  Corrected dbo.UM_RXDRUG_DIM Reference, and dbo.USER_DIM fields
-- Hanson		06/16/2017	Adding CODE_MGT values for NCPDP data
-- Hanson		06/06/2018	Adding CODE_MGT values for ACXIOM data
-- Pilsworth	01/16/2019  Adding default rows for CLAIM_PRICING dim tables
-- Hanson		11/21/2019	Adding default rows for NCDPDP Sender to Data Source values
-- Hanson		02/11/2020	Adding PRPR_ID values for NCPDP Providers
-- ==========================================================================

SET NOCOUNT ON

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

/*
--Visualizing the defaults
SELECT 'Default_code' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE'
SELECT 'Default_code_short' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE_SHORT'
SELECT 'Default_code_tiny' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE_TINY'
SELECT 'Default_date' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DATE'
SELECT 'Default_desc' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DESC'
SELECT 'Default_date_key' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DT_KEY'
SELECT 'Default_eff_date' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_EFF_DATE'
SELECT 'Default_eff_dt_key' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_EFF_DT_KEY'
SELECT 'Default_int' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_INT'
SELECT 'Default_name' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_NAME'
SELECT 'Default_srckey' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_SRCKEY'
SELECT 'Default_term_date' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_TERM_DATE'
SELECT 'Default_term_dt_key' = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_TERM_DT_KEY'
*/


------------------------------------------------------------------------------------

-- Claims Pricing Dim Table Additions Start

IF (SELECT COUNT(*) FROM [dbo].[CLAIM_PRICING_DIM] WHERE [CLAIM_PRICING_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[CLAIM_PRICING_DIM]
           (
			[CLAIM_PRICING_KEY]
			,[PRICING_SECTION]
			,[PRICING_RULE]
			,[ACTION_TYPE]
			,[QUALIFIER_TYPE]
			,[COMPARISON_TYPE]
			,[THRESHOLD_TYPE]
			,[THRESHOLD_PCT]
			,[VOLUME_TYPE]
			,[RATE_TYPE]
			,[PRICING_SOURCE]
			,[PERIOD_USED]
			,[USAGE_TYPE]
			,[INS_AUDIT_KEY]
			,[UPD_AUDIT_KEY]
		   )
		VALUES
		(
			@v_default_int		--[CLAIM_PRICING_KEY]
			,''					--[PRICING_SECTION]
			,''					--[PRICING_RULE]
			,''					--[ACTION_TYPE]
			,''					--[QUALIFIER_TYPE]
			,''					--[COMPARISON_TYPE]
			,''					--[THRESHOLD_TYPE]
			,Null				--[THRESHOLD_PCT]
			,''					--[VOLUME_TYPE]
			,''					--[RATE_TYPE]
			,''					--[PRICING_SOURCE]
			,''					--[PERIOD_USED]
			,''					--[USAGE_TYPE]
			,@v_default_int		--[INS_AUDIT_KEY]
			,@v_default_int		--[UPD_AUDIT_KEY]
		)
	END 

IF (SELECT COUNT(*) FROM [dbo].[CLAIM_PRICING_AGREEMENT_DIM] WHERE [CLAIM_PRICING_AGREEMENT_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[CLAIM_PRICING_AGREEMENT_DIM]
           (
			[CLAIM_PRICING_AGREEMENT_KEY]
			,[TERM_SRCKEY]
			,[TERM_SECTION_TYPE_CD]
			,[TERM_SECTION_TYPE_DESC]
			,[TERM_SECTION_NUM]
			,[TERM_SECTION_SEQ_NUM]
			,[TERM_START_DT]
			,[TERM_END_DT]
			,[TERM_TYPE_CD]
			,[TERM_TYPE_DESC]
			,[TERM_DESC]
			,[TERM_SVC_CD]
			,[TERM_SVC_DESC]
			,[TERM_RATE_SELECT_CD]
			,[TERM_RATE_SELECT_DESC]
			,[TERM_PRICE_CD]
			,[TERM_PRICE_DESC]
			,[TERM_QUALIFIER_TYPE_CD]
			,[TERM_QUALIFIER_TYPE_LOW]
			,[TERM_QUALIFIER_TYPE_HIGH]
			,[TERM_CALC_BEAN_NAME]
			,[TERM_CALC_DESC]
			,[TERM_CALC_VALUE1]
			,[TERM_CALC_COUNT1]
			,[TERM_CALC_VALUE2]
			,[TERM_CALC_COUNT2]
			,[TERM_CALC_VALUE3]
			,[TERM_CALC_COUNT3]
			,[TERM_CALC_VALUE4]
			,[TERM_CALC_VALUE5]
			,[TERM_CALC_VALUE6]
			,[TERM_CALC_VALUE7]
			,[TERM_CALC_VALUE8]
			,[TERM_CALC_VALUE9]
			,[TERM_CALC_VALUE10]
			,[TERM_QUALIFIER_DESC]
			,[SPEC_AGREEMENT_SRCKEY]
			,[SPEC_AGREEMENT_CD]
			,[SPEC_AGREEMENT_DESC]
			,[SPEC_AGREEMENT_QUALIFIER_IND]
			,[SPEC_AGREEMENT_START_DT]
			,[SPEC_AGREEMENT_END_DT]
			,[SPEC_AGREEMENT_VERSION]
			,[SCHEDULE_SRCKEY]
			,[SCHEDULE_CD]
			,[SCHEDULE_DESC]
			,[SCHEDULE_BASE_TABLE]
			,[SCHEDULE_MDR_UTIL_PCT]
			,[SCHEDULE_PCT]
			,[SCHEDULE_PRICING_TYPE]
			,[SCHEDULE_VERSION]
			,[SCHEDULE_TYPE_CD]
			,[SCHEDULE_TYPE_DESC]
			,[QUALIFIER_GROUP_SRCKEY]
			,[QUALIFIER_GROUP_NAME]
			,[HASH_MATCH]
			,[INS_AUDIT_KEY]
			,[UPD_AUDIT_KEY]
		   )
		VALUES
		(
			@v_default_int					--[CLAIM_PRICING_AGREEMENT_KEY]
			,@v_default_srckey				--[TERM_SRCKEY]
			,@v_default_code				--[TERM_SECTION_TYPE_CD]
			,@v_default_desc				--[TERM_SECTION_TYPE_DESC]
			,Null							--[TERM_SECTION_NUM]
			,Null							--[TERM_SECTION_SEQ_NUM]
			,@v_default_eff_date			--[TERM_START_DT]
			,@v_default_term_date			--[TERM_END_DT]
			,@v_default_code				--[TERM_TYPE_CD]
			,@v_default_desc				--[TERM_TYPE_DESC]
			,@v_default_desc				--[TERM_DESC]
			,@v_default_code				--[TERM_SVC_CD]
			,@v_default_desc				--[TERM_SVC_DESC]
			,@v_default_code				--[TERM_RATE_SELECT_CD]
			,@v_default_desc				--[TERM_RATE_SELECT_DESC]
			,@v_default_code				--[TERM_PRICE_CD]
			,@v_default_desc				--[TERM_PRICE_DESC]
			,@v_default_code				--[TERM_QUALIFIER_TYPE_CD]
			,@v_default_code				--[TERM_QUALIFIER_TYPE_LOW]
			,@v_default_code				--[TERM_QUALIFIER_TYPE_HIGH]
			,@v_default_desc				--[TERM_CALC_BEAN_NAME]
			,@v_default_desc				--[TERM_CALC_DESC]
			,Null							--[TERM_CALC_VALUE1]
			,Null							--[TERM_CALC_COUNT1]
			,Null							--[TERM_CALC_VALUE2]
			,Null							--[TERM_CALC_COUNT2]
			,Null							--[TERM_CALC_VALUE3]
			,Null							--[TERM_CALC_COUNT3]
			,Null							--[TERM_CALC_VALUE4]
			,Null							--[TERM_CALC_VALUE5]
			,Null							--[TERM_CALC_VALUE6]
			,Null							--[TERM_CALC_VALUE7]
			,Null							--[TERM_CALC_VALUE8]
			,Null							--[TERM_CALC_VALUE9]
			,Null							--[TERM_CALC_VALUE10]
			,Null							--[TERM_QUALIFIER_DESC]
			,@v_default_srckey				--[SPEC_AGREEMENT_SRCKEY]
			,@v_default_code				--[SPEC_AGREEMENT_CD]
			,@v_default_desc				--[SPEC_AGREEMENT_DESC]
			,''								--[SPEC_AGREEMENT_QUALIFIER_IND]
			,@v_default_eff_date			--[SPEC_AGREEMENT_START_DT]
			,@v_default_term_date			--[SPEC_AGREEMENT_END_DT]
			,@v_default_desc				--[SPEC_AGREEMENT_VERSION]
			,@v_default_srckey				--[SCHEDULE_SRCKEY]
			,@v_default_code				--[SCHEDULE_CD]
			,@v_default_desc				--[SCHEDULE_DESC]
			,@v_default_desc				--[SCHEDULE_BASE_TABLE]
			,Null							--[SCHEDULE_MDR_UTIL_PCT]
			,Null							--[SCHEDULE_PCT]
			,@v_default_desc				--[SCHEDULE_PRICING_TYPE]
			,@v_default_desc				--[SCHEDULE_VERSION]
			,@v_default_code				--[SCHEDULE_TYPE_CD]
			,@v_default_desc				--[SCHEDULE_TYPE_DESC]
			,@v_default_srckey				--[QUALIFIER_GROUP_SRCKEY]
			,@v_default_desc				--[QUALIFIER_GROUP_NAME]
			,0								--[HASH_MATCH]
			,@v_default_int					--[INS_AUDIT_KEY]
			,@v_default_int					--[UPD_AUDIT_KEY]
		)
	END 


------------------------------------------------------------------------------------

-- EMR Table Additions Start

IF (SELECT COUNT(*) FROM [dbo].[POS_DIM] WHERE [POS_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[POS_DIM]
           (
			   [POS_KEY]
			   ,[POS_CD]
			   ,[POS_DESC]
			   ,[INS_AUDIT_KEY]
			   ,[UPD_AUDIT_KEY]
		   )
		VALUES
		(
			0					--[POS_KEY]
			,@v_default_code	--[POS_CD]
			,@v_default_name	--[POS_DESC]
			,0					--[INS_AUDIT_KEY]
			,0					--[UPD_AUDIT_KEY]
		)
	END 

IF (SELECT COUNT(*) FROM [dbo].[EMR_SOURCE_DIM] WHERE [EMR_SOURCE_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[EMR_SOURCE_DIM]
				   (
					   [EMR_SOURCE_KEY]
					   ,[SOURCE_GRP]
					   ,[SOURCE_CD]
					   ,[SOURCE_DESC]
					   ,[INS_AUDIT_KEY]
					   ,[UPD_AUDIT_KEY]
					)
			 VALUES
				   (
					   0				--[EMR_SOURCE_KEY]
					   ,@v_default_code	--[SOURCE_GRP]
					   ,@v_default_code	--[SOURCE_CD]
					   ,@v_default_name	--[SOURCE_DESC]
					   ,0				--[INS_AUDIT_KEY]
					   ,0				--[UPD_AUDIT_KEY]
				   )
	END 

IF (SELECT COUNT(*) FROM [dbo].[EMR_PROVIDER_DIM] WHERE [EMR_PROV_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[EMR_PROVIDER_DIM]
				   (
					   [EMR_PROV_KEY]
					   ,[PROV_SRCKEY]	--[FACETS_PROV_ID]
					   ,[NPI]
					   ,[TAX_ID]
					   ,[PROV_LAST_NAME]
					   ,[PROV_FIRST_NAME]
					   ,[PROV_MID_INIT]
					   ,[PROV_FULL_NAME]
					   ,[INS_AUDIT_KEY]
					   ,[UPD_AUDIT_KEY]
				   )
			 VALUES
				   (
					   0					--[EMR_PROV_KEY]
					   ,@v_default_code		--[FACETS_PROV_ID]
					   ,@v_default_code		--[NPI]
					   ,@v_default_code		--[TAX_ID]
					   ,@v_default_name		--[PROV_LAST_NAME]
					   ,@v_default_name		--[PROV_FIRST_NAME]
					   ,''					--[PROV_MID_INIT]
					   ,@v_default_name		--[PROV_FULL_NAME]
					   ,0					--[INS_AUDIT_KEY]
					   ,0					--[UPD_AUDIT_KEY]
				   )
	END 

IF (SELECT COUNT(*) FROM [dbo].[EMR_CHART_DIM] WHERE [EMR_CHART_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[EMR_CHART_DIM]
				   (
					   [EMR_CHART_KEY]
					   ,[CHART_FACILITY_ID]
					   ,[CHART_FACILITY_NAME]
					   ,[CHART_REVIEWER_ID]
					   ,[CHART_REVIEWER_NAME]
					   ,[INS_AUDIT_KEY]
					   ,[UPD_AUDIT_KEY]
				   )
			 VALUES
				   (
					   0					--[EMR_CHART_KEY]
					   ,@v_default_code		--[CHART_FACILITY_ID]
					   ,@v_default_name		--[CHART_FACILITY_NAME]
					   ,@v_default_code		--[CHART_REVIEWER_ID]
					   ,@v_default_name		--[CHART_REVIEWER_NAME]
					   ,0					--[INS_AUDIT_KEY]
					   ,0					--[UPD_AUDIT_KEY]
				   )
	END 

IF (SELECT COUNT(*) FROM [dbo].[EMR_BIO_DIM] WHERE [EMR_BIO_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[EMR_BIO_DIM]
				   (
					   [EMR_BIO_KEY]
					   ,[HEIGHT]
					   ,[WEIGHT]
					   ,[BMI]
					   ,[BMI_PERCENTILE]
					   ,[SYSTOLIC_BP]
					   ,[DIASTOLIC_BP]
					   ,[INS_AUDIT_KEY]
					   ,[UPD_AUDIT_KEY]
				   )
			 VALUES
				   (
					   0				--[EMR_BIO_KEY]
					   ,''				--[HEIGHT]
					   ,0				--[WEIGHT]
					   ,0				--[BMI]
					   ,0				--[BMI_PERCENTILE]
					   ,0				--[SYSTOLIC_BP]
					   ,0				--[DIASTOLIC_BP]
					   ,0				--[INS_AUDIT_KEY]
					   ,0				--[UPD_AUDIT_KEY]
				   )
	END 

IF (SELECT COUNT(*) FROM [dbo].[VACCINE_DIM] WHERE [VACCINE_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[VACCINE_DIM]
				   (
					   [VACCINE_KEY]
					   ,[CVX_CD]
					   ,[CVX_DESC]
					   ,[INS_AUDIT_KEY]
					   ,[UPD_AUDIT_KEY]
				   )
			 VALUES
				   (
					   0				--[VACCINE_KEY]
					   ,@v_default_code	--[CVX_CD]
					   ,@v_default_name	--[CVX_DESC]
					   ,0				--[INS_AUDIT_KEY]
					   ,0				--[UPD_AUDIT_KEY]
				   )
	END 

IF (SELECT COUNT(*) FROM [dbo].[LOINC_DIM] WHERE [LOINC_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[LOINC_DIM]
				   (
					   [LOINC_KEY]
					   ,[LOINC_CD]
					   ,[LOINC_DESC]
					   ,[INS_AUDIT_KEY]
					   ,[UPD_AUDIT_KEY]
				   )
			 VALUES
				   (
					   0				--[LOINC_KEY]
					   ,@v_default_code	--[LOINC_CD]
					   ,@v_default_name	--[LOINC_DESC]
					   ,0				--[INS_AUDIT_KEY]
					   ,0				--[UPD_AUDIT_KEY]
				   )
	END 

IF (SELECT COUNT(*) FROM [dbo].[ICD_PROC_DIM] WHERE [ICD_PROC_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[ICD_PROC_DIM]
				   (
					   [ICD_PROC_KEY]
					   ,[ICD_PROC_CD]
					   ,[ICD_PROC_DESC]
					   ,[INS_AUDIT_KEY]
					   ,[UPD_AUDIT_KEY]
				   )
			 VALUES
				   (
					   0				--[ICD_PROC_KEY]
					   ,@v_default_code	--[ICD_PROC_CD]
					   ,@v_default_name	--[ICD_PROC_DESC]
					   ,0				--[INS_AUDIT_KEY]
					   ,0				--[UPD_AUDIT_KEY]
				   )
	END 

IF (SELECT COUNT(*) FROM [dbo].[EMR_DIAG_GROUP_DIM] WHERE [DIAG_GROUP_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[EMR_DIAG_GROUP_DIM]
				   (
					[DIAG_GROUP_KEY]
					,[EMR_SRCKEY]
					,[EMR_RECORD_NUM]
					,[EMR_SOURCE_CD]
					,[INS_AUDIT_KEY]
					,[UPD_AUDIT_KEY]
				   )
			 VALUES
				   (
					0  --EMR_DIAG_GROUP_KEY
					,'UNKNOWN'
					,0
					,'UNKNOWN'
					,0
					,0
				   )
	END 

	
IF (SELECT COUNT(*) FROM [dbo].[EMR_DIAG_BRIDGE] WHERE [DIAG_GROUP_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[EMR_DIAG_BRIDGE]
				   (
					[DIAG_GROUP_KEY]
					,[DIAG_KEY]
					,[DIAG_CD]
					,[DIAG_POSITION]
					,[ADD_DELETE_IND]
					,[INS_AUDIT_KEY]
					,[UPD_AUDIT_KEY]
				   )
			 VALUES
				   (
					0
					,0  
					,''
					,0
					,'U'
					,0
					,0
				   )
	END 
-- EMR Table Additions End

--------------------------------------------------------------------------------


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


---------------------------------------------------------------------------------------------------------------
-- Medicare Tables Start:


-- BILLING_GRP_DIM:
   IF (SELECT COUNT(*) FROM dbo.BILLING_GRP_DIM WHERE BILLING_GRP_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.BILLING_GRP_DIM
            (BILLING_GRP_KEY,
             BILL_GRP_SRCKEY,
             BILL_GRP_ID,
             BILL_GRP_NAME,
             CLIENT_ID,
             CLIENT_NAME,
             ADDR_LN_1,
             ADDR_LN_2,
             ADDR_LN_3,
             CITY_NAME,
             STATE_CD,
             POSTAL_CD,
             COUNTY_NAME,
             COUNTRY_CD,
             PHONE_NUM,
             PHONE_EXT,
             FAX_NUM,
             FAX_EXT,
             EMAIL_ADDR,
             BILL_GRP_TYPE_CD,
             BILL_GRP_TYPE_DESC,
             BILL_GRP_STS_CD,
             BILL_GRP_STS_DESC,
             BILL_GRP_EFF_DT,
             BILL_GRP_TERM_DT,
             TERM_REAS_CD,
             TERM_REAS_DESC,
             BILL_GRP_RNSTMT_DT,
             BILL_GRP_CONV_DT,
             LIMIT_ADJ_MONTH,
             BILL_GRP_LANG_CD,
             BILL_GRP_LANG_DESC,
             EXT_ADDR_IND,
             MEDICARE_CONTRACT_IND,
             BILL_GRP_EIN,
             ERISA_PLAN_YR,
             SPLIT_BILL_IND,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              @v_default_srckey,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              @v_default_date,
              @v_default_date,
              '',
              '',
              @v_default_date,
              @v_default_date,
              0,
              '',
              '',
              '',
              '',
              '',
              0,
              '',
              0,
              0)
	END

-- 3/24/2011 // JEP - Not using:  Set and Check Load Error Code
      --SELECT @lnError = @@ERROR
      --IF @lnError > 0 
      --BEGIN
      --   RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for BILLING_GRP_DIM.', 16, 1, @lnError)
      --   RETURN -1
      --END


-- MEDICARE_EVENT_KEY:
   IF (SELECT COUNT(*) FROM dbo.MEDICARE_EVENT_DIM WHERE MEDICARE_EVENT_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MEDICARE_EVENT_DIM
            (MEDICARE_EVENT_KEY,
             MEDICARE_EVENT_CD,
             MEDICARE_EVENT_DESC,
             ELECTION_TYPE_CD,
             ELECTION_TYPE_DESC,
             RISK_ADJ_FACTOR_TYPE_CD,
             RISK_ADJ_FACTOR_TYPE_DESC,
             PREM_WITHHOLD_OPT_CD,
             PREM_WITHHOLD_OPT_DESC,
             PRIOR_COMRCL_OVER_RIDE_CD,
             PRIOR_COMRCL_OVER_RIDE_DESC,
             ENROLLMENT_SRC_CD,
             ENROLLMENT_SRC_DESC,
             RX_GROUP_CD,
             RX_GROUP_DESC,
             RX_BIN_CD,
             RX_BIN_DESC,
             RX_PCN_CD,
             RX_PCN_DESC,
             RX_COB_IND,
             RX_COB_BIN_CD,
             RX_COB_BIN_DESC,
             RX_COB_PCN_CD,
             RX_COB_PCN_DESC,
             SUBSIDY_LVL_CD,
             SUBSIDY_LVL_DESC,
             COPAY_CAT_CD,
             COPAY_CAT_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              0,
              0)
	END


-- MEDICARE_REGION_DIM:
   IF (SELECT COUNT(*) FROM dbo.MEDICARE_REGION_DIM WHERE MEDICARE_REGION_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MEDICARE_REGION_DIM
            (MEDICARE_REGION_KEY,
             MEDICARE_STATE_CD,
             MEDICARE_STATE_DESC,
             MEDICARE_STATE_POSTAL_CD,
             MEDICARE_COUNTY_CD,
             MEDICARE_COUNTY_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              0,
              0)
	END


-- MMR_DIM:
   IF (SELECT COUNT(*) FROM dbo.MMR_DIM WHERE MMR_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MMR_DIM
            (MMR_KEY,
             AGE_GRP_CD,
             AGE_GRP_DESC,
             PIP_DCG_CD,
             ADJ_RSN_CD,
             ADJ_RSN_DESC,
             CURR_MEDICAID_STS_CD,
             CURR_MEDICAID_STS_DESC,
             RISK_ADJUSTER_AGE_GRP_CD,
             RISK_ADJUSTER_AGE_GRP_DESC,
             RACE_CD,
             RACE_DESC,
             RISK_ADJ_FACTOR_TYPE_CD,
             RISK_ADJ_FACTOR_TYPE_DESC,
             ORIG_RSN_ENTITLEMENT_CD,
             ORIG_RSN_ENTITLEMENT_DESC,
             ENROLLMENT_SRC_CD,
             ENROLLMENT_SRC_DESC,
             PART_D_LOW_INC_CD,
             PART_D_LOW_INC_DESC,
             PART_D_LTERM_INST_CD,
             PART_D_LTERM_INST_DESC,
             MEMBERSHIP_STS_CD,
             MEMBERSHIP_STS_DESC,
             MEDICAID_DUAL_STS_CD,
             MEDICAID_DUAL_STS_DESC,
             PART_D_RISK_ADJ_FACTOR_TYPE_CD,
             PART_D_RISK_ADJ_FACTOR_TYPE_DESC,
             PART_D_RISK_FACTOR_TYPE_CD,
             PART_D_RISK_FACTOR_TYPE_DESC,
             DEFAULT_RISK_FACTOR_CD,
             DEFAULT_RISK_FACTOR_DESC,
             ESRD_MSP_CD,
             ESRD_MSP_DESC,
             BENEFICIARY_DUAL_PART_D_ENROLL_STS_CD,
             BENEFICIARY_DUAL_PART_D_ENROLL_STS_DESC,
             AK_MMR_DIM,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              0,
              0,
              0)
	END


-- MMR_IND_DIM:
   IF (SELECT COUNT(*) FROM dbo.MMR_IND_DIM WHERE MMR_IND_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MMR_IND_DIM
            (MMR_IND_KEY,
             PART_A_ENTITLEMENT_IND,
             PART_B_ENTITLEMENT_IND,
             HOSPICE_IND,
             ESRD_IND,
             AGED_DISABLED_MSP_IND,
             INSTITUTIONAL_IND,
             NURSING_HOME_CERT_IND,
             LONG_TERM_INST_IND,
             DE_MINIMIS_IND,
             FRAILTY_IND,
             LAG_IND,
             EMP_GRP_IND,
             OUT_AREA_IND,
             NEW_BENEFICIARY_MEDICAID_STS_IND,
             MEDICAID_IND,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              0,
              0)
	END


-- MMR_MEMBER_DIM:
   IF (SELECT COUNT(*) FROM dbo.MMR_MEMBER_DIM WHERE MMR_MEMBER_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MMR_MEMBER_DIM
            (MMR_MEMBER_KEY,
             HIC_NUM,
             SURNAME,
             FIRST_INIT,
             SEX_CD,
             BIRTH_DT,
             ORIG_EFF_DT,
             LAST_EFF_DT,
             TERM_DT,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              @v_default_date,
              @v_default_date,
              @v_default_date,
              @v_default_date,
              0,
              0)
	END


-- PLAN_BENEFIT_DIM:
   IF (SELECT COUNT(*) FROM dbo.PLAN_BENEFIT_DIM WHERE PLAN_BENEFIT_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.PLAN_BENEFIT_DIM
            (PLAN_BENEFIT_KEY,
             PLAN_BEN_PKG_CD,
             PLAN_BEN_PKG_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              0,
              0)
	END

-- RISK_ADJ_DIM:
   IF (SELECT COUNT(*) FROM dbo.RISK_ADJ_DIM WHERE RISK_ADJ_KEY = 0) = 0 
   BEGIN
  --    INSERT INTO dbo.RISK_ADJ_DIM
  --          (RISK_ADJ_KEY,
  --           HCC_CD,
  --           HCC_DESC,
  --           COEFF_RISK_FACTOR,
  --           INS_AUDIT_KEY,
  --           UPD_AUDIT_KEY) 
  --    VALUES (0,'','',0.0,0,0)
		INSERT INTO HPXR.dbo.RISK_ADJ_DIM
		 (
		   RISK_ADJ_KEY
		   ,HCC_CD
		   ,HCC_NAME
		   ,HCC_VERSION_CD
		   ,HCC_VERSION_NAME
		   ,HCC_CATEGORY_CD
		   ,HCC_CATEGORY_NAME
		   ,HCC_MODEL_CD
		   ,HCC_MODEL_NAME
		   ,HCC_DESCRIPTION_CD
		   ,HCC_DESCRIPTION_NAME
		   ,INS_AUDIT_KEY
		   ,UPD_AUDIT_KEY
		 )
		VALUES
		 (
		   0
		   ,''
		   ,''
		   ,''
		   ,''
		   ,''
		   ,''
		   ,''
		   ,''
		   ,''
		   ,''
		   ,0
		   ,0
		 )
END

-- RISK_FACTOR_DIM:
   IF (SELECT COUNT(*) FROM dbo.RISK_FACTOR_DIM WHERE RISK_FACTOR_KEY = 0) = 0 
   BEGIN
		INSERT INTO HPXR.dbo.RISK_FACTOR_DIM
				 (
				   RISK_FACTOR_KEY
				   ,YEAR_APPLIED_LOW
				   ,YEAR_APPLIED_HIGH
				   ,HCC_CD
				   ,HCC_NAME
				   ,HCC_MODEL_CD
				   ,HCC_MODEL_NAME
				   ,COMM_FACTOR
				   ,COMM_NONLOWINC_AGEGE65_FACTOR
				   ,COMM_NONLOWINC_AGELT65_FACTOR
				   ,COMM_LOWINC_AGEGE65_FACTOR
				   ,COMM_LOWINC_AGELT65_FACTOR
				   ,INST_FACTOR
				   ,CONT_ENRL_ESRD_FACTOR
				   ,INS_AUDIT_KEY
				   ,UPD_AUDIT_KEY
				 )
			 VALUES
				 (
				   0
				   ,1900
				   ,1900
				   ,''
				   ,''
				   ,''
				   ,''
				   ,0.0
				   ,0.0
				   ,0.0
				   ,0.0
				   ,0.0
				   ,0.0
				   ,0.0
				   ,0
				   ,0
				 )
	END


-- Medicare Tables End:
---------------------------------------------------------------------------------------------------------------


IF (SELECT COUNT(*) FROM dbo.AFA_BILLING_DIM WHERE AFA_BILLING_KEY = 0) =0
BEGIN
	INSERT INTO dbo.AFA_BILLING_DIM
			   (AFA_BILLING_KEY
			   ,PMT_ADJ_SRC_CD
			   ,PMT_ADJ_SRC_DESC
			   ,RUN_OUT_IND
			   ,COMM_IND
			   ,FNAC_PROCESS_IND
			   ,CLAIM_ADJ_CD
			   ,CLAIM_ADJ_DESC
			   ,EXCLUDE_IND
			   ,EXTRA_CONTRACT_IND
			   ,OUT_YEAR_IND
			   ,SPEC_ADJ_IND
			   ,DATA_SOURCE_CD
			   ,INS_AUDIT_KEY
			   ,UPD_AUDIT_KEY)
		 VALUES
			   (0
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,0
			   ,0)
END

IF (SELECT COUNT(*) FROM dbo.ALT_FUND_DIM WHERE ALT_FUND_KEY = 0) =0
BEGIN
	INSERT INTO dbo.ALT_FUND_DIM
			   (ALT_FUND_KEY
			   ,AFA_SRCKEY
			   ,AFA_CONT_PER_NUM
			   ,AFA_ID
			   ,AFA_NAME
			   ,AFA_TYPE_CD
			   ,AFA_TYPE_DESC
			   ,AFA_EFF_DT
			   ,AFA_TERM_DT
			   ,AFA_TERM_REAS_CD
			   ,AFA_TERM_REAS_DESC
			   ,AFA_REINSTATE_DT
			   ,AUTO_UPD_IND
			   ,PAID_PER_BEG_DT
			   ,PAID_PER_END_DT
			   ,INCUR_PER_BEG_DT
			   ,INCUR_PER_END_DT
			   ,INDIV_STOPLOSS_AMT
			   ,FAM_STOPLOSS_AMT
			   ,CLAIM_FUND_IND
			   ,CAP_FUND_IND
			   ,CONT_PER_CARRY_FWD_CD
			   ,CONT_PER_CARRY_FWD_DESC
			   ,MONTH_CARRY_FWD_CD
			   ,MONTH_CARRY_FWD_DESC
			   ,OUTYEAR_EXP_RULE_CD
			   ,OUTYEAR_EXP_RULE_DESC
			   ,TERMINAL_STOPLOSS_AGG_CD
			   ,TERMINAL_STOPLOSS_AGG_DESC
			   ,TERMINAL_STOPLOSS_SPEC_CD
			   ,TERMINAL_STOPLOSS_SPEC_DESC
			   ,HRA_FUND_IND
			   ,AFA_ADDR_LN_1
			   ,AFA_ADDR_LN_2
			   ,AFA_ADDR_LN_3
			   ,AFA_CITY_NAME
			   ,AFA_STATE_CD
			   ,AFA_ZIP_CD
			   ,AFA_COUNTY_NAME
			   ,AFA_COUNTRY_CD
			   ,AFA_PHONE_NUM
			   ,AFA_PHONE_EXT
			   ,AFA_FAX_NUM
			   ,AFA_FAX_EXT
			   ,AFA_EMAIL_ADDR
			   ,INS_AUDIT_KEY
			   ,UPD_AUDIT_KEY)
		 VALUES
			   (0
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,@v_default_date
			   ,@v_default_date
			   ,''
			   ,''
			   ,@v_default_date
			   ,''
			   ,@v_default_date
			   ,@v_default_date
			   ,@v_default_date
			   ,@v_default_date
			   ,0
			   ,0
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,''
			   ,0
			   ,0)
END

IF (SELECT COUNT(*) FROM dbo.ACCUMULATOR_DIM WHERE ACCUM_KEY = 0) =0
BEGIN
	INSERT INTO HPXR.dbo.ACCUMULATOR_DIM
			(
				ACCUM_KEY
			   ,ACCUM_NUM
			   ,ACCUM_TYPE_CD
			   ,ACCUM_TYPE_DESC
			   ,ACCUM_PROD_SFX
			   ,ACCUM_DESC
			   ,INS_AUDIT_KEY
			   ,UPD_AUDIT_KEY
			)
		 VALUES
			(
				0
			   ,0
			   ,''
			   ,''
			   ,''
			   ,''
			   ,0
			   ,0
			)
END

IF (SELECT COUNT(*) FROM dbo.ELIGENT_DIM WHERE ELIGENT_KEY = 0) =0
BEGIN
    INSERT INTO dbo.ELIGENT_DIM(ELIGENT_KEY, ELIG_TYPE_CD, ELIG_TYPE_DESC, ELIG_EFF_DT, ELIG_IN_SEQ_DT, SUB_FAMILY_CD, SUB_FAMILY_DESC, ELIG_VOID_IND, ELIG_REASON_CD, ELIG_REASON_DESC, ELIG_EXPLAN_CD, ELIG_EXPLAN_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', @v_default_date, @v_default_date, '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.SERVICE_CAT_DIM WHERE SRVC_CAT_KEY = 0) =0
BEGIN
    INSERT INTO dbo.SERVICE_CAT_DIM(SRVC_CAT_KEY, SRVC_CAT_CD, MAJOR_SRVC_CAT_DESC, MINOR_SRVC_CAT_DESC, CAT_SEQ_NUM, INS_AUDIT_KEY, UPD_AUDIT_KEY)
    VALUES(0, '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.CASE_DIM WHERE CASE_KEY = 0) =0
BEGIN
    INSERT INTO dbo.CASE_DIM(CASE_KEY, CUR_STS_CD, CUR_STS_DESC, CASE_TYPE_CD, CASE_TYPE_DESC, ORIGINATED_FROM_CD, ORIGINATED_FROM_DESC, COMPLEXITY_LVL_CD, COMPLEXITY_LVL_DESC, COST_TYPE_CD, COST_TYPE_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.EXPLANATION_DIM WHERE EXPLANATION_KEY = 0) =0
BEGIN
    INSERT INTO dbo.EXPLANATION_DIM(EXPLANATION_KEY, EXCD_ID, EXPL_TYPE_CD, EXPL_TYPE_DESC, EXPL_STS_CD, EXPL_STS_DESC, EXPL_SHORT_TEXT, EXPL_LONG_TEXT1, EXPL_LONG_TEXT2, EXPL_CD_LIAB_CD, EXPL_CD_LIAB_DESC, EXPL_HC_STS_CAT_CD, EXPL_HC_STS_CAT_DESC, EXPL_HC_STS_CD, EXPL_HC_STS_DESC, EXPL_HC_ADJ_CD, EXPL_HC_ADJ_DESC, EXPL_REMIT_REMK_CD, EXPL_REMIT_REMK_DESC, EXPL_PROV_ADJ_CD, EXPL_PROV_ADJ_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, @v_default_srckey, @v_default_code, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 0, 0)
END

--IF (SELECT COUNT(*) FROM dbo.DISALLOW_ITEM_BRIDGE WHERE DISALLOW_ITEM_KEY = 0) =0
--BEGIN
--    INSERT INTO dbo.DISALLOW_ITEM_BRIDGE(DISALLOW_ITEM_KEY, EXPLANATION_KEY, DISALLOW_TYPE_CD, DISALLOW_TYPE_DESC, ITEM_DSALWD_AMT, INS_AUDIT_KEY, UPD_AUDIT_KEY, CLAIM_ID, CLAIM_NUM) 
--    VALUES(0, 0, @v_default_code, '', 0, 0, 0, '', 1)
--END

--IF (SELECT COUNT(*) FROM dbo.RX_CLAIM_IND_DIM WHERE RX_CLAIM_IND_KEY = 0) =0
--BEGIN
--    INSERT INTO dbo.RX_CLAIM_IND_DIM(RX_CLAIM_IND_KEY, HSA_EXCL_IND, DED_EXCL_IND, FRONT_END_DED_CL_IND, LIFE_MAX_BEN_EXCL_IND, MANAGED_INFUSION_IND, MEM_MAX_BEN_EXCL_IND, STOPLOSS_EXCL_IND, OUTDATED_ACTIVITY_IND, CUTBACK_IND, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
--    VALUES(0, '', '', '', '', '', '', '',  '', '', 0, 0)
--END

--IF (SELECT COUNT(*) FROM dbo.ACCUMULATOR_TYPE_DIM WHERE ACCUM_TYPE_KEY = 0) =0
--BEGIN
--    INSERT INTO dbo.ACCUMULATOR_TYPE_DIM(ACCUM_TYPE_KEY, ACCUM_TYPE_CD, ACCUM_TYPE_DESC, ACCUM_PFX, ACCUM_NUM, ACCUM_DESC, ACCUM_PERIOD_CD, ACCUM_PERIOD_DESC, LIMIT_AMT, LIMIT_CARRYOVER_AMT, LIMIT_LEVEL_CD, LIMIT_LEVEL_DESC, LIMIT_CAT_CD, LIMIT_CAT_DESC, DENTAL_CAT_ID, DENTAL_CAT_RULE, DENTAL_CAT_TIER_NUM, DENTAL_TIER_COIN_PCT, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
--    VALUES(0, '', '', '', 0, '', '', '', 0, 0, '', '', '', '', '', '', 0, 0, 0, 0)
--END

IF (SELECT COUNT(*) FROM dbo.PCP_DIM WHERE PCP_KEY = 0) =0
BEGIN
    INSERT INTO dbo.PCP_DIM(PCP_KEY, PCP_TYPE_CD, PCP_TYPE_DESC, TERM_REAS_CD, TERM_REAS_DESC, OVER_RIDE_REAS_CD, OVER_RIDE_REAS_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, @v_default_code_short, @v_default_desc, @v_default_code_short, @v_default_desc, @v_default_code_short, @v_default_desc, 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.DATE_DIM WHERE DT_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.DATE_DIM(DT_KEY, DATE_VALUE, DAY_OF_MONTH, MONTH_NUMBER, YEAR_VALUE, DAY_OF_WEEK, DAY_NAME, MONTH_NAME, DAY_OF_YEAR, MONTH_OF_YEAR, WEEK_OF_YEAR, HOLIDAY_INDICATOR, WORKDAY_INDICATOR, WEEKDAY_INDICATOR, WEEKEND_INDICATOR, QUARTER_OF_YEAR, SEASON, LAST_DAY_IN_MONTH, LAST_DAY_IN_QUARTER, LAST_DAY_IN_YEAR) 
    VALUES(0, @v_default_date, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '')
END

IF (SELECT COUNT(*) FROM dbo.GROUP_SUBGRP_DIM WHERE GRP_SUBGRP_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.GROUP_SUBGRP_DIM
		(
			GRP_SUBGRP_KEY
			, GRP_SRCKEY
			, GRP_ID
			, GRP_NAME
			, GRP_TYPE
			, TOT_EMP_NUM
			, EMP_NUM_BND_CD
			, STS_CD
			, STS_DESC
			, ADDR_LINE1
			, ADDR_LINE2
			, ADDR_LINE3
			, CITY_NAME
			, STATE_CD
			, POSTL_CD
			, COUNTY_CD
			, COUNTY_DESC
			, PHONE_NUM
			, SUBGRP_SRCKEY
			, SUBGRP_ID
			, SUBGRP_NAME
			, PARNT_GRP_SRCKEY
			, PARNT_GRP_ID
			, PARNT_GRP_NAME
			, CLIENT_STATE_CD
			, RNWL_MO_DAY_NUM
			, BILL_LVL_CD
			, ORIG_EFF_DT
			, REC_CNCL_DT
			, RNSTMT_DT
			, REC_CNCLN_ENTERD_DT
			, CNCLN_RSN_CD
			, CNCLN_RSN_DESC
			, EXPLAN_CD
			, EXPLAN_DESC
			, TERM_DT
			, POLICY_NUM
			, GRP_POLICY_NAME
			, PHONE_EXT
			, FAX_NUM
			, FAX_EXT
			, EMAIL
			, CLIENT_ID
			, CLIENT_NAME
			, VIP_TYPE_CD
			, VIP_TYPE_DESC
			, MEMB_REL_ENT_ID
			, MEMB_REL_ENT_NAME
			, MKTG_REL_ENT_ID
			, MKTG_REL_ENT_NAME
			, SRVC_ENT_REL_ID
			, SRVC_ENT_REL_NAME
			, GRP_PRIOR_ANVRSRY_DT
			, GRP_CURR_ANVRSRY_DT
			, GRP_NEXT_ANVRSRY_DT
			, CONTRACT_ANCHOR_DT
			, PLAN_MATERIALS_SENT_DT
			, CONTACT_LAST_NAME
			, CONTACT_FIRST_NAME
			, CONTACT_MID_INIT
			, INS_AUDIT_KEY
			, UPD_AUDIT_KEY
			, RENEW_MONTH
			, AREA_CD
			, AREA_DESC
			, BUS_TYPE
			, BUS_LINE
			, BUS_CLIENT
			, GRP_EMP_ID_NUM
		) 
    VALUES
		(
			0
			, 0
			, @v_default_srckey
			, @v_default_name
			, @v_default_name
			, 0
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, 0
			, @v_default_srckey
			, @v_default_name
			, 0
			, @v_default_srckey
			, @v_default_name
			, ''
			, ''
			, ''
			, @v_default_date
			, @v_default_date
			, @v_default_date
			, @v_default_date
			, ''
			, ''
			, ''
			, ''
			, @v_default_date
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, @v_default_date
			, @v_default_date
			, @v_default_date
			, @v_default_date
			, @v_default_date
			, ''
			, ''
			, ''
			, 0
			, 0
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
		)
END

IF (SELECT COUNT(*) FROM dbo.BILLENT_DIM WHERE BILLENT_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.BILLENT_DIM(BILLENT_KEY, BILLENT_ID, BILLENT_SRCKEY, BILL_LVL_CD, ACCT_NUM_ID, ACCT_NAME, SUB_ID, BILLENT_ORIGL_EFF_DT, BILLENT_NAME, BILLENT_ADDR_LN_1, BILLENT_ADDR_LN_2, BILLENT_ADDR_LN_3, BILLENT_ADDR_CITY_NAME, BILLENT_ADDR_STATE_CD, BILLENT_ADDR_POSTL_CD, BILLENT_CNTY_NAME, BILLENT_CNTRY_CD, BILLENT_PH_NUM, BILLENT_PH_EXT, BILLENT_FAX_NUM, BILLENT_FAX_EXT, BILLENT_EMAIL_ADDR, BILLENT_REC_CNCL_DT, BILL_GRP_ID, PRIM_BILL_GRP_ID, AFA_ID, AFA_PRIM_GRP_ID, AFA_GRP_NAME, NET_DUE_AMT, NET_ALLCTN_SUSP_AMT, LST_ACTV_BILL_DUE_DT, LST_ACTV_BILL_END_DT, LST_APRVD_BILL_DUE_DT, LST_PMT_RCVD_BILL_DUE_DT, LST_BILL_PD_IN_TLRNCE_DUE_DT, LST_RECOND_BILL_DUE_DT, LST_BILL_CREAT_DT, BILL_BAT_STS_CD, LST_MANL_ALLCTN_USED_DUE_DT, BILL_PROCG_STS_CD, SUSPND_BILL_IND, LST_ARCHV_DT, PREM_RECONTN_APLS_IND, ELIG_THRU_DT_UPD_FLD_CD, TLRNCE_DTRMN_MTHD_CD, RMITC_TLRNCE_AMT, RMITC_TLRNCE_PCT, GRP_SUBGRP_KEY, CLIENT_ID, CLIENT_NAME, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, @v_default_srckey, '0', '', '', '', '', @v_default_date, '', '', '', '', '', '', '', '', '', '', '', '', '', '', @v_default_date, '', '', '', '', '', 0, 0, @v_default_date, @v_default_date, @v_default_date, @v_default_date, @v_default_date, @v_default_date, @v_default_date, '', @v_default_date, '', '', @v_default_date, '', '', '', 0, 0, 0, '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.GROUP_SUBGRP_BILLENT WHERE GRP_SUBGRP_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.GROUP_SUBGRP_BILLENT(GRP_SUBGRP_KEY, BILLENT_KEY, EFF_DT, END_DT, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, 0, @v_default_date, @v_default_date, 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.BILLING_DIM WHERE BILL_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.BILLING_DIM
		(
			BILL_KEY
           ,INV_PMT_STS_CD
           ,SPCL_BILL_IND
           ,INV_PMT_STS_DESC
           ,SPCL_BILL_DESC
           ,BILL_COMPNT_CD
           ,RECOND_BILL_STS_CD
           ,RECOND_BILL_STS_DESC
           ,BILL_CONTR_SRC_CD
           ,BILL_CONTR_SRC_DESC
           ,PREM_TYPE_CD
           ,PREM_TYPE_DESC
           ,DISP_CD
           ,DISP_DESC
           ,SOURCE_CD
           ,SOURCE_DESC
           ,SUBSB_DISP_CD
           ,SUBSB_DISP_DESC
           ,COMM_INCLD_IND
--           ,FEE_DISC_SRC_CD
--           ,FEE_DISC_SRC_DESC
           ,DATA_SOURCE_CD
           ,INS_AUDIT_KEY
           ,UPD_AUDIT_KEY
		) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.COMMENT_DIM WHERE COMMENT_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.COMMENT_DIM
    (
		COMMENT_KEY
		, COMMENT_ID
		, COMMENT_SRCKEY
		, COMMENT_NAME
		, ENT_TYPE_CD
		, ENT_TYPE_DESC
		, COMMENT_REC_CNCL_DT
		, CMN_ENT_ID
		, CMN_ENT_NAME
		, MAILG_ADDR_LN_1
		, MAILG_ADDR_LN_2
		, MAILG_ADDR_LN_3
		, MAILG_ADDR_CITY_NAME
		, MAILG_ADDR_STATE_CD
		, MAILG_ADDR_POSTL_CD
		, MAILG_ADDR_CNTY_NAME
		, MAILG_ADDR_CNTRY_CD
		, PH_NUM
		, INS_AUDIT_KEY
		, UPD_AUDIT_KEY
		, CMN_LAST_NAME
		, CMN_FIRST_NAME
		, CMN_MID_INIT
		, INDIVIDUAL_ONLY_IND
	) 
    VALUES 
	(
		0
		, @v_default_srckey
		, @v_default_srckey
		, ''
		, ''
		, ''
		, @v_default_date
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, 0
		, 0
		, ''
		, ''
		, ''
		, ''
	)
END

IF (SELECT COUNT(*) FROM dbo.COMMENT_BILLENT WHERE BILLENT_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.COMMENT_BILLENT(BILLENT_KEY, COMMENT_KEY, COMMENT_BILLENT_EFF_DT, CLASS_PLAN_ID, ARNGMT_ID, COMMENT_BILLENT_END_DT, BILL_COMM_PCT, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, 0, @v_default_date, @v_default_srckey, @v_default_srckey, @v_default_date, 0, 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.ACCOUNTING_DIM WHERE ACCT_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.ACCOUNTING_DIM(ACCT_KEY, ACTIV_TYPE_CD, ACTIV_TYPE_DESC, ACCT_TYPE_CD, ACCT_TYPE_DESC, ACCT_ACTIV_TYPE_CD, ACCT_ACTIV_TYPE_DESC, ACCT_ACTIV_SRC_CD, ACCT_ACTIV_SRC_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.COMMENT_LICENSE WHERE COMM_LIC_KEY = 0) =0
BEGIN
    INSERT INTO dbo.COMMENT_LICENSE(COMM_LIC_KEY, COMMENT_KEY, CMN_LIC_LOC, CMN_LIC_EFF_DT, CMN_LIC_TERM_DT, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, 0, '', @v_default_date, @v_default_date, 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.COMMENT_POLICY WHERE COMMENT_POL_KEY = 0) =0
BEGIN
    INSERT INTO dbo.COMMENT_POLICY(COMMENT_POL_KEY, COMMENT_KEY, INS_POL_DESC, INS_EFF_DT, INS_TERM_DT, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, 0, '', @v_default_date, @v_default_date, 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.AUDIT_DIM WHERE AUDIT_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.AUDIT_DIM(AUDIT_KEY, JOB_NAME, RUN_DT, INSERTED, UPDATED, DELETED, ERRORS, RUN_TIME, LAST_RUN_IND, STATUS) 
    VALUES(0, 'Default', '1753-01-01 12:00:00.0', 0, 0, 0, 0, '', '', 'COMPLETE')
END

IF (SELECT COUNT(*) FROM dbo.AUTHORIZATION_DIM WHERE AUTH_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.AUTHORIZATION_DIM(AUTH_KEY, TREATMENT_SETTING_CD, TREATMENT_TYPE_CD, TREATMENT_TYPE_DESC, TYPE_OF_SVC_CD, TYPE_OF_SVC_DESC, AUTH_STS_CD, AUTH_STS_DESC, REFERRAL_IND, TREATMENT_SETTING_DESC, AUTH_TYPE_CD, AUTH_TYPE_DESC, PREAUTH_IND, CONFINEMENT_IND, DISALLOW_REAS_CD, DISALLOW_REAS_DESC, DENIAL_REAS_CD, DENIAL_REAS_DESC, ADMIT_TREATMENT_CD, ADMIT_TREATMENT_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.BANK_DIM WHERE BANK_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.BANK_DIM(BANK_KEY, BANK_ID, BANK_NAME, BANK_STATE_CD, BANK_STATE_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, @v_default_srckey, '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.BAT_DIM WHERE BAT_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.BAT_DIM(BAT_KEY, BAT_ID, BAT_CREAT_DT, BAT_STS_CD, APPL_ID, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', @v_default_date, '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.CAPITATION_DIM WHERE CAP_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.CAPITATION_DIM
      (
		CAP_KEY
		,PMT_METH_CODE
		,PMT_METH_DESC
		,CAP_TYPE_CODE
		,CAP_TYPE_DESC
		,RETRO_CODE
		,RETRO_DESC
		,CAP_MODIFIER_CODE
		,CAP_MODIFIER_DESC
		,CAP_MEM_REL_CODE
		,CAP_MEM_REL_DESC
		,FUND_RATE_IND
		,FUND_ID
		,FUND_DESC
		,SCHEDULE_ID
		,SCHEDULE_DESC
		,SCHEDULE_FUND_DESC
		,RPC_INCLUDE_CODE
		,RPC_INCLUDE_DESC
		,RPC_RPT_CATEGORY_CODE
		,RPC_RPT_CATEGORY_DESC
		,INS_AUDIT_KEY
		,UPD_AUDIT_KEY
	   ) 
    VALUES
       (
		0
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, 0
		, 0
       )
END

IF (SELECT COUNT(*) FROM dbo.CLAIM_DIM WHERE CLAIM_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.CLAIM_DIM
		(
			CLAIM_KEY
			, CLAIM_ID
			, CLAIM_TYPE_CD
			, CLAIM_TYPE_DESC
			, SUBTYPE_CD
			, SUBTYPE_DESC
			, STS_CD
			, STS_DESC
			, STS_RSN_CD
			, STS_RSN_DESC
			, IN_OUT_NTWK_CD
			, INPUT_MTHD_CD
			, INPUT_MTHD_DESC
			, EXPLAN_CD
			, EXPLAN_DESC
			, INDIVIDUAL_AUDIT_IND
			, AGREEMENT_SOURCE_CD
			, AGREEMENT_SOURCE_DESC
			, COB_TYPE_CD
			, COB_TYPE_DESC
			, NETWORK_PROV_PFX
			, INS_AUDIT_KEY
			, UPD_AUDIT_KEY
			, AUTO_ADJUDICATION_IND
			, PYMT_OVERRIDE_IND
		) 
    VALUES
		(
			
			0
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, ''
			, 0
			, 0
			, ''
			, ''
		)
END

IF (SELECT COUNT(*) FROM dbo.CLAIM_IND_DIM WHERE CLAIM_IND_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.CLAIM_IND_DIM(CLAIM_IND_KEY, CLAIM_PAYEE_CD, PD_BY_DRG_IND, PREPRC_CD, CAP_CD, MCARE_PRIM_IND, AFA_IND, OTH_PARTY_LIAB_IND, CLINEDIT_CD, CLAIM_ERRS_IND, EVER_IN_WORKFLOW_IND, CARE_MGD, ACCIDENT_IND, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.CLAIM_LINE_DIM WHERE CLAIM_LINE_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.CLAIM_LINE_DIM
		(
--			CLAIM_LINE_KEY
--			, CLAIM_LINE_TYPE_CD
--			, CLAIM_LINE_TYPE_DESC
--			, POS_CD
--			, POS_DESC
--			, ROOM_CD
--			, ROOM_DESC
--			, EXPLANATION_CD
--			, EXPLANATION_DESC
--			, DISALLOW_DESC
--			, DISALLOW_CD
--			, INS_AUDIT_KEY
--			, UPD_AUDIT_KEY
--			, CAP_LINE_ITEM_CD
--			, CAP_LINE_ITEM_DESC
			CLAIM_LINE_KEY,
			CLAIM_LINE_TYPE_CD,
			CLAIM_LINE_TYPE_DESC,
			POS_CD,
			POS_DESC,
			ROOM_CD,
			ROOM_DESC,
			EXPLANATION_CD,
			EXPLANATION_DESC,
			DISALLOW_DESC,
			DISALLOW_CD,
			CAP_LINE_ITEM_CD,
			CAP_LINE_ITEM_DESC,
			PRICING_CD,
			PRICING_DESC,
			ACCT_CAT_CD,
			ACCT_CAT_DESC,
			IN_OUT_NTWK_CD,
			IN_OUT_NTWK_DESC,
			LMT_PFX,
			DED_PFX,
			DED_ACCUM_NUM,
			PROC_MOD_CD_1,
			PROC_MOD_CD_2,
			PROC_MOD_CD_3,
			PROC_MOD_CD_4,
			INS_AUDIT_KEY,
			UPD_AUDIT_KEY
		) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 0, '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.CLASS_DIM WHERE CLASS_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.CLASS_DIM(CLASS_KEY, GRP_SRCKEY, CLASS_ID, CLASS_DESC, UPD_AUDIT_KEY, INS_AUDIT_KEY) 
    VALUES(0, '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.COMMISSION_DIM WHERE COMM_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.COMMISSION_DIM(COMM_KEY, COMM_TYPE_CD, COMM_TYPE_DESC, COMM_RSN_CD, COMM_RSN_DESC, CALC_MTHD_CD, CALC_MTHD_DESC, BILL_COMPNT_ID, ARNGMT_ID, SCHED_ID, SCHED_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY, COMM_SRC_CD, COMM_SRC_DESC, COMM_SCHED_PCT, COMM_SCHED_FLAT_AMT) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', 0, 0, '', '',0,0)
END

IF (SELECT COUNT(*) FROM dbo.CUSTSERV_DIM WHERE CUSTSERV_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.CUSTSERV_DIM(CUSTSERV_KEY, PAGE_TYPE_CD, SRC_CD, SRC_DESC, CUST_TYPE_CD, CUST_TYPE_DESC, ABOUT_CD, ABOUT_DESC, CALL_TYPE_CD, CALL_TYPE_DESC, PRIORTY_CD, PRIORTY_DESC, SBJCT_CD, SBJCT_DESC, CAT_CD, CAT_DESC, STS_CD, STS_DESC, STS_RSN_CD, STS_RSN_DESC, CMPLAINT_IND, SATSFCTN_CD, SATSFCTN_DESC, EVER_IN_WORKFLOW_IND, ASSIGNED_USER_DEPT, LINK_RSN_CD, LINK_RSN_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.DIAGNOSIS_DIM WHERE DIAG_KEY = 0) = 0
BEGIN
    INSERT INTO  dbo.DIAGNOSIS_DIM 
    (
		DIAG_KEY
		--,DIAG_CD_TYPE_CD
		,DIAG_CD
		,DIAG_CD_DESC
		,MDC_CD
		,MDC_DESC
		,INS_AUDIT_KEY
		,UPD_AUDIT_KEY
		,DIAG_TYPE_CD
		,DIAG_TYPE_DESC
		,DIAG_TYPE_IND
		,PRIM_DIAG_LEVEL_1
		,CCS_CATEGORY_CD
		,CCS_CATEGORY_DESC
		,CCS_SUBCATEGORY_CD
		,CCS_SUBCATEGORY_DESC
		,STOPLOSS_IND
		,DIAG_9_MAP_TO_KEY
		,DIAG_9_MAP_TO_CD1
		,DIAG_9_MAP_TO_CD2
		,DIAG_9_MAP_TO_CD3
		,DIAG_10_MAP_TO_KEY
		,DIAG_10_MAP_TO_CD
	) 
    VALUES 
    (
		0
		--, ''
		, ''
		, 'Not Assigned'
		, ''
		, ''
		, 0
		, 0
		, ''
		, 'Not Assigned'
		, ''
		, ''
		, ''	--CCS_CATEGORY_CD
		, ''	--CCS_CATEGORY_DESC
		, ''	--CCS_SUBCATEGORY_CD
		, ''	--CCS_SUBCATEGORY_DESC
		, 'N'	--STOPLOSS_IND
		, 0		--DIAG_9_MAP_TO_KEY
		, ''	--DIAG_9_MAP_TO_CD1
		, ''	--DIAG_9_MAP_TO_CD2
		, ''	--DIAG_9_MAP_TO_CD3
		, 0		--DIAG_10_MAP_TO_KEY
		, ''	--DIAG_10_MAP_TO_CD
	)
END

IF (SELECT COUNT(*) FROM dbo.DRG_DIM WHERE DRG_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.DRG_DIM(DRG_KEY, DRG_CODE, DRG_DESC, MDC_CODE, MDC_DESC, NDRG_EFF_DT, NDRG_END_DT, CURRENT_IND, DRG_YEAR_APPLIED, SRC_TYPE_CD, SRC_TYPE_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', @v_default_date, @v_default_date, '', '1900', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.DRUG_DIM WHERE DRUG_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.DRUG_DIM
		(
			DRUG_KEY
			,NDC_CODE
			,NDC_DESC
			,STRENGTH
			,UNIT_OF_MEASURE 
			,DOSAGE_FORM_CODE
			,DOSAGE_FORM_DESC 
			,BLOOD_GLUCOSE_REG_IND 
			,FDA_LISTING 
			,DISEASE_MGMT_CLASS 
			,GENERIC_CD 
			,GENERIC_DESC 
			,GENERIC_CLASS 
			,MAINT_DRUG_IND 
			,MULTI_PROD_CD
			,MULTI_PROD_DESC 
			,INS_AUDIT_KEY 
			,UPD_AUDIT_KEY 
			,BRAND_GENERIC 
			,AHFS_CD
			,AHFS_DESC 
			,GENERIC_CLASS_CD 
			,GENERIC_CLASS_DESC 
			,USC_CD 
			,USC_DESC 
			,GENERIC_THERAPY_CD 
			,GENERIC_THERAPY_DESC 
			,SPECIFIC_THERAPY_CD
			,SPECIFIC_THERAPY_DESC 
			,DRUG_STD_UNIT_DESC
			,DRUG_CLASS_DESC
			,DRUG_TYPE_CD
			,DRUG_TYPE_DESC
			,NDC9_CODE
			,NDC_CLEAN_DESC
			,SPECIALTY_DRUG_IND
		) 
    VALUES
		(
			0
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,0
			,0
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
		)
END

IF (SELECT COUNT(*) FROM dbo.ELIGIBILITY_DIM WHERE ELIG_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.ELIGIBILITY_DIM(ELIG_KEY, ELIG_IND, ELIG_CHG_RSN_CD, ELIG_CHG_RSN_DESC, OVRRD_IND, ENRLMT_STS_CD, ENRLMT_STS_DESC, INELIG_CD, INELIG_DESC, EXPLAN_CD, EXPLAN_DESC, ELIG_SRC_CD, ELIG_SRC_DESC, NETWORK_SET_PFX, MEDICAL_NTWK_CD, MEDICAL_NTWK_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.HOLD_ACCT_DIM WHERE HOLD_ACCT_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.HOLD_ACCT_DIM(HOLD_ACCT_KEY, HOLD_ACCT_CD, HOLD_ACCT_USER, HOLD_ACCT_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.HOSPITAL_DIM WHERE HOSPITAL_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.HOSPITAL_DIM(HOSPITAL_KEY, BILL_CLASS_CD, BILL_DESC, FACL_TYPE_CD, BILL_FREQ_CD, BILL_FREQ_DESC, ADM_TYPE_CD, ADM_TYPE_DESC, DISCH_STS_CD, DISCH_STS_DESC, ADM_DT, DISCH_DT, INS_AUDIT_KEY, UPD_AUDIT_KEY, DRG_APPLIED_IND) 
    VALUES(0, '', @v_default_desc, '', '', '', '', '', '', '', @v_default_date, @v_default_date, 0, 0, 'N')
END

IF (SELECT COUNT(*) FROM dbo.LETTER_DIM WHERE LETTER_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.LETTER_DIM(LETTER_KEY, LETTER_ID, LETTER_DESC, LETTER_TYPE_CD, GENRN_MTHD_CD, INS_AUDIT_KEY, UPD_AUDIT_KEY, LETTER_TYPE_DESC) 
    VALUES(0, '', '', '', '', 0, 0, '')
END

IF (SELECT COUNT(*) FROM dbo.LINEOFBUS_DIM WHERE LOB_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.LINEOFBUS_DIM
		(
			LOB_KEY
			, LOB_ID
			, LOB_DESC
			, LOB_TYPE_CD
			, PAYOR_ID
			, PAYOR_NAME
			, INS_AUDIT_KEY
			, UPD_AUDIT_KEY
			, AREA_CD
			, AREA_DESC
			, BUS_TYPE
			, BUS_LINE
			, BUS_CLIENT
		) 
    VALUES
		(
			0
			, @v_default_srckey
			, ''
			, ''
			, @v_default_srckey
			, 'Unknown'
			, 0
			, 0
			, ''
			, ''
			, ''
			, ''
			, ''
		)
END

IF (SELECT COUNT(*) FROM dbo.MEMBER_DIM WHERE MEM_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.MEMBER_DIM
	 (
		MEM_KEY
		, MEM_SRCKEY
		, MEM_DERIVED_ID
		, MEM_RECORD_NUM
		, SEX_CD
		, SSN
		, DEATH_DT
		, BIRTH_DT
		, CASE_ID
		, RELAT_CD
		, RELAT_DESC
		, SUFFIX
		, SUB_SRCKEY
		, SUB_ID
		, TITLE
		, FIRST_NAME
		, LAST_NAME
		, MID_INIT
		, ADDR_LN_1
		, ADDR_LN_2
		, ADDR_LN_3
		, CITY_NAME
		, STATE_CD
		, STATE_NAME
		, POSTL_CD
		, CNTY_CD
		, CNTY_NAME
		, LANG_CD
		, LANG_DESC
		, STUD_IND
		, LST_STUD_VRFN_DT
		, SUB_HIRE_DT
		, SUB_ORIG_EFF_DT
		, SUB_APPL_RCVD_DT
		, MEM_ADDED_DT
		, EMP_IND
		, BILLENT_KEY
		, FULL_NAME
		, LAST_FIRST_NAME
		, MEDICAID_NUM
		, MEDICARE_ELIG_IND
		, CASE_MGT_IND
		, STS_CD
		, STS_DESC
		, FAMILY_LINK_ID
		, WORK_PHONE
		, WORK_PHONE_EXT
		, HANDICAP_CD
		, HANDICAP_DESC
		, HANDICAP_ORIG_EFF_DT
		, ORIG_EFF_DT
		, PREXIST_EFF_DT
		, PREXIST_TERM_DT
		, PREV_PREXIST_EFF_DT
		, PREV_PREXIST_TERM_DT
		, STU_TYPE_CD
		, STU_TYPE_DESC
		, SUB_VIP_CD
		, SUB_VIP_DESC
		, USER_ID
		, LST_ADDR_UPDATE_DT
		, LST_MEM_UPDATE_DT
		, DPNDT_COVG_CD
		, DPNDT_COVG_DESC
		, ID_CARD_REQUEST_DT
		, ORIG_MEM_ID
		, INS_AUDIT_KEY
		, UPD_AUDIT_KEY
		, MARITAL_STS_CD
		, MARITAL_STS_DESC
		, EMAIL
		, PRIVACY_IND
		, PHONE
		, PHONE_EXT
		, GRP_SRCKEY
		, GRP_ID
		, MAIL_ADDR_LN_1
		, MAIL_ADDR_LN_2
		, MAIL_ADDR_LN_3
		, MAIL_CITY_NAME
		, MAIL_STATE_CD
		, MAIL_STATE_NAME
		, MAIL_POSTL_CD
		, MAIL_CNTY_CD
		, MAIL_CNTY_NAME
		, HIC_NUM
		, ORIG_HIC_NUM
		, MASTER_MEM_ID
		, RACE_FACETS_CD
		, RACE_FACETS_DESC
		, RACE_CMS_CD
		, RACE_CMS_DESC
		, RACE_NCQA_CD
		, RACE_NCQA_DESC
		, RACE_OR_MCAID_CD
		, RACE_OR_MCAID_DESC
		, RACE_EDI_CD
		, RACE_EDI_DESC
	 ) 
    VALUES
	 (
		0
		, @v_default_srckey
		, ''
		, ''
		, ''
		, ''
		, @v_default_date
		, @v_default_date
		, ''
		, ''
		, ''
		, 0
		, @v_default_srckey
		, ''
		, ''
		, @v_default_name
		, @v_default_name
		, ''
		, @v_default_name
		, ''
		, ''
		, @v_default_name
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, @v_default_date
		, @v_default_date
		, @v_default_date
		, @v_default_date
		, @v_default_date
		, ''
		, 0
		, @v_default_name
		, @v_default_name
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, @v_default_date
		, @v_default_date
		, @v_default_date
		, @v_default_date
		, @v_default_date
		, @v_default_date
		, ''
		, ''
		, ''
		, ''
		, ''
		, @v_default_date
		, @v_default_date
		, ''
		, ''
		, @v_default_date
		, ''
		, 0
		, 0
		, @v_default_code
		, @v_default_desc
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
		, ''
	 )
END

IF (SELECT COUNT(*) FROM dbo.PHARMACY_STORE_DIM WHERE PHARMACY_STORE_KEY = 0) = 0
BEGIN
  INSERT INTO dbo.PHARMACY_STORE_DIM
        (
			PHARMACY_STORE_KEY
			,NCPDP_ID
			,PHARMACY_NPI_ID
			,PHARMACY_ID
			,PHARMACY_NAME
			,PHARMACY_ADDR_LINE1
			,PHARMACY_ADDR_LINE2
			,PHARMACY_CITY_NAME
			,PHARMACY_STATE_CD
			,PHARMACY_STATE_NAME
			,PHARMACY_POSTAL_CD
			,PHARMACY_PHONE
			,PHARMACY_TAX_ID
			,CORP_ID
			,CORP_NAME
			,CORP_ADDR_LINE1
			,CORP_ADDR_LINE2
			,CORP_CITY_NAME
			,CORP_STATE_CD
			,CORP_STATE_NAME
			,CORP_POSTAL_CD
			,INS_AUDIT_KEY
			,UPD_AUDIT_KEY
         ) 
  VALUES (
			0,
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			0,
			0
          )
END

IF (SELECT COUNT(*) FROM dbo.PLAN_DIM WHERE PLAN_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.PLAN_DIM(PLAN_KEY, CLASS_PLAN_ID, CLASS_PLAN_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.PROCEDURE_DIM WHERE PROC_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.PROCEDURE_DIM(PROC_KEY, PROC_DESC, RLTD_PROC_CD, PROC_CLAIM_TYPE_CD, MODR_CD_2, MODR_CD_3, MODR_CD_4, PROC_CD, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.PRODUCT_DIM WHERE PROD_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.PRODUCT_DIM
	(
		PROD_KEY
		, PROD_ID
		, PROD_DESC
		, PROD_CAT_CD
		, PROD_CAT_DESC
		, PROD_TYPE_CD
		, PROD_TYPE_DESC
		, PLAN_EFF_DT
		, PLAN_TERM_DT
		, INS_AUDIT_KEY
		, UPD_AUDIT_KEY
		, MKTG_PROD_DESC
		, HIX_METAL_CD
		, HIX_METAL_DESC
		, HIX_PLAN_ID
	) 
    VALUES
	(
		0
		, @v_default_code
		, @v_default_desc
		, @v_default_code_short
		, @v_default_desc
		, @v_default_code_short
		, @v_default_desc
		, @v_default_date
		, @v_default_date
		, 0
		, 0
		, ''
		, ''
		, ''
		, ''
	)
END

IF (SELECT COUNT(*) FROM dbo.PROVIDER_DIM WHERE PROV_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.PROVIDER_DIM
    (
		PROV_KEY
		, PROV_SRCKEY
		, ENTITY_TYPE_DESC
		, PROV_TYPE_CD
		, PROV_TYPE_DESC
		, PROV_NAME
		, PRIM_SPEC_CD
		, PRIM_SPEC_DESC
		, PRIM_SPEC2_CD
		, PRIM_SPEC2_DESC
		, LGCY_PROV_ID
		, NATL_PROV_ID
		, FIRST_NAME
		, LAST_NAME
		, MID_INIT
		, COMM_PRAC_ID
		, TAX_ID
		, SSN
		, STATUS
		, SEX
		, BIRTH_DT
		, LANGUAGE_CD
		, LANGUAGE_DESC
		, TERM_DT
		, TERM_REAS_CD
		, TERM_REAS_DESC
		, ADDR_SRCKEY
		, PRIM_ADDR_TYPE
		, ENTITY_TYPE_CODE
		, PRIM_ADDR_LINE1
		, PRIM_ADDR_LINE2
		, PRIM_ADDR_LINE3
		, PRIM_CITY_NAME
		, PRIM_COUNTY
		, PRIM_STATE_CD
		, PRIM_POSTAL_CD
		, PRIM_CTRY_CD
		, PRIM_PHONE_NUM
		, PRIM_PHONE_EXT
		, REMIT_ADDR_LINE1
		, REMIT_ADDR_LINE2
		, REMIT_ADDR_LINE3
		, REMIT_CITY_NAME
		, REMIT_COUNTY
		, REMIT_STATE_CD
		, REMIT_POSTAL_CD
		, REMIT_COUNTRY_CD
		, REMIT_PHONE_NUM
		, REMIT_PHONE_EXT
		, SERVICE_REP
		, NON_PAR_EFF_DT
		, NON_PAR_TERM_DT
		, INS_AUDIT_KEY
		, UPD_AUDIT_KEY
		, CLAIM_EFT_CD
		, CLAIM_EFT_DESC
		, TAXONOMY_CD
	) 
    VALUES
    (
		0, '-1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', @v_default_date, '', '', @v_default_date, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', @v_default_date, @v_default_date, 0, 0, '', '',''
	)
END

IF (SELECT COUNT(*) FROM dbo.PROVENT_RELATIONSHIP WHERE PROVENT_REL_KEY = 0) =0
BEGIN
    INSERT INTO dbo.PROVENT_RELATIONSHIP(PROVENT_REL_KEY, PROV_KEY, PROVENT_KEY, PROVENT_REL_EFF_DT, PROVENT_REL_TERM_DT, PROVENT_REL_TRSN_CD, PROVENT_REL_TRSN_DESC, PROVENT_REL_TYPE_CD, PROVENT_REL_TYPE_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, 0, 0, @v_default_date, @v_default_date, '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.RECEIPT_DIM WHERE RCPT_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.RECEIPT_DIM(RCPT_KEY, RCPT_TYPE_CD, RCPT_TYPE_DESC, PMT_MTHD_CD, PMT_MTHD_DESC, RCPT_RSN_CD, RCPT_RSN_DESC, RCPT_SUSP_CD, RCPT_SUSP_DESC, BILL_PMT_STS_CD, BILL_PMT_STS_DESC, PMT_APPL_CD, PMT_APPL_DESC, BILL_CONTR_PMT_STS_CD, BILL_CONTR_PMT_STS_DESC, MANL_ALLCTN_CD, MANL_ALLCTN_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.REVENUE_DIM WHERE REV_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.REVENUE_DIM(REV_KEY, REV_CD, REV_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '-1', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.RXCLAIMLINE_DIM WHERE RXCLAIMLINE_KEY = 0) =0
BEGIN
	INSERT INTO dbo.RXCLAIMLINE_DIM
      (
		   RXCLAIMLINE_KEY
           ,COMPOUND_IND
           ,DELIVERY_METHOD
           ,COST_BASIS_CD
           ,COST_BASIS_DESC
           ,SPCL_BEN_PLAN_COVG_CD
           ,SPCL_BEN_PLAN_COVG_DESC
           ,RX_CLAIM_TYPE_CD
           ,RX_CLAIM_TYPE_DESC
           ,ADJ_REASON_CD
           ,ADJ_REASON_DESC
           ,FORMULARY_IND
           ,DISPENSE_AS_WRITTEN_CD
           ,DISPENSE_AS_WRITTEN_DESC
           ,PROC_OPTION_CD
           ,PROC_OPTION_DESC
           ,MANAGED_ACCESS_CD
           ,MANAGED_ACCESS_DESC
           ,LOCK_IN_PROC_CD
           ,DRUG_UTIL_REVIEW_CD
           ,DRUG_UTIL_REVIEW_DESC
           ,MEDICAID_WELFARE_CD
           ,MEDICAID_WELFARE_DESC
           ,COPAY_SOURCE_CD
           ,COPAY_SOURCE_DESC
           ,SPECIALTY_RX_CLAIM_CD
           ,SPECIALTY_RX_CLAIM_DESC
           ,PHARM_BENEFIT_IND
           ,FRONT_END_DED_CLAIM_IND
           ,MAC_REDUCED_IND
           ,OUTDATED_ACTIVITY_IND
           ,INS_AUDIT_KEY
           ,UPD_AUDIT_KEY
		   ,GENERIC_CD
		   ,GENERIC_DESC
		   ,BRAND_GENERIC
		   ,DATA_SOURCE_CD
		   ,DATA_SOURCE_DESC
	   )
     VALUES
      (
		   0
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,0
           ,0
           ,''
           ,''
           ,''
           ,''
           ,''
	  )
END

--IF (SELECT COUNT(*) FROM dbo.RXCLAIMPROFILE_DIM WHERE RXCLAIMPROFILEKEY = 0) = 0
--BEGIN
--    INSERT INTO dbo.RXCLAIMPROFILE_DIM(RXCLAIMPROFILEKEY, FORMULARYIND, PHARMBENEFITIND, DISPENSEASWRITTENCODE, DISPENSEASWRITTENDESC, ADJ_REASON_CD, ADJ_REASON_DESC, DRU_PROD_REVIEW_CD, DRU_PROD_REVIEW_DESC, LOCK_IN_PROC_CD, MANAGED_ACCESS_CD, MANAGED_ACCESS_DESC, PROC_OPTION_CD, PROC_OPTION_DESC, RX_CLAIM_TYPE_CD, RX_CLAIM_TYPE_DESC, COPAY_SOURCE_CD, COPAY_SOURCE_DESC, COST_BASIS_CD, COST_BASIS_DESC, MEDICAID_WELFARE_CD, MEDICAID_WELFARE_DESC, SPCL_BEN_PLAN_COVG_CD, SPCL_BEN_PLAN_COVG_DESC, SPECIALTY_RX_CLAIM_CD, SPECIALTY_RX_CLAIM_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
--    VALUES(0, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 0, 0)
--END

IF (SELECT COUNT(*) FROM dbo.SERVICE_DIM WHERE SERV_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.SERVICE_DIM(SERV_KEY, SERV_CD, SERV_DESC, SERV_CLAIM_TYPE_CD, SERV_RULE, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '-1', '', '', '', 0, 0)
END

-- TIER_DIM: Insert Default Row
IF (SELECT COUNT(*) FROM dbo.TIER_DIM WHERE TIER_KEY = 0) = 0
BEGIN
INSERT INTO [HPXR].[dbo].[TIER_DIM]
		   ([TIER_KEY]
		   ,[TIER_CD]
		   ,[TIER_NAME]
		   ,[TIER_DETAIL_CD]
		   ,[TIER_DETAIL_NAME]
		   ,[TIER_GROUP_CD]
		   ,[TIER_GROUP_NAME]
		   ,[TIER_PROD_CAT_CD]
		   ,[TIER_PROD_CAT_NAME]
		   ,[INS_AUDIT_KEY]
		   ,[UPD_AUDIT_KEY])
	 VALUES
		   (0
		   ,''
		   ,'Unassigned'
		   ,''
		   ,'Unassigned'
		   ,''
		   ,'Unassigned'
		   ,''
		   ,'Unassigned'
		   ,0
		   ,0)
END

IF (SELECT COUNT(*) FROM dbo.TRDG_PARTNR_DIM WHERE TRADG_PARTNR_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.TRDG_PARTNR_DIM(TRADG_PARTNR_KEY, TRADG_PARTNR_ID, TRADG_PARTNR_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, @v_default_srckey, '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.USER_DIM WHERE USER_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.USER_DIM
	(
		USER_KEY
		, USER_ID
		, USER_NAME
		, [USER_SITE_CD]
		--, USER_GRP_ID, USER_GRP_NAME
		, INS_AUDIT_KEY
		, UPD_AUDIT_KEY
		, USER_DEPT_ID
		, [USER_SUFFIX]
	) 
    VALUES
	(
		0
		, @v_default_srckey
		, @v_default_name
		, ''
		, 0
		, 0
		, ''
		, ''
	)
END

IF (SELECT COUNT(*) FROM dbo.CHECK_DIM WHERE CHECK_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.CHECK_DIM(CHECK_KEY, CHK_NUM, CHK_SEQ_NUM, CHK_REF_ID, CHK_CUR_STS_CD, CHK_CUR_STS_DESC, CHK_TYPE_CD, CHK_TYPE_DESC, BAT_PRINT_TYPE_CD, BAT_PRINT_TYPE_DESC, PAYEE_TYPE_CD, PAYEE_TYPE_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.PAYEE_DIM WHERE PAYEE_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.PAYEE_DIM(PAYEE_KEY, PAYEE_SRCKEY, FIRST_NAME, LAST_NAME, MID_INIT, PAYEE_NAME, PAYEE_TYPE_CD, PAYEE_TYPE_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, @v_default_srckey, @v_default_name, @v_default_name, '', @v_default_name, '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.REDUCTION_DIM WHERE REDUCTION_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.REDUCTION_DIM(REDUCTION_KEY, REDCT_STS_CD, REDCT_STS_DESC, REDCT_TYPE_CD, REDCT_TYPE_DESC, EXPLAN_CD, EVENT_TYPE_CD, EVENT_TYPE_DESC, OFFSET_RSN_CD, OFFSET_RSN_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', '', '', '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.GROUP_ADMIN_DIM WHERE GROUP_ADMIN_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.GROUP_ADMIN_DIM(GROUP_ADMIN_KEY, GROUP_ADMIN_ID, GROUP_ADMIN_DESC, SUB_SA_EXPLN_CD, SUB_SA_EXPLN_DESC, SUB_STOP_AGE, SUB_STOP_CD, SUB_STOP_DESC, SP_SA_EXPLN_CD, SP_SA_EXPLN_DESC, SP_STOP_AGE, SP_STOP_CD, SP_STOP_DESC, DEP_SA_EXPLN_CD, DEP_SA_EXPLN_DESC, DEP_STOP_AGE, DEP_STOP_CD, DEP_STOP_DESC, STU_SA_EXPLN_CD, STU_SA_EXPLN_DESC, STU_STOP_AGE, STU_STOP_CD, STU_STOP_DESC, WAITING_PER_IND_CD, WAITING_PER_IND_DESC, WAITING_PER_TYPE_CD, WAITING_PER_TYPE_DESC, WAITING_PER_VAL, COVG_BEG_CD, COVG_BEG_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', '', 0, '', '', '', '', 0, '', '', '', '', 0, '', '', '', '', 0, '', '', '', '', '', '', 0, '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.PRICING_DIM WHERE PRICING_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.PRICING_DIM(PRICING_KEY, PRICING_ID, PRICING_MODIFY_USER_ID, PRICING_MODIFY_DT, PRICING_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', @v_default_date, '', 0, 0)
END

--IF (SELECT COUNT(*) FROM dbo.PROVIDER_NETWORK_DIM WHERE PROV_NETWORK_KEY = 0) = 0
--BEGIN
--    INSERT INTO dbo.PROVIDER_NETWORK_DIM(PROV_NETWORK_KEY, TERM_REAS_CD, TERM_REAS_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
--    VALUES(0, '', '', 0, 0)
--END

IF (SELECT COUNT(*) FROM dbo.PRISM_TYPE_DIM WHERE PRISM_TYPE_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.PRISM_TYPE_DIM(PRISM_TYPE_KEY, PRISM_TYPE_DESC, DURATION_CD, DURATION_DESC, INS_AUDIT_KEY, UPD_AUDIT_KEY) 
    VALUES(0, '', '', '', 0, 0)
END

IF (SELECT COUNT(*) FROM dbo.SUB_EMPLOYMENT WHERE SUB_EMP_KEY = 0) = 0
BEGIN
    INSERT INTO dbo.SUB_EMPLOYMENT
		(
			SUB_EMP_KEY
		   ,MEM_KEY
           ,SUB_SRCKEY
           ,GRP_SUBGRP_KEY
           ,EMPL_EFF_DT_KEY
           ,EMPL_TERM_DT_KEY
           ,EMPL_TERM_REAS_CD
           ,EMPL_TERM_REAS_DESC
           ,OCCUPATION_CD
           ,OCCUPATION_DESC
           ,SUB_DEPT_CD
           ,SUB_DEPT_DESC
           ,SUB_LOCATION
           ,EMPL_TYPE_CD
           ,INS_AUDIT_KEY
           ,UPD_AUDIT_KEY
		)
    VALUES
		(
			0
		   ,0
           ,0
           ,0
           ,@v_default_date_key
           ,@v_default_date_key
           ,@v_default_code
           ,@v_default_desc
           ,@v_default_code
           ,@v_default_desc
           ,@v_default_code
           ,@v_default_desc
           ,@v_default_name
           ,@v_default_code
           ,0
           ,0
		)
END


IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'CMC_CLED') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000001, 'CMC_CLED', 'CLED_TRAD_PARTNER', 'Z8018', 'ENVOY Corporation', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000002, 'CMC_CLED', 'CLED_TRAD_PARTNER', 'Z8019', 'ENVOY Corporation', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000003, 'CMC_CLED', 'CLED_TRAD_PARTNER', 'Z8020', 'ENVOY Corporation', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000004, 'CMC_CLED', 'CLED_TRAD_PARTNER', 'Z8021', 'National Data Corp. (NDC) Professional', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000005, 'CMC_CLED', 'CLED_TRAD_PARTNER', 'Z8022', 'National Data Corp. (NDC) Hospital', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000006, 'CMC_CLED', 'CLED_TRAD_PARTNER', 'Z8025', 'AMB Professional Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000007, 'CMC_CLED', 'CLED_TRAD_PARTNER', 'Z8030', 'AMB Professional Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000008, 'CMC_CLED', 'CLED_TRAD_PARTNER', 'Z8040', 'ACS - Affiliated Computer Systems', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END 

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'DependentCoverage') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000010, 'ClaimRx', 'DependentCoverage', '000', 'HMO coverage only', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000011, 'ClaimRx', 'DependentCoverage', '100', 'CSO-cardholder & spouse only-1 card', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000012, 'ClaimRx', 'DependentCoverage', '1XX', 'CXX-cardholder, spouse & children thru age XX-1 card', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000013, 'ClaimRx', 'DependentCoverage', '145', 'C45-cardholder, spouse & a handicapped dependent-1 card', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000014, 'ClaimRx', 'DependentCoverage', '200', 'NC-no dep. coverage-1 card', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000015, 'ClaimRx', 'DependentCoverage', '299', 'NC-single coverage-2 cards', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000016, 'ClaimRx', 'DependentCoverage', '300', 'CSO-cardholder & spouse only-2 cards', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000017, 'ClaimRx', 'DependentCoverage', '3XX', 'CXX-cardholder, spouse & children thru age XX-2 cards', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000018, 'ClaimRx', 'DependentCoverage', '4XX', 'CXX-cardholder, spouse, & children thru age XX-3 cards', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000019, 'ClaimRx', 'DependentCoverage', '5XX', 'Spouse & children (thru age XX) only-1 card', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000020, 'ClaimRx', 'DependentCoverage', '600', 'Spouse only-1 card', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000021, 'ClaimRx', 'DependentCoverage', '7XX', 'Children (thru age XX) only-1 card', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000022, 'ClaimRx', 'DependentCoverage', '8XX', 'Cardholder & children (thru age XX) only 1 single cover card (NC) 1 child only (CSS)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000023, 'ClaimRx', 'DependentCoverage', '9XX', 'Cardholder & children (thru age XX) only 1 card reads CXX', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000024, 'ClaimRx', 'DependentCoverage', 'OXX', 'Cardholder & children (thru age XX) only same as 8XX above, but only 1 card', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END 

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'FrontEndDeductibleCoverage') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000031, 'ClaimRx', 'FrontEndDeductibleCoverage', 'S', 'Single', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000032, 'ClaimRx', 'FrontEndDeductibleCoverage', 'T', 'Two-party', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000033, 'ClaimRx', 'FrontEndDeductibleCoverage', 'F', 'Family', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'AdjustmentReason') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000050, 'ClaimRx', 'AdjustmentReason', '01', 'Paid to Wrong Provider', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000051, 'ClaimRx', 'AdjustmentReason', '02', 'Ingredient Cost', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000052, 'ClaimRx', 'AdjustmentReason', '03', 'Dispensing Fee', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000053, 'ClaimRx', 'AdjustmentReason', '04', 'Deductible (Copay)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000054, 'ClaimRx', 'AdjustmentReason', '05', 'Sales Tax', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000055, 'ClaimRx', 'AdjustmentReason', '06', 'Pharmacy Charge-back', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000056, 'ClaimRx', 'AdjustmentReason', '08', 'Correct Previous Adjustment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000057, 'ClaimRx', 'AdjustmentReason', '09', 'Claim Overpayment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000058, 'ClaimRx', 'AdjustmentReason', '13', 'Pharmacy Audit Recovery', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000059, 'ClaimRx', 'AdjustmentReason', '18', 'EFT Payment Correction', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000060, 'ClaimRx', 'AdjustmentReason', '29', 'GPIP', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000061, 'ClaimRx', 'AdjustmentReason', '31', 'Void Direct Check', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000062, 'ClaimRx', 'AdjustmentReason', '32', 'Cardholder Terminee Recovery', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000063, 'ClaimRx', 'AdjustmentReason', '38', 'Pharmacy Recovery', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000064, 'ClaimRx', 'AdjustmentReason', '39', 'Special Cardholder Checks', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000065, 'ClaimRx', 'AdjustmentReason', '40', 'Claim Misbilled', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000066, 'ClaimRx', 'AdjustmentReason', '41', 'Sponsor Recovery', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000067, 'ClaimRx', 'AdjustmentReason', '46', 'Fee Sharing Debit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000068, 'ClaimRx', 'AdjustmentReason', '47', 'Fee Sharing Credit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000069, 'ClaimRx', 'AdjustmentReason', '48', 'Performance Fee Adjustment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000070, 'ClaimRx', 'AdjustmentReason', '49', 'Service Fee Adjustment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000071, 'ClaimRx', 'AdjustmentReason', '55', 'A/R level adjustment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000072, 'ClaimRx', 'AdjustmentReason', '79', 'Unknown', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000073, 'ClaimRx', 'AdjustmentReason', '84', 'Unknown', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000074, 'ClaimRx', 'AdjustmentReason', '85', 'Unknown', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000075, 'ClaimRx', 'AdjustmentReason', '99', 'Unknown', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'DispensedAsWritten') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000080, 'ClaimRx', 'DispensedAsWritten', '0', 'No DAW', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000081, 'ClaimRx', 'DispensedAsWritten', '1', 'Physician DAW', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000082, 'ClaimRx', 'DispensedAsWritten', '2', 'Patient DAW', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000083, 'ClaimRx', 'DispensedAsWritten', '3', 'Pharmacy DAW', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000084, 'ClaimRx', 'DispensedAsWritten', '4', 'No generic available', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000085, 'ClaimRx', 'DispensedAsWritten', '5', 'Brand dispensed as generic', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000086, 'ClaimRx', 'DispensedAsWritten', '6', 'Override', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000087, 'ClaimRx', 'DispensedAsWritten', '7', 'Substitution Not Allowed - Brand Drug Mandated by Law', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000088, 'ClaimRx', 'DispensedAsWritten', '8', 'Substitution Allowed - Generic Drug Not Available in Marketplace', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000089, 'ClaimRx', 'DispensedAsWritten', '9', 'Substitution Allowed By Prescriber but Plan Requests Brand', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'ManagedAccess') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000090, 'ClaimRx', 'ManagedAccess', ' ', 'Does not apply', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000091, 'ClaimRx', 'ManagedAccess', 'A', 'Authorizes multiple Plan Matrix Drug override consisting of any combination listed below', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000092, 'ClaimRx', 'ManagedAccess', 'B', 'Managed Access copay used', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000093, 'ClaimRx', 'ManagedAccess', 'C', 'Covered authorization for a drug thats normally excluded from Plan', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000094, 'ClaimRx', 'ManagedAccess', 'D', 'Claim rejected for lack of prior authorization, due to an entry in the Managed Access Drug Table', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000095, 'ClaimRx', 'ManagedAccess', 'E', 'Excluded authorization for a drug thats normally covered on the Plan', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000096, 'ClaimRx', 'ManagedAccess', 'F', 'MAC penalty was overridden', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000097, 'ClaimRx', 'ManagedAccess', 'L', 'Lock in/out of a patient to a specific pharmacy physician or drug', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000098, 'ClaimRx', 'ManagedAccess', 'M', 'Managed Dispensing Plan (MDP) authorization for Non-MDP drug', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000099, 'ClaimRx', 'ManagedAccess', 'P', 'Override of Plan limitations for quantity or days supply', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000100, 'ClaimRx', 'ManagedAccess', 'S', 'By-pass Step Therapy', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000101, 'ClaimRx', 'ManagedAccess', 'T', 'MDP trial period was overridden', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000102, 'ClaimRx', 'ManagedAccess', 'U', 'MDP trial and copay were overridden', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000103, 'ClaimRx', 'ManagedAccess', 'V', 'Vacation Supply', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'DrugUtilizationReview') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000104, 'ClaimRx', 'DrugUtilizationReview', ' ', 'No DUR processing', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000105, 'ClaimRx', 'DrugUtilizationReview', 'D', 'DUR processing', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000106, 'ClaimRx', 'DrugUtilizationReview', 'A', 'An alert was issued', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'MedicaidWelfare') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000110, 'ClaimRx', 'MedicaidWelfare', '54', 'Deloitte Touche TPL Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000111, 'ClaimRx', 'MedicaidWelfare', '55', 'State of Alaska First Health Services Corp.', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000112, 'ClaimRx', 'MedicaidWelfare', '38', 'State of Alabama Medicaid Agency', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000113, 'ClaimRx', 'MedicaidWelfare', '10', 'Arizona Dept. of Health Services Insurance', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000114, 'ClaimRx', 'MedicaidWelfare', '64', 'Tuba City Indian Center', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000115, 'ClaimRx', 'MedicaidWelfare', '67', 'Division of Indian Health PHS Indian Health Center', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000116, 'ClaimRx', 'MedicaidWelfare', '9', 'Department of Health Services Recovery Branch', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000117, 'ClaimRx', 'MedicaidWelfare', '09', 'Department of Health Services Recovery Branch', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000118, 'ClaimRx', 'MedicaidWelfare', '61', 'Santa Barbara County Special Health Car Authority', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000119, 'ClaimRx', 'MedicaidWelfare', '62', 'California Childrens Services Hillman Health Center', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000120, 'ClaimRx', 'MedicaidWelfare', '17', 'Colorado Dept. of Social Services (BCBS Med Post Payment Unit)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000121, 'ClaimRx', 'MedicaidWelfare', '30', 'Connecticut D.I.M.', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000122, 'ClaimRx', 'MedicaidWelfare', '57', 'District of Columbia Treasurer', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000123, 'ClaimRx', 'MedicaidWelfare', '31', 'Delaware Dept. of Economic Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000124, 'ClaimRx', 'MedicaidWelfare', '36', 'Florida Medicaid 3rd Party Recovery', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000125, 'ClaimRx', 'MedicaidWelfare', '29', 'Georgia DMA C/O EDS TPL Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000126, 'ClaimRx', 'MedicaidWelfare', '8', 'Iowa Dept. of Human Services 3rd Party Liability Sec/Unisys', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000127, 'ClaimRx', 'MedicaidWelfare', '08', 'Iowa Dept. of Human Services 3rd Party Liability Sec/Unisys', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000128, 'ClaimRx', 'MedicaidWelfare', '19', 'State of Idaho TPR Unit 6th Floor Towers', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000129, 'ClaimRx', 'MedicaidWelfare', '46', 'Illinois Dept. of Public Aid IDPA Drug Recovery Project', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000130, 'ClaimRx', 'MedicaidWelfare', '69', 'Illinois Dept. of Public Health', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000131, 'ClaimRx', 'MedicaidWelfare', '70', 'IDOR/MSI', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000132, 'ClaimRx', 'MedicaidWelfare', '34', 'EDS - Third Party Liability', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000133, 'ClaimRx', 'MedicaidWelfare', '45', 'Lake County Dept. of Public Welfare', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000134, 'ClaimRx', 'MedicaidWelfare', '25', 'Social & Rehabilitation TPR Medical Collections Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000135, 'ClaimRx', 'MedicaidWelfare', '32', 'Kentucky State Treasurer', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000136, 'ClaimRx', 'MedicaidWelfare', '39', 'DHH / Bureau of Health Services Financing', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000137, 'ClaimRx', 'MedicaidWelfare', '13', 'Post Payment Recovery', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000138, 'ClaimRx', 'MedicaidWelfare', '21', 'Kidney Disease Program', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000139, 'ClaimRx', 'MedicaidWelfare', '44', 'State of Maine DHS / TPL Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000140, 'ClaimRx', 'MedicaidWelfare', '3', 'Michigan Dept. of Social Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000141, 'ClaimRx', 'MedicaidWelfare', '03', 'Michigan Dept. of Social Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000142, 'ClaimRx', 'MedicaidWelfare', '5', 'The Minnesota Dept. of Human Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000143, 'ClaimRx', 'MedicaidWelfare', '05', 'The Minnesota Dept. of Human Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000144, 'ClaimRx', 'MedicaidWelfare', '35', 'Missouri Division of Medical Services (3rd Party Liability Unit)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000145, 'ClaimRx', 'MedicaidWelfare', '49', 'State of Mississippi', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000146, 'ClaimRx', 'MedicaidWelfare', '6', 'Indian Health Service', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000147, 'ClaimRx', 'MedicaidWelfare', '06', 'Indian Health Service', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000148, 'ClaimRx', 'MedicaidWelfare', '27', 'State of Montana Medicaid / C/O Consultec Inc.', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000149, 'ClaimRx', 'MedicaidWelfare', '40', 'Montana Dept. of Institutions (Montana State Treasurer)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000150, 'ClaimRx', 'MedicaidWelfare', '47', 'North Carolina Dept. of Human Resources', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000151, 'ClaimRx', 'MedicaidWelfare', '56', 'Buncombe County Health Dept.', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000152, 'ClaimRx', 'MedicaidWelfare', '68', 'North Dakota Dept. of Human Resources', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000153, 'ClaimRx', 'MedicaidWelfare', '12', 'Nebraska Dept. of Social Services (Third Party Liability)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000154, 'ClaimRx', 'MedicaidWelfare', '42', 'New Hampshire Dept. of Health and Human Services C/O EDS Third Party Liability', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000155, 'ClaimRx', 'MedicaidWelfare', '11', 'Treasurer State of New Jersey ADDP', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000156, 'ClaimRx', 'MedicaidWelfare', '59', 'Treasurer State of New Jersey C/O HBRD', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000157, 'ClaimRx', 'MedicaidWelfare', '23', 'State of New Mexico Human Services Dept. / TPL Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000158, 'ClaimRx', 'MedicaidWelfare', '33', 'United States Public Health Service (Gallup Ind. Medical Center)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000159, 'ClaimRx', 'MedicaidWelfare', '26', 'Fiscal Agency - Nevada Medicaid Program', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000160, 'ClaimRx', 'MedicaidWelfare', '18', 'Chataqua County Dept. of Social Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000161, 'ClaimRx', 'MedicaidWelfare', '20', 'Chenango County Dept. of Social Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000162, 'ClaimRx', 'MedicaidWelfare', '24', 'Niagara County Dept. of Social Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000163, 'ClaimRx', 'MedicaidWelfare', '28', 'New York State ADAP Program', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000164, 'ClaimRx', 'MedicaidWelfare', '37', 'Herkimer County Dept. of Social Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000165, 'ClaimRx', 'MedicaidWelfare', '51', 'Erie County Dept. of Social Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000166, 'ClaimRx', 'MedicaidWelfare', '53', 'Suffolk County Dept. of Social Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000167, 'ClaimRx', 'MedicaidWelfare', '60', 'New York State Dept. of Social Services Third Party Resources', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000168, 'ClaimRx', 'MedicaidWelfare', '66', 'Chataqua County Dept. of Finance', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000169, 'ClaimRx', 'MedicaidWelfare', '15', 'Ohio Dept. of Human Services Third Party Recovery Section', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000170, 'ClaimRx', 'MedicaidWelfare', '22', 'Dept. of Human Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000171, 'ClaimRx', 'MedicaidWelfare', '52', 'Oklahoma City Area Indian Health Service', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000172, 'ClaimRx', 'MedicaidWelfare', '16', 'Adult & Family Service Division (Post Payment Reimbursement)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000173, 'ClaimRx', 'MedicaidWelfare', '63', 'Indian Health Service (NISU)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000174, 'ClaimRx', 'MedicaidWelfare', '2', 'PACE Program (Pennsylvania Dept. of Aging)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000175, 'ClaimRx', 'MedicaidWelfare', '02', 'PACE Program (Pennsylvania Dept. of Aging)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000176, 'ClaimRx', 'MedicaidWelfare', '48', 'South Carolina State Health Human Service Financial Committee Report and Records Division', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000177, 'ClaimRx', 'MedicaidWelfare', '41', 'Department of Social Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000178, 'ClaimRx', 'MedicaidWelfare', '43', 'State of Tennessee Dept. of Health & Environment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000179, 'ClaimRx', 'MedicaidWelfare', '14', 'Texas Dept. of Human Services TPR Recovery Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000180, 'ClaimRx', 'MedicaidWelfare', '4', 'Office of Recovery Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000181, 'ClaimRx', 'MedicaidWelfare', '04', 'Office of Recovery Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000182, 'ClaimRx', 'MedicaidWelfare', '58', 'Dept. of Medical Assistance Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000183, 'ClaimRx', 'MedicaidWelfare', '65', 'State of Virginia / VDMA TPL', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000184, 'ClaimRx', 'MedicaidWelfare', '50', 'Vermont Dept. of Social Welfare (Medicaid Recoupment)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000185, 'ClaimRx', 'MedicaidWelfare', '7', 'Financial Recovery Unit - Medicaid', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000186, 'ClaimRx', 'MedicaidWelfare', '07', 'Financial Recovery Unit - Medicaid', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000187, 'ClaimRx', 'MedicaidWelfare', '1', 'Department of Health & Social 3TPL Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000188, 'ClaimRx', 'MedicaidWelfare', '01', 'Department of Health & Social 3TPL Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000189, 'ClaimRx', 'MedicaidWelfare', '71', 'Division of Health Car Financing TPL Consultec Inc.', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

--CODE_DESC where CODE_TYPE = ''ClaimRx' and CODE_CATEGORY = 'CopaySource'	Copay Source Description	"Copay Source Description:
--‘N’ – The benefit copay was not 100%
--‘Y’ – The benefit copay was 100%"
-- * Remap Caremark 'O' to 'Y' and Blank to 'N' 
IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'CopaySource') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000190, 'ClaimRx', 'CopaySource', 'N', 'The benefit copay was not 100%', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000191, 'ClaimRx', 'CopaySource', 'Y', 'The benefit copay was 100%', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'SpecialtyRx') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000192, 'ClaimRx', 'SpecialtyRx', 'N', 'Client is an SRX client but not an SRx drug', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000193, 'ClaimRx', 'SpecialtyRx', ' ', 'Client is not an SRx client', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000194, 'ClaimRx', 'SpecialtyRx', 'P', 'The drug is an SRx drug but the submitting pharmacy is not approved to submit SRx claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000195, 'ClaimRx', 'SpecialtyRx', 'E', 'Exclusive contract and exclusive reimbursement rate', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000196, 'ClaimRx', 'SpecialtyRx', 'M', 'A Managed Access record was used for an SRx drug', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000197, 'ClaimRx', 'SpecialtyRx', 'L', 'Open contract and exclusive reimbursement rate', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000198, 'ClaimRx', 'SpecialtyRx', 'R', 'Open contract and network reimbursement rate', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000199, 'ClaimRx', 'SpecialtyRx', 'J', 'Preferred contract and exclusive reimbursement rate', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000200, 'ClaimRx', 'SpecialtyRx', 'K', 'Preferred contract and preferred reimbursement rate', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000201, 'ClaimRx', 'SpecialtyRx', 'O', 'Contract Type Override used SRx reimbursement rate', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000202, 'ClaimRx', 'SpecialtyRx', 'Q', 'Contract Type Override used network reimbursement rate', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000203, 'ClaimRx', 'SpecialtyRx', 'U', 'Process as valid SRx Mail using Managed Access override backend non-SRx claim', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000204, 'ClaimRx', 'SpecialtyRx', 'V', 'Process as valid SRx Mail backend non-SRx claim', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'DrugDosageForm') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000205, 'ClaimRx', 'DrugDosageForm', '01', 'Combination Forms', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000206, 'ClaimRx', 'DrugDosageForm', '02', 'Test Kits', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000207, 'ClaimRx', 'DrugDosageForm', '03', 'Contraceptive Devices', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000208, 'ClaimRx', 'DrugDosageForm', '04', 'Devices', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000209, 'ClaimRx', 'DrugDosageForm', '05', 'Patch/Disc', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000210, 'ClaimRx', 'DrugDosageForm', '06', 'Chewable (candy) Bar', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000211, 'ClaimRx', 'DrugDosageForm', '07', 'Dosepak', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000212, 'ClaimRx', 'DrugDosageForm', '08', 'Oral Packet', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000213, 'ClaimRx', 'DrugDosageForm', '10', 'Tablet', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000214, 'ClaimRx', 'DrugDosageForm', '11', 'Enteric Coated Tablet', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000215, 'ClaimRx', 'DrugDosageForm', '12', 'Sustained Release Tablet', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000216, 'ClaimRx', 'DrugDosageForm', '13', 'Buccal/Sublingual Tablet', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000217, 'ClaimRx', 'DrugDosageForm', '14', 'Chewable Tablet', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000218, 'ClaimRx', 'DrugDosageForm', '15', 'Soluble Tablet', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000219, 'ClaimRx', 'DrugDosageForm', '16', 'Tablet Unspecified', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000220, 'ClaimRx', 'DrugDosageForm', '19', 'Capsule Delayed Release', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000221, 'ClaimRx', 'DrugDosageForm', '20', 'Capsule', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000222, 'ClaimRx', 'DrugDosageForm', '21', 'Sustained Release Capsule', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000223, 'ClaimRx', 'DrugDosageForm', '22', 'Capsule Unspecified ', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000224, 'ClaimRx', 'DrugDosageForm', '23', '21 Day Supply', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000225, 'ClaimRx', 'DrugDosageForm', '24', '28 Day Supply', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000226, 'ClaimRx', 'DrugDosageForm', '25', 'Enteric Coated Capsule', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000227, 'ClaimRx', 'DrugDosageForm', '30', 'Lozenge/Troch', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000228, 'ClaimRx', 'DrugDosageForm', '31', 'Internal Powder', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000229, 'ClaimRx', 'DrugDosageForm', '32', 'Chewing Gum', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000230, 'ClaimRx', 'DrugDosageForm', '33', 'Granules', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000231, 'ClaimRx', 'DrugDosageForm', '34', 'Swabs', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000232, 'ClaimRx', 'DrugDosageForm', '35', 'Uretheal Suppository', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000233, 'ClaimRx', 'DrugDosageForm', '37', 'Oils and Extracts', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000234, 'ClaimRx', 'DrugDosageForm', '40', 'Injectable', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000235, 'ClaimRx', 'DrugDosageForm', '41', 'Sustained Release Injectable', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000236, 'ClaimRx', 'DrugDosageForm', '42', 'Injectable Unspecified', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000237, 'ClaimRx', 'DrugDosageForm', '43', 'Injectable Lyophilized Powder', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000238, 'ClaimRx', 'DrugDosageForm', '50', 'Ophthalmic Solid (Cream/Ointment)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000239, 'ClaimRx', 'DrugDosageForm', '51', 'Ophthalmic Liquid (Drops/Liquid)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000240, 'ClaimRx', 'DrugDosageForm', '52', 'Ophthalmic/Otic', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000241, 'ClaimRx', 'DrugDosageForm', '53', 'Ophthalmic Liq. (Compliance Cap)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000242, 'ClaimRx', 'DrugDosageForm', '54', 'Nebulizer Solutions', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000243, 'ClaimRx', 'DrugDosageForm', '55', 'Non Drug', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000244, 'ClaimRx', 'DrugDosageForm', '56', 'Rectal Foam', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000245, 'ClaimRx', 'DrugDosageForm', '60', 'Elixir', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000246, 'ClaimRx', 'DrugDosageForm', '61', 'Suspension', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000247, 'ClaimRx', 'DrugDosageForm', '62', 'Syrup', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000248, 'ClaimRx', 'DrugDosageForm', '63', 'Solution', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000249, 'ClaimRx', 'DrugDosageForm', '64', 'Emulsion', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000250, 'ClaimRx', 'DrugDosageForm', '65', 'Drops', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000251, 'ClaimRx', 'DrugDosageForm', '66', 'Pediatric Liquid', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000252, 'ClaimRx', 'DrugDosageForm', '67', 'Liquid', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000253, 'ClaimRx', 'DrugDosageForm', '68', 'Sustained Release Liquid', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000254, 'ClaimRx', 'DrugDosageForm', '69', 'Rectal Cream / Ointment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000255, 'ClaimRx', 'DrugDosageForm', '70', 'Rectal Suppository', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000256, 'ClaimRx', 'DrugDosageForm', '71', 'Vaginal Suppository', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000257, 'ClaimRx', 'DrugDosageForm', '72', 'Vaginal Tablet', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000258, 'ClaimRx', 'DrugDosageForm', '73', 'Vaginal Cream', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000259, 'ClaimRx', 'DrugDosageForm', '74', 'Vaginal Foam', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000260, 'ClaimRx', 'DrugDosageForm', '75', 'Urethral Suppository', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000261, 'ClaimRx', 'DrugDosageForm', '76', 'Enema', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000262, 'ClaimRx', 'DrugDosageForm', '77', 'Douche', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000263, 'ClaimRx', 'DrugDosageForm', '78', 'Vaginal Ointment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000264, 'ClaimRx', 'DrugDosageForm', '79', 'Contraceptive Sponge', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000265, 'ClaimRx', 'DrugDosageForm', '80', 'External Ointment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000266, 'ClaimRx', 'DrugDosageForm', '81', 'External Cream', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000267, 'ClaimRx', 'DrugDosageForm', '82', 'Dental Products Solid', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000268, 'ClaimRx', 'DrugDosageForm', '83', 'Aerosol Powder', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000269, 'ClaimRx', 'DrugDosageForm', '84', 'Aerosol Spray', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000270, 'ClaimRx', 'DrugDosageForm', '85', 'External Liquid (Solution, Lotion Concentrate, Scrub)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000271, 'ClaimRx', 'DrugDosageForm', '86', 'External Powder', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000272, 'ClaimRx', 'DrugDosageForm', '87', 'Dental Mouth Rinse', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000273, 'ClaimRx', 'DrugDosageForm', '88', 'Inhalant - Refill Canister only', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000274, 'ClaimRx', 'DrugDosageForm', '89', 'External Gel', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000275, 'ClaimRx', 'DrugDosageForm', '90', 'Irrigant', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000276, 'ClaimRx', 'DrugDosageForm', '91', 'Gargle', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000277, 'ClaimRx', 'DrugDosageForm', '92', 'Throat Spray or Swabs', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000278, 'ClaimRx', 'DrugDosageForm', '93', 'Nasal', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000279, 'ClaimRx', 'DrugDosageForm', '94', 'Inhalant - Complete Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000280, 'ClaimRx', 'DrugDosageForm', '95', 'Otic', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000281, 'ClaimRx', 'DrugDosageForm', '96', 'Soap', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000282, 'ClaimRx', 'DrugDosageForm', '97', 'Stick', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000283, 'ClaimRx', 'DrugDosageForm', '98', 'Dressing/Bandage', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000284, 'ClaimRx', 'DrugDosageForm', '99', 'Miscellaneous/Unspecified', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'GenericBrandTherapy') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000285, 'ClaimRx', 'GenericBrandTherapy', '1', 'Generic drug - Will be priced as Brand if Compound Indicator = Y', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000286, 'ClaimRx', 'GenericBrandTherapy', '2', 'Branded drug (Innovator)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000287, 'ClaimRx', 'GenericBrandTherapy', '3', 'Generic Drug/Step Therapy REJECTED (Applies only to clients utilizing Step Therapy Protocol)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000288, 'ClaimRx', 'GenericBrandTherapy', '4', 'Branded Drug/Step Therapy REJECTED (Applies only to clients utilizing Step Therapy Protocol)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000289, 'ClaimRx', 'GenericBrandTherapy', '5', '100% Copay', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'MutiSingleSource') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000290, 'ClaimRx', 'MutiSingleSource', '1', 'Multi-source', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000291, 'ClaimRx', 'MutiSingleSource', '2', 'Single source', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'ClaimType') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000292, 'ClaimRx', 'ClaimType', '01', 'Original (UCF) claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000293, 'ClaimRx', 'ClaimType', '02', 'Original (UCF) claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000294, 'ClaimRx', 'ClaimType', '03', 'Re-submitted rejects', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000295, 'ClaimRx', 'ClaimType', '05', 'Computer submitted claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000296, 'ClaimRx', 'ClaimType', '06', 'Computer submitted claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000297, 'ClaimRx', 'ClaimType', '08', 'Tape submitted claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000298, 'ClaimRx', 'ClaimType', '20', 'RECAP claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000299, 'ClaimRx', 'ClaimType', '21', 'RECAP/PAID claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000300, 'ClaimRx', 'ClaimType', '22', 'RECAP/PAID claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000301, 'ClaimRx', 'ClaimType', '23', 'RECAP/PAID claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000302, 'ClaimRx', 'ClaimType', 'DD', 'Direct claims (submitted by cardholder)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000303, 'ClaimRx', 'ClaimType', 'AA', 'Adjustments', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000304, 'ClaimRx', 'ClaimType', 'CP', 'Capitated claims', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000305, 'ClaimRx', 'ClaimType', 'RV', 'Reversals', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000306, 'ClaimRx', 'ClaimType', '38', 'Pharmacy Valid Billed Denial Detail Claim', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000307, 'ClaimRx', 'ClaimType', '48', 'Direct Valid Billed Denial Detail Claim', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ESIRX' AND CODE_CATEGORY = 'DrugType') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000308, 'ESIRX', 'DrugType', '0', 'Not Specified', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000309, 'ESIRX', 'DrugType', '1', 'Single Source Brand', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000310, 'ESIRX', 'DrugType', '2', 'Branded Generic', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000311, 'ESIRX', 'DrugType', '3', 'Generic', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000312, 'ESIRX', 'DrugType', '4', 'Medical supplies', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
	VALUES(10000313, 'ESIRX', 'DrugType', '5', 'Multi-Source Brand', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'PriceSource') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000350, 'ClaimRx', 'PriceSource', 'M', 'MAC price', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000351, 'ClaimRx', 'PriceSource', 'A', 'Plan AWP price', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000352, 'ClaimRx', 'PriceSource', 'C', 'Claimed ingredient cost', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000353, 'ClaimRx', 'PriceSource', 'U', 'Retail price', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000354, 'ClaimRx', 'PriceSource', 'D', 'MDP price (dispensing fee modified)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000355, 'ClaimRx', 'PriceSource', 'W', 'MCS logic (uses the lesser of copay or U&C)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000356, 'ClaimRx', 'PriceSource', 'H', 'House Brand', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000357, 'ClaimRx', 'PriceSource', 'N', 'No Cost', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000358, 'ClaimRx', 'PriceSource', 'ZZ', 'Unknown', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000359, 'ClaimRx', 'PriceSource', 'Q', 'Plan AWP price', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000360, 'ClaimRx', 'PriceSource', 'Z', 'Plan AWP price', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

-- Testing: SELECT * FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ClaimRx' AND CODE_CATEGORY = 'PriceSource' ORDER BY CODE_KEY
-- Testing: SELECT * FROM dbo.CODE_MGT WHERE CODE_KEY > 10000000

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ESIRX' AND CODE_CATEGORY = 'ProcessType') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000400, 'ESIRX', 'ProcessType', '1', 'Network (retail)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000401, 'ESIRX', 'ProcessType', '2', 'ESI Owned Mail and CuraScripts', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000402, 'ESIRX', 'ProcessType', '3', 'Member', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'aaCaremarkRxClaimDetail' AND CODE_CATEGORY = 'CostBasis') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000403, 'aaCaremarkRxClaimDetail', 'CostBasis', '01', 'AWP', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000404, 'aaCaremarkRxClaimDetail', 'CostBasis', '1P', 'Pre-settlement AWP', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000405, 'aaCaremarkRxClaimDetail', 'CostBasis', '02', 'ACQ', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000406, 'aaCaremarkRxClaimDetail', 'CostBasis', '03', 'Manufacturer Direct Pricing', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000407, 'aaCaremarkRxClaimDetail', 'CostBasis', '04', 'Federal upper limit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000408, 'aaCaremarkRxClaimDetail', 'CostBasis', '05', 'Average Generic Pricing', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000409, 'aaCaremarkRxClaimDetail', 'CostBasis', '06', 'U&C', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000410, 'aaCaremarkRxClaimDetail', 'CostBasis', '07', 'Submitted Ingredient Cost', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000411, 'aaCaremarkRxClaimDetail', 'CostBasis', '08', 'State MAC', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000412, 'aaCaremarkRxClaimDetail', 'CostBasis', '09', 'Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000413, 'aaCaremarkRxClaimDetail', 'CostBasis', '10', 'U&C or Copay', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
    
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'aaCaremarkRxClaimDetail' AND CODE_CATEGORY = 'RecordStatusCode') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000414, 'aaCaremarkRxClaimDetail', 'RecordStatusCode', '5', 'Captured', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000415, 'aaCaremarkRxClaimDetail', 'RecordStatusCode', '6', 'Reverse Captured', @v_default_eff_date, @v_default_term_date, 'DEFAULT')    
END

IF (SELECT COUNT(*) FROM dbo.MEDICAID_DIM) = 0
BEGIN
	INSERT INTO MEDICAID_DIM
	select
		0
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,0
		,0
END

IF (SELECT COUNT(*) FROM dbo.SERVICE_AREA_DIM) = 0
BEGIN
	INSERT INTO dbo.SERVICE_AREA_DIM
	select
		0
		,''
		,''
		,''
		,''
		,''
END



IF (SELECT COUNT(*) FROM dbo.UM_RXDRUG_DIM) = 0
BEGIN
	INSERT INTO dbo.UM_RXDRUG_DIM

	select
		0
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,''
		,0
		,0

END

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Start NCDPDP insert into CODE_MGT
IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Client Pricing Basis Of Cost') = 0
BEGIN

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000464, 'NCPDP', 'Client Pricing Basis Of Cost', '', 'Not Specified', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000416, 'NCPDP', 'Client Pricing Basis Of Cost', '01', 'Average Wholesale Price', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000417, 'NCPDP', 'Client Pricing Basis Of Cost', '02', 'Acquisition Cost (ACQ)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000418, 'NCPDP', 'Client Pricing Basis Of Cost', '03', 'Manufacturer Direct Price', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000419, 'NCPDP', 'Client Pricing Basis Of Cost', '04', 'Federal Upper Limit (FUL)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000420, 'NCPDP', 'Client Pricing Basis Of Cost', '05', 'Average Generic Price', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000421, 'NCPDP', 'Client Pricing Basis Of Cost', '06', 'Usual & Customary', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000422, 'NCPDP', 'Client Pricing Basis Of Cost', '07', 'Submitted Ingredient Cost', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000423, 'NCPDP', 'Client Pricing Basis Of Cost', '08', 'State MAC', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000424, 'NCPDP', 'Client Pricing Basis Of Cost', '09', 'Unit', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000425, 'NCPDP', 'Client Pricing Basis Of Cost', '10', 'Usual & Customary or Copay', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	

END

	
IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Record Status Code') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000426, 'NCPDP', 'Record Status Code', '1', 'Paid', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000427, 'NCPDP', 'Record Status Code', '2', 'Rejected', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000428, 'NCPDP', 'Record Status Code', '3', 'Reversed', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000429, 'NCPDP', 'Record Status Code', '4', 'Adjusted', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000430, 'NCPDP', 'Record Status Code', '5', 'Captured', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000431, 'NCPDP', 'Record Status Code', '6', 'Reverse – Captured', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Adjustment Reason Code') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000432, 'NCPDP', 'Adjustment Reason Code', 'F', 'Flat Adjustment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000433, 'NCPDP', 'Adjustment Reason Code', 'P', 'Paired Adjustment ', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000434, 'NCPDP', 'Adjustment Reason Code', 'S', 'Standard Adjustment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Formulary Status') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000435, 'NCPDP', 'Formulary Status', 'I', 'Drug on Formulary; Non‐Preferred', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000436, 'NCPDP', 'Formulary Status', 'J', 'Drug not on Formulary; Non‐Preferred', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000437, 'NCPDP', 'Formulary Status', 'K', 'Drug not on Formulary; Preferred', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000438, 'NCPDP', 'Formulary Status', 'N', 'Drug not on Formulary; Neutral', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000439, 'NCPDP', 'Formulary Status', 'P', 'Drug on Formulary', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000440, 'NCPDP', 'Formulary Status', 'Q', 'Drug not on Formulary', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000441, 'NCPDP', 'Formulary Status', 'T', 'Drug on Formulary; Preferred', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000442, 'NCPDP', 'Formulary Status', 'Y', 'Drug on Formulary; Neutral', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000443, 'NCPDP', 'Formulary Status', '0', 'Drug not on Formulary', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000444, 'NCPDP', 'Formulary Status', '1', 'Drug on Formulary', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000445, 'NCPDP', 'Formulary Status', '', 'Not Specified', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Dispense as Written') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000446, 'NCPDP', 'Dispense as Written', '0', 'No Product Selection Indicated', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000447, 'NCPDP', 'Dispense as Written', '1', 'Substitution Not Allowed by Prescriber', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000448, 'NCPDP', 'Dispense as Written', '2', 'Substitution Allowed ‐ Patient Requested Product Dispensed', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000449, 'NCPDP', 'Dispense as Written', '3', 'Substitution Allowed ‐ Pharmacist Selected Product Dispensed', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000450, 'NCPDP', 'Dispense as Written', '4', 'Substitution Allowed ‐ Generic Drug Not in Stock', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000451, 'NCPDP', 'Dispense as Written', '5', 'Substitution Allowed ‐ Brand Drug Dispensed as a Generic', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000452, 'NCPDP', 'Dispense as Written', '6', 'Override', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000453, 'NCPDP', 'Dispense as Written', '7', 'Substitution Not Allowed ‐ Brand Drug Mandated by Law', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000454, 'NCPDP', 'Dispense as Written', '8', 'Substitution Allowed ‐ Generic Drug Not Available in Marketplace', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000455, 'NCPDP', 'Dispense as Written', '9', 'Substitution Allowed By Prescriber but Plan Requests Brand', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Drug Type') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000456, 'NCPDP', 'Drug Type', '0', 'Not Specified', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000457, 'NCPDP', 'Drug Type', '1', 'Single Source ', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000458, 'NCPDP', 'Drug Type', '2', 'Authorized Generic (aka “Branded Generic”)', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000459, 'NCPDP', 'Drug Type', '3', 'Generic', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000460, 'NCPDP', 'Drug Type', '4', 'Over the Counter', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000461, 'NCPDP', 'Drug Type', '5', 'Multi‐source Brand', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Specialty Claim Indicator') = 0
BEGIN
    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000462, 'NCPDP', 'Specialty Claim Indicator', '1', 'Specialty Claim', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

    INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
    VALUES(10000463, 'NCPDP', 'Specialty Claim Indicator', '2', 'Not a Specialty Claim', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

	
END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Sender' and CODE_VALUE = 'MEDIMPACT') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10000470, 'NCPDP', 'Sender', 'MEDIMPACT', 'MEDIMPACT', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Sender' and CODE_VALUE = 'LGC01') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10000471, 'NCPDP', 'Sender', 'LGC01', 'MEDIMPACT', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Sender' and CODE_VALUE = 'PHI05') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10000472, 'NCPDP', 'Sender', 'PHI05', 'MEDIMPACT', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Sender' and CODE_VALUE = 'OPTUM RX') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10000473, 'NCPDP', 'Sender', 'OPTUM RX', 'OptumRx', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'Sender' and CODE_VALUE = 'NWPS') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10000474, 'NCPDP', 'Sender', 'NWPS', 'NWPS', @v_default_eff_date, @v_default_term_date, 'DEFAULT')



IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'DATA_SOURCE' and CODE_VALUE = 'MEDIMPACT') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10000480, 'NCPDP', 'DATA_SOURCE', 'MEDIMPACT', 'Medimpact PBM', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'DATA_SOURCE' and CODE_VALUE = 'OptumRx') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10000481, 'NCPDP', 'DATA_SOURCE', 'OptumRx', 'Optum Rx', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'DATA_SOURCE' and CODE_VALUE = 'NWPS') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10000482, 'NCPDP', 'DATA_SOURCE', 'NWPS', 'Northwest Pharmacy Services', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'RX PRPR_ID' and CODE_VALUE = '3999955') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10001000, 'NCPDP', 'RX PRPR_ID', '3999955', '3999955', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'RX PRPR_ID' and CODE_VALUE = '3999954') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10001001, 'NCPDP', 'RX PRPR_ID', '3999954', '3999954', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'NCPDP' AND CODE_CATEGORY = 'RX PRPR_ID' and CODE_VALUE = '3999952') = 0
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE)
		VALUES(10001002, 'NCPDP', 'RX PRPR_ID', '3999952', '3999952', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
		
--End NCDPDP insert into CODE_MGT
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--ACXIOM Codes
IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ACXIOM' AND CODE_CATEGORY = 'LifestageClusterCode') = 0
BEGIN

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000000, 'ACXIOM','LifestageClusterCode','01',' Summit Estates', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000001, 'ACXIOM','LifestageClusterCode','02',' Established Elite', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000002, 'ACXIOM','LifestageClusterCode','03',' Corporate Connections', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000003, 'ACXIOM','LifestageClusterCode','04',' Top Professionals', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000004, 'ACXIOM','LifestageClusterCode','05',' Active & Involved', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000005, 'ACXIOM','LifestageClusterCode','06',' Casual Comfort', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000006, 'ACXIOM','LifestageClusterCode','07',' Active Lifestyles', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000007, 'ACXIOM','LifestageClusterCode','08',' Solid Surroundings', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000008, 'ACXIOM','LifestageClusterCode','09',' Busy Schedules', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000009, 'ACXIOM','LifestageClusterCode','10',' Careers & Travel', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000010, 'ACXIOM','LifestageClusterCode','11',' Schools & Shopping', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000011, 'ACXIOM','LifestageClusterCode','12',' On the Go', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000012, 'ACXIOM','LifestageClusterCode','13',' Work & Play', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000013, 'ACXIOM','LifestageClusterCode','14',' Career Centered', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000014, 'ACXIOM','LifestageClusterCode','15',' Country Ways', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000015, 'ACXIOM','LifestageClusterCode','16',' Country Enthusiasts', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000016, 'ACXIOM','LifestageClusterCode','17',' Firmly Established', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000017, 'ACXIOM','LifestageClusterCode','18',' Climbing the Ladder', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000018, 'ACXIOM','LifestageClusterCode','19',' Country Comfort', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000019, 'ACXIOM','LifestageClusterCode','20',' Carving Out Time', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000020, 'ACXIOM','LifestageClusterCode','21',' Children First', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000021, 'ACXIOM','LifestageClusterCode','22',' Comfortable Cornerstones', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000022, 'ACXIOM','LifestageClusterCode','23',' Good Neighbors', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000023, 'ACXIOM','LifestageClusterCode','24',' Career Building', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000024, 'ACXIOM','LifestageClusterCode','25',' Clubs & Causes', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000025, 'ACXIOM','LifestageClusterCode','26',' Getting Established', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000026, 'ACXIOM','LifestageClusterCode','27',' Tenured Proprietors', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000027, 'ACXIOM','LifestageClusterCode','28',' Community Pillars', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000028, 'ACXIOM','LifestageClusterCode','29',' City Mixers', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000029, 'ACXIOM','LifestageClusterCode','30',' Out & About', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000030, 'ACXIOM','LifestageClusterCode','31',' Mid-Americana', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000031, 'ACXIOM','LifestageClusterCode','32',' Metro Mix', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000032, 'ACXIOM','LifestageClusterCode','33',' Urban Diversity', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000033, 'ACXIOM','LifestageClusterCode','34',' Outward Bound', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000034, 'ACXIOM','LifestageClusterCode','35',' Working & Active', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000035, 'ACXIOM','LifestageClusterCode','36',' Persistent & Productive', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000036, 'ACXIOM','LifestageClusterCode','37',' Firm Foundations', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000037, 'ACXIOM','LifestageClusterCode','38',' Occupational Mix', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000038, 'ACXIOM','LifestageClusterCode','39',' Setting Goals', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000039, 'ACXIOM','LifestageClusterCode','40',' Great Outdoors', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000040, 'ACXIOM','LifestageClusterCode','41',' Rural Adventure', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000041, 'ACXIOM','LifestageClusterCode','42',' Creative Variety', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000042, 'ACXIOM','LifestageClusterCode','43',' Work & Causes', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000043, 'ACXIOM','LifestageClusterCode','44',' Open Houses', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000044, 'ACXIOM','LifestageClusterCode','45',' Offices & Entertainment', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000045, 'ACXIOM','LifestageClusterCode','46',' Rural & Active', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000046, 'ACXIOM','LifestageClusterCode','47',' Rural Parents', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000047, 'ACXIOM','LifestageClusterCode','48',' Farm & Home', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000048, 'ACXIOM','LifestageClusterCode','49',' Home & Garden', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000049, 'ACXIOM','LifestageClusterCode','50',' Rural Community', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000050, 'ACXIOM','LifestageClusterCode','51',' Role Models', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000051, 'ACXIOM','LifestageClusterCode','52',' Stylish & Striving', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000052, 'ACXIOM','LifestageClusterCode','53',' Metro Strivers', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000053, 'ACXIOM','LifestageClusterCode','54',' Work & Outdoors', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000054, 'ACXIOM','LifestageClusterCode','55',' Community Life', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000055, 'ACXIOM','LifestageClusterCode','56',' Metro Active', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000056, 'ACXIOM','LifestageClusterCode','57',' Collegiate Crowd', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000057, 'ACXIOM','LifestageClusterCode','58',' Outdoor Fervor', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000058, 'ACXIOM','LifestageClusterCode','59',' Mobile Mixers', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000059, 'ACXIOM','LifestageClusterCode','60',' Rural & Mobile', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000060, 'ACXIOM','LifestageClusterCode','61',' City Life', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000061, 'ACXIOM','LifestageClusterCode','62',' Movies & Sports', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000062, 'ACXIOM','LifestageClusterCode','63',' Staying Home', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000063, 'ACXIOM','LifestageClusterCode','64',' Practical & Careful', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000064, 'ACXIOM','LifestageClusterCode','65',' Hobbies & Shopping', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000065, 'ACXIOM','LifestageClusterCode','66',' Helping Hands', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000066, 'ACXIOM','LifestageClusterCode','67',' First Steps', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000067, 'ACXIOM','LifestageClusterCode','68',' Staying Healthy', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000068, 'ACXIOM','LifestageClusterCode','69',' Productive Havens', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11000069, 'ACXIOM','LifestageClusterCode','70',' Favorably Frugal', @v_default_eff_date, @v_default_term_date, 'DEFAULT')


END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ACXIOM' AND CODE_CATEGORY = 'LifestageGroupCode') = 0
BEGIN

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100000, 'ACXIOM','LifestageGroupCode','01Y',' Starting Out ', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100001, 'ACXIOM','LifestageGroupCode','02Y',' Taking Hold ', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100002, 'ACXIOM','LifestageGroupCode','03X',' Settling Down', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100003, 'ACXIOM','LifestageGroupCode','04X',' Social Connectors ', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100004, 'ACXIOM','LifestageGroupCode','05X',' Busy Households', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100005, 'ACXIOM','LifestageGroupCode','06X',' Working & Studying', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100006, 'ACXIOM','LifestageGroupCode','07X',' Career Oriented', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100007, 'ACXIOM','LifestageGroupCode','08X',' Large Households', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100008, 'ACXIOM','LifestageGroupCode','09B',' Comfortable Independence', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100009, 'ACXIOM','LifestageGroupCode','10B',' Rural-Metro Mix ', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100010, 'ACXIOM','LifestageGroupCode','11B',' Affluent Households', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100011, 'ACXIOM','LifestageGroupCode','12B',' Comfortable Households', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100012, 'ACXIOM','LifestageGroupCode','13B',' Working Households', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100013, 'ACXIOM','LifestageGroupCode','14B',' Diverging Paths', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100014, 'ACXIOM','LifestageGroupCode','15M',' Top Wealth ', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100015, 'ACXIOM','LifestageGroupCode','16M',' Living Well', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100016, 'ACXIOM','LifestageGroupCode','17M',' Bargain Hunters', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100017, 'ACXIOM','LifestageGroupCode','18M',' Thrifty and Active', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100018, 'ACXIOM','LifestageGroupCode','19M',' Solid Prestige', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100019, 'ACXIOM','LifestageGroupCode','20S',' Community Minded', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11100020, 'ACXIOM','LifestageGroupCode','21S',' Leisure Seekers', @v_default_eff_date, @v_default_term_date, 'DEFAULT')

END

IF (SELECT COUNT(*) FROM dbo.CODE_MGT WHERE CODE_TYPE = 'ACXIOM' AND CODE_CATEGORY = 'LifestageInsuranceGroupCode') = 0
BEGIN

	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200000, 'ACXIOM','LifestageInsuranceGroupCode','01C',' Secured Prosperity', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200001, 'ACXIOM','LifestageInsuranceGroupCode','02C',' Stable Independence', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200002, 'ACXIOM','LifestageInsuranceGroupCode','03C',' Establishing Priorities', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200003, 'ACXIOM','LifestageInsuranceGroupCode','04C',' Thrifty Homeowners', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200004, 'ACXIOM','LifestageInsuranceGroupCode','05C',' Thrifty Priorities', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200005, 'ACXIOM','LifestageInsuranceGroupCode','06U',' Comfortable Renters', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200006, 'ACXIOM','LifestageInsuranceGroupCode','07C',' Careful Planners', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200007, 'ACXIOM','LifestageInsuranceGroupCode','08O',' Prosperous Households', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200008, 'ACXIOM','LifestageInsuranceGroupCode','09O',' Personal Focus', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200009, 'ACXIOM','LifestageInsuranceGroupCode','10R',' Modest Restraint', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200010, 'ACXIOM','LifestageInsuranceGroupCode','11R',' Modest Country', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200011, 'ACXIOM','LifestageInsuranceGroupCode','12O',' Aspiring Affluence', @v_default_eff_date, @v_default_term_date, 'DEFAULT')
	INSERT INTO dbo.CODE_MGT (CODE_KEY, CODE_TYPE, CODE_CATEGORY, CODE_VALUE, CODE_DESC, EFF_DATE, END_DATE, SOURCE) VALUES(11200012, 'ACXIOM','LifestageInsuranceGroupCode','13C',' Thrifty Renters', @v_default_eff_date, @v_default_term_date, 'DEFAULT')



END

--End ACXIOM
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------


RETURN 0


GO
