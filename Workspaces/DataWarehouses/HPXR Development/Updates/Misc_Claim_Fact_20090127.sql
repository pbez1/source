
-- Dental: Selecting Records to Update
--Select
--	 CF.CLAIM_ID
--	,CF.CLAIM_NUM
--	,CF.SRVC_CAT_KEY
--	,SCD.SRVC_CAT_CD
--	,CDDL.CLCL_ID
--	,CDDL.CDDL_SEQ_NO
--	,CDDL.CGCG_ID
--	,SCD1.SRVC_CAT_KEY
--From 
--	HPXR.dbo.CLAIM_FACT AS CF
--	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD
--		ON CF.SRVC_CAT_KEY = SCD.SRVC_CAT_KEY
--	 Inner Join FACETS.dbo.CMC_CDDL_CL_LINE AS CDDL
--		ON CF.CLAIM_ID = CDDL.CLCL_ID AND CF.CLAIM_NUM = CDDL.CDDL_SEQ_NO
--	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD1
--		ON CDDL.CGCG_ID = SCD1.SRVC_CAT_CD
--Where
--	CF.SRVC_CAT_KEY <> SCD1.SRVC_CAT_KEY
--GO

-- Dental: Update Statement
Update HPXR.dbo.CLAIM_FACT
Set SRVC_CAT_KEY = SCD1.SRVC_CAT_KEY
From 
	HPXR.dbo.CLAIM_FACT AS CF
	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD
		ON CF.SRVC_CAT_KEY = SCD.SRVC_CAT_KEY
	 Inner Join FACETS.dbo.CMC_CDDL_CL_LINE AS CDDL
		ON CF.CLAIM_ID = CDDL.CLCL_ID AND CF.CLAIM_NUM = CDDL.CDDL_SEQ_NO
	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD1
		ON CDDL.CGCG_ID = SCD1.SRVC_CAT_CD
Where
	CF.SRVC_CAT_KEY <> SCD1.SRVC_CAT_KEY
GO

--Select *
--From HPXR.dbo.SERVICE_CAT_DIM
--Where SRVC_CAT_KEY = 10791


-- =================================================
-- =================================================
-- =================================================

-- Medical: Selecting Records to Update
--Select
--	 CF.CLAIM_ID
--	,CF.CLAIM_NUM
--	,CF.SRVC_CAT_KEY
--	,SCD.SRVC_CAT_CD
--	,CDML.CLCL_ID
--	,CDML.CDML_SEQ_NO
--	,CDML.CDML_SEPY_ACCT_CAT
--	,SCD1.SRVC_CAT_KEY
--From 
--	HPXR.dbo.CLAIM_FACT AS CF
--	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD
--		ON CF.SRVC_CAT_KEY = SCD.SRVC_CAT_KEY
--	 Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CDML
--		ON CF.CLAIM_ID = CDML.CLCL_ID AND CF.CLAIM_NUM = CDML.CDML_SEQ_NO
--	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD1
--		ON CDML.CDML_SEPY_ACCT_CAT = SCD1.SRVC_CAT_CD
--Where
--	CF.SRVC_CAT_KEY <> SCD1.SRVC_CAT_KEY
--GO

-- Medical: Update Statement
--Update HPXR.dbo.CLAIM_FACT
--Set SRVC_CAT_KEY = SCD1.SRVC_CAT_KEY
--From 
--	HPXR.dbo.CLAIM_FACT AS CF
--	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD
--		ON CF.SRVC_CAT_KEY = SCD.SRVC_CAT_KEY
--	 Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CDML
--		ON CF.CLAIM_ID = CDML.CLCL_ID AND CF.CLAIM_NUM = CDML.CDML_SEQ_NO
--	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD1
--		ON CDML.CDML_SEPY_ACCT_CAT = SCD1.SRVC_CAT_CD
--Where
--	CF.SRVC_CAT_KEY <> SCD1.SRVC_CAT_KEY
--GO


-- Medical: Update Logic for SRVC_CAT_KEY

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
Select CF.CLAIM_ID, CF.CLAIM_NUM, SCD.SRVC_CAT_KEY, SCD.SRVC_CAT_CD
Into HPXR.dbo.TEMP_CDML_UPDATE 
From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD ON CF.SRVC_CAT_KEY = SCD.SRVC_CAT_KEY
Where 1 = 0
GO
Insert Into HPXR.dbo.TEMP_CDML_UPDATE
Select Distinct CDML.CLCL_ID, CDML.CDML_SEQ_NO, SCD.SRVC_CAT_KEY, CDML.CDML_SEPY_ACCT_CAT 
From 
	FACETS.dbo.CMC_CDML_CL_LINE AS CDML 
	  Left Join HPXR.dbo.SERVICE_CAT_DIM AS SCD 
		ON CDML.CDML_SEPY_ACCT_CAT = SCD.SRVC_CAT_CD
