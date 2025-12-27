USE HPXR
GO

IF OBJECT_ID('dbo.HEDIS_LAB_QUEST') IS NOT NULL
	DROP TABLE dbo.HEDIS_LAB_QUEST
IF OBJECT_ID('dbo.HEDIS_LAB_QUEST_RAW') IS NOT NULL
	DROP TABLE dbo.HEDIS_LAB_QUEST_RAW
GO


/****** Object:  Table [dbo].[HEDIS_LAB_QUEST_RAW]    Script Date: 08/09/2010 10:36:38 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[HEDIS_LAB_QUEST_RAW]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[HEDIS_LAB_QUEST_RAW](
	[DateOfService] [varchar](8) NULL,
	[AccessionNumber] [varchar](16) NULL,
	[RequisitionNumber] [varchar](16) NULL,
	[LabCode] [varchar](4) NULL,
	[DateCollected] [varchar](8) NULL,
	[PatientFirstName] [varchar](20) NULL,
	[PatientMiddleName] [varchar](20) NULL,
	[PatientLastName] [varchar](20) NULL,
	[Address1] [varchar](30) NULL,
	[Address2] [varchar](30) NULL,
	[City] [varchar](25) NULL,
	[State] [varchar](2) NULL,
	[ZipCode] [varchar](10) NULL,
	[Phone] [varchar](20) NULL,
	[DateOfBirth] [varchar](8) NULL,
	[PatientAge] [varchar](3) NULL,
	[Gender] [varchar](1) NULL,
	[SocialSecurityNumber] [varchar](10) NULL,
	[QuestBillingIdentifier] [varchar](10) NULL,
	[PolicyNumber] [varchar](25) NULL,
	[OrderingAccountNumber] [varchar](18) NULL,
	[OrderingAccountName] [varchar](60) NULL,
	[OrderingAccountAddr1] [varchar](40) NULL,
	[OrderingAccountAddr2] [varchar](40) NULL,
	[OrderingAccountCity] [varchar](25) NULL,
	[OrderingAccountState] [varchar](2) NULL,
	[OrderingAccountZipCode] [varchar](10) NULL,
	[OrderingAccountPhone] [varchar](20) NULL,
	[ReferringPhysician] [varchar](30) NULL,
	[UPIN] [varchar](6) NULL,
	[NPI] [varchar](10) NULL,
	[DiagnosisCode] [varchar](18) NULL,
	[LocalProfileCode] [varchar](18) NULL,
	[StandardProfileCode] [varchar](18) NULL,
	[ProfileName] [varchar](60) NULL,
	[LocalOrderCode] [varchar](18) NULL,
	[StandardOrderCode] [varchar](18) NULL,
	[OrderName] [varchar](60) NULL,
	[LOINCCode] [varchar](10) NULL,
	[LocalResultCode] [varchar](18) NULL,
	[ResultName] [varchar](60) NULL,
	[ResultValueNumeric] [varchar](13) NULL,
	[ResultValueLiteral] [varchar](225) NULL,
	[ResultsUnits] [varchar](20) NULL,
	[ReferenceRangeLow] [varchar](13) NULL,
	[ReferenceRangeHigh] [varchar](13) NULL,
	[ReferenceRangeAlpha] [varchar](20) NULL,
	[AbnormalFlag] [varchar](2) NULL,
	[CPTCode] [varchar](5) NULL,
	[ResultComments] [varchar](5000) NULL
) ON [PRIMARY]
END
GO
SET ANSI_PADDING OFF


/****** Object:  Table [dbo].[HEDIS_LAB_QUEST]    Script Date: 08/09/2010 10:36:38 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[HEDIS_LAB_QUEST]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[HEDIS_LAB_QUEST](
	[DateOfService] [datetime] NULL,
	[AccessionNumber] [varchar](16) NULL,
	[RequisitionNumber] [varchar](16) NULL,
	[LabCode] [varchar](4) NULL,
	[DateCollected] [datetime] NULL,
	[PatientFirstName] [varchar](20) NULL,
	[PatientMiddleName] [varchar](20) NULL,
	[PatientLastName] [varchar](20) NULL,
	[Address1] [varchar](30) NULL,
	[Address2] [varchar](30) NULL,
	[City] [varchar](25) NULL,
	[State] [varchar](2) NULL,
	[ZipCode] [varchar](10) NULL,
	[Phone] [varchar](20) NULL,
	[DateOfBirth] [datetime] NULL,
	[PatientAge] [varchar](3) NULL,
	[Gender] [varchar](1) NULL,
	[SocialSecurityNumber] [varchar](10) NULL,
	[QuestBillingIdentifier] [varchar](10) NULL,
	[PolicyNumber] [varchar](25) NULL,
	[OrderingAccountNumber] [varchar](18) NULL,
	[OrderingAccountName] [varchar](60) NULL,
	[OrderingAccountAddr1] [varchar](40) NULL,
	[OrderingAccountAddr2] [varchar](40) NULL,
	[OrderingAccountCity] [varchar](25) NULL,
	[OrderingAccountState] [varchar](2) NULL,
	[OrderingAccountZipCode] [varchar](10) NULL,
	[OrderingAccountPhone] [varchar](20) NULL,
	[ReferringPhysician] [varchar](30) NULL,
	[UPIN] [varchar](6) NULL,
	[NPI] [varchar](10) NULL,
	[DiagnosisCode] [varchar](18) NULL,
	[LocalProfileCode] [varchar](18) NULL,
	[StandardProfileCode] [varchar](18) NULL,
	[ProfileName] [varchar](60) NULL,
	[LocalOrderCode] [varchar](18) NULL,
	[StandardOrderCode] [varchar](18) NULL,
	[OrderName] [varchar](60) NULL,
	[LOINCCode] [varchar](10) NULL,
	[LocalResultCode] [varchar](18) NULL,
	[ResultName] [varchar](60) NULL,
	[ResultValueNumeric] [decimal](18,6) NULL,
	[ResultValueLiteral] [varchar](225) NULL,
	[ResultsUnits] [varchar](20) NULL,
	[ReferenceRangeLow] [decimal](18,6) NULL,
	[ReferenceRangeHigh] [decimal](18,6) NULL,
	[ReferenceRangeAlpha] [varchar](20) NULL,
	[AbnormalFlag] [varchar](2) NULL,
	[CPTCode] [varchar](5) NULL,
	[ResultComments] [varchar](5000) NULL,
	[LoadDate] [datetime] NULL
) ON [PRIMARY]
END
GO
SET ANSI_PADDING OFF

