USE [HPXR_EXTRACT]
GO

/****** Object:  Table [dbo].[WAFormA_Practitioner]    Script Date: 9/12/2018 3:55:12 PM ******/
DROP TABLE IF EXISTS dbo.[WAFormA_Practitioner]
GO

/****** Object:  Table [dbo].[WAFormA_Practitioner]    Script Date: 9/12/2018 3:55:12 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE dbo.[WAFormA_Practitioner](
	InternalID varchar(50),
	Src varchar(50),
	FirstChoiceProv bit,
	[INPI] [int] NOT NULL,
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


