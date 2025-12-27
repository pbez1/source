USE HPXR
GO
/*
Created on: 06/30/2016
Created by: Milob
Purpose: For MATRIX-MA files, update SERVICE_DT_KEY to the COLLECTION_DATE
			to fix an incorrect mapping. The downstream fix was made to 
			the SSIS package: Matrix_File_Import.dtsx that loads
			HPXR.stage.MATRIX_MA_LAB SERVICE_DATE converted COLLECTION_DATE to date value. 
			SERVICE_DATE is loaded into the EMR_GENERIC table which requires a date value.
			EMR_SERVICE_FACT.SERVICE_DT_KEY requires an int value so updating it directly
			with COLLECTION_DATE

*/

-----------------------------------------------------------
-- First query AUDIT_DIM and get the most recent good
-- AUDIT_KEY for s_m_EMR_SERVICE_FACT
-- Update the UPD_AUDIT_KEY with this value in the update query
-----------------------------------------------------------

--SELECT TOP 2
--	  [AUDIT_KEY]
--      ,[JOB_NAME]
--      ,[RUN_DT]
--      ,[INSERTED]
--      ,[UPDATED]
--      ,[DELETED]
--      ,[ERRORS]
--      ,[RUN_TIME]
--      ,[LAST_RUN_IND]
--      ,[STATUS]
--  FROM [HPXR].[dbo].[AUDIT_DIM]
--  WHERE JOB_NAME LIKE 's_m_EMR_SERVICE_FACT'
--  --AND STATUS = 'COMPLETE'
--  ORDER BY RUN_DT DESC
/*
DECLARE @AuditKey INT = 1854923
UPDATE SF
SET SERVICE_DT_KEY = MA.COLLECTION_DATE,
	UPD_AUDIT_KEY = @AuditKey
FROM [HPXR].[dbo].[EMR_SERVICE_FACT] SF
JOIN HPXR.dbo.EMR_SOURCE_DIM SD
ON SF.EMR_SOURCE_KEY = SD.EMR_SOURCE_KEY
JOIN HPXR.stage.MATRIX_MA_LAB MA
ON SF.EMR_SRCKEY = MA.ACCESSION_NUMBER  
AND SF.EMR_RECORD_NUM =  MA.ACCESSION_NUMBER
WHERE SD.SOURCE_CD = 'MATRIXLAB' -- 762
AND MA.LOINC_CD <> '0' -- 762
*/