-- Useful regex to find keys that are missing Dim -- ^(?!.*?Dim).*Key$
-- need to check for SrcKey 

USE HPXR
GO

--Create Schema dw
--GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimAccounting 
GO
CREATE VIEW dw.vwDimAccounting AS

	SELECT 
		 ACCT_KEY            	 AS DimAccountingKey
		,ACTIV_TYPE_CD       	 AS ActivityTypeCode
		,ACTIV_TYPE_DESC     	 AS ActivityTypeDescription
		,ACCT_TYPE_CD        	 AS AccountTypeCode
		,ACCT_TYPE_DESC      	 AS AccountTypeDescription
		,ACCT_ACTIV_TYPE_CD  	 AS AccountActivityTypeCode
		,ACCT_ACTIV_TYPE_DESC	 AS AccountActivityTypeDescription
		,ACCT_ACTIV_SRC_CD   	 AS AccountActivitySourceCode
		,ACCT_ACTIV_SRC_DESC 	 AS AccountActivitySourceDescription
		,FEE_DISC_CD         	 AS FeeDiscountCode	--jrh, removed the OR since the next fields really indicate that... this is the code for the fees and discounts
		,FEE_DISC_DESC       	 AS FeeDiscountDescription
		,FEE_DISC_IND        	 AS FeeOrDiscountCode	--jrh, since this isn't an indicator (Yes, No, Unknown) does Flag does make more sense... or should we call it "Code" or something else?
														-- bv, changed to code
		,FEE_DISC_IND_DESC   	 AS FeeOrDiscountCodeDescription
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.ACCOUNTING_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactAccounting 
GO
CREATE VIEW dw.vwFactAccounting AS

	SELECT 
		 BILLENT_ID    	 AS BillingEntityID
		,BILL_CONTR_ID 	 AS BillingContractID
		,DUE_DT_KEY    	 AS DueDimDateKey
		,CREATE_DTM    	 AS CreateDateTime					--BV, difference from CREAT_DT_KEY? --JRH, this includes the actual time too, also should we use DateTime OR DateTime? -- BV, changed to DateTime to match rest of script
		,CREAT_DT_KEY  	 AS CreateDimDateKey
		,JRNL_ENTRY_ID 	 AS JournalEntryID
		,GL_ID         	 AS GeneralLedgerID
		,RCPT_ID       	 AS ReceiptID
		,RCPT_SEQ_NUM  	 AS ReceiptSequenceNumber
		,DEBIT_AMT     	 AS DebitAmount
		,CREDIT_AMT    	 AS CreditAmount
		,BILL_COMPNT_CD	 AS BillingComponentCode
		,BILLENT_KEY   	 AS DimBillingEntityKey
		,PLAN_KEY      	 AS DimPlanKey
		,PROD_KEY      	 AS DimProductKey
		,ACCT_KEY      	 AS DimAccountingKey
		,INV_DT_KEY    	 AS InvoiceDimDateKey
		,POST_DT_KEY   	 AS PostedDimDateKey
		,HOLD_ACCT_KEY 	 AS DimHoldAccountKey
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
	FROM dbo.ACCOUNTING_FACT

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
-- is this dimension even used anymore?  It's crossed off the data dictionary
--JRH, no... we should notCREATE a view for this (likely time to remove the model from the db too)
/*
DROP VIEW IF EXISTS dw.GOCREATE VIEW dw.vwDimAccumulator AS

	SELECT 
		 ACCUM_KEY      	 AS AccumKey
		,ACCUM_NUM      	 AS AccumNum
		,ACCUM_TYPE_CD  	 AS AccumTypeCode
		,ACCUM_TYPE_DESC	 AS AccumTypeDESC
		,ACCUM_PROD_SFX 	 AS AccumProdSfx
		,ACCUM_DESC     	 AS AccumDESC
		,INS_AUDIT_KEY  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY  	 AS UpdateDimAuditKey
  FROM dbo.ACCUMULATOR_DIM

GO
*/

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
-- is this fact even used anymore?  It's crossed off the data dictionary
--JRH, no... we should notCREATE a view for this (likely time to remove the model from the db too)
/*
DROP VIEW IF EXISTS dw.GOCREATE VIEW dw.vwFactAccumulator AS

	SELECT 
	   MEM_KEY               AS MemKey
      ,ACCUM_KEY         	 AS AccumKey
      ,ACCUM_YEAR_DT_KEY 	 AS AccumYearDtKey
      ,GRP_SUBGRP_KEY    	 AS GrpSubgrpKey
      ,ACCUM_LIFETIME_AMT	 AS AccumLifetimeAmount
      ,DETAIL_LVL_CD     	 AS DetailLvlCode
      ,INS_AUDIT_KEY     	 AS InsertDimAuditKey
      ,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
  FROM dbo.ACCUMULATOR_FACT

GO
*/

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
-- INCOMPLETE AND PERHAPS INCORRECT.  Please review
-- Change AFA to AlternateFundingAgreement? if appropriate
-- jrh, maybe... thinking that might expand out the name too long... up for debate :)
DROP VIEW IF EXISTS dw.vwFactAFA_PaidBasisBilling 
GO
CREATE VIEW dw.vwFactAFA_PaidBasisBilling AS

	SELECT 
		 BILLENT_KEY                             	 AS DimBillingEntityKey
		,LOB_KEY                                	 AS DimLOB_Key	--jrh, thinking the LOB acronym is okay... pretty standard
																	-- bv, if it's the name of a dimension, do we want to abbreviate this?  The dimension table spells out LineOfBusiness
		,PaidBasisReportDt                      	 AS PaidBasisReportDate
		,GRP_SUBGRP_KEY                         	 AS DimGroupSubgroupKey
		,CLASS_KEY                              	 AS DimClassKey
		,PLAN_KEY                               	 AS DimPlanKey
		,PROD_KEY                               	 AS DimProductKey
		,AFA_ID                                 	 AS AFA_ID
		,PremiumComponent                       	 AS PremiumComponent
		,AFAPaidBasisSUBSB_SUB_CNT              	 AS SubscriberCount
		,AFAPaidBasisSUBSB_DPNDT_CNT            	 AS DependentCount
		,AFAPaidBasisSUBSB_SUB_PREM_AMT         	 AS SubscriberPremiumAmount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,AFAPaidBasisSUBSB_DPNDT_PREM_AMT       	 AS DependentPremiumAmount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,AFAPaidBasisDiscretionarySUB_CNT       	 AS DiscretionarySubscriberCount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,AFAPaidBasisDiscretionaryDPNDT_CNT     	 AS DiscretionaryDependentCount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,AFAPaidBasisDiscretionarySUB_PREM_AMT  	 AS DiscretionarySubscriberPremiumAmount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,AFAPaidBasisDiscretionaryDPNDT_PREM_AMT	 AS DiscretionaryDependentPremiumAmount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,MedicalAdminSUB_PREM_AMT               	 AS MedicalAdminSubscriberPremiumAmount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,DentalAdminSUB_PREM_AMT                	 AS DentalAdminSubscriberPremiumAmount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,MedicalAdminDEP_PREM_AMT               	 AS MedicalAdminDependentPremiumAmount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,DentalAdminDEP_PREM_AMT                	 AS DentalAdminDependentPremiumAmount	--jrh, clearning up a bit... funky naming with all the SUB and SB stuff
		,MedicalAdminSUB_COUNT                  	 AS MedicalAdminSubscriberCount
		,DentalAdminSUB_COUNT                   	 AS DentalAdminSubscriberCount
		,MedicalAdminDEP_COUNT                  	 AS MedicalAdminDependentCount
		,DentalAdminDEP_COUNT                   	 AS DentalAdminDependentCount
		,MedicalAdminFees                       	 AS MedicalAdminFeesAmount
		,DentalAdminFees                        	 AS DentalAdminFeesAmount
		,FeesAndDiscounts                       	 AS FeesAndDiscountsAmount
		,CurrentBillings                        	 AS CurrentBillingsAmount
		,ClaimsMedical                          	 AS MedicalClaimsAmount
		,ClaimsDental                           	 AS DentalClaimsAmount
		,CurrentClaimsBilling                   	 AS CurrentClaimsBillingAmount
		,PreviousBalanceForward                 	 AS PreviousBalanceForwardAmount
		,PreviousAdminBalanceForward            	 AS PreviousAdminBalanceForwardAmount
		,PreviousClaimsBalanceForward           	 AS PreviousClaimsBalanceForwardAmount
		,CurrentCashAdjustments                 	 AS CurrentCashAdjustmentsAmount
		,CurrentAdminCashAdjustments            	 AS CurrentAdminCashAdjustmentsAmount
		,CurrentClaimsCashAdjustments           	 AS CurrentClaimsCashAdjustmentsAmount
		,CurrentCashReceipts                    	 AS CurrentCashReceiptsAmount
		,CurrentAdminCashReceipts               	 AS CurrentAdminCashReceiptsAmount
		,CurrentClaimsCashReceipts              	 AS CurrentClaimsCashReceiptsAmount
		,CurrentEndingBalance                   	 AS CurrentEndingBalanceAmount
		,CurrentAdminEndingBalance              	 AS CurrentAdminEndingBalanceAmount
		,CurrentClaimsEndingBalance             	 AS CurrentClaimsEndingBalanceAmount
		,SubscriberCommission                   	 AS SubscriberCommissionAmount
		,CurrentCommission                      	 AS CurrentCommissionAmount
		,DiscretionaryCommission                	 AS DiscretionaryCommissionAmount
	FROM dbo.AFAPaidBasisBILLING_FACT

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019

DROP VIEW IF EXISTS dw.vwDimAFA_Billing 
GO 
CREATE VIEW dw.vwDimAFA_Billing AS

	SELECT 
		 AFA_BILLING_KEY   	 AS DimAFA_BillingKey
		,PMT_ADJ_SRC_CD    	 AS BillingSourceCode	--jrh, changed to BillingXXX
		,PMT_ADJ_SRC_DESC  	 AS BillingSourceDescription	--jrh, changed to BillingXXX
		,RUN_OUT_IND       	 AS RunOutFlag
		,COMM_IND          	 AS CommissionIncludeIndicator
		,FNAC_PROCESS_IND  	 AS FNAC_ProcessIndicator
		,CLAIM_ADJ_CD      	 AS ClaimAdjustmentCode
		,CLAIM_ADJ_DESC    	 AS ClaimAdjustmentDescription
		,EXCLUDE_IND       	 AS ExcludeIndicator
		,EXTRA_CONTRACT_IND	 AS ExtraContractualIndicator
		,OUT_YEAR_IND      	 AS OutsideYearIndicatorFlag
		,SPEC_ADJ_IND      	 AS SpecialAdjustmentFlag
		,DATA_SOURCE_CD    	 AS DataSourceCode
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.AFA_BILLING_DIM

GO

-- BV - reviewed 3/1/2019
--jrh, not a dimension (per DD)... removing "Dim". Will need to seperate by schema?
-- JRH - reviewed 3/18/2019
/*
DROP VIEW IF EXISTS dw.vwAFA_GroupSubgroupEntityPlan 
GO 
CREATE VIEW dw.vwAFA_GroupSubgroupEntityPlan AS

	SELECT 
		 ALT_FUND_KEY       AS DimAlternateFundingKey
		,GRP_SUBGRP_KEY     AS DimGroupSubgroupKey
		,PLAN_KEY           AS DimPlanKey
		,PROD_CAT_CD        AS ProductCategoryCode	--jrh, removed "AFA_". This is the same ProductCategoryCode we see in DimProduct
		,SPEC_STOPLOSS_IND  AS DoesSpecificStopLossApply
		,INS_AUDIT_KEY      AS UpdateDimAuditKey 
		,UPD_AUDIT_KEY      AS InsertDimAuditKey
	FROM dbo.AFA_GRPSUBGRP_ENTYPLAN

GO
*/
-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimAlternateFunding 
GO 
CREATE VIEW dw.vwDimAlternateFunding AS

	SELECT 
		 ALT_FUND_KEY                	 AS DimAlternateFundingKey
		,AFA_SRCKEY                 	 AS AFA_SourceKey
		,AFA_CONT_PER_NUM           	 AS AFA_ContractPeriodNumber
		,AFA_ID                     	 AS AFA_ID
		,AFA_NAME                   	 AS AFA_Name
		,AFA_TYPE_CD                	 AS AFA_TypeCode
		,AFA_TYPE_DESC              	 AS AFA_TypeDescription
		,AFA_EFF_DT                 	 AS AFA_EffectiveDate
		,AFA_TERM_DT                	 AS AFA_TermDate
		,AFA_TERM_REAS_CD           	 AS AFA_TermReasonCode
		,AFA_TERM_REAS_DESC         	 AS AFA_TermReasonDescription
		,AFA_REINSTATE_DT           	 AS AFA_ReinstatementDate
		,AUTO_UPD_IND               	 AS AutoUpdateContractPeriodFlag -- bv, this seemed more descriptive  -- not DESCriptive 
		,PAID_PER_BEG_DT            	 AS PaidPeriodBeginDate
		,PAID_PER_END_DT            	 AS PaidPeriodEndDate
		,INCUR_PER_BEG_DT           	 AS IncurredPeriodBeginDate
		,INCUR_PER_END_DT           	 AS IncurredPeriodEndDate
		,INDIV_STOPLOSS_AMT         	 AS IndividualStopLossAmount
		,FAM_STOPLOSS_AMT           	 AS FamilyStopLossAmount
		,CLAIM_FUND_IND             	 AS ClaimFundingIndicator
		,CAP_FUND_IND               	 AS CapitationFundingIndicator
		,CONT_PER_CARRY_FWD_CD      	 AS ContractPeriodCarryForwardCode
		,CONT_PER_CARRY_FWD_DESC    	 AS ContractPeriodCarryForwardDescription
		,MONTH_CARRY_FWD_CD         	 AS MonthlyCarryForwardCode
		,MONTH_CARRY_FWD_DESC       	 AS MonthCarryForwardDescription
		,OUTYEAR_EXP_RULE_CD        	 AS OutsideYearExpenseRuleCode
		,OUTYEAR_EXP_RULE_DESC      	 AS OutsideYearExpenseRuleDescription
		,TERMINAL_STOPLOSS_AGG_CD   	 AS TerminalStopLossAggregateRuleCode
		,TERMINAL_STOPLOSS_AGG_DESC 	 AS TerminalStopLossAggregateRuleDescription
		,TERMINAL_STOPLOSS_SPEC_CD  	 AS TerminalStopLossSpecificRuleCode
		,TERMINAL_STOPLOSS_SPEC_DESC	 AS TerminalStopLossSpecificRuleDescription
		,HRA_FUND_IND               	 AS HRA_FundingIndicator
		,AFA_ADDR_LN_1              	 AS AFA_AddressLine1
		,AFA_ADDR_LN_2              	 AS AFA_AddressLine2
		,AFA_ADDR_LN_3              	 AS AFA_AddressLine3
		,AFA_CITY_NAME              	 AS AFA_CityName
		,AFA_STATE_CD               	 AS AFA_StateCode
		,AFA_ZIP_CD                 	 AS AFA_PostalCode
		,AFA_COUNTY_NAME            	 AS AFA_CountyName
		,AFA_COUNTRY_CD             	 AS AFA_CountryCode
		,AFA_PHONE_NUM              	 AS AFA_PhoneNumber
		,AFA_PHONE_EXT              	 AS AFA_PhoneExtension
		,AFA_FAX_NUM                	 AS AFA_FaxNumber
		,AFA_FAX_EXT                	 AS AFA_FaxExtension
		,AFA_EMAIL_ADDR             	 AS AFA_EmailAddress
		,INS_AUDIT_KEY              	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY              	 AS UpdateDimAuditKey
	FROM dbo.ALT_FUND_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactAlternateFunding
GO
CREATE VIEW dw.vwFactAlternateFunding AS

	SELECT 
		 BILLENT_KEY    			AS DimBillingEntityKey
		,COV_DUE_DT_KEY				AS DueDimDateKey -- this seems to be the due date but I don't get why there is a "cov" on it?, jrh... think this might represent Coverage but maybe live without... i'm removing it
		,MEM_KEY       				AS DimMemberKey
		,ALT_FUND_KEY  				AS DimAlternateFundingKey
		,FUNDG_FROM_DT_KEY			AS FundingFromDimDateKey
		,CLAIM_SEQ_NUM 				AS ClaimSequenceNumber
		,CAP_SEQ_NUM   				AS CapitationPeriodFundingSequenceNumber
		,REDCT_SEQ_NUM 				AS ReductionHistorySequenceNumber
		,BILL_CAPCLAIM_SRCKEY		AS BillingCapClaimsComponentTotalsSourceKey
		,DETAIL_LVL_CD 				AS DetailLevelCode
		,CAP_CLAIM_SEQ_NUM			AS CapitationClaimSequenceNumber
		,FUNDG_THRU_DT_KEY			AS FundingThroughDimDateKey
		,USER_KEY      				AS DimUserKey
		,AFA_BILLING_KEY			AS DimAFA_BillingKey
		,DENTAL_PROC_KEY			AS DentalDimProcedureKey
		,MEDICAL_PROC_KEY			AS MedicalDimProcedureKey
		,RELATED_DIAG_KEY			AS RelatedDiagnosisDimDiagnosisKey
		,DIAG_KEY      				AS DimDiagnosisKey	--jrh, is this the primary diagnosis? something else?
		,SERV_KEY      				AS DimServiceKey
		,LOB_KEY       				AS DimLineOfBusinessKey
		,PROD_KEY      				AS DimProductKey
		,PLAN_KEY      				AS DimPlanKey
		,CLASS_KEY     				AS DimClassKey
		,GRP_SUBGRP_KEY				AS DimGroupSubgroupKey
		,SUB_KEY       				AS SubscriberDimMemberKey
		,CAP_PROV_KEY  				AS CapitatedProviderDimProviderKey
		,PROV_KEY      				AS DimProviderKey	--jrh, indicates either PCP or Servicing Provider... should we indicate in some way?
		,CLAIM_KEY     				AS DimClaimKey
		,HOSPITAL_KEY  				AS DimHospitalKey
		,INV_DT_KEY    				AS InvoiceDimDateKey
		,PERIOD_EARN_DT_KEY			AS CapitationFundingPeriodEarnDimDateKey
		,PAID_DT_KEY   				AS PaidDimDateKey
		,BILL_CREAT_DT_KEY			AS BillingCreateDimDateKey
		,BILL_CREAT_DTM				AS BillingCreatedDateTime	--jrh, changed to DateTime
		,SERV_FROM_DT_KEY			AS ServiceFromDimDateKey  -- nothing in data dictionary though I assume ServiceFromDimDateKey
		,SERV_TO_DT_KEY				AS ServiceToDimDateKey  -- nothing in data dictionary though I assume ServiceToDimDateKey
		,MEDICAL_CLAIM_NUM			AS MedicalClaimLineNumber
		,DENTAL_CLAIM_NUM			AS DentalClaimLineNumber
		,ACCT_CAT_ID   				AS AccountingCategoryID
		,EXPERIENCE_CAT_ID			AS ExperienceCategoryID
		,DENTAL_CAT_ID 				AS DentalCategoryID
		,SURCHRG_AMT   				AS SurchargeAmount
		,HRA_AMT       				AS HRA_PaymentAmount
		,MEM_STOPLOSS_AMT			AS MemberStopLossAmount
		,STOPLOSS_AMT  				AS StopLossAmount
		,EXCESS_STOPLOSS_AMT		AS ExcessOfStopLossAmount
		,NOT_SUBJ_STOPLOSS_AMT		AS NotSubjectToStopLossAmount
		,BILLED_AMT    				AS BilledAmount
		,CONTRACT_ID   				AS ContractID
		,TOT_STOPLOSS_AMT			AS TotalReductionStopLossAmount   -- not sure about this one as the data dictionary logical name is the same as TOT_EXCESS_STOPLOSS_AMT (Total Reduction Stoploss amount)
		,TOT_NOT_SUBJ_SL_AMT		AS TotalReductionNotSubjectToStopLossAmount
		,TOT_EXCESS_STOPLOSS_AMT	AS TotalExcessStopLossAmount  -- not sure about this one as the data dictionary logical name is the same as TOT_STOPLOSS_AMT (Total Reduction Stoploss amount)
		,EXTRA_CONTRACT_AMT			AS ExtraContractualAmount
		,PMT_CNT       				AS PaymentCount
		,REDCT_HRA_PMT_AMT			AS ReductionHRA_PaymentAmount
		,CLAIM_CHRGD_AMT			AS ClaimChargedAmount
		,CNSDR_CHRG_AMT				AS ConsideredChargedAmount
		,CLAIM_ALWD_AMT				AS ClaimAllowedAmount
		,RSK_WTHD_AMT  				AS RiskWithholdAmount
		,CLAIM_PD_AMT  				AS ClaimPaidAmount
		,DISC_AMT      				AS DiscountAmount
		,INS_AUDIT_KEY 				AS InsertDimAuditKey
		,UPD_AUDIT_KEY 				AS UpdateDimAuditKey
	FROM dbo.ALT_FUND_FACT

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimAudit
GO 
CREATE VIEW dw.vwDimAudit AS

	SELECT 
		 AUDIT_KEY   	 AS DimAuditKey	--jrh, added Dim
		,JOB_NAME    	 AS JobName
		,RUN_DT      	 AS RunDate
		,INSERTED    	 AS Inserted
		,UPDATED     	 AS Updated
		,DELETED     	 AS Deleted
		,ERRORS      	 AS Errors
		,RUN_TIME    	 AS RunTime
		,LAST_RUN_IND	 AS LastRunFlag
		,[STATUS]      	 AS AuditStatus
	FROM dbo.AUDIT_DIM

GO

-- BV - reviewed 3/1/2019
--JRH, this is old and replaced by a new model... i think there might be one SSRS report that still uses this. I don't think we shoudlCREATE new views for this
-- JRH - reviewed 3/18/2019
/*
DROP VIEW IF EXISTS dw.GOCREATE VIEW dw.vwDimAuthorization AS

	SELECT 
		 AUTH_KEY              	 AS DimAuthorizationKey
		,TREATMENT_SETTING_CD  	 AS TreatmentSettingCode
		,TREATMENT_SETTING_DESC	 AS TreatmentSettingDescription
		,TREATMENT_TYPE_CD     	 AS TreatmentTypeCode
		,TREATMENT_TYPE_DESC   	 AS TreatmentTypeDescription
		,TYPE_OF_SVC_CD        	 AS TypeOfServiceCode  -- no info on this one in the data dictionary
		,TYPE_OF_SVC_DESC      	 AS TypeOfServiceDescription  -- no info on this one in the data dictionary
		,AUTH_STS_CD           	 AS AuthorizationStatusCode
		,AUTH_STS_DESC         	 AS AuthorizationStatussDescription
		,REFERRAL_IND          	 AS ReferralIndicator
		,AUTH_TYPE_CD          	 AS AuthorizationTypeCode
		,AUTH_TYPE_DESC        	 AS AuthorizationTypeDescription
		,PREAUTH_IND           	 AS PreauthorizationIndicator
		,CONFINEMENT_IND       	 AS ConfinementIndicator
		,DISALLOW_REAS_CD      	 AS DisallowReasonCode
		,DISALLOW_REAS_DESC    	 AS DisallowReasonDescription
		,DENIAL_REAS_CD        	 AS DenialReasonCode
		,DENIAL_REAS_DESC      	 AS DenialReasonDescription
		,ADMIT_TREATMENT_CD    	 AS AdmitTreatmentCode
		,ADMIT_TREATMENT_DESC  	 AS AdmitTreatmentDescription
		,ACCIDENT_IND          	 AS AccidentIndicator	-- bv, only blank and null for values so is this an indicator or a code field
		,INS_AUDIT_KEY         	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY         	 AS UpdateDimAuditKey
	FROM dbo.AUTHORIZATION_DIM

GO

-- BV - reviewed 3/1/2019
--JRH, this is old and replaced by a new model... i think there might be one SSRS report that still uses this. I don't think we shoudlCREATE new views for this
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.GOCREATE VIEW dw.vwFactAuthorization AS

	SELECT 
		 AUTH_ID                  	 AS AuthorizationID -- I assume AuthorizationID but I don't know that it's accurate since teh logical name is "Reference ID", authorization id is correct
		,AUTH_SEQ_NUM             	 AS SequenceNumber
		,REQ_PROV_KEY             	 AS RequestingDimProviderKey
		,SERV_PROV_KEY            	 AS ServiceDimProviderKey
		,INPUT_DT_KEY             	 AS InputDimDateKey
		,STS_DT_KEY               	 AS StatusDimDateKey
		,ADM_RCVD_DT_KEY          	 AS ADM_ReceivedDimDateKey -- not sure what ADM is
		,NEXT_RVIEW_DT_KEY        	 AS NextReviewDimDateKey
		,AUTHZD_BEG_SERV_DT_KEY   	 AS AuthorizedBeginServiceDimDateKey
		,ACTUAL_BEG_SERV_DT_KEY   	 AS ActualBeginServiceDimDateKey
		,EXPCD_END_OF_SERV_DT_KEY 	 AS ExpecteddEndOfServiceDimDateKey
		,ACTUAL_END_OF_SERV_DT_KEY	 AS ActualEndOfServiceDimDateKey
		,AUTH_DENIAL_DT_KEY       	 AS DenialDimDateKey
		,AUTH_PROC_DT_KEY         	 AS SurgeryDimDateKey
		,ACCIDENT_DT_KEY          	 AS AccidentDimDateKey
		,REQSTD_BEG_DTKEY         	 AS RequestedBeginDimDateKey
		,INPUT_USER_KEY           	 AS InputDimUserKey
		,PRIM_RVW_USER_KEY        	 AS PrimaryReviewerDimUserKey
		,RVW_ROUTED_USER_KEY      	 AS ReviewRoutedToDimUserKey
		,LST_STS_USER_KEY         	 AS LastSatusDimUserKey
		,MEM_KEY                  	 AS DimMemberKey
		,GRP_SUBGRP_KEY           	 AS DimGroupSubgroupKey
		,CLASS_KEY                	 AS DimClassKey
		,PLAN_KEY                 	 AS DimPlanKey
		,PROD_KEY                 	 AS DimProductKey
		,FACL_PROV_KEY            	 AS FacilityDimProviderKey
		,ATTNDG_PROV_KEY          	 AS AttendingDimProviderKey
		,COVG_PROV_KEY            	 AS AdmittingDimProviderKey
		,AUTH_KEY                 	 AS DimAuthorizationKey
		,PRIM_DIAG_KEY            	 AS PrimaryDimDiagnosisKey
		,AUTHZD_UNIT_CNT          	 AS AuthorizedUnitCount
		,ACTUAL_UNIT_CNT          	 AS ActualUnitCount
		,REQSTD_UNIT_CNT          	 AS RequestedUnitCount
		,ALLOW_UNIT_CNT           	 AS AllowedUnitCount
		,NEGOITATED_AMT           	 AS NegotiatedAmount
		,NEGOTIATED_PCT           	 AS NegotiatedPercent
		,INS_AUDIT_KEY            	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY            	 AS UpdateDimAuditKey
	FROM dbo.AUTHORIZATION_FACT

GO
*/
-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimBank 
GO 
CREATE VIEW dw.vwDimBank AS

	SELECT 
		 BANK_KEY       	 AS DimBankKey
		,BANK_ID        	 AS BankID
		,BANK_NAME      	 AS BankName
		,BANK_STATE_CD  	 AS BankStateCode
		,BANK_STATE_DESC	 AS BankStateDescription
		,INS_AUDIT_KEY  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY  	 AS UpdateDimAuditKey
	FROM dbo.BANK_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimBatch
GO
CREATE VIEW dw.vwDimBatch AS

	SELECT 
		 BAT_KEY      	 AS DimBatchKey
		,BAT_ID       	 AS BatchID
		,BAT_CREAT_DT 	 AS CreatDate
		,BAT_STS_CD   	 AS BatchStatusCode
		,APPL_ID      	 AS ProductApplicationID
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.BAT_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimBillingEntity
GO 
CREATE VIEW dw.vwDimBillingEntity AS 

	SELECT
		 BILLENT_KEY                 	 AS DimBillingEntityKey
		,BILLENT_ID                  	 AS BillingEntityID
		,BILLENT_SRCKEY              	 AS BillingEntitySourceKey
		,BILL_LVL_CD                 	 AS BillingLevelCode
		,ACCT_NUM_ID                 	 AS AccountNumberID
		,ACCT_NAME                   	 AS AccountName
		,SUB_ID                      	 AS SubscriberID
		,BILLENT_ORIGL_EFF_DT        	 AS OriginalEffectiveDate
		,BILLENT_NAME                	 AS BillingEntityName	--jrh, changing to BillingEntityName	--we have some many Name fields I think we will want to put something on these to clarify
		,BILLENT_ADDR_LN_1           	 AS AddressLine1	--jrh, since there are addresses all over the place should we prefix with BillingEntitity? Same with ohter fields?
		,BILLENT_ADDR_LN_2           	 AS AddressLine2
		,BILLENT_ADDR_LN_3           	 AS AddressLine3
		,BILLENT_ADDR_CITY_NAME      	 AS City
		,BILLENT_ADDR_STATE_CD       	 AS StateCode
		,BILLENT_ADDR_POSTL_CD       	 AS PostalCode
		,BILLENT_CNTY_NAME           	 AS County
		,BILLENT_CNTRY_CD            	 AS CountryCode
		,BILLENT_PH_NUM              	 AS PhoneNumber
		,BILLENT_PH_EXT              	 AS PhoneExtension
		,BILLENT_FAX_NUM             	 AS FaxNumber
		,BILLENT_FAX_EXT             	 AS FaxExtension
		,BILLENT_EMAIL_ADDR          	 AS EmailAddress
		,BILLENT_REC_CNCL_DT         	 AS TermDate
		,BILL_GRP_ID                 	 AS BillingGroupID
		,PRIM_BILL_GRP_ID            	 AS PrimaryBillingGroupID
		,AFA_ID                      	 AS AlternateFundingAgreementID	--jrh, should we use "AFA" instead to be consistent?
		,AFA_PRIM_GRP_ID             	 AS AlternateFundingAgreementPrimaryGroupID	--jrh, should we use "AFA" instead to be consistent?
		,AFA_GRP_NAME                	 AS AlternateFundingAgreementGroupName	--jrh, should we use "AFA" instead to be consistent?
		,NET_DUE_AMT                 	 AS NetDueAmount
		,NET_ALLCTN_SUSP_AMT         	 AS NetAllocationSuspenseAmount
		,LST_ACTV_BILL_DUE_DT        	 AS LastActiveBillDueDate
		,LST_ACTV_BILL_END_DT        	 AS LastActiveBillEndDate
		,LST_APRVD_BILL_DUE_DT       	 AS LastApprovedBillDueDate
		,LST_PMT_RCVD_BILL_DUE_DT    	 AS LastPaymentReceivedBillDueDate
		,LST_BILL_PD_IN_TLRNCE_DUE_DT	 AS LastBillPaidInToleranceDueDate
		,LST_RECOND_BILL_DUE_DT      	 AS LastReconciledBillDueDate
		,LST_BILL_CREAT_DT           	 AS LastBillCreatedDate
		,BILL_BAT_STS_CD             	 AS BillingBatchStatusCode
		,LST_MANL_ALLCTN_USED_DUE_DT 	 AS LastBillWithManualAllocationUsedDueDate
		,BILL_PROCG_STS_CD           	 AS BillingProcessStatusCode
		,SUSPND_BILL_IND             	 AS SuspendBillingCode	-- not an indicator.  Looks like a code
		,LST_ARCHV_DT                	 AS LastArchiveDate
		,PREM_RECONTN_APLS_IND       	 AS DoesPremiumReconciliationApply
		,ELIG_THRU_DT_UPD_FLD_CD     	 AS EligibilityThroughDateUpdatedCode	--jrh, Through or Thru... ?? :)
		,TLRNCE_DTRMN_MTHD_CD        	 AS RemittanceToleranceMethodCode
		,RMITC_TLRNCE_AMT            	 AS RemittanceToleranceAmount
		,RMITC_TLRNCE_PCT            	 AS RemittanceTolerancePercentage
		,GRP_SUBGRP_KEY              	 AS DimGroupSubgroupKey
		,CLIENT_ID                   	 AS ClientID
		,CLIENT_NAME                 	 AS ClientName
		,INS_AUDIT_KEY               	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY               	 AS UpdateDimAuditKey
	FROM dbo.BILLENT_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimBilling
GO
CREATE VIEW dw.vwDimBilling AS

	SELECT 
		 BILL_KEY            	 AS DimBillingKey
		,INV_PMT_STS_CD      	 AS PaymentStatusCode
		,INV_PMT_STS_DESC    	 AS PaymentStatusDescription
		,SPCL_BILL_IND       	 AS BillingTypeCode	--jrh, per DW this is the Type of Bill... changing as thus
		,SPCL_BILL_DESC      	 AS BillingTypeDescription	--jrh, per DW this is the Type of Bill... changing as thus
		,BILL_COMPNT_CD      	 AS ComponentCode
		,RECOND_BILL_STS_CD  	 AS BillStatusCode	--jrh, getting rid of "Reconciled"
		,RECOND_BILL_STS_DESC	 AS BillStatusDescription	--jrh, getting rid of "Reconciled"
		,BILL_CONTR_SRC_CD   	 AS BillComponentSourceCode
		,BILL_CONTR_SRC_DESC 	 AS BillComponentSourceDescription
		,PREM_TYPE_CD        	 AS PremiumTypeCode
		,PREM_TYPE_DESC      	 AS PremiumTypeDescription
		,DISP_CD             	 AS DispositionCode
		,DISP_DESC           	 AS DispositionDescription
		,SOURCE_CD           	 AS BillSourceCode	--jrh, should we add a prefix to these... SourceCd and SourceDESC are pretty common
		,SOURCE_DESC         	 AS BillSourceDescription	--jrh, should we add a prefix to these... SourceCd and SourceDESC are pretty common
		,SUBSB_DISP_CD       	 AS SubscriberLevelDispositionCode
		,SUBSB_DISP_DESC     	 AS SubscriberLevelDispositionDescription
		,COMM_INCLD_IND      	 AS IncludedInCommissionProcessingFlag
		,DATA_SOURCE_CD      	 AS DataSourceCode	--jrh, indicates where we derived this from... Maybe DataSource is always used when we want to reference where we pull this from (as opposed to say, the source of where the bill was generated from)
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.BILLING_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactBilling
GO 
CREATE VIEW dw.vwFactBilling AS

	SELECT
		 BILLENT_KEY          	 AS DimBillingEntityKey
		,BILL_COMPNT_SRCKEY   	 AS BillingComponentSourceKey
		,COV_DUE_DT_KEY       	 AS DueDimDateKey
		,BILL_CREAT_DTM       	 AS BillCreateDateTime
		,PLAN_KEY             	 AS DimPlanKey
		,PROD_KEY             	 AS DimProductKey
		,BILL_KEY             	 AS DimBillingKey
		,SUB_KEY              	 AS SubscriberDimMemberKey
		,BILL_FEE_DISC_SRCKEY 	 AS FeeDiscountSourceKey
		,INV_DT_KEY           	 AS InvoiceDimDateKey
		,COV_END_DT_KEY       	 AS BillingPeriodEndDimDateKey
		,BILL_CREAT_DT_KEY    	 AS BillCreateDimDateKey
		,RECOND_DT_KEY        	 AS ReconciliationDimDateKey
		,DLQ_DT_KEY           	 AS DelinquencyDimDateKey
		,SUBSB_COV_DUE_DT_KEY 	 AS SubscriberCoverageDueDimDateKey
		,MEM_KEY              	 AS DimMemberKey
		,GRP_SUBGRP_KEY       	 AS DimGroupSubgroupKey
		,INV_CREATE_DT_KEY    	 AS InvoiceCreateDimDateKey
		,CLASS_KEY            	 AS DimClassKey
		,LOB_KEY              	 AS DimLineOfBusinessKey
		,LST_INV_ID           	 AS LastInvoiceID
		,BILLD_AMT            	 AS BilledAmount
		,RCVD_AMT             	 AS ReceivedAmount
		,BILLENT_ID           	 AS BillingEntityID
		,TOT_PREM_AMT         	 AS TotalPremiumAmount
		,BILL_COMPNT_BILLD_AMT	 AS BillingComponentBilledAmount
		,SUB_CNT              	 AS SubscriberLivesCount
		,DPNDT_CNT            	 AS DependentLivesCount
		,PREV_NET_DUE_AMT     	 AS PreviousNetDueAmount
		,TOT_DUE_AMT          	 AS TotalDueAmount
		,SUB_PREM_AMT         	 AS SubscriberPremiumAmount
		,DPNDT_PREM_AMT       	 AS DependentPremiumAmount
		,DISC_AMT             	 AS DiscountAmount
		,FEE_AMT              	 AS FeeAmount
		,FUNDG_FROM_DT        	 AS FundingFromDate
		,FUNDG_THRU_DT        	 AS FundingThroughDate
		,SUBSB_SUB_PREM_AMT   	 AS SubSubscriberPremiumAmount	--??
		,SUBSB_DPNDT_PREM_AMT 	 AS SubDependentPremiumAmount	--??
		,DETAIL_LVL_CD        	 AS DetailLevelCode
		,NUM_DAYS_BILLD       	 AS NumberOfDaysBilled
		,FEE_DISC_CD          	 AS FeeDiscountCode
		,USER_KEY             	 AS DimUserKey
		,BLSB_GRP_SUBGRP_KEY  	 AS BLSB_DimGroupSubgroupKey
		,NEW_INV_DT_KEY       	 AS NewInvoiceDimDateKey -- Inv = Invoice ?  Nothing in documentation
		,MEDICAID_KEY         	 AS DimMedicaidKey
		,INS_AUDIT_KEY        	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY        	 AS UpdateDimAuditKey
	FROM dbo.BILLING_FACT

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimBillingGroup 
GO
CREATE VIEW dw.vwDimBillingGroup AS

	SELECT 
		 BILLING_GRP_KEY      	 AS DimBillingGroupKey
		,BILL_GRP_SRCKEY      	 AS BillingGroupSourceKey
		,BILL_GRP_ID          	 AS BillingGroupID
		,BILL_GRP_NAME        	 AS BillingGroupName	--jrh, changed to BillingGroupName (from just Name)
		,CLIENT_ID            	 AS ClientID
		,CLIENT_NAME          	 AS ClientName
		,ADDR_LN_1            	 AS AddressLine1
		,ADDR_LN_2            	 AS AddressLine2
		,ADDR_LN_3            	 AS AddressLine3
		,CITY_NAME            	 AS CityName
		,STATE_CD             	 AS StateCode
		,POSTAL_CD            	 AS PostalCode
		,COUNTY_NAME          	 AS CountyName
		,COUNTRY_CD           	 AS CountryCode
		,PHONE_NUM            	 AS PhoneNumber
		,PHONE_EXT            	 AS PhoneExtension
		,FAX_NUM              	 AS FaxNumber
		,FAX_EXT              	 AS FaxExtension
		,EMAIL_ADDR           	 AS EmailAddress
		,BILL_GRP_TYPE_CD     	 AS TypeCode	
		,BILL_GRP_TYPE_DESC   	 AS TypeDescription
		--,BILL_GRP_STS_CD      	 AS StatusCode	--blank on all value...GOing to leave out
		--,BILL_GRP_STS_DESC    	 AS StatusDESC	--blank on all value...GOing to leave out
		,BILL_GRP_EFF_DT      	 AS OriginalEffectiveDate
		,BILL_GRP_TERM_DT     	 AS TermDate
		,TERM_REAS_CD         	 AS TermReasonCode
		,TERM_REAS_DESC       	 AS TermReasonDescription
		,BILL_GRP_RNSTMT_DT   	 AS ReinstatementDate
		,BILL_GRP_CONV_DT     	 AS ConversionDate
		,LIMIT_ADJ_MONTH      	 AS LimitAdjustmentMonths
		,BILL_GRP_LANG_CD     	 AS LanguageCode
		,BILL_GRP_LANG_DESC   	 AS LanguageDescription
		,EXT_ADDR_IND         	 AS ExternalAddressIndicator
		,MEDICARE_CONTRACT_IND	 AS MedicareContractIndicator
		,BILL_GRP_EIN         	 AS EmployerIdentificationNumber
		,ERISA_PLAN_YR        	 AS ERISA_PlanYear
		,SPLIT_BILL_IND       	 AS DoesExpandedSplitBillinApply
		,INS_AUDIT_KEY        	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY        	 AS UpdateDimAuditKey
	FROM dbo.BILLING_GRP_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactBillingMember
GO 
CREATE VIEW dw.vwFactBillingMember AS

	SELECT 
		 BILLENT_KEY                	 AS DimBillingEntityKey
		,PLAN_KEY                   	 AS DimPlanKey
		,PROD_KEY                   	 AS DimProductKey
		,CLASS_KEY                  	 AS DimClassKey
		,GRP_SUBGRP_KEY             	 AS DimGroupSubgroupKey
		,SUBSB_COV_DUE_DT_YEAR_MONTH	 AS SubscriberCoverageDueDateYearMonth
		,SUBSB_COV_DUE_DT_KEY       	 AS SubscriberCoverageDueDimDateKey
		,SUB_KEY                    	 AS SubscriberDimMemberKey
		,MEM_KEY                    	 AS DimMemberKey
		,PREM_AMT                   	 AS PremiumAmount
		,INS_AUDIT_KEY              	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY              	 AS UpdateDimAuditKey
	FROM dbo.BILLING_MEMBER_FACT

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimBusinessSegmentDetail
GO 
CREATE VIEW dw.vwDimBusinessSegmentDetail AS

	SELECT 
		 BUS_SEG_KEY  	 AS DimBusinessSegmentDetailKey
		,GRP_ID       	 AS GroupID
		,MCARE_CONT   	 AS MedicareContract
		,PROD_CAT_CD  	 AS ProductCategoryCode
		,YEAR_MONTH   	 AS YearMonth
		,EFF_DT       	 AS EffectiveDate
		,TERM_DT      	 AS TermDate
		,BUS_SEG_1    	 AS BusinessSegment1
		,BUS_SEG_2    	 AS BusinessSegment2
		,BUS_SEG_3    	 AS BusinessSegment3
		,BUS_SEG_4    	 AS BusinessSegment4
		,BUS_SEG_5    	 AS BusinessSegment5
		,SUBGRP_ID    	 AS SubgroupID
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.BUS_SEG_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimBusinessSegment
GO
CREATE VIEW dw.vwDimBusinessSegment AS	--jrh, you have a better name than "short" for this... i admit "short" is stupid but I couldn't come up with something else

	SELECT 
		 BUS_SEG_SHORT_KEY	 AS DimBusinessSegmentKey
		,BUS_SEG_1        	 AS BusinessSegment1
		,BUS_SEG_2        	 AS BusinessSegment2
		,BUS_SEG_3        	 AS BusinessSegment3
		,BUS_SEG_4        	 AS BusinessSegment4
		,BUS_SEG_5        	 AS BusinessSegment5
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.BUS_SEG_SHORT_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimCapitation 
GO 
CREATE VIEW dw.vwDimCapitation AS

	SELECT 
		 CAP_KEY              	 AS DimCapitationKey
		,PMT_METH_CODE        	 AS PaymentMethodCode
		,PMT_METH_DESC        	 AS PaymentMethodDescription
		,CAP_TYPE_CODE        	 AS CapitationTypeCode
		,CAP_TYPE_DESC        	 AS CapitationTypeDescription
		,RETRO_CODE           	 AS CapitationPeriodCode
		,RETRO_DESC           	 AS CapitationPeriodDescription
		,CAP_MODIFIER_CODE    	 AS CapitationModifierCode
		,CAP_MODIFIER_DESC    	 AS CapitationModifierDescription
		,CAP_MEM_REL_CODE     	 AS CapitationMemberRelationshipCode -- no idea
		,CAP_MEM_REL_DESC     	 AS CapitationMemberRelationshipDescription -- no idea
		,FUND_RATE_IND        	 AS RateTypeCode	-- bv, not an indicator as it is not a simple Y/N/U
		,FUND_ID              	 AS FundID -- not in data dictionary
		,FUND_DESC            	 AS FundDescription
		,SCHEDULE_ID          	 AS ScheduleID -- not in data dictionary
		,SCHEDULE_DESC        	 AS ScheduleDescription -- not in data dictionary
		,SCHEDULE_FUND_DESC   	 AS ScheduleFundDescription -- not in data dictionary
		,RPC_INCLUDE_CODE     	 AS RPC_IncludeCode -- not in data dictionary
		,RPC_INCLUDE_DESC     	 AS RPC_IncludeDescription -- not in data dictionary
		,RPC_RPT_CATEGORY_CODE	 AS RPC_ReportCategoryCode -- not in data dictionary	--jrh, not sure what RPC is... might beGOod to dbl check
		,RPC_RPT_CATEGORY_DESC	 AS RPC_ReportCategoryDescription -- not in data dictionary
		,INS_AUDIT_KEY        	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY        	 AS UpdateDimAuditKey
	FROM dbo.CAPITATION_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactCapitation 
GO 
CREATE VIEW dw.vwFactCapitation AS

	SELECT 
		 MEM_KEY                        	 AS DimMemberKey
		,CLAIM_KEY                      	 AS DimClaimKey
		,CLAIM_ID                       	 AS ClaimID
		,CLAIM_NUM                      	 AS ClaimLineNumber
		,FUND_ID                        	 AS FundID
		,CAP_PROV_KEY                   	 AS CapitatedDimProviderKey
		,COV_FR_DT_KEY                  	 AS CoverageFromDateKey -- not in data dictionary
		,CAP_PMT_DT_KEY                 	 AS PaymentDimDateKey
		,MDTL_EARNED_DT_KEY             	 AS EarnedDimDateKey
		,RUN_DATE_KEY                   	 AS LastBatchRunDimDateKey
		,CRPL_POOL_ID                   	 AS PoolID
		,CRME_SEQ_NO                    	 AS SequenceNumber
		,CRBD_BAT_ID                    	 AS BatchID
		,CAP_CHECK_KEY                  	 AS DimCheckKey
		,COV_TO_DT_KEY                  	 AS CoverageToDimDateKey
		,MEM_EFF_DT_KEY                 	 AS MemberEligibilityEffectiveDimDateKey
		,MEM_TERM_DT_KEY                	 AS MemberEligibilityTermDimDateKey
		,CAP_KEY                        	 AS DimCapitationKey
		,GRP_SUBGRP_KEY                 	 AS DimGroupSubgroupKey
		,SUB_KEY                        	 AS SubscriberDimMemberKey
		,PLAN_KEY                       	 AS DimPlanKey
		,PROD_KEY                       	 AS DimProductKey
		,LOB_KEY                        	 AS DimLineOfBusinessKey
		,PROV_KEY                       	 AS PayeeDimProviderKey
		,PCP_PROV_KEY                   	 AS PCP_DimProviderKey
		,CAP_AMT                        	 AS CalculatedFundAmount
		,SCHEDULE_ID                    	 AS ScheduleID
		,FUND_RATE                      	 AS FundRate
		,FUND_PCT                       	 AS AdminFundFeePercentage
		,MEMBER_MONTHS                  	 AS MemberMonths
		,CAP_WITHHOLD_AMT               	 AS CapitationWithholdAmount
		,CAP_MINUS_WITHHOLD_AMT         	 AS CapitationMinusWithholdAmount
		,MEDICAID_KEY                   	 AS DimMedicaidKey
		,CAP_HOLDBACK_AMT               	 AS CapitationHoldbackAmount
		,CAP_MINUS_HOLDBACK_AMT         	 AS CapitationMinusHoldbackAmount
		,CAP_MINUS_WITHHOLD_HOLDBACK_AMT	 AS CapitationMinusWithholdAndHoldbackAmount
		,INS_AUDIT_KEY                  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY                  	 AS UpdateDimAuditKey
	FROM dbo.CAPITATION_FACT

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimCase 
GO 
CREATE VIEW dw.vwDimCase AS

	SELECT 
		 CASE_KEY      			AS DimCaseKey
		,CUR_STS_CD    			AS CaseStatusCode	--jrh, removing current since this is implied by a type 1 SCD
		,CUR_STS_DESC  			AS CaseStatusDescription
		,CASE_TYPE_CD  			AS CaseTypeCode
		,CASE_TYPE_DESC			AS CaseTypeDescription
		,ORIGINATED_FROM_CD		AS OriginatedFromCode
		,ORIGINATED_FROM_DESC	AS OriginatedFromDescription
		,COMPLEXITY_LVL_CD		AS ComplexityLevelCode
		,COMPLEXITY_LVL_DESC	AS ComplexityLevelDescription
		,COST_TYPE_CD  			AS CostTypeCode
		,COST_TYPE_DESC			AS CostTypeDescription
		,INS_AUDIT_KEY 			AS InsertDimAuditKey
		,UPD_AUDIT_KEY 			AS UpdateDimAuditKey
	FROM dbo.CASE_DIM

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactCase
GO 
CREATE VIEW dw.vwFactCase AS 

	SELECT 
		 CASE_MGT_ID       	 AS CaseManagementID
		,COST_SEQ_NUM      	 AS CostSequenceNumber
		,MEM_KEY           	 AS DimMemberKey
		,SUB_KEY           	 AS SubscriberDimMemberKey	--jrh, this actually points to 
		,GRP_SUBGRP_KEY    	 AS DimGroupSubgroupKey
		,DIAG_KEY          	 AS PrimaryDimDiagnosisKey
		,PROC_KEY          	 AS DimProcedureKey
		,CASE_BEGIN_DT_KEY 	 AS CaseBeginDimDateKey
		,CASE_END_DT_KEY   	 AS CaseEndDimDateKey
		,CASE_PRIM_PROV_KEY	 AS PrimaryDimProviderKey
		,CASE_KEY          	 AS DimCaseKey
		,COST_FROM_DT_KEY  	 AS CostFromDimDateKey
		,COST_TO_DT_KEY    	 AS CostToDimDateKey
		,PROJ_COST_AMT     	 AS ProjectedCostAmount
		,ACTUAL_COST_AMT   	 AS ActualCostAmount
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.CASE_FACT

GO

-- BV - reviewed 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimCheck 
GO
CREATE VIEW dw.vwDimCheck AS

	SELECT 
		 CHECK_KEY          	 AS DimCheckKey
		,CHK_NUM            	 AS CheckNumber
		,CHK_SEQ_NUM        	 AS CheckSequenceNumber
		,CHK_REF_ID         	 AS PaymentReferenceID
		,CHK_CUR_STS_CD     	 AS CheckStatusCode	--jrh, remove "current" SCD type 1 implies it is current
		,CHK_CUR_STS_DESC   	 AS CheckStatusDescription	--jrh, remove "current" SCD type 1 implies it is current
		,CHK_TYPE_CD        	 AS TypeCode
		,CHK_TYPE_DESC      	 AS TypeDescription
		,BAT_PRINT_TYPE_CD  	 AS BatchPrintTypeCode
		,BAT_PRINT_TYPE_DESC	 AS BatchPrintTypeDescription
		,PAYEE_TYPE_CD      	 AS PayeeTypeCode
		,PAYEE_TYPE_DESC    	 AS PayeeTypeDescription
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.CHECK_DIM

GO

-- BV - 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactCheck 
GO 
CREATE VIEW dw.vwFactCheck AS

	SELECT 
		 CHECK_KEY         	 AS DimCheckKey
		,SYS_SEQ_NUM       	 AS SystemSequenceNumber
		,CLAIM_KEY         	 AS DimClaimKey
		,LOB_KEY           	 AS DimLineOfBusinessKey
		,PAYEE_PROV_KEY    	 AS PayeeDimProviderKey
		,SVC_PROV_KEY      	 AS ServiceDimProviderKey
		,PAYEE_KEY         	 AS DimPayeeKey
		,MEM_KEY           	 AS DimMemberKey
		,SUB_KEY           	 AS SubscriberDimMemberKey
		,CHK_CASHED_DT_KEY 	 AS CheckCashedDimDateKey
		,CHK_CUR_STS_DT_KEY	 AS CheckCurrentStatusDimDateKey
		,CHK_PRINTED_DT_KEY	 AS CheckPrintedDimDateKey
		,CHK_REISSUE_DT_KEY	 AS CheckReissuedDimDateKey
		,CLM_CHK_PAY_DT_KEY	 AS ClaimPaymentBatchDimDateKey
		,CLM_CHK_PAYEE_CD  	 AS ClaimPayeeTypeCode
		,CHK_PYMT_OVRD_IND 	 AS PaymentOverrideCode
		,CLM_INTRST_AMT    	 AS ClaimInterestPaymentAmount
		,CLM_PRMPT_PMT_AMT 	 AS ClaimPromptPaymentAmount
		,NET_CLM_CHK_AMT   	 AS NetClaimPayableAmount
		,ORIGL_CLM_CHK_AMT 	 AS OriginalCheckAmount
		,STMT_CHK_AMT      	 AS StatementCheckAmount
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.CHECK_FACT

GO

-- reviewed - BV - 3/1/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwBridgeClaimDiagnosis 
GO 
CREATE VIEW dw.vwBridgeClaimDiagnosis AS

	SELECT 
		 CLAIM_ID            	 AS ClaimID
		,CLAIM_DIAG_TYPE_CD  	 AS ClaimDiagnosisTypeCode
		,CLAIM_DIAG_TYPE_DESC	 AS ClaimDiagnosisTypeDescription
		,DIAG_CD             	 AS DiagnosisCode
		,DIAG_KEY            	 AS DimDiagnosisKey
		,DIAG_POA_IND        	 AS DiagnosisPresentOnAdmissionCode
		,WEIGHT_FACTOR       	 AS WeightFactor
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.CLAIM_DIAGNOSIS_BRIDGE

GO

-- not sure how to name this one
--jrh, ignore for now... this was something Milob put together for Cube support... we agreed that these intermediate bridge tables can be just considered Dims so maybe someting like DimClaimDiagnosisBridge... TBD
/*
DROP VIEW IF EXISTS dw.vwDimIntermediateClaimDiagnosisBridgeGOCREATE VIEW dw.vwDimIntermediateClaimDiagnosisBridge AS

	SELECT CLAIM_ID	 AS ClaimID
	FROM dbo.CLAIM_DIAGNOSIS_BRIDGE_INTERMEDIATE_DIM

GO
*/
-- BV - 3/4/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimClaim 
GO 

CREATE VIEW dw.vwDimClaim AS

	SELECT 
		 CLAIM_KEY            	 AS DimClaimKey
		,CLAIM_ID             	 AS ClaimID
		,CLAIM_TYPE_CD        	 AS ClaimTypeCode
		,CLAIM_TYPE_DESC      	 AS ClaimTypeDescription
		,SUBTYPE_CD           	 AS SubtypeCode
		,SUBTYPE_DESC         	 AS SubtypeDescription
		,STS_CD               	 AS ClaimStatusCode
		,STS_DESC             	 AS ClaimStatusDescription
		,STS_RSN_CD           	 AS PendedClaimStatusReasonCode
		,STS_RSN_DESC         	 AS PendedClaimStatusReasonDescription
		,IN_OUT_NTWK_CD       	 AS InOrOutOfNetworkCode
		,INPUT_MTHD_CD        	 AS InputMethodCode
		,INPUT_MTHD_DESC      	 AS InputMethodDescription
		,EXPLAN_CD            	 AS EOB_ExplanationCode
		,EXPLAN_DESC          	 AS EOB_ExplanationDescription
		,INDIVIDUAL_AUDIT_IND 	 AS ClaimAuditedFlag
		,AGREEMENT_SOURCE_CD  	 AS AgreementSourceCode
		,AGREEMENT_SOURCE_DESC	 AS AgreementSourceDescription
		,COB_TYPE_CD          	 AS COB_TypeCode
		,COB_TYPE_DESC        	 AS COB_TypeDescription
		,NETWORK_PROV_PFX     	 AS NetworkProviderRelationshipPrefix
		,AUTO_ADJUDICATION_IND	 AS AutoAdjudicatedFlag
		,PYMT_OVERRIDE_IND    	 AS PaymentOverrideIndicator
		,SUBMISSION_TYPE      	 AS SubmissionType
		,NUM_TOUCHES          	 AS NumberOfTouches
		,TOUCHES_RANGE        	 AS NumberOfTouchesRange
		,STS_GRP              	 AS ClaimStatusGroup
		,SOURCE_CD            	 AS DataSourceCode
		,SOURCE_DESC          	 AS DataSourceDescription
		,SOURCE_GRP           	 AS DataSourceGroup
		,REVERSAL_IND         	 AS ReversalFlag
		,INS_AUDIT_KEY        	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY        	 AS UpdateDimAuditKey
	FROM dbo.CLAIM_DIM

GO

-- BV - 3/4/2019
-- JRH - reviewed 3/18/2019
--jrh, commented out all the "adjusted" amounts\measures - they are duplicative of the regular amounts since we did the claims adjustment project (addition of reversals)
--jrh, changed to vwFactClaimLine (since it is at line level)
DROP VIEW IF EXISTS dw.vwFactClaimLine
GO
CREATE VIEW dw.vwFactClaimLine AS

	SELECT 
		 CLAIM_ID       				AS ClaimID
		,CLAIM_NUM     					AS ClaimLineNumber
		,MEM_KEY       					AS DimMemberKey
		,SUB_KEY       					AS SubcriberDimMemberKey
		,GRP_SUBGRP_KEY					AS DimGroupSubgroupKey
		,PROD_KEY      					AS DimProductKey
		,DIAG_KEY      					AS DimDiagnosisKey
		,PROC_KEY      					AS DimProcedureKey
		,SERV_FROM_DT_KEY				AS ServiceFromDimDateKey
		,SERV_TO_DT_KEY					AS ServiceToDimDateKey
		,PD_DT_KEY     					AS PaidDimDateKey
		,LO_SERV_DT_KEY					AS EarliestServiceFromDimDateKey
		,HI_SERV_DT_KEY					AS LatestServiceDimDateKey
		,RCVD_DT_KEY   					AS ReceivedDimDateKey
		,LST_ACTN_DT_KEY				AS LastActionDimDateKey
		,INPUT_DT_KEY  					AS InputDimDateKey
		,STS_DT_KEY    					AS StatusUpdatedDimDateKey
		,CLEAN_CLAIM_DT_KEY				AS CleanClaimDimDateKey
		,ADJST_DT_KEY  					AS OverrideDimDateKey
		,FST_01_STS_DT_KEY				AS First01StatusDimDateKey
		,LATST_WORKFLOW_DT_KEY			AS LatestWorkflowDimDateKey
		,ACCIDENT_DT_KEY				AS AccidentDimDateKey
		,PROCESSED_DT_KEY				AS ProcessedDimDateKey
		,CLAIM_KEY     					AS DimClaimKey					
		,PAYEE_PROV_KEY					AS PayeeDimProviderKey
		,SERV_PROV_KEY 					AS ServiceDimProviderKey
		,PCP_PROV_KEY  					AS PrimaryCareDimProviderKey
		,REF_PROV_KEY  					AS DimReferringDimProviderKey
		,SERV_KEY      					AS DimServiceKey
		,PLAN_KEY      					AS DimPlanKey
		,HOSPITAL_KEY  					AS DimHospitalKey
		,CLASS_KEY     					AS DimClassKey
		,REV_KEY       					AS DimRevenueKey
		,LOB_KEY       					AS DimLineOfBusinessKey
		,CLAIM_IND_KEY 					AS DimClaimIndicatorKey
		,CLAIM_LINE_KEY					AS DimClaimLineKey
		,DRUG_KEY      					AS DimDrugKey
		,DRG_KEY       					AS DRG_Key
		,TRADG_PARTNR_KEY				AS DimTradingPartnerKey
		,USER_KEY      					AS DimUserKey
		,PRICING_KEY   					AS DimPricingKey
		,SRVC_CAT_KEY  					AS DimServiceCategoryKey
		,CLAIM_CNT     					AS ClaimCount
		,HDR_IND       					AS ClaimHeaderRowFlag
		,PAT_PD_AMT    					AS PatientPaidAmount
		,PROV_PD_AMT   					AS PaidToProviderAmount
		,CORRECTED_CLAIM_ID				AS AdjustedToClaimID
		,ADJSTD_CLAIM_ID				AS AdjustedFromClaimID
		,CREATED_FROM_CLAIM_ID			AS CreatedFromClaimID
		,DED_AMT       					AS DeductibleAmount
		,PROV_NTWK_ID  					AS ProviderNetworkID
		,MICRFLM_ID    					AS MicrofilmID
		,CLAIM_PD_AMT  					AS PaidAmount
		,CLAIM_COPAY_AMT				AS CopayAmount
		,CLAIM_COIN_AMT					AS CoinsuranceAmount
		,CLAIM_CHRGD_AMT				AS ChargedAmount
		,HDR_COB_AMT   					AS HeaderCOBPaidAmount
		--jrh, not used yet... removing from view
		--,HDR_LOS_DAYS_NUM				AS HeaderLosDaysNum -- no idea
		,HDR_TOT_CHRGD_AMT				AS HeaderTotalChargedAmount
		,HDR_TOT_PAYBL_AMT				AS HeaderTotalPayableAmount
		,CLAIM_BAT_ID  					AS ClaimBatchID
		,COB_AMT       					AS COB_PaidAmount
		,CNSDR_CHRG_AMT					AS ConsiderChargedAmount -- no idea
		,DISC_AMT      					AS DiscountAmount
		,RSK_WTHD_AMT  					AS RiskWithholdAmount
		,SPLS_DISC_AMT 					AS SupplementalDiscountAmount -- no idea
		,PROV_ADDR_TYPE_CD				AS ProviderAddressTypeCode
		,PAT_ACCT_NUM  					AS ProvidersPatientAccountNumber
		,OTH_INS_PD_AMT					AS PrimaryInsurerPaidAmount
		,ALWD_UNITS_OF_SERV_NUM			AS AllowedUnitsOfService
		,UNITS_OF_SERV_NUM				AS UnitsOfService
		,CLAIM_DSALWD_AMT				AS ClaimDisallowedAmount
		,CLAIM_ALWD_AMT					AS AllowedAmount
		,RISK_POOL_ID  					AS RiskPoolID
		,EDI_REF_NUM   					AS ExternalClaimReferenceID
		,EOB_OTH_ADDR_COUNT				AS OtherEOB_AddressCount
		,ADMIN_FEE_AMT 					AS AdminFeeAmount
		,ADJ_PD_DT_KEY 					AS AdjustedPaidDimDateKey -- nothing in data dictionary, jrh -- ?? not sure what this is... something funky if i recall
		--,ADJ_CLAIM_ALWD_AMT			AS AdjustedClaimAllowedAmount
		--,ADJ_CLAIM_CHRGD_AMT			AS AdjustedClaimChargedAmount
		--,ADJ_CLAIM_COIN_AMT			AS AdjustedClaimCoinsuranceAmount
		--,ADJ_CLAIM_COPAY_AMT			AS AdjustedClaimCopayAmount
		--,ADJ_CLAIM_DSALWD_AMT			AS AdjustedClaimDisallowedAmount
		--,ADJ_CLAIM_PD_AMT				AS AdjustedClaimPaidAmount
		--,ADJ_CNSDR_CHRG_AMT			AS AdjConsideredChargeAmount
		--,ADJ_DED_AMT   				AS AdjustedDeductibleAmount
		--,ADJ_DISC_AMT  				AS AdjustedDiscountAmount
		--,ADJ_PAT_PD_AMT				AS AdjustedPatienPaidAmount
		--,ADJ_PROV_PD_AMT				AS AdjustedProviderPaidAmount
		--,ADJ_RSK_WTHD_AMT				AS AdjustedRiskWithholdAmount
		--,ADJ_UNITS_OF_SERV_NUM		AS AdjustedUnitsOfServiceNumber
		--,ADJ_ALWD_UNITS_OF_SERV_NUM	AS AdjustedAllowedUnitsOfServiceNumber
		,PAT_TOT_LIAB_AMT				AS PatientLiabilityAmount
		,PAT_LIAB_DSALWD_AMT			AS PatientLiabilityDisallowedAmount
		--,ADJ_PAT_TOT_LIAB_AMT			AS AdjustedTotalPatientLiabilityAmount
		--,ADJ_PAT_LIAB_DSALWD_AMT		AS AdjustedPatientLiabilityDisallowedAmount
		,RXCLAIMLINE_KEY				AS DimRxClaimLineKey
		,ORIG_CLAIM_PD_AMT				AS OriginalClaimPaidAmount
		--,ADJ_ORIG_CLAIM_PD_AMT		AS AdjustedOriginalClaimPaidAmount
		--,ADJ_COB_AMT   				AS AdjustedCOB_Amount
		,ORIG_SRVC_CAT_KEY				AS OriginalDimServiceCategoryKey
		,COB_CHG_AMT   					AS COB_ChargedAmount
		--,ADJ_COB_CHG_AMT				AS AdjustedCOB_ChargedAmount
		,ORIG_RSK_WTHD_AMT				AS OriginalRiskWithholddAmount
		--,ADJ_ORIG_RSK_WTHD_AMT		AS AdjustedOriginalRiskWithholdAmount
		,BUS_SEG_KEY   					AS DimBusinessSegmentDetailKey
		,MEDICAID_KEY  					AS DimMedicaidKey
		,CLAIM_FACT_KEY					AS FactClaimKey
		,PRIOR_AUTH_NUMBER				AS PriorAuthorizationNumber
		,REFERRAL_NUMBER				AS ReferralNumber
		,NTWK_AGRMNT_KEY				AS DimNetworkAgreementKey
		,ADJUSTD_CLAIM_PD_DT_KEY		AS AdjustedFromPaidDimDateKey
		,ROOT_CLAIM_ID 					AS RootClaimID
		,INS_AUDIT_KEY 					AS InsertDimAuditKey
		,UPD_AUDIT_KEY 					AS UpdateDimAuditKey
	FROM dbo.CLAIM_FACT

GO

-- BV - 3/5/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimClaimIndicator
GO 
CREATE VIEW dw.vwDimClaimIndicator AS

	SELECT
		 CLAIM_IND_KEY       	 AS DimClaimIndicatorKey
		,CLAIM_PAYEE_CD      	 AS ClaimPayeeCode
		,PD_BY_DRG_IND       	 AS DRG_PricingAppliedFlag
		,PREPRC_CD           	 AS ProcessTypeCode
		,CAP_CD              	 AS CapitatedCode
		,MCARE_PRIM_IND      	 AS MedicarePrimaryIndicator
		,AFA_IND             	 AS AFA_Indicator
		,OTH_PARTY_LIAB_IND  	 AS HasOtherPartyLiability
		,CLINEDIT_CD         	 AS ClineditCode
		,CLAIM_ERRS_IND      	 AS HasErrors
		,EVER_IN_WORKFLOW_IND	 AS WasEverProcessedInWorkflow
		,CARE_MGD            	 AS CareManaged
		,ACCIDENT_IND        	 AS AccidentCode
		,CLAIM_HDR_DENY_IND  	 AS ClaimDeniedAtHeaderLevelFlag
		,CLAIM_LINE_DENY_IND 	 AS ClaimLineDeniedFlag
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.CLAIM_IND_DIM

GO

-- BV - 3/5/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimClaimLine
GO 
CREATE VIEW dw.vwDimClaimLine AS

	SELECT 
		 CLAIM_LINE_KEY      	 AS DimClaimLineKey
		,CLAIM_LINE_TYPE_CD  	 AS ClaimLineTypeCode
		,CLAIM_LINE_TYPE_DESC	 AS ClaimLineTypeDescription
		,POS_CD              	 AS PlaceOfServiceCode
		,POS_DESC            	 AS PlaceOfServiceDescription
		--jrh, Room Code and Description are never populated, commenting out
		--,ROOM_CD             	 AS RoomCode
		--,ROOM_DESC           	 AS RoomDescription
		,EXPLANATION_CD      	 AS ExplanationCode
		,EXPLANATION_DESC    	 AS ExplanationDescription
		,DISALLOW_CD         	 AS DisallowExplanationCode
		,DISALLOW_DESC       	 AS DisallowExplanationDescription
		,CAP_LINE_ITEM_CD    	 AS CapitatedLineItemCode
		,CAP_LINE_ITEM_DESC  	 AS CapitatedLineItemDescription
		,PRICING_CD          	 AS PricingCode
		,PRICING_DESC        	 AS PricingDescription
		,ACCT_CAT_CD         	 AS AccountingCategoryCode
		,ACCT_CAT_DESC       	 AS AccountingCategoryDescription
		,IN_OUT_NTWK_CD      	 AS ProviderNetworkStatusCode
		,IN_OUT_NTWK_DESC    	 AS ProviderNetworkStatusDescription
		,LMT_PFX             	 AS LimitPrefix
		,DED_PFX             	 AS DeductiblePrefix
		,DED_ACCUM_NUM       	 AS DeductibleAccumulatorNumber
		,PROC_MOD_CD_1       	 AS ProcedureModifierCode1
		,PROC_MOD_CD_2       	 AS ProcedureModifierCode2
		,PROC_MOD_CD_3       	 AS ProcedureModifierCode3
		,PROC_MOD_CD_4       	 AS ProcedureModifierCode4
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.CLAIM_LINE_DIM

GO

-- dbo.CLAIM_OVERRIDE	 AS Dbo
-- dbo.CLAIM_OVERRIDE_INTERMEDIATE_DIM	 AS Dbo

-- BV - 3/5/2019
-- JRH - reviewed 3/18/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimClass 
GO 
CREATE VIEW dw.vwDimClass AS

	SELECT 
		 CLASS_KEY    	 AS DimClassKey
		,GRP_SRCKEY   	 AS GroupSourceKey
		,CLASS_ID     	 AS ClassID
		,CLASS_DESC   	 AS ClassDescription
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.CLASS_DIM

GO

DROP VIEW IF EXISTS dw.vwDimCommissionEntity
GO 
CREATE VIEW dw.vwDimCommissionEntity AS

	SELECT 
		 COMMENT_KEY			AS DimCommissionEntityKey
		,COMMENT_SRCKEY			AS CommissionEntitySourceKey
		,COMMENT_ID				AS CommissionEntityID
		,COMMENT_NAME			AS CommissionEntityName
		,ENT_TYPE_CD			AS EntityTypeCode
		,ENT_TYPE_DESC			AS EntityTypeDescription
		,COMMENT_REC_CNCL_DT	AS TermDate
		,CMN_ENT_ID				AS CommonCommissionEntityID
		,CMN_ENT_NAME			AS CommonCommissionEntityName
		,CMN_LAST_NAME			AS CommonCommissionEntityLastName
		,CMN_FIRST_NAME			AS CommonCommissoinEntityFirstName
		,CMN_MID_INIT			AS CommonComissionEntityMiddleInitial
		,MAILG_ADDR_LN_1		AS MailingAddressLine1
		,MAILG_ADDR_LN_2		AS MailingAddressLine2
		,MAILG_ADDR_LN_3		AS MailingAddressLine3
		,MAILG_ADDR_CITY_NAME	AS MailingAddressCity
		,MAILG_ADDR_STATE_CD	AS MailingAddressStateCode
		,MAILG_ADDR_POSTL_CD	AS MailingAddressPostalCode
		,MAILG_ADDR_CNTY_NAME	AS MailingAddressCounty
		,MAILG_ADDR_CNTRY_CD	AS MailingAddressCountryCode
		,PH_NUM					AS PhoneNumber
		,INDIVIDUAL_ONLY_IND	AS CanOnlySellIndividualPolicies
		,INS_AUDIT_KEY			AS InsertDimAuditKey
		,UPD_AUDIT_KEY			AS UpdateDimAuditKey
	FROM dbo.COMMENT_DIM

GO

-- BV - 3/5/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimCommission
GO 
CREATE VIEW dw.vwDimCommission AS 

	SELECT 
		 COMM_KEY           	 AS DimCommissionKey
		,COMM_TYPE_CD       	 AS CommissionTypeCode
		,COMM_TYPE_DESC     	 AS CommissionTypeDescription
		,COMM_RSN_CD        	 AS AdjustmentReasonCode
		,COMM_RSN_DESC      	 AS AdjustmentReasonDescription
		,CALC_MTHD_CD       	 AS CalculationMethodCode
		,CALC_MTHD_DESC     	 AS CalculationMethodDescription
		,BILL_COMPNT_ID     	 AS BillingComponentID
		,ARNGMT_ID          	 AS ArrangementID
		,SCHED_ID           	 AS ScheduleID
		,SCHED_DESC         	 AS ScheduleDescription
		,COMM_SRC_CD        	 AS CommissionSourceCode
		,COMM_SRC_DESC      	 AS CommissionSourceDescription
		,COMM_SCHED_PCT     	 AS CommSchedPct
		,COMM_SCHED_FLAT_AMT	 AS CommSchedFlatAmount
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.COMMISSION_DIM

GO

-- BV - 3/7/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactCommission 
GO
CREATE VIEW dw.vwFactCommission AS

	SELECT 
		 COMM_FACETS_LOB_KEY	 AS CommissionDimLineOfBusinessKey
		,COMM_PAYEE_KEY     	 AS DimPayeeKey
		,BAT_KEY            	 AS DimBatchKey
		,COMMENT_KEY        	 AS DimCommissionEntityKey
		,COMM_SEQ_NUM       	 AS SequenceNumber
		,FACETS_SRC_CD      	 AS FacetsSourceCode
		,LOB_KEY            	 AS DimLineOfBusinessKey
		,PAYOR_LOB_KEY      	 AS PayorDimLineOfBusinessKey
		,PREM_DUE_DT_KEY    	 AS PremiumDueDimDateKey
		,COMM_PD_DT_KEY     	 AS PaidDimDateKey
		,COMM_DUR_EFF_DT_KEY	 AS DurationEffectiveDimDateKey
		,BILLENT_KEY        	 AS DimBillingEntityKey
		,PLAN_KEY           	 AS DimPlanKey
		,PROD_KEY           	 AS DimProductKey
		,COMM_KEY           	 AS DimCommissionKey
		,CHK_PAYEE_KEY      	 AS CheckDimPayeeKey
		,CHECK_KEY          	 AS DimCheckKey
		,PREM_BILLD_AMT     	 AS PremiumBilledAmount
		,COMM_PD_AMT        	 AS PaidAmount
		,LIVES_CNT          	 AS DependentLivesCount
		,SUB_CNT            	 AS SubscriberLivesCount
		,SUM_NET_AMT        	 AS SumNetAmount
		,CHK_REFR_ID        	 AS CheckPaymentReferenceID
		,BILL_COMM_PCT      	 AS CommissionPercentage
		,NET_COMM_AMT       	 AS NetAmount
		,EARND_COMM_SRC_AMT 	 AS EarnedCommissionSourceAmount
		,ADJ_AMT_PD         	 AS AdjustmentAmountPaid
		,COMM_PCT           	 AS ScheduleTierPerctentage
		,COMM_FLAT_AMT      	 AS ScheduleTierFlatAmount
		,COMM_DUR_START     	 AS DurationStart
		,COMM_FROM_AMT      	 AS PremiumFromAmount
		,GRP_SUBGRP_KEY     	 AS DimGroupSubgroupKey
		,BAT_ID             	 AS BatchID
		,COMM_FACETS_LOB_ID 	 AS LineOfBusinessID
		,PAYEE_COMMENT_ID   	 AS PayeeID
		,COMMENT_ID         	 AS CommissionEntityID
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.COMMISSION_FACT

GO

-- BV - 3/7/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimCustomerService
GO 
CREATE VIEW dw.vwDimCustomerService AS

	SELECT 
		 CUSTSERV_KEY        	 AS DimCustomerServiceKey
		,PAGE_TYPE_CD        	 AS PageTypeCode
		,SRC_CD              	 AS ContactMethodCode
		,SRC_DESC            	 AS ContactMethodDescription
		,CUST_TYPE_CD        	 AS CustomerTypeCode
		,CUST_TYPE_DESC      	 AS CustomerTypeDescription
		,ABOUT_CD            	 AS AboutEntityTypeCode
		,ABOUT_DESC          	 AS AboutEntityTypeDescription
		,CALL_TYPE_CD        	 AS CallTypeCode
		,CALL_TYPE_DESC      	 AS CallTypeDescription
		,PRIORTY_CD          	 AS PriortyCode
		,PRIORTY_DESC        	 AS PriortyDescription
		,SBJCT_CD            	 AS SubjectCode
		,SBJCT_DESC          	 AS SubjectDescription
		,CAT_CD              	 AS CategoryCode
		,CAT_DESC            	 AS CategoryDescription
		,STS_CD              	 AS WorkflowStatusCode
		,STS_DESC            	 AS WorkflowStatusDescription
		,STS_RSN_CD          	 AS RouteToReasonCode
		,STS_RSN_DESC        	 AS RouteToReasonDescription
		,CMPLAINT_IND        	 AS ComplaintIndicator
		,SATSFCTN_CD         	 AS SatisfactionLevelCode
		,SATSFCTN_DESC       	 AS SatisfactionLevelDescription
		,EVER_IN_WORKFLOW_IND	 AS WasEverInWorkflow
		,ASSIGNED_USER_DEPT  	 AS AssignedUserDepartment
		,LINK_RSN_CD         	 AS RecordLinkedReasonCode
		,LINK_RSN_DESC       	 AS RecordLinkedReasonDescription
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.CUSTSERV_DIM

GO

-- BV - 3/7/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactCustomerService 
GO
CREATE VIEW dw.vwFactCustomerService AS

	SELECT
		 CUSTSERV_ID          	 AS CustomerServiceID
		,TASK_SEQ_NUM         	 AS TaskSequenceNumber
		,RCVD_DT_KEY          	 AS ReceivedDimDateKey
		,INPUT_DT_KEY         	 AS InputDimDateKey
		,STS_DT_KEY           	 AS StatusDimDateKey
		,INPUT_USER_KEY       	 AS InputDimUserKey
		,ASGND_USER_KEY       	 AS AssignedOrRouteToDimUserKey
		,CLOSED_USER_KEY      	 AS ClosedDimUserKey		
		,INITATG_USER_KEY     	 AS InitiatingDimUserKey
		,STS_USER_KEY         	 AS StatusDimUserKey
		,STS_ASGN_USER_KEY    	 AS StatusAssignedDimUserKey
		,LAST_UPD_USER_KEY    	 AS LastUpdateDimUserKey
		,MEM_KEY              	 AS DimMemberKey
		,GRP_SUBGRP_KEY       	 AS DimGroupSubgroupKey
		,PROV_KEY             	 AS DimProviderKey
		,PROD_KEY             	 AS DimProductKey
		,CUSTSERV_KEY         	 AS DimCustomerServiceKey
		,LOB_KEY              	 AS DimLineOfBusinessKey
		,CLOSED_DT_KEY        	 AS ClosedDimDateKey
		,CURR_LOCN_DT_KEY     	 AS CurrentLocationDimDateKey
		,LATST_WORKFLOW_DT_KEY	 AS LatestWorkflowDimDateKey
		,CLASS_KEY            	 AS DimClassKey
		,PLAN_KEY             	 AS DimPlanKey
		,CALL_CNT             	 AS CallCount
		,CUST_ID              	 AS CustomerID
		,INPUT_DTM            	 AS InputDateTime
		,LAST_UPD_DTM         	 AS LastUpdateDateTime
		,UPD_AUDIT_KEY        	 AS UpdateDimAuditKey
		,INS_AUDIT_KEY        	 AS InsertDimAuditKey
	FROM dbo.CUSTSERV_FACT

GO

-- BV - 3/7/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimDate
GO 
CREATE VIEW dw.vwDimDate AS

	SELECT 
		 DT_KEY             	 AS DimDateKey
		,DATE_VALUE         	 AS DateValue
		,DAY_OF_MONTH       	 AS [DayOfMonth]
		,MONTH_NUMBER       	 AS MonthNumber
		,YEAR_VALUE         	 AS YearValue
		,DAY_OF_WEEK        	 AS [DayOfWeek]
		,DAY_NAME           	 AS [DayName]
		,MONTH_NAME         	 AS [MonthName]
		,DAY_OF_YEAR        	 AS [DayOfYear]
		,MONTH_OF_YEAR      	 AS MonthOfYear
		,WEEK_OF_YEAR       	 AS WeekOfYear
		,HOLIDAY_INDICATOR  	 AS HolidayFlag
		,WORKDAY_INDICATOR  	 AS WorkdayFlag
		,WEEKDAY_INDICATOR  	 AS WeekdayFlag
		,WEEKEND_INDICATOR  	 AS WeekendFlag
		,QUARTER_OF_YEAR    	 AS QuarterOfYear
		,SEASON             	 AS Season							
		,LAST_DAY_IN_MONTH  	 AS LastDayInMonth					
		,LAST_DAY_IN_QUARTER	 AS LastDayInQuarter
		,LAST_DAY_IN_YEAR   	 AS LastDayInYear
		,YEAR_MONTH         	 AS YearMonth
	FROM dbo.DATE_DIM

GO

-- BV - 3/7/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimDiagnosis 
GO 
CREATE VIEW dw.vwDimDiagnosis AS

	SELECT 
		 DIAG_KEY            	 AS DimDiagnosisKey
		,DIAG_CD             	 AS DiagnosisCode
		,DIAG_CD_DESC        	 AS DiagCodeDescription
		,MDC_CD              	 AS MajorDiagnosticCategoryCode
		,MDC_DESC            	 AS MajorDiagnosticCategoryDescription
		,DIAG_TYPE_CD        	 AS DiagnosisTypeCode
		,DIAG_TYPE_DESC      	 AS DiagnosisTypeDescription
		,DIAG_TYPE_IND       	 AS DiagnosisTypeIndicator
		,PRIM_DIAG_LEVEL_1   	 AS PrimaryDiagnosisLevel1
		,CCS_CATEGORY_CD     	 AS CCS_CategoryCode
		,CCS_CATEGORY_DESC   	 AS CCS_CategoryDescription
		,CCS_SUBCATEGORY_CD  	 AS CCS_SubcategoryCode
		,CCS_SUBCATEGORY_DESC	 AS CCS_SubcategoryDescription
		,STOPLOSS_IND        	 AS StoplossIndicator
		,DIAG_9_MAP_TO_KEY   	 AS Diagnosis9MapToKey
		,DIAG_9_MAP_TO_CD1   	 AS Diagnosis9MapToCode1
		,DIAG_9_MAP_TO_CD2   	 AS Diagnosis9MapToCode2
		,DIAG_9_MAP_TO_CD3   	 AS Diagnosis9MapToCode3
		,DIAG_10_MAP_TO_KEY  	 AS Diagnosis10MapToKey
		,DIAG_10_MAP_TO_CD   	 AS Diagnosis10MapToCode
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey 
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.DIAGNOSIS_DIM

GO

-- BV - 3/7/2019
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwBridgeDisallowItem
GO
CREATE VIEW dw.vwBridgeDisallowItem AS

	SELECT 
		 CLAIM_KEY         	 AS DimClaimKey
		,CLAIM_ID          	 AS ClaimID
		,CLAIM_NUM         	 AS ClaimLineSequenceNumber
		,DISALLOW_TYPE_CD  	 AS DisallowTypeCode
		,DISALLOW_TYPE_DESC	 AS DisallowTypeDescription
		,EXPLANATION_KEY   	 AS DimExplanationKey
		,EXCD_ID           	 AS ExplanationCode
		,MEM_KEY           	 AS DimMemberKey
		,MEM_SRCKEY        	 AS MemberSourceKey
		,ITEM_DSALWD_AMT   	 AS LineItemDisallowAmount
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.DISALLOW_ITEM_BRIDGE

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimDiagnosisRelatedGroup 
GO
CREATE VIEW dw.vwDimDiagnosisRelatedGroup AS

	SELECT 
		 DRG_KEY         	 AS DimDiagnosisRelatedGroupKey
		,DRG_CODE        	 AS DiagnosisRelatedGroupCode
		,DRG_DESC        	 AS DiagnosisRelatedGroupDescription
		,MDC_CODE        	 AS MedicalDiagnosticCategoryCode
		,MDC_DESC        	 AS MedicalDiagnosticCategoryDescription
		,NDRG_EFF_DT     	 AS EffectiveDate
		,NDRG_END_DT     	 AS TermDate
		,CURRENT_IND     	 AS CurrentFlag
		,DRG_YEAR_APPLIED	 AS YearApplied
		,SRC_TYPE_CD     	 AS SourceTypeCode
		,SRC_TYPE_DESC   	 AS SourceTypeDescription
		,INS_AUDIT_KEY   	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY   	 AS UpdateDimAuditKey
	FROM dbo.DRG_DIM

GO


--jrh, need to come back and review (fields can be dropped)
--jrh, reviewed 3/19/2019... commenting out columns no longer being populated, etc by current sources
DROP VIEW IF EXISTS dw.vwDimDrug 
GO 
CREATE VIEW dw.vwDimDrug AS

	SELECT 
		 DRUG_KEY                   	 AS DimDrugKey
		,NDC_CODE                   	 AS NDC
		,NDC_DESC                   	 AS NDC_Description
		,STRENGTH                   	 AS Strength
		,UNIT_OF_MEASURE            	 AS UnitOfMeasure
		,DOSAGE_FORM_CODE           	 AS DosageFormCode
		,DOSAGE_FORM_DESC           	 AS DosageFormDescription
		,BLOOD_GLUCOSE_REG_IND      	 AS BloodGlucoseRegCode
		--,FDA_LISTING                	 AS DrugLegalStatus
		--,DISEASE_MGMT_CLASS         	 AS DiseaseMgmtClass
		--,GENERIC_CD                 	 AS GenericCode
		--,GENERIC_DESC               	 AS GenericDESC
		--,GENERIC_CLASS              	 AS GenericClass
		,MAINT_DRUG_IND             	 AS MaintenanceDrugFlag
		,MULTI_PROD_CD              	 AS SingleOrMultipleSourceCode
		,MULTI_PROD_DESC            	 AS SingleOrMultipleSourceDescription
		,BRAND_GENERIC              	 AS BrandOrGenericCode
		,AHFS_CD                    	 AS AHFS_ClassificationCode
		,AHFS_DESC                  	 AS AHFS_ClassificationDescription
		--,GENERIC_CLASS_CD           	 AS GenericClassificationCode
		--,GENERIC_CLASS_DESC         	 AS GenericClassificationDESC
	--	,USC_CD                     	 AS UniversalSystemClassificationCode
	--	,USC_DESC                   	 AS UniversalSystemClassificationDESC
		--,GENERIC_THERAPY_CD         	 AS GenericTherapyClassificationCode
		--,GENERIC_THERAPY_DESC       	 AS GenericTherapyClassificationDESC
		--,SPECIFIC_THERAPY_CD        	 AS SpecificTherapyClassificationCode
		--,SPECIFIC_THERAPY_DESC      	 AS SpecificTherapyClassificationDESC
		--,DRUG_STD_UNIT_DESC         	 AS DrugStdUnitDESC
		--,DRUG_CLASS_DESC            	 AS DrugClassDESC
		,DRUG_TYPE_CD               	 AS NCPDP_DrugTypeCode
		,DRUG_TYPE_DESC             	 AS NCPDP_DrugTypeDescription
		--,NDC9_CODE                  	 AS First9DigitsOfNDC
		--,NDC_CLEAN_DESC             	 AS NdcCleanDESC
		,SPECIALTY_DRUG_IND         	 AS SpecialtyDrugIndicator
		,GPI                        	 AS GenericProductIdentifier
		,LEGEND_CD                  	 AS LegendIndicatorCode
		,LEGEND_DESC                	 AS LegendIndicatorDescription
		,MULTI_SRC_SUMM_CD          	 AS MultiSourceSummaryCode
		,MULTI_SRC_SUMM_DESC        	 AS MultiSourceSummaryDescription
		,ROUTE_OF_ADMIN_CD          	 AS RouteOfAdminCode
		,ROUTE_OF_ADMIN_DESC        	 AS RouteOfAdminDescription
		,GPI_REP_CD                 	 AS GpiRepCode
		,GPI_REP_DESC               	 AS GpiRepDescription
		,INT_EXT_CD                 	 AS InternalExternalCode
		,INT_EXT_DESC               	 AS InternalExternalDescription
		,SINGLE_COMB_CD             	 AS SingleCombinationCode
		,SINGLE_COMB_DESC           	 AS SingleCombinationDescription
		,TEE_CD                     	 AS TherapeuticEquivalenceEvaluationCode
		,TEE_DESC                   	 AS TherapeuticEquivalenceEvaluationDescription
		,DESI_CD                    	 AS DrugEfficacyStudyImplementationCode
		,DESI_DESC                  	 AS DrugEfficacyStudyImplementationDescription
		,RX_OTC_CD                  	 AS RxOrOverTheCounterCode
		,RX_OTC_DESC                	 AS RxOrOverTheCounterDescription
		,OLD_NDC                    	 AS PriorNDC
		,NEW_NDC                    	 AS NewNDC
		,REPACKAGE_IND              	 AS RepackagedFlag
		,NDC_FORMAT_CD              	 AS NDC_FormatCode
		,NDC_FORMAT_DESC            	 AS NDC_FormatDescription
		,NDC_NAME_TYPE_CD           	 AS NDC_NameTypeCode
		,NDC_NAME_TYPE_DESC         	 AS NDC_NameTypeDescription
		,PPG_IND                    	 AS PPG_Indicator
		,HFPG_IND                   	 AS HFPG_Indicator
		,MANUF_LABELER_ID           	 AS ManufacturerLabelerID
		,MANUF_LABELER_NAME         	 AS ManufacturerLabelerName
		,LABELER_TYPE_CD            	 AS LabelerTypeCode
		,LABELER_TYPE_DESC          	 AS LabelerTypeDescription
		,DEA_CLASS_CD               	 AS DEA_ClassCode
		,DEA_CLASS_DESC             	 AS DEA_ClassDescription
		,DISPENSING_UNIT_CD         	 AS DispensingUnitCode
		,DISPENSING_UNIT_DESC       	 AS DispensingUnitDescription
		,LIMITED_DIST_CD            	 AS LimitedDistributionCode
		,LIMITED_DIST_DESC          	 AS LimitedDistributionDescription
		,WK_TCS_GPI_DRUG_GRP        	 AS WK_TCS_GPI_DrugGroup
		,WK_TCS_GPI_DRUG_CLASS      	 AS WK_TCS_GPI_DrugClass
		,WK_TCS_GPI_DRUG_SUBCLASS   	 AS WK_TCS_GPI_DrugSubclass
		,WK_TCS_GPI_DRUG_NAME_BASE  	 AS WK_TCS_GPI_DrugNameBase
		,WK_TCS_GPI_DRUG_NAME_EXT   	 AS WK_TCS_GPI_DrugNameExt
		,WK_TCS_GPI_DRUG_NAME_DOSAGE	 AS WK_TCS_GPI_DrugNameDosage
		,WK_TCS_GPI_DRUG_NAME_FULL  	 AS WK_TCS_GPI_DrugNameFull
		,RXCUI                      	 AS RxNormCUI
		,AHFS2_DESC                 	 AS AHFS_2_Description
		,AHFS4_DESC                 	 AS AHFS_4_Description
		,AHFS6_DESC                 	 AS AHFS_6_Description
		,AHFS8_DESC                 	 AS AHFS_8_Description
		,STATUS_CD                  	 AS DrugStatusCode
		,STATUS_DESC                	 AS DrugStatusDescription
		,INS_AUDIT_KEY              	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY              	 AS UpdateDimAuditKey
	FROM dbo.DRUG_DIM

GO

-- No documentation on this in the data dictionary
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimDrugPrice 
GO
CREATE VIEW dw.vwDimDrugPrice AS

	SELECT 
		 DRUG_PRICE_KEY	 AS DimDrugPriceKey
		,PRICE_CD      	 AS PriceCode
		,PRICE_DESC    	 AS PriceDescription
		,AWP_CD        	 AS AWP_Code
		,AWP_DESC      	 AS AWP_Description
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
	FROM dbo.DRUG_PRICE_DIM

GO

-- No documentation on this in the data dictionary
-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactDrugPrice 
GO 
CREATE VIEW dw.vwFactDrugPrice AS

	SELECT 
		 DRUG_PRICE_FACT_KEY	 AS FactDrugPriceKey
		,DRUG_PRICE_KEY     	 AS DimDrugPriceKey
		,DRUG_KEY           	 AS DimDrugKey
		,EFF_DT_KEY         	 AS EffectiveDimDateKey
		,TERM_DT_KEY        	 AS TermDimDateKey
		,UNIT_PRICE         	 AS UnitPrice
		,PACKAGE_PRICE      	 AS PackagePrice
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.DRUG_PRICE_FACT

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEligibilityEntity 
GO 
CREATE VIEW dw.vwDimEligibilityEntity AS

	SELECT 
		 ELIGENT_KEY     	 AS DimEligibilityEntityKey
		,ELIG_TYPE_CD    	 AS TypeCode
		,ELIG_TYPE_DESC  	 AS TypeDescription
		,ELIG_EFF_DT     	 AS EffectiveDate
		,ELIG_IN_SEQ_DT  	 AS EligibilityEventCreatedDate
		,SUB_FAMILY_CD   	 AS FamilyIndicatorCode
		,SUB_FAMILY_DESC 	 AS FamilyIndicatorDescription
		,ELIG_VOID_IND   	 AS VoidEligibilityEventIndicator
		,ELIG_REASON_CD  	 AS ReasonCode
		,ELIG_REASON_DESC	 AS ReasonDescription
		,ELIG_EXPLAN_CD  	 AS ExplanationCode
		,ELIG_EXPLAN_DESC	 AS ExplanationDescription
		,INS_AUDIT_KEY   	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY   	 AS UpdateDimAuditKey
	FROM dbo.ELIGENT_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEligibility
GO 
CREATE VIEW dw.vwDimEligibility AS

	SELECT 
		 ELIG_KEY         	 AS DimEligibilityKey
		,ELIG_IND         	 AS EligibilityIndicator
		,ELIG_CHG_RSN_CD  	 AS EligibilityReasonCode
		,ELIG_CHG_RSN_DESC	 AS EligibilityReasonDescription
		,OVRRD_IND        	 AS OverrideCode
		,ENRLMT_STS_CD    	 AS EnrollmentStatusCode
		,ENRLMT_STS_DESC  	 AS EnrollmentStatusDescription
		,INELIG_CD        	 AS IneligibleReasonCode
		,INELIG_DESC      	 AS IneligibleReasonDescription
		,EXPLAN_CD        	 AS StatusExplanationCode
		,EXPLAN_DESC      	 AS StatusExplanationDescription
		,ELIG_SRC_CD      	 AS EligibilitySourceCode
		,ELIG_SRC_DESC    	 AS EligibilitySourceDescription
		,NETWORK_SET_PFX  	 AS NetworkSetPrefix
		,MEDICAL_NTWK_CD  	 AS MedicalNetworkCode
		,MEDICAL_NTWK_DESC	 AS MedicalNetworkDescription
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.ELIGIBILITY_DIM

GO

-- JRH - reviewed 3/18/2019

