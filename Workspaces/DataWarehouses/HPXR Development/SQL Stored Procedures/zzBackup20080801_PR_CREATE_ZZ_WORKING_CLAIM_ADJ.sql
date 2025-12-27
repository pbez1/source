
-- Drop Procedure PR_POPULATE_ZZ_WORKING_CLAIM_ADJ

Create Procedure PR_POPULATE_ZZ_WORKING_CLAIM_ADJ

AS 

-- ************************************************************************
-- Procedure Name:  PR_POPULATE_ZZ_WORKING_CLAIM_ADJ						
-- Creation Date: 7/30/2008							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: Truncate and refresh the table dbo.ZZ_WORKING_CLAIM_ADJ
--			* Holds CLAIM_ID's and Scenarios to drive the adj ETL			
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
-- Last Development/Refinement Edit: 7/30/2008					
--									
-- Major Updates:							
-- Date: 	Author: 		Purpose:			
-- ========================================================================
--
-- ************************************************************************


-- Claims Adjustments Scenarios
-- =======================================

--Truncate Table dbo.ZZ_WORKING_CLAIM_ADJ

-- Scenario 1: Case where you adjust 00 status 02 claim against its Hx counterpart
Insert Into dbo.ZZ_WORKING_CLAIM_ADJ
	(
	 CLAIM_ID
	 ,SCENARIO_CD
	 ,LAST_ACTION_DT
	)
Select Distinct
	CLCL_ID
	,'S1' AS SCENARIO_CD
	,CLCL_LAST_ACT_DTM
--Into dbo.ZZ_WORKING_CLAIM_ADJ
From
	(
		Select
			CLCL.CLCL_ID,
			CLCL.CLCL_LAST_ACT_DTM,
			Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
			CLCL.CLCL_ID_ADJ_TO,
			CLCL.CLCL_ID_ADJ_FROM,
			CLCL.CLCL_ID_CRTE_FROM,
			CDML.CDML_SEQ_NO,
			CDML.CDML_CUR_STS,
			CLCK.CLCK_PYMT_OVRD_IND,
			CDML.RCRC_ID,
			CDML.IPCD_ID,
			CDML.CDML_CHG_AMT,
			CDML.CDML_ALLOW,
			CDML.CDML_UNITS_ALLOW,
			CDML.CDML_PAID_AMT,
			CDML.CDML_DISALL_AMT
		From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
				Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
					On CLCL.CLCL_ID = CDML.CLCL_ID
				Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
					On CDML.CLCL_ID = CLCK.CLCL_ID And
						CDML.LOBD_ID = CLCK.LOBD_ID
		Where 
			CLCL.CLCL_ID_CRTE_FROM <> ''
			AND CDML.CDML_CUR_STS = '02'
			AND SubString(CLCL.CLCL_ID,11,2) = '00'
			AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
	) AS S1
Print 'Done S1'

-- Scenario 2: Where the 00 status 91 claim is adjusted against its Hx counterpart; Where at least
-- one of the amount fields differs between the 89 Hx claims and the 91 claim;
-- excludes 00 claims that have a 01 adjusted to claim that has the same exact values (small number)
Insert Into dbo.ZZ_WORKING_CLAIM_ADJ
	(
	 CLAIM_ID
	 ,SCENARIO_CD
	 ,LAST_ACTION_DT
	)
Select Distinct
	CLCL_ID
	,'S2' AS SCENARIO_CD
	,CLCL_LAST_ACT_DTM
