USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_CaremarkPAL]    Script Date: 2/27/2013 3:40:47 PM ******/
DROP PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_CaremarkPAL]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_CaremarkPAL]    Script Date: 2/27/2013 3:40:47 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/**********************************************************************************************************************/
--	Date of Change	Name			Description
--	2013-02-27		James Hanson	Created Sproc
--	2013-06-20		James Hanson	Adding in txtUniqueRecordID and txtUniqueRecordIDBase
--
/**********************************************************************************************************************/

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_CaremarkPAL] 
--execute [sp_INSERT_tblFactPharmacyClaimSTAGING_CaremarkPAL]
AS
BEGIN

	truncate table Mephitic.dbo.tblFactPharmacyClaimSTAGING_CaremarkPAL 

	INSERT INTO Mephitic.dbo.tblFactPharmacyClaimSTAGING_CaremarkPAL
	select 
		rtrim(RxNumber)												as [txtPrescriptionNumber]
		,rtrim(ProductID)											as [sysDimRxNDCNumberId]
		,rtrim(PharmacyID)											as [sysDimRxPharmacyId]
		,rtrim(CardholderID)										as [sysDimMemberId]
		,rtrim(CardholderID)										as [sysDimMemberCoverageId]
		,'COIHS'													as [sysDimGroupId]
		,''															as [sysDimProviderId]
		,convert(varchar,AdjudicationDate,112)						as [sysDimCalendarIdBilling]
		,convert(varchar,DateFilled,112)							as [sysDimCalendarIdFilled]
		,rtrim(DrugType)											as [sysDimRxDrugTypeId]
		,case rtrim(FormularyStatus)
			when 'I' then 'F'
			when 'J' then 'N'
			when 'K' then 'N'
			when 'N' then 'N'
			when 'P' then 'F'
			when 'Q' then 'N'
			when 'T' then 'F'
			when 'Y' then 'F'
		else rtrim(FormularyStatus)
		end															as [sysDimRxFormularyFlagId]
		,rtrim(DispensedAsWritten)									as [sysDimRxDAWProductSelectionId]
		,case rtrim(CostBasis)
			when '01' then '01'
			when '06' then '07'
			when '08' then '06'
			when '09' then '08'
			when '' then '00'	--Unknown
		else rtrim(CostBasis)+'_PAL'
		end															as [sysDimRxBasisOfCostDeterminationId]
		,rtrim(CompoundCode)										as [sysDimRXCompoundId]
		,case rtrim(PharmacyDispenserType)
			when '2' then 'G'
			when '4' then 'L'
			when '5' then 'M'
			when '6' then 'H'
			when '7' then 'D'
			when '12' then 'P'
			when '13' then 'Q'
			when '' then ''	--Unknown
		else rtrim(PharmacyDispenserType)+'_PAL'
		end															as [sysDimRxPharmacyTypeId]
		,''															as [sysDimRxBilledBasisId]			---research further
		,''															as [sysDimRxOtherCoverageId]			---research further
		,''															as [sysDimRxFederalDrugClassId]			---research further
		,'0'														as [sysDimBooleanIdMedicareBDrug]	--Medicaid claims
		,'0'														as [sysdimBooleanIdMedicareBClaim]	--Medicaid claims
		,'0'														as [sysDimBooleanIdMedicareDCoveredDrug]	--Medicaid claims
		,case rtrim(RecordStatusCode)
			when '1' then 'P'
			when '3' then 'R'
		else rtrim(RecordStatusCode)+'_PAL'
		end															as [sysDimRxClaimTypeId]
		,rtrim(FormularyStatus)										as [sysDimRxFormularyStatusId]
		,'CRK'															as [sysDimSourceId]
		,rtrim(ProductStrength)										as [txtDrugStrength]
		,rtrim(TherapyClass)										as [txtTherapeuticClassAHFS]
		,''															as [txtPersonCode]
		,case
			when PrescriberQualifier  = '01' 
				then rtrim(PrescriberID)
			else ''
		end															as [txtPrescriberId]
		,case
			when PrescriberQualifier  = '01' 
				then rtrim(PrescriberID)
			else ''
		end															as [txtPrescriberNPI]
		,case
			when PharmacyIDQualifier = '01' 
				then rtrim(PharmacyID)
			else ''
		end															as [txtPharmacyNPI]
		,''															as [txtBenefitCode]
		,''															as [txtRetroLICSCode]
		,FillNumber													as [txtNewRefillCode]
		,QuantityDispensed											as [numMetricQuantity]
		,DaysSupply													as [numDaysSupply]
		,IngredientCost												as [numIngredientCost]
		,DispensingFee												as [numDispensingFee]
		,(IngredientCost + DispensingFee + SalesTax) - NetDueAmount	as [numPatientPayAmount]
		,NetDueAmount												as [numBilledAmount]
		,VaccineAdminFeePaid										as [numAdminFee]
		,SalesTax													as [numSalesTax]
		,AverageWholesalePrice										as [numFullAWP]
		,UCRAmount													as [numUsualandCustomaryCharge]
		,NULL														as [numESIAncillaryAmount]
		,IngredientCost+DispensingFee+SalesTax+VaccineAdminFeePaid	as [numAmountClaimed]	--submitted amount
		,ProductSelectionAmt + ExceedingBenefitAmt					as [numAmountDissalowed]
		,NULL														as [numRetroLICSAmount]
		,NULL														as [numLICSSubsidyAmount]
		,TransactionID+convert(char(1),RecordStatusCode)			as txtUniqueRecordID
		,TransactionID												as txtUniqueRecordIDBase
	from Mephitic.dbo.aaCaremarkRxClaimDetail



	--Update Member Coverage
	UPDATE Mephitic.dbo.tblFactPharmacyClaimSTAGING_CaremarkPAL
	set sysDimMemberCoverageID = mc.[coveragenumber]
	FROM vsdimmembercoverage mc
	where sysDimMemberCoverageID = mc.membercardnumber
		and sysdimgroupid = mc.groupnumber
		and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
		and mc.SourceCode = 'PHT'	--PHTech only

	--Update Member -- based on coverage first
	UPDATE Mephitic.dbo.tblFactPharmacyClaimSTAGING_CaremarkPAL
	set sysDimMemberID = mc.MemberNumber
	FROM vsdimmembercoverage mc
	where sysDimMemberId = mc.membercardnumber
		and sysdimgroupid = mc.groupnumber
		and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
		and mc.SourceCode = 'PHT'	--PHTech only

	--Update Member -- based on coverage second
	UPDATE Mephitic.dbo.tblFactPharmacyClaimSTAGING_CaremarkPAL
	set sysDimMemberID = mc.MemberNumber
	FROM vsdimmembercoverage mc
	where sysDimMemberId = mc.membercardnumber
		and sysdimgroupid = mc.groupnumber
		--and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
		and mc.SourceCode = 'PHT'	--PHTech only
		and ISNUMERIC(sysDimMemberID) = 0	--not an integer (hasn't been updated yet)


	--Update Member Records to default that are umatched
	UPDATE Mephitic.dbo.tblFactPharmacyClaimSTAGING_CaremarkPAL
	set sysDimMemberID = ''
	where ISNUMERIC(sysDimMemberID) = 0

	--Update MemberCoverage records to default that are unmatched
	UPDATE Mephitic.dbo.tblFactPharmacyClaimSTAGING_CaremarkPAL
	set sysDimMemberCoverageID = ''
	where sysDimMemberCoverageID not like 'PHT%'


	--match Medicaid records to Phtech Providers
	UPDATE Mephitic.dbo.tblFactPharmacyClaimSTAGING_CaremarkPAL
	SET [sysdimproviderid] = txtProviderCode
	FROM tblDimProvider 
	where 
		txtPrescriberNPI = txtNPI
		and txtDimSourceCode = 'PHT'
		and sysDimGroupID = 'COIHS'	--only update Medicaid Records
	
	
END





















GO


