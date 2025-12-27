
-- Dental: Selecting Records to Update
--Select
--	 CF.CLAIM_ID
--	,CF.CLAIM_NUM
--	,CF.PAT_TOT_LIAB_AMT
--	,CF.PAT_LIAB_DSALWD_AMT
--	,CDDL.CLCL_ID
--	,CDDL.CDDL_SEQ_NO
--	,CDDL.CDDL_TOT_PA_LIAB
--	,CDDL.CDDL_DIS_PA_LIAB
--From 
--	HPXR.dbo.CLAIM_FACT AS CF
--	 Inner Join FACETS.dbo.CMC_CDDL_CL_LINE AS CDDL
--		ON CF.CLAIM_ID = CDDL.CLCL_ID AND CF.CLAIM_NUM = CDDL.CDDL_SEQ_NO
--Where
--	 CDDL.CDDL_TOT_PA_LIAB > 0 OR CDDL.CDDL_DIS_PA_LIAB > 0
--GO

-- Dental: Update Statement
Print ''
Print 'Dental Patient Liability Update Started....'
Print ''
GO
Update HPXR.dbo.CLAIM_FACT
Set PAT_TOT_LIAB_AMT = CDDL.CDDL_TOT_PA_LIAB,
	PAT_LIAB_DSALWD_AMT = CDDL.CDDL_DIS_PA_LIAB,
	ADJ_PAT_TOT_LIAB_AMT = CDDL.CDDL_TOT_PA_LIAB,
	ADJ_PAT_LIAB_DSALWD_AMT = CDDL.CDDL_DIS_PA_LIAB
From 
	HPXR.dbo.CLAIM_FACT AS CF
	 Inner Join FACETS.dbo.CMC_CDDL_CL_LINE AS CDDL
		ON CF.CLAIM_ID = CDDL.CLCL_ID AND CF.CLAIM_NUM = CDDL.CDDL_SEQ_NO
Where
	 CDDL.CDDL_TOT_PA_LIAB > 0 OR CDDL.CDDL_DIS_PA_LIAB > 0
GO
Print ''
Print 'Dental Patient Liability Update Complete....'
Print ''
GO


-- =================================================
-- =================================================
-- =================================================

-- Medical: Selecting Records to Update
--Select
--	 CF.CLAIM_ID
--	,CF.CLAIM_NUM
--	,CF.PAT_TOT_LIAB_AMT
--	,CF.PAT_LIAB_DSALWD_AMT
--	,CDML.CLCL_ID
--	,CDML.CDML_SEQ_NO
--	,CDML.CDML_TOT_PA_LIAB
--	,CDML.CDML_DIS_PA_LIAB
--From 
--	HPXR.dbo.CLAIM_FACT AS CF
--	 Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CDML
--		ON CF.CLAIM_ID = CDML.CLCL_ID AND CF.CLAIM_NUM = CDML.CDML_SEQ_NO
--Where
--	(CDML.CDML_TOT_PA_LIAB > 0 OR CDML.CDML_DIS_PA_LIAB > 0)
--	AND CF.PAT_TOT_LIAB_AMT <> CDML.CDML_TOT_PA_LIAB
--	AND CF.PAT_LIAB_DSALWD_AMT <> CDML.CDML_DIS_PA_LIAB
--GO

-- Medical: Update Statement


-- Medical: Update Logic for SRVC_CAT_KEY

Print ''
Print 'Medical Patient Liability Update Started....'
Print ''
GO

-- Logic to Create Working Table
-- =========================================
USE HPXR 
GO
IF OBJECT_ID('dbo.TEMP_CDML_UPDATE') IS NOT NULL
BEGIN
    DROP TABLE dbo.TEMP_CDML_UPDATE
    IF OBJECT_ID('dbo.AA_PROV_NOT_FOUND') IS NOT NULL
        PRINT '<<< FAILED DROPPING TABLE dbo.TEMP_CDML_UPDATE >>>'
    ELSE
        PRINT '<<< DROPPED TABLE dbo.TEMP_CDML_UPDATE >>>'
END
GO
Select CF.CLAIM_ID, CF.CLAIM_NUM, CF.PAT_TOT_LIAB_AMT, CF.PAT_LIAB_DSALWD_AMT
Into HPXR.dbo.TEMP_CDML_UPDATE 
From HPXR.dbo.CLAIM_FACT AS CF 
Where 1 = 0
GO
Insert Into HPXR.dbo.TEMP_CDML_UPDATE
Select Distinct CDML.CLCL_ID, CDML.CDML_SEQ_NO, CDML.CDML_TOT_PA_LIAB, CDML.CDML_DIS_PA_LIAB
From 
	HPXR.dbo.CLAIM_FACT AS CF
	 Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CDML
		ON CF.CLAIM_ID = CDML.CLCL_ID AND CF.CLAIM_NUM = CDML.CDML_SEQ_NO
Where
	 CDML.CDML_TOT_PA_LIAB > 0 OR CDML.CDML_DIS_PA_LIAB > 0
GO
CREATE UNIQUE CLUSTERED INDEX IX_TEMP_CDML_UPDATE ON HPXR.dbo.TEMP_CDML_UPDATE 
(CLAIM_ID ASC,CLAIM_NUM ASC)
GO
CREATE UNIQUE NONCLUSTERED INDEX IX_TEMP_CDML_UPDATE ON HPXR.dbo.CLAIM_FACT 
(CLAIM_ID ASC,CLAIM_NUM ASC)
GO

-- Testing:  Select * From HPXR.dbo.TEMP_CDML_UPDATE


---- Update Logic While Loop Solution
---- ================================
--declare 
--	@Key1 as nvarchar(20)
--	,@Key2 as nvarchar(20)
--	,@count as int
--	,@rowcount as int
--	,@MinBatchCount as int
--	,@MaxBatchCount as int
--	,@MaxBatchCountOld as int
--	,@MinLoopCount as int
--	,@MaxLoopCount as int
--	,@BatchCount as int
--
--Select @MinLoopCount = MIN(CLAIM_KEY), @MaxLoopCount = MAX(CLAIM_KEY) 
----from HPXR.dbo.CLAIM_FACT where CLAIM_KEY <> 0
--From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
--		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
--
--select @MinLoopCount, @MaxLoopCount
--
--select @MinBatchCount = @MinLoopCount
--select @MaxBatchCountOld = @MinLoopCount
--select @MaxBatchCount = @MinLoopCount + 500000
--
--while @MinBatchCount <= @MaxLoopCount
-- begin
--    -- Get the start Key and End key value for the current batch into variables
--    select @MinBatchCount = @MaxBatchCountOld
--	Select @MaxBatchCount = @MinBatchCount + 500000
--
--    -- Do the update for the above Key range
--	Update HPXR.dbo.CLAIM_FACT
--	Set PAT_TOT_LIAB_AMT = CDML.PAT_TOT_LIAB_AMT,
--		PAT_LIAB_DSALWD_AMT = CDML.PAT_LIAB_DSALWD_AMT,
--		ADJ_PAT_TOT_LIAB_AMT = CDML.PAT_TOT_LIAB_AMT,
--		ADJ_PAT_LIAB_DSALWD_AMT = CDML.PAT_LIAB_DSALWD_AMT
--	From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
--		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
--	Where CF.CLAIM_KEY Between @MinBatchCount And @MaxBatchCount 
--
--	-- Testing Select
----	Select Count(*) --CDML.CLCL_ID, CDML.CDML_SEQ_NO
----	From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
----		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
----	Where CF.CLAIM_KEY Between @MinBatchCount And @MaxBatchCount  -- AND CF.SRVC_CAT_KEY <> CDML.SRVC_CAT_KEY
--
----	Select CDML.CLAIM_ID, CDML.CLAIM_NUM, CDML.SRVC_CAT_KEY, CF.SRVC_CAT_KEY
----	From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
----		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
----	Where CF.SRVC_CAT_KEY <> CDML.SRVC_CAT_KEY
--
--    -- Reflect progress table to check the progress
--    Select 
--		@MinLoopCount AS MinClaimKey
--		,@MaxLoopCount AS MaxClaimKey
--		,@MinBatchCount AS MinBatchRecordCount
--		,@MaxBatchCount AS MaxBatchRecordCount
--		,(1.0*(@MaxBatchCount-@MinLoopCount))/(1.0*(@MaxLoopCount-@MinLoopCount))*100 AS PercentDone
--		,Getdate() AS EndOfBatch
--
--	Select @MaxBatchCountOld = @MaxBatchCount +1
-- end
--GO
--
---- Cleanup
---- =========================================
--Drop index CLAIM_FACT.IX_TEMP_CDML_UPDATE
--GO
--Drop Table HPXR.dbo.TEMP_CDML_UPDATE
--GO


