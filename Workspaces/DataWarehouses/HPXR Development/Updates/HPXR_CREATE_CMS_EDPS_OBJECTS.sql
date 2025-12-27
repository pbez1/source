
-- ===================================================================
-- HPXR Schema Update script: HPXR_CREATE_CMS_EDPS_OBJECTS.SQL
-- Purpose: To create new CMS EDPS SQL Objects
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- More     	05/13/2014		Created
--
--
-- ===================================================================


USE HPXR
GO

-- Drop/Create CMS_EDPS_FILE_SUMMARY
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_EDPS_SUMMARY]') AND type in (N'U'))
DROP TABLE stage.CMS_EDPS_SUMMARY
GO
CREATE TABLE stage.CMS_EDPS_SUMMARY
(
	--RECORD_ID varchar(2) not null,
	REPORT_ID varchar(7) not null,
	REPORT_DT datetime not null,
	TRANSACTION_DT datetime not null,
	REPORT_DESCRIPTION varchar(40) null,
	--FILLER varchar(5) not null,
	SUBMISSION_INTERCHNG_NUM varchar(30) null,
	RECORD_TYPE varchar(5) not null,
	SUBMISSION_FILE_TYPE varchar(5) not null,
	--FILLER2 varchar(46) null,
	PROCESS_ERROR_CNT integer null,
	ENCOUNTER_LINES_ACCEPT_CNT integer null,
	ENCOUNTER_LINES_REJECT_CNT integer null,
	ENCOUNTER_LINES_SUBMIT_CNT integer null,
	ENCOUNTER_RECORDS_ACCEPT_CNT integer null,
	ENCOUNTER_RECORDS_REJECT_CNT integer null,
	ENCOUNTER_RECORDS_SUBMIT_CNT integer null,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
	--FILLER varchar(90) null
	CONSTRAINT  PK_CMS_EDPS_SUMMARY PRIMARY KEY 
		(
			CMS_FILE_NAME
		)
)
GO

-- Drop/Create CMS_EDPS_DETAIL
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_EDPS_DETAIL]') AND type in (N'U'))
DROP TABLE stage.CMS_EDPS_DETAIL
GO
CREATE TABLE stage.CMS_EDPS_DETAIL
(
	--RECORD_ID varchar(2) not null,
	REPORT_ID varchar(7) not null,
	MEDICARE_ADVTG_CONTRACT_ID varchar(5) null,
	PLAN_ID varchar(40) not null,
	ENCOUNTER_ICN varchar(44) not null,
	ENCOUNTER_LINE_NUM varchar(3) not null,
	ENCOUNTER_STATUS varchar(8) not null,
	ERROR_CODE varchar(5) not null,
	ERROR_DESCRIPTION varchar(40) not null,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
)
GO



