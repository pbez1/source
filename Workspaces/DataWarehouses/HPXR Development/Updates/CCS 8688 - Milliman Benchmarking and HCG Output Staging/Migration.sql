-- create tables and views necessary to stage the Milliman HCG and Benchmarking output files
USE AUX_STAGE
GO

DROP TABLE IF EXISTS [bi].[MillimanHCGOutputAdmits]
DROP TABLE IF EXISTS [bi].[MillimanHCGOutputClaims]
DROP TABLE IF EXISTS [bi].[MillimanHCGOutputMemberMonths]
DROP TABLE IF EXISTS [bi].[MillimanHCGOutputPharmacy]

USE AUX_DATA
GO

DROP TABLE IF EXISTS [bi].[MillimanBenchmarkingOutput_HCG]
DROP TABLE IF EXISTS [bi].[MillimanBenchmarkingOutput_HCG_Audit]
DROP TABLE IF EXISTS bi.Milliman_HCG_AdmitsOutput
DROP TABLE IF EXISTS bi.Milliman_HCG_ClaimsOutput
DROP TABLE IF EXISTS bi.Milliman_HCG_MemberMonthsOutput
DROP TABLE IF EXISTS bi.Milliman_HCG_PharmacyOutput
DROP TABLE IF EXISTS [bi].[MillimanCohort]

DROP VIEW IF EXISTS dbo.vwMillimanBenchmarkingOutput_HCG
DROP VIEW IF EXISTS dbo.vwMillimanBenchmarkingOutput_HCG_Audit
DROP VIEW IF EXISTS dbo.vwMilliman_HCG_AdmitsOutput
DROP VIEW IF EXISTS dbo.vwMilliman_HCG_ClaimsOutput
DROP VIEW IF EXISTS dbo.vwMilliman_HCG_MemberMonthsOutput
DROP VIEW IF EXISTS dbo.vwMilliman_HCG_PharmacyOutput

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



