-- Logic to Create Working Table
-- =========================================
USE HPXR 
GO
IF OBJECT_ID('dbo.TEMP_CDML_UPDATE') IS NOT NULL
BEGIN
    DROP TABLE dbo.TEMP_CDML_UPDATE
    IF OBJECT_ID('dbo.TEMP_CDML_UPDATE') IS NOT NULL
        PRINT '<<< FAILED DROPPING TABLE dbo.TEMP_CDML_UPDATE >>>'
    ELSE
        PRINT '<<< DROPPED TABLE dbo.TEMP_CDML_UPDATE >>>'
END
GO
Select CF.CLAIM_ID, CF.CLAIM_NUM, CF.ADJ_ALWD_UNITS_OF_SERV_NUM
Into HPXR.dbo.TEMP_CDML_UPDATE
From HPXR.dbo.CLAIM_FACT AS CF
Where 1 = 0
GO
Insert Into HPXR.dbo.TEMP_CDML_UPDATE
Select CDML.CLCL_ID, CDML.CDML_SEQ_NO, CDML.CDML_UNITS_ALLOW 
From FACETS.dbo.CMC_CDML_CL_LINE AS CDML
GO
CREATE UNIQUE CLUSTERED INDEX IX_TEMP_CDML_UPDATE ON HPXR.dbo.TEMP_CDML_UPDATE 
(CLAIM_ID ASC,CLAIM_NUM ASC)
GO
CREATE UNIQUE NONCLUSTERED INDEX IX_TEMP_CDML_UPDATE ON HPXR.dbo.CLAIM_FACT 
(CLAIM_ID ASC,CLAIM_NUM ASC)
GO

-- Testing:  Select Top 50 * From HPXR.dbo.TEMP_CDML_UPDATE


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

select @MinLoopCount = MIN(CLAIM_KEY), @MaxLoopCount = MAX(CLAIM_KEY) from HPXR.dbo.CLAIM_FACT where CLAIM_KEY <> 0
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
	Set ADJ_ALWD_UNITS_OF_SERV_NUM = CDML.ADJ_ALWD_UNITS_OF_SERV_NUM
	From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
	Where CF.CLAIM_KEY Between @MinBatchCount And @MaxBatchCount

	-- Testing Select
--	Select Count(*) --CDML.CLCL_ID, CDML.CDML_SEQ_NO, CDML.CDML_UNITS_ALLOW
--	From HPXR.dbo.CLAIM_FACT AS CF Inner Join HPXR.dbo.TEMP_CDML_UPDATE AS CDML
--		  On CF.CLAIM_ID = CDML.CLAIM_ID And CF.CLAIM_NUM = CDML.CLAIM_NUM
--	Where CF.CLAIM_KEY Between @MinBatchCount And @MaxBatchCount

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

