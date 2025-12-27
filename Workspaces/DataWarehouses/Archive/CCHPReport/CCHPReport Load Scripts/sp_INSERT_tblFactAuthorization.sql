USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactAuthorization]    Script Date: 03/18/2009 11:33:30 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactAuthorization]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactAuthorization]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactAuthorization]
	
AS

BEGIN



--TRUNCATE TABLE tblFactAuthorization

INSERT INTO tblFactAuthorization

 SELECT DISTINCT

	tblFactAuthorizationSTAGING.txtReferralNumber					AS		[txtReferralNumber]
	,tblFactAuthorizationSTAGING.[txtAuthorizationNumber]			AS		[txtAuthorizationNumber]
	,dimmember.sysid											AS		[sysDimMemberId]
	,dimmembercoverage.sysid									AS		[sysDimMemberCoverageId]
	,dimgroup.sysid												AS		[sysDimGroupId]
	,dimproviderreferto.sysid									AS		[sysDimProviderIdReferTo]
	,dimproviderreferring.sysid									AS		[sysDimProviderIdReferring]
	,dimcalendareffective.sysid									AS		[sysDimCalendarIdEffective]
	,dimcalendarexpiration.sysid								AS		[sysDimCalendarIdExpiration]
	,dimcalendarreceive.sysid									AS		[sysDimCalendarIdReceive]
	,dimcalendarNEXTREVIEW.sysid								AS		[sysDimCalendarIdNextReview]
	,dimcalendarREFERRAL.sysid									AS		[sysDimCalendarIdReferral]
	,dimcalendarADMIT.sysid										AS		[sysDimCalendarIdAdmit]
	,dimcalendarDISCHARGE.sysid									AS		[sysDimCalendarIdDischarge]
	,dimcalendarAPPEAL.sysid									AS		[sysDimCalendarIdAppeal]
	,dimcalendarLASTUPDATEAUTH.sysid							AS		[sysDimCalendarIdLastUpdateAuth]
	,dimcalendarCREATEAUTH.sysid								AS		[sysDimCalendarIdCreateAuth]
	,dimuserCREATEAUTH.sysid									AS		[sysDimUserIdCreateAuth]
	,dimuserLASTUPDATEAUTH.sysid								AS		[sysDimUserIdLastUpdateAuth]
	,dimAppealOutCome.sysid										AS		[sysDimAppealOutcomeId]
	,DimAuthorizationStatusReferral.sysid						AS		[sysDimAuthorizationStatusIdReferral]
	,DimAuthorizationStatusAuthorization.sysid					AS		[sysDimAuthorizationStatusIdAuthorization]
	,tblFactAuthorizationSTAGING.[flgIsAppeal]						AS		[flgIsAppeal]
	,DimAuthorizationPriority.sysid								AS		[sysDimAuthorizationPriorityId]
	,DIMAUTHORIZATIONTYPE.SYSID									AS		sysDimAuthorizationTypeId
	,tblFactAuthorizationSTAGING.intRequestedUnits					as intRequestedUnits
	,tblFactAuthorizationSTAGING.intUsedUnits					as intUsedUnits
	,tblFactAuthorizationSTAGING.intApprovedUnits					as intApprovedUnits
	,dimcalendarDISABLED.sysid										AS		[sysDimCalendarIdDisabled]
	,dimcalendarENABLED.sysid										AS		[sysDimCalendarIdEnabled]
	,dimsource.sysid											as		[sysDimSourceId]
	,tblFactAuthorizationSTAGING.flgAuthorizationValidated		as		flgAuthorizationValidated


