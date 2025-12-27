USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_AuthorizationDimensions]    Script Date: 09/16/2009 13:18:01 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_AuthorizationDimensions]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_AuthorizationDimensions]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_AuthorizationDimensions]    Script Date: 09/16/2009 13:18:01 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[sp_INSERT_AuthorizationDimensions]
as
/********************************************************************************************************************************/
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--									Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
/********************************************************************************************************************************/
/*  Insert Appeal Outcome Data  */

	TRUNCATE TABLE [dbo].[tblDimAppealOutcome]

	INSERT INTO [dbo].[tblDimAppealOutcome]

	SELECT DISTINCT
		referral.appealoutcome		AS		[txtAppealOutcomeCode],
		referral.appealoutcome		AS		[txtAppealOutcomeName],
		NULL						AS		[datCreated],
		NULL						AS		[datDeleted],
		NULL						AS		[datLastUpdate],
		NULL						AS		[datEnabled],
		NULL						AS		[datDisabled],
		'QNX'						AS		[txtSourceCode],
		1							AS		[flgAppealOutcomeValidated]
	FROM 
		plandata_clr.dbo.referral referral

	WHERE
		referral.appealoutcome <> ''

	UNION

	SELECT DISTINCT
		''							AS		[txtAppealOutcomeCode],
		'No Value'					AS		[txtAppealOutcomeName],
		NULL						AS		[datCreated],
		NULL						AS		[datDeleted],
		NULL						AS		[datLastUpdate],
		NULL						AS		[datEnabled],
		NULL						AS		[datDisabled],
		''							AS		[txtSourceCode],
		1							AS		[flgAppealOutcomeValidated]


/*  Add orphaned values for FK constraints  */

	INSERT INTO [dbo].[tblDimAppealOutcome]

	SELECT DISTINCT
		sysDimAppealOutComeID		AS		[txtAppealOutcomeCode],
		'Unknown'					AS		[txtAppealOutcomeName],
		NULL						AS		[datCreated],
		NULL						AS		[datDeleted],
		NULL						AS		[datLastUpdate],
		NULL						AS		[datEnabled],
		NULL						AS		[datDisabled],
		''							AS		[txtSourceCode],
		0							AS		[flgAppealOutcomeValidated]

	FROM 
		MEPHITIC.dbo.tblFactAuthorizationLineSTAGING

	WHERE
		sysDimAppealOutComeID NOT IN
		(
			SELECT 
				[txtAppealOutcomeCode]
			FROM
				[tblDimAppealOutcome]
		)

UNION


	SELECT DISTINCT
		sysDimAppealOutComeID		AS		[txtAppealOutcomeCode],
		'Unknown'					AS		[txtAppealOutcomeName],
		NULL						AS		[datCreated],
		NULL						AS		[datDeleted],
		NULL						AS		[datLastUpdate],
		NULL						AS		[datEnabled],
		NULL						AS		[datDisabled],
		''							AS		[txtSourceCode],
		0							AS		[flgAppealOutcomeValidated]

	FROM 
		MEPHITIC.dbo.tblFactAuthorizationSTAGING

	WHERE
		sysDimAppealOutComeID NOT IN
		(
			SELECT 
				[txtAppealOutcomeCode]
			FROM
				[tblDimAppealOutcome]
		)
	

--SELECT * FROM [dbo].[tblDimAppealOutcome]

/*  Insert  Auth Priority Data  */

TRUNCATE TABLE [dbo].[tblDimAuthorizationPriority]
	
