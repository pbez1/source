USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysToFactTables]    Script Date: 03/18/2009 11:30:14 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_ForeignKeysToFactTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_ForeignKeysToFactTables]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO


CREATE PROCEDURE [dbo].[sp_ADD_ForeignKeysToFactTables]
	
AS

BEGIN


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimApprovalStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimApprovalStatus] FOREIGN KEY([sysDimApprovalStatusId])
REFERENCES [dbo].[tblDimApprovalStatus] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimBenefit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimBenefit] FOREIGN KEY([sysDimBenefitId])
REFERENCES [dbo].[tblDimBenefit] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimBenefitPlan] FOREIGN KEY([sysDimBenefitPlanId])
REFERENCES [dbo].[tblDimBenefitPlan] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimBenefitType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimBenefitType] FOREIGN KEY([sysDimBenefitTypeId])
REFERENCES [dbo].[tblDimBenefitType] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimBillType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimBillType] FOREIGN KEY([sysDimBillTypeId])
REFERENCES [dbo].[tblDimBillType] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarAdmission]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarAdmission] FOREIGN KEY([sysDimCalendarIdAdmission])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarCreate] FOREIGN KEY([sysDimCalendarIdCreate])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarDischarge]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarDischarge] FOREIGN KEY([sysDimCalendarIdDischarge])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarPaid]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarPaid] FOREIGN KEY([sysDimCalendarIdPaid])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarReceive]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarReceive] FOREIGN KEY([sysDimCalendarIdReceive])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarService] FOREIGN KEY([sysDimCalendarIdService])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarServiceEnd]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarServiceEnd] FOREIGN KEY([sysDimCalendarIdServiceEnd])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

--added 6-1-2009 cchpreport build 1.2.0 ajs
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarDelete]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarDelete] FOREIGN KEY([sysDimCalendarIdDelete])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

--added 6-1-2009 cchpreport build 1.2.0 ajs
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarEnabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarEnabled] FOREIGN KEY([sysDimCalendarIdEnabled])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

--added 6-1-2009 cchpreport build 1.2.0 ajs
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarLastUpdate] FOREIGN KEY([sysDimCalendarIdLastUpdate])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimClaimStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimClaimStatus] FOREIGN KEY([sysDimClaimStatusId])
REFERENCES [dbo].[tblDimClaimStatus] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimDenial]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimDenial] FOREIGN KEY([sysDimDenialId])
REFERENCES [dbo].[tblDimDenial] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimDiagnosis_1]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimDiagnosis_1] FOREIGN KEY([sysDimDiagnosisId1])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimDiagnosis_2]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimDiagnosis_2] FOREIGN KEY([sysDimDiagnosisId2])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimDiagnosis_3]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimDiagnosis_3] FOREIGN KEY([sysDimDiagnosisId3])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimForm]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimForm] FOREIGN KEY([sysDimFormId])
REFERENCES [dbo].[tblDimForm] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimMemberCoverage] FOREIGN KEY([sysDimMemberCoverageId])
REFERENCES [dbo].[tblDimMemberCoverage] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimModifier_1]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimModifier_1] FOREIGN KEY([sysDimModifierId1])
REFERENCES [dbo].[tblDimModifier] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimModifier_2]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimModifier_2] FOREIGN KEY([sysDimModifierId2])
REFERENCES [dbo].[tblDimModifier] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimModifier_3]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimModifier_3] FOREIGN KEY([sysDimModifierId3])
REFERENCES [dbo].[tblDimModifier] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimNetwork]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimNetwork] FOREIGN KEY([sysDimNetworkId])
REFERENCES [dbo].[tblDimNetwork] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimPlaceOfService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimPlaceOfService] FOREIGN KEY([sysDimPlaceOfServiceId])
REFERENCES [dbo].[tblDimPlaceOfService] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimPMPMCategory]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimPMPMCategory] FOREIGN KEY([sysDimPMPMCategoryId])
REFERENCES [dbo].[tblDimPMPMCategory] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimProvider] FOREIGN KEY([sysDimProviderId])
REFERENCES [dbo].[tblDimProvider] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimRevenue]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimRevenue] FOREIGN KEY([sysDimRevenueId])
REFERENCES [dbo].[tblDimRevenue] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimService] FOREIGN KEY([sysDimServiceId])
REFERENCES [dbo].[tblDimService] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimSource] FOREIGN KEY([sysDimSourceId])
REFERENCES [dbo].[tblDimSource] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimSourceActual]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimSourceActual] FOREIGN KEY([sysDimSourceIdActual])
REFERENCES [dbo].[tblDimSource] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimVendor] FOREIGN KEY([sysDimVendorId])
REFERENCES [dbo].[tblDimVendor] ([sysId])

--added 2010-09-09 (jrh)
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimClaimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimClaimSource] FOREIGN KEY([sysDimClaimSourceID])
REFERENCES [dbo].[tblDimClaimSource] ([sysId])

/*  All this removed for CCHPREPORT build 1.5.1  AJS  */

/*
	IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblFactAuthorization]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
	ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblFactAuthorization] FOREIGN KEY([sysFactAuthorizationId])
	REFERENCES [dbo].[tblFactAuthorization] ([sysId])
*/



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblFactClaim]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblFactClaim] FOREIGN KEY([sysFactClaimId])
REFERENCES [dbo].[tblFactClaim] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblFactMemberMonth]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblFactMemberMonth] FOREIGN KEY([sysFactMemberMonthId])
REFERENCES [dbo].[tblFactMemberMonth] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth]  WITH CHECK ADD  CONSTRAINT [FK_tblFactMemberMonth_tblDimBenefitPlan] FOREIGN KEY([sysDimBenefitPlanId])
REFERENCES [dbo].[tblDimBenefitPlan] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimCalendarDayKey]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth]  WITH CHECK ADD  CONSTRAINT [FK_tblFactMemberMonth_tblDimCalendarDayKey] FOREIGN KEY([sysDimCalendarIdDayKey])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimCalendarHire]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth]  WITH CHECK ADD  CONSTRAINT [FK_tblFactMemberMonth_tblDimCalendarHire] FOREIGN KEY([sysDimCalendarIdHire])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth]  WITH CHECK ADD  CONSTRAINT [FK_tblFactMemberMonth_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth]  WITH CHECK ADD  CONSTRAINT [FK_tblFactMemberMonth_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimRelationship]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth]  WITH CHECK ADD  CONSTRAINT [FK_tblFactMemberMonth_tblDimRelationship] FOREIGN KEY([sysDimRelationshipId])
REFERENCES [dbo].[tblDimRelationship] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth]  WITH CHECK ADD  CONSTRAINT [FK_tblFactMemberMonth_tblDimSource] FOREIGN KEY([sysDimSourceId])
REFERENCES [dbo].[tblDimSource] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimSource_Actual]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth]  WITH CHECK ADD  CONSTRAINT [FK_tblFactMemberMonth_tblDimSource_Actual] FOREIGN KEY([sysDimSourceIdActual])
REFERENCES [dbo].[tblDimSource] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimTier]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth]  WITH CHECK ADD  CONSTRAINT [FK_tblFactMemberMonth_tblDimTier] FOREIGN KEY([sysDimTierId])
REFERENCES [dbo].[tblDimTier] ([sysId])


/*  All this removed for CCHPREPORT build 1.5.1  AJS  */

/*

	IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimGroup] FOREIGN KEY([sysDimGroupId])
	REFERENCES [dbo].[tblDimGroup] ([sysId])

	IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimMember] FOREIGN KEY([sysDimMemberID])
	REFERENCES [dbo].[tblDimMember] ([sysId])

	IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimProvider_Referring]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimProvider_Referring] FOREIGN KEY([sysDimProviderIdReferring])
	REFERENCES [dbo].[tblDimProvider] ([sysId])

	IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimProvider_ReferTo]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimProvider_ReferTo] FOREIGN KEY([sysDimProviderIdReferTo])
	REFERENCES [dbo].[tblDimProvider] ([sysId])

	IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimSource] FOREIGN KEY([sysDimSourceId])
	REFERENCES [dbo].[tblDimSource] ([sysId])

	IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimSourceActual]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimSourceActual] FOREIGN KEY([sysDimSourceIdActual])
	REFERENCES [dbo].[tblDimSource] ([sysId])

*/



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage]  WITH CHECK ADD  CONSTRAINT [FK_tblDimMemberCoverage_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage]  WITH CHECK ADD  CONSTRAINT [FK_tblDimMemberCoverage_tblDimBenefitPlan] FOREIGN KEY([sysDimBenefitPlanId])
REFERENCES [dbo].[tblDimBenefitPlan] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage]  WITH CHECK ADD  CONSTRAINT [FK_tblDimMemberCoverage_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage]  WITH CHECK ADD  CONSTRAINT [FK_tblDimMemberCoverage_tblDimProvider] FOREIGN KEY([sysDimProviderIdPCP])
REFERENCES [dbo].[tblDimProvider] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimRelationship]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage]  WITH CHECK ADD  CONSTRAINT [FK_tblDimMemberCoverage_tblDimRelationship] FOREIGN KEY([sysDimRelationshipId])
REFERENCES [dbo].[tblDimRelationship] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimTier]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage]  WITH CHECK ADD  CONSTRAINT [FK_tblDimMemberCoverage_tblDimTier] FOREIGN KEY([sysDimTierId])
REFERENCES [dbo].[tblDimTier] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimEdit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEdit_tblDimEdit] FOREIGN KEY([sysDimEditId])
REFERENCES [dbo].[tblDimEdit] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEdit_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEdit_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEdit_tblDimProvider] FOREIGN KEY([sysDimProviderId])
REFERENCES [dbo].[tblDimProvider] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEdit_tblDimVendor] FOREIGN KEY([sysDimVendorId])
REFERENCES [dbo].[tblDimVendor] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblFactClaimLine]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEdit_tblFactClaimLine] FOREIGN KEY([sysFactClaimLineId])
REFERENCES [dbo].[tblFactClaimLine] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimDiagnosis]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimDiagnosis] FOREIGN KEY([sysDimDiagnosisId])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimDiagnosisFunction]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimDiagnosisFunction] FOREIGN KEY([sysDimDiagnosisFunctionId])
REFERENCES [dbo].[tblDimDiagnosisFunction] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimProvider] FOREIGN KEY([sysDimProviderId])
REFERENCES [dbo].[tblDimProvider] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimVendor] FOREIGN KEY([sysDimVendorId])
REFERENCES [dbo].[tblDimVendor] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblFactClaimLine]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblFactClaimLine] FOREIGN KEY([sysFactClaimLineId])
REFERENCES [dbo].[tblFactClaimLine] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineModifier_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineModifier_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimModifier]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineModifier_tblDimModifier] FOREIGN KEY([sysDimModifierId])
REFERENCES [dbo].[tblDimModifier] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineModifier_tblDimProvider] FOREIGN KEY([sysDimProviderId])
REFERENCES [dbo].[tblDimProvider] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineModifier_tblDimVendor] FOREIGN KEY([sysDimVendorId])
REFERENCES [dbo].[tblDimVendor] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblFactClaimLine]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineModifier_tblFactClaimLine] FOREIGN KEY([sysFactClaimLineId])
REFERENCES [dbo].[tblFactClaimLine] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimDiagnosis]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimDiagnosis] FOREIGN KEY([sysDimDiagnosisId])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimDiagnosisFunction]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimDiagnosisFunction] FOREIGN KEY([sysDimDiagnosisFunctionId])
REFERENCES [dbo].[tblDimDiagnosisFunction] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimProvider] FOREIGN KEY([sysDimProviderId])
REFERENCES [dbo].[tblDimProvider] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimVendor] FOREIGN KEY([sysDimVendorId])
REFERENCES [dbo].[tblDimVendor] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblFactClaim]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimDiagnosis_tblFactClaim] FOREIGN KEY([sysFactClaimId])
REFERENCES [dbo].[tblFactClaim] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_1]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_1] FOREIGN KEY([sysDimDiagnosisId1])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_2]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_2] FOREIGN KEY([sysDimDiagnosisId2])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_3]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_3] FOREIGN KEY([sysDimDiagnosisId3])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_4]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_4] FOREIGN KEY([sysDimDiagnosisId4])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_5]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_5] FOREIGN KEY([sysDimDiagnosisId5])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_6]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_6] FOREIGN KEY([sysDimDiagnosisId6])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_7]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_7] FOREIGN KEY([sysDimDiagnosisId7])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_8]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_8] FOREIGN KEY([sysDimDiagnosisId8])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_9]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_9] FOREIGN KEY([sysDimDiagnosisId9])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_Admit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_Admit] FOREIGN KEY([sysDimDiagnosisIdAdmit])
REFERENCES [dbo].[tblDimDiagnosis] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumGroup_tblDimCalendar_Billed]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]'))
ALTER TABLE [dbo].[tblFactBilledPremiumGroup]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumGroup_tblDimCalendar_Billed] FOREIGN KEY([sysDimCalendarIdBilled])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumGroup_tblDimCalendar_Premium]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]'))
ALTER TABLE [dbo].[tblFactBilledPremiumGroup]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumGroup_tblDimCalendar_Premium] FOREIGN KEY([sysDimCalendarIdPremium])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumGroup_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]'))
ALTER TABLE [dbo].[tblFactBilledPremiumGroup]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumGroup_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])


IF  NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimICD9Procedure_tblDimICD9Procedure]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]'))
ALTER TABLE [dbo].[tblFactClaimICD9Procedure]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimICD9Procedure_tblDimICD9Procedure] FOREIGN KEY([sysDimICD9ProcedureId])
REFERENCES [dbo].[tblDimICD9Procedure] ([sysId])

IF  NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimICD9Procedure_tblFactClaim]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]'))
ALTER TABLE [dbo].[tblFactClaimICD9Procedure]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimICD9Procedure_tblFactClaim] FOREIGN KEY([sysFactClaimId])
REFERENCES [dbo].[tblFactClaim] ([sysId])

IF  NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimICD9Procedure_tblDimCalendarICD9Procedure]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]'))
ALTER TABLE [dbo].[tblFactClaimICD9Procedure]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimICD9Procedure_tblDimCalendarICD9Procedure] FOREIGN KEY([sysDimCalendarIdICD9Procedure])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



--added build 1.4.0  ajs 

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimCalendarStart]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimCalendarStart] FOREIGN KEY([sysDimCalendarIdStart])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimCalendarEnd]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaim_tblDimCalendarEnd] FOREIGN KEY([sysDimCalendarIdEnd])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarClean]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarClean] FOREIGN KEY([sysDimCalendarIdClean])
REFERENCES [dbo].[tblDimCalendar] ([sysId])




END











