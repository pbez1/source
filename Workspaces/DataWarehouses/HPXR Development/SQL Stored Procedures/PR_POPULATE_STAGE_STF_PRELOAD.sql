
IF OBJECT_ID('dbo.PR_POPULATE_STAGE_STF_PRELOAD') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_STAGE_STF_PRELOAD
    IF OBJECT_ID('dbo.PR_POPULATE_STAGE_STF_PRELOAD') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_STAGE_STF_PRELOAD >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_STAGE_STF_PRELOAD >>>'
END
GO

CREATE PROCEDURE dbo.PR_POPULATE_STAGE_STF_PRELOAD

AS 

-- ************************************************************************
-- Procedure Name: PR_POPULATE_STAGE_STF_PRELOAD						
-- Creation Date: 5/8/2013							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: Populate stage tables for sub/dep MEPE data by year/month
--			* Used by SUBSCRIBER_TIER_FACT and MEMBER_MONTH_FACT			
-- 									
-- Dependencies: <list any programming dependencies - tables, etc.>	
--			* HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO
--			* HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO
--									
-- Input Parameters: <list any input parameters>			
--									
-- Output Parameters: <list any output parameters>			
--									
-- Return Status: <list any return codes>				
--									
-- Usage: <a sample usage statement>
--		* EXEC dbo.PR_POPULATE_STAGE_STF_PRELOAD			
--									
-- Local Variables/Tables: <list all local variables/tables used>	
--									
-- Called By: <what this is called by>					
--									
-- Calls: <anything this script calls>					
--									
-- Data Modifications: <any modifications to tables>			
--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
-- 05/08/2013	Jody Pilsworth	Created
-- 05/23/2013	Jody Pilsworth	Changed DATEADD(MONTH,2... to add in 2 months instead of 1
-- 05/24/2013	Jody Pilsworth	Fixed bug with creation of HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO;
--								Needed to include ALL deps records associated with sub
-- 05/29/2013	Jody Pilsworth	Added logic to update Dup Records (small amount) to mitigate impact downstream
-- 10/31/2013	Jody Pilsworth	Added Subscriber Eligibility by Year/Month stage table logic to 
--								Reprocesses all records specified in the ETL Target pre-sql Delete 
-- 11/01/2013	Jody Pilsworth	Tightened up qrys to pull in records (added filters) and Reprocessing qry logic
-- 11/04/2013	Jody Pilsworth	Renamed SP to be consistent
-- 11/05/2013	Jody Pilsworth	Added Target Presql Delete code
-- 12/02/2013	Jody Pilsworth	Added logic to populate current and future month records in Subs by YrMo stage table
--								Update - Added filter to speed up incremental stage table query
-- 
-- ************************************************************************


-- For Testing:
-- Truncate Table HPXR.dbo.SUBSCRIBER_TIER_FACT
-- EXEC dbo.PR_POPULATE_STAGE_STF_PRELOAD 

-- Declare and initialize a variable to hold @@ERROR.
DECLARE @ErrorSave int
SET @ErrorSave = 0

-- Declare and initialize variable for incremental records check
DECLARE @HPXR_MODIFY_DT datetime 
SELECT @HPXR_MODIFY_DT = (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
--SET @HPXR_MODIFY_DT = '9/17/2013'
--SELECT @HPXR_MODIFY_DT

-- Section to set whether the process should be a full refresh or Incremental
-- ==========================================================================
DECLARE @REFRESH_TYPE char(1)	-- Valid values = F (Full) and I (Incremental)
SELECT 
	@REFRESH_TYPE = 
		CASE 
			WHEN COUNT(SUB_KEY) > 0 THEN 'I'
			ELSE 'F'
		END
FROM
	(
		Select Top 5 *
		From HPXR.dbo.SUBSCRIBER_TIER_FACT
	) AS STF
--SELECT @REFRESH_TYPE
-- Save any nonzero @@ERROR value.
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Assessing Refresh Type and directing logic flow
IF @REFRESH_TYPE = 'F'	-- Full Refresh
	BEGIN

		-- Create Subscriber Eligibility by Year/Month stage table
		IF OBJECT_ID('HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO') IS NOT NULL Drop Table HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
		Select
			SUB.SUB_SRCKEY AS SBSB_CK
			,SUB.MEM_SRCKEY AS MEME_CK
			,MEPE.MEPE_ELIG_IND AS MEPE_ELIG_IND
			,MEPE.CSPD_CAT AS CSPD_CAT
			,MEPE.GRGR_CK AS GRGR_CK
			,MEPE.SGSG_CK AS SGSG_CK
			,MEPE.CSPI_ID AS CSPI_ID
			,MEPE.PDPD_ID AS PDPD_ID
			,MEPE.CSCS_ID AS CSCS_ID
			,DD.YEAR_MONTH AS YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY AS YEAR_MONTH_DT_KEY
		Into HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO
		From
			stage.CMC_MEPE_PRCS_ELIG AS MEPE
				Inner Join dbo.MEMBER_DIM AS SUB 
					ON MEPE.MEME_CK = SUB.MEM_SRCKEY AND SUB.RELAT_CD = 'M'
				Inner Join 
					(
						Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH,Cast(Convert(char(8),DATE_VALUE,112) AS Integer) AS YEAR_MONTH_DT_KEY
						From dbo.DATE_DIM 
						Where LAST_DAY_IN_MONTH = 1 
							AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
							AND DATE_VALUE >= '1/1/2007'
					) AS DD 
					ON DD.DATE_VALUE Between MEPE.MEPE_EFF_DT AND MEPE.MEPE_TERM_DT 
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_TERM_DT,112) AS Integer)
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_EFF_DT,112) AS Integer)
		Where
			--AND MEPE.HPXR_MODIFY_DT >= (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
			MEPE.FACETS_DELETE_IND = 'N'
			AND MEPE.MEPE_EFF_DT < MEPE.MEPE_TERM_DT
			AND MEPE.PDPD_ID <> '' 
			AND MEPE.CSPI_ID <> '' 
			--AND SUB.SUB_SRCKEY = '16515450'
		Group By
			SUB.SUB_SRCKEY
			,SUB.MEM_SRCKEY
			,MEPE.MEPE_ELIG_IND
			,MEPE.CSPD_CAT
			,MEPE.GRGR_CK
			,MEPE.SGSG_CK
			,MEPE.CSPI_ID
			,MEPE.PDPD_ID
			,MEPE.CSCS_ID
			,DD.YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY
			--,CASE WHEN DD.DATE_VALUE > MEPE.MEPE_TERM_DT THEN 'U' ELSE MEPE.MEPE_ELIG_IND END
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

		-- Create Subscriber and Dependents Eligibility by Year/Month Stage Table
		IF OBJECT_ID('HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO') IS NOT NULL Drop Table HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
		Select
			DEP.MEM_SRCKEY AS MEME_CK
			,DEP.SUB_SRCKEY AS SBSB_CK
			,DEP.COMP_RELAT_CD AS COMP_RELAT_CD
			,MEPE.CSPD_CAT AS CSPD_CAT
			,MEPE.GRGR_CK AS GRGR_CK
			,MEPE.SGSG_CK AS SGSG_CK
			,MEPE.CSPI_ID AS CSPI_ID
			,MEPE.PDPD_ID AS PDPD_ID
			,MEPE.CSCS_ID AS CSCS_ID
			,DD.YEAR_MONTH AS YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY AS YEAR_MONTH_DT_KEY
		Into HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO
		From
			stage.CMC_MEPE_PRCS_ELIG AS MEPE
				Inner Join dbo.MEMBER_DIM AS DEP 
					ON MEPE.MEME_CK = DEP.MEM_SRCKEY 
				Inner Join 
					(
						Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH,Cast(Convert(char(8),DATE_VALUE,112) AS Integer) AS YEAR_MONTH_DT_KEY
						From dbo.DATE_DIM 
						Where LAST_DAY_IN_MONTH = 1 
							AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
							AND DATE_VALUE >= '1/1/2007'
					) AS DD 
					ON DD.DATE_VALUE Between MEPE.MEPE_EFF_DT AND MEPE.MEPE_TERM_DT 
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_TERM_DT,112) AS Integer)
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_EFF_DT,112) AS Integer)
		Where
			MEPE.MEPE_ELIG_IND = 'Y'
			--AND MEPE.HPXR_MODIFY_DT >= (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
			AND MEPE.FACETS_DELETE_IND = 'N'
			AND MEPE.MEPE_EFF_DT < MEPE.MEPE_TERM_DT
			AND MEPE.PDPD_ID <> '' 
			AND MEPE.CSPI_ID <> '' 
			--AND DEP.SUB_SRCKEY = '16515450'
			--AND CSPD_CAT = 'M'
		Group By
			DEP.MEM_SRCKEY
			,DEP.SUB_SRCKEY
			,DEP.COMP_RELAT_CD
			,MEPE.CSPD_CAT
			,MEPE.GRGR_CK
			,MEPE.SGSG_CK
			,MEPE.CSPI_ID
			,MEPE.PDPD_ID
			,MEPE.CSCS_ID
			,DD.YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

		-- Create supporting indexes
		Create Index IX1_TEMP_SUBS_BY_YRMO
		ON HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO
		(
			SBSB_CK
			,CSPD_CAT
			,GRGR_CK
			,SGSG_CK
			,CSPI_ID
			,PDPD_ID
			,CSCS_ID
			,YEAR_MONTH
		)
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

		Create Index IX1_TEMP_SUBSDEPS_BY_YRMO
		ON HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO
		(
			SBSB_CK
			,CSPD_CAT
			,GRGR_CK
			,SGSG_CK
			,CSPI_ID
			,PDPD_ID
			,CSCS_ID
			,YEAR_MONTH
		)
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	END
ELSE	-- Incremental Refresh
	BEGIN

		-- Deleting Orphaned Records
		DELETE STF
		--SELECT Distinct
		--	STF.YEAR_MONTH AS YearMonth
		--	,PD.PROD_CAT_CD AS ProductCategory
		--	,MD.MEM_SRCKEY AS MemberCK
		FROM 
			dbo.SUBSCRIBER_TIER_FACT AS STF
			  INNER JOIN dbo.MEMBER_DIM AS MD
					ON STF.SUB_KEY = MD.MEM_KEY
			  INNER JOIN dbo.GROUP_SUBGRP_DIM AS GSD
					ON STF.GRP_SUBGRP_KEY = GSD.GRP_SUBGRP_KEY
			  INNER JOIN dbo.PRODUCT_DIM AS PD
					ON STF.PROD_KEY = PD.PROD_KEY 
			  LEFT JOIN
				(
					Select Distinct
						MEPE.MEME_CK AS MEM_SRCKEY
						,MEPE.CSPD_CAT AS PROD_CAT_CD
						,DD.YEAR_MONTH AS YEAR_MONTH
					From
						stage.CMC_MEPE_PRCS_ELIG AS MEPE
							Inner Join dbo.MEMBER_DIM AS SB 
								ON MEPE.MEME_CK = SB.MEM_SRCKEY AND SB.RELAT_CD = 'M' 
							Inner Join 
								(
									Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH
									From dbo.DATE_DIM 
									Where LAST_DAY_IN_MONTH = 1 
										AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
										AND DATE_VALUE >= '1/1/2007'
								) AS DD 
								ON DD.DATE_VALUE Between MEPE.MEPE_EFF_DT AND MEPE.MEPE_TERM_DT 
								   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_TERM_DT,112) AS Integer)
								   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_EFF_DT,112) AS Integer)
					Where
						MEPE.FACETS_DELETE_IND = 'N'
						AND MEPE.PDPD_ID <> '' 
						AND MEPE.CSPI_ID <> '' 
						AND MEPE.MEPE_EFF_DT < MEPE.MEPE_TERM_DT
				) AS oMEPE
				ON oMEPE.YEAR_MONTH = STF.YEAR_MONTH
					AND oMEPE.PROD_CAT_CD = PD.PROD_CAT_CD
					AND oMEPE.MEM_SRCKEY = MD.MEM_SRCKEY
		WHERE
			oMEPE.MEM_SRCKEY IS NULL
		
		-- Deleting changed records that need to be reprocessed
		DELETE STF
		FROM dbo.SUBSCRIBER_TIER_FACT AS STF
			Inner Join dbo.MEMBER_DIM AS MD ON STF.SUB_KEY = MD.MEM_KEY
			Inner Join dbo.PRODUCT_DIM AS PD ON STF.PROD_KEY = PD.PROD_KEY
			Inner Join 
			(
				Select Distinct
					SB.MEM_KEY AS SUB_MEM_KEY
					,MEPE.CSPD_CAT AS CSPD_CAT
					,DD.YEAR_MONTH AS YEAR_MONTH
				From
					stage.CMC_MEPE_PRCS_ELIG AS MEPE
						Inner Join dbo.MEMBER_DIM AS SB 
							ON MEPE.MEME_CK = SB.MEM_SRCKEY AND SB.RELAT_CD = 'M' 
						Inner Join 
							(
								Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH
								From dbo.DATE_DIM 
								Where LAST_DAY_IN_MONTH = 1 
									AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
									AND DATE_VALUE >= '1/1/2007'
							) AS DD 
							ON DD.DATE_VALUE Between MEPE.MEPE_EFF_DT AND MEPE.MEPE_TERM_DT 
							   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_TERM_DT,112) AS Integer)
							   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_EFF_DT,112) AS Integer)
				Where
					MEPE.HPXR_MODIFY_DT >= @HPXR_MODIFY_DT	--(Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
						   --AND MEPE.HPXR_MODIFY_DT > MEPE.HPXR_LOAD_DT 
					AND MEPE.MEPE_EFF_DT < MEPE.MEPE_TERM_DT
			) DELETES
			ON DELETES.SUB_MEM_KEY = STF.SUB_KEY
				AND DELETES.CSPD_CAT = PD.PROD_CAT_CD
				AND DELETES.YEAR_MONTH = STF.YEAR_MONTH

		-- Create Subscriber Eligibility by Year/Month stage table
		IF OBJECT_ID('HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO') IS NOT NULL Truncate Table HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
		Insert Into HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO
		Select Distinct
			SBSB_CK
			,MEME_CK
			,MEPE_ELIG_IND
			,CSPD_CAT
			,GRGR_CK
			,SGSG_CK
			,CSPI_ID
			,PDPD_ID
			,CSCS_ID
			,YEAR_MONTH
			,YEAR_MONTH_DT_KEY
		From
		(
		-- All Records modified since last load
		Select
			SUB.SUB_SRCKEY AS SBSB_CK
			,SUB.MEM_SRCKEY AS MEME_CK
			,MEPE.MEPE_ELIG_IND AS MEPE_ELIG_IND
			,MEPE.CSPD_CAT AS CSPD_CAT
			,MEPE.GRGR_CK AS GRGR_CK
			,MEPE.SGSG_CK AS SGSG_CK
			,MEPE.CSPI_ID AS CSPI_ID
			,MEPE.PDPD_ID AS PDPD_ID
			,MEPE.CSCS_ID AS CSCS_ID
			,DD.YEAR_MONTH AS YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY AS YEAR_MONTH_DT_KEY
		From
			stage.CMC_MEPE_PRCS_ELIG AS MEPE
				Inner Join dbo.MEMBER_DIM AS SUB 
					ON MEPE.MEME_CK = SUB.MEM_SRCKEY AND SUB.RELAT_CD = 'M'
				Inner Join 
					(
						Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH,Cast(Convert(char(8),DATE_VALUE,112) AS Integer) AS YEAR_MONTH_DT_KEY
						From dbo.DATE_DIM 
						Where LAST_DAY_IN_MONTH = 1 
							AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
							AND DATE_VALUE >= '1/1/2007'
					) AS DD 
					ON DD.DATE_VALUE Between MEPE.MEPE_EFF_DT AND MEPE.MEPE_TERM_DT 
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_TERM_DT,112) AS Integer)
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_EFF_DT,112) AS Integer)
				Inner Join	-- Added 10/31/2013 JEP:  Reprocesses all new records and records specified in the Delete!
					(
						Select Distinct
							iMEPE.MEME_CK AS MEME_CK
							,iMEPE.CSPD_CAT AS CSPD_CAT
							,iDD.YEAR_MONTH AS YEAR_MONTH
						From
							stage.CMC_MEPE_PRCS_ELIG AS iMEPE
								Inner Join dbo.MEMBER_DIM AS SB 
									ON iMEPE.MEME_CK = SB.MEM_SRCKEY AND SB.RELAT_CD = 'M' 
								Inner Join 
									(
										Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH
										From dbo.DATE_DIM 
										Where LAST_DAY_IN_MONTH = 1 
											AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
											AND DATE_VALUE >= '1/1/2007'
									) AS iDD 
									ON iDD.DATE_VALUE Between iMEPE.MEPE_EFF_DT AND iMEPE.MEPE_TERM_DT 
									   OR iDD.YEAR_MONTH = Cast(Convert(char(6),iMEPE.MEPE_TERM_DT,112) AS Integer)
									   OR iDD.YEAR_MONTH = Cast(Convert(char(6),iMEPE.MEPE_EFF_DT,112) AS Integer)
						Where
							iMEPE.HPXR_MODIFY_DT >= @HPXR_MODIFY_DT
							--iMEPE.HPXR_MODIFY_DT >= (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
							AND iMEPE.MEPE_EFF_DT < iMEPE.MEPE_TERM_DT
					) INSERTS
					ON INSERTS.MEME_CK = MEPE.MEME_CK
						AND INSERTS.CSPD_CAT = MEPE.CSPD_CAT
						AND INSERTS.YEAR_MONTH = DD.YEAR_MONTH
		Where
			--MEPE.HPXR_MODIFY_DT >= (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
			--MEPE.HPXR_MODIFY_DT >= '5/14/2013'
			MEPE.FACETS_DELETE_IND = 'N'
			AND MEPE.MEPE_EFF_DT < MEPE.MEPE_TERM_DT
			--AND SUB.SUB_SRCKEY = '7922150'
		Group By
			SUB.SUB_SRCKEY
			,SUB.MEM_SRCKEY
			,MEPE.MEPE_ELIG_IND
			,MEPE.CSPD_CAT
			,MEPE.GRGR_CK
			,MEPE.SGSG_CK
			,MEPE.CSPI_ID
			,MEPE.PDPD_ID
			,MEPE.CSCS_ID
			,DD.YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY
			--,CASE WHEN DD.DATE_VALUE > MEPE.MEPE_TERM_DT THEN 'U' ELSE MEPE.MEPE_ELIG_IND END
		UNION
		-- All member records for the current and one month forward not existing in Target
		Select
			SUB.SUB_SRCKEY AS SBSB_CK
			,SUB.MEM_SRCKEY AS MEME_CK
			,MEPE.MEPE_ELIG_IND AS MEPE_ELIG_IND
			,MEPE.CSPD_CAT AS CSPD_CAT
			,MEPE.GRGR_CK AS GRGR_CK
			,MEPE.SGSG_CK AS SGSG_CK
			,MEPE.CSPI_ID AS CSPI_ID
			,MEPE.PDPD_ID AS PDPD_ID
			,MEPE.CSCS_ID AS CSCS_ID
			,DD.YEAR_MONTH AS YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY AS YEAR_MONTH_DT_KEY
		From
			stage.CMC_MEPE_PRCS_ELIG AS MEPE
				Inner Join dbo.MEMBER_DIM AS SUB 
					ON MEPE.MEME_CK = SUB.MEM_SRCKEY AND SUB.RELAT_CD = 'M'
				Inner Join 
					(
						Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH,Cast(Convert(char(8),DATE_VALUE,112) AS Integer) AS YEAR_MONTH_DT_KEY
						From dbo.DATE_DIM 
						Where LAST_DAY_IN_MONTH = 1 
							AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
							AND DATE_VALUE >= '1/1/2007'
					) AS DD 
					ON DD.DATE_VALUE Between MEPE.MEPE_EFF_DT AND MEPE.MEPE_TERM_DT 
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_TERM_DT,112) AS Integer)
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_EFF_DT,112) AS Integer)
				Inner Join	-- Added 10/31/2013 JEP:  Reprocesses all new records and records specified in the Delete!
					(
						Select Distinct
							iMEPE.MEME_CK AS MEME_CK
							,iMEPE.CSPD_CAT AS CSPD_CAT
							,iDD.YEAR_MONTH AS YEAR_MONTH
						From
							stage.CMC_MEPE_PRCS_ELIG AS iMEPE
								Inner Join dbo.MEMBER_DIM AS SB 
									ON iMEPE.MEME_CK = SB.MEM_SRCKEY AND SB.RELAT_CD = 'M' 
								Inner Join 
									(
										Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH
										From dbo.DATE_DIM 
										Where LAST_DAY_IN_MONTH = 1 
											AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
											AND DATE_VALUE >= '1/1/2007'
											AND Cast(Convert(char(6),DATE_VALUE,112) AS Integer) >= Cast(Convert(char(6),GETDATE(),112) AS Integer)
									) AS iDD 
									ON iDD.DATE_VALUE Between iMEPE.MEPE_EFF_DT AND iMEPE.MEPE_TERM_DT 
									   OR iDD.YEAR_MONTH = Cast(Convert(char(6),iMEPE.MEPE_TERM_DT,112) AS Integer)
									   OR iDD.YEAR_MONTH = Cast(Convert(char(6),iMEPE.MEPE_EFF_DT,112) AS Integer)
							Where
								iMEPE.HPXR_MODIFY_DT < @HPXR_MODIFY_DT
								--iMEPE.HPXR_MODIFY_DT < (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
								--iMEPE.HPXR_MODIFY_DT < '11/30/2013'
								--AND DATEPART(DAY,GetDate()) = 2
								AND DATEPART(DAY,GetDate()) = 1
								AND iMEPE.MEPE_EFF_DT < iMEPE.MEPE_TERM_DT
								--AND iMEPE.MEPE_ELIG_IND = 'Y'
								AND iMEPE.FACETS_DELETE_IND = 'N'
								AND iMEPE.PDPD_ID <> '' 
								AND iMEPE.CSPI_ID <> '' 
							) INSERTS
						ON INSERTS.MEME_CK = MEPE.MEME_CK
							AND INSERTS.CSPD_CAT = MEPE.CSPD_CAT
							AND INSERTS.YEAR_MONTH = DD.YEAR_MONTH
					Left Join
						(
							SELECT Distinct 
								STF.YEAR_MONTH AS YEAR_MONTH
								,PD.PROD_CAT_CD AS CSPD_CAT
								,MD.MEM_SRCKEY AS MEME_CK
							FROM 
								 dbo.SUBSCRIBER_TIER_FACT AS STF
									INNER JOIN dbo.MEMBER_DIM AS MD
										ON STF.SUB_KEY = MD.MEM_KEY
									INNER JOIN GROUP_SUBGRP_DIM GSD
										ON STF.GRP_SUBGRP_KEY = GSD.GRP_SUBGRP_KEY
									INNER JOIN PRODUCT_DIM PD
										ON STF.PROD_KEY = PD.PROD_KEY 
							WHERE
								STF.YEAR_MONTH >= Cast(Convert(char(6),GETDATE(),112) AS Integer)
						) AS ALREADYEXISTS
						ON ALREADYEXISTS.MEME_CK = MEPE.MEME_CK
							AND ALREADYEXISTS.CSPD_CAT = MEPE.CSPD_CAT
							AND ALREADYEXISTS.YEAR_MONTH = DD.YEAR_MONTH
		Where
			--MEPE.HPXR_MODIFY_DT >= (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
			--MEPE.HPXR_MODIFY_DT >= '5/14/2013'
			MEPE.FACETS_DELETE_IND = 'N'
			AND MEPE.PDPD_ID <> '' 
			AND MEPE.CSPI_ID <> '' 
			AND MEPE.MEPE_EFF_DT < MEPE.MEPE_TERM_DT
			AND ALREADYEXISTS.MEME_CK IS NULL
			--AND SUB.SUB_SRCKEY = '7922150'
		Group By
			SUB.SUB_SRCKEY
			,SUB.MEM_SRCKEY
			,MEPE.MEPE_ELIG_IND
			,MEPE.CSPD_CAT
			,MEPE.GRGR_CK
			,MEPE.SGSG_CK
			,MEPE.CSPI_ID
			,MEPE.PDPD_ID
			,MEPE.CSCS_ID
			,DD.YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY
			--,CASE WHEN DD.DATE_VALUE > MEPE.MEPE_TERM_DT THEN 'U' ELSE MEPE.MEPE_ELIG_IND END
		) AS RecordsToInsert
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

		-- Create Subscriber and Dependents Eligibility by Year/Month Stage Table
		IF OBJECT_ID('HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO') IS NOT NULL Truncate Table HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
		Insert Into HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO
		Select
			DEP.MEM_SRCKEY AS MEME_CK
			,DEP.SUB_SRCKEY AS SBSB_CK
			,DEP.COMP_RELAT_CD AS COMP_RELAT_CD
			,MEPE.CSPD_CAT AS CSPD_CAT
			,MEPE.GRGR_CK AS GRGR_CK
			,MEPE.SGSG_CK AS SGSG_CK
			,MEPE.CSPI_ID AS CSPI_ID
			,MEPE.PDPD_ID AS PDPD_ID
			,MEPE.CSCS_ID AS CSCS_ID
			,DD.YEAR_MONTH AS YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY AS YEAR_MONTH_DT_KEY
		From
			stage.CMC_MEPE_PRCS_ELIG AS MEPE
				Inner Join dbo.MEMBER_DIM AS DEP 
					ON MEPE.MEME_CK = DEP.MEM_SRCKEY 
				Inner Join 
					(
						Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH,Cast(Convert(char(8),DATE_VALUE,112) AS Integer) AS YEAR_MONTH_DT_KEY
						From dbo.DATE_DIM 
						Where LAST_DAY_IN_MONTH = 1 
							AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
							AND DATE_VALUE >= '1/1/2007'
					) AS DD 
					ON DD.DATE_VALUE Between MEPE.MEPE_EFF_DT AND MEPE.MEPE_TERM_DT 
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_TERM_DT,112) AS Integer)
					   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_EFF_DT,112) AS Integer)
				Inner Join HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO AS SUB
					ON DEP.SUB_SRCKEY = SUB.SBSB_CK
		Where
			MEPE.MEPE_ELIG_IND = 'Y'
			--AND MEPE.HPXR_MODIFY_DT >= @HPXR_MODIFY_DT	--(Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
			AND MEPE.FACETS_DELETE_IND = 'N'
			AND MEPE.MEPE_EFF_DT < MEPE.MEPE_TERM_DT
			AND MEPE.PDPD_ID <> '' 
			AND MEPE.CSPI_ID <> '' 
			AND SUB.YEAR_MONTH = DD.YEAR_MONTH
			--AND DEP.SUB_SRCKEY = '7922150'
			--AND MEPE.HPXR_MODIFY_DT >= '5/14/2013'
		Group By
			DEP.MEM_SRCKEY
			,DEP.SUB_SRCKEY
			,DEP.COMP_RELAT_CD
			,MEPE.CSPD_CAT
			,MEPE.GRGR_CK
			,MEPE.SGSG_CK
			,MEPE.CSPI_ID
			,MEPE.PDPD_ID
			,MEPE.CSCS_ID
			,DD.YEAR_MONTH
			,DD.YEAR_MONTH_DT_KEY
		IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

		---- Creating Stage Table with Eligibility Records needing to be Dropped and Rebuilt
		--IF OBJECT_ID('HPXR_STAGE.stage.TEMP_SUBSDEPS_TO_REBUILD') IS NOT NULL Drop Table HPXR_STAGE.stage.TEMP_SUBSDEPS_TO_REBUILD
		--IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
		---- Inserting Member Records
		--Select
		--	DEP.MEM_SRCKEY AS MEME_CK
		--	,DEP.SUB_SRCKEY AS SBSB_CK
		--	,DEP.COMP_RELAT_CD AS COMP_RELAT_CD
		--	,MEPE.CSPD_CAT AS CSPD_CAT
		--	,DD.YEAR_MONTH AS YEAR_MONTH
		--Into HPXR_STAGE.stage.TEMP_SUBSDEPS_TO_REBUILD
		--From
		--	stage.CMC_MEPE_PRCS_ELIG AS MEPE
		--		Inner Join dbo.MEMBER_DIM AS DEP 
		--			ON MEPE.MEME_CK = DEP.MEM_SRCKEY 
		--		Inner Join 
		--			(
		--				Select DATE_VALUE,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH,Cast(Convert(char(8),DATE_VALUE,112) AS Integer) AS YEAR_MONTH_DT_KEY
		--				From dbo.DATE_DIM 
		--				Where LAST_DAY_IN_MONTH = 1 
		--					AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
		--					AND DATE_VALUE >= '1/1/2007'
		--			) AS DD 
		--			ON DD.DATE_VALUE Between MEPE.MEPE_EFF_DT AND MEPE.MEPE_TERM_DT 
		--			   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_TERM_DT,112) AS Integer)
		--			   OR DD.YEAR_MONTH = Cast(Convert(char(6),MEPE.MEPE_EFF_DT,112) AS Integer)
		--Where
		--	MEPE.HPXR_MODIFY_DT >= (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
		--	AND MEPE.MEPE_EFF_DT < MEPE.MEPE_TERM_DT
		--	--AND DEP.SUB_SRCKEY = '16515450'
		--Group By
		--	DEP.MEM_SRCKEY AS MEME_CK
		--	,DEP.SUB_SRCKEY AS SBSB_CK
		--	,DEP.COMP_RELAT_CD AS COMP_RELAT_CD
		--	,MEPE.CSPD_CAT AS CSPD_CAT
		--	,DD.YEAR_MONTH AS YEAR_MONTH

	END

-- Delete InEligible Subscriber Stage Records where an Eligible Set Exists 
Delete SUBS
From 
	HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO AS SUBS
	Inner Join HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO AS SUBSY
		ON SUBS.SBSB_CK = SUBSY.SBSB_CK
			AND SUBS.CSPD_CAT = SUBSY.CSPD_CAT
			AND SUBS.GRGR_CK = SUBSY.GRGR_CK
			AND SUBS.SGSG_CK = SUBSY.SGSG_CK
			AND SUBS.CSPI_ID = SUBSY.CSPI_ID
			AND SUBS.PDPD_ID = SUBSY.PDPD_ID
			AND SUBS.CSCS_ID = SUBSY.CSCS_ID
			AND SUBS.YEAR_MONTH = SUBSY.YEAR_MONTH
Where
	SUBS.MEPE_ELIG_IND = 'N'
	AND SUBSY.MEPE_ELIG_IND = 'Y'
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Populating the Final Stage Table to be used to populate SUBSCRIBER_TIER_FACT
IF OBJECT_ID('HPXR_STAGE.stage.SUBSCRIBER_TIER_FACT_PRELOAD') IS NOT NULL Drop Table HPXR_STAGE.stage.SUBSCRIBER_TIER_FACT_PRELOAD
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
Select 
	SUBS.SBSB_CK AS SBSB_CK
	,SUBS.MEME_CK AS MEME_CK
	,SUBS.MEPE_ELIG_IND AS MEPE_ELIG_IND
	,SUBS.CSPD_CAT AS CSPD_CAT
	,SUBS.GRGR_CK AS GRGR_CK
	,SUBS.SGSG_CK AS SGSG_CK
	,SUBS.CSPI_ID AS CSPI_ID
	,SUBS.PDPD_ID AS PDPD_ID
	,SUBS.CSCS_ID AS CSCS_ID
	,SUBS.YEAR_MONTH AS YEAR_MONTH
	,SUBS.YEAR_MONTH_DT_KEY AS YEAR_MONTH_DT_KEY
	--,CASE WHEN DD.DATE_VALUE > MEPE.MEPE_TERM_DT THEN 'U' ELSE MEPE.MEPE_ELIG_IND END AS MEPE_ELIG_IND
	,SUM(CASE WHEN SUBSDEPS.COMP_RELAT_CD = 'M' THEN 1 ELSE 0 END) AS SUBSCRIBER_COUNT 
	,SUM(CASE WHEN SUBSDEPS.COMP_RELAT_CD IN ('H','W','DP') THEN 1 ELSE 0 END) AS DEPENDENT_SPOUSE_PARTNER_COUNT 
	,SUM(CASE WHEN SUBSDEPS.COMP_RELAT_CD IN ('D','S','0') THEN 1 ELSE 0 END) AS DEPENDENT_CHILDREN_COUNT
Into HPXR_STAGE.stage.SUBSCRIBER_TIER_FACT_PRELOAD
From 
	HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO AS SUBS 
	  Inner Join HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO AS SUBSDEPS
		ON SUBS.SBSB_CK = SUBSDEPS.SBSB_CK
			AND SUBS.CSPD_CAT = SUBSDEPS.CSPD_CAT
			AND SUBS.GRGR_CK = SUBSDEPS.GRGR_CK
			AND SUBS.SGSG_CK = SUBSDEPS.SGSG_CK
			AND SUBS.CSPI_ID = SUBSDEPS.CSPI_ID
			AND SUBS.PDPD_ID = SUBSDEPS.PDPD_ID
			AND SUBS.CSCS_ID = SUBSDEPS.CSCS_ID
			AND SUBS.YEAR_MONTH = SUBSDEPS.YEAR_MONTH
--Where 
--	SUBS.SBSB_CK = '11066100'	--'16515450'
--	SUBS.MEPE_ELIG_IND = 'N'
Group By
	SUBS.SBSB_CK
	,SUBS.MEME_CK
	,SUBS.MEPE_ELIG_IND
	,SUBS.CSPD_CAT
	,SUBS.GRGR_CK 
	,SUBS.SGSG_CK 
	,SUBS.CSPI_ID 
	,SUBS.PDPD_ID 
	,SUBS.CSCS_ID 
	,SUBS.YEAR_MONTH
	,SUBS.YEAR_MONTH_DT_KEY
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Testing:
--Select * From HPXR_STAGE.stage.TEMP_SUBS_BY_YRMO
--Select * From HPXR_STAGE.stage.TEMP_SUBSDEPS_BY_YRMO
--Select * From HPXR_STAGE.stage.SUBSCRIBER_TIER_FACT_PRELOAD Where MEPE_ELIG_IND = 'N'
--Select * From HPXR_STAGE.stage.SUBSCRIBER_TIER_FACT_PRELOAD Where SBSB_CK = 7922150 AND YEAR_MONTH = 201301
--01/03/2013 01:09:21
--Select HPXR_MODIFY_DT, count(*)
--From stage.CMC_MEPE_PRCS_ELIG
--Group By HPXR_MODIFY_DT
--Order By HPXR_MODIFY_DT Desc

-- Updating Dup Records (small amount) to mitigate impact downstream:
-- ==================================================================
Update S
Set SUBSCRIBER_COUNT = D. SUBSCRIBER_COUNT
	,DEPENDENT_SPOUSE_PARTNER_COUNT = D.DEPENDENT_SPOUSE_PARTNER_COUNT
	,DEPENDENT_CHILDREN_COUNT = D.DEPENDENT_CHILDREN_COUNT
From HPXR_STAGE.stage.SUBSCRIBER_TIER_FACT_PRELOAD AS S
	Inner Join 
		(
			Select 
				SBSB_CK
				,MEME_CK
				,GRGR_CK
				,CSPI_ID
				,PDPD_ID
				,CSCS_ID
				,YEAR_MONTH_DT_KEY
				,MEPE_ELIG_IND
				,Count(*) AS RecCount
				,MAX(SUBSCRIBER_COUNT) AS SUBSCRIBER_COUNT
				,MAX(DEPENDENT_SPOUSE_PARTNER_COUNT) AS DEPENDENT_SPOUSE_PARTNER_COUNT
				,MAX(DEPENDENT_CHILDREN_COUNT) AS DEPENDENT_CHILDREN_COUNT
			From HPXR_STAGE.stage.SUBSCRIBER_TIER_FACT_PRELOAD
			Group By
				SBSB_CK
				,MEME_CK
				,GRGR_CK
				,CSPI_ID
				,PDPD_ID
				,CSCS_ID
				,YEAR_MONTH_DT_KEY
				,MEPE_ELIG_IND
			Having Count(*) > 1
		) AS D
		ON S.SBSB_CK = D.SBSB_CK
			AND S.MEME_CK = D.MEME_CK
			AND S.GRGR_CK = D.GRGR_CK
			AND S.CSPI_ID = D.CSPI_ID
			AND S.PDPD_ID = D.PDPD_ID
			AND S.CSCS_ID = D.CSCS_ID
			AND S.YEAR_MONTH_DT_KEY = D.YEAR_MONTH_DT_KEY
			AND S.MEPE_ELIG_IND = D.MEPE_ELIG_IND
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- Temporary Table Cleanup:
-- ========================
--IF OBJECT_ID('tempdb.dbo.#A') IS NOT NULL DROP TABLE #A
-- Save any nonzero @@ERROR value.
--IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- Final Error Assessment:
-- ===========================================
-- Returns 0 if neither SELECT statement had
-- an error, otherwise returns the last error.

IF @ErrorSave > 0
	BEGIN 
		RETURN 1		-- Error detected in procedure
	END
ELSE
	BEGIN
		RETURN 0		-- No Error detected in procedure
	END

GO

IF OBJECT_ID('dbo.PR_POPULATE_STAGE_STF_PRELOAD') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_STAGE_STF_PRELOAD >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_STAGE_STF_PRELOAD >>>'
GO
