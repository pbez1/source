USE Casetrakker
 GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalAutoApproval]    Script Date: 08/10/2012 14:38:46 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[aaspCTEMGetWebSubmittalAutoApproval]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[aaspCTEMGetWebSubmittalAutoApproval]
GO

USE Casetrakker
GO

/*=============================================
 Author:		James Hanson / Mikael Stadden
 Create date:   2013-11-13
 Description:	Returns the percentage of Inpatient Stays, Standard Prior Auths, and Referrals auto-approved over total web events for all three business lines over a specified date range.
				Original code obtained from Mikael Stadden. This sproc is used to pouplate the Enterprise Metrics DW
 Change Log: 
	 Date			Developer		Change Description
	 2013-11-13		James Hanson	Created Stored Proc
	 2013-11-26		James Hanson	Updated AIM results per Mikael's direction
	 2015-04-16		Mikael Stadden	Added new metrics for state breakouts

 Example Usage:
	--exec aaspCTEMGetWebSubmittalAutoApproval '2013-08-01 00:00:00','2013-08-31 23:23:59'
 =============================================*/

CREATE PROCEDURE [dbo].[aaspCTEMGetWebSubmittalAutoApproval]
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
		Method			VARCHAR(16),
		State			VARCHAR(8),
		MeasureID		INT
	)
	/* Our orig metrics. "Auto" is the numerator. "Manual" is the denominator. */
	INSERT INTO #Templates VALUES
	('Prior Auth',	'Commercial',	'Auto',	'ALL', 212),
	('Prior Auth',	'Medicare',		'Auto',	'ALL', 213),
	('Prior Auth',	'Medicaid',		'Auto',	'ALL', 214),
	('IP Stay',		'Commercial',	'Auto',	'ALL', 215),
	('IP Stay',		'Medicare',		'Auto',	'ALL', 216),
	('IP Stay',		'Medicaid',		'Auto',	'ALL', 217),
	('Referral',	'Commercial',	'Auto',	'ALL', 218),
	('Referral',	'Medicare',		'Auto',	'ALL', 219),
	('Referral',	'Medicaid',		'Auto',	'ALL', 220);

	/* New PA Metrics */
	--INSERT INTO #Templates VALUES
	--('Pharmacy Prior Auth',	'Commercial',	'Auto',	'ALL', 901),
	--('Pharmacy Prior Auth',	'Medicare',		'Auto',	'ALL', 902),
	--('Pharmacy Prior Auth',	'Medicaid',		'Auto',	'ALL', 903),
	--('Medical Prior Auth',	'Commercial',	'Auto',	'ALL', 904),
	--('Medical Prior Auth',	'Medicare',		'Auto',	'ALL', 905),
	--('Medical Prior Auth',	'Medicaid',		'Auto',	'ALL', 906);

	/* Orig metrics broken out by state */
	INSERT INTO #Templates VALUES
	--('Prior Auth',	'Commercial',	'Auto',	'OR', 907),
	--('Prior Auth',	'Commercial',	'Auto',	'ID', 908),
	--('Prior Auth',	'Commercial',	'Auto',	'MT', 909),
	--('Prior Auth',	'Medicare',		'Auto',	'OR', 910),
	--('Prior Auth',	'Medicare',		'Auto',	'ID', 911),
	--('Prior Auth',	'Medicare',		'Auto',	'MT', 912),
	--('Prior Auth',	'Medicaid',		'Auto',	'OR', 913),
	--('Prior Auth',	'Medicaid',		'Auto',	'ID', 914),
	--('Prior Auth',	'Medicaid',		'Auto',	'MT', 915),
	--('IP Stay',		'Commercial',	'Auto',	'OR', 916),
	--('IP Stay',		'Commercial',	'Auto',	'ID', 917),
	--('IP Stay',		'Commercial',	'Auto',	'MT', 918),
	--('IP Stay',		'Medicare',		'Auto',	'OR', 919),
	--('IP Stay',		'Medicare',		'Auto',	'ID', 920),
	--('IP Stay',		'Medicare',		'Auto',	'MT', 921),
	--('IP Stay',		'Medicaid',		'Auto',	'OR', 922),
	--('IP Stay',		'Medicaid',		'Auto',	'ID', 923),
	--('IP Stay',		'Medicaid',		'Auto',	'MT', 924),
	('Referral',	'Commercial',	'Auto',	'OR', 262),
	('Referral',	'Commercial',	'Auto',	'ID', 263),
	('Referral',	'Commercial',	'Auto',	'MT', 264),
	('Referral',	'Medicare',		'Auto',	'OR', 265),
	('Referral',	'Medicare',		'Auto',	'ID', 266);
	--('Referral',	'Medicare',		'Auto',	'MT', 930),
	--('Referral',	'Medicaid',		'Auto',	'OR', 931),
	--('Referral',	'Medicaid',		'Auto',	'ID', 932),
	--('Referral',	'Medicaid',		'Auto',	'MT', 933);

	/* New PA Metrics Broken out by state  */
	--INSERT INTO #Templates VALUES
	--('Pharmacy Prior Auth',	'Commercial',	'Auto',	'OR', 934),
	--('Pharmacy Prior Auth',	'Commercial',	'Auto',	'ID', 935),
	--('Pharmacy Prior Auth',	'Commercial',	'Auto',	'MT', 936),
	--('Pharmacy Prior Auth',	'Medicare',		'Auto',	'OR', 937),
	--('Pharmacy Prior Auth',	'Medicare',		'Auto',	'ID', 938),
	--('Pharmacy Prior Auth',	'Medicare',		'Auto',	'MT', 939),
	--('Pharmacy Prior Auth',	'Medicaid',		'Auto',	'OR', 940),
	--('Pharmacy Prior Auth',	'Medicaid',		'Auto',	'ID', 941),
	--('Pharmacy Prior Auth',	'Medicaid',		'Auto',	'MT', 942),
	--('Medical Prior Auth',	'Commercial',	'Auto',	'OR', 943),
	--('Medical Prior Auth',	'Commercial',	'Auto',	'ID', 944),
	--('Medical Prior Auth',	'Commercial',	'Auto',	'MT', 945),
	--('Medical Prior Auth',	'Medicare',		'Auto',	'OR', 946),
	--('Medical Prior Auth',	'Medicare',		'Auto',	'ID', 947),
	--('Medical Prior Auth',	'Medicare',		'Auto',	'MT', 948),
	--('Medical Prior Auth',	'Medicaid',		'Auto',	'OR', 949),
	--('Medical Prior Auth',	'Medicaid',		'Auto',	'ID', 950),
	--('Medical Prior Auth',	'Medicaid',		'Auto',	'MT', 951);

	/* Insert all of our denominator rows (aka manual). Thesa are needed for summing */
	INSERT INTO #Templates
	SELECT
		EventType,
		BusinessLine,
		'Manual',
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
		END AS State,

		/* Figure out if it's an auto-approval or manual event */
		CASE
			--If signed by is OTTO APPROVAL
			WHEN event.signed_by = '{bf8f8c69-816b-4805-a5e9-68893df47352}' THEN 'Auto'
			ELSE 'Manual'
		END AS Method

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

	/* Don't send things migrated from PHTech  */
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
		#Results.method,
		COUNT(1) AS Quantity
	INTO
		#Counts
	FROM
		#Results
	WHERE
		#Results.Source = 'Web'
	GROUP BY
		#Results.EventType,
		#Results.BusinessLine,
		#Results.method

	/* Insert combined PA Counts */
	INSERT INTO #Counts
	SELECT
		'Prior Auth' AS EventType,
		'ALL' AS State,
		#Results.BusinessLine,
		#Results.method,
		COUNT(1) AS Quantity
	FROM
		#Results
	WHERE
		#Results.Source = 'Web'
		AND #Results.EventType IN ('Pharmacy Prior Auth', 'Medical Prior Auth')
	GROUP BY
		#Results.BusinessLine,
		#Results.method

	/* Insert state Counts for Pharmacy PA, Medical PA, IP, Referral events */
	INSERT INTO #Counts
	SELECT
		#Results.EventType,
		#Results.State,
		#Results.BusinessLine,
		#Results.method,
		COUNT(1) AS Quantity
	FROM
		#Results
	WHERE
		#Results.Source = 'Web'
	GROUP BY
		#Results.EventType,
		#Results.State,
		#Results.BusinessLine,
		#Results.method

	/* Insert state Counts for combined PA events */
	INSERT INTO #Counts
	SELECT
		'Prior Auth' AS EventType,
		#Results.State,
		#Results.BusinessLine,
		#Results.method,
		COUNT(1) AS Quantity
	FROM
		#Results
	WHERE
		#Results.Source = 'Web'
		AND #Results.EventType IN ('Pharmacy Prior Auth', 'Medical Prior Auth')
	GROUP BY
		#Results.EventType,
		#Results.State,
		#Results.BusinessLine,
		#Results.method


	/***********************************
	  Get all of our "Offical" totals
	***********************************/
	SELECT
		#Templates.EventType,
		#Templates.BusinessLine,
		#Templates.State,
		#Templates.method,
		ISNULL(#Counts.Quantity,0) AS Quantity
	INTO
		#Totals
	FROM
		#Templates
	LEFT OUTER JOIN #Counts
		ON #Counts.EventType = #Templates.EventType
		AND #Counts.State = #Templates.State
		AND #Counts.BusinessLine = #Templates.BusinessLine
		AND #Counts.method = #Templates.method


	/***********************************
	  Output our results
	***********************************/
	SELECT
		--#Templates.BusinessLine + ' ' + #Templates.EventType + ' ' + #Templates.State AS Description,
		#Templates.MeasureID AS MeasureID,
		ISNULL(t1.Quantity,0) AS NumeratorVaue,
		ISNULL(t1.Quantity,0) + ISNULL(t2.Quantity,0) AS DenominatorValue,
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
		AND #Templates.Method = t1.Method
	INNER JOIN #Totals t2
		ON t2.EventType = t1.EventType
		AND t2.State = t1.State
		AND t2.BusinessLine = t1.BusinessLine
		AND t2.method = 'Manual'
	WHERE
		t1.method = 'Auto'
	ORDER BY
		#Templates.MeasureID

END
