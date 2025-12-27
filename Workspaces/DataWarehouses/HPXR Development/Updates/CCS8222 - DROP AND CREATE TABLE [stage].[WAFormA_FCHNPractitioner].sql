USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[WAFormA_FCHNPractitioner]    Script Date: 9/12/2018 3:55:12 PM ******/
DROP TABLE IF EXISTS [stage].[WAFormA_FCHNPractitioner]
GO

/****** Object:  Table [stage].[WAFormA_FCHNPractitioner]    Script Date: 9/12/2018 3:55:12 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[WAFormA_FCHNPractitioner](
	[FCHNPractitionerID] [int] NULL,
	[INPI] [int] NULL,
	[LastName] [varchar](35) NULL,
	[FirstName] [varchar](25) NULL,
	[MiddleName] [varchar](25) NULL,
	[PrimaryLicenseNumber] [varchar](15) NULL,
	[PrimaryLicenseNumberIssuingState] [varchar](2) NULL,
	[ProfessionalDesignations] [varchar](200) NULL,
	[LanguagesSpoken] [varchar](200) NULL,
	[AccessibilityRestrictions] [varchar](1000) NULL
) ON [PRIMARY]
GO