From
	(
		Select Distinct 
--			ADJ_TO.*,ADJ_FROM.*
			ADJ_TO.CLCL_ID
			,ADJ_TO.CLCL_LAST_ACT_DTM
--			,ADJ_FROM.CLCL_ID
		From
			(
				Select
					CLCL.CLCL_ID,
					CLCL.CLCL_LAST_ACT_DTM,
					Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
					CLCL.CLCL_ID_ADJ_TO,
					CLCL.CLCL_ID_ADJ_FROM,
					CLCL.CLCL_ID_CRTE_FROM,
					CDML.CDML_SEQ_NO,
					CDML.CDML_CUR_STS,
					CLCK.CLCK_PYMT_OVRD_IND,
					CDML.RCRC_ID,
					CDML.IPCD_ID,
					CDML.CDML_CHG_AMT,
					CDML.CDML_ALLOW,
					CDML.CDML_UNITS_ALLOW,
					CDML.CDML_PAID_AMT,
					CDML.CDML_DISALL_AMT
				From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
						Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
							On CLCL.CLCL_ID = CDML.CLCL_ID
						Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
							On CDML.CLCL_ID = CLCK.CLCL_ID And
								CDML.LOBD_ID = CLCK.LOBD_ID
				Where 
					CLCL.CLCL_ID IN (Select Distinct CLCL_ID_CRTE_FROM From FACETS.dbo.CMCV_CLCL_BASE)
--					SubString(CLCL.CLCL_ID,11,2) = '00'
--					AND CDML.CDML_CUR_STS = '91'
--					AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
--					AND CLCL_ID_CRTE_FROM <> ''
			) AS ADJ_FROM
			INNER JOIN
			(
				Select
					CLCL.CLCL_ID,
					CLCL.CLCL_LAST_ACT_DTM,
					Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
					CLCL.CLCL_ID_ADJ_TO,
					CLCL.CLCL_ID_ADJ_FROM,
					CLCL.CLCL_ID_CRTE_FROM,
					CDML.CDML_SEQ_NO,
					CDML.CDML_CUR_STS,
					CLCK.CLCK_PYMT_OVRD_IND,
					CDML.RCRC_ID,
					CDML.IPCD_ID,
					CDML.CDML_CHG_AMT,
					CDML.CDML_ALLOW,
					CDML.CDML_UNITS_ALLOW,
					CDML.CDML_PAID_AMT,
					CDML.CDML_DISALL_AMT
				From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
						Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
							On CLCL.CLCL_ID = CDML.CLCL_ID
						Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
							On CDML.CLCL_ID = CLCK.CLCL_ID And
								CDML.LOBD_ID = CLCK.LOBD_ID
				Where 
					SubString(CLCL.CLCL_ID,11,2) = '00'
					AND CDML.CDML_CUR_STS = '91'
					AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
					AND CLCL_ID_CRTE_FROM <> ''
			) AS ADJ_TO
			ON ADJ_FROM.CLCL_ID_ADJ_TO = ADJ_TO.CLCL_ID
				AND ADJ_FROM.CDML_SEQ_NO = ADJ_TO.CDML_SEQ_NO
		Where
			ADJ_TO.CDML_PAID_AMT <> ADJ_FROM.CDML_PAID_AMT 
			OR ADJ_TO.CDML_DISALL_AMT <> ADJ_FROM.CDML_DISALL_AMT 
			OR ADJ_TO.CDML_CHG_AMT <> ADJ_FROM.CDML_CHG_AMT 
			OR ADJ_TO.CDML_ALLOW <> ADJ_FROM.CDML_ALLOW 
			OR ADJ_TO.CDML_UNITS_ALLOW <> ADJ_FROM.CDML_UNITS_ALLOW 
	) AS S2
