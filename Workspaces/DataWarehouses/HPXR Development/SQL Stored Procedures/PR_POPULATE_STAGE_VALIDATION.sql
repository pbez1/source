--Testing: EXEC dbo.PR_POPULATE_STAGE_VALIDATION

IF OBJECT_ID('dbo.PR_POPULATE_STAGE_VALIDATION') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_STAGE_VALIDATION
    IF OBJECT_ID('dbo.PR_POPULATE_STAGE_VALIDATION') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_STAGE_VALIDATION >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_STAGE_VALIDATION >>>'
END
GO

CREATE PROCEDURE dbo.PR_POPULATE_STAGE_VALIDATION    

AS

-- =====================================================================
-- Name:	PR_POPULATE_STAGE_VALIDATION.SQL
-- Auth:    Jody Pilsworth
-- Date:    02/22/2010
-- Desc:    Populate stage tables to support faster validation runs
--          
-- Version: 1.0
--
-- Dependencies: stage.VALIDATION_CLAIM
--
-- Modifications:
-- Date			Name			Description
-- ---------------------------------------------------------------------
-- 02/22/2010	Jody Pilsworth	Initial creation; including Claim detail summary table
-- 07/19/2010	Jody Pilsworth	Changed CLAIM_PD_AMT to ORIG_CLAIM_PD_AMT to get like amounts
-- 04/30/2013	Jody Pilsworth	Changed RSK_WTHD_AMT to ORIG_RSK_WTHD_AMT to get like amounts
-- 06/29/2018	James Hanson	Modified to work with new CLaims Adjustment Logic. Modification was made to only look at non reversal records... the amount shoudl tie directly. A seperate UT for checking reversal records exist where they should will be used.
--
-- =====================================================================


BEGIN

    SET NOCOUNT ON
 
	-- Medical and Dental Claim Validation Details:
	-- ============================================
	--DROP TABLE [dbo].[VALIDATION_CLAIM]
	--DROP TABLE [stage].[VALIDATION_CLAIM]
--	CREATE TABLE stage.VALIDATION_CLAIM 
--	(
--		[ClaimType] [varchar](1) NOT NULL,
--		[FacetsChargeAmt] [money] NULL,
--		[HpxrChargeAmt] [money] NULL,
--		[FacetsPaidAmt] [money] NULL,
--		[HpxrPaidAmt] [money] NULL,
--		[FacetsAllowAmt] [money] NULL,
--		[HpxrAllowAmt] [money] NULL,
--		[FacetsDisallowAmt] [money] NULL,
--		[HpxrDisallowAmt] [money] NULL,
--		[FacetsCopayAmt] [money] NULL,
--		[HpxrCopayAmt] [money] NULL,
--		[FacetsCoinsAmt] [money] NULL,
--		[HpxrCoinsAmt] [money] NULL,
--		[FacetsRiskWithholdAmt] [money] NULL,
--		[HpxrRiskWithholdAmt] [money] NULL,
--		[FacetsDiscountAmt] [money] NULL,
--		[HpxrDiscountAmt] [money] NULL,
--		[FacetsDeductibleAmt] [money] NULL,
--		[HpxrDeductibleAmt] [money] NULL,
--		[RunDate] [datetime] NOT NULL
--	)

	Truncate Table stage.VALIDATION_CLAIM

	-- Medical
	Insert Into stage.VALIDATION_CLAIM
	Select
		'M' AS ClaimType
		,SUM(CDML.CDML_CHG_AMT) AS FacetsChargeAmt
		,SUM(CF.CLAIM_CHRGD_AMT) AS HpxrChargeAmt
		,SUM(CDML.CDML_PAID_AMT) AS FacetsPaidAmt
		,SUM(CF.ORIG_CLAIM_PD_AMT) AS HpxrPaidAmt
		,SUM(CDML.CDML_ALLOW) AS FacetsAllowAmt
		,SUM(CF.CLAIM_ALWD_AMT) AS HpxrAllowAmt
		,SUM(CDML.CDML_DISALL_AMT) AS FacetsDisallowAmt
		,SUM(CF.CLAIM_DSALWD_AMT) AS HpxrDisallowAmt
		,SUM(CDML.CDML_COPAY_AMT) AS FacetsCopayAmt
		,SUM(CF.CLAIM_COPAY_AMT) AS HpxrCopayAmt
		,SUM(CDML.CDML_COINS_AMT) AS FacetsCoinsAmt
		,SUM(CF.CLAIM_COIN_AMT) AS HpxrCoinsAmt
		,SUM(CDML.CDML_RISK_WH_AMT) AS FacetsRiskWithholdAmt
		,SUM(CF.ORIG_RSK_WTHD_AMT) AS HpxrRiskWithholdAmt
		,SUM(CDML.CDML_DISC_AMT) AS FacetsDiscountAmt
		,SUM(CF.DISC_AMT) AS HpxrDiscountAmt
		,SUM(CDML.CDML_DED_AMT) AS FacetsDeductibleAmt
		,SUM(CF.DED_AMT) AS HpxrDeductibleAmt
		,GetDate() AS RunDate
	From 
		FACETS.dbo.CMC_CDML_CL_LINE AS CDML
			Inner Join HPXR.dbo.CLAIM_FACT AS CF
				ON CDML.CLCL_ID = CF.CLAIM_ID AND CDML.CDML_SEQ_NO = CF.CLAIM_NUM
			join HPXR.dbo.CLAIM_DIM CD
				on CF.CLAIM_KEY = CD.CLAIM_KEY
				and CD.REVERSAL_IND ='N'
				and CD.STS_GRP = 'Processed'	--uncomment when Facets and HPXR aren't in sync (e.g. Sunday QA ETL ran but we are reviewing Monday)
	-- Dental
	Insert Into stage.VALIDATION_CLAIM
	Select
		'D' AS ClaimType
		,SUM(CDDL.CDDL_CHG_AMT) AS FacetsChargeAmt
		,SUM(CF.CLAIM_CHRGD_AMT) AS HpxrChargeAmt
		,SUM(CDDL.CDDL_PAID_AMT) AS FacetsPaidAmt
		,SUM(CF.ORIG_CLAIM_PD_AMT) AS HpxrPaidAmt
		,SUM(CDDL.CDDL_ALLOW) AS FacetsAllowAmt
		,SUM(CF.CLAIM_ALWD_AMT) AS HpxrAllowAmt
		,SUM(CDDL.CDDL_DISALL_AMT) AS FacetsDisallowAmt
		,SUM(CF.CLAIM_DSALWD_AMT) AS HpxrDisallowAmt
		,SUM(CDDL.CDDL_COPAY_AMT) AS FacetsCopayAmt
		,SUM(CF.CLAIM_COPAY_AMT) AS HpxrCopayAmt
		,SUM(CDDL.CDDL_COINS_AMT) AS FacetsCoinsAmt
		,SUM(CF.CLAIM_COIN_AMT) AS HpxrCoinsAmt
		,SUM(CDDL.CDDL_RISK_WH_AMT) AS FacetsRiskWithholdAmt
		,SUM(CF.ORIG_RSK_WTHD_AMT) AS HpxrRiskWithholdAmt
		,SUM(CDDL.CDDL_DISC_AMT) AS FacetsDiscountAmt
		,SUM(CF.DISC_AMT) AS HpxrDiscountAmt
		,SUM(CDDL.CDDL_DED_AMT) AS FacetsDeductibleAmt
		,SUM(CF.DED_AMT) AS HpxrDeductibleAmt
		,GetDate() AS RunDate
	From 
		FACETS.dbo.CMC_CDDL_CL_LINE AS CDDL
			Inner Join HPXR.dbo.CLAIM_FACT AS CF
				ON CDDL.CLCL_ID = CF.CLAIM_ID AND CDDL.CDDL_SEQ_NO = CF.CLAIM_NUM
			join HPXR.dbo.CLAIM_DIM CD
				on CF.CLAIM_KEY = CD.CLAIM_KEY
				and CD.REVERSAL_IND ='N'
				--and CD.STS_GRP = 'Processed'	--uncomment when Facets and HPXR aren't in sync (e.g. Sunday QA ETL ran but we are reviewing Monday)

	
	--Testing: Select * From stage.VALIDATION_CLAIM

    SET NOCOUNT OFF

END
GO

IF OBJECT_ID('dbo.PR_POPULATE_STAGE_VALIDATION') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_STAGE_VALIDATION >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_STAGE_VALIDATION >>>'
go

