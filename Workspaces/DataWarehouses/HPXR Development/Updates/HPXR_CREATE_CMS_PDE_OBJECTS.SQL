
-- ===================================================================
-- HPXR Schema Update script: HPXR_CREATE_CMS_PDE_OBJECTS.SQL
-- Purpose: To create new CMS PDE SQL Objects
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	10/1/2012		Created
--
--
-- ===================================================================


USE HPXR
GO

-- Drop/Create CMS_DDPS_RF_FILE_SUMMARY
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_DDPS_RF_SUMMARY]') AND type in (N'U'))
DROP TABLE stage.CMS_DDPS_RF_SUMMARY
GO
CREATE TABLE stage.CMS_DDPS_RF_SUMMARY
(
	RECORD_TYPE varchar(3) not null,
	SUBMITTER_ID varchar(6) not null,
	SUBMITTER_FILE_ID varchar(10) not null,
	TRANSMISSION_DT datetime not null,
	PROCESS_TYPE varchar(4) not null,
	FILE_CREATE_DT datetime not null,
	FILE_CREATE_TIME varchar(8) null,
	REPORT_ID varchar(5) not null,
	BHD_RECORD_CNT integer null,
	DET_RECORD_CNT integer null,
	DET_RECORD_ACCEPT_CNT integer null,
	DET_RECORD_INFO_CNT integer null,
	DET_RECORD_REJECT_CNT integer null,
	LOAD_DT datetime not null,
	CMS_FILE_NAME varchar(256) not null,
	CONSTRAINT  PK_CMS_DDPS_RF_SUMMARY PRIMARY KEY 
		(
			RECORD_TYPE
			,SUBMITTER_ID
			,SUBMITTER_FILE_ID
			,CMS_FILE_NAME
		)
)
GO

-- Drop/Create CMS_DDPS_RF_BATCH_SUMMARY
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_DDPS_RF_BATCH_SUMMARY]') AND type in (N'U'))
DROP TABLE stage.CMS_DDPS_RF_BATCH_SUMMARY
GO
CREATE TABLE stage.CMS_DDPS_RF_BATCH_SUMMARY
(
	RECORD_TYPE varchar(3) not null,
	SEQUENCE_NUM varchar(7) not null,
	CONTRACT_NUM varchar(5) not null,
	PBP_ID varchar(3) not null,
	FILE_CREATE_DT datetime not null,
	FILE_CREATE_TIME varchar(8) null,
	REPORT_ID varchar(5) not null,
	DET_RECORD_CNT integer null,
	DET_RECORD_ACCEPT_CNT integer null,
	DET_RECORD_INFO_CNT integer null,
	DET_RECORD_REJECT_CNT integer null,
	LOAD_DT datetime not null,
	CMS_FILE_NAME varchar(256) not null,
	CONSTRAINT  PK_CMS_DDPS_RF_BATCH_SUMMARY PRIMARY KEY 
		(
			RECORD_TYPE
			,SEQUENCE_NUM
			,CONTRACT_NUM
			,PBP_ID
			,CMS_FILE_NAME
		)
)
GO

-- Drop/Create CMS_DDPS_RF_DETAIL
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_DDPS_RF_DETAIL]') AND type in (N'U'))
DROP TABLE stage.CMS_DDPS_RF_DETAIL
GO
CREATE TABLE stage.CMS_DDPS_RF_DETAIL
(
	RECORD_TYPE varchar(3) not null,
	SEQUENCE_NUM varchar(7) not null,
	CLAIM_CONTROL_NUM varchar(40) null,
	HICN varchar(20) not null,
	CARDHOLDER_ID varchar(20) not null,
	BIRTH_DT datetime null,
	SEX char(1) not null,
	SERVICE_DT datetime not null,
	PAID_DT datetime null,
	NCPDP_ID varchar(9) not null,
	NDC varchar(19) not null,
	SVC_PROVIDER_TYPE_CD char(2) not null,
	SVC_PROVIDER_ID varchar(15) not null,
	FILL_NUM integer not null,
	DISP_STS_CD char(1) null,
	COMPOUND_CD char(1) null,
	DAW_CD char(1) null,
	DISP_QTY decimal(18,6) null,
	DAYS_SUPPLY integer null,
	PRESCRIBER_TYPE_CD char(2) not null,
	PRESCRIBER_ID varchar(15) null,
	DRUG_COVERAGE_CD char(1) null,
	ADJ_DELETE_CD char(1) null,
	NON_STD_FORMAT_CD char(1) null,
	PRICING_EXCEPTION_CD char(1) null,
	CATASTROPHIC_COVERAGE_CD char(1) null,
	ING_PAID_AMT decimal(18,6) null,
	DISP_FEE_AMT decimal(18,6) null,
	SALES_TAX_AMT decimal(18,6) null,
	GDCB_OOP_AMT decimal(18,6) null,
	GDCA_OOP_AMT decimal(18,6) null,
	PATIENT_PAID_AMT decimal(18,6) null,
	OTHER_TROOP_AMT decimal(18,6) null,
	LICS_AMT decimal(18,6) null,
	OTHER_PAYOR_REDUCTION_AMT decimal(18,6) null,
	PART_D_PLAN_PAID_AMT decimal(18,6) null,
	NONCOVERED_PLAN_PAID_AMT decimal(18,6) null,
	EST_REBATE_AMT decimal(18,6) null,
	VACCINE_ADMIN_FEE_AMT decimal(18,6) null,
	RX_ORIGIN_CD char(1) null,
	CLAIM_RECEIVE_DT datetime null,
	CLAIM_ADJUDICATION_DT datetime null,
	COVERED_RX_COST_ACCUM_AMT decimal(18,6) null,
	OOP_ACCUM_AMT decimal(18,6) null,
	BRAND_GENERIC_CD char(1) null,
	BEG_BENEFIT_PHASE_CD char(1) null,
	END_BENEFIT_PHASE_CD char(1) null,
	RPT_GAP_DISCOUNT_AMT decimal(18,6) null,
	TIER char(1) null,
	FORMULARY_CD char(1) null,
	GAP_DISCOUNT_OVERRIDE_CD char(1) null,
	CALC_GAP_DISCOUNT_AMT decimal(18,6) null,
	PBP_OF_RECORD varchar(3) null,
	ALT_SVC_PROVIDER_TYPE_CD char(2) not null,
	ALT_SVC_PROVIDER_ID varchar(15) not null,
	ORIG_SUBMIT_CONTRACT varchar(15) null,
	CONTRACT_OF_RECORD varchar(5) null,
	CORRECTED_HICN varchar(20) null,
	ERROR_CNT integer null,
	ERROR_1 varchar(3) null,
	ERROR_2 varchar(3) null,
	ERROR_3 varchar(3) null,
	ERROR_4 varchar(3) null,
	ERROR_5 varchar(3) null,
	ERROR_6 varchar(3) null,
	ERROR_7 varchar(3) null,
	ERROR_8 varchar(3) null,
	ERROR_9 varchar(3) null,
	ERROR_10 varchar(3) null,
	EXCLUSION_REASON_CD varchar(3) null,
	DUPLICATE_ID varchar(32) not null,
	DUPLICATE_FLAG char(1) not null,
	LOAD_DT datetime not null,
	CMS_FILE_NAME varchar(256) not null
)
GO

-- Create index to help lookup!
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[stage].[CMS_DDPS_RF_DETAIL]') AND name = N'XIF1_CMS_DDPS_RF_DETAIL_DUPLICATE_ID')
DROP INDEX [XIF1_CMS_DDPS_RF_DETAIL_DUPLICATE_ID] ON [stage].[CMS_DDPS_RF_DETAIL] WITH ( ONLINE = OFF )
GO
CREATE INDEX XIF1_CMS_DDPS_RF_DETAIL_DUPLICATE_ID ON stage.CMS_DDPS_RF_DETAIL (DUPLICATE_ID)
GO

