USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[PSHC_CALL_MASTER_RESULTS]    Script Date: 12/1/2014 3:30:35 PM ******/
IF OBJECT_ID('stage.PSHC_CALL_MASTER_RESULTS', 'U') IS NOT NULL
  DROP TABLE [stage].[PSHC_CALL_MASTER_RESULTS]
GO

GO

/****** Object:  Table [stage].[PSHC_CALL_MASTER_RESULTS]    Script Date: 12/1/2014 3:30:35 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [stage].[PSHC_CALL_MASTER_RESULTS](
	[BATCHID] [varchar](50) NULL,
	[CUSTOMERNAME] [varchar](50) NULL,
	[LineOfBusiness] [varchar](50) NULL,
	[MemberNumber] [varchar](50) NULL,
	[GROUPID] [varchar](50) NULL,
	[FirstName] [varchar](50) NULL,
	[LastName] [varchar](50) NULL,
	[PhoneNumber] [varchar](50) NULL,
	[Gender] [varchar](50) NULL,
	[BirthDate] [datetime] NULL,
	[StreetAddress] [varchar](50) NULL,
	[StreetAddress2] [varchar](50) NULL,
	[City] [varchar](50) NULL,
	[State] [varchar](50) NULL,
	[ZipCode] [varchar](50) NULL,
	[PRODUCTID] [varchar](50) NULL,
	[PORTALFILTER1] [varchar](50) NULL,
	[PORTALFILTER2] [varchar](50) NULL,
	[PDP_FLAG] [varchar](50) NULL,
	[CONTRACT] [varchar](50) NULL,
	[POLICY STATE] [varchar](50) NULL,
	[ATRB_PCP_M] [varchar](50) NULL,
	[ATRB_PCP_NAME_M] [varchar](50) NULL,
	[ATRB_PCP_GRP_NO_M] [varchar](50) NULL,
	[ATRB_PCP_GRP_NAME_M] [varchar](50) NULL,
	[ASGN_PCP_NO_M] [varchar](50) NULL,
	[ASGN_PCP_NAME_M] [varchar](50) NULL,
	[ASGN_PCP_GRP_NO_M] [varchar](50) NULL,
	[ASGN_PCP_GRP_NAME_M] [varchar](50) NULL,
	[UpdatedPhone] [varchar](50) NULL,
	[GatheredEmail] [varchar](50) NULL,
	[CallResult] [varchar](50) NULL,
	[CallTime] [datetime] NULL,
	[CAREGIVER] [varchar](50) NULL,
	[CONTINUE] [varchar](50) NULL,
	[REPEAT_NTC] [varchar](50) NULL,
	[HEALTH_ASSESSMENT_HOS] [varchar](50) NULL,
	[MONITOR_PHYS_ACT_HOS] [varchar](50) NULL,
	[INCREASE_PHYS_ACT_HOS] [varchar](50) NULL,
	[FALLING_RISK_HOS] [varchar](50) NULL,
	[FALLING_RISK_VISIT_HOS] [varchar](50) NULL,
	[BLADDER_CONTROL_HOS] [varchar](50) NULL,
	[BLADDER_VISIT_HOS] [varchar](50) NULL,
	[MENTAL_ASSESSMENT_HOS] [varchar](50) NULL,
	[SCREENER_EASE_CAHPS] [varchar](50) NULL,
	[CARE_EASE_CAHPS] [varchar](50) NULL,
	[SCREENER_QUICK_CAHPS] [varchar](50) NULL,
	[CARE_QUICK_CAHPS] [varchar](50) NULL,
	[SCREENER_APPT_CAHPS] [varchar](50) NULL,
	[CARE_APPT_CAHPS] [varchar](50) NULL,
	[RATE_OVERALL_CAHPS] [varchar](50) NULL,
	[SCREENER_DOC_CAHPS] [varchar](50) NULL,
	[SCREENER_DOC_VISIT_CAHPS] [varchar](50) NULL,
	[MED_RECORDS_CAHPS] [varchar](50) NULL,
	[SCREENER_TEST_CAHPS] [varchar](50) NULL,
	[TEST_RESULTS_CAHPS] [varchar](50) NULL,
	[RESULTS_TIMELY_CAHPS] [varchar](50) NULL,
	[SCREENER_TAKEMEDS_CAHPS] [varchar](50) NULL,
	[MEDS_TALK_CAHPS] [varchar](50) NULL,
	[SCREENER_DIFF_CAHPS] [varchar](50) NULL,
	[SCREENER_DIFF_MG_CAHPS] [varchar](50) NULL,
	[DIFF_MG_CAHPS] [varchar](50) NULL,
	[SCREENER_SPECIAL_CAHPS] [varchar](50) NULL,
	[SCREENER_SPEC_VISIT_CAHPS] [varchar](50) NULL,
	[INFORMED_CAHPS] [varchar](50) NULL,
	[SCREENER_SERVICE_CAHPS] [varchar](50) NULL,
	[SERVICE_INFO_CAHPS] [varchar](50) NULL,
	[SERVICE_RESPECT_CAHPS] [varchar](50) NULL,
	[SCREENER_FORMS_CAHPS] [varchar](50) NULL,
	[FORMS_EASE_CAHPS] [varchar](50) NULL,
	[SCREENER_DRUG_INFO_CAHPS] [varchar](50) NULL,
	[DRUGS_HELP_CAHPS] [varchar](50) NULL,
	[SCREENER_PRESCRIBED_CAHPS] [varchar](50) NULL,
	[MEDS_EASE_CAHPS] [varchar](50) NULL,
	[SCREENER_PHARMACY_CAHPS] [varchar](50) NULL,
	[PHARMACY_EASE_CAHPS] [varchar](50) NULL,
	[SCREENER_MAIL_RX_CAHPS] [varchar](50) NULL,
	[MAIL_RX_EASE_CAHPS] [varchar](50) NULL,
	[RATE_PDP_CAHPS] [varchar](50) NULL,
	[RATE_PLAN_CAHPS] [varchar](50) NULL,
	[OPEN_COMMENTS] [varchar](4000) NULL,
	[REPEAT_RESOURCES] [varchar](50) NULL,
	[FILE_NAME] varchar(256) NULL,
	[FILE_LOAD_DATE] datetime NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


