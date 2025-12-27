USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLineEdit]    Script Date: 03/18/2009 11:43:42 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimLineEdit]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineEdit]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO


CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineEdit]
	
AS

BEGIN

/*  Begin  dbo.tblFactClaimLineEdit */

print 'Inserting ClaimLine Edit Data'

INSERT INTO tblFactClaimLineEdit

	SELECT DISTINCT 
												tblFactClaimLine.sysid AS [sysFactClaimLineId]
		,ClaimEdit.[intEditSequence]
												,dimEdit.sysid AS [sysDimEditId]
												,tblDimGroup.sysid AS [sysDimGroupId]
												,tblDimMember.sysid AS [sysDimMemberId]
												,tblDimVendor.sysid AS [sysDimVendorId]
												,tblDimProvider.sysid AS [sysDimProviderId]

	FROM MEPHITIC.DBO.tblFactClaimLineEditSTAGING ClaimEdit
	LEFT OUTER JOIN tblFactClaimLine tblFactClaimLine
		ON tblFactClaimLine.txtclaimnumber = ClaimEdit.FactClaimid
				AND tblFactClaimLine.intclaimlinenumber = ClaimEdit.claimlinenumber
	LEFT OUTER JOIN tblDimEdit DimEdit
		ON dimEdit.txtEditCode = ClaimEdit.sysDimEditId
		AND dimEdit.txtdimsourcecode = claimedit.sysdimsourceid
	LEFT OUTER JOIN tblDimGroup tblDimGroup
		ON tblDimGroup.txtGroupNumber = ClaimEdit.sysDimGroupId
	LEFT OUTER JOIN tblDimMember tblDimMember
		ON tblDimMember.txtMemberNumber = ClaimEdit.sysdimmemberid
	LEFT OUTER JOIN tblDimVendor tblDimVendor
		ON tblDimVendor.txtVendorCode = ClaimEdit.sysdimvendorid
	LEFT OUTER JOIN tblDimProvider tblDimProvider
		ON tblDimProvider.txtProviderCode = ClaimEdit.sysdimproviderid


/*  End  dbo.tblFactClaimLineEdit */





END