FROM
	MEPHITIC.DBO.tblFactAuthorizationSTAGING tblFactAuthorizationSTAGING


	LEFT JOIN tblDimMember DimMember  
			ON DimMember.txtMemberNumber = tblFactAuthorizationSTAGING.sysdimmemberid 
	LEFT JOIN tblDimMemberCoverage dimmembercoverage  
			ON dimmembercoverage.txtCoverageNumber = tblFactAuthorizationSTAGING.sysdimmembercoverageid
	LEFT JOIN tblDimGroup DimGroup  
			ON DimGroup.txtGroupNumber = tblFactAuthorizationSTAGING.sysdimgroupid 





	LEFT JOIN tblDimCalendar dimcalendareffective WITH (NOLOCK)
			ON dimcalendareffective.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdEffective] 


	LEFT JOIN tblDimCalendar dimcalendarexpiration WITH (NOLOCK)
			ON dimcalendarexpiration.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdExpiration] 


	LEFT JOIN tblDimCalendar dimcalendarreceive WITH (NOLOCK)
			ON dimcalendarreceive.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdReceive] 



	LEFT JOIN tblDimCalendar dimcalendarNEXTREVIEW WITH (NOLOCK)
			ON dimcalendarNEXTREVIEW.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdNextReview] 

	LEFT JOIN tblDimCalendar dimcalendarREFERRAL WITH (NOLOCK)
			ON dimcalendarREFERRAL.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdReferral] 



	LEFT JOIN tblDimCalendar dimcalendarADMIT WITH (NOLOCK)
			ON dimcalendarADMIT.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdAdmit] 



	LEFT JOIN tblDimCalendar dimcalendarDISCHARGE WITH (NOLOCK)
			ON dimcalendarDISCHARGE.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdDischarge] 



	LEFT JOIN tblDimCalendar dimcalendarAPPEAL WITH (NOLOCK)
			ON dimcalendarAPPEAL.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdAppeal] 



	LEFT JOIN tblDimCalendar dimcalendarLASTUPDATEAUTH WITH (NOLOCK)
			ON dimcalendarLASTUPDATEAUTH.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdLastUpdate] 


	LEFT JOIN tblDimCalendar dimcalendarCREATEAUTH WITH (NOLOCK)
			ON dimcalendarCREATEAUTH.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdCreate] 





	LEFT JOIN tblDimCalendar dimcalendarDISABLED WITH (NOLOCK)
			ON dimcalendarDISABLED.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdDisabled] 


	LEFT JOIN tblDimCalendar dimcalendarENABLED WITH (NOLOCK)
			ON dimcalendarENABLED.datDate = tblFactAuthorizationSTAGING.[sysDimCalendarIdEnabled] 



	LEFT JOIN tbldimsource dimsource WITH (NOLOCK)
			ON dimsource.txtSourceCode = tblFactAuthorizationSTAGING.sysdimsourceid

	LEFT JOIN tblDimUser dimuserCreateAuth WITH (NOLOCK)
			ON dimuserCreateAuth.txtSourceUserCode = tblFactAuthorizationSTAGING.sysdimUserIdCreate
			AND dimuserCreateAuth.txtSourceCode = tblFactAuthorizationSTAGING.sysDimSourceId
			
	LEFT JOIN tblDimUser dimuserLastUpdateAuth WITH (NOLOCK)
			ON dimuserLastUpdateAuth.txtSourceUserCode = tblFactAuthorizationSTAGING.sysdimUserIdLastUpdate
			AND dimuserLastUpdateAuth.txtSourceCode = tblFactAuthorizationSTAGING.sysDimSourceId


	LEFT JOIN tblDimAppealOutcome dimappealoutcome WITH (NOLOCK)
			ON dimappealoutcome.txtappealoutcomecode = tblFactAuthorizationSTAGING.sysdimappealoutcomeid



	LEFT JOIN tblDimAuthorizationStatus DimAuthorizationStatusReferral  WITH (NOLOCK)
			ON DimAuthorizationStatusReferral.txtAuthorizationStatusCode = tblFactAuthorizationSTAGING.sysDimAuthorizationStatusIdReferral
			AND	DimAuthorizationStatusReferral.txtsourcecode = tblFactAuthorizationSTAGING.sysdimsourceid


	LEFT JOIN tblDimAuthorizationStatus DimAuthorizationStatusauthorization  WITH (NOLOCK)
			ON DimAuthorizationStatusauthorization.txtAuthorizationStatusCode = tblFactAuthorizationSTAGING.sysDimAuthorizationStatusIdauthorization
		AND	DimAuthorizationStatusAuthorization.txtsourcecode = tblFactAuthorizationSTAGING.sysdimsourceid



	LEFT JOIN tbldimauthorizationpriority dimauthorizationpriority  WITH (NOLOCK)
			ON dimauthorizationpriority.txtauthorizationprioritycode = tblFactAuthorizationSTAGING.sysdimauthorizationpriorityid
		AND	dimauthorizationpriority.txtsourcecode = tblFactAuthorizationSTAGING.sysdimsourceid


	LEFT JOIN tbldimauthorizationtype dimauthorizationtype  WITH (NOLOCK)
			ON dimauthorizationtype.txtSourceauthorizationtypecode = tblFactAuthorizationSTAGING.sysdimauthorizationtypeid
		AND	dimauthorizationtype.txtsourcecode = tblFactAuthorizationSTAGING.sysdimsourceid


	LEFT JOIN tblDimProvider DimProviderReferTo
			ON DimProviderReferTo.txtprovidercode = tblFactAuthorizationSTAGING.sysdimprovideridreferto 
			AND DimProviderReferTo.txtDimSourceCode = dimsource.txtSourceCode	--jrh, 20100901: added as there are duplicate provider codes across different sources
			
	LEFT JOIN tblDimProvider DimProviderReferring
			ON DimProviderReferring.txtprovidercode = tblFactAuthorizationSTAGING.sysdimprovideridReferring
			AND DimProviderReferring.txtDimSourceCode = dimsource.txtSourceCode	--jrh, 20100901: added as there are duplicate provider codes across different sources



END










