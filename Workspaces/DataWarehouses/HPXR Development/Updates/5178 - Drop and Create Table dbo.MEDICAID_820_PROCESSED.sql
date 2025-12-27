USE [HPXR]
GO

/****** Object:  Table [dbo].[MEDICAID_820_PROCESSED]    Script Date: 12/11/2015 3:30:11 PM ******/
DROP TABLE [dbo].[MEDICAID_820_PROCESSED]
GO

/****** Object:  Table [dbo].[MEDICAID_820_PROCESSED]    Script Date: 12/11/2015 3:30:11 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[MEDICAID_820_PROCESSED](
	[SRC] [varchar](8) NOT NULL,
	[OMAP_ID] [nvarchar](50) NULL,
	[YEARMONTH_PD] [varchar](6) NULL,
	[YEARMONTH] [varchar](6) NULL,
	[CHECK_DATE] [smalldatetime] NULL,
	[CHECK_NUMBER] [varchar](50) NULL,
	[BEGIN_DATE] [smalldatetime] NULL,
	[END_DATE] [smalldatetime] NULL,
	[RECEIVER_NAME] [nvarchar](50) NULL,
	[RATE_CAT] [nvarchar](50) NULL,
	[RATE_CAT_DESC] [varchar](54) NULL,
	[SNRG_RATE_CAT] [varchar](50) NULL,
	[SNRG_RATE_CAT_DESC] [varchar](54) NULL,
	[PERC] [varchar](2) NULL,
	[PHP] [nvarchar](50) NULL,
	[COUNTY] [varchar](32) NULL,
	[FIPS] [varchar](3) NULL,
	[PCPCH] [varchar](50) NULL,
	[PREMIUM] [money] NULL,
	[EXPOSURE] [real] NULL,
	[BASE_RATE] [real] NULL,
	[GME] [real] NULL,
	[HRA] [real] NULL,
	[HAA] [real] NULL,
	[CCO_HAA] [real] NULL,
	[HIF] [real] NULL,
	[TOTAL_ADMIN] [real] NULL,
	[TOTAL_SRVCS] [real] NULL,
	[DENTAL] [real] NULL,
	[DENTAL_ADMIN] [real] NULL,
	[NEMT] [real] NULL,
	[CHEM_DEP_CT] [real] NULL,
	[AOD] [real] NULL,
	[AOD_PREPAY_PD] [real] NULL,
	[AOD_PREPAY_INC] [real] NULL,
	[TOTAL_HRA] [real] NULL,
	[BASE_MH_CT] [real] NULL,
	[MH_HRA] [real] NULL,
	[MH_ADMIN] [real] NULL,
	[TOTAL_MH] [real] NULL,
	[CCO_MH_ADMIN_CT] [real] NULL,
	[CCO_CD_ADMIN_CT] [real] NULL,
	[MH_CAP_CT] [real] NULL,
	[CD_CAP_CT] [real] NULL,
	[MH_CD_CAP_CT] [real] NULL,
	[MH_CD_PREM_TAX] [real] NULL,
	[CHEM_DEP_PD] [real] NULL,
	[BASE_MH_PD] [real] NULL,
	[CCO_CD_ADMIN_PD] [real] NULL,
	[CCO_MH_ADMIN_PD] [real] NULL,
	[PERFORM_WTHLD] [real] NULL,
	[MH_CAP_PD] [real] NULL,
	[CD_CAP_PD] [real] NULL,
	[MH_CD_CAP_PD] [real] NULL,
	[ADMIN_HLDBCK_PAID_BASIS] [float] NULL,
	[HIGH_HLDBCK_PAID_BASIS] [float] NULL,
	[LOW_HLDBCK_PAID_BASIS] [float] NULL,
	[ADMIN_HLDBCK_INC_BASIS] [float] NULL,
	[HIGH_HLDBCK_INC_BASIS] [float] NULL,
	[LOW_HLDBCK_INC_BASIS] [float] NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


