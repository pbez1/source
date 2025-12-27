USE [Casetrakker]
GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalCountsStatus]    Script Date: 11/20/2013 09:54:54 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[aaspCTEMGetWebSubmittalCountsStatus]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[aaspCTEMGetWebSubmittalCountsStatus]
GO

USE [Casetrakker]
GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalCountsStatus]    Script Date: 11/20/2013 09:54:54 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[aaspCTEMGetWebSubmittalCountsStatus]    Script Date: 08/10/2012 14:38:46 ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON--GO

 /*=============================================
 Author:		James Hanson / Mikael Stadden
 Create date:   2013-11-13
 Description:	Returns the count of Inpatient Stays, Standard Prior Auths, and Referrals for all possible status values for a single date
				Original code obtained from Mikael Stadden. This sproc is used to pouplate the Enterprise Metrics DW
 Change Log: 
 Date			Developer		Change Description
 2013-11-13		James Hanson	Created Stored Proc
 2013-11-21		James Hanson	Mikael had some udpates to add. 
 2013-11-26		James Hanson	Updated AIM results per Mikael's direction
 =============================================*/
 --exec aaspCTEMGetWebSubmittalCountsStatus '2013-08-01 23:00:00'
CREATE PROCEDURE [dbo].[aaspCTEMGetWebSubmittalCountsStatus]
	@DATETIME DATETIME
