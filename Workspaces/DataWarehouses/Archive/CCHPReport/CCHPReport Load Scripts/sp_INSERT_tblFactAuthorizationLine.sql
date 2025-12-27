USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactAuthorizationLine]    Script Date: 09/16/2009 13:18:08 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactAuthorizationLine]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactAuthorizationLine]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactAuthorizationLine]    Script Date: 09/16/2009 13:18:08 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactAuthorizationLine]


AS


--TRUNCATE TABLE tblFactAuthorizationLine

INSERT INTO tblFactAuthorizationLine

 SELECT DISTINCT

	tblfactauthorization.sysID										AS		[sysFactAuthorizationId]
	,tblFactAuthorizationLineSTAGING.txtReferralNumber					AS		[txtReferralNumber]
	,tblFactAuthorizationLineSTAGING.[txtAuthorizationNumber]			AS		[txtAuthorizationNumber]
	,tblFactAuthorizationLineSTAGING.[intAuthorizationLineNumber]		AS		[intAuthorizationLineNumber]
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
	,dimcalendarSERVICE.sysid									AS		[sysDimCalendarIdService]
	,dimcalendarLASTUPDATEAUTHLINE.sysid						AS		[sysDimCalendarIdLastUpdateAuthLine]
	,dimcalendarCREATEAUTHLINE.sysid							AS		[sysDimCalendarIdCreateAuthLine]
	,dimuserCREATEAUTHLINE.sysid								AS		[sysDimUserIdCreateAuthLine]
	,dimuserLASTUPDATEAUTHLINE.sysid							AS		[sysDimUserIdLastUpdateAuthLine]
	,dimAppealOutCome.sysid										AS		[sysDimAppealOutcomeId]
	,DimAuthorizationStatusAuthLine.sysid						AS		[sysDimAuthorizationStatusIdAuthLine]
	,DIMSERVICESPECIFIC.SYSID									as		[sysDimServiceIdSpecific]
	,tblFactAuthorizationLineSTAGING.[flgIsAppeal]						AS		[flgIsAppeal]
	,DimAuthorizationPriority.sysid								AS		[sysDimAuthorizationPriorityId]
	,dimAUTHORIZATIONtype.sysid									AS	[SYSdIMAUTHORIZATIONTYPEID]
	,tblFactAuthorizationLineSTAGING.[flgIsGlobalTemplate]				AS		[flgIsGlobalTemplate]
	,tblFactAuthorizationLineSTAGING.[intRequestedUnits]					AS		[intRequestedUnits]
	,tblFactAuthorizationLineSTAGING.[intUsedUnits]					AS		[intUsedUnits]
	,tblFactAuthorizationLineSTAGING.[intApprovedUnits]					AS		[intApprovedUnits]
	,dimcalendarDISABLED.sysid										AS		[sysDimCalendarIdDisabled]
	,dimcalendarENABLED.sysid										AS		[sysDimCalendarIdEnabled]
	,dimsource.sysid											as		[sysDimSourceId]
	,tblFactAuthorizationLineSTAGING.flgAuthorizationLineValidated		as		flgAuthorizationLineValidated