DROP VIEW IF EXISTS dw.vwFactEligibility
GO 
CREATE VIEW dw.vwFactEligibility AS

	SELECT 
		 PROD_KEY         	 AS DimProductKey
		,MEM_KEY          	 AS DimMemberKey
		,ELIG_DT_KEY      	 AS EffectiveDimDateKey
		,PLAN_KEY         	 AS DimPlanKey
		,GRP_SUBGRP_KEY   	 AS DimGroupSubgroupKey
		,REC_CNCL_DT_KEY  	 AS TermDimDateKey
		,SUB_KEY          	 AS SubscriberDimMemberKey
		,ELIG_KEY         	 AS DimEligibilityKey
		,CREATD_DT_KEY    	 AS CreatedDimDateKey
		,CLASS_KEY        	 AS DimClassKey
		,PLAN_ENTRY_DT_KEY	 AS PlanEntryDimDateKey
		,GROUP_ADMIN_KEY  	 AS DimGroupAdminKey
		,ELIGENT_MEM_KEY  	 AS MemberDimEligibilityEntityKey
		,ELIGENT_SUB_KEY  	 AS SubscriberDimEligibilityEntityKey
		,TRNS_CNT         	 AS TransactionCount
		,MEM_TERM_DT_KEY  	 AS MemberTermDimDateKey
		,HIOS_KEY         	 AS DimHIOS_Key
		,MEDICAID_KEY     	 AS DimMedicaidKey
		,MEPE_EFF_DT_KEY  	 AS MEPE_EffectiveDimDateKey
		,MEPE_TERM_DT_KEY 	 AS MEPE_TermDimDateKey
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.ELIGIBILITY_FACT

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEMR_BIO 
GO 
CREATE VIEW dw.vwDimEMR_BIO AS

	SELECT 
		 EMR_BIO_KEY   	 AS DimEMR_BIO_Key
		,HEIGHT        	 AS Height
		,[WEIGHT]        AS [Weight]
		,BMI           	 AS BMI
		,BMI_PERCENTILE	 AS BMI_Percentile
		,SYSTOLIC_BP   	 AS SystolicBloodPressure
		,DIASTOLIC_BP  	 AS DiastolicBloodPressure
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
	FROM dbo.EMR_BIO_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEMR_Chart 
GO 
CREATE VIEW dw.vwDimEMR_Chart AS

	SELECT 
		 EMR_CHART_KEY      	 AS DimEMR_ChartKey
		,CHART_FACILITY_ID  	 AS FacilityID
		,CHART_FACILITY_NAME	 AS FacilityName
		,CHART_REVIEWER_ID  	 AS ReviewerID
		,CHART_REVIEWER_NAME	 AS ReviewerName
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.EMR_CHART_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwBridgeEMR_Diagnosis 
GO 
CREATE VIEW dw.vwBridgeEMR_Diagnosis AS

	SELECT 
		 DIAG_GROUP_KEY	 AS DimEMR_DiagnosisGroupKey
		,DIAG_KEY      	 AS DimDiagnosisKey
		,DIAG_CD       	 AS DiagnosisCode
		,DIAG_POSITION 	 AS DiagnosisCodeAssignmentPosition
		,ADD_DELETE_IND	 AS DiagnosisAddOrDeleteCode
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
  FROM dbo.EMR_DIAG_BRIDGE

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEMR_DiagnosisGroup 
GO 
CREATE VIEW dw.vwDimEMR_DiagnosisGroup AS

	SELECT 
		 DIAG_GROUP_KEY	 AS DimEMR_DiagnosisGroupKey
		,EMR_SRCKEY    	 AS EMR_SourceKey
		,EMR_RECORD_NUM	 AS EMR_RecordNumber
		,EMR_SOURCE_CD 	 AS EMR_SourceCode
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
	FROM dbo.EMR_DIAG_GROUP_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEMR_Provider 
GO 
CREATE VIEW dw.vwDimEMR_Provider AS

	SELECT 
		 EMR_PROV_KEY   	 AS EMR_DimProviderKey
		,PROV_SRCKEY    	 AS EMR_ProviderSourceKey
		,NPI            	 AS NPI
		,TAX_ID         	 AS TaxID
		,PROV_LAST_NAME 	 AS ProviderLastName
		,PROV_FIRST_NAME	 AS ProviderFirstName
		,PROV_MID_INIT  	 AS ProviderMiddleInitial
		,PROV_FULL_NAME 	 AS ProviderFullName
		,INS_AUDIT_KEY  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY  	 AS UpdateDimAuditKey
	FROM dbo.EMR_PROVIDER_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactEMR_Service 
GO 
CREATE VIEW dw.vwFactEMR_Service AS

	SELECT 
		 EMR_SRCKEY     	 AS EMR_SourceKey
		,EMR_RECORD_NUM 	 AS EMR_RecordNumber
		,ICN            	 AS ICN
		,EMR_BIO_KEY    	 AS DimEMR_BIO_KEY
		,EMR_CHART_KEY  	 AS DimEMR_ChartKey
		,MEM_KEY        	 AS DimMemberKey
		,GRP_SUBGRP_KEY 	 AS DimGroupSubgroupKey
		,EMR_PROV_KEY   	 AS EMR_DimProviderKey
		,DIAG_PRIM_KEY  	 AS PrimaryDimDiagnosisKey
		,DIAG_GROUP_KEY 	 AS DimDiagnosisGroupKey
		,POS_KEY        	 AS DimPOS_Key
		,SERVICE_DT_KEY 	 AS ServiceDimDateKey
		,REC_DT_KEY     	 AS ReceivedDimDateKey
		,REVIEW_DT_KEY  	 AS ReviewDimDateKey
		,PROC_KEY       	 AS DimProcedureKey
		,CPTII_PROC_KEY 	 AS DimCPTII_Key
		,LOINC_KEY      	 AS DimLOINC_Key
		,VACCINE_KEY    	 AS DimVaccineKey
		,EMR_SOURCE_KEY 	 AS DimEMR_DataSourceKey
		,ICD_PROC_KEY   	 AS DimICD_ProcKey
		,LAB_TEST_KEY   	 AS DimLabTestKey
		,LAB_RESULT     	 AS LabResult
		,LAB_RESULT_TXT 	 AS LabResultTextual
		,INS_AUDIT_KEY  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY  	 AS UpdateDimAuditKey
		,DRUG_KEY       	 AS DimDrugKey
		,NDC_UNITS      	 AS NDC_Units
		,NDC_DAYS_SUPPLY	 AS NDC_DaysSupply
	FROM dbo.EMR_SERVICE_FACT

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEMR_DataSource
GO
CREATE VIEW dw.vwDimEMR_DataSource AS

	SELECT 
		 EMR_SOURCE_KEY	 AS DimEMR_DataSourceKey
		,SOURCE_GRP    	 AS DataSourceGroup
		,SOURCE_CD     	 AS DataSourceCode
		,SOURCE_DESC   	 AS DataSourceDescription
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
	FROM dbo.EMR_SOURCE_DIM
 
GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEM_IndexDefinition
GO
CREATE VIEW dw.vwDimEM_IndexDefinition AS

	SELECT 
		 IndexDefinitionKey	 AS DimIndexDefinitionKey
		,IndexSrcKey       	 AS IndexSourceKey
		,IndexName         	 AS IndexName
		,IndexShortName    	 AS IndexShortName
		,IndexDescription  		 AS IndexDescription
		,CreateDateTime    	 AS CreateDateTime
		,UpdateDateTime    	 AS UpdateDateTime
		,SortPriorityAsc   	 AS SortPriorityASC
	FROM dbo.EM_IndexDefinitionDim

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEM_MeasureDefinition 
GO
CREATE VIEW dw.vwDimEM_MeasureDefinition AS

	SELECT 
		 MeasureDefinitionKey        	 AS DimEM_MeasureDefinitionKey
		,MeasureDefinitionSourceTable	 AS MeasureDefinitionSourceTable
		,MeasureDefinitionSourceKey  	 AS MeasureDefinitionSourceKey
		,MeasureName                 	 AS MeasureName
		,MeasureShortName            	 AS MeasureShortName
		,MeasureDescription          			 AS MeasureDescription
		,DataSource                  	 AS DataSource
		,ResultType                  	 AS ResultType
		,ContainsMeasureDetailData   	 AS ContainsMeasureDetailDataIndicator
		,CreateDateTime              	 AS CreateDateTime
		,UpdateDateTime              	 AS UpdateDateTime
		,SortPriorityAsc             	 AS SortPriorityASC
		,UnitType                    	 AS UnitType
	FROM dbo.EM_MeasureDefinitionDim

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEM_MeasureResultAttribute 
GO 
CREATE VIEW dw.vwDimEM_MeasureResultAttribute AS

	SELECT 
		 MeasureResultAttributesKey  	 AS DimEM_MeasureResultAttributeKey
		,AttributeName               	 AS AttributeName
		,AttributeValue1             	 AS AttributeValue1
		,AttributeSourceInfoSourceKey	 AS AttributeSourceInfoSourceKey
		,AttributeDataSource         	 AS AttributeDataSource
		,AttributeSourceTable        	 AS AttributeSourceTable
		,AttributeSourceColumn       	 AS AttributeSourceColumn
	FROM dbo.EM_MeasureResultAttributeDim

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactEM_MeasureResultDetail 
GO
CREATE VIEW dw.vwFactEM_MeasureResultDetail AS

	SELECT 
		 MeasureResultDetailKey      	 AS FactEM_MeasureResultDetailKey
		,MeasureResultKey            	 AS FactEM_MeasureResultKey
		,MeasureResultDetailSrcKey   	 AS MeasureResultDetailSourceKey
		,MeasureDefinitionKey        	 AS DimEM_MeasureDefinitionKey
		,MetricDefinitionKey         	 AS DimEM_MetricDefinitionKey
		,IndexDefinitionKey				 AS DimEM_IndexDefinitionKey
		,SpanKey                     	 AS DimEM_SpanKey
		,NumeratorValue              	 AS Numerator
		,DenominatorValue            	 AS Denominator
		,MeasureResultAttributesKey1 	 AS MeasureResultAttributesKey1
		,MeasureResultAttributesKey2 	 AS MeasureResultAttributesKey2
		,MeasureResultAttributesKey3 	 AS MeasureResultAttributesKey3
		,MeasureResultAttributesKey4 	 AS MeasureResultAttributesKey4
		,MeasureResultAttributesKey5 	 AS MeasureResultAttributesKey5
		,MeasureResultAttributesKey6 	 AS MeasureResultAttributesKey6
		,MeasureResultAttributesKey7 	 AS MeasureResultAttributesKey7
		,MeasureResultAttributesKey8 	 AS MeasureResultAttributesKey8
		,MeasureResultAttributesKey9 	 AS MeasureResultAttributesKey9
		,MeasureResultAttributesKey10	 AS MeasureResultAttributesKey10
		,MeasureResultAttributesKey11	 AS MeasureResultAttributesKey11
		,MeasureResultAttributesKey12	 AS MeasureResultAttributesKey12
		,MeasureResultAttributesKey13	 AS MeasureResultAttributesKey13
		,MeasureResultAttributesKey14	 AS MeasureResultAttributesKey14
		,MeasureResultAttributesKey15	 AS MeasureResultAttributesKey15
		,MeasureResultAttributesKey16	 AS MeasureResultAttributesKey16
		,MeasureResultAttributesKey17	 AS MeasureResultAttributesKey17
		,MeasureResultAttributesKey18	 AS MeasureResultAttributesKey18
		,MeasureResultAttributesKey19	 AS MeasureResultAttributesKey19
		,MeasureResultAttributesKey20	 AS MeasureResultAttributesKey20
		,PeriodDateStartKey          	 AS PeriodStartDimDateKey
		,PeriodTimeStartKey          	 AS PeriodStartDimTimeKey
		,PeriodDateEndKey            	 AS PeriodEndDimDateKey
		,PeriodTimeEndKey            	 AS PeriodEndDimTimeKey
		,InsertDateTime              	 AS InsertDateTime
		,UpdateDateTime              	 AS UpdateDateTime
		,Comments                    	 AS Comments
		,Deleted                     	 AS DeletedIndicator
	FROM dbo.EM_MeasureResultDetailFact

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactEM_MeasureResult
GO 
CREATE VIEW dw.vwFactEM_MeasureResult AS
 
	SELECT 
		 MeasureResultKey    	 AS FactEM_MeasureResultKey
		,MeasureResultSrcKey 	 AS MeasureResultsSourceKey
		,MeasureDefinitionKey	 AS EM_DimMeasureDefinitionKey
		,MetricDefinitionKey 	 AS EM_DimMetricDefinitionKey
		,IndexDefinitionKey  	 AS EM_DimIndexDefinitionKey
		,SpanKey             	 AS DimEM_Spankey
		,NumeratorValue      	 AS Numerator
		,DenominatorValue    	 AS Denominator
		,GoalExceeded        	 AS GoalExceeded
		,GoalMet             	 AS GoalMet
		,GoalPartiallyMet    	 AS GoalPartiallyMet
		,GoalRangeMin        	 AS GoalRangeMin
		,GoalRangeMax        	 AS GoalRangeMax
		,ResultGoalStatus    	 AS ResultGoalStatus
		,ResultPercentOfGoal 	 AS ResultPercentOfGoal
		,[Weight]
		,PeriodDateStartKey          	 AS PeriodStartDimDateKey
		,PeriodTimeStartKey          	 AS PeriodStartDimTimeKey
		,PeriodDateEndKey            	 AS PeriodEndDimDateKey
		,PeriodTimeEndKey            	 AS PeriodEndDimTimeKey
		,InsertDateTime      	 AS InsertDateTime
		,UpdateDateTime      	 AS UpdateDateTime
		,Deleted             	 AS DeletedIndicator
	FROM dbo.EM_MeasureResultFact

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEM_MetricDefinition 
GO 
CREATE VIEW dw.vwDimEM_MetricDefinition AS

	SELECT 
		 MetricDefinitionKey        	 AS DimEM_MetricDefinitionKey
		,MetricDefinitionSrcKey     	 AS MetricDefinitionSourceKey
		,MetricGoalSrcKey           	 AS MetricGoalSourceKey
		,MetricName                 	 AS MetricName
		,MetricShortName            	 AS MetricShortName
		,MetricDescription          	 AS MetricDescription
		,GoalComparisonOperatorValue	 AS GoalComparisonOperatorValue
		,GoalComparisonOperatorName 	 AS GoalComparisonOperatorName
		,GoalExceeded               	 AS GoalExceeded
		,GoalMet                    	 AS GoalMet
		,GoalPartiallyMet           	 AS GoalPartiallyMet
		,MinValue                   	 AS MinValue
		,MaxValue                   	 AS MaxValue
		,ValueType                  	 AS ValueType
		,EffectiveDate              	 AS EffectiveDate
		,ExpirationDate             	 AS ExpirationDate
		,CreateDateTime             	 AS CreateDateTime
		,UpdateDateTime             	 AS UpdateDateTime
	FROM dbo.EM_MetricDefinitionDim

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimEM_Span
GO
CREATE VIEW dw.vwDimEM_Span AS

	SELECT 
		 SpanKey        	 AS DimEM_Spankey
		,SpanType       	 AS SpanType
		,SpanDescription	 AS SpanDescription
	FROM dbo.EM_SpanDim

GO

--jrh, can deprecate
--DROP VIEW IF EXISTS dw.GOCREATE VIEW dw.vwDimExchangeEMS AS

--	SELECT 
--		 EXCHANGE_EMS_KEY    	 AS ExchangeEmsKey
--		,EXCHANGE_CODE       	 AS ExchangeCode
--		,EXCHANGE_TYPE       	 AS ExchangeType
--		,TRADING_PARTNER_ID  	 AS TradingPartnerID
--		,TRADING_PARTNER_NAME	 AS TradingPartnerName
--		,STATUS_CODE         	 AS StatusCode
--		,STATUS_DESC         	 AS StatusDESC
--		,ELIG_TYPE_CODE      	 AS EligTypeCode
--		,ELIG_TYPE_DESC      	 AS EligTypeDESC
--		,RECORD_TYPE_CODE    	 AS RecordTypeCode
--		,RECORD_TYPE_DESC    	 AS RecordTypeDESC
--		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
--		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
--		,RENEWAL_FLAG      		 AS RenewalIndicator
--		,RENEWAL_DESC        	 AS RenewalDESC
--		,MEMBERSHIP_TYPE_CODE	 AS MembershipTypeCode
--		,MEMBERSHIP_TYPE_DESC	 AS MembershipTypeDESC
--	FROM dbo.EXCHANGE_EMS_DIM

--GO

--jrh, can deprecate
--DROP VIEW IF EXISTS dw.GOCREATE VIEW dw.vwFactExchangeEMS AS

--	SELECT 
--		 BATCH_ID                   	 AS BatchID
--		,RUN_ID                     	 AS RunID
--		,FAMILY_ID                  	 AS FamilyID
--		,IMAGE_TYPE                 	 AS ImageType
--		,EXCHANGE_EMS_KEY           	 AS ExchangeEmsKey
--		,EXCHANGE_EMS_SUBSCRIBER_KEY	 AS ExchangeEmsSubscriberKey
--		,SUB_KEY                    	 AS SubKey
--		,GRP_KEY                    	 AS GrpKey
--		,GRP_SUBGRP_KEY             	 AS GrpSubgrpKey
--		,PROD_KEY                   	 AS ProdKey
--		,PLAN_KEY                   	 AS PlanKey
--		,EFF_DT_KEY                 	 AS EffDtKey
--		,PREMIUM_TOTAL              	 AS PremiumTotal
--		,PREMIUM_OWED               	 AS PremiumOwed
--		,MEM_CNT                    	 AS MemCnt
--		,INS_AUDIT_KEY              	 AS InsertDimAuditKey
--		,UPD_AUDIT_KEY              	 AS UpdateDimAuditKey
--		,HIOS_KEY                   	 AS HiosKey
--		,RENEWING_MEM_CNT           	 AS RenewingMemCnt
--	FROM dbo.EXCHANGE_EMS_FACT

--GO

--jrh, can deprecate
--DROP VIEW IF EXISTS dw.GOCREATE VIEW dw.vwDimExchangeEMS_Subscriber AS

--	SELECT 
--		 EXCHANGE_EMS_SUBSCRIBER_KEY	 AS ExchangeEmsSubscriberKey
--		,SUBSCRIBER_ID              	 AS SubscriberID
--		,FIRST_NAME                 	 AS FirstName
--		,MID_INIT                   	 AS MidInit
--		,LAST_NAME                  	 AS LastName
--		,TITLE                      	 AS Title
--		,PHYSICAL_ADDRESS_LINE_1    	 AS PhysicalAddressLine1
--		,PHYSICAL_ADDRESS_LINE_2    	 AS PhysicalAddressLine2
--		,PHYSICAL_ADDRESS_LINE_3    	 AS PhysicalAddressLine3
--		,PHYSICAL_CITY              	 AS PhysicalCity
--		,PHYSICAL_COUNTY            	 AS PhysicalCounty
--		,PHYSICAL_STATE             	 AS PhysicalState
--		,PHYSICAL_ZIP               	 AS PhysicalZip
--		,MAILING_ADDRESS_LINE_1     	 AS MailingAddressLine1
--		,MAILING_ADDRESS_LINE_2     	 AS MailingAddressLine2
--		,MAILING_ADDRESS_LINE_3     	 AS MailingAddressLine3
--		,MAILING_CITY               	 AS MailingCity
--		,MAILING_COUNTY             	 AS MailingCounty
--		,MAILING_STATE              	 AS MailingState
--		,MAILING_ZIP                	 AS MailingZip
--		,EMAIL                      	 AS Email
--		,PHONE                      	 AS Phone
--		,PHONE_EXT                  	 AS PhoneExt
--		,BIRTH_DT                   	 AS BirthDt
--		,SSN                        	 AS Ssn
--		,INS_AUDIT_KEY              	 AS InsertDimAuditKey
--		,UPD_AUDIT_KEY              	 AS UpdateDimAuditKey
--	FROM dbo.EXCHANGE_EMS_SUBSCRIBER_DIM

--GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimExplanation
GO 
CREATE VIEW dw.vwDimExplanation AS

	SELECT 
	   EXPLANATION_KEY       AS DimExplanationKey
      ,EXCD_ID             	 AS ExplanationCode
      ,EXPL_SHORT_TEXT     	 AS ExplanationDescription
      ,EXPL_LONG_TEXT1     	 AS ExplanationLongDescription1
      ,EXPL_LONG_TEXT2     	 AS ExplanationLongDescription2
	  ,EXPL_TYPE_CD        	 AS ExplanationTypeCode
      ,EXPL_TYPE_DESC      	 AS ExplanationTypeDescription
      ,EXPL_STS_CD         	 AS PrintOnEOB_Code	
      ,EXPL_STS_DESC       	 AS PrintOnEOB_Description	--Never Populated at this point...
      ,EXPL_CD_LIAB_CD     	 AS LiabilityCode
      ,EXPL_CD_LIAB_DESC   	 AS LiabilityDescription
      --,EXPL_HC_STS_CAT_CD  	 AS HealthCareStatusCategoryCode	--values are somehwat meaningless without a description, commenting out
      --,EXPL_HC_STS_CAT_DESC	 AS HealthCareStatusCategoryDESC	--Never Populated at this point...
      --,EXPL_HC_STS_CD      	 AS HealthCareStatusCode	--values are somehwat meaningless without a description, commenting out
      --,EXPL_HC_STS_DESC    	 AS HealthCareStatusDESC	--Never Populated at this point...
      ,EXPL_HC_ADJ_CD      	 AS AdjustmentCode
      ,EXPL_HC_ADJ_DESC    	 AS AdjustmentDescription
      ,EXPL_REMIT_REMK_CD  	 AS RemitRemarkCode
      ,EXPL_REMIT_REMK_DESC	 AS RemitRemarkDescription
      ,EXPL_PROV_ADJ_CD    	 AS ProviderAdjustmentCode
      ,EXPL_PROV_ADJ_DESC  	 AS ProviderAdjustmentDescription
      ,INS_AUDIT_KEY       	 AS InsertDimAuditKey
      ,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
  FROM dbo.EXPLANATION_DIM

GO

-- JRH - reviewed 3/18/2019
--Jrh, Stop Age or just STop... what should we do here?
DROP VIEW IF EXISTS dw.vwDimGroupAdmin 
GO 
CREATE VIEW dw.vwDimGroupAdmin AS

	SELECT 
		 GROUP_ADMIN_KEY      	 AS DimGroupAdmin
		,GROUP_ADMIN_ID       	 AS GroupAdminID
		,GROUP_ADMIN_DESC     	 AS GroupAdminDescription
		,SUB_SA_EXPLN_CD      	 AS SubscriberStopAgeExplanationCode
		,SUB_SA_EXPLN_DESC    	 AS SubscriberStopAgeExplanationDescription
		,SUB_STOP_AGE         	 AS SubscriberStopAge
		,SUB_STOP_CD          	 AS SubscriberStopCode
		,SUB_STOP_DESC        	 AS SubscriberStopDescription
		,SP_SA_EXPLN_CD       	 AS SpouseStopAgeExplanationCode
		,SP_SA_EXPLN_DESC     	 AS SpouseStopAgeExplanationDescription
		,SP_STOP_AGE          	 AS SpouseStopAge
		,SP_STOP_CD           	 AS SpouseStopCode
		,SP_STOP_DESC         	 AS SpouseStopDescription	 -- bv, 4/1, I assume this should have been Spouse rather than Sp due to the renaming of SP_STOP_CD
		,DEP_SA_EXPLN_CD      	 AS DepdendentStopAgeExplanationCode
		,DEP_SA_EXPLN_DESC    	 AS DepdendentStopAgeExplanationDescription
		,DEP_STOP_AGE         	 AS DepdendentStopAge
		,DEP_STOP_CD          	 AS DepdendentStopCode
		,DEP_STOP_DESC        	 AS DepdendentStopDescription
		,STU_SA_EXPLN_CD      	 AS StudentStopAgeExplanationCode
		,STU_SA_EXPLN_DESC    	 AS StudentStopAgeExplanationDescription
		,STU_STOP_AGE         	 AS StudentStopAge
		,STU_STOP_CD          	 AS StudentStopAgeCode
		,STU_STOP_DESC        	 AS StudentStopAgeDescription
		,WAITING_PER_IND_CD   	 AS WaitingPeriodIndicatorCode
		,WAITING_PER_IND_DESC 	 AS WaitingPeriodIndicatorDescription
		,WAITING_PER_TYPE_CD  	 AS WaitingPeriodTypeCode
		,WAITING_PER_TYPE_DESC	 AS WaitingPeriodTypeDescription
		,WAITING_PER_VAL      	 AS WaitingPeriod
		,COVG_BEG_CD          	 AS CoverageBeginCode
		,COVG_BEG_DESC        	 AS CoverageBeginDescription
		,INS_AUDIT_KEY        	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY        	 AS UpdateDimAuditKey
	FROM dbo.GROUP_ADMIN_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimGroupSubgroup 