--	  Inner Join 
--		(
--			Select
--				-- CF.CLAIM_ID
--				--,CF.CLAIM_NUM
--				--,CF.SRVC_CAT_KEY
--				--,SCD.SRVC_CAT_CD
--				CDML.CLCL_ID
--				,CDML.CDML_SEQ_NO
--				--,CDML.CDML_SEPY_ACCT_CAT
--				--,SCD1.SRVC_CAT_KEY
--			From 
--				HPXR.dbo.CLAIM_FACT AS CF
--				 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD
--					ON CF.SRVC_CAT_KEY = SCD.SRVC_CAT_KEY
--				 Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CDML
--					ON CF.CLAIM_ID = CDML.CLCL_ID AND CF.CLAIM_NUM = CDML.CDML_SEQ_NO
--				 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD1
--					ON CDML.CDML_SEPY_ACCT_CAT = SCD1.SRVC_CAT_CD
--			Where
--				CF.SRVC_CAT_KEY <> SCD1.SRVC_CAT_KEY
--		) AS LIMITCLMS
--		ON CDML.CLCL_ID = LIMITCLMS.CLCL_ID  AND CDML.CDML_SEQ_NO = LIMITCLMS.CDML_SEQ_NO 
--Where CDML.CDML_SEPY_ACCT_CAT <> ''
GO
CREATE UNIQUE CLUSTERED INDEX IX_TEMP_CDML_UPDATE ON HPXR.dbo.TEMP_CDML_UPDATE 
(CLAIM_ID ASC,CLAIM_NUM ASC)
GO
CREATE UNIQUE NONCLUSTERED INDEX IX_TEMP_CDML_UPDATE ON HPXR.dbo.CLAIM_FACT 
(CLAIM_ID ASC,CLAIM_NUM ASC)
GO

-- Testing:  Select * From HPXR.dbo.TEMP_CDML_UPDATE


-- Update Logic Loop
-- =========================================
declare 
	@Key1 as nvarchar(20)
	,@Key2 as nvarchar(20)
	,@count as int
	,@rowcount as int
	,@MinBatchCount as int
	,@MaxBatchCount as int
	,@MaxBatchCountOld as int
	,@MinLoopCount as int
	,@MaxLoopCount as int

Select @MinLoopCount = MIN(CLAIM_KEY), @MaxLoopCount = MAX(CLAIM_KEY) 
--from HPXR.dbo.CLAIM_FACT where CLAIM_KEY <> 0
From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
	Where CF.SRVC_CAT_KEY <> CDML.SRVC_CAT_KEY

select @MinLoopCount, @MaxLoopCount

select @MinBatchCount = @MinLoopCount
select @MaxBatchCountOld = @MinLoopCount
select @MaxBatchCount = @MinLoopCount + 10000

while @MinBatchCount <= @MaxLoopCount
 begin
    -- Get the start Key and End key value for the current batch into variables
    select @MinBatchCount = @MaxBatchCountOld
	Select @MaxBatchCount = @MinBatchCount + 10000

    -- Do the update for the above Key range
	Update HPXR.dbo.CLAIM_FACT
	Set SRVC_CAT_KEY = CDML.SRVC_CAT_KEY
	From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
	Where CF.CLAIM_KEY Between @MinBatchCount And @MaxBatchCount -- AND CF.SRVC_CAT_KEY <> CDML.SRVC_CAT_KEY

	-- Testing Select
--	Select Count(*) --CDML.CLCL_ID, CDML.CDML_SEQ_NO
--	From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
--		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
--	Where CF.CLAIM_KEY Between @MinBatchCount And @MaxBatchCount  -- AND CF.SRVC_CAT_KEY <> CDML.SRVC_CAT_KEY

--	Select CDML.CLAIM_ID, CDML.CLAIM_NUM, CDML.SRVC_CAT_KEY, CF.SRVC_CAT_KEY
--	From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
--		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
--	Where CF.SRVC_CAT_KEY <> CDML.SRVC_CAT_KEY

    -- Reflect progress table to check the progress
    Select 
		@MinLoopCount AS MinClaimKey
		,@MaxLoopCount AS MaxClaimKey
		,@MinBatchCount AS MinBatchRecordCount
		,@MaxBatchCount AS MaxBatchRecordCount
		,(1.0*(@MaxBatchCount-@MinLoopCount))/(1.0*(@MaxLoopCount-@MinLoopCount))*100 AS PercentDone
		,Getdate() AS EndOfBatch

	Select @MaxBatchCountOld = @MaxBatchCount +1
 end
GO

-- Cleanup
-- =========================================
Drop index CLAIM_FACT.IX_TEMP_CDML_UPDATE
GO
Drop Table HPXR.dbo.TEMP_CDML_UPDATE
GO


