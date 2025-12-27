use HPXR
GO

--create schema aux
--GO

CREATE OR ALTER  VIEW aux.[vwAcxiomRawData] 
AS
SELECT 
	[MEM_KEY]
	--,[FirstName]
	--,[MiddleInitial]
	--,[LastName]
	--,[AddressLine1]
	--,[AddressLine2]
	,[City]
	,[StateCode]
	,[PostalCode]
	,[MasterMemberID]
	,[BusinessSegment]
	,[FacetsMemberID]
	,[AllergyRelatedInterest]
	,[ArthritisMobilityInterest]
	,[CholesterolFocus]
	,[DiabeticInterest]
	,CASE WHEN [DisabledInterest] = 'Y' THEN '1' ELSE [DisabledInterest] END AS DisabledInterest
	,[HomeopathicInterest]
	,[OrganicFocus]
	,[OrthopedicInterest]
	,[SeniorNeedsInterest]
	,[BuyingChannelPrefPropensityScoreInternet]
	,[BuyingChannelPrefPropensityScoreMail]
	,[BuyingChannelPrefPropensityScorePhone]
	,[MediaChannelUsageInternet]
	,[MediaChannelUsageCellPhone]
	,[MediaChannelUsagePrimetimeTV]
	,[MediaChannelUsageDaytimeTV]
	,[MediaChannelUsageOutdoor]
	,[MediaChannelUsageYellowpages]
	,[MediachannelUsageRadio]
	,[MediaChannelUsageMagazine]
	,[MediaChannelUsageNewspaper]
	,[AntiAging]
	,[Cardiac]
	,[DietWeightLoss]
	,[FemaleWellness]
	,[GreenProducts]
	,[JointMobility]
	,[MedSupplies]
	,[MedSuppliesAllergyRelated]
	,[MedSuppliesAlternativeMedicine]
	,[MedSuppliesArthritisMobility]
	,[MedSuppliesDiabetic]
	,[MedSuppliesOrthopedic]
	,[MedSuppliesSeniorNeeds]
	,[MedSuppliesSightRelated]
	,[MedSuppliesSunProtection]
	,[NewAge]
	,[NutraceuticalsVitamins]
	,[PotencyProstate]
	,[VitaminsNutrition]
	,[WeightGainMuscleBuilding]
	,[SmokingTobacco]
	,[InternetOnlineServiceUser]
	,[ExerciseHealthGrouping]
	,[HomePropertyTypeDetail]
	,[HomeYearBuiltActual]
	,[OccupationFirstIndividual]
	,[HomeOwnerRenter]
	,[HomeLengthofResidence]
	,[DwellingType]
	,[MaritalStatus]
	,[BaseRecordVerificationDate]
	,[MailOrderBuyer]
	,[AgeTwoYearIncrementsFirstIndividual]
	,[AgeTwoYearIncrementsSecondIndividual]
	,[MailOrderResponder]
	,[PresenceChildrenNew]
	,[AgeTwoYearIncrementsInputIndividual]
	,[NumberAdults]
	,[OccupationInputIndividual]
	,[InfoBasePositiveMatchIndicator]
	,[NumberSources]
	,[EstimatedHouseholdIncome]
	,[EstimatedHomeMarketValue]
	,[VehicleNumberOwned]
	,[VehicleDominantLifestyleIndicator]
	,[OnlinePurchasingIndicator]
	,[GenderInputIndividual]
	,[OverallMatchIndicator]
	,[RetailLastActivityDate]
	,[RetailPurchMostFrequentCategory]
	,[EducationFirstIndividual]
	,[EducationSecondIndividual]
	,[EducationInputIndividual]
	,[SuppressionMailDMA]
	,[LifestageClusterCode]
	,[LifestageClusterCodePrecisionLevel]
	,[LifestageInsuranceGrpClusterCode]
	,[LifestageInsuranceGrpClusterCodePrecisionLevel]
	,[NumberofChildren100Pct]
	,[NumberofChildren100PctPrecisionLevel]
	,[TruckOwner]
	,[MotorcycleOwner]
	,[RVOwner]
	,[MailOrderApparelFemale]
	,[MailOrderApparelJewelry]
	,[MailOrderApparelMaleApparel]
	,[MailOrderApparelPlusSizeWomensClothing]
	,[MailOrderApparelTeenFashion]
	,[MailOrderApparelUnknownType]
	,[MailOrderArtAntique]
	,[MailOrderArtsandCrafts]
	,[MailOrderAutoSupplies]
	,[MailOrderBeauty]
	,[MailOrderBook]
	,[MailOrderChildrensMerchandise]
	,[MailOrderCollectible]
	,[MailOrderComputerSoftware]
	,[MailOrderElectronic]
	,[MailOrderEquestrian]
	,[MailOrderFood]
	,[MailOrderGeneralGiftsMerchandise]
	,[MailOrderGift]
	,[MailOrderHealth]
	,[MailOrderHomeFurnishingDecorating]
	,[MailOrderMerchandiseHighTicket]
	,[MailOrderMerchandiseLowTicket]
	,[MailOrderMusic]
	,[MailOrderGardening]
	,[MailOrderHuntingFishing]
	,[MailOrderPetSupplies]
	,[MailOrderSportsGolf]
	,[MailOrderSports]
	,[MailOrderTravel]
	,[MailOrderVideoDVD]
	,[HouseholdMales1824]
	,[HouseholdFemales1824]
	,[HouseholdUnknownGender1824]
	,[HouseholdMales2534]
	,[HouseholdFemales2534]
	,[HouseholdUnknownGender2534]
	,[HouseholdMales3544]
	,[HouseholdFemales3544]
	,[HouseholdUnknownGender3544]
	,[HouseholdMales4554]
	,[HouseholdFemales4554]
	,[HouseholdUnknownGender4554]
	,[HouseholdMales5564]
	,[HouseholdFemales5564]
	,[HouseholdUnknownGender5564]
	,[HouseholdMales6574]
	,[HouseholdFemales6574]
	,[HouseholdUnknownGender6574]
	,[HouseholdMales75Plus]
	,[HouseholdFemales75Plus]
	,[HouseholdUnknownGender75Plus]
	,[ChildrenMale0002]
	,[ChildrenFemale0002]
	,[ChildrenUnknownGender0002]
	,[ChildrenMale0305]
	,[ChildrenFemale0305]
	,[ChildrenUnknownGender0305]
	,[ChildrenMale0610]
	,[ChildrenFemale0610]
	,[ChildrenUnknownGender0610]
	,[ChildrenMale1115]
	,[ChildrenFemale1115]
	,[ChildrenUnknownGender1115]
	,[ChildrenMale1617]
	,[ChildrenFemale1617]
	,[ChildrenUnknownGender1617]
	,[FirstIndividualFirstName]
	,[FirstIndividualMiddleInitial]
	,[FirstIndividualGender]
	,[SecondIndividualFirstName]
	,[SecondIndividualMiddleInitial]
	,[SecondIndividualGender]
	,[BankCardHolder]
	,[GasDeptRetailCardHolder]
	,[TravelEntertainmentCardHolder]
	,[CreditCardHolderUnknownType]
	,[PremiumCardHolder]
	,[UpscaleDeptStoreCardHolder]
	,[RetailPurchMembershipWarehouse]
	,[RetailPurchCatalogShowroomRetailBuyer]
	,[RetailPurchMainStreetRetail]
	,[RetailPurchHighVolumeLowEndDeptStoreBuyer]
	,[RetailPurchStandardRetail]
	,[RetailPurchSportingGoods]
	,[RetailPurchSpecialtyApparel]
	,[RetailPurchSpecialty]
	,[RetailPurchComputerElectronicsBuyers]
	,[RetailPurchFurnitureBuyers]
	,[RetailPurchHomeOfficeSupply]
	,[RetailPurchHomeImprovement]
	,[RetailPurchUpscaleRetailHighEnd]
	,[RetailPurchUpscaleSpecialtyTravelPersonalSvc]
	,[RetailPurchFinSvcsBank]
	,[RetailPurchFinSvcsInstallCredit]
	,[RetailPurchOilCompany]
	,[RetailPurchFinSvcsInsurance]
	,[RetailPurchTVMailOrder]
	,[RetailPurchGrocery]
	,[RetailPurchMisc]
	,[CurrentInd]
	,[DateLoaded]
	,[FileLoaded]
	,[VehicleType]
	,[ObtainDisabInsDueToLossOfIncome]
	,[PurchaseDesktopComputer]
From HPXR_STAGE.stage.ACXIOM_RAW_DATA

GO

CREATE OR ALTER VIEW aux.vwAFA_GroupSubgroupEntityPlan AS 
	Select 
		[ALT_FUND_KEY] as DimAlternateFundingKey
	   ,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
	   ,[PLAN_KEY] as DimPlanKey
	   ,[PROD_CAT_CD] as ProductCategoryCode
	   ,[SPEC_STOPLOSS_IND] as SpecStoplossFlag
	   ,[INS_AUDIT_KEY] as InsertDimAuditKey
	   ,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.AFA_GRPSUBGRP_ENTYPLAN




GO

CREATE OR ALTER VIEW aux.vwAFA_StoplossLaser AS
	 
	Select 
		[AFA_STOPLOSS_LAS_KEY] as AFA_StoplossLaserSysID
	   ,[ALT_FUND_KEY] as DimAlternateFundingKey
	   ,[TIER_NUM] as TierNumber
	   ,[TIER_AMT] as TierAmount
	  ,[INS_AUDIT_KEY] as InsertDimAuditKey
	   ,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.AFA_STOPLOSS_LASER

	



GO


CREATE OR ALTER VIEW aux.vwAUA_MemberCrosswalk AS 
	Select 
		[MEM_KEY] as DimMemberKey
		,[MEM_ID] as MemberID
		,[UNIVERSAL_MEM_ID] as UniversalMemberID
		,[LOAD_DT] as LoadDate
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.AUA_MEMBER_CROSSWALK

	
GO

CREATE OR ALTER VIEW aux.vwBenefitSummary AS 
	Select 
		[BEN_SUMM_KEY] as BenefitSummarySysID
		,[PROD_KEY] as DimProductKey
		,[BEN_SUMM_CD] as BenefitSummaryCode
		,[BEN_SUMM_DESC] as BenefitSummaryDescription
		,[PROD_COMP_PFX] as ProductCompPrefix
		,[PROD_COMP_PFX_DESC] as ProductCompPrefixDescription
		,[PROD_COMP_TYPE_CD] as ProductCompTypeCode
		,[PROD_COMP_TYPE_DESC] as ProductCompTypeDescription
		,[PROD_COMP_EFF_DT_KEY] as ProductCompEffectiveDimDateKey
		,[PROD_COMP_TERM_DT_KEY] as ProductCompTermDimDateKey
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.BENEFIT_SUMM


GO