CREATE TABLE [bi].[MillimanBenchmarkingOutput_HCG](
	[DateFileGenerated] [date] NOT NULL,
	[FileRowNumber] [int] NOT NULL,
	[Filename] [varchar](256) NOT NULL,
	[UDF1] [smallint] NOT NULL,
	[LineOfBusiness] [varchar](10) NOT NULL,
	[Product] [varchar](3) NOT NULL,
	[IncurredYear] [char](10) NOT NULL,
	[SettingOfService] [varchar](50) NULL,
	[HCG] [varchar](4) NULL,
	[HCG_Description] [varchar](60) NULL,
	[ServiceCodeType] [varchar](60) NULL,
	[ServiceCode] [varchar](20) NULL,
	[ServiceCodeDescription] [varchar](60) NULL,
	[MemberMonths] [int] NULL,
	[UtilsCountBasis] [varchar](20) NULL,
	[LineLevelCasePerAdmits_LM] [decimal](20, 6) NULL,
	[CaseLevelCasePerAdmits_LM] [decimal](20, 6) NULL,
	[Utils_LM] [decimal](20, 6) NULL,
	[Billed_LM] [decimal](20, 6) NULL,
	[LowAllowed_LM] [decimal](20, 6) NULL,
	[AverageAllowed_LM] [decimal](20, 6) NULL,
	[HighAllowed_LM] [decimal](20, 6) NULL,
	[Copay_LM] [decimal](20, 6) NULL,
	[LowPaid_LM] [decimal](20, 6) NULL,
	[AveragePaid_LM] [decimal](20, 6) NULL,
	[HighPaid_LM] [decimal](20, 6) NULL,
	[LineLevelCasePerAdmits_WM] [decimal](20, 6) NULL,
	[CaseLevelCasePerAdmits_WM] [decimal](20, 6) NULL,
	[Utils_WM] [decimal](20, 6) NULL,
	[Billed_WM] [decimal](20, 6) NULL,
	[LowAllowed_WM] [decimal](20, 6) NULL,
	[AverageAllowed_WM] [decimal](20, 6) NULL,
	[HighAllowed_WM] [decimal](20, 6) NULL,
	[Copay_WM] [decimal](20, 6) NULL,
	[LowPaid_WM] [decimal](20, 6) NULL,
	[AveragePaid_WM] [decimal](20, 6) NULL,
	[HighPaid_WM] [decimal](20, 6) NULL,
	[LineLevelCasePerAdmitsTarget] [decimal](20, 6) NULL,
	[CaseLevelCasePerAdmitsTarget] [decimal](20, 6) NULL,
	[UtilsTarget] [decimal](20, 6) NULL,
	[BilledTarget] [decimal](20, 6) NULL,
	[LowAllowedTarget] [decimal](20, 6) NULL,
	[AverageAllowedTarget] [decimal](20, 6) NULL,
	[HighAllowedTarget] [decimal](20, 6) NULL,
	[CopayTarget] [decimal](20, 6) NULL,
	[LowPaidTarget] [decimal](20, 6) NULL,
	[AveragePaidTarget] [decimal](20, 6) NULL,
	[HighPaidTarget] [decimal](20, 6) NULL,
 CONSTRAINT [PK_MillimanBenchmarkingOutput_HCG] PRIMARY KEY CLUSTERED 
(
	[FileRowNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [bi].[MillimanBenchmarkingOutput_HCG]  WITH NOCHECK ADD  CONSTRAINT [FK_MillimanBenchmarkingOutput_HCG_MillimanBenchmarkingOutput_HCG] FOREIGN KEY([UDF1])
REFERENCES [bi].[MillimanCohort] ([MillimanCohortID])
GO

ALTER TABLE [bi].[MillimanBenchmarkingOutput_HCG] CHECK CONSTRAINT [FK_MillimanBenchmarkingOutput_HCG_MillimanBenchmarkingOutput_HCG]
GO



CREATE TABLE [bi].[MillimanBenchmarkingOutput_HCG_Audit](
	[DateFileGenerated] [date] NOT NULL,
	[FileRowNumber] [int] NOT NULL,
	[Filename] [varchar](256) NOT NULL,
	[UDF1] [smallint] NOT NULL,
	[LineOfBusiness] [varchar](10) NOT NULL,
	[Product] [varchar](3) NOT NULL,
	[IncurredYear] [char](4) NOT NULL,
	[MemberMonths] [int] NOT NULL,
	[SettingOfService] [varchar](30) NULL,
	[HCG] [varchar](4) NULL,
	[AdmitsStarting_LM] [decimal](20, 6) NULL,
	[AdmitsTrendAdjustment_LM] [decimal](20, 6) NULL,
	[AdmitsAreaAdjustment_LM] [decimal](20, 6) NULL,
	[AdmitsAgeSexAdjustment_LM] [decimal](20, 6) NULL,
	[AdmitsBenefitsAdjustment_LM] [decimal](20, 6) NULL,
	[AdmitsRiskAdjustment_LM] [decimal](20, 6) NULL,
	[AdmitsFinal_LM] [decimal](20, 6) NULL,
	[UtilsStarting_LM] [decimal](20, 6) NULL,
	[UtilsTrendAdjustment_LM] [decimal](20, 6) NULL,
	[UtilsAreaAdjustment_LM] [decimal](20, 6) NULL,
	[UtilsAgeSexAdjustment_LM] [decimal](20, 6) NULL,
	[UtilsBenefitsAdjustment_LM] [decimal](20, 6) NULL,
	[UtilsRiskAdjustment_LM] [decimal](20, 6) NULL,
	[UtilsFinal_LM] [decimal](20, 6) NULL,
	[BilledStarting_LM] [decimal](20, 6) NULL,
	[BilledTrendAdjustment_LM] [decimal](20, 6) NULL,
	[BilledAreaAdjustment_LM] [decimal](20, 6) NULL,
	[BilledAgeSexAdjustment_LM] [decimal](20, 6) NULL,
	[BilledFinal_LM] [decimal](20, 6) NULL,
	[BPMPM_LM] [decimal](20, 6) NULL,
	[AdmitsStarting_WM] [decimal](20, 6) NULL,
	[AdmitsTrendAdjustment_WM] [decimal](20, 6) NULL,
	[AdmitsAreaAdjustment_WM] [decimal](20, 6) NULL,
	[AdmitsAgeSexAdjustment_WM] [decimal](20, 6) NULL,
	[AdmitsBenefitsAdjustment_WM] [decimal](20, 6) NULL,
	[AdmitsRiskAdjustment_WM] [decimal](20, 6) NULL,
	[AdmitsFinal_WM] [decimal](20, 6) NULL,
	[UtilsStarting_WM] [decimal](20, 6) NULL,
	[UtilsTrendAdjustment_WM] [decimal](20, 6) NULL,
	[UtilsAreaAdjustment_WM] [decimal](20, 6) NULL,
	[UtilsAgeSexAdjustment_WM] [decimal](20, 6) NULL,
	[UtilsBenefitsAdjustment_WM] [decimal](20, 6) NULL,
	[UtilsRiskAdjustment_WM] [decimal](20, 6) NULL,
	[UtilsFinal_WM] [decimal](20, 6) NULL,
	[BilledStarting_WM] [decimal](20, 6) NULL,
	[BilledWellManagedIntensity_Factor] [decimal](20, 6) NULL,
	[BilledFinal_WM] [decimal](20, 6) NULL,
	[BPMPM_WM] [decimal](20, 6) NULL,
	[LowDiscount] [decimal](20, 6) NULL,
	[AverageDiscount] [decimal](20, 6) NULL,
	[HighDiscount] [decimal](20, 6) NULL,
	[Low_APMPM_LM] [decimal](20, 6) NULL,
	[Average_APMPM_LM] [decimal](20, 6) NULL,
	[High_APMPM_LM] [decimal](20, 6) NULL,
	[Copay_LM] [decimal](20, 6) NULL,
	[Low_OCS_LM] [decimal](20, 6) NULL,
	[Average_OCS_LM] [decimal](20, 6) NULL,
	[High_OCS_LM] [decimal](20, 6) NULL,
	[Low_PPMPM_LM] [decimal](20, 6) NULL,
	[Average_PPMPM_LM] [decimal](20, 6) NULL,
	[High_PPMPM_LM] [decimal](20, 6) NULL,
	[Low_APMPM_WM] [decimal](20, 6) NULL,
	[Average_APMPM_WM] [decimal](20, 6) NULL,
	[High_APMPM_WM] [decimal](20, 6) NULL,
	[Copay_WM] [decimal](20, 6) NULL,
	[Low_OCS_WM] [decimal](20, 6) NULL,
	[Average_OCS_WM] [decimal](20, 6) NULL,
	[High_OCS_WM] [decimal](20, 6) NULL,
	[Low_PPMPM_WM] [decimal](20, 6) NULL,
	[Average_PPMPM_WM] [decimal](20, 6) NULL,
	[High_PPMPM_WM] [decimal](20, 6) NULL,
 CONSTRAINT [PK_MillimanBenchmarkingOutput_HCG_Audit] PRIMARY KEY CLUSTERED 
(
	[FileRowNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [bi].[MillimanBenchmarkingOutput_HCG_Audit]  WITH NOCHECK ADD  CONSTRAINT [FK_MillimanBenchmarkingOutput_HCG_Audit_MillimanCohort] FOREIGN KEY([UDF1])
REFERENCES [bi].[MillimanCohort] ([MillimanCohortID])
GO

ALTER TABLE [bi].[MillimanBenchmarkingOutput_HCG_Audit] CHECK CONSTRAINT [FK_MillimanBenchmarkingOutput_HCG_Audit_MillimanCohort]
GO



CREATE TABLE [bi].[Milliman_HCG_AdmitsOutput](
	[FileGeneratedDate] [date] NOT NULL,
	[FileRowNumber] [int] NOT NULL,
	[CaseAdmitID] [varchar](69) NULL,
	[ContractID] [varchar](30) NULL,
	[MemberID] [varchar](40) NULL,
	[ProviderID] [varchar](40) NULL,
	[AdmitDate] [date] NULL,
	[DischargeDate] [date] NULL,
	[LOS] [decimal](9, 2) NULL,
	[ICD_Version] [char](2) NULL,
	[AdmitDiag] [varchar](7) NULL,
	[ICD_Diag1] [varchar](7) NULL,
	[ICD_Diag2] [varchar](7) NULL,
	[ICD_Diag3] [varchar](7) NULL,
	[ICD_Diag4] [varchar](7) NULL,
	[ICD_Diag5] [varchar](7) NULL,
	[ICD_Diag6] [varchar](7) NULL,
	[ICD_Diag7] [varchar](7) NULL,
	[ICD_Diag8] [varchar](7) NULL,
	[ICD_Diag9] [varchar](7) NULL,
	[ICD_Diag10] [varchar](7) NULL,
	[ICD_Diag11] [varchar](7) NULL,
	[ICD_Diag12] [varchar](7) NULL,
	[ICD_Diag13] [varchar](7) NULL,
	[ICD_Diag14] [varchar](7) NULL,
	[ICD_Diag15] [varchar](7) NULL,
	[ICD_Diag16] [varchar](7) NULL,
	[ICD_Diag17] [varchar](7) NULL,
	[ICD_Diag18] [varchar](7) NULL,
	[ICD_Diag19] [varchar](7) NULL,
	[ICD_Diag20] [varchar](7) NULL,
	[ICD_Diag21] [varchar](7) NULL,
	[ICD_Diag22] [varchar](7) NULL,
	[ICD_Diag23] [varchar](7) NULL,
	[ICD_Diag24] [varchar](7) NULL,
	[ICD_Diag25] [varchar](7) NULL,
	[ICD_Diag26] [varchar](7) NULL,
	[ICD_Diag27] [varchar](7) NULL,
	[ICD_Diag28] [varchar](7) NULL,
	[ICD_Diag29] [varchar](7) NULL,
	[ICD_Diag30] [varchar](7) NULL,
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
	[ICD_Proc1] [varchar](7) NULL,
	[ICD_Proc2] [varchar](7) NULL,
	[ICD_Proc3] [varchar](7) NULL,
	[ICD_Proc4] [varchar](7) NULL,
	[ICD_Proc5] [varchar](7) NULL,
	[ICD_Proc6] [varchar](7) NULL,
	[ICD_Proc7] [varchar](7) NULL,
	[ICD_Proc8] [varchar](7) NULL,
	[ICD_Proc9] [varchar](7) NULL,
	[ICD_Proc10] [varchar](7) NULL,
	[ICD_Proc11] [varchar](7) NULL,
	[ICD_Proc12] [varchar](7) NULL,
	[ICD_Proc13] [varchar](7) NULL,
	[ICD_Proc14] [varchar](7) NULL,
	[ICD_Proc15] [varchar](7) NULL,
	[ICD_Proc16] [varchar](7) NULL,
	[ICD_Proc17] [varchar](7) NULL,
	[ICD_Proc18] [varchar](7) NULL,
	[ICD_Proc19] [varchar](7) NULL,
	[ICD_Proc20] [varchar](7) NULL,
	[ICD_Proc21] [varchar](7) NULL,
	[ICD_Proc22] [varchar](7) NULL,
	[ICD_Proc23] [varchar](7) NULL,
	[ICD_Proc24] [varchar](7) NULL,
	[ICD_Proc25] [varchar](7) NULL,
	[ICD_Proc26] [varchar](7) NULL,
	[ICD_Proc27] [varchar](7) NULL,
	[ICD_Proc28] [varchar](7) NULL,
	[ICD_Proc29] [varchar](7) NULL,
	[ICD_Proc30] [varchar](7) NULL,
	[DischargeStatus] [char](2) NULL,
	[AdmitSource] [char](3) NULL,
	[AdmitType] [char](1) NULL,
	[DOB] [date] NULL,
	[Gender] [char](1) NULL,
	[MR_Billed] [decimal](9, 2) NULL,
	[MR_Allowed] [decimal](9, 2) NULL,
	[MR_PatientPay] [decimal](9, 2) NULL,
	[COB] [decimal](9, 2) NULL,
	[MR_Paid] [decimal](9, 2) NULL,
	[MS_DRG] [char](3) NULL,
	[MDC] [char](3) NULL,
	[CMS_ErrorCode] [char](2) NULL,
	[YearMonth] [int] NULL,
	[MR_LineCase] [char](4) NULL,
	[MR_UnitsDays] [decimal](19, 6) NULL,
	[DaysMatchBasis] [char](2) NULL,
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
	[ObservationFlag] [bit] NULL,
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
	[HCG_Indicator] [char](1) NULL,
	[MemberAgeBand] [char](5) NULL,
	[ContractAgeBand] [char](5) NULL,
	[HCG_AgeBand] [char](5) NULL,
	[DemographicGroup] [varchar](11) NULL,
	[EligAnchorFlag_HWR] [bit] NULL,
	[EligAnchorFlag_IPF] [bit] NULL,
	[AnchorAdmitFlag] [bit] NULL,
	[ReadmitFlag] [bit] NULL,
	[ReadmitID] [varchar](69) NULL,
	[AnchorAdmitID] [varchar](69) NULL,
 CONSTRAINT [PK_Milliman_HCG_AdmitsOutput] PRIMARY KEY CLUSTERED 
(
	[FileRowNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



CREATE TABLE [bi].[Milliman_HCG_ClaimsOutput](
	[FileGeneratedDate] [date] NOT NULL,
	[FileRowNumber] [int] NOT NULL,
	[SequenceNumber] [bigint] NOT NULL,
	[ClaimID] [varchar](60) NOT NULL,
	[LineNum] [char](3) NULL,
	[ContractID] [varchar](30) NULL,
	[MemberID] [varchar](40) NULL,
	[DOB] [date] NULL,
	[Gender] [char](1) NULL,
	[FromDate] [date] NULL,
	[ToDate] [date] NULL,
	[AdmitDate] [date] NULL,
	[DischargeDate] [date] NULL,
	[PaidDate] [date] NULL,
	[DRG] [char](3) NULL,
	[DRG_Version] [char](5) NULL,
	[RevenueCode] [char](4) NULL,
	[HCPCS] [char](5) NULL,
	[Modifier] [char](2) NULL,
	[Modifier2] [char](2) NULL,
	[SourcePlaceOfServiceCode] [varchar](10) NULL,
	[PlaceOfServiceCode] [char](2) NULL,
	[SourceSpecialtyCode] [varchar](30) NULL,
	[SpecialtyCode] [char](2) NULL,
	[EncounterFlag] [char](1) NULL,
	[ProviderID] [varchar](40) NULL,
	[ProviderZip] [char](5) NULL,
	[ProviderCounty] [char](5) NULL,
	[MedicareID] [varchar](40) NULL,
	[BillType] [char](3) NULL,
	[AdmitSource] [char](3) NULL,
	[AdmitType] [char](1) NULL,
	[Billed] [decimal](12, 2) NULL,
	[Allowed] [decimal](12, 2) NULL,
	[Paid] [decimal](12, 2) NULL,
	[COB] [decimal](12, 2) NULL,
	[Copay] [decimal](12, 2) NULL,
	[Coinsurance] [decimal](12, 2) NULL,
	[Deductible] [decimal](12, 2) NULL,
	[PatientPay] [decimal](12, 2) NULL,
	[Days] [int] NULL,
	[Units] [decimal](19, 6) NULL,
	[DischargeStatus] [char](2) NULL,
	[ICD_Version] [char](2) NULL,
	[AdmitDiagnosis] [varchar](7) NULL,
	[ICD_Diag1] [varchar](7) NULL,
	[ICD_Diag2] [varchar](7) NULL,
	[ICD_Diag3] [varchar](7) NULL,
	[ICD_Diag4] [varchar](7) NULL,
	[ICD_Diag5] [varchar](7) NULL,
	[ICD_Diag6] [varchar](7) NULL,
	[ICD_Diag7] [varchar](7) NULL,
	[ICD_Diag8] [varchar](7) NULL,
	[ICD_Diag9] [varchar](7) NULL,
	[ICD_Diag10] [varchar](7) NULL,
	[ICD_Diag11] [varchar](7) NULL,
	[ICD_Diag12] [varchar](7) NULL,
	[ICD_Diag13] [varchar](7) NULL,
	[ICD_Diag14] [varchar](7) NULL,
	[ICD_Diag15] [varchar](7) NULL,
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
	[ICD_Proc1] [varchar](7) NULL,
	[ICD_Proc2] [varchar](7) NULL,
	[ICD_Proc3] [varchar](7) NULL,
	[ICD_Proc4] [varchar](7) NULL,
	[ICD_Proc5] [varchar](7) NULL,
	[ICD_Proc6] [varchar](7) NULL,
	[ICD_Proc7] [varchar](7) NULL,
	[ICD_Proc8] [varchar](7) NULL,
	[ICD_Proc9] [varchar](7) NULL,
	[ICD_Proc10] [varchar](7) NULL,
	[ICD_Proc11] [varchar](7) NULL,
	[ICD_Proc12] [varchar](7) NULL,
	[ICD_Proc13] [varchar](7) NULL,
	[ICD_Proc14] [varchar](7) NULL,
	[ICD_Proc15] [varchar](7) NULL,
	[RiskPool] [varchar](40) NULL,
	[OutOfNetworkIndicator] [char](1) NULL,
	[ClaimLineStatus] [char](1) NULL,
	[SourceLineOfBusiness] [varchar](10) NULL,
	[LineOfBusiness] [char](3) NULL,
	[SourceProduct] [varchar](40) NULL,
	[Product] [char](3) NULL,
	[GroupID] [varchar](40) NULL,
	[MemberZip] [char](5) NULL,
	[MemberCounty] [char](5) NULL,
	[MemberStatus] [varchar](40) NULL,
	[UserDefPop1] [smallint] NULL,
	[UserDefPop2] [varchar](40) NULL,
	[UserDefPop3] [varchar](40) NULL,
	[UserDefNum1] [decimal](19, 6) NULL,
	[UserDefNum2] [decimal](19, 6) NULL,
	[UserDefNum3] [decimal](19, 6) NULL,
	[YearMonth] [int] NULL,
	[PaidMonth] [int] NULL,
	[State] [char](2) NULL,
	[MSA] [char](5) NULL,
	[ExclusionCode] [char](2) NULL,
	[PartialYearGroup] [bit] NULL,
	[MedicareCovered] [bit] NULL,
	[HCG_Indicator] [char](1) NULL,
	[MemberAgeBand] [char](5) NULL,
	[ContractAgeBand] [char](5) NULL,
	[HCG_AgeBand] [char](5) NULL,
	[DemographicGroup] [varchar](11) NULL,
	[Industry] [varchar](6) NULL,
	[PCP] [varchar](40) NULL,
	[ManagedPopulation] [varchar](40) NULL,
	[MS_DRG] [char](3) NULL,
	[CMS_ErrorCode] [char](2) NULL,
	[CaseAdmitID] [varchar](69) NULL,
	[MR_Line] [char](4) NULL,
	[MR_LineDet] [varchar](7) NULL,
	[MR_LineCase] [char](4) NULL,
	[PBP_Line] [char](5) NULL,
	[MA_Line] [char](2) NULL,
	[MA_LineDet] [char](4) NULL,
	[SpecType] [char](4) NULL,
	[FacilityCaseID] [varchar](69) NULL,
	[MR_CasesAdmits] [smallint] NULL,
	[MR_UnitsDays] [decimal](19, 6) NULL,
	[MR_Procs] [smallint] NULL,
	[MR_CasesAdmitsPatientPay] [smallint] NULL,
	[MR_UnitsDaysPatientPay] [decimal](19, 6) NULL,
	[MR_ProcsPatientPay] [smallint] NULL,
	[MR_Billed] [decimal](10, 2) NULL,
	[MR_Allowed] [decimal](10, 2) NULL,
	[MR_Paid] [decimal](10, 2) NULL,
	[MR_Copay] [decimal](10, 2) NULL,
	[MR_Coinsurance] [decimal](10, 2) NULL,
	[MR_Deductible] [decimal](10, 2) NULL,
	[MR_PatientPay] [decimal](10, 2) NULL,
	[PBP_CasesAdmits] [smallint] NULL,
	[PBP_CasesAdmitsPatientPay] [smallint] NULL,
 CONSTRAINT [PK_Milliman_HCG_ClaimsOutput] PRIMARY KEY CLUSTERED 
(
	[FileRowNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [bi].[Milliman_HCG_ClaimsOutput]  WITH NOCHECK ADD  CONSTRAINT [FK_Milliman_HCG_ClaimsOutput_MillimanCohort] FOREIGN KEY([UserDefPop1])
REFERENCES [bi].[MillimanCohort] ([MillimanCohortID])
GO

ALTER TABLE [bi].[Milliman_HCG_ClaimsOutput] CHECK CONSTRAINT [FK_Milliman_HCG_ClaimsOutput_MillimanCohort]
GO



CREATE TABLE [bi].[Milliman_HCG_MemberMonthsOutput](
	[FileGeneratedDate] [date] NOT NULL,
	[FileRowNumber] [int] NOT NULL,
	[MemberID] [varchar](40) NULL,
	[MedicareHIC] [varchar](40) NULL,
	[ContractID] [varchar](30) NULL,
	[YearMonth] [int] NULL,
	[DepCode] [smallint] NULL,
	[DateOfBirth] [date] NULL,
	[Gender] [char](1) NULL,
	[SourceLineOfBusiness] [varchar](10) NULL,
	[LineOfBusiness] [char](3) NULL,
	[SourceProduct] [varchar](40) NULL,
	[Product] [char](3) NULL,
	[GroupID] [varchar](40) NULL,
	[Zip] [char](5) NULL,
	[County] [char](5) NULL,
	[Industry] [varchar](6) NULL,
	[Medical] [smallint] NULL,
	[Dental] [smallint] NULL,
	[Rx] [smallint] NULL,
	[Vision] [smallint] NULL,
	[Capitation] [decimal](12, 2) NULL,
	[Capitation1] [decimal](12, 2) NULL,
	[Capitation2] [decimal](12, 2) NULL,
	[Capitation3] [decimal](12, 2) NULL,
	[Capitation4] [decimal](12, 2) NULL,
	[Capitation5] [decimal](12, 2) NULL,
	[Premium] [decimal](12, 2) NULL,
	[PremiumMedical] [decimal](12, 2) NULL,
	[PremiumDrug] [decimal](12, 2) NULL,
	[PremiumVision] [decimal](12, 2) NULL,
	[PremiumDental] [decimal](12, 2) NULL,
	[Expense] [decimal](12, 2) NULL,
	[Expense1] [decimal](12, 2) NULL,
	[Expense2] [decimal](12, 2) NULL,
	[Expense3] [decimal](12, 2) NULL,
	[Expense4] [decimal](12, 2) NULL,
	[Expense5] [decimal](12, 2) NULL,
	[AgeSex] [decimal](19, 6) NULL,
	[PCP] [varchar](40) NULL,
	[ManagedPopulation] [varchar](40) NULL,
	[RiskScore] [decimal](19, 6) NULL,
	[MemberStatus] [varchar](40) NULL,
	[UserDefPop1] [smallint] NULL,
	[UserDefPop2] [varchar](40) NULL,
	[UserDefPop3] [varchar](40) NULL,
	[State] [char](2) NULL,
	[MSA] [char](5) NULL,
	[ExclusionCode] [char](2) NULL,
	[PartialYearGroup] [bit] NULL,
	[HCG_Indicator] [char](1) NULL,
	[MemberAgeBand] [char](5) NULL,
	[ContractAgeBand] [char](5) NULL,
	[HCG_AgeBand] [char](5) NULL,
	[DemographicGroup] [varchar](11) NULL,
 CONSTRAINT [PK_Milliman_HCG_MemberMonthsOutput] PRIMARY KEY CLUSTERED 
(
	[FileRowNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [bi].[Milliman_HCG_MemberMonthsOutput]  WITH NOCHECK ADD  CONSTRAINT [FK_Milliman_HCG_MemberMonthsOutput_MillimanCohort] FOREIGN KEY([UserDefPop1])
REFERENCES [bi].[MillimanCohort] ([MillimanCohortID])
GO

ALTER TABLE [bi].[Milliman_HCG_MemberMonthsOutput] CHECK CONSTRAINT [FK_Milliman_HCG_MemberMonthsOutput_MillimanCohort]
GO



CREATE TABLE [bi].[Milliman_HCG_PharmacyOutput](
	[FileGeneratedDate] [date] NOT NULL,
	[FileRowNumber] [int] NOT NULL,
	[SequenceNumber] [bigint] NOT NULL,
	[ClaimID] [varchar](60) NOT NULL,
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
	[ProviderZip] [char](5) NULL,
	[ProviderCounty] [char](5) NULL,
	[MailOrder] [char](1) NULL,
	[IngredientCost] [decimal](12, 2) NULL,
	[DispensingFee] [decimal](12, 2) NULL,
	[Billed] [decimal](12, 2) NULL,
	[Allowed] [decimal](12, 2) NULL,
	[Paid] [decimal](12, 2) NULL,
	[COB] [decimal](12, 2) NULL,
	[Copay] [decimal](12, 2) NULL,
	[Coinsurance] [decimal](12, 2) NULL,
	[Deductible] [decimal](12, 2) NULL,
	[PatientPay] [decimal](12, 2) NULL,
	[Units] [decimal](19, 6) NULL,
	[DaysSupply] [int] NULL,
	[QuantityDispensed] [decimal](19, 6) NULL,
	[RiskPool] [varchar](40) NULL,
	[OutOfNetworkIndicator] [char](1) NULL,
	[ClaimLineStatus] [char](1) NULL,
	[SourceLineOfBusiness] [varchar](10) NULL,
	[LineOfBusiness] [char](3) NULL,
	[SourceProduct] [varchar](40) NULL,
	[Product] [char](3) NULL,
	[GroupID] [varchar](40) NULL,
	[MemberZip] [char](5) NULL,
	[MemberCounty] [char](5) NULL,
	[MemberStatus] [varchar](40) NULL,
	[UserDefPop1] [smallint] NULL,
	[UserDefPop2] [varchar](40) NULL,
	[UserDefPop3] [varchar](40) NULL,
	[UserDefNum1] [decimal](19, 6) NULL,
	[UserDefNum2] [decimal](19, 6) NULL,
	[UserDefNum3] [decimal](19, 6) NULL,
	[YearMonth] [int] NULL,
	[PaidMonth] [int] NULL,
	[State] [char](2) NULL,
	[MSA] [char](5) NULL,
	[ExclusionCode] [char](2) NULL,
	[PartialYearGroup] [bit] NULL,
	[MedicareCovered] [bit] NULL,
	[HCG_Indicator] [char](1) NULL,
	[MemberAgeBand] [char](5) NULL,
	[ContractAgeBand] [char](5) NULL,
	[HCG_AgeBand] [char](5) NULL,
	[DemographicGroup] [varchar](11) NULL,
	[Industry] [varchar](6) NULL,
	[PCP] [varchar](40) NULL,
	[ManagedPopulation] [varchar](40) NULL,
	[CaseAdmitID] [varchar](69) NULL,
	[MR_Line] [char](4) NULL,
	[MR_LineDet] [varchar](7) NULL,
	[MR_LineCase] [char](4) NULL,
	[PBP_Line] [char](5) NULL,
	[MA_Line] [char](2) NULL,
	[MA_LineDet] [char](4) NULL,
	[MR_UnitsDays] [decimal](19, 6) NULL,
	[MR_Procs] [smallint] NULL,
	[MR_UnitsDaysPatientPay] [decimal](19, 6) NULL,
	[MR_ProcsPatientPay] [smallint] NULL,
	[MR_Billed] [decimal](10, 2) NULL,
	[MR_Allowed] [decimal](10, 2) NULL,
	[MR_Paid] [decimal](10, 2) NULL,
	[MR_Copay] [decimal](10, 2) NULL,
	[MR_Coinsurance] [decimal](10, 2) NULL,
	[MR_Deductible] [decimal](10, 2) NULL,
	[MR_PatientPay] [decimal](10, 2) NULL,
 CONSTRAINT [PK_Milliman_HCG_PharmacyOutput] PRIMARY KEY CLUSTERED 
(
	[FileRowNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [bi].[Milliman_HCG_PharmacyOutput]  WITH NOCHECK ADD  CONSTRAINT [FK_Milliman_HCG_PharmacyOutput_MillimanCohort] FOREIGN KEY([UserDefPop1])
REFERENCES [bi].[MillimanCohort] ([MillimanCohortID])
GO

ALTER TABLE [bi].[Milliman_HCG_PharmacyOutput] CHECK CONSTRAINT [FK_Milliman_HCG_PharmacyOutput_MillimanCohort]
GO



CREATE VIEW dbo.vwMillimanBenchmarkingOutput_HCG AS

	SELECT 
		 [UDF1] AS MillimanCohortID -- duplicate column so it's obvious this is the foreign key
		,[DateFileGenerated]
		,[FileRowNumber]
		,[Filename]
		,[UDF1]
		,[LineOfBusiness]
		,[Product]
		,[IncurredYear]
		,[SettingOfService]
		,[HCG]
		,[HCG_Description]
		,[ServiceCodeType]
		,[ServiceCode]
		,[ServiceCodeDescription]
		,[MemberMonths]
		,[UtilsCountBasis]
		,[LineLevelCasePerAdmits_LM]
		,[CaseLevelCasePerAdmits_LM]
		,[Utils_LM]
		,[Billed_LM]
		,[LowAllowed_LM]
		,[AverageAllowed_LM]
		,[HighAllowed_LM]
		,[Copay_LM]
		,[LowPaid_LM]
		,[AveragePaid_LM]
		,[HighPaid_LM]
		,[LineLevelCasePerAdmits_WM]
		,[CaseLevelCasePerAdmits_WM]
		,[Utils_WM]
		,[Billed_WM]
		,[LowAllowed_WM]
		,[AverageAllowed_WM]
		,[HighAllowed_WM]
		,[Copay_WM]
		,[LowPaid_WM]
		,[AveragePaid_WM]
		,[HighPaid_WM]
		,[LineLevelCasePerAdmitsTarget]
		,[CaseLevelCasePerAdmitsTarget]
		,[UtilsTarget]
		,[BilledTarget]
		,[LowAllowedTarget]
		,[AverageAllowedTarget]
		,[HighAllowedTarget]
		,[CopayTarget]
		,[LowPaidTarget]
		,[AveragePaidTarget]
		,[HighPaidTarget]
	FROM [bi].[MillimanBenchmarkingOutput_HCG]

GO

CREATE VIEW dbo.vwMillimanBenchmarkingOutput_HCG_Audit AS

	SELECT 
		 [UDF1] AS MillimanCohortID -- duplicate column so it's obvious this is the foreign key
		,[DateFileGenerated]
		,[FileRowNumber]
		,[Filename]
		,[UDF1]
		,[LineOfBusiness]
		,[Product]
		,[IncurredYear]
		,[MemberMonths]
		,[SettingOfService]
		,[HCG]
		,[AdmitsStarting_LM]
		,[AdmitsTrendAdjustment_LM]
		,[AdmitsAreaAdjustment_LM]
		,[AdmitsAgeSexAdjustment_LM]
		,[AdmitsBenefitsAdjustment_LM]
		,[AdmitsRiskAdjustment_LM]
		,[AdmitsFinal_LM]
		,[UtilsStarting_LM]
		,[UtilsTrendAdjustment_LM]
		,[UtilsAreaAdjustment_LM]
		,[UtilsAgeSexAdjustment_LM]
		,[UtilsBenefitsAdjustment_LM]
		,[UtilsRiskAdjustment_LM]
		,[UtilsFinal_LM]
		,[BilledStarting_LM]
		,[BilledTrendAdjustment_LM]
		,[BilledAreaAdjustment_LM]
		,[BilledAgeSexAdjustment_LM]
		,[BilledFinal_LM]
		,[BPMPM_LM]
		,[AdmitsStarting_WM]
		,[AdmitsTrendAdjustment_WM]
		,[AdmitsAreaAdjustment_WM]
		,[AdmitsAgeSexAdjustment_WM]
		,[AdmitsBenefitsAdjustment_WM]
		,[AdmitsRiskAdjustment_WM]
		,[AdmitsFinal_WM]
		,[UtilsStarting_WM]
		,[UtilsTrendAdjustment_WM]
		,[UtilsAreaAdjustment_WM]
		,[UtilsAgeSexAdjustment_WM]
		,[UtilsBenefitsAdjustment_WM]
		,[UtilsRiskAdjustment_WM]
		,[UtilsFinal_WM]
		,[BilledStarting_WM]
		,[BilledWellManagedIntensity_Factor]
		,[BilledFinal_WM]
		,[BPMPM_WM]
		,[LowDiscount]
		,[AverageDiscount]
		,[HighDiscount]
		,[Low_APMPM_LM]
		,[Average_APMPM_LM]
		,[High_APMPM_LM]
		,[Copay_LM]
		,[Low_OCS_LM]
		,[Average_OCS_LM]
		,[High_OCS_LM]
		,[Low_PPMPM_LM]
		,[Average_PPMPM_LM]
		,[High_PPMPM_LM]
		,[Low_APMPM_WM]
		,[Average_APMPM_WM]
		,[High_APMPM_WM]
		,[Copay_WM]
		,[Low_OCS_WM]
		,[Average_OCS_WM]
		,[High_OCS_WM]
		,[Low_PPMPM_WM]
		,[Average_PPMPM_WM]
		,[High_PPMPM_WM]
	FROM [bi].[MillimanBenchmarkingOutput_HCG_Audit]

GO



CREATE VIEW dbo.vwMilliman_HCG_AdmitsOutput AS

	SELECT 
		 [FileGeneratedDate]
		,[FileRowNumber]
		,[CaseAdmitID]
		,[ContractID]
		,[MemberID]
		,[ProviderID]
		,[AdmitDate]
		,[DischargeDate]
		,[LOS]
		,[ICD_Version]
		,[AdmitDiag]
		,[ICD_Diag1]
		,[ICD_Diag2]
		,[ICD_Diag3]
		,[ICD_Diag4]
		,[ICD_Diag5]
		,[ICD_Diag6]
		,[ICD_Diag7]
		,[ICD_Diag8]
		,[ICD_Diag9]
		,[ICD_Diag10]
		,[ICD_Diag11]
		,[ICD_Diag12]
		,[ICD_Diag13]
		,[ICD_Diag14]
		,[ICD_Diag15]
		,[ICD_Diag16]
		,[ICD_Diag17]
		,[ICD_Diag18]
		,[ICD_Diag19]
		,[ICD_Diag20]
		,[ICD_Diag21]
		,[ICD_Diag22]
		,[ICD_Diag23]
		,[ICD_Diag24]
		,[ICD_Diag25]
		,[ICD_Diag26]
		,[ICD_Diag27]
		,[ICD_Diag28]
		,[ICD_Diag29]
		,[ICD_Diag30]
		,[POA1]
		,[POA2]
		,[POA3]
		,[POA4]
		,[POA5]
		,[POA6]
		,[POA7]
		,[POA8]
		,[POA9]
		,[POA10]
		,[POA11]
		,[POA12]
		,[POA13]
		,[POA14]
		,[POA15]
		,[POA16]
		,[POA17]
		,[POA18]
		,[POA19]
		,[POA20]
		,[POA21]
		,[POA22]
		,[POA23]
		,[POA24]
		,[POA25]
		,[POA26]
		,[POA27]
		,[POA28]
		,[POA29]
		,[POA30]
		,[ICD_Proc1]
		,[ICD_Proc2]
		,[ICD_Proc3]
		,[ICD_Proc4]
		,[ICD_Proc5]
		,[ICD_Proc6]
		,[ICD_Proc7]
		,[ICD_Proc8]
		,[ICD_Proc9]
		,[ICD_Proc10]
		,[ICD_Proc11]
		,[ICD_Proc12]
		,[ICD_Proc13]
		,[ICD_Proc14]
		,[ICD_Proc15]
		,[ICD_Proc16]
		,[ICD_Proc17]
		,[ICD_Proc18]
		,[ICD_Proc19]
		,[ICD_Proc20]
		,[ICD_Proc21]
		,[ICD_Proc22]
		,[ICD_Proc23]
		,[ICD_Proc24]
		,[ICD_Proc25]
		,[ICD_Proc26]
		,[ICD_Proc27]
		,[ICD_Proc28]
		,[ICD_Proc29]
		,[ICD_Proc30]
		,[DischargeStatus]
		,[AdmitSource]
		,[AdmitType]
		,[DOB]
		,[Gender]
		,[MR_Billed]
		,[MR_Allowed]
		,[MR_PatientPay]
		,[COB]
		,[MR_Paid]
		,[MS_DRG]
		,[MDC]
		,[CMS_ErrorCode]
		,[YearMonth]
		,[MR_LineCase]
		,[MR_UnitsDays]
		,[DaysMatchBasis]
		,[Days_ICU]
		,[Days_CCU]
		,[Days_INTICU]
		,[Days_INTCCU]
		,[Days_REHAB]
		,[Days_NUR1]
		,[Days_NUR2]
		,[Days_NUR3]
		,[Days_NUR4]
		,[Days_NURX]
		,[Days_PSYCH]
		,[Days_DETOX]
		,[Days_BHALT]
		,[Days_OTH]
		,[Days_ALL]
		,[Days_XXX]
		,[Days_BAD]
		,[TELE_Flag]
		,[ER_Flag]
		,[ObservationFlag]
		,[ClaimCount]
		,[LOB]
		,[Product]
		,[GroupID]
		,[Zip]
		,[County]
		,[State]
		,[MSA]
		,[ExclusionCode]
		,[PartialYearGroup]
		,[HCG_Indicator]
		,[MemberAgeBand]
		,[ContractAgeBand]
		,[HCG_AgeBand]
		,[DemographicGroup]
		,[EligAnchorFlag_HWR]
		,[EligAnchorFlag_IPF]
		,[AnchorAdmitFlag]
		,[ReadmitFlag]
		,[ReadmitID]
		,[AnchorAdmitID]
	FROM [bi].[Milliman_HCG_AdmitsOutput]

GO

CREATE VIEW dbo.vwMilliman_HCG_ClaimsOutput AS

	SELECT 
		 [UserDefPop1] AS MillimanCohortID -- duplicate column so it's obvious this is the foreign key
		,[FileGeneratedDate]
		,[FileRowNumber]
		,[SequenceNumber]
		,[ClaimID]
		,[LineNum]
		,[ContractID]
		,[MemberID]
		,[DOB]
		,[Gender]
		,[FromDate]
		,[ToDate]
		,[AdmitDate]
		,[DischargeDate]
		,[PaidDate]
		,[DRG]
		,[DRG_Version]
		,[RevenueCode]
		,[HCPCS]
		,[Modifier]
		,[Modifier2]
		,[SourcePlaceOfServiceCode]
		,[PlaceOfServiceCode]
		,[SourceSpecialtyCode]
		,[SpecialtyCode]
		,[EncounterFlag]
		,[ProviderID]
		,[ProviderZip]
		,[ProviderCounty]
		,[MedicareID]
		,[BillType]
		,[AdmitSource]
		,[AdmitType]
		,[Billed]
		,[Allowed]
		,[Paid]
		,[COB]
		,[Copay]
		,[Coinsurance]
		,[Deductible]
		,[PatientPay]
		,[Days]
		,[Units]
		,[DischargeStatus]
		,[ICD_Version]
		,[AdmitDiagnosis]
		,[ICD_Diag1]
		,[ICD_Diag2]
		,[ICD_Diag3]
		,[ICD_Diag4]
		,[ICD_Diag5]
		,[ICD_Diag6]
		,[ICD_Diag7]
		,[ICD_Diag8]
		,[ICD_Diag9]
		,[ICD_Diag10]
		,[ICD_Diag11]
		,[ICD_Diag12]
		,[ICD_Diag13]
		,[ICD_Diag14]
		,[ICD_Diag15]
		,[POA1]
		,[POA2]
		,[POA3]
		,[POA4]
		,[POA5]
		,[POA6]
		,[POA7]
		,[POA8]
		,[POA9]
		,[POA10]
		,[POA11]
		,[POA12]
		,[POA13]
		,[POA14]
		,[POA15]
		,[ICD_Proc1]
		,[ICD_Proc2]
		,[ICD_Proc3]
		,[ICD_Proc4]
		,[ICD_Proc5]
		,[ICD_Proc6]
		,[ICD_Proc7]
		,[ICD_Proc8]
		,[ICD_Proc9]
		,[ICD_Proc10]
		,[ICD_Proc11]
		,[ICD_Proc12]
		,[ICD_Proc13]
		,[ICD_Proc14]
		,[ICD_Proc15]
		,[RiskPool]
		,[OutOfNetworkIndicator]
		,[ClaimLineStatus]
		,[SourceLineOfBusiness]
		,[LineOfBusiness]
		,[SourceProduct]
		,[Product]
		,[GroupID]
		,[MemberZip]
		,[MemberCounty]
		,[MemberStatus]
		,[UserDefPop1]
		,[UserDefPop2]
		,[UserDefPop3]
		,[UserDefNum1]
		,[UserDefNum2]
		,[UserDefNum3]
		,[YearMonth]
		,[PaidMonth]
		,[State]
		,[MSA]
		,[ExclusionCode]
		,[PartialYearGroup]
		,[MedicareCovered]
		,[HCG_Indicator]
		,[MemberAgeBand]
		,[ContractAgeBand]
		,[HCG_AgeBand]
		,[DemographicGroup]
		,[Industry]
		,[PCP]
		,[ManagedPopulation]
		,[MS_DRG]
		,[CMS_ErrorCode]
		,[CaseAdmitID]
		,[MR_Line]
		,[MR_LineDet]
		,[MR_LineCase]
		,[PBP_Line]
		,[MA_Line]
		,[MA_LineDet]
		,[SpecType]
		,[FacilityCaseID]
		,[MR_CasesAdmits]
		,[MR_UnitsDays]
		,[MR_Procs]
		,[MR_CasesAdmitsPatientPay]
		,[MR_UnitsDaysPatientPay]
		,[MR_ProcsPatientPay]
		,[MR_Billed]
		,[MR_Allowed]
		,[MR_Paid]
		,[MR_Copay]
		,[MR_Coinsurance]
		,[MR_Deductible]
		,[MR_PatientPay]
		,[PBP_CasesAdmits]
		,[PBP_CasesAdmitsPatientPay]
	FROM [bi].[Milliman_HCG_ClaimsOutput]

GO

CREATE VIEW dbo.vwMilliman_HCG_MemberMonthsOutput AS

	SELECT 
		 [UserDefPop1] AS MillimanCohortID -- duplicate column so it's obvious this is the foreign key
		,[FileGeneratedDate]
		,[FileRowNumber]
		,[MemberID]
		,[MedicareHIC]
		,[ContractID]
		,[YearMonth]
		,[DepCode]
		,[DateOfBirth]
		,[Gender]
		,[SourceLineOfBusiness]
		,[LineOfBusiness]
		,[SourceProduct]
		,[Product]
		,[GroupID]
		,[Zip]
		,[County]
		,[Industry]
		,[Medical]
		,[Dental]
		,[Rx]
		,[Vision]
		,[Capitation]
		,[Capitation1]
		,[Capitation2]
		,[Capitation3]
		,[Capitation4]
		,[Capitation5]
		,[Premium]
		,[PremiumMedical]
		,[PremiumDrug]
		,[PremiumVision]
		,[PremiumDental]
		,[Expense]
		,[Expense1]
		,[Expense2]
		,[Expense3]
		,[Expense4]
		,[Expense5]
		,[AgeSex]
		,[PCP]
		,[ManagedPopulation]
		,[RiskScore]
		,[MemberStatus]
		,[UserDefPop1]
		,[UserDefPop2]
		,[UserDefPop3]
		,[State]
		,[MSA]
		,[ExclusionCode]
		,[PartialYearGroup]
		,[HCG_Indicator]
		,[MemberAgeBand]
		,[ContractAgeBand]
		,[HCG_AgeBand]
		,[DemographicGroup]
	FROM [bi].[Milliman_HCG_MemberMonthsOutput]

GO

CREATE VIEW dbo.vwMilliman_HCG_PharmacyOutput AS

	SELECT 
		 [UserDefPop1] AS MillimanCohortID -- duplicate column so it's obvious this is the foreign key
		,[FileGeneratedDate]
		,[FileRowNumber]
		,[SequenceNumber]
		,[ClaimID]
		,[ContractID]
		,[MemberID]
		,[DOB]
		,[Gender]
		,[FromDate]
		,[PaidDate]
		,[NDC]
		,[EncounterFlag]
		,[MedicalCovered]
		,[ProviderID]
		,[ProviderZip]
		,[ProviderCounty]
		,[MailOrder]
		,[IngredientCost]
		,[DispensingFee]
		,[Billed]
		,[Allowed]
		,[Paid]
		,[COB]
		,[Copay]
		,[Coinsurance]
		,[Deductible]
		,[PatientPay]
		,[Units]
		,[DaysSupply]
		,[QuantityDispensed]
		,[RiskPool]
		,[OutOfNetworkIndicator]
		,[ClaimLineStatus]
		,[SourceLineOfBusiness]
		,[LineOfBusiness]
		,[SourceProduct]
		,[Product]
		,[GroupID]
		,[MemberZip]
		,[MemberCounty]
		,[MemberStatus]
		,[UserDefPop1]
		,[UserDefPop2]
		,[UserDefPop3]
		,[UserDefNum1]
		,[UserDefNum2]
		,[UserDefNum3]
		,[YearMonth]
		,[PaidMonth]
		,[State]
		,[MSA]
		,[ExclusionCode]
		,[PartialYearGroup]
		,[MedicareCovered]
		,[HCG_Indicator]
		,[MemberAgeBand]
		,[ContractAgeBand]
		,[HCG_AgeBand]
		,[DemographicGroup]
		,[Industry]
		,[PCP]
		,[ManagedPopulation]
		,[CaseAdmitID]
		,[MR_Line]
		,[MR_LineDet]
		,[MR_LineCase]
		,[PBP_Line]
		,[MA_Line]
		,[MA_LineDet]
		,[MR_UnitsDays]
		,[MR_Procs]
		,[MR_UnitsDaysPatientPay]
		,[MR_ProcsPatientPay]
		,[MR_Billed]
		,[MR_Allowed]
		,[MR_Paid]
		,[MR_Copay]
		,[MR_Coinsurance]
		,[MR_Deductible]
		,[MR_PatientPay]
	FROM [bi].[Milliman_HCG_PharmacyOutput]

GO

CREATE VIEW [dbo].[vwMillimanCohort] AS

	SELECT 
		 [DateCreated]
		,[MillimanCohortID]
		,[Tier1]
		,[Tier2]
		,[Tier3]
		,[Tier4]
		,[Tier5]
		,[Tier6]
		,[Tier7]
		,[Tier8]
		,[Tier9]
	FROM [bi].[MillimanCohort]

GO



-- =============================================
-- Author:		Bill Vernon
-- Create date: 3/5/2019
-- Description:	Clear the Milliman benchmarking and grouper output staging tables
-- =============================================
CREATE PROCEDURE [bi].[spMillimanDeleteStaged_BM_HCG_Data]
AS
BEGIN
	
	SET NOCOUNT ON;

    TRUNCATE TABLE bi.MillimanBenchmarkingOutput_HCG
	TRUNCATE TABLE bi.MillimanBenchmarkingOutput_HCG_Audit
	TRUNCATE TABLE bi.Milliman_HCG_AdmitsOutput
	TRUNCATE TABLE bi.Milliman_HCG_ClaimsOutput
	TRUNCATE TABLE bi.Milliman_HCG_MemberMonthsOutput
	TRUNCATE TABLE bi.Milliman_HCG_PharmacyOutput

	DELETE FROM bi.MillimanCohort

END
GO