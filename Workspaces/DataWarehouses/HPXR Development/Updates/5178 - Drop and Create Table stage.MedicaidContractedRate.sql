USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[MedicaidContractedRate]    Script Date: 12/11/2015 3:29:10 PM ******/
DROP TABLE [stage].[MedicaidContractedRate]
GO

/****** Object:  Table [stage].[MedicaidContractedRate]    Script Date: 12/11/2015 3:29:10 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[MedicaidContractedRate](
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
	[PlanCode] [nvarchar](250) NULL,
	[PlanName] [nvarchar](250) NULL,
	[PlanID] [int] NULL,
	[RegionCode] [nvarchar](250) NULL,
	[RegionName] [nvarchar](250) NULL,
	[RegionID] [int] NULL,
	[StartDate] [smalldatetime] NULL,
	[EndDate] [smalldatetime] NULL,
	[RateGroupCode] [nvarchar](250) NULL,
	[RateGroupName] [nvarchar](250) NULL,
	[RateGroupID] [int] NULL,
	[BaseRate] [decimal](36, 2) NULL,
	[GME] [decimal](36, 2) NULL,
	[HRA] [decimal](36, 2) NULL,
	[HAA] [decimal](36, 2) NULL,
	[CCOHAA] [decimal](36, 2) NULL,
	[HIF] [decimal](36, 2) NULL,
	[TotalAdmin] [decimal](36, 2) NULL,
	[TotalServices] [decimal](36, 2) NULL,
	[Dental] [decimal](36, 2) NULL,
	[ChemicalDependency] [decimal](36, 2) NULL,
	[AlcoholandDrugResidential] [decimal](36, 2) NULL,
	[TotalHRA] [decimal](36, 2) NULL,
	[BaseMH] [decimal](36, 2) NULL,
	[MHHRA] [decimal](36, 2) NULL,
	[MHAdmin] [decimal](36, 2) NULL,
	[TotalMH] [decimal](36, 2) NULL,
	[CCOMHAdmin] [decimal](36, 2) NULL,
	[CCOCDAdmin] [decimal](36, 2) NULL,
	[EnterDateTime] [smalldatetime] NOT NULL,
	[EnterUserName] [nvarchar](100) NULL,
	[EnterVersionNumber] [int] NULL,
	[LastChgDateTime] [smalldatetime] NOT NULL,
	[LastChgUserName] [nvarchar](100) NULL,
	[LastChgVersionNumber] [int] NULL,
	[ValidationStatus] [nvarchar](250) NULL,
	[CDPaid] [decimal](36, 2) NULL,
	[BaseMHPaid] [decimal](36, 2) NULL,
	[CCOCDAdminPaid] [decimal](36, 2) NULL,
	[CCOMHAdminPaid] [decimal](36, 2) NULL,
	[PerformanceWithhold] [decimal](36, 2) NULL,
	[DentalAdmin] [decimal](36, 2) NULL,
	[NEMT] [decimal](36, 2) NULL,
 CONSTRAINT [PK_MedicaidContractedRate] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO


