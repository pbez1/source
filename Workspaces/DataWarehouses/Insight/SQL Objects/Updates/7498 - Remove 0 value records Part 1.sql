use HPXR

--truncate table INSIGHT_FACT_TEMP

select count(*)
from INSIGHT_FACT_TEMP

declare @INSIGHT_KEY int
set @INSIGHT_KEY = -1

DECLARE insightCursor CURSOR FOR  
SELECT INSIGHT_KEY
from INSIGHT_DIM
--where INSIGHT_KEY between 26 and 27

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
		RESULT_NBR <> 0
		and 
		INSIGHT_KEY not in (7,8)	--Risk Scores, loaded in prior (0s okay)
		and 
		INSIGHT_KEY not in (9,65)	--Risk Category (text), Highest HCC
		and 
		INSIGHT_KEY not in (63,64)	--Hedis and QIM Gaps (NUM, DEN)

	FETCH NEXT FROM insightCursor INTO @INSIGHT_KEY  
	print 'End:' 
	print getdate()
END
	
	--231,923,845

CLOSE insightCursor   
DEALLOCATE insightCursor 