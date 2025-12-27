USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[MEMBER_MONTH_FACT_PRELOAD]    Script Date: 2/11/2016 4:02:51 PM ******/
DROP TABLE [stage].[MEMBER_MONTH_FACT_PRELOAD]
GO

/****** Object:  Table [stage].[MEMBER_MONTH_FACT_PRELOAD]    Script Date: 2/11/2016 4:02:51 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [stage].[MEMBER_MONTH_FACT_PRELOAD](
	[MEME_CK] [int] NOT NULL,
	[SBSB_CK] [varchar](20) NOT NULL,
	[CSPD_CAT] [char](1) NOT NULL,
	[GRGR_CK] [int] NOT NULL,
	[SGSG_CK] [int] NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[CSCS_ID] [char](4) NOT NULL,
	[YEAR_MONTH] [int] NULL,
	[YEAR_MONTH_DT_KEY] [int] NULL,
	[MEPE_EFF_DT] [datetime] NOT NULL,
	[MEMBER_COUNT] [int] NOT NULL,
	[MONTH_EFF_DT] [datetime] NULL,
	[MONTH_TERM_DT] [datetime] NOT NULL,
	[PHP_CD] [varchar](10) NOT NULL,
	[RATE_CATEGORY_CD] [varchar](50) NOT NULL,
	[PERC_CD] [varchar](50) NOT NULL,
	[SNRG_CD] [varchar](70) NOT NULL,
	[FOSTER_ADOPT_IND] [varchar](1) NOT NULL,
	[ICSS_ENCC_IND] [varchar](1) NOT NULL,
	[APD_IND] [varchar](1) NOT NULL,
	[PRPR_ID_MedicalPCP] [varchar](12) NOT NULL,
	[PRPR_ID_MedicalPCPGroup] [varchar](12) NOT NULL,
	[PRPR_ID_DentalPCP] [varchar](12) NOT NULL,
	[PRPR_ID_DentalPCPGroup] [varchar](12) NOT NULL,
	[PRPR_ID_MedicalPsychPCP] [varchar](12) NOT NULL,
	[PRPR_ID_MedicalPsychPCPGroup] [varchar](12) NOT NULL,
	[PRPR_ID_AttributedMedicalPCP] [varchar](12) NOT NULL,
	[PRPR_ID_AttributedMedicalPCPGroup] [varchar](12) NOT NULL,
	[MEMD_MCTR_MCST] [varchar](4) NOT NULL,
	[MEMD_MCTR_MCCT] [varchar](4) NOT NULL,
	[SERVICE_AREA] varchar(100) NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