Where 
	CLCL_ID NOT IN
	  (
		Select Distinct
			ADJ_FROM_CLCL_ID
		From
			(
				Select Distinct 
					--ADJ_TO.*,ADJ_FROM.*
					ADJ_TO.CLCL_ID AS ADJ_TO_CLCL_ID
					,ADJ_FROM.CLCL_ID AS ADJ_FROM_CLCL_ID
				From
					(
						Select
							CLCL.CLCL_ID,
							CLCL.CLCL_LAST_ACT_DTM,
							Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
							CLCL.CLCL_ID_ADJ_TO,
							CLCL.CLCL_ID_ADJ_FROM,
							CLCL.CLCL_ID_CRTE_FROM,
							CDML.CDML_SEQ_NO,
							CDML.CDML_CUR_STS,
							CLCK.CLCK_PYMT_OVRD_IND,
							CDML.RCRC_ID,
							CDML.IPCD_ID,
							CDML.CDML_CHG_AMT,
							CDML.CDML_ALLOW,
							CDML.CDML_UNITS_ALLOW,
							CDML.CDML_PAID_AMT,
							CDML.CDML_DISALL_AMT
						From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
								Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
									On CLCL.CLCL_ID = CDML.CLCL_ID
								Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
									On CDML.CLCL_ID = CLCK.CLCL_ID And
										CDML.LOBD_ID = CLCK.LOBD_ID
						Where 
							SubString(CLCL.CLCL_ID,11,2) = '00'
							AND CDML.CDML_CUR_STS = '91'
							AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
							AND CLCL_ID_CRTE_FROM <> ''
					) AS ADJ_FROM
					INNER JOIN
					(
						Select
							CLCL.CLCL_ID,
							CLCL.CLCL_LAST_ACT_DTM,
							Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
							CLCL.CLCL_ID_ADJ_TO,
							CLCL.CLCL_ID_ADJ_FROM,
							CLCL.CLCL_ID_CRTE_FROM,
							CDML.CDML_SEQ_NO,
							CDML.CDML_CUR_STS,
							CLCK.CLCK_PYMT_OVRD_IND,
							CDML.RCRC_ID,
							CDML.IPCD_ID,
							CDML.CDML_CHG_AMT,
							CDML.CDML_ALLOW,
							CDML.CDML_UNITS_ALLOW,
							CDML.CDML_PAID_AMT,
							CDML.CDML_DISALL_AMT
						From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
								Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
									On CLCL.CLCL_ID = CDML.CLCL_ID
								Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
									On CDML.CLCL_ID = CLCK.CLCL_ID And
										CDML.LOBD_ID = CLCK.LOBD_ID
						Where 
							SubString(CLCL.CLCL_ID,11,2) = '01'
		--					AND CDML.CDML_CUR_STS = '02'
							AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
							AND CLCL_ID_CRTE_FROM <> ''
					) AS ADJ_TO
					ON ADJ_FROM.CLCL_ID_ADJ_TO = ADJ_TO.CLCL_ID
						AND ADJ_FROM.CDML_SEQ_NO = ADJ_TO.CDML_SEQ_NO
				Where
					ADJ_TO.CDML_PAID_AMT = ADJ_FROM.CDML_PAID_AMT 
					AND ADJ_TO.CDML_DISALL_AMT = ADJ_FROM.CDML_DISALL_AMT 
					AND ADJ_TO.CDML_CHG_AMT = ADJ_FROM.CDML_CHG_AMT 
					AND ADJ_TO.CDML_ALLOW = ADJ_FROM.CDML_ALLOW 
					AND ADJ_TO.CDML_UNITS_ALLOW = ADJ_FROM.CDML_UNITS_ALLOW 
			) AS T1
	  )
	AND	CLCL_ID NOT IN (Select Distinct CLAIM_ID FROM dbo.ZZ_WORKING_CLAIM_ADJ)
Print 'Done S2'


-- Scenario 3: Where the 00 claim is equivalent to the 01 claim; In this case, we adjust the 01 claim directly against its Hx counterpart
-- And set the 00 claim's adjustment fields to zero
Insert Into dbo.ZZ_WORKING_CLAIM_ADJ
	(
	 CLAIM_ID
	 ,SCENARIO_CD
	 ,LAST_ACTION_DT
	)
Select Distinct
	CLCL_ID
	,'S3' AS SCENARIO_CD
	,CLCL_LAST_ACT_DTM
