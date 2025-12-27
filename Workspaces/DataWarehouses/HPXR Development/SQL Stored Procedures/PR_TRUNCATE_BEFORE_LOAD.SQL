--Testing: EXEC dbo.PR_TRUNCATE_BEFORE_LOAD

IF OBJECT_ID('dbo.PR_TRUNCATE_BEFORE_LOAD') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_TRUNCATE_BEFORE_LOAD
    IF OBJECT_ID('dbo.PR_TRUNCATE_BEFORE_LOAD') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_TRUNCATE_BEFORE_LOAD >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_TRUNCATE_BEFORE_LOAD >>>'
END
GO


CREATE PROCEDURE dbo.PR_TRUNCATE_BEFORE_LOAD

AS


-- =======================================================================================================
-- Name: PR_TRUNCATE_BEFORE_LOAD.SQL
-- Auth: Stefan Estus (TriZetto)
-- Date: 08/23/2006
-- Desc: Stored procedure to truncate/delete HPXR tables used in the ETL load.
--
-- Mods:
-- Auth:        Date:       Desc:
-- Estus        08/23/2006  Creation.
-- Estus        10/12/2006  Added GROUP_ADMIN_DIM and REDUCTION_DIM.
-- Estus        10/20/2006  Added REDUCTION_FACT.
-- Estus        10/23/2006  Added BENEFIT_SUM.
-- Estus        10/24/2006  Added stage tables.
-- Estus        10/26/2006  Added PCP_DIM and PCP_FACT.
-- Estus        11/17/2006  Removed CAP tables.
-- Estus        11/21/2006  Added tables for HPXRv431.5.09s.PS.
-- Estus        12/06/2006  Changed for HPXRv431.5.10s.
-- Estus        12/06/2006  Changed for HPXRv431.5.11s.
-- Estus        01/08/2007  Changed for HPXRv431.5.12s.
-- Frueh        03/27/2007  Changed for HPXRv431.5.14s.
-- Frueh        04/11/2007  Changed for HPXRv431.5.16s.
-- Estus        05/09/2007  Changed for HPXRv431.5.18s.
-- Frueh        06/06/2007  Changed for HPXRv431.5.22s.
-- Pilsworth    10/26/2007  Added COMMENT_ADDRESS.
-- Pilsworth    01/02/2008	Added PROVIDER_ADDRESS.
-- Pilsworth	02/04/2008	Uncommented truncate of SERVICE_CAT_DIM.
-- Pilsworth	02/13/2008	Added CLAIM_OVERRIDE
-- Pilsworth	02/15/2008	Commented truncate of SERVICE_CAT_DIM.
-- Pilsworth	03/21/2008	Added Contract and ContractAFA (PSE tables)
-- Pilsworth	04/17/2008  Added stage.CMC_SESE_SERVICE
-- Pilsworth	04/28/2008  Added SUB_EMPLOYMENT
-- Pilsworth	05/01/2008  Added Risk Pool Tables (11)
-- Pilsworth	05/08/2008  Added PRODUCT_GROUP_RATE
-- Pilsworth	05/09/2008  Added Truncate/Delete of new AFA related Tables
-- Pilsworth	05/14/2008  Added Truncate/Delete of dbo.CASETRAKKER_INPATIENT
-- Pilsworth	05/17/2008  Added Truncate/Delete of dbo.ACCUMULATOR_DIM
-- Pilsworth	05/20/2008  Added Truncate/Delete of dbo.PROVIDER_REGISTRATION
-- Pilsworth	05/22/2008  Added Truncate/Delete of dbo.CASETRAKKER_CONTACT_EVENT
-- Pilsworth	06/06/2006	Added Truncate/Delete of dbo.MEMBER_STOPLOSS
-- Pilsworth	06/06/2006	Added Truncate/Delete of stage.CMC_PMFA_FD_ACCTS and stage.CMC_CLDH_DEN_HIST
-- Pilsworth	06/17/2006	Added Truncate/Delete of dbo.CLAIM_PAYMENT_HOLD
-- Pilsworth	06/23/2006	Added Truncate/Delete of dbo.MEMBER_RATE_DATA
-- Pilsworth	06/26/2008	Added Truncate/Delete of LIMIT_RULE and DEDUCTIBLE_RULE
-- Pilsworth	07/10/2008	Commented out truncate of COMMISSION_FACT; 
--							Added code section to drop FK's; 
--							Added section to populate staging tables needed for key resyncing
-- Pilsworth	07/30/2008	Added Truncate/Delete of ZZ_WORKING_CLAIM_ADJ
-- Pilsworth	08/19/2008	Commented out delete to BAT_DIM, COMMENT_DIM, COMMISSION_DIM
-- Pilsworth	08/31/2008	Deleted truncate of three dropped Risk Pool PSE tables
-- Pilsworth	09/12/2008	Commented out code section to drop Commission Fact FK's; 
--							also section to populate staging tables needed for key resyncing
-- Pilsworth	10/14/2008	Added truncate of dbo.GroupGPF
-- Pilsworth	11/26/2008	Commented out CaseTrakker table truncates due to split out into separate ETL workflow
-- Pilsworth	11/26/2008	Added section for production RiskPool table truncates  !! NOTE that need to change if this SP updated in Dev/QA !!
-- Pilsworth	12/12/2008	Commented out truncate of all Riskpool tables (doing in ETL), added RiskPoolPlanFactorCrosswalk
-- Pilsworth	02/11/2009	Commented out truncate of PROD_GRPSUBGRP_RATE in preparation to dropping it later
-- Pilsworth	08/12/2009	Added Truncate of 3 PSE sourced stage tables
-- Pilsworth	08/17/2009	Commented out truncate of dbo.RXCLAIMLINE_FACT
-- Pilsworth	08/19/2009	Commented out Truncate of CUSTSERV_FACT and DELETE dbo.CUSTSERV_DIM statements
-- Pilsworth	08/20/2009	Added Truncate of stage.CMC_CSSC_CUSTOMER and stage.CMC_CSTK_TASK; Commented out truncate of dbo.CUSTSERV_FACT
-- Pilsworth	01/18/2010	Commented out truncate/delete of dbo.PROVIDER_NETWORK_FACT (its incremental load is fixed!) and dbo.PROVIDER_NETWORK_DIM
-- Pilsworth	03/27/2010	Commented out TRUNCATE TABLE stage.AdminFeeParm
-- Pilsworth	04/15/2010	Added TRUNCATE TABLE stage.CMC_CDMD_LI_DISALL
-- Pilsworth	06/08/2010	Added TRUNCATE TABLE(s):
--							 * stage.CMC_CDOR_LI_OVR
--							 * stage.CMC_CLOR_CL_OVR
-- Pilsworth	06/10/2010	Added TRUNCATE TABLE(s):
--							 * stage.CDC_CODE_COSM
--							 * stage.CDC_COSS_COSM
-- Pilsworth	06/12/2010	Commented out Truncate of CLAIM_OVERRIDE
-- Pilsworth	08/02/2010	Added stage.CMC_CDDO_DNLI_OVR but commenting out until after F47 upgrade
-- Pilsworth	12/03/2010	Changed table reference from dbo.PROV_CERTIFICATION to dbo.PROVIDER_CERTIFICATION
-- Pilsworth	06/13/2015	Commented out Truncate of ELIGIBILITY_DIM/FACT, ELIGENT_DIM, GROUP_ADMIN_DIM
-- Pilsworth	07/08/2015	Added Truncation of HPXR_STAGE.stage.RX_711_PRELOAD
-- Pilsworth	08/14/2015	Commented out Truncate of ACCOUNTING_DIM/FACT
-- Pilsworth	08/17/2015	Commented out Truncate of RECEIPT_DIM/FACT
-- Pilsworth	11/14/2015	Commented out Delete Rows on dbo.HOLD_ACCT_DIM
-- Pilsworth	03/22/2016	Commented out Delete/Truncate of AUTHORIZATION_DIM/FACT
-- =======================================================================================================


    SET NOCOUNT ON


    DECLARE @v_error INT
    SET @v_error = 0

    TRUNCATE TABLE HPXR_STAGE.stage.RX_711_PRELOAD
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.ZZ_WORKING_CLAIM_ADJ
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CLAIM_ID_CDC
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_PMFA_FD_ACCTS
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLDH_DEN_HIST
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CDDL_CL_LINE
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CDML_CL_LINE
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLCB_CL_COB
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLCL_CLAIM
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLDN_CLM_DEN
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLEB_EOB_AMTS
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLHP_HOSP
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLMD_DIAG
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLMI_MISC
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLST_STATUS
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_SESE_SERVICE
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CSSC_CUSTOMER
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CSTK_TASK
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.WRK_DISALLOW_ITEM_XWALK
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.WRK_CLM_HDR_DENY_IND
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.ClaimAdminFeeDetail
    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE stage.AdminFeeParm
