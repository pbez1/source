USE [HPXR]
GO

DROP PROCEDURE [dbo].[spPriorAuthRemovedDeletedRecords]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-07-20
-- Description:	Removes Records Removed from CaseTrakker but are in HPXR
-- Change Log
-- Date			User			Description of Change
-- 2016-07-20	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.[spPriorAuthRemovedDeletedRecords]
	
*/
CREATE PROCEDURE [dbo].[spPriorAuthRemovedDeletedRecords]
WITH RECOMPILE
as
BEGIN
--find records in HPXR but not in CaseTrakker and delete them from the system

/********************************************************************************************************************/
--Remove from PA_DIAG_BRIDGE (based on dx position)
delete PA_DIAG_BRIDGE
from HPXR.dbo.PA_DIAG_BRIDGE
	join HPXR.dbo.PA_DIAG_GROUP_DIM
		on PA_DIAG_BRIDGE.PA_DIAG_GROUP_KEY = PA_DIAG_GROUP_DIM.PA_DIAG_GROUP_KEY
	join HPXR.dbo.PRIOR_AUTH_FACT
		on PA_DIAG_GROUP_DIM.PRIOR_AUTH_SRCKEY = PRIOR_AUTH_FACT.PRIOR_AUTH_SRCKEY
	join HPXR.dbo.UM_SOURCE_DIM
		on PRIOR_AUTH_FACT.UM_SOURCE_KEY = UM_SOURCE_DIM.UM_SOURCE_KEY
