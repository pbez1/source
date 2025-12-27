use HPXR

declare @INSIGHT_KEY int
set @INSIGHT_KEY = -1

DECLARE insightCursor CURSOR FOR  
SELECT INSIGHT_KEY
from INSIGHT_DIM
where INSIGHT_KEY between 63 and 64	--Hedis and QIM Gaps (NUM, DEN)
--63, 2488623
--64, 1731680

OPEN insightCursor   
FETCH NEXT FROM insightCursor INTO @INSIGHT_KEY   

WHILE @@FETCH_STATUS = 0   
BEGIN  
	print 'Start:'
	print getdate()
	print 'INSIGHT_KEY:'
	print @INSIGHT_KEY
	
	print 'Records Inserted:'
	INSERT INTO [dbo].[INSIGHT_FACT_TEMP]
	select *
	from INSIGHT_FACT i
	where
		INSIGHT_KEY = @INSIGHT_KEY
		and
		i.RESULT_TERM_DT >= '2017-12-15'
		and
		RESULT_DEN <> 0

	FETCH NEXT FROM insightCursor INTO @INSIGHT_KEY  
	print 'End:' 
	print getdate()
END
	
	--231,923,845

CLOSE insightCursor   
DEALLOCATE insightCursor 