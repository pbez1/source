USE [HPXR]
GO

-- Testing: EXEC PR_POPULATE_STAGE_RX711_PRELOAD

IF OBJECT_ID('dbo.PR_POPULATE_STAGE_RX711_PRELOAD') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_STAGE_RX711_PRELOAD
    IF OBJECT_ID('dbo.PR_POPULATE_STAGE_RX711_PRELOAD') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_STAGE_RX711_PRELOAD >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_STAGE_RX711_PRELOAD >>>'
END
GO

CREATE PROCEDURE [dbo].[PR_POPULATE_STAGE_RX711_PRELOAD]

AS 

-- ************************************************************************
-- Procedure Name: PR_POPULATE_STAGE_RX711_PRELOAD						
-- Creation Date: 7/7/2015							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: Populate preload tables for the Rx 711 ETL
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
--		* EXEC dbo.PR_POPULATE_STAGE_RX711_PRELOAD			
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
-- 07/07/2015	Jody Pilsworth	Created
-- 02/27/2018	James Hanson	Updating so that Reversal record uses the Adjusted From claim id and status is listed as 91
-- 06/23/2018	James Hanson	Updating reversal logic to pull in the copay field from the original claim... the copay is not getting included in the reversal
--
-- ************************************************************************

-- For Testing:
-- EXEC dbo.PR_POPULATE_STAGE_RX711_PRELOAD 

	-- Declare and initialize a variable to hold @@ERROR.
	DECLARE @ErrorSave int
	SET @ErrorSave = 0

	-- Declare and initialize variable for incremental records check
	DECLARE @HPXR_MODIFY_DT datetime 
	SELECT @HPXR_MODIFY_DT = (Select PARAMETER_VALUE From HPXR.dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
	
	--Testing
	--SELECT @HPXR_MODIFY_DT = '1/1/1753'
	--Select Count(*) From HPXR_STAGE.stage.RX_711 
	--Where CREATEDATE >= (Select PARAMETER_VALUE From HPXR.dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
	--	OR LASTUPDATE >= (Select PARAMETER_VALUE From HPXR.dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')


	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	/************************************************************************************************/

	--Populate Date Table (Year Months)
	--IF OBJECT_ID('tempdb..#DateTemp') IS NOT NULL DROP TABLE #DateTemp
	--Select 
	--	DATE_VALUE
	--	,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH
	--	,Cast(Convert(char(8),DATE_VALUE,112) AS Integer) AS YEAR_MONTH_DT_KEY
	--INTO #DateTemp
	--From dbo.DATE_DIM 
	--Where LAST_DAY_IN_MONTH = 1 
	--	AND DATE_VALUE <= DATEADD(MONTH,2,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4)))))
	--	AND DATE_VALUE >= '1/1/2007'
	
	--IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	/************************************************************************************************/

	--Truncate RX_711_PRELOAD table
	Truncate Table HPXR_STAGE.stage.RX_711_PRELOAD

	/************************************************************************************************/

	-- Inserting New Records to Process
	INSERT INTO HPXR_STAGE.stage.RX_711_PRELOAD
	(
		[PROCESSOR_NO]
		,[BATCH_NO]
		,[PHARM_NO]
		,[RX_NO]
		,[FILLED_DT]
		,[NDC_NO]
		,[DRUG_DESC]
		,[NEW_REFILL_CD]
		,[METRIC_QTY]
		,[DAYS_SUPPLY_CNT]
		,[COPAY_AMT]
		,[BILLED_AMT]
		,[PATIENT_FIRST_NM]
		,[PATIENT_LAST_NM]
		,[BIRTH_DT]
		,[SEX_CD]
		,[CARDHOLDER_NO]
		,[RELATION_CD]
		,[GROUP_NO]
		,[DIAG_CD]
		,[CARDHOLDER_FIRST_NM]
		,[CARDHOLDER_LAST_NM]
		,[RX_WRITE_DT]
		,[DAW_PROD_SELECT_CD]
		,[COMPOUND_CD]
		,[DRUG_TYPE_CD]
		,[PRESCRBR_LAST_NM]
		,[UNIT_DOSE_CD]
		,[CLAIM_PAID_REV_CD]
		,[PLAN_DESIG_CD]
		,[ADJCT_DT]
		,[FORMULARY_CD]
		,[GCN_CD]
		,[THERAPY_CLASS_CD]
		,[UCR_AMT]
		,[CLAIM_PAID_DT]
		,[INJURY_DT]
		,[RX711_REF_NO]
		,[PARTIAL_FILL_STAT_CD]
		,[RX711_DT]
		,[FED_DRUG_CLASS_CD]
		,[NPI_PRESCRBR_QUAL_CD]
		,[NPI_PRESCRBR_NO]
		,[NPI_PHARM_QUAL_CD]
		,[NPI_PHARM_NO]
		,[ROUTE_ADMIN_CD]
		,[CREATEDATE]
		,[LASTUPDATE]
		,[FILE_NAME]
		,[CLAIM_ID_ADJ_TO]
		,[CLAIM_ID_ADJ_FROM]
		,[CLAIM_TYPE]
		,[CLAIM_SUB_TYPE]
		,[CSPD_CAT]
		,[CLAIM_STATUS]
		,[ORIG_DAYS_SUPPLY_CNT]
		,[ORIG_METRIC_QTY]
		,[ORIG_COPAY_AMT]
		,[ORIG_BILLED_AMT]
		,CLAIM_ID
	)
	Select 
		[PROCESSOR_NO]
		,[BATCH_NO]
		,[PHARM_NO]
		,[RX_NO]
		,[FILLED_DT]
		,[NDC_NO]
		,[DRUG_DESC]
		,[NEW_REFILL_CD]
		,[METRIC_QTY]
		,[DAYS_SUPPLY_CNT]
		,[COPAY_AMT]
		,[BILLED_AMT]
		,[PATIENT_FIRST_NM]
		,[PATIENT_LAST_NM]
		,[BIRTH_DT]
		,[SEX_CD]
		,[CARDHOLDER_NO]
		,[RELATION_CD]
		,[GROUP_NO]
		,[DIAG_CD]
		,[CARDHOLDER_FIRST_NM]
		,[CARDHOLDER_LAST_NM]
		,[RX_WRITE_DT]
		,[DAW_PROD_SELECT_CD]
		,[COMPOUND_CD]
		,[DRUG_TYPE_CD]
		,[PRESCRBR_LAST_NM]
		,[UNIT_DOSE_CD]
		,[CLAIM_PAID_REV_CD]
		,[PLAN_DESIG_CD]
		,[ADJCT_DT]
		,[FORMULARY_CD]
		,[GCN_CD]
		,[THERAPY_CLASS_CD]
		,[UCR_AMT]
		,[CLAIM_PAID_DT]
		,[INJURY_DT]
		,[RX711_REF_NO]
		,[PARTIAL_FILL_STAT_CD]
		,[RX711_DT]
		,[FED_DRUG_CLASS_CD]
		,[NPI_PRESCRBR_QUAL_CD]
		,[NPI_PRESCRBR_NO]
		,[NPI_PHARM_QUAL_CD]
		,[NPI_PHARM_NO]
		,[ROUTE_ADMIN_CD]
		,[CREATEDATE]
		,[LASTUPDATE]
		,[FILE_NAME]
		,'' AS [CLAIM_ID_ADJ_TO]
		,'' AS [CLAIM_ID_ADJ_FROM]
		,'M' AS [CLAIM_TYPE]
		,'M' AS [CLAIM_SUB_TYPE]
		,'K' AS [CSPD_CAT]
		,'02' AS [CLAIM_STATUS]
		,0 AS [ORIG_DAYS_SUPPLY_CNT]
		,0 AS [ORIG_METRIC_QTY]
		,0 AS [ORIG_COPAY_AMT]
		,0 AS [ORIG_BILLED_AMT]
		,[RX711_REF_NO] --CLAIM_ID
	From 
		HPXR_STAGE.stage.RX_711
	Where
		CREATEDATE >= @HPXR_MODIFY_DT
		OR LASTUPDATE >= @HPXR_MODIFY_DT
		--[CREATEDATE] >= '1/1/1753'

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	-- Select * From HPXR_STAGE.stage.RX_711_PRELOAD
	-- Select CREATEDATE,LASTUPDATE,Count(*) From HPXR_STAGE.stage.RX_711 Group By CREATEDATE,LASTUPDATE

	-- Inserting Old Records that show they were Reversed
	INSERT INTO HPXR_STAGE.stage.RX_711_PRELOAD
	(
		[PROCESSOR_NO]
		,[BATCH_NO]
		,[PHARM_NO]
		,[RX_NO]
		,[FILLED_DT]
		,[NDC_NO]
		,[DRUG_DESC]
		,[NEW_REFILL_CD]
		,[METRIC_QTY]
		,[DAYS_SUPPLY_CNT]
		,[COPAY_AMT]
		,[BILLED_AMT]
		,[PATIENT_FIRST_NM]
		,[PATIENT_LAST_NM]
		,[BIRTH_DT]
		,[SEX_CD]
		,[CARDHOLDER_NO]
		,[RELATION_CD]
		,[GROUP_NO]
		,[DIAG_CD]
		,[CARDHOLDER_FIRST_NM]
		,[CARDHOLDER_LAST_NM]
		,[RX_WRITE_DT]
		,[DAW_PROD_SELECT_CD]
		,[COMPOUND_CD]
		,[DRUG_TYPE_CD]
		,[PRESCRBR_LAST_NM]
		,[UNIT_DOSE_CD]
		,[CLAIM_PAID_REV_CD]
		,[PLAN_DESIG_CD]
		,[ADJCT_DT]
		,[FORMULARY_CD]
		,[GCN_CD]
		,[THERAPY_CLASS_CD]
		,[UCR_AMT]
		,[CLAIM_PAID_DT]
		,[INJURY_DT]
		,[RX711_REF_NO]
		,[PARTIAL_FILL_STAT_CD]
		,[RX711_DT]
		,[FED_DRUG_CLASS_CD]
		,[NPI_PRESCRBR_QUAL_CD]
		,[NPI_PRESCRBR_NO]
		,[NPI_PHARM_QUAL_CD]
		,[NPI_PHARM_NO]
		,[ROUTE_ADMIN_CD]
		,[CREATEDATE]
		,[LASTUPDATE]
		,[FILE_NAME]
		,[CLAIM_ID_ADJ_TO]
		,[CLAIM_ID_ADJ_FROM]
		,[CLAIM_TYPE]
		,[CLAIM_SUB_TYPE]
		,[CSPD_CAT]
		,[CLAIM_STATUS]
		,[ORIG_DAYS_SUPPLY_CNT]
		,[ORIG_METRIC_QTY]
		,[ORIG_COPAY_AMT]
		,[ORIG_BILLED_AMT]
		,CLAIM_ID
	)
	Select 
		RX.[PROCESSOR_NO]
		,RX.[BATCH_NO]
		,RX.[PHARM_NO]
		,RX.[RX_NO]
		,RX.[FILLED_DT]
		,RX.[NDC_NO]
		,RX.[DRUG_DESC]
		,RX.[NEW_REFILL_CD]
		,RX.[METRIC_QTY]
		,RX.[DAYS_SUPPLY_CNT]
		,RX.[COPAY_AMT]
		,RX.[BILLED_AMT]
		,RX.[PATIENT_FIRST_NM]
		,RX.[PATIENT_LAST_NM]
		,RX.[BIRTH_DT]
		,RX.[SEX_CD]
		,RX.[CARDHOLDER_NO]
		,RX.[RELATION_CD]
		,RX.[GROUP_NO]
		,RX.[DIAG_CD]
		,RX.[CARDHOLDER_FIRST_NM]
		,RX.[CARDHOLDER_LAST_NM]
		,RX.[RX_WRITE_DT]
		,RX.[DAW_PROD_SELECT_CD]
		,RX.[COMPOUND_CD]
		,RX.[DRUG_TYPE_CD]
		,RX.[PRESCRBR_LAST_NM]
		,RX.[UNIT_DOSE_CD]
		,RX.[CLAIM_PAID_REV_CD]
		,RX.[PLAN_DESIG_CD]
		,RX.[ADJCT_DT]
		,RX.[FORMULARY_CD]
		,RX.[GCN_CD]
		,RX.[THERAPY_CLASS_CD]
		,RX.[UCR_AMT]
		,RX.[CLAIM_PAID_DT]
		,RX.[INJURY_DT]
		,RX.[RX711_REF_NO]
		,RX.[PARTIAL_FILL_STAT_CD]
		,RX.[RX711_DT]
		,RX.[FED_DRUG_CLASS_CD]
		,RX.[NPI_PRESCRBR_QUAL_CD]
		,RX.[NPI_PRESCRBR_NO]
		,RX.[NPI_PHARM_QUAL_CD]
		,RX.[NPI_PHARM_NO]
		,RX.[ROUTE_ADMIN_CD]
		,RX.[CREATEDATE]
		,RX.[LASTUPDATE]
		,RX.[FILE_NAME]
		,'' AS [CLAIM_ID_ADJ_TO]
		,'' AS [CLAIM_ID_ADJ_FROM]
		,'M' AS [CLAIM_TYPE]
		,'M' AS [CLAIM_SUB_TYPE]
		,'K' AS [CSPD_CAT]
		,'91' AS [CLAIM_STATUS]
		,0 AS [ORIG_DAYS_SUPPLY_CNT]
		,0 AS [ORIG_METRIC_QTY]
		,0 AS [ORIG_COPAY_AMT]
		,0 AS [ORIG_BILLED_AMT]
		,RX.[RX711_REF_NO] --CLAIM_ID
	From 
		HPXR_STAGE.stage.RX_711 AS RX
		INNER JOIN
			(
				Select RX_NO,NEW_REFILL_CD,FILLED_DT,NDC_NO,RX711_DT,RX711_REF_NO
				From HPXR_STAGE.stage.RX_711
				Where CLAIM_PAID_REV_CD = 'R'
			) AS RV
			ON RX.RX_NO = RV.RX_NO
				AND RX.NEW_REFILL_CD = RV.NEW_REFILL_CD
				AND RX.FILLED_DT = RV.FILLED_DT
				AND RX.NDC_NO = RV.NDC_NO
				AND RX.RX711_DT = RV.RX711_DT
	Where
		RX.[CLAIM_PAID_REV_CD] = 'P'
		AND (RX.CREATEDATE < @HPXR_MODIFY_DT OR RX.LASTUPDATE < @HPXR_MODIFY_DT)
		--AND RX.[CREATEDATE] > '1/1/1753'
		AND RX.RX711_REF_NO NOT IN (Select RX711_REF_NO From HPXR_STAGE.stage.RX_711_PRELOAD)

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	-- Creating Temporary table of linked Reversals with their Original
	IF OBJECT_ID('tempdb..#RX711LINK') IS NOT NULL DROP TABLE #RX711LINK
	Select 
		RX.RX_NO
		,RX.NEW_REFILL_CD
		,RX.FILLED_DT
		,RX.NDC_NO
		,RX.RX711_DT
		,RX.RX711_REF_NO AS [CLAIM_ID_ADJ_FROM]
		,RV.RX711_REF_NO AS [CLAIM_ID_ADJ_TO]
		,RX.[METRIC_QTY] AS ADJ_FROM_METRIC_QTY
		,RV.[METRIC_QTY] AS ADJ_TO_METRIC_QTY
		,RX.[DAYS_SUPPLY_CNT] AS ADJ_FROM_DAYS_SUPPLY_CNT
		,RV.[DAYS_SUPPLY_CNT] AS ADJ_TO_DAYS_SUPPLY_CNT
		,RX.[COPAY_AMT] AS ADJ_FROM_COPAY_AMT
		,RV.[COPAY_AMT] AS ADJ_TO_COPAY_AMT
		,RX.[BILLED_AMT] AS ADJ_FROM_BILLED_AMT
		,RV.[BILLED_AMT] AS ADJ_TO_BILLED_AMT
	Into #RX711LINK
	From 
		HPXR_STAGE.stage.RX_711_PRELOAD AS RX
		INNER JOIN
			(
				Select RX_NO,NEW_REFILL_CD,FILLED_DT,NDC_NO,RX711_DT,RX711_REF_NO,DAYS_SUPPLY_CNT,METRIC_QTY,COPAY_AMT,BILLED_AMT
				From HPXR_STAGE.stage.RX_711
				Where CLAIM_PAID_REV_CD = 'R'
			) AS RV
			ON RX.RX_NO = RV.RX_NO
				AND RX.NEW_REFILL_CD = RV.NEW_REFILL_CD
				AND RX.FILLED_DT = RV.FILLED_DT
				AND RX.NDC_NO = RV.NDC_NO
				AND RX.RX711_DT = RV.RX711_DT
				AND RX.CLAIM_PAID_REV_CD = 'P'

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	-- Updating the Claim Adjusted To
	Update P
	Set [CLAIM_ID_ADJ_TO] = L.[CLAIM_ID_ADJ_TO]
		,[CLAIM_STATUS] = '91' -- Setting the Original to '91' where evidence that it was reversed
		
	From HPXR_STAGE.stage.RX_711_PRELOAD AS P Inner Join #RX711LINK AS L ON P.RX711_REF_NO = L.CLAIM_ID_ADJ_FROM 

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	-- Updating the Claim Adjusted From
	Update P
	Set [CLAIM_ID_ADJ_FROM] = L.[CLAIM_ID_ADJ_FROM]
		,[CLAIM_STATUS] = '91'	-- Setting the Reversal to 91
		,[ORIG_DAYS_SUPPLY_CNT] = ADJ_FROM_DAYS_SUPPLY_CNT
		,[ORIG_METRIC_QTY] = ADJ_FROM_METRIC_QTY
		,[ORIG_COPAY_AMT] = ADJ_FROM_COPAY_AMT
		,[ORIG_BILLED_AMT] = ADJ_FROM_BILLED_AMT
		,COPAY_AMT = ADJ_FROM_COPAY_AMT	--copay amount on reversal is not reflecting the original claim
		,CLAIM_ID = L.CLAIM_ID_ADJ_FROM
	From HPXR_STAGE.stage.RX_711_PRELOAD AS P Inner Join #RX711LINK AS L ON P.RX711_REF_NO = L.CLAIM_ID_ADJ_TO 

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	-- Testing:  
	-- Select * From #RX711LINK Order by RX_NO
	-- Select * From HPXR_STAGE.stage.RX_711_PRELOAD Where RX711_REF_NO IN ('02512308002897','05912317001142')
	-- Select * From HPXR_STAGE.stage.RX_711_PRELOAD Where [CLAIM_ID_ADJ_FROM] <> '' OR [CLAIM_ID_ADJ_TO] <> '' Order By RX_NO,NEW_REFILL_CD,FILLED_DT,NDC_NO,RX711_DT,CLAIM_PAID_REV_CD


--Select RX.*
----Into #TestRx711
--From 
--	HPXR_STAGE.stage.RX_711 AS RX
--	INNER JOIN
--		(
--			Select RX_NO,NEW_REFILL_CD,FILLED_DT,NDC_NO,RX711_DT
--			From HPXR_STAGE.stage.RX_711
--			Where CLAIM_PAID_REV_CD = 'R'
--		) AS RV
--		ON RX.RX_NO = RV.RX_NO
--			AND RX.NEW_REFILL_CD = RV.NEW_REFILL_CD
--			AND RX.FILLED_DT = RV.FILLED_DT
--			AND RX.NDC_NO = RV.NDC_NO
--			AND RX.RX711_DT = RV.RX711_DT
--Order By 
--	RX.RX_NO
--	,RX.NEW_REFILL_CD
--	,RX.FILLED_DT
--	,RX.NDC_NO
--	,RX.RX711_DT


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


IF OBJECT_ID('dbo.PR_POPULATE_STAGE_RX711_PRELOAD') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_STAGE_RX711_PRELOAD >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_STAGE_RX711_PRELOAD >>>'
GO

