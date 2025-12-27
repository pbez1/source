--CLAIM FILE RECORD OVERVIEW:
--====================================================================
--PROCESSOR/FILE RECORD 
--		identifies the sender of the claim file.  One per file.
--PHARMACY RECORD 	
--		identifies the pharmacy in which the claim records were created.  One per pharmacy.
--CLAIM RECORD 	
--		contains the necessary data elements that are required for payment.  					
--		One record for each claim to be processed within a given pharmacy.
--PHARMACY BATCH CONTROL RECORD 
--		provides a total of claims and dollar value for each individual pharmacy. 
--		One per pharmacy.
--PROCESSOR/FILE BATCH CONTROL RECORD 
--		summarizes the total number of pharmacies and claims on the file and ensure that all data
-- 		has been received.  One per file.
--====================================================================


-- Dropping ESI PSA Stage Tables:
IF OBJECT_ID('stage.ESI_PSA_PROCESSOR') IS NOT NULL DROP TABLE stage.ESI_PSA_PROCESSOR
IF OBJECT_ID('stage.ESI_PSA_PHARMACY') IS NOT NULL DROP TABLE stage.ESI_PSA_PHARMACY
IF OBJECT_ID('stage.ESI_PSA_CLAIM') IS NOT NULL DROP TABLE stage.ESI_PSA_CLAIM
IF OBJECT_ID('stage.ESI_PSA_PHARMACY_TOTALS') IS NOT NULL DROP TABLE stage.ESI_PSA_PHARMACY_TOTALS
IF OBJECT_ID('stage.ESI_PSA_PROCESSOR_TOTALS') IS NOT NULL DROP TABLE stage.ESI_PSA_PROCESSOR_TOTALS
IF OBJECT_ID('stage.ESI_PSA_CLAIM_2008_2009') IS NOT NULL DROP TABLE stage.ESI_PSA_CLAIM_2008_2009
IF OBJECT_ID('stage.ESI_PSA_ORIG_MBR_XWALK') IS NOT NULL DROP TABLE stage.ESI_PSA_ORIG_MBR_XWALK
IF OBJECT_ID('stage.ESI_PSA_FIX_MBR_XWALK') IS NOT NULL DROP TABLE stage.ESI_PSA_FIX_MBR_XWALK
GO


--PROCESSOR RECORD 

CREATE TABLE [stage].[ESI_PSA_PROCESSOR]
             (--[BillingFileHeaderID] [int] IDENTITY(1,1) NOT NULL,
              [RecordType]          [varchar](1)  NOT NULL,
              [ProcessorNumber]     [varchar](10) NOT NULL,
              [BatchNumber]         [varchar](5)  NOT NULL,
              [ProcessorName]       [varchar](20) NULL,
              [ProcessorAddress]    [varchar](20) NULL,
              [ProcessorCity]       [varchar](18) NULL,
              [ProcessorState]      [varchar](2)  NULL,
              [ProcessorZipCode]    [varchar](9)  NULL,
              [ProcessorPhone]      [varchar](10) NULL,
              [FileCreateDt]        [varchar](8)  NULL,
              [ThirdPartyClaimType] [varchar](1)  NULL,
              [Version]             [varchar](2)  NULL,
              [MasterCarrier]       [varchar](4)  NULL,
              [SubCarrier]          [varchar](4)  NULL,
              --[CreatedBy]           [varchar](50) NOT NULL,
              --[CreatedDate]         [datetime]    NOT NULL,
              --[ModifiedBy]          [varchar](50) NOT NULL,
              --[ModifiedDate]        [datetime]    NOT NULL,
              [FileName]			[varchar](256) NOT NULL,		-- Assign the file name being processed, used in PK
CONSTRAINT    [pk_ESI_PSA_PROCESSOR] PRIMARY KEY NONCLUSTERED 
             (
				[RecordType] ASC,
				[ProcessorNumber] ASC,
				[BatchNumber] ASC
             )
)

GO


--PHARMACY RECORD 	

