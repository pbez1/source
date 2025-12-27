USE Casetrakker
 GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalPercentages]    Script Date: 08/10/2012 14:38:46 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[aaspCTEMGetWebSubmittalPercentages]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[aaspCTEMGetWebSubmittalPercentages]
GO

USE Casetrakker
GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalPercentages]    Script Date: 08/10/2012 14:38:46 ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON--GO

 /*=============================================
 Author:		James Hanson / Mikael Stadden
 Create date:   2013-11-13
 Description:	Returns the percentage of Inpatient Stays, Standard Prior Auths, and Referrals submitted via the web for all three business lines over a specified date range.
				Original code obtained from Mikael Stadden. This sproc is used to pouplate the Enterprise Metrics DW
 Change Log: 
 Date			Developer		Change Description
 2013-11-13		James Hanson	Created Stored Proc
 2013-11-26		James Hanson	Updated AIM results per Mikael's direction
 2015-04-16		Mikael Stadden	Added new metrics for state breakouts
 2015-04-23		James Hanson	Results were returning records that violated PK constraint. Added a group by in the final statement by measure id.

 =============================================*/
 --exec aaspCTEMGetWebSubmittalPercentages '2014-08-01 00:00:00','2014-08-31 23:23:59'
CREATE PROCEDURE [dbo].[aaspCTEMGetWebSubmittalPercentages]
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
		Source			VARCHAR(16),
		State			VARCHAR(8),
		MeasureID		INT
	)
	/* Our orig metrics. "Web" is the numerator. "Web" + "In-House" is the denominator. */
	INSERT INTO #Templates VALUES
	('Prior Auth',	'Commercial',	'Web',	'ALL', 203),
	('Prior Auth',	'Medicaid',		'Web',	'ALL', 204),
	('Prior Auth',	'Medicare',		'Web',	'ALL', 205),
	('IP Stay',		'Commercial',	'Web',	'ALL', 206),
	('IP Stay',		'Medicare',		'Web',	'ALL', 207),
	('IP Stay',		'Medicaid',		'Web',	'ALL', 208),
	('Referral',	'Commercial',	'Web',	'ALL', 209),
	('Referral',	'Medicare',		'Web',	'ALL', 210),
	('Referral',	'Medicaid',		'Web',	'ALL', 211);

	/* Old metrics broken out my state */
	INSERT INTO #Templates VALUES
	('Prior Auth',	'Commercial',	'Web',	'OR', 299),
	('Prior Auth',	'Commercial',	'Web',	'ID', 300),
	('Prior Auth',	'Commercial',	'Web',	'MT', 301),
	('Prior Auth',	'Medicare',		'Web',	'OR', 302),
	('Prior Auth',	'Medicare',		'Web',	'ID', 303),
	('IP Stay',		'Commercial',	'Web',	'OR', 304),
	('IP Stay',		'Commercial',	'Web',	'ID', 305),
	('IP Stay',		'Commercial',	'Web',	'MT', 306),
	('IP Stay',		'Medicare',		'Web',	'OR', 307),
	('IP Stay',		'Medicare',		'Web',	'ID', 308),
	('Referral',	'Commercial',	'Web',	'OR', 309),
	('Referral',	'Commercial',	'Web',	'ID', 310),
	('Referral',	'Commercial',	'Web',	'MT', 311),
	('Referral',	'Medicare',		'Web',	'OR', 312),
	('Referral',	'Medicare',		'Web',	'ID', 313);

	/* Broken up PAs by state */
	INSERT INTO #Templates VALUES
	('Pharmacy Prior Auth',	'Commercial',	'Web',	'OR', 314),
	('Pharmacy Prior Auth',	'Commercial',	'Web',	'ID', 315),
	('Pharmacy Prior Auth',	'Commercial',	'Web',	'MT', 316),
	('Pharmacy Prior Auth',	'Medicare',		'Web',	'OR', 317),
	('Pharmacy Prior Auth',	'Medicare',		'Web',	'ID', 318),
	('Pharmacy Prior Auth',	'Medicaid',		'Web',	'ALL', 319),
	('Medical Prior Auth',	'Commercial',	'Web',	'OR', 320),
	('Medical Prior Auth',	'Commercial',	'Web',	'ID', 321),
	('Medical Prior Auth',	'Commercial',	'Web',	'MT', 322),
	('Medical Prior Auth',	'Medicare',		'Web',	'OR', 323),
	('Medical Prior Auth',	'Medicare',		'Web',	'ID', 324),
	('Medical Prior Auth',	'Medicaid',		'Web',	'ALL', 325);

		/* Insert all of our denominator rows (aka manual). Thesa are needed for summing */
	INSERT INTO #Templates
	SELECT
		EventType,
		BusinessLine,
		'In-House',
		State,
		MeasureID
	FROM
		#Templates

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

		/* Determine if the event is a web or internal by the parent_link_id of the event. Web events will have a web parent*/
		CASE
			WHEN parent.ntype_id IN ('{da5986b7-0355-460c-a86c-b483b2df0855}', '{89e08822-6ecd-4bc6-9b16-0d441bf59ebe}', '{dcc81032-35cd-43ba-8a74-cdda5e589e90}', '{95c6eafa-a8f9-4b07-b511-5aec31af3230}', '{e564b079-87b7-41db-a275-a4d5edd7a29e}', '{256a9f88-6575-4b47-808a-f5118bb8926b}') THEN 'Web'
			ELSE 'In-House'
		END	AS Source,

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

	LEFT OUTER JOIN ct_note AS parent WITH (NOLOCK)
		ON parent.ct_id = event.parent_link_id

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
		#Results.Source,
		COUNT(1) AS Quantity
	INTO
		#Counts
	FROM
		#Results
	GROUP BY
		#Results.EventType,
		#Results.BusinessLine,
		#Results.Source

	/* Insert combined PA Counts */
	INSERT INTO #Counts
	SELECT
		'Prior Auth' AS EventType,
		'ALL' AS State,
		#Results.BusinessLine,
		#Results.Source,
		COUNT(1) AS Quantity
	FROM
		#Results
	WHERE
		#Results.EventType IN ('Pharmacy Prior Auth', 'Medical Prior Auth')
	GROUP BY
		#Results.BusinessLine,
		#Results.Source

	/* Insert state Counts for Pharmacy PA, Medical PA, IP, Referral events */
	INSERT INTO #Counts
	SELECT
		#Results.EventType,
		#Results.State,
		#Results.BusinessLine,
		#Results.Source,
		COUNT(1) AS Quantity
	FROM
		#Results
	GROUP BY
		#Results.EventType,
		#Results.State,
		#Results.BusinessLine,
		#Results.Source

	/* Insert state Counts for combined PA events */
	INSERT INTO #Counts
	SELECT
		'Prior Auth' AS EventType,
		#Results.State,
		#Results.BusinessLine,
		#Results.Source,
		COUNT(1) AS Quantity
	FROM
		#Results
	WHERE
		#Results.EventType IN ('Pharmacy Prior Auth', 'Medical Prior Auth')
	GROUP BY
		#Results.EventType,
		#Results.State,
		#Results.BusinessLine,
		#Results.Source


	/***********************************
	  Get all of our "Offical" totals
	***********************************/
	SELECT
		#Templates.EventType,
		#Templates.BusinessLine,
		#Templates.State,
		#Templates.Source,
		ISNULL(#Counts.Quantity,0) AS Quantity
	INTO
		#Totals
	FROM
		#Templates
	LEFT OUTER JOIN #Counts
		ON #Counts.EventType = #Templates.EventType
		AND #Counts.State = #Templates.State
		AND #Counts.BusinessLine = #Templates.BusinessLine
		AND #Counts.Source = #Templates.Source


	/***********************************
	  Output our results
	***********************************/
	SELECT
		--#Templates.BusinessLine + ' ' + #Templates.EventType + ' ' + #Templates.State AS Description,
		#Templates.MeasureID AS MeasureID,
		sum(ISNULL(t1.Quantity,0)) AS NumeratorVaue,
		sum(ISNULL(t1.Quantity,0)) + sum(ISNULL(t2.Quantity,0)) AS DenominatorValue,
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
		AND #Templates.Source = t1.Source
	INNER JOIN #Totals t2
		ON t2.EventType = t1.EventType
		AND t2.State = t1.State
		AND t2.BusinessLine = t1.BusinessLine
		AND t2.Source = 'In-House'
	WHERE
		t1.Source = 'Web'
	group by #Templates.MeasureID
	ORDER BY
		#Templates.MeasureID

END
