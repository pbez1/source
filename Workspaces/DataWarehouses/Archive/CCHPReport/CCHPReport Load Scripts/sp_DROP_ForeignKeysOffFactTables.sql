USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysOffFactTables]    Script Date: 03/18/2009 11:24:08 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_ForeignKeysOffFactTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_ForeignKeysOffFactTables]

--execute [dbo].[sp_DROP_ForeignKeysOffFactTables]
-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_DROP_ForeignKeysOffFactTables]
	
AS

BEGIN


PRINT 'DROPPING FOREIGN KEYS OF FACT TABLES'



IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimApprovalStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimApprovalStatus]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimBenefit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimBenefit]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimBenefitPlan]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimBenefitType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimBenefitType]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimBillType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimBillType]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarAdmission]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarAdmission]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarCreate]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarDischarge]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarDischarge]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarPaid]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarPaid]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarReceive]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarReceive]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarService]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarServiceEnd]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarServiceEnd]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimClaimStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimClaimStatus]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimDenial]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimDenial]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimDiagnosis_1]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimDiagnosis_1]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimDiagnosis_2]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimDiagnosis_2]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimDiagnosis_3]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimDiagnosis_3]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimForm]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimForm]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimGroup]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimMember]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimMemberCoverage]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimModifier_1]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimModifier_1]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimModifier_2]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimModifier_2]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimModifier_3]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimModifier_3]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimNetwork]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimNetwork]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimPlaceOfService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimPlaceOfService]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimPMPMCategory]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimPMPMCategory]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimProvider]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimRevenue]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimRevenue]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimService]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimSource]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimSourceActual]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimSourceActual]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimVendor]

--added 2010-09-09 (jrh):
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimClaimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimClaimSource]



/*  All this removed for CCHPREPORT build 1.5.1  AJS  */

/*

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblFactAuthorization]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
	ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblFactAuthorization]

*/


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblFactClaim]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblFactClaim]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblFactMemberMonth]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblFactMemberMonth]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth] DROP CONSTRAINT [FK_tblFactMemberMonth_tblDimBenefitPlan]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimCalendarDayKey]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth] DROP CONSTRAINT [FK_tblFactMemberMonth_tblDimCalendarDayKey]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimCalendarHire]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth] DROP CONSTRAINT [FK_tblFactMemberMonth_tblDimCalendarHire]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth] DROP CONSTRAINT [FK_tblFactMemberMonth_tblDimGroup]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth] DROP CONSTRAINT [FK_tblFactMemberMonth_tblDimMember]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimRelationship]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth] DROP CONSTRAINT [FK_tblFactMemberMonth_tblDimRelationship]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth] DROP CONSTRAINT [FK_tblFactMemberMonth_tblDimSource]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimSource_Actual]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth] DROP CONSTRAINT [FK_tblFactMemberMonth_tblDimSource_Actual]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactMemberMonth_tblDimTier]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]'))
ALTER TABLE [dbo].[tblFactMemberMonth] DROP CONSTRAINT [FK_tblFactMemberMonth_tblDimTier]

/*  All this removed for CCHPREPORT build 1.5.1  AJS  */

/*

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimGroup]

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimMember]

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimProvider_Referring]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimProvider_Referring]

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimProvider_ReferTo]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimProvider_ReferTo]

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimSource]

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimSourceActual]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
	ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimSourceActual]

*/



IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage] DROP CONSTRAINT [FK_tblDimMemberCoverage_tblDimMember]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage] DROP CONSTRAINT [FK_tblDimMemberCoverage_tblDimBenefitPlan]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage] DROP CONSTRAINT [FK_tblDimMemberCoverage_tblDimGroup]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage] DROP CONSTRAINT [FK_tblDimMemberCoverage_tblDimProvider]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimRelationship]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage] DROP CONSTRAINT [FK_tblDimMemberCoverage_tblDimRelationship]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimMemberCoverage_tblDimTier]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimMemberCoverage]'))
ALTER TABLE [dbo].[tblDimMemberCoverage] DROP CONSTRAINT [FK_tblDimMemberCoverage_tblDimTier]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_1]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_1]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_2]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_2]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_3]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_3]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_4]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_4]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_5]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_5]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_6]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_6]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_7]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_7]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_8]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_8]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_9]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_9]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimDiagnosis_Admit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimDiagnosis_Admit]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumGroup_tblDimCalendar_Billed]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]'))
ALTER TABLE [dbo].[tblFactBilledPremiumGroup] DROP CONSTRAINT [FK_tblFactBilledPremiumGroup_tblDimCalendar_Billed]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumGroup_tblDimCalendar_Premium]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]'))
ALTER TABLE [dbo].[tblFactBilledPremiumGroup] DROP CONSTRAINT [FK_tblFactBilledPremiumGroup_tblDimCalendar_Premium]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumGroup_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]'))
ALTER TABLE [dbo].[tblFactBilledPremiumGroup] DROP CONSTRAINT [FK_tblFactBilledPremiumGroup_tblDimGroup]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimDiagnosis]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis] DROP CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimDiagnosis]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimDiagnosisFunction]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis] DROP CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimDiagnosisFunction]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis] DROP CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimGroup]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis] DROP CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimMember]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis] DROP CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimProvider]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis] DROP CONSTRAINT [FK_tblFactClaimDiagnosis_tblDimVendor]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimDiagnosis_tblFactClaim]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimDiagnosis] DROP CONSTRAINT [FK_tblFactClaimDiagnosis_tblFactClaim]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimDiagnosis]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis] DROP CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimDiagnosis]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimDiagnosisFunction]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis] DROP CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimDiagnosisFunction]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis] DROP CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimGroup]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis] DROP CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimMember]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis] DROP CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimProvider]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis] DROP CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblDimVendor]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineDiagnosis_tblFactClaimLine]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]'))
ALTER TABLE [dbo].[tblFactClaimLineDiagnosis] DROP CONSTRAINT [FK_tblFactClaimLineDiagnosis_tblFactClaimLine]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimEdit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit] DROP CONSTRAINT [FK_tblFactClaimLineEdit_tblDimEdit]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit] DROP CONSTRAINT [FK_tblFactClaimLineEdit_tblDimGroup]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit] DROP CONSTRAINT [FK_tblFactClaimLineEdit_tblDimMember]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit] DROP CONSTRAINT [FK_tblFactClaimLineEdit_tblDimProvider]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit] DROP CONSTRAINT [FK_tblFactClaimLineEdit_tblDimVendor]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEdit_tblFactClaimLine]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]'))
ALTER TABLE [dbo].[tblFactClaimLineEdit] DROP CONSTRAINT [FK_tblFactClaimLineEdit_tblFactClaimLine]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier] DROP CONSTRAINT [FK_tblFactClaimLineModifier_tblDimGroup]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier] DROP CONSTRAINT [FK_tblFactClaimLineModifier_tblDimMember]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimModifier]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier] DROP CONSTRAINT [FK_tblFactClaimLineModifier_tblDimModifier]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier] DROP CONSTRAINT [FK_tblFactClaimLineModifier_tblDimProvider]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier] DROP CONSTRAINT [FK_tblFactClaimLineModifier_tblDimVendor]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineModifier_tblFactClaimLine]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]'))
ALTER TABLE [dbo].[tblFactClaimLineModifier] DROP CONSTRAINT [FK_tblFactClaimLineModifier_tblFactClaimLine]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimICD9Procedure_tblDimICD9Procedure]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]'))
ALTER TABLE [dbo].[tblFactClaimICD9Procedure] DROP CONSTRAINT [FK_tblFactClaimICD9Procedure_tblDimICD9Procedure]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimICD9Procedure_tblFactClaim]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]'))
ALTER TABLE [dbo].[tblFactClaimICD9Procedure] DROP CONSTRAINT [FK_tblFactClaimICD9Procedure_tblFactClaim]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimICD9Procedure_tblDimCalendarICD9Procedure]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]'))
ALTER TABLE [dbo].[tblFactClaimICD9Procedure] DROP CONSTRAINT [FK_tblFactClaimICD9Procedure_tblDimCalendarICD9Procedure]


--added 6-1-2009 cchpreport build 1.2.0 ajs
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarDelete]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarDelete]

--added 6-1-2009 cchpreport build 1.2.0 ajs
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarEnabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarEnabled]

--added 6-1-2009 cchpreport build 1.2.0 ajs
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarLastUpdate]



--added 6-15-2009 cchpreport build 1.4.0 ajs
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimCalendarStart]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimCalendarStart]



--added 6-15-2009 cchpreport build 1.4.0 ajs
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaim_tblDimCalendarEnd]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaim]'))
ALTER TABLE [dbo].[tblFactClaim] DROP CONSTRAINT [FK_tblFactClaim_tblDimCalendarEnd]



--added 6-15-2009 cchpreport build 1.4.0 ajs
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_tblDimCalendarClean]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]'))
ALTER TABLE [dbo].[tblFactClaimLine] DROP CONSTRAINT [FK_tblFactClaimLine_tblDimCalendarClean]


--added 11-3-2010 cchpreport build 2.0.0 jrh
--drop all foreign keys of off tblFactBilledPremiumMember

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumMember_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]'))
	ALTER TABLE [dbo].[tblFactBilledPremiumMember] DROP CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimBenefitPlan]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumMember_tblDimCalendar]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]'))
	ALTER TABLE [dbo].[tblFactBilledPremiumMember] DROP CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimCalendar]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumMember_tblDimCalendar1]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]'))
	ALTER TABLE [dbo].[tblFactBilledPremiumMember] DROP CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimCalendar1]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumMember_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]'))
	ALTER TABLE [dbo].[tblFactBilledPremiumMember] DROP CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimGroup]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumMember_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]'))
	ALTER TABLE [dbo].[tblFactBilledPremiumMember] DROP CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimMember]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumMember_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]'))
	ALTER TABLE [dbo].[tblFactBilledPremiumMember] DROP CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimMemberCoverage]
	
	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumMember_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]'))
	ALTER TABLE [dbo].[tblFactBilledPremiumMember] DROP CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimSource]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactBilledPremiumMember_tblDimPremiumType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]'))
	ALTER TABLE [dbo].[tblFactBilledPremiumMember] DROP CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimPremiumType]

END












