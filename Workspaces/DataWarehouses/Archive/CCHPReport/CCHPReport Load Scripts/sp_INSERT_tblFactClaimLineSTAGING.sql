USE [CCHPReport]
GO
/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLineSTAGING]    Script Date: 03/28/2012 09:00:58 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/* Change Log:
2014-06-27		James Hanson	Added numFFSEquivalentAmount (PHtech only)

*/

ALTER PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineSTAGING] 
	AS

--Declaring global variable to restrict claims load
DECLARE @startdate DATETIME
SELECT  @startdate = (SELECT MIN(GlobalDateVariable) from CCHPREPORT.dbo.tblSysGlobalDateVariable)

--execute [dbo].[sp_INSERT_tblFactClaimLineSTAGING] 
TRUNCATE TABLE mephitic.dbo.tblfactclaimlinestaging

INSERT INTO mephitic.dbo.tblfactclaimlinestaging

SELECT DISTINCT 
	[sysFactClaimId]
      ,[txtClaimNumber]
      ,[txtFormattedClaimNumber]
      ,[intClaimLineNumber]
      ,[txtClaimLineKey]
      ,[txtOriginalClaimNumber] 
      ,[sysDimClaimStatusId]
      ,[sysDimMemberId]
      ,[sysDimMemberCoverageId]
      ,[sysFactMemberMonthId]
      ,[txtPatientAccountNumber]
      ,COALESCE(x.TARGETGROUPNUMBER,[sysDimGroupId]) AS [sysDimGroupId]
      ,[sysDimProviderId]
      ,[sysFactAuthorizationId]
      ,[sysDimVendorId]
      ,[sysDimCalendarIdPaid]
      ,[sysDimCalendarIdService]
      ,[sysDimCalendarIdReceive]
      ,[sysDimCalendarIdCreate]
      ,[sysDimCalendarIdServiceEnd]
      ,[sysDimCalendarIdClean]  -- added 6/15/2009 build 1.4.0 ajs
      ,[sysDimRevenueId]
      ,[sysDimServiceId]
      ,convert(decimal(8,3),[intUnitCount]) as numUnitCount
      ,[sysDimFormId]
      ,[sysDimPlaceOfServiceId]
      ,[sysDimBillTypeId]
      ,[txtDiagnosisName1]
      ,[txtDiagnosisName2]
      ,[txtDiagnosisName3]
      ,[txtModifier1]
      ,[txtModifier2]
      ,[txtModifier3]
      ,[txtDrgCode]
      ,[sysDimBenefitId]
      ,[sysDimBenefitPlanId]
      ,[sysDimBenefitTypeId]
      ,[sysDimPMPMCategoryId]
      ,[sysDimNetworkId]
      ,[sysDimApprovalStatusId]
      ,[sysDimDenialId]
      ,[intCheckNumber] as [txtCheckNumber]
      ,[sysDimCalendarIdAdmission]
      ,[txtAdmissionType]
      ,[txtAdmissionSource]
      ,[txtDischargeStatus]
      ,[sysDimCalendarIdDischarge]
      ,[numBilledAmount]
      ,[numAllowedAmount]
      ,[numPaidAmount]
      ,[numWithholdAmount]
      ,[numDeductibleAmount]
      ,[numCopayAmount]
      ,[numCoinsuranceAmount]
      ,[numCOBAmount]
      ,[numNonCoveredAmount]
	,[NumCheckAmount]
	,[NumAdjudicatedAmount]
	,[NumRefundAmount]
	,[NumInterestAmount]
	,[sysDimSourceId]
	,[sysDimSourceIdActual]
	,[sysDimCalendarIdDelete]
	,[sysDimCalendarIdEnabled]
	,[sysDimCalendarIdLastUpdate]
	,[sysDimClaimSourceID]
	,0 as numFFSEquivalentAmount
  FROM [mephitic].[dbo].[tblSourceCOI_FactClaimLine]a

left join mephitic.dbo.tblCrossGroupNumber X
	on  a.[sysDimGroupId] = X.SOURCEGROUPNUMBER

	WHERE sysDimCalendarIdPaid >= @startdate
		



--pull in membercoverage info from source load table
select *
INTO #tblSourcePHTECH_DimMemberCoverage
from mephitic.dbo.tblSourcePHTECH_DimMemberCoverage
--where datexpiration >= '1/1/2011'
--select * from mephitic.dbo.tblSourcePHTECH_DimMemberCoverage
--instert in claim line data for phtech into the staging table
INSERT INTO mephitic.dbo.tblfactclaimlinestaging

SELECT DISTINCT 
	[sysFactClaimId]
      ,[txtClaimNumber]
      ,[txtFormattedClaimNumber]
      ,[intClaimLineNumber]
      ,[txtClaimLineKey]
      ,[txtOriginalClaimNumber]
      ,[sysDimClaimStatusId]
      ,[sysDimMemberId]
      ,coalesce(mc.txtCoverageNumber,mc2.txtCoverageNumber,a.[sysDimMemberCoverageId]) as [sysDimMemberCoverageId]
      --,sysDimMemberCoverageId as sysDimMemberCoverageId
      ,[sysFactMemberMonthId]
      ,[txtPatientAccountNumber]
      ,COALESCE(x.TARGETGROUPNUMBER,[sysDimGroupId]) AS [sysDimGroupId]
      ,[sysDimProviderId]
      ,[sysFactAuthorizationId]
      ,[sysDimVendorId]
      ,[sysDimCalendarIdPaid]
      ,[sysDimCalendarIdService]
      ,[sysDimCalendarIdReceive]
      ,[sysDimCalendarIdCreate]
      ,[sysDimCalendarIdServiceEnd]
      ,[sysDimCalendarIdClean]  -- added 6/15/2009 build 1.4.0 ajs
      ,[sysDimRevenueId]
      ,[sysDimServiceId]
      ,[numUnitCount]
      ,[sysDimFormId]
      ,[sysDimPlaceOfServiceId]
      ,[sysDimBillTypeId]
      ,[txtDiagnosisName1]
      ,[txtDiagnosisName2]
      ,[txtDiagnosisName3]
      ,[txtModifier1]
      ,[txtModifier2]
      ,[txtModifier3]
      ,[txtDrgCode]
      ,a.[sysDimBenefitId] as [sysDimBenefitId]
      --,coalesce(mc.[txtDimBenefitPlanCode],mc2.[txtDimBenefitPlanCode],a.[sysDimBenefitPlanId]) as [sysDimBenefitPlanId]
      ,sysDimBenefitPlanId as sysDimBenefitPlanId
      ,[sysDimBenefitTypeId]
      ,[sysDimPMPMCategoryId]
      ,[sysDimNetworkId]
      ,[sysDimApprovalStatusId]
      ,[sysDimDenialId]
      ,[intCheckNumber] as [txtCheckNumber]
      ,[sysDimCalendarIdAdmission]
      ,[txtAdmissionType]
      ,[txtAdmissionSource]
      ,[txtDischargeStatus]
      ,[sysDimCalendarIdDischarge]
      ,[numBilledAmount]
      ,[numAllowedAmount]
      ,[numPaidAmount]
      ,[numWithholdAmount]
      ,[numDeductibleAmount]
      ,[numCopayAmount]
      ,[numCoinsuranceAmount]
      ,[numCOBAmount]
      ,[numNonCoveredAmount]
		,[NumCheckAmount]
		,[NumAdjudicatedAmount]
		,[NumRefundAmount]
	, [NumInterestAmount]
      ,[sysDimSourceId]
      ,[sysDimSourceIdActual]
	,[sysDimCalendarIdDelete]
	,[sysDimCalendarIdEnabled]
	,[sysDimCalendarIdLastUpdate]
	,[sysDimClaimSourceID]
	,numFFSEquivalentAmount as numFFSEquivalentAmount
  FROM [mephitic].[dbo].[tblSourcePHTECH_FactClaimLine] a

left join mephitic.dbo.tblCrossGroupNumber X
	on  a.[sysDimGroupId] = X.SOURCEGROUPNUMBER

--20110314 (jrh): added to pull in the consolidated phtech member coverage record
left join #tblSourcePHTECH_DimMemberCoverage mc
	
	on mc.txtMemberNumber = a.sysDimMemberID
	and a.[sysDimCalendarIdService] between mc.datEffective and mc.datExpiration
	and rtrim(mc.txtCoverageNumber) like '%'+rtrim(a.[sysDimMemberCoverageId])+'%'
	--adding in to prevent dups for members who have been given more than one elig segment because of pcp eff/exp data issue
	and convert(varchar,mc.datExpiration,112)+convert(varchar,mc.sysId) =
	(
		select max(convert(varchar,mcSub.datExpiration,112)+convert(varchar,mcSub.sysId))
		from #tblSourcePHTECH_DimMemberCoverage mcSub
		where 
			mcSub.txtMemberNumber = a.sysDimMemberID
			and
			a.[sysDimCalendarIdService] between mcSub.datEffective and mcSub.datExpiration
			and
			rtrim(mcSub.txtCoverageNumber) like '%'+rtrim(a.[sysDimMemberCoverageId])+'%'
	)
--2011-11-09 (jrh): adding as a last possible selection 
left join #tblSourcePHTECH_DimMemberCoverage mc2
	on mc2.txtMemberNumber = a.sysDimMemberID
	and rtrim(mc2.txtCoverageNumber) like '%'+rtrim(a.[sysDimMemberCoverageId])+'%'
	--pulls the most current expirationdate if more htan one coverage record is matched, if same exp date exists then pull in the most current sysid to match up
	and convert(varchar,mc2.datExpiration,112)+convert(varchar,mc2.sysId) =
	(
		select max(convert(varchar,mcSub.datExpiration,112)+convert(varchar,mcSub.sysId))
		from #tblSourcePHTECH_DimMemberCoverage mcSub
		where 
			mcSub.txtMemberNumber = a.sysDimMemberID
			and
			rtrim(mcSub.txtCoverageNumber) like '%'+rtrim(a.[sysDimMemberCoverageId])+'%'
	)
	
	WHERE 
	(
		sysDimCalendarIdPaid >= @startdate
		OR
		sysDimCalendarIdPaid is null
		or
		sysDimCalendarIdPaid = '1900-01-01'
	)

	

drop table #tblSourcePHTECH_DimMemberCoverage

INSERT INTO mephitic.dbo.tblfactclaimlinestaging

SELECT DISTINCT 
	[sysFactClaimId]
      ,[txtClaimNumber]
      ,[txtFormattedClaimNumber]
      ,[intClaimLineNumber]
      ,[txtClaimLineKey]
      ,[txtOriginalClaimNumber]
      ,[sysDimClaimStatusId]
      ,[sysDimMemberId]
      ,[sysDimMemberCoverageId]
      ,[sysFactMemberMonthId]
      ,[txtPatientAccountNumber]
      ,COALESCE(x.TARGETGROUPNUMBER,[sysDimGroupId]) AS [sysDimGroupId]
      ,[sysDimProviderId]
      ,[sysFactAuthorizationId]
      ,[sysDimVendorId]
      ,[sysDimCalendarIdPaid]
      ,[sysDimCalendarIdService]
      ,[sysDimCalendarIdReceive]
      ,[sysDimCalendarIdCreate]
      ,[sysDimCalendarIdServiceEnd]
      ,[sysDimCalendarIdClean]  -- added 6/15/2009 build 1.4.0 ajs
      ,[sysDimRevenueId]
      ,[sysDimServiceId]
      ,convert(decimal(8,3),[intUnitCount]) as numUnitCount
      ,[sysDimFormId]
      ,[sysDimPlaceOfServiceId]
      ,[sysDimBillTypeId]
      ,[txtDiagnosisName1]
      ,[txtDiagnosisName2]
      ,[txtDiagnosisName3]
      ,[txtModifier1]
      ,[txtModifier2]
      ,[txtModifier3]
      ,[txtDrgCode]
      ,[sysDimBenefitId]
      ,[sysDimBenefitPlanId]
      ,[sysDimBenefitTypeId]
      ,[sysDimPMPMCategoryId]
      ,[sysDimNetworkId]
      ,[sysDimApprovalStatusId]
      ,[sysDimDenialId]
      ,[intCheckNumber] as [txtCheckNumber]
      ,[sysDimCalendarIdAdmission]
      ,[txtAdmissionType]
      ,[txtAdmissionSource]
      ,[txtDischargeStatus]
      ,[sysDimCalendarIdDischarge]
      ,[numBilledAmount]
      ,[numAllowedAmount]
      ,[numPaidAmount]
      ,[numWithholdAmount]
      ,[numDeductibleAmount]
      ,[numCopayAmount]
      ,[numCoinsuranceAmount]
      ,[numCOBAmount]
      ,[numNonCoveredAmount]
		,[NumCheckAmount]
		,[NumAdjudicatedAmount]
		,[NumRefundAmount]
	, [NumInterestAmount]
      ,[sysDimSourceId]
      ,[sysDimSourceIdActual]
	,[sysDimCalendarIdDelete]
	,[sysDimCalendarIdEnabled]
	,[sysDimCalendarIdLastUpdate]
	,[sysDimClaimSourceID]
	,0 as numFFSEquivalentAmount
  FROM [mephitic].[dbo].[tblSourceQVI_FactClaimLine]a

left join mephitic.dbo.tblCrossGroupNumber X
	on  a.[sysDimGroupId] = X.SOURCEGROUPNUMBER

	WHERE 
	(	
		sysDimCalendarIdPaid >= @startdate
		OR
		sysDimCalendarIdPaid is null
		OR
		sysDimCalendarIdPaid = '19000101'
	)



INSERT INTO mephitic.dbo.tblfactclaimlinestaging

SELECT DISTINCT 
	[sysFactClaimId]
      ,[txtClaimNumber]
      ,[txtFormattedClaimNumber]
      ,[intClaimLineNumber]
      ,[txtClaimLineKey]
      ,[txtOriginalClaimNumber]
      ,[sysDimClaimStatusId]
      ,[sysDimMemberId]
      ,[sysDimMemberCoverageId]
      ,[sysFactMemberMonthId]
      ,[txtPatientAccountNumber]
      ,COALESCE(x.TARGETGROUPNUMBER,[sysDimGroupId]) AS [sysDimGroupId]
      ,[sysDimProviderId]
      ,[sysFactAuthorizationId]
      ,[sysDimVendorId]
      ,[sysDimCalendarIdPaid]
      ,[sysDimCalendarIdService]
      ,[sysDimCalendarIdReceive]
      ,[sysDimCalendarIdCreate]
      ,[sysDimCalendarIdServiceEnd]
      ,[sysDimCalendarIdClean]  -- added 6/15/2009 build 1.4.0 ajs
      ,[sysDimRevenueId]
      ,[sysDimServiceId]
      ,convert(decimal(8,3),[intUnitCount]) as numUnitCount
      ,[sysDimFormId]
      ,[sysDimPlaceOfServiceId]
      ,[sysDimBillTypeId]
      ,[txtDiagnosisName1]
      ,[txtDiagnosisName2]
      ,[txtDiagnosisName3]
      ,[txtModifier1]
      ,[txtModifier2]
      ,[txtModifier3]
      ,[txtDrgCode]
      ,[sysDimBenefitId]
      ,[sysDimBenefitPlanId]
      ,[sysDimBenefitTypeId]
      ,[sysDimPMPMCategoryId]
      ,[sysDimNetworkId]
      ,[sysDimApprovalStatusId]
      ,[sysDimDenialId]
      ,[txtCheckNumber]
      ,[sysDimCalendarIdAdmission]
      ,[txtAdmissionType]
      ,[txtAdmissionSource]
      ,[txtDischargeStatus]
      ,[sysDimCalendarIdDischarge]
      ,[numBilledAmount]
      ,[numAllowedAmount]
      ,[numPaidAmount]
      ,[numWithholdAmount]
      ,[numDeductibleAmount]
      ,[numCopayAmount]
      ,[numCoinsuranceAmount]
      ,[numCOBAmount]
      ,[numNonCoveredAmount]
		,[NumCheckAmount]
		,[NumAdjudicatedAmount]
		,[NumRefundAmount]
	, [NumInterestAmount]
    ,[sysDimSourceId]
    ,[sysDimSourceIdActual]
	,[sysDimCalendarIdDelete]
	,[sysDimCalendarIdEnabled]
	,[sysDimCalendarIdLastUpdate]
	,[sysDimClaimSourceID]
	,0 as numFFSEquivalentAmount
  FROM [mephitic].[dbo].[tblSourceQNXT_FactClaimLine] a

left join mephitic.dbo.tblCrossGroupNumber X
	on  a.[sysDimGroupId] = X.SOURCEGROUPNUMBER

		WHERE sysDimCalendarIdPaid >= @startdate




----Standardize GroupNumbers
--update mephitic.DBO.tblfactclaimlinestaging
--SET [sysDimGroupId] = X.TARGETGROUPNUMBER
--FROM mephitic.dbo.tblCrossGroupNumber X
--WHERE [sysDimGroupId] = X.SOURCEGROUPNUMBER