-- Cursor Solution:
-- ================

DECLARE 
	@Key1 as nvarchar(20)
	,@Key2 as nvarchar(20)
	,@count as int
	,@rowcount as int
	,@MinBatchCount as int
	,@MaxBatchCount as int
	,@MaxBatchCountOld as int
	,@MinLoopCount as int
	,@MaxLoopCount as int
	,@BatchCount as int
	,@BatchClaimCount as int
	,@TotalBatchCount as int
	,@CLAIM_ID varchar(20)
	,@MIN_CLAIM_ID varchar(20)
	,@MAX_CLAIM_ID varchar(20)
	,@END_CLAIM_ID varchar(20)

DECLARE PL CURSOR FOR
SELECT CLAIM_ID FROM HPXR.dbo.TEMP_CDML_UPDATE ORDER BY CLAIM_ID

OPEN PL

FETCH NEXT FROM PL INTO @CLAIM_ID

SELECT @TotalBatchCount = (Select Count(*) From HPXR.dbo.TEMP_CDML_UPDATE)
SELECT @END_CLAIM_ID = (Select MAX(CLAIM_ID) From HPXR.dbo.TEMP_CDML_UPDATE)
SET @BatchCount = 1
SET @BatchClaimCount = 0
SET @MIN_CLAIM_ID = @CLAIM_ID

WHILE @@FETCH_STATUS = 0
	BEGIN

		WHILE @BatchCount < 10000 AND @CLAIM_ID < @END_CLAIM_ID
			BEGIN
				FETCH NEXT FROM PL INTO @CLAIM_ID
				SET @BatchCount = @BatchCount + 1
			END
		
		SET @MAX_CLAIM_ID = @CLAIM_ID
		SET @BatchClaimCount = @BatchClaimCount + @BatchCount

		Update HPXR.dbo.CLAIM_FACT
		Set PAT_TOT_LIAB_AMT = CDML.PAT_TOT_LIAB_AMT,
			PAT_LIAB_DSALWD_AMT = CDML.PAT_LIAB_DSALWD_AMT,
			ADJ_PAT_TOT_LIAB_AMT = CDML.PAT_TOT_LIAB_AMT,
			ADJ_PAT_LIAB_DSALWD_AMT = CDML.PAT_LIAB_DSALWD_AMT
		From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
			  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
		Where CF.CLAIM_ID Between @MIN_CLAIM_ID And @MAX_CLAIM_ID 

		-- Reflect progress table to check the progress
		Select 
			@MIN_CLAIM_ID AS MinBatchClaimID
			,@MAX_CLAIM_ID AS MaxBatchClaimID
			,@BatchClaimCount As BatchClaimCount
			,@TotalBatchCount As TotalClaimCount
			,(1.0*(@TotalBatchCount-@BatchClaimCount))/(1.0*(@TotalBatchCount))*100 AS PercentDone
			,Getdate() AS EndOfBatch
		
		FETCH NEXT FROM PL INTO @CLAIM_ID
		SET @MIN_CLAIM_ID = @CLAIM_ID
		SET @BatchCount = 1

	END

CLOSE PL
DEALLOCATE PL


-- Cleanup
-- =========================================
Drop index CLAIM_FACT.IX_TEMP_CDML_UPDATE
GO
Drop Table HPXR.dbo.TEMP_CDML_UPDATE
GO




