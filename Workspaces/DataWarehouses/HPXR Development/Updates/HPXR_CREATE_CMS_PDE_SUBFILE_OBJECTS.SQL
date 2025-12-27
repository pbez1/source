
-- ===================================================================
-- HPXR Schema Update script: HPXR_CREATE_CMS_PDE_SUBFILE_OBJECTS.SQL
-- Purpose: To create new CMS PDE Submission File SQL Objects
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	11/1/2012		Created
--
--
-- ===================================================================


USE HPXR
GO

-- Drop/Create CMS_DDPS_SF_FILE_SUMMARY
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_DDPS_SF_SUMMARY]') AND type in (N'U'))
DROP TABLE stage.CMS_DDPS_SF_SUMMARY
GO
CREATE TABLE stage.CMS_DDPS_SF_SUMMARY
(
	RECORD_TYPE varchar(3) not null,
	SUBMITTER_ID varchar(6) not null,
	SUBMITTER_FILE_ID varchar(10) not null,
	TRANSMISSION_DT datetime not null,
	PROCESS_TYPE varchar(4) not null,
	BHD_RECORD_CNT integer null,
	DET_RECORD_CNT integer null,
	LOAD_DT datetime not null,
	CMS_FILE_NAME varchar(256) not null,
	CONSTRAINT  PK_CMS_DDPS_SF_SUMMARY PRIMARY KEY 
		(
			RECORD_TYPE
			,SUBMITTER_ID
			,SUBMITTER_FILE_ID
			,CMS_FILE_NAME
		)
)
GO

-- Drop/Create CMS_DDPS_SF_BATCH_SUMMARY
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_DDPS_SF_BATCH_SUMMARY]') AND type in (N'U'))
DROP TABLE stage.CMS_DDPS_SF_BATCH_SUMMARY
GO
CREATE TABLE stage.CMS_DDPS_SF_BATCH_SUMMARY
(
	RECORD_TYPE varchar(3) not null,
	SEQUENCE_NUM varchar(7) not null,
	CONTRACT_NUM varchar(5) not null,
	PBP_ID varchar(3) not null,
	DET_RECORD_CNT integer null,
	LOAD_DT datetime not null,
	CMS_FILE_NAME varchar(256) not null,
	CONSTRAINT  PK_CMS_DDPS_SF_BATCH_SUMMARY PRIMARY KEY 
		(
			RECORD_TYPE
			,SEQUENCE_NUM
			,CONTRACT_NUM
			,PBP_ID
			,CMS_FILE_NAME
		)
)
GO

-- Drop/Create CMS_DDPS_SF_DETAIL
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_DDPS_SF_DETAIL]') AND type in (N'U'))
DROP TABLE stage.CMS_DDPS_SF_DETAIL
GO
CREATE TABLE stage.CMS_DDPS_SF_DETAIL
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
	--DUPLICATE_ID varchar(32) not null,
	--DUPLICATE_FLAG char(1) not null,
	LOAD_DT datetime not null,
	CMS_FILE_NAME varchar(256) not null
)
GO

---- Create index to help lookup!
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[stage].[CMS_DDPS_SF_DETAIL]') AND name = N'XIF1_CMS_DDPS_SF_DETAIL_DUPLICATE_ID')
--DROP INDEX [XIF1_CMS_DDPS_SF_DETAIL_DUPLICATE_ID] ON [stage].[CMS_DDPS_SF_DETAIL] WITH ( ONLINE = OFF )
--GO
--CREATE INDEX XIF1_CMS_DDPS_SF_DETAIL_DUPLICATE_ID ON stage.CMS_DDPS_SF_DETAIL (DUPLICATE_ID)
--GO

