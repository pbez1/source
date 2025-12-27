USE HPXR
GO

CREATE TABLE [stage].[CMS_PCUG_Version]
(
	[Version] [decimal](3, 1) NOT NULL,
	[EffectiveDate] [date] NOT NULL,
	[TermDate] [date] NOT NULL,
	CONSTRAINT [PK_CMS_PCUG_Version_1] PRIMARY KEY CLUSTERED 
	(
		[Version] ASC
	) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
	CONSTRAINT [UQ_CMS_PCUG_Version_Version] UNIQUE NONCLUSTERED 
	(
		[Version] ASC
	) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



CREATE TABLE [stage].[CMS_DTRR_Detail]
(
	[HICN_OrBeneficiaryID] [varchar](12) NULL,
	[Surname] [varchar](12) NULL,
	[FirstName] [varchar](7) NULL,
	[MiddleInitial] [varchar](1) NULL,
	[GenderCode] [varchar](1) NULL,
	[DateOfBirth] [date] NULL,
	[RecordType] [varchar](1) NULL,
	[ContractNumber] [varchar](5) NULL,
	[StateCode] [varchar](2) NULL,
	[CountyCode] [varchar](3) NULL,
	[DisabilityIndicator] [varchar](1) NULL,
	[HospiceIndicator] [varchar](1) NULL,
	[InstitutionalNHC_HCBS_Indicator] [varchar](1) NULL,
	[ESRD_Indicator] [varchar](1) NULL,
	[TransactionReplyCode] [varchar](3) NULL,
	[TransactionCode] [varchar](2) NULL,
	[EntitlementTypeCode] [varchar](1) NULL,
	[TRC_DependentDate] [varchar](8) NULL,
	[WorkingAgedIndicator] [varchar](1) NULL,
	[PlanBenefitPackageID] [varchar](3) NULL,
	[TransactionDate] [date] NULL,
	[UI_InitiatedChangeFlag] [varchar](1) NULL,
	[TRC_DependentContent] [varchar](12) NULL,
	[DistrictOfficeCode] [varchar](3) NULL,
	[PreviousPartD_ContractOrPBP_ForTrOOP_Transfer] [varchar](8) NULL,
	[SourceID] [varchar](5) NULL,
	[PriorPlanBenefitPackageID] [varchar](3) NULL,
	[ApplicationDate] [date] NULL,
	[UI_UserOrganizationDesignation] [varchar](2) NULL,
	[OutOfAreaFlag] [varchar](1) NULL,
	[SegmentNumber] [varchar](3) NULL,
	[PartC_BeneficiaryPremium] [decimal](7, 2) NULL,
	[PartD_BeneficiaryPremium] [decimal](7, 2) NULL,
	[ElectionTypeCode] [varchar](1) NULL,
	[EnrollmentSourceCode] [varchar](1) NULL,
	[PartD_OptOutFlag] [varchar](1) NULL,
	[PremiumWithholdOptionPartsC_D] [varchar](1) NULL,
	[CumulativeNumberOfUncoveredMonths] [smallint] NULL,
	[CreditableCoverageFlag] [varchar](1) NULL,
	[EmployerSubsidyOverrideFlag] [varchar](1) NULL,
	[ProcessingTimestamp] [time](6) NULL,
	[EndDate] [date] NULL,
	[SubmittedNumberOfUncoveredMonths] [int] NULL,
	[SecondaryDrugInsuranceFlag] [varchar](1) NULL,
	[SecondaryRxID] [varchar](20) NULL,
	[SecondaryRxGroup] [varchar](15) NULL,
	[EGHP] [varchar](1) NULL,
	[PartD_LowIncomePremiumSubsidyLevel] [varchar](3) NULL,
	[LowIncomeCopayCategory] [varchar](1) NULL,
	[LowIncomePeriodEffectiveDate] [date] NULL,
	[PartD_LateEnrollmentPenaltyAmount] [decimal](6, 2) NULL,
	[PartD_LateEnrollmentPenaltyWaivedAmount] [decimal](6, 2) NULL,
	[PartD_LateEnrollmentPenaltySubsidyAmount] [decimal](6, 2) NULL,
	[LowIncomePartD_PremiumSubsidyAmount] [decimal](6, 2) NULL,
	[PartD_RxBIN] [varchar](6) NULL,
	[PartD_RxPCN] [varchar](10) NULL,
	[PartD_RxGroup] [varchar](15) NULL,
	[PartD_RxID] [varchar](20) NULL,
	[SecondaryRxBIN] [varchar](6) NULL,
	[SecondaryRxPCN] [varchar](10) NULL,
	[DeMinimisDifferentialAmount] [decimal](6, 2) NULL,
	[MSP_StatusFlag] [varchar](1) NULL,
	[LowIncomePeriodEndDate] [date] NULL,
	[LowIncomeSubsidySourceCode] [varchar](1) NULL,
	[EnrolleeTypeFlagPBP_Level] [varchar](1) NULL,
	[ApplicationDateIndicator] [varchar](1) NULL,
	[TRC_ShortName] [varchar](15) NULL,
	[DisenrollmentReasonCode] [varchar](2) NULL,
	[MMP_OptOutFlag] [varchar](1) NULL,
	[CleanupID] [varchar](10) NULL,
	[CARA_StatusAddUpdateDeleteFlag] [varchar](1) NULL,
	[POS_DrugEditStatus] [varchar](1) NULL,
	[DrugClass] [varchar](3) NULL,
	[POS_DrugEditCode] [varchar](3) NULL,
	[CARA_StatusNotificationStartDate] [date] NULL,
	[CARA_StatusImplementationStartDate] [date] NULL,
	[CARA_StatusNotificationEndDate] [date] NULL,
	[HospiceProviderNumber] [varchar](13) NULL,
	[IC_ModelTypeIndicator] [varchar](2) NULL,
	[IC_ModelEndDateReasonCode] [varchar](2) NULL,
	[IC_ModelBenefitStatus] [varchar](2) NULL,
	[UpdatedMedicaidStatusForCommunityRAF_Beneficiary] [varchar](1) NULL,
	[CARA_StatusImplementationEndDate] [date] NULL,
	[PrescriberLimitation] [varchar](1) NULL,
	[PharmacyLimitation] [varchar](1) NULL,
	[SystemAssignedTransactionTrackingID] [varchar](11) NULL,
	[PlanAssignedTransactionTrackingID] [varchar](15) NULL,
	[Filename] [varchar](256) NOT NULL,
	[FileRowNumber] [int] NOT NULL,
	[FileDate] [date] NOT NULL,
	[PCUG_Version] [decimal](3, 1) NOT NULL,
	[LoadDate] [datetime2](0) NOT NULL,
	CONSTRAINT [PK_CMS_DTRR_Detail] PRIMARY KEY CLUSTERED 
	(
		[Filename] ASC,
		[FileRowNumber] ASC
	) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [stage].[CMS_DTRR_Detail] 
ADD CONSTRAINT [DF_CMS_DTRR_DETAIL_LOAD_DT] 
	DEFAULT (sysdatetime()) FOR [LoadDate]
GO

ALTER TABLE [stage].[CMS_DTRR_Detail]  WITH NOCHECK 
ADD CONSTRAINT [FK_CMS_DTRR_Detail_CMS_PCUG_Version] 
	FOREIGN KEY([PCUG_Version])
	REFERENCES [stage].[CMS_PCUG_Version] ([Version])
GO

ALTER TABLE [stage].[CMS_DTRR_Detail] 
CHECK CONSTRAINT [FK_CMS_DTRR_Detail_CMS_PCUG_Version]
GO



CREATE TABLE [stage].[CMS_DTRR_Verbatim]
(
	[BeneficiaryID] [varchar](12) NULL,
	[Surname] [varchar](12) NULL,
	[FirstName] [varchar](7) NULL,
	[MiddleInitial] [varchar](1) NULL,
	[GenderCode] [varchar](1) NULL,
	[DateOfBirth] [date] NULL,
	[RecordType] [varchar](1) NULL,
	[ContractNumber] [varchar](5) NULL,
	[PlanTransactionText] [varchar](300) NULL,
	[TransactionAcceptRejectStatusFlag] [varchar](1) NULL,
	[SystemAssignedTransactionTrackingID] [varchar](11) NULL,
	[PlanAssignedTransactionTrackingID] [varchar](15) NULL,
	[Filename] [varchar](256) NOT NULL,
	[FileRowNumber] [int] NOT NULL,
	[FileDate] [date] NOT NULL,
	[PCUG_Version] [decimal](3, 1) NOT NULL,
	[LoadDate] [datetime2](0) NOT NULL,
	CONSTRAINT [PK_CMS_DTRR_Verbatim_1] PRIMARY KEY CLUSTERED 
	(
		[Filename] ASC,
		[FileRowNumber] ASC
	) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [stage].[CMS_DTRR_Verbatim] 
ADD CONSTRAINT [DF_CMS_DTRR_VERBATIM_LOAD_DT]  
	DEFAULT (sysdatetime()) FOR [LoadDate]
GO

ALTER TABLE [stage].[CMS_DTRR_Verbatim]  WITH NOCHECK 
ADD CONSTRAINT [FK_CMS_DTRR_Verbatim_CMS_PCUG_Version] 
	FOREIGN KEY([PCUG_Version])
	REFERENCES [stage].[CMS_PCUG_Version] ([Version])
GO

ALTER TABLE [stage].[CMS_DTRR_Verbatim] 
CHECK CONSTRAINT [FK_CMS_DTRR_Verbatim_CMS_PCUG_Version]
GO



CREATE OR ALTER VIEW stage.vwCMS_DTRR_DETAIL AS

	SELECT 
		 HICN_OrBeneficiaryID
		,Surname
		,FirstName
		,MiddleInitial
		,GenderCode
		,DateOfBirth
		,RecordType
		,ContractNumber
		,StateCode
		,CountyCode
		,DisabilityIndicator
		,HospiceIndicator
		,InstitutionalNHC_HCBS_Indicator
		,ESRD_Indicator
		,TransactionReplyCode
		,TransactionCode
		,EntitlementTypeCode
		,TRC_DependentDate
		,WorkingAgedIndicator
		,PlanBenefitPackageID
		,TransactionDate
		,UI_InitiatedChangeFlag
		,TRC_DependentContent
		,DistrictOfficeCode
		,PreviousPartD_ContractOrPBP_ForTrOOP_Transfer
		,SourceID
		,PriorPlanBenefitPackageID
		,ApplicationDate
		,UI_UserOrganizationDesignation
		,OutOfAreaFlag
		,SegmentNumber
		,PartC_BeneficiaryPremium
		,PartD_BeneficiaryPremium
		,ElectionTypeCode
		,EnrollmentSourceCode
		,PartD_OptOutFlag
		,PremiumWithholdOptionPartsC_D
		,CumulativeNumberOfUncoveredMonths
		,CreditableCoverageFlag
		,EmployerSubsidyOverrideFlag
		,ProcessingTimestamp
		,EndDate
		,SubmittedNumberOfUncoveredMonths
		,SecondaryDrugInsuranceFlag
		,SecondaryRxID
		,SecondaryRxGroup
		,EGHP
		,PartD_LowIncomePremiumSubsidyLevel
		,LowIncomeCopayCategory
		,LowIncomePeriodEffectiveDate
		,PartD_LateEnrollmentPenaltyAmount
		,PartD_LateEnrollmentPenaltyWaivedAmount
		,PartD_LateEnrollmentPenaltySubsidyAmount
		,LowIncomePartD_PremiumSubsidyAmount
		,PartD_RxBIN
		,PartD_RxPCN
		,PartD_RxGroup
		,PartD_RxID
		,SecondaryRxBIN
		,SecondaryRxPCN
		,DeMinimisDifferentialAmount
		,MSP_StatusFlag
		,LowIncomePeriodEndDate
		,LowIncomeSubsidySourceCode
		,EnrolleeTypeFlagPBP_Level
		,ApplicationDateIndicator
		,TRC_ShortName
		,DisenrollmentReasonCode
		,MMP_OptOutFlag
		,CleanupID
		,CARA_StatusAddUpdateDeleteFlag
		,POS_DrugEditStatus
		,DrugClass
		,POS_DrugEditCode
		,CARA_StatusNotificationStartDate
		,CARA_StatusImplementationStartDate
		,CARA_StatusNotificationEndDate
		,HospiceProviderNumber
		,IC_ModelTypeIndicator
		,IC_ModelEndDateReasonCode
		,IC_ModelBenefitStatus
		,UpdatedMedicaidStatusForCommunityRAF_Beneficiary
		,CARA_StatusImplementationEndDate
		,PrescriberLimitation
		,PharmacyLimitation
		,SystemAssignedTransactionTrackingID
		,PlanAssignedTransactionTrackingID
		,[Filename]
		,FileRowNumber
		,FileDate
		,PCUG_Version
		,LoadDate
	FROM stage.CMS_DTRR_Detail

GO



CREATE OR ALTER VIEW stage.vwCMS_DTRR_VERBATIM AS

	SELECT 
		 BeneficiaryID
		,Surname
		,FirstName
		,MiddleInitial
		,GenderCode
		,DateOfBirth
		,RecordType
		,ContractNumber
		,PlanTransactionText
		,TransactionAcceptRejectStatusFlag
		,SystemAssignedTransactionTrackingID
		,PlanAssignedTransactionTrackingID
		,[Filename]
		,FileRowNumber
		,FileDate
		,PCUG_Version
		,LoadDate
	FROM stage.CMS_DTRR_Verbatim

GO



CREATE OR ALTER VIEW stage.vwCMS_PCUG_VERSION AS

	SELECT 
		 [Version] AS PCUG_Version
		,EffectiveDate
		,TermDate
	FROM stage.CMS_PCUG_Version

GO