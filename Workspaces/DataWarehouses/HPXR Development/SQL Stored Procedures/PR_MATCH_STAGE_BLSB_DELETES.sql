--Testing: EXEC dbo.PR_MATCH_STAGE_BLSB_DELETES

IF OBJECT_ID('dbo.PR_MATCH_STAGE_BLSB_DELETES') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_MATCH_STAGE_BLSB_DELETES
    IF OBJECT_ID('dbo.PR_MATCH_STAGE_BLSB_DELETES') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_MATCH_STAGE_BLSB_DELETES >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_MATCH_STAGE_BLSB_DELETES >>>'
END
GO

CREATE PROCEDURE dbo.PR_MATCH_STAGE_BLSB_DELETES    

AS

/*
-- =====================================================================

-- Name:	PR_MATCH_STAGE_BLSB_DELETES.SQL
-- Auth:    Jody Pilsworth
-- Date:    05/05/2011
-- Desc:    Match up the Staging BLSB table deleted records with their counterparts
--          
-- Version: 1.0
--
-- Dependencies: HPXR.stage.CMC_BLSB_SB_DETAIL
--
-- Modifications:
-- Date			Ver		Name			Description
-- ---------------------------------------------------------------------
-- 05/05/2011	1.0		Jody Pilsworth	Initial creation
-- 08/02/2011	1.1		Jody Pilsworth	Added logic to only consider deleted records if they are associated with a BLCT invoice
-- 01/21/2014	1.2		Jody Pilsworth	Added From clause logic to #BLSB_DELETES for year end; only set to apply to invoices created after 2013-11-01 20:00:00.000
-- 01/22/2014	1.3		Jody Pilsworth	Removing From Clause Added on 1/21 per discussions with Pam, Charlene, and Rachael
-- =====================================================================
*/

BEGIN

    SET NOCOUNT ON
 
	-- Creating Temp BLSB Deleted Records
	Select Distinct
		BLSB.HPXR_LOAD_DT
		,BLSB.FACETS_DELETE_IND
		,BLSB.FACETS_DELETE_DT
		,BLSB.BLSB_INVOICE_DTM
		,BLSB.BLSB_PREM_SB
		,BLSB.BLSB_LVS_SB
		,BLSB.BLSB_PREM_DEP
		,BLSB.BLSB_LVS_DEP
		,BLSB.BLEI_CK
		,BLSB.BLBL_DUE_DT
		,BLSB.CSPI_ID
		,BLSB.PDPD_ID
		,BLSB.PDBL_ID
		,BLSB.BLSB_COV_DUE_DT
		,BLSB.BLSB_COV_FROM_DT
		,BLSB.BLSB_PREM_TYPE
		,BLSB.SBSB_CK
		,BLSB.MEME_CK
		,BLSB.BLSB_CREATE_DTM
		,BLSB.BLSB_COV_THRU_DT
		,BLSB.BLSB_DISP_CD
		,BLSB.BLSB_RESOLVE_IND
		,BLSB.CSCS_ID
		,BLSB.BLSB_HASH_KEY AS SRC_HASH_KEY
		--,BLCT.BLCT_INVOICE_DTM
		--,CONVERT(nvarchar(200),			--HASHBYTES('MD5',
		--	(CONVERT(varchar(10),BLEI_CK) 
		--	+ CONVERT(varchar(23),BLBL_DUE_DT,121) 
		--	+ CSPI_ID 
		--	+ PDPD_ID 
		--	+ PDBL_ID 
		--	+ CONVERT(varchar(23),BLSB_COV_DUE_DT,121)
		--	+ CONVERT(varchar(23),BLSB_COV_FROM_DT,121) 
		--	+ BLSB_PREM_TYPE 
		--	+ CONVERT(varchar(10),BLSB.SBSB_CK) 
		--	+ CONVERT(varchar(10),MEME_CK) 
		--	+ CONVERT(varchar(23),BLSB_CREATE_DTM,121)
		-- )) AS SRC_HASH_KEY
		,CONVERT(varchar(32),'') AS TGT_HASH_KEY
	Into
		#BLSB_DELETES
	From 
		stage.CMC_BLSB_SB_DETAIL AS BLSB
			Left Join FACETS.dbo.CMC_BLCT_COMP_TOTL AS BLCT
				ON BLSB.BLEI_CK = BLCT.BLEI_CK
					--AND BLSB.BLBL_DUE_DT = BLCT.BLBL_DUE_DT
					AND BLSB.CSPI_ID = BLCT.CSPI_ID
					AND BLSB.PDPD_ID = BLCT.PDPD_ID
					AND BLSB.PDBL_ID = BLCT.PDBL_ID
					--AND (
					--		BLSB.BLSB_INVOICE_DTM = BLCT.BLCT_INVOICE_DTM 
					--		OR 
					--		(ABS(DATEDIFF(DAY,BLSB.BLSB_INVOICE_DTM,BLCT.BLCT_INVOICE_DTM)) <= 2 AND BLSB.BLSB_CREATE_DTM >= '2013-11-01 20:00:00.000')
					--	)
					AND BLSB.BLSB_INVOICE_DTM = BLCT.BLCT_INVOICE_DTM
					AND BLCT.BLCT_SOURCE = 'S'
	Where
		BLSB.FACETS_DELETE_IND = 'Y'
		AND BLCT.BLCT_INVOICE_DTM IS NOT NULL

	-- Select * From #BLSB_DELETES


	-- Create First Pass Matches
	-- Drop Table #BLSB_DELETES_MATCH_1
	Select 
		--F.BLSB_INVOICE_DTM
		--,F.HPXR_LOAD_DT
		H.*
		--F.*
		,F.HPXR_LOAD_DT AS F_HPXR_LOAD_DT
		,F.BLSB_INVOICE_DTM AS F_BLSB_INVOICE_DTM
		,F.BLSB_PREM_SB AS F_BLSB_PREM_SB
		,F.BLSB_LVS_SB AS F_BLSB_LVS_SB
		,F.BLSB_PREM_DEP AS F_BLSB_PREM_DEP
		,F.BLSB_LVS_DEP AS F_BLSB_LVS_DEP
		,F.BLEI_CK AS F_BLEI_CK
		,F.BLBL_DUE_DT AS F_BLBL_DUE_DT
		,F.CSPI_ID AS F_CSPI_ID
		,F.PDPD_ID AS F_PDPD_ID
		,F.PDBL_ID AS F_PDBL_ID
		,F.BLSB_COV_DUE_DT AS F_BLSB_COV_DUE_DT
		,F.BLSB_COV_FROM_DT AS F_BLSB_COV_FROM_DT
		,F.BLSB_PREM_TYPE AS F_BLSB_PREM_TYPE
		,F.SBSB_CK AS F_SBSB_CK
		,F.MEME_CK AS F_MEME_CK
		,F.BLSB_CREATE_DTM AS F_BLSB_CREATE_DTM
		,F.BLSB_COV_THRU_DT AS F_BLSB_COV_THRU_DT
		,F.BLSB_DISP_CD AS F_BLSB_DISP_CD
		,F.BLSB_RESOLVE_IND AS F_BLSB_RESOLVE_IND
		,F.CSCS_ID AS F_CSCS_ID
		,F.BLSB_HASH_KEY AS F_TGT_HASH_KEY
		--,CONVERT(nvarchar(200),			--HASHBYTES('MD5',
		--	(CONVERT(varchar(10),F.BLEI_CK) 
		--	+ CONVERT(varchar(23),F.BLBL_DUE_DT,121) 
		--	+ F.CSPI_ID 
		--	+ F.PDPD_ID 
		--	+ F.PDBL_ID 
		--	+ CONVERT(varchar(23),F.BLSB_COV_DUE_DT,121)
		--	+ CONVERT(varchar(23),F.BLSB_COV_FROM_DT,121) 
		--	+ F.BLSB_PREM_TYPE 
		--	+ CONVERT(varchar(10),F.SBSB_CK) 
		--	+ CONVERT(varchar(10),F.MEME_CK) 
		--	+ CONVERT(varchar(23),F.BLSB_CREATE_DTM,121)
		-- )) AS F_TGT_HASH_KEY
	Into #BLSB_DELETES_MATCH_1
	From 
		#BLSB_DELETES AS H
		Left Join stage.CMC_BLSB_SB_DETAIL AS F
			ON H.BLEI_CK = F.BLEI_CK
				--AND H.BLBL_DUE_DT = F.BLBL_DUE_DT 
				AND H.CSPI_ID = F.CSPI_ID 
				AND H.PDPD_ID = F.PDPD_ID 
				AND H.PDBL_ID = F.PDBL_ID 
				AND H.BLSB_COV_DUE_DT = F.BLSB_COV_DUE_DT 
				AND H.BLSB_COV_FROM_DT = F.BLSB_COV_FROM_DT 
				AND H.BLSB_PREM_TYPE = F.BLSB_PREM_TYPE 
				AND H.SBSB_CK = F.SBSB_CK 
				AND H.MEME_CK = F.MEME_CK 
				--AND H.BLSB_CREATE_DTM = F.BLSB_CREATE_DTM 
				AND F.FACETS_DELETE_IND = 'N'
				AND F.BLSB_CREATE_DTM > H.BLSB_CREATE_DTM
				AND F.BLSB_INVOICE_DTM > H.BLSB_INVOICE_DTM
				AND F.HPXR_LOAD_DT > H.HPXR_LOAD_DT
				AND F.BLSB_COV_THRU_DT = H.BLSB_COV_THRU_DT
				AND F.BLSB_PREM_SB = H.BLSB_PREM_SB
				AND F.BLSB_LVS_SB = H.BLSB_LVS_SB
				AND F.BLSB_PREM_DEP = H.BLSB_PREM_DEP
				AND F.BLSB_LVS_DEP = H.BLSB_LVS_DEP
				AND F.CSCS_ID = H.CSCS_ID
				--AND F.BLSB_DISP_CD = 'M'
				--AND F.BLSB_RESOLVE_IND = 'R'

	-- Select * From #BLSB_DELETES_MATCH_1

	-- Perform 1st Pass Match Update
	Update #BLSB_DELETES
	Set TGT_HASH_KEY = M1.F_TGT_HASH_KEY
	From 
		#BLSB_DELETES AS D
		  Inner Join #BLSB_DELETES_MATCH_1 AS M1
			ON D.SRC_HASH_KEY = M1.SRC_HASH_KEY


	-- Perform 2nd Pass Match Update
	Update #BLSB_DELETES
	Set TGT_HASH_KEY = M2.TGT_HASH_KEY
	From 
		#BLSB_DELETES AS D
		  Inner Join
			(
				Select 
					H.SRC_HASH_KEY
					,F.BLSB_HASH_KEY AS TGT_HASH_KEY
					--,CONVERT(nvarchar(200),				--HASHBYTES('MD5',
					--	(CONVERT(varchar(10),F.BLEI_CK) 
					--	+ CONVERT(varchar(23),F.BLBL_DUE_DT,121) 
					--	+ F.CSPI_ID 
					--	+ F.PDPD_ID 
					--	+ F.PDBL_ID 
					--	+ CONVERT(varchar(23),F.BLSB_COV_DUE_DT,121)
					--	+ CONVERT(varchar(23),F.BLSB_COV_FROM_DT,121) 
					--	+ F.BLSB_PREM_TYPE 
					--	+ CONVERT(varchar(10),F.SBSB_CK) 
					--	+ CONVERT(varchar(10),F.MEME_CK) 
					--	+ CONVERT(varchar(23),F.BLSB_CREATE_DTM,121)
					--	)) AS TGT_HASH_KEY
				From 
						(
							Select 
								BLEI_CK
								,BLBL_DUE_DT
								,CSPI_ID
								,PDPD_ID
								,PDBL_ID
								,BLSB_COV_DUE_DT
								,BLSB_COV_FROM_DT
								,BLSB_PREM_TYPE
								,SBSB_CK
								,MEME_CK
								,BLSB_CREATE_DTM
								,BLSB_INVOICE_DTM
								--,F_BLSB_INVOICE_DTM
								,BLSB_COV_THRU_DT
								,BLSB_PREM_SB
								,BLSB_LVS_SB
								,BLSB_PREM_DEP
								,BLSB_LVS_DEP
								,HPXR_LOAD_DT
								,CSCS_ID
								,SRC_HASH_KEY
								,Count(BLEI_CK) AS RecCount 
							From 
								#BLSB_DELETES_MATCH_1
							Group By
								BLEI_CK
								,BLBL_DUE_DT
								,CSPI_ID
								,PDPD_ID
								,PDBL_ID
								,BLSB_COV_DUE_DT
								,BLSB_COV_FROM_DT
								,BLSB_PREM_TYPE
								,SBSB_CK
								,MEME_CK
								,BLSB_CREATE_DTM
								,BLSB_INVOICE_DTM
								--,F_BLSB_INVOICE_DTM
								,BLSB_COV_THRU_DT
								,BLSB_PREM_SB
								,BLSB_LVS_SB
								,BLSB_PREM_DEP
								,BLSB_LVS_DEP
								,HPXR_LOAD_DT
								,CSCS_ID
								,SRC_HASH_KEY
							Having
								Count(BLEI_CK) > 1
						) AS H
						Left Join stage.CMC_BLSB_SB_DETAIL AS F
						ON H.BLEI_CK = F.BLEI_CK
							--AND H.BLBL_DUE_DT = F.BLBL_DUE_DT 
							AND H.CSPI_ID = F.CSPI_ID 
							AND H.PDPD_ID = F.PDPD_ID 
							AND H.PDBL_ID = F.PDBL_ID 
							AND H.BLSB_COV_DUE_DT = F.BLSB_COV_DUE_DT 
							AND H.BLSB_COV_FROM_DT = F.BLSB_COV_FROM_DT 
							AND H.BLSB_PREM_TYPE = F.BLSB_PREM_TYPE 
							AND H.SBSB_CK = F.SBSB_CK 
							AND H.MEME_CK = F.MEME_CK 
							--AND H.BLSB_CREATE_DTM = F.BLSB_CREATE_DTM 
							AND F.FACETS_DELETE_IND = 'N'
							AND F.BLSB_CREATE_DTM > H.BLSB_CREATE_DTM
							AND F.BLSB_INVOICE_DTM > H.BLSB_INVOICE_DTM
							AND F.HPXR_LOAD_DT > H.HPXR_LOAD_DT
							AND F.BLSB_COV_THRU_DT = H.BLSB_COV_THRU_DT
							AND F.BLSB_PREM_SB = H.BLSB_PREM_SB
							AND F.BLSB_LVS_SB = H.BLSB_LVS_SB
							AND F.BLSB_PREM_DEP = H.BLSB_PREM_DEP
							AND F.BLSB_LVS_DEP = H.BLSB_LVS_DEP
							AND F.CSCS_ID = H.CSCS_ID
							AND F.BLSB_DISP_CD = 'M'
							AND F.BLSB_RESOLVE_IND = 'R'
			) AS M2
			ON D.SRC_HASH_KEY = M2.SRC_HASH_KEY

	-- Update Staging BLSB Table where Facets batch creates churn records until true billing
	Update stage.CMC_BLSB_SB_DETAIL
	Set BLSB_NEW_INVOICE_DTM = M.BLSB_INVOICE_DTM
	From 
		stage.CMC_BLSB_SB_DETAIL AS B
		  Inner Join 
			(
			 Select TGT_HASH_KEY, MIN(BLSB_INVOICE_DTM) AS BLSB_INVOICE_DTM
			 From #BLSB_DELETES
			 Group By TGT_HASH_KEY
			) AS M
			ON B.BLSB_HASH_KEY = M.TGT_HASH_KEY


	-- Testing: 
	-- Select BLSB_INVOICE_DTM,BLSB_NEW_INVOICE_DTM,* From HPXR.stage.CMC_BLSB_SB_DETAIL Where BLSB_NEW_INVOICE_DTM <> BLSB_INVOICE_DTM
	-- Select * From #BLSB_DELETES Order By TGT_HASH_KEY 
	-- Truncate Table stage.CMC_BLSB_SB_DETAIL

    SET NOCOUNT OFF

END
GO

IF OBJECT_ID('dbo.PR_MATCH_STAGE_BLSB_DELETES') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_MATCH_STAGE_BLSB_DELETES >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_MATCH_STAGE_BLSB_DELETES >>>'
go