CREATE TABLE [stage].[ESI_PSA_PHARMACY]
(
              --[BillingPharmacyID]         [int]         IDENTITY(1,1) NOT NULL,
              --[BillingFileHeaderID]       [int]         NOT NULL,
              [RecordType]                [varchar](1)  NOT NULL,
              [ProcessorNumber]           [varchar](10) NOT NULL,
              [BatchNumber]               [varchar](5)  NOT NULL,
              [PharmacyNumber]            [varchar](15) NOT NULL,
              [PharmacyName]              [varchar](20) NULL,
              [PharmacyAddr1]             [varchar](20) NULL,
              [PharmacyCity]              [varchar](18) NULL,
              [PharmacyState]             [varchar](2)  NULL,
              [PharmacyZip]               [varchar](9)  NULL,
              [PharmacyPhone]             [varchar](10) NULL,
              [PharmacyShortName]         [varchar](5)  NULL,
              [PharmacyShortAddr]         [varchar](2)  NULL,
              [PharmacyAddr2]             [varchar](22) NULL,
              [PharmacyCorpID]            [varchar](12) NULL,
              [PharmacyCorpName]          [varchar](25) NULL,
              [PharmacyCorpAddr1]         [varchar](22) NULL,
              [PharmacyCorpAddr2]         [varchar](22) NULL,
              [PharmacyCorpCity]          [varchar](18) NULL,
              [PharmacyCorpState]         [varchar](2)  NULL,
              [PharmacyCorpZip]           [varchar](9)  NULL,
              [FederalTaxNumber]          [varchar](9)  NULL,
              --[CreatedBy]                 [varchar](50) NOT NULL,
              --[CreatedDate]               [datetime]    NOT NULL,
              --[ModifiedBy]                [varchar](50) NOT NULL,
              --[ModifiedDate]              [datetime]    NOT NULL,
              [FileName]				  [varchar](256) NOT NULL,
CONSTRAINT    [pk_ESI_PSA_PHARMACY] PRIMARY KEY NONCLUSTERED 
             (
				[RecordType] ASC,
				[ProcessorNumber] ASC,
				[BatchNumber] ASC,
				[PharmacyNumber] ASC
             )
)
GO


--CLAIM RECORD 	