AS
BEGIN
	SET NOCOUNT ON;

	WITH note_cte AS (
	SELECT
		
		/* Determine the type of the event */
		CASE n.ntype_id 
			WHEN '{65A12A53-A841-4FF0-9949-628822F33288}'	THEN 'Prior Auth'
			WHEN '{82FE5869-A768-4E1E-B3C1-12438748E8E7}'	THEN 'IP Stay'
			WHEN '{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}'   THEN 'IP Stay'
			WHEN '{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}' 	THEN 'Referral'
			WHEN '{da5986b7-0355-460c-a86c-b483b2df0855}'	THEN 'Prior Auth'	/* Web */
			WHEN '{89e08822-6ecd-4bc6-9b16-0d441bf59ebe}'   THEN 'Referral'		/* Web */
			WHEN '{dcc81032-35cd-43ba-8a74-cdda5e589e90}'   THEN 'IP Stay'		/* Web */
			WHEN '{256a9f88-6575-4b47-808a-f5118bb8926b}'   THEN 'IP Stay'		/* Web */
		END	AS	EventType,

		/* Determine if the event is a web or internal by the parent_link_id of the event. Web events will have a web parent
		CASE
			WHEN n2.ntype_id IN ('{da5986b7-0355-460c-a86c-b483b2df0855}', '{89e08822-6ecd-4bc6-9b16-0d441bf59ebe}', '{dcc81032-35cd-43ba-8a74-cdda5e589e90}') THEN 'Web'
			ELSE 'In-House'
		END	AS Source,*/
		
		CASE 
			WHEN n.ntype_id IN ('{65A12A53-A841-4FF0-9949-628822F33288}','{82FE5869-A768-4E1E-B3C1-12438748E8E7}','{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}', '{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}') THEN ct_shist.pak_value
			WHEN n.ntype_id IN ('{da5986b7-0355-460c-a86c-b483b2df0855}','{89e08822-6ecd-4bc6-9b16-0d441bf59ebe}','{dcc81032-35cd-43ba-8a74-cdda5e589e90}', '{256a9f88-6575-4b47-808a-f5118bb8926b}') THEN 'Web ' + ct_shist.pak_value
		END AS status,
		
		/* Use the record_parent_type to determine the type of member by the entity's etype_id*/
		CASE
			WHEN n.record_parent_type IN ('{EA2DC1CD-02A9-445C-98F3-1725F7A2F18F}', '{A1C2DB20-3C98-4F08-BD45-7F85DA576DBD}','{4A149905-23E8-429F-81AD-B46C2FFC022A}') THEN 'Commercial'
			WHEN n.record_parent_type = '{f5dd40fd-c393-4e7e-a6a8-54e41862810d}' THEN 'Medicare'
			WHEN n.record_parent_type = '{4827a8c7-6cd1-4d9c-a904-60599c1264b8}' THEN 'Medicaid'
		END AS BusinessLine,
		n.ct_id
				
	FROM ct_note n WITH (NOLOCK)

	
	INNER JOIN ct_shist WITH (NOLOCK)
		ON ct_shist.ptype_id IN ('{EC9BE072-4495-4318-A885-11456B55759E}', '{da5986b7-0355-460c-a86c-b483b2df0855}', '{8575D414-199A-4397-914F-4D178BEA892C}', '{17420839-64f1-4466-a673-cc7a43bc3255}', '{1aa5eb39-9739-41d9-9a8d-58697c2c76db}')
		AND @DATETIME > ct_shist.change_date
		AND (@DATETIME < ct_shist.end_date OR ct_shist.end_date IS NULL)
		AND ct_shist.source_id = n.ct_id						 
			
	WHERE n.ntype_id IN (
		'{da5986b7-0355-460c-a86c-b483b2df0855}'		,	-- Web PreAuth
		'{89e08822-6ecd-4bc6-9b16-0d441bf59ebe}'		,	-- Web Referral  
		'{dcc81032-35cd-43ba-8a74-cdda5e589e90}'		,	-- Web IP Stay
		'{256a9f88-6575-4b47-808a-f5118bb8926b}'		,	-- Web CCR IP Stay
		'{65A12A53-A841-4FF0-9949-628822F33288}'		,	-- internal PreAuth
		'{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}'		,	-- internal Referral
		'{82FE5869-A768-4E1E-B3C1-12438748E8E7}'		,	-- internal IP Stay
		'{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}'			-- internal IP Stay CCR
	)	

		/* Don't send things migrated from PHTech */
		AND n.ct_id NOT IN (SELECT ipstay_ct_id FROM cc_PHTECH_IPStay)
		AND n.ct_id NOT IN (SELECT pa_ct_id FROM cc_PHTECH_PriorAuth)
		AND n.ct_id NOT IN (SELECT referral_ct_id FROM cc_PHTECH_Referral)
									
		AND	(n.provisional_save		=		0
				OR n.provisional_save   IS      NULL)
		AND	CAST(n.item_when AS DATE) = CAST(@DATETIME AS DATE)
		AND ct_shist.pak_value <> 'Cancelled'
), count_cte AS (

SELECT
	note_cte.EventType, /*note_cte.Source,*/ note_cte.status, /*note_cte.BusinessLine,*/ count(1) AS Quantity	
FROM note_cte

GROUP BY	 
    note_cte.EventType, /*note_cte.Source,*/ note_cte.status /*note_cte.BusinessLine,*/		
	
), template_cte AS (

      SELECT EventType/*, buniness_line.BusinessLine, source.Source*/, status.Status
    
      FROM (
      SELECT 'IP Stay'  AS EventType UNION SELECT 'Prior Auth' AS EventType UNION SELECT 'Referral' AS EventType
      ) ev

      /*INNER JOIN (
		SELECT 'Commercial' AS BusinessLine UNION SELECT 'Medicare' AS BusinessLine UNION SELECT 'Medicaid' AS BusinessLine
      ) buniness_line ON 1 = 1*/
      
      /*INNER JOIN (
		SELECT 'In-House' AS Source UNION SELECT 'Web' AS Source
      ) source ON 1 = 1*/
      
      INNER JOIN (
		SELECT 'In Progress' AS Status UNION SELECT 'Review Documents' AS Status UNION SELECT 'Complete' AS Status /*UNION SELECT 'Cancelled' AS Status UNION SELECT 'Web Cancelled' AS Status*/ UNION SELECT 'Web Submitted' AS Status UNION SELECT 'Web Processed' AS Status
      ) Status ON 1 = 1
)
select
			case 
			
				
				when template_cte.EventType = 'IP Stay' and template_cte.status = 'Complete'
					then 241
				when template_cte.EventType = 'IP Stay' and template_cte.status = 'In Progress'
					then 242
				when template_cte.EventType = 'IP Stay' and template_cte.status = 'Review Documents'
					then 243
				when template_cte.EventType = 'IP Stay' and template_cte.status = 'Web Processed'
					then 244
				when template_cte.EventType = 'IP Stay' and template_cte.status = 'Web Submitted'
					then 245

				when template_cte.EventType = 'Prior Auth' and template_cte.status = 'Complete'
					then 246
				when template_cte.EventType = 'Prior Auth' and template_cte.status = 'In Progress'
					then 247
				when template_cte.EventType = 'Prior Auth' and template_cte.status = 'Review Documents'
					then 248
				when template_cte.EventType = 'Prior Auth' and template_cte.status = 'Web Processed'
					then 249
				when template_cte.EventType = 'Prior Auth' and template_cte.status = 'Web Submitted'
					then 250

				when template_cte.EventType = 'Referral' and template_cte.status = 'Complete'
					then 251
				when template_cte.EventType = 'Referral' and template_cte.status = 'In Progress'
					then 252
				when template_cte.EventType = 'Referral' and template_cte.status = 'Review Documents'
					then 253
				when template_cte.EventType = 'Referral' and template_cte.status = 'Web Processed'
					then 254
				when template_cte.EventType = 'Referral' and template_cte.status = 'Web Submitted'
					then 255
				else ''
			end as MeasureID
			,ISNULL(count_cte.Quantity,0) as NumeratorVaue
			,1 as DenominatorValue
			,@DATETIME as PeriodDateStart
			,@DATETIME as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	FROM template_cte
	
	LEFT OUTER JOIN count_CTE ON count_CTE.EventType = template_cte.EventType
            /*AND count_CTE.BusinessLine = template_cte.BusinessLine*/
            AND count_CTE.status = template_cte.Status
            /*AND count_CTE.Source = template_cte.Source*/
     

END

GO


