USE AUX_STAGE
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- clean up old objects

DROP TABLE IF EXISTS bi.MillimanBMMedicaidPayerTypeXWalk
GO


DROP VIEW IF EXISTS bi.vwMillimanCohortMembers_OLD
GO

DROP VIEW IF EXISTS [bi].[vwMillimanCohortMemberWithCohortNames]
GO

DROP TABLE IF EXISTS bi.MillimanCohortMember
GO

DROP TABLE IF EXISTS bi.MillimanHCGInputMemberMonths
GO

DROP TABLE IF EXISTS bi.MillimanBenchmarkingCensusData
GO

DROP TABLE IF EXISTS bi.MillimanBenchmarkingInputStaging
GO

DROP TABLE IF EXISTS bi.MillimanCohort
GO

DROP TABLE IF EXISTS bi.MillimanHCGOutputMemberMonths
GO

DROP TABLE IF EXISTS bi.MillimanHCGOutputAdmits
GO

DROP TABLE IF EXISTS bi.MillimanHCGOutputClaims
GO

DROP TABLE IF EXISTS bi.MillimanHCGOutputPharmacy
GO

DROP TABLE IF EXISTS bi.MillimanHCGInputClaims
GO

DROP TABLE IF EXISTS bi.MillimanHCGInputPharmacy
GO

DROP TABLE IF EXISTS [bi].[MillimanAnalyticsAssociationClients]
GO

DROP TABLE IF EXISTS [bi].[MillimanAnalyticsStudentHealthGroups]
GO

DROP TABLE IF EXISTS bi.MillimanHCGInputMemberMonths
GO

DROP TABLE IF EXISTS bi.HCGGrouper_refMR_Tax_Spec_Xwalk

DROP PROCEDURE IF EXISTS bi.spMillimanBenchmarkingStageCensusData
GO

DROP PROCEDURE IF EXISTS bi.spMillimanGetCohortData
GO

DROP PROCEDURE IF EXISTS bi.spMillimanHCGExtractMemberMonths
GO

DROP PROCEDURE IF EXISTS bi.spMillimanHCGExtractClaims
GO

DROP PROCEDURE IF EXISTS bi.spMillimanHCGExtractRx
GO

DROP PROCEDURE IF EXISTS bi.spMillimanRunHcgAndBenchmarking
GO

-- create new tables

CREATE TABLE [bi].[HCGGrouper_refMR_Tax_Spec_Xwalk](
	[Taxonomy_Code] [varchar](255) NOT NULL,
	[Type] [varchar](255) NULL,
	[Classification] [varchar](255) NULL,
	[Specialization] [varchar](255) NULL,
	[Milliman_Specialty] [varchar](255) NULL,
	[Milliman_Specialty_Desc] [varchar](255) NULL,
 CONSTRAINT [PK_HCGGrouper_refMR_Tax_Spec_Xwalk] PRIMARY KEY CLUSTERED 
(
	[Taxonomy_Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanAnalyticsAssociationClients](
	[Name] [varchar](250) NOT NULL,
	[POLICY_NUM] [varchar](30) NOT NULL
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanAnalyticsStudentHealthGroups](
	[Name] [varchar](250) NOT NULL,
	[POLICY_NUM] [varchar](30) NOT NULL
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanBenchmarkingInputStaging](
	[UserDefField1] [varchar](100) NULL,
	[UserDefField2] [varchar](100) NULL,
	[UserDefField3] [varchar](100) NULL,
	[LOB] [varchar](50) NULL,
	[PayerType] [varchar](3) NULL,
	[BENCH_YM] [int] NULL,
	[ZIP3] [varchar](3) NULL,
	[GENDER] [varchar](1) NULL,
	[AGE] [varchar](3) NULL,
	[MM_UNITS] [int] NULL,
	[RX_UNITS] [int] NULL,
	[DN_UNITS] [int] NULL,
	[VS_UNITS] [int] NULL,
	[PROD_ID] [varchar](20) NULL,
	[PCP_COPAY] [money] NULL,
	[SPEC_COPAY] [money] NULL,
	[ER_COPAY] [money] NULL,
	[URGENT_COPAY] [money] NULL
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanCohort](
	[DateCreated] [datetime2](7) NOT NULL,
	[MillimanCohortID] [smallint] IDENTITY(1,1) NOT NULL,
	[Tier1] [char](6) NOT NULL,
	[Tier2] [varchar](30) NOT NULL,
	[Tier3] [char](2) NOT NULL,
	[Tier4] [varchar](20) NOT NULL,
	[Tier5] [varchar](20) NOT NULL,
	[Tier6] [varchar](30) NOT NULL,
	[Tier7] [char](3) NOT NULL,
	[Tier8] [varchar](30) NOT NULL,
	[Tier9] [varchar](20) NOT NULL,
 CONSTRAINT [PK_MillimanCohort] PRIMARY KEY CLUSTERED 
(
	[MillimanCohortID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [bi].[MillimanCohort] ADD  CONSTRAINT [DF_MillimanCohort_DateCreated]  DEFAULT (sysdatetime()) FOR [DateCreated]
GO



CREATE TABLE [bi].[MillimanCohortMember](
	[DateCreated] [datetime2](0) NOT NULL,
	[MEM_KEY] [int] NOT NULL,
	[YearMonth] [int] NOT NULL,
	[MillimanCohortID] [smallint] NOT NULL,
	[MillimanPayerType] [char](3) NOT NULL,
 CONSTRAINT [PK_MillimanCohortMember] PRIMARY KEY CLUSTERED 
(
	[MEM_KEY] ASC,
	[YearMonth] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [bi].[MillimanCohortMember] ADD  CONSTRAINT [DF_MillimanCohortMember_DateCreated]  DEFAULT (sysdatetime()) FOR [DateCreated]
GO



CREATE TABLE [bi].[MillimanBenchmarkingCensusData](
	[MillimanCohortID] [smallint] NOT NULL,
	[LOB] [varchar](10) NOT NULL,
	[PayerType] [varchar](3) NOT NULL,
	[BENCH_YM] [varchar](6) NOT NULL,
	[ZIP3] [varchar](3) NOT NULL,
	[GENDER] [varchar](1) NOT NULL,
	[AGE] [varchar](3) NOT NULL,
	[MM_UNITS] [int] NOT NULL,
	[RX_UNITS] [int] NULL,
	[DN_UNITS] [int] NULL,
	[VS_UNITS] [int] NULL,
	[PROD_ID] [varchar](20) NOT NULL,
	[LastDayYearMonth] [date] NOT NULL,
 CONSTRAINT [PK_MillimanBenchmarkingCensusData] PRIMARY KEY CLUSTERED 
(
	[MillimanCohortID] ASC,
	[LOB] ASC,
	[PayerType] ASC,
	[BENCH_YM] ASC,
	[ZIP3] ASC,
	[GENDER] ASC,
	[AGE] ASC,
	[PROD_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [bi].[MillimanBenchmarkingCensusData]  WITH CHECK ADD  CONSTRAINT [FK_MillimanBenchmarkingCensusData_MillimanCohort] FOREIGN KEY([MillimanCohortID])
REFERENCES [bi].[MillimanCohort] ([MillimanCohortID])
GO

ALTER TABLE [bi].[MillimanBenchmarkingCensusData] CHECK CONSTRAINT [FK_MillimanBenchmarkingCensusData_MillimanCohort]
GO



CREATE TABLE [bi].[MillimanHCGInputClaims](
	[SequenceNumber] [bigint] NOT NULL,
	[ClaimID] [varchar](60) NOT NULL,
	[LineNum] [varchar](3) NULL,
	[ContractID] [varchar](30) NOT NULL,
	[MemberID] [varchar](40) NOT NULL,
	[DOB] [date] NOT NULL,
	[Gender] [varchar](1) NOT NULL,
	[FromDate] [date] NOT NULL,
	[ToDate] [date] NOT NULL,
	[AdmitDate] [date] NULL,
	[DischDate] [date] NULL,
	[PaidDate] [date] NULL,
	[DRG] [varchar](3) NULL,
	[DRGVersion] [varchar](5) NULL,
	[RevCode] [varchar](4) NOT NULL,
	[HCPCS] [varchar](5) NOT NULL,
	[Modifier] [varchar](2) NOT NULL,
	[Modifier2] [varchar](2) NULL,
	[srcPOS] [varchar](10) NULL,
	[POS] [varchar](2) NOT NULL,
	[srcSpecialty] [varchar](30) NULL,
	[Specialty] [varchar](2) NULL,
	[EncounterFlag] [varchar](1) NULL,
	[ProviderID] [varchar](40) NOT NULL,
	[ProviderZIP] [varchar](5) NULL,
	[ProviderCounty] [varchar](5) NULL,
	[MedicareID] [varchar](40) NULL,
	[BillType] [varchar](3) NOT NULL,
	[AdmitSource] [varchar](3) NULL,
	[AdmitType] [varchar](1) NULL,
	[Billed] [float] NOT NULL,
	[Allowed] [float] NOT NULL,
	[Paid] [float] NULL,
	[COB] [float] NULL,
	[Copay] [float] NULL,
	[Coinsurance] [float] NULL,
	[Deductible] [float] NULL,
	[PatientPay] [float] NOT NULL,
	[Days] [int] NULL,
	[Units] [float] NOT NULL,
	[DischargeStatus] [varchar](2) NOT NULL,
	[ICDVersion] [varchar](2) NOT NULL,
	[AdmitDiag] [varchar](7) NULL,
	[ICDDiag1] [varchar](7) NOT NULL,
	[ICDDiag2] [varchar](7) NOT NULL,
	[ICDDiag3] [varchar](7) NOT NULL,
	[ICDDiag4] [varchar](7) NOT NULL,
	[ICDDiag5] [varchar](7) NOT NULL,
	[ICDDiag6] [varchar](7) NOT NULL,
	[ICDDiag7] [varchar](7) NOT NULL,
	[ICDDiag8] [varchar](7) NOT NULL,
	[ICDDiag9] [varchar](7) NOT NULL,
	[ICDDiag10] [varchar](7) NULL,
	[ICDDiag11] [varchar](7) NULL,
	[ICDDiag12] [varchar](7) NULL,
	[ICDDiag13] [varchar](7) NULL,
	[ICDDiag14] [varchar](7) NULL,
	[ICDDiag15] [varchar](7) NULL,
	[POA1] [varchar](1) NULL,
	[POA2] [varchar](1) NULL,
	[POA3] [varchar](1) NULL,
	[POA4] [varchar](1) NULL,
	[POA5] [varchar](1) NULL,
	[POA6] [varchar](1) NULL,
	[POA7] [varchar](1) NULL,
	[POA8] [varchar](1) NULL,
	[POA9] [varchar](1) NULL,
	[POA10] [varchar](1) NULL,
	[POA11] [varchar](1) NULL,
	[POA12] [varchar](1) NULL,
	[POA13] [varchar](1) NULL,
	[POA14] [varchar](1) NULL,
	[POA15] [varchar](1) NULL,
	[ICDProc1] [varchar](7) NOT NULL,
	[ICDProc2] [varchar](7) NOT NULL,
	[ICDProc3] [varchar](7) NOT NULL,
	[ICDProc4] [varchar](7) NOT NULL,
	[ICDProc5] [varchar](7) NOT NULL,
	[ICDProc6] [varchar](7) NOT NULL,
	[ICDProc7] [varchar](7) NULL,
	[ICDProc8] [varchar](7) NULL,
	[ICDProc9] [varchar](7) NULL,
	[ICDProc10] [varchar](7) NULL,
	[ICDProc11] [varchar](7) NULL,
	[ICDProc12] [varchar](7) NULL,
	[ICDProc13] [varchar](7) NULL,
	[ICDProc14] [varchar](7) NULL,
	[ICDProc15] [varchar](7) NULL,
	[RiskPool] [varchar](40) NULL,
	[OON] [varchar](1) NULL,
	[ClaimLineStatus] [char](1) NULL,
	[srcLOB] [varchar](10) NULL,
	[LOB] [varchar](3) NULL,
	[srcProduct] [varchar](40) NULL,
	[Product] [varchar](3) NULL,
	[GroupID] [varchar](40) NULL,
	[Zip] [varchar](5) NULL,
	[County] [varchar](5) NULL,
	[MemberStatus] [varchar](40) NULL,
	[UserDefPop1] [varchar](40) NULL,
	[UserDefPop2] [varchar](40) NULL,
	[UserDefPop3] [varchar](40) NULL,
	[UserDefNum1] [float] NULL,
	[UserDefNum2] [float] NULL,
	[UserDefNum3] [float] NULL,
 CONSTRAINT [PK_MillimanHCGInputClaims] PRIMARY KEY CLUSTERED 
(
	[SequenceNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanHCGInputMemberMonths](
	[MemberID] [varchar](40) NOT NULL,
	[MEM_KEY] [int] NOT NULL,
	[MedicareHIC] [varchar](40) NULL,
	[ContractID] [varchar](30) NOT NULL,
	[YearMo] [int] NOT NULL,
	[DepCode] [smallint] NOT NULL,
	[DOB] [date] NOT NULL,
	[BenchmarkingAge] [varchar](3) NOT NULL,
	[GrouperGender] [char](10) NOT NULL,
	[BenchmarkingGender] [char](1) NOT NULL,
	[srcLOB] [varchar](10) NULL,
	[GrouperLOB] [varchar](3) NOT NULL,
	[BenchmarkingLOB] [varchar](10) NULL,
	[srcProduct] [varchar](40) NULL,
	[Product] [varchar](3) NULL,
	[MillimanPayerType] [char](3) NULL,
	[GroupID] [varchar](40) NULL,
	[GrouperZip] [varchar](5) NULL,
	[BenchmarkingZip] [varchar](3) NOT NULL,
	[County] [varchar](5) NULL,
	[Industry] [varchar](6) NULL,
	[Medical] [bit] NOT NULL,
	[Dental] [bit] NOT NULL,
	[Rx] [bit] NOT NULL,
	[Vision] [bit] NOT NULL,
	[MedicalExposure] [decimal](4, 3) NOT NULL,
	[DentalExposure] [decimal](4, 3) NOT NULL,
	[RxExposure] [decimal](4, 3) NOT NULL,
	[VisionExposure] [decimal](4, 3) NOT NULL,
	[Capitation] [float] NULL,
	[Capitation1] [float] NULL,
	[Capitation2] [float] NULL,
	[Capitation3] [float] NULL,
	[Capitation4] [float] NULL,
	[Capitation5] [float] NULL,
	[Premium] [float] NULL,
	[PremiumMedical] [float] NULL,
	[PremiumDrug] [float] NULL,
	[PremiumVision] [float] NULL,
	[PremiumDental] [float] NULL,
	[Expense] [float] NULL,
	[Expense1] [float] NULL,
	[Expense2] [float] NULL,
	[Expense3] [float] NULL,
	[Expense4] [float] NULL,
	[Expense5] [float] NULL,
	[AgeSex] [float] NULL,
	[PCP] [varchar](40) NULL,
	[ManagedPopulation] [varchar](40) NULL,
	[RiskScore] [float] NULL,
	[MemberStatus] [varchar](40) NULL,
	[UserDefPop1] [varchar](40) NULL,
	[UserDefPop2] [varchar](40) NULL,
	[UserDefPop3] [varchar](40) NULL,
	[MillimanCohortID] [int] NULL,
	[ProductID] [varchar](20) NULL,
 CONSTRAINT [PK_MillimanHCGInputMemberMonths] PRIMARY KEY CLUSTERED 
(
	[MemberID] ASC,
	[YearMo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanHCGInputPharmacy](
	[SequenceNumber] [bigint] NOT NULL,
	[ClaimID] [varchar](60) NOT NULL,
	[ContractID] [varchar](30) NOT NULL,
	[MemberID] [varchar](40) NOT NULL,
	[DOB] [date] NULL,
	[Gender] [varchar](1) NULL,
	[FromDate] [date] NOT NULL,
	[PaidDate] [date] NULL,
	[NDC] [varchar](11) NOT NULL,
	[EncounterFlag] [varchar](1) NULL,
	[MedicalCovered] [varchar](1) NOT NULL,
	[ProviderID] [varchar](40) NULL,
	[ProviderZIP] [varchar](5) NULL,
	[ProviderCounty] [varchar](5) NULL,
	[MailOrder] [varchar](1) NULL,
	[IngredientCost] [float] NULL,
	[DispensingFee] [float] NULL,
	[Billed] [float] NULL,
	[Allowed] [float] NOT NULL,
	[Paid] [float] NULL,
	[COB] [float] NULL,
	[Copay] [float] NULL,
	[Coinsurance] [float] NULL,
	[Deductible] [float] NULL,
	[PatientPay] [float] NOT NULL,
	[Units] [float] NOT NULL,
	[DaysSupply] [int] NULL,
	[QuantityDispensed] [float] NULL,
	[RiskPool] [varchar](40) NULL,
	[OON] [varchar](1) NULL,
	[ClaimLineStatus] [char](1) NOT NULL,
	[srcLOB] [varchar](10) NULL,
	[LOB] [varchar](3) NULL,
	[srcProduct] [varchar](40) NULL,
	[Product] [varchar](3) NULL,
	[GroupID] [varchar](40) NULL,
	[Zip] [varchar](5) NULL,
	[County] [varchar](5) NULL,
	[MemberStatus] [varchar](40) NULL,
	[UserDefPop1] [varchar](40) NULL,
	[UserDefPop2] [varchar](40) NULL,
	[UserDefPop3] [varchar](40) NULL,
	[UserDefNum1] [float] NULL,
	[UserDefNum2] [float] NULL,
	[UserDefNum3] [float] NULL,
 CONSTRAINT [PK_MillimanHCGInputPharmacy] PRIMARY KEY CLUSTERED 
(
	[SequenceNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanHCGOutputAdmits](
	[CaseAdmitID] [varchar](69) NULL,
	[ContractID] [varchar](30) NULL,
	[MemberID] [varchar](40) NULL,
	[ProviderID] [varchar](40) NULL,
	[AdmitDate] [date] NULL,
	[DischargeDate] [date] NULL,
	[LOS] [decimal](9, 2) NULL,
	[ICDVersion] [char](2) NULL,
	[AdmitDiag] [varchar](7) NULL,
	[ICDDiag1] [varchar](7) NULL,
	[ICDDiag2] [varchar](7) NULL,
	[ICDDiag3] [varchar](7) NULL,
	[ICDDiag4] [varchar](7) NULL,
	[ICDDiag5] [varchar](7) NULL,
	[ICDDiag6] [varchar](7) NULL,
	[ICDDiag7] [varchar](7) NULL,
	[ICDDiag8] [varchar](7) NULL,
	[ICDDiag9] [varchar](7) NULL,
	[ICDDiag10] [varchar](7) NULL,
	[ICDDiag11] [varchar](7) NULL,
	[ICDDiag12] [varchar](7) NULL,
	[ICDDiag13] [varchar](7) NULL,
	[ICDDiag14] [varchar](7) NULL,
	[ICDDiag15] [varchar](7) NULL,
	[ICDDiag16] [varchar](7) NULL,
	[ICDDiag17] [varchar](7) NULL,
	[ICDDiag18] [varchar](7) NULL,
	[ICDDiag19] [varchar](7) NULL,
	[ICDDiag20] [varchar](7) NULL,
	[ICDDiag21] [varchar](7) NULL,
	[ICDDiag22] [varchar](7) NULL,
	[ICDDiag23] [varchar](7) NULL,
	[ICDDiag24] [varchar](7) NULL,
	[ICDDiag25] [varchar](7) NULL,
	[ICDDiag26] [varchar](7) NULL,
	[ICDDiag27] [varchar](7) NULL,
	[ICDDiag28] [varchar](7) NULL,
	[ICDDiag29] [varchar](7) NULL,
	[ICDDiag30] [varchar](7) NULL,
	[POA1] [char](1) NULL,
	[POA2] [char](1) NULL,
	[POA3] [char](1) NULL,
	[POA4] [char](1) NULL,
	[POA5] [char](1) NULL,
	[POA6] [char](1) NULL,
	[POA7] [char](1) NULL,
	[POA8] [char](1) NULL,
	[POA9] [char](1) NULL,
	[POA10] [char](1) NULL,
	[POA11] [char](1) NULL,
	[POA12] [char](1) NULL,
	[POA13] [char](1) NULL,
	[POA14] [char](1) NULL,
	[POA15] [char](1) NULL,
	[POA16] [char](1) NULL,
	[POA17] [char](1) NULL,
	[POA18] [char](1) NULL,
	[POA19] [char](1) NULL,
	[POA20] [char](1) NULL,
	[POA21] [char](1) NULL,
	[POA22] [char](1) NULL,
	[POA23] [char](1) NULL,
	[POA24] [char](1) NULL,
	[POA25] [char](1) NULL,
	[POA26] [char](1) NULL,
	[POA27] [char](1) NULL,
	[POA28] [char](1) NULL,
	[POA29] [char](1) NULL,
	[POA30] [char](1) NULL,
	[ICDProc1] [varchar](7) NULL,
	[ICDProc2] [varchar](7) NULL,
	[ICDProc3] [varchar](7) NULL,
	[ICDProc4] [varchar](7) NULL,
	[ICDProc5] [varchar](7) NULL,
	[ICDProc6] [varchar](7) NULL,
	[ICDProc7] [varchar](7) NULL,
	[ICDProc8] [varchar](7) NULL,
	[ICDProc9] [varchar](7) NULL,
	[ICDProc10] [varchar](7) NULL,
	[ICDProc11] [varchar](7) NULL,
	[ICDProc12] [varchar](7) NULL,
	[ICDProc13] [varchar](7) NULL,
	[ICDProc14] [varchar](7) NULL,
	[ICDProc15] [varchar](7) NULL,
	[ICDProc16] [varchar](7) NULL,
	[ICDProc17] [varchar](7) NULL,
	[ICDProc18] [varchar](7) NULL,
	[ICDProc19] [varchar](7) NULL,
	[ICDProc20] [varchar](7) NULL,
	[ICDProc21] [varchar](7) NULL,
	[ICDProc22] [varchar](7) NULL,
	[ICDProc23] [varchar](7) NULL,
	[ICDProc24] [varchar](7) NULL,
	[ICDProc25] [varchar](7) NULL,
	[ICDProc26] [varchar](7) NULL,
	[ICDProc27] [varchar](7) NULL,
	[ICDProc28] [varchar](7) NULL,
	[ICDProc29] [varchar](7) NULL,
	[ICDProc30] [varchar](7) NULL,
	[DischargeStatus] [char](2) NULL,
	[AdmitSource] [char](3) NULL,
	[AdmitType] [char](1) NULL,
	[DOB] [date] NULL,
	[Gender] [char](1) NULL,
	[MR_Billed] [money] NULL,
	[MR_Allowed] [money] NULL,
	[MR_PatientPay] [money] NULL,
	[COB] [money] NULL,
	[MR_Paid] [money] NULL,
	[MS_DRG] [char](3) NULL,
	[MDC] [char](3) NULL,
	[CMS_ErrorCode] [char](2) NULL,
	[YearMo] [int] NULL,
	[MR_Line_Case] [char](4) NULL,
	[MR_Units_Days] [decimal](19, 6) NULL,
	[Days_MatchBasis] [char](2) NULL,
	[Days_ICU] [smallint] NULL,
	[Days_CCU] [smallint] NULL,
	[Days_INTICU] [smallint] NULL,
	[Days_INTCCU] [smallint] NULL,
	[Days_REHAB] [smallint] NULL,
	[Days_NUR1] [smallint] NULL,
	[Days_NUR2] [smallint] NULL,
	[Days_NUR3] [smallint] NULL,
	[Days_NUR4] [smallint] NULL,
	[Days_NURX] [smallint] NULL,
	[Days_PSYCH] [smallint] NULL,
	[Days_DETOX] [smallint] NULL,
	[Days_BHALT] [smallint] NULL,
	[Days_OTH] [smallint] NULL,
	[Days_ALL] [smallint] NULL,
	[Days_XXX] [smallint] NULL,
	[Days_BAD] [smallint] NULL,
	[TELE_Flag] [bit] NULL,
	[ER_Flag] [bit] NULL,
	[Observation_Flag] [bit] NULL,
	[ClaimCount] [smallint] NULL,
	[LOB] [char](3) NULL,
	[Product] [char](3) NULL,
	[GroupID] [varchar](40) NULL,
	[Zip] [char](5) NULL,
	[County] [char](5) NULL,
	[State] [char](2) NULL,
	[MSA] [char](5) NULL,
	[ExclusionCode] [char](2) NULL,
	[PartialYearGroup] [bit] NULL,
	[HCGIndicator] [char](1) NULL,
	[MemberAgeBand] [char](5) NULL,
	[ContractAgeBand] [char](5) NULL,
	[HCGAgeBand] [char](5) NULL,
	[DemographicGroup] [varchar](11) NULL,
	[EligAnchorFlagHWR] [bit] NULL,
	[EligAnchorFlagIPF] [bit] NULL,
	[AnchorAdmitFlag] [bit] NULL,
	[ReadmitFlag] [bit] NULL,
	[ReadmitID] [varchar](69) NULL,
	[AnchorAdmitID] [varchar](69) NULL
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanHCGOutputClaims](
	[SequenceNumber] [bigint] NOT NULL,
	[ClaimID] [varchar](60) NULL,
	[LineNum] [char](3) NULL,
	[ContractID] [varchar](30) NULL,
	[MemberID] [varchar](40) NULL,
	[DOB] [date] NULL,
	[Gender] [char](1) NULL,
	[FromDate] [date] NULL,
	[ToDate] [date] NULL,
	[AdmitDate] [date] NULL,
	[DischDate] [date] NULL,
	[PaidDate] [date] NULL,
	[DRG] [char](3) NULL,
	[DRGVersion] [char](5) NULL,
	[RevCode] [char](4) NULL,
	[HCPCS] [char](5) NULL,
	[Modifier] [char](2) NULL,
	[Modifier2] [char](2) NULL,
	[srcPOS] [varchar](10) NULL,
	[POS] [char](2) NULL,
	[srcSpecialty] [varchar](30) NULL,
	[Specialty] [char](2) NULL,
	[EncounterFlag] [char](1) NULL,
	[ProviderID] [varchar](40) NULL,
	[ProviderZIP] [char](5) NULL,
	[ProviderCounty] [char](5) NULL,
	[MedicareID] [varchar](40) NULL,
	[BillType] [char](3) NULL,
	[AdmitSource] [char](3) NULL,
	[AdmitType] [char](1) NULL,
	[Billed] [money] NULL,
	[Allowed] [money] NULL,
	[Paid] [money] NULL,
	[COB] [money] NULL,
	[Copay] [money] NULL,
	[Coinsurance] [money] NULL,
	[Deductible] [money] NULL,
	[PatientPay] [money] NULL,
	[Days] [int] NULL,
	[Units] [decimal](19, 6) NULL,
	[DischargeStatus] [char](2) NULL,
	[ICDVersion] [char](2) NULL,
	[AdmitDiag] [varchar](7) NULL,
	[ICDDiag1] [varchar](7) NULL,
	[ICDDiag2] [varchar](7) NULL,
	[ICDDiag3] [varchar](7) NULL,
	[ICDDiag4] [varchar](7) NULL,
	[ICDDiag5] [varchar](7) NULL,
	[ICDDiag6] [varchar](7) NULL,
	[ICDDiag7] [varchar](7) NULL,
	[ICDDiag8] [varchar](7) NULL,
	[ICDDiag9] [varchar](7) NULL,
	[ICDDiag10] [varchar](7) NULL,
	[ICDDiag11] [varchar](7) NULL,
	[ICDDiag12] [varchar](7) NULL,
	[ICDDiag13] [varchar](7) NULL,
	[ICDDiag14] [varchar](7) NULL,
	[ICDDiag15] [varchar](7) NULL,
	[POA1] [char](1) NULL,
	[POA2] [char](1) NULL,
	[POA3] [char](1) NULL,
	[POA4] [char](1) NULL,
	[POA5] [char](1) NULL,
	[POA6] [char](1) NULL,
	[POA7] [char](1) NULL,
	[POA8] [char](1) NULL,
	[POA9] [char](1) NULL,
	[POA10] [char](1) NULL,
	[POA11] [char](1) NULL,
	[POA12] [char](1) NULL,
	[POA13] [char](1) NULL,
	[POA14] [char](1) NULL,
	[POA15] [char](1) NULL,
	[ICDProc1] [varchar](7) NULL,
	[ICDProc2] [varchar](7) NULL,
	[ICDProc3] [varchar](7) NULL,
	[ICDProc4] [varchar](7) NULL,
	[ICDProc5] [varchar](7) NULL,
	[ICDProc6] [varchar](7) NULL,
	[ICDProc7] [varchar](7) NULL,
	[ICDProc8] [varchar](7) NULL,
	[ICDProc9] [varchar](7) NULL,
	[ICDProc10] [varchar](7) NULL,
	[ICDProc11] [varchar](7) NULL,
	[ICDProc12] [varchar](7) NULL,
	[ICDProc13] [varchar](7) NULL,
	[ICDProc14] [varchar](7) NULL,
	[ICDProc15] [varchar](7) NULL,
	[RiskPool] [varchar](40) NULL,
	[OON] [char](1) NULL,
	[ClaimLineStatus] [char](1) NULL,
	[srcLOB] [varchar](10) NULL,
	[LOB] [char](3) NULL,
	[srcProduct] [varchar](40) NULL,
	[Product] [char](3) NULL,
	[GroupID] [varchar](40) NULL,
	[Zip] [char](5) NULL,
	[County] [char](5) NULL,
	[MemberStatus] [varchar](40) NULL,
	[UserDefPop1] [varchar](40) NULL,
	[UserDefPop2] [varchar](40) NULL,
	[UserDefPop3] [varchar](40) NULL,
	[UserDefNum1] [decimal](19, 6) NULL,
	[UserDefNum2] [decimal](19, 6) NULL,
	[UserDefNum3] [decimal](19, 6) NULL,
	[YearMo] [int] NULL,
	[PaidMo] [int] NULL,
	[State] [char](2) NULL,
	[MSA] [char](5) NULL,
	[ExclusionCode] [char](2) NULL,
	[PartialYearGroup] [bit] NULL,
	[MedicareCovered] [bit] NULL,
	[HCGIndicator] [char](1) NULL,
	[MemberAgeBand] [char](5) NULL,
	[ContractAgeBand] [char](5) NULL,
	[HCGAgeBand] [char](5) NULL,
	[DemographicGroup] [varchar](11) NULL,
	[Industry] [varchar](6) NULL,
	[PCP] [varchar](40) NULL,
	[ManagedPopulation] [varchar](40) NULL,
	[MS_DRG] [char](3) NULL,
	[CMS_ErrorCode] [char](2) NULL,
	[CaseAdmitID] [varchar](69) NULL,
	[MR_Line] [char](4) NULL,
	[MR_Line_Det] [varchar](7) NULL,
	[MR_Line_Case] [char](4) NULL,
	[PBP_Line] [char](5) NULL,
	[MA_Line] [char](2) NULL,
	[MA_Line_Det] [char](4) NULL,
	[Spec_Type] [char](4) NULL,
	[Facility_Case_ID] [varchar](69) NULL,
	[MR_Cases_Admits] [smallint] NULL,
	[MR_Units_Days] [decimal](19, 6) NULL,
	[MR_Procs] [smallint] NULL,
	[MR_Cases_Admits_PatientPay] [smallint] NULL,
	[MR_Units_Days_PatientPay] [decimal](19, 6) NULL,
	[MR_Procs_PatientPay] [smallint] NULL,
	[MR_Billed] [money] NULL,
	[MR_Allowed] [money] NULL,
	[MR_Paid] [money] NULL,
	[MR_Copay] [money] NULL,
	[MR_Coinsurance] [money] NULL,
	[MR_Deductible] [money] NULL,
	[MR_PatientPay] [money] NULL,
	[PBP_Cases_Admits] [smallint] NULL,
	[PBP_Cases_Admits_PatientPay] [smallint] NULL
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanHCGOutputMemberMonths](
	[MemberID] [varchar](40) NULL,
	[MedicareHIC] [varchar](40) NULL,
	[ContractID] [varchar](30) NULL,
	[YearMo] [int] NULL,
	[DepCode] [smallint] NULL,
	[DOB] [date] NULL,
	[Gender] [char](10) NULL,
	[srcLOB] [varchar](10) NULL,
	[LOB] [char](3) NULL,
	[srcProduct] [varchar](40) NULL,
	[Product] [char](10) NULL,
	[GroupID] [varchar](40) NULL,
	[Zip] [char](5) NULL,
	[County] [char](5) NULL,
	[Industry] [varchar](6) NULL,
	[Medical] [smallint] NULL,
	[Dental] [smallint] NULL,
	[Rx] [smallint] NULL,
	[Vision] [smallint] NULL,
	[Capitation] [money] NULL,
	[Capitation1] [money] NULL,
	[Capitation2] [money] NULL,
	[Capitation3] [money] NULL,
	[Capitation4] [money] NULL,
	[Capitation5] [money] NULL,
	[Premium] [money] NULL,
	[PremiumMedical] [money] NULL,
	[PremiumDrug] [money] NULL,
	[PremiumVision] [money] NULL,
	[PremiumDental] [money] NULL,
	[Expense] [money] NULL,
	[Expense1] [money] NULL,
	[Expense2] [money] NULL,
	[Expense3] [money] NULL,
	[Expense4] [money] NULL,
	[Expense5] [money] NULL,
	[AgeSex] [decimal](19, 6) NULL,
	[PCP] [varchar](40) NULL,
	[ManagedPopulation] [varchar](40) NULL,
	[RiskScore] [decimal](18, 6) NULL,
	[MemberStatus] [varchar](40) NULL,
	[UserDefPop1] [varchar](40) NULL,
	[UserDefPop2] [varchar](40) NULL,
	[UserDefPop3] [varchar](40) NULL,
	[State] [char](2) NULL,
	[MSA] [char](5) NULL,
	[ExclusionCode] [char](2) NULL,
	[PartialYearGroup] [bit] NULL,
	[HCGIndicator] [char](1) NULL,
	[MemberAgeBand] [char](5) NULL,
	[ContractAgeBand] [char](5) NULL,
	[HCGAgeBand] [char](5) NULL,
	[DemographicGroup] [varchar](11) NULL
) ON [PRIMARY]
GO



CREATE TABLE [bi].[MillimanHCGOutputPharmacy](
	[SequenceNumber] [bigint] NOT NULL,
	[ClaimID] [varchar](60) NULL,
	[ContractID] [varchar](30) NULL,
	[MemberID] [varchar](40) NULL,
	[DOB] [date] NULL,
	[Gender] [char](1) NULL,
	[FromDate] [date] NULL,
	[PaidDate] [date] NULL,
	[NDC] [varchar](11) NULL,
	[EncounterFlag] [char](1) NULL,
	[MedicalCovered] [char](1) NULL,
	[ProviderID] [varchar](40) NULL,
	[ProviderZIP] [char](5) NULL,
	[ProviderCounty] [char](5) NULL,
	[MailOrder] [char](1) NULL,
	[IngredientCost] [money] NULL,
	[DispensingFee] [money] NULL,
	[Billed] [money] NULL,
	[Allowed] [money] NULL,
	[Paid] [money] NULL,
	[COB] [money] NULL,
	[Copay] [money] NULL,
	[Coinsurance] [money] NULL,
	[Deductible] [money] NULL,
	[PatientPay] [money] NULL,
	[Units] [decimal](19, 6) NULL,
	[DaysSupply] [int] NULL,
	[QuantityDispensed] [decimal](19, 6) NULL,
	[RiskPool] [varchar](40) NULL,
	[OON] [char](1) NULL,
	[ClaimLineStatus] [char](1) NULL,
	[srcLOB] [varchar](10) NULL,
	[LOB] [char](3) NULL,
	[srcProduct] [varchar](40) NULL,
	[Product] [char](3) NULL,
	[GroupID] [varchar](40) NULL,
	[Zip] [char](5) NULL,
	[County] [char](5) NULL,
	[MemberStatus] [varchar](40) NULL,
	[UserDefPop1] [varchar](40) NULL,
	[UserDefPop2] [varchar](40) NULL,
	[UserDefPop3] [varchar](40) NULL,
	[UserDefNum1] [decimal](19, 6) NULL,
	[UserDefNum2] [decimal](19, 6) NULL,
	[UserDefNum3] [decimal](19, 6) NULL,
	[YearMo] [int] NULL,
	[PaidMo] [int] NULL,
	[State] [char](2) NULL,
	[MSA] [char](5) NULL,
	[ExclusionCode] [char](2) NULL,
	[PartialYearGroup] [bit] NULL,
	[MedicareCovered] [bit] NULL,
	[HCGIndicator] [char](1) NULL,
	[MemberAgeBand] [char](5) NULL,
	[ContractAgeBand] [char](5) NULL,
	[HCGAgeBand] [char](5) NULL,
	[DemographicGroup] [varchar](11) NULL,
	[Industry] [varchar](6) NULL,
	[PCP] [varchar](40) NULL,
	[ManagedPopulation] [varchar](40) NULL,
	[CaseAdmitID] [varchar](69) NULL,
	[MR_Line] [char](4) NULL,
	[MR_LINE_DET] [varchar](7) NULL,
	[MR_Line_Case] [char](4) NULL,
	[PBP_Line] [char](5) NULL,
	[MA_Line] [char](2) NULL,
	[MA_Line_Det] [char](4) NULL,
	[MR_Units_Days] [decimal](19, 6) NULL,
	[MR_Procs] [smallint] NULL,
	[MR_Units_Days_PatientPay] [decimal](19, 6) NULL,
	[MR_Procs_PatientPay] [smallint] NULL,
	[MR_Billed] [money] NULL,
	[MR_Allowed] [money] NULL,
	[MR_Paid] [money] NULL,
	[MR_Copay] [money] NULL,
	[MR_Coinsurance] [money] NULL,
	[MR_Deductible] [money] NULL,
	[MR_PatientPay] [money] NULL
) ON [PRIMARY]
GO

ALTER TABLE [bi].[MillimanHCGOutputPharmacy] ADD  CONSTRAINT [DF__outPharma__Copay__2EA5EC27]  DEFAULT ((0)) FOR [Copay]
GO

ALTER TABLE [bi].[MillimanHCGOutputPharmacy] ADD  CONSTRAINT [DF__outPharma__Coins__2F9A1060]  DEFAULT ((0)) FOR [Coinsurance]
GO

ALTER TABLE [bi].[MillimanHCGOutputPharmacy] ADD  CONSTRAINT [DF__outPharma__Deduc__308E3499]  DEFAULT ((0)) FOR [Deductible]
GO



CREATE VIEW [bi].[vwMillimanCohortMemberWithCohortNames] AS
(
	SELECT
		 MCM.MEM_KEY
		,MCM.YearMonth
		,MC.Tier1
		,MC.Tier2
		,MC.Tier3
		,MC.Tier4
		,MC.Tier5
		,MC.Tier6
		,MC.Tier7
		,MC.Tier8
		,MC.Tier9
	FROM bi.MillimanCohortMember MCM
		INNER JOIN bi.MillimanCohort MC
			ON MCM.MillimanCohortID = MC.MillimanCohortID
)
GO




-- =============================================
-- Author:		Bill Vernon
-- Create date: 12/17/2018
-- Description:	Populate Milliman benchmarking staging table with data sourced from the HCG member months data.
-- =============================================
CREATE PROCEDURE [bi].[spMillimanBenchmarkingStageCensusData]
AS
BEGIN

	SET NOCOUNT ON;

	TRUNCATE TABLE bi.MillimanBenchmarkingCensusData

	;WITH CTE1 AS
	(
		SELECT 
			 MillimanCohortID
			,BenchmarkingLOB
			,MillimanPayerType
			,YearMo
			,BenchmarkingZip
			,BenchmarkingGender
			,BenchmarkingAge
			 -- per Jason, just round these values to get an integer from them. Rounding also turns out to be the most
			 -- accurate method when aggregating values where the sum ends up less than 0 when compared to the sum of the 
			 -- actual exposures
			,CAST(ROUND(SUM(MedicalExposure), 0) AS INT) AS MM_UNITS
			-- need to figure out how to handle flattening corresponding rx, dental, and vision 
			,ProductID
			,EOMONTH(DATEFROMPARTS(YearMo / 100, YearMo % 100, 1)) AS LastDayYearMonth
		FROM bi.MillimanHCGInputMemberMonths
		WHERE
			MillimanCohortID IS NOT NULL
			AND Product IN ('HMO', 'PPO')
		GROUP BY 
			 MillimanCohortID
			,BenchmarkingLOB
			,MillimanPayerType
			,YearMo
			,BenchmarkingZip
			,BenchmarkingGender
			,BenchmarkingAge
			,ProductID
	)

	INSERT INTO bi.MillimanBenchmarkingCensusData
	(
		 [MillimanCohortID]
		,[LOB]
		,[PayerType]
		,[BENCH_YM]
		,[ZIP3]
		,[GENDER]
		,[AGE]
		,[MM_UNITS]
		,[PROD_ID]
		,[LastDayYearMonth]
	)
	SELECT 
		 MillimanCohortID
		,BenchmarkingLOB
		,MillimanPayerType
		,YearMo
		,BenchmarkingZip
		,BenchmarkingGender
		,BenchmarkingAge
		,MM_UNITS
		,ProductID
		,LastDayYearMonth
	FROM CTE1
	WHERE
		MM_UNITS > 0

END
GO


-- =============================================
-- Author:		Bill Vernon
-- Create date: 12/14/2018
-- Description:	Populate the Milliman cohort tables
-- =============================================
CREATE PROCEDURE [bi].[spMillimanGetCohortData]
	@StartYearMonth INT,
	@EndYearMonth INT,
	@CountingMethod VARCHAR(20) -- EXPOSURE or ENDOFMONTH.  
								-- Using EXPOSURE will include members with any eligibility in a month.  
								-- ENDOFMONTH will only calculate members who had eligibility at the end of the month.
								-- tMER uses end of month eligibility to do member counts so using ENDOFMONTH is useful for validation against tMER
AS
BEGIN

	SET NOCOUNT ON;

    IF @StartYearMonth > @EndYearMonth
		THROW 50000, '@StartYearMonth must be less than @EndYearMonth', 1

	IF EXISTS
	(
		SELECT 1
		FROM bi.MillimanAnalyticsAssociationClients A
			INNER JOIN bi.MillimanAnalyticsStudentHealthGroups B
				ON A.POLICY_NUM = B.POLICY_NUM
	)
	THROW 50000, 'There is a group that is classified as both an association and a student health plan', 1

	DROP TABLE IF EXISTS #MMF
	DROP TABLE IF EXISTS #Tier1
	DROP TABLE IF EXISTS #Tier2
	DROP TABLE IF EXISTS #Tier3
	DROP TABLE IF EXISTS #Tier4
	DROP TABLE IF EXISTS #Tier5
	DROP TABLE IF EXISTS #Tier6
	DROP TABLE IF EXISTS #Tier7
	DROP TABLE IF EXISTS #Tier8
	DROP TABLE IF EXISTS #Tier9
	DROP TABLE IF EXISTS #WithMillimanPayerTypes
	DROP TABLE IF EXISTS #temp

	SELECT
		YEAR_MONTH_DT_KEY,
		MEM_KEY,
		YEAR_MONTH,
		HIOS_KEY,
		MEM_CNT AS EXPOSURE,
		PROD_KEY,
		BUS_SEG_KEY,
		GRP_SUBGRP_KEY,
		CLASS_KEY,
		PLAN_KEY,
		MEDICAID_KEY
	INTO #MMF
	FROM HPXR.dbo.vwMEMBER_MONTH_FACT
	WHERE
		YEAR_MONTH BETWEEN @StartYearMonth AND @EndYearMonth
		AND 
		(
			-- exposure method will select all records and pick the correct record later if there are multiple records for a member
			@CountingMethod = 'EXPOSURE'
			-- if end of month, then pick only records where there was eligibility at the end of the month
			OR (@CountingMethod = 'ENDOFMONTH' AND YEAR_MONTH_DT_KEY BETWEEN MONTH_EFF_DT_KEY AND MONTH_TERM_DT_KEY)
		)

	SELECT
		*,
		YEAR_MONTH AS Tier1
	INTO #Tier1
	FROM #MMF

	DROP TABLE IF EXISTS #MMF

	SELECT
		A.Tier1,
		CASE
			WHEN BSD.BUS_SEG_1 IN ('Commercial', 'Medicare', 'Medicaid') THEN BSD.BUS_SEG_1
		END AS Tier2,
		BSD.BUS_SEG_1,
		BSD.BUS_SEG_2,
		BSD.BUS_SEG_3,
		BSD.BUS_SEG_4,
		A.YEAR_MONTH,
		A.YEAR_MONTH_DT_KEY,
		A.HIOS_KEY,
		A.MEM_KEY,
		A.EXPOSURE,
		A.MEDICAID_KEY,
		A.PLAN_KEY,
		A.PROD_KEY,
		A.CLASS_KEY,
		A.GRP_SUBGRP_KEY
	INTO #Tier2
	FROM #Tier1 A
		INNER JOIN HPXR.dbo.vwBUS_SEG_DIM BSD
			ON A.BUS_SEG_KEY = BSD.BUS_SEG_KEY
	WHERE 
		BSD.BUS_SEG_1 <> 'Cover All Kids'
		AND BSD.BUS_SEG_4 <> 'Medicare Supplement'
		AND A.Tier1 IS NOT NULL

	DROP TABLE #Tier1

	SELECT
		A.Tier1,
		A.Tier2,
		CASE
			WHEN GSD.AREA_CD IN ('OR', 'WA', 'ID', 'MT') THEN GSD.AREA_CD 
			ELSE 'Other'
		END AS Tier3,
		GSD.GRP_ID,
		A.BUS_SEG_1,
		A.BUS_SEG_2,
		A.BUS_SEG_3,
		A.BUS_SEG_4,
		A.YEAR_MONTH,
		A.YEAR_MONTH_DT_KEY,
		A.HIOS_KEY,
		A.MEM_KEY,
		A.EXPOSURE,
		A.MEDICAID_KEY,
		A.PLAN_KEY,
		A.PROD_KEY,
		A.CLASS_KEY,
		GSD.POLICY_NUM
	INTO #Tier3
	FROM #Tier2 A
		INNER JOIN HPXR.dbo.vwGROUP_SUBGRP_DIM GSD
			ON A.GRP_SUBGRP_KEY = GSD.GRP_SUBGRP_KEY
	
	WHERE 
		-- hard code this exclusion, GSD.POLICY_NUM <> '2021193', per Patrick.  It's the PacificSource Contraceptive benefit
		GSD.POLICY_NUM <> '2021193'
		-- exclude employee group
		--GSD.GRP_ID  <> 'G0020040'
		AND Tier2 IS NOT NULL

	DROP TABLE #Tier2

	SELECT 
		A.Tier1,
		A.Tier2,
		A.Tier3,
		CASE Tier2
			WHEN 'Commercial' THEN
				CASE 
					WHEN BUS_SEG_2 = 'Self Funded' THEN 'Self-Insured (ASO)'
					WHEN BUS_SEG_3 IN ('Individual', 'Small Group', 'Large Group') THEN BUS_SEG_3
					WHEN BUS_SEG_3 = 'Association' THEN 'Large Group'
				END
			WHEN 'Medicaid' THEN 
					CASE BUS_SEG_4
						WHEN 'Medicaid - Central Oregon' THEN 'Central Oregon CCO'
						WHEN 'Medicaid - Gorge' THEN 'Gorge CCO'
					END
			WHEN 'Medicare' THEN 'Contract ID: ' + CLASS.CLASS_ID
			ELSE 'Other'
		END AS Tier4,
		CLASS.CLASS_ID,
		A.YEAR_MONTH_DT_KEY,
		A.GRP_ID,
		A.BUS_SEG_4,
		A.HIOS_KEY,
		A.MEM_KEY,
		A.YEAR_MONTH,
		A.EXPOSURE,
		A.BUS_SEG_1,
		A.MEDICAID_KEY,
		A.PLAN_KEY,
		A.PROD_KEY,
		A.POLICY_NUM
	INTO #Tier4
	FROM #Tier3 A
		INNER JOIN HPXR.dbo.vwCLASS_DIM CLASS
			ON A.CLASS_KEY = CLASS.CLASS_KEY
	WHERE Tier3 IS NOT NULL

	DROP TABLE #Tier3

	SELECT
		A.Tier1,
		A.Tier2,
		A.Tier3,
		A.Tier4,
		CASE Tier2
			WHEN 'Medicare' THEN 'NA'
			WHEN 'Medicaid' THEN
				-- break out by child/adult by age at end of the month
				CASE 
					WHEN (A.YEAR_MONTH_DT_KEY - CAST(CONVERT(CHAR(8), MEM.BIRTH_DT, 112) AS INT)) / 10000 < 18 THEN 'Pediatric'
					ELSE 'Adult'
				END
			WHEN 'Commercial' THEN
				CASE Tier4
					WHEN 'Individual' THEN
						CASE 
							WHEN BUS_SEG_4 = 'Individual - Exchange' THEN 'Exchange'
							ELSE 'Non-Exchange'
						END
					WHEN 'Small Group' THEN
						CASE 
							WHEN BUS_SEG_4 = 'Small Group - Exchange' THEN 'Exchange'
							ELSE 'Non-Exchange'
						END
					WHEN 'Large Group' THEN 'NA'
					WHEN 'Self-Insured (ASO)' THEN
						CASE BUS_SEG_4
							WHEN 'Self Funded - PSA' THEN 'Options'
							WHEN 'Self Funded - PSHP' THEN 'Single Source'
							WHEN 'Student Health Plan' THEN 'Single Source' -- added 1/14/2019 - 5:00 
						END
				END
		END AS Tier5,
		A.HIOS_KEY,
		A.BUS_SEG_4,
		A.GRP_ID,
		A.MEM_KEY,
		A.YEAR_MONTH,
		A.EXPOSURE,
		A.BUS_SEG_1,
		A.CLASS_ID,
		A.MEDICAID_KEY,
		A.PLAN_KEY,
		A.PROD_KEY,
		A.POLICY_NUM
	INTO #Tier5
	FROM #Tier4 A
		INNER JOIN HPXR.dbo.vwMEMBER_DIM MEM
			ON A.MEM_KEY = MEM.MEM_KEY
	WHERE Tier4 IS NOT NULL

	DROP TABLE #Tier4

	SELECT
		Tier1,
		Tier2,
		Tier3,
		Tier4,
		Tier5,
		CASE Tier2
			WHEN 'Commercial' THEN
				CASE Tier4
					WHEN 'Individual' THEN
						CASE 
							WHEN Tier5 = 'Exchange' AND HIOS_KEY > 0 THEN 'Metal (ACA)'
							WHEN Tier5 = 'Non-Exchange' THEN
								CASE 
									WHEN HIOS_KEY > 0 THEN 'Metal (ACA)'
									WHEN HIOS_KEY = 0 THEN 'Non-Metal (Transitional)'
								END
						END
					WHEN 'Large Group' THEN
						CASE
							WHEN ASSOC.POLICY_NUM IS NOT NULL THEN 'Association'
							WHEN SHG.POLICY_NUM IS NOT NULL THEN 'Student Health Plan'
							ELSE 'Others' 
						END
					WHEN 'Self-Insured (ASO)' THEN
						CASE Tier5
							WHEN 'Options' THEN 'NA' -- options
							WHEN 'Single Source' THEN -- single source
								CASE 
									WHEN ASSOC.POLICY_NUM IS NOT NULL THEN 'Association'
									WHEN SHG.POLICY_NUM IS NOT NULL THEN 'Student Health Plan'
									ELSE 'Group ID: ' + GRP_ID
								END
						END
					WHEN 'Small Group' THEN
						CASE 
							WHEN Tier5 = 'Exchange' AND HIOS_KEY > 0 THEN 'Metal (ACA)'
							WHEN Tier5 = 'Non-Exchange' THEN
								CASE 
									WHEN HIOS_KEY > 0 THEN 'Metal (ACA)'
									WHEN HIOS_KEY = 0 THEN 'Non-Metal (Transitional)'
								END
						END
				END
			WHEN 'Medicaid' THEN 'NA'
			WHEN 'Medicare' THEN 'NA'
		END AS Tier6,
		MEM_KEY,
		YEAR_MONTH,
		EXPOSURE,
		BUS_SEG_1,
		CLASS_ID,
		MEDICAID_KEY,
		PLAN_KEY,
		PROD_KEY
	INTO #Tier6
	FROM #Tier5 A
		LEFT OUTER JOIN
		(
			SELECT DISTINCT POLICY_NUM 
			FROM bi.MillimanAnalyticsAssociationClients
		) ASSOC
			ON A.POLICY_NUM = ASSOC.POLICY_NUM
		LEFT OUTER JOIN
		(
			SELECT DISTINCT POLICY_NUM
			FROM bi.MillimanAnalyticsStudentHealthGroups
		) SHG
			ON A.POLICY_NUM = SHG.POLICY_NUM
	WHERE Tier5 IS NOT NULL

	DROP TABLE #Tier5

	SELECT 
		A.Tier1,
		A.Tier2,
		A.Tier3,
		A.Tier4,
		A.Tier5,
		A.Tier6,
		CASE	
			WHEN PROD.PROD_TYPE_DESC  IN ('PPO', 'HMO') THEN PROD.PROD_TYPE_DESC
		END AS Tier7,
		A.MEM_KEY,
		A.YEAR_MONTH,
		A.EXPOSURE,
		A.BUS_SEG_1,
		A.CLASS_ID,
		A.MEDICAID_KEY,
		A.PLAN_KEY,
		PROD.PROD_TYPE_DESC,
		PROD.PROD_CAT_CD
	INTO #Tier7
	FROM #Tier6 A
		INNER JOIN HPXR.dbo.vwPRODUCT_DIM PROD
			ON A.PROD_KEY = PROD.PROD_KEY
	WHERE Tier6 IS NOT NULL
	
	DROP TABLE #Tier6 

	SELECT
		A.Tier1,
		A.Tier2,
		A.Tier3,
		A.Tier4,
		A.Tier5,
		A.Tier6,
		A.Tier7,
		PD.NETWORK_NAME AS Tier8,
		A.MEM_KEY,
		A.YEAR_MONTH,
		A.EXPOSURE,
		A.BUS_SEG_1,
		A.PROD_TYPE_DESC,
		A.PROD_CAT_CD,
		A.CLASS_ID,
		A.MEDICAID_KEY
	INTO #Tier8
	FROM #Tier7 A
		INNER JOIN HPXR.dbo.vwPLAN_DIM PD
			ON A.PLAN_KEY = PD.PLAN_KEY
	WHERE Tier7 IS NOT NULL

	DROP TABLE #Tier7

	-- place holder for risk group ID table
	SELECT
		Tier1,
		Tier2,
		Tier3,
		Tier4,
		Tier5,
		Tier6,
		Tier7,
		Tier8,
		'Risk Group' AS Tier9,
		MEM_KEY,
		YEAR_MONTH,
		EXPOSURE,
		BUS_SEG_1,
		PROD_TYPE_DESC,
		PROD_CAT_CD,
		CLASS_ID,
		MEDICAID_KEY
	INTO #Tier9
	FROM #Tier8
	WHERE Tier8 IS NOT NULL

	DROP TABLE #Tier8;

	SELECT 
		A.Tier1,
		A.Tier2,
		A.Tier3,
		A.Tier4,
		A.Tier5,
		A.Tier6,
		A.Tier7,
		A.Tier8,
		A.Tier9,
		A.MEM_KEY,
		A.YEAR_MONTH,
		A.EXPOSURE,
		CASE
			WHEN BUS_SEG_1 = 'Commercial' AND PROD_TYPE_DESC IN ('HMO', 'PPO') THEN PROD_TYPE_DESC
			WHEN BUS_SEG_1 = 'Medicaid' THEN 
				CASE
					WHEN MED.PERC_CD = 'KA' THEN 'MLI'
					WHEN MED.RATE_CATEGORY_CD IN ('C', 'Q', 'R', 'S', 'T') THEN 'CHP'
					WHEN MED.RATE_CATEGORY_CD IN ('5', '6', '7', '8', '9', 'L', 'N') THEN NULL
					WHEN MED.RATE_CATEGORY_CD IN ('A', 'B', 'F', 'M', 'O') THEN 'MD'
					WHEN MED.RATE_CATEGORY_CD IN ('1', '2', '3') THEN 'ME'
					WHEN MED.RATE_CATEGORY_CD IN ('E', 'I', 'U', 'V', 'X') THEN 'MLI'
				END
			WHEN BUS_SEG_1 = 'Medicare' THEN
				CASE CLASS_ID
					WHEN '3864' THEN 'HMO'
					WHEN '4754' THEN 'PPO'
				END
			ELSE 'PPO'
		END AS MillimanPayerType,
		PROD_CAT_CD
	INTO #WithMillimanPayerTypes
	FROM #Tier9 A
		INNER JOIN HPXR.dbo.vwMEDICAID_DIM MED
			ON A.MEDICAID_KEY = MED.MEDICAID_KEY
	WHERE Tier9 IS NOT NULL

	DROP TABLE #Tier9
	
	;WITH ValidCohorts AS
	(
		SELECT
			MEM_KEY,
			YEAR_MONTH,
			Tier1,
			Tier2,
			Tier3,
			Tier4,
			Tier5,
			Tier6,
			Tier7,
			Tier8,
			Tier9,
			MillimanPayerType,
			PROD_CAT_CD,
			SUM(EXPOSURE) AS EXPOSURE
		FROM #WithMillimanPayerTypes
		WHERE MillimanPayerType IS NOT NULL
		GROUP BY
			MEM_KEY,
			YEAR_MONTH,
			Tier1,
			Tier2,
			Tier3,
			Tier4,
			Tier5,
			Tier6,
			Tier7,
			Tier8,
			Tier9,
			PROD_CAT_CD,
			MillimanPayerType
	),

	RankForDuplicates AS
	(
		SELECT
			ROW_NUMBER() OVER 
			(
				PARTITION BY MEM_KEY, YEAR_MONTH
				ORDER BY 
					CASE PROD_CAT_CD
						WHEN 'M' THEN 1
						WHEN 'K' THEN 2
						WHEN 'D' THEN 3
						WHEN 'V' THEN 4
					END,
					EXPOSURE
			) AS Ranking,
			MEM_KEY,
			YEAR_MONTH,
			Tier1,
			Tier2,
			Tier3,
			Tier4,
			Tier5,
			Tier6,
			Tier7,
			Tier8,
			Tier9,
			MillimanPayerType
		FROM ValidCohorts
	)

	SELECT DISTINCT
		MEM_KEY,
		YEAR_MONTH,
		Tier1,
		Tier2,
		Tier3,
		Tier4,
		Tier5,
		Tier6,
		Tier7,
		Tier8,
		Tier9,
		MillimanPayerType
	INTO #temp
	FROM RankForDuplicates
	WHERE Ranking = 1

	TRUNCATE TABLE bi.MillimanCohortMember

	;WITH DistinctCohorts AS
	(
		SELECT DISTINCT
			 CONVERT(CHAR(6), Tier1) AS Tier1
			,Tier2
			,Tier3
			,Tier4
			,Tier5
			,Tier6
			,Tier7
			,Tier8
			,Tier9
		FROM #temp
	)

	-- insert new cohorts
	INSERT INTO bi.MillimanCohort
	(
	   Tier1
      ,Tier2
      ,Tier3
      ,Tier4
      ,Tier5
      ,Tier6
      ,Tier7
      ,Tier8
      ,Tier9
	)
	SELECT 
	   A.Tier1
      ,A.Tier2
      ,A.Tier3
      ,A.Tier4
      ,A.Tier5
      ,A.Tier6
      ,A.Tier7
      ,A.Tier8
      ,A.Tier9
	FROM DistinctCohorts A
		-- detect new cohorts
		LEFT OUTER JOIN bi.MillimanCohort B
			ON A.Tier1 = B.Tier1
			AND A.Tier2 = B.Tier2
			AND A.Tier3 = B.Tier3
			AND A.Tier4 = B.Tier4
			AND A.Tier5 = B.Tier5
			AND A.Tier6 = B.Tier6
			AND A.Tier7 = B.Tier7
			AND A.Tier8 = B.Tier8
			AND A.Tier9 = B.Tier9
	WHERE B.MillimanCohortID IS NULL

	INSERT INTO bi.MillimanCohortMember
	(
		MEM_KEY,
		YearMonth,
		MillimanCohortID,
		MillimanPayerType
	)
	SELECT
		MEM_KEY,
		YEAR_MONTH,
		B.MillimanCohortID,
		MillimanPayerType
	FROM #temp A
		INNER JOIN bi.MillimanCohort B
			ON A.Tier1 = B.Tier1
			AND A.Tier2 = B.Tier2
			AND A.Tier3 = B.Tier3
			AND A.Tier4 = B.Tier4
			AND A.Tier5 = B.Tier5
			AND A.Tier6 = B.Tier6
			AND A.Tier7 = B.Tier7
			AND A.Tier8 = B.Tier8
			AND A.Tier9 = B.Tier9
END
GO



-- ======================================================================================================
-- Author:		James Hanson
-- Create date: 2018-05-25
-- Description:	Claims Extract for Milliman HCG Grouper Software
-- ======================================== MODIFICATION HISTORY ========================================
--	Date:		Author:			Description:
--	2018-05-25	James Hanson	Creation of sproc
--
-- ======================================================================================================
CREATE PROCEDURE [bi].[spMillimanHCGExtractClaims]
	@StartYearMonth INT,
	@EndYearMonth INT
AS
BEGIN
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
	SET NOCOUNT ON;

	-- first day of the start year/month
	DECLARE @startDate DATETIME = CONVERT(DATETIME, CONVERT(VARCHAR(8), @StartYearMonth * 100 + 1))
	-- last day of the end year/month
	DECLARE @endDate DATETIME = EOMONTH(CONVERT(DATETIME, CONVERT(VARCHAR(8), @EndYearMonth * 100 + 1)))

	DROP TABLE IF EXISTS #ICD_PROCEDURE

	SELECT DISTINCT
		 CLCL_ID AS PROC_CLAIM_ID
		,RTRIM(CLCL_ID) AS ClaimNumber
		-- This is not a Claim Line Number. Is is ICD PCS code without the added �.� required for the ICD 9 version
		-- Don't want to break downstream code so leaving named as is
		,RTRIM(IPCD_ID) AS ClaimLineNumber 
		,SUBSTRING(RTRIM(IPCD_ID),1,2) + '.' + SUBSTRING(RTRIM(IPCD_ID),3,5) AS PROC_CD
		,CASE 
			WHEN CLHI_TYPE = '1' THEN 'Y' 
			ELSE NULL 
		 END AS PrimaryProcFlag
		,CLHI_TYPE as ProcOrder
		,CLHI_IP_DT as ProcedureDate
	INTO #ICD_PROCEDURE
	FROM
	(
		SELECT 
			 clcl.CLCL_ID
			,CLHI_IP_DT
			,MIN(
				CASE
					WHEN CLHI_TYPE = 'P' THEN '1'
					WHEN CLHI_TYPE = 'S' THEN '2'
					WHEN CLHI_TYPE = 'T' THEN '3'
					ELSE CLHI_TYPE
				END
			) AS CLHI_TYPE
			,clcl.MEME_CK
			,IPCD_ID
		FROM FACETS.dbo.CMC_CLCL_CLAIM clcl
			INNER JOIN FACETS.dbo.CMC_CLHI_PROC clhi
				ON clcl.CLCL_ID = clhi.CLCL_ID
		WHERE
			clcl.CLCL_PAID_DT between @startDate and @endDate
			and IPCD_ID <> '' AND LEN(IPCD_ID) < 5
		GROUP BY clcl.CLCL_ID,clcl.MEME_CK,IPCD_ID,CLHI_IP_DT
	) AS CLHI

	UNION ALL
	
	-----------------------------------------------
	-- Insert ICD10 Procedure Codes
	-----------------------------------------------
	SELECT DISTINCT
		 CLCL_ID AS PROC_CLAIM_ID
		,RTRIM(CLCL_ID) AS ClaimNumber
		-- This is not a Claim Line Number. Is is ICD PCS code without the added �.� required for the ICD 9 version
		-- Don't want to break downstream code so leaving named as is
		,RTRIM(IPCD_ID) AS ClaimLineNumber 
		--,SUBSTRING(RTRIM(IPCD_ID),1,2) + '.' + SUBSTRING(RTRIM(IPCD_ID),3,5) AS PROC_CD
		-- Don't want to add the dot to ICD 10 codes
		,RTRIM(IPCD_ID) AS PROC_CD
		,CASE WHEN CLHI_TYPE = '1' THEN 'Y' ELSE NULL END AS PrimaryProcFlag
		,CLHI_TYPE as ProcOrder
		,CLHI_IP_DT as ProcedureDate
	FROM
	(
		SELECT 
			clcl.CLCL_ID
			,CLHI_IP_DT
			,MIN(
				CASE
					WHEN CLHI_TYPE = 'P' THEN '1'
					WHEN CLHI_TYPE = 'S' THEN '2'
					WHEN CLHI_TYPE = 'T' THEN '3'
					ELSE CLHI_TYPE
				END
			) AS CLHI_TYPE
			,clcl.MEME_CK
			,IPCD_ID
		FROM FACETS.dbo.CMC_CLCL_CLAIM clcl
			INNER JOIN FACETS.dbo.CMC_CLHI_PROC clhi
				ON clcl.CLCL_ID = clhi.CLCL_ID
		WHERE 
			clcl.CLCL_PAID_DT between @startDate and @endDate
			and IPCD_ID <> ''  AND LEN(IPCD_ID) = 7
		GROUP BY clcl.CLCL_ID,clcl.MEME_CK,IPCD_ID,CLHI_IP_DT
	) AS CLHI

	CREATE CLUSTERED INDEX IX_#ICD_PROCEDURE ON #ICD_PROCEDURE(PROC_CLAIM_ID)

	DROP TABLE IF EXISTS #ICD_Procedure_Flat

	SELECT
		cl.PROC_CLAIM_ID,
		MAX(CASE WHEN ProcOrder = 1 THEN PROC_CD END) AS PROC_CD_1,
		MAX(CASE WHEN ProcOrder = 2 THEN PROC_CD END) AS PROC_CD_2,
		MAX(CASE WHEN ProcOrder = 3 THEN PROC_CD END) AS PROC_CD_3,
		MAX(CASE WHEN ProcOrder = 4 THEN PROC_CD END) AS PROC_CD_4,
		MAX(CASE WHEN ProcOrder = 5 THEN PROC_CD END) AS PROC_CD_5,
		MAX(CASE WHEN ProcOrder = 6 THEN PROC_CD END) AS PROC_CD_6,
		MAX(CASE WHEN ProcOrder = 7 THEN PROC_CD END) AS PROC_CD_7,
		MAX(CASE WHEN ProcOrder = 8 THEN PROC_CD END) AS PROC_CD_8,
		MAX(CASE WHEN ProcOrder = 9 THEN PROC_CD END) AS PROC_CD_9,
		MAX(CASE WHEN ProcOrder = 10 THEN PROC_CD END) AS PROC_CD_10,
		MAX(CASE WHEN ProcOrder = 11 THEN PROC_CD END) AS PROC_CD_11,
		MAX(CASE WHEN ProcOrder = 11 THEN PROC_CD END) AS PROC_CD_12,
		MAX(CASE WHEN ProcOrder = 11 THEN PROC_CD END) AS PROC_CD_13,
		MAX(CASE WHEN ProcOrder = 11 THEN PROC_CD END) AS PROC_CD_14,
		MAX(CASE WHEN ProcOrder = 11 THEN PROC_CD END) AS PROC_CD_15
	INTO #ICD_Procedure_Flat
	FROM #ICD_PROCEDURE cl
	GROUP BY cl.PROC_CLAIM_ID
			
	CREATE UNIQUE CLUSTERED INDEX IX_#ICD_Procedure_Flat ON #ICD_Procedure_Flat(PROC_CLAIM_ID)
	
	DECLARE @startDateInt INT = CAST(CONVERT(VARCHAR(8), @startDate, 112) AS INT)
	DECLARE @endDateInt INT = CAST(CONVERT(VARCHAR(8), @endDate, 112) AS INT)

	--Get ICD Codes
	IF EXISTS (SELECT 1 FROM HPXR.dbo.vwDIAGNOSIS_DIM WHERE CHARINDEX(DIAG_CD, '.') > 0)
		THROW 50000, 'Need to update following select statement as it was designed with the assumption DIAGNOSIS_DIM.DIAG_CD does not contain ''.''', 1
	
	DROP TABLE IF EXISTS #Claims

	SELECT
		CF.CLAIM_ID,
		CF.MEM_KEY,
		CF.HOSPITAL_KEY,
		CF.DRG_KEY,
		CF.REV_KEY,
		CF.PROC_KEY,
		CF.CLAIM_LINE_KEY,
		CF.SERV_PROV_KEY,
		CF.CLAIM_KEY,
		CF.PROD_KEY,
		CF.GRP_SUBGRP_KEY,
		CF.CLAIM_IND_KEY,
		CF.BUS_SEG_KEY,
		CF.CLAIM_FACT_KEY,
		CF.CLAIM_NUM,
		CF.ADJ_CLAIM_CHRGD_AMT,
		CF.ADJ_CLAIM_ALWD_AMT,
		CF.ADJ_CLAIM_PD_AMT,
		CF.ADJ_COB_AMT,
		CF.ADJ_CLAIM_COPAY_AMT,
		CF.ADJ_CLAIM_COIN_AMT,
		CF.ADJ_DED_AMT,
		CF.ADJ_PAT_PD_AMT,
		CF.ADJ_ALWD_UNITS_OF_SERV_NUM,
		CF.SERV_FROM_DT_KEY,
		CF.SERV_TO_DT_KEY,
		CF.PD_DT_KEY,
		PD.PROD_TYPE_DESC,
		IN_OUT_NTWK_CD,
		GSD.GRP_ID
	INTO #Claims
	FROM HPXR.dbo.vwCLAIM_FACT CF
		INNER JOIN HPXR.dbo.vwCLAIM_DIM CD
			ON CF.CLAIM_KEY = CD.CLAIM_KEY
		INNER JOIN HPXR.dbo.vwPRODUCT_DIM PD
			ON CF.PROD_KEY = PD.PROD_KEY
		INNER JOIN HPXR.dbo.vwGROUP_SUBGRP_DIM GSD 
			ON CF.GRP_SUBGRP_KEY = GSD.GRP_SUBGRP_KEY
	WHERE 
		CF.PD_DT_KEY BETWEEN @startDateInt AND @endDateInt
		AND CF.SERV_FROM_DT_KEY BETWEEN @startDateInt AND @endDateInt
		AND CD.STS_GRP = 'Processed'
		AND PD.PROD_CAT_CD in ('M','D','V')
		AND GSD.GRP_ID <> 'G0020040' -- do not include employees
	ORDER BY CLAIM_FACT_KEY

	CREATE INDEX IX_#Claims ON #Claims(CLAIM_ID)
	CREATE INDEX IX_#Claims_PROC_KEY ON #Claims(PROC_KEY)
	CREATE INDEX IX_#Claims_CLAIM_FACT_KEY ON #Claims(CLAIM_FACT_KEY)

	DROP TABLE IF EXISTS #Dx

	-- Get diagnosis for 
	;WITH DiagnosesToFlatten AS
	(
		SELECT
			DX.CLAIM_ID,
			DX.CLAIM_DIAG_TYPE_CD,
			DD.DIAG_TYPE_IND,
			DD.DIAG_CD,
			CASE
				WHEN DX.DIAG_POA_IND IN ('1', 'Y') THEN 'Y'
				WHEN DX.DIAG_POA_IND IN ('0', 'N') THEN 'N'
				ELSE 'U'
			END DIAG_POA
		FROM #Claims CF
			LEFT OUTER JOIN HPXR.dbo.CLAIM_DIAGNOSIS_BRIDGE AS DX
				ON CF.CLAIM_ID = DX.CLAIM_ID
				AND DX.DIAG_CD NOT IN ('','RX','ERRX')
			LEFT OUTER JOIN HPXR.dbo.DIAGNOSIS_DIM DD
				ON DX.DIAG_KEY = DD.DIAG_KEY
	)

	SELECT 
		CLAIM_ID AS DX_CLAIM_ID,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '01' THEN DIAG_TYPE_IND END) AS DIAG_TYPE_IND,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '01' THEN DIAG_CD END) AS DX01_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '02' THEN DIAG_CD END) AS DX02_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '03' THEN DIAG_CD END) AS DX03_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '04' THEN DIAG_CD END) AS DX04_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '05' THEN DIAG_CD END) AS DX05_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '06' THEN DIAG_CD END) AS DX06_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '07' THEN DIAG_CD END) AS DX07_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '08' THEN DIAG_CD END) AS DX08_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '09' THEN DIAG_CD END) AS DX09_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '10' THEN DIAG_CD END) AS DX10_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '11' THEN DIAG_CD END) AS DX11_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '12' THEN DIAG_CD END) AS DX12_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '13' THEN DIAG_CD END) AS DX13_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '14' THEN DIAG_CD END) AS DX14_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '15' THEN DIAG_CD END) AS DX15_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '16' THEN DIAG_CD END) AS DX16_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '17' THEN DIAG_CD END) AS DX17_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '18' THEN DIAG_CD END) AS DX18_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '19' THEN DIAG_CD END) AS DX19_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '20' THEN DIAG_CD END) AS DX20_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '21' THEN DIAG_CD END) AS DX21_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '22' THEN DIAG_CD END) AS DX22_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '23' THEN DIAG_CD END) AS DX23_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '24' THEN DIAG_CD END) AS DX24_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '25' THEN DIAG_CD END) AS DX25_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = 'AD' THEN DIAG_CD END) AS DXAdmit_CD,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '01' THEN DIAG_POA END) AS DX01_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '02' THEN DIAG_POA END) AS DX02_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '03' THEN DIAG_POA END) AS DX03_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '04' THEN DIAG_POA END) AS DX04_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '05' THEN DIAG_POA END) AS DX05_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '06' THEN DIAG_POA END) AS DX06_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '07' THEN DIAG_POA END) AS DX07_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '08' THEN DIAG_POA END) AS DX08_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '09' THEN DIAG_POA END) AS DX09_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '10' THEN DIAG_POA END) AS DX10_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '11' THEN DIAG_POA END) AS DX11_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '12' THEN DIAG_POA END) AS DX12_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '13' THEN DIAG_POA END) AS DX13_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '14' THEN DIAG_POA END) AS DX14_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '15' THEN DIAG_POA END) AS DX15_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '16' THEN DIAG_POA END) AS DX16_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '17' THEN DIAG_POA END) AS DX17_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '18' THEN DIAG_POA END) AS DX18_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '19' THEN DIAG_POA END) AS DX19_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '20' THEN DIAG_POA END) AS DX20_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '21' THEN DIAG_POA END) AS DX21_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '22' THEN DIAG_POA END) AS DX22_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '23' THEN DIAG_POA END) AS DX23_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '24' THEN DIAG_POA END) AS DX24_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = '25' THEN DIAG_POA END) AS DX25_POA,
		MAX(CASE WHEN CLAIM_DIAG_TYPE_CD = 'AD' THEN DIAG_POA END) AS DXAdmit_POA
	INTO #Dx
	FROM DiagnosesToFlatten
	GROUP BY CLAIM_ID

	CREATE CLUSTERED INDEX index_DX_FLAT_LIST_CLAIM_ID on #Dx(DX_CLAIM_ID)

	TRUNCATE TABLE bi.MillimanHCGInputClaims
	
	DROP TABLE IF EXISTS #Claims1

	SELECT
			CF.CLAIM_FACT_KEY
		,CF.CLAIM_ID
		,CF.CLAIM_NUM
		,CF.MEM_KEY
		,CF.SERV_FROM_DT_KEY
		,CF.SERV_FROM_DT_KEY / 100 AS YEAR_MONTH
		,CF.SERV_TO_DT_KEY
		,CF.PD_DT_KEY
		,CF.ADJ_CLAIM_CHRGD_AMT
		,CF.ADJ_CLAIM_ALWD_AMT
		,CF.ADJ_CLAIM_PD_AMT
		,CF.ADJ_COB_AMT
		,CF.ADJ_CLAIM_COPAY_AMT
		,CF.ADJ_CLAIM_COIN_AMT
		,CF.ADJ_DED_AMT
		,CF.ADJ_PAT_PD_AMT
		,CF.ADJ_ALWD_UNITS_OF_SERV_NUM
		,CF.IN_OUT_NTWK_CD
		,CF.PROD_TYPE_DESC
		,CF.GRP_ID
		,MEM.SUB_ID AS ContractID
		,MEM.MEM_DERIVED_ID
		,MEM.SUB_ID
		,MEM.BIRTH_DT
		,MEM.SEX_CD
		,MEM.POSTL_CD
		,hosp.ADM_DT
		,hosp.DISCH_DT
		,hosp.FACL_TYPE_CD
		,hosp.BILL_CLASS_CD
		,hosp.BILL_FREQ_CD
		,hosp.ADM_TYPE_CD
		,hosp.DISCH_STS_CD
		,DRG.DRG_CODE
		,REV.REV_CD
		,PRC.RLTD_PROC_CD
		,CLD.PROC_MOD_CD_1
		,CLD.PROC_MOD_CD_2
		,CLD.POS_CD
		,CLD.CAP_LINE_ITEM_CD
		,servProv.PROV_SRCKEY
		,servProv.PRIM_POSTAL_CD
		,cid.CLAIM_LINE_DENY_IND
		,bus.BUS_SEG_1
		,bus.BUS_SEG_3
		,servProv.TAXONOMY_CD
	INTO #Claims1
	FROM #Claims CF
		INNER JOIN HPXR.dbo.vwMEMBER_DIM MEM
			ON CF.MEM_KEY = MEM.MEM_KEY
		INNER JOIN HPXR.dbo.vwHOSPITAL_DIM hosp
			ON CF.HOSPITAL_KEY = hosp.HOSPITAL_KEY
		INNER JOIN HPXR.dbo.vwDRG_DIM DRG
			ON CF.DRG_KEY = DRG.DRG_KEY
		INNER JOIN HPXR.dbo.vwREVENUE_DIM REV
			ON CF.REV_KEY = REV.REV_KEY
		INNER JOIN HPXR.dbo.vwPROCEDURE_DIM PRC
			ON CF.PROC_KEY = PRC.PROC_KEY
		INNER JOIN HPXR.dbo.vwCLAIM_LINE_DIM CLD
			ON CF.CLAIM_LINE_KEY = CLD.CLAIM_LINE_KEY
		INNER JOIN HPXR.dbo.vwPROVIDER_DIM servProv
			ON CF.SERV_PROV_KEY = servProv.PROV_KEY
		INNER JOIN HPXR.dbo.vwCLAIM_IND_DIM cid
			ON CF.CLAIM_IND_KEY = cid.CLAIM_IND_KEY
		INNER JOIN HPXR.dbo.BUS_SEG_DIM bus
			ON CF.BUS_SEG_KEY = bus.BUS_SEG_KEY

	DROP TABLE #Claims

	DROP TABLE IF EXISTS #Claims2

	SELECT
		 C1.*
		,dx.*
		,prinproc.*
		,xSpec.Milliman_Specialty
		,MCM.MillimanCohortID
	INTO #Claims2
	FROM #Claims1 C1
		LEFT OUTER JOIN #ICD_Procedure_Flat prinproc
			ON C1.CLAIM_ID = prinproc.PROC_CLAIM_ID
		LEFT OUTER JOIN #Dx dx
			ON C1.CLAIM_ID = dx.DX_CLAIM_ID
		LEFT OUTER JOIN bi.HCGGrouper_refMR_Tax_Spec_Xwalk xSpec
			ON C1.TAXONOMY_CD = xSpec.Taxonomy_Code
		-- join to get the benchmarking cohort this claim is associated with
		LEFT OUTER JOIN bi.MillimanCohortMember MCM
			ON C1.MEM_KEY = MCM.MEM_KEY
			-- divide by 100 to get the year month from the date key without having to join to date dim
			-- per Jason parks, use the starting date of service to determine the correct year month
			AND C1.YEAR_MONTH = MCM.YearMonth

	DROP TABLE #Claims1

	INSERT INTO bi.MillimanHCGInputClaims
	SELECT 
		 CLAIM_FACT_KEY AS SequenceNumber
		,CLAIM_ID AS ClaimID
		,CONVERT(VARCHAR(3), CLAIM_NUM) AS LineNum
		,SUB_ID AS ContractID
		,MEM_DERIVED_ID AS MemberID
		,BIRTH_DT AS DOB
		,SEX_CD AS Gender
		,CONVERT(DATETIME, CONVERT(VARCHAR(8), SERV_FROM_DT_KEY)) AS FromDate
		,CONVERT(DATETIME, CONVERT(VARCHAR(8), SERV_TO_DT_KEY)) AS ToDate
		,ADM_DT AS AdmitDate
		,DISCH_DT AS DischDate
		,CONVERT(DATETIME, CONVERT(VARCHAR(8), PD_DT_KEY)) AS PaidDate
		,DRG_CODE AS DRG
		,CASE 
			WHEN DRG_CODE IS NOT NULL AND DRG_CODE <> '' THEN 'MS'
			ELSE ''
		 END AS DRGVersion
		,RIGHT('0000' + REV_CD, 4) AS Revcode -- needs to be left padded with zeros
		,RLTD_PROC_CD AS HCPCS
		,PROC_MOD_CD_1 AS Modifier
		,PROC_MOD_CD_2 Modifier2
		,POS_CD AS srcPOS
		,POS_CD AS POS
		,'' AS srcSpecialty
		,Milliman_Specialty AS Specialty
		,CASE CAP_LINE_ITEM_CD
			WHEN 'Y' THEN 'Y'
			ELSE 'N'
		 END AS EncounterFlag
		,PROV_SRCKEY AS ProviderID
		,LEFT(PRIM_POSTAL_CD, 5) AS ProviderZIP
		,'' AS ProviderCounty
		,'' AS MedicareID
		,CASE
			WHEN FACL_TYPE_CD = '' OR BILL_CLASS_CD = '' OR BILL_FREQ_CD = '' THEN ''  -- might need to exclude these
			ELSE SUBSTRING(RTRIM(FACL_TYPE_CD), 2, 1) + RTRIM(BILL_CLASS_CD) + RTRIM(BILL_FREQ_CD) 
		 END AS BillType
		,CASE 
			WHEN ADM_TYPE_CD in ('1', '2', '3', '4', '5') /* Valid Codes (lines up to Milliman Admission Type Codes) */	THEN ADM_TYPE_CD 
			ELSE '9'	--Information Not Avaialble
		 END AS AdmitSource
		,'' AS AdmitType
		,ADJ_CLAIM_CHRGD_AMT AS Billed
		,ADJ_CLAIM_ALWD_AMT AS Allowed
		,ADJ_CLAIM_PD_AMT AS Paid
		,ADJ_COB_AMT AS COB
		,ADJ_CLAIM_COPAY_AMT AS Copay
		,ADJ_CLAIM_COIN_AMT AS Coinsurance
		,ADJ_DED_AMT AS Deductible
		,ADJ_PAT_PD_AMT AS PatientPay
		,CASE 
			WHEN ADM_DT is not null and ADM_DT <> '1753-01-01 00:00:00.000' and DISCH_DT is not null and DISCH_DT <> '1753-01-01 00:00:00.000' 
				THEN datediff(dd, ADM_DT, DISCH_DT)
			ELSE 0
		END AS [Days]	--Need to determine best way to calculate
		,ADJ_ALWD_UNITS_OF_SERV_NUM AS Units
		,case
			WHEN DISCH_STS_CD IN 
				('01','02','03', '04', '05', '06', '07', '08', '09', '10', '13', '20', '21', '22', '23', '30', '40', '41', '42', 
				 '43', '50', '51', '61', '62', '63', '64', '65', '66', '69', '70', '71', '72', '81', '82', '83', '84', '85', '86', 
				 '87', '88', '89', '90', '91', '92', '93', '94','95') THEN DISCH_STS_CD	--standard set of codes, we can try and map any non standards to the standard too
			ELSE ''
		END AS DischargeStatus
		,ISNULL(DIAG_TYPE_IND, '') AS ICDVersion
		,DXAdmit_CD AS AdmitDiag
		,ISNULL(DX01_CD, '') AS ICDDiag1
		,ISNULL(DX02_CD, '') AS ICDDiag2
		,ISNULL(DX03_CD, '') AS ICDDiag3
		,ISNULL(DX04_CD, '') AS ICDDiag4
		,ISNULL(DX05_CD, '') AS ICDDiag5
		,ISNULL(DX06_CD, '') AS ICDDiag6
		,ISNULL(DX07_CD, '') AS ICDDiag7
		,ISNULL(DX08_CD, '') AS ICDDiag8
		,ISNULL(DX09_CD, '') AS ICDDiag9
		,DX10_CD AS ICDDiag10
		,DX11_CD AS ICDDiag11
		,DX12_CD AS ICDDiag12
		,DX13_CD AS ICDDiag13
		,DX14_CD AS ICDDiag14
		,DX15_CD AS ICDDiag15
		,DX01_POA AS POA1
		,DX02_POA AS POA2
		,DX03_POA AS POA3
		,DX04_POA AS POA4
		,DX05_POA AS POA5
		,DX06_POA AS POA6
		,DX07_POA AS POA7
		,DX08_POA AS POA8
		,DX09_POA AS POA9
		,DX10_POA AS POA10
		,DX11_POA AS POA11
		,DX12_POA AS POA12
		,DX13_POA AS POA13
		,DX14_POA AS POA14
		,DX15_POA AS POA15
		,ISNULL(PROC_CD_1, '') AS ICDProc1
		,ISNULL(PROC_CD_2, '') AS ICDProc2
		,ISNULL(PROC_CD_3, '') AS ICDProc3
		,ISNULL(PROC_CD_4, '') AS ICDProc4
		,ISNULL(PROC_CD_5, '') AS ICDProc5
		,ISNULL(PROC_CD_6, '') AS ICDProc6
		,PROC_CD_7 AS ICDProc7
		,PROC_CD_8 AS ICDProc8
		,PROC_CD_9 AS ICDProc9
		,PROC_CD_10 AS ICDProc10
		,PROC_CD_11 AS ICDProc11
		,PROC_CD_12 AS ICDProc12
		,PROC_CD_13 AS ICDProc13
		,PROC_CD_14 AS ICDProc14
		,PROC_CD_15 AS ICDProc15
		,'' AS RiskPool
		,CASE IN_OUT_NTWK_CD 
			WHEN 'I' THEN 'N'
			WHEN 'P' THEN 'N'	--Participating
			WHEN 'O' THEN 'Y'
			WHEN ''	THEN 'Y'	--Unknown
			ELSE 'Y'	--deault to No
		 END AS OON
		,CASE 
			WHEN CLAIM_LINE_DENY_IND = 'Y' THEN 'D'
			ELSE 'P'
		 END AS ClaimLineStatus
		,'' AS srcLOB
		--UNK	 Unknown / Other 
		,CASE
			WHEN BUS_SEG_1 = 'Medicare' THEN 'ADV'
			WHEN BUS_SEG_1 = 'Medicaid' THEN 'MCD'
			WHEN BUS_SEG_1 = 'Cover All Kids' THEN 'UNK'
			WHEN BUS_SEG_1 = 'Commercial' AND  BUS_SEG_3 = 'Individual' THEN 'IND'
			WHEN BUS_SEG_1 = 'Commercial' THEN 'COM'	--all other commercial except individual
		 END AS LOB
		,'' AS srcProduct
		,CASE 
			WHEN PROD_TYPE_DESC = 'HMO' THEN 'HMO'
			WHEN PROD_TYPE_DESC = 'PPO' THEN 'PPO'
			ELSE 'UNK'
		END AS Product 
		,GRP_ID as GroupID
		,LEFT(POSTL_CD, 5) as Zip
		,'' as County
		,'' as MemberStatus
		,CAST(MillimanCohortID AS VARCHAR(40)) AS UserDefPop1
		,'' as UserDefPop2
		,'' as UserDefPop3
		,'' as UserDefNum1
		,'' as UserDefNum2
		,'' as UserDefNum3
	FROM #Claims2 cf

	DROP TABLE IF EXISTS #ICD_Procedure_Flat
	DROP TABLE IF EXISTS #Dx
	DROP TABLE IF EXISTS #Claims2

END
GO



-- ======================================================================================================
-- Author:		James Hanson
-- Create date: 2018-05-25
-- Description:	Member Months Extract for Milliman HCG Grouper Software
-- ======================================== MODIFICATION HISTORY ========================================
--	Date:		Author:			Description:
--	2018-05-25	James Hanson	Creation of sproc
--
-- ======================================================================================================
CREATE PROCEDURE [bi].[spMillimanHCGExtractMemberMonths]
	 @StartYearMonth INT 
	,@EndYearMonth INT
AS
BEGIN

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
	SET NOCOUNT ON;

	TRUNCATE TABLE bi.MillimanHCGInputMemberMonths

	IF @StartYearMonth IS NULL OR @EndYearMonth IS NULL
		THROW 50000, '@StartYearMonth and @EndYearMonth is required', 1

	IF @StartYearMonth > @EndYearMonth
		THROW 50000, '@StartYearMonth must be before @EndYearMonth', 1

	--Pull Member Info for Member with Medical, Pharmacy, Dental or Vision coverage
	
	DROP TABLE IF EXISTS #MMF

	SELECT
		YEAR_MONTH,
		YEAR_MONTH_DT_KEY,
		ASSIGNED_PCP_PROV_KEY,
		MEM_CNT,
		GRP_SUBGRP_KEY,
		MEM_KEY,
		PROD_KEY,
		BUS_SEG_KEY
	INTO #MMF
	FROM HPXR.dbo.vwMEMBER_MONTH_FACT
	WHERE YEAR_MONTH BETWEEN @StartYearMonth AND @EndYearMonth

	DROP TABLE IF EXISTS #AllMemberMonths

	SELECT
		MEM.MEM_DERIVED_ID AS MemberID
		,MEM.MEM_KEY
		,MEM.HIC_NUM
		,MEM.SUB_ID AS ContractID
		,MMF.YEAR_MONTH AS YearMo
		,MMF.YEAR_MONTH_DT_KEY
		,COMP_RELAT_CD
		,PROD.PROD_CAT_CD
		,PROD.PROD_TYPE_DESC
		,MEM.BIRTH_DT AS DOB
		,MEM.SEX_CD
		,MEM.BIRTH_DT
		,BUS_SEG_1
		,BUS_SEG_3
		,ASSIGNED_PCP_PROV_KEY
		,MMF.MEM_CNT AS Exposure
		,MMF.GRP_SUBGRP_KEY
		,PROD.PROD_ID
	INTO #AllMemberMonths
	FROM #MMF MMF
		INNER JOIN HPXR.dbo.vwMEMBER_DIM MEM
			ON MMF.MEM_KEY = MEM.MEM_KEY
		INNER JOIN HPXR.dbo.vwPRODUCT_DIM PROD
			ON MMF.PROD_KEY = PROD.PROD_KEY
		INNER JOIN HPXR.dbo.vwBUS_SEG_DIM BSD
			ON MMF.BUS_SEG_KEY = BSD.BUS_SEG_KEY
	WHERE
		PROD.PROD_CAT_CD in ('M','K','V','D')
		AND MEM.BIRTH_DT IS NOT NULL

	DROP TABLE #MMF

	DROP TABLE IF EXISTS #AllMemberMonths1
	
	SELECT
		MemberID,
		M.MEM_KEY,
		HIC_NUM,
		G.CLIENT_ID,
		ContractID,
		YearMo,
		COMP_RELAT_CD,
		DOB,
		SEX_CD,
		BIRTH_DT,
		BUS_SEG_1,
		PROD_TYPE_DESC,
		G.GRP_ID AS GroupID,
		YEAR_MONTH_DT_KEY,
		BUS_SEG_3,
		MAX(CASE WHEN M.PROD_CAT_CD = 'M' THEN 1 ELSE 0 END) AS Medical,
		MAX(CASE WHEN M.PROD_CAT_CD = 'D' THEN 1 ELSE 0 END) AS Dental,
		MAX(CASE WHEN M.PROD_CAT_CD = 'K' THEN 1 ELSE 0 END) AS Rx,
		MAX(CASE WHEN M.PROD_CAT_CD = 'V' THEN 1 ELSE 0 END) AS Vision,
		SUM(CASE WHEN M.PROD_CAT_CD = 'M' THEN M.Exposure ELSE 0 END) AS MedicalExposure,
		SUM(CASE WHEN M.PROD_CAT_CD = 'D' THEN M.Exposure ELSE 0 END) AS DentalExposure,
		SUM(CASE WHEN M.PROD_CAT_CD = 'K' THEN M.Exposure ELSE 0 END) AS RxExposure,
		SUM(CASE WHEN M.PROD_CAT_CD = 'V' THEN M.Exposure ELSE 0 END) AS VisionExposure,
		ASSIGNED_PCP_PROV_KEY,
		PROD_ID
	INTO #AllMemberMonths1
	FROM #AllMemberMonths M
		INNER JOIN HPXR.dbo.vwGROUP_SUBGRP_DIM G
			ON M.GRP_SUBGRP_KEY = G.GRP_SUBGRP_KEY
	WHERE
		GRP_ID  <> 'G0020040'	--Exclude PS Employees for testing
	GROUP BY 
		MemberID,
		M.MEM_KEY,
		HIC_NUM,
		CLIENT_ID,
		ContractID,
		YearMo,
		COMP_RELAT_CD,
		DOB,
		SEX_CD,
		BIRTH_DT,
		BUS_SEG_1,
		PROD_TYPE_DESC,
		GRP_ID,
		ASSIGNED_PCP_PROV_KEY,
		YEAR_MONTH_DT_KEY,
		BUS_SEG_3,
		PROD_ID

	DROP TABLE #AllMemberMonths

	DROP TABLE IF EXISTS #AllMemberMonths2

	;WITH CTE1 AS
	(
		SELECT 
			 MM.*
			,ADDR.ZIP_CD
			,DD.DATE_VALUE
			,ROW_NUMBER() OVER 
			(
				-- for each member and year/month, determine the address history record that is closest
				-- to the year/month in time
				PARTITION BY MM.MEM_KEY, MM.YearMo
				-- Order by minimum distance from a date range - use absolute value because distance in days shouldn't be negative here
				ORDER BY 
					CASE 
						-- when the end of the month overlaps the address date range, prioritize this first
						WHEN CAST(DD.DATE_VALUE AS DATE) BETWEEN ADDR.EFF_DT AND ADDR.TERM_DT THEN 0
						-- otherwise find minimum number of days from the start and end of the address date range
						-- when minimum is the from the start of the date range
						WHEN ABS(DATEDIFF(DAY, DD.DATE_VALUE, ADDR.EFF_DT)) <= ABS(DATEDIFF(DAY, DD.DATE_VALUE, ADDR.TERM_DT))
							THEN ABS(DATEDIFF(DAY, DD.DATE_VALUE, ADDR.EFF_DT))
						-- else minimum must be from the end of the date range
						ELSE ABS(DATEDIFF(DAY, DD.DATE_VALUE, ADDR.TERM_DT))
					END,
					-- if there is a tie, prioritize 'H' over '1'
					-- H is the home address, 1 is the mailing address if different than the home address
					CASE 
						WHEN ADDR.ADDR_TYPE_CD ='H' THEN 1
						WHEN ADDR.ADDR_TYPE_CD = '1' THEN 2
						ELSE 3
					END
			) AS AddressRanking
		FROM #AllMemberMonths1 MM
			INNER JOIN HPXR.dbo.vwDATE_DIM DD
				ON MM.YEAR_MONTH_DT_KEY = DD.DT_KEY
			LEFT OUTER JOIN HPXR.dbo.vwMEMBER_ADDRESS ADDR
				ON MM.MEM_KEY = ADDR.MEM_KEY
				AND ADDR.ADDR_TYPE_CD IN ('H', '1')
	)

	SELECT *
	INTO #AllMemberMonths2
	FROM CTE1
	WHERE AddressRanking = 1

	DROP TABLE #AllMemberMonths1
	
	--Combine member date with membership by product data and put into output table
	INSERT INTO bi.MillimanHCGInputMemberMonths
	(
		 MemberID
		,MEM_KEY
		,MedicareHIC
		,ContractID
		,YearMo
		,DepCode
		,DOB
		,BenchmarkingAge
		,GrouperGender
		,BenchmarkingGender
		,GrouperLOB
		,BenchmarkingLOB
		,Product
		,MillimanPayerType
		,GroupID
		,GrouperZip
		,BenchmarkingZip
		,Medical
		,Dental
		,Rx
		,Vision
		,MedicalExposure
		,DentalExposure
		,RxExposure
		,VisionExposure
		,PCP
		,UserDefPop1
		,MillimanCohortID
		,ProductID
	)
	SELECT
		 MemberID
		,MM.MEM_KEY
		,CASE 
			WHEN CLIENT_ID = 'GA' THEN HIC_NUM
			ELSE ''
		 END AS MedicareHIC
		,ContractID
		,YearMo
		,CASE 
			WHEN COMP_RELAT_CD = 'M'		THEN 0	--Subscriber
			WHEN COMP_RELAT_CD in ('H','W') THEN 1 --Spouse
			ELSE '2'	--Dependent Child
		 END AS DepCode
		,DOB
		,CASE
			-- if age cannot be determined or born after the end of the record's month (age is negative), benchmarking engine uses '*'
			WHEN MM.BIRTH_DT IS NULL OR CAST(MM.BIRTH_DT AS DATE) > CAST(DATE_VALUE  AS DATE) THEN '*'
			-- YEAR_MONTH_DT_KEY is the integer representation of YYYYMMDD for the last day of the MEMBER_MONTH
			-- subtracting the YYYYMMDD version of the member's birthdate and dividing the difference by 10000 yields
			-- the age in years
			ELSE CAST((YEAR_MONTH_DT_KEY - CAST(CONVERT(VARCHAR(8), MM.BIRTH_DT, 112) AS INT)) / 10000 AS VARCHAR(3))
		 END AS BenchmarkingAge
		,CASE
			WHEN SEX_CD IN ('M', 'F') THEN SEX_CD
			ELSE 'F'
		 END AS GrouperGender
		,CASE
			WHEN SEX_CD IN ('M', 'F') THEN SEX_CD
			ELSE '*'
		 END AS BenchmarkingGender
		,CASE
			WHEN BUS_SEG_1 = 'Medicare' THEN 'ADV'
			WHEN BUS_SEG_1 = 'Medicaid' THEN 'MCD'
			WHEN BUS_SEG_1 = 'Cover All Kids' THEN 'UNK'
			WHEN BUS_SEG_1 = 'Commercial' and  BUS_SEG_3 = 'Individual' THEN 'IND'
			WHEN BUS_SEG_1 = 'Commercial' THEN 'COM'		--all other commercial except individual
		 END AS GrouperLOB,
		 CASE WHEN BUS_SEG_1 in ('Commercial', 'Medicaid', 'Medicare') THEN BUS_SEG_1 END AS BenchmarkingLineOfBusiness
		,CASE 
			WHEN PROD_TYPE_DESC IN ('HMO', 'PPO') THEN PROD_TYPE_DESC
			ELSE 'UNK'
		 END AS Product
		,MCM.MillimanPayerType
		,GroupID
		,CASE 
			-- when zip code is invalid or unknown, then benchmarking engine uses '*'
			WHEN ZIP_CD IS NULL OR LEN(ZIP_CD) < 5 OR ISNUMERIC(LEFT(ZIP_CD, 5)) = 0 THEN ''
			ELSE LEFT(ZIP_CD, 5)
			END AS GrouperZip
		,CASE 
			-- when zip code is invalid or unknown, then benchmarking engine uses '*'
			WHEN ZIP_CD IS NULL OR LEN(ZIP_CD) < 3 OR ISNUMERIC(LEFT(ZIP_CD, 5)) = 0 THEN '*'
			-- Milliman spec only wants first 3 digits
			ELSE LEFT(ZIP_CD, 3)
		END AS BenchmarkingZip3
		,Medical
		,Dental
		,Rx
		,Vision
		 -- there are cases due to bugs in HPXR where exposure can sum to > 1 so handle these cases.
		,CASE 
			WHEN MedicalExposure > 1 THEN 1
			ELSE MedicalExposure 
		 END AS MedicalExposure
		,CASE 
			WHEN DentalExposure > 1 THEN 1
			ELSE DentalExposure 
		 END AS DentalExposure 
		,CASE 
			WHEN RxExposure > 1 THEN 1
			ELSE RxExposure 
		 END AS RxExposure 
		,CASE 
			WHEN VisionExposure > 1 THEN 1
			ELSE VisionExposure 
		 END AS VisionExposure
		,ISNULL(LEFT(PCP.PROV_NAME, 40) , '')
		,CAST(MCM.MillimanCohortID AS VARCHAR(40)) UserDefPop1
		,MCM.MillimanCohortID
		,PROD_ID
	FROM #AllMemberMonths2 MM
		INNER JOIN HPXR.dbo.vwPROVIDER_DIM PCP
			ON MM.ASSIGNED_PCP_PROV_KEY = PCP.PROV_KEY
		LEFT OUTER JOIN bi.MillimanCohortMember MCM
			ON MM.MEM_KEY = MCM.MEM_KEY
			AND MM.YearMo = MCM.YearMonth
	WHERE 
		BUS_SEG_1 IN ('Medicare', 'Medicaid', 'Commercial', 'Cover All Kids')

END
GO



-- ======================================================================================================
-- Author:		James Hanson
-- Create date: 2018-05-25
-- Description:	Pharmacy Claims Extract for Milliman HCG Grouper Software
-- ======================================== MODIFICATION HISTORY ========================================
--	Date:		Author:			Description:
--	2018-05-25	James Hanson	Creation of sproc
--
-- ======================================================================================================
CREATE PROCEDURE [bi].[spMillimanHCGExtractRx]
	@StartYearMonth INT,
	@EndYearMonth INT
AS
BEGIN

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
	SET NOCOUNT ON;

	-- first day of the start year/month
	DECLARE @startDateInt INT =  @StartYearMonth * 100 + 1
	-- last day of the end year/month
	DECLARE @endDateInt INT = CONVERT(INT, (CONVERT(VARCHAR(8), EOMONTH(CONVERT(DATETIME, CONVERT(VARCHAR(8), @EndYearMonth * 100 + 1))), 112)))

	TRUNCATE TABLE bi.MillimanHCGInputPharmacy

	INSERT INTO bi.MillimanHCGInputPharmacy
	SELECT 
		ROW_NUMBER() OVER 
		(
			ORDER BY 
				 rf.FULL_CLAIM_ID
				,CASE
					WHEN rd.RX_CLAIM_TYPE_CD = 'RV' THEN 'R'
					ELSE 'P'
				 END ASC
		) AS SequenceNumber
		,rf.FULL_CLAIM_ID AS ClaimID
		,mem.SUB_ID AS ContractID
		,mem.MEM_DERIVED_ID AS MemberID
		,mem.BIRTH_DT AS DOB
		,mem.SEX_CD AS Gender
		,CONVERT(DATE, CONVERT(VARCHAR(8), RXFILLEDDATEKEY)) AS FromDate
		,CONVERT(DATE, CONVERT(VARCHAR(8), CLAIMPAIDDATEKEY)) AS PaidDate
		,drug.NDC_CODE AS NDC
		,'N' as EncounterFlag
		,CASE 
			WHEN rd.PART_B_IND = 'Y' THEN 'Y' 
			ELSE 'N' 
		 END AS MedicalCovered
		,CASE
			WHEN pharm.PHARMACY_NPI_ID IS NULL OR pharm.PHARMACY_NPI_ID = '' THEN pharm.NCPDP_ID
			ELSE pharm.PHARMACY_NPI_ID
		 END AS ProviderID
		,LEFT(pharm.PHARMACY_POSTAL_CD, 5) AS ProviderZIP
		,'' AS ProviderCounty
		,CASE rd.DELIVERY_METHOD 
			WHEN 'Y' THEN 'M'
			ELSE 'R'
		 END AS MailOrder
		,rf.INGREDIENTAMT AS IngredientCost
		,rf.DISPENSING_FEE_AMT AS DispensingFee
		,rf.SUBMITTEDAMT AS Billed
		,CASE 
			WHEN rf.ALLOWEDAMT = 0 THEN .10 
			ELSE rf.ALLOWEDAMT 
		 END AS Allowed	--set $0 to $0.10 for HCG Grouper to populate this record
		,CASE 
			WHEN rf.PAIDAMT = 0 THEN .10 
			ELSE rf.PAIDAMT 
		 END AS Paid	--set $0 to $0.10 for HCG Grouper to populate this record
		,'' AS COB
		,rf.EXCESS_COPAY_AMT AS Copay
		,rf.COINS_AMT AS Coinsurance
		,rf.DEDUCTIBLE_AMT AS Deductible
		,rf.EXCESS_COPAY_AMT + rf.COINS_AMT + rf.DEDUCTIBLE_AMT AS PatientPay
		,rf.PD_QTY AS Units
		,rf.SUPPLYDAYS AS DaysSupply
		,rf.PD_QTY AS QuantityDispensed
		,'' AS RiskPool
		,'N' AS OON
		,CASE
			WHEN rd.RX_CLAIM_TYPE_CD = 'RV' THEN 'R'
			ELSE 'P'
		 END AS ClaimLineStatus
		,'' AS srcLOB
		,CASE
			WHEN bus.BUS_SEG_1 = 'Medicare' THEN 'ADV'
			WHEN bus.BUS_SEG_1 = 'Medicaid' THEN 'MCD'
			WHEN bus.BUS_SEG_1 = 'Cover All Kids' THEN 'UNK'
			WHEN bus.BUS_SEG_1 = 'Commercial' AND  BUS_SEG_3 = 'Individual' THEN 'IND'
			WHEN bus.BUS_SEG_1 = 'Commercial' THEN 'COM'	--all other commercial except individual
		 END AS LOB
		,'' AS srcProduct
		,'' AS Product
		,g.GRP_ID AS GroupID
		,LEFT(mem.POSTL_CD, 5) AS Zip
		,'' AS County
		,'' AS MemberStatus
		,CAST(MCM.MillimanCohortID AS VARCHAR(40)) AS UserDefPop1
		,'' AS UserDefPop2
		,'' AS UserDefPop3
		,'' AS UserDefNum1
		,'' AS UserDefNum2
		,'' AS UserDefNum3
	FROM HPXR.dbo.vwRXCLAIMLINE_FACT rf
		INNER JOIN HPXR.dbo.vwRXCLAIMLINE_DIM rd
			ON rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
		INNER JOIN HPXR.dbo.vwMEMBER_DIM mem
			ON rf.MEM_KEY = mem.MEM_KEY
		INNER JOIN HPXR.dbo.vwDRUG_DIM drug
			ON rf.DRUG_KEY = drug.DRUG_KEY
		INNER JOIN HPXR.dbo.vwPHARMACY_STORE_DIM pharm
			ON rf.PHARMACY_STORE_KEY = pharm.PHARMACY_STORE_KEY
		INNER JOIN HPXR.dbo.vwGROUP_SUBGRP_DIM g
			ON rf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
		INNER JOIN HPXR.dbo.vwBUS_SEG_DIM bus
			ON rf.BUS_SEG_KEY = bus.BUS_SEG_KEY
		LEFT OUTER JOIN AUX_STAGE.bi.MillimanCohortMember MCM
			ON rf.MEM_KEY = MCM.MEM_KEY
			-- may need to change this to the other date key
			AND rf.RX_WRITTEN_DT_KEY / 100 = MCM.YearMonth
	WHERE
		rf.CLAIMPAIDDATEKEY BETWEEN @startDateInt AND @endDateInt
		AND rf.RXFILLEDDATEKEY BETWEEN @startDateInt AND @endDateInt
		AND g.GRP_ID <> 'G0020040'	--Exclude PS Employees for testing

