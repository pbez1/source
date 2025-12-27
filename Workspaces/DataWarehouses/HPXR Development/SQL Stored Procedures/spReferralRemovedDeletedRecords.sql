USE [HPXR]
GO

DROP PROCEDURE [dbo].[spReferralRemovedDeletedRecords]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-10-10
-- Description:	Removes Referral Records Removed from CaseTrakker but are still in HPXR
-- Change Log
-- Date			User			Description of Change
-- 2016-10-11	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.[spReferralRemovedDeletedRecords]
	
*/
CREATE PROCEDURE [dbo].[spReferralRemovedDeletedRecords]
as
BEGIN
--find records in HPXR but not in CaseTrakker and delete them from the system

/********************************************************************************************************************/
--Remove from REF_DIAG_BRIDGE (based on dx position)
delete REF_DIAG_BRIDGE
from HPXR.dbo.REF_DIAG_BRIDGE
	join HPXR.dbo.REF_DIAG_GROUP_DIM
		on REF_DIAG_BRIDGE.REF_DIAG_GROUP_KEY = REF_DIAG_GROUP_DIM.REF_DIAG_GROUP_KEY
	join HPXR.dbo.REFERRAL_FACT
		on REF_DIAG_GROUP_DIM.REF_DIAG_GROUP_KEY = REFERRAL_FACT.REF_DIAG_GROUP_KEY
	join HPXR.dbo.UM_SOURCE_DIM
		on REFERRAL_FACT.UM_SOURCE_KEY = UM_SOURCE_DIM.UM_SOURCE_KEY
where 
	UM_SOURCE_DIM.SOURCE_CD in
	(
		'CT_REFERRAL'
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
						SELECT
							referral.ct_id
							,primDiag.pak_value as DiagCd
							,icdVersion.pak_value as ICDVers
							,1 as [DxOrder]
		
						FROM CaseTrakker.dbo.e_unified_note referral
						--Referral Number
						LEFT OUTER JOIN CaseTrakker.dbo.e_unified_pstor referral_number 
							ON referral_number.source_id = referral.ct_id
							AND referral_number.ptype_id = '{C3C3E93B-D57D-4785-85E5-D98B0ED55861}'
						--Primary Diagnosis
						LEFT JOIN CaseTrakker.dbo.e_unified_pstor primDiag
							ON primDiag.source_id = referral.ct_id
							AND primDiag.ptype_id = '{0f53d9b0-5294-4d49-944e-3aa452a0743d}'
						--Secondary Diagnosis
						LEFT JOIN CaseTrakker.dbo.e_unified_pstor secDiags 
							ON secDiags.source_id = referral.ct_id
							AND secDiags.ptype_id = '{23F91159-E67E-4F97-A473-4C6BD499C04D}'
						--ICD Version
						LEFT JOIN CaseTrakker.dbo.e_unified_pstor icdVersion 
							ON icdVersion.source_id = referral.ct_id
							  AND icdVersion.ptype_id = '{24a68b69-b481-494a-96ad-a778f8a970a3}'
						WHERE
							referral.ntype_id = '{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}'
							--always bring in a value for the primary diag even if blank (need to have a record in the bridge table even if no diag is present)

						UNION ALL
	
						SELECT
							referral.ct_id
							,secDiags.pak_value as DiagCd
							,icdVersion.pak_value as ICDVers
							,9 as [DxOrder]
						FROM CaseTrakker.dbo.e_unified_note referral
						--Referral Number
						LEFT OUTER JOIN CaseTrakker.dbo.e_unified_pstor referral_number
							ON referral_number.source_id = referral.ct_id
							AND referral_number.ptype_id = '{C3C3E93B-D57D-4785-85E5-D98B0ED55861}'
						--Primary Diagnosis
						LEFT JOIN CaseTrakker.dbo.e_unified_pstor primDiag
							ON primDiag.source_id = referral.ct_id
							AND primDiag.ptype_id = '{0f53d9b0-5294-4d49-944e-3aa452a0743d}'
						--Secondary Diagnosis
						LEFT JOIN CaseTrakker.dbo.e_unified_pstor secDiags 
							ON secDiags.source_id = referral.ct_id
							AND secDiags.ptype_id = '{23F91159-E67E-4F97-A473-4C6BD499C04D}'
						--ICD Version
						LEFT JOIN CaseTrakker.dbo.e_unified_pstor icdVersion 
							ON icdVersion.source_id = referral.ct_id
							  AND icdVersion.ptype_id = '{24a68b69-b481-494a-96ad-a778f8a970a3}'
						WHERE
							referral.ntype_id = '{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}'
							and 
							isnull(secDiags.pak_value,'') <> ''	--no blank or null diags
					) foo
			) diags
		where
			diags.ct_id = REF_DIAG_GROUP_DIM.REFERRAL_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS
			and diags.DIAG_POSITION = REF_DIAG_BRIDGE.DIAG_POSITION 
	)
	OPTION (USE HINT ('FORCE_DEFAULT_CARDINALITY_ESTIMATION'))


