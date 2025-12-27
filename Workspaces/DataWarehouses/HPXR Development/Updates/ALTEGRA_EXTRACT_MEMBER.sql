USE [HPXR]
GO

/****** Object:  Table [dbo].[ALTEGRA_EXTRACT_MEMBER]    Script Date: 7/7/2014 9:19:18 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[ALTEGRA_EXTRACT_MEMBER](
	[ORIGINAL_ID] [varchar](20) NULL,
	[HICN] [varchar](20) NULL,
	[MEMBER_ID] [varchar](20) NULL,
	[LAST_NAME] [varchar](20) NULL,
	[FIRST_NAME] [varchar](20) NULL,
	[MIDDLE_INITIAL] [varchar](20) NULL,
	[DATE_BIRTH] [varchar](8) NULL,
	[SSN] [varchar](20) NULL,
	[GENDER] [varchar](20) NULL,
	[ADDRESS_1] [varchar](255) NULL,
	[ADDRESS_2] [varchar](255) NULL,
	[CITY] [varchar](80) NULL,
	[STATE] [varchar](20) NULL,
	[ZIP_CODE] [varchar](20) NULL,
	[RACE] [varchar](20) NULL,
	[COUNTY_CODE] [varchar](80) NULL,
	[MA_EFFECTIVE_DATE] [varchar](8) NULL,
	[MA_TERMINATION_DATE] [varchar](8) NULL,
	[ORIG_MA_TERM_DATE] [varchar](8) NULL,
	[HMO_EFF_DATE] [varchar](8) NULL,
	[HMO_TERM_DATE] [varchar](8) NULL,
	[ORIG_HMO_TERM_DATE] [varchar](8) NULL,
	[MEMBER_ELIGIBILITY_STATUS] [varchar](20) NULL,
	[DATE_DEATH] [varchar](8) NULL,
	[LOB] [varchar](20) NULL,
	[PHONE_NUMBER] [varchar](20) NULL,
	[HEAD_OF_HOUSEHOLD_FLAG] [varchar](20) NULL,
	[BENEFIT_GROUP] [varchar](20) NULL,
	[MEMBER_MAID] [varchar](20) NULL,
	[PCP_ID] [varchar](20) NULL,
	[PCP_NATIONAL_PROVIDER_ID] [varchar](20) NULL,
	[PCP_FEDERAL_TAX_ID] [varchar](20) NULL,
	[PCP_FIRST_NAME] [varchar](80) NULL,
	[PCP_LAST_NAME] [varchar](80) NULL,
	[PCP_DATE] [varchar](255) NULL,
	[PLAN_ID] [varchar](20) NULL,
	[CONTRACT_ID] [varchar](20) NULL,
	[USER_DEFINED1] [varchar](50) NULL,
	[USER_DEFINED2] [varchar](50) NULL,
	[USER_DEFINED3] [varchar](50) NULL,
	[USER_DEFINED4] [varchar](50) NULL,
	[USER_DEFINED5] [varchar](50) NULL,
	[USER_DEFINED6] [varchar](50) NULL,
	[USER_DEFINED7] [varchar](50) NULL,
	[USER_DEFINED8] [varchar](50) NULL,
	[USER_DEFINED9] [varchar](50) NULL,
	[USER_DEFINED10] [varchar](50) NULL,
	[USER_DEFINED11] [varchar](50) NULL,
	[USER_DEFINED12] [varchar](50) NULL,
	[USER_DEFINED13] [varchar](50) NULL,
	[USER_DEFINED14] [varchar](50) NULL,
	[USER_DEFINED15] [varchar](50) NULL,
	[USER_DEFINED16] [varchar](50) NULL,
	[USER_DEFINED17] [varchar](50) NULL,
	[USER_DEFINED18] [varchar](50) NULL,
	[USER_DEFINED19] [varchar](50) NULL,
	[USER_DEFINED20] [varchar](50) NULL,
	[MEME_CK] [varchar](20) NULL,
	[MEM_KEY] [int] NOT NULL,
	[EXTRACT_FILE_KEY] [int] NOT NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[ALTEGRA_EXTRACT_MEMBER] ADD  DEFAULT ((0)) FOR [EXTRACT_FILE_KEY]
GO