CREATE OR ALTER VIEW aux.vwCasetrakkerContactEvent AS 
	Select 
		[EVENT_KEY] as CasetrakkerContactEventSysID
		,[EVENT_ID] as EventID
		,[CODE_ID] as CodeID
		,[STATUS_VALUE] as StatusValue
		,[MEM_ID] as MemberID
		,[MEM_NAME] as MemberName
		,[SUB_ID] as SubscriberID
		,[MEM_SFX_CHAR] as MemberSuffixChar
		,[MEM_SFX_INT] as MemberSuffixInt
		,[MEM_FIRST_NAME] as MemberFirstName
		,[MEM_LAST_NAME] as MemberLastName
		,[MEM_MIDDLE_INIT] as MemberMiddleInitial
		,[NTYPE_ID] as [NTYPE_ID]
		,[NTYPE_NAME] as NTYPE_Name
		,[PTYPE_ID] as [PTYPE_ID]
		,[PTYPE_NAME] as [PTYPE_Name]
		,[PTYPE_VALUE] as PTYPE_Value
		,[PTYPE_DESC] as PTYPE_Description
		,[CREATE_DT] as CreatedDate
		,[MODIFY_DT] as ModifiedDate
		,[MEM_KEY] as DimMemberKey
		,[CREATE_DT_KEY] as CreatedDimDateKey
		,[MODIFY_DT_KEY] as ModifiedDimDateKey
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.CASETRAKKER_CONTACT_EVENT


GO

CREATE OR ALTER VIEW aux.vwCasetrakkerRelation AS 
	Select 
		[EVENT_ID] as CasetrakkerRelationsSysID
		,[REL_ID] as RelationID
		,[REL_TYPE_ID] as RelationTypeID
		,[REL_TYPE] as RelationType
		,[REL_SUBTYPE] as RelationSubtype
		,[REL_VALUE] as RelationValue
		,[REL_NAME] as RelationName
		,[REL_FIRST_NAME] as RelationFirstName
		,[REL_LAST_NAME] as RelationLastName
		,[REL_MIDDLE_INIT] as RelationMiddleInitial
		,[REL_COMPANY] as RelationCompany
		,[REL_NPI] as RelationNPI
		,[REL_ROLE] as RelationRole
		,[REL_STATUS] as RelationStatus
		,[REL_SSN] as RelationSSN
		,[REL_PROVIDER_TYPE] as RelationProviderTYpe
		,[REL_GENDER] as RelationGender
		,[REL_EFF_DT] as RelationEffectiveDate
		,[REL_TERM_DT]  as RelationTermDate
		,[REL_ADDR_1] as RelationAddress1
		,[REL_ADDR_2] as RelationAddress2
		,[REL_CITY] as RelationCity
		,[REL_STATE] as RelationState
		,[REL_ZIPCODE] as RelationZipCode
		,[REL_COUNTY] as RelationCounty
		,[REL_PHONE_MAIN] as RelationPhoneMain
		,[REL_FAX_MAIN] as RelationFaxMain
		,[REL_EMAIL_WEB] as RelationEmailWeb
		,[REL_CREATE_DT] as RelationCreatedDate
		,[REL_UPDATE_DT] as RelationUpdateDate
		,[REL_ENTITY_ID] as RelationEntityID
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.CASETRAKKER_RELATIONS


GO

CREATE OR ALTER VIEW aux.vwChronicDiseaseReport AS 
	Select 
		[UNIVERSAL_MEM_ID] as UniversalMemberID
		,[ASSIGN_YEAR_MONTH] as AssignYearMOnth
		,[EXT_DISEASE_MGMT_IND] as ExternalDiseaseManagementFlag
		,[INT_DISEASE_MGMT_IND] as InternalDiseaseManagementFlag
		,[INT_DISEASE_MGMT_DESC] as InternalDiseaseManagementDescription
		,[ROLLING12MO_ALLOWED_AMT] as Rolling12MonthsAllowedAmount
		,[CHRONIC_DISEASE_CD] as ChronicDiseaseCode
		,[PRIM_CHRONIC_DISEASE_CD] as PrimaryChronicDiseaseCode
		,[PRIM_CHRONIC_DISEASE_DESC] as PrimaryChronicDiseaseDescription
		,[DISEASE_MGMT_PROGRAM] as DiseaseManagementProgram
		,[LOAD_DT] as LoadDate
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.CHRONIC_DISEASE_REPORT


GO

CREATE OR ALTER VIEW aux.vwClaimOverride AS 
	Select 
		[CLAIM_ID] as ClaimId
		,[CLAIM_NUM] as ClaimLineNumber
		,[CLAIM_KEY] as DimClaimKey
		,[OVERRIDE_TYPE] as OverrideType
		,[OVERRIDE_CD] as OverrideCode
		,[OVERRIDE_DESC] as OverrideDescription
		,[MEM_KEY] as DimMemberKey
		,[MEM_SRCKEY] as MemberSourceKey
		,[OVERRIDE_AMT] as OverrideAmount
		,[OVERRIDE_VALUE] as OverrideValue
		,[OVERRIDE_DT_KEY] as OverrideDimDateKey
		,[EXPLANATION_KEY] as DimExplanationKey
		,[EXCD_ID] as EXCD_ID
		,[OVERRIDE_USER_ID] as OverrideUserID
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.CLAIM_OVERRIDE


GO

