USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaim_711Rx]    Script Date: 06/18/2012 13:22:09 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactPharmacyClaim_711Rx]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaim_711Rx]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaim_711Rx]    Script Date: 06/18/2012 13:22:09 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
/*********************************************************************************************************************************************************/
--2012-08-02	James Hanson	Modified Provider Join to not join to COI (PowerStepp) provider since they have the same value as some PHTech Providers
--2012-08-02	James Hanson	Performing testing, making minor changes as necessary

/*********************************************************************************************************************************************************/

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaim_711Rx]
	--execute [sp_INSERT_tblFactPharmacyClaim_711Rx]
AS

BEGIN



PRINT 'Inserting Rx Claim Data'



INSERT INTO tblFactPharmacyClaim

SELECT DISTINCT

	[txtPrescriptionNumber] AS [txtPrescriptionNumber]
									,ndcnumber.sysid AS [sysDimRxNDCNumberId]
									,pharmacy.sysid AS [sysDimRxPharmacyId]
									,member.sysid AS [sysDimMemberId]
									,membercoverage.sysid AS [sysDimMemberCoverageId]
									,groups.sysid AS [sysDimGroupId]
									,provider.sysid AS [sysDimProviderId]
									,billingdate.sysid AS [sysDimCalendarIdBilling]
									,filleddate.sysid AS [sysDimCalendarIdFilled]
									,drugtype.sysid AS [sysDimRxDrugTypeId]
									,formularyflag.sysid AS [sysDimRxFormularyFlagId]
									,DAWProductSelection.SYSID as [sysDimRxDAWProductSelectionId]
									,BasisOfCostDetermination.SYSID as [sysDimRxBasisOfCostDeterminationId]
									,compound.sysid AS [sysDimRxCompoundId]
									,PharmacyType.sysid AS [sysDimRxPharmacyTypeId]
									,BilledBasis.sysid AS [sysDimRxBilledBasisId]
									,OtherCoverage.sysid AS [sysDimRxOtherCoverageId]
									,FederalDrugClass.sysid AS [sysDimRxFederalDrugClassId]
									,BooleanIdMedicareBDrug.sysid AS [sysDimBooleanIdMedicareBDrug]
									,BooleanIdMedicareBClaim.sysid AS [sysdimBooleanIdMedicareBClaim]
									,BooleanIdMedicareDCoveredDrug.sysid AS [sysDimBooleanIdMedicareDCoveredDrug]
									,ClaimType.sysid AS [sysDimRxClaimTypeId]
									,FormularyStatus.sysid AS [sysDimRxFormularyStatusId]
									,source.sysid AS [sysDimSourceId]
	,[txtDrugStrength] AS [txtDrugStrength]
	,[txtTherapeuticClassAHFS] AS [txtTherapeuticClassAHFS]
	,[txtPersonCode] AS [txtPersonCode]
	,[txtPrescriberId] AS [txtPrescriberId]
	,[txtPrescriberNPI] AS [txtPrescriberNPI]
	,[txtPharmacyNPI] AS [txtPharmacyNPI]
	,[txtBenefitCode] AS [txtBenefitCode]
	,[txtRetroLICSCode] AS [txtRetroLICSCode]
	,[txtNewRefillCode] as [txtNewRefillCode]
	,[numMetricQuantity] AS[numMetricQuantity]
	,[numDaysSupply] AS [numDaysSupply]
	,[numIngredientCost] AS [numIngredientCost]
	,[numDispensingFee] AS [numDispensingFee]
	,[numPatientPayAmount] AS [numPatientPayAmount]
	,[numBilledAmount] AS [numBilledAmount]
	,[numAdminFee] AS [numAdminFee]
	,[numSalesTax] AS [numSalesTax]
	,[numFullAWP] AS [numFullAWP]
	,[numUsualandCustomaryCharge] AS [numUsualandCustomaryCharge]
	,[numESIAncillaryAmount] AS [numESIAncillaryAmount]
	,[numAmountClaimed] AS [numAmountClaimed]
	,[numAmountDissalowed] AS [numAmountDissalowed]
	,[numRetroLICSAmount] AS [numRetroLICSAmount]
	,[numLICSSubsidyAmount] AS [numLICSSubsidyAmount]
	,txtUniqueRecordID as txtUniqueRecordID
	,txtUniqueRecordIDBase as txtUniqueRecordIDBase


FROM MEPHITIC.DBO.[tblFactPharmacyClaimSTAGING_711Rx] tblFactPharmacyClaimSTAGING

LEFT OUTER JOIN  tbldimRxNDCNumber ndcnumber
	on ndcnumber.txtndcnumber = tblFactPharmacyClaimSTAGING.[sysDimRxNDCNumberId]

