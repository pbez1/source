USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[MedicaidContractedHoldBacks]    Script Date: 11/13/2014 4:34:02 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--drop table [stage].[MedicaidContractedHoldBacks]

CREATE TABLE [stage].[MedicaidContractedHoldBacks](
	[ID] [int] NOT NULL,
	[MUID] [uniqueidentifier] NOT NULL,
	[VersionName] [nvarchar](50) NOT NULL,
	[VersionNumber] [int] NOT NULL,
	[VersionFlag] [nvarchar](50) NULL,
	[Name] [nvarchar](250) NULL,
	[Code] [nvarchar](250) NOT NULL,
	[ChangeTrackingMask] [int] NOT NULL,
	[SourceCode] [nvarchar](250) NULL,
	[SourceName] [nvarchar](250) NULL,
	[SourceID] [int] NULL,
	[RegionCode] [nvarchar](250) NULL,
	[RegionName] [nvarchar](250) NULL,
	[RegionID] [int] NULL,
	[StartDate] [smalldatetime] NULL,
	[EndDate] [smalldatetime] NULL,
	[AdminBudget] [decimal](36, 2) NULL,
	[HighBudget] [decimal](36, 2) NULL,
	[LowBudget] [decimal](36, 2) NULL,
	[PremTaxRate] [decimal](36, 2) NULL,
	[EnterDateTime] [datetime] NOT NULL,
	[EnterUserName] [nvarchar](100) NULL,
	[EnterVersionNumber] [int] NULL,
	[LastChgDateTime] [datetime] NOT NULL,
	[LastChgUserName] [nvarchar](100) NULL,
	[LastChgVersionNumber] [int] NULL,
	[ValidationStatus] [nvarchar](250) NULL,
	[AODPrepayment] [decimal](36, 2) NULL,
	[COPerformanceWthld] [decimal](36, 2) NULL,
	[AODPMPM] [decimal](36, 2) NULL,
 CONSTRAINT [PK_MedicaidContractedHoldBacks] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO


