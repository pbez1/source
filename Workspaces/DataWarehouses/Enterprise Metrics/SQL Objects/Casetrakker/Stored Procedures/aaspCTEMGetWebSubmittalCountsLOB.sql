USE Casetrakker
 GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalCountsLOB]    Script Date: 08/10/2012 14:38:46 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[aaspCTEMGetWebSubmittalCountsLOB]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[aaspCTEMGetWebSubmittalCountsLOB]
GO

USE Casetrakker
GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalCountsLOB]    Script Date: 08/10/2012 14:38:46 ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON--GO

 /*=============================================
 Author:		James Hanson / Mikael Stadden
 Create date:   2013-11-12
 Description:	Returns the count of AIM Prior Auths, Inpatient Stays, Standard Prior Auths, and Referrals for all three business lines over a specified date range.
				Original code obtained from Mikael Stadden. This sproc is used to pouplate the Enterprise Metrics DW
				This does NOT count web submittals like the stored proc is named
 Change Log: 
 Date			Developer		Change Description
 2013-11-13		James Hanson	Created Stored Proc
 2013-11-26		James Hanson	Updated AIM results per Mikael's direction
 2015-04-16		Mikael Stadden	Added new metrics for state breakouts
 2015-04-23		James Hanson	Results were returning records that violated PK constraint. Added a group by in the final statement by measure id.

 =============================================*/
 --exec aaspCTEMGetWebSubmittalCountsLOB '2013-08-01 00:00:00','2013-08-31 23:23:59'
CREATE PROCEDURE [dbo].[aaspCTEMGetWebSubmittalCountsLOB]
	@STARTDATE DATETIME,
	@ENDDATE   DATETIME
