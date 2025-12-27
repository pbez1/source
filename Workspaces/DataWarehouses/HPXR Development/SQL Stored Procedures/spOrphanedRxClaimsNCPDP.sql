USE [HPXR]

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 2015-03-17
-- Description:	Populate a staging table with Orphaned Facets Rx Claims that need to be matched and loading into RXCLAIMLINE_FACT. This is for Rx claims loaded in via the NCPDP staging table
-- Change Log
-- Date			User			Description of Change
-- 2018-03-13	James Hanson	Created Sproc
-- 2018-04-30	James Hanson	Adding logic to find any claims that were reversed in Facets but not at the PBM (similar added to Caremark side a few weeks ago)
-- 2018-07-11	James Hanson	Added Denied Indciator field and changed Days Supply and Quantity Dispensed to use the field from the original claim. Will set logic in the ETL to set those to 0 when denied and is not the reveral record
-- 2019-11-22	James Hanson	Added new PBM, Optum Rx
--
-- =============================================
/*testing
	exec spOrphanedRxClaimsNCPDP
	
*/
DROP PROCEDURE IF EXISTS [dbo].spOrphanedRxClaimsNCPDP
GO

CREATE PROCEDURE [dbo].spOrphanedRxClaimsNCPDP
	
as
BEGIN
	--exec [spOrphanedRxClaims]
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
	drop table IF EXISTS HPXR_STAGE.stage.[OrphanedRxClaimsNCPDP]
	
	SELECT
		ncpdp.[ID]
		,ncpdp.[DateInserted]
		,ncpdp.[Sender]
		,ncpdp.[CreationDate]
		,ncpdp.[CreationDateTime]
		,ncpdp.[RecordType]
		,ncpdp.[RecordIndicator]
		,ncpdp.[Eligible_EligibleCoverageCode]
		,ncpdp.[Eligible_UserBenefitID]
		,ncpdp.[Eligible_UserCoverageID]
		,ncpdp.[Eligible_EligibilityGroupID]
		,ncpdp.[Eligible_LineOfBusinessCode]
		,ncpdp.[Eligible_InsuranceCode]
		,ncpdp.[Eligible_ClientAssignedLocationCode]
		,ncpdp.[Eligible_ClientPassThrough]
		,ncpdp.[Cardholder_CardholderID]
		,ncpdp.[Cardholder_LastName]
		,ncpdp.[Cardholder_FirstName]
		,ncpdp.[Cardholder_MiddleInitial]
		,ncpdp.[Cardholder_NameSuffix]
		,ncpdp.[Cardholder_AddressLine]
		,ncpdp.[Cardholder_AddressLine2]
		,ncpdp.[Cardholder_City]
		,ncpdp.[Cardholder_StateProvinceAddress]
		,ncpdp.[Cardholder_ZIPPostalCode]
		,ncpdp.[Cardholder_EntityCountryCode]
		,ncpdp.[Cardholder_DateOfBirth]
		,ncpdp.[Cardholder_GenderCode]
		,ncpdp.[Cardholder_MedicarePlanCode]
		,ncpdp.[Cardholder_PayrollClass]
		,ncpdp.[PatientInfo_PatientIDQualifier]
		,ncpdp.[PatientInfo_PatientID]
		,ncpdp.[PatientInfo_LastName]
		,ncpdp.[PatientInfo_FirstName]
		,ncpdp.[PatientInfo_MiddleInitial]
		,ncpdp.[PatientInfo_NameSuffix]
		,ncpdp.[PatientInfo_AddressLine1]
		,ncpdp.[PatientInfo_AddressLine2]
		,ncpdp.[PatientInfo_City]
		,ncpdp.[PatientInfo_StateProvinceAddress]
		,ncpdp.[PatientInfo_ZIPPostalCode]
		,ncpdp.[PatientInfo_PatientCountryCode]
		,ncpdp.[PatientInfo_DateOfBirth]
		,ncpdp.[PatientInfo_PatientGenderCode]
		,ncpdp.[PatientInfo_EligibilityPatientRelationshipCode]
		,ncpdp.[PatientInfo_Age]
		,ncpdp.[PatientInfo_PersonCode]
		,ncpdp.[PatientInfo_PatientRelationshipCode]
		,ncpdp.[PatientInfo_EligibilityClarificationCode]
		,ncpdp.[PatientInfo_FacilityID]
		,ncpdp.[Benefit_GroupID]
		,ncpdp.[Benefit_CarrierNumber]
		,ncpdp.[Benefit_BenefitID]
		,ncpdp.[Benefit_ContractNumber]
		,ncpdp.[Benefit_BenefitType]
		,ncpdp.[Benefit_MemberSubmittedClaimProgramCode]
		,ncpdp.[Benefit_PosClaimOverrideCode1]
		,ncpdp.[Benefit_PosClaimOverrideCode2]
		,ncpdp.[Benefit_PosClaimOverrideCode3]
		,ncpdp.[Benefit_CopayModifierID]
		,ncpdp.[Benefit_PlanCutbackReasonCode]
		,ncpdp.[Benefit_PreferredAlternativeFileID]
		,ncpdp.[Benefit_OtherCoverageCode]
		,ncpdp.[Benefit_PlanBenefitCode]
		,ncpdp.[Benefit_PlanType]
		,ncpdp.[Pharmacy_ServiceProviderIDQualifier]
		,ncpdp.[Pharmacy_ServiceProviderID]
		,ncpdp.[Pharmacy_ServiceProviderIDQualifierAlternate]
		,ncpdp.[Pharmacy_ServiceProviderIDAlternate]
		,ncpdp.[Pharmacy_ServiceProviderChainCode]
		,ncpdp.[Pharmacy_PharmacyName]
		,ncpdp.[Pharmacy_AddressLine1]
		,ncpdp.[Pharmacy_AddressLine2]
		,ncpdp.[Pharmacy_City]
		,ncpdp.[Pharmacy_StateProvinceAddress]
		,ncpdp.[Pharmacy_ZIPPostalCode]
		,ncpdp.[Pharmacy_ServiceProviderCountyCode]
		,ncpdp.[Pharmacy_ServiceProviderCountryCode]
		,ncpdp.[Pharmacy_TelephoneNumber1]
		,ncpdp.[Pharmacy_TelephoneNumberExtension1]
		,ncpdp.[Pharmacy_PharmacyDispenserTypeQualifier]
		,ncpdp.[Pharmacy_PharmacyDispenserType]
		,ncpdp.[Pharmacy_PharmacyClassCodeQualifier]
		,ncpdp.[Pharmacy_PharmacyClassCode]
		,ncpdp.[Pharmacy_InNetworkIndicator]
		,ncpdp.[Pharmacy_NetworkReimbursementID]
		,ncpdp.[Prescriber_PrescriberIDQualifier]
		,ncpdp.[Prescriber_PrescriberID]
		,ncpdp.[Prescriber_PrescriberIDQualifierAlternate]
		,ncpdp.[Prescriber_PrescriberIDAlternate]
		,ncpdp.[Prescriber_PrescriberTaxonomy]
		,ncpdp.[Prescriber_PrescriberCertificationStatus]
		,ncpdp.[Prescriber_LastName3]
		,ncpdp.[Prescriber_FirstName3]
		,ncpdp.[Prescriber_TelephoneNumber2]
		,ncpdp.[Prescriber_TelephoneNumberExtension2]
		,ncpdp.[Prescriber_PrimaryCareProviderIDQualifier]
		,ncpdp.[Prescriber_PrimaryCareProviderID]
		,ncpdp.[Prescriber_LastName4]
		,ncpdp.[Prescriber_FirstName4]
		,ncpdp.[ClaimCategory_RecordStatusCode]
		,ncpdp.[ClaimCategory_ClaimMediaType]
		,ncpdp.[ClaimCategory_ProcessorPaymentClarificationCode]
		,ncpdp.[ClaimCategory_PrescriptionServiceReferenceNumberQualifier]
		,ncpdp.[ClaimCategory_PrescriptionServiceReferenceNumber]
		,ncpdp.[ClaimCategory_ProductServiceIDQualifier]
		,ncpdp.[ClaimCategory_ProductServiceID]
		,ncpdp.[ClaimCategory_DateOfService]
		,ncpdp.[ClaimCategory_AdjudicationDate]
		,ncpdp.[ClaimCategory_AdjudicationDateTime]
		,ncpdp.[ClaimCategory_OriginalClaimReceivedDate]
		,ncpdp.[ClaimCategory_ClaimSequenceNumber]
		,ncpdp.[ClaimCategory_BillingCycleEndDate]
		,ncpdp.[ClaimCategory_CommunicationTypeIndicator]
		,ncpdp.[ClaimCategory_PlaceOfService]
		,ncpdp.[ClaimCategory_PatientResidence]
		,ncpdp.[ClaimCategory_PrescriptionOriginCode]
		,ncpdp.[ClaimCategory_MemberSubmittedClaimPaymentReleaseDate]
		,ncpdp.[ClaimCategory_ClaimDateReceivedInTheMail]
		,ncpdp.[ClaimCategory_InternalMailOrderPrescriptionServiceReferenceNumber]
		,ncpdp.[ClaimCategory_VersionReleaseNumberoftheclaim]
		,ncpdp.[ClaimCategory_CheckDate]
		,ncpdp.[ClaimCategory_PaymentReferenceID]
		,ncpdp.[ClaimCategory_AssociatedPrescriptionServiceReferenceNumber]
		,ncpdp.[ClaimCategory_AssociatedPrescriptionServiceDate]
		,ncpdpOrig.[ClaimCategory_QuantityDispensed] as [ClaimCategory_QuantityDispensed]
		,ncpdp.[ClaimCategory_FillNumber]
		,ncpdpOrig.[ClaimCategory_DaysSupply] as [ClaimCategory_DaysSupply]
		,ncpdp.[ClaimCategory_DatePrescriptionWritten]
		,ncpdp.[ClaimCategory_DispenseAsWrittenDawProductSelectionCode]
		,ncpdp.[ClaimCategory_NumberOfRefillsAuthorized]
		,ncpdp.[ClaimCategory_SpecialPackagingIndicator]
		,ncpdp.[ClaimCategory_UnitOfMeasure]
		,ncpdp.[ClaimCategory_LevelOfService]
		,ncpdp.[ClaimCategory_DispensingStatus]
		,ncpdp.[ClaimCategory_QuantityIntendedToBeDispensed]
		,ncpdp.[ClaimCategory_QuantityPrescribed]
		,ncpdp.[ClaimCategory_DaysSupplyIntendedToBeDispensed]
		,ncpdp.[ClaimCategory_FillNumberCalculated]
		,ncpdp.[ClaimCategory_CompoundCode]
		,ncpdp.[ClaimCategory_CompoundType]
		,ncpdp.[ClaimCategory_CompoundRouteOfAdministration]
		,ncpdp.[ClaimCategory_RouteOfAdministration]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier1]
		,ncpdp.[ClaimCategory_DiagnosisCode1]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier2]
		,ncpdp.[ClaimCategory_DiagnosisCode2]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier3]
		,ncpdp.[ClaimCategory_DiagnosisCode3]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier4]
		,ncpdp.[ClaimCategory_DiagnosisCode4]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier5]
		,ncpdp.[ClaimCategory_DiagnosisCode5]
		,ncpdp.[ClaimCategory_ReasonForServiceCode1]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode1]
		,ncpdp.[ClaimCategory_ResultOfServiceCode1]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort1]
		,ncpdp.[ClaimCategory_ReasonForServiceCode2]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode2]
		,ncpdp.[ClaimCategory_ResultOfServiceCode2]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort2]
		,ncpdp.[ClaimCategory_ReasonForServiceCode3]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode3]
		,ncpdp.[ClaimCategory_ResultOfServiceCode3]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort3]
		,ncpdp.[ClaimCategory_ReasonForServiceCode4]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode4]
		,ncpdp.[ClaimCategory_ResultOfServiceCode4]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort4]
		,ncpdp.[ClaimCategory_ReasonForServiceCode5]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode5]
		,ncpdp.[ClaimCategory_ResultOfServiceCode5]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort5]
		,ncpdp.[ClaimCategory_ReasonForServiceCode6]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode6]
		,ncpdp.[ClaimCategory_ResultOfServiceCode6]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort6]
		,ncpdp.[ClaimCategory_ReasonForServiceCode7]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode7]
		,ncpdp.[ClaimCategory_ResultOfServiceCode7]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort7]
		,ncpdp.[ClaimCategory_ReasonForServiceCode8]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode8]
		,ncpdp.[ClaimCategory_ResultOfServiceCode8]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort8]
		,ncpdp.[ClaimCategory_ReasonForServiceCode9]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode9]
		,ncpdp.[ClaimCategory_ResultOfServiceCode9]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort9]
		,ncpdp.[ClaimCategory_AgentIDQualifier]
		,ncpdp.[ClaimCategory_AgentID]
		,ncpdp.[ClaimCategory_RejectOverrideCode]
		,ncpdp.[ClaimCategory_RejectCode1]
		,ncpdp.[ClaimCategory_RejectCode2]
		,ncpdp.[ClaimCategory_RejectCode3]
		,ncpdp.[ClaimCategory_RejectCode4]
		,ncpdp.[ClaimCategory_RejectCode5]
		,ncpdp.[WorkersComp_ClaimReferenceID]
		,ncpdp.[WorkersComp_DateOfInjury]
		,ncpdp.[Product_DatabaseIndicator]
		,ncpdp.[Product_ProductServiceName]
		,ncpdp.[Product_GenericName]
		,ncpdp.[Product_ProductStrength]
		,ncpdp.[Product_DosageFormCode]
		,ncpdp.[Product_Filler]
		,ncpdp.[Product_DrugType]
		,ncpdp.[Product_MaintenanceDrugIndicator]
		,ncpdp.[Product_DrugCategoryCode]
		,ncpdp.[Product_FederalDeaSchedule]
		,ncpdp.[Product_PrescriptionOverTheCounterIndicator]
		,ncpdp.[Product_SubmissionClarificationCode1]
		,ncpdp.[Product_SubmissionClarificationCode2]
		,ncpdp.[Product_SubmissionClarificationCode3]
		,ncpdp.[Product_FDADrugEfficacyCode]
		,ncpdp.[Product_ProductCodeQualifier1]
		,ncpdp.[Product_ProductCode1]
		,ncpdp.[Product_ProductCodeQualifier2]
		,ncpdp.[Product_ProductCode2]
		,ncpdp.[Product_ProductCodeQualifier3]
		,ncpdp.[Product_ProductCode3]
		,ncpdp.[Product_FederalUpperLimitIndicator]
		,ncpdp.[Product_PrescribedDaysSupply]
		,ncpdp.[Product_TherapeuticClassCodeQualifier1]
		,ncpdp.[Product_TherapeuticClassCode1]
		,ncpdp.[Product_TherapeuticClassCodeQualifier2]
		,ncpdp.[Product_TherapeuticClassCode2]
		,ncpdp.[Product_TherapeuticClassCodeQualifier3]
		,ncpdp.[Product_TherapeuticClassCode3]
		,ncpdp.[Product_TherapeuticClassCodeQualifier4]
		,ncpdp.[Product_TherapeuticClassCode4]
		,ncpdp.[Formulary_FormularyStatus]
		,ncpdp.[Formulary_ClientFormularyFlag]
		,ncpdp.[Formulary_TherapeuticChapter]
		,ncpdp.[Formulary_FormularyFileID]
		,ncpdp.[Formulary_FormularyCodeType]
		,ncpdp.[Pricing_IngredientCostPaid]
		,ncpdp.[Pricing_DispensingFeePaid]
		,ncpdp.[Pricing_TotalAmountPaidByAllSources]
		,ncpdp.[Pricing_AmountAttributedToSalesTax]
		,ncpdp.[Pricing_PatientPayAmount]
		,ncpdp.[Pricing_AmountOfCopay]
		,ncpdp.[Pricing_AmountOfCoinsurance]
		,ncpdp.[Pricing_AmountAttributedToProductSelection]
		,ncpdp.[Pricing_AmountAppliedToPeriodicDeductible]
		,ncpdp.[Pricing_AmountAttributedToProcessorFee]
		,ncpdp.[Pricing_AmountAttributedToProviderNetworkSelection]
		,ncpdp.[Pricing_AmountAttributedToProductSelectionBrandDrug]
		,ncpdp.[Pricing_PreferredFormularySelection1]
		,ncpdp.[Pricing_PreferredFormularySelection2]
		,ncpdp.[Pricing_Pricing_AmountAttributedToCoverageGap]
		,ncpdp.[Pricing_MacReducedIndicator]
		,ncpdp.[Pricing_ClientPricingBasisOfCost]
		,ncpdp.[Pricing_GenericIndicator]
		,ncpdp.[Pricing_OutOfPocketApplyAmount]
		,ncpdp.[Pricing_AverageCostPerQuantityUnitPrice]
		,ncpdp.[Pricing_AverageGenericUnitPrice]
		,ncpdp.[Pricing_AverageWholesaleUnitPrice]
		,ncpdp.[Pricing_FederalUpperLimitUnitPrice]
		,ncpdp.[Pricing_GrossAmountDue]
		,ncpdp.[Pricing_MacPrice]
		,ncpdp.[Pricing_IngredientCostSubmitted]
		,ncpdp.[Pricing_UsualAndCustomaryCharge]
		,ncpdp.[Pricing_FlatSalesTaxAmountPaid]
		,ncpdp.[Pricing_PercentageSalesTaxAmountPaid]
		,ncpdp.[Pricing_PercentageSalesTaxRatePaid]
		,ncpdp.[Pricing_PercentageSalesTaxBasisPaid]
		,ncpdp.[Pricing_IncentiveAmountPaid]
		,ncpdp.[Pricing_ProfessionalServiceFeePaid]
		,ncpdp.[Pricing_OtherAmountPaidQualifier1]
		,ncpdp.[Pricing_OtherAmountPaid1]
		,ncpdp.[Pricing_OtherAmountPaidQualifier2]
		,ncpdp.[Pricing_OtherAmountPaid2]
		,ncpdp.[Pricing_OtherAmountPaidQualifier3]
		,ncpdp.[Pricing_OtherAmountPaid3]
		,ncpdp.[Pricing_OtherPayerAmountRecognized]
		,ncpdp.[Pricing_PatientResponsibilityAmountQualifier1]
		,ncpdp.[Pricing_PatientResponsibilityAmount1]
		,ncpdp.[Pricing_PatientResponsibilityAmountQualifier2]
		,ncpdp.[Pricing_PatientResponsibilityAmount2]
		,ncpdp.[Pricing_NetAmountDue]
		,ncpdp.[Pricing_BasisOfReimbursementDetermination]
		,ncpdp.[Pricing_AccumulatedDeductibleAmount]
		,ncpdp.[Pricing_RemainingDeductibleAmount]
		,ncpdp.[Pricing_RemainingBenefitAmount]
		,ncpdp.[Pricing_CostDifferenceAmount]
		,ncpdp.[Pricing_ExcessCopayAmount]
		,ncpdp.[Pricing_MemberSubmitAmount]
		,ncpdp.[Pricing_HoldHarmlessAmount]
		,ncpdp.[Pricing_AmountExceedingPeriodicBenefitMaximum]
		,ncpdp.[Pricing_BasisOfCalculationDispensingFee]
		,ncpdp.[Pricing_BasisOfCalculationCopay]
		,ncpdp.[Pricing_BasisOfCalculationFlatSalesTax]
		,ncpdp.[Pricing_BasisOfCalculationPercentageSalesTax]
		,ncpdp.[Pricing_BasisOfCalculationCoinsurance]
		,ncpdp.[Pricing_TaxExemptIndicator]
		,ncpdp.[Pricing_PatientFormularyRebateAmount]
		,ncpdp.[Pricing_MedicareRecoveryIndicator]
		,ncpdp.[Pricing_MedicareRecoveryDispensingIndicator]
		,ncpdp.[Pricing_PatientSpendDownAmount]
		,ncpdp.[Pricing_HealthCareReimbursementAccountAmountApplied]
		,ncpdp.[Pricing_HealthCareReimbursementAccountAmountRemaining]
		,ncpdp.[Pricing_AdministrativeFeeEffectIndicator]
		,ncpdp.[Pricing_AdministrativeFeeAmount]
		,ncpdp.[Pricing_InvoicedAmount]
		,ncpdp.[Pricing_Filler1]
		,ncpdp.[Pricing_SpendingAccountAmountRemaining]
		,ncpdp.[Pricing_FundedAssistanceAmount]
		,ncpdp.[PACategory_PriorAuthorizationTypeCode]
		,ncpdp.[PACategory_PriorAuthorizationNumberSubmitted]
		,ncpdp.[PACategory_Assigned]
		,ncpdp.[PACategory_ProcessorDefinedPriorAuthorizationReasonCode]
		,ncpdp.[AdjustmentCat_AdjustmentReasonCode]
		,ncpdp.[AdjustmentCat_AdjustmentType]
		,ncpdp.[AdjustmentCat_TransactionIDCrossReference]
		,ncpdp.[COB_COBCarrierSubmitAmount]
		,ncpdp.[COB_EligibilityCOBIndicator]
		,ncpdp.[COB_COBPrimaryClaimType]
		,ncpdp.[COB_COBPrimaryPayerID]
		,ncpdp.[COB_Filler1]
		,ncpdp.[COB_COBPrimaryPayerAmountPaid]
		,ncpdp.[COB_COBPrimaryPayerDeductible]
		,ncpdp.[COB_COBPrimaryPayerCoinsurance]
		,ncpdp.[COB_COBPrimaryPayerCopay]
		,ncpdp.[COB_COBSecondaryPayerID]
		,ncpdp.[COB_Filler2]
		,ncpdp.[COB_COBSecondaryPayerAmountPaid]
		,ncpdp.[COB_COBSecondaryPayerDeductible]
		,ncpdp.[COB_COBSecondaryPayerCoinsurance]
		,ncpdp.[COB_COBSecondaryPayerCopay]
		,ncpdp.[Reference_TransactionID]
		,ncpdp.[Reference_AuthorizationNumber]
		,ncpdp.[Reference_ClientSpecificData]
		,ncpdp.[Reference_ProcessorSpecificData]
		,ncpdp.[Reference_CMSPartDDefinedQualifiedFacility]
		,ncpdp.[Versions_BenefitStageQualifier1]
		,ncpdp.[Versions_BenefitStageAmount1]
		,ncpdp.[Versions_BenefitStageQualifier2]
		,ncpdp.[Versions_BenefitStageAmount2]
		,ncpdp.[Versions_BenefitStageQualifier3]
		,ncpdp.[Versions_BenefitStageAmount3]
		,ncpdp.[Versions_BenefitStageQualifier4]
		,ncpdp.[Versions_BenefitStageAmount4]
		,ncpdp.[Versions_InvoicedDate]
		,ncpdp.[Versions_OutOfPocketRemainingAmount]
		,ncpdp.[Versions_CARDHOLDERIDAlternate]
		,ncpdp.[Versions_NumberOfGenericManufacturers]
		,ncpdp.[Versions_AgentIDQualifier2]
		,ncpdp.[Versions_AgentID2]
		,ncpdp.[Versions_AgentIDQualifier3]
		,ncpdp.[Versions_AgentID3]
		,ncpdp.[Versions_AgentIDQualifier4]
		,ncpdp.[Versions_AgentID4]
		,ncpdp.[Versions_AgentIDQualifier5]
		,ncpdp.[Versions_AgentID5]
		,ncpdp.[Versions_AgentIDQualifier6]
		,ncpdp.[Versions_AgentID6]
		,ncpdp.[Versions_AgentIDQualifier7]
		,ncpdp.[Versions_AgentID7]
		,ncpdp.[Versions_AgentIDQualifier8]
		,ncpdp.[Versions_AgentID8]
		,ncpdp.[Versions_AgentIDQualifier9]
		,ncpdp.[Versions_AgentID9]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier3]
		,ncpdp.[Versions_PatientResponsibilityAmount3]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier4]
		,ncpdp.[Versions_PatientResponsibilityAmount4]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier5]
		,ncpdp.[Versions_PatientResponsibilityAmount5]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier6]
		,ncpdp.[Versions_PatientResponsibilityAmount6]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier7]
		,ncpdp.[Versions_PatientResponsibilityAmount7]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier8]
		,ncpdp.[Versions_PatientResponsibilityAmount8]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier9]
		,ncpdp.[Versions_PatientResponsibilityAmount9]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier10]
		,ncpdp.[Versions_PatientResponsibilityAmount10]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier11]
		,ncpdp.[Versions_PatientResponsibilityAmount11]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier12]
		,ncpdp.[Versions_PatientResponsibilityAmount12]
		,ncpdp.[Versions_SpecialtyClaimIndicator]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode1]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode2]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode3]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode4]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode5]
		,ncpdp.[Versions_CopayWaiverAmount]
		,ncpdp.[Versions_CMSPartDContractID]
		,ncpdp.[Versions_MedicarePartDPlanBenefitPackagePBP]
		,ncpdp.[Versions_MedicareDrugCoverageCode]
		,ncpdp.[Versions_Filler1]
		,ncpdp.[CLCL_ID]
		,ncpdp.[MEME_CK]
		,ncpdp.[ProcessStatus]
		,ncpdp.[ProcessDate]
		,ncpdp.[CreatedBy]
		,ncpdp.[CreatedDate]
		,ncpdp.[ModifiedBy]
		,ncpdp.[ModifiedDate]
		,ncpdp.[FULL_CLAIM_ID]
		,ncpdp.[SOURCE_CD]
		,ncpdp.[SOURCE_DESC]
		,CMC_CLCL_CLAIM.CLCL_ID as CLCL_ID_FACETS
		, CMC_CLCL_CLAIM.CLCL_PAID_DT
		, CMC_CDML_CL_LINE.CDML_SEQ_NO as LineNumber
		, CMC_CDML_CL_LINE.CDML_CHG_AMT
		, CMC_CDML_CL_LINE.CDML_ALLOW
		, CMC_CDML_CL_LINE.CDML_DED_AMT
		, CMC_CDML_CL_LINE.CDML_COPAY_AMT
		, CMC_CDML_CL_LINE.CDML_COINS_AMT
		, CMC_CDML_CL_LINE.CDML_DISALL_AMT
		, CMC_CDML_CL_LINE.CDML_PR_PYMT_AMT
		, CMC_CDML_CL_LINE.CDML_PAID_AMT
		, CMC_CDML_CL_LINE.CDML_TOT_PA_LIAB
		,case when ncpdpRev.CLCL_ID is not null then 1 else 0 end ReversalExists --does reversal already exist?
		,case when CMC_CDML_CL_LINE.CDML_ALLOW = 0 then 1 else 0 end as DeniedInd
		INTO  HPXR_STAGE.stage.OrphanedRxClaimsNCPDP
		FROM
		FACETS.dbo.CMC_CLCL_CLAIM AS CMC_CLCL_CLAIM
			Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CMC_CDML_CL_LINE 
				ON CMC_CLCL_CLAIM.CLCL_ID = CMC_CDML_CL_LINE.CLCL_ID
			--join to caremark contrived to pull in prior record
			join HPXR_STAGE.[stage].aaRxNCPDPFormatted ncpdp
				on convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) = ncpdp.FULL_CLAIM_ID	--find prior caremark record
				and ncpdp.[ClaimCategory_RecordStatusCode] <> '3'	--don't pull the reversal record
			join HPXR_STAGE.[stage].aaRxNCPDPFormatted ncpdpRev
				on convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) = ncpdpRev.FULL_CLAIM_ID	--find prior caremark record
				and ncpdpRev.[ClaimCategory_RecordStatusCode] = '3'	--don't pull the reversal record
			--join to caremark contrived to pull in orig record
			join HPXR_STAGE.[stage].aaRxNCPDPFormatted ncpdpOrig
				on left(CMC_CLCL_CLAIM.CLCL_ID,10)+'00' = ncpdpOrig.FULL_CLAIM_ID	--find prior caremark record
				and ncpdpOrig.[ClaimCategory_RecordStatusCode] <> '3'	--don't pull the reversal record
			
	WHERE
		--CMC_CLCL_CLAIM.CLCL_ID = '144050666001'	--test claims
		--and
		CMC_CLCL_CLAIM.[CLCL_CUR_STS] in ('02','81','89','91')
		AND
		CMC_CLCL_CLAIM.CSPD_CAT = 'K'	--Pharmacy Product
		and
		CMC_CLCL_CLAIM.PRPR_ID in	--Proper Provider records for Caremark Rx Claims
		(
			'3999955'	--Medimpact
			,'3999954'	 --NWPS
			,'3999952'	--Optum Rx
		)
		and
		CMC_CLCL_CLAIM.CLCL_ID not like '%00'	--exclude originals
		and
		CMC_CLCL_CLAIM.CLCL_ID not in	--adjustment record not already in Caremark
		(
			select FULL_CLAIM_ID 
			from HPXR_STAGE.[stage].aaRxNCPDPFormatted
		)
		and
		--make sure prior claim is in table (if second adjustment in sequence and 1st adjustment not already processed then don't include, will get next time)
		convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) IN
		(
			select FULL_CLAIM_ID 
			from HPXR_STAGE.[stage].aaRxNCPDPFormatted
		)
	
		and
		--make sure the claim to be added has been adjusted (this is specifically for claims reversed in PBM but an adjustment was later made in Facets)
		convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)+1) IN
		(
			select futAdj.CLCL_ID 
			from FACETS.dbo.CMC_CLCL_CLAIM futAdj
			where 
				futAdj.PRPR_ID in	--Proper Provider records for Caremark Rx Claims
				(
					'3999955'	--Medimpact
					,'3999954'	 --NWPS
					,'3999952'	--Optum Rx
				)
				and
				ISNUMERIC(futAdj.CLCL_ID) = 1
				and
				futAdj.[CLCL_CUR_STS] in ('02','81','89','91')
				and
				convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)+1) = futAdj.CLCL_ID
				
			
		)
	INSERT INTO  HPXR_STAGE.stage.OrphanedRxClaimsNCPDP
	SELECT
		ncpdp.[ID]
		,ncpdp.[DateInserted]
		,ncpdp.[Sender]
		,ncpdp.[CreationDate]
		,ncpdp.[CreationDateTime]
		,ncpdp.[RecordType]
		,ncpdp.[RecordIndicator]
		,ncpdp.[Eligible_EligibleCoverageCode]
		,ncpdp.[Eligible_UserBenefitID]
		,ncpdp.[Eligible_UserCoverageID]
		,ncpdp.[Eligible_EligibilityGroupID]
		,ncpdp.[Eligible_LineOfBusinessCode]
		,ncpdp.[Eligible_InsuranceCode]
		,ncpdp.[Eligible_ClientAssignedLocationCode]
		,ncpdp.[Eligible_ClientPassThrough]
		,ncpdp.[Cardholder_CardholderID]
		,ncpdp.[Cardholder_LastName]
		,ncpdp.[Cardholder_FirstName]
		,ncpdp.[Cardholder_MiddleInitial]
		,ncpdp.[Cardholder_NameSuffix]
		,ncpdp.[Cardholder_AddressLine]
		,ncpdp.[Cardholder_AddressLine2]
		,ncpdp.[Cardholder_City]
		,ncpdp.[Cardholder_StateProvinceAddress]
		,ncpdp.[Cardholder_ZIPPostalCode]
		,ncpdp.[Cardholder_EntityCountryCode]
		,ncpdp.[Cardholder_DateOfBirth]
		,ncpdp.[Cardholder_GenderCode]
		,ncpdp.[Cardholder_MedicarePlanCode]
		,ncpdp.[Cardholder_PayrollClass]
		,ncpdp.[PatientInfo_PatientIDQualifier]
		,ncpdp.[PatientInfo_PatientID]
		,ncpdp.[PatientInfo_LastName]
		,ncpdp.[PatientInfo_FirstName]
		,ncpdp.[PatientInfo_MiddleInitial]
		,ncpdp.[PatientInfo_NameSuffix]
		,ncpdp.[PatientInfo_AddressLine1]
		,ncpdp.[PatientInfo_AddressLine2]
		,ncpdp.[PatientInfo_City]
		,ncpdp.[PatientInfo_StateProvinceAddress]
		,ncpdp.[PatientInfo_ZIPPostalCode]
		,ncpdp.[PatientInfo_PatientCountryCode]
		,ncpdp.[PatientInfo_DateOfBirth]
		,ncpdp.[PatientInfo_PatientGenderCode]
		,ncpdp.[PatientInfo_EligibilityPatientRelationshipCode]
		,ncpdp.[PatientInfo_Age]
		,ncpdp.[PatientInfo_PersonCode]
		,ncpdp.[PatientInfo_PatientRelationshipCode]
		,ncpdp.[PatientInfo_EligibilityClarificationCode]
		,ncpdp.[PatientInfo_FacilityID]
		,ncpdp.[Benefit_GroupID]
		,ncpdp.[Benefit_CarrierNumber]
		,ncpdp.[Benefit_BenefitID]
		,ncpdp.[Benefit_ContractNumber]
		,ncpdp.[Benefit_BenefitType]
		,ncpdp.[Benefit_MemberSubmittedClaimProgramCode]
		,ncpdp.[Benefit_PosClaimOverrideCode1]
		,ncpdp.[Benefit_PosClaimOverrideCode2]
		,ncpdp.[Benefit_PosClaimOverrideCode3]
		,ncpdp.[Benefit_CopayModifierID]
		,ncpdp.[Benefit_PlanCutbackReasonCode]
		,ncpdp.[Benefit_PreferredAlternativeFileID]
		,ncpdp.[Benefit_OtherCoverageCode]
		,ncpdp.[Benefit_PlanBenefitCode]
		,ncpdp.[Benefit_PlanType]
		,ncpdp.[Pharmacy_ServiceProviderIDQualifier]
		,ncpdp.[Pharmacy_ServiceProviderID]
		,ncpdp.[Pharmacy_ServiceProviderIDQualifierAlternate]
		,ncpdp.[Pharmacy_ServiceProviderIDAlternate]
		,ncpdp.[Pharmacy_ServiceProviderChainCode]
		,ncpdp.[Pharmacy_PharmacyName]
		,ncpdp.[Pharmacy_AddressLine1]
		,ncpdp.[Pharmacy_AddressLine2]
		,ncpdp.[Pharmacy_City]
		,ncpdp.[Pharmacy_StateProvinceAddress]
		,ncpdp.[Pharmacy_ZIPPostalCode]
		,ncpdp.[Pharmacy_ServiceProviderCountyCode]
		,ncpdp.[Pharmacy_ServiceProviderCountryCode]
		,ncpdp.[Pharmacy_TelephoneNumber1]
		,ncpdp.[Pharmacy_TelephoneNumberExtension1]
		,ncpdp.[Pharmacy_PharmacyDispenserTypeQualifier]
		,ncpdp.[Pharmacy_PharmacyDispenserType]
		,ncpdp.[Pharmacy_PharmacyClassCodeQualifier]
		,ncpdp.[Pharmacy_PharmacyClassCode]
		,ncpdp.[Pharmacy_InNetworkIndicator]
		,ncpdp.[Pharmacy_NetworkReimbursementID]
		,ncpdp.[Prescriber_PrescriberIDQualifier]
		,ncpdp.[Prescriber_PrescriberID]
		,ncpdp.[Prescriber_PrescriberIDQualifierAlternate]
		,ncpdp.[Prescriber_PrescriberIDAlternate]
		,ncpdp.[Prescriber_PrescriberTaxonomy]
		,ncpdp.[Prescriber_PrescriberCertificationStatus]
		,ncpdp.[Prescriber_LastName3]
		,ncpdp.[Prescriber_FirstName3]
		,ncpdp.[Prescriber_TelephoneNumber2]
		,ncpdp.[Prescriber_TelephoneNumberExtension2]
		,ncpdp.[Prescriber_PrimaryCareProviderIDQualifier]
		,ncpdp.[Prescriber_PrimaryCareProviderID]
		,ncpdp.[Prescriber_LastName4]
		,ncpdp.[Prescriber_FirstName4]
		,ncpdp.[ClaimCategory_RecordStatusCode]
		,ncpdp.[ClaimCategory_ClaimMediaType]
		,ncpdp.[ClaimCategory_ProcessorPaymentClarificationCode]
		,ncpdp.[ClaimCategory_PrescriptionServiceReferenceNumberQualifier]
		,ncpdp.[ClaimCategory_PrescriptionServiceReferenceNumber]
		,ncpdp.[ClaimCategory_ProductServiceIDQualifier]
		,ncpdp.[ClaimCategory_ProductServiceID]
		,ncpdp.[ClaimCategory_DateOfService]
		,ncpdp.[ClaimCategory_AdjudicationDate]
		,ncpdp.[ClaimCategory_AdjudicationDateTime]
		,ncpdp.[ClaimCategory_OriginalClaimReceivedDate]
		,ncpdp.[ClaimCategory_ClaimSequenceNumber]
		,ncpdp.[ClaimCategory_BillingCycleEndDate]
		,ncpdp.[ClaimCategory_CommunicationTypeIndicator]
		,ncpdp.[ClaimCategory_PlaceOfService]
		,ncpdp.[ClaimCategory_PatientResidence]
		,ncpdp.[ClaimCategory_PrescriptionOriginCode]
		,ncpdp.[ClaimCategory_MemberSubmittedClaimPaymentReleaseDate]
		,ncpdp.[ClaimCategory_ClaimDateReceivedInTheMail]
		,ncpdp.[ClaimCategory_InternalMailOrderPrescriptionServiceReferenceNumber]
		,ncpdp.[ClaimCategory_VersionReleaseNumberoftheclaim]
		,ncpdp.[ClaimCategory_CheckDate]
		,ncpdp.[ClaimCategory_PaymentReferenceID]
		,ncpdp.[ClaimCategory_AssociatedPrescriptionServiceReferenceNumber]
		,ncpdp.[ClaimCategory_AssociatedPrescriptionServiceDate]
		,ncpdpOrig.[ClaimCategory_QuantityDispensed] as [ClaimCategory_QuantityDispensed]
		,ncpdp.[ClaimCategory_FillNumber]
		,ncpdpOrig.[ClaimCategory_DaysSupply] as [ClaimCategory_DaysSupply]
		,ncpdp.[ClaimCategory_DatePrescriptionWritten]
		,ncpdp.[ClaimCategory_DispenseAsWrittenDawProductSelectionCode]
		,ncpdp.[ClaimCategory_NumberOfRefillsAuthorized]
		,ncpdp.[ClaimCategory_SpecialPackagingIndicator]
		,ncpdp.[ClaimCategory_UnitOfMeasure]
		,ncpdp.[ClaimCategory_LevelOfService]
		,ncpdp.[ClaimCategory_DispensingStatus]
		,ncpdp.[ClaimCategory_QuantityIntendedToBeDispensed]
		,ncpdp.[ClaimCategory_QuantityPrescribed]
		,ncpdp.[ClaimCategory_DaysSupplyIntendedToBeDispensed]
		,ncpdp.[ClaimCategory_FillNumberCalculated]
		,ncpdp.[ClaimCategory_CompoundCode]
		,ncpdp.[ClaimCategory_CompoundType]
		,ncpdp.[ClaimCategory_CompoundRouteOfAdministration]
		,ncpdp.[ClaimCategory_RouteOfAdministration]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier1]
		,ncpdp.[ClaimCategory_DiagnosisCode1]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier2]
		,ncpdp.[ClaimCategory_DiagnosisCode2]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier3]
		,ncpdp.[ClaimCategory_DiagnosisCode3]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier4]
		,ncpdp.[ClaimCategory_DiagnosisCode4]
		,ncpdp.[ClaimCategory_DiagnosisCodeQualifier5]
		,ncpdp.[ClaimCategory_DiagnosisCode5]
		,ncpdp.[ClaimCategory_ReasonForServiceCode1]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode1]
		,ncpdp.[ClaimCategory_ResultOfServiceCode1]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort1]
		,ncpdp.[ClaimCategory_ReasonForServiceCode2]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode2]
		,ncpdp.[ClaimCategory_ResultOfServiceCode2]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort2]
		,ncpdp.[ClaimCategory_ReasonForServiceCode3]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode3]
		,ncpdp.[ClaimCategory_ResultOfServiceCode3]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort3]
		,ncpdp.[ClaimCategory_ReasonForServiceCode4]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode4]
		,ncpdp.[ClaimCategory_ResultOfServiceCode4]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort4]
		,ncpdp.[ClaimCategory_ReasonForServiceCode5]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode5]
		,ncpdp.[ClaimCategory_ResultOfServiceCode5]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort5]
		,ncpdp.[ClaimCategory_ReasonForServiceCode6]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode6]
		,ncpdp.[ClaimCategory_ResultOfServiceCode6]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort6]
		,ncpdp.[ClaimCategory_ReasonForServiceCode7]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode7]
		,ncpdp.[ClaimCategory_ResultOfServiceCode7]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort7]
		,ncpdp.[ClaimCategory_ReasonForServiceCode8]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode8]
		,ncpdp.[ClaimCategory_ResultOfServiceCode8]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort8]
		,ncpdp.[ClaimCategory_ReasonForServiceCode9]
		,ncpdp.[ClaimCategory_ProfessionalServiceCode9]
		,ncpdp.[ClaimCategory_ResultOfServiceCode9]
		,ncpdp.[ClaimCategory_DURPPSLevelOfEffort9]
		,ncpdp.[ClaimCategory_AgentIDQualifier]
		,ncpdp.[ClaimCategory_AgentID]
		,ncpdp.[ClaimCategory_RejectOverrideCode]
		,ncpdp.[ClaimCategory_RejectCode1]
		,ncpdp.[ClaimCategory_RejectCode2]
		,ncpdp.[ClaimCategory_RejectCode3]
		,ncpdp.[ClaimCategory_RejectCode4]
		,ncpdp.[ClaimCategory_RejectCode5]
		,ncpdp.[WorkersComp_ClaimReferenceID]
		,ncpdp.[WorkersComp_DateOfInjury]
		,ncpdp.[Product_DatabaseIndicator]
		,ncpdp.[Product_ProductServiceName]
		,ncpdp.[Product_GenericName]
		,ncpdp.[Product_ProductStrength]
		,ncpdp.[Product_DosageFormCode]
		,ncpdp.[Product_Filler]
		,ncpdp.[Product_DrugType]
		,ncpdp.[Product_MaintenanceDrugIndicator]
		,ncpdp.[Product_DrugCategoryCode]
		,ncpdp.[Product_FederalDeaSchedule]
		,ncpdp.[Product_PrescriptionOverTheCounterIndicator]
		,ncpdp.[Product_SubmissionClarificationCode1]
		,ncpdp.[Product_SubmissionClarificationCode2]
		,ncpdp.[Product_SubmissionClarificationCode3]
		,ncpdp.[Product_FDADrugEfficacyCode]
		,ncpdp.[Product_ProductCodeQualifier1]
		,ncpdp.[Product_ProductCode1]
		,ncpdp.[Product_ProductCodeQualifier2]
		,ncpdp.[Product_ProductCode2]
		,ncpdp.[Product_ProductCodeQualifier3]
		,ncpdp.[Product_ProductCode3]
		,ncpdp.[Product_FederalUpperLimitIndicator]
		,ncpdp.[Product_PrescribedDaysSupply]
		,ncpdp.[Product_TherapeuticClassCodeQualifier1]
		,ncpdp.[Product_TherapeuticClassCode1]
		,ncpdp.[Product_TherapeuticClassCodeQualifier2]
		,ncpdp.[Product_TherapeuticClassCode2]
		,ncpdp.[Product_TherapeuticClassCodeQualifier3]
		,ncpdp.[Product_TherapeuticClassCode3]
		,ncpdp.[Product_TherapeuticClassCodeQualifier4]
		,ncpdp.[Product_TherapeuticClassCode4]
		,ncpdp.[Formulary_FormularyStatus]
		,ncpdp.[Formulary_ClientFormularyFlag]
		,ncpdp.[Formulary_TherapeuticChapter]
		,ncpdp.[Formulary_FormularyFileID]
		,ncpdp.[Formulary_FormularyCodeType]
		,ncpdp.[Pricing_IngredientCostPaid]
		,ncpdp.[Pricing_DispensingFeePaid]
		,ncpdp.[Pricing_TotalAmountPaidByAllSources]
		,ncpdp.[Pricing_AmountAttributedToSalesTax]
		,ncpdp.[Pricing_PatientPayAmount]
		,ncpdp.[Pricing_AmountOfCopay]
		,ncpdp.[Pricing_AmountOfCoinsurance]
		,ncpdp.[Pricing_AmountAttributedToProductSelection]
		,ncpdp.[Pricing_AmountAppliedToPeriodicDeductible]
		,ncpdp.[Pricing_AmountAttributedToProcessorFee]
		,ncpdp.[Pricing_AmountAttributedToProviderNetworkSelection]
		,ncpdp.[Pricing_AmountAttributedToProductSelectionBrandDrug]
		,ncpdp.[Pricing_PreferredFormularySelection1]
		,ncpdp.[Pricing_PreferredFormularySelection2]
		,ncpdp.[Pricing_Pricing_AmountAttributedToCoverageGap]
		,ncpdp.[Pricing_MacReducedIndicator]
		,ncpdp.[Pricing_ClientPricingBasisOfCost]
		,ncpdp.[Pricing_GenericIndicator]
		,ncpdp.[Pricing_OutOfPocketApplyAmount]
		,ncpdp.[Pricing_AverageCostPerQuantityUnitPrice]
		,ncpdp.[Pricing_AverageGenericUnitPrice]
		,ncpdp.[Pricing_AverageWholesaleUnitPrice]
		,ncpdp.[Pricing_FederalUpperLimitUnitPrice]
		,ncpdp.[Pricing_GrossAmountDue]
		,ncpdp.[Pricing_MacPrice]
		,ncpdp.[Pricing_IngredientCostSubmitted]
		,ncpdp.[Pricing_UsualAndCustomaryCharge]
		,ncpdp.[Pricing_FlatSalesTaxAmountPaid]
		,ncpdp.[Pricing_PercentageSalesTaxAmountPaid]
		,ncpdp.[Pricing_PercentageSalesTaxRatePaid]
		,ncpdp.[Pricing_PercentageSalesTaxBasisPaid]
		,ncpdp.[Pricing_IncentiveAmountPaid]
		,ncpdp.[Pricing_ProfessionalServiceFeePaid]
		,ncpdp.[Pricing_OtherAmountPaidQualifier1]
		,ncpdp.[Pricing_OtherAmountPaid1]
		,ncpdp.[Pricing_OtherAmountPaidQualifier2]
		,ncpdp.[Pricing_OtherAmountPaid2]
		,ncpdp.[Pricing_OtherAmountPaidQualifier3]
		,ncpdp.[Pricing_OtherAmountPaid3]
		,ncpdp.[Pricing_OtherPayerAmountRecognized]
		,ncpdp.[Pricing_PatientResponsibilityAmountQualifier1]
		,ncpdp.[Pricing_PatientResponsibilityAmount1]
		,ncpdp.[Pricing_PatientResponsibilityAmountQualifier2]
		,ncpdp.[Pricing_PatientResponsibilityAmount2]
		,ncpdp.[Pricing_NetAmountDue]
		,ncpdp.[Pricing_BasisOfReimbursementDetermination]
		,ncpdp.[Pricing_AccumulatedDeductibleAmount]
		,ncpdp.[Pricing_RemainingDeductibleAmount]
		,ncpdp.[Pricing_RemainingBenefitAmount]
		,ncpdp.[Pricing_CostDifferenceAmount]
		,ncpdp.[Pricing_ExcessCopayAmount]
		,ncpdp.[Pricing_MemberSubmitAmount]
		,ncpdp.[Pricing_HoldHarmlessAmount]
		,ncpdp.[Pricing_AmountExceedingPeriodicBenefitMaximum]
		,ncpdp.[Pricing_BasisOfCalculationDispensingFee]
		,ncpdp.[Pricing_BasisOfCalculationCopay]
		,ncpdp.[Pricing_BasisOfCalculationFlatSalesTax]
		,ncpdp.[Pricing_BasisOfCalculationPercentageSalesTax]
		,ncpdp.[Pricing_BasisOfCalculationCoinsurance]
		,ncpdp.[Pricing_TaxExemptIndicator]
		,ncpdp.[Pricing_PatientFormularyRebateAmount]
		,ncpdp.[Pricing_MedicareRecoveryIndicator]
		,ncpdp.[Pricing_MedicareRecoveryDispensingIndicator]
		,ncpdp.[Pricing_PatientSpendDownAmount]
		,ncpdp.[Pricing_HealthCareReimbursementAccountAmountApplied]
		,ncpdp.[Pricing_HealthCareReimbursementAccountAmountRemaining]
		,ncpdp.[Pricing_AdministrativeFeeEffectIndicator]
		,ncpdp.[Pricing_AdministrativeFeeAmount]
		,ncpdp.[Pricing_InvoicedAmount]
		,ncpdp.[Pricing_Filler1]
		,ncpdp.[Pricing_SpendingAccountAmountRemaining]
		,ncpdp.[Pricing_FundedAssistanceAmount]
		,ncpdp.[PACategory_PriorAuthorizationTypeCode]
		,ncpdp.[PACategory_PriorAuthorizationNumberSubmitted]
		,ncpdp.[PACategory_Assigned]
		,ncpdp.[PACategory_ProcessorDefinedPriorAuthorizationReasonCode]
		,ncpdp.[AdjustmentCat_AdjustmentReasonCode]
		,ncpdp.[AdjustmentCat_AdjustmentType]
		,ncpdp.[AdjustmentCat_TransactionIDCrossReference]
		,ncpdp.[COB_COBCarrierSubmitAmount]
		,ncpdp.[COB_EligibilityCOBIndicator]
		,ncpdp.[COB_COBPrimaryClaimType]
		,ncpdp.[COB_COBPrimaryPayerID]
		,ncpdp.[COB_Filler1]
		,ncpdp.[COB_COBPrimaryPayerAmountPaid]
		,ncpdp.[COB_COBPrimaryPayerDeductible]
		,ncpdp.[COB_COBPrimaryPayerCoinsurance]
		,ncpdp.[COB_COBPrimaryPayerCopay]
		,ncpdp.[COB_COBSecondaryPayerID]
		,ncpdp.[COB_Filler2]
		,ncpdp.[COB_COBSecondaryPayerAmountPaid]
		,ncpdp.[COB_COBSecondaryPayerDeductible]
		,ncpdp.[COB_COBSecondaryPayerCoinsurance]
		,ncpdp.[COB_COBSecondaryPayerCopay]
		,ncpdp.[Reference_TransactionID]
		,ncpdp.[Reference_AuthorizationNumber]
		,ncpdp.[Reference_ClientSpecificData]
		,ncpdp.[Reference_ProcessorSpecificData]
		,ncpdp.[Reference_CMSPartDDefinedQualifiedFacility]
		,ncpdp.[Versions_BenefitStageQualifier1]
		,ncpdp.[Versions_BenefitStageAmount1]
		,ncpdp.[Versions_BenefitStageQualifier2]
		,ncpdp.[Versions_BenefitStageAmount2]
		,ncpdp.[Versions_BenefitStageQualifier3]
		,ncpdp.[Versions_BenefitStageAmount3]
		,ncpdp.[Versions_BenefitStageQualifier4]
		,ncpdp.[Versions_BenefitStageAmount4]
		,ncpdp.[Versions_InvoicedDate]
		,ncpdp.[Versions_OutOfPocketRemainingAmount]
		,ncpdp.[Versions_CARDHOLDERIDAlternate]
		,ncpdp.[Versions_NumberOfGenericManufacturers]
		,ncpdp.[Versions_AgentIDQualifier2]
		,ncpdp.[Versions_AgentID2]
		,ncpdp.[Versions_AgentIDQualifier3]
		,ncpdp.[Versions_AgentID3]
		,ncpdp.[Versions_AgentIDQualifier4]
		,ncpdp.[Versions_AgentID4]
		,ncpdp.[Versions_AgentIDQualifier5]
		,ncpdp.[Versions_AgentID5]
		,ncpdp.[Versions_AgentIDQualifier6]
		,ncpdp.[Versions_AgentID6]
		,ncpdp.[Versions_AgentIDQualifier7]
		,ncpdp.[Versions_AgentID7]
		,ncpdp.[Versions_AgentIDQualifier8]
		,ncpdp.[Versions_AgentID8]
		,ncpdp.[Versions_AgentIDQualifier9]
		,ncpdp.[Versions_AgentID9]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier3]
		,ncpdp.[Versions_PatientResponsibilityAmount3]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier4]
		,ncpdp.[Versions_PatientResponsibilityAmount4]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier5]
		,ncpdp.[Versions_PatientResponsibilityAmount5]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier6]
		,ncpdp.[Versions_PatientResponsibilityAmount6]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier7]
		,ncpdp.[Versions_PatientResponsibilityAmount7]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier8]
		,ncpdp.[Versions_PatientResponsibilityAmount8]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier9]
		,ncpdp.[Versions_PatientResponsibilityAmount9]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier10]
		,ncpdp.[Versions_PatientResponsibilityAmount10]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier11]
		,ncpdp.[Versions_PatientResponsibilityAmount11]
		,ncpdp.[Versions_PatientResponsibilityAmountQualifier12]
		,ncpdp.[Versions_PatientResponsibilityAmount12]
		,ncpdp.[Versions_SpecialtyClaimIndicator]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode1]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode2]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode3]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode4]
		,ncpdp.[Versions_MemberSubmittedClaimRejectCode5]
		,ncpdp.[Versions_CopayWaiverAmount]
		,ncpdp.[Versions_CMSPartDContractID]
		,ncpdp.[Versions_MedicarePartDPlanBenefitPackagePBP]
		,ncpdp.[Versions_MedicareDrugCoverageCode]
		,ncpdp.[Versions_Filler1]
		,ncpdp.[CLCL_ID]
		,ncpdp.[MEME_CK]
		,ncpdp.[ProcessStatus]
		,ncpdp.[ProcessDate]
		,ncpdp.[CreatedBy]
		,ncpdp.[CreatedDate]
		,ncpdp.[ModifiedBy]
		,ncpdp.[ModifiedDate]
		,ncpdp.[FULL_CLAIM_ID]
		,ncpdp.[SOURCE_CD]
		,ncpdp.[SOURCE_DESC]
		,CMC_CLCL_CLAIM.CLCL_ID as CLCL_ID_FACETS
		--, CMC_CLCL_CLAIM.MEME_CK
		--, CMC_CLCL_CLAIM.GRGR_CK
		--, CMC_CLCL_CLAIM.SBSB_CK
		--, CMC_CLCL_CLAIM.SGSG_CK
		--, CMC_CLCL_CLAIM.CLCL_LAST_ACT_DTM
		--, CMC_CLCL_CLAIM.CLCL_INPUT_DT
		--, CMC_CLCL_CLAIM.CLCL_RECD_DT
		, CMC_CLCL_CLAIM.CLCL_PAID_DT
		--, CMC_CLCL_CLAIM.CLCL_LOW_SVC_DT
		--, CMC_CLCL_CLAIM.CLCL_HIGH_SVC_DT
		--, CMC_CLCL_CLAIM.CSPD_CAT
		--, CMC_CLCL_CLAIM.CSPI_ID
		--, CMC_CLCL_CLAIM.CLCL_ID_ADJ_TO
		--, CMC_CLCL_CLAIM.CLCL_ID_ADJ_FROM
		--, CMC_CLCL_CLAIM.CLCL_ID_CRTE_FROM
		--, CMC_CLCL_CLAIM.PDPD_ID
		--, CMC_CLCL_CLAIM.NWNW_ID
		--, CMC_CLCL_CLAIM.AGAG_ID
		--, CMC_CLCL_CLAIM.CLCL_PAYEE_PR_ID
		--, CMC_CLCL_CLAIM.PRPR_ID
		--, CMC_CLCL_CLAIM.CLCL_PRPR_ID_PCP
		--, CMC_CLCL_CLAIM.CLCL_PA_ACCT_NO
		--, CMC_CLCL_CLAIM.CLCL_TOT_CHG
		--, CMC_CLCL_CLAIM.CLCL_TOT_PAYABLE
		--, CMC_CLCL_CLAIM.CLCL_BATCH_ID
		--, CMC_CLCL_CLAIM.CLCL_MICRO_ID
		--, CMC_CLCL_CLAIM.PRAD_TYPE
		, CMC_CDML_CL_LINE.CDML_SEQ_NO as LineNumber
		--, CMC_CDML_CL_LINE.CDML_TO_DT
		--, CMC_CDML_CL_LINE.CDML_FROM_DT
		, CMC_CDML_CL_LINE.CDML_CHG_AMT
		--, CMC_CDML_CL_LINE.CDML_CONSIDER_CHG
		, CMC_CDML_CL_LINE.CDML_ALLOW
		--, CMC_CDML_CL_LINE.CDML_UNITS
		--, CMC_CDML_CL_LINE.CDML_UNITS_ALLOW
		, CMC_CDML_CL_LINE.CDML_DED_AMT
		, CMC_CDML_CL_LINE.CDML_COPAY_AMT
		, CMC_CDML_CL_LINE.CDML_COINS_AMT
		--, CMC_CDML_CL_LINE.CDML_RISK_WH_AMT
		, CMC_CDML_CL_LINE.CDML_DISALL_AMT
		--, CMC_CDML_CL_LINE.CDML_DISC_AMT
		--, CMC_CDML_CL_LINE.CDML_SB_PYMT_AMT
		, CMC_CDML_CL_LINE.CDML_PR_PYMT_AMT
		, CMC_CDML_CL_LINE.CDML_PAID_AMT
		--, CMC_CDML_CL_LINE.CDML_SUP_DISC_AMT
		--, CMC_CDML_CL_LINE.IDCD_ID
		--, CMC_CDML_CL_LINE.IPCD_ID
		--, CMC_CLCL_CLAIM.CLCL_CL_TYPE
		--, CMC_CDML_CL_LINE.LOBD_ID
		--, CMC_CLCL_CLAIM.CSCS_ID
		--, CMC_CDML_CL_LINE.RCRC_ID
		--, CMC_CLCL_CLAIM.CLCL_PRE_PRICE_IND
		--, CMC_CLCL_CLAIM.CLCL_PAY_PR_IND
		--, CMC_CLCL_CLAIM.CLCL_CE_IND
		--, CMC_CLCL_CLAIM.CLCL_CAP_IND
		--, CMC_CDML_CL_LINE.SESE_ID
		--, CMC_CDML_CL_LINE.SESE_RULE
		--, CMC_CLCL_CLAIM.CLST_SEQ_NO
		--, CMC_CDML_CL_LINE.PSCD_ID
		--, CMC_CDML_CL_LINE.CDML_ROOM_TYPE
		--, CMC_CDML_CL_LINE.CDML_DISALL_EXCD
		--, CMC_CDML_CL_LINE.CDML_EOB_EXCD
		--, CMC_CLCL_CLAIM.USUS_ID
		--, CMC_CLCL_CLAIM.CLCL_ACD_IND
		--, CMC_CLCL_CLAIM.CLCL_ACD_DT
		--, CMC_CDML_CL_LINE.CRPL_POOL_ID
		--, CMC_CLCL_CLAIM.CLCL_PRPR_ID_REF
		--, CMC_CLCL_CLAIM.CLCL_ACPT_DTM
		--, CMC_CDML_CL_LINE.CDML_SEPY_ACCT_CAT
		--, CMC_CDML_CL_LINE.CDML_ALLOW
		--, CMC_CDML_CL_LINE.CDML_CL_NTWK_IND
		--, CMC_CDML_CL_LINE.LTLT_PFX
		--, CMC_CDML_CL_LINE.DEDE_PFX
		--, CMC_CDML_CL_LINE.CDML_DED_ACC_NO
		--, CMC_CDML_CL_LINE.CDML_PRICE_IND
		--, CMC_CDML_CL_LINE.CDML_CAP_IND
		, CMC_CDML_CL_LINE.CDML_TOT_PA_LIAB
		--, CMC_CDML_CL_LINE.CDML_DIS_PA_LIAB
		--, CMC_CDML_CL_LINE.PRPR_ID
		--, CMC_CDML_CL_LINE.CDML_IPCD_MOD2
		--, CMC_CDML_CL_LINE.CDML_IPCD_MOD3
		--, CMC_CDML_CL_LINE.CDML_IPCD_MOD4 
		--,case when CMC_CDML_CL_LINE.CDML_ALLOW = 0 then 'Reversal' else 'Adjustment' end as ClaimType
		,case when ncpdpRev.CLCL_ID is not null then 1 else 0 end ReversalExists --does reversal already exist?
		,case when CMC_CDML_CL_LINE.CDML_ALLOW = 0 then 1 else 0 end as DeniedInd
	FROM
		FACETS.dbo.CMC_CLCL_CLAIM AS CMC_CLCL_CLAIM
			Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CMC_CDML_CL_LINE 
				ON CMC_CLCL_CLAIM.CLCL_ID = CMC_CDML_CL_LINE.CLCL_ID
			--join to caremark contrived to pull in original record
			join HPXR_STAGE.[stage].aaRxNCPDPFormatted ncpdp
				on convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) = ncpdp.FULL_CLAIM_ID	--find prior caremark record
				and ncpdp.[ClaimCategory_RecordStatusCode] <> '3'	--don't pull the reversal record
			left join HPXR_STAGE.[stage].aaRxNCPDPFormatted ncpdpRev
				on convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) = ncpdpRev.FULL_CLAIM_ID	--find prior caremark record
				and ncpdpRev.[ClaimCategory_RecordStatusCode] = '3'	--don't pull the reversal record
			--join to caremark contrived to pull in orig record
			join HPXR_STAGE.[stage].aaRxNCPDPFormatted ncpdpOrig
				on left(CMC_CLCL_CLAIM.CLCL_ID,10)+'00' = ncpdpOrig.FULL_CLAIM_ID	--find prior caremark record
				and ncpdpOrig.[ClaimCategory_RecordStatusCode] <> '3'	--don't pull the reversal record
			
	WHERE
		--CMC_CLCL_CLAIM.CLCL_ID = '174217476101'
		--CMC_CLCL_CLAIM.CLCL_ID = '144150004701'	--test claims
		--and
		CMC_CLCL_CLAIM.[CLCL_CUR_STS] in ('02','81','89','91')
		AND
		CMC_CLCL_CLAIM.CSPD_CAT = 'K'	--Pharmacy Product
		and
		CMC_CLCL_CLAIM.PRPR_ID in	--Proper Provider records for NCPDP Rx Claims
		(
			'3999955'	--Medimpact
			,'3999954'	 --NWPS
			,'3999952'	--Optum Rx
		)
		and
		CMC_CLCL_CLAIM.CLCL_ID not like '%00'	--exclude originals
		and
		ncpdpRev.CLCL_ID is null	--make sure adjustment record isn't already in NCPDP Table
		and
		CMC_CLCL_CLAIM.CLCL_ID not in	--adjustment record not already in NCPDP Table
		(
			select FULL_CLAIM_ID 
			from HPXR_STAGE.[stage].aaRxNCPDPFormatted
		)
		and	
		--make sure prior claim is in table (if second adjustment in sequence and 1st adjustment not already processed then don't include, will get next time)
		convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) IN
		(
			select FULL_CLAIM_ID 
			from HPXR_STAGE.[stage].aaRxNCPDPFormatted
		)

		--select *
		--from
		--HPXR_STAGE.[stage].aaRxNCPDPFormatted ncpdpRev
		--where '174217476100' = ncpdpRev.CLCL_ID	--find prior caremark record
		--		and ncpdpRev.[ClaimCategory_RecordStatusCode] = '3'

		
END


GO