where 
	UM_SOURCE_DIM.SOURCE_CD in
	(
		'CT_PRIOR_AUTH'
		,'CT_PRIOR_AUTH_AIM'
	)
	and 
	not exists
	(
		select top 1 1
		from
		(
			select
				ct_id
				,DiagCd
				,ICDVers
				,ROW_NUMBER () OVER (PARTITION BY ct_id ORDER BY DxOrder,DiagCd) as DIAG_POSITION
			from
			(
				--Prior Auth Dx Codes
				SELECT
					ct_note.ct_id
					,primDiag.pak_value as DiagCd
					,icdVersion.pak_value as ICDVers
					,1 as [DxOrder]
		
				FROM CaseTrakker.dbo.ct_note
				--PA Number
				LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
					ON pa_number.source_id = ct_note.ct_id
					AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
				--Primary Diagnosis
				LEFT JOIN CaseTrakker.dbo.ct_pstor primDiag WITH (NOLOCK)
					ON primDiag.source_id = ct_note.ct_id
					AND primDiag.ptype_id = '{A843A2C3-AC8B-40AE-89A0-B017AEB01C13}'
				--Secondary Diagnosis
				LEFT JOIN CaseTrakker.dbo.ct_pstor secDiags WITH (NOLOCK)
					ON secDiags.source_id = ct_note.ct_id
					AND secDiags.ptype_id = '{24CC847B-D43C-4E1D-9487-DB02956EC2EF}'
				--ICD Version
				LEFT JOIN CaseTrakker.dbo.ct_pstor icdVersion WITH (NOLOCK) 
					ON icdVersion.source_id = ct_note.ct_id
					  AND icdVersion.ptype_id = '{24a68b69-b481-494a-96ad-a778f8a970a3}'
				WHERE
					ct_note.ntype_id IN
					( 
						'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
						,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
					)
					--always bring in a value for the primary diag even if blank (need to have a record in the bridge table even if no diag is present)
				UNION ALL
	
				SELECT
					ct_note.ct_id
					,secDiags.pak_value as DiagCd
					,icdVersion.pak_value as ICDVers
					,9 as [DxOrder]
				FROM CaseTrakker.dbo.ct_note
				--PA Number
				LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
					ON pa_number.source_id = ct_note.ct_id
					AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
				--Primary Diagnosis
				LEFT JOIN CaseTrakker.dbo.ct_pstor primDiag WITH (NOLOCK)
					ON primDiag.source_id = ct_note.ct_id
					AND primDiag.ptype_id = '{A843A2C3-AC8B-40AE-89A0-B017AEB01C13}'
				--Secondary Diagnosis
				LEFT JOIN CaseTrakker.dbo.ct_pstor secDiags WITH (NOLOCK)
					ON secDiags.source_id = ct_note.ct_id
					AND secDiags.ptype_id = '{24CC847B-D43C-4E1D-9487-DB02956EC2EF}'
				--ICD Version
				LEFT JOIN CaseTrakker.dbo.ct_pstor icdVersion WITH (NOLOCK) 
					ON icdVersion.source_id = ct_note.ct_id
					  AND icdVersion.ptype_id = '{24a68b69-b481-494a-96ad-a778f8a970a3}'
				WHERE
					ct_note.ntype_id IN
					( 
						'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
						,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
					)
				and isnull(secDiags.pak_value,'') <> ''	--no blank or null diags

				UNION ALL
				--Prior Auth - Archive - Dx codes		
				SELECT
					ct_note.ct_id
					,primDiag.pak_value as DiagCd
					,icdVersion.pak_value as ICDVers
					,1 as [DxOrder]
		
				FROM CaseTrakker.dbo.cta_note ct_note
				--PA Number
				LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
					ON pa_number.source_id = ct_note.ct_id
					AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
				--Primary Diagnosis
				LEFT JOIN CaseTrakker.dbo.cta_pstor primDiag WITH (NOLOCK)
					ON primDiag.source_id = ct_note.ct_id
					AND primDiag.ptype_id = '{A843A2C3-AC8B-40AE-89A0-B017AEB01C13}'
				--Secondary Diagnosis
				LEFT JOIN CaseTrakker.dbo.cta_pstor secDiags WITH (NOLOCK)
					ON secDiags.source_id = ct_note.ct_id
					AND secDiags.ptype_id = '{24CC847B-D43C-4E1D-9487-DB02956EC2EF}'
				--ICD Version
				LEFT JOIN CaseTrakker.dbo.cta_pstor icdVersion WITH (NOLOCK) 
					ON icdVersion.source_id = ct_note.ct_id
					  AND icdVersion.ptype_id = '{24a68b69-b481-494a-96ad-a778f8a970a3}'
				WHERE
					ct_note.ntype_id IN
					( 
						'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
						,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
					)
					--always bring in a value for the primary diag even if blank (need to have a record in the bridge table even if no diag is present)
				UNION ALL
	
				SELECT
					ct_note.ct_id
					,secDiags.pak_value as DiagCd
					,icdVersion.pak_value as ICDVers
					,9 as [DxOrder]
				FROM CaseTrakker.dbo.cta_note ct_note
				--PA Number
				LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
					ON pa_number.source_id = ct_note.ct_id
					AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
				--Primary Diagnosis
				LEFT JOIN CaseTrakker.dbo.cta_pstor primDiag WITH (NOLOCK)
					ON primDiag.source_id = ct_note.ct_id
					AND primDiag.ptype_id = '{A843A2C3-AC8B-40AE-89A0-B017AEB01C13}'
				--Secondary Diagnosis
				LEFT JOIN CaseTrakker.dbo.cta_pstor secDiags WITH (NOLOCK)
					ON secDiags.source_id = ct_note.ct_id
					AND secDiags.ptype_id = '{24CC847B-D43C-4E1D-9487-DB02956EC2EF}'
				--ICD Version
				LEFT JOIN CaseTrakker.dbo.cta_pstor icdVersion WITH (NOLOCK) 
					ON icdVersion.source_id = ct_note.ct_id
					  AND icdVersion.ptype_id = '{24a68b69-b481-494a-96ad-a778f8a970a3}'
				WHERE
					ct_note.ntype_id IN
					( 
						'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
						,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
					)
				and isnull(secDiags.pak_value,'') <> ''	--no blank or null diags
			
			) foo
		) diags
		where
			diags.ct_id = PA_DIAG_GROUP_DIM.PRIOR_AUTH_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS
			and diags.DIAG_POSITION = PA_DIAG_BRIDGE.DIAG_POSITION 
	)
	OPTION (USE HINT ('FORCE_DEFAULT_CARDINALITY_ESTIMATION'))

/********************************************************************************************************************/
--Remove from PA_CPT_BRIDGE (based on cpt position)
delete HPXR.dbo.PA_CPT_BRIDGE
from HPXR.dbo.PA_CPT_BRIDGE
	join HPXR.dbo.PA_CPT_GROUP_DIM
		on PA_CPT_BRIDGE.PA_CPT_GROUP_KEY = PA_CPT_GROUP_DIM.PA_CPT_GROUP_KEY
	join HPXR.dbo.PRIOR_AUTH_FACT
		on PA_CPT_GROUP_DIM.PRIOR_AUTH_SRCKEY = PRIOR_AUTH_FACT.PRIOR_AUTH_SRCKEY
	join HPXR.dbo.UM_SOURCE_DIM
		on PRIOR_AUTH_FACT.UM_SOURCE_KEY = UM_SOURCE_DIM.UM_SOURCE_KEY
where 
	UM_SOURCE_DIM.SOURCE_CD in
	(
		'CT_PRIOR_AUTH'
		,'CT_PRIOR_AUTH_AIM'
	)
	and 
	not exists
	(
		select top 1 1
		from
		(
		--Prior Auth - CPT codes
		/***********************************************************************************************/	
			--Primary CPT
			SELECT
				ct_note.ct_id
				,primary_cpt.pak_value as CPT
				,primary_units_requested.pak_value as UnitsReq
				,primary_units_authorized.pak_value as UnitsAuth
				,1 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--Primary CPT
			LEFT JOIN CaseTrakker.dbo.ct_pstor primary_cpt WITH (NOLOCK)
				 ON primary_cpt.source_id = ct_note.ct_id
				 AND primary_cpt.ptype_id = '{830706CB-2320-4863-95DA-3E66C5038EFE}'
			--Primary Units Authorized  
			LEFT JOIN CaseTrakker.dbo.ct_pstor primary_units_authorized WITH (NOLOCK)
				 ON primary_units_authorized.source_id = ct_note.ct_id
				 AND primary_units_authorized.ptype_id = '{F2D33ADE-0630-498A-8A0E-E989FF0D281B}'
			--Primary Units Requested  
			LEFT JOIN CaseTrakker.dbo.ct_pstor primary_units_requested WITH (NOLOCK)
				 ON primary_units_requested.source_id = ct_note.ct_id
				 AND primary_units_requested.ptype_id = '{960F6055-7F44-46D3-883F-8F4BA192323E}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				--always bring in a value for the primary cpt even if blank (need to have a record in the bridge table even if no diag is present)
		/***********************************************************************************************/
			UNION 
			--CPT 2
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,2 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 2
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{8A859120-3F97-43A8-A743-52696C65D929}'
			--Units Authed 2
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{31CF7ECB-9E0F-4CCE-9C44-A9A1B5B274AB}'
			--Units Requested 2
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{d4121b83-f5ec-4ac2-a8ee-900d6eccddb1}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 3
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,3 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 3
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{61E1E371-1133-4A70-A317-69A07EEE50E1}'
			--Units Authed 3
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{6327424C-2DDB-449C-8AE5-45410E311F8D}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{2fc1f7a4-725d-414a-b6e8-43d8fa1bdf6c}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 4
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,4 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 4
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{093CF4B6-30B8-4F63-9D63-824DD484CFFF}'
			--Units Authed 4
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{D6D63955-107D-4ED4-8C7F-798274ECE6BC}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{6a5d4ae1-ba57-4b84-a587-3701bc446d12}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
			/***********************************************************************************************/
			UNION
			--CPT 5
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,5 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 5
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{5F942DA5-6480-4F14-B8A8-94DAE505B346}'
			--Units Authed 5
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{46EDF126-5186-433F-BE80-496886CD84AE}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{0f041e2e-4475-4b02-889c-ac86fa947874}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 6
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,6 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 6
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{20A19DA9-2FA2-40E8-8F44-5502D86EB920}'
			--Units Authed 6
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{C0D426F1-CE5A-47D8-A3BB-0A8347D718D7}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{10623faa-1edf-438b-9c22-e3ca0a74f399}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 7
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,7 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 7
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{D2CDFEB9-7F58-4BB1-9AE1-F34776A8E246}'
			--Units Authed 7
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{F8FED8D1-9832-4B87-BF5C-F9C4ABF356B2}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{e61726b9-9427-45ab-83bf-045851ad88fd}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 8
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,8 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 8
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{F954A301-A746-4E3F-AB1F-FA63AF25D4CD}'
			--Units Authed 8
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{F180A4E0-C115-4F95-86FF-88A731B68663}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{51c0fb70-2ce2-4297-836d-ec756c2d13b8}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 9
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,9 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 9
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{75DDE1CD-A1CD-42D0-B752-12834ED3030D}'
			--Units Authed 9
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{AD825FE6-3B57-4A3E-AD9F-C68AA5C7F65B}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{0c902f70-15ff-4e52-861d-6a45f942938d}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 10
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,10 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 10
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{D742DBDF-A12F-4C9E-8AAE-79A83A56FF6F}'
			--Units Authed 10
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{D3292133-A9AA-466E-9D2E-EF0ED0C7C53A}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{d9bb693d-2b06-4ae0-87ba-81931247434a}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 11
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,11 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 11
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{D6388B3C-0657-4605-9B29-5D50BBEECB38}'
			--Units Authed 11
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{0C9A747D-FFC2-4D52-8AD6-99822F87F363}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{cbe37cba-1674-4364-9217-8721003a90f1}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 12
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,12 as [CPTOrder]
		
			FROM CaseTrakker.dbo.ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.ct_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 12
			LEFT JOIN CaseTrakker.dbo.ct_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{0FA9C081-FB1B-4520-A695-1FBF43D40A39}'
			--Units Authed 12
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{F5CE69A0-E005-46A9-890F-15A05326ACD7}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.ct_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{b312ff0b-b5b4-4f47-b1bb-2a2865a4ecd0}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		UNION 
		--Prior AUth - Archive - CPT Codes
		--Prior Auth - CPT codes
		/***********************************************************************************************/	
			--Primary CPT
			SELECT
				ct_note.ct_id
				,primary_cpt.pak_value as CPT
				,primary_units_requested.pak_value as UnitsReq
				,primary_units_authorized.pak_value as UnitsAuth
				,1 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--Primary CPT
			LEFT JOIN CaseTrakker.dbo.cta_pstor primary_cpt WITH (NOLOCK)
				 ON primary_cpt.source_id = ct_note.ct_id
				 AND primary_cpt.ptype_id = '{830706CB-2320-4863-95DA-3E66C5038EFE}'
			--Primary Units Authorized  
			LEFT JOIN CaseTrakker.dbo.cta_pstor primary_units_authorized WITH (NOLOCK)
				 ON primary_units_authorized.source_id = ct_note.ct_id
				 AND primary_units_authorized.ptype_id = '{F2D33ADE-0630-498A-8A0E-E989FF0D281B}'
			--Primary Units Requested  
			LEFT JOIN CaseTrakker.dbo.cta_pstor primary_units_requested WITH (NOLOCK)
				 ON primary_units_requested.source_id = ct_note.ct_id
				 AND primary_units_requested.ptype_id = '{960F6055-7F44-46D3-883F-8F4BA192323E}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				--always bring in a value for the primary cpt even if blank (need to have a record in the bridge table even if no diag is present)
		/***********************************************************************************************/
			UNION 
			--CPT 2
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,2 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 2
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{8A859120-3F97-43A8-A743-52696C65D929}'
			--Units Authed 2
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{31CF7ECB-9E0F-4CCE-9C44-A9A1B5B274AB}'
			--Units Requested 2
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{d4121b83-f5ec-4ac2-a8ee-900d6eccddb1}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 3
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,3 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 3
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{61E1E371-1133-4A70-A317-69A07EEE50E1}'
			--Units Authed 3
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{6327424C-2DDB-449C-8AE5-45410E311F8D}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{2fc1f7a4-725d-414a-b6e8-43d8fa1bdf6c}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 4
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,4 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 4
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{093CF4B6-30B8-4F63-9D63-824DD484CFFF}'
			--Units Authed 4
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{D6D63955-107D-4ED4-8C7F-798274ECE6BC}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{6a5d4ae1-ba57-4b84-a587-3701bc446d12}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
			/***********************************************************************************************/
			UNION
			--CPT 5
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,5 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 5
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{5F942DA5-6480-4F14-B8A8-94DAE505B346}'
			--Units Authed 5
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{46EDF126-5186-433F-BE80-496886CD84AE}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{0f041e2e-4475-4b02-889c-ac86fa947874}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 6
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,6 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 6
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{20A19DA9-2FA2-40E8-8F44-5502D86EB920}'
			--Units Authed 6
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{C0D426F1-CE5A-47D8-A3BB-0A8347D718D7}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{10623faa-1edf-438b-9c22-e3ca0a74f399}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 7
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,7 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 7
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{D2CDFEB9-7F58-4BB1-9AE1-F34776A8E246}'
			--Units Authed 7
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{F8FED8D1-9832-4B87-BF5C-F9C4ABF356B2}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{e61726b9-9427-45ab-83bf-045851ad88fd}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 8
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,8 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 8
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{F954A301-A746-4E3F-AB1F-FA63AF25D4CD}'
			--Units Authed 8
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{F180A4E0-C115-4F95-86FF-88A731B68663}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{51c0fb70-2ce2-4297-836d-ec756c2d13b8}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 9
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,9 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 9
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{75DDE1CD-A1CD-42D0-B752-12834ED3030D}'
			--Units Authed 9
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{AD825FE6-3B57-4A3E-AD9F-C68AA5C7F65B}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{0c902f70-15ff-4e52-861d-6a45f942938d}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 10
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,10 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 10
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{D742DBDF-A12F-4C9E-8AAE-79A83A56FF6F}'
			--Units Authed 10
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{D3292133-A9AA-466E-9D2E-EF0ED0C7C53A}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{d9bb693d-2b06-4ae0-87ba-81931247434a}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 11
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,11 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 11
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{D6388B3C-0657-4605-9B29-5D50BBEECB38}'
			--Units Authed 11
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{0C9A747D-FFC2-4D52-8AD6-99822F87F363}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{cbe37cba-1674-4364-9217-8721003a90f1}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		/***********************************************************************************************/
			UNION
			--CPT 12
			SELECT
				ct_note.ct_id
				,cpt.pak_value as CPT
				,units_requested.pak_value as UnitsReq
				,units_authorized.pak_value as UnitsAuth
				,12 as [CPTOrder]
		
			FROM CaseTrakker.dbo.cta_note ct_note
			--PA Number
			LEFT JOIN CaseTrakker.dbo.cta_pstor pa_number
				ON pa_number.source_id = ct_note.ct_id
				AND pa_number.ptype_id = '{71BAF69C-A784-4C22-876B-B13420CB69EF}'
			--CPT 12
			LEFT JOIN CaseTrakker.dbo.cta_pstor cpt WITH (NOLOCK)
				 ON cpt.source_id = ct_note.ct_id
				 AND cpt.ptype_id = '{0FA9C081-FB1B-4520-A695-1FBF43D40A39}'
			--Units Authed 12
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_authorized WITH (NOLOCK)
				 ON units_authorized.source_id = ct_note.ct_id
				 AND units_authorized.ptype_id = '{F5CE69A0-E005-46A9-890F-15A05326ACD7}'
			--Units Requested 
			LEFT JOIN CaseTrakker.dbo.cta_pstor units_requested WITH (NOLOCK)
				 ON units_requested.source_id = ct_note.ct_id
				 AND units_requested.ptype_id = '{b312ff0b-b5b4-4f47-b1bb-2a2865a4ecd0}'
		 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
				and isnull(cpt.pak_value,'') <> ''
		) cpt
		where
			cpt.ct_id = PA_CPT_GROUP_DIM.PRIOR_AUTH_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS
			and cpt.CPTOrder = PA_CPT_BRIDGE.CPT_POSITION 
	)
	OPTION (USE HINT ('FORCE_DEFAULT_CARDINALITY_ESTIMATION'))

/********************************************************************************************************************/

--Find Records to Remove from PA_CPT_GROUP_DIM (store and delete after PRIOR_AUTH_FACT records are deleted - FK constraint), remove from bridge as well
select PA_CPT_GROUP_DIM.PA_CPT_GROUP_KEY
INTO #PA_CPT_GROUP_DIM_DELETE
from HPXR.dbo.PA_CPT_GROUP_DIM
	join HPXR.dbo.PRIOR_AUTH_FACT
		on PA_CPT_GROUP_DIM.PRIOR_AUTH_SRCKEY = PRIOR_AUTH_FACT.PRIOR_AUTH_SRCKEY
	join HPXR.dbo.UM_SOURCE_DIM
		on PRIOR_AUTH_FACT.UM_SOURCE_KEY = UM_SOURCE_DIM.UM_SOURCE_KEY
where 
	UM_SOURCE_DIM.SOURCE_CD in
	(
		'CT_PRIOR_AUTH'
		,'CT_PRIOR_AUTH_AIM'
	)
	and 
	PRIOR_AUTH_FACT.PRIOR_AUTH_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS not in
	(
			--Prior Auth
			SELECT 
				ct_note.ct_id
			FROM CaseTrakker.dbo.ct_note 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
			UNION ALL
			--Prior Auth - Archive
			SELECT 
				ct_note.ct_id
			FROM CaseTrakker.dbo.cta_note ct_note 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
	)

/********************************************************************************************************************/

--Find Records to Remove from PA_DIAG_GROUP_DIM (store and delete after PRIOR_AUTH_FACT records are deleted - FK constraint), remove from bridge as well
select PA_DIAG_GROUP_DIM.PA_DIAG_GROUP_KEY
INTO #PA_DIAG_GROUP_DIM_DELETE
from HPXR.dbo.PA_DIAG_GROUP_DIM
	join HPXR.dbo.PRIOR_AUTH_FACT
		on PA_DIAG_GROUP_DIM.PRIOR_AUTH_SRCKEY = PRIOR_AUTH_FACT.PRIOR_AUTH_SRCKEY
	join HPXR.dbo.UM_SOURCE_DIM
		on PRIOR_AUTH_FACT.UM_SOURCE_KEY = UM_SOURCE_DIM.UM_SOURCE_KEY
where 
	UM_SOURCE_DIM.SOURCE_CD in
	(
		'CT_PRIOR_AUTH'
		,'CT_PRIOR_AUTH_AIM'
	)
	and 
	PRIOR_AUTH_FACT.PRIOR_AUTH_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS not in
	(
			--Prior Auth
			SELECT 
				ct_note.ct_id
			FROM CaseTrakker.dbo.ct_note 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
			UNION ALL
			--Prior Auth - Archive
			SELECT 
				ct_note.ct_id
			FROM CaseTrakker.dbo.cta_note ct_note
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
	)


