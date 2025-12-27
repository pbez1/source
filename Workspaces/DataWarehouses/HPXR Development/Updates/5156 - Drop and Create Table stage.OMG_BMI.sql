USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[OMG_BMI]    Script Date: 12/15/2015 10:55:24 AM ******/
DROP TABLE [stage].[OMG_BMI]
GO

/****** Object:  Table [stage].[OMG_BMI]    Script Date: 12/15/2015 10:55:24 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [stage].[OMG_BMI](
	[MemberID] [varchar](255) NULL,
	[FirstName] [varchar](255) NULL,
	[LastName] [varchar](255) NULL,
	[MiddleName] [varchar](255) NULL,
	[DateOfBirth] [datetime] NULL,
	[Gender] [varchar](1) NULL,
	[HICNumber] [varchar](255) NULL,
	[ProviderTaxID] [varchar](255) NULL,
	[ProviderSpecialty] [varchar](255) NULL,
	[DateOfService] [datetime] NULL,
	[BMI] [decimal](5, 2) NULL,
	[Weight] [decimal](6, 2) NULL,
	[BloodPressure1] [decimal](4, 1) NULL,
	[BloodPressure2] [decimal](4, 1) NULL,
	[FileName] [varchar](255) NULL,
	[FileDate] [datetime] NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


