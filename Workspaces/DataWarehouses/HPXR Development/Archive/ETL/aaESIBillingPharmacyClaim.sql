USE FACETS
GO

/****** Object:  Table [dbo].[aaESIBillingPharmacyClaim]    Script Date: 04/14/2011 10:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO


IF EXISTS (SELECT * 
           FROM   dbo.sysobjects 
           WHERE  id = object_id(N'dbo.aaESIBillingPharmacyClaim') AND
                  OBJECTPROPERTY(id, N'IsTable') = 1)
   DROP TABLE   dbo.aaESIBillingPharmacyClaim


CREATE TABLE  [dbo].[aaESIBillingPharmacyClaim]
             ([BillingPharmacyClaimID]    [int]         IDENTITY(1,1) NOT NULL,
              [BillingPharmacyID]         [int]         NOT NULL,
              [RecordType]                [varchar](1)  NULL,
              [ProcessorNumber]           [varchar](10) NULL,
              [BatchNumber]               [varchar](5)  NULL,
              [PharmacyNumber]            [varchar](15) NULL,
              [RxNumber]                  [numeric](9)  NULL,
              [DateFilled]                [varchar](8)  NULL,
              [NDC]                       [varchar](11) NULL,
              [DrugName]                  [varchar](30) NULL,
              [NewRefill]                 [varchar](2)  NULL,
              [PaidQuantity]              [numeric](10, 3) NULL,
              [PaidDaysSupply]            [numeric](3)  NULL,
              [CostBasis]                 [varchar](2)  NULL,
              [IngredientCost]            [money]       NULL,
              [DispensingFee]             [money]       NULL,
              [Copay]                     [money]       NULL,
              [SalesTax]                  [money]       NULL,
              [BilledAmount]              [money]       NULL,
              [FirstName]                 [varchar](12) NULL,
              [LastName]                  [varchar](15) NULL,
              [BirthDate]                 [varchar](8)  NULL,
              [Gender]                    [varchar](1)  NULL,
              [CardHolderNumber]          [varchar](18) NULL,
              [Relationship]              [varchar](1)  NULL,
              [GroupNumber]               [varchar](18) NULL,
              [HomePlan]                  [varchar](3)  NULL,
              [HostPlan]                  [numeric](3)  NULL,
              [PrescriberNumber]          [varchar](15) NULL,
              [DiagnosisCode]             [varchar](6)  NULL,
              [CardHolderFirstName]       [varchar](12) NULL,
              [CardHolderLastName]        [varchar](15) NULL,
              [PriorAuthNumber1]          [varchar](12) NULL,
              [PriorAuthNumber2]          [varchar](7)  NULL,
              [CustomerLocation]          [char] (2)    NULL,
              [SubmissionCycleCount]      [numeric](2)  NULL,
              [DateRxWritten]             [varchar](8)  NULL,
              [DispensedAsWritten]        [varchar](1)  NULL,
              [PersonCode]                [varchar](3)  NULL,
              [OtherCoverage]             [numeric](2)  NULL,
              [EligibilityClarification]  [varchar](1)  NULL,
              [CompoundDrug]              [varchar](1)  NULL,
              [NumberRefills]             [numeric](2)  NULL,
              [ServiceLevel]              [numeric](2)  NULL,
              [RxOrigin]                  [varchar](1)  NULL,
              [RxDenialCode]              [numeric](2)  NULL,
              [PrimaryPrescriber]         [varchar](10) NULL,
              [ClinicNumber]              [numeric](5)  NULL,
              [DrugType]                  [varchar](1)  NULL,
              [PrescriberLastName]        [varchar](15) NULL,
              [PostageAmount]             [money]       NULL,
              [UnitDoseInd]               [varchar](1)  NULL,
              [OtherPayorAmount]          [money]       NULL,
              [DaysSupplyBasisInd]        [varchar](1)  NULL,
              [AverageWholesalePrice]     [money]       NULL,
              [MasterCarrier]             [varchar](4)  NULL,
              [SubCarrier]                [varchar](4)  NULL,
              [ClaimType]                 [varchar](1)  NULL,
              [ESISubGroup]               [varchar](20) NULL,
              [PlanDesignator]            [varchar](1)  NULL,
              [AdjudicationDate]          [varchar](8)  NULL,
              [AdminFee]                  [money]       NULL,
              [CapAmount]                 [money]       NULL,
              [IngredientCostSub]         [money]       NULL,
              [MemberNonCopay]            [money]       NULL,
              [MemberPayCD]               [varchar](2)  NULL,
              [IncentiveFee]              [money]       NULL,
              [AdjustmentAmount]          [money]       NULL,
              [AdjustmentCode]            [varchar](2)  NULL,
              [Formulary]                 [varchar](1)  NULL,
              [GenericClass]              [varchar](14) NULL,
              [TherapyClass]              [varchar](6)  NULL,
              [PharmacyType]              [varchar](1)  NULL,
              [BilledBasis]               [varchar](2)  NULL,
              [UCRAmount]                 [money]       NULL,
              [PaidDate]                  [varchar](8)  NULL,
              [BenefitCode]               [varchar](10) NULL,
              [DrugStrength]              [varchar](10) NULL,
              [OriginalMemberID]          [varchar](2)  NULL,
              [WCInjuryDate]              [varchar](8)  NULL,
              [WCFee]                     [money]       NULL,
              [ESIReferenceNumber]        [varchar](14) NULL,
              [WCClaimNumber]             [varchar](20) NULL,
              [PlanType]                  [varchar](10) NULL,
              [ESIAdjudicationNumber]     [numeric](9)  NULL,
              [ESIAncillary]              [money]       NULL,
              [ESIGeneralPurpose]         [varchar](40) NULL,
              [PartialFill]               [varchar](1)  NULL,
              [BillingDate]               [varchar](8)  NULL,
              [FSAVendor]                 [varchar](2)  NULL,
              [PICADrug]                  [varchar](1)  NULL,
              [ClaimAmount]               [money]       NULL,
              [DisallowAmount]            [money]       NULL,
              [FederalDrugClass]          [varchar](1)  NULL,
              [DeductibleAmount]          [money]       NULL,
              [BenefitCopay]              [varchar](1)  NULL,
              [ProcessType]               [varchar](1)  NULL,
              [CopayTierLevel]            [numeric](4)  NULL,
              [PartDCovered]              [varchar](1)  NULL,
              [LICSRetroCode]             [varchar](1)  NULL,
              [LISCRetroAmount]           [money]       NULL,
              [LISCAmount]                [money]       NULL,
              [PartBCovered]              [varchar](1)  NULL,
              [PartBClaim]                [varchar](1)  NULL,
              [PrescriberQualifier]       [varchar](2)  NULL,
              [PrescriberIdentifier]      [varchar](10) NULL,
              [PharmacyQualifier]         [varchar](2)  NULL,
              [PharmacyIdentifier]        [varchar](10) NULL,
              [HRAAmount]                 [money]       NULL,
              [ESITherapyClass]           [numeric](6)  NULL,
              [HICN]                      [varchar](12) NULL,
              [HRA]                       [varchar](1)  NULL,
              [DosageCode]                [numeric](4)  NULL,
              [LowIncome]                 [varchar](1)  NULL,
              [RouteAdministered]         [varchar](2)  NULL,
              [DEASchedule]               [varchar](1)  NULL,
              [CopayOption]               [varchar](10) NULL,
              [GenericProductInd]         [varchar](14) NULL,
              [PrescriberSpecialty]       [varchar](10) NULL,
              [ValueCode]                 [varchar](18) NULL,
              [PrimaryCarePharmacy]       [varchar](18) NULL,
              [OIGSanction]               [varchar](1)  NULL,
              [TherapySpecialty]          [varchar](3)  NULL,
              [PaysubCLMSource]           [varchar](1)  NULL,
              [ANDA]                      [varchar](1)  NULL,
              [CDHResponseID]             [varchar](18) NULL,
              [CDHESIReference]           [varchar](4)  NULL,
              [HRASingleBook]             [varchar](1)  NULL,
              [HRARequestAmount]          [money]       NULL,
              [VendorID]                  [varchar](4)  NULL,
              [DeductibleSingleBook]      [varchar](1)  NULL,
              [MaxOOPSingleBook]          [varchar](1)  NULL,
              [SLSingleBook]              [varchar](1)  NULL,
              [TDSSingleBook]             [varchar](1)  NULL,
              [VaccinePharmacyType]       [int]         NULL,
              [VaccineAdminAmount]        [money]       NULL,
              [VaccineAdminType]          [int]         NULL,
              [CDHVendorValue]            [varchar](6)  NULL,
              [ACRAdmin]                  [varchar](1)  NULL,
              [UHCGeneric]                [int]         NULL,
              [SuppPayerPaid]             [money]       NULL,
              [SuppPayerCopay]            [money]       NULL,
              [SuppPayerCoverage]         [varchar](1)  NULL,
              [SuppPayerCoveredDed]       [money]       NULL,
              [SuppPayerCoveredCopay]     [money]       NULL,
              [SuppPayerCoveredAncillary] [money]       NULL,
              [SuppPayerCoveredCopayAdd]  [money]       NULL,
              [PrescriptionNumber]        [numeric](12) NULL,
              [PatientResidence]          [int]         NULL,
              [NXExists]                  [varchar](1)  NULL,
              [MemberACRAmount]           [money]       NULL,
              [COBRecoveryAmount]         [money]       NULL,
              [PreCOBBilledAmount]        [money]       NULL,
              [DrugDiscountAmount]        [money]       NULL,
              [DrugDiscountExclusion]     [varchar](2)  NULL,
              [DrugDiscountApplicable]    [varchar](1)  NULL,
              [DrugDiscountEligAmount]    [money]       NULL,
              [CLCL_ID]                   [varchar](50) NULL,
              [MEME_CK]                   [int]         NULL,
              [ProcessStatus]             [char] (2)    NULL,
              [ProcessDate]               [datetime]    NULL,
              [InputFileSeqID]            [varchar](18) NULL,
              [CreatedBy]                 [varchar](50) NOT NULL,
              [CreatedDate]               [datetime]    NOT NULL,
              [ModifiedBy]                [varchar](50) NOT NULL,
              [ModifiedDate]              [datetime]    NOT NULL,
CONSTRAINT    [pk_aaESIBillingPharmacyClaim] PRIMARY KEY NONCLUSTERED 
              ([BillingPharmacyClaimID] ASC) WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
             ) ON [PRIMARY]
GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [aaESIBillingPharmacyClaim_aaESIBillingPharmacy_fk] FOREIGN KEY([BillingPharmacyID])
REFERENCES  [dbo].[aaESIBillingPharmacy] ([BillingPharmacyID])
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyClaim] CHECK CONSTRAINT [aaESIBillingPharmacyClaim_aaESIBillingPharmacy_fk]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyClaim] ADD  CONSTRAINT [df_aaESIBillingPharmacyClaim_CreatedBy]    DEFAULT (suser_sname()) FOR [CreatedBy]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyClaim] ADD  CONSTRAINT [df_aaESIBillingPharmacyClaim_CreatedDate]  DEFAULT (getdate()) FOR [CreatedDate]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyClaim] ADD  CONSTRAINT [df_aaESIBillingPharmacyClaim_ModifiedBy]   DEFAULT (suser_sname()) FOR [ModifiedBy]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyClaim] ADD  CONSTRAINT [df_aaESIBillingPharmacyClaim_ModifiedDate] DEFAULT (getdate()) FOR [ModifiedDate]
GO

