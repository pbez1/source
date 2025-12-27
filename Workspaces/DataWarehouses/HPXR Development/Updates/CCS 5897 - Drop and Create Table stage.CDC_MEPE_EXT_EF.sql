USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[CDC_MEPE_EF_EXT]    Script Date: 8/19/2016 3:25:26 PM ******/
DROP TABLE [stage].[CDC_MEPE_EXT_EF]
GO

/****** Object:  Table [stage].[CDC_MEPE_EF_EXT]    Script Date: 8/19/2016 3:25:26 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [stage].[CDC_MEPE_EXT_EF](
	[MEME_CK] [int] NOT NULL,
	[SBSB_CK] [varchar](20) NOT NULL,
	[CSPD_CAT] [char](1) NOT NULL,
	[GRGR_CK] [int] NOT NULL,
	[SGSG_CK] [int] NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[CSCS_ID] [char](4) NOT NULL,
	[MEPE_ELIG_IND] [char](1) NOT NULL,
	[MEPE_CREATE_DTM] [datetime] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[MEPE_MCTR_RSN] [char](4) NOT NULL,
	[MEPE_SYS_INEL_CD] [char](4) NOT NULL,
	[MEPE_FI] [char](1) NOT NULL,
	[MEPE_ELIG_OVR_IND] [char](1) NOT NULL,
	[MEPE_HAS_MEDX_IND] [char](1) NOT NULL,
	[MEPE_HAS_WARN_CD] [char](1) NOT NULL,
	[MEPE_PRCS_STS] [char](2) NOT NULL,
	[MEPE_SOURCE] [char](1) NOT NULL,
	[MEPE_PLAN_ENTRY_DT] [datetime] NOT NULL,
	[RegionCode] [varchar](10) NOT NULL,
	[New_EFF_DT] [datetime] NOT NULL,
	[New_TERM_DT] [datetime] NOT NULL,
	[MEPE_EFF_DT] [datetime] NOT NULL,
	[MEPE_TERM_DT] [datetime] NOT NULL,
	[CRFT_MCTR_LSTY] [varchar](50) NOT NULL,
	[MECD_MCTR_AIDC] [varchar](50) NOT NULL,
	[SNRG_CODE] [varchar](70) NOT NULL,
	[FOSTER_FLAG] [varchar](1) NOT NULL,
	[ICSS_FLAG] [varchar](1) NOT NULL,
	[APD_FLAG] [varchar](1) NOT NULL,
	[ACTION] [varchar](255) NOT NULL,
	[ACTION_DT] [datetime] NOT NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


