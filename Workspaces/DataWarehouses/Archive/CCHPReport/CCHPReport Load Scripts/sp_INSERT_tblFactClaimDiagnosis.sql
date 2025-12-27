USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimDiagnosis]    Script Date: 03/18/2009 11:40:52 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimDiagnosis]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimDiagnosis]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimDiagnosis]
	
AS

BEGIN


/*  Begin  dbo.tblFactClaimDiagnosis */


--Adding Here to speed up subsequent load times
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_txtClaimNumber_intClaimLineNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_txtClaimNumber_intClaimLineNumber] ON [dbo].[tblFactClaimLine] 
(
	[txtFormattedClaimNumber] ASC
	, [intclaimlinenumber] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


print 'Inserting Claim Diag Data'

INSERT INTO tblFactClaimDiagnosis

	SELECT DISTINCT 
											tblFactClaim.sysid AS [sysFactClaimId]
		,ClaimDiag.[intDiagnosisSequence]
											,dimdiagnosis.sysid as [sysDimDiagnosisId]
											,dimdiagfunction.sysid AS [sysDimDiagnosisFunctionId]
											,tblDimGroup.sysid AS [sysDimGroupId]
											,tblDimMember.sysid AS [sysDimMemberId]
											,tblDimVendor.sysid AS [sysDimVendorId]
											,tblDimProvider.sysid AS [sysDimProviderId]

	FROM MEPHITIC.DBO.tblFactClaimDiagnosisSTAGING ClaimDiag
	LEFT OUTER JOIN tblFactClaim tblFactClaim 
		ON tblfactclaim.txtclaimnumber = ClaimDiag.ClaimNumber
	LEFT OUTER JOIN tblDimDiagnosis DimDiagnosis 
		ON dimDiagnosis.txtDiagnosisCODE = ClaimDiag.DiagnosisCode
	LEFT OUTER JOIN tblDimDiagnosisFunction DimDiagFunction
		ON DimDiagFunction.txtDiagnosisFunctionCode = ClaimDiag.DiagnosisFunction
	LEFT OUTER JOIN tblDimGroup tblDimGroup
		ON tblDimGroup.txtGroupNumber = ClaimDiag.[Group]

	LEFT OUTER JOIN tblDimMember tblDimMember
		ON tblDimMember.txtMemberNumber = ClaimDiag.Member
	LEFT OUTER JOIN tblDimVendor tblDimVendor
		ON tblDimVendor.txtVendorCode = ClaimDiag.Vendor
	LEFT OUTER JOIN tblDimProvider tblDimProvider
		ON tblDimProvider.txtProviderCode = ClaimDiag.Provider


/*End tblFactClaimDiagnosis*/

END










