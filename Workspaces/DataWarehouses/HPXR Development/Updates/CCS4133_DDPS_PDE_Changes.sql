/*

Script:  CCS4133_DDPS_PDE_Changes.sql
Developer:  Jody Pilsworth
Date: 1/13/2015

Description: Script for adding DDPS PDE New fields in HPXR

Ticket:  CCS#4133

Update Log:
Change Date		Developer			Change description
-------------------------------------------------------------------------------
01/13/2015		Jody Pilsworth		Created
01/14/2015		Jody Pilsworth		Added Truncate Statement because of full reload


*/

USE HPXR;
GO

-- Truncating Supporting tables
TRUNCATE TABLE [stage].[CMS_DDPS_RF_SUMMARY]
TRUNCATE TABLE [stage].[CMS_DDPS_SF_SUMMARY]
TRUNCATE TABLE [stage].[CMS_DDPS_SF_BATCH_SUMMARY]
TRUNCATE TABLE [stage].[CMS_DDPS_RF_BATCH_SUMMARY]
GO


-- Dropping tables
IF OBJECT_ID('stage.CMS_DDPS_RF_DETAIL') IS NOT NULL
DROP TABLE stage.CMS_DDPS_RF_DETAIL
GO
IF OBJECT_ID('stage.CMS_DDPS_SF_DETAIL') IS NOT NULL
DROP TABLE stage.CMS_DDPS_SF_DETAIL
GO

-- Recreating Tables with new fields

CREATE TABLE [stage].[CMS_DDPS_RF_DETAIL]
(
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CLAIM_CONTROL_NUM] [varchar](40) NULL,
	[HICN] [varchar](20) NOT NULL,
	[CARDHOLDER_ID] [varchar](20) NOT NULL,
	[BIRTH_DT] [datetime] NULL,
	[SEX] [char](1) NOT NULL,
	[SERVICE_DT] [datetime] NOT NULL,
	[PAID_DT] [datetime] NULL,
	[NCPDP_ID] [varchar](12) NOT NULL,
	[NDC] [varchar](19) NOT NULL,
	[SVC_PROVIDER_TYPE_CD] [char](2) NOT NULL,
	[SVC_PROVIDER_ID] [varchar](15) NOT NULL,
	[FILL_NUM] [int] NOT NULL,
	[DISP_STS_CD] [char](1) NULL,
	[COMPOUND_CD] [char](1) NULL,
	[DAW_CD] [char](1) NULL,
	[DISP_QTY] [decimal](18, 6) NULL,
	[DAYS_SUPPLY] [int] NULL,
	[PRESCRIBER_TYPE_CD] [char](2) NOT NULL,
	[PRESCRIBER_ID] [varchar](15) NULL,
	[DRUG_COVERAGE_CD] [char](1) NULL,
	[ADJ_DELETE_CD] [char](1) NULL,
	[NON_STD_FORMAT_CD] [char](1) NULL,
	[PRICING_EXCEPTION_CD] [char](1) NULL,
	[CATASTROPHIC_COVERAGE_CD] [char](1) NULL,
	[ING_PAID_AMT] [decimal](18, 6) NULL,
	[DISP_FEE_AMT] [decimal](18, 6) NULL,
	[SALES_TAX_AMT] [decimal](18, 6) NULL,
	[GDCB_OOP_AMT] [decimal](18, 6) NULL,
	[GDCA_OOP_AMT] [decimal](18, 6) NULL,
	[PATIENT_PAID_AMT] [decimal](18, 6) NULL,
	[OTHER_TROOP_AMT] [decimal](18, 6) NULL,
	[LICS_AMT] [decimal](18, 6) NULL,
	[OTHER_PAYOR_REDUCTION_AMT] [decimal](18, 6) NULL,
	[PART_D_PLAN_PAID_AMT] [decimal](18, 6) NULL,
	[NONCOVERED_PLAN_PAID_AMT] [decimal](18, 6) NULL,
	[EST_REBATE_AMT] [decimal](18, 6) NULL,
	[VACCINE_ADMIN_FEE_AMT] [decimal](18, 6) NULL,
	[RX_ORIGIN_CD] [char](1) NULL,
	[CLAIM_RECEIVE_DT] [datetime] NULL,
	[CLAIM_ADJUDICATION_DT] [datetime] NULL,
	[COVERED_RX_COST_ACCUM_AMT] [decimal](18, 6) NULL,
	[OOP_ACCUM_AMT] [decimal](18, 6) NULL,
	[BRAND_GENERIC_CD] [char](1) NULL,
	[BEG_BENEFIT_PHASE_CD] [char](1) NULL,
	[END_BENEFIT_PHASE_CD] [char](1) NULL,
	[RPT_GAP_DISCOUNT_AMT] [decimal](18, 6) NULL,
	[TIER] [char](1) NULL,
	[FORMULARY_CD] [char](1) NULL,
	[GAP_DISCOUNT_OVERRIDE_CD] [char](1) NULL,

	-- New Fields Start
	[PHARMACY_SVC_TYPE_CD] char(2) null,
	[PATIENT_RESIDENCE_CD] char(2) null,
	[SUBMISSION_CLARIFICATION_CD] char(2) null,
	[ADJ_REASON_TYPE_CD] char(1) null,
	[ADJ_REASON_CD] varchar(12) null,
	-- New Fields End

	[CALC_GAP_DISCOUNT_AMT] [decimal](18, 6) NULL,
	[PBP_OF_RECORD] [varchar](3) NULL,
	[ALT_SVC_PROVIDER_TYPE_CD] [char](2) NOT NULL,
	[ALT_SVC_PROVIDER_ID] [varchar](15) NOT NULL,
	[ORIG_SUBMIT_CONTRACT] [varchar](15) NULL,
	[CONTRACT_OF_RECORD] [varchar](5) NULL,
	[CORRECTED_HICN] [varchar](20) NULL,
	[ERROR_CNT] [int] NULL,
	[ERROR_1] [varchar](3) NULL,
	[ERROR_2] [varchar](3) NULL,
	[ERROR_3] [varchar](3) NULL,
	[ERROR_4] [varchar](3) NULL,
	[ERROR_5] [varchar](3) NULL,
	[ERROR_6] [varchar](3) NULL,
	[ERROR_7] [varchar](3) NULL,
	[ERROR_8] [varchar](3) NULL,
	[ERROR_9] [varchar](3) NULL,
	[ERROR_10] [varchar](3) NULL,
	[EXCLUSION_REASON_CD] [varchar](3) NULL,
	[DUPLICATE_ID] [varchar](32) NOT NULL,
	[DUPLICATE_FLAG] [char](1) NOT NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
	[BATCH_SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[PBP_ID] [varchar](3) NOT NULL,
	[ADJUSTMENT_FLAG] [char](1) NOT NULL,
	[CLAIM_CONTROL_NUM_TRIM] [varchar](40) NOT NULL
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_DDPS_SF_DETAIL]
(
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CLAIM_CONTROL_NUM] [varchar](40) NULL,
	[HICN] [varchar](20) NOT NULL,
	[CARDHOLDER_ID] [varchar](20) NOT NULL,
	[BIRTH_DT] [datetime] NULL,
	[SEX] [char](1) NOT NULL,
	[SERVICE_DT] [datetime] NOT NULL,
	[PAID_DT] [datetime] NULL,
	[NCPDP_ID] [varchar](12) NOT NULL,
	[NDC] [varchar](19) NOT NULL,
	[SVC_PROVIDER_TYPE_CD] [char](2) NOT NULL,
	[SVC_PROVIDER_ID] [varchar](15) NOT NULL,
	[FILL_NUM] [int] NOT NULL,
	[DISP_STS_CD] [char](1) NULL,
	[COMPOUND_CD] [char](1) NULL,
	[DAW_CD] [char](1) NULL,
	[DISP_QTY] [decimal](18, 6) NULL,
	[DAYS_SUPPLY] [int] NULL,
	[PRESCRIBER_TYPE_CD] [char](2) NOT NULL,
	[PRESCRIBER_ID] [varchar](15) NULL,
	[DRUG_COVERAGE_CD] [char](1) NULL,
	[ADJ_DELETE_CD] [char](1) NULL,
	[NON_STD_FORMAT_CD] [char](1) NULL,
	[PRICING_EXCEPTION_CD] [char](1) NULL,
	[CATASTROPHIC_COVERAGE_CD] [char](1) NULL,
	[ING_PAID_AMT] [decimal](18, 6) NULL,
	[DISP_FEE_AMT] [decimal](18, 6) NULL,
	[SALES_TAX_AMT] [decimal](18, 6) NULL,
	[GDCB_OOP_AMT] [decimal](18, 6) NULL,
	[GDCA_OOP_AMT] [decimal](18, 6) NULL,
	[PATIENT_PAID_AMT] [decimal](18, 6) NULL,
	[OTHER_TROOP_AMT] [decimal](18, 6) NULL,
	[LICS_AMT] [decimal](18, 6) NULL,
	[OTHER_PAYOR_REDUCTION_AMT] [decimal](18, 6) NULL,
	[PART_D_PLAN_PAID_AMT] [decimal](18, 6) NULL,
	[NONCOVERED_PLAN_PAID_AMT] [decimal](18, 6) NULL,
	[EST_REBATE_AMT] [decimal](18, 6) NULL,
	[VACCINE_ADMIN_FEE_AMT] [decimal](18, 6) NULL,
	[RX_ORIGIN_CD] [char](1) NULL,
	[CLAIM_RECEIVE_DT] [datetime] NULL,
	[CLAIM_ADJUDICATION_DT] [datetime] NULL,
	[COVERED_RX_COST_ACCUM_AMT] [decimal](18, 6) NULL,
	[OOP_ACCUM_AMT] [decimal](18, 6) NULL,
	[BRAND_GENERIC_CD] [char](1) NULL,
	[BEG_BENEFIT_PHASE_CD] [char](1) NULL,
	[END_BENEFIT_PHASE_CD] [char](1) NULL,
	[RPT_GAP_DISCOUNT_AMT] [decimal](18, 6) NULL,
	[TIER] [char](1) NULL,
	[FORMULARY_CD] [char](1) NULL,
	[GAP_DISCOUNT_OVERRIDE_CD] [char](1) NULL,

	-- New Fields Start
	[PHARMACY_SVC_TYPE_CD] char(2) null,
	[PATIENT_RESIDENCE_CD] char(2) null,
	[SUBMISSION_CLARIFICATION_CD] char(2) null,
	[ADJ_REASON_TYPE_CD] char(1) null,
	[ADJ_REASON_CD] varchar(12) null,
	-- New Fields End

	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
	[BATCH_SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[PBP_ID] [varchar](3) NOT NULL
) ON [PRIMARY]
GO