GO 
CREATE VIEW dw.vwDimGroupSubgroup AS

	SELECT 
		 GRP_SUBGRP_KEY        	 AS DimGroupSubgroupKey
		,GRP_SRCKEY            	 AS GroupSubgroupSourceKey
		,GRP_ID                	 AS GroupID
		,GRP_NAME              	 AS GroupName
		,GRP_TYPE              	 AS GroupType
		,TOT_EMP_NUM           	 AS TotalEmpoyees
		--,EMP_NUM_BND_CD        	 AS EmpNumBndCode	--jrh, states reserved for future use... check to see if populated
													-- bv, 4/1, looks to not be populated.  -1, 0 row has '', rest are null values
		,STS_CD                	 AS GroupStatusCode
		,STS_DESC              	 AS GroupStatusDescription
		,ADDR_LINE1            	 AS AddressLine1
		,ADDR_LINE2            	 AS AddressLine2
		,ADDR_LINE3            	 AS AddressLine3
		,CITY_NAME             	 AS CityName
		,STATE_CD              	 AS StateCode
		,POSTL_CD              	 AS PostalCode
		,COUNTY_CD             	 AS CountyCode
		,COUNTY_DESC           	 AS CountyDescription
		,PHONE_NUM             	 AS PhoneNumber
		,PHONE_EXT             	 AS PhoneExtension
		,SUBGRP_SRCKEY         	 AS SubgroupSourceKey
		,SUBGRP_ID             	 AS SubgroupID
		,SUBGRP_NAME           	 AS SubgroupName
		,PARNT_GRP_SRCKEY      	 AS ParentGroupSourceKey
		,PARNT_GRP_ID          	 AS ParentGroupID
		,PARNT_GRP_NAME        	 AS ParentGroupName
		,CLIENT_STATE_CD       	 AS ClientStateCode
		,RNWL_MO_DAY_NUM       	 AS RenewalMonthDay
		,BILL_LVL_CD           	 AS BillLevelCode
		,ORIG_EFF_DT           	 AS OriginalEffectiveDate
		,REC_CNCL_DT           	 AS TermDate
		,RNSTMT_DT             	 AS ReinstatementDate
		,REC_CNCLN_ENTERD_DT   	 AS TermEnteredDate
		,CNCLN_RSN_CD          	 AS CancelReasonCode
		,CNCLN_RSN_DESC        	 AS CancelReasonDescription
		,EXPLAN_CD             	 AS ExplanationCode
		,EXPLAN_DESC           	 AS ExplanationDescription
		--,TERM_DT               	 AS TermDate	--dup of REC_CNCL_DT
		,POLICY_NUM            	 AS PolicyNumber
		,GRP_POLICY_NAME       	 AS PolicyName
		,FAX_NUM               	 AS FaxNumber
		,FAX_EXT               	 AS FaxExtension
		,EMAIL                 	 AS EmailAddress
		,CLIENT_ID             	 AS ClientID
		,CLIENT_NAME           	 AS ClientIDName
		,VIP_TYPE_CD           	 AS VIP_TypeCode
		,VIP_TYPE_DESC         	 AS VIP_TypeDescription
		,MEMB_REL_ENT_ID       	 AS MemberRelatedEntityID
		,MEMB_REL_ENT_NAME     	 AS MemberRelatedEntityName
		,MKTG_REL_ENT_ID       	 AS MarketingRelatedEntityID
		,MKTG_REL_ENT_NAME     	 AS MarketingRelatedEntityName
		,SRVC_ENT_REL_ID       	 AS MarketingServiceRelatedEntityID
		,SRVC_ENT_REL_NAME     	 AS MarketingServiceRelatedEntityName
		,GRP_PRIOR_ANVRSRY_DT  	 AS GroupPriorAnniversaryDate
		,GRP_CURR_ANVRSRY_DT   	 AS GroupCurrentAnniversaryDate
		,GRP_NEXT_ANVRSRY_DT   	 AS GroupNextAnniversaryDate
		,CONTRACT_ANCHOR_DT    	 AS ContractAnchorDate
		,PLAN_MATERIALS_SENT_DT	 AS PlanMaterialsSentDate
		,CONTACT_LAST_NAME     	 AS ContactLastName
		,CONTACT_FIRST_NAME    	 AS ContactFirstName
		,CONTACT_MID_INIT      	 AS ContactMiddleInitial
		,INS_AUDIT_KEY         	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY         	 AS UpdateDimAuditKey
		,RENEW_MONTH           	 AS RenewalMonth
		,AREA_CD               	 AS GroupStateCode	--jrh, no the state specific to address but to where the group is getting coverage
		,AREA_DESC             	 AS GroupStateName
		,BUS_TYPE              	 AS BusinessType
		,BUS_LINE              	 AS BusinessLine
		,BUS_CLIENT            	 AS BusinessClient
		,GRP_EMP_ID_NUM        	 AS GroupTaxID	--jrh, is this the Tax ID? Maybe? Yes, ti is!
		,INDUST_CD as IndustryCode	--New as part of the Group Yearmo DM (Analytics Data Mart, SAS-> SQL project
		,INDUST_NAME as IndustryName
		,SIC_CD as SIC_Code	--New as part of the Group Yearmo DM (Analytics Data Mart, SAS-> SQL project
		,SIC_NAME as SIC_Name	--New as part of the Group Yearmo DM (Analytics Data Mart, SAS-> SQL project
		,POLICY_ORIG_EFF_DT as PolicyOriginalEffectiveDate
		
	FROM dbo.GROUP_SUBGRP_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimHIOS 
GO
CREATE VIEW dw.vwDimHIOS AS

	SELECT 
		 HIOS_KEY         	 AS DimHIOS_Key
		,EXCHANGE_ID      	 AS ExchangeID
		,EXCHANGE_NAME    	 AS ExchangeName
		,CHANNEL_ID       	 AS ChannelID
		,CHANNEL_NAME     	 AS ChannelName
		,HIOS_PLAN_ID     	 AS HIOS_PlanID
		,HIOS_PLAN_NAME   	 AS HIOS_PlanName
		,NETWORK_ID       	 AS NetworkID
		,NETWORK_NAME     	 AS NetworkName
		,METAL_CD         	 AS MetalCode
		,METAL_DESC       	 AS MetalDescription
		,PLAN_TYPE_CD     	 AS PlanTypeCode
		,PLAN_TYPE_DESC   	 AS PlanTypeDescription
		,IN_OUT_EXCH_CD   	 AS InOrOutExchangeCode
		,IN_OUT_EXCH_DESC 	 AS InOrOutExchangeDescription
		,SPONSOR_TYPE_CD  	 AS SponsorTypeCode
		,SPONSOR_TYPE_DESC	 AS SponsorTypeDescription
		,PROD_ID          	 AS ProductID
		,EFF_DATE         	 AS EffectiveDate
		,TERM_DATE        	 AS TermDate
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
		,[EXCHANGE_CERTIFIED_IND] as ExchangeCertifiedFlag
	FROM dbo.HIOS_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimHoldAccount
GO
CREATE VIEW dw.vwDimHoldAccount AS

	SELECT 
		 HOLD_ACCT_KEY   AS DimHoldAccountKey
		,HOLD_ACCT_CD  	 AS ReceiptHoldAccountCode
		,HOLD_ACCT_USER	 AS ReceiptHoldAccountUser
		,HOLD_ACCT_DESC	 AS ReceiptHoldAccountDescription
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
	FROM dbo.HOLD_ACCT_DIM

GO

-- JRH - reviewed 3/18/2019
-- MPA - updated 4/30/2020
DROP VIEW IF EXISTS dw.vwDimHospital
GO 
CREATE VIEW dw.vwDimHospital AS

	SELECT 
		 HOSPITAL_KEY   	 AS DimHospitalKey
		,BILL_CLASS_CD  	 AS BillClassificationCode
		,BILL_DESC      	 AS BillDescription
		,FACL_TYPE_CD   	 AS FacilityTypeCode
		,BILL_FREQ_CD   	 AS BillFrequencyCode
		,BILL_FREQ_DESC 	 AS BillFrequencyDescription
		,ADM_TYPE_CD    	 AS AdmitTypeCode
		,ADM_TYPE_DESC  	 AS AdmitTypeDescription
		,DISCH_STS_CD   	 AS DischargeStatusCode
		,DISCH_STS_DESC 	 AS DischargeStatusDescription
		,DRG_APPLIED_IND	 AS DRG_PricingAppliedFlag
		,ADM_DT         	 AS AdmitDate
		,DISCH_DT       	 AS DischargeDate
		,INS_AUDIT_KEY  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY  	 AS UpdateDimAuditKey
		,ADM_HR         	 AS AdmitHour
		,DISCH_HR       	 AS DischargeHour
		,STMNT_FROM_DT  	 AS StatementFromDate
		,STMNT_TO_DT    	 AS StatementToDate
		,BILL_TYPE			 AS BillTypeCode
		,FACL_TYPE_DESC		 AS FacilityTypeDescription
		,BILL_CLASS_DESC	 AS BillClassificationDescription
	FROM dbo.HOSPITAL_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimICD_Procedure
GO 
CREATE VIEW dw.vwDimICD_Procedure AS

	SELECT 
		 ICD_PROC_KEY    	 AS DimICD_ProcedureKey
		,ICD_PROC_CD     	 AS ICD_ProcedureCode
		,ICD_PROC_DESC   	 AS ICD_ProcedureDescription
		,ICD_PROC_VERSION	 AS ICD_ProcedureVersion
		,INS_AUDIT_KEY   	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY   	 AS UpdateDimAuditKey
	FROM dbo.ICD_PROC_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimInsightDataSource
GO 
CREATE VIEW dw.vwDimInsightDataSource AS

	SELECT 
		 INSIGHT_DATA_SRC_KEY  	 AS InsightDataSourceKey
		,DATA_SRC_CD           	 AS DataSourceCode
		,DATA_SRC_NAME         	 AS DataSourceName
		,INTERMED_DATA_SRC_CD  	 AS IntermediateDataSourceCode
		,INTERMED_DATA_SRC_NAME	 AS IntermediateDataSourceName
		,INS_AUDIT_KEY         	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY         	 AS UpdateDimAuditKey
	FROM dbo.INSIGHT_DATA_SRC_DIM

GO

-- JRH - reviewed 3/20/2019
DROP VIEW IF EXISTS dw.vwDimInsight 
GO
CREATE VIEW dw.vwDimInsight AS

	SELECT 
		 INSIGHT_KEY               	 AS DimInsightKey
		,INSIGHT_DEF_SRCKEY        	 AS InsightDefintionSourceKey
		,INSIGHT_INSTANCE_SRCKEY   	 AS InsightInstanceSourceKey
		,INSIGHT_PROCESS_GRP_SRCKEY	 AS InsightProcessGroupSourceKey
		,INSIGHT_ABRV              	 AS InsightAbbreviation
		,INSIGHT_NAME_SHORT        	 AS InsightNameShort
		,INSIGHT_NAME              	 AS InsightName
		,INSIGHT_DESC              	 AS InsightDescription
		,INSIGHT_CATEGORY          	 AS InsightCategory
		,INSIGHT_PROCESS_GRP       	 AS InsightProcessGroup
		,PROVIDER_ROLE             	 AS ProviderRole
		,PROV_LVL                  	 AS ProviderLevel
		,MEM_LVL                   	 AS MemberLevel
		,PERIOD_DT_NAME            	 AS PeriodDatetName
		,PERIOD_QLFR_DT_NAME       	 AS PeriodQualifierDtName
		,INSIGHT_SUB_CAT_1_NAME    	 AS InsightSubcategory1Name
		,INSIGHT_SUB_CAT_2_NAME    	 AS InsightSubcategory2Name
		,INSIGHT_SUB_CAT_3_NAME    	 AS InsightSubcategory3Name
		,INSIGHT_SUB_CAT_4_NAME    	 AS InsightSubcategory4Name
		,INSIGHT_SUB_CAT_5_NAME    	 AS InsightSubcategory5Name
		,RESULT_NUM_NAME           	 AS ResultNumeratorName
		,RESULT_DEN_NAME           	 AS ResultDenominatorName
		,RESULT_TEXT_NAME          	 AS ResultTextName
		,RESULT_DATE_NAME          	 AS ResultDateName
		,RESULT_NBR_NAME           	 AS ResultNumberName
		,RESULT_TYPE               	 AS ResultType
		,RESULT_TYPE_DESC          	 AS ResultTypeDescription
		,INSIGHT_EFF_DT            	 AS InsightEffectiveDate
		,INSIGHT_TERM_DT           	 AS InsightTermDate
		,IS_CURRENT_IND            	 AS CurrentIndicatorFlag
		,INS_AUDIT_KEY             	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY             	 AS UpdateDimAuditKey
		,DAL_DEFAULT_VALUE         	 AS DalDefaultValue
	FROM dbo.INSIGHT_DIM

GO

-- JRH - reviewed 3/20/2019
DROP VIEW IF EXISTS dw.vwFactInsight 
GO
CREATE VIEW dw.vwFactInsight AS

	SELECT 
		 INSIGHT_FACT_KEY        	 AS FactInsightKey
		,INSIGHT_SRCKEY          	 AS InsightSourceKey
		,INSIGHT_KEY             	 AS DimInsightKey
		,INSIGHT_RUN_KEY         	 AS DimInsightRunKey
		,INSIGHT_SUBMODEL_IND_KEY	 AS DimInsightSubmodelIndicatorKey
		,INSIGHT_SUB_CAT_KEY     	 AS DimInsightSubcategoryKey
		,INSIGHT_DATA_SRC_KEY    	 AS DimInsightDataSourceKey
		,RUN_DT_KEY              	 AS RunDimDateKey
		,RUN_DTTIME              	 AS RunDateTime
		,REPORT_YEARMO           	 AS ReportYearMonth
		,PERIOD_START_DT_KEY     	 AS PeriodStartDimDateKey
		,PERIOD_END_DT_KEY       	 AS PeriodEndDimDateKey
		,PERIOD_QLFR_DT_KEY      	 AS PeriodQualifierDimDateKey
		,PERIOD_KEY              	 AS DimPeriodKey
		,RESULT_NUM              	 AS ResultNumerator
		,RESULT_DEN              	 AS ResultDenonminator
		,RESULT_TEXT             	 AS ResultText
		,RESULT_DATE             	 AS ResultDate
		,RESULT_NBR              	 AS ResultNumber
		,RESULT_EFF_DT           	 AS ResultEffectiveDate
		,RESULT_TERM_DT          	 AS ResultTerminationDate
		,IS_CURRENT_IND          	 AS CurrentFlag
		,INSIGHT_MEM_ATT_KEY     	 AS DimInsightMemberAttributeKey
		,INSIGHT_PROV_ATT_KEY    	 AS DimInsightProviderAttributeKey
		,UPD_AUDIT_KEY           	 AS UpdateDimAuditKey
		,INS_AUDIT_KEY           	 AS InsertDimAuditKey
	FROM dbo.INSIGHT_FACT

GO


-- JRH - reviewed 3/20/2019
DROP VIEW IF EXISTS dw.vwDimInsightMemberAttribute 
GO
CREATE VIEW dw.vwDimInsightMemberAttribute AS

	SELECT 
		 INSIGHT_MEM_ATT_KEY         	 AS DimInsightMemberAttributeKey
		,MEM_LVL                     	 AS MemberLevel
		,MEM_DT_KEY                  	 AS MemberDimDateKey
		,MEM_LVL_KEY                 	 AS MemberLevelDimKey		-- bv, 4/1, this makes reference to a dimension but doesn't specify the dimension
		,MEM_KEY                     	 AS DimMemberKey
		,MEDICAID_KEY                	 AS DimMedicaidKey
		,MED_PROD_KEY                	 AS MedicalDimProductKey
		,PLAN_KEY                    	 AS DimPlanKey
		,GRP_SUBGRP_KEY              	 AS DimGroupSubgroupKey
		,BUS_SEG_SHORT_KEY           	 AS DimBusinessSegmentShortKey
		,PCP_ASGN_PROV_KEY           	 AS PCP_AssignedDimProviderKey
		,PCP_ASGN_GRP_PROV_KEY       	 AS PCP_AssignedGroupDimProviderKey
		,PCP_ASGN_SUPER_GRP_PROV_KEY 	 AS PCP_AssignedDimProviderSupergroupKey
		,PCP_ATT_PROV_KEY            	 AS PCP_AttributedDimProviderKey
		,PCP_ATT_GRP_PROV_KEY        	 AS PCP_AttributedGroupDimProviderKey
		,PCP_ATT_SUPER_GRP_PROV_KEY  	 AS PCP_AttributedDimProviderSupergroupKey
		,PCP_FINAL_PROV_KEY          	 AS PCP_FinalDimProviderKey
		,PCP_FINAL_GRP_PROV_KEY      	 AS PCP_FinalGroupDimProviderKey
		,PCP_FINAL_SUPER_GRP_PROV_KEY	 AS PCP_FinalDimProviderSupergroupKey
		,PDP_ASGN_PROV_KEY           	 AS PDP_AssignedDimProviderKey
		,PDP_ASGN_GRP_PROV_KEY       	 AS PDP_AssignedGroupDimProviderKey
		,PDP_ASGN_SUPER_GRP_PROV_KEY 	 AS PDP_AssignedDimProviderSupergroupKey
		,PMHP_ASGN_PROV_KEY          	 AS PMHP_AssignedDimProviderKey
		,PMHP_ASGN_GRP_PROV_KEY      	 AS PMHP_AssignedGroupDimProviderKey
		,PMHP_ASGN_SUPER_GRP_PROV_KEY	 AS PMHP_AssignedDimProviderSupergroupKey
		,MEM_ATT_EFF_DT              	 AS MemberAttributeEffectiveDate
		,MEM_ATT_TERM_DT             	 AS MemberAttributeTermDate
		,IS_CURRENT_IND              	 AS CurrentFlag
		,UPD_AUDIT_KEY               	 AS UpdateDimAuditKey
		,INS_AUDIT_KEY               	 AS InsertDimAuditKey
	FROM dbo.INSIGHT_MEM_ATT_DIM

GO
-- JRH - reviewed 3/20/2019
DROP VIEW IF EXISTS dw.vwDimInsightProviderAttribute
GO
CREATE VIEW dw.vwDimInsightProviderAttribute AS

	SELECT 
		INSIGHT_PROV_ATT_KEY	 AS DimInsightProviderAttributeKey
		,PROV_LVL           	 AS ProviderLevel
		,PROV_DT_KEY        	 AS ProviderDimDateKey
		,PROV_LVL_KEY       	 AS ProviderLevelDimKey		-- bv, 4/1, this makes reference to a dimension but doesn't specify the dimension
		,PROV_KEY           	 AS ProviderDimProviderKey
		,PROV_GRP_PROV_KEY  	 AS ProviderGroupDimProviderKey
		,SUPER_GRP_PROV_KEY 	 AS DimProviderSupergroupKey
		,PROV_ATT_EFF_DT    	 AS ProviderAttributeEffectiveDate
		,PROV_ATT_TERM_DT   	 AS ProviderAttributeTermDate
		,IS_CURRENT_IND     	 AS CurrentFlag
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
	FROM dbo.INSIGHT_PROV_ATT_DIM

GO
-- JRH - reviewed 3/20/2019
DROP VIEW IF EXISTS dw.vwDimInsightRun
GO
CREATE VIEW dw.vwDimInsightRun AS

	SELECT 
		 INSIGHT_RUN_KEY    	 AS DimInsightRunKey
		,PROCESS_GRP_RUN_ID 	 AS ProcessGroupRunID
		,INSIGHT_RUN_ID     	 AS InsightRunID
		,INSIGHT_RUN_SEQ    	 AS InsightRunSequenceNumber
		,RUN_TYPE           	 AS RunType
		,RUN_REASON         	 AS RunReason
		,IND_MAX_PRD_QLFR_DT	 AS MaxPeriodQualifierDateIndicator
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.INSIGHT_RUN_DIM

GO
-- JRH - reviewed 3/20/2019
DROP VIEW IF EXISTS dw.vwDimInsightSubmodelIndicator
GO
CREATE VIEW dw.vwDimInsightSubmodelIndicator AS

	SELECT 
		 INSIGHT_SUBMODEL_IND_KEY	 AS DimInsightSubmodelIndicatorKey
		,SUBMODEL_IND            	 AS SubmodelIndicator
		,INS_AUDIT_KEY           	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY           	 AS UpdateDimAuditKey
	FROM dbo.INSIGHT_SUBMODEL_IND_DIM

GO
-- JRH - reviewed 3/20/2019
DROP VIEW IF EXISTS dw.vwDimInsightSubcategory
GO 
CREATE VIEW dw.vwDimInsightSubcategory AS

	SELECT 
		 INSIGHT_SUB_CAT_KEY	 AS DimInsightSubcategoryKey
		,INSIGHT_SUB_CAT_1  	 AS InsightSubcategory1
		,INSIGHT_SUB_CAT_2  	 AS InsightSubcategory2
		,INSIGHT_SUB_CAT_3  	 AS InsightSubcategory3
		,INSIGHT_SUB_CAT_4  	 AS InsightSubcategory4
		,INSIGHT_SUB_CAT_5  	 AS InsightSubcategory5
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.INSIGHT_SUB_CAT_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimInpatientStayDisposition
GO 
CREATE VIEW dw.vwDimInpatientStayDisposition AS

	SELECT 
		 IPS_DISPOSITION_KEY 	 AS DimInpatientStayDispositionKey
		,FACILITY_DISPOSITION	 AS FacilityDisposition
		,DICHARGED           	 AS Dicharged
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.IPS_DISPOSITION_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwDimInpatientStayServiceType 
GO 
CREATE VIEW dw.vwDimInpatientStayServiceType AS

	SELECT 
		 IPS_SERVICE_TYPE_KEY	 AS DimInpatientStayServiceTypeKey
		,ADMIT_TYPE          	 AS AdmitType
		,LEVEL_OF_CARE       	 AS LevelOfCare
		,SUB_LEVEL_OF_CARE   	 AS SublevelOfCare
		,ER_ADMIT            	 AS ER_AdmitFlag
		,MATERNITY_STAY      	 AS MaternityStayFlag
		,THIRD_PARTY         	 AS ThirdPartyType
		,FACILITY_CONTRACT   	 AS FacilityContract
		,LACE_SCORE				 AS	LACE_Score
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey

	FROM dbo.IPS_SERVICE_TYPE_DIM

GO

-- JRH - reviewed 3/18/2019
DROP VIEW IF EXISTS dw.vwFactInpatientStay 
GO
CREATE VIEW dw.vwFactInpatientStay AS

	SELECT 
		 IP_STAY_SRCKEY                   	 AS InpatientStaySourceKey
		,IP_NUMBER                       	 AS InpatientNumber
		,IP_REVIEW_NUM                   	 AS InpatientReviewNumber
		,ASSOCIATED_PA_NUMBER            	 AS AssociatedPreAuthorizationNumber
		,MEM_KEY                         	 AS DimMemberKey
		,GRP_KEY                         	 AS GroupDimGroupSubgroupKey
		,GRP_SUBGRP_KEY                  	 AS DimGroupSubgroupKey
		,BUS_SEG_KEY                     	 AS DimBusinessSegmentDetailKey
		,IPS_SERVICE_TYPE_KEY            	 AS DimInpatientStayServiceTypeKey
		,IPS_DISPOSITION_KEY             	 AS DimInpatientStayDispositionKey
		,UM_STATUS_KEY                   	 AS DimUM_StatusKey
		,UM_DECISION_KEY                 	 AS DimUM_DecisionKey
		,UM_SOURCE_KEY                   	 AS DimUM_SourceKey
		,ADMIT_PROV_KEY                  	 AS AdmitDimProviderKey
		,ADMIT_FAC_PROV_KEY              	 AS AdmitFacilityDimProviderKey  --bv, 4/1, I think this AdmitFacilityDimProviderKey case based on the data dictionary although the column names don't match perfectly
																			 -- between this and the data dictionary
		,PRIM_DIAG_KEY                   	 AS PrimaryDimDiagnosisKey
		,DISCH_DIAG_KEY                  	 AS DischargeDimDiagnosisKey
		,ADMIT_DT_KEY                    	 AS AdmitDimDateKey
		,DISCH_DT_KEY                    	 AS DischargeDimDateKey
		,AUTHOR_USER_KEY                 	 AS AuthorDimUserKey
		,DECISION_USER_KEY               	 AS DecisionDimUserKey
		,NURSE_USER_KEY                  	 AS NurseDimUserKey
		,ANALYST_USER_KEY                	 AS AnalystDimUserKey
		,CASE_MGR_USER_KEY               	 AS CaseManagerDimUserKey
		,RECEIVED_PST_DT_KEY             	 AS ReceivedPST_DimDateKey
		,RECEIVED_PST_DTTIME             	 AS ReceivedPST_DateTime
		,RECEIVED_PST_TIME_ZONE_KEY      	 AS ReceivedPST_DimTimeZoneKey
		,CREATED_PST_DT_KEY              	 AS CreatedPST_DimDateKey
		,CREATED_PST_DTTIME              	 AS CreatedPST_DateTime
		,CREATED_PST_TIME_ZONE_KEY       	 AS CreatedPST_DimTimeZoneKey
		,DECISION_PST_DT_KEY             	 AS DecisionPST_DimDateKey
		,DECISION_PST_DTTIME             	 AS DecisionPST_DateTime
		,DECISION_PST_TIME_ZONE_KEY      	 AS DecisionPST_DimTimeZoneKey
		,COMPLETED_PST_DT_KEY            	 AS CompletedPST_DimDateKey
		,COMPLETED_PST_DTTIME            	 AS CompletedPST_DateTime
		,COMPLETED_PST_TIME_ZONE_KEY     	 AS CompletedPST_DimTimeZoneKey
		,VERBAL_NOTIF_PST_DT_KEY         	 AS VerbalNotificationPST_DimDateKey
		,VERBAL_NOTIF_PST_DTTIME         	 AS VerbalNotificationPST_DateTime
		,VERBAL_NOTIF_PST_TIME_ZONE_KEY  	 AS VerbalNotificationPST_DimTimeZoneKey
		,RECEIVED_LOCAL_DT_KEY           	 AS ReceivedLocalDimDateKey
		,RECEIVED_LOCAL_DTTIME           	 AS ReceivedLocal_DateTime
		,RECEIVED_LOCAL_TIME_ZONE_KEY    	 AS ReceivedLocalDimTimeZoneKey
		,CREATED_LOCAL_DT_KEY            	 AS CreatedLocalDimDateKey
		,CREATED_LOCAL_DTTIME            	 AS CreatedLocal_DateTime
		,CREATED_LOCAL_TIME_ZONE_KEY     	 AS CreatedLocalDimTimeZoneKey
		,DECISION_LOCAL_DT_KEY           	 AS DecisionLocalDimDateKey
		,DECISION_LOCAL_DTTIME           	 AS DecisionLocalDttime
		,DECISION_LOCAL_TIME_ZONE_KEY    	 AS DecisionLocalDimTimeZoneKey
		,COMPLETED_LOCAL_DT_KEY          	 AS CompletedLocalDimDateKey
		,COMPLETED_LOCAL_DTTIME          	 AS CompletedLocal_DateTime
		,COMPLETED_LOCAL_TIME_ZONE_KEY   	 AS CompletedLocalDimTimeZoneKey
		,VERBAL_NOTIF_LOCAL_DT_KEY       	 AS VerbalNotificationLocalDimDateKey
		,VERBAL_NOTIF_LOCAL_DTTIME       	 AS VerbalNotificationLocal_DateTime
		,VERBAL_NOTIF_LOCAL_TIME_ZONE_KEY	 AS VerbalNotificationLocalDimTimeZoneKey
		,REQ_LOS                         	 AS RequestedLengthOfStay
		,APPROVED_LOS                    	 AS ApprovedLengthOfStay
		,ACTUAL_FULL_LOS                 	 AS ActualFullLengthOfStay
		,HRS_BTWN_REC_COMPLETE           	 AS HoursBetweenReceivedAndComplete
		,INS_AUDIT_KEY                   	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY                   	 AS UpdateDimAuditKey
	FROM dbo.IP_STAY_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimLabTest 
GO 
CREATE VIEW dw.vwDimLabTest AS

	SELECT 
		 LAB_TEST_KEY          	 AS DimLabTestKey
		,LAB_TEST_CD           	 AS LabTestCode
		,LAB_TEST_NAME         	 AS LabTestName
		,LAB_TEST_CD_TYPE      	 AS LabTestCodeType
		,LAB_TEST_UNIT_MEAS    	 AS LabTestUnitOfMeasure
		,LAB_TEST_ABNORMAL_FLAG	 AS LabTestAbnormalCode		-- bv, 4/1, not an indicator
		,INS_AUDIT_KEY         	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY         	 AS UpdateDimAuditKey
	FROM dbo.LAB_TEST_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimLetter
GO
CREATE VIEW dw.vwDimLetter AS

	SELECT 
		 LETTER_KEY      	 AS DimLetterKey
		,LETTER_ID       	 AS LetterID
		,LETTER_DESC     	 AS LetterDescription
		,LETTER_TYPE_CD  	 AS LetterTypeCode
		,GENRN_MTHD_CD   	 AS GenerationMethodCode
		,LETTER_TYPE_DESC	 AS LetterTypeDescription
		,INS_AUDIT_KEY   	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY   	 AS UpdateDimAuditKey
  FROM dbo.LETTER_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactLetter
GO
CREATE VIEW dw.vwFactLetter AS

	SELECT 
		 LETTER_KEY        	 AS DimLetterKey
		,MEM_KEY           	 AS DimMemberKey
		,BILLENT_KEY       	 AS DimBillingEntityKey
		,CREAT_DT_KEY      	 AS CreatedDimDateKey
		,SEQ_NUM           	 AS SequenceNumber
		,PRT_DT_KEY        	 AS PrintedDimDateKey
		,COV_DUE_DT_KEY    	 AS CoverageDueDimDateKey
		,LETTER_MAIL_DT_KEY	 AS MailedDimDateKey
		,GRP_SUBGRP_KEY    	 AS DimGroupSubgroupKey
		,REQ_USER_KEY      	 AS RequestedDimUserKey
		,ATTACH_SOURCE_ID  	 AS AttachmentSourceID	--jrh, ?? not in DD
		,ATTACH_DEST_ID    	 AS AttachmentDestinationID	--jrh, ?? not in DD
		,ATTACH_DESC       	 AS AttachmentDescription	--jrh, ?? not in DD
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.LETTER_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimLineOfBusiness 
GO
CREATE VIEW dw.vwDimLineOfBusiness AS

	SELECT 
		 LOB_KEY      	 AS DimLineOfBusinessKey
		,LOB_ID       	 AS LOB_ID
		,LOB_DESC     	 AS LOB_Description
		,LOB_TYPE_CD  	 AS LOB_TypeCode
		,PAYOR_ID     	 AS PayorID
		,PAYOR_NAME   	 AS PayorName
		,AREA_CD      	 AS StateCode
		,AREA_DESC    	 AS StateName
		,BUS_TYPE     	 AS BusinessType
		,BUS_LINE     	 AS BusinessLine
		,BUS_CLIENT   	 AS BusinessClient
		,CLIENT_ID    	 AS ClientID
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.LINEOFBUS_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimLOINC
GO
CREATE VIEW dw.vwDimLOINC AS
	
	SELECT 
		 LOINC_KEY    	 AS DimLOINC_Key
		,LOINC_CD     	 AS LOINC_Code
		,LOINC_DESC   	 AS LOINC_Description
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
  FROM dbo.LOINC_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimMedicaid 
GO
CREATE VIEW dw.vwDimMedicaid AS

	SELECT 
		 MEDICAID_KEY      	 AS DimMedicaidKey
		,PHP_CD            	 AS PHP_Code
		,PHP_DESC          	 AS PHP_Description
		,RATE_CATEGORY_CD  	 AS RateCategoryCode
		,RATE_CATEGORY_DESC	 AS RateCategoryDescription
		,PERC_CD           	 AS PERC_Code
		,PERC_DESC         	 AS PERC_Description
		,SNRG_CD           	 AS SNRG_Code
		,SNRG_DESC         	 AS SNRG_Description
		,FOSTER_ADOPT_IND  	 AS FosterAdoptedIndicator
		,ICCS_ENCC_IND     	 AS ICCS_ENCC_MemberFlag
		,APD_IND           	 AS APD_MemberFlag
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
		,case left(PHP_CD,1)
			when 'A' then 'A'
			when 'E' then 'B'
			when 'J' then 'E'
			when 'N' then 'G'
			else ''
		end as CCO_TypeCode
		,case left(PHP_CD,1)
			when 'A' then 'Physical, Behavioral and Oral Health'
			when 'E' then 'Physical and Behavioral Health'
			when 'J' then 'Behavioral Health Only'
			when 'N' then 'Behavioral and Oral Health'
			else ''
		end as CCO_TypeCodeDescription
	FROM dbo.MEDICAID_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimMedicareEvent 
GO
CREATE VIEW dw.vwDimMedicareEvent AS

	SELECT 
		 MEDICARE_EVENT_KEY         	 AS DimMedicareEventKey
		,MEDICARE_EVENT_CD          	 AS MedicareEventCode
		,MEDICARE_EVENT_DESC        	 AS MedicareEventDescription
		,ELECTION_TYPE_CD           	 AS ElectionTypeCode
		,ELECTION_TYPE_DESC         	 AS ElectionTypeDescription
		,RISK_ADJ_FACTOR_TYPE_CD    	 AS RiskAdjustmentFactorTypeCode
		,RISK_ADJ_FACTOR_TYPE_DESC  	 AS RiskAdjustmentFactorTypeDescription
		,PREM_WITHHOLD_OPT_CD       	 AS PremiumWithholdOptionCode
		,PREM_WITHHOLD_OPT_DESC     	 AS PremiumWithholdOptionDescription
		,PRIOR_COMRCL_OVER_RIDE_CD  	 AS PriorCommercialOverrideCode
		,PRIOR_COMRCL_OVER_RIDE_DESC	 AS PriorCommercialOverrideDescription
		,ENROLLMENT_SRC_CD          	 AS EnrollmentSourceCode
		,ENROLLMENT_SRC_DESC        	 AS EnrollmentSourceDescription
		,RX_GROUP_CD                	 AS RxGroupCode
		,RX_GROUP_DESC              	 AS RxGroupDescription
		,RX_BIN_CD                  	 AS RxBinCode
		,RX_BIN_DESC                	 AS RxBinDescription
		,RX_PCN_CD                  	 AS RxPCN_Code
		,RX_PCN_DESC                	 AS RxPCN_Description
		,RX_COB_IND                 	 AS RxCOB_Indicator
		,RX_COB_BIN_CD              	 AS RxCOB_BinCode
		,RX_COB_BIN_DESC            	 AS RxCOB_BinDescription
		,RX_COB_PCN_CD              	 AS RxCOB_PCN_Code
		,RX_COB_PCN_DESC            	 AS RxCOB_PCN_Description
		,SUBSIDY_LVL_CD             	 AS PartDSubsidyLevelCode
		,SUBSIDY_LVL_DESC           	 AS PartDSubsidyLevelDescription
		,COPAY_CAT_CD               	 AS CopayCategoryCode
		,COPAY_CAT_DESC             	 AS CopayCategoryDescription
		,INS_AUDIT_KEY              	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY              	 AS UpdateDimAuditKey
	FROM dbo.MEDICARE_EVENT_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactMedicareEvent 
GO
CREATE VIEW dw.vwFactMedicareEvent AS

	SELECT 
		 MEM_KEY                        	 AS DimMemberKey
		,MEDICARE_EVENT_KEY             	 AS DimMedicareEventKey
		,EVENT_EFF_DT_KEY               	 AS EffectiveDimDateKey
		,EVENT_TERM_DT_KEY              	 AS TermDimDateKey
		,GRP_SUBGRP_KEY                 	 AS DimGroupSubgroupKey
		,MEDICARE_REGION_KEY            	 AS DimMedicareRegionKey
		,INPUT_DT_KEY                   	 AS InputDimDateKey
		,SIGNATURE_DT_KEY               	 AS SignatureDimDateKey
		,BILLING_GRP_KEY                	 AS BillingDimGroupSubgroupKey
		,PLAN_BENEFIT_KEY               	 AS DimPlanBenefitKey
		,HIC_NUM                        	 AS HIC_Num
		,PART_C_PREM_AMT                	 AS PartCPremiumAmount
		,PART_D_PREM_AMT                	 AS PartDPremiumAmount
		,NUM_OF_UNCOVER_MONTH           	 AS NumberOfUncoveredMonths
		,PART_D_RX_ID                   	 AS PartDRxID
		,RX_COB_ID                      	 AS RxCOB_ID
		,RX_COB_GROUP                   	 AS RxCOB_Group
		,LOW_INC_SBSDY_AMT              	 AS LowIncomeSubsidyAmount
		,LATE_ENROLL_PENALTY_AMT        	 AS LateEnrollmentPenaltyAmount
		,LATE_ENROLL_PENALTY_WAIV_AMT   	 AS LateEnrollmentPenaltyWaivedAmount
		,LATE_ENROLL_PENALTY_LOW_INC_AMT	 AS LateEnrollentPenaltyLowIncomeAmount
		,SEGMENT_ID                     	 AS SegmentID
		,MEDICARE_NUM                   	 AS MedicareNUmber
		,MBI_HICN_IND                   	 AS MBI_HICN_Code		--bv, 4/1, not an indicator
		,INS_AUDIT_KEY                  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY                  	 AS UpdateDimAuditKey
	FROM dbo.MEDICARE_EVENT_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimMedicareRegion 
GO 
CREATE VIEW dw.vwDimMedicareRegion AS

	SELECT 
  		 MEDICARE_REGION_KEY   	 AS DimMedicareRegionKey
		,MEDICARE_STATE_CD       	 AS MedicareStateCode
		,MEDICARE_STATE_DESC     	 AS MedicareStateDescription
		,MEDICARE_STATE_POSTAL_CD	 AS MedicareStatePostalCode
		,MEDICARE_COUNTY_CD      	 AS MedicareCountyCode
		,MEDICARE_COUNTY_DESC    	 AS MedicareCountyDescription
		,INS_AUDIT_KEY           	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY           	 AS UpdateDimAuditKey
	FROM dbo.MEDICARE_REGION_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimMember
GO
CREATE VIEW dw.vwDimMember AS

	SELECT 
		 MEM_KEY                 	 AS DimMemberKey
		,MEM_SRCKEY              	 AS MemberSourceKey
		,MEM_DERIVED_ID          	 AS MemberID
		,MEM_RECORD_NUM          	 AS MemberRecordNumber
		,SEX_CD                  	 AS SexCode
		,SSN                     	 AS SSN
		,BIRTH_DT                	 AS BirthDate
		,DEATH_DT                	 AS DeathDate
		,CASE_ID                 	 AS CaseID
		,RELAT_CD                	 AS RelationshipCode
		,RELAT_DESC              	 AS RelationshipDescription
		,COMP_RELAT_CD           	 AS ComprehensiveRelationshipCode
		,COMP_RELAT_DESC         	 AS ComprehensiveRelationshipDescription
		,SUFFIX                  	 AS MemberSuffix
		,SUB_SRCKEY              	 AS SubscriberSourceKey
		,SUB_ID                  	 AS SubscriberID
		,TITLE                   	 AS Title
		,FIRST_NAME              	 AS FirstName
		,LAST_FIRST_NAME         	 AS LastFirstName
		,LAST_NAME               	 AS LastName
		,MID_INIT                	 AS MiddleInitial
		,FULL_NAME               	 AS FullName
		,ADDR_LN_1               	 AS PhysicalAddressLine1
		,ADDR_LN_2               	 AS PhysicalAddressLine2
		,ADDR_LN_3               	 AS PhysicalAddressLine3
		,CITY_NAME               	 AS PhysicalCityName
		,STATE_CD                	 AS PhysicalStateCode
		,STATE_NAME              	 AS PhysicalStateName
		,POSTL_CD                	 AS PhysicalPostalCode
		,CNTY_CD                 	 AS PhysicalCountyCode
		,CNTY_NAME               	 AS PhysicalCountyName
		,LANG_CD                 	 AS LanguageCode
		,LANG_DESC               	 AS LanguageDescription
		,STUD_IND                	 AS StudentFlag
		,LST_STUD_VRFN_DT        	 AS LastStudentVerificationDate
		,SUB_HIRE_DT             	 AS SubscriberHireDate
		,SUB_ORIG_EFF_DT         	 AS SubscriberOriginalEffectiveDate
		,SUB_APPL_RCVD_DT        	 AS SubscriberApplicationReceivedDate
		,MEM_ADDED_DT            	 AS MemberAddedDate
		,EMP_IND                 	 AS EmployeeFlag
		,BILLENT_KEY             	 AS DimBillingEntityKey
		,MEDICAID_NUM            	 AS MedicaidNumber
		,MEDICARE_ELIG_IND       	 AS HasMedicareEligibility
		,CASE_MGT_IND            	 AS InCaseMangementFlag
		--,STS_CD                  	 AS StatusCode	--Jrh, Pretty sure these are not up to date
		--,STS_DESC                	 AS StatusDESC	--Jrh, Pretty sure these are not up to date
		,FAMILY_LINK_ID          	 AS FamilyLinkID
		,WORK_PHONE              	 AS WorkPhoneNumber
		,WORK_PHONE_EXT          	 AS WorkPhoneExtension
		,HANDICAP_CD             	 AS HandicapCode
		,HANDICAP_DESC           	 AS HandicapDescription
		,HANDICAP_EFF_DT         	 AS HandicapEffectiveDate
		,HANDICAP_TERM_DT        	 AS HandicapTermDate
		,HANDICAP_ORIG_CD        	 AS HandicapOriginalCode
		,HANDICAP_ORIG_DESC      	 AS HandicapOriginalDescription
		,HANDICAP_ORIG_EFF_DT    	 AS HandicapOriginalEffectiveDate
		,HANDICAP_ORIG_TERM_DT   	 AS HandicapOriginalTermDate
		,ORIG_EFF_DT             	 AS OriginalEffectiveDate
		,PREXIST_EFF_DT          	 AS PreexistingEffectiveDate
		,PREXIST_TERM_DT         	 AS PreexistingTermDate
		,PREV_PREXIST_EFF_DT     	 AS PreviousPreexistingEffectiveDate
		,PREV_PREXIST_TERM_DT    	 AS PreviousPreexistingTermDate
		,STU_TYPE_CD             	 AS StudentTypeCode
		,STU_TYPE_DESC           	 AS StuentTypeDescription
		--,SUB_VIP_CD              	 AS SubscriberVIP_Code	--jrh pretty much no data populated... not adding to the view
		--,SUB_VIP_DESC            	 AS SubscriberVIP_DESC	--jrh pretty much no data populated... not adding to the view
		,[USER_ID]                 	 AS ModifiedByUserID
		,LST_ADDR_UPDATE_DT      	 AS LastAddressUpdateDate
		,LST_MEM_UPDATE_DT       	 AS LastMemberUpdateDate
		--,DPNDT_COVG_CD           	 AS DependentCoverageCode	--jrh, not populated for any active members, removing
		--,DPNDT_COVG_DESC         	 AS DependentCoverageDESC	--jrh, not populated for any active members, removing
		,ID_CARD_REQUEST_DT      	 AS ID_CardRequestedDate
		--,ORIG_MEM_ID             	 AS OriginalMemberID	--jrh, rarely populated (3 active members), removing... can always add in later if need be
		,MARITAL_STS_CD          	 AS MaritalStatusCode
		,MARITAL_STS_DESC        	 AS MaritalStatusDescription
		--,MEM_APP_IMAGE           	 AS MemberApplicationImage	--jrh, not populated, removing
		,MEM_RESTRICTED_IND      	 AS RestrictedMemberFlag
		,APPLICANT_TYPE_CD       	 AS ApplicantTypeCode
		,APPLICANT_TYPE_DESC     	 AS ApplicantTypeDescription
		,EMAIL                   	 AS EmailAddress
		,PRIVACY_IND             	 AS PrivacyIndicator
		,PHONE                   	 AS PhoneNumber
		,PHONE_EXT               	 AS PhoneExtension
		,GRP_SRCKEY              	 AS GroupSourceKey
		,GRP_ID                  	 AS GroupID
		,MAIL_ADDR_LN_1          	 AS MailingAddressLine1
		,MAIL_ADDR_LN_2          	 AS MailingAddressLine2
		,MAIL_ADDR_LN_3          	 AS MailingAddressLine3
		,MAIL_CITY_NAME          	 AS MailingCityName
		,MAIL_STATE_CD           	 AS MailingStateCode
		,MAIL_STATE_NAME         	 AS MailingStateName
		,MAIL_POSTL_CD           	 AS MailingPostalCode
		,MAIL_CNTY_CD            	 AS MailingCountyCode
		,MAIL_CNTY_NAME          	 AS MailingCountyName
		,HIC_NUM                 	 AS HIC_Number
		,ORIG_HIC_NUM            	 AS OriginalHIC_Nubmer
		,MASTER_MEM_ID           	 AS MasterMemberID
		,RACE_FACETS_CD          	 AS RaceFacetsCode
		,RACE_FACETS_DESC        	 AS RaceFacetsDescription
		,RACE_CMS_CD             	 AS RaceCMS_Code
		,RACE_CMS_DESC           	 AS RaceCMS_Description
		,RACE_NCQA_CD            	 AS RaceNCQA_Code
		,RACE_NCQA_DESC          	 AS RaceNCQA_Description
		,RACE_OR_MCAID_CD        	 AS RaceOregonMedicaidCode
		,RACE_OR_MCAID_DESC      	 AS RaceOregonMedicaidDescription
		,RACE_EDI_CD             	 AS RaceEDI_Code
		,RACE_EDI_DESC           	 AS RaceEDI_Description
		--,PREG_DUE_DT             	 AS PregnancyDueDate
		,MEDICARE_NUM            	 AS MedicareNumber
		,MBI_HICN_IND            	 AS MBI_HICN_Indicator
		,REGIONAL_CARE_TEAM                     	 AS RegionalCareTeam
		,PERSNX_LS_CLSTR_CD      	 AS PersonicxClusterCode
		,PERSNX_LS_CLSTR_DESC    	 AS PersonicxClusterDescription
		,PERSNX_LS_GRP_CD        	 AS PersonicxGroupCode
		,PERSNX_LS_GRP_DESC      	 AS PersonicxGroupDescription
		,PERSNX_LS_INSUR_GRP_CD  	 AS PersonicsInsuranceGroupCode
		,PERSNX_LS_INSUR_GRP_DESC	 AS PersonicsInsuranceGroupDescription
		,GEO_MATCH_STS_CD        	 AS PhysicalGeoMatchStatusCode
		,LATT                    	 AS PhysicalLatitude
		,LONG                    	 AS PhysicalLongitude
		,MAIL_GEO_MATCH_STS_CD   	 AS MailingGeoMatchStatusCode
		,MAIL_LATT               	 AS MailingLatitude
		,MAIL_LONG               	 AS MailingLongitude
		,INS_AUDIT_KEY           	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY           	 AS UpdateDimAuditKey
		,SIMPLE_RELAT_CD			AS SimpleRelationshipCode
		,SIMPLE_RELAT_DESC			AS SimpleRelationshipDescription
		,MEM_AGE					AS MemberAge
		,GEO_MATCH_SCORE			AS GeoMatchScore
		,GEO_LEVEL					AS GeoLevel
		,CENSUS_ID					as CensusID
		,CENSUS_BLOCK				as CensusBlock
	-- this needs to point to the view rather than the table in order to preserve 
	-- the security model built into the MEMBER_DIM view that masks PHI
	FROM dbo.vwMEMBER_DIM

GO


-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactMemberMonthByProduct 
GO
CREATE VIEW dw.vwFactMemberMonthByProduct AS

	SELECT 
		 MEM_KEY                  	 AS DimMemberKey
		,SUB_KEY                  	 AS SubscriberDimMemberKey
		,GRP_SUBGRP_KEY           	 AS DimGroupSubgroupKey
		,PLAN_KEY                 	 AS DimPlanKey
		,PROD_KEY                 	 AS DimProductKey
		,CLASS_KEY                	 AS DimClassKey
		,YEAR_MONTH               	 AS YearMonth
		,YEAR_MONTH_DT_KEY        	 AS YearMonthDimDateKey
		,ELIG_START_DT            	 AS EligibilityStartDate
		,ELIG_START_DT_KEY        	 AS EligibilityStartDimDateKey
		,MEM_CNT                  	 AS Exposure
		,BUS_SEG_KEY              	 AS DimBusinessSegmentDetailKey
		,HIOS_KEY                 	 AS DimHIOS_Key
		,ASSIGNED_PCP_PROV_KEY    	 AS AssignedPCP_DimProviderKey
		,ASSIGNED_PCPGRP_PROV_KEY 	 AS AssignedPCP_GroupDimProviderKey
		,ATTRIB_PCP_PROV_KEY      	 AS AttributedPCP_DimProviderKey
		,ATTRIB_PCPGRP_PROV_KEY   	 AS AttributedPCP_GroupDimProviderKey
		,MONTH_EFF_DT_KEY         	 AS MonthEffectiveDimDateKey
		,MONTH_TERM_DT_KEY        	 AS MonthTermDimDateKey
		,MEDICAID_KEY             	 AS DimMedicaidKey
		,ASSIGNED_PDP_PROV_KEY    	 AS AssignedPDP_DimProviderKey
		,ASSIGNED_PDPGRP_PROV_KEY 	 AS AssignedPDP_GroupDimProviderKey
		,ASSIGNED_PMHP_PROV_KEY   	 AS AssignedPMHP_DimProviderKey
		,ASSIGNED_PMHPGRP_PROV_KEY	 AS AssignedPMHP_GroupDimProviderKey
		,SERVICE_AREA_KEY         	 AS DimServiceAreaKey
		,INS_AUDIT_KEY            	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY            	 AS UpdateDimAuditKey
		,GROUP_HIST_KEY				AS DimGroupHistoryKey
		,BEN_COV_KEY 				AS DimBenefitCoverageKey
		,MEMBER_ADDRESS_KEY 		AS DimMemberAddressKey
		,RATE_AREA_KEY				AS DimRatingAreaKey
		,ACTUARIAL_RISK_SCORE 		AS ActuarialRiskScore
		,PROSPECTIVE_RISK_SCORE 	AS ProspectiveRiskScore
		,DEMO_RISK_SCORE 			AS DemographicRiskScore
		,MEMBER_MONTH_KEY			AS DimMemberMonthKey
	FROM dbo.MEMBER_MONTH_FACT


GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimMMR 
GO
CREATE VIEW dw.vwDimMMR AS

	SELECT 
		 MMR_KEY                                	 AS DimMMR_Key
		,AGE_GRP_CD                             	 AS AgeGroupCode
		,AGE_GRP_DESC                           	 AS AgeGroupDescription
		,PIP_DCG_CD                             	 AS PIP_DCG_Code
		,ADJ_RSN_CD                             	 AS AdjustmentReasonCode
		,ADJ_RSN_DESC                           	 AS AdjustmentReasonDescription
		,CURR_MEDICAID_STS_CD                   	 AS CurrentMedicaidStatusCode
		,CURR_MEDICAID_STS_DESC                 	 AS CurrentMedicaidStatusDescription
		,RISK_ADJUSTER_AGE_GRP_CD               	 AS RiskAdjusterAgeGroupCode
		,RISK_ADJUSTER_AGE_GRP_DESC             	 AS RiskAdjusterAgeGroupDescription
		,RACE_CD                                	 AS RaceCode
		,RACE_DESC                              	 AS RaceDescription
		,RISK_ADJ_FACTOR_TYPE_CD                	 AS RiskAdjustmentFactorTypeCode					-- bv, 4/1, I think this should be Adjustment rather than Adjuster, jrh - yeah... i think i saw Adjuster in the Facets DD or HPXR one... Adjustment seems more logical as the name though
		,RISK_ADJ_FACTOR_TYPE_DESC              	 AS RiskAdjustmentFactorTypeDescription			-- bv, 4/1, I think this should be Adjustment rather than Adjuster
		,ORIG_RSN_ENTITLEMENT_CD                	 AS OriginalReasonForEntitlementCode
		,ORIG_RSN_ENTITLEMENT_DESC              	 AS OriginalReasonForEntitlementDescription
		,ENROLLMENT_SRC_CD                      	 AS EnrollmentSourceCode
		,ENROLLMENT_SRC_DESC                    	 AS EnrollmentSourceDescription
		,PART_D_LOW_INC_CD                      	 AS PartD_LowIncomeCode
		,PART_D_LOW_INC_DESC                    	 AS PartD_LowIncomeDescription
		,PART_D_LTERM_INST_CD                   	 AS PartD_LongTermInstitutionalCode
		,PART_D_LTERM_INST_DESC                 	 AS PartD_LongTermInstitutionalDescription
		,MEMBERSHIP_STS_CD                      	 AS MembershipStatusCode
		,MEMBERSHIP_STS_DESC                    	 AS MembershipStatusDescription
		,MEDICAID_DUAL_STS_CD                   	 AS MedicaidDualStatusCode
		,MEDICAID_DUAL_STS_DESC                 	 AS MedicaidDualStatusDescription
		,PART_D_RISK_ADJ_FACTOR_TYPE_CD         	 AS PartDRiskAdjustmentFactorTypeCode
		,PART_D_RISK_ADJ_FACTOR_TYPE_DESC       	 AS PartDRiskAdjustmentFactorTypeDescription
		,PART_D_RISK_FACTOR_TYPE_CD             	 AS PartDRiskFactorTypeCode
		,PART_D_RISK_FACTOR_TYPE_DESC           	 AS PartDRiskFactorTypeDescription
		,DEFAULT_RISK_FACTOR_CD                 	 AS DefaultRiskFactorCode
		,DEFAULT_RISK_FACTOR_DESC               	 AS DefaultRiskFactorDescription
		,ESRD_MSP_CD                            	 AS ESRD_MSP_Code
		,ESRD_MSP_DESC                          	 AS ESRD_MSP_Description
		,BENEFICIARY_DUAL_PART_D_ENROLL_STS_CD  	 AS BeneficiaryDualPartDEnrollmentStatusCode
		,BENEFICIARY_DUAL_PART_D_ENROLL_STS_DESC	 AS BeneficiaryDualPartDEnrollmentStatusDescription
		,AK_MMR_DIM                             	 AS DimMMR_AK
		,INS_AUDIT_KEY                          	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY                          	 AS UpdateDimAuditKey
	FROM dbo.MMR_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactMMR 
GO 
CREATE VIEW dw.vwFactMMR AS

	SELECT 
		 BILLING_GRP_KEY                  	 AS DimBillingGroupKey
		,FILE_RUN_DT_KEY                  	 AS FileRunDimDateKey
		,MEM_KEY                          	 AS DimMemberKey
		,GRP_SUBGRP_KEY                   	 AS DimGroupSubgroupKey
		,HIC_NUM                          	 AS HIC_Number
		,PAYMENT_DT_KEY                   	 AS PaymentDimDateKey
		,MMR_SEQ_NUM                      	 AS SequenceNumber
		,MEDICARE_REGION_KEY              	 AS DimMedicareRegionKey
		,PLAN_BENEFIT_KEY                 	 AS DimPlanBenefitKey
		,MMR_KEY                          	 AS DimMMR_Key
		,MMR_IND_KEY                      	 AS DimMMR_IndicatorKey
		,MMR_MEMBER_KEY                   	 AS DimMMR_MemberKey
		,PMTADJ_MSA_START_DT_KEY          	 AS PaymentStartDimDateKey
		,PMTADJ_MSA_END_DT_KEY            	 AS PaymentEndDimDateKey
		,RISK_ADJ_FACTOR_A                	 AS RiskAdjustmentFactorA
		,RISK_ADJ_FACTOR_B                	 AS RiskAdjustmentFactorB
		,NUM_PMTADJ_MONTH_PART_A          	 AS NumberOfPaymentMonthsPartA
		,NUM_PMTADJ_MONTH_PART_B          	 AS NumberOfPaymentMonthsPartB
		,DEMO_PMTADJ_RATE_A_AMT           	 AS DemographicPaymentRatePartA_Amount
		,DEMO_PMTADJ_RATE_B_AMT           	 AS DemographicPaymentRatePartB_Amount
		,RISK_ADJ_PMTADJ_RATE_A_AMT       	 AS RiskAdjustmentPaymentRatePartA_Amount
		,RISK_ADJ_PMTADJ_RATE_B_AMT       	 AS RiskAdjustmentPaymentRatePartB_Amount
		,LIS_PREM_SBSDY_AMT               	 AS LIS_PremiumSubsidyAmount
		,MSA_PART_A_DEPREC_AMT            	 AS MSA_PartA_DepreciationAmount
		,MSA_PART_B_DEPREC_AMT            	 AS MSA_PartB_DepreciationAmount
		,MSA_DEPREC_MONTH                 	 AS MSA_DepreciationMonth
		,PREV_DISABLE_RATIO               	 AS PreviousDisableRatio
		,SEGMENT_ID                       	 AS SegmentID
		,PART_C_BASICPREM_PART_A_AMT      	 AS PartC_BasicPremiumPartAAmount
		,PART_C_BASICPREM_PART_B_AMT      	 AS PartC_BasicPremiumPartBAmount
		,REBATE_PART_A_COSTSHAR_AMT       	 AS RebatePartA_CostShareAmount
		,REBATE_PART_B_COSTSHAR_AMT       	 AS RebatePartB_CostShareAmount
		,REBATE_PART_A_SUPLMENT_BEN_AMT   	 AS RebatePartA_SupplementalBenefitAmount
		,REBATE_PART_B_SUPLMENT_BEN_AMT   	 AS RebatePartB_SupplementalBenefitAmount
		,REBATE_PART_B_PREMRED_PART_A_AMT 	 AS RebatePartB_PremiumReductionPartAAmount
		,REBATE_PART_B_PREMRED_PART_B_AMT 	 AS RebatePartB_PremiumReductionPartBAmount
		,REBATE_PART_D_SUPLMENT_PART_A_AMT	 AS RebatePartD_SupplementalPartAAmount
		,REBATE_PART_D_SUPLMENT_PART_B_AMT	 AS RebatePartD_SupplementalPartBAmount
		,TOTAL_PART_A_MA_PMT_AMT          	 AS TotalPartA_MA_PaymentAmount
		,TOTAL_PART_B_MA_PMT_AMT          	 AS TotalPartB_MA_PaymentAmount
		,TOTAL_MA_PMT_AMT                 	 AS TotalMA_PaymentAmount
		,PART_D_RISK_ADJ_FACTOR           	 AS PartD_RiskAdjustmentFactor
		,PART_D_LOW_INC_MULTIPLIER        	 AS PartD_LowIncomeMultiplier
		,PART_D_LTERM_INST_MULTIPLIER     	 AS PartD_LongTermInstitutionalMultiplier
		,REBATE_PART_D_BASICPREM_RED_AMT  	 AS RebatePartD_BasicPremiumReductionAmount
		,PART_D_BASICPREM_AMT             	 AS PartD_BasicPremiumAmount
		,PART_D_DIR_SBSDY_PMT_AMT         	 AS PartD_DirectSubsidyPaymentAmount
		,REINS_SBSDY_AMT                  	 AS ReinsuranceSubsidyAmount
		,LINC_SBSDY_COSTSHARE_AMT         	 AS LowIncomeSubsidyCostShareAmount
		,TOTAL_PART_D_PMT_AMT             	 AS TotalPartD_PremiumAmount
		,NUM_PMTADJ_MONTH_PART_D          	 AS NumberOfPaymentMonthsPartD
		,PACE_PREM_ADDON_AMT              	 AS PACE_PremiumAddOnAmount
		,PACE_COSTSHAR_ADDON_AMT          	 AS PACE_CostSharingAmount
		,MEM_MONTH_PMTADJ_MTHD            	 AS MemberMonths
		,ENROLLMENT_STS_CNT               	 AS EnrollmentStatusCount
		,PART_C_FRAILTY_SCORE_FACTOR      	 AS PartC_FrailtyScoreFactor
		,MSP_FACTOR                       	 AS MSP_Factor
		,MSP_PART_A_RED_ADJ_AMT           	 AS MSP_PartA_ReductionAdjustmentAmount
		,MSP_PART_B_RED_ADJ_AMT           	 AS MSP_PartB_ReductionAdjustmentAmount
		,PART_D_COV_GAP_DISC_AMT          	 AS PartD_CoverageGapDiscountAmount
		,PART_A_MONTHLY_PMT_RATE_AMT      	 AS PartA_MonthlyPaymentRateAmount
		,PART_B_MONTHLY_PMT_RATE_AMT      	 AS PartB_MonthlyPaymentRateAmount
		,PART_D_MONTHLY_PMT_RATE_AMT      	 AS PartD_MonthlyPaymentRateAmount
		,MEDICARE_NUM                     	 AS MedicareNumber
		,MBI_HICN_IND                     	 AS MBI_HICN_Code	-- bv, 4/1, not an indicator
		,INS_AUDIT_KEY                    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY                    	 AS UpdateDimAuditKey
	FROM dbo.MMR_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimMMR_Indicator
GO
CREATE VIEW dw.vwDimMMR_Indicator AS

	SELECT 
		 MMR_IND_KEY                     	 AS DimMMR_IndicatorKey
		,PART_A_ENTITLEMENT_IND          	 AS PartA_EntitlementIndicator
		,PART_B_ENTITLEMENT_IND          	 AS PartB_EntitlementIndicator
		,HOSPICE_IND                     	 AS HospiceIndicator
		,ESRD_IND                        	 AS ESRD_Indicator
		,AGED_DISABLED_MSP_IND           	 AS AgedDisabledMSP_Indicator
		,INSTITUTIONAL_IND               	 AS InstitutionalIndicator
		,NURSING_HOME_CERT_IND           	 AS NursingHomeCertifiableIndicator
		,LONG_TERM_INST_IND              	 AS LongTermInstitutionalIndicator
		,DE_MINIMIS_IND                  	 AS DeMinimisIndicator
		,FRAILTY_IND                     	 AS FrailtyIndicator
		,LAG_IND                         	 AS LagIndicator
		,EMP_GRP_IND                     	 AS EmployerGroupIndicator
		,OUT_AREA_IND                    	 AS OutOfAreaIndicator
		,NEW_BENEFICIARY_MEDICAID_STS_IND	 AS NewBeneficiaryMedicaidStatusIndicator
		,MEDICAID_IND                    	 AS MedicaidIndicator
		,INS_AUDIT_KEY                   	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY                   	 AS UpdateDimAuditKey
	FROM dbo.MMR_IND_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimMMR_Member
GO
CREATE VIEW dw.vwDimMMR_Member AS

	SELECT
		 MMR_MEMBER_KEY	 AS DimMMR_MemberKey
		,HIC_NUM       	 AS HIC_Number
		,SURNAME       	 AS Surname
		,FIRST_INIT    	 AS FirstInitital
		,SEX_CD        	 AS SexCode
		,BIRTH_DT      	 AS BirthDate
		,ORIG_EFF_DT   	 AS OriginalEffectiveDate	-- bv, 4/1, I think it should be OriginalEffectiveDate
		,LAST_EFF_DT   	 AS LastEffectiveDate	-- bv, 4/1, I think it should be LastEffectiveDate
		,TERM_DT       	 AS TermDate
		,MEDICARE_NUM  	 AS MedicareNumber
		,MBI_HICN_IND  	 AS MBI_HICN_Code	-- bv, 4/1, not an indicator
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
	FROM dbo.MMR_MEMBER_DIM

GO

-- JRH - reviewed 3/19/2019
--not in dd... not sure on a couple fields
DROP VIEW IF EXISTS dw.vwDimNetworkAgreement
GO
CREATE VIEW dw.vwDimNetworkAgreement AS

	SELECT 
		 NTWK_AGRMNT_KEY          	 AS DimNetworkAgreementKey
		,PROV_SRCKEY              	 AS ProviderSourceKey
		,NATL_PROV_ID             	 AS NPI
		,TAX_ID                   	 AS TaxID
		,NETWORK_ID               	 AS NetworkID
		,NETWORK_NAME             	 AS NetworkName
		,PRICING_ID               	 AS PricingID
		,PRICING_DESC             	 AS PricingDescription
		,GRP_ID                   	 AS GroupID
		,LEGACY_PLUS_DOMESTIC_IND 	 AS LegacyPlusDomesticIndicator
		,LEGACY_PLUS_FOREIGN_IND  	 AS LegacyPlusForeignIndicator
		,LEGACY_HEALTH_PARTNER_IND	 AS LegacyHealthPartnerIndicator
		,LEGACY_NTWK_RPTCAT1      	 AS LegacyNetworkReportCategory1
		,LEGACY_NTWK_RPTSUBCAT1   	 AS LegacyNetworkReportSubcategory1
		,LEGACY_NTWK_RPTCAT2      	 AS LegacyNetworkReportCategory2
		,INS_AUDIT_KEY            	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY            	 AS UpdateDimAuditKey
	FROM dbo.NETWORK_AGREEMENT_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPayee
GO 
CREATE VIEW dw.vwDimPayee AS

	SELECT 
		 PAYEE_KEY      	 AS DimPayeeKey
		,PAYEE_SRCKEY   	 AS PayeeSourceKey
		,FIRST_NAME     	 AS FirstName
		,LAST_NAME      	 AS LastName
		,MID_INIT       	 AS MiddleInitial
		,PAYEE_NAME     	 AS PayeeName
		,PAYEE_TYPE_CD  	 AS PayeeTypeCode
		,PAYEE_TYPE_DESC	 AS PayeeTypeDescription
		,INS_AUDIT_KEY  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY  	 AS UpdateDimAuditKey
	FROM dbo.PAYEE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwBridgePriorAuthorizationCPT 
GO 
CREATE VIEW dw.vwBridgePriorAuthorizationCPT AS

	SELECT 
		 PA_CPT_GROUP_KEY	 AS DimPriorAuthorizationCPT_GroupKey
		,PROC_KEY        	 AS DimProcedureKey
		,CPT_CD          	 AS CPT_Code
		,CPT_POSITION    	 AS CPT_Position
		,UNITS_REQ       	 AS UnitsRequested
		,UNITS_AUTH      	 AS UnitsAuthorized
		,INS_AUDIT_KEY   	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY   	 AS UpdateDimAuditKey
	FROM dbo.PA_CPT_BRIDGE

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPriorAuthorizationCPT_Group
GO
CREATE VIEW dw.vwDimPriorAuthorizationCPT_Group AS

	SELECT 
		 PA_CPT_GROUP_KEY 	 AS DimPriorAuthorizationCPT_GroupKey
		,PRIOR_AUTH_SRCKEY	 AS PriorAuthorizationSourceKey
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.PA_CPT_GROUP_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwBridgePriorAuthorizationDiagnosis 
GO 
CREATE VIEW dw.vwBridgePriorAuthorizationDiagnosis AS
	
	SELECT 
		 PA_DIAG_GROUP_KEY	 AS DimPriorAuthorizationDiagnosisGroupKey
		,DIAG_KEY         	 AS DimDiagnosisKey
		,DIAG_CD          	 AS DiagnosisCode
		,DIAG_POSITION    	 AS DiagnosisPosition
		,DIAG_VERSION     	 AS DiagnosisVersion
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.PA_DIAG_BRIDGE

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPriorAuthorizationDiagnosisGroup 
GO
CREATE VIEW dw.vwDimPriorAuthorizationDiagnosisGroup AS

	SELECT 
		 PA_DIAG_GROUP_KEY	 AS DimPriorAuthorizationDiagnosisGroupKey
		,PRIOR_AUTH_SRCKEY	 AS PriorAuthorizationSourceKey
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.PA_DIAG_GROUP_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPriorAuthorizationServiceType 
GO
CREATE VIEW dw.vwDimPriorAuthorizationServiceType AS

	SELECT 
		 PA_SERVICE_TYPE_KEY	 AS DimPriorAuthorizationServiceTypeKey
		,CATEGORY           	 AS Category
		,REQUEST_TYPE       	 AS RequestType
		,SVC_GROUP          	 AS ServiceGroup
		,POS                	 AS PlaceOfService
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.PA_SERVICE_TYPE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPrimaryCareProvider 
GO
CREATE VIEW dw.vwDimPrimaryCareProvider AS
	
	SELECT 
		 PCP_KEY            	 AS DimPrimaryCareProviderKey
		,PCP_TYPE_CD        	 AS PCP_TypeCode
		,PCP_TYPE_DESC      	 AS PCP_TypeDescription
		,TERM_REAS_CD       	 AS TerminationReasonCode
		,TERM_REAS_DESC     	 AS TerminationReasonDescription
		,OVER_RIDE_REAS_CD  	 AS OverrideReasonCode
		,OVER_RIDE_REAS_DESC	 AS OverrideReasonDescription
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.PCP_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactPrimaryCareProvider
GO
CREATE VIEW dw.vwFactPrimaryCareProvider AS

	SELECT 
		 MEM_KEY           	 AS DimMemberKey
		,PROV_KEY          	 AS DimProviderKey
		,EFF_DT_KEY        	 AS EffectiveDimDateKey
		,PCP_KEY           	 AS DimPrimaryCareProviderKey
		,TERM_DT_KEY       	 AS TermDimDateKey
		,GRP_SUBGRP_KEY    	 AS DimGroupSubgroupKey
		,HIST_CREATE_DT_KEY	 AS HistoryCreateDimDateKey
		,TRNS_CNT          	 AS TransactionCount
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.PCP_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPeriod 
GO 
CREATE VIEW dw.vwDimPeriod AS

	SELECT 
		 PERIOD_KEY   	 AS DimPeriodKey
		,PERIOD_CD    	 AS PeriodCode
		,PERIOD_DESC  	 AS PeriodDescription
		,RANGE_DAYS   	 AS RangeDays
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.PERIOD_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPharmacyStore 
GO 
CREATE VIEW dw.vwDimPharmacyStore AS

	SELECT 
		 PHARMACY_STORE_KEY 	 AS DimPharmacyStoreKey
		,NCPDP_ID           	 AS NCPDP_ID
		,PHARMACY_NPI_ID    	 AS PharmacyNPI
		,PHARMACY_ID        	 AS PharmacyID
		,PHARMACY_NAME      	 AS PharmacyName
		,PHARMACY_ADDR_LINE1	 AS PhysicalAddressLine1
		,PHARMACY_ADDR_LINE2	 AS PhysicalAddressLine2
		,PHARMACY_CITY_NAME 	 AS PhysicalCityName
		,PHARMACY_STATE_CD  	 AS PhysicalStateCode
		,PHARMACY_STATE_NAME	 AS PhysicalStateName
		,PHARMACY_POSTAL_CD 	 AS PhysicalPostalCode
		,PHARMACY_PHONE     	 AS PhoneNumber
		,PHARMACY_TAX_ID    	 AS PharmacyTaxID
		,CORP_ID            	 AS CorporationID
		,CORP_NAME          	 AS CorporationName
		,CORP_ADDR_LINE1    	 AS CorporationAddressLine1
		,CORP_ADDR_LINE2    	 AS CorporationAddressLine2
		,CORP_CITY_NAME     	 AS CorporationCityName
		,CORP_STATE_CD      	 AS CorporationStateCode
		,CORP_STATE_NAME    	 AS CorporationtateName
		,CORP_POSTAL_CD     	 AS CorporationPostalCode
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.PHARMACY_STORE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPlanBenefit 
GO
CREATE VIEW dw.vwDimPlanBenefit AS

	SELECT 
		 PLAN_BENEFIT_KEY 	 AS DimPlanBenefitKey
		,PLAN_BEN_PKG_CD  	 AS PlanBenefitPackageCode
		,PLAN_BEN_PKG_DESC	 AS PlanBenefitPackageDescription
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
  FROM dbo.PLAN_BENEFIT_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPlan
GO
CREATE VIEW dw.vwDimPlan AS

	SELECT 
		 PLAN_KEY         	 AS DimPlanKey
		,CLASS_PLAN_ID    	 AS ClassPlanID
		,CLASS_PLAN_DESC  	 AS ClassPlanDescription
		,MCKENZIE_PLAN_IND	 AS McKenziePlanIndicator
		,NETWORK_NAME     	 AS NetworkName
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.PLAN_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPlaceOfService
GO
CREATE VIEW dw.vwDimPlaceOfService AS

	SELECT 
		 POS_KEY      	 AS DimPlaceOfServiceKey
		,POS_CD       	 AS PlaceOfServiceCode
		,POS_DESC     	 AS PlaceOfServiceDescription
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.POS_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPricing 
GO 
CREATE VIEW dw.vwDimPricing AS

	SELECT 
		 PRICING_KEY           	 AS DimPricingKey
		,PRICING_ID            	 AS PricingID
		,PRICING_MODIFY_USER_ID	 AS ModifiedByUserID
		,PRICING_MODIFY_DT     	 AS ModifiedDimDateKey
		,PRICING_DESC          	 AS PricingDescription
		,INS_AUDIT_KEY         	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY         	 AS UpdateDimAuditKey
	FROM dbo.PRICING_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactPriorAuthorization 
GO
CREATE VIEW dw.vwFactPriorAuthorization AS

	SELECT 
		 PRIOR_AUTH_FACT_KEY				AS FactPriorAuthorizationKey
		,PRIOR_AUTH_SRCKEY  				AS PriorAuthorizationSourceKey
		,PRIOR_AUTH_NUMBER  				AS PriorAuthorizationNumber
		,MEM_KEY            				AS DimMemberKey
		,GRP_SUBGRP_KEY     				AS DimGroupSubgroupKey
		,GRP_KEY            				AS GroupDimGroupSubgroupKey
		,BUS_SEG_KEY        				AS DimBusinessSegmentDetailKey
		,PA_SERVICE_TYPE_KEY				AS DimPriorAuthorizationServiceTypeKey
		,UM_STATUS_KEY      				AS DimUM_StatusKey
		,UM_DECISION_KEY    				AS DimUM_DecisionKey
		,UM_SOURCE_KEY      				AS DimUM_SourceKey
		,ORDER_PROV_KEY     				AS OrderingDimProviderKey
		,SERVICING_PROV_KEY 				AS ServicingDimProviderKey
		,PHARMACY_STORE_KEY 				AS DimPharmacyStoreKey
		,PA_CPT_GROUP_KEY   				AS DimPriorAuthorizationCPT_GroupKey
		,UM_RXDRUG_KEY      				AS DimUM_RxDrugKey
		,PRIM_DIAG_KEY      				AS PrimaryDimDiagnosisKey
		,PA_DIAG_GROUP_KEY  				AS DimPriorAuthorizationDiagnosisGroupKey
		,AUTHOR_USER_KEY    				AS AuthorDimUserKey
		,PHARMACIST_USER_KEY				AS PharmacistDimUserKey
		,TECHNICIAN_USER_KEY				AS TechnicianDimUserKey
		,NURSE_USER_KEY     				AS NurseDimUserKey
		,ANALYST_USER_KEY   				AS AnalystDimUserKey
		,DECISION_USER_KEY  				AS DecisionDimUserKey
		,DOS_FROM_DT_KEY    				AS ServiceFromDimDateKey
		,DOS_TO_DT_KEY      				AS ServiceToDimDateKey
		,RECEIVED_PST_DT_KEY				AS ReceivedPST_DimDateKey
		,RECEIVED_PST_DTTIME				AS ReceivedPST_DateTime
		,RECEIVED_PST_TIME_ZONE_KEY			AS ReceivedPST_DimTimeZoneKey
		,CREATED_PST_DT_KEY 				AS CreatedPST_DimDateKey
		,CREATED_PST_DTTIME 				AS CreatedPST_DateTime
		,CREATED_PST_TIME_ZONE_KEY			AS CreatedPST_DimTimeZoneKey
		,DECISION_PST_DT_KEY				AS DecisionPST_DimDateKey
		,DECISION_PST_DTTIME				AS DecisionPST_DateTime
		,DECISION_PST_TIME_ZONE_KEY			AS DecisionPST_DimTimeZoneKey
		,COMPLETED_PST_DT_KEY				AS CompletedPST_DimDateKey
		,COMPLETED_PST_DTTIME				AS CompletedPST_DateTime
		,COMPLETED_PST_TIME_ZONE_KEY		AS CompletedPST_DimTimeZoneKey
		,VERBAL_NOTIF_PST_DT_KEY			AS VerbalNotifcationPST_DimDateKey
		,VERBAL_NOTIF_PST_DTTIME			AS VerbalNotificationPST_DateTime
		,VERBAL_NOTIF_PST_TIME_ZONE_KEY		AS VerbalNotificationPST_DimTimeZoneKey
		,RECEIVED_LOCAL_DT_KEY				AS ReceivedLocalDimDateKey
		,RECEIVED_LOCAL_DTTIME				AS ReceivedLocalDateTime
		,RECEIVED_LOCAL_TIME_ZONE_KEY		AS ReceivedLocalDimTimeZoneKey
		,CREATED_LOCAL_DT_KEY				AS CreatedLocalDimDateKey
		,CREATED_LOCAL_DTTIME				AS CreatedLocalDateTime
		,CREATED_LOCAL_TIME_ZONE_KEY		AS CreatedLocalDimTimeZoneKey
		,DECISION_LOCAL_DT_KEY				AS DecisionLocalDimDateKey
		,DECISION_LOCAL_DTTIME				AS DecisionLocalDateTime
		,DECISION_LOCAL_TIME_ZONE_KEY		AS DecisionLocalDimTimeZoneKey
		,COMPLETED_LOCAL_DT_KEY				AS CompletedLocalDimDateKey
		,COMPLETED_LOCAL_DTTIME				AS CompletedLocalDateTime
		,COMPLETED_LOCAL_TIME_ZONE_KEY		AS CompletedLocalDimTimeZoneKey
		,VERBAL_NOTIF_LOCAL_DT_KEY			AS VerbalNotificationLocalDimDateKey
		,VERBAL_NOTIF_LOCAL_DTTIME			AS VerbalNotificationLocalDateTime
		,VERBAL_NOTIF_LOCAL_TIME_ZONE_KEY	AS VerbalNotificationLocalDimTimeZoneKey
		,DRUG_QNTY							AS DrugQuantity
		,DAYS_SUPPLY        				AS DaysSupply
		,INS_AUDIT_KEY      				AS InsertDimAuditKey
		,UPD_AUDIT_KEY      				AS UpdateDimAuditKey
	FROM dbo.PRIOR_AUTH_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactPRISM 
GO
CREATE VIEW dw.vwFactPRISM AS

	SELECT 
		 CLAIM_KEY          	 AS DimClaimKey
		,PERIOD_BEGIN_DT_KEY	 AS PeriodBeginDimDateKey
		,MEM_KEY            	 AS DimMemberKey
		,SUB_KEY            	 AS SubscriberDimMemberKey
		,GRP_SUBGRP_KEY     	 AS DimGroupSubgroupKey
		,PRISM_TYPE_KEY     	 AS DimPRISM_TypeKey
		,SERV_PROV_KEY      	 AS ServiceDimProviderKey
		,PCP_PROV_KEY       	 AS PCP_DimProviderKey
		,CLAIM_IND_KEY      	 AS DimClaimIndicatorKey
		,PERIOD_END_DT_KEY  	 AS PeriodEndDimDateKey
		,DURATION           	 AS Duration
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.PRISM_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimPRISM_Type 
GO 
CREATE VIEW dw.vwDimPRISM_Type AS

	SELECT 
		 PRISM_TYPE_KEY 	 AS DimPRISM_TypeKey
		,PRISM_TYPE_DESC	 AS PRISM_TypeDescription
		,DURATION_CD    	 AS DurationCode
		,DURATION_DESC  	 AS DurationDescription
		,INS_AUDIT_KEY  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY  	 AS UpdateDimAuditKey
	FROM dbo.PRISM_TYPE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimProcedure
GO 
CREATE VIEW [dw].[vwDimProcedure] AS
	
	SELECT 
		 PROC_KEY          	 AS DimProcedureKey
		,PROC_CD           	 AS ProcedureCodePlusModifier1
		,case when len(PROC_CD) = 7
			then right(PROC_CD,2)
			else ''
		end as ModifierCode1
		,PROC_DESC         	 AS ProcedureDescription
		,PROC_CLAIM_TYPE_CD	 AS ProcedureClaimTypeCode
		,RLTD_PROC_CD      	 AS ProcedureCode
		--,MODR_CD_2         	 AS ModifierCode2
		--,MODR_CD_3         	 AS ModifierCode3
		--,MODR_CD_4         	 AS ModifierCode4
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.PROCEDURE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimProduct 
GO
CREATE VIEW dw.vwDimProduct AS

	SELECT 
		 PROD_KEY      	 AS DimProductKey
		,PROD_ID       	 AS ProductID
		,PROD_DESC     	 AS ProductDescription
		,PROD_CAT_CD   	 AS ProductCategoryCode
		,PROD_CAT_DESC 	 AS ProductCategoryDescription
		,PROD_TYPE_CD  	 AS ProductTypeCode
		,PROD_TYPE_DESC	 AS ProductTypeDescription
		,PROD_PREM_IND 	 AS ProductPremiumCode		-- bv, 4/1, not an indicator
		,PROD_PREM_DESC	 AS ProductPremiumDescription
		,PLAN_EFF_DT   	 AS PlanEffectiveDimDateKey
		,PLAN_TERM_DT  	 AS PlanTermDimDateKey
		,MKTG_PROD_DESC	 AS MarketingProductDescription
		,HIX_METAL_CD  	 AS HIOS_MetalCode
		,HIX_METAL_DESC	 AS HIOS_MetalDescription
		,HIX_PLAN_ID   	 AS HIOS_PlanID
	--	,CCO_TYPE      	 AS CCO_Type
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
		,PCP_REQ_IND	 AS PCP_RequiredFlag
		,REF_REQ_IND	 AS ReferralRequiredFlag
		,NO_OON_BEN_IND	 AS NoOON_BenefitFlag
		,LOB_CD			 AS LOB_Code
		,AUA_PROD_DESC	 AS AUA_ProductDescription
	FROM dbo.PRODUCT_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimProvider 
GO 
CREATE VIEW dw.vwDimProvider AS

	SELECT 
		 PROV_KEY              	 AS DimProviderKey
		,PROV_SRCKEY           	 AS ProviderSourceKey
		,ENTITY_TYPE_DESC      	 AS EntityTypeDescription
		,PROV_TYPE_CD          	 AS ProviderTypeCode
		,PROV_TYPE_DESC        	 AS ProviderTypeDescription
		,PROV_NAME             	 AS ProviderName
		,PRIM_SPEC_CD          	 AS PrimarySpecialtyCode
		,PRIM_SPEC_DESC        	 AS PrimarySpecialtyDescription
		,PRIM_SPEC2_CD         	 AS PrimarySpecialty2Code
		,PRIM_SPEC2_DESC       	 AS PrimarySpecialty2Description
		,LGCY_PROV_ID          	 AS LegacyProviderID
		,NATL_PROV_ID          	 AS NPI
		,FIRST_NAME            	 AS FirstName
		,LAST_NAME             	 AS LastName
		,MID_INIT              	 AS MiddleInitital
		,COMM_PRAC_ID          	 AS CommonPractitionerID
		,TAX_ID                	 AS TaxID
		,SSN                   	 AS SSN
		,[STATUS]              	 AS ProviderStatus
		,SEX                   	 AS SexCode	-- bv, 4/1, changed to SexCode to be consistent with other sex fields
		,BIRTH_DT              	 AS BirthDate
		,LANGUAGE_CD           	 AS LanguageCode
		,LANGUAGE_DESC         	 AS LanguageDescription
		,TERM_DT               	 AS TermDate
		,TERM_REAS_CD          	 AS TermReasonCode
		,TERM_REAS_DESC        	 AS TermReasonDescription
		,ADDR_SRCKEY           	 AS AddressSourceKey
		,PRIM_ADDR_TYPE        	 AS PrimaryAddressType
		,ENTITY_TYPE_CODE      	 AS EntityTypeCode
		,PRIM_ADDR_LINE1       	 AS PrimaryAddressLine1
		,PRIM_ADDR_LINE2       	 AS PrimaryAddressLine2
		,PRIM_ADDR_LINE3       	 AS PrimaryAddressLine3
		,PRIM_CITY_NAME        	 AS PrimaryCityName
		,PRIM_COUNTY           	 AS PrimaryCounty
		,PRIM_STATE_CD         	 AS PrimaryStateCode
		,PRIM_POSTAL_CD        	 AS PrimaryPostalCode
		,PRIM_CTRY_CD          	 AS PrimaryCountryCode
		,PRIM_PHONE_NUM        	 AS PrimaryPhoneNumber
		,PRIM_PHONE_EXT        	 AS PrimaryPhoneExtension
		,REMIT_ADDR_LINE1      	 AS RemitAddressLine1
		,REMIT_ADDR_LINE2      	 AS RemitAddressLine2
		,REMIT_ADDR_LINE3      	 AS RemitAddressLine3
		,REMIT_CITY_NAME       	 AS RemitCityName
		,REMIT_COUNTY          	 AS RemitCounty
		,REMIT_STATE_CD        	 AS RemitStateCode
		,REMIT_POSTAL_CD       	 AS RemitPostalCode
		,REMIT_COUNTRY_CD      	 AS RemitCountryCode
		,REMIT_PHONE_NUM       	 AS RemitPhoneNumber
		,REMIT_PHONE_EXT       	 AS RemitPhoneExtension
		,SERVICE_REP           	 AS ServiceRepresentative
		,NON_PAR_EFF_DT        	 AS NonParticipatingEffectiveDate
		,NON_PAR_TERM_DT       	 AS NonParticipatingTermDate
		,EDI_DEST_ID           	 AS EDI_DestinationID
		,CLAIM_EFT_CD          	 AS ClaimElectronicFundTransferTypeCode
		,CLAIM_EFT_DESC        	 AS ClaimElectronicFundTransferTypeDescription
		,TAXONOMY_CD           	 AS TaxonomyCode
		,GEO_MATCH_STS_CD      	 AS PrimaryGeoMatchStatusCode
		,LATT                  	 AS PrimaryLatitude
		,LONG                  	 AS PrimaryLongitude
		,REMIT_GEO_MATCH_STS_CD	 AS RemitGeoMatchSatusCode
		,REMIT_LATT            	 AS RemitLatt
		,REMIT_LONG            	 AS RemitLong
		,INS_AUDIT_KEY         	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY         	 AS UpdateDimAuditKey
	FROM dbo.PROVIDER_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimProviderSupergroup 
GO 
CREATE VIEW dw.vwDimProviderSupergroup AS

	SELECT 
		 PROV_SUPER_GRP_KEY	 AS DimProviderSupergroupKey
		,SUPER_GRP_SRCKEY  	 AS SupergroupSourceKey
		,SUPER_GRP_NAME    	 AS SupergroupName
		,STATE_CD          	 AS StateCode
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.PROV_SUPER_GRP_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactPaidBasisBilling 
GO
CREATE VIEW dw.vwFactPaidBasisBilling AS

	SELECT 
		 BILLENT_KEY                         	 AS DimBillingEntityKey
		,PROD_KEY                            	 AS DimProductKey
		,SUB_KEY                             	 AS SubscriberDimMemberKey
		,LOB_KEY                             	 AS DimLineOfBusinessKey	-- there are earlier cases where this is DimLOB_Key.  Do we want to use DimLOB_Key or DimLineOfBusinessKey
		,CLASS_KEY                           	 AS DimClassKey
		,PaidBasisReportDt                   	 AS PaidBasisReportDate
		,PLAN_KEY                            	 AS DimPlanKey
		,BILLENT_ID                          	 AS BillingEntitityID
		,GRP_SUBGRP_KEY                      	 AS DimGroupSubgroupKey
		,PaidBasisSUBSB_SUB_PREM_AMT         	 AS SubscriberPremiumAmount
		,PaidBasisSUBSB_DPNDT_PREM_AMT       	 AS DepdendentPremiumAmount
		,PaidBasisSUBSB_SUB_CNT              	 AS SubscriberCount
		,PaidBasisSUBSB_DPNDT_CNT            	 AS DependentCount
		,PaidBasisDiscretionarySUB_CNT       	 AS DiscretionarySubscriberCount
		,PaidBasisDiscretionaryDPNDT_CNT     	 AS DiscretionaryDependentCount
		,PaidBasisDiscretionarySUB_PREM_AMT  	 AS DiscretionarySubscriberPremiumAmount
		,PaidBasisDiscretionaryDPNDT_PREM_AMT	 AS DiscretionaryDependentPremiumAmount
		,L1Fees                              	 AS L1FeesAmount
		,FeesAndDiscounts                    	 AS FeesAndDiscountsAmount
		,HSAFees                             	 AS HSA_FeesAmount
		,HSADiscretionaryFees                	 AS HSA_DiscretionaryFeesAmount
		,PreviousBalanceForward              	 AS PreviousBalanceForward
		,CurrentCashAdjustments              	 AS CurrentCashAdjustmentsAmount
		,CurrentCashReceipts                 	 AS CurrentCashReceiptsAmount
		,CurrentEndingBalance                	 AS CurrentEndingBalanceAmount
		,CurrentBillings                     	 AS CurrentBillingsAmount
		,HSA_SUBSB_SUB_CNT                   	 AS HSA_SubscriberCount
		,HSA_SUBSB_DPNDT_CNT                 	 AS HSA_DependentCount
		,HSA_SUBSB_SUB_PREM_AMT              	 AS HSA_SubscriberPremiumAmount
		,HSA_SUBSB_DPNDT_PREM_AMT            	 AS HSA_DependentPremiumAmount
		,SubscriberCommission                	 AS SubscriberCommissionAmount
		,CurrentCommission                   	 AS CurrentCommissionAmount
		,DiscretionaryCommission             	 AS DiscretionaryCommissionAmount
	FROM dbo.PaidBasisBILLING_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimQualityMeasure
GO
CREATE VIEW dw.vwDimQualityMeasure AS

	SELECT 
		 QLTY_MEAS_KEY   	 AS DimQualityMeasureKey
		,COMPLIANT_SRC_ID	 AS CompliantSourceID
		,RUN_TYPE        	 AS RunType
		,SAMPLE_IND      	 AS SampleFlag -- bv, 4/1, please review but I think this name is accurate, jrh -- this tells us whether the member was included in the sample for the measure (it is always Y except for the year end reporting where only a certain number of members are taken as part of the sample)
		,PRODUCT_NAME    	 AS ProductName
		,PRODUCT_TYPE    	 AS ProductType
		,[CONTRACT]        	 AS MedicareContract
		,NETWORK_SET_PFX 	 AS NetworkSetPrefix
		,MEM_AGE         	 AS MemberAge
		,MEM_AGE_GRP     	 AS MemberAgeGroup
		,INS_AUDIT_KEY   	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY   	 AS UpdateDimAuditKey
	FROM dbo.QLTY_MEAS_DIM

GO

-- JRH - reviewed 3/19/2019
-- MPA - updated 4/6/2020 to add ServicingGroupDimProviderKey
DROP VIEW IF EXISTS dw.vwFactQualityMeasure 
GO
CREATE VIEW dw.vwFactQualityMeasure AS

	SELECT 
		 QLTY_MEAS_FACT_KEY 	 AS FactQualityMeaureKey
		,QLTY_MEAS_SRCKEY   	 AS QualityMeasureSourceKey
		,QLTY_MEAS_KEY      	 AS DimQualityMeaureKey
		,QLTY_MEAS_REF_KEY  	 AS DimQualityMeaureReferenceKey
		,MEM_KEY            	 AS DimMemberKey
		,GRP_SUBGRP_KEY     	 AS DimGroupSubgroupKey
		,PCP_PROV_KEY       	 AS PCP_DimProviderKey
		,PCP_GRP_PROV_KEY   	 AS PCP_GroupDimProviderKey
		,SERV_PROV_KEY      	 AS ServicingDimProviderKey
		,SERVGRP_PROV_KEY		 AS ServicingGroupDimProviderKey
		,MEASURE_DT_KEY     	 AS MeasureDimDateKey
		,PERIOD_START_DT_KEY	 AS PeriodStartDimDateKey
		,PERIOD_END_DT_KEY  	 AS PeriodEndDimDateKey
		,COMPLIANCE_DT_KEY  	 AS ComplianceDimDateKey
		,LAST_TEST_DT_KEY   	 AS LastTestDimDateKey
		,EVENT_DT_KEY       	 AS EventDimDateKey
		,SRC_INS_DTTIME     	 AS InsertDateTime
		,NUMERATOR          	 AS Numerator
		,DENOMINATOR        	 AS Denominator
		,DEL_IND            	 AS DeletedIndicator
		,SRC_DEL_DTTIME     	 AS SourceDeleletedDateTime
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.QLTY_MEAS_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimQualityMeasureReference
GO
CREATE VIEW dw.vwDimQualityMeasureReference AS

	SELECT 
		 QLTY_MEAS_REF_KEY	 AS DimQualityMeasureReferenceKey
		,MEASURE_YEAR     	 AS MeasureYear
		,MEASURE_NAME     	 AS MeasureName
		,MEASURE_CAT      	 AS MeasureCategory
		,MEASURE_CAT_DESC 	 AS MeasureCategoryDescription
		,MEASURE_TYPE     	 AS MeasureType
		,PROGRAM_SRC      	 AS ProgramSource
		,HIGH_BMARK       	 AS HighBenchmark
		,INTERNAL_TGT     	 AS InternalTarget
		,MCARE_1_STAR_TGT 	 AS Medicare1StarTarget
		,MCARE_2_STAR_TGT 	 AS Medicare2StarTarget
		,MCARE_3_STAR_TGT 	 AS Medicare3StarTarget
		,MCARE_4_STAR_TGT 	 AS Medicare4StarTarget
		,MCARE_5_STAR_TGT 	 AS Medicare5StarTarget
		,COM_4_STAR_TGT   	 AS Commercial4StarTarget
		,COM_5_STAR_TGT   	 AS Commercial5StarTarget
		,MCAID_TGT        	 AS MedicaidTarget
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.QLTY_MEAS_REF_DIM

GO

-- JRH - reviewed 3/19/2019

DROP VIEW IF EXISTS dw.vwFactRAPS_Diagnosis 
GO
CREATE VIEW dw.vwFactRAPS_Diagnosis AS

	SELECT 
		 ID              	 AS ID						-- bv, 4/2, may need more than just ID here?, jrh... not sure what this is... maybe a SourceKey?
		,CLAIM_ID        	 AS ClaimID
		,DIAG_KEY        	 AS DimDiagnosisKey
		,MEM_KEY         	 AS DimMemberKey
		,GRP_SUBGRP_KEY  	 AS DimGroupSubgroupKey
		,SERVICE_DT_KEY  	 AS ServiceDimDateKey
		,DELETED_FLAG    	 AS DeletedIndicator
		,HCC_SRC_KEY     	 AS DimHCC_SourceKey
		,INSERT_AUDIT_KEY	 AS InsertDimAuditKey
		,UPDATE_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.RAPS_DX_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimReceipt 
GO
CREATE VIEW dw.vwDimReceipt AS

	SELECT 
		 RCPT_KEY               	 AS DimReceiptKey
		,RCPT_TYPE_CD           	 AS ReceiptTypeCode
		,RCPT_TYPE_DESC         	 AS ReceiptTypeDescription
		,PMT_MTHD_CD            	 AS PaymentMethodCode
		,PMT_MTHD_DESC          	 AS PaymentMethodDescription
		,RCPT_RSN_CD            	 AS ReasonCode
		,RCPT_RSN_DESC          	 AS ReasonDescription
		,RCPT_SUSP_CD           	 AS SuspenseCode
		,RCPT_SUSP_DESC         	 AS SuspenseDescription
		,BILL_PMT_STS_CD        	 AS PaymentStatusCode
		,BILL_PMT_STS_DESC      	 AS PaymentStatusDescription
		,PMT_APPL_CD            	 AS PaymentAppliedCode
		,PMT_APPL_DESC          	 AS PaymentAppliedDescription
		,BILL_CONTR_PMT_STS_CD  	 AS ContractSubtotalPaymentStatusCode
		,BILL_CONTR_PMT_STS_DESC	 AS ContractSubtotalPaymentStatusDescription
		,MANL_ALLCTN_CD         	 AS ManualAllocationCode
		,MANL_ALLCTN_DESC       	 AS ManualAllocationDescription
		,RCPT_ATTACHMENT_DESC   	 AS AttachmentDescription
		,RCPT_ATTACHMENT_MEMO   	 AS AttachmentMemo
		,INS_AUDIT_KEY          	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY          	 AS UpdateDimAuditKey
	FROM dbo.RECEIPT_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactReceipt
GO 
CREATE VIEW dw.vwFactReceipt AS

	SELECT 
		 RCPT_ID           	 AS ReceiptID
		,PMT_SEQ_NUM       	 AS PaymentSequenceNumber
		,BILL_DUE_DT_KEY   	 AS BillDueDimDateKey
		,RCPT_CREAT_DT_KEY 	 AS ReceiptCreatedDimDateKey
		,HOLD_ACCT_KEY     	 AS DimHoldAccountKey
		,INPUT_BILLENT_KEY 	 AS InputDimBillingEntitityKey
		,BILLENT_KEY       	 AS DimBillingEntitityKey
		,PMT_BILLENT_KEY   	 AS PaymentDimBillingEntityKey
		,RCPT_KEY          	 AS DimReceiptKey
		,RCPT_USER_KEY     	 AS ReceiptDimUserKey
		,PMT_USER_KEY      	 AS PaymentDimUserKey
		,BANK_KEY          	 AS DimBankKey
		,PMT_CREAT_DT_KEY  	 AS PaymentCreatedDimDateKey
		,RCPT_RCVD_DT_KEY  	 AS ReceiptReceivedDimDateKey
		,RCPT_UPD_DT_KEY   	 AS ReceiptUpdatedDimDateKey
		,GRP_SUBGRP_KEY    	 AS DimGroupSubgroupKey
		,CHK_NUM           	 AS CheckNumber
		,RCPT_AMT          	 AS ReceiptAmount
		,PMT_AMT           	 AS PaymentAmount
		,ASSCTD_RCPT_ID    	 AS AssociatedReceiptID
		,PMT_ALLCTN_RCPT_ID	 AS PaymentAllocationReceiptID
		,RCPT_BAT_ID       	 AS ReceiptBatchID
		,RCPT_SEQ_NUM      	 AS ReceiptSequenceNumber
		,BILL_CONTR_ID     	 AS BillingContract
		,BILL_PROC_ID      	 AS BillingProcessID
		,PMT_CREAT_DTM     	 AS PaymentCreatedDateTime
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.RECEIPT_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimReduction
GO 
CREATE VIEW dw.vwDimReduction AS

	SELECT 
		 REDUCTION_KEY  	 AS DimReductionKey
		,REDCT_STS_CD   	 AS ReductionStatusCode
		,REDCT_STS_DESC 	 AS ReductionStatusDescription
		,REDCT_TYPE_CD  	 AS TypeCode
		,REDCT_TYPE_DESC	 AS TypeDescription
		,EXPLAN_CD      	 AS ExplanationCode
		,EVENT_TYPE_CD  	 AS EventTypeCode
		,EVENT_TYPE_DESC	 AS EventTypeDescription
		,OFFSET_RSN_CD  	 AS OffsetReasonCode
		,OFFSET_RSN_DESC	 AS OffsetReasonDescription
		,INS_AUDIT_KEY  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY  	 AS UpdateDimAuditKey
	FROM dbo.REDUCTION_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactReduction
GO
CREATE VIEW dw.vwFactReduction AS

	SELECT 
		 REDCT_REF_ID        	 AS ReductionReferenceID
		,SUB_TYPE_CD         	 AS SubtypeCode
		,REDCT_SEQ_NUM       	 AS ReductionSequenceNumber
		,REDUCTION_KEY       	 AS DimReductionKey
		,PAYEE_KEY           	 AS DimPayeeKey
		,MEM_KEY             	 AS DimMemberKey
		,SUB_KEY             	 AS SubscriberDimMemberKey
		,LOB_KEY             	 AS DimLineOfBusinessKey
		,OFFSET_CREATE_DT_KEY	 AS OffsetCreateDimDateKey
		,USER_KEY            	 AS DimUserKey
		,CLAIM_KEY           	 AS DimClaimKey
		,CLAIM_ID            	 AS ClaimID
		,HDR_IND             	 AS HeaderIndicator
		,CHK_REF_ID          	 AS CheckReferenceID
		,ORIG_REDCT_AMT      	 AS OriginalReductionAmount
		,WRITTEN_OFF_AMT     	 AS WrittenOffAmount
		,OFFSET_AMT          	 AS OffsetAmount
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.REDUCTION_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactReferral
GO
CREATE VIEW dw.vwFactReferral AS

	SELECT 
		 REFERRAL_FACT_KEY   				AS FactReferralKey
		,REFERRAL_SRCKEY     				AS ReferralSourceKey
		,REFERRAL_NUMBER     				AS ReferralNumber
		,MEM_KEY             				AS DimMemberKey
		,GRP_KEY             				AS GroupDimGroupSubgroupKey
		,GRP_SUBGRP_KEY      				AS DimGroupSubgroupKey
		,BUS_SEG_KEY         				AS DimBusinessSegmentDetailKey
		,REF_SERVICE_TYPE_KEY				AS DimReferralServiceTypeKey
		,UM_STATUS_KEY       				AS DimUM_StatusKey
		,UM_DECISION_KEY     				AS DimUM_DecisionKey
		,UM_SOURCE_KEY       				AS DimUM_SourceKey
		,UM_EVENT_DESC_KEY   				AS DimUM_EventDescriptionKey
		,REFER_BY_PROV_KEY   				AS ReferByDimProviderKey
		,REFER_TO_PROV_KEY   				AS ReferToDimProviderKey
		,PRIM_DIAG_KEY       				AS PrimaryDimDiagnosisKey
		,REF_DIAG_GROUP_KEY  				AS DimReferralDiagnosisGroupKey
		,AUTHOR_USER_KEY     				AS AuthorDimUserKey
		,NURSE_USER_KEY      				AS NurseDimUserKey
		,ANALYST_USER_KEY    				AS AnalystDimUserKey
		,DECISION_USER_KEY   				AS DecisionDimUserKey
		,REQ_FROM_DT_KEY     				AS ReqFromDimDateKey		-- not in data dictionary but RequestedDOS_FromDimDateKey?
		,REQ_TO_DT_KEY       				AS ReqToDimDateKey			-- not in data dictionary but RequestedDOS_ToDimDateKey?
		,APPR_FROM_DT_KEY    				AS ApprFromDimDateKey		-- not in data dictionary but ApprovedDOS_FromDimDateKey?
		,APPR_TO_DT_KEY      				AS ApprToDimDateKey		-- not in data dictionary but ApprovedDOS_ToDimDateKey?
		,RECEIVED_PST_DT_KEY 				AS ReceivedPST_DimDateKey
		,RECEIVED_PST_DTTIME 				AS ReceivedPST_DateTime
		,RECEIVED_PST_TIME_ZONE_KEY			AS ReceivedPST_DimTimeZoneKey
		,CREATED_PST_DT_KEY  				AS CreatedPST_DimDateKey
		,CREATED_PST_DTTIME  				AS CreatedPST_DateTime
		,CREATED_PST_TIME_ZONE_KEY			AS CreatedPST_DimTimeZoneKey
		,DECISION_PST_DT_KEY 				AS DecisionPST_DimDateKey
		,DECISION_PST_DTTIME 				AS DecisionPST_DateTime
		,DECISION_PST_TIME_ZONE_KEY			AS DecisionPST_DimTimeZoneKey
		,COMPLETED_PST_DT_KEY				AS CompletedPST_DimDateKey
		,COMPLETED_PST_DTTIME				AS CompletedPST_DateTime
		,COMPLETED_PST_TIME_ZONE_KEY		AS CompletedPST_DimTimeZoneKey
		,VERBAL_NOTIF_PST_DT_KEY			AS VerbalNotificationPST_DimDateKey
		,VERBAL_NOTIF_PST_DTTIME			AS VerbalNotificationPST_DateTime
		,VERBAL_NOTIF_PST_TIME_ZONE_KEY		AS VerbalNotifPST_DimTimeZoneKey
		,RECEIVED_LOCAL_DT_KEY				AS ReceivedLocalDimDateKey
		,RECEIVED_LOCAL_DTTIME				AS ReceivedLocalDateTime
		,RECEIVED_LOCAL_TIME_ZONE_KEY		AS ReceivedLocalDimTimeZoneKey
		,CREATED_LOCAL_DT_KEY				AS CreatedLocalDimDateKey
		,CREATED_LOCAL_DTTIME				AS CreatedLocalDateTime
		,CREATED_LOCAL_TIME_ZONE_KEY		AS CreatedLocalDimTimeZoneKey
		,DECISION_LOCAL_DT_KEY				AS DecisionLocalDimDateKey
		,DECISION_LOCAL_DTTIME				AS DecisionLocalDateTime
		,DECISION_LOCAL_TIME_ZONE_KEY		AS DecisionLocalDimTimeZoneKey
		,COMPLETED_LOCAL_DT_KEY				AS CompletedLocalDimDateKey
		,COMPLETED_LOCAL_DTTIME				AS CompletedLocalDateTime
		,COMPLETED_LOCAL_TIME_ZONE_KEY		AS CompletedLocalDimTimeZoneKey
		,VERBAL_NOTIF_LOCAL_DT_KEY			AS VerbalNotificationLocalDimDateKey
		,VERBAL_NOTIF_LOCAL_DTTIME			AS VerbalNotificationLocalDateTime
		,VERBAL_NOTIF_LOCAL_TIME_ZONE_KEY	AS VerbalNotificationLocalDimTimeZoneKey
		,VISITS_REQ          				AS VisitsRequested
		,VISITS_APPR         				AS VisitsApproved
		,INS_AUDIT_KEY       				AS InsertDimAuditKey
		,UPD_AUDIT_KEY       				AS UpdateDimAuditKey
	FROM dbo.REFERRAL_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwBridgeReferralDiagnosis
GO
CREATE VIEW dw.vwBridgeReferralDiagnosis AS

	SELECT 
		 REF_DIAG_GROUP_KEY	 AS DimReferralDiagnosisGroupKey
		,DIAG_KEY          	 AS DimDiagnosisKey
		,DIAG_CD           	 AS DiagnosisCode
		,DIAG_POSITION     	 AS DiagnosisPosition
		,DIAG_VERSION      	 AS DiagnosisVersion
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.REF_DIAG_BRIDGE

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimReferralDiagnosisGroup
GO 
CREATE VIEW dw.vwDimReferralDiagnosisGroup AS

	SELECT 
		 REF_DIAG_GROUP_KEY	 AS DimReferralDiagnosisGroupKey
		,REFERRAL_SRCKEY   	 AS ReferralSourceKey
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.REF_DIAG_GROUP_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimReferralServiceType
GO
CREATE VIEW dw.vwDimReferralServiceType AS

	SELECT 
		 REF_SERVICE_TYPE_KEY	 AS DimReferralServiceTypeKey
		,LVL_OF_SVC_CD       	 AS LevelOfServiceCode
		,LVL_OF_SVC_DESC     	 AS LevelOfServiceDescription
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.REF_SERVICE_TYPE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimRevenue 
GO
CREATE VIEW dw.vwDimRevenue AS

	SELECT 
		 REV_KEY      	 AS DimRevenueKey
		,REV_CD       	 AS RevenueCode
		,REV_DESC     	 AS RevenueDescription
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.REVENUE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimRiskAdjustment
GO
CREATE VIEW dw.vwDimRiskAdjustment AS

	SELECT 
		 RISK_ADJ_KEY        	 AS DimRiskAdjustmentKey
		,HCC_CD              	 AS HCC_Code
		,HCC_NAME            	 AS HCC_Name
		,HCC_VERSION_CD      	 AS HCC_VersionCode
		,HCC_VERSION_NAME    	 AS HCC_VersionName
		,HCC_CATEGORY_CD     	 AS HCC_CategoryCode
		,HCC_CATEGORY_NAME   	 AS HCC_CategoryName
		,HCC_MODEL_CD        	 AS HCC_ModelCode
		,HCC_MODEL_NAME      	 AS HCC_ModelName
		,HCC_DESCRIPTION_CD  	 AS HCC_DescriptionCode
		,HCC_DESCRIPTION_NAME	 AS HCC_DescriptionName
		,INS_AUDIT_KEY       	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY       	 AS UpdateDimAuditKey
	FROM dbo.RISK_ADJ_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactRiskAdjustment 
GO 
CREATE VIEW dw.vwFactRiskAdjustment AS

	SELECT 
		 BILLING_GRP_KEY	 AS DimBillingGroupKey
		,FILE_RUN_DT_KEY	 AS FileRunDimDateKey
		,MEM_KEY        	 AS DimMemberKey
		,GRP_SUBGRP_KEY 	 AS DimGroupSubgroupKey
		,RISK_ADJ_KEY   	 AS DimRiskAdjustmentKey
		,HIC_NUM        	 AS HIC_Number
		,TRNS_CNT       	 AS TransactionCount
		,INS_AUDIT_KEY  	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY  	 AS UpdateDimAuditKey
		,PAID_DT_KEY    	 AS PaidDimDateKey
		,PAID_YRMO      	 AS PaidYearMonth
		,RISK_FACTOR_KEY	 AS DimRiskFactorKey
		,MEDICARE_NUM   	 AS MedicareNum
		,MBI_HICN_IND   	 AS MBI_HICN_Code -- bv, 4/2, not an indicator
	FROM dbo.RISK_ADJ_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimRiskFactor
GO 
CREATE VIEW dw.vwDimRiskFactor AS

	SELECT 
		 RISK_FACTOR_KEY              	 AS DimRiskFactorKey
		,YEAR_APPLIED_LOW             	 AS YearAppliedLow
		,YEAR_APPLIED_HIGH            	 AS YearAppliedHigh
		,HCC_CD                       	 AS HCC_Code
		,HCC_NAME                     	 AS HCC_Name
		,HCC_MODEL_CD                 	 AS HCC_ModelCode
		,HCC_MODEL_NAME               	 AS HCC_ModelName
		,COMM_FACTOR                  	 AS CommFactor	--?? (not in DD)
		,COMM_NONLOWINC_AGEGE65_FACTOR	 AS CommNonlowincAgege65Factor	--?? (not in DD)
		,COMM_NONLOWINC_AGELT65_FACTOR	 AS CommNonlowincAgelt65Factor	--?? (not in DD)
		,COMM_LOWINC_AGEGE65_FACTOR   	 AS CommLowincAgege65Factor	--?? (not in DD)
		,COMM_LOWINC_AGELT65_FACTOR   	 AS CommLowincAgelt65Factor	--?? (not in DD)
		,INST_FACTOR                  	 AS InstFactor	--?? (not in DD)
		,CONT_ENRL_ESRD_FACTOR        	 AS ContEnrlEsrdFactor	--?? (not in DD)
		,INS_AUDIT_KEY                	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY                	 AS UpdateDimAuditKey
	FROM dbo.RISK_FACTOR_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimRxClaimLine 
GO
CREATE VIEW dw.vwDimRxClaimLine AS

	SELECT 
		 RXCLAIMLINE_KEY         	 AS DimRxClaimLineKey
		,COMPOUND_IND            	 AS CompoundIndicator
		,DELIVERY_METHOD         	 AS DeliveryMethod
		,COST_BASIS_CD           	 AS CostBasisCode
		,COST_BASIS_DESC         	 AS CostBasisDescription
		--,SPCL_BEN_PLAN_COVG_CD   	 AS SpecialBenefitPlanCoverageCode		--not being updated by current Rx data
		--,SPCL_BEN_PLAN_COVG_DESC 	 AS SpecialBenefitPlanCoverageDESC		--not being updated by current Rx data
		,RX_CLAIM_TYPE_CD        	 AS RxClaimTypeCode
		,RX_CLAIM_TYPE_DESC      	 AS RxClaimTypeDescription
		,ADJ_REASON_CD           	 AS AdjustmentReasonCode
		,ADJ_REASON_DESC         	 AS AdjustmentReasonDescription
		,FORMULARY_IND           	 AS FormularyCode	--jrh, changed to code from indicator
		,FORMULARY_DESC          	 AS FormularyDescription
		,DISPENSE_AS_WRITTEN_CD  	 AS DispensedAsWrittenCode
		,DISPENSE_AS_WRITTEN_DESC	 AS DispensedAsWrittenDescription
		--,PROC_OPTION_CD          	 AS ProcessingOptionCode		--not being updated by current Rx data
		--,PROC_OPTION_DESC        	 AS ProcessingOptionDESC		--not being updated by current Rx data
		--,MANAGED_ACCESS_CD       	 AS ManagedAccessCode		--not being updated by current Rx data
		--,MANAGED_ACCESS_DESC     	 AS ManagedAccessDESC		--not being updated by current Rx data
		--,LOCK_IN_PROC_CD         	 AS ManagedAccessLockInCode		--not being updated by current Rx data
		--,DRUG_UTIL_REVIEW_CD     	 AS DrugUtililizationReviewCode		--not being updated by current Rx data
		--,DRUG_UTIL_REVIEW_DESC   	 AS DrugUtililizationReviewDESC		--not being updated by current Rx data
		--,MEDICAID_WELFARE_CD     	 AS MedicaidWelfareCode		--not being updated by current Rx data
		--,MEDICAID_WELFARE_DESC   	 AS MedicaidWelfareDESC		--not being updated by current Rx data
		--,COPAY_SOURCE_CD         	 AS CopaySourceCode		--not being updated by current Rx data
		--,COPAY_SOURCE_DESC       	 AS CopaySourceDESC		--not being updated by current Rx data
		,SPECIALTY_RX_CLAIM_CD   	 AS SpecialtyRxClaimCode
		,SPECIALTY_RX_CLAIM_DESC 	 AS SpecialtyRxClaimDescription
		,PHARM_BENEFIT_IND       	 AS PharmacyOrMedicalCode					-- bv, 4/2, this indicates pharmacy/medical so we may need a different name here - also not an indicator, jrh - changed name
		,FRONT_END_DED_CLAIM_IND 	 AS FrontEndDeductibleClaimFlag
		,MAC_REDUCED_IND         	 AS MaximumAllowableCostReducedFlag
		--,OUTDATED_ACTIVITY_IND   	 AS OutdatedActivityIndicator		--not being updated by current Rx data
		,GENERIC_CD              	 AS GenericCode
		,GENERIC_DESC            	 AS GenericDescription
		,BRAND_GENERIC           	 AS BrandGeneric
		,DATA_SOURCE_CD          	 AS DataSourceCode
		,DATA_SOURCE_DESC        	 AS DataSourceDescription
		,PART_B_IND              	 AS PartBIndicator
		,PART_D_IND              	 AS PartDIndicator
		--,DS_ADJ_ID               	 AS DsAdjID	--No longer revlevant (old adjustment logic)
		,REVERSAL_IND            	 AS ReversalIndicator
		,PS_RESPONSIBLE_IND      	 AS PacificSourceResponsibleFlag
		,INS_AUDIT_KEY           	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY           	 AS UpdateDimAuditKey
		FROM dbo.RXCLAIMLINE_DIM

GO
-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactRxClaimLine 
GO 
CREATE VIEW dw.vwFactRxClaimLine AS

	SELECT 
		 CLAIM_ID                	 AS ClaimID
		,DRUG_KEY                	 AS DimDrugKey
		,CLAIMPAIDDATEKEY        	 AS PaidDimDateKey
		,RXFILLEDDATEKEY         	 AS FilledDimDateKey
		,MEM_KEY                 	 AS DimMemberKey
		,PROV_KEY                	 AS OrderingDimProviderKey
		,GRP_SUBGRP_KEY          	 AS DimGroupSubgroupKey
		,PRESCRIPTIONID          	 AS PrescriptionID
		,DEA_ID                  	 AS DEA_ID
		,NCPDP_ID                	 AS NCPDP_ID
		,ORIG_QTY                	 AS OriginalQuantity		-- bv, 4/2, not in data dictionary but I'm guessing OriginalQuantity
		,PD_QTY                  	 AS PaidQuantity			-- bv, 4/2, not in data dictionary but I'm guessing PaidQuantity
		,SUBMITTEDAMT            	 AS SubmittedAmount
		,ALLOWEDAMT              	 AS AllowedAmount
		,PAIDAMT                 	 AS PaidAmount
		,NONCOVEREDAMT           	 AS NonCoveredAmount
		,SUPPLYDAYS              	 AS SupplyDays
		,INGREDIENTAMT           	 AS IngredientAmount
		,ADJUSTMENT_AMT          	 AS AdjustmentAmount
		,ADMIN_FEE_AMT           	 AS AdminFeeAmount
		,AFTER_MAX_AMT           	 AS AfterMaxAmount
		,DEDUCTIBLE_AMT          	 AS DeductibleAmount
		,DISPENSING_FEE_AMT      	 AS DispensingFeeAmount
		,EXCESS_COPAY_AMT        	 AS CopayAmount
		,FILL_REFILL_NUM         	 AS FillNumber
		,INCENT_FEE_PAID_AMT     	 AS IncentiveFeePaidAmount
		,INGDT_COST_SUB_AMT      	 AS IngredientCostAmount
		,ORIG_DAYS_SUPPLY_NUM    	 AS OriginalDaysSupplyNumber		-- bv, 4/2, OriginalDaysSupplyNumber?
		,SPONSOR_PAID_AMT        	 AS SponsorPaidAmount
		,STOP_LOSS_COPAY_USED_AMT	 AS StopLossCopayUsedAmount
		,TOTAL_SALES_TAX_AMT     	 AS TotalSalesTaxAmount
		,RXCLAIMLINE_KEY         	 AS DimRxClaimLineKey
		,AWP_AMT                 	 AS AWP_Amount
		,PROV_NPI_ID             	 AS ProviderNPI
		,PHARM_NPI_ID            	 AS PharmamcyNPI
		,CARDHOLDER_ID           	 AS CardholderID
		,REFERENCE_ID            	 AS ReferenceID
		,DATA_SOURCE_ID          	 AS DataSourceID
		,PHARMACY_STORE_KEY      	 AS DimPharmacyStoreKey
		,CLAIM_PROCESS_DT_KEY    	 AS ProcessDimDateKey
		,RX_WRITTEN_DT_KEY       	 AS RxWrittenDimDateKey
		,PRESCRIBER_PROV_KEY     	 AS PrescriberDimProviderKey
		,COINS_AMT               	 AS CoinsuranceAmount
		,BUS_SEG_KEY             	 AS DimBusinessSegmentDetailKey
		,FULL_CLAIM_ID           	 AS FullClaimID
		,MEDICAID_KEY            	 AS DimMedicaidKey
		,INS_AUDIT_KEY           	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY           	 AS UpdateDimAuditKey
	FROM dbo.RXCLAIMLINE_FACT

GO

-- JRH - reviewed 3/19/2019
--Jrh, this table is not used or connected to anything I can find... not sure where it come from but shoudl probably delete
/*
DROP VIEW IF EXISTS dw.GOCREATE VIEW dw.vwDimRxClaimProfile AS

	SELECT 
		 RXCLAIMPROFILEKEY      	 AS DimRxClaimProfileKey
		,FORMULARYIND           	 AS FormularyInd
		,PHARMBENEFITIND        	 AS PharmBenefitInd
		,DISPENSEASWRITTENCODE  	 AS DispenseAsWrittenCode
		,DISPENSEASWRITTENDESC  	 AS DispenseAsWrittenDESC
		,ADJ_REASON_CD          	 AS AdjustmentReasonCode
		,ADJ_REASON_DESC        	 AS AdjustmentReasonDESC
		,DRU_PROD_REVIEW_CD     	 AS DruProdReviewCode
		,DRU_PROD_REVIEW_DESC   	 AS DruProdReviewDESC
		,LOCK_IN_PROC_CD        	 AS LockInProcCode
		,MANAGED_ACCESS_CD      	 AS ManagedAccessCode
		,MANAGED_ACCESS_DESC    	 AS ManagedAccessDESC
		,PROC_OPTION_CD         	 AS ProcOptionCode
		,PROC_OPTION_DESC       	 AS ProcOptionDESC
		,RX_CLAIM_TYPE_CD       	 AS RxClaimTypeCode
		,RX_CLAIM_TYPE_DESC     	 AS RxClaimTypeDESC
		,COPAY_SOURCE_CD        	 AS CopaySourceCode
		,COPAY_SOURCE_DESC      	 AS CopaySourceDESC
		,COST_BASIS_CD          	 AS CostBasisCode
		,COST_BASIS_DESC        	 AS CostBasisDESC
		,MEDICAID_WELFARE_CD    	 AS MedicaidWelfareCode
		,MEDICAID_WELFARE_DESC  	 AS MedicaidWelfareDESC
		,SPCL_BEN_PLAN_COVG_CD  	 AS SpclBenPlanCovgCode
		,SPCL_BEN_PLAN_COVG_DESC	 AS SpclBenPlanCovgDESC
		,SPECIALTY_RX_CLAIM_CD  	 AS SpecialtyRxClaimCode
		,SPECIALTY_RX_CLAIM_DESC	 AS SpecialtyRxClaimDESC
		,INS_AUDIT_KEY          	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY          	 AS UpdateDimAuditKey
	FROM dbo.RXCLAIMPROFILE_DIM

GO
*/

-- JRH - reviewed 3/19/2019
--Jrh, this table is not used or connected to anything I can find... not sure where it come from but shoudl probably delete
/*
DROP VIEW IF EXISTS dw.GOCREATE VIEW dw.vwDimRxClaimIndicatoricator AS

	SELECT 
		 RX_CLAIM_IND_KEY     	 AS RxClaimIndicatorKey
		,DED_EXCL_IND         	 AS DedExclIndicator
		,FRONT_END_DED_CL_IND 	 AS FrontEndDedClIndicator
		,HSA_EXCL_IND         	 AS HsaExclIndicator
		,LIFE_MAX_BEN_EXCL_IND	 AS LifeMaxBenExclIndicator
		,MANAGED_INFUSION_IND 	 AS ManagedInfusionIndicator
		,MEM_MAX_BEN_EXCL_IND 	 AS MemMaxBenExclIndicator
		,STOPLOSS_EXCL_IND    	 AS StoplossExclIndicator
		,OUTDATED_ACTIVITY_IND	 AS OutdatedActivityIndicator
		,CUTBACK_IND          	 AS CutbackIndicator
		,INS_AUDIT_KEY        	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY        	 AS UpdateDimAuditKey
	FROM dbo.RX_CLAIM_IND_DIM

GO
*/

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimServiceArea
GO 
CREATE VIEW dw.vwDimServiceArea AS

	SELECT 
		 SERVICE_AREA_KEY	 AS DimServiceAreaKey
		,COUNTY_CD       	 AS CountyCode
		,COUNTY_NAME     	 AS CountyName
		,STATE_CD        	 AS StateCode
		,STATE_NAME      	 AS StateName
		,SERVICE_AREA    	 AS ServiceArea
	FROM dbo.SERVICE_AREA_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimServiceCategory
GO 
CREATE VIEW dw.vwDimServiceCategory AS

	SELECT 
		 SRVC_CAT_KEY       	 AS DimServiceCategoryKey
		,SRVC_CAT_CD        	 AS ServiceCategoryCode
		,MAJOR_SRVC_CAT_DESC	 AS MajorServiceCategoryDescription
		,MINOR_SRVC_CAT_DESC	 AS MinorServiceCategoryDescription
		,CAT_SEQ_NUM        	 AS CategorySequenceNumber						-- bv, 4/2, CategorySequenceNumber?
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.SERVICE_CAT_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimService 
GO 
CREATE VIEW dw.vwDimService AS

	SELECT 
		 SERV_KEY             	 AS DimServiceKey
		,SERV_CD              	 AS ServiceCode
		,SERV_DESC            	 AS ServiceDescription
		,SERV_CLAIM_TYPE_CD   	 AS ServiceClaimTypeCode
		,SERV_RULE            	 AS ServiceRule
		,SERV_DESC_XLOW       	 AS ServiceDescriptionXLow			-- not in data dictionary
		,SERV_TYPE_DESC       	 AS ServiceTypeDescription
		,BEHAVIORAL_HEALTH_IND	 AS BehavioralHealthIndicator
		,INS_AUDIT_KEY        	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY        	 AS UpdateDimAuditKey
	FROM dbo.SERVICE_DIM

GO

-- JRH - reviewed 3/19/2019
--JRH... don't think this is used anywhere... maybe we can remove? (could be used by a non Fact table)
DROP VIEW IF EXISTS dw.vwDimSource 
GO
CREATE VIEW dw.vwDimSource AS

	SELECT
		 SRC_KEY    	 AS DimSourceKey
		,[SOURCE]   	 AS DataSource
		,RECORD_TYPE	 AS RecordType
	FROM dbo.SOURCE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactSubscriberTier
GO 
CREATE VIEW dw.vwFactSubscriberTier AS

	
	SELECT
		 SUB_KEY          	 AS SubscriberDimMemberKey
		,GRP_SUBGRP_KEY   	 AS DimGroupSubgroupKey
		,PLAN_KEY         	 AS DimPlanKey
		,PROD_KEY         	 AS DimProductKey
		,CLASS_KEY        	 AS DimClassKey
		,YEAR_MONTH       	 AS YearMonth
		,YEAR_MONTH_DT_KEY	 AS YearMonthDimDateKey
		,ELIG_IND         	 AS EligibilityIndicator
		,TIER1_KEY        	 AS Tier1DimTierKey
		,TIER2_KEY        	 AS Tier2DimTierKey
		,TIER3_KEY        	 AS Tier3DimTierKey
		,TIER4_KEY        	 AS Tier4DimTierKey
		,TIER5_KEY        	 AS Tier5DimTierKey
		,DEP_SPOUSE_CNT   	 AS DependentSpouseCount
		,DEP_CHILD_CNT    	 AS DependentChildCount
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.SUBSCRIBER_TIER_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimTier 
GO 
CREATE VIEW dw.vwDimTier AS

	SELECT 
		 TIER_KEY          	 AS DimTierKey
		,TIER_CD           	 AS TierCode
		,TIER_NAME         	 AS TierName
		,TIER_DETAIL_CD    	 AS TierDetailCode
		,TIER_DETAIL_NAME  	 AS TierDetailName
		,TIER_GROUP_CD     	 AS TierGroupCode
		,TIER_GROUP_NAME   	 AS TierGroupName
		,TIER_PROD_CAT_CD  	 AS TierProductCategoryCode
		,TIER_PROD_CAT_NAME	 AS TierProductCategoryName
		,INS_AUDIT_KEY     	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY     	 AS UpdateDimAuditKey
	FROM dbo.TIER_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwBridgeTierMap 
GO
CREATE VIEW dw.vwBridgeTierMap AS

	SELECT 
		 TIER_MAP_KEY	 AS DimTierMapKey
		,TIER_FROM_KEY	 AS TierFromDimTierKey
		,TIER_FROM_CD	 AS TierFromCode
		,TIER_TO_KEY 	 AS TierToDimTierKey
		,TIER_TO_CD  	 AS TierToCode
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.TIER_MAP_BRIDGE

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimTimeZone 
GO 
CREATE VIEW dw.vwDimTimeZone AS
	
	SELECT 
		 TIME_ZONE_KEY 	 AS DimTimeZoneKey
		,TIME_ZONE_CD  	 AS TimeZoneCode
		,TIME_ZONE_DESC	 AS TimeZoneDescription
		,INS_AUDIT_KEY 	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY 	 AS UpdateDimAuditKey
	FROM dbo.TIME_ZONE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimTradingPartner
GO
CREATE VIEW dw.vwDimTradingPartner AS
	
	SELECT 
		 TRADG_PARTNR_KEY 	 AS DimTradingPartnerKey
		,TRADG_PARTNR_ID  	 AS TradingPartnerID
		,TRADG_PARTNR_DESC	 AS TradingPartnerDescription
		,INS_AUDIT_KEY    	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY    	 AS UpdateDimAuditKey
	FROM dbo.TRDG_PARTNR_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimTime
GO
CREATE VIEW dw.vwDimTime AS 

	SELECT 
		 TimeKey       	 AS DimTimekey
		,[Time]          AS [Time]
		,Time24        	 AS Time24
		,HourName      	 AS HourName
		,MinuteName    	 AS MinuteName
		,HourNumber    	 AS HourNumber
		,Hour24        	 AS Hour24
		,MinuteNumber  	 AS MinuteNumber
		,SecondNumber  	 AS SecondNumber
		,AMPM          	 AS AM_PM
		,ElapsedSeconds	 AS ElapsedSeconds
	FROM dbo.TimeDim

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimUM_Decision
GO 
CREATE VIEW dw.vwDimUM_Decision AS

	SELECT 
		 UM_DECISION_KEY                 	 AS DimUM_DecisionKey
		,FINAL_LVL_ANALYSIS              	 AS FinalLevelOfAnalysis
		,REVIEW_LVL                      	 AS ReviewLevel
		,DECISION                        	 AS Decision
		,TEAM                            	 AS Team
		,REASON_CD                       	 AS ReasonCode
		,REASON_DESC                     	 AS ReasonDescription
		,ATTEMPTED_VERBAL_NOTIFY         	 AS AttemptedToVerballyNotifyIndicator
		,CLINICAL_INTERVENTION_INDICATORS	 AS ClinicalInterventionIndicators
		,REPORT_TYPE_NEEDED              	 AS ReportTypeNeeded
		,PCP_APPROVAL                    	 AS PCP_ApprovedReferralFlag
		,SUBREFERRAL_AUTH_REQ            	 AS SubreferralAuthRequestedFlag
		,SUBREFERRAL_AUTH_APPROVED       	 AS SubreferralAuthApprovedFlag
		,INS_AUDIT_KEY                   	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY                   	 AS UpdateDimAuditKey
		,MED_NECESSITY_DENIAL            	 AS MedicalNecessityDenialFlag
		,GEN_BRND_MED_NECESSARY          	 AS GenericOrBrandMedicallyNecessary
		,APPEAL_EXISTS                   	 AS DoesAppealExist
		,AUTH_AGENT                      	 AS AuthorizingAgent
	FROM dbo.UM_DECISION_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimUM_EventDescription 
GO 
CREATE VIEW dw.vwDimUM_EventDescription AS

	
	SELECT 
		 UM_EVENT_DESC_KEY	 AS DimUM_EventDescriptionKey
		,EVENT_DESC       	 AS EventDescription
	FROM dbo.UM_EVENT_DESC_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimUM_RxDrug
GO
CREATE VIEW dw.vwDimUM_RxDrug AS

	SELECT 
		 UM_RXDRUG_KEY      	 AS DimUM_RxDrugKey
		,UM_RXDRUG_SCRKEY   	 AS UM_RxDrugSourceKey
		,NDC                	 AS NDC
		,GPI                	 AS GPI
		,DRUG_NAME          	 AS DrugName
		,DRUG_DESC          	 AS DrugDescription
		,ACTIVE_IND         	 AS DrugActiveFlag
		,CATEGORY           	 AS Category
		,CLASS              	 AS Class
		,PROTECTED_CLASS_IND	 AS ProtectedDrugClassFlag
		,MULTISOURCE_IND    	 AS MultisourceFlag
		,[ROUTE]          		 AS RouteOfAdministration
		,GENERIC_IND        	 AS GenericFlag
		,OTC_IND            	 AS OverTheCounterFlag
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.UM_RXDRUG_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimUM_Source
GO
CREATE VIEW dw.vwDimUM_Source AS

	SELECT 
		 UM_SOURCE_KEY	 AS DimUM_SourceKey
		,SOURCE_CD    	 AS DataSourceCode
		,SOURCE_NAME  	 AS DataSourceName
		,SOURCE_GRP   	 AS DataSourceGroup
		,FROM_PORTAL  	 AS FromWebPortalFlag
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.UM_SOURCE_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimUM_Status
GO 
CREATE VIEW dw.vwDimUM_Status AS

	SELECT 
		 UM_STATUS_KEY      	 AS DimUM_StatusKey
		,[STATUS]             	 AS RecordStatus
		,LENGTH_STAY_STATUS 	 AS LengthOfStayStatus
		,EXPEDITED          	 AS Expedited
		,HOSPITAL_STATUS    	 AS HospitalStatus
		,REOPENED           	 AS Reopened
		,REPLACED           	 AS Replaced
		,CANCELLATION_REASON	 AS CancellationReason
		,[PRIORITY]          	 AS [Priority]
		,AUTO_APPROVED      	 AS AutoApproved
		,TIMELY             	 AS WasTimelyCompleted
		,INS_AUDIT_KEY      	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY      	 AS UpdateDimAuditKey
	FROM dbo.UM_STATUS_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimUnitTest
GO
CREATE VIEW dw.vwDimUnitTest AS

	SELECT 
		 UNIT_TEST_KEY        	 AS DimUnitTestKey
		,TEST_NAME            	 AS UnitTestName
		,TEST_DESC            	 AS UnitTestDescription
		,TEST_GROUP           	 AS UnitTestGroup
		,RESULT_TYPE          	 AS ResultType
		,WARNING_VALUE        	 AS WarningValue
		,FAILURE_VALUE        	 AS FailureValue
		,BUSINESS_RULE        	 AS BusinessRule
		,EFFECTIVE_DATE       	 AS EffectiveDate
		,EXPIRATION_DATE      	 AS ExpirationDate
		,SOURCE_DB            	 AS SourceDB
		,SOURCE_SCRIPT        	 AS SourceScript
		,SOURCE_SCRIPT_TYPE   	 AS SourceScriptType
		,TARGET_DB            	 AS TargetDB
		,TARGET_SCRIPT        	 AS TargetScript
		,TARGET_SCRIPT_TYPE   	 AS TargetScriptType
		,TEST_GROUP_CD        	 AS TestGroupCode
		,SOURCE_SERVER_LINEAGE	 AS SourceServerLineage
		,TARGET_SERVER_LINEAGE	 AS TargetServerLineage
		,INS_AUDIT_KEY        	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY        	 AS UpdateDimAuditKey
  FROM dbo.UNIT_TEST_DIM
	
GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwFactUnitTest
GO 
CREATE VIEW dw.vwFactUnitTest AS

	SELECT 
		 UNIT_TEST_KEY	 AS DimUnitTestKey
		,TEST_DATE_KEY	 AS TestDimDateKey
		,TEST_TIME_KEY	 AS TestDimTimeKey
		,SOURCE_RESULT	 AS SourceResult
		,TARGET_RESULT	 AS TargetResult
		,RESULT       	 AS Result
		,RESULT_ABS   	 AS ResultAbs
		,TEST_DATETIME	 AS TestDateTime
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.UNIT_TEST_FACT

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimUser
GO 
CREATE VIEW dw.vwDimUser AS

	SELECT 
		 USER_KEY     	 AS DimUserKey
		,[USER_ID]       AS UserID
		,[USER_NAME]     AS UserName
		,USER_SITE_CD 	 AS UserSiteCode
		,USER_DEPT_ID 	 AS UserDepartmentID
		,USER_SUFFIX  	 AS UserSuffix
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.USER_DIM

GO

-- JRH - reviewed 3/19/2019
DROP VIEW IF EXISTS dw.vwDimVaccine
GO
CREATE VIEW dw.vwDimVaccine AS

	SELECT 
		 VACCINE_KEY  	 AS DimVaccineKey
		,CVX_CD       	 AS CVX_Code
		,CVX_DESC     	 AS CVX_Description
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
	FROM dbo.VACCINE_DIM

GO