/********************************************************************************************************************/

--Find Records to Remove from REF_DIAG_GROUP_DIM (store and delete after REFERRAL_FACT records are deleted - FK constraint), remove from bridge as well
select REF_DIAG_GROUP_DIM.REF_DIAG_GROUP_KEY
INTO #REF_DIAG_GROUP_DIM_DELETE
from HPXR.dbo.REF_DIAG_GROUP_DIM
	join HPXR.dbo.REFERRAL_FACT
		on REF_DIAG_GROUP_DIM.REFERRAL_SRCKEY = REFERRAL_FACT.REFERRAL_SRCKEY
	join HPXR.dbo.UM_SOURCE_DIM
		on REFERRAL_FACT.UM_SOURCE_KEY = UM_SOURCE_DIM.UM_SOURCE_KEY
where 
	UM_SOURCE_DIM.SOURCE_CD in
	(
		'CT_REFERRAL'
	)
	and 
	REFERRAL_FACT.REFERRAL_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS not in
	(
		--Referral
		SELECT 
			ct_note.ct_id
		FROM CaseTrakker.dbo.e_unified_note  ct_note
		WHERE
			ct_note.ntype_id IN
			( 
				'{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}'	--Referral
			)
			
	)


/********************************************************************************************************************/
--temp (for trying to track down where records that shouldn't be deleted are getting deleted)
INSERT INTO HPXR_STAGE.stage.TEMP_REFERRAL_DEL
select REFERRAL_FACT.REFERRAL_SRCKEY,getdate()
from HPXR.dbo.REFERRAL_FACT
	join HPXR.dbo.UM_SOURCE_DIM
		on REFERRAL_FACT.UM_SOURCE_KEY = UM_SOURCE_DIM.UM_SOURCE_KEY
where 
	UM_SOURCE_DIM.SOURCE_CD in
	(
		'CT_REFERRAL'
	)
	and 
	REFERRAL_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS not in
	(
		--Referral
		SELECT 
			ct_note.ct_id
		FROM CaseTrakker.dbo.e_unified_note  ct_note
		WHERE
			ct_note.ntype_id IN
			( 
				'{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}'	--Referral
			)
	)



--Remove from REFERRAL_FACT
DELETE HPXR.dbo.REFERRAL_FACT
from HPXR.dbo.REFERRAL_FACT
	join HPXR.dbo.UM_SOURCE_DIM
		on REFERRAL_FACT.UM_SOURCE_KEY = UM_SOURCE_DIM.UM_SOURCE_KEY
where 
	UM_SOURCE_DIM.SOURCE_CD in
	(
		'CT_REFERRAL'
	)
	and 
	REFERRAL_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS not in
	(
		--Referral
		SELECT 
			ct_note.ct_id
		FROM CaseTrakker.dbo.e_unified_note  ct_note
		WHERE
			ct_note.ntype_id IN
			( 
				'{AC3DBE01-EC5F-4E91-AF6B-E99B987C942C}'	--Referral
			)
	)
/********************************************************************************************************************/
--Remove from REF_DIAG_BRIDGE
delete HPXR.dbo.REF_DIAG_BRIDGE
where REF_DIAG_BRIDGE.REF_DIAG_GROUP_KEY in
(
	select DEL.REF_DIAG_GROUP_KEY
	from #REF_DIAG_GROUP_DIM_DELETE DEL
)
/********************************************************************************************************************/
--Remove from REF_DIAG_GROUP_DIM
delete HPXR.dbo.REF_DIAG_GROUP_DIM
where REF_DIAG_GROUP_DIM.REF_DIAG_GROUP_KEY in
(
	select DEL.REF_DIAG_GROUP_KEY
	from #REF_DIAG_GROUP_DIM_DELETE DEL
)
/********************************************************************************************************************/

drop table #REF_DIAG_GROUP_DIM_DELETE

/********************************************************************************************************************/

END

GO


