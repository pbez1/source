USE MEPHITIC
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_IndexesFromStagingTables]    Script Date: 03/18/2009 12:06:26 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_IndexesFromStagingTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_IndexesFromStagingTables]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_DROP_IndexesFromStagingTables]
	
AS

BEGIN

/********************************************************************************/
/********************************************************************************/
/********************************************************************************/

/*					--STEP 2 - Drop Indexes from staging tables					*/

/********************************************************************************/
/********************************************************************************/
/********************************************************************************/



/****** Object:  Index [actualsource]    Script Date: 12/04/2008 13:24:43 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationSTAGING]') AND name = N'actualsource')
DROP INDEX [actualsource] ON [dbo].[tblFactAuthorizationSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [AuthNumber]    Script Date: 12/04/2008 13:24:51 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationSTAGING]') AND name = N'AuthNumber')
DROP INDEX [AuthNumber] ON [dbo].[tblFactAuthorizationSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [groupnumber]    Script Date: 12/04/2008 13:25:00 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationSTAGING]') AND name = N'groupnumber')
DROP INDEX [groupnumber] ON [dbo].[tblFactAuthorizationSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [membernumber]    Script Date: 12/04/2008 13:25:10 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationSTAGING]') AND name = N'membernumber')
DROP INDEX [membernumber] ON [dbo].[tblFactAuthorizationSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [referringtoprovider]    Script Date: 12/04/2008 13:25:25 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationSTAGING]') AND name = N'referringtoprovider')
DROP INDEX [referringtoprovider] ON [dbo].[tblFactAuthorizationSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [refertoprovider]    Script Date: 12/04/2008 13:25:32 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationSTAGING]') AND name = N'refertoprovider')
DROP INDEX [refertoprovider] ON [dbo].[tblFactAuthorizationSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [source]    Script Date: 12/04/2008 13:25:41 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationSTAGING]') AND name = N'source')
DROP INDEX [source] ON [dbo].[tblFactAuthorizationSTAGING] WITH ( ONLINE = OFF )

----------------------------------------------------------------------



/****** Object:  Index [billdate]    Script Date: 12/04/2008 13:25:58 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroupSTAGING]') AND name = N'billdate')
DROP INDEX [billdate] ON [dbo].[tblFactBilledPremiumGroupSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [group]    Script Date: 12/04/2008 13:26:04 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroupSTAGING]') AND name = N'group')
DROP INDEX [group] ON [dbo].[tblFactBilledPremiumGroupSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [premiumdate]    Script Date: 12/04/2008 13:26:16 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroupSTAGING]') AND name = N'premiumdate')
DROP INDEX [premiumdate] ON [dbo].[tblFactBilledPremiumGroupSTAGING] WITH ( ONLINE = OFF )

----------------------------------------------------------------------



/****** Object:  Index [claimnumber]    Script Date: 12/04/2008 13:27:11 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'claimnumber')
DROP INDEX [claimnumber] ON [dbo].[tblFactClaimDiagnosisSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [diagcode]    Script Date: 12/04/2008 13:27:23 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'diagcode')
DROP INDEX [diagcode] ON [dbo].[tblFactClaimDiagnosisSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [diagfunction]    Script Date: 12/04/2008 13:27:29 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'diagfunction')
DROP INDEX [diagfunction] ON [dbo].[tblFactClaimDiagnosisSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [group]    Script Date: 12/04/2008 13:27:35 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'group')
DROP INDEX [group] ON [dbo].[tblFactClaimDiagnosisSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [member]    Script Date: 12/04/2008 13:27:42 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'member')
DROP INDEX [member] ON [dbo].[tblFactClaimDiagnosisSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [provider]    Script Date: 12/04/2008 13:27:49 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'provider')
DROP INDEX [provider] ON [dbo].[tblFactClaimDiagnosisSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [vendor]    Script Date: 12/04/2008 13:27:54 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'vendor')
DROP INDEX [vendor] ON [dbo].[tblFactClaimDiagnosisSTAGING] WITH ( ONLINE = OFF )


----------------------------------------------------------------------



/****** Object:  Index [claimnumber_linenumber]    Script Date: 12/04/2008 13:28:13 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'claimnumber_linenumber')
DROP INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [diagcode]    Script Date: 12/04/2008 13:28:19 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'diagcode')
DROP INDEX [diagcode] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [diagfunction]    Script Date: 12/04/2008 13:28:24 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'diagfunction')
DROP INDEX [diagfunction] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [group]    Script Date: 12/04/2008 13:28:31 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'group')
DROP INDEX [group] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [member]    Script Date: 12/04/2008 13:28:37 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'member')
DROP INDEX [member] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [provider]    Script Date: 12/04/2008 13:28:43 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'provider')
DROP INDEX [provider] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [vendor]    Script Date: 12/04/2008 13:28:48 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'vendor')
DROP INDEX [vendor] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] WITH ( ONLINE = OFF )


----------------------------------------------------------------------




/****** Object:  Index [claimnumber_linenumber]    Script Date: 12/04/2008 13:29:20 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'claimnumber_linenumber')
DROP INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineEditSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [editcode]    Script Date: 12/04/2008 13:29:26 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'editcode')
DROP INDEX [editcode] ON [dbo].[tblFactClaimLineEditSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [group]    Script Date: 12/04/2008 13:29:31 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'group')
DROP INDEX [group] ON [dbo].[tblFactClaimLineEditSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [member]    Script Date: 12/04/2008 13:29:38 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'member')
DROP INDEX [member] ON [dbo].[tblFactClaimLineEditSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [provider]    Script Date: 12/04/2008 13:29:45 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'provider')
DROP INDEX [provider] ON [dbo].[tblFactClaimLineEditSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [vendor]    Script Date: 12/04/2008 13:29:51 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'vendor')
DROP INDEX [vendor] ON [dbo].[tblFactClaimLineEditSTAGING] WITH ( ONLINE = OFF )


----------------------------------------------------------------------




/****** Object:  Index [claimnumber_linenumber]    Script Date: 12/04/2008 13:30:07 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'claimnumber_linenumber')
DROP INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineModifierSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [group]    Script Date: 12/04/2008 13:30:13 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'group')
DROP INDEX [group] ON [dbo].[tblFactClaimLineModifierSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [member]    Script Date: 12/04/2008 13:30:19 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'member')
DROP INDEX [member] ON [dbo].[tblFactClaimLineModifierSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [modifiercode]    Script Date: 12/04/2008 13:30:24 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'modifiercode')
DROP INDEX [modifiercode] ON [dbo].[tblFactClaimLineModifierSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [provider]    Script Date: 12/04/2008 13:30:30 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'provider')
DROP INDEX [provider] ON [dbo].[tblFactClaimLineModifierSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [vendor]    Script Date: 12/04/2008 13:30:36 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'vendor')
DROP INDEX [vendor] ON [dbo].[tblFactClaimLineModifierSTAGING] WITH ( ONLINE = OFF )


----------------------------------------------------------------------


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'claimnumber_linenumber')
DROP INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )

/****** Object:  Index [txtDiagnosisName1]    Script Date: 03/22/2011 10:38:56 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtDiagnosisName1')
DROP INDEX [txtDiagnosisName1] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )

/****** Object:  Index [txtDiagnosisName2]    Script Date: 03/22/2011 10:39:05 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtDiagnosisName2')
DROP INDEX [txtDiagnosisName2] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )

/****** Object:  Index [txtDiagnosisName3]    Script Date: 03/22/2011 10:39:15 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtDiagnosisName3')
DROP INDEX [txtDiagnosisName3] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )

/****** Object:  Index [txtModifier1]    Script Date: 03/22/2011 10:39:26 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtModifier1')
DROP INDEX [txtModifier1] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )

/****** Object:  Index [txtModifier2]    Script Date: 03/22/2011 10:39:38 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtModifier2')
DROP INDEX [txtModifier2] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )

/****** Object:  Index [txtModifier3]    Script Date: 03/22/2011 10:39:49 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtModifier3')
DROP INDEX [txtModifier3] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )


/****** Object:  Index [claimnumber]    Script Date: 12/04/2008 13:30:59 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'claimnumber')
DROP INDEX [claimnumber] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [claimnumber_linenumber]    Script Date: 12/04/2008 13:31:05 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'claimnumber_linenumber')
--DROP INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [group]    Script Date: 12/04/2008 13:31:11 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'group')
DROP INDEX [group] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [membercoverageid]    Script Date: 12/04/2008 13:31:16 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'membercoverageid')
DROP INDEX [membercoverageid] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [memberid]    Script Date: 12/04/2008 13:31:31 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'memberid')
DROP INDEX [memberid] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [membermonth]    Script Date: 12/04/2008 13:31:38 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'membermonth')
DROP INDEX [membermonth] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [status]    Script Date: 12/04/2008 13:31:47 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'status')
DROP INDEX [status] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimApprovalStatusId]    Script Date: 12/04/2008 13:31:53 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimApprovalStatusId')
DROP INDEX [sysDimApprovalStatusId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimBenefitId]    Script Date: 12/04/2008 13:31:59 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimBenefitId')
DROP INDEX [sysDimBenefitId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimBenefitPlanId]    Script Date: 12/04/2008 13:32:06 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimBenefitPlanId')
DROP INDEX [sysDimBenefitPlanId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimBenefitTypeId]    Script Date: 12/04/2008 13:32:13 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimBenefitTypeId')
DROP INDEX [sysDimBenefitTypeId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysDimBillTypeId]    Script Date: 12/04/2008 13:32:19 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimBillTypeId')
DROP INDEX [sysDimBillTypeId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysDimCalendarIdAdmission]    Script Date: 12/04/2008 13:32:24 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdAdmission')
DROP INDEX [sysDimCalendarIdAdmission] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysDimCalendarIdCreate]    Script Date: 12/04/2008 13:32:29 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdCreate')
DROP INDEX [sysDimCalendarIdCreate] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysDimCalendarIdDischarge]    Script Date: 12/04/2008 13:32:34 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdDischarge')
DROP INDEX [sysDimCalendarIdDischarge] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysDimCalendarIdPaid]    Script Date: 12/04/2008 13:32:42 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdPaid')
DROP INDEX [sysDimCalendarIdPaid] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysDimCalendarIdReceive]    Script Date: 12/04/2008 13:32:49 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdReceive')
DROP INDEX [sysDimCalendarIdReceive] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimCalendarIdService]    Script Date: 12/04/2008 13:32:55 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdService')
DROP INDEX [sysDimCalendarIdService] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimCalendarIdServiceEnd]    Script Date: 12/04/2008 13:33:01 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdServiceEnd')
DROP INDEX [sysDimCalendarIdServiceEnd] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimDenialId]    Script Date: 12/04/2008 13:33:08 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimDenialId')
DROP INDEX [sysDimDenialId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimFormId]    Script Date: 12/04/2008 13:33:14 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimFormId')
DROP INDEX [sysDimFormId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimNetworkId]    Script Date: 12/04/2008 13:33:19 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimNetworkId')
DROP INDEX [sysDimNetworkId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimPlaceOfServiceId]    Script Date: 12/04/2008 13:33:25 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimPlaceOfServiceId')
DROP INDEX [sysDimPlaceOfServiceId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimPMPMCategoryId]    Script Date: 12/04/2008 13:33:29 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimPMPMCategoryId')
DROP INDEX [sysDimPMPMCategoryId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysDimProviderId]    Script Date: 12/04/2008 13:33:35 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimProviderId')
DROP INDEX [sysDimProviderId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimRevenueId]    Script Date: 12/04/2008 13:33:40 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimRevenueId')
DROP INDEX [sysDimRevenueId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimServiceId]    Script Date: 12/04/2008 13:33:45 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimServiceId')
DROP INDEX [sysDimServiceId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [sysDimSourceId]    Script Date: 12/04/2008 13:33:50 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimSourceId')
DROP INDEX [sysDimSourceId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysDimSourceIdActual]    Script Date: 12/04/2008 13:33:58 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimSourceIdActual')
DROP INDEX [sysDimSourceIdActual] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysDimVendorId]    Script Date: 12/04/2008 13:34:05 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimVendorId')
DROP INDEX [sysDimVendorId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




/****** Object:  Index [sysFactAuthorizationId]    Script Date: 12/04/2008 13:34:10 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysFactAuthorizationId')
DROP INDEX [sysFactAuthorizationId] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




--/****** Object:  Index [txtDiagnosisName1]    Script Date: 12/04/2008 13:34:19 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtDiagnosisName1')
--DROP INDEX [txtDiagnosisName1] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




--/****** Object:  Index [txtDiagnosisName2]    Script Date: 12/04/2008 13:34:25 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtDiagnosisName2')
--DROP INDEX [txtDiagnosisName2] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )




--/****** Object:  Index [txtDiagnosisName3]    Script Date: 12/04/2008 13:34:30 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtDiagnosisName3')
--DROP INDEX [txtDiagnosisName3] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [txtModifier1]    Script Date: 12/04/2008 13:34:37 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtModifier1')
--DROP INDEX [txtModifier1] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [txtModifier2]    Script Date: 12/04/2008 13:34:43 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtModifier2')
--DROP INDEX [txtModifier2] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [txtModifier3]    Script Date: 12/04/2008 13:34:49 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtModifier3')
--DROP INDEX [txtModifier3] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [txtClaimNumber]    Script Date: 12/04/2008 13:34:49 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtClaimNumber')
DROP INDEX [txtClaimNumber] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )


/****** Object:  Index [txtClaimNumber]    Script Date: 12/04/2008 13:34:49 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdService')
DROP INDEX [sysDimCalendarIdService] ON [dbo].[tblFactClaimLineSTAGING] WITH ( ONLINE = OFF )
----------------------------------------------------------------------





--/****** Object:  Index [claimnumber]    Script Date: 12/04/2008 13:35:12 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'claimnumber')
--DROP INDEX [claimnumber] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )




--/****** Object:  Index [formattedclaimnumber]    Script Date: 12/04/2008 13:35:19 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'formattedclaimnumber')
--DROP INDEX [formattedclaimnumber] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [diagnosis1]    Script Date: 12/18/2008 18:36:32 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis1')
--DROP INDEX [diagnosis1] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [diagnosis2]    Script Date: 12/18/2008 18:36:49 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis2')
--DROP INDEX [diagnosis2] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )




--/****** Object:  Index [diagnosis3]    Script Date: 12/18/2008 18:37:00 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis3')
--DROP INDEX [diagnosis3] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [diagnosis4]    Script Date: 12/18/2008 18:37:12 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis4')
--DROP INDEX [diagnosis4] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [diagnosis5]    Script Date: 12/18/2008 18:37:20 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis5')
--DROP INDEX [diagnosis5] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [diagnosis6]    Script Date: 12/18/2008 18:37:32 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis6')
--DROP INDEX [diagnosis6] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [diagnosis7]    Script Date: 12/18/2008 18:37:41 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis7')
--DROP INDEX [diagnosis7] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [diagnosis8]    Script Date: 12/18/2008 18:37:50 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis8')
--DROP INDEX [diagnosis8] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [diagnosis9]    Script Date: 12/18/2008 18:38:07 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis9')
--DROP INDEX [diagnosis9] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )



--/****** Object:  Index [diagnosisadmit]    Script Date: 12/18/2008 18:38:16 ******/
--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosisadmit')
--DROP INDEX [diagnosisadmit] ON [dbo].[tblFactClaimSTAGING] WITH ( ONLINE = OFF )