CREATE OR ALTER VIEW aux.vwClaimPaymentHold AS 
	Select 
		[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[MEM_KEY] as DimMemberKey
		,[HOLD_EFF_DT] as HoldEffectiveDate
		,[HOLD_TERM_DT] as HoldTermDate
		,[HOLD_DATE_TYPE_IND] as HoldDateTypeCode
		,[HOLD_DATE_TYPE_DESC] as HoldDateTypeDescription
		,[CLAIM_STS_RSN_CD] as ClaimStatusReasonCode
		,[CLAIM_STS_RSN_DESC] as ClaimStatusReasonDescription
		,[HOLD_STS_IND] as HoldStatusCode
		,[HOLD_STS_DESC] as HoldStatusDescription
		,[DATA_SOURCE_CD] as DataSourceCode
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
		,[PROV_KEY] as DimProviderKey
	From HPXR.dbo.CLAIM_PAYMENT_HOLD


GO

CREATE OR ALTER VIEW aux.vwClaimProviderNotFound AS 
	Select 
		[CLAIM_KEY] as DimClaimKey
		,[CLAIM_ID] as ClaimID
		,[INITIAL_DATE] as InitialDate
		,[COMPLETED_DATE] as CompletedDate

	From HPXR.dbo.CLAIM_PROV_NOT_FOUND


GO

CREATE OR ALTER VIEW aux.vwClaimPSA_RX_Report AS 
	Select 
		[DAYS_SUPPLY] as DaysSupply
		,[QUANTITY] as Quantity
		,[SVC_YEAR_MONTH] as ServiceYearMonth
		,[PAID_YEAR_MONTH] as PaidYearMonth
		,[BILLED_AMT] as BilledAmount
		,[DEDUCTIBLE_AMT] as DeductibleAmount
		,[DISPENSING_FEE_AMT] as DispesningFeeAmount
		,[DISALLOWED_AMT] as DisallowedAmount
		,[PAID_AMT] as PaidAmount
		,[ALLOWED_AMT] as AllowedAmount
		,[PATIENT_RESPONSIBILITY_AMT] as PatientResponsibilityAmount
		,[SALES_TAX_AMT] as SalesTaxAmount
		,[INGREDIENT_COST_AMT] As IngredientCostAmount
		,[AWP_AMT] as AWP_Amount
		,[PHARMACY_ID] as PharmacyID
		,[NDC_CODE] as NDC
		,[NDC_DESC] as NDC_Description
		,[REFILL_COUNT] as RefillCount
		,[DEA_ID] as DEA_ID
		,[DAW_CD] as DAW_Code
		,[RETAIL_MAIL_IND] as RetailMailCode
		,[DRUG_STRENGTH_RAW] as DrugStrengthRaw
		,[SERVICE_DT] as ServiceDate
		,[PAID_DT] as PaidDate
		,[UNITS] as Units
		,[COMPOUND_IND] as CompounCode
		,[FORMULARY_IND] as FormularyCode
		,[BRAND_GENERIC_IND] as BrandGenericCode
		,[SOURCE_IND] as SourceCode
		,[PRICE_SOURCE_IND] as PriceSourceCode
		,[DRUG_NAME] as DrugName
		,[DRUG_STRENGTH] as DrugStrength
		,[SPECIALTY_CD] as SpecialtyCode
		,[MEMBER_ID] as MemberID
		--,[SOURCE_CD] as SourceCode
		,[MEM_KEY] as DimMemberKey
		,[SUB_KEY] as DimSubscriberKey
		,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[PHARMACY_STORE_KEY] as DimPharmacyStoreKey
		,[SERVICE_DT_KEY] as ServiceDimDateKey
		,[PAID_DT_KEY] as PaidDimDateKey
		,[DRUG_KEY]as DimDrugKey
		,[CLASS_KEY] as DimClassKey
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.CLAIM_PSA_RX_REPORT
	

GO

CREATE OR ALTER VIEW aux.vwClaimReport AS 
	Select 
		[CLAIM_ID] as ClaimID
		,[CLAIM_NUM] as ClaimLineNumber
		,[CLAIM_TYPE_CD] as ClaimTypeCode
		,[CLAIM_TYPE_DESC] as ClaimTypeDescription
		,[CLAIM_PROC_LEVEL_1] as ClaimProcLevel1
		,[CLAIM_PROC_LEVEL_2] as ClaimProcLevel2
		,[CLAIM_PROC_LEVEL_3] as ClaimProcLevel3
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.CLAIM_REPORT


GO

CREATE OR ALTER VIEW aux.vwClaimStatus AS 
	Select 
		[CLAIM_STATUS_KEY] as ClaimStatusSysID
		,[CLAIM_KEY] as DimClaimKey
		,[CLAIM_STS_SEQ_NUM] as ClaimStatusSequenceNumber
		,[STS_CD] as StatusCode
		,[STS_DESC] as StatusDescription
		,[STS_RSN_CD] as StatusReasonCode
		,[STS_RSN_DESC] as StatusReasonDescription
		,[STS_DTM] as StatusDateTime
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
		,[CLAIM_ID] as ClaimID
		,[USER_ID] as UserID
		,[USER_KEY] as DimuserKey
		,[MEM_SRCKEY] as MemberSourceKey
		,[MEM_KEY] as DimMemberKey
	From HPXR.dbo.CLAIM_STATUS


GO

CREATE OR ALTER VIEW aux.vwClaimLineXWalkRxClaimLine AS 
	Select 
		[CLAIM_FACT_KEY] as FactClaimLineKey
		,[CF_CLAIM_ID] as ClaimID
		,[CF_CLAIM_NUM] as ClaimLineNumber
		,[REVERSAL_IND] as ReversalFlag
		,[RX_DATA_SOURCE_ID] as RX_DataSourceID
		,[MATCH_TYPE_CD] as MatchTypeCode
		,[MATCH_TYPE_DESC] as MatchTypeDescription
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.CLAIM_XWALK_RXCLAIMLINE


GO

CREATE OR ALTER VIEW aux.vwCodeManagement AS 
	Select 
		[CODE_KEY] as CodeManagementSysID
		,[CODE_TYPE] as CodeType
		,[CODE_CATEGORY] as CodeCategory
		,[CODE_VALUE] as CodeValue
		,[CODE_DESC] as CodeDescription
		,[EFF_DATE] as EffectiveDate
		,[END_DATE] as TermDate
		,[SOURCE] as Source
	From HPXR.dbo.CODE_MGT


GO

CREATE OR ALTER VIEW aux.vwCommonEntityAddress AS 
	Select 
		[COMMENT_ADDR_KEY] as CommonEntityAddressSysID
		,[COMMENT_KEY] as DimCommonEntityKey
		,[COMMENT_ID] as CommentEntityID
		,[ADDR_TYPE] as AddressType
		,[ADDR_LN_1] as AddressLine1
		,[ADDR_LN_2] as AddressLine2
		,[ADDR_LN_3] as AddressLine3
		,[ADDR_CITY] as AddressCity
		,[ADDR_STATE] as AddressState
		,[ADDR_POSTAL_CD] as AddressZipCode
		,[ADDR_COUNTY] as AddressCounty
		,[PHONE_NUM] as PhoneNumber
		,[PHONE_EXT] as PhoneNumberExtension
		,[FAX_NUM] as FaxNumber
		,[FAX_EXT] as FaxExtension
		,[EMAIL] as Email
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.COMMENT_ADDRESS


GO

CREATE OR ALTER VIEW aux.vwCommonEntityBillingEntity AS 
	Select 
		[BILLENT_KEY] as CommonEntityBillingEntitySysID
		,[COMMENT_KEY] as DimCommenEntityKey
		,[COMMENT_BILLENT_EFF_DT] as CommonEntityBillingEntityEffectiveDate
		,[CLASS_PLAN_ID] as ClassPlanID
		,[ARNGMT_ID] as AgreementID
		,[COMMENT_BILLENT_END_DT] as CommonEntityBillingEntityTermDate
		,[BILL_COMM_PCT]  as BillingPercentage
		,[AGREEMENT_CD] as AgreementCode
		,[AGREEMENT_DESC] as AgreementDescription
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.COMMENT_BILLENT


GO

CREATE OR ALTER VIEW aux.vwCommonEntityLicense AS 
	Select 
		[COMM_LIC_KEY] as CommonEntityLicenseSysID
		,[COMMENT_KEY] as DimCommonEntityKey
		,[CMN_LIC_LOC] as LicenseLocation
		,[CMN_LIC_EFF_DT] as LicenseEffectiveDate
		,[CMN_LIC_TERM_DT] as LicenseTermDate
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.COMMENT_LICENSE


GO

CREATE OR ALTER VIEW aux.vwCommonEntityPolicy AS 
	Select 
		[COMMENT_POL_KEY] as CommonEntityPolicySysID
		,[COMMENT_KEY] as DimCommonEntityKey
		,[INS_POL_DESC] as InsurancePolicyDescription
		,[INS_EFF_DT] as InsurancePolicyEffectiveDate
		,[INS_TERM_DT] as InsurancePolicyTermDate
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.COMMENT_POLICY


GO

CREATE OR ALTER VIEW aux.vwCommonEntityRelationship AS 
	Select 
		[COMMENT_REL_KEY] as CommonEntityRelationshipSysID
		,[COMMENT_KEY] as DimCommonEntityKey
		,[RELATED_COMMENT_KEY] as RelatedDimCommonEntityKey
		,[COMMENT_REL_EFF_DT] as RelationshipEffectiveDate
		,[COMMENT_REL_TERM_DT] as RelationshipTermDate
		,[COMMENT_REL_TRSN_CD] as RelationshipTransactionCode
		,[COMMENT_REL_TRSN_DESC] as RelationshipTransactionDescription
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.COMMENT_RELATIONSHIP

	


GO

CREATE OR ALTER VIEW aux.vwContract AS 
	Select * 
	From HPXR.dbo.Contract


GO

CREATE OR ALTER VIEW aux.vwContractAFA AS 
	Select * 
	From HPXR.dbo.ContractAFA


GO


CREATE OR ALTER VIEW aux.vwDataSource AS 
	Select 
		DATA_SOURCE_KEY as DataSourceSysID
		,DATA_SOURCE_NAME as DataSourceName
		,DATA_SOURCE_DESC as DataSourceDescription
	From HPXR.dbo.DATA_SOURCE


GO

CREATE OR ALTER VIEW aux.vwDeductibleRule AS 
	Select 
		[DED_PFX] as DeductiblePrefix
		,[ACCUM_NUM] as AccumulatorNumber
		,[DED_DESC] as DeductibleDescription
		,[RULE_CD] as RuleCode
		,[RULE_DESC] as RuleDescription
		,[RELATED_ACCUM_NUM] as RelatedAccumulatorNumber
		,[COB_MCARE_OOP_IND] as COB_MedicareOOP_Code
		,[STOPLOSS_IND] as StoplossFlag
		,[PERIOD_IND] as PeriodCode
		,[PERIOD_DESC] as PeriodDescription
		,[FAMILY_AMT] as FamilyAmount
		,[FAMILY_CARRYOVER_AMT] as FamilyCarryoverAmount
		,[MEMBER_AMT] as MemberAmount
		,[MEMBER_CARRYOVER_AMT] as MemberCarryoverAmount
		,[CARRYOVER_PROVISION_IND] as CarryoverProvisionFlag
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.DEDUCTIBLE_RULE


GO

CREATE OR ALTER VIEW aux.vwExpenseAggregrate AS 
	Select 
		[PD_DT_KEY] as PaidDimDateKey
		,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[CLASS_KEY] as DimClassKey
		,[PLAN_KEY] as DimPlanKey
		,[BILLENT_KEY] as DimBillingEntityKey
		,[PROD_KEY] as DimProductKey
		,[SRVC_CAT_KEY] as DimServiceCategoryKey
		,[CASH_FLW_MNTH_DT] as CashFlowMonthDate
		,[CLIENT_ID] as ClientID
		,[CLIENT_NAME] as ClientName
		,[POLICY_NUM] as PolicyNumber
		,[GRP_POLICY_NAME] as GroupPolicyName
		,[GRP_ID] as GroupID
		,[GRP_NAME] as GroupName
		,[SUBGRP_ID] as SubgroupID
		,[SUBGRP_NAME] as SubgroupName
		,[BUSS_TYPE] as BusinessType
		,[CLASS_ID] as ClassID
		,[CLASS_DESC] as ClassDescription
		,[CLASS_PLAN_ID] as ClassPlanID
		,[CLASS_PLAN_DESC] as ClassPlanDescription
		,[PROD_LINE] as ProductLine
		,[PROD_ID] as ProductID
		,[PROD_DESC] as ProductDescription
		,[PROD_CAT_CD] as ProductCategoryCode
		,[SERV_CD] as ServiceCOde
		,[MAJOR_SRVC_CAT_DESC] as MajorServiceCategoryDescription
		,[MINOR_SRVC_CAT_DESC] as MinorServiceCategoryDescription
		,[SUB_ALWD_AMT] as SubscriberAllowedAmount
		,[DEP_ALWD_AMT] as DependentAllowedAmount
		,[SUB_CHRG_AMT ] as SubscriberChargedAmount
		,[DEP_CHRG_AMT] as DependentChargedAmount
		,[SUB_COIN_AMT] as SubscriberCoinsuranceAmount
		,[DEP_COIN_AMT] as DependentCoinsuranceAmount
		,[SUB_COPAY_AMT] as SubscriberCopayAmount
		,[DEP_COPAY_AMT] as DependentCopayAmount
		,[SUB_DSALWD_AMT] as SubscriberDisallowedAmount
		,[DEP_DSALWD_AMT] as DependentDisallowedAmount
		,[SUB_PD_AMT] as SubscriberPaidAmount
		,[DEP_PD_AMT] as DependentPaidAmount
		,[SUB_ORG_PD_AMT] as SubscriberOriginalPaidAmount
		,[DEP_ORG_PD_AMT ] as DependentOriginalPaidAmount
		,[SUB_ADJ_PD_AMT] as SubscriberAdjustedPaidAmount
		,[DEP_ADJ_PD_AMT] as DependentAdjustedPaidAmount
		,[SUB_CNSDR_CHRG_AMT] as SubscriberConsideredChargedAmount
		,[DEP_CNSDR_CHRG_AMT] as DependentConsideredChargedAmount
		,[SUB_DED_AMT] as SubscriberDeductibleAmount
		,[DEP_DED_AMT] as DependentDeductibleAmount
		,[SUB_RSK_WTHD_AMT] as SubscriberRiskWithholdAmount
		,[DEP_RSK_WTHD_AMT] as DependentRiskWithholdAmount
		,[SUB_UNITS_OF_SERV_NUM] as SubscriberUnitsOfServiceNumber
		,[DEP_UNITS_OF_SERV_NUM] as DependentUnitsOfServiceNumber
		,[ALWD_AMT] as AllowedAMount
		,[CHRG_AMT] as ChargedAMount
		,[COIN_AMT] as CoinsuranceAMount
		,[COPAY_AMT] as CopayAmount
		,[DSALWD_AMT] as DisallowedAmount
		,[PD_AMT] as PaidAmount
		,[ORG_PD_AMT] as OriginalPaidAmount
		,[ADJ_PD_AMT] as AdjustedPaidAmount
		,[DED_AMT] as DeductibleAmount
		,[CNSDR_CHRG_AMT] as ConsideredChargedAmount
		,[RSK_WTHD_AMT] as RiskWithholdAmount
		,[UNITS_OF_SERV_NUM] as UnitOfServiceNumber
		,[CLAIM_CNT] as ClaimCount
		,[HOSP_DAYS] as HospitalDays
		,[EVENT_CNT] as EventCount
		,[UPDATE_DT] as UpdateDateTime
	From HPXR.dbo.EXPENSE_AGG


GO

CREATE OR ALTER VIEW aux.vwEXPENSE_AGG_DUPS AS 
	Select 
		[PD_DT_KEY] as PaidDimDateKey
		,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[CLASS_KEY] as DimClassKey
		,[PLAN_KEY] as DimPlanKey
		,[BILLENT_KEY] as DimBillingEntityKey
		,[PROD_KEY] as DimProductKey
		,[SRVC_CAT_KEY] as DimServiceCategoryKey
		,[CASH_FLW_MNTH_DT] as CashFlowMonthDate
		,[CLIENT_ID] as ClientID
		,[CLIENT_NAME] as ClientName
		,[POLICY_NUM] as PolicyNumber
		,[GRP_POLICY_NAME] as GroupPolicyName
		,[GRP_ID] as GroupID
		,[GRP_NAME] as GroupName
		,[SUBGRP_ID] as SubgroupID
		,[SUBGRP_NAME] as SubgroupName
		,[BUSS_TYPE] as BusinessType
		,[CLASS_ID] as ClassID
		,[CLASS_DESC] as ClassDescription
		,[CLASS_PLAN_ID] as ClassPlanID
		,[CLASS_PLAN_DESC] as ClassPlanDescription
		,[PROD_LINE] as ProductLine
		,[PROD_ID] as ProductID
		,[PROD_DESC] as ProductDescription
		,[PROD_CAT_CD] as ProductCategoryCode
		,[SERV_CD] as ServiceCOde
		,[MAJOR_SRVC_CAT_DESC] as MajorServiceCategoryDescription
		,[MINOR_SRVC_CAT_DESC] as MinorServiceCategoryDescription
		,[SUB_ALWD_AMT] as SubscriberAllowedAmount
		,[DEP_ALWD_AMT] as DependentAllowedAmount
		,[SUB_CHRG_AMT ] as SubscriberChargedAmount
		,[DEP_CHRG_AMT] as DependentChargedAmount
		,[SUB_COIN_AMT] as SubscriberCoinsuranceAmount
		,[DEP_COIN_AMT] as DependentCoinsuranceAmount
		,[SUB_COPAY_AMT] as SubscriberCopayAmount
		,[DEP_COPAY_AMT] as DependentCopayAmount
		,[SUB_DSALWD_AMT] as SubscriberDisallowedAmount
		,[DEP_DSALWD_AMT] as DependentDisallowedAmount
		,[SUB_PD_AMT] as SubscriberPaidAmount
		,[DEP_PD_AMT] as DependentPaidAmount
		,[SUB_ORG_PD_AMT] as SubscriberOriginalPaidAmount
		,[DEP_ORG_PD_AMT ] as DependentOriginalPaidAmount
		,[SUB_ADJ_PD_AMT] as SubscriberAdjustedPaidAmount
		,[DEP_ADJ_PD_AMT] as DependentAdjustedPaidAmount
		,[SUB_CNSDR_CHRG_AMT] as SubscriberConsideredChargedAmount
		,[DEP_CNSDR_CHRG_AMT] as DependentConsideredChargedAmount
		,[SUB_DED_AMT] as SubscriberDeductibleAmount
		,[DEP_DED_AMT] as DependentDeductibleAmount
		,[SUB_RSK_WTHD_AMT] as SubscriberRiskWithholdAmount
		,[DEP_RSK_WTHD_AMT] as DependentRiskWithholdAmount
		,[SUB_UNITS_OF_SERV_NUM] as SubscriberUnitsOfServiceNumber
		,[DEP_UNITS_OF_SERV_NUM] as DependentUnitsOfServiceNumber
		,[ALWD_AMT] as AllowedAMount
		,[CHRG_AMT] as ChargedAMount
		,[COIN_AMT] as CoinsuranceAMount
		,[COPAY_AMT] as CopayAmount
		,[DSALWD_AMT] as DisallowedAmount
		,[PD_AMT] as PaidAmount
		,[ORG_PD_AMT] as OriginalPaidAmount
		,[ADJ_PD_AMT] as AdjustedPaidAmount
		,[DED_AMT] as DeductibleAmount
		,[CNSDR_CHRG_AMT] as ConsideredChargedAmount
		,[RSK_WTHD_AMT] as RiskWithholdAmount
		,[UNITS_OF_SERV_NUM] as UnitOfServiceNumber
		,[CLAIM_CNT] as ClaimCount
		,[HOSP_DAYS] as HospitalDays
		,[EVENT_CNT] as EventCount
		,[UPDATE_DT] as UpdateDateTime
	From HPXR.dbo.EXPENSE_AGG_DUPS


GO



CREATE OR ALTER VIEW aux.vwFACETS_DATA_DICTIONARY AS 
	Select 
		[SUBJECT_AREA_CD] as SubjectAreaCode
		,[SUBJECT_AREA_DESC] as SubjectAreaDescription
		,[RELEASE_NUM] as ReleaseNumber
		,[TABLE_NAME] as TableName
		,[TABLE_DESC] as TableDescription
		,[COLUMN_NAME] as ColumnName
		,[COLUMN_SEQ_NUM] as ColumnSequenceNumber
		,[COLUMN_DESC] as ColumnDescription
		,[COLUMN_HELP_DEF] as ColumnHelpDefinition
		,[COLUMN_DATA_DEF] as ColumnDataDefinition
		,[COLUMN_DATA_TYPE]  as ColumnDateType
		,[COLUMN_DATA_ATTRIBUTE] as ColumnDataAttribute
		,[COLUMN_REQUIRED_IND] as ColumnRequiredFlag
		,[COLUMN_FOREIGN_KEY_IND] as ColumnForeignKeyFlag
		,[COLUMN_PRIMARY_KEY_IND] as ColumnPrimaryKeyFlag
		,[COLUMN_VALUE] as ColumnValue
		,[COLUMN_VALUE_DESC] as ColumnValueDescription
		,[COLUMN_LAST_UPDATE_DT] as ColumnLastUpdateDateTime
	From HPXR.dbo.FACETS_DATA_DICTIONARY


GO


CREATE OR ALTER VIEW aux.vwGROUP_SUBGRP_BILLENT AS 
	Select 
		[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[BILLENT_KEY] as DimBillingEntityKey
		,[EFF_DT] as EffectiveDate
		,[END_DT] as TermDate
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.GROUP_SUBGRP_BILLENT


GO


CREATE OR ALTER VIEW aux.vwGroupExtendedInformation AS 
	Select * 
	From HPXR.dbo.GroupExtendedInformation


GO

CREATE OR ALTER VIEW aux.vwGroupGPF AS 
	Select 
		*
	From HPXR.dbo.GroupGPF


GO

CREATE OR ALTER VIEW aux.vwHEALTHWEB_TRANSACTIONS AS 
	Select 
		[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[CLASS_KEY] as DimClassKey
		,[HW_GROUP_ID] as HW_GroupID
		,[HW_GROUP_NAME] as HW_Groupname
		,[HW_SUBGROUP_ID] as HW_SubgroupID
		,[HW_SUBGROUP_NAME] as HW_SubgroupName
		,[HW_CLASS_ID] as HW_ClassID
		,[HW_CLASS_DESC] as HW_ClassDescription
		,[HW_EXTERNAL_ID] as HW_ExternalID
		,[HW_SUBSCRIBER_ID] as HW_SubscriberID
		,[HW_TRANSACTION_ID] as HW_TransactionID
		,[HW_STATUS] as HW_Status
		,[HW_TRANSACTION_TYPE] as HW_TransactionType
		,[HW_USER_SUBMISSION_DT] as HW_UserSubmissionDate
		,[HW_CREATED_DT] as HW_CreatedDateTime
		,[HW_LAST_UPDATE_DT] as HW_LastUpdateDateTime
		,[HW_COMMENTS] as HW_Comments
	From HPXR.dbo.HEALTHWEB_TRANSACTIONS


GO


CREATE OR ALTER VIEW aux.vwINCOME_AGG AS 
	Select 
		[PD_DT_KEY] as PaidDimDateKey
		,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[CLASS_KEY] as DimClassKey
		,[PLAN_KEY] as DimPlanKey
		,[BILLENT_KEY]
		,[PROD_KEY]
		,[CASH_FLW_MNTH_DT]
		,[CLIENT_ID]
		,[CLIENT_NAME]
		,[POLICY_NUM]
		,[GRP_POLICY_NAME]
		,[GRP_ID]
		,[GRP_NAME]
		,[SUBGRP_ID]
		,[SUBGRP_NAME]
		,[BUSS_TYPE]
		,[CLASS_ID]
		,[CLASS_DESC]
		,[CLASS_PLAN_ID]
		,[CLASS_PLAN_DESC]
		,[PROD_LINE]
		,[PROD_ID]
		,[PROD_DESC]
		,[PROD_CAT_CD]
		,[SUB_PREM_AMT]
		,[DEP_PREM_AMT]
		,[PREM_AMT]
		,[SUB_CNT]
		,[DEP_CNT]
		,[TOT_CNT]
		,[SUB_MED_CNT]
		,[SUB_DEN_CNT]
		,[DEP_MED_CNT]
		,[DEP_DEN_CNT]
		,[TOT_MED_CNT]
		,[TOT_DEN_CNT]
		,[UPDATE_DT]
	From HPXR.dbo.INCOME_AGG


GO



CREATE OR ALTER VIEW aux.vwLimitRule AS 
	Select 
		[LMT_PFX] as LimitPrefix
		,[ACCUM_NUM] as AccumulatorNumber
		,[LMT_DESC] as LimitDescription
		,[RULE_CD] as RuleCode
		,[RULE_DESC] as RuleDescription
		,[CATEGORY_CD] as CategoryCode
		,[CATEGORY_DESC] as CategoryDescription
		,[LEVEL_CD] as LevelCode
		,[LEVEL_DESC] as LevelDescription
		,[PERIOD_IND] as PeriodCode
		,[PERIOD_DESC] as PeriodDescription
		,[INCL_EXCL_IND] as IncludeExcludeCode
		,[INCL_EXCL_DESC] as IncludeExcludeDescription
		,[INCL_EXCL_TYPE_CD] as IncludeExcludeTypeCode
		,[INCL_EXCL_TYPE_DESC] as IncludeExcludeTypeDescription
		,[EXPLANATION_KEY] as DimExplanationKey
		,[EXCD_ID] as EXCD_ID
		,[LMT_STOPLOSS_AMT_1] as LimitStoplossAmount1
		,[LMT_STOPLOSS_AMT_2] as LimitStoplossAmount2
		,[LMT_OPTIONS] as LimitOptions
		,[SALARY_BASED_IND] as SalaryBasedFlag
		,[LMT_DAYS] as LimitDays
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.LIMIT_RULE

GO



CREATE OR ALTER VIEW aux.vwMedicaid820Processed AS 
	Select 
		[SRC] as Source
		,[OMAP_ID] as MedicaidID
		,[YEARMONTH_PD] as YearMonthPaid
		,[YEARMONTH] as YearMonth
		,[CHECK_DATE] as CheckDate
		,[CHECK_NUMBER] as CheckNumber
		,[BEGIN_DATE] as BeginDate
		,[END_DATE] as EndDate
		,[RECEIVER_NAME] as ReceiverName
		,[RATE_CAT] as RateCategory
		,[RATE_CAT_DESC] as RateCategoryDescription
		,[SNRG_RATE_CAT] as SNRG_RateCategory
		,[SNRG_RATE_CAT_DESC] as SNRG_RateCategoryDescription
		,[PERC] as PERC
		,[PHP] as PHP
		,[COUNTY] as County
		,[FIPS] as FIPS
		,[PCPCH] as PCPCH
		,[PREMIUM] as Premium
		,[EXPOSURE] as Exposure
		,[BASE_RATE] as BaseRate
		,[GME] as GME
		,[HRA] as HRA
		,[HAA] as HAA
		,[CCO_HAA] as CCO_HAA
		,[HIF] as HIF
		,[TOTAL_ADMIN] as TotalAdmin
		,[TOTAL_SRVCS] as TotalServices
		,[DENTAL] as Dental
		,[DENTAL_ADMIN] as DentalAdmin
		,[NEMT] as NEMT
		,[CHEM_DEP_CT] as ChemicalDependencyCT
		,[AOD] as AOD
		,[AOD_PREPAY_PD] as AOD_PrepayPaid
		,[AOD_PREPAY_INC] as AOD_PrepayIncurred
		,[TOTAL_HRA] as TotalHRA
		,[BASE_MH_CT] as Base_MH_CT
		,[MH_HRA] as MH_HRA
		,[MH_ADMIN] as MH_Admin
		,[TOTAL_MH] as TotalMH
		,[CCO_MH_ADMIN_CT] as CCO_MH_AdminCT
		,[CCO_CD_ADMIN_CT] as CCO_CD_AdminCT
		,[MH_CAP_CT] as MH_CAP_CT
		,[CD_CAP_CT] as CD_CAP_CD
		,[MH_CD_CAP_CT] as [MH_CD_CAP_CT]
		,[MH_CD_PREM_TAX] as MH_CD_PremiumTax
		,[CHEM_DEP_PD] as ChemicalDependencyPaid
		,[BASE_MH_PD] as BaseMH_Paid
		,[CCO_CD_ADMIN_PD] as CCO_CD_AdminPaid
		,[CCO_MH_ADMIN_PD] as CCO_MH_AdminPaid
		,[PERFORM_WTHLD] as PerformanceWithhold
		,[MH_CAP_PD] as MH_CAP_Paid
		,[CD_CAP_PD] as CD_CAP_Paid
		,[MH_CD_CAP_PD] as MH_CD_CAP_Paid
		,[ADMIN_HLDBCK_PAID_BASIS] as AdminHoldbackPaidBasis
		,[HIGH_HLDBCK_PAID_BASIS] as HighHoldbackPaidBasis
		,[LOW_HLDBCK_PAID_BASIS] as LowHoldbackPaidBasis
		,[ADMIN_HLDBCK_INC_BASIS] as AdminHoldbackIncurredBasis
		,[HIGH_HLDBCK_INC_BASIS] as HighHoldbackIncurredBasis
		,[LOW_HLDBCK_INC_BASIS] as LowHoldbackIncurredBasis
		,[ABA_BASE_RATE] as ABA_BaseRate
		,[ABA_ADMIN] as ABA_ADmin
		,[MCT] as MCT
		,[QIM_WH] as QIM_Withhold
		,[PREMIUM_MINUS_QIM_WH] as PremiumMinusQIM_Withhold
	From HPXR.dbo.MEDICAID_820_PROCESSED


GO


CREATE OR ALTER VIEW aux.vwMemberAddress AS 
	Select 
		[MEM_KEY] as DimMemberKey
		,[ADDR_TYPE_CD] as AddressTypeCode
		,[ADDR_TYPE_DESC] as AddressTypeDescription
		,[ADDR_LN_1] as AddressLine1
		,[ADDR_LN_2] as AddressLine2
		,[ADDR_LN_3] as AddressLine3
		,[CITY_NAME] as City
		,[STATE_CD] as StateCode
		,[STATE_NAME] as StateName
		,[ZIP_CD] as ZipCode
		,[CNTY_CD] as CountyCode
		,[CNTY_NAME] as CountyName
		,[EFF_DT] as EffectiveDate
		,[TERM_DT] as TermDate
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.MEMBER_ADDRESS


GO


CREATE OR ALTER VIEW aux.vwMemberAttachment AS 
	Select 
		[MEM_ATTACH_KEY] as MemberAttachmentSysID
		,[MEM_KEY] as DimMemberKey
		,[ATTACH_SOURCE_ID] as AttachmentSourceID
		,[ATTACH_TARGET_ID] as AttachmentTargetID
		,[ATTACH_STYLE_CD] as AttachmentStyleCode
		,[ATTACH_STYLE_DESC] as AttachmentStyleDescription
		,[ATTACH_TEXT1] as AttachmentText1
		,[ATTACH_TEXT2] as AttachmentText2
		,[ATTACH_TEXT3] as AttachmentText3
		,[ATTACH_NUM1] as AttachmentNumber1
		,[ATTACH_NUM2] as AttachmentNumber2
		,[ATTACH_NUM3] as AttachmentNumber3
		,[ATTACH_MONEY1] as AttachmentMoney1
		,[ATTACH_MONEY2] as AttachmentMoney2
		,[ATTACH_MONEY3] as AttachmentMoney3
		,[ATTACH_DT1] as AttachmentDate1
		,[ATTACH_DT2] as AttachmentDate2
		,[ATTACH_DT3] as AttachmentDate3
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.MEMBER_ATTACHMENT


GO

CREATE OR ALTER VIEW aux.vwMemberCOB AS 
	Select 
		[MEMBER_COB_KEY] as MemberCOB_SysID
		,[MEM_KEY] as DimMemberKey
		,[INSUR_TYPE_CD] as InsuranceTypeCode
		,[INSUR_TYPE_DESC] as InsuranceTypeDescription
		,[INSUR_ORDER_CD] as InsuranceOrderCode
		,[INSUR_ORDER_DESC] as InsuranceOrderDescription
		,[INSUR_CARRIER_ID] as InsuranceCarrierID
		,[INSUR_CARRIER_NAME] as InsuranceCarrierName
		,[COB_EFF_DT] as COB_EffectiveDate
		,[COB_TERM_DT] as COB_TermDate
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
		,[INSUR_POLICY_ID] as InsurancePolicyID
		,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
	From HPXR.dbo.MEMBER_COB


GO

CREATE OR ALTER VIEW aux.vwMemberMedicareID AS 
	Select 
		[MEM_KEY] as DimMemberKey
		,[MEDICARE_NUM] as MedicareNumber
		,[TERM_DT_KEY] as TermDimDateKey
		,[USER_KEY] as DimUserKey
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.MEMBER_MEDICARE_ID


GO

CREATE OR ALTER VIEW aux.vwMemberRateData AS 
	Select 
		[MEM_RATE_DATA_KEY] as MemberRateDataSysID
		,[MEM_KEY] as DimMemberKey
		,[RATE_DATA_EFF_DT] as RateDateEffectiveDate
		,[RATE_DATA_INSEQ_DT] as RateDateInseqDate
		,[RATE_DATA_TERM_DT] as RateDataTermDate
		,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[SMOKER_IND] as SmokerFlag
		,[RATE_DATA_TYPE_CD] as RateDateTypeCode
		,[RATE_DATA_TYPE_DESC] as RateDateTypeDescription
		,[PLAN_KEY] as DimPlanKey
		,[ELECTED_UNITS] as ElectedUnits
		,[RATE_MOD_FACTOR] as RateModFactor
		,[RATE_MOD_AMT] as RateModAmount
		,[UW_CLASS_CD_1] as UW_ClassCode1
		,[UW_CLASS_DESC_1] as UW_ClassDescription1
		,[UW_CLASS_CD_2] as UW_ClassCode2
		,[UW_CLASS_DESC_2] as UW_ClassDescription2
		,[UW_CLASS_CD_3] as UW_ClassCode3
		,[UW_CLASS_DESC_3] as UW_ClassDescription3
		,[DATA_SOURCE_CD] as DataSourceCode
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.MEMBER_RATE_DATA


GO

CREATE OR ALTER VIEW aux.vwMemberStoploss AS 
	Select 
		[MEM_STOPLOSS_KEY] as MemberStoplossSysID
		,[MEM_KEY] as DimMemberKey
		,[BILLENT_KEY] as BillingEntityKey
		,[ALT_FUND_KEY] as AlternateFundingKey
		,[MEM_STOPLOSS_AMT] as MemberStoplossAmount
		,[MEM_EXCESS_AMT] as MemberExcessAmount
		,[TIER_NUM] as TierNumber
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.MEMBER_STOPLOSS


GO

CREATE OR ALTER VIEW aux.vwMedicaidRedetermination AS 
	Select 
		[FORM_TYPE] as FormType
		,[CM_CASE_NO] as CM_CaseNumber
		,[ID_MEDICAID] as MedicaidID
		,[RECIP_NAME_FIRST] as RecipientFirstName
		,[RECIP_MID_INIT] as RecipientMiddleInitial
		,[RECIP_NAME_LAST] as RecipientLastName
		,[NUM_SSN] as SSN
		,[DTE_BIRTH] as DateOfBirth
		,[CASE_NAME] as CaseName
		,[BRANCH_OFFICE] as BranchOffice
		,[CDE_COUNTY] as CountyCode
		,[ID_CASE_WORKER] as CaseWorkerID
		,[CDE_LANGUAGE] as LanguageCode
		,[FORMAT_CD] as FormatCode
		,[ADDR_MAIL_STREET_1] as MailingAddressStreet1
		,[ADDR_MAIL_STREET_2] as MailingAddressStreet2
		,[ADDR_MAIL_CITY] as MailingAddressCity
		,[ADDR_MAIL_STATE] as MailingAddressState
		,[ADDR_MAIL_ZIP] as MailingAddressZip
		,[ADDR_RES_ZIP] as ResidentAddressZip
		,[NMBR_TELE] as PhoneNumber
		,[PROVIDER_ID] as ProviderID
		,[FileName] as FileName
		,[CDE_MC_REGION] as MedicareRegionCode
		,[TERM_DATE] as TermDate
		,[FileLoadDate] as FileLoadDate
		,[ExtractedToEliza] as [ExtractedToEliza]
		,[ExtractedToElizaDate] as [ExtractedToElizaDate]
		,[Id] as ID
		,[TermReceivedFlag] as [TermReceivedFlag]
		,[FlagSetDateTime] as [FlagSetDateTime]
	From HPXR.dbo.MedicaidRedetermination


GO



CREATE OR ALTER VIEW aux.vwProductGroupRate AS 
	Select 
		[PRODUCT_GROUP_RATE_KEY] as ProductGroupRateSysID
		,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[CLASS_KEY] as DimClassKey
		,[PLAN_KEY] as DimPlanKey
		,[PROD_KEY] as DimProductKey
		,[PARENT_GRP_SRCKEY] as ParentGroupSourceKey
		,[PARENT_GRP_ID] as ParentGroupID
		,[PARENT_GRP_NAME] as ParentGroupName
		,[GRP_SRCKEY] as GroupSourceKey
		,[GRP_ID] as GroupID
		,[GRP_NAME] as GroupName
		,[CLIENT_ID] as ClientID
		,[CLIENT_NAME] as ClientName
		,[CLASS_PLAN_ID] as ClassPlanID
		,[CLASS_PLAN_DESC] as ClassPlanDescription
		,[CLASS_PLAN_EFF_DT_KEY] as ClassPlanEffectiveDimDateKey
		,[CLASS_PLAN_TERM_DT_KEY] as ClassPlanTermDimDateKey
		,[CLASS_ID] as ClassID
		,[CLASS_DESC] as ClassDescription
		,[PROD_CAT_CD] as ProductCategoryCode
		,[PROD_CAT_DESC] as ProductCategoryDescription
		,[PROD_ID] as ProductID
		,[PROD_DESC] as ProductDescription
		,[PROD_COMPNT_TYPE] as ProductComponentTypeCode
		,[PROD_COMPNT_TYPE_DESC] as ProductComponentTypeDescription
		,[PROD_COMPNT_EFF_DT_KEY] as ProductComponentEffectiveDimDateKey
		,[PROD_COMPNT_TERM_DT_KEY] as ProductComponentTermDimDateKey
		,[BILL_COMPNT_ID] as BillingComponentID
		,[BILL_COMPNT_CD] as BillingComponentCode
		,[BILL_COMPNT_EFF_DT_KEY] as BillingComponentEffectiveDimDateKey
		,[BILL_COMPNT_TERM_DT_KEY] as BillingComponentTermDimDateKey
		,[RATE_TBL_SRCKEY] as RateTableSourceKey
		,[RATE_TBL_DESC] as RateTableDescription
		,[RATE_TBL_TYPE_CD] as RateTableTypeCode
		,[RATE_TBL_TYPE_DESC] as RateTableTypeDescription
		,[RATE_TBL_EFF_DT_KEY] as RateTableTypeEffectiveDimDateKey
		,[RATE_TBL_TERM_DT_KEY] as RateTableTypeTermDimDateKey
		,[RATE_CAT_GENDER_IND] as RateCategoryGenderFlag
		,[RATE_CAT_SMOKER_IND] as RateCategorySmokerFlag
		,[RATE_CAT_EFF_DT_KEY] as RateCategoryEffectiveDimDateKey
		,[RATE_CAT_TERM_DT_KEY] as RateCategoryTermDimDateKey
		,[RATE_AGE_REF_DTM] as RateAgeRefDateTime
		,[RATE_AGE_FROM] as RateAgeFrom
		,[RATE_AGE_THRU] as RateAgeThru
		,[RATE_AGE_FACTOR_1] as RateAgeFactor1
		,[RATE_AGE_FACTOR_2] as RateAgeFactor2
		,[RATE_AGE_FACTOR_3] as RateAgeFactor3
		,[RATE_AGE_FACTOR_4] as RateAgeFactor4
		,[RATE_AGE_FACTOR_5] as RateAgeFactor5
		,[RATE_AGE_FACTOR_6] as RateAgeFactor6
		,[RATE_AGE_PREM_AMT_1] as RateAgePremiumAmount1
		,[RATE_AGE_PREM_AMT_2] as RateAgePremiumAmount2
		,[RATE_AGE_PREM_AMT_3] as RateAgePremiumAmount3
		,[RATE_AGE_PREM_AMT_4] as RateAgePremiumAmount4
		,[RATE_AGE_PREM_AMT_5] as RateAgePremiumAmount5
		,[RATE_AGE_PREM_AMT_6] as RateAgePremiumAmount6
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.PRODUCT_GROUP_RATE


GO

CREATE OR ALTER VIEW aux.vwProductGroupSubgroupRate AS 
	Select 
		[PROD_KEY] as DimProductKey
		,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[CLASS_KEY] as DimClassKey
		,[PLAN_KEY] as DimPlanKey
		,[EFF_DT] as EffectiveDate
		,[AGE_REF_DT] as AgeRefDate
		,[AGE_FROM] as AgeFrom
		,[TERM_DT] as TermDate
		,[AGE_THRU] as AgeThru
		,[PREMIUM_1_AMT] as PremiumAmount1
		,[PREMIUM_2_AMT] as PremiumAmoun2
		,[PREMIUM_3_AMT] as PremiumAmount3
		,[PREMIUM_4_AMT] as PremiumAmount4
		,[RATE_TIER_STRUCT_CD] as RateTierStructureCode
		,[RATE_TIER_STRUCT_DESC] as RateTierStructureDescription
		,[PREMIUM_RATE_TABLE_CD] as PremiumRateTableCode
		,[PREMIUM_RATE_TABLE_DESC] as PremiumRateTableDescription
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.PROD_GRPSUBGRP_RATE


GO

CREATE OR ALTER VIEW aux.vwProviderEntityRelationship AS 
	Select 
		[PROVENT_REL_KEY] as ProviderEntityRelationshipSysID
		,[PROV_KEY] as DimProviderKey
		,[PROVENT_KEY] as EntityRelationshipDimProviderKey
		,[PROVENT_REL_EFF_DT] as ProviderEntityRelationshipEffectiveDate
		,[PROVENT_REL_TERM_DT] as ProviderEntityRelationshipTermDate
		,[PROVENT_REL_TRSN_CD] as TransactionCode
		,[PROVENT_REL_TRSN_DESC] as ProviderEntityRelationshipTransactionDescription
		,[PROVENT_REL_TYPE_CD] as ProviderEntityRelationshipTypeCode
		,[PROVENT_REL_TYPE_DESC] as ProviderEntityRelationshipTypeDescription
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.PROVENT_RELATIONSHIP


GO

CREATE OR ALTER VIEW aux.vwProviderAddress AS 
	Select 
		[PROV_ADDR_KEY] as ProviderAddressSysID
		,[PROV_KEY] as DimProviderKey
		,[PROV_ADDR_SRCKEY] as ProviderAddressSourceKey
		,[ADDR_TYPE_CD] as AddressTypeCode
		,[ADDR_TYPE_DESC] as AddressTypeDescription
		,[ADDR_EFF_DT] as AddressEffectiveDate
		,[ADDR_TERM_DT] as AddressTermDate
		,[ADDR_LN_1] as AddressLine1
		,[ADDR_LN_2] as AddressLine2
		,[ADDR_LN_3] as AddressLine3
		,[ADDR_CITY] as AddressCity
		,[ADDR_STATE] as AddressState
		,[ADDR_POSTAL_CD] as AddressZipCode
		,[ADDR_COUNTY] as AddressCounty
		,[PHONE_NUM] as PhoneNumber
		,[PHONE_EXT] as PhoneExtension
		,[FAX_NUM] as FaxNumber
		,[FAX_EXT] as FaxExtension
		,[EMAIL] as Email
		,[PRACTICE_IND] as PracticeFlag
		,[MAIL_TYPE_CD] as MailTypeCode
		,[TERM_RSN_CD] as TermReasonCode
		,[TERM_RSN_DESC] as TermReasonDescription
		,[PROVIDER_DIRECTORY_IND] as ProviderDirectoyFlag
		,[PROVIDER_DIRECTORY_DESC] as ProviderDirectoyDescription
		,[ADDR_LONGITUDE] as AddressLongitude
		,[ADDR_LATITUDE] as AddressLatitude
		,[GEOACCESS_RTRN_CD] as GeoaccessReturnCode
		,[GEOACCESS_RTRN_DESC] as GeoacessReturnDescription
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.PROVIDER_ADDRESS


GO

CREATE OR ALTER VIEW aux.vwProviderCertification AS 
	Select 
		[PROV_CERT_KEY] as ProviderCertificationSysID
		,[PROV_KEY] as DimProviderKey
		,[CERT_ID] as CertificationID
		,[CERT_SPECIALTY_CD] as CertificationSpecialtyCode
		,[CERT_SPECIALTY_DESC] as CertificationSpecialtyDescription
		,[QA_TYPE_CD] as QA_TypeCode
		,[QA_TYPE_DESC] as QA_TypeDescription
		,[QA_ITEM_CD] as QA_ItemCode
		,[QA_ITEM_DESC] as QA_ItemDescription
		,[QA_LAST_VERIF_DT] as QA_LastVerifiedDate
		,[QA_VERIF_NAME] as QA_VerificationName
		,[QA_VERIF_RESULT_CD] as QA_VerificationResultCode
		,[QA_VERIF_RESULT_DESC] as QA_VerificationResultName
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.PROVIDER_CERTIFICATION


GO

CREATE OR ALTER VIEW aux.vwProviderNetwork AS 
	Select
		[PROV_SRCKEY] as ProviderSourceKey
		,[PROV_KEY] as DimProviderKey
		,[PRICING_ID] as PricingID
		,[PRICING_KEY] as DimPricingKey
		,[NETWORK_ID] as NetworkID
		,[NETWORK_NAME] as NetworkName
		,[NETWORK_PROV_PFX] as NetworkProviderPrefix
		,[PCP_IND] as PCP_Flag
		,[EFF_DT_KEY] as EffectiveDimDateKey
		,[TERM_DT_KEY] as TermDimDateKey
		,[MAX_PATIENT_NUM] as MaxPatients
		,[TERM_REAS_CD] as TermReasonCode
		,[TERM_REAS_DESC] as TermReasonDescription
		,[ACCEPT_PATIENT_IND] as AcceptingPatientsFlag
		,[ACCEPT_MEDICARE_IND] as AcceptingMedicareFlag
		,[ACCEPT_MEDICAID_IND] as AcceptingMedicaidFlag
		,[DIRECTORY_IND] as DirectoryFlag
		,[DIRECTORY_PROV_GRPIPA_IND] as DirectoryProviderGroupIPA_Flag
		,[AUTO_ASSIGN_PCP_IND] as AutoAssignPCP_Flag
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.PROVIDER_NETWORK


GO

CREATE OR ALTER VIEW aux.vwProviderRegistration AS 
	Select 
		[PROV_REG_KEY] as ProviderRegistrationSysID
		,[PROV_KEY] as DimProviderKey
		,[CRED_ID] as CredentialID
		,[REG_TYPE_CD] as RegistrationTypeCode
		,[REG_TYPE_DESC] as RegistrationTypeDescription
		,[REG_SEQ_NO] as RegistrationSequenceNumber
		,[REG_ID] as RegistrationID
		,[REG_EFF_DT] as RegistrationEffectiveDate
		,[REG_TERM_DT] as RegistrationTermDate
		,[REG_STATE] as  RegistrationState
		,[INS_AUDIT_KEY] as InsertDimAuditKey
		,[UPD_AUDIT_KEY] as UpdateDimAuditKey
	From HPXR.dbo.PROVIDER_REGISTRATION


GO


CREATE OR ALTER VIEW aux.vwReportASO_StoplossSingleSourceClaimDetail AS 
	Select 
		[MEM_DERIVED_ID] as MemberID
		,[LAST_NAME] as LastName
		,[FIRST_NAME] as FirstName
		,[POLICY_NUM] as PolicyNumber
		,[GRP_ID] as GroupID
		,[GRP_SUBGRP_KEY] as DimGroupsubgroupKey
		,[CLAIM_ID] as ClaimID
		,[CLAIM_NUM] as ClaimLineNumber
		,[HDR_IND] as HeaderFlag
		,[STS_CD] as StatusCode
		,[SERV_FROM_DT_KEY] as ServiceFromDimDateKey
		,[SERV_TO_DT_KEY] as ServiceToDimDateKey
		,[RCVD_DT_KEY] as ReceivedDimDateKey
		,[PD_DT_KEY] as PaidDimDateKey
		,[PROV_NAME] as ProviderName
		,[IN_OUT_NTWK_CD] as InOutNetworkCode
		,[DIAG_CD] as DiagnosisCode
		,[DIAG_CD_DESC] as DiagnosisDescription
		,[PROC_CD_REV_CD] as ProcedureRevenueCode
		,[PROC_REV_DESC] as  ProcedureRevenueDescription
		,[POS_CD] as POS_Code
		,[POS_DESC] as POS_Description
		,[MAJOR_SRVC_CAT_DESC] as MajorServiceCategoryDescription
		,[MINOR_SRVC_CAT_DESC] as MinorSeviceCategoryDescription
		,[ADJ_CLAIM_CHRGD_AMT] as ClaimChargedAmount
		,[ADJ_CLAIM_ALWD_AMT] as ClaimAllowedAmount
		,[ADJ_CLAIM_PD_AMT] as ClaimPaidAmount
		,[CHK_NUM] as CheckNumber
		,[REISSUE_DT] as ReissueDate
		,[CHK_CUR_STS_DESC] as CheckCurrentStatusDescription
		,[PAYEE_TYPE] as PayeeType
		,[PAYEE_NAME] as PayeeName
		,[FUND_ID] as FundID
		,[CAP_AMT] as CapitationAmount
		,[CAP_ADJ] as CapitationAdjustment
		,[REFUND_USE_DT] as RefundUsedDate
		,[REFUND_AMT] as RefundAmount
		,[OUTSTANDING_AMT] as OustandingAmount
		,[PAID_THRU_DATE] as PaidThroughDate
		,[REFRESH_DATE] as RefreshDate
	From HPXR.dbo.RPT_ASO_STOP_LOSS_SINGLE_SOURCE_CLAIMS_DETAIL


GO

CREATE OR ALTER VIEW aux.vwReportASO_StoplossSingleSourceGroups AS 
	Select 
		[POLICY_ID] as PolicyID
		,[POLICY_NAME] as PolicyName
		,[TERMS] as Terms
		,[START_INCURRED] as StartIncurred
		,[END_INCURRED] as EndIncurred
		,[START_PAID] as StartPaid
		,[END_PAID] as EndPaid
		,[SPECIFIC_STOP_LOSS_AMOUNT] as SpecificStoplossAmount
		,[MEDICAL] as Medical
		,[RX] as Rx
		,[VISION] as Vision
		,[DENTAL] as Dental
		,[NOTES] as Notes
		,[REPORT_START_DATE] as ReportStartDate
		,[REPORT_END_DATE] as ReportEndDate
		,[REFRESH_DATE] as RefreshDate
	From HPXR.dbo.RPT_ASO_STOP_LOSS_SINGLE_SOURCE_GROUPS


GO

CREATE OR ALTER VIEW aux.vwReportASO_StoplossSingleSourceMembers AS 
	Select 
		[POLICY_ID] as PolicyID
		,[GROUP_ID] as GroupID
		,[GROUP_NAME] as GroupName
		,[MEMBER_ID] as MemberID
		,[LAST_NAME] as LastName
		,[FIRST_NAME] as FirstName
		,[RELATION] as Relation
		,[TERMS] as Terms
		,[PRODUCTS] as Products
		,[BEGIN_INCURRED] as BeginIncurred
		,[END_INCURRED] as EndIncurred
		,[BEGIN_PAID] as BeginPaid
		,[END_PAID] as EndPaid
		,[STOP_LOSS_AMOUNT] as StoplossAmount
		,[MEDICAL_RX_PAID_AMOUNT] as MedicalRxPaidAMount
		,[ADMIN_FEES] as AdminFees
		,[OUTSTANDING_REFUNDS_IN_THIS_PAID_PERIOD] as OutstandingRefundsInThisPaidPeriod
		,[OUTSTANDING_REFUNDS_FROM_PREVIOUS_PAID_PERIODS] as OutstandingRefundsFromPerviousPaidPeriods
		,[REFUNDS_RECEIVED_IN_THIS_PAID_PERIOD] as RefundsReceivedInThisPaidPeriod
		,[PAID_AMOUNT_OVER_SPEC] as PaidAmountOverSpec
		,[BLANK] as Blank
		,[RECENT_PAID_AMOUNT1] as RecentPaidAmount1
		,[RECENT_PAID_AMOUNT2] as RecentPaidAmount2
		,[RECENT_PAID_AMOUNT3] as RecentPaidAmount3
		,[TOTAL_RECENT_PAID_AMOUNT] as TotalRecentPaidAmount
		,[REFRESH_DATE] as RefreshDate
	From HPXR.dbo.RPT_ASO_STOP_LOSS_SINGLE_SOURCE_MEMBERS


GO

CREATE OR ALTER VIEW aux.vwReportMedicaidTimeliness AS 
	Select 
		[SUB_ID] as SubscriberID
		,[MEM_FULL_NAME] as MemberFullName
		,[MEM_LANGUAGE] as MemberLanguage
		,[SUBGROUP_NAME] as SubgroupName
		,[PACKET_TYPE] as PacketType
		,[DENTAL_IND] as DentalFlag
		,[PRIMARY_ADDRESS] as PrimaryAddress
		,[SECONDARY_ADDRESS] as SecondaryAddress
		,[EXT_ADDRESS] as ExtAddress
		,[CITY_NAME] as City
		,[STATE_CD] as StateCode
		,[STATE_NAME] as STateName
		,[ZIP_CD] as ZipCode
		,[ZIP_CD4] as ZipCode4
		,[PKT_MAIL_DT] as PacketMailDate
		,[PKT_MAIL_DT_KEY] as PackMailDimDateKey
		,[DEDUP_IND]  as DedupFlag
		,[FILE_LOAD_DT] as FileLoadDate
		,[FILE_FULL_NAME] as FileFullName
	From HPXR.dbo.RPT_MEDICAID_TIMELINESS


GO




CREATE OR ALTER VIEW aux.vwSelfFundedManualAdjustment AS 
	Select * 
	From HPXR.dbo.SelfFundedManualAdjustment
	
GO


CREATE OR ALTER VIEW aux.vwServiceCategories AS 
	Select * 
	From HPXR.dbo.ServiceCategories


GO




CREATE OR ALTER VIEW aux.vwWebMD_HQ AS 
	Select 
		[HQ_KEY] as WebMD_HQ_SysID
      ,[MEM_KEY] as DimMemberKey
      ,[SponsorID]
      ,[LoginName]
      ,[ValidationData]
      ,[RelatedID]
      ,[FirstName]
      ,[MiddleName]
      ,[LastName]
      ,[SSN]
      ,[Gender]
      ,[DOB]
      ,[Address1]
      ,[Address2]
      ,[City]
      ,[State]
      ,[ZipCode]
      ,[Country]
      ,[PhoneNumber]
      ,[EmailAddress]
      ,[EnrolledPlan]
      ,[ExternalIdentifier]
      ,[PaperHQ]
      ,[LanguagePreference]
      ,[AlcoholAnnoyedByCriticism]
      ,[AlcoholBinge]
      ,[AlcoholDrinksPerDay]
      ,[AlcoholDriving]
      ,[AlcoholEyeOpener]
      ,[AlcoholGuilt]
      ,[AlcoholPassenger]
      ,[AlcoholReduceDrinking]
      ,[AllergySymptoms]
      ,[AllergyTreatment]
      ,[AnginaSymptoms]
      ,[AnginaTreatment]
      ,[ArrhythmiaSymptoms]
      ,[ArrhythmiaTreatment]
      ,[ArthritisSymptoms]
      ,[ArthritisTreatment]
      ,[AsthmaSymptoms]
      ,[AsthmaTreatment]
      ,[BestContactDay]
      ,[BestContactHour]
      ,[BirthOfLargeChild]
      ,[BloodPressureNotification]
      ,[BodyFatDate]
      ,[BodyFatPercent]
      ,[CancerBreastSymptoms]
      ,[CancerBreastTreatment]
      ,[CancerCervicalSymptoms]
      ,[CancerCervicalTreatment]
      ,[CancerColonSymptoms]
      ,[CancerColonTreatment]
      ,[CancerLungSymptoms]
      ,[CancerLungTreatment]
      ,[CancerOtherSymptoms]
      ,[CancerOtherTreatment]
      ,[CancerProstateSymptoms]
      ,[CancerProstateTreatment]
      ,[CholesterolNotification]
      ,[ChronicBackPainSymptoms]
      ,[ChronicBackPainTreatment]
      ,[ChronicNeckPainSymptoms]
      ,[ChronicNeckPainTreatment]
      ,[ColonPolypsSymptoms]
      ,[ColonPolypsTreatment]
      ,[CongestiveHeartFailureSymptoms]
      ,[CongestiveHeartFailureTreatment]
      ,[CurrentYearsChewingTobacco]
      ,[CurrentYearsCigarettes]
      ,[CurrentYearsCigars]
      ,[CurrentYearsPipes]
      ,[DepressionSymptoms]
      ,[DepressionTreatment]
      ,[DiabetesType1Symptoms]
      ,[DiabetesType1Treatment]
      ,[DiabetesType2Symptoms]
      ,[DiabetesType2Treatment]
      ,[DiagnosisDateAllergies]
      ,[DiagnosisDateAngina]
      ,[DiagnosisDateArrythmia]
      ,[DiagnosisDateArthritis]
      ,[DiagnosisDateAsthma]
      ,[DiagnosisDateBreastCancer]
      ,[DiagnosisDateCervicalCancer]
      ,[DiagnosisDateChronicBackPain]
      ,[DiagnosisDateChronicNeckPain]
      ,[DiagnosisDateColonCancer]
      ,[DiagnosisDateColonPolyps]
      ,[DiagnosisDateCongestiveHearthFailure]
      ,[DiagnosisDateDepression]
      ,[DiagnosisDateDiabetesType1]
      ,[DiagnosisDateDiabetesType2]
      ,[DiagnosisDateEmphysema]
      ,[DiagnosisDateGERD]
      ,[DiagnosisDateHeartAttack]
      ,[DiagnosisDateLungCancer]
      ,[DiagnosisDateMenopause]
      ,[DiagnosisDateMigraines]
      ,[DiagnosisDateOsteoporosis]
      ,[DiagnosisDateOtherCancer]
      ,[DiagnosisDateProstateCancer]
      ,[DiagnosisDateStroke]
      ,[DiastolicBPDate]
      ,[DiastolicBPLevel]
      ,[DoctorVisits]
      ,[EducationLevel]
      ,[EmergencyRoomVisits]
      ,[EmphysemaSymptoms]
      ,[EmphysemaTreatment]
      ,[EthnicOrigin]
      ,[ExamBreast]
      ,[ExamBreastDate]
      ,[ExamCervical]
      ,[ExamCervicalDate]
      ,[ExamColonoscopy]
      ,[ExamColonoscopyDate]
      ,[ExamDental]
      ,[ExamDentalDate]
      ,[ExamFluVaccine]
      ,[ExamFluVaccineDate]
      ,[ExamGlaucoma]
      ,[ExamGlaucomaDate]
      ,[ExamMammogram]
      ,[ExamMammogramDate]
      ,[ExamPhysical]
      ,[ExamPhysicalDate]
      ,[ExamProstate]
      ,[ExamProstateDate]
      ,[ExamRectal]
      ,[ExamRectalDate]
      ,[ExamStool]
      ,[ExamStoolDate]
      ,[ExamVision]
      ,[ExamVisionDate]
      ,[ExposureToSecondhandSmoke]
      ,[FamilyAsthma]
      ,[FamilyBreastCancer]
      ,[FamilyColonCancer]
      ,[FamilyColonPolyps]
      ,[FamilyDepression]
      ,[FamilyDiabetes]
      ,[FamilyDiabetesType1]
      ,[FamilyDiabetesType2]
      ,[FamilyHeartDisease]
      ,[FamilyHighBloodPressure]
      ,[FamilyHighCholesterol]
      ,[FamilyProstateCancer]
      ,[FamilyStroke]
      ,[FormerYearsChewingTobacco]
      ,[FormerYearsCigarettes]
      ,[FormerYearsCigars]
      ,[FormerYearsPipes]
      ,[GERDSymptoms]
      ,[GERDTreatment]
      ,[GlucoseDate]
      ,[GlucoseLevel]
      ,[GlucoseMeasurementType]
      ,[HDLCholesterolDate]
      ,[HDLCholesterolLevel]
      ,[HealthyChangesControlBloodPressure]
      ,[HealthyChangesControlCholesterol]
      ,[HealthyChangesCurrentScreenings]
      ,[HealthyChangesEliminateDrugs]
      ,[HealthyChangesImproveDiet]
      ,[HealthyChangesIncreaseCardioExercise]
      ,[HealthyChangesIncreaseStrengthExercise]
      ,[HealthyChangesQuitTobacco]
      ,[HealthyChangesReduceAlcohol]
      ,[HealthyChangesStressReduction]
      ,[HealthyChangesWeightManagement]
      ,[HeartAttackSymptoms]
      ,[HeartAttackTreatment]
      ,[HeightInCentimeters]
      ,[HeightInInches]
      ,[HomePhoneNumber]
      ,[IntakeFruitsAndVegetables]
      ,[IntakeHighFat]
      ,[IntakeLowFatDairy]
      ,[IntakeProteins]
      ,[IntakeWholeGrains]
      ,[LDLCholesterolDate]
      ,[LDLCholesterolLevel]
      ,[LifestyleAffectedByStress]
      ,[LifestyleAnhedonia]
      ,[LifestyleAnxiety]
      ,[LifestyleAppetiteLoss]
      ,[LifestyleCardioExerciseDays]
      ,[LifestyleCardioExerciseMinutes]
      ,[LifestyleConcentrating]
      ,[LifestyleDecreasedEnergy]
      ,[LifestyleDepression]
      ,[LifestyleDriving]
      ,[LifestyleDrugUse]
      ,[LifestyleFamilySupport]
      ,[LifestyleHeavyLifting]
      ,[LifestyleHopelessness]
      ,[LifestyleInsomnia]
      ,[LifestyleJobSatisfaction]
      ,[LifestyleLifeSatisfaction]
      ,[LifestyleNumbness]
      ,[LifestyleRepetitiveMotions]
      ,[LifestyleSadness]
      ,[LifestyleSafeSex]
      ,[LifestyleStrengthExerciseDays]
      ,[LifestyleStrengthExerciseMinutes]
      ,[LifestyleStressDeathOfLovedOne]
      ,[LifestyleStressDepression]
      ,[LifestyleStressDivorce]
      ,[LifestyleStressFinances]
      ,[LifestyleStressFriend]
      ,[LifestyleStressHealth]
      ,[LifestyleStressJobLoss]
      ,[LifestyleStressJobStress]
      ,[LifestyleStressLevel]
      ,[LifestyleStressMoving]
      ,[LifestyleStressViolence]
      ,[LostWorkPercentage]
      ,[MenopauseSymptoms]
      ,[MenopauseTreatment]
      ,[MigrainesSymptoms]
      ,[MigrainesTreatment]
      ,[MissedWorkDays]
      ,[MonthlyBreastExam]
      ,[MonthlyTesticularExam]
      ,[OsteoporosisSymptoms]
      ,[OsteoporosisTreatment]
      ,[OverallHealth]
      ,[OvernightHospitalization]
      ,[PhoneContactPreference]
      ,[Pregnancy]
      ,[PrescriptionRefills]
      ,[PresenceOfAllergies]
      ,[PresenceOfAngina]
      ,[PresenceOfArrhythmia]
      ,[PresenceOfArthritis]
      ,[PresenceOfAsthma]
      ,[PresenceOfBreastCancer]
      ,[PresenceOfCervicalCancer]
      ,[PresenceOfChronicBackPain]
      ,[PresenceOfChronicNeckPain]
      ,[PresenceOfColonCancer]
      ,[PresenceOfColonPolyps]
      ,[PresenceOfCongestiveHeartFailure]
      ,[PresenceOfDepression]
      ,[PresenceOfDiabetesType1]
      ,[PresenceOfDiabetesType2]
      ,[PresenceOfEmphysema]
      ,[PresenceOfGERD]
      ,[PresenceOfHeartAttack]
      ,[PresenceOfLungCancer]
      ,[PresenceOfMenopause]
      ,[PresenceOfMigraines]
      ,[PresenceOfOsteoporosis]
      ,[PresenceOfOtherCancer]
      ,[PresenceOfProstateCancer]
      ,[PresenceOfStroke]
      ,[PulseDate]
      ,[PulseRate]
      ,[QuestionnaireClarity]
      ,[QuestionnaireMinutesToComplete]
      ,[QuestionnaireSimplicity]
      ,[QuestionnaireThought]
      ,[SelfCareResourceUse]
      ,[StrokeSymptoms]
      ,[StrokeTreatment]
      ,[SystolicBPDate]
      ,[SystolicBPLevel]
      ,[TimeTobaccoFree]
      ,[TimeZone]
      ,[TotalCholesterolDate]
      ,[TotalCholesterolLevel]
      ,[TriglycerideDate]
      ,[TriglycerideLevel]
      ,[UseAmountChewingTobacco]
      ,[UseAmountCigarettes]
      ,[UseAmountCigars]
      ,[UseAmountPipes]
      ,[UseOfCigarettes]
      ,[UseOfCigars]
      ,[UseOfPipes]
      ,[UseOfSmokelessTobacco]
      ,[WaistMeasurementInCms]
      ,[WaistMeasurementInInches]
      ,[WeightInKgs]
      ,[WeightInLBs]
      ,[WorkPhoneNumber]
      ,[AlcoholAbuse]
      ,[AlcoholUseDerivedRisk]
      ,[BloodPressureDerivedRisk]
      ,[BloodSugarDerivedRisk]
      ,[BMI]
      ,[BMIDerivedRisk]
      ,[BreastCancerConditionRisk]
      ,[CADConditionRisk]
      ,[ChewYears]
      ,[CholesterolDerivedRisk]
      ,[CholesterolRatio]
      ,[ChronicLungConditionRisk]
      ,[ChronicMSPainConditionRisk]
      ,[CigarYears]
      ,[ColonCancerConditionRisk]
      ,[CurrentConditionsDerivedRisk]
      ,[Depression]
      ,[DepressionConditionRisk]
      ,[DiabetesConditionRisk]
      ,[DiabeticByBloodSugar]
      ,[EdingtonHighRisk]
      ,[EdingtonLowRisk]
      ,[EdingtonModerateRisk]
      ,[EdingtonRiskCount]
      ,[EmotionalHealthDerivedRisk]
      ,[ExamBloodPressureUpToDate]
      ,[ExamBreastUpToDate]
      ,[ExamCervicalUpToDate]
      ,[ExamCholesterolUpToDate]
      ,[ExamColonoscopyUpToDate]
      ,[ExamDentalUpToDate]
      ,[ExamFluVaccineUpToDate]
      ,[ExamGlaucomaUpToDate]
      ,[ExamGlucoseUpToDate]
      ,[ExamMammogramUpToDate]
      ,[ExamPhysicalUpToDate]
      ,[ExamProstateUpToDate]
      ,[ExamRectalUpToDate]
      ,[ExamStoolUpToDate]
      ,[ExamVisionUpToDate]
      ,[ExerciseDerivedRisk]
      ,[HDLRisk]
      ,[HDLRiskBorderline]
      ,[HighBloodSugar]
      ,[HighCholesterol]
      ,[HighCholesterolBorderline]
      ,[HighFatDiet]
      ,[HighHdl]
      ,[HighLdl]
      ,[Hypertensive]
      ,[HypertensiveStage1]
      ,[HypertensiveStage2]
      ,[LDLRisk]
      ,[LDLRiskBorderline]
      ,[LifeEventScore]
      ,[LowHdl]
      ,[LungCancerConditionRisk]
      ,[MetabolicSyndrome]
      ,[MissingBloodPressure]
      ,[MissingBloodSugar]
      ,[MissingCholesterol]
      ,[ModifiableScore]
      ,[MorbidlyObese]
      ,[MultipleCardiacRiskFactors]
      ,[NonmodifiableScore]
      ,[NutritionDerivedRisk]
      ,[Obese]
      ,[Overweight]
      ,[PackYears]
      ,[PipeYears]
      ,[PoorDiet]
      ,[PoorlyControlledDiabetes]
      ,[PoorPrevention]
      ,[PositiveDepression]
      ,[PreDiabetes]
      ,[PreHypertensive]
      ,[PreventionDerivedRisk]
      ,[ProstateCancerConditionRisk]
      ,[RiskyBehavior]
      ,[SafetyDerivedRisk]
      ,[SatisfactionSupportScore]
      ,[Score]
      ,[SmokerChewDerivedRisk]
      ,[SmokerCigarDerivedRisk]
      ,[SmokerDerivedRisk]
      ,[SmokerPipeDerivedRisk]
      ,[StressDerivedRisk]
      ,[Stressed]
      ,[StrokeConditionRisk]
      ,[SubstanceUseDerivedRisk]
      ,[TotalCholesterolRisk]
      ,[TotalCholesterolRiskBorderline]
      ,[TriglycerideRisk]
      ,[TriglycerideRiskBorderline]
      ,[Underweight]
      ,[WaistHeightRatio]
      ,[WeeklyAerobicExerciseMinutes]
      ,[WeeklyExerciseMinutes]
      ,[WeeklyStrengthExerciseMinutes]
      ,[Age]
      ,[HQCompletionDate]
      ,[HQLastVisitDate]
      ,[HQFinished]
      ,[IsPaper]
      ,[MemberType]
      ,[HQ_FileName]
      ,[HQ_FileLoadDate]
	From HPXR.dbo.WEBMD_HQ
GO