INSERT INTO [dbo].[tblDimAuthorizationPriority]

	SELECT DISTINCT
		ISNULL(referral.priority,'') AS [txtAuthorizationPriorityCode]
		,CASE
			WHEN referral.priority IS NULL OR referral.priority = ''
				THEN 'Routine'
			WHEN referral.priority = 'H' 
				THEN 'High'
			ELSE ''
		 END as [referral[txtAuthorizationPriorityName]
		,'' as [txtAuthorizationPriorityCategory]
		,'' as [txtAuthorizationPriorityClass]
		,'QNX' as [txtSourceCode]
		,1 as [flgAuthorizationPriorityValidated]

	FROM 
		plandata_clr.dbo.referral referral


-- Add in phtech priorities

INSERT INTO [dbo].[tblDimAuthorizationPriority]

	SELECT DISTINCT
		ISNULL(referral_urgency.referral_urgency_ud,'') AS [txtAuthorizationPriorityCode]
		,ISNULL(referral_urgency.referral_urgency_nm,'') as [referral[txtAuthorizationPriorityName]
		,'' as [txtAuthorizationPriorityCategory]
		,'' as [txtAuthorizationPriorityClass]
		,'PHT' as [txtSourceCode]
		,1 as [flgAuthorizationPriorityValidated]

	FROM 
		PHTECHFULL.dbo.referral_urgency 


-- Add in coistepp priorities

INSERT INTO [dbo].[tblDimAuthorizationPriority]

	SELECT DISTINCT
		'' AS [txtAuthorizationPriorityCode]
		,'Routine' as [referral[txtAuthorizationPriorityName]
		,'' as [txtAuthorizationPriorityCategory]
		,'' as [txtAuthorizationPriorityClass]
		,'COI' as [txtSourceCode]
		,1 as [flgAuthorizationPriorityValidated]



/*  Add orphaned values for FK contraints  */

INSERT INTO [dbo].[tblDimAuthorizationPriority]

	SELECT DISTINCT
		sysDimAuthorizationPriorityId AS [txtAuthorizationPriorityCode]
		,'' as [referral[txtAuthorizationPriorityName]
		,'' as [txtAuthorizationPriorityCategory]
		,'' as [txtAuthorizationPriorityClass]
		,'' as [txtSourceCode]
		,0 as [flgAuthorizationPriorityValidated]
	FROM 
		MEPHITIC.dbo.tblFactAuthorizationLineSTAGING

	WHERE
		sysDimAuthorizationPriorityId NOT IN
		(
			SELECT 
				[txtAuthorizationPriorityCode]
			FROM
				[tblDimAuthorizationPriority]
		)

	UNION

	SELECT DISTINCT
			sysDimAuthorizationPriorityId AS [txtAuthorizationPriorityCode]
			,'' as [referral[txtAuthorizationPriorityName]
			,'' as [txtAuthorizationPriorityCategory]
			,'' as [txtAuthorizationPriorityClass]
			,'' as [txtSourceCode]
			,0 as [flgAuthorizationPriorityValidated]
	FROM 
		MEPHITIC.dbo.tblFactAuthorizationSTAGING

	WHERE
		sysDimAuthorizationPriorityId NOT IN
		(
			SELECT 
				[txtAuthorizationPriorityCode]
			FROM
				[tblDimAuthorizationPriority]
		)



--select * from [tblDimAuthorizationPriority]



/*  Add orphaned auth status values for FK contraints  */

INSERT INTO [dbo].[tblDimAuthorizationStatus]
	SELECT DISTINCT
		sysDimAuthorizationStatusIdReferral				AS		[txtAuthStatusCode],
		''												AS		[txtAuthStausName],
		''												AS		[txtAuthStatusCategory],
		''												AS		[txtAuthStatusClass],
		''											AS		[txtSourceCode],
		0												AS		[flgAuthStatusValidated]
	FROM 
		MEPHITIC.dbo.tblFactAuthorizationSTAGING

	WHERE
		sysDimAuthorizationStatusIdReferral NOT IN
		(
			SELECT 
				[txtAuthorizationStatusCode]
			FROM
				[tblDimAuthorizationStatus]
		)

	UNION

	SELECT DISTINCT
		sysDimAuthorizationStatusIdAuthorization				AS		[txtAuthStatusCode],
		''												AS		[txtAuthStausName],
		''												AS		[txtAuthStatusCategory],
		''												AS		[txtAuthStatusClass],
		''											AS		[txtSourceCode],
		0												AS		[flgAuthStatusValidated]
	FROM 
		MEPHITIC.dbo.tblFactAuthorizationSTAGING

	WHERE
		sysDimAuthorizationStatusIdReferral NOT IN
		(
			SELECT 
				[txtAuthorizationStatusCode]
			FROM
				[tblDimAuthorizationStatus]
		)

	UNION

	SELECT DISTINCT
		sysDimAuthorizationStatusId				AS		[txtAuthStatusCode],
		''												AS		[txtAuthStausName],
		''												AS		[txtAuthStatusCategory],
		''												AS		[txtAuthStatusClass],
		''											AS		[txtSourceCode],
		0												AS		[flgAuthStatusValidated]
	FROM 
		MEPHITIC.dbo.tblFactAuthorizationLINESTAGING

	WHERE
		sysDimAuthorizationStatusId NOT IN
		(
			SELECT 
				[txtAuthorizationStatusCode]
			FROM
				[tblDimAuthorizationStatus]
		)


--SELECT * FROM [dbo].[tblDimAuthorizationStatus]





--/* Begin tblDimAuthorizationType  */


/*  Add orphaned values for FK contraints  */


INSERT INTO [dbo].[tblDimAuthorizationType]

	SELECT DISTINCT
		sysdimAuthorizationTypeID								AS		[txtSourceAuthorizationTypeCode],
		'',
		'',
		''														AS		[txtAuthorizationTypeName],
		''														AS		[txtAuthorizationTypeCategory],
		''														AS		[txtAuthorizationTypeClass],
		SYSDIMSOURCEID														AS		[txtSourceCode],
		0														AS		[flgAuthorizationTypeValidated]
	FROM 
		MEPHITIC.dbo.tblFactAuthorizationLineSTAGING

	WHERE
		sysdimAuthorizationTypeID NOT IN
		(
			SELECT 
				[txtSourceAuthorizationTypeCode]
			FROM
				[tblDimAuthorizationType]
		)

UNION

SELECT DISTINCT
		sysdimAuthorizationTypeID								AS		[txtAuthorizationTypeCode],
		'',
		'',
		''														AS		[txtAuthorizationTypeName],
		''														AS		[txtAuthorizationTypeCategory],
		''														AS		[txtAuthorizationTypeClass],
		sysdimSourceId														AS		[txtSourceCode],
		0														AS		[flgAuthorizationTypeValidated]
	FROM 
		MEPHITIC.dbo.tblFactAuthorizationSTAGING

	WHERE
		sysdimAuthorizationTypeID NOT IN
		(
			SELECT 
				[txtSourceAuthorizationTypeCode]
			FROM
				[tblDimAuthorizationType]
		)



--SELECT * FROM DBO.[tblDimAuthorizationType]




/*  Begin User Dimension  */

TRUNCATE TABLE [dbo].[tblDimUser]

INSERT INTO [dbo].[tblDimUser]


SELECT DISTINCT
	quser.loginid						AS	[txtSourceUserCode]
	, quser.loginid						AS	[txtUserCode]
	  ,quser.lastname					AS	[txtLastName]
      ,quser.firstname					AS	[txtFirstName]
      ,quser.middlename					AS	[txtMiddleName]
      ,rtrim(quser.lastname) 
		+ CASE WHEN quser.firstname = '' then '' 
			ELSE ', ' 
			END
		+ rtrim(quser.firstname)
		+ CASE WHEN rtrim(quser.middlename) = '' THEN ''
			ELSE ' ' + RTRIM(quser.middlename)
			END		AS [txtFullName] 
      ,quser.createdate					AS [datCreated]
      ,NULL								AS [datDeleted]
      ,quser.lastupdate					AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, 'QNX'								AS [txtSourceCode]
      ,1								AS [flgUserValidated]

FROM 
	QCSIDB.dbo.quser

WHERE
	quser.loginid <> ''
	and
	quser.loginid is not null



/*  Add in phtech user info  */




INSERT INTO [dbo].[tblDimUser]


SELECT DISTINCT
	referral.user_name					AS	[txtSourceUserCode]
	, ''								AS	[txtUserCode]
	  ,''								AS	[txtLastName]
      ,''								AS	[txtFirstName]
      ,''								AS	[txtMiddleName]
      ,''								AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, 'PHT'								AS [txtSourceCode]
      ,1								AS [flgUserValidated]

FROM 
	PHTECHFULL.dbo.referral

WHERE
	referral.user_name IS NOT NULL
	AND
	referral.user_name <> ''

UNION


SELECT DISTINCT
	referral.LAST_MODIFIED_BY			AS	[txtSourceUserCode]
	, ''								AS	[txtUserCode]
	  ,''								AS	[txtLastName]
      ,''								AS	[txtFirstName]
      ,''								AS	[txtMiddleName]
      ,''								AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, 'PHT'								AS [txtSourceCode]
      ,1								AS [flgUserValidated]

FROM 
	PHTECHFULL.dbo.referral

WHERE
	referral.LAST_MODIFIED_BY IS NOT NULL
	AND
	referral.LAST_MODIFIED_BY <> ''

--Add in PowerSTEPP Codes
INSERT INTO [dbo].[tblDimUser]
SELECT DISTINCT
	  NewCode														AS	[txtSourceUserCode]
	  , ''															AS	[txtUserCode]
	  ,SUBSTRING(username,charindex(' ',username)+1,len(username))	AS	[txtLastName]
      ,SUBSTRING(username,1,charindex(' ',username)-1)				AS	[txtFirstName]
      ,''															AS	[txtMiddleName]
      ,SUBSTRING(username,charindex(' ',username)+1,len(username))
			+', '+SUBSTRING(username,1,charindex(' ',username)-1)	AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, 'COI'								AS [txtSourceCode]
      ,1								AS [flgUserValidated]

FROM 
	MEPHITIC.DBO.tblSourceCOI_dimuser
WHERE
	NewCode <> ''
	and
	newcode is not null


/*  Add Blank records for each source  */

INSERT INTO dbo.tblDimUser

SELECT DISTINCT
	''									AS	[txtSourceUserCode]
	, ''								AS	[txtUserCode]
	  ,'No Value'								AS	[txtLastName]
      ,''								AS	[txtFirstName]
      ,''								AS	[txtMiddleName]
      ,'No Value'								AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, 'QNX'								AS [txtSourceCode]
      ,0								AS [flgUserValidated]


UNION

SELECT DISTINCT
	''									AS	[txtSourceUserCode]
	, ''								AS	[txtUserCode]
	  ,'No Value'								AS	[txtLastName]
      ,''								AS	[txtFirstName]
      ,''								AS	[txtMiddleName]
      ,'No Value'								AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, 'PHT'								AS [txtSourceCode]
      ,0								AS [flgUserValidated]


UNION


SELECT DISTINCT
	''									AS	[txtSourceUserCode]
	, ''								AS	[txtUserCode]
	  ,'No Value'								AS	[txtLastName]
      ,''								AS	[txtFirstName]
      ,''								AS	[txtMiddleName]
      ,'No Value'								AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, 'COI'								AS [txtSourceCode]
      ,0								AS [flgUserValidated]




/*  Add orphaned records for FK Constraints  */

INSERT INTO dbo.tblDimUser

SELECT DISTINCT
	sysDimUserIdLastUpdate				AS	[txtSourceUserCode]
	  ,''								AS	[txtUserCode]
	  ,''								AS	[txtLastName]
      ,''								AS	[txtFirstName]
      ,''								AS	[txtMiddleName]
      ,''								AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	  ,sysDimSourceId					AS [txtSourceCode]
      ,0								AS [flgUserValidated]

FROM 
	MEPHITIC.DBO.tblFactAuthorizationLineStaging

WHERE
	sysDimUserIdLastUpdate NOT IN
	(
		SELECT
			[txtSourceUserCode]
		FROM 
			tblDimUser
	)



UNION


SELECT DISTINCT
	sysDimUserIdLastUpdate				AS	[txtSourceUserCode]
	, ''								AS	[txtUserCode]
	  ,''								AS	[txtLastName]
      ,''								AS	[txtFirstName]
      ,''								AS	[txtMiddleName]
      ,''								AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, sysDimSourceId								AS [txtSourceCode]
      ,0								AS [flgUserValidated]

FROM 
	MEPHITIC.DBO.tblFactAuthorizationLineStaging

WHERE
	sysDimUserIdLastUpdate NOT IN
	(
		SELECT
			[txtSourceUserCode]
		FROM 
			tblDimUser
	)

UNION


SELECT DISTINCT
	sysDimUserIdCreate					AS	[txtSourceUserCode]
	, ''								AS	[txtUserCode]
	  ,''								AS	[txtLastName]
      ,''								AS	[txtFirstName]
      ,''								AS	[txtMiddleName]
      ,''								AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, sysDimSourceId					AS [txtSourceCode]
      ,0								AS [flgUserValidated]

FROM 
	MEPHITIC.DBO.tblFactAuthorizationStaging

WHERE
	sysDimUserIdCreate NOT IN
	(
		SELECT
			[txtSourceUserCode]
		FROM 
			tblDimUser
	)



UNION


SELECT DISTINCT
	sysDimUserIdCreate				AS	[txtSourceUserCode]
	, ''								AS	[txtUserCode]
	  ,''								AS	[txtLastName]
      ,''								AS	[txtFirstName]
      ,''								AS	[txtMiddleName]
      ,''								AS [txtFullName] 
      ,NULL								AS [datCreated]
      ,NULL								AS [datDeleted]
      ,NULL								AS [datLastUpdate]
      ,NULL								AS [datEnabled]
      ,NULL								AS [datDisabled]
	, sysDimSourceId								AS [txtSourceCode]
      ,0								AS [flgUserValidated]

FROM 
	MEPHITIC.DBO.tblFactAuthorizationStaging

WHERE
	sysDimUserIdCreate NOT IN
	(
		SELECT
			[txtSourceUserCode]
		FROM 
			tblDimUser
	)





/*  Define Parent user for each user record  */

	UPDATE 
		dbo.tbldimUser
	SET 
		txtUserCode = parent.targetusercode
	FROM
		(
			SELECT 
				rawusers.sysid as rawid,
				rawusers.txtSourceUserCode,
				rawusers.txtSourceCode,
				xw.targetusercode,
				xw.targetsource,
				parentusers.sysid  as parentid
			FROM
				tblDimUser rawusers
				JOIN 
					MEPHITIC.dbo.tblCrossUser XW
					ON xw.sourcecode = rawusers.txtsourcecode
					AND xw.sourceusercode = rawusers.txtsourceusercode
				JOIN 
					tblDimUser parentusers
					ON xw.targetsource = parentusers.txtsourcecode
					AND xw.targetusercode = parentusers.txtsourceusercode
		) parent
		WHERE parent.rawid = sysid


	--UPdate any records with no parent/child xwalk record (we have no additional info on these)
	UPDATE 
		dbo.tbldimUser
	SET 
		txtUserCode = txtSourceUserCode
	WHERE 
		txtUserCode = ''



	--Update Demographic information for records just crosswalked

	UPDATE 
		dbo.tbldimUser
	SET
	  [txtLastName] = parent.[txtLastName]
      ,[txtFirstName] = parent.[txtFirstName]
      ,[txtMiddleName] = parent.[txtMiddleName]
      ,[txtFullName]  = parent.[txtFullName]

	FROM
		(
			SELECT 
				t.txtSourceCode,
				t.txtSourceUserCode,
				t2.[txtLastName],
				t2.[txtFirstName],
				t2.[txtMiddleName],
				t2.[txtFullName]
			FROM 
				dbo.tbldimUser t
				INNER JOIN MEPHITIC.dbo.tblCrossUser xw
					ON t.txtSourceUserCode = xw.sourceusercode
					AND t.txtSourceCode = xw.sourcecode
				INNER join tblDimUser t2
					ON t2.txtSourceUserCode = xw.targetusercode
					AND t2.txtSourceCode = xw.targetsource

		) parent
	WHERE
		parent.txtsourcecode = tbldimUser.txtsourcecode
		AND
		parent.txtsourceusercode = tbldimuser.txtsourceusercode


/* Update My Health View users to Single Name  */

UPDATE 
	dbo.tbldimUser
SET
	[txtLastName] = 'QNXT UM Entered Online'
	,[txtFullName]  = 'QNXT UM Entered Online'
	,FlgUserValidated = 1
	,txtUserCode = 'QNXT Online'
WHERE
	txtsourcecode = 'QNX'
	AND
	txtusercode LIKE 'C01%'
	and 
	--Only update anything not updated earlier
	txtusercode = txtsourceusercode
		




--SELECT * FROM [dbo].[tblDimUser] where flguservalidated = 0 and txtusercode like 'coi%' and len(txtusercode) = 5

/* inSERT Authorization Notes  */

--TRUNCATE TABLE [dbo].[tblNotesAuthorization]

--INSERT INTO [dbo].[tblNotesAuthorization]
		
--SELECT  
--	referraltext.referralid				AS		[sysFactAuthorizationId],
--	referraltext.referralid				AS		[txtReferralNumber],
--	isnull(referral.authorizationID,'')	AS		[txtAuthorizationNumber],

--	referraltext.createid				AS		[sysDimUserIdCreate],
--	referraltext.updateid				AS		[sysDimUserIdUpdate],
--	ROW_NUMBER() 
--	OVER( 
--			partition by 
--				referraltext.referralid 
--			ORDER BY 
--				referraltext.referralid asc
--		)								AS		[intSequenceNumber],
--	referraltext.reason					AS		[txtNonClinicalNotes],
--	referraltext.clinicalnotes			AS		[txtClinicalNotes],
--	'QNX'								AS		[txtSourceCode]

--FROM 
--	plandata_clr.dbo.referraltext
--	LEFT JOIN plandata_clr.dbo.referral on
--		referral.referralid = referraltext.referralid


---- Add in phtech notes  
--INSERT INTO [dbo].[tblNotesAuthorization]

--SELECT  
--	referral.referral_ud							AS		[sysFactAuthorizationId],
--	referral.referral_ud							AS		[txtReferralNumber],
--	ISNULL(referral.authorization_number,'')		AS		[txtAuthorizationNumber],
--	''									AS		[sysDimUserIdCreate],
--	''									AS		[sysDimUserIdUpdate],
--	1									AS		[intSequenceNumber],
--	''									AS		[txtNonClinicalNotes],
--	referral.comments					AS		[txtClinicalNotes],
--	'PHT'								AS		[txtSourceCode]

--FROM 
--	PHTECHFULL.dbo.referral

--WHERE 
--	referral.comments is not null


--SELECT * FROM [dbo].[tblNotesAuthorization]


