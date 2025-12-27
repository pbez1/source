
IF OBJECT_ID('dbo.PR_POPULATE_ZZ_MEPE_ACTION') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_ZZ_MEPE_ACTION
    IF OBJECT_ID('dbo.PR_POPULATE_ZZ_MEPE_ACTION') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_ZZ_MEPE_ACTION >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_ZZ_MEPE_ACTION >>>'
END
go

CREATE PROCEDURE dbo.PR_POPULATE_ZZ_MEPE_ACTION

AS 

-- ************************************************************************
-- Procedure Name:  PR_POPULATE_ZZ_MEPE_ACTION					
-- Creation Date: 12/19/2012							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: Drop and Rebuild working stage table of MEPE Insert, Update and Orphan records
-- 									
-- Dependencies: <list any programming dependencies - tables, etc.>	
--									
-- Input Parameters: <list any input parameters>			
--									
-- Output Parameters: <list any output parameters>			
--									
-- Return Status: <list any return codes>				
--									
-- Usage: <a sample usage statement>					
--									
-- Local Variables/Tables: <list all local variables/tables used>	
--									
-- Called By: <what this is called by>					
--									
-- Calls: <anything this script calls>					
--									
-- Data Modifications: <any modifications to tables>			
--									
-- Last Development/Refinement Edit: 12/19/2012					
--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	12/19/2012	Jody Pilsworth	Created
--
-- ************************************************************************

-- Testing: EXEC PR_POPULATE_ZZ_MEPE_ACTION
-- Select count(*) From stage.ZZ_MEPE_ACTION
-- Select * From stage.ZZ_MEPE_ACTION

-- Checking for Existence of stage working Table
IF OBJECT_ID(N'stage.ZZ_MEPE_ACTION', N'U') IS NOT NULL 
TRUNCATE TABLE stage.ZZ_MEPE_ACTION

Declare @ACTION_DT datetime
Set @ACTION_DT = GetDate()

-- Populating Facets MEPE records to process through to the Stage target
Insert Into stage.ZZ_MEPE_ACTION
(
	F_MEME_CK
	,F_CSPD_CAT
	,F_MEPE_EFF_DT
	,F_MEPE_TERM_DT
	,F_MEPE_CREATE_DTM
	,F_CSCS_ID
	,F_GRGR_CK
	,F_SGSG_CK
	,F_CSPI_ID
	,F_PDPD_ID
	,F_MEPE_ELIG_IND
	,F_EXCD_ID
	,F_MEPE_MCTR_RSN
	,F_MEPE_SYS_INEL_CD
	,F_MEPE_FI
	,F_MEPE_ELIG_OVR_IND
	,F_MEPE_HAS_MEDX_IND
	,F_MEPE_HAS_WARN_CD
	,F_MEPE_PRCS_STS
	,F_MEPE_SOURCE
	,F_MEPE_PLAN_ENTRY_DT
	,F_MEPE_LOCK_TOKEN
	,H_MEME_CK
	,H_CSPD_CAT
	,H_MEPE_EFF_DT
	,H_MEPE_CREATE_DTM
	,H_ACTION_CD
	,H_ACTION_DT
)
Select 
	-- Facets MEPE
	F.MEME_CK AS F_MEME_CK
	,F.CSPD_CAT AS F_CSPD_CAT
	,F.MEPE_EFF_DT AS F_MEPE_EFF_DT
	,F.MEPE_TERM_DT AS F_MEPE_TERM_DT
	,F.MEPE_CREATE_DTM AS F_MEPE_CREATE_DTM
	,F.CSCS_ID AS F_CSCS_ID
	,F.GRGR_CK AS F_GRGR_CK
	,F.SGSG_CK AS F_SGSG_CK
	,F.CSPI_ID AS F_CSPI_ID
	,F.PDPD_ID AS F_PDPD_ID
	,F.MEPE_ELIG_IND AS F_MEPE_ELIG_IND
	,F.EXCD_ID AS F_EXCD_ID
	,F.MEPE_MCTR_RSN AS F_MEPE_MCTR_RSN
	,F.MEPE_SYS_INEL_CD AS F_MEPE_SYS_INEL_CD
	,F.MEPE_FI AS F_MEPE_FI
	,F.MEPE_ELIG_OVR_IND AS F_MEPE_ELIG_OVR_IND
	,F.MEPE_HAS_MEDX_IND AS F_MEPE_HAS_MEDX_IND
	,F.MEPE_HAS_WARN_CD AS F_MEPE_HAS_WARN_CD
	,F.MEPE_PRCS_STS AS F_MEPE_PRCS_STS
	,F.MEPE_SOURCE AS F_MEPE_SOURCE
	,F.MEPE_PLAN_ENTRY_DT AS F_MEPE_PLAN_ENTRY_DT
	,F.MEPE_LOCK_TOKEN AS F_MEPE_LOCK_TOKEN
	-- Stage MEPE
	,H.MEME_CK AS H_MEME_CK
	,H.CSPD_CAT AS H_CSPD_CAT
	,H.MEPE_EFF_DT AS H_MEPE_EFF_DT
	,H.MEPE_CREATE_DTM AS H_MEPE_CREATE_DTM
	--,HASHBYTES('MD5',
	--			(
	--					F.MEME_CK
	--					+ F.CSPD_CAT
	--					+ F.MEPE_EFF_DT
	--					+ F.MEPE_TERM_DT
	--					+ F.MEPE_CREATE_DTM
	--					+ F.CSCS_ID
	--					+ F.GRGR_CK
	--					+ F.SGSG_CK
	--					+ F.CSPI_ID
	--					+ F.PDPD_ID
	--					+ F.MEPE_ELIG_IND
	--					+ F.EXCD_ID
	--					+ F.MEPE_MCTR_RSN
	--					+ F.MEPE_SYS_INEL_CD
	--					+ F.MEPE_FI
	--					+ F.MEPE_ELIG_OVR_IND
	--					+ F.MEPE_HAS_MEDX_IND
	--					+ F.MEPE_HAS_WARN_CD
	--					+ F.MEPE_PRCS_STS
	--					+ F.MEPE_SOURCE
	--					+ F.MEPE_PLAN_ENTRY_DT
	--					+ F.MEPE_LOCK_TOKEN
	--			)
	--		  ) AS H_MEPE_HASH_KEY
	,CASE
		WHEN H.MEME_CK IS NULL THEN 'INSERT'
		WHEN F.MEME_CK IS NULL THEN 'ORPHAN'
		WHEN --F.MEPE_CREATE_DTM <> H.MEPE_CREATE_DTM THEN 'UPDATE'	
			(													
			  (
				H.MEME_CK = F.MEME_CK
				AND H.CSPD_CAT = F.CSPD_CAT 
				AND H.MEPE_EFF_DT = F.MEPE_EFF_DT 
			  )
			  AND
			  (
				F.MEPE_CREATE_DTM <> H.MEPE_CREATE_DTM			
				OR F.MEPE_TERM_DT <> H.MEPE_TERM_DT
				OR F.MEPE_CREATE_DTM <> H.MEPE_CREATE_DTM
				OR F.CSCS_ID <> H.CSCS_ID
				OR F.GRGR_CK <> H.GRGR_CK
				OR F.SGSG_CK <> H.SGSG_CK
				OR F.CSPI_ID <> H.CSPI_ID
				OR F.PDPD_ID <> H.PDPD_ID
				OR F.MEPE_ELIG_IND <> H.MEPE_ELIG_IND
				OR F.EXCD_ID <> H.EXCD_ID
				OR F.MEPE_MCTR_RSN <> H.MEPE_MCTR_RSN
				OR F.MEPE_SYS_INEL_CD <> H.MEPE_SYS_INEL_CD
				OR F.MEPE_FI <> H.MEPE_FI
				OR F.MEPE_ELIG_OVR_IND <> H.MEPE_ELIG_OVR_IND
				OR F.MEPE_HAS_MEDX_IND <> H.MEPE_HAS_MEDX_IND
				OR F.MEPE_HAS_WARN_CD <> H.MEPE_HAS_WARN_CD
				OR F.MEPE_PRCS_STS <> H.MEPE_PRCS_STS
				OR F.MEPE_SOURCE <> H.MEPE_SOURCE
				OR F.MEPE_PLAN_ENTRY_DT <> H.MEPE_PLAN_ENTRY_DT
			  )
			)
			THEN 'UPDATE'
		ELSE 'UNKNOWN'
	 END AS H_ACTION_CD
	,@ACTION_DT AS H_ACTION_DT