----------------------------------------------------------------------




/****** Object:  Index [actualsource]    Script Date: 12/04/2008 13:35:36 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'actualsource')
DROP INDEX [actualsource] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [benefitplan]    Script Date: 12/04/2008 13:35:44 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'benefitplan')
DROP INDEX [benefitplan] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [DATE]    Script Date: 12/04/2008 13:35:49 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'DATE')
DROP INDEX [DATE] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [DATE_MEMBER]    Script Date: 12/04/2008 13:35:54 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'DATE_MEMBER')
DROP INDEX [DATE_MEMBER] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [group]    Script Date: 12/04/2008 13:35:59 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'group')
DROP INDEX [group] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [hiredate]    Script Date: 12/04/2008 13:36:04 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'hiredate')
DROP INDEX [hiredate] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [relationshipcode]    Script Date: 12/04/2008 13:36:10 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'relationshipcode')
DROP INDEX [relationshipcode] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [source]    Script Date: 12/04/2008 13:36:15 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'source')
DROP INDEX [source] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [subscribernumber]    Script Date: 12/04/2008 13:36:21 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'subscribernumber')
DROP INDEX [subscribernumber] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )



/****** Object:  Index [tier]    Script Date: 12/04/2008 13:36:26 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'tier')
DROP INDEX [tier] ON [dbo].[tblFactMemberMonthSTAGING] WITH ( ONLINE = OFF )









END