--    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.ClaimRx
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.AdminFee
    SET @v_error = @v_error + @@ERROR
	TRUNCATE TABLE stage.CMC_CDMD_LI_DISALL
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CLOR_CL_OVR
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CDOR_LI_OVR
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CDC_CODE_COSM
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CDC_COSS_COSM
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE stage.CMC_CDDO_DNLI_OVR
    SET @v_error = @v_error + @@ERROR


	-- PSE Sourced Target Table Truncates: Start
	-- =========================================
    TRUNCATE TABLE dbo.GroupGPF
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.Contract
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.ContractAFA
    SET @v_error = @v_error + @@ERROR

-- Risk Pool Tables For SIT
--    TRUNCATE TABLE dbo.RiskPool
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolAgeSexFactor
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolAgeSexFactorSet
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolPlanFactor
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolPlanFactorSet
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolRiskContractAssignment
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolServiceCategory
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolServiceCategoryAssignment
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolPlanFactorCrosswalk
--    SET @v_error = @v_error + @@ERROR

-- Risk Pool tables for Production (Old 12/12/2008 JEP)
--    TRUNCATE TABLE dbo.RiskPool
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolAgeSexFactor
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolAgeSexFactorSet
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolPlanFactor
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolPlanFactorSet
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolRiskContract
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolRiskContractAssignment
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolServiceCategory
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolServiceCategoryAssignment
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolStopLossRiskPoolAssignment
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RiskPoolStopLossSet
--    SET @v_error = @v_error + @@ERROR

	-- PSE Sourced Table Truncates: End
	-- ==================================


    TRUNCATE TABLE dbo.COMMENT_RELATIONSHIP
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.PROVENT_RELATIONSHIP
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.ACCUMULATOR_FACT
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.PROVIDER_CERTIFICATION
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.COMMENT_LICENSE
    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.PROVIDER_NETWORK_FACT