From 
	stage.CMC_MEPE_PRCS_ELIG AS H
		Full Outer Join FACETS.dbo.CMC_MEPE_PRCS_ELIG AS F
			ON H.MEME_CK = F.MEME_CK
				AND H.CSPD_CAT = F.CSPD_CAT 
				AND H.MEPE_EFF_DT = F.MEPE_EFF_DT 
Where
	H.MEME_CK IS NULL										-- Inserts
	OR (F.MEME_CK IS NULL AND H.FACETS_DELETE_IND = 'N')	-- Orphans/Deletes
	OR 
		(													-- Updates
		  (
			H.MEME_CK = F.MEME_CK
			AND H.CSPD_CAT = F.CSPD_CAT 
			AND H.MEPE_EFF_DT = F.MEPE_EFF_DT 
		  )
		  AND
		  (
			F.MEPE_CREATE_DTM <> H.MEPE_CREATE_DTM			
			OR F.MEPE_TERM_DT <> H.MEPE_TERM_DT
			OR F.MEPE_CREATE_DTM <> H.MEPE_CREATE_DTM
			OR F.CSCS_ID <> H.CSCS_ID
			OR F.GRGR_CK <> H.GRGR_CK
			OR F.SGSG_CK <> H.SGSG_CK
			OR F.CSPI_ID <> H.CSPI_ID
			OR F.PDPD_ID <> H.PDPD_ID
			OR F.MEPE_ELIG_IND <> H.MEPE_ELIG_IND
			OR F.EXCD_ID <> H.EXCD_ID
			OR F.MEPE_MCTR_RSN <> H.MEPE_MCTR_RSN
			OR F.MEPE_SYS_INEL_CD <> H.MEPE_SYS_INEL_CD
			OR F.MEPE_FI <> H.MEPE_FI
			OR F.MEPE_ELIG_OVR_IND <> H.MEPE_ELIG_OVR_IND
			OR F.MEPE_HAS_MEDX_IND <> H.MEPE_HAS_MEDX_IND
			OR F.MEPE_HAS_WARN_CD <> H.MEPE_HAS_WARN_CD
			OR F.MEPE_PRCS_STS <> H.MEPE_PRCS_STS
			OR F.MEPE_SOURCE <> H.MEPE_SOURCE
			OR F.MEPE_PLAN_ENTRY_DT <> H.MEPE_PLAN_ENTRY_DT
		  )
		)
GO

IF OBJECT_ID('dbo.PR_POPULATE_ZZ_MEPE_ACTION') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_ZZ_MEPE_ACTION >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_ZZ_MEPE_ACTION >>>'
GO