/********************************************************************************************************************/

--Remove from PRIOR_AUTH_FACT
DELETE HPXR.dbo.PRIOR_AUTH_FACT
from HPXR.dbo.PRIOR_AUTH_FACT
	join HPXR.dbo.UM_SOURCE_DIM
		on PRIOR_AUTH_FACT.UM_SOURCE_KEY = UM_SOURCE_DIM.UM_SOURCE_KEY
where 
	UM_SOURCE_DIM.SOURCE_CD in
	(
		'CT_PRIOR_AUTH'
		,'CT_PRIOR_AUTH_AIM'
	)
	and 
	PRIOR_AUTH_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS not in
	(
			--Prior Auth 
			SELECT 
				ct_note.ct_id
			FROM CaseTrakker.dbo.ct_note 
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
			UNION ALL
			--Prior Auth - Archive
			SELECT 
				ct_note.ct_id
			FROM CaseTrakker.dbo.cta_note ct_note
			WHERE
				ct_note.ntype_id IN
				( 
					'{65A12A53-A841-4FF0-9949-628822F33288}'	--Non Radiology (medical, pharmacy, etc)	
					,'{DC3F9355-8885-4FE0-8CB8-BA31F3F707FF}'	--Radiology (AIM)
				)
	)
/********************************************************************************************************************/
--Remove from PA_CPT_BRIDGE
delete HPXR.dbo.PA_CPT_BRIDGE
where PA_CPT_BRIDGE.PA_CPT_GROUP_KEY in
(
	select DEL.PA_CPT_GROUP_KEY
	from #PA_CPT_GROUP_DIM_DELETE DEL
)
/********************************************************************************************************************/
--Remove from PA_CPT_GROUP_DIM
delete HPXR.dbo.PA_CPT_GROUP_DIM
where PA_CPT_GROUP_DIM.PA_CPT_GROUP_KEY in
(
	select DEL.PA_CPT_GROUP_KEY
	from #PA_CPT_GROUP_DIM_DELETE DEL
)
/********************************************************************************************************************/
--Remove from PA_DIAG_BRIDGE
delete HPXR.dbo.PA_DIAG_BRIDGE
where PA_DIAG_BRIDGE.PA_DIAG_GROUP_KEY in
(
	select DEL.PA_DIAG_GROUP_KEY
	from #PA_DIAG_GROUP_DIM_DELETE DEL
)
/********************************************************************************************************************/
--Remove from PA_DIAG_GROUP_DIM
delete HPXR.dbo.PA_DIAG_GROUP_DIM
where PA_DIAG_GROUP_DIM.PA_DIAG_GROUP_KEY in
(
	select DEL.PA_DIAG_GROUP_KEY
	from #PA_DIAG_GROUP_DIM_DELETE DEL
)
/********************************************************************************************************************/

drop table #PA_CPT_GROUP_DIM_DELETE
drop table #PA_DIAG_GROUP_DIM_DELETE

/********************************************************************************************************************/

END

GO


