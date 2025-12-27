USE [Casetrakker]
GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalCountsState]    Script Date: 11/20/2013 10:49:03 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[aaspCTEMGetWebSubmittalCountsState]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[aaspCTEMGetWebSubmittalCountsState]
GO

USE [Casetrakker]
GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalCountsState]    Script Date: 11/20/2013 10:49:03 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalCountsState]    Script Date: 08/10/2012 14:38:46 ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON--GO

 /*=============================================
 Author:		James Hanson / Mikael Stadden
 Create date:   2013-11-13
 Description:	Returns the percentage of Inpatient Stays, Standard Prior Auths, and Referrals auto-approved over total web events for all three business lines over a specified date range.
				Original code obtained from Mikael Stadden. This sproc is used to pouplate the Enterprise Metrics DW
 Change Log: 
 Date			Developer		Change Description
 2013-11-13		James Hanson	Created Stored Proc
 2013-11-21		James Hanson	Adding updates by Mikael
 2013-11-26		James Hanson	Updated AIM results per Mikael's direction

 =============================================*/
 --exec aaspCTEMGetWebSubmittalCountsState '2013-08-01 00:00:00','2013-08-31 23:23:59'
CREATE PROCEDURE [dbo].[aaspCTEMGetWebSubmittalCountsState]
	@STARTDATE DATETIME,
	@ENDDATE   DATETIME
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE     @ACTIVESTATES TABLE (state VARCHAR(2))

	INSERT INTO @ACTIVESTATES VALUES('OR');
	INSERT INTO @ACTIVESTATES VALUES('ID');
	INSERT INTO @ACTIVESTATES VALUES('MT');
	INSERT INTO @ACTIVESTATES VALUES('WA');


	WITH note_cte AS (
		SELECT
		
		/* Determine the type of the event */
		CASE 
			WHEN n.ntype_id = '{65A12A53-A841-4FF0-9949-628822F33288}'	THEN 'Prior Auth'
			WHEN n.ntype_id = '{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	THEN 'AIM Prior Auth'
			WHEN n.ntype_id = '{82FE5869-A768-4E1E-B3C1-12438748E8E7}'	THEN 'IP Stay'
			WHEN n.ntype_id = '{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}'  THEN 'IP Stay'
			WHEN n.ntype_id = '{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}' 	THEN 'Referral'
		END	AS	EventType,
		
		/* Find the place of service state */
		CASE
			WHEN n.ntype_id IN ('{65A12A53-A841-4FF0-9949-628822F33288}', '{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}')	THEN
				CASE
					WHEN [Place_of_Service_Relation].state IN (SELECT state from @ACTIVESTATES) THEN [Place_of_Service_Relation].state
					WHEN [Pharmacy_Place_of_Service_Relation].state IN (SELECT state from @ACTIVESTATES) THEN [Pharmacy_Place_of_Service_Relation].state
					ELSE 'OTHER'
				END
			WHEN n.ntype_id = '{82FE5869-A768-4E1E-B3C1-12438748E8E7}'	THEN 
				CASE
					WHEN [Facility_Relation].state IN (SELECT state from @ACTIVESTATES) THEN [Facility_Relation].state
					ELSE 'OTHER'
				END
			WHEN n.ntype_id = '{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}' 	THEN 
				CASE 
					WHEN [Referral_To_Relation].state IN (SELECT state from @ACTIVESTATES) THEN [Referral_To_Relation].state
					ELSE 'OTHER'
				END
		END	AS state,
		n.ntype_id
				
	FROM ct_note n WITH (NOLOCK)
	
	LEFT OUTER JOIN ct_rstor [rstor_Pharmacy_Place_of_Service_Relation] -- Relation: Pharmacy Place of Service Relation
		 INNER JOIN ct_entit [Pharmacy_Place_of_Service_Relation] -- Entity: Pharmacy Place of Service Relation 
		 ON [rstor_Pharmacy_Place_of_Service_Relation].entity_id = [Pharmacy_Place_of_Service_Relation].ct_id
	ON ([rstor_Pharmacy_Place_of_Service_Relation].source_id = n.ct_id AND [rstor_Pharmacy_Place_of_Service_Relation].rtype_id = '{eccd8615-3dce-4d67-99dd-4246dbed1536}')
	
	LEFT OUTER JOIN ct_rstor [rstor_Place_of_Service_Relation] -- Relation: Place of Service Relation
		 INNER JOIN ct_entit [Place_of_Service_Relation] -- Entity: Place of Service Relation 
		 ON [rstor_Place_of_Service_Relation].entity_id = [Place_of_Service_Relation].ct_id
	ON ([rstor_Place_of_Service_Relation].source_id = n.ct_id AND [rstor_Place_of_Service_Relation].rtype_id = '{F22E1C7B-BCB4-4FF5-B23D-7D14F15FE382}')
	
	LEFT OUTER JOIN ct_rstor [rstor_Facility_Relation] -- Relation:Facility Relation
		 INNER JOIN ct_entit [Facility_Relation] -- Entity: Facility Relation 
		 ON [rstor_Facility_Relation].entity_id = [Facility_Relation].ct_id
	ON ([rstor_Facility_Relation].source_id = n.ct_id AND [rstor_Facility_Relation].rtype_id = '{6AA0045E-6889-48FE-A6C7-3F09B860301D}')
	
	LEFT OUTER JOIN ct_rstor [rstor_Referral_To_Relation] -- Relation:Referral_To Relation
		 INNER JOIN ct_entit [Referral_To_Relation] -- Entity: Referral_To Relation 
		 ON [rstor_Referral_To_Relation].entity_id = [Referral_To_Relation].ct_id
	ON ([rstor_Referral_To_Relation].source_id = n.ct_id AND [rstor_Referral_To_Relation].rtype_id = '{FCEAC768-CF07-43FF-972C-1800DFDB4B02}')
		
	WHERE n.ntype_id IN (
		'{65A12A53-A841-4FF0-9949-628822F33288}', -- PA
		'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}', -- AIM PA
		'{82FE5869-A768-4E1E-B3C1-12438748E8E7}', -- IP
		'{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}', --IP CCR
		'{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}'  -- Ref
		)

		/* Don't send things migrated from PHTech  */
		AND n.ct_id NOT IN (SELECT ipstay_ct_id FROM cc_PHTECH_IPStay)
		AND n.ct_id NOT IN (SELECT pa_ct_id FROM cc_PHTECH_PriorAuth)
		AND n.ct_id NOT IN (SELECT referral_ct_id FROM cc_PHTECH_Referral)
									
		AND	(n.provisional_save		=		0
				OR n.provisional_save   IS      NULL)
		AND	n.status_value			=		'Complete'
		AND	n.signed_when			>=		@STARTDATE
		AND	n.signed_when			<=		@ENDDATE
	), count_cte AS (

	SELECT
		note_cte.EventType, /*note_cte.Source,*/ note_cte.State, count(1) AS Quantity	
	FROM note_cte

	GROUP BY	 
		note_cte.EventType, /*note_cte.Source,*/ note_cte.State, note_cte.ntype_id			
	
	), template_cte AS (

		  SELECT EventType, s.state/*, source.Source*/
    
		  FROM (
		   SELECT 'IP Stay'  AS EventType UNION
		   SELECT 'Prior Auth' AS EventType     UNION 
		   SELECT 'Referral' AS EventType
		  ) ev

		  INNER JOIN (
			SELECT state FROM @ACTIVESTATES UNION SELECT 'OTHER' AS state
		  ) s ON 1 = 1
      
		  /*INNER JOIN (
			SELECT 'In-House' AS Source UNION SELECT 'Web' AS Source
		  ) source ON 1 = 1*/
      
		  UNION 
      
		  SELECT 'AIM Prior Auth' AS EventType, s.state/*, 'In-House'*/
		  FROM (
			SELECT state FROM @ACTIVESTATES UNION SELECT 'OTHER' AS state
		  ) s

	)

		select
			case 
				when template_cte.EventType = 'AIM Prior Auth' and template_cte.state = 'ID'
					then 221
				when template_cte.EventType = 'AIM Prior Auth' and template_cte.state = 'MT'
					then 222
				when template_cte.EventType = 'AIM Prior Auth' and template_cte.state = 'OR'
					then 223
				when template_cte.EventType = 'AIM Prior Auth' and template_cte.state = 'OTHER'
					then 224
				when template_cte.EventType = 'AIM Prior Auth' and template_cte.state = 'WA'
					then 225	
				
				when template_cte.EventType = 'IP Stay' and template_cte.state = 'ID'
					then 226
				when template_cte.EventType = 'IP Stay' and template_cte.state = 'MT'
					then 227
				when template_cte.EventType = 'IP Stay' and template_cte.state = 'OR'
					then 228
				when template_cte.EventType = 'IP Stay' and template_cte.state = 'OTHER'
					then 229
				when template_cte.EventType = 'IP Stay' and template_cte.state = 'WA'
					then 230	

				when template_cte.EventType = 'Prior Auth' and template_cte.state = 'ID'
					then 231
				when template_cte.EventType = 'Prior Auth' and template_cte.state = 'MT'
					then 232
				when template_cte.EventType = 'Prior Auth' and template_cte.state = 'OR'
					then 233
				when template_cte.EventType = 'Prior Auth' and template_cte.state = 'OTHER'
					then 234
				when template_cte.EventType = 'Prior Auth' and template_cte.state = 'WA'
					then 235	

				when template_cte.EventType = 'Referral' and template_cte.state = 'ID'
					then 236
				when template_cte.EventType = 'Referral' and template_cte.state = 'MT'
					then 237
				when template_cte.EventType = 'Referral' and template_cte.state = 'OR'
					then 238
				when template_cte.EventType = 'Referral' and template_cte.state = 'OTHER'
					then 239
				when template_cte.EventType = 'Referral' and template_cte.state = 'WA'
					then 240	

				else ''
			end as MeasureID
			,ISNULL(count_cte.Quantity,0) as NumeratorVaue
			,1 as DenominatorValue
			,@STARTDATE as PeriodDateStart
			,@ENDDATE as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	
		FROM template_cte
	
		LEFT OUTER JOIN count_CTE ON count_CTE.EventType = template_cte.EventType
				AND count_CTE.State = template_cte.state
				/*AND count_CTE.Source = template_cte.Source*/
            

END

GO