AS
BEGIN
	SET NOCOUNT ON;

	/***********************************
	  Drop our totals temp tables if it exists
	***********************************/
	IF OBJECT_ID('tempdb..#Results') IS NOT NULL DROP TABLE #Results
	IF OBJECT_ID('tempdb..#Counts') IS NOT NULL DROP TABLE #Counts
	IF OBJECT_ID('tempdb..#Templates') IS NOT NULL DROP TABLE #Templates
	IF OBJECT_ID('tempdb..#Totals') IS NOT NULL DROP TABLE #Totals

	/***********************************
	  Build our template for output.
	  We'll us this for grouping  that way
	  our query will be set based. 
	***********************************/
	CREATE TABLE #Templates 
	(
		EventType		VARCHAR(32),
		BusinessLine	VARCHAR(16),
		State			VARCHAR(8),
		MeasureID		INT
	)

	/* Our orig metrics. */
	INSERT INTO #Templates VALUES
	('Prior Auth',		'Commercial',	'ALL',	191),
	('Prior Auth',		'Medicare',		'ALL',	192),
	('Prior Auth',		'Medicaid',		'ALL',	193),
	('AIM Prior Auth',	'Commercial',	'ALL',	194),
	('AIM Prior Auth',	'Medicare',		'ALL',	195),
	('AIM Prior Auth',	'Medicaid',		'ALL',	196),
	('IP Stay',			'Commercial',	'ALL',	197),
	('IP Stay',			'Medicare',		'ALL',	198),
	('IP Stay',			'Medicaid',		'ALL',	199),
	('Referral',		'Commercial',	'ALL',	200),
	('Referral',		'Medicare',		'ALL',	201),
	('Referral',		'Medicaid',		'ALL',	202);

	/* Old metrics broken out by state */
	INSERT INTO #Templates VALUES
	('Prior Auth',		'Commercial',	'OR',	267),
	('Prior Auth',		'Commercial',	'ID',	268),
	('Prior Auth',		'Commercial',	'MT',	269),
	('Prior Auth',		'Medicare',		'OR',	270),
	('Prior Auth',		'Medicare',		'ID',	271),
	('AIM Prior Auth',	'Commercial',	'OR',	272),
	('AIM Prior Auth',	'Commercial',	'ID',	273),
	('AIM Prior Auth',	'Commercial',	'MT',	274),
	('AIM Prior Auth',	'Medicare',		'OR',	275),
	('AIM Prior Auth',	'Medicare',		'ID',	276),
	('IP Stay',			'Commercial',	'OR',	277),
	('IP Stay',			'Commercial',	'ID',	278),
	('IP Stay',			'Commercial',	'MT',	279),
	('IP Stay',			'Medicare',		'OR',	280),
	('IP Stay',			'Medicare',		'ID',	281),
	('Referral',		'Commercial',	'OR',	282),
	('Referral',		'Commercial',	'ID',	283),
	('Referral',		'Commercial',	'MT',	284),
	('Referral',		'Medicare',		'OR',	285),
	('Referral',		'Medicare',		'ID',	286);

	/* Broken out PA metrics by state */
	INSERT INTO #Templates VALUES
	('Pharmacy Prior Auth',	'Commercial',	'OR', 287),
	('Pharmacy Prior Auth',	'Commercial',	'ID', 288),
	('Pharmacy Prior Auth',	'Commercial',	'MT', 289),
	('Pharmacy Prior Auth',	'Medicare',		'OR', 290),
	('Pharmacy Prior Auth',	'Medicare',		'ID', 291),
	('Pharmacy Prior Auth',	'Medicaid',		'ALL', 292),
	('Medical Prior Auth',	'Commercial',	'OR', 293),
	('Medical Prior Auth',	'Commercial',	'ID', 294),
	('Medical Prior Auth',	'Commercial',	'MT', 295),
	('Medical Prior Auth',	'Medicare',		'OR', 296),
	('Medical Prior Auth',	'Medicare',		'ID', 297),
	('Medical Prior Auth',	'Medicaid',		'ALL', 298);


	/***********************************
	  Select our raw data for later summing
	***********************************/
	SELECT
		/* Determine the type of the event */
		CASE
			WHEN event.ntype_id = '{65A12A53-A841-4FF0-9949-628822F33288}' AND pa_category.pak_value = 'Pharmacy' THEN 'Pharmacy Prior Auth'
			WHEN event.ntype_id = '{65A12A53-A841-4FF0-9949-628822F33288}' THEN 'Medical Prior Auth'
			WHEN event.ntype_id = '{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}' THEN 'AIM Prior Auth'
			WHEN event.ntype_id = '{82FE5869-A768-4E1E-B3C1-12438748E8E7}' THEN 'IP Stay'
			WHEN event.ntype_id = '{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}' THEN 'IP Stay'
			WHEN event.ntype_id = '{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}' THEN 'Referral'
		END AS EventType,

		/* Use the record_parent_type to determine the type of member by the entity's etype_id*/
		CASE
			WHEN event.record_parent_type IN ('{EA2DC1CD-02A9-445C-98F3-1725F7A2F18F}', '{A1C2DB20-3C98-4F08-BD45-7F85DA576DBD}','{4A149905-23E8-429F-81AD-B46C2FFC022A}') THEN 'Commercial'
			WHEN event.record_parent_type = '{f5dd40fd-c393-4e7e-a6a8-54e41862810d}' THEN 'Medicare'
			WHEN event.record_parent_type IN ('{4827a8c7-6cd1-4d9c-a904-60599c1264b8}', '{5c80c855-a44b-4f99-849a-9d31f34a38e7}') THEN 'Medicaid'
		END AS BusinessLine,

		/* Get the group state*/
		CASE
			WHEN mem_group.code_text IN ('ID', 'MT') THEN mem_group.code_text
			ELSE 'OR'
		END AS State

	INTO
		#Results
	FROM
		ct_note event WITH (NOLOCK)

	/* Get needed data to determine if this is a Pharmacy Auth */
	LEFT OUTER JOIN ct_pstor pa_category WITH (NOLOCK)
		ON pa_category.source_id = event.ct_id
		AND pa_category.ptype_id = '{71099A92-795E-4F54-A210-C746042F26CB}'
		AND event.ntype_id = '{65A12A53-A841-4FF0-9949-628822F33288}'	--PA

	/* Get the member's group */
	LEFT OUTER JOIN ct_pstor mem_group WITH (NOLOCK)
		ON mem_group.source_id = event.contact_id
		AND mem_group.ptype_id = '{D82AAA17-2399-4191-BFC6-F7B81237A87E}'

	/* Join to PHTech referral ID to ensure that we don't move PHTech history */
	LEFT OUTER JOIN ct_pstor phtech_referral_number WITH (NOLOCK)
		ON phtech_referral_number.source_id = event.ct_id
		AND phtech_referral_number.ptype_id = '{8543d704-4930-444a-9e07-97e56b4fbf9a}'

	WHERE event.ntype_id IN (
		'{65A12A53-A841-4FF0-9949-628822F33288}',	--PA
		'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}',	--AIM PA
		'{82FE5869-A768-4E1E-B3C1-12438748E8E7}',	--IP
		'{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}',	--IP CCR
		'{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}'	--Ref
	)

	/* Don't send things migrated from PHTech */
	AND event.ct_id NOT IN (SELECT ipstay_ct_id FROM cc_PHTECH_IPStay)
	AND event.ct_id NOT IN (SELECT pa_ct_id FROM cc_PHTECH_PriorAuth)
	AND event.ct_id NOT IN (SELECT referral_ct_id FROM cc_PHTECH_Referral)

	AND LEN(ISNULL(phtech_referral_number.pak_value, '')) < 1 --Make sure this isn't from the data move from PHTech
	AND	ISNULL(event.provisional_save, 0) = 0
	AND	event.status_value = 'Complete'
	AND	event.signed_when >= @STARTDATE
	AND	event.signed_when <= @ENDDATE

	/***********************************
	  Sum all the data
	***********************************/
	/* Insert Pharmacy PA, Medical PA, IP, Referral standard counts */
	SELECT
		#Results.EventType,
		'ALL' AS State,
		#Results.BusinessLine,
		COUNT(1) AS Quantity
	INTO
		#Counts
	FROM
		#Results
	GROUP BY
		#Results.EventType,
		#Results.BusinessLine

	/* Insert combined PA Counts */
	INSERT INTO #Counts
	SELECT
		'Prior Auth' AS EventType,
		'ALL' AS State,
		#Results.BusinessLine,
		COUNT(1) AS Quantity
	FROM
		#Results
	WHERE
		#Results.EventType IN ('Pharmacy Prior Auth', 'Medical Prior Auth')
	GROUP BY
		#Results.BusinessLine

	/* Insert state Counts for Pharmacy PA, Medical PA, IP, Referral events */
	INSERT INTO #Counts
	SELECT
		#Results.EventType,
		#Results.State,
		#Results.BusinessLine,
		COUNT(1) AS Quantity
	FROM
		#Results
	GROUP BY
		#Results.EventType,
		#Results.State,
		#Results.BusinessLine

	/* Insert state Counts for combined PA events */
	INSERT INTO #Counts
	SELECT
		'Prior Auth' AS EventType,
		#Results.State,
		#Results.BusinessLine,
		COUNT(1) AS Quantity
	FROM
		#Results
	WHERE
		#Results.EventType IN ('Pharmacy Prior Auth', 'Medical Prior Auth')
	GROUP BY
		#Results.EventType,
		#Results.State,
		#Results.BusinessLine


	/***********************************
	  Get all of our "Offical" totals
	***********************************/
	SELECT
		#Templates.EventType,
		#Templates.BusinessLine,
		#Templates.State,
		ISNULL(#Counts.Quantity,0) AS Quantity
	INTO
		#Totals
	FROM
		#Templates
	LEFT OUTER JOIN #Counts
		ON #Counts.EventType = #Templates.EventType
		AND #Counts.State = #Templates.State
		AND #Counts.BusinessLine = #Templates.BusinessLine


	/***********************************
	  Output our results
	***********************************/
	SELECT
		--#Templates.BusinessLine + ' ' + #Templates.EventType + ' ' + #Templates.State AS Description,
		#Templates.MeasureID AS MeasureID,
		sum(ISNULL(t1.Quantity,0)) AS NumeratorVaue,
		1 AS DenominatorValue,
		@STARTDATE AS PeriodDateStart,
		@ENDDATE AS PeriodDateEnd,
		0 AS Deleted,
		NULL AS Comments
	FROM
		#Totals t1
	INNER JOIN #Templates
		ON #Templates.BusinessLine = t1.BusinessLine
		AND #Templates.State = t1.State
		AND #Templates.EventType = t1.EventType
	GROUP BY #Templates.MeasureID 
	ORDER BY
		#Templates.MeasureID

END
