USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_DROP_IndexesOffFactTables]    Script Date: 03/18/2009 11:30:49 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_IndexesOffFactTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_IndexesOffFactTables]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_DROP_IndexesOffFactTables]
	
AS

BEGIN






/*  All this removed for CCHPREPORT build 1.5.1  AJS  */

/*


		/****** Object:  Index [AI_tblFactAuthorization_datAuthEffectiveDate]    Script Date: 12/17/2008 13:31:43 ******/
		IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_datAuthEffectiveDate')
		DROP INDEX [AI_tblFactAuthorization_datAuthEffectiveDate] ON [dbo].[tblFactAuthorization] WITH ( ONLINE = OFF )



		/****** Object:  Index [AI_tblFactAuthorization_datAuthExpirationDate]    Script Date: 12/17/2008 13:31:50 ******/
		IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_datAuthExpirationDate')
		DROP INDEX [AI_tblFactAuthorization_datAuthExpirationDate] ON [dbo].[tblFactAuthorization] WITH ( ONLINE = OFF )



		/****** Object:  Index [AI_tblFactAuthorization_Group]    Script Date: 12/17/2008 13:31:55 ******/
		IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_Group')
		DROP INDEX [AI_tblFactAuthorization_Group] ON [dbo].[tblFactAuthorization] WITH ( ONLINE = OFF )



		/****** Object:  Index [AI_tblFactAuthorization_Member]    Script Date: 12/17/2008 13:32:00 ******/
		IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_Member')
		DROP INDEX [AI_tblFactAuthorization_Member] ON [dbo].[tblFactAuthorization] WITH ( ONLINE = OFF )



		/****** Object:  Index [CI_tblFactAuthorization_Member]    Script Date: 12/17/2008 13:32:00 ******/
		IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'CI_tblFactAuthorization_Member')
		DROP INDEX [CI_tblFactAuthorization_Member] ON [dbo].[tblFactAuthorization] WITH ( ONLINE = OFF )



		/****** Object:  Index [AI_tblFactAuthorization_ProviderReferring]    Script Date: 12/17/2008 13:32:06 ******/
		IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_ProviderReferring')
		DROP INDEX [AI_tblFactAuthorization_ProviderReferring] ON [dbo].[tblFactAuthorization] WITH ( ONLINE = OFF )



		/****** Object:  Index [AI_tblFactAuthorization_ProviderReferTo]    Script Date: 12/17/2008 13:32:13 ******/
		IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_ProviderReferTo')
		DROP INDEX [AI_tblFactAuthorization_ProviderReferTo] ON [dbo].[tblFactAuthorization] WITH ( ONLINE = OFF )


*/

-----------------------



/****** Object:  Index [CI_tblFactBilledPremiumGroup_Group]    Script Date: 12/17/2008 13:32:46 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]') AND name = N'AI_tblFactBilledPremiumGroup_Group')
DROP INDEX [AI_tblFactBilledPremiumGroup_Group] ON [dbo].[tblFactBilledPremiumGroup] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactBilledPremiumGroup_CalendarBilled]    Script Date: 12/17/2008 13:32:35 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]') AND name = N'AI_tblFactBilledPremiumGroup_CalendarBilled')
DROP INDEX [AI_tblFactBilledPremiumGroup_CalendarBilled] ON [dbo].[tblFactBilledPremiumGroup] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactBilledPremiumGroup_CalendarPremium]    Script Date: 12/17/2008 13:32:42 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]') AND name = N'CI_tblFactBilledPremiumGroup_CalendarPremium')
DROP INDEX [CI_tblFactBilledPremiumGroup_CalendarPremium] ON [dbo].[tblFactBilledPremiumGroup] WITH ( ONLINE = OFF )


-------------------------------




/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') AND name = N'AI_tblFactClaim_txtClaimNumber')
DROP INDEX [AI_tblFactClaim_txtClaimNumber] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') AND name = N'AI_tblFactClaim_txtFormattedClaimNumber')
DROP INDEX [AI_tblFactClaim_txtFormattedClaimNumber] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'CI_tblFactClaim_CalendarStart')
DROP INDEX [CI_tblFactClaim_CalendarStart] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_CalendarEnd')
DROP INDEX [AI_tblFactClaim_CalendarEnd] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_Diagnosis1')
DROP INDEX [AI_tblFactClaim_Diagnosis1] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_Diagnosis2')
DROP INDEX [AI_tblFactClaim_Diagnosis2] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_Diagnosis3')
DROP INDEX [AI_tblFactClaim_Diagnosis3] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_Diagnosis4')
DROP INDEX [AI_tblFactClaim_Diagnosis4] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_Diagnosis5')
DROP INDEX [AI_tblFactClaim_Diagnosis5] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_Diagnosis6')
DROP INDEX [AI_tblFactClaim_Diagnosis6] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_Diagnosis7')
DROP INDEX [AI_tblFactClaim_Diagnosis7] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_Diagnosis8')
DROP INDEX [AI_tblFactClaim_Diagnosis8] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_Diagnosis9')
DROP INDEX [AI_tblFactClaim_Diagnosis9] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 
AND name = N'AI_tblFactClaim_DiagnosisAdmit')
DROP INDEX [AI_tblFactClaim_DiagnosisAdmit] ON [dbo].[tblFactClaim] WITH ( ONLINE = OFF )






-------------------------



/****** Object:  Index [CI_tblFactClaimDiagnosis_Claim]    Script Date: 12/17/2008 13:35:27 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'CI_tblFactClaimDiagnosis_Claim')
DROP INDEX [CI_tblFactClaimDiagnosis_Claim] ON [dbo].[tblFactClaimDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimDiagnosis]    Script Date: 12/17/2008 13:35:34 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis')
DROP INDEX [AI_tblFactClaimDiagnosis] ON [dbo].[tblFactClaimDiagnosis] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactClaimDiagnosis_Diagnosis]    Script Date: 12/17/2008 13:35:40 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Diagnosis')
DROP INDEX [AI_tblFactClaimDiagnosis_Diagnosis] ON [dbo].[tblFactClaimDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimDiagnosis_DiagnosisFunction]    Script Date: 12/17/2008 13:35:45 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_DiagnosisFunction')
DROP INDEX [AI_tblFactClaimDiagnosis_DiagnosisFunction] ON [dbo].[tblFactClaimDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimDiagnosis_Group]    Script Date: 12/17/2008 13:35:50 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Group')
DROP INDEX [AI_tblFactClaimDiagnosis_Group] ON [dbo].[tblFactClaimDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimDiagnosis_Member]    Script Date: 12/17/2008 13:35:56 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Member')
DROP INDEX [AI_tblFactClaimDiagnosis_Member] ON [dbo].[tblFactClaimDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimDiagnosis_Provider]    Script Date: 12/17/2008 13:36:01 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Provider')
DROP INDEX [AI_tblFactClaimDiagnosis_Provider] ON [dbo].[tblFactClaimDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimDiagnosis_Vendor]    Script Date: 12/17/2008 13:36:09 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Vendor')
DROP INDEX [AI_tblFactClaimDiagnosis_Vendor] ON [dbo].[tblFactClaimDiagnosis] WITH ( ONLINE = OFF )

---------------------------------




/****** Object:  Index [AI_tblFactClaimLine_Benefit]    Script Date: 12/17/2008 13:36:39 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Benefit')
DROP INDEX [AI_tblFactClaimLine_Benefit] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_BenefitPlan]    Script Date: 12/17/2008 13:36:45 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_BenefitPlan')
DROP INDEX [AI_tblFactClaimLine_BenefitPlan] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_CalendarPaid]    Script Date: 12/17/2008 13:36:51 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_CalendarPaid')
DROP INDEX [AI_tblFactClaimLine_CalendarPaid] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_CalendarService]    Script Date: 12/17/2008 13:36:56 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'CI_tblFactClaimLine_CalendarService')
DROP INDEX [CI_tblFactClaimLine_CalendarService] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_Diagnosis1]    Script Date: 12/17/2008 13:37:01 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Diagnosis1')
DROP INDEX [AI_tblFactClaimLine_Diagnosis1] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_Form]    Script Date: 12/17/2008 13:37:14 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Form')
DROP INDEX [AI_tblFactClaimLine_Form] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_Group]    Script Date: 12/17/2008 13:37:20 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Group')
DROP INDEX [AI_tblFactClaimLine_Group] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_Member]    Script Date: 12/17/2008 13:37:26 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Member')
DROP INDEX [AI_tblFactClaimLine_Member] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_MemberCoverage]    Script Date: 12/17/2008 13:37:30 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_MemberCoverage')
DROP INDEX [AI_tblFactClaimLine_MemberCoverage] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_Provider]    Script Date: 12/17/2008 13:37:36 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Provider')
DROP INDEX [AI_tblFactClaimLine_Provider] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_Service]    Script Date: 12/17/2008 13:37:41 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Service')
DROP INDEX [AI_tblFactClaimLine_Service] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_Source]    Script Date: 12/17/2008 13:37:47 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Source')
DROP INDEX [AI_tblFactClaimLine_Source] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_SourceActual]    Script Date: 12/17/2008 13:37:52 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_SourceActual')
DROP INDEX [AI_tblFactClaimLine_SourceActual] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_txtClaimNumber]    Script Date: 12/17/2008 13:37:57 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_txtClaimNumber')
DROP INDEX [AI_tblFactClaimLine_txtClaimNumber] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLine_txtFormattedClaimNumber]    Script Date: 12/17/2008 13:38:03 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_txtFormattedClaimNumber')
DROP INDEX [AI_tblFactClaimLine_txtFormattedClaimNumber] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactClaim_txtClaimNumber]    Script Date: 12/17/2008 13:34:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_txtClaimNumber_intClaimLineNumber')
DROP INDEX [AI_tblFactClaimLine_txtClaimNumber_intClaimLineNumber] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )







/****** Object:  Index [AI_tblFactClaimLine_Vendor]    Script Date: 12/17/2008 13:38:11 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Vendor')
DROP INDEX [AI_tblFactClaimLine_Vendor] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )




--added 4-27-2009 AJS
/****** Object:  Index [AI_tblFactClaimLine_OriginalClaimNumber]    Script Date: 12/17/2008 13:38:11 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_OriginalClaimNumber')
DROP INDEX [AI_tblFactClaimLine_OriginalClaimNumber] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )





/************************************************************************************

added 10/28/2009


***********************************************************************************/

IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_FactClaimId')
DROP INDEX [AI_tblFactClaimLine_FactClaimId] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_ClaimStatus')
DROP INDEX [AI_tblFactClaimLine_ClaimStatus] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_CalendarReceive')
DROP INDEX [AI_tblFactClaimLine_CalendarReceive] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_CalendarCreate')
DROP INDEX [AI_tblFactClaimLine_CalendarCreate] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_CalendarServiceEnd')
DROP INDEX [AI_tblFactClaimLine_CalendarServiceEnd] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_CalendarClean')
DROP INDEX [AI_tblFactClaimLine_CalendarClean] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_Revenue')
DROP INDEX [AI_tblFactClaimLine_Revenue] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_PlaceOfService')
DROP INDEX [AI_tblFactClaimLine_PlaceOfService] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_BillType')
DROP INDEX [AI_tblFactClaimLine_BillType] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_Diagnosis2')
DROP INDEX [AI_tblFactClaimLine_Diagnosis2] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )




IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_Diagnosis3')
DROP INDEX [AI_tblFactClaimLine_Diagnosis3] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )




IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_Modifier1')
DROP INDEX [AI_tblFactClaimLine_Modifier1] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_Modifier2')
DROP INDEX [AI_tblFactClaimLine_Modifier2] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_Modifier3')
DROP INDEX [AI_tblFactClaimLine_Modifier3] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_BenefitType')
DROP INDEX [AI_tblFactClaimLine_BenefitType] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )




IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_Network')
DROP INDEX [AI_tblFactClaimLine_Network] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_ApprovalStatus')
DROP INDEX [AI_tblFactClaimLine_ApprovalStatus] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_Denial')
DROP INDEX [AI_tblFactClaimLine_Denial] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )



IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_CalendarAdmission')
DROP INDEX [AI_tblFactClaimLine_CalendarAdmission] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 
AND name = N'AI_tblFactClaimLine_CalendarDischarge')
DROP INDEX [AI_tblFactClaimLine_CalendarDischarge] ON [dbo].[tblFactClaimLine] WITH ( ONLINE = OFF )









---------------------------------





/****** Object:  Index [CI_tblFactClaimLineDiagnosis_ClaimLine]    Script Date: 12/17/2008 13:39:10 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'CI_tblFactClaimLineDiagnosis_ClaimLine')
DROP INDEX [CI_tblFactClaimLineDiagnosis_ClaimLine] ON [dbo].[tblFactClaimLineDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineDiagnosis_Diagnosis]    Script Date: 12/17/2008 13:39:26 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Diagnosis')
DROP INDEX [AI_tblFactClaimLineDiagnosis_Diagnosis] ON [dbo].[tblFactClaimLineDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineDiagnosis_DiagnosisFunction]    Script Date: 12/17/2008 13:39:31 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_DiagnosisFunction')
DROP INDEX [AI_tblFactClaimLineDiagnosis_DiagnosisFunction] ON [dbo].[tblFactClaimLineDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineDiagnosis_Group]    Script Date: 12/17/2008 13:39:36 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Group')
DROP INDEX [AI_tblFactClaimLineDiagnosis_Group] ON [dbo].[tblFactClaimLineDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineDiagnosis_Member]    Script Date: 12/17/2008 13:39:41 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Member')
DROP INDEX [AI_tblFactClaimLineDiagnosis_Member] ON [dbo].[tblFactClaimLineDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineDiagnosis_Provider]    Script Date: 12/17/2008 13:39:47 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Provider')
DROP INDEX [AI_tblFactClaimLineDiagnosis_Provider] ON [dbo].[tblFactClaimLineDiagnosis] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineDiagnosis_Vendor]    Script Date: 12/17/2008 13:39:52 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Vendor')
DROP INDEX [AI_tblFactClaimLineDiagnosis_Vendor] ON [dbo].[tblFactClaimLineDiagnosis] WITH ( ONLINE = OFF )



----------------------------------



/****** Object:  Index [CI_tblFactClaimLineEdit_ClaimLine]    Script Date: 12/17/2008 13:40:17 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'CI_tblFactClaimLineEdit_ClaimLine')
DROP INDEX [CI_tblFactClaimLineEdit_ClaimLine] ON [dbo].[tblFactClaimLineEdit] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineEdit_Edit]    Script Date: 12/17/2008 13:40:22 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Edit')
DROP INDEX [AI_tblFactClaimLineEdit_Edit] ON [dbo].[tblFactClaimLineEdit] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineEdit_Group]    Script Date: 12/17/2008 13:40:27 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Group')
DROP INDEX [AI_tblFactClaimLineEdit_Group] ON [dbo].[tblFactClaimLineEdit] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineEdit_Member]    Script Date: 12/17/2008 13:40:31 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Member')
DROP INDEX [AI_tblFactClaimLineEdit_Member] ON [dbo].[tblFactClaimLineEdit] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineEdit_Provider]    Script Date: 12/17/2008 13:40:36 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Provider')
DROP INDEX [AI_tblFactClaimLineEdit_Provider] ON [dbo].[tblFactClaimLineEdit] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineEdit_Vendor]    Script Date: 12/17/2008 13:40:41 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Vendor')
DROP INDEX [AI_tblFactClaimLineEdit_Vendor] ON [dbo].[tblFactClaimLineEdit] WITH ( ONLINE = OFF )


-----------------------



/****** Object:  Index [CI_tblFactClaimLineModifier_ClaimLine]    Script Date: 12/17/2008 13:41:04 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'CI_tblFactClaimLineModifier_ClaimLine')
DROP INDEX [CI_tblFactClaimLineModifier_ClaimLine] ON [dbo].[tblFactClaimLineModifier] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineModifier_Group]    Script Date: 12/17/2008 13:41:08 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Group')
DROP INDEX [AI_tblFactClaimLineModifier_Group] ON [dbo].[tblFactClaimLineModifier] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineModifier_Member]    Script Date: 12/17/2008 13:41:13 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Member')
DROP INDEX [AI_tblFactClaimLineModifier_Member] ON [dbo].[tblFactClaimLineModifier] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineModifier_Modifier]    Script Date: 12/17/2008 13:41:17 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Modifier')
DROP INDEX [AI_tblFactClaimLineModifier_Modifier] ON [dbo].[tblFactClaimLineModifier] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineModifier_Provider]    Script Date: 12/17/2008 13:41:22 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Provider')
DROP INDEX [AI_tblFactClaimLineModifier_Provider] ON [dbo].[tblFactClaimLineModifier] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactClaimLineModifier_Vendor]    Script Date: 12/17/2008 13:41:28 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Vendor')
DROP INDEX [AI_tblFactClaimLineModifier_Vendor] ON [dbo].[tblFactClaimLineModifier] WITH ( ONLINE = OFF )


------------------------------------



/****** Object:  Index [CI_tblFactMemberMonth_Member]    Script Date: 12/17/2008 13:43:27 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'CI_tblFactMemberMonth_Member')
DROP INDEX [CI_tblFactMemberMonth_Member] ON [dbo].[tblFactMemberMonth] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactMemberMonth_Member]    Script Date: 12/17/2008 13:43:27 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Member')
DROP INDEX [AI_tblFactMemberMonth_Member] ON [dbo].[tblFactMemberMonth] WITH ( ONLINE = OFF )




/****** Object:  Index [AI_tblFactMemberMonth_BenefitPlan]    Script Date: 12/17/2008 13:43:57 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_BenefitPlan')
DROP INDEX [AI_tblFactMemberMonth_BenefitPlan] ON [dbo].[tblFactMemberMonth] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactMemberMonth_CalendarDayKey]    Script Date: 12/17/2008 13:44:06 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'CI_tblFactMemberMonth_CalendarDayKey')
DROP INDEX [CI_tblFactMemberMonth_CalendarDayKey] ON [dbo].[tblFactMemberMonth] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactMemberMonth_Group]    Script Date: 12/17/2008 13:44:12 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Group')
DROP INDEX [AI_tblFactMemberMonth_Group] ON [dbo].[tblFactMemberMonth] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactMemberMonth_Relationship]    Script Date: 12/17/2008 13:44:17 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Relationship')
DROP INDEX [AI_tblFactMemberMonth_Relationship] ON [dbo].[tblFactMemberMonth] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactMemberMonth_Source]    Script Date: 12/17/2008 13:44:22 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Source')
DROP INDEX [AI_tblFactMemberMonth_Source] ON [dbo].[tblFactMemberMonth] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactMemberMonth_SourceActual]    Script Date: 12/17/2008 13:44:27 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_SourceActual')
DROP INDEX [AI_tblFactMemberMonth_SourceActual] ON [dbo].[tblFactMemberMonth] WITH ( ONLINE = OFF )



/****** Object:  Index [AI_tblFactMemberMonth_Tier]    Script Date: 12/17/2008 13:44:32 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Tier')
DROP INDEX [AI_tblFactMemberMonth_Tier] ON [dbo].[tblFactMemberMonth] WITH ( ONLINE = OFF )


----------------------------------------------------



/****** Object:  Index [AI_tblFactClaimICD9Procedure_Calendar]    Script Date: 03/11/2009 11:01:02 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]') AND name = N'AI_tblFactClaimICD9Procedure_Calendar')
DROP INDEX [AI_tblFactClaimICD9Procedure_Calendar] ON [dbo].[tblFactClaimICD9Procedure] WITH ( ONLINE = OFF )


/****** Object:  Index [AI_tblFactClaimICD9Procedure_ICD9Procedure]    Script Date: 03/11/2009 11:01:06 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]') AND name = N'AI_tblFactClaimICD9Procedure_ICD9Procedure')
DROP INDEX [AI_tblFactClaimICD9Procedure_ICD9Procedure] ON [dbo].[tblFactClaimICD9Procedure] WITH ( ONLINE = OFF )


/****** Object:  Index [CI_tblFactClaimICD9Procedure_Claim]    Script Date: 03/11/2009 11:01:13 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]') AND name = N'CI_tblFactClaimICD9Procedure_Claim')
DROP INDEX [CI_tblFactClaimICD9Procedure_Claim] ON [dbo].[tblFactClaimICD9Procedure] WITH ( ONLINE = OFF )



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