FROM
	MEPHITIC.DBO.tblFactAuthorizationLineSTAGING tblFactAuthorizationLineSTAGING

	LEFT JOIN tblfactAuthorization tblfactauthorization
			ON tblfactauthorization.txtreferralnumber = tblFactAuthorizationLineSTAGING.txtreferralnumber
	LEFT JOIN tblDimMember DimMember  
			ON DimMember.txtMemberNumber = tblFactAuthorizationLineSTAGING.sysdimmemberid 
	LEFT JOIN tblDimMemberCoverage dimmembercoverage  
			ON dimmembercoverage.txtCoverageNumber = tblFactAuthorizationLineSTAGING.sysdimmembercoverageid
	LEFT JOIN tblDimGroup DimGroup  
			ON DimGroup.txtGroupNumber = tblFactAuthorizationLineSTAGING.sysdimgroupid 


	LEFT JOIN tblDimProvider DimProviderReferTo
			ON DimProviderReferTo.txtprovidercode = tblFactAuthorizationLineSTAGING.sysdimprovideridreferto 

	LEFT JOIN tblDimProvider DimProviderReferring
			ON DimProviderReferring.txtprovidercode = tblFactAuthorizationLineSTAGING.sysdimprovideridReferring


	LEFT JOIN tblDimCalendar dimcalendareffective WITH (NOLOCK)
			ON dimcalendareffective.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdEffective] 


	LEFT JOIN tblDimCalendar dimcalendarexpiration WITH (NOLOCK)
			ON dimcalendarexpiration.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdExpiration] 


	LEFT JOIN tblDimCalendar dimcalendarreceive WITH (NOLOCK)
			ON dimcalendarreceive.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdReceive] 



	LEFT JOIN tblDimCalendar dimcalendarNEXTREVIEW WITH (NOLOCK)
			ON dimcalendarNEXTREVIEW.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdNextReview] 

	LEFT JOIN tblDimCalendar dimcalendarREFERRAL WITH (NOLOCK)
			ON dimcalendarREFERRAL.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdReferral] 



	LEFT JOIN tblDimCalendar dimcalendarADMIT WITH (NOLOCK)
			ON dimcalendarADMIT.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdAdmit] 



	LEFT JOIN tblDimCalendar dimcalendarDISCHARGE WITH (NOLOCK)
			ON dimcalendarDISCHARGE.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdDischarge] 



	LEFT JOIN tblDimCalendar dimcalendarAPPEAL WITH (NOLOCK)
			ON dimcalendarAPPEAL.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdAppeal] 


	LEFT JOIN tblDimCalendar dimcalendarSERVICE WITH (NOLOCK)
			ON dimcalendarSERVICE.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdService] 





	LEFT JOIN tblDimCalendar dimcalendarLASTUPDATEAUTHLINE WITH (NOLOCK)
			ON dimcalendarLASTUPDATEAUTHLINE.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdLastUpdate] 


	LEFT JOIN tblDimCalendar dimcalendarCREATEAUTHLINE WITH (NOLOCK)
			ON dimcalendarCREATEAUTHLINE.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdCreate] 


	LEFT JOIN tblDimCalendar dimcalendarDISABLED WITH (NOLOCK)
			ON dimcalendarDISABLED.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdDisabled] 


	LEFT JOIN tblDimCalendar dimcalendarENABLED WITH (NOLOCK)
			ON dimcalendarENABLED.datDate = tblFactAuthorizationLineSTAGING.[sysDimCalendarIdEnabled] 


	LEFT JOIN tblDimService DimServiceSpecific WITH (NOLOCK)
			ON DimServiceSpecific.txtServiceCode = tblFactAuthorizationLineSTAGING.sysdimserviceidspecific


	LEFT JOIN tbldimsource dimsource WITH (NOLOCK)
			ON dimsource.txtSourceCode = tblFactAuthorizationLineSTAGING.sysdimsourceid

	--LEFT JOIN tblDimUser dimuserCreateAuth WITH (NOLOCK)
	--		ON dimuserCreateAuth.txtUserCode = tblFactAuthorizationLineSTAGING.sysdimUserIdCreate
	--		AND dimuserCreateAuth.txtSourcecode = tblFactAuthorizationLineSTAGING.sysdimSourceid

	--LEFT JOIN tblDimUser dimuserLastUpdateAuth WITH (NOLOCK)
	--		ON dimuserLastUpdateAuth.txtUserCode = tblFactAuthorizationLineSTAGING.sysdimUserIdLastUpdate
	--		AND dimuserLastUpdateAuth.txtSourcecode = tblFactAuthorizationLineSTAGING.sysdimSourceid


	LEFT JOIN tblDimUser dimuserCreateAuthLine WITH (NOLOCK)
			ON dimuserCreateAuthLine.txtSourceUserCode = tblFactAuthorizationLineSTAGING.sysdimUserIdCreate
			AND dimuserCreateAuthLine.txtSourcecode = tblFactAuthorizationLineSTAGING.sysdimSourceid


	LEFT JOIN tblDimUser dimuserLastUpdateAuthLine WITH (NOLOCK)
			ON dimuserLastUpdateAuthLine.txtSourceUserCode = tblFactAuthorizationLineSTAGING.sysdimUserIdLastUpdate
			AND dimuserLastUpdateAuthLine.txtSourcecode = tblFactAuthorizationLineSTAGING.sysdimSourceid


	LEFT JOIN tblDimAppealOutcome dimappealoutcome WITH (NOLOCK)
			ON dimappealoutcome.txtappealoutcomecode = tblFactAuthorizationLineSTAGING.sysdimappealoutcomeid


	LEFT JOIN tblDimAuthorizationStatus DimAuthorizationStatusauthline  WITH (NOLOCK)
			ON DimAuthorizationStatusauthline.txtAuthorizationStatusCode = tblFactAuthorizationLineSTAGING.sysDimAuthorizationStatusId
			AND	DimAuthorizationStatusAuthLine.txtsourcecode = tblFactAuthorizationLineSTAGING.sysdimsourceid

	LEFT JOIN tbldimauthorizationpriority dimauthorizationpriority  WITH (NOLOCK)
			ON dimauthorizationpriority.txtauthorizationprioritycode = tblFactAuthorizationLineSTAGING.sysdimauthorizationpriorityid
			AND dimauthorizationpriority.txtsourcecode = tblFactAuthorizationLineSTAGING.sysdimSourceid


	LEFT JOIN tbldimauthorizationtype dimauthorizationtype  WITH (NOLOCK)
			ON dimauthorizationtype.txtsourceauthorizationtypecode = tblFactAuthorizationLineSTAGING.sysdimauthorizationtypeid
			and dimauthorizationtype.txtsourcecode = tblFactAuthorizationLineSTAGING.sysdimSourceid
			




--select count(*) from tblFactAuthorizationLine where sysdimmembercoverageid is null


--select count(*) from mephitic.dbo.tblFactAuthorizationLinestaging




--authstatus, all 3  2 and 12



--select * from tbldimauthorizationstatus
--order by sysid


GO