CREATE TABLE  [stage].[ESI_PSA_CLAIM]
(
             --[BillingPharmacyClaimID]    [int]         IDENTITY(1,1) NOT NULL,
              --[BillingPharmacyID]         [int]         NOT NULL,
              [RecordType]                [varchar](1)  NOT NULL,
              [ProcessorNumber]           [varchar](10) NOT NULL,
              [BatchNumber]               [varchar](5)  NOT NULL,
              [PharmacyNumber]            [varchar](15) NOT NULL,
              [RxNumber]                  [varchar](9)  NOT NULL,
              [DateFilled]                [varchar](8)  NULL,
              [NDC]                       [varchar](11) NULL,
              [DrugName]                  [varchar](30) NULL,
              [NewRefill]                 [varchar](2)  NULL,
              [PaidQuantity]              [numeric](10, 3) NULL,
              [PaidDaysSupply]            [integer]		NULL,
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
              [OriginalCardHolderNumber]  [varchar](18) NULL,		-- 7/13 Added per Todd/Patrick Discussion on bad IDs
              [Relationship]              [varchar](1)  NULL,
              [GroupNumber]               [varchar](18) NULL,
              [HomePlan]                  [varchar](3)  NULL,
              [HostPlan]                  [varchar](3)  NULL,
              [PrescriberNumber]          [varchar](15) NULL,
              [DiagnosisCode]             [varchar](6)  NULL,
              [CardHolderFirstName]       [varchar](12) NULL,
              [CardHolderLastName]        [varchar](15) NULL,
              [PriorAuthNumber1]          [varchar](12) NULL,
              [PriorAuthNumber2]          [varchar](7)  NULL,
              [CustomerLocation]          [varchar](2)  NULL,
              [SubmissionCycleCount]      [integer]		NULL,
              [DateRxWritten]             [varchar](8)  NULL,
              [DispensedAsWritten]        [varchar](1)  NULL,
              [PersonCode]                [varchar](3)  NULL,
              [OtherCoverage]             [integer]		NULL,
              [EligibilityClarification]  [varchar](1)  NULL,
              [CompoundDrug]              [varchar](1)  NULL,
              [NumberRefills]             [integer]		NULL,
              [ServiceLevel]              [varchar](2)  NULL,
              [RxOrigin]                  [varchar](1)  NULL,
              [RxDenialCode]              [varchar](2)  NULL,
              [PrimaryPrescriber]         [varchar](10) NULL,
              [ClinicNumber]              [varchar](5)  NULL,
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
              [ESIReferenceNumber]        [varchar](14) NOT NULL,
              [WCClaimNumber]             [varchar](20) NULL,
              [PlanType]                  [varchar](10) NULL,
              [ESIAdjudicationNumber]     [varchar](9)  NULL,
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
              --[ProcessType]               [varchar](1)  NULL,
              --[CopayTierLevel]            [numeric](4)  NULL,
              --[PartDCovered]              [varchar](1)  NULL,
              --[LICSRetroCode]             [varchar](1)  NULL,
              --[LISCRetroAmount]           [money]       NULL,
              --[LISCAmount]                [money]       NULL,
              --[PartBCovered]              [varchar](1)  NULL,
              --[PartBClaim]                [varchar](1)  NULL,
              --[PrescriberQualifier]       [varchar](2)  NULL,
              --[PrescriberIdentifier]      [varchar](10) NULL,
              --[PharmacyQualifier]         [varchar](2)  NULL,
              --[PharmacyIdentifier]        [varchar](10) NULL,
              --[HRAAmount]                 [money]       NULL,
              --[ESITherapyClass]           [numeric](6)  NULL,
              --[HICN]                      [varchar](12) NULL,
              --[HRA]                       [varchar](1)  NULL,
              --[DosageCode]                [numeric](4)  NULL,
              --[LowIncome]                 [varchar](1)  NULL,
              --[RouteAdministered]         [varchar](2)  NULL,
              --[DEASchedule]               [varchar](1)  NULL,
              --[CopayOption]               [varchar](10) NULL,
              --[GenericProductInd]         [varchar](14) NULL,
              --[PrescriberSpecialty]       [varchar](10) NULL,
              --[ValueCode]                 [varchar](18) NULL,
              --[PrimaryCarePharmacy]       [varchar](18) NULL,
              --[OIGSanction]               [varchar](1)  NULL,
              --[TherapySpecialty]          [varchar](3)  NULL,
              --[PaysubCLMSource]           [varchar](1)  NULL,
              --[ANDA]                      [varchar](1)  NULL,
              --[CDHResponseID]             [varchar](18) NULL,
              --[CDHESIReference]           [varchar](4)  NULL,
              --[HRASingleBook]             [varchar](1)  NULL,
              --[HRARequestAmount]          [money]       NULL,
              --[VendorID]                  [varchar](4)  NULL,
              --[DeductibleSingleBook]      [varchar](1)  NULL,
              --[MaxOOPSingleBook]          [varchar](1)  NULL,
              --[SLSingleBook]              [varchar](1)  NULL,
              --[TDSSingleBook]             [varchar](1)  NULL,
              --[VaccinePharmacyType]       [int]         NULL,
              --[VaccineAdminAmount]        [money]       NULL,
              --[VaccineAdminType]          [int]         NULL,
              --[CDHVendorValue]            [varchar](6)  NULL,
              --[ACRAdmin]                  [varchar](1)  NULL,
              --[UHCGeneric]                [int]         NULL,
              --[SuppPayerPaid]             [money]       NULL,
              --[SuppPayerCopay]            [money]       NULL,
              --[SuppPayerCoverage]         [varchar](1)  NULL,
              --[SuppPayerCoveredDed]       [money]       NULL,
              --[SuppPayerCoveredCopay]     [money]       NULL,
              --[SuppPayerCoveredAncillary] [money]       NULL,
              --[SuppPayerCoveredCopayAdd]  [money]       NULL,
              --[PrescriptionNumber]        [numeric](12) NULL,
              --[PatientResidence]          [int]         NULL,
              --[NXExists]                  [varchar](1)  NULL,
              --[MemberACRAmount]           [money]       NULL,
              --[COBRecoveryAmount]         [money]       NULL,
              --[PreCOBBilledAmount]        [money]       NULL,
              --[DrugDiscountAmount]        [money]       NULL,
              --[DrugDiscountExclusion]     [varchar](2)  NULL,
              --[DrugDiscountApplicable]    [varchar](1)  NULL,
              --[DrugDiscountEligAmount]    [money]       NULL,
              --[CLCL_ID]                   [varchar](50) NULL,
              --[CreatedBy]                 [varchar](50) NOT NULL,
              --[CreatedDate]               [datetime]    NOT NULL,
              --[ModifiedBy]                [varchar](50) NOT NULL,
              --[ModifiedDate]              [datetime]    NOT NULL,
              [FileName]				  [varchar](256) NOT NULL,
CONSTRAINT    [pk_ESI_PSA_CLAIM] PRIMARY KEY NONCLUSTERED 
             (
				[RecordType] ASC,
				[ProcessorNumber] ASC,
				[BatchNumber] ASC,
				[PharmacyNumber] ASC,
				[RxNumber] ASC,
				[ESIReferenceNumber] ASC
             )
)
GO


--Unique Key for claim record: 
--ESI Recommends using following fields to determine unique claim records.
--Field 33 – Pharmacy Number
--Field 34 – Prescription Number
--Field 35 – Date Filled
--Field 69c – Claim Type
--Field 69f – Adjudication Date
--Field 69aa – ESI Reference Number

--CREATE UNIQUE INDEX AK_ESI_PSA_CLAIM ON stage.ESI_PSA_CLAIM
--(
--	[PharmacyNumber]  ASC,
--	[RxNumber]  ASC,
--	[DateFilled] ASC,
--	[ClaimType] ASC,
--	[AdjudicationDate] ASC,
--	[ESIReferenceNumber] ASC
--)
--GO




