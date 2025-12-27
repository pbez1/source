USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[MEPE_EXT_EF_FULL]    Script Date: 8/19/2016 3:03:07 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING OFF
GO

CREATE TABLE [stage].[MEPE_EXT_EF_FULL](
	[MEME_CK] [int] NOT NULL,
	[SBSB_CK] [int] NOT NULL,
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
	[New_EFF_DT] [datetime] NULL,
	[New_TERM_DT] [datetime] NULL,
	[MEPE_EFF_DT] [datetime] NOT NULL,
	[MEPE_TERM_DT] [datetime] NOT NULL,
	[CRFT_MCTR_LSTY] [varchar](50) NULL,
	[MECD_MCTR_AIDC] [varchar](50) NULL,
	[RegionCode] [varchar](10) NULL,
	[SNRG_CODE] [varchar](70) NULL,
	[FOSTER_FLAG] [varchar](1) NOT NULL,
	[ICSS_FLAG] [varchar](1) NOT NULL,
	[APD_FLAG] [varchar](1) NOT NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