END
GO



-- =============================================
-- Author:		Bill Vernon
-- Create date: 2/7/2019
-- Description:	Runs the necessary stored procedures to generate data for the Milliman benchmarking and HCG application
--				input files
-- =============================================
CREATE PROCEDURE [bi].[spMillimanRunHcgAndBenchmarking]
	@StartYearMonth INT,
	@EndYearMonth INT
AS
BEGIN
		IF @StartYearMonth IS NULL OR @EndYearMonth IS NULL
			THROW 50000, '@StartYearMonth and @EndYearMonth is required', 1

		IF @StartYearMonth > @EndYearMonth
			THROW 50000, '@StartYearMonth must be less than or equal to @EndYearMonth', 1

		-- this must be run first in order to create the Milliman cohorts and associate the members with the correct cohorts
		EXEC bi.spMillimanGetCohortData @StartYearMonth = @StartYearMonth, @EndYearMonth = @EndYearMonth, @CountingMethod = 'ENDOFMONTH'

		-- generate the data for the HCG member month input file
		EXEC bi.spMillimanHCGExtractMemberMonths @StartYearMonth = @StartYearMonth, @EndYearMonth = @EndYearMonth

		-- generate the data for the HCG claims input file
		EXEC bi.spMillimanHCGExtractClaims @StartYearMonth = @StartYearMonth, @EndYearMonth = @EndYearMonth

		-- generate the data for the HCG pharmacy input file
		EXEC bi.spMillimanHCGExtractRx @StartYearMonth = @StartYearMonth, @EndYearMonth = @EndYearMonth

		-- this must run after the cohort data and the member months data is generated by spMillimanGetCohortData and spMillimanHCGExtractMemberMonths
		EXEC bi.spMillimanBenchmarkingStageCensusData
END
GO

