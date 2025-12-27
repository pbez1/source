
-- ===================================================================
-- HPXR Schema Update script: HPXR_CREATE_CMS_PDE_OBJECTS_CumulativeBeneficiarySummary.SQL
-- Purpose: To create new CMS PDE SQL Objects
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	10/11/2012		Created
-- Pilsworth	11/16/2012		Fixed field lengths, Ready for QA
--
-- ===================================================================

--HPXR Tables:		
--DB Schema		Table Name				Notes
--====================================================================================
--stage		CMS_DBC_CONTRACT_SUMMARY	Reflects CHD and CTR records (joined together)
--stage		CMS_DBC_PACKAGE_SUMMARY		Reflects PHD and PTR records (joined together)
--stage		CMS_DBC_PACKAGE_DETAIL		Reflects DET records


--USE HPXR
--GO

-- Drop/Create CMS_DBC_CONTRACT_SUMMARY
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_DBC_CONTRACT_SUMMARY]') AND type in (N'U'))
DROP TABLE stage.CMS_DBC_CONTRACT_SUMMARY
GO
CREATE TABLE stage.CMS_DBC_CONTRACT_SUMMARY
(
	RECORD_TYPE varchar(3) not null,
	SEQUENCE_NUM varchar(7) not null,
	CONTRACT_NUM varchar(5) not null,
	[FILE_ID] varchar(16) not null,
	PROCESS_TYPE varchar(4) not null,
	AS_OF_YEAR char(4) null,
	AS_OF_MONTH char(2) null,
	FILE_CREATE_DT datetime not null,
	FILE_CREATE_TIME varchar(8) null,
	REPORT_ID varchar(5) not null,
	RX_COVERAGE_CD varchar(1) null,
	BENEFICIARY_CNT integer null,
	RX_CNT integer null,
	NET_ING_COST_AMT decimal(18,6) null,
	NET_DISPENSE_FEE_AMT decimal(18,6) null,
	NET_SALES_TAX_AMT decimal(18,6) null,
	NET_GDCB_AMT decimal(18,6) null,
	NET_GDCA_AMT decimal(18,6) null,
	NET_GROSS_RX_COST_AMT decimal(18,6) null,
	NET_PATIENT_PAY_AMT decimal(18,6) null,
	NET_OTHER_TROOP_AMT decimal(18,6) null,
	NET_LICS_AMT decimal(18,6) null,
	NET_PLRO_AMT decimal(18,6) null,
	NET_CPP_AMT decimal(18,6) null,
	NET_NPP_AMT decimal(18,6) null,
	ORIG_PDE_CNT integer null,
	ADJ_PDE_CNT integer null,
	DEL_PDE_CNT integer null,
	NET_CATASTROPHIC_PDE_CNT integer null,
	NET_ATTACHMENT_PDE_CNT integer null,
	NET_NON_CATASTROPHIC_PDE_CNT integer null,
	NET_NON_STD_CODE_PDE_CNT integer null,
	NET_OON_PDE_CNT integer null,
	DET_RECORD_CNT integer null,
	NET_TROOP_AMT decimal(18,6) null,
	NET_EST_POS_REBATE_AMT decimal(18,6) null,
	NET_VACCINE_ADMIN_FEE_AMT decimal(18,6) null,
	NET_RPTD_GAP_DISCOUNT_AMT decimal(18,6) null,
	NET_RPTD_GAP_DISCOUNT_PDE_CNT integer null,
	LOAD_DT datetime not null,
	CMS_FILE_NAME varchar(256) not null,
	CONSTRAINT  PK_CMS_DBC_CONTRACT_SUMMARY PRIMARY KEY 
		(
			RECORD_TYPE
			,SEQUENCE_NUM
			,CONTRACT_NUM
			,CMS_FILE_NAME
		)
)
GO

