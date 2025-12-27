USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLineDiagnosis]    Script Date: 03/18/2009 11:42:42 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimLineDiagnosis]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineDiagnosis]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineDiagnosis]
	
AS

BEGIN


/*  Begin  dbo.tblFactClaimLineDiagnosis */

print 'Inserting ClaimLine Diag Data'

INSERT INTO tblFactClaimLineDiagnosis

	SELECT DISTINCT 
											tblFactClaimLine.sysid AS [sysFactClaimLineId]
		,ClaimLineDiag.[intDiagnosticSequence]
											,dimdiagnosis.sysid as [sysDimDiagnosisId]
											,dimdiagfunction.sysid AS [sysDimDiagnosisFunctionId]
											,tblDimGroup.sysid AS [sysDimGroupId]
											,tblDimMember.sysid AS [sysDimMemberId]
											,tblDimVendor.sysid AS [sysDimVendorId]
											,tblDimProvider.sysid AS [sysDimProviderId]


	FROM MEPHITIC.DBO.tblFactClaimLineDiagnosisSTAGING ClaimLineDiag
	LEFT OUTER JOIN tblFactClaimLine tblFactClaimLine
		ON tblFactClaimLine.txtclaimnumber = ClaimLineDiag.sysFactClaimid
				AND tblFactClaimLine.intclaimlinenumber = ClaimLineDiag.intclaimlinenumber
	LEFT OUTER JOIN tblDimDiagnosis DimDiagnosis 
		ON dimDiagnosis.txtDiagnosisCODE = ClaimLineDiag.sysdimdiagnosisid
	LEFT OUTER JOIN tblDimDiagnosisFunction DimDiagFunction
		ON DimDiagFunction.txtDiagnosisFunctionCode = ClaimLineDiag.sysDimDiagnosisFunctionId
	LEFT OUTER JOIN tblDimGroup tblDimGroup
		ON tblDimGroup.txtGroupNumber = ClaimLineDiag.sysDimGroupId
	LEFT OUTER JOIN tblDimMember tblDimMember
		ON tblDimMember.txtMemberNumber = ClaimLineDiag.sysdimmemberid
	LEFT OUTER JOIN tblDimVendor tblDimVendor
		ON tblDimVendor.txtVendorCode = ClaimLineDiag.sysdimvendorid
	LEFT OUTER JOIN tblDimProvider tblDimProvider
		ON tblDimProvider.txtProviderCode = ClaimLineDiag.sysdimproviderid


/*End tblFactClaimLineDiagnosis*/



END











