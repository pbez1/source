/*

Script: HD125288_SelfFundedTables.SQL
Developer:  Jody Pilsworth
Date:  7/11/2014

Purpose:  Script to create the new Self Funded Tables for PSA dashboard

*/

Use HPXR
GO

IF OBJECT_ID('[dbo].[SelfFundedManualAdjustment]') IS NOT NULL Drop Table [dbo].[SelfFundedManualAdjustment];
GO
IF OBJECT_ID('[dbo].[SelfFundedRollupCrosswalk]') IS NOT NULL Drop Table [dbo].[SelfFundedRollupCrosswalk];
GO

CREATE TABLE [dbo].[SelfFundedManualAdjustment](
	[ID] [int] NOT NULL,
	[MUID] [varchar](38) NOT NULL,
	[VersionName] [nvarchar](50) NOT NULL,
	[VersionNumber] [int] NOT NULL,
	[VersionFlag] [nvarchar](50) NULL,
	[Name] [nvarchar](250) NULL,
	[Code] [nvarchar](250) NOT NULL,
	[ChangeTrackingMask] [int] NOT NULL,
	[RecordType_Code] [nvarchar](250) NULL,
	[RecordType_Name] [nvarchar](250) NULL,
	[RecordType_ID] [int] NULL,
	[PolicyNumber] [nvarchar](30) NULL,
	[GroupID] [nvarchar](20) NULL,
	[SubgroupID] [nvarchar](20) NULL,
	[ClassID] [nvarchar](20) NULL,
	[PlanID] [nvarchar](20) NULL,
	[MemberID] [nvarchar](25) NULL,
	[ReportMonth] [datetime] NULL,
	[BeginPaidDate] [datetime] NULL,
	[EndPaidDate] [datetime] NULL,
	[BeginIncurredDate] [datetime] NULL,
	[EndIncurredDate] [datetime] NULL,
	[Amount] [decimal](36, 2) NULL,
	[EnterDateTime] [datetime] NOT NULL,
	[EnterUserName] [nvarchar](100) NULL,
	[EnterVersionNumber] [int] NULL,
	[LastChgDateTime] [datetime] NOT NULL,
	[LastChgUserName] [nvarchar](100) NULL,
	[LastChgVersionNumber] [int] NULL,
	[ValidationStatus] [nvarchar](250) NULL,
	CONSTRAINT [SelfFundedManualAdjustment_PK] PRIMARY KEY CLUSTERED 
	(
		[Code] ASC
	)
) ON [PRIMARY]
GO
CREATE TABLE [dbo].[SelfFundedRollupCrosswalk](
	[ID] [int] NOT NULL,
	[MUID] [varchar](38) NOT NULL,
	[VersionName] [nvarchar](50) NOT NULL,
	[VersionNumber] [int] NOT NULL,
	[VersionFlag] [nvarchar](50) NULL,
	[Name] [nvarchar](250) NULL,
	[Code] [nvarchar](250) NOT NULL,
	[ChangeTrackingMask] [int] NOT NULL,
	[PolicyNumber] [nvarchar](30) NULL,
	[GroupID] [nvarchar](20) NULL,
	[SubgroupID] [nvarchar](20) NULL,
	[ClassID] [nvarchar](20) NULL,
	[PlanID] [nvarchar](20) NULL,
	[ProductID] [nvarchar](20) NULL,
	[Rollup1] [nvarchar](100) NULL,
	[Rollup2] [nvarchar](100) NULL,
	[Rollup3] [nvarchar](100) NULL,
	[Rollup4] [nvarchar](100) NULL,
	[IncludeInLargeClaims] [nvarchar](1) NULL,
	[EffectiveDate] [datetime] NULL,
	[TerminationDate] [datetime] NULL,
	[EnterDateTime] [datetime] NOT NULL,
	[EnterUserName] [nvarchar](100) NULL,
	[EnterVersionNumber] [int] NULL,
	[LastChgDateTime] [datetime] NOT NULL,
	[LastChgUserName] [nvarchar](100) NULL,
	[LastChgVersionNumber] [int] NULL,
	[ValidationStatus] [nvarchar](250) NULL
	CONSTRAINT [SelfFundedRollupCrosswalk_PK] PRIMARY KEY CLUSTERED 
	(
		[Code] ASC
	)
) ON [PRIMARY]
GO


