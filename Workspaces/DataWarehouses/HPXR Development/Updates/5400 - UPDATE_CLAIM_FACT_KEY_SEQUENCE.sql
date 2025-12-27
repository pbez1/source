USE HPXR
GO
-- Run 5400 scripts in this order: 
-- 1 Run 5400 - ALTER_TABLE_CLAIM_FACT_ADD_CLAIM_FACT_KEY.sql
-- 2 Run 5400 - UPDATE_CLAIM_FACT_KEY_SEQUENCE.sql
-- 3 Run 5400 - CHANGE_CLAIM_FACT_PK_AND_ADD_AK.sql

/*******************************************************************
Created on: 02/17/2016
Created by: Carol Rucker
Purpose:	Populate new CLAIM_FACT_KEY column. After initial 
			population the column will be populated with and
			Informatica sequence number in the ETL process.
*******************************************************************/
--------------------------------------------------------------------
--- Tempory index for initial population of CLAIM_FACT_KEY
--- Drop the index at the end of the script
--- Can't set index to unique before it is populated because will get dup key err
--- back on NULL. 
--- CREATE unique INDEX TEMP_IDX_CLAIM_FACT_KEY ON HPXR.dbo.CLAIM_FACT(CLAIM_FACT_KEY)
--- Drop and recreate as unique after column is populated to verify uniqueness --
--- then drop the temp index

--DROP INDEX TEMP_IDX_CLAIM_FACT_KEY ON HPXR.dbo.CLAIM_FACT
--- Recording QA Times
--- Time to create index in Proj Dev: 4:34
	-- QA: 2:21
	-- Reporting DEV:  11:11 minutes
	-- QA Unique: 6:25
	-- Reporting Dev 4:30 Minutes
-------------------------------------------------------------------------------

-- Time to run script in Proj Dev: 1:26:50
-- QA: 00:39:05
-- Reporting DEV: 1:18 hours

SET NOCOUNT ON

DECLARE @MaxClaimFactKey BIGINT,
@RowsToUpdate INT = 50000,
@RowCount INT 

BEGIN TRY

	SELECT @MaxClaimFactKey = ISNULL(MAX(CLAIM_FACT_KEY),0)
	FROM HPXR.dbo.CLAIM_FACT
	WHERE CLAIM_FACT_KEY IS NOT NULL


	WHILE 1=1

	BEGIN

			UPDATE CF
			SET CLAIM_FACT_KEY = RN.CLAIM_FACT_KEY
			FROM HPXR.dbo.CLAIM_FACT CF
			JOIN
			(
				SELECT TOP (@RowsToUpdate)
					CLAIM_ID,
					CLAIM_NUM,
					CLAIM_FACT_KEY = ROW_NUMBER() OVER (ORDER BY CLAIM_ID, CLAIM_NUM) + @MaxClaimFactKey
				FROM HPXR.dbo.CLAIM_FACT CF
				WHERE CLAIM_FACT_KEY IS NULL	
			) RN ON CF.CLAIM_ID = RN.CLAIM_ID
				AND	 CF.CLAIM_NUM = RN.CLAIM_NUM

			SET @RowCount = @@ROWCOUNT



			-- Exit loop if there's nothing left to update
			IF @RowCount = 0 
			BREAK

			SELECT 
			@MaxClaimFactKey = MAX(CLAIM_FACT_KEY) 
			FROM HPXR.dbo.CLAIM_FACT CF
			WHERE CLAIM_FACT_KEY IS NOT NULL
	END
END TRY
BEGIN CATCH
	SELECT 
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_SEVERITY() AS ErrorSeverity,
        ERROR_STATE() as ErrorState,
        ERROR_PROCEDURE() as ErrorProcedure,
        ERROR_LINE() as ErrorLine,
        ERROR_MESSAGE() as ErrorMessage;

	ROLLBACK TRAN

END CATCH

/*
-------------------------------------------------------------------------------------
-- verify CLAIM_FACT_KEY is orderd the same as the primary key (CLAIM_ID,CLAIM_NUM)
-------------------------------------------------------------------------------------
SELECT TOP 1000
	CLAIM_ID,
	CLAIM_NUM,
	CLAIM_FACT_KEY
FROM CLAIM_FACT
WHERE CLAIM_FACT_KEY IS NOT NULL
ORDER BY CLAIM_ID,CLAIM_NUM

-------------------------------------------------------------
-- verify no breaks in numbering
-------------------------------------------------------------
SELECT COUNT(*),MAX(CLAIM_FACT_KEY)
FROM CLAIM_FACT
WHERE CLAIM_FACT_KEY IS NOT NULL

--26,900,000
*/

/*
--------------------------------------------------------
--Drop the temporary index
--------------------------------------------------------

*/