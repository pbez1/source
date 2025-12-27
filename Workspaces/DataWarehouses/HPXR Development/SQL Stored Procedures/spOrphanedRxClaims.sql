USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spOrphanedRxClaims]    Script Date: 7/11/2018 9:43:30 AM ******/
DROP PROCEDURE [dbo].[spOrphanedRxClaims]
GO

/****** Object:  StoredProcedure [dbo].[spOrphanedRxClaims]    Script Date: 7/11/2018 9:43:30 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2015-03-17
-- Description:	Populate a staging table with Orphaned Facets Rx Claims that need to be matched and loading into RXCLAIMLINE_FACT
-- Change Log
-- Date			User			Description of Change
-- 2015-03-17	James Hanson	Created Sproc
-- 2015-04-10	James Hanson	Added logic to validate that facets claim has been processed
-- 2018-02-22	James Hanson	Modifying to work with new reversal logic being applied throughout HPXR (create reversal of adjusted claim then use adjustment if not denied)
-- 2018-03-13	James Hanson	Addtitional Tweaks to work with new reversal logic (reversal shoudl use same claim id as claim it's reversing)
-- 2018-04-02	James Hanson	Added logic (seperate query) to pull in records adjusted in facets only and the adjustment is to a claim that was reversed at the PBM. For this the reversal will already exist but the 
--								adjustment won't see we have to have some different filters. Add field to indicate if the reversal already exists and if so the ETL will only enter an adjustment
-- 2018-07-09	James Hanson	Added Denied Indciator field and changed Days Supply and Quantity Dispensed to use the field from the original claim. Will set logic in the ETL to set those to 0 when denied and is not the reveral record
-- 2020-03-09	James Hanson	Added the following Providers to Adjusted only in Facets query:
--								'3999991'	--Out of Country Professional (we added this becuase some claims are getting adjsuted to it, likely in error... adding this in does not cause any inadvertent claims to get contrived though i would prefer to keep this list of providers small and set)
--								'3999997'	--No PCP Selected, PCP (we added this becuase some claims are getting adjsuted to it, likely in error... adding this in does not cause any inadvertent claims to get contrived though i would prefer to keep this list of providers small and set)
--
-- =============================================
/*testing
	exec spOrphanedRxClaims
	
*/
CREATE PROCEDURE [dbo].[spOrphanedRxClaims]
	
as
BEGIN
	--exec [spOrphanedRxClaims]
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	Truncate Table  HPXR_STAGE.stage.[OrphanedRxClaims]


	--Find new adjustments in Facets only (they are adjustments to a claim that was adjusted\reversed by the PBM)
	INSERT INTO  HPXR_STAGE.stage.[OrphanedRxClaims]
	SELECT
		crmk.[FileClaimID]
		,crmk.[FileHeaderID]
		,crmk.[RecordType]
		,crmk.[RecordIndicator]
		,crmk.[CardholderID]
		,crmk.[CardholderLastName]
		,crmk.[CardholderFirstName]
		,crmk.[CardholderMiddleInitial]
		,crmk.[CardholderBirthDate]
		,crmk.[PatientLastName]
		,crmk.[PatientFirstName]
		,crmk.[PatientMiddleInitial]
		,crmk.[PatientBirthDate]
		,crmk.[PatientGender]
		,crmk.[PatientRelationship]
		,crmk.[PatientAge]
		,crmk.[GroupID]
		,crmk.[CarrierNumber]
		,crmk.[PolicyNumber]
		,crmk.[BillingAccountNumber]
		,crmk.[CopayModifierID]
		,crmk.[OtherCoverageCode]
		,crmk.[PharmacyIDQualifier]
		,crmk.[PharmacyID]
		,crmk.[PharmacyName]
		,crmk.[PharmacyAddr1]
		,crmk.[PharmacyAddr2]
		,crmk.[PharmacyCity]
		,crmk.[PharmacyState]
		,crmk.[PharmacyZip]
		,crmk.[PharmacyPhone]
		,crmk.[PharmacyDispenserType]
		,crmk.[NetworkReimbursementID]
		,crmk.[PrescriberQualifier]
		,crmk.[PrescriberID]
		,crmk.[PrescriberLastName]
		,crmk.[PrescriberFirstName]
		,crmk.[RecordStatusCode]
		,crmk.[ClaimMediaType]
		,crmk.[PaymentClarificationCode]
		,crmk.[ProductIDQualifier]
		,crmk.[ProductID]
		,crmk.[DateFilled]
		,crmk.[AdjudicationDate]
		,crmk.[BillingCycleEndDate]
		,crmk.[RxNumber]
		,crmk.[RxNumberQualifier]
		,crmkOrig.[QuantityDispensed]	--if adjustment is denied thsi will get set to 0, if later paid we need to reverse it out!
		,crmk.FillNumber
		,crmkOrig.[DaysSupply]	--if adjustment is denied thsi will get set to 0, if later paid we need to reverse it out!
		,crmk.[DateRxWritten]
		,crmk.[DispensedAsWritten]
		,crmk.[AuthorizedNumberRefills]
		,crmk.[UnitOfMeasure]
		,crmk.[OriginalQuantity]
		,crmk.[OriginalDaysSupply]
		,crmk.[CompoundCode]
		,crmk.[RejectCode1]
		,crmk.[RejectCode2]
		,crmk.[RejectCode3]
		,crmk.[DatabaseIndicator]
		,crmk.[ProductName]
		,crmk.[GenericName]
		,crmk.[ProductStrength]
		,crmk.[DosageFormCode]
		,crmk.[DrugType]
		,crmk.[MaintenanceDrugInd]
		,crmk.[DrugCategoryCode]
		,crmk.[SubmissionClarifyCode]
		,crmk.[GCNNumber]
		,crmk.[UniversalSystemClass]
		,crmk.[GenericProductID]
		,crmk.[MedBMedD]
		,crmk.[TherapyClass]
		,crmk.[FormularyStatus]
		,crmk.[IngredientCost]
		,crmk.[DispensingFee]
		,crmk.[TotalPaid]
		,crmk.[SalesTax]
		,crmk.[TotalPaidByPatient]
		,crmk.[Copay]
		,crmk.[Coinsurance]
		,crmk.[ProductSelectionAmt]
		,crmk.[Deductible]
		,crmk.[MACInd]
		,crmk.[CostBasis]
		,crmk.[GenericInd]
		,crmk.[OOPAmount]
		,crmk.[AWPInd]
		,crmk.[AverageWholesalePrice]
		,crmk.[IngredientCostSub]
		,crmk.[UCRAmount]
		,crmk.[FlatSalesTax]
		,crmk.[PctSalesTax]
		,crmk.[IncentiveFee]
		,crmk.[NetDueAmount]
		,crmk.[BasisReimbursement]
		,crmk.[AccumDeductible]
		,crmk.[ExceedingBenefitAmt]
		,crmk.[BasisCopay]
		,crmk.[InvoiceAmount]
		,crmk.[AdjustmentID]
		,crmk.[PriorAuthCode]
		,crmk.[AdjustmentReasonCode]
		,crmk.[AdjustmentType]
		,crmk.[TransactionIDxRef]
		,crmk.[COBInd]
		,crmk.[COBPirmaryPaidAmount]
		,crmk.[OPARAmount]
		,crmk.[COBPirmaryCopayAmount]
		,crmk.[TransactionID]
		,crmk.[TransactionIDBase]
		,crmk.[TransactionIDSeq]
		,crmk.[GeneralPurpose1]
		,crmk.[GeneralPurpose2]
		,crmk.[GeneralPurpose3]
		,crmk.[GeneralPurpose4]
		,crmk.[AccountID]
		,crmk.[CareFacility]
		,crmk.[SpecialtyRxInd]
		,crmk.[SpecialtyExpenseInd]
		,crmk.[BillingReportingCode]
		,crmk.[CardholderAltID]
		,crmk.[HSAExclusionFlag]
		,crmk.[DedExclusionFlag]
		,crmk.[SLExclusionFlag]
		,crmk.[MaxExclusionFlag]
		,crmk.[LTExclusionFlag]
		,crmk.[ProcessorDefinedData]
		,crmk.[PlanCodeExtension]
		,crmk.[VaccineAdminFeePaid]
		,crmk.[DrugAdminFeeTypeCode]
		,crmk.[MaintenanceChoiceInd]
		,crmk.[AppiedHRAAmount]
		,crmk.[CLCL_ID]
		,crmk.[MEME_CK]
		,crmk.[ProcessStatus]
		,crmk.[ProcessDate]
		,crmk.[CreatedBy]
		,crmk.[CreatedDate]
		,crmk.[ModifiedBy]
		,crmk.[ModifiedDate]
		,crmk.[FinalPlanCode]
		,crmk.[FULL_CLCL_ID]
		,crmk.[Contrived]
		,crmk.[ContrivedDate]
		,crmk.[ContrivedFromTransactionID]
		,crmk.[ContrivedFromTransactionIDBase]
		,crmk.[ContrivedFromRecordStatusCode]
		,crmk.[ContrivedReason] 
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
		,case when crmkRev.CLCL_ID is not null then 1 else 0 end ReversalExists --does reversal already exist?
		,case
			when CMC_CDML_CL_LINE.CDML_ALLOW = 0
				then 1
			else 0
		end as DeniedInd
	FROM
		FACETS.dbo.CMC_CLCL_CLAIM AS CMC_CLCL_CLAIM
			Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CMC_CDML_CL_LINE 
				ON CMC_CLCL_CLAIM.CLCL_ID = CMC_CDML_CL_LINE.CLCL_ID
			--join to caremark contrived to pull in original record
			join HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived] crmk
			on convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) = crmk.FULL_CLCL_ID	--find prior caremark record
				and crmk.RecordStatusCode <> '3'	--don't pull the reversal record

			join HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived] crmkRev
			on convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) = crmkRev.FULL_CLCL_ID	--find if the claim has already been reversed (in this case they should be but adjustment won't be in stage yet)
				and crmkRev.RecordStatusCode = '3'	-- pull the reversal record
			join HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived] crmkOrig
				on convert(varchar(50),left(CMC_CLCL_CLAIM.CLCL_ID,10))+convert(varchar(2),'00') = crmkOrig.FULL_CLCL_ID	--find original caremark record
				and crmkOrig.RecordStatusCode <> '3'	--don't pull the reversal record
			
	WHERE
		--CMC_CLCL_CLAIM.CLCL_ID like '1440716354%' and
		--CMC_CLCL_CLAIM.CLCL_ID like '1642233393%' and	--test claims
		CMC_CLCL_CLAIM.[CLCL_CUR_STS] in ('02','81','89','91')
		AND
		CMC_CLCL_CLAIM.CSPD_CAT = 'K'	--Pharmacy Product
		and
		CMC_CLCL_CLAIM.PRPR_ID in	--Proper Provider records for Caremark Rx Claims
		(
			'3999992'	--Caremark Pharmacy
			,'3999996'	--Caremark Pharmacy Integrated
			,'3999999'	--Prescription Drugs (Member is over their Deductible - (Applied in full))
		)
		and
		CMC_CLCL_CLAIM.CLCL_ID not like '%00'	--exclude originals
		and
		--crmkRev.CLCL_ID is null	--make sure adjustment record isn't already in Caremark
	--	and
		CMC_CLCL_CLAIM.CLCL_ID not in	--adjustment record not already in Caremark
		(
			select FULL_CLCL_ID 
			from HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived]
		)
		and
		--make sure prior claim is in table (if second adjustment in sequence and 1st adjustment not already processed then don't include, will get next time)
		convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) IN
		(
			select FULL_CLCL_ID 
			from HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived]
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
					'3999992'	--Caremark Pharmacy
					,'3999996'	--Caremark Pharmacy Integrated
					,'3999999'	--Prescription Drugs (Member is over their Deductible - (Applied in full))
			
				)
				and
				ISNUMERIC(futAdj.CLCL_ID) = 1
				and
				futAdj.[CLCL_CUR_STS] in ('02','81','89','91')
				and
				convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)+1) = futAdj.CLCL_ID
				
			
		)

	--Find new adjustments in Facets only (adjustment from non adjusted\reversed by the PBM)
	INSERT INTO HPXR_STAGE.stage.[OrphanedRxClaims]
	SELECT
		crmk.[FileClaimID]
		,crmk.[FileHeaderID]
		,crmk.[RecordType]
		,crmk.[RecordIndicator]
		,crmk.[CardholderID]
		,crmk.[CardholderLastName]
		,crmk.[CardholderFirstName]
		,crmk.[CardholderMiddleInitial]
		,crmk.[CardholderBirthDate]
		,crmk.[PatientLastName]
		,crmk.[PatientFirstName]
		,crmk.[PatientMiddleInitial]
		,crmk.[PatientBirthDate]
		,crmk.[PatientGender]
		,crmk.[PatientRelationship]
		,crmk.[PatientAge]
		,crmk.[GroupID]
		,crmk.[CarrierNumber]
		,crmk.[PolicyNumber]
		,crmk.[BillingAccountNumber]
		,crmk.[CopayModifierID]
		,crmk.[OtherCoverageCode]
		,crmk.[PharmacyIDQualifier]
		,crmk.[PharmacyID]
		,crmk.[PharmacyName]
		,crmk.[PharmacyAddr1]
		,crmk.[PharmacyAddr2]
		,crmk.[PharmacyCity]
		,crmk.[PharmacyState]
		,crmk.[PharmacyZip]
		,crmk.[PharmacyPhone]
		,crmk.[PharmacyDispenserType]
		,crmk.[NetworkReimbursementID]
		,crmk.[PrescriberQualifier]
		,crmk.[PrescriberID]
		,crmk.[PrescriberLastName]
		,crmk.[PrescriberFirstName]
		,crmk.[RecordStatusCode]
		,crmk.[ClaimMediaType]
		,crmk.[PaymentClarificationCode]
		,crmk.[ProductIDQualifier]
		,crmk.[ProductID]
		,crmk.[DateFilled]
		,crmk.[AdjudicationDate]
		,crmk.[BillingCycleEndDate]
		,crmk.[RxNumber]
		,crmk.[RxNumberQualifier]
		,crmkOrig.[QuantityDispensed]	--if adjustment is denied thsi will get set to 0, if later paid we need to reverse it out!
		,crmk.FillNumber
		,crmkOrig.[DaysSupply]	--if adjustment is denied thsi will get set to 0, if later paid we need to reverse it out!
		,crmk.[DateRxWritten]
		,crmk.[DispensedAsWritten]
		,crmk.[AuthorizedNumberRefills]
		,crmk.[UnitOfMeasure]
		,crmk.[OriginalQuantity]
		,crmk.[OriginalDaysSupply]
		,crmk.[CompoundCode]
		,crmk.[RejectCode1]
		,crmk.[RejectCode2]
		,crmk.[RejectCode3]
		,crmk.[DatabaseIndicator]
		,crmk.[ProductName]
		,crmk.[GenericName]
		,crmk.[ProductStrength]
		,crmk.[DosageFormCode]
		,crmk.[DrugType]
		,crmk.[MaintenanceDrugInd]
		,crmk.[DrugCategoryCode]
		,crmk.[SubmissionClarifyCode]
		,crmk.[GCNNumber]
		,crmk.[UniversalSystemClass]
		,crmk.[GenericProductID]
		,crmk.[MedBMedD]
		,crmk.[TherapyClass]
		,crmk.[FormularyStatus]
		,crmk.[IngredientCost]
		,crmk.[DispensingFee]
		,crmk.[TotalPaid]
		,crmk.[SalesTax]
		,crmk.[TotalPaidByPatient]
		,crmk.[Copay]
		,crmk.[Coinsurance]
		,crmk.[ProductSelectionAmt]
		,crmk.[Deductible]
		,crmk.[MACInd]
		,crmk.[CostBasis]
		,crmk.[GenericInd]
		,crmk.[OOPAmount]
		,crmk.[AWPInd]
		,crmk.[AverageWholesalePrice]
		,crmk.[IngredientCostSub]
		,crmk.[UCRAmount]
		,crmk.[FlatSalesTax]
		,crmk.[PctSalesTax]
		,crmk.[IncentiveFee]
		,crmk.[NetDueAmount]
		,crmk.[BasisReimbursement]
		,crmk.[AccumDeductible]
		,crmk.[ExceedingBenefitAmt]
		,crmk.[BasisCopay]
		,crmk.[InvoiceAmount]
		,crmk.[AdjustmentID]
		,crmk.[PriorAuthCode]
		,crmk.[AdjustmentReasonCode]
		,crmk.[AdjustmentType]
		,crmk.[TransactionIDxRef]
		,crmk.[COBInd]
		,crmk.[COBPirmaryPaidAmount]
		,crmk.[OPARAmount]
		,crmk.[COBPirmaryCopayAmount]
		,crmk.[TransactionID]
		,crmk.[TransactionIDBase]
		,crmk.[TransactionIDSeq]
		,crmk.[GeneralPurpose1]
		,crmk.[GeneralPurpose2]
		,crmk.[GeneralPurpose3]
		,crmk.[GeneralPurpose4]
		,crmk.[AccountID]
		,crmk.[CareFacility]
		,crmk.[SpecialtyRxInd]
		,crmk.[SpecialtyExpenseInd]
		,crmk.[BillingReportingCode]
		,crmk.[CardholderAltID]
		,crmk.[HSAExclusionFlag]
		,crmk.[DedExclusionFlag]
		,crmk.[SLExclusionFlag]
		,crmk.[MaxExclusionFlag]
		,crmk.[LTExclusionFlag]
		,crmk.[ProcessorDefinedData]
		,crmk.[PlanCodeExtension]
		,crmk.[VaccineAdminFeePaid]
		,crmk.[DrugAdminFeeTypeCode]
		,crmk.[MaintenanceChoiceInd]
		,crmk.[AppiedHRAAmount]
		,crmk.[CLCL_ID]
		,crmk.[MEME_CK]
		,crmk.[ProcessStatus]
		,crmk.[ProcessDate]
		,crmk.[CreatedBy]
		,crmk.[CreatedDate]
		,crmk.[ModifiedBy]
		,crmk.[ModifiedDate]
		,crmk.[FinalPlanCode]
		,crmk.[FULL_CLCL_ID]
		,crmk.[Contrived]
		,crmk.[ContrivedDate]
		,crmk.[ContrivedFromTransactionID]
		,crmk.[ContrivedFromTransactionIDBase]
		,crmk.[ContrivedFromRecordStatusCode]
		,crmk.[ContrivedReason] 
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
		,case when crmkRev.CLCL_ID is not null then 1 else 0 end ReversalExists --does reversal already exist?
			,case
			when CMC_CDML_CL_LINE.CDML_ALLOW = 0
				then 1
			else 0
		end as DeniedInd
	
	FROM
		FACETS.dbo.CMC_CLCL_CLAIM AS CMC_CLCL_CLAIM
			Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CMC_CDML_CL_LINE 
				ON CMC_CLCL_CLAIM.CLCL_ID = CMC_CDML_CL_LINE.CLCL_ID
			--join to caremark contrived to pull in original record
			join HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived] crmk
			on convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) = crmk.FULL_CLCL_ID	--find prior caremark record
				and crmk.RecordStatusCode <> '3'	--don't pull the reversal record

			left join HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived] crmkRev
			on convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) = crmkRev.FULL_CLCL_ID	--find if the claim has already been reversed
				and crmkRev.RecordStatusCode = '3'	-- pull the reversal record

			join HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived] crmkOrig
				on convert(varchar(50),left(CMC_CLCL_CLAIM.CLCL_ID,10))+convert(varchar(2),'00') = crmkOrig.FULL_CLCL_ID	--find original caremark record
				and crmkOrig.RecordStatusCode <> '3'	--don't pull the reversal record
			
	WHERE
		--CMC_CLCL_CLAIM.CLCL_ID = '144050666001'	--test claims
		--and
		CMC_CLCL_CLAIM.[CLCL_CUR_STS] in ('02','81','89','91')
		AND
		CMC_CLCL_CLAIM.CSPD_CAT = 'K'	--Pharmacy Product
		and
		CMC_CLCL_CLAIM.PRPR_ID in	--Proper Provider records for Caremark Rx Claims
		(
			'3999992'	--Caremark Pharmacy
			,'3999996'	--Caremark Pharmacy Integrated
			,'3999999'	--Prescription Drugs (Member is over their Deductible - (Applied in full))
			,'3999991'	--Out of Country Professional (we added this becuase some claims are getting adjsuted to it, likely in error... adding this in does not cause any inadvertent claims to get contrived though i would prefer to keep this list of providers small and set)
			,'3999997'	--No PCP Selected, PCP (we added this becuase some claims are getting adjsuted to it, likely in error... adding this in does not cause any inadvertent claims to get contrived though i would prefer to keep this list of providers small and set)
		)
		and
		CMC_CLCL_CLAIM.CLCL_ID not like '%00'	--exclude originals
		and
		crmkRev.CLCL_ID is null	--make sure adjustment record isn't already in Caremark
		and
		CMC_CLCL_CLAIM.CLCL_ID not in	--adjustment record not already in Caremark
		(
			select FULL_CLCL_ID 
			from HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived]
		)
		and
		--make sure prior claim is in table (if second adjustment in sequence and 1st adjustment not already processed then don't include, will get next time)
		convert(varchar(50),convert(bigint,CMC_CLCL_CLAIM.CLCL_ID)-1) IN
		(
			select FULL_CLCL_ID 
			from HPXR_STAGE.[stage].[aaCaremarkRxClaimDetailwContrived]
		)
		
END


GO