From
	(
		Select Distinct 
--			ADJ_TO.*,ADJ_FROM.*
			ADJ_TO.CLCL_ID
			,ADJ_TO.CLCL_LAST_ACT_DTM
--			,ADJ_FROM.CLCL_ID
		From
			(
				Select
					CLCL.CLCL_ID,
					CLCL.CLCL_LAST_ACT_DTM,
					Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
					CLCL.CLCL_ID_ADJ_TO,
					CLCL.CLCL_ID_ADJ_FROM,
					CLCL.CLCL_ID_CRTE_FROM,
					CDML.CDML_SEQ_NO,
					CDML.CDML_CUR_STS,
					CLCK.CLCK_PYMT_OVRD_IND,
					CDML.RCRC_ID,
					CDML.IPCD_ID,
					CDML.CDML_CHG_AMT,
					CDML.CDML_ALLOW,
					CDML.CDML_UNITS_ALLOW,
					CDML.CDML_PAID_AMT,
					CDML.CDML_DISALL_AMT
				From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
						Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
							On CLCL.CLCL_ID = CDML.CLCL_ID
						Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
							On CDML.CLCL_ID = CLCK.CLCL_ID And
								CDML.LOBD_ID = CLCK.LOBD_ID
				Where 
					SubString(CLCL.CLCL_ID,11,2) = '00'
					AND CDML.CDML_CUR_STS = '91'
					AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
					AND CLCL_ID_CRTE_FROM <> ''
			) AS ADJ_FROM
			INNER JOIN
			(
				Select
					CLCL.CLCL_ID,
					CLCL.CLCL_LAST_ACT_DTM,
					Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
					CLCL.CLCL_ID_ADJ_TO,
					CLCL.CLCL_ID_ADJ_FROM,
					CLCL.CLCL_ID_CRTE_FROM,
					CDML.CDML_SEQ_NO,
					CDML.CDML_CUR_STS,
					CLCK.CLCK_PYMT_OVRD_IND,
					CDML.RCRC_ID,
					CDML.IPCD_ID,
					CDML.CDML_CHG_AMT,
					CDML.CDML_ALLOW,
					CDML.CDML_UNITS_ALLOW,
					CDML.CDML_PAID_AMT,
					CDML.CDML_DISALL_AMT
				From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
						Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
							On CLCL.CLCL_ID = CDML.CLCL_ID
						Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
							On CDML.CLCL_ID = CLCK.CLCL_ID And
								CDML.LOBD_ID = CLCK.LOBD_ID
				Where 
					SubString(CLCL.CLCL_ID,11,2) = '01'
--					AND CDML.CDML_CUR_STS = '02'
					AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
					AND CLCL_ID_CRTE_FROM <> ''
			) AS ADJ_TO
			ON ADJ_FROM.CLCL_ID_ADJ_TO = ADJ_TO.CLCL_ID
				AND ADJ_FROM.CDML_SEQ_NO = ADJ_TO.CDML_SEQ_NO
		Where
			ADJ_TO.CDML_PAID_AMT = ADJ_FROM.CDML_PAID_AMT 
			AND ADJ_TO.CDML_DISALL_AMT = ADJ_FROM.CDML_DISALL_AMT 
			AND ADJ_TO.CDML_CHG_AMT = ADJ_FROM.CDML_CHG_AMT 
			AND ADJ_TO.CDML_ALLOW = ADJ_FROM.CDML_ALLOW 
			AND ADJ_TO.CDML_UNITS_ALLOW = ADJ_FROM.CDML_UNITS_ALLOW 
	) AS S3
Where
	 CLCL_ID NOT IN (Select Distinct CLAIM_ID FROM dbo.ZZ_WORKING_CLAIM_ADJ)
Print 'Done S3'


-- Scenario 4: Where the 00 status 91 claim is equivalent to the Hx claim but the 01 claim is different; 
-- In this case, we adjust the 01 claim directly against its Hx counterpart and set the Hx claim
-- adjustment fields to zero and set the 00 claim's Adj Paid date to the HX paid date
Insert Into dbo.ZZ_WORKING_CLAIM_ADJ
	(
	 CLAIM_ID
	 ,SCENARIO_CD
	 ,LAST_ACTION_DT
	)
--Select Distinct
--	CLCL_ID
--	,'S4' AS SCENARIO_CD
--	,CLCL_LAST_ACT_DTM
--From
--	(
--		Select Distinct 
----			ADJ_TO.*,ADJ_FROM.*
--			ADJ_TO.CLCL_ID
--			,ADJ_TO.CLCL_LAST_ACT_DTM
----			,ADJ_FROM.CLCL_ID
--		From
--			(
--				Select
--					CLCL.CLCL_ID,
--					CLCL.CLCL_LAST_ACT_DTM,
--					Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
--					CLCL.CLCL_ID_ADJ_TO,
--					CLCL.CLCL_ID_ADJ_FROM,
--					CLCL.CLCL_ID_CRTE_FROM,
--					CDML.CDML_SEQ_NO,
--					CDML.CDML_CUR_STS,
--					CLCK.CLCK_PYMT_OVRD_IND,
--					CDML.RCRC_ID,
--					CDML.IPCD_ID,
--					CDML.CDML_CHG_AMT,
--					CDML.CDML_ALLOW,
--					CDML.CDML_UNITS_ALLOW,
--					CDML.CDML_PAID_AMT,
--					CDML.CDML_DISALL_AMT
--				From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
--						Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
--							On CLCL.CLCL_ID = CDML.CLCL_ID
--						Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
--							On CDML.CLCL_ID = CLCK.CLCL_ID And
--								CDML.LOBD_ID = CLCK.LOBD_ID
--				Where 
--					SubString(CLCL.CLCL_ID,11,2) = '00'
--					AND CDML.CDML_CUR_STS = '91'
--					AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
--					AND CLCL_ID_CRTE_FROM <> ''
--			) AS ADJ_FROM
--			INNER JOIN
--			(
--				Select
--					CLCL.CLCL_ID,
--					CLCL.CLCL_LAST_ACT_DTM,
--					Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
--					CLCL.CLCL_ID_ADJ_TO,
--					CLCL.CLCL_ID_ADJ_FROM,
--					CLCL.CLCL_ID_CRTE_FROM,
--					CDML.CDML_SEQ_NO,
--					CDML.CDML_CUR_STS,
--					CLCK.CLCK_PYMT_OVRD_IND,
--					CDML.RCRC_ID,
--					CDML.IPCD_ID,
--					CDML.CDML_CHG_AMT,
--					CDML.CDML_ALLOW,
--					CDML.CDML_UNITS_ALLOW,
--					CDML.CDML_PAID_AMT,
--					CDML.CDML_DISALL_AMT
--				From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
--						Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
--							On CLCL.CLCL_ID = CDML.CLCL_ID
--						Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
--							On CDML.CLCL_ID = CLCK.CLCL_ID And
--								CDML.LOBD_ID = CLCK.LOBD_ID
--				Where 
--					SubString(CLCL.CLCL_ID,11,2) = '01'
----					AND CDML.CDML_CUR_STS = '02'
--					AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
--					AND CLCL_ID_CRTE_FROM <> ''
--			) AS ADJ_TO
--			ON ADJ_FROM.CLCL_ID_ADJ_TO = ADJ_TO.CLCL_ID
--				AND ADJ_FROM.CDML_SEQ_NO = ADJ_TO.CDML_SEQ_NO
--		Where
--			ADJ_TO.CDML_PAID_AMT = ADJ_FROM.CDML_PAID_AMT 
--			AND ADJ_TO.CDML_DISALL_AMT = ADJ_FROM.CDML_DISALL_AMT 
--			AND ADJ_TO.CDML_CHG_AMT = ADJ_FROM.CDML_CHG_AMT 
--			AND ADJ_TO.CDML_ALLOW = ADJ_FROM.CDML_ALLOW 
--			AND ADJ_TO.CDML_UNITS_ALLOW = ADJ_FROM.CDML_UNITS_ALLOW 
--	) AS S3
--Where
--	 CLCL_ID NOT IN (Select Distinct CLAIM_ID FROM dbo.ZZ_WORKING_CLAIM_ADJ)
Print 'Done S4'



--Delete ZZ_WORKING_CLAIM_ADJ
--Where SCENARIO_CD = 'S5'

-- Scenario 5: Where the adjusted to claim can be adjusted against its counterpart; excludes all other ID's flagged
Insert Into dbo.ZZ_WORKING_CLAIM_ADJ
	(
	 CLAIM_ID
	 ,SCENARIO_CD
	 ,LAST_ACTION_DT
	)
Select Distinct
	CLCL_ID
	,'S5' AS SCENARIO_CD
	,CLCL_LAST_ACT_DTM
From 
	FACETS.dbo.CMCV_CLCL_BASE AS CLCL
