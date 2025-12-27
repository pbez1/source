USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[PR_DELETE_ORPHANED_DCO_CLAIMS]    Script Date: 2/5/2018 9:29:07 AM ******/
DROP PROCEDURE [dbo].[PR_DELETE_ORPHANED_DCO_CLAIMS]
GO

/****** Object:  StoredProcedure [dbo].[PR_DELETE_ORPHANED_DCO_CLAIMS]    Script Date: 2/5/2018 9:29:07 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[PR_DELETE_ORPHANED_DCO_CLAIMS]
--exec PR_DELETE_ORPHANED_DCO_CLAIMS
AS 

-- ************************************************************************
-- Procedure Name: PR_DELETE_ORPHANED_DCO_CLAIMS						
-- Creation Date: 2018-01-29						
-- Copyright: PacificSource					
-- Written by: James Hanson			
--									
-- Purpose: Some DCO claims end up being removed from the PHTEch system. These are claims that are going to be reprocessed. They only provide us completed claims so when the claim is reopened it is not longer in the PSCSExtract database they give us. 
--			Once reprocessed the claim will show back up. Also, note that this is not the normal process for reprocessing claims. Usually they create void records to cancel out the original then create a new claim to process the adjustment. 
--			In this case these claims are just reopened and reprocessed. They are special cases where the DCO has directed them to do this and should only be for claims originally denied.
--			We are going to delete these claims to ensure our Unit Tests will be able to work (otherwise we get mismatched counts).
-- 										
--									
-- Change Log:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
-- 2018-01-29	James Hanson	Initial creation of sproc
-- 2018-02-03	James Hanson	Taking subquery out of main delete query and into a temp table. The delete statement should only take a few seconds but it was stalling and not finishing.
-- 2018-02-05	James Hanson	I found some "reversal" claims that are also being removed from PSCS. Adding in logic to remove those from CLAIM_FACT as well.
--
-- ************************************************************************
-- For Testing:
-- EXEC dbo.PR_DELETE_ORPHANED_DCO_CLAIMS 

-- Declare and initialize a variable to hold @@ERROR.
	DECLARE @ErrorSave int
	SET @ErrorSave = 0

	select distinct cf.CLAIM_ID   as CLAIM_ID
	into #claimsToDelete
	from CLAIM_FACT cf  
		join CLAIM_DIM cd	
			on cf.CLAIM_KEY = cd.CLAIM_KEY 
	where 
		cd.SOURCE_GRP = 'PHTech PSCS DCO' 
	EXCEPT
	SELECT distinct claim.claim_number COLLATE SQL_Latin1_General_CP1_CI_AS   + case when claim_procedure_status.claim_procedure_status_ud COLLATE SQL_Latin1_General_CP1_CI_AS   = 'VOIDED' then 'R' else '' end as claim_number 
	FROM  PSCSExtract.DBO.claim claim 
		LEFT JOIN PSCSExtract.DBO.claim_procedure claim_procedure 
			ON claim_procedure.claim_id = claim.claim_id 
		left join PSCSExtract.dbo.claim_procedure_status
			on claim_procedure.claim_procedure_status_id = claim_procedure_status.claim_procedure_status_id
	WHERE 
		claim.claim_type_ud = 'D'	
		and	claim_procedure.from_service_date >= '1/1/2013'	
		and 
		(
			claim.claim_submitter_ud in ('MB000736-ADV','MB000736-ODS','MB000741-ADV','MB000741-ODS','MB000741-WD') 
			OR claim.carrier_ud LIKE '%CDC'
		) 
		and claim_procedure.check_date is not null 
		and claim.claim_submitter_file_ud <> '32DCF6F0-67AE-0132-1772-005056A85295'

	--remove orphaned claims
	delete CLAIM_FACT
	from CLAIM_FACT cf 
		join CLAIM_DIM cd	
			on cf.CLAIM_KEY = cd.CLAIM_KEY 
	where 
		cd.SOURCE_GRP = 'PHTech PSCS DCO' 
		--and cf.CLAIM_ID not like '%R'
		and
		cf.CLAIM_ID in
		(
			select CLAIM_ID COLLATE SQL_Latin1_General_CP1_CI_AS  
			from #claimsToDelete
		)

	drop table #claimsToDelete
	
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
/************************************************************************************************/
	--return value (success or failure)
	IF @ErrorSave > 0
		BEGIN 
			RETURN 1		-- Error detected in procedure
		END
	ELSE
		BEGIN
			RETURN 0		-- No Error detected in procedure
		END
/************************************************************************************************/

GO