--PHARMACY BATCH CONTROL RECORD 

CREATE TABLE [stage].[ESI_PSA_PHARMACY_TOTALS]
(
             --[BillingPharmacyTotalsID]   [int] IDENTITY(1,1) NOT NULL,
              --[BillingPharmacyID]         [int]         NOT NULL,
              [RecordType]                [varchar](1)  NOT NULL,
              [ProcessorNumber]           [varchar](10) NOT NULL,
              [BatchNumber]               [varchar](5)  NOT NULL,
              [PharmacyNumber]            [varchar](15) NOT NULL,
              [ClaimCount]                [int]         NULL,
              [BilledTotal]               [money]       NULL,
              [FeeTotal]                  [money]       NULL,
              --[CreatedBy]                 [varchar](50) NOT NULL,
              --[CreatedDate]               [datetime]    NOT NULL,
              --[ModifiedBy]                [varchar](50) NOT NULL,
              --[ModifiedDate]              [datetime]    NOT NULL, 
              [FileName]				  [varchar](256) NOT NULL,
CONSTRAINT    [pk_ESI_PSA_PHARMACY_TOTALS] PRIMARY KEY NONCLUSTERED 
             (
				[RecordType] ASC,
				[ProcessorNumber] ASC,
				[BatchNumber] ASC,
				[PharmacyNumber] ASC
             )
)
GO


--FILE BATCH CONTROL RECORD 

CREATE TABLE [stage].[ESI_PSA_PROCESSOR_TOTALS]
(
             --[BillingFileTotalsID]       [int] IDENTITY(1,1) NOT NULL,
              --[BillingFileHeaderID]       [int]         NOT NULL,
              [RecordType]                [varchar](1)  NOT NULL,
              [ProcessorNumber]           [varchar](10) NOT NULL,
              [BatchNumber]               [varchar](5)  NOT NULL,
              [PharmacyCount]             [int]         NULL,
              [ClaimCount]                [int]         NULL,
              [BilledTotal]               [money]       NULL,
              [FeeTotal]                  [money]       NULL,
              --[CreatedBy]                 [varchar](50) NOT NULL,
              --[CreatedDate]               [datetime]    NOT NULL,
              --[ModifiedBy]                [varchar](50) NOT NULL,
              --[ModifiedDate]              [datetime]    NOT NULL, 
              [FileName]				  [varchar](256) NOT NULL,
CONSTRAINT    [pk_ESI_PSA_PROCESSOR_TOTALS] PRIMARY KEY NONCLUSTERED 
             (
				[RecordType] ASC,
				[ProcessorNumber] ASC,
				[BatchNumber] ASC
             )
)
GO

CREATE TABLE  [stage].[ESI_PSA_CLAIM_2008_2009]
(
	member_no varchar(12),
	days_supply integer,
	quantity decimal(10,3),
	yearmonth varchar(6),
	yearmonth_pd varchar(6),
	billed money,
	deductible money,
	dispensing_fee money,
	disallowed money,
	paid money,
	allowed money,
	pat_resp money,
	sales_tax money,
	ingredient_cost money,
	AWP money,
	NDC varchar(11),
	drug_desc varchar(30),
	refill_ct varchar(2),
	price_source_cd char(1),
	DEA_no varchar(15),
	DAW_cd char(1),
	compound_ind char(1),
	generic_brand char(1),
	formulary_cd char(1),
	retail_mail char(1),
	drug_str varchar(10),
	service_dt datetime,
	payment_dt datetime,
	units integer,
	source_cd char(1),
	drug_name varchar(50),
	drug_strength varchar(10)
)
GO


CREATE TABLE stage.ESI_PSA_ORIG_MBR_XWALK
(
	ID1 varchar(12) NULL
	,first_name varchar(50) NULL
	,last_name varchar(50) NULL
	,member_no_esi varchar(12) NULL
	,ESI_ORIG_MEM_ID_NOSPACE varchar(12) NULL
	,ESI_CORRECT_MEM_ID_NOSPACE varchar(12) NULL
	,PS_ORIG_MEM_DERIVED_ID varchar(12) NULL
	,PS_CORRECT_MEM_DERIVED_ID varchar(12) NULL
)
GO


CREATE TABLE stage.ESI_PSA_FIX_MBR_XWALK
(
	ESI_member_no varchar(12) NULL
	,PS_member_no varchar(12) NULL
	,ESI_ORIG_MEM_ID_NOSPACE varchar(12) NULL
	,ESI_CORRECT_MEM_ID_NOSPACE varchar(12) NULL
	,PS_ORIG_MEM_DERIVED_ID varchar(12) NULL
	,PS_CORRECT_MEM_DERIVED_ID varchar(12) NULL
)
GO