--    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.REDUCTION_FACT
    SET @v_error = @v_error + @@ERROR
    --TRUNCATE TABLE dbo.ACCOUNTING_FACT
    --SET @v_error = @v_error + @@ERROR
    --TRUNCATE TABLE dbo.AUTHORIZATION_FACT
    --SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.BILLING_FACT
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.PRODUCT_GROUP_RATE
    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.CAPITATION_FACT
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.COMMISSION_FACT
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.CUSTSERV_FACT
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.ELIG_MO_FACT
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.ELIGIBILITY_FACT
--    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.LETTER_FACT
    SET @v_error = @v_error + @@ERROR
    --TRUNCATE TABLE dbo.RECEIPT_FACT
    --SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.BENEFIT_SUMM
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.PCP_FACT
    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.PROD_GRPSUBGRP_RATE
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.PROD_COMPONENT
--    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.COMMENT_ADDRESS
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.COMMENT_POLICY
    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.DISALLOW_ITEM_BRIDGE
--     SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.LIMIT_RULE
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.DEDUCTIBLE_RULE
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.MEMBER_COB
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.MEMBER_STOPLOSS
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.MEMBER_RATE_DATA
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.CASE_FACT
    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.RXCLAIMLINE_FACT
--    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.PRISM_FACT
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.PROVIDER_ADDRESS
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.PROVIDER_REGISTRATION
    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.CLAIM_OVERRIDE
--    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.CLAIM_PAYMENT_HOLD
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.AFA_STOPLOSS_LASER
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.AFA_GRPSUBGRP_ENTYPLAN
    SET @v_error = @v_error + @@ERROR
    TRUNCATE TABLE dbo.ALT_FUND_FACT
    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.CASETRAKKER_INPATIENT
--    SET @v_error = @v_error + @@ERROR
--    TRUNCATE TABLE dbo.CASETRAKKER_CONTACT_EVENT
--    SET @v_error = @v_error + @@ERROR

	-- Delete From Dimension Tables
    DELETE FROM dbo.PRISM_TYPE_DIM WHERE PRISM_TYPE_KEY > 0
    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.ACCUMULATOR_DIM WHERE ACCUM_KEY > 0
    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.ACCUMULATOR_TYPE_DIM WHERE ACCUM_TYPE_KEY > 0
--    SET @v_error = @v_error + @@ERROR
    --DELETE FROM dbo.ACCOUNTING_DIM WHERE ACCT_KEY > 0
    --SET @v_error = @v_error + @@ERROR
    --DELETE FROM dbo.AUTHORIZATION_DIM WHERE AUTH_KEY > 0
    --SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.BANK_DIM WHERE BANK_KEY > 0
    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.BAT_DIM WHERE BAT_KEY > 0
--    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.CAPITATION_DIM WHERE CAP_KEY > 0
--    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.COMMISSION_DIM WHERE COMM_KEY > 0
--    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.CUSTSERV_DIM WHERE CUSTSERV_KEY > 0
--    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.ELIGIBILITY_DIM WHERE ELIG_KEY > 0
--    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.HOLD_ACCT_DIM WHERE HOLD_ACCT_KEY > 0
--    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.LETTER_DIM WHERE LETTER_KEY > 0
    SET @v_error = @v_error + @@ERROR
    --DELETE FROM dbo.RECEIPT_DIM WHERE RCPT_KEY > 0
    --SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.RXCLAIMPROFILE_DIM WHERE RXCLAIMPROFILEKEY > 0
--    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.COMMENT_BILLENT WHERE BILLENT_KEY > 0
    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.COMMENT_DIM WHERE COMMENT_KEY > 0
--    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.BILLING_DIM WHERE BILL_KEY > 0
    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.GROUP_SUBGRP_BILLENT WHERE GRP_SUBGRP_KEY > 0
    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.BILLENT_DIM WHERE BILLENT_KEY > 0
--    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.REDUCTION_DIM WHERE REDUCTION_KEY > 0
    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.GROUP_ADMIN_DIM WHERE GROUP_ADMIN_KEY > 0
--    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.PCP_DIM WHERE PCP_KEY > 0
    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.PROVIDER_NETWORK_DIM WHERE PROV_NETWORK_KEY > 0
--    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.CASE_DIM WHERE CASE_KEY > 0
    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.SERVICE_CAT_DIM WHERE SRVC_CAT_KEY > 0
--    SET @v_error = @v_error + @@ERROR
--    DELETE FROM dbo.ELIGENT_DIM WHERE ELIGENT_KEY > 0
--    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.AFA_BILLING_DIM WHERE AFA_BILLING_KEY > 0
    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.ALT_FUND_DIM WHERE ALT_FUND_KEY > 0
    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.SUB_EMPLOYMENT WHERE SUB_EMP_KEY > 0
    SET @v_error = @v_error + @@ERROR
    DELETE FROM dbo.CODE_MGT
    SET @v_error = @v_error + @@ERROR

-- Clean up unused rows from AUDIT_DIM
    UPDATE  dbo.AUDIT_DIM
    SET     STATUS = 'UNPROCESSED'
    WHERE   STATUS = 'INCOMPLETE'
    AND     LAST_RUN_IND = '0'
    AND     INSERTED = -1

    SET @v_error = @v_error + @@ERROR

    IF @v_error > 0
    BEGIN
        RAISERROR('ERROR Truncating HPXR Tables Prior To Load (PR_TRUNCATE_BEFORE_LOAD).',16,1)
        RETURN -1
    END

    RETURN 0

GO

IF OBJECT_ID('dbo.PR_TRUNCATE_BEFORE_LOAD') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_TRUNCATE_BEFORE_LOAD >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_TRUNCATE_BEFORE_LOAD >>>'
GO