-- Drop/Create CMS_DBC_PACKAGE_SUMMARY
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_DBC_PACKAGE_SUMMARY]') AND type in (N'U'))
DROP TABLE stage.CMS_DBC_PACKAGE_SUMMARY
GO
CREATE TABLE stage.CMS_DBC_PACKAGE_SUMMARY
(
	RECORD_TYPE varchar(3) not null,
	SEQUENCE_NUM varchar(7) not null,
	CONTRACT_NUM varchar(5) not null,
	PBP_ID varchar(3) not null,
	[FILE_ID] varchar(16) not null,
	PROCESS_TYPE varchar(4) not null,
	AS_OF_YEAR char(4) null,
	AS_OF_MONTH char(2) null,
	FILE_CREATE_DT datetime not null,
	FILE_CREATE_TIME varchar(8) null,
	REPORT_ID varchar(5) not null,
	RX_COVERAGE_CD varchar(1) null,
	BENEFICIARY_CNT integer null,
	RX_CNT integer null,
	NET_ING_COST_AMT decimal(18,6) null,
	NET_DISPENSE_FEE_AMT decimal(18,6) null,
	NET_SALES_TAX_AMT decimal(18,6) null,
	NET_GDCB_AMT decimal(18,6) null,
	NET_GDCA_AMT decimal(18,6) null,
	NET_GROSS_RX_COST_AMT decimal(18,6) null,
	NET_PATIENT_PAY_AMT decimal(18,6) null,
	NET_OTHER_TROOP_AMT decimal(18,6) null,
	NET_LICS_AMT decimal(18,6) null,
	NET_PLRO_AMT decimal(18,6) null,
	NET_CPP_AMT decimal(18,6) null,
	NET_NPP_AMT decimal(18,6) null,
	ORIG_PDE_CNT integer null,
	ADJ_PDE_CNT integer null,
	DEL_PDE_CNT integer null,
	NET_CATASTROPHIC_PDE_CNT integer null,
	NET_ATTACHMENT_PDE_CNT integer null,
	NET_NON_CATASTROPHIC_PDE_CNT integer null,
	NET_NON_STD_CODE_PDE_CNT integer null,
	NET_OON_PDE_CNT integer null,
	DET_RECORD_CNT integer null,
	NET_TROOP_AMT decimal(18,6) null,
	NET_EST_POS_REBATE_AMT decimal(18,6) null,
	NET_VACCINE_ADMIN_FEE_AMT decimal(18,6) null,
	NET_RPTD_GAP_DISCOUNT_AMT decimal(18,6) null,
	NET_RPTD_GAP_DISCOUNT_PDE_CNT integer null,
	LOAD_DT datetime not null,
	CMS_FILE_NAME varchar(256) not null,
	CONSTRAINT  PK_CMS_DBC_PACKAGE_SUMMARY PRIMARY KEY 
		(
			RECORD_TYPE
			,SEQUENCE_NUM
			,CONTRACT_NUM
			,PBP_ID
			,CMS_FILE_NAME
		)
)
GO

-- Drop/Create CMS_DBC_PACKAGE_DETAIL
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_DBC_PACKAGE_DETAIL]') AND type in (N'U'))
DROP TABLE stage.CMS_DBC_PACKAGE_DETAIL
GO
CREATE TABLE stage.CMS_DBC_PACKAGE_DETAIL
(
	RECORD_TYPE varchar(3) not null,
	SEQUENCE_NUM varchar(7) not null,
	RX_COVERAGE_CD varchar(1) not null,
	HICN varchar(20) not null,
	LAST_SUBMITTED_HICN varchar(20) not null,
	LAST_SUBMITTED_CARDHOLDER_ID varchar(20) not null,
	PDE_ATTACHMENT_POINT_DT datetime null,
	RX_CNT integer null,
	NET_ING_COST_AMT decimal(18,6) null,
	NET_DISPENSE_FEE_AMT decimal(18,6) null,
	NET_SALES_TAX_AMT decimal(18,6) null,
	NET_GDCB_AMT decimal(18,6) null,
	NET_GDCA_AMT decimal(18,6) null,
	NET_GROSS_RX_COST_AMT decimal(18,6) null,
	NET_PATIENT_PAY_AMT decimal(18,6) null,
	NET_OTHER_TROOP_AMT decimal(18,6) null,
	NET_LICS_AMT decimal(18,6) null,
	NET_TROOP_AMT decimal(18,6) null,
	NET_PLRO_AMT decimal(18,6) null,
	NET_CPP_AMT decimal(18,6) null,
	NET_NPP_AMT decimal(18,6) null,
	ORIG_PDE_CNT integer null,
	ADJ_PDE_CNT integer null,
	DEL_PDE_CNT integer null,
	NET_CATASTROPHIC_PDE_CNT integer null,
	NET_ATTACHMENT_PDE_CNT integer null,
	NET_NON_CATASTROPHIC_PDE_CNT integer null,
	NET_NON_STD_CODE_PDE_CNT integer null,
	NET_OON_PDE_CNT integer null,
	NET_EST_POS_REBATE_AMT decimal(18,6) null,
	NET_VACCINE_ADMIN_FEE_AMT decimal(18,6) null,
	NET_RPTD_GAP_DISCOUNT_AMT decimal(18,6) null,
	NET_RPTD_GAP_DISCOUNT_PDE_CNT integer null,
	LOAD_DT datetime not null,
	CMS_FILE_NAME varchar(256) not null
)
GO