LEFT OUTER JOIN  tbldimRxPharmacy Pharmacy
	on Pharmacy.txtPharmacyNumber = tblFactPharmacyClaimSTAGING.[sysDimRxPharmacyId]

LEFT OUTER JOIN  tbldimMember Member
	on Member.txtMemberNumber = tblFactPharmacyClaimSTAGING.[sysDimMemberId]

LEFT OUTER JOIN  tbldimMemberCoverage MemberCoverage
	on MemberCoverage.txtCoverageNumber = tblFactPharmacyClaimSTAGING.[sysDimMemberCoverageId]

LEFT OUTER JOIN  tbldimGroup Groups 
	on Groups.txtGroupNumber = tblFactPharmacyClaimSTAGING.[sysDimGroupId]

LEFT OUTER JOIN  tbldimProvider Provider
	on Provider.txtProviderCode = tblFactPharmacyClaimSTAGING.[sysDimProviderId]
	and Provider.txtDimSourceCode <> 'COI'	--phtech and COI have dup provider codes so exclude COI from the join since we don't want to match to COI data

LEFT OUTER JOIN  tbldimCalendar BillingDate
	on BillingDate.syscaldateid = tblFactPharmacyClaimSTAGING.[sysDimCalendarIdBilling]

LEFT OUTER JOIN  tbldimCalendar FilledDate
	on FilledDate.syscaldateid = tblFactPharmacyClaimSTAGING.[sysDimCalendarIdFilled]

LEFT OUTER JOIN  tbldimrxdrugtype drugtype
	on drugtype.txtdrugtypecode = tblFactPharmacyClaimSTAGING.[sysDimRxDrugTypeId]

LEFT OUTER JOIN  tbldimrxformularyflag formularyflag
	on formularyflag.txtformularyflagCode = tblFactPharmacyClaimSTAGING.[sysDimRxFormularyFlagId]

LEFT OUTER JOIN  tblDimRxDAWProductSelection DAWProductSelection
	on DAWProductSelection.txtDAWProductSelectioncode = tblFactPharmacyClaimSTAGING.[sysDimRxDAWProductSelectionId]

LEFT OUTER JOIN  tblDimRxBasisOfCostDetermination BasisOfCostDetermination
	on BasisOfCostDetermination.txtBasisOfCostDeterminationcode = tblFactPharmacyClaimSTAGING.[sysDimRxBasisOfCostDeterminationId]

LEFT OUTER JOIN  tblDimRxcompound compound
	on compound.txtcompoundcode = tblFactPharmacyClaimSTAGING.[sysDimRxCompoundId]

LEFT OUTER JOIN  tblDimRxPharmacyType PharmacyType
	on PharmacyType.txtPharmacyTypecode = tblFactPharmacyClaimSTAGING.[sysDimRxPharmacyTypeId]

LEFT OUTER JOIN  tblDimRxBilledBasis BilledBasis
	on BilledBasis.txtBilledBasiscode = tblFactPharmacyClaimSTAGING.[sysDimRxBilledBasisId]

LEFT OUTER JOIN  tblDimRxOtherCoverage OtherCoverage
	on OtherCoverage.txtOtherCoveragecode = tblFactPharmacyClaimSTAGING.[sysDimRxOtherCoverageId]

LEFT OUTER JOIN  tblDimRxFederalDrugClass FederalDrugClass
	on FederalDrugClass.txtFederalDrugClasscode = tblFactPharmacyClaimSTAGING.[sysDimRxFederalDrugClassId]

LEFT OUTER JOIN  tblDimBoolean BooleanIdMedicareBDrug
	on BooleanIdMedicareBDrug.intBooleanValue = tblFactPharmacyClaimSTAGING.[sysDimBooleanIdMedicareBDrug]

LEFT OUTER JOIN  tblDimBoolean BooleanIdMedicareBClaim
	on BooleanIdMedicareBClaim.intBooleanValue = tblFactPharmacyClaimSTAGING.[sysdimBooleanIdMedicareBClaim]

LEFT OUTER JOIN  tblDimBoolean BooleanIdMedicareDCoveredDrug
	on BooleanIdMedicareDCoveredDrug.intBooleanValue = tblFactPharmacyClaimSTAGING.[sysDimBooleanIdMedicareDCoveredDrug]

LEFT OUTER JOIN  tblDimrxClaimType ClaimType
	on ClaimType.txtclaimtypecode = tblFactPharmacyClaimSTAGING.[sysDimRxClaimTypeId]

LEFT OUTER JOIN  tbldimSource source
	on source.txtsourcecode = tblFactPharmacyClaimSTAGING.[sysDimSourceId]


LEFT OUTER JOIN  tbldimRxFormularyStatus FormularyStatus
	on FormularyStatus.txtFormularyStatusCode = tblFactPharmacyClaimSTAGING.[sysDimRxFormularyStatusId]




END
GO


