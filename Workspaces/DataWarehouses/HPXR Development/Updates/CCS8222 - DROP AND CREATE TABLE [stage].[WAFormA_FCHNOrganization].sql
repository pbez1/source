USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[WAFormA_FCHNOrganization]    Script Date: 9/12/2018 3:54:10 PM ******/
DROP TABLE IF EXISTS [stage].[WAFormA_FCHNOrganization]
GO

/****** Object:  Table [stage].[WAFormA_FCHNOrganization]    Script Date: 9/12/2018 3:54:10 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[WAFormA_FCHNOrganization](
	[FCHNPractitionerID] [varchar](1) NULL,
	[FCHNBillID] [int] NULL,
	[ONPI] [int] NULL,
	[OrganizationName] [varchar](300) NULL,
	[StreetAddress] [varchar](200) NULL,
	[StreetAddress2] [varchar](200) NULL,
	[City] [varchar](50) NULL,
	[State] [varchar](2) NULL,
	[Zip] [int] NULL,
	[County] [varchar](40) NULL,
	[Latitude] [decimal](9, 6) NULL,
	[Longitude] [decimal](9, 6) NULL,
	[DaytimePhoneNumber] [varchar](10) NULL,
	[AccessibilityRestrictions] [varchar](1000) NULL
) ON [PRIMARY]
GO


