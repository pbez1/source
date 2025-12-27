USE HPXR

IF OBJECT_ID('dbo.spInsightDeleteNonCurrent12Months') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightDeleteNonCurrent12Months
    IF OBJECT_ID('dbo.spInsightDeleteNonCurrent12Months') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightDeleteNonCurrent12Months >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightDeleteNonCurrent12Months >>>'
END
go

CREATE PROCEDURE dbo.spInsightDeleteNonCurrent12Months  

AS
/* test

exec spInsightDeleteNonCurrent12Months

*/
-- ============================================================================
-- Auth:    James Hanson
-- Date:    2019-03-08
-- Desc:    Delete non current records > 1 years old from INSIGHT_RESULT and INSIGHT_FACT
--          
-- Modifications:
-- Date			Name			Description
-- 2019-03-08	James Hanson	Created sproc to cleanup Non Current Records > 1 years old
--
-- ============================================================================


BEGIN

    --SET NOCOUNT ON

	
	declare @deleteDate datetime = dateadd(yy,-1,getdate())

	drop table if exists #DeleteMe

	create table #DeleteMe
	(
		SYSID int identity(1,1)
		,INSIGHT_FACT_KEY bigint
		,INSIGHT_SRCKEY bigint
	)



	INSERT INTO #DeleteMe
	select INSIGHT_FACT_KEY,INSIGHT_SRCKEY
	from INSIGHT_FACT
	where 
		IS_CURRENT_IND = 'N'
		and
		RESULT_TERM_DT < @deleteDate

	create clustered index PK_DeleteMe on #DeleteMe(SYSID)
	create nonclustered index IX01_DeleteMe on #DeleteMe(INSIGHT_FACT_KEY)
	create nonclustered index IX02_DeleteMe on #DeleteMe(INSIGHT_SRCKEY)


	--delete 1 million records at a time to avoid filling up the transaction log
	declare @SYSID_Start int
		,@SYSID_End int
		,@SYSID_EOF int

	set @SYSID_Start = 1
	set @SYSID_End = 1000000
	set @SYSID_EOF = (select count(*) from #DeleteMe)

	WHILE @SYSID_Start <= @SYSID_EOF
	BEGIN

		print convert(varchar,@SYSID_Start) + ' - ' + convert(varchar,@SYSID_End)

		delete INSIGHT_RESULT
		--select count(*)
		from HPXR_STAGE.stage.INSIGHT_RESULT
			join #DeleteMe del
				on INSIGHT_RESULT.INSIGHT_RESULT_SYSID = del.INSIGHT_SRCKEY
		where
			del.SYSID between @SYSID_Start and @SYSID_End

		delete INSIGHT_FACT
		from HPXR.dbo.INSIGHT_FACT
			join #DeleteMe del
				on INSIGHT_FACT.INSIGHT_FACT_KEY = del.INSIGHT_FACT_KEY
		where
			del.SYSID between @SYSID_Start and @SYSID_End

		set @SYSID_Start = @SYSID_Start + 1000000
		set @SYSID_End = @SYSID_End + 1000000

	
	END
	
END
GO

IF OBJECT_ID('dbo.spInsightDeleteNonCurrent12Months') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.spInsightDeleteNonCurrent12Months >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightDeleteNonCurrent12Months >>>'
go