Where 
	CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE Where CLCL_ID_ADJ_TO <> '')
	AND CLCL.CLCL_ID NOT IN (Select Distinct CLAIM_ID FROM dbo.ZZ_WORKING_CLAIM_ADJ)
	AND CLCL_ID NOT IN
	  (
		Select Distinct
			ADJ_FROM_CLCL_ID
		From
			(
				Select Distinct 
					--ADJ_TO.*,ADJ_FROM.*
					ADJ_TO.CLCL_ID AS ADJ_TO_CLCL_ID
					,ADJ_FROM.CLCL_ID AS ADJ_FROM_CLCL_ID
				From
					(
						Select
							CLCL.CLCL_ID,
							CLCL.CLCL_LAST_ACT_DTM,
							Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
							CLCL.CLCL_ID_ADJ_TO,
							CLCL.CLCL_ID_ADJ_FROM,
							CLCL.CLCL_ID_CRTE_FROM,
							CDML.CDML_SEQ_NO,
							CDML.CDML_CUR_STS,
							CLCK.CLCK_PYMT_OVRD_IND,
							CDML.RCRC_ID,
							CDML.IPCD_ID,
							CDML.CDML_CHG_AMT,
							CDML.CDML_ALLOW,
							CDML.CDML_UNITS_ALLOW,
							CDML.CDML_PAID_AMT,
							CDML.CDML_DISALL_AMT
						From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
								Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
									On CLCL.CLCL_ID = CDML.CLCL_ID
								Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
									On CDML.CLCL_ID = CLCK.CLCL_ID And
										CDML.LOBD_ID = CLCK.LOBD_ID
						Where 
							SubString(CLCL.CLCL_ID,11,2) = '00'
							AND CDML.CDML_CUR_STS = '91'
							AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
							AND CLCL_ID_CRTE_FROM <> ''
					) AS ADJ_FROM
					INNER JOIN
					(
						Select
							CLCL.CLCL_ID,
							CLCL.CLCL_LAST_ACT_DTM,
							Convert(char(10),CLCL.CLCL_PAID_DT,101) AS CLCL_PAID_DT,
							CLCL.CLCL_ID_ADJ_TO,
							CLCL.CLCL_ID_ADJ_FROM,
							CLCL.CLCL_ID_CRTE_FROM,
							CDML.CDML_SEQ_NO,
							CDML.CDML_CUR_STS,
							CLCK.CLCK_PYMT_OVRD_IND,
							CDML.RCRC_ID,
							CDML.IPCD_ID,
							CDML.CDML_CHG_AMT,
							CDML.CDML_ALLOW,
							CDML.CDML_UNITS_ALLOW,
							CDML.CDML_PAID_AMT,
							CDML.CDML_DISALL_AMT
						From FACETS.dbo.CMCV_CLCL_BASE AS CLCL
								Inner Join FACETS.dbo.CMCV_CDML_BASE AS CDML
									On CLCL.CLCL_ID = CDML.CLCL_ID
								Left Join FACETS.dbo.CMC_CLCK_CLM_CHECK AS CLCK
									On CDML.CLCL_ID = CLCK.CLCL_ID And
										CDML.LOBD_ID = CLCK.LOBD_ID
						Where 
							SubString(CLCL.CLCL_ID,11,2) = '01'
		--					AND CDML.CDML_CUR_STS = '02'
							AND CLCL.CLCL_ID IN (Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE)
							AND CLCL_ID_CRTE_FROM <> ''
					) AS ADJ_TO
					ON ADJ_FROM.CLCL_ID_ADJ_TO = ADJ_TO.CLCL_ID
						AND ADJ_FROM.CDML_SEQ_NO = ADJ_TO.CDML_SEQ_NO
				Where
					ADJ_TO.CDML_PAID_AMT = ADJ_FROM.CDML_PAID_AMT 
					AND ADJ_TO.CDML_DISALL_AMT = ADJ_FROM.CDML_DISALL_AMT 
					AND ADJ_TO.CDML_CHG_AMT = ADJ_FROM.CDML_CHG_AMT 
					AND ADJ_TO.CDML_ALLOW = ADJ_FROM.CDML_ALLOW 
					AND ADJ_TO.CDML_UNITS_ALLOW = ADJ_FROM.CDML_UNITS_ALLOW 
			) AS T1
	  )
Print 'Done S5'


-- ===================================================

-- Testing/Validating

--Select SCENARIO_CD, Count(*)
--From dbo.ZZ_WORKING_CLAIM_ADJ
--Group By SCENARIO_CD
--Order By SCENARIO_CD
--
--Select Count(Distinct CLCL_ID_ADJ_TO) From FACETS.dbo.CMCV_CLCL_BASE
--Select Count(*) From dbo.ZZ_WORKING_CLAIM_ADJ
--
--Select 
--	CLCL_ID_ADJ_TO
--	,CLCL_ID
--From
--	(Select Distinct CLCL_ID_ADJ_TO From FACETS.dbo.CMCV_CLCL_BASE) AS F
--		Left Join (Select CLCL_ID From dbo.ZZ_WORKING_CLAIM_ADJ) AS TEST
--			ON F.CLCL_ID_ADJ_TO  = TEST.CLCL_ID
--Where 
--	TEST.CLCL_ID IS NULL
--
--Select --Top 5 *
--	CLCL_ID,
--	Count(*)
--From dbo.ZZ_WORKING_CLAIM_ADJ
--Group By 
--	CLCL_ID
--Having count(*) > 1
--

GO
