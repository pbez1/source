USE HPXR


--Insert non null Text records
--~10,142,952
INSERT INTO INSIGHT_FACT_TEMP
select *
from INSIGHT_FACT
where 
	INSIGHT_KEY in (9,65)	--Risk Category (text), Highest HCC
	and
	RESULT_TEXT IS NOT NULL
	and
	RESULT_TERM_DT >= '2017-12-15'

--Insert non null Result Number Records for Risk Scores
--~10,836,181
INSERT INTO INSIGHT_FACT_TEMP
select *
from INSIGHT_FACT
where 
	INSIGHT_KEY in (7,8)	--risk scores, retain not null values (risk score of 0 shoudl be kept, if risk score wasn't avail it woudl be null)
	and
	RESULT_NBR is not null
	and
	RESULT_TERM_DT >= '2017-12-15'