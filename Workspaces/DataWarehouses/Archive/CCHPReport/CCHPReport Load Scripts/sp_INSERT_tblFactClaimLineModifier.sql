USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLineModifier]    Script Date: 03/18/2009 11:44:37 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimLineModifier]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineModifier]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineModifier]
	
AS

BEGIN


/*  Begin  dbo.tblFactClaimLineModifier */

print 'Inserting ClaimLine Modifier Data'

INSERT INTO tblFactClaimLineModifier

	SELECT DISTINCT 
													tblFactClaimLine.sysid AS [sysFactClaimLineId]
		,ClaimModifier.[intModifierSequence]
		,tblDimModifier.sysid AS [sysDimModifierId]
		,tblDimGroup.sysid AS [sysDimGroupId]
		,tblDimMember.sysid AS [sysDimMemberId]
		,tblDimVendor.sysid AS [sysDimVendorId]
		,tblDimProvider.sysid AS [sysDimProviderId]

	FROM MEPHITIC.DBO.tblFactClaimLineModifierSTAGING ClaimModifier
	LEFT OUTER JOIN tblFactClaimLine tblFactClaimLine
		ON tblFactClaimLine.txtclaimnumber = ClaimModifier.FactClaim
				AND tblFactClaimLine.intclaimlinenumber = ClaimModifier.claimline
	LEFT OUTER JOIN tblDimModifier tblDimModifier
		ON tblDimModifier.txtModifierCODE = ClaimModifier.sysDimModifierId
	LEFT OUTER JOIN tblDimGroup tblDimGroup
		ON tblDimGroup.txtGroupNumber = ClaimModifier.sysDimGroupId
	LEFT OUTER JOIN tblDimMember tblDimMember
		ON tblDimMember.txtMemberNumber = ClaimModifier.sysdimmemberid
	LEFT OUTER JOIN tblDimVendor tblDimVendor
		ON tblDimVendor.txtVendorCode = ClaimModifier.sysdimvendorid
	LEFT OUTER JOIN tblDimProvider tblDimProvider
		ON tblDimProvider.txtProviderCode = ClaimModifier.sysdimproviderid

/*  End  dbo.tblFactClaimLinemODIFIER */



END










