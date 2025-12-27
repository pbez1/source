
USE [HPXR]
GO


-- =================================
-- Caremark_Claims_Stage_Table.sql
-- Created By: Jody Pilsworth, PS
-- Created Date: 7/22/2011
-- 
-- Edits:
-- 7/22/2011	JEP		Created
-- 9/6/2011		JEP		Added PK to tables for updates (assuming that if same records come through that the new ones are corrected or ??)
-- 3/28/2012	JEP		Commented out creation of Monthly table; Changed PK to use ExpandedRxNumber
--
-- =================================


-- ====================================================================================


/****** Object:  Table [stage].[CAREMARK_CLAIMS_DAILY]    Script Date: 07/22/2011 10:42:37 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CAREMARK_CLAIMS_DAILY]') AND type in (N'U'))
DROP TABLE [stage].[CAREMARK_CLAIMS_DAILY]
GO

/****** Object:  Table [stage].[CAREMARK_CLAIMS_DAILY]    Script Date: 07/22/2011 10:42:38 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [stage].[CAREMARK_CLAIMS_DAILY]
(
	[CarrierNumber] [varchar](4) NULL,
	[GroupNumber] [varchar](4) NULL,
	[PharmacyNumber] [varchar](6) NULL,
	[RecapPharmacyIndicator] [varchar](1) NULL,
	[CardHolderID] [varchar](12) NOT NULL,
	[InsuredLastName] [varchar](19) NULL,
	[InsuredFirstName] [varchar](12) NULL,
	[InsuredMiddleInitial] [varchar](1) NULL,
	[FrontEndDeductibleClaimIndicator] [varchar](1) NULL,
	[PriceSourceIndicator] [varchar](1) NULL,
	[COBIndicator] [varchar](1) NULL,
	[GeneralPurpose1] [varchar](9) NULL,
	[GeneralPurpose2] [varchar](4) NULL,
	[GeneralPurpose3] [varchar](5) NULL,
	[GeneralPurpose4] [varchar](2) NULL,
	[SpecialBenefitPlansCoverageIndicator] [varchar](1) NULL,
	[DependentCoverageCode] [varchar](3) NULL,
	[PatientAge] [int] NULL,
	[PatientBirthDate] [datetime] NULL,
	[PatientSex] [varchar](1) NULL,
	[PatientRelationship] [varchar](1) NULL,
	[RxNumber] [varchar](7) NOT NULL,
	[DateFilled] [datetime] NULL,
	[NDC] [varchar](12) NULL,
	[CompoundIndicator] [varchar](1) NULL,
	[MaintenanceDrugIndicator] [varchar](1) NULL,
	[MACReducedIndicator] [varchar](1) NULL,
	[OriginalQuantity] [int] NULL,
	[PaidQuantity] [int] NULL,
	[IngredientCostPaidAmount] [money] NULL,
	[DispensingFeePaidAmount] [money] NULL,
	[SalesTaxPaidAmount] [money] NULL,
	[CopayUsedAmount] [money] NULL,
	[StopLossCopayUsedAmount] [money] NULL,
	[FrontEndDeductibleAmount] [money] NULL,
	[AfterMaxAmount] [money] NULL,
	[PaidAmount] [money] NULL,
	[DocumentNumber] [varchar](15) NOT NULL,
	[ValidPaidDenialCode] [varchar](2) NULL,
	[ClaimType] [varchar](2) NULL,
	[PolicyNumber] [varchar](12) NULL,
	[AdjustmentDate] [datetime] NULL,
	[AdjustmentType] [int] NULL,
	[AdjustmentAmount] [money] NULL,
	[AdjustmentReason] [varchar](2) NULL,
	[DrugName] [varchar](27) NULL,
	[UniversalSystemClassificationCode] [varchar](5) NULL,
	[DrugDosageForm] [varchar](2) NULL,
	[DrugStrength] [varchar](5) NULL,
	[LegalStatus] [varchar](3) NULL,
	[DoctorNumber] [varchar](9) NULL,
	[NewRefillCode] [varchar](2) NULL,
	[BillingAccountNumber] [varchar](5) NULL,
	[AdministrativeFeeAmount] [money] NULL,
	[PerformanceFeePaidAmount] [money] NULL,
	[Filler2] [money] NULL,
	[OutdatedCardActivityIndicator] [varchar](1) NULL,
	[OriginalDaysSupply] [int] NULL,
	[PaidDaysSupply] [int] NULL,
	[GenericClass] [varchar](5) NULL,
	[GenericBrandStepTherapyIndicator] [varchar](1) NULL,
	[MultiSingleSourceIndicator] [varchar](1) NULL,
	[FormularyComplianceCode] [varchar](1) NULL,
	[DAWIndicator] [varchar](1) NULL,
	[RecapProcessDate] [datetime] NULL,
	[IngredientCostClaimedAmount] [money] NULL,
	[Filler3] [varchar](20) NULL,
	[CardHolderCopayDifferentialAmount] [money] NULL,
	[CopayCalculatedFromAmount] [money] NULL,
	[ProcessingOptionIndicator] [varchar](1) NULL,
	[ManagedAccessCode] [varchar](1) NULL,
	[ManagedAccessClaimLockinCode] [varchar](1) NULL,
	[Filler4] [varchar](14) NULL,
	[RetailPriceAmount] [money] NULL,
	[DrugUtilizationReviewCode] [varchar](1) NULL,
	[MailOrderClaimIndicator] [varchar](1) NULL,
	[ManagedInfusionCareIndicator] [varchar](1) NULL,
	[DiagnosisCode] [varchar](6) NULL,
	[NetworkID] [varchar](5) NULL,
	[MedicaidWelfareIndicator] [varchar](2) NULL,
	[Filler5] [varchar](2) NULL,
	[CopaySourceCode] [varchar](1) NULL,
	[SpecialtyRcClaimCode] [varchar](1) NULL,
	[PharmacyMedicalIndicator] [varchar](1) NULL,
	[Filler6] [varchar](4) NULL,
	[AvgWholesaleUnitPriceAmount] [money] NULL,
	[ServiceProviderIDQualifierCode] [varchar](2) NULL,
	[ServiceProviderID] [varchar](15) NULL,
	[PrescriberIDQualifierCode] [varchar](2) NULL,
	[PrescriberID] [varchar](15) NULL,
	[ExpandedRxNumber] [varchar](15) NOT NULL,
	[Filler7] [varchar](7) NULL,
	[FileName] [varchar](500) NULL,
	[CLCL_ID] [varchar](12) NULL,
	CONSTRAINT [PK_CAREMARK_CLAIMS_DAILY] PRIMARY KEY CLUSTERED ([DocumentNumber] ASC,[CardHolderID] ASC,[ExpandedRxNumber] ASC)
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

-- ====================================================================

/****** Object:  Table [stage].[CAREMARK_CLAIMS_DAILY]    Script Date: 07/22/2011 10:42:37 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CAREMARK_CLAIMS_WEEKLY]') AND type in (N'U'))
DROP TABLE [stage].[CAREMARK_CLAIMS_WEEKLY]
GO


--/****** Object:  Table [stage].[CAREMARK_CLAIMS_WEEKLY]    Script Date: 07/22/2011 10:42:38 ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON
--GO

--SET ANSI_PADDING ON
--GO

--CREATE TABLE [stage].[CAREMARK_CLAIMS_WEEKLY]
--(
--	[CarrierNumber] [varchar](4) NULL,
--	[GroupNumber] [varchar](4) NULL,
--	[PharmacyNumber] [varchar](6) NULL,
--	[RecapPharmacyIndicator] [varchar](1) NULL,
--	[CardHolderID] [varchar](12) NOT NULL,
--	[InsuredLastName] [varchar](19) NULL,
--	[InsuredFirstName] [varchar](12) NULL,
--	[InsuredMiddleInitial] [varchar](1) NULL,
--	[FrontEndDeductibleClaimIndicator] [varchar](1) NULL,
--	[PriceSourceIndicator] [varchar](1) NULL,
--	[COBIndicator] [varchar](1) NULL,
--	[GeneralPurpose1] [varchar](9) NULL,
--	[GeneralPurpose2] [varchar](4) NULL,
--	[GeneralPurpose3] [varchar](5) NULL,
--	[GeneralPurpose4] [varchar](2) NULL,
--	[CoverageIndicatorForSpecialBenefitPlans] [varchar](1) NULL,
--	[DependentCoverageCode] [varchar](3) NULL,
--	[PatientAge] [int] NULL,
--	[PatientBirthDate] [datetime] NULL,
--	[PatientSex] [varchar](1) NULL,
--	[PatientRelationship] [varchar](1) NULL,
--	[RxNumber] [varchar](7) NOT NULL,
--	[DateFilled] [datetime] NULL,
--	[NDC] [varchar](12) NULL,
--	[CompoundIndicator] [varchar](1) NULL,
--	[MaintenanceDrugIndicator] [varchar](1) NULL,
--	[MACReducedIndicator] [varchar](1) NULL,
--	[OriginalQuantity] [int] NULL,
--	[PaidQuantity] [int] NULL,
--	[IngredientCostPaidAmount] [money] NULL,
--	[DispensingFeePaidAmount] [money] NULL,
--	[SalesTaxPaidAmount] [money] NULL,
--	[CopayUsedAmount] [money] NULL,
--	[StopLossCopayUsedAmount] [money] NULL,
--	[FrontEndDeductibleAmount] [money] NULL,
--	[AfterMaxAmount] [money] NULL,
--	[PaidAmount] [money] NULL,
--	[DocumentNumber] [varchar](15) NOT NULL,
--	[ValidPaidDenialCode] [varchar](2) NULL,
--	[ClaimType] [varchar](2) NULL,
--	[PolicyNumber] [varchar](12) NULL,
--	[AdjustmentDate] [datetime] NULL,
--	[AdjustmentType] [int] NULL,
--	[AdjustmentAmount] [money] NULL,
--	[AdjustmentReason] [varchar](2) NULL,
--	[DrugName] [varchar](27) NULL,
--	[UniversalSystemClassificationCode] [varchar](5) NULL,
--	[DrugDosageForm] [varchar](2) NULL,
--	[DrugStrength] [varchar](5) NULL,
--	[LegalStatus] [varchar](3) NULL,
--	[DoctorNumber] [varchar](9) NULL,
--	[NewRefillCode] [varchar](2) NULL,
--	[BillingAccountNumber] [varchar](5) NULL,
--	[AdministrativeFeeAmount] [money] NULL,
--	[PerformanceFeePaidAmount] [money] NULL,
--	[Filler2] [money] NULL,
--	[OutdatedCardActivityIndicator] [varchar](1) NULL,
--	[OriginalDaysSupply] [int] NULL,
--	[PaidDaysSupply] [int] NULL,
--	[GenericClass] [varchar](5) NULL,
--	[GenericBrandStepTherapyIndicator] [varchar](1) NULL,
--	[MultiSingleSourceIndicator] [varchar](1) NULL,
--	[FormularyComplianceCode] [varchar](1) NULL,
--	[DAWIndicator] [varchar](1) NULL,
--	[RecapProcessDate] [datetime] NULL,
--	[IngredientCostClaimedAmount] [money] NULL,
--	[Filler3] [varchar](20) NULL,
--	[CardHolderCopayDifferentialAmount] [money] NULL,
--	[CopayCalculatedFromAmount] [money] NULL,
--	[ProcessingOptionIndicator] [varchar](1) NULL,
--	[ManagedAccessCode] [varchar](1) NULL,
--	[ManagedAccessClaimLockinCode] [varchar](1) NULL,
--	[Filler4] [varchar](14) NULL,
--	[RetailPriceAmount] [money] NULL,
--	[DrugUtilizationReviewCode] [varchar](1) NULL,
--	[MailOrderClaimIndicator] [varchar](1) NULL,
--	[ManagedInfusionCareIndicator] [varchar](1) NULL,
--	[DiagnosisCode] [varchar](6) NULL,
--	[NetworkID] [varchar](5) NULL,
--	[MedicaidWelfareIndicator] [varchar](2) NULL,
--	[Filler5] [varchar](2) NULL,
--	[CopaySourceCode] [varchar](1) NULL,
--	[SpecialtyRcClaimCode] [varchar](1) NULL,
--	[PharmacyMedicalIndicator] [varchar](1) NULL,
--	[Filler6] [varchar](4) NULL,
--	[AvgWholesaleUnitPriceAmount] [money] NULL,
--	[ServiceProviderIDQualifierCode] [varchar](2) NULL,
--	[ServiceProviderID] [varchar](15) NULL,
--	[PrescriberIDQualifierCode] [varchar](2) NULL,
--	[PrescriberID] [varchar](15) NULL,
--	[ExpandedRxNumber] [varchar](15) NOT NULL,
--	[Filler7] [varchar](7) NULL,
--	[FileName] [varchar](500) NULL,
--	[CLCL_ID] [varchar](12) NULL,
--	CONSTRAINT [PK_CAREMARK_CLAIMS_WEEKLY] PRIMARY KEY CLUSTERED ([DocumentNumber] ASC,[CardHolderID] ASC,[ExpandedRxNumber] ASC)
--) ON [PRIMARY]

--GO

--SET ANSI_PADDING OFF
--GO
