USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[WAFormA_CaremarkOrganization]    Script Date: 9/10/2018 10:09:18 AM ******/
DROP TABLE IF EXISTS [stage].[WAFormA_CaremarkOrganization]
GO

/****** Object:  Table [stage].[WAFormA_CaremarkOrganization]    Script Date: 9/10/2018 10:09:18 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[WAFormA_CaremarkOrganization](
	[NPI] [varchar](50) NULL,
	[PharmacyName] [varchar](255) NULL,
	[Address] [varchar](255) NULL,
	[Address2] [varchar](255) NULL,
	[City] [varchar](255) NULL,
	[State] [varchar](2) NULL,
	[Zip] [varchar](10) NULL,
	[County] [varchar](255) NULL,
	[Latitude] [int] NULL,
	[Longitude] [int] NULL,
	[Phone] [varchar](255) NULL,
	[AccessibilityRestrictions] [varchar](max) NULL,
	[FileName] [varchar](255) NULL,
	[FileLoadDate] [datetime] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


