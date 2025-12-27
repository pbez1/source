USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLine]    Script Date: 03/18/2009 11:35:41 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimLine]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimLine]

--execute [dbo].[sp_INSERT_tblFactClaimLine]
-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- Change Log:
-- 2014-06-27		James Hanson	Adding numFFSEquivelantAmount
--
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimLine]
	
AS

BEGIN


--adding to speed up next insert
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') AND name = N'AI_tblFactClaim_txtClaimNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactClaim_txtClaimNumber] ON [dbo].[tblFactClaim] 
(
	[txtClaimNumber] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]



/*  Begin dbo.tblFactClaimLine  */
PRINT 'Inserting Claim line Data'

/*Ran in 48 minutes to load 6.4 million rows on 12/22/08*/
INSERT INTO tblFactClaimLine

		SELECT DISTINCT 
																factclaim.sysid AS [sysFactClaimId]
		,factclaimline.[txtClaimNumber]
		,factclaimline.[txtFormattedClaimNumber]
		,factclaimline.[intClaimLineNumber]
		,factclaimline.[txtClaimLineKey]
		,factclaimline.[txtOriginalClaimNumber]
																,dimclaimstatus.sysid AS [sysDimClaimStatusId]
																,DIMMEMBER.sysid AS [sysDimMemberId]
																,dimmembercoverage.sysid AS [sysDimMemberCoverageId] --dimmembercoverage.sysid AS [sysDimMemberCoverageId]
																,NULL AS [sysFactMemberMonthId]
		,factclaimline.[txtPatientAccountNumber]
																,dimgroup.sysid AS [sysDimGroupId]
																,dimprovider.sysid AS [sysDimProviderId]
																,tblFACTauthorization.sysid AS [sysFactAuthorizationId]  -- Added cchpreport build 1.7.0  AJS
																,dimvendor.sysid AS [sysDimVendorId]
																,dimpaiddate.sysid AS [sysDimCalendarIdPaid]
																,dimservicedate.sysid AS [sysDimCalendarIdService]
																,dimreceivedate.sysid AS [sysDimCalendarIdReceive]
																,dimcreatedate.sysid AS [sysDimCalendarIdCreate]
																,dimserviceenddate.sysid AS [sysDimCalendarIdServiceEnd]
																,dimcleandate.sysid AS [sysDimCalendarIdClean]
																,dimrevenuecode.sysid AS [sysDimRevenueId]
																,dimservice.sysid AS [sysDimServiceId]
		,factclaimline.[numUnitCount] as [numUnitCount]
																,dimform.sysid AS [sysDimFormId]
																,dimplaceofservice.sysid AS [sysDimPlaceOfServiceId]
																,dimbilltype.sysid AS [sysDimBillTypeId]
																,dimdiagnosis1.sysid AS [sysDimDiagnosisId1]
																,dimdiagnosis2.sysid AS [sysDimDiagnosisId2]
																,dimdiagnosis3.sysid AS [sysDimDiagnosisId3]
																,dimmodifier1.sysid AS [sysDimModifierId1]
																,dimmodifier2.sysid AS [sysDimModifierId2]
																,dimmodifier3.sysid AS [sysDimModifierId3]
		,factclaimline.[txtDrgCode]
																,dimbenefit.sysid AS [sysDimBenefitId]
																,dimbenefitplan.sysid AS [sysDimBenefitPlanId]
																,dimbenefittype.sysid AS [sysDimBenefitTypeId]
																,dimpmpmcategory.sysid AS [sysDimPMPMCategoryId]
																,dimnetwork.sysid AS [sysDimNetworkId]
																,dimapproval.sysid AS [sysDimApprovalStatusId]
																,dimdenial.sysid AS [sysDimDenialId]
		,factclaimline.[txtCheckNumber]
																,dimadmissiondate.sysid AS [sysDimCalendarIdAdmission]
		,factclaimline.[txtAdmissionType]
		,factclaimline.[txtAdmissionSource]
		,factclaimline.[txtDischargeStatus]
																,dimdischargedate.sysid AS [sysDimCalendarIdDischarge]
		,factclaimline.[numBilledAmount]
		,factclaimline.[numAllowedAmount]
		,factclaimline.[numPaidAmount]
		,factclaimline.[numWithholdAmount]
		,factclaimline.[numDeductibleAmount]
		,factclaimline.[numCopayAmount]
		,factclaimline.[numCoinsuranceAmount]
		,factclaimline.[numCOBAmount]
		,factclaimline.[numNonCoveredAmount]
		,factclaimline.[numCheckAmount]
		,factclaimline.[numAdjudicatedAmount]
		,factclaimline.[numRefundAmount]
		,factclaimline.[numInterestAmount]
																,dimsource.sysid as [sysDimSourceId]
																,dimactualsource.sysid AS [sysDimSourceIdActual]
																--added 6-1-2009 build 1.2.0 ajs
																,DimDeleteDate.sysid as sysDimCalendarIdDelete
																,DimEnabledDate.sysid as sysDimCalendarIdEnabled
																,DimLastUpdateDate.sysid as sysDimCalendarIdLastUpdate
																,claimsource.sysid	--added 2010909 (jrh)
																,numFFSEquivalentAmount
	FROM mephitic.[dbo].[tblFactClaimLineSTAGING] factclaimline

	LEFT JOIN tblFactClaim factclaim ON factclaim.txtclaimnumber = factclaimline.txtclaimnumber
	LEFT JOIN tbldimclaimstatus dimclaimstatus 
			ON dimclaimstatus.txtClaimStatusCode = factclaimline.sysDimClaimStatusId
			AND dimclaimstatus.txtdimsourcecode = factclaimline.sysdimSourceId
	LEFT JOIN tblDimMember DimMember  
			ON DimMember.txtMemberNumber = factclaimline.sysdimmemberid 
	LEFT JOIN tblDimMemberCoverage dimmembercoverage  
			ON dimmembercoverage.txtCoverageNumber = factclaimline.sysdimmembercoverageid
--			AND  dimmembercoverage.txtdimsourcecode = factclaimline.sysdimsourceid
--	LEFT JOIN tblDimMemberCoverage dimmembercoverage  
--			ON dimmembercoverage.txtMemberNumber = factclaimline.sysdimmemberid 
--			and factclaimline.sysdimcalendaridservice BETWEEN dimmembercoverage.dateffective and dimmembercoverage.datexpiration
--	LEFT JOIN tblFactMemberMonth FactMemberMonth  
--			ON FactMemberMonth.txtMemberNumber = factclaimline.[txtMemberNumber] 
--			and MONTH(factclaimline.[datService]) = dimmembercoverage.dateffective and dimmembercoverage.datexpiration
	LEFT JOIN tblDimGroup DimGroup  
			ON DimGroup.txtGroupNumber = factclaimline.sysdimgroupid 
	LEFT JOIN tblDimProvider DimProvider
			ON DimProvider.txtprovidercode = factclaimline.sysdimproviderid 
			AND (
					dimprovider.txtDimSourceCode = factclaimline.sysdimSourceId 
					OR -- Included for '' provider codes
					dimprovider.txtDimSourceCode = ''
				)
	LEFT JOIN tblDimVendor DimVendor
			ON DimVendor.txtvendorcode = factclaimline.sysdimvendorid


/*  All this was removed for CCHPReport Build 1.5.1 - AJS  */

/*

	LEFT JOIN tblFactAuthorization factAuthorization
			ON factAuthorization.txtAuthorizationNumber = factclaimline.sysFactAuthorizationid

*/


	LEFT JOIN tblDimCalendar DimPaidDate WITH (NOLOCK)
			ON DimPaidDate.datDate = factclaimline.sysdimcalendaridpaid 
	LEFT JOIN tblDimCalendar DimServiceDate WITH (NOLOCK)
			ON DimServiceDate.datDate = factclaimline.sysdimcalendaridservice 
	LEFT JOIN tblDimCalendar DimCreateDate WITH (NOLOCK)
			ON DimCreateDate.datDate = factclaimline.sysdimcalendaridcreate 
	LEFT JOIN tblDimCalendar DimServiceEndDate WITH (NOLOCK)
			ON DimServiceEndDate.datDate = factclaimline.sysdimcalendaridserviceend 
	LEFT JOIN tblDimCalendar DimReceiveDate WITH (NOLOCK)
			ON DimReceiveDate.datDate = factclaimline.sysdimcalendaridreceive 

	LEFT JOIN tblDimCalendar DimCleanDate WITH (NOLOCK)
			ON DimCleanDate.datDate = factclaimline.sysdimcalendaridclean



	LEFT JOIN tblDimCalendar DimAdmissionDate WITH (NOLOCK)
			ON DimAdmissionDate.datDate = factclaimline.sysdimcalendaridadmission 
	LEFT JOIN tblDimCalendar DimDischargeDate WITH (NOLOCK)
			ON DimDischargeDate.datDate = factclaimline.sysdimcalendariddischarge 

	LEFT JOIN tblDimCalendar DimDeleteDate WITH (NOLOCK)
			ON DimDeleteDate.datDate = factclaimline.sysdimcalendaridDelete
 
	LEFT JOIN tblDimCalendar DimEnabledDate WITH (NOLOCK)
			ON DimEnabledDate.datDate = factclaimline.sysdimcalendaridEnabled

	LEFT JOIN tblDimCalendar DimLastUpdateDate WITH (NOLOCK)
			ON DimLastUpdateDate.datDate = factclaimline.sysdimcalendaridLastUpdate 




	LEFT JOIN tblDimRevenue dimrevenuecode WITH (NOLOCK)
			ON dimrevenuecode.txtRevenueCode = factclaimline.sysdimrevenueid
	LEFT JOIN tblDimService DimService WITH (NOLOCK)
			ON DimService.txtServiceCode = factclaimline.sysdimserviceid
	LEFT JOIN tblDimForm DimForm WITH (NOLOCK)
			ON DimForm.txtFormCODE = factclaimline.sysdimformid
	LEFT JOIN tbldimplaceofservice dimplaceofservice WITH (NOLOCK)
			ON dimplaceofservice.txtPlaceOfServiceCode = factclaimline.sysdimplaceofserviceid
	LEFT JOIN tbldimbilltype dimbilltype WITH (NOLOCK)
			ON dimbilltype.txtBillTypeCode = factclaimline.sysdimbilltypeid
	LEFT JOIN tbldimmodifier dimmodifier1 WITH (NOLOCK)
			ON dimmodifier1.txtModifierCODE = factclaimline.[txtModifier1]
	LEFT JOIN tbldimmodifier dimmodifier2 WITH (NOLOCK)
			ON dimmodifier2.txtModifierCODE = factclaimline.[txtModifier2]
	LEFT JOIN tbldimmodifier dimmodifier3 WITH (NOLOCK)
			ON dimmodifier3.txtModifierCODE = factclaimline.[txtModifier3]
	LEFT JOIN tbldimdiagnosis dimdiagnosis1 WITH (NOLOCK)
			ON dimdiagnosis1.txtDiagnosisCODE = factclaimline.[txtDiagnosisName1]
	LEFT JOIN tbldimdiagnosis dimdiagnosis2 WITH (NOLOCK)
			ON dimdiagnosis2.txtDiagnosisCODE = factclaimline.[txtDiagnosisName2]
	LEFT JOIN tbldimdiagnosis dimdiagnosis3 WITH (NOLOCK)
			ON dimdiagnosis3.txtDiagnosisCODE = factclaimline.[txtDiagnosisName3]
	LEFT JOIN tbldimbenefit dimbenefit WITH (NOLOCK)
			ON dimbenefit.txtBenefitCode = factclaimline.sysdimbenefitid
			AND dimbenefit.txtdimsourcecode = factclaimline.sysdimsourceid
	LEFT JOIN tbldimbenefitplan dimbenefitplan WITH (NOLOCK)
			ON dimbenefitplan.txtBenefitPlanCode = factclaimline.sysdimbenefitplanid
	LEFT JOIN tbldimbenefittype dimbenefittype WITH (NOLOCK)
			ON dimbenefittype.txtBenefitTypeCode = factclaimline.sysdimbenefittypeid
	LEFT JOIN tbldimPMPMCategory dimpmpmcategory WITH (NOLOCK)
			ON dimpmpmcategory.txtPMPMCategoryCode = factclaimline.sysdimpmpmcategoryid
	LEFT JOIN tbldimnetwork dimnetwork WITH (NOLOCK)
			ON dimnetwork.txtNetworkCode = factclaimline.sysdimnetworkid
	LEFT JOIN tbldimapprovalstatus dimapproval WITH (NOLOCK)
			ON dimapproval.txtApprovalStatusName = factclaimline.sysdimapprovalstatusid
	LEFT JOIN tbldimdenial dimdenial WITH (NOLOCK)
			ON dimdenial.txtDenialCODE = factclaimline.sysdimdenialid
	LEFT JOIN tbldimsource dimsource WITH (NOLOCK)
			ON dimsource.txtSourceCode = factclaimline.sysdimsourceid
	LEFT JOIN tbldimsource dimactualsource WITH (NOLOCK)
			ON dimactualsource.txtSourceCode = factclaimline.sysdimsourceidactual
	--added 2010-09-09 (jrh)
	LEFT JOIN tblDimClaimSource claimsource  WITH (NOLOCK)
			ON claimsource.txtclaimsourcename = factclaimline.sysdimclaimsourceid


/*  Code added for cchpreport build 1.7.0  AJS  */
	LEFT JOIN tblFACTauthorization tblFACTauthorization WITH (NOLOCK)
			ON tblFACTauthorization.txtreferralnumber = factclaimline.sysFactAuthorizationId





END













