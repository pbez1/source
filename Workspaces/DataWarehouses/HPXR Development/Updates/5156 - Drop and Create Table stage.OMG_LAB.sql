USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[OMG_LAB]    Script Date: 12/15/2015 10:55:37 AM ******/
DROP TABLE [stage].[OMG_LAB]
GO

/****** Object:  Table [stage].[OMG_LAB]    Script Date: 12/15/2015 10:55:37 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [stage].[OMG_LAB](
	[LabID] [varchar](50) NULL,
	[DateOfService] [datetime] NULL,
	[MemberID] [varchar](50) NULL,
	[First] [varchar](50) NULL,
	[Last] [varchar](50) NULL,
	[DateOfBirth] [datetime] NULL,
	[LOINCCode] [varchar](10) NULL,
	[CPTCode] [varchar](10) NULL,
	[CodeWithType] [varchar](25) NULL,
	[ResultValueLiteral] [varchar](50) NULL,
	[ResultUnits] [varchar](20) NULL,
	[Description] [varchar](255) NULL,
	[FileName] [varchar](255) NULL,
	[FileDate] [datetime] NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


