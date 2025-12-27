use ReportAux

select *
from EM_MeasureResult
where Measure_Result_sysid between 41 and 46


UPDATE EM_MeasureResult
set NumeratorValue =11
	,DenominatorValue = 471
where Measure_Result_sysid = 41

UPDATE EM_MeasureResult
set NumeratorValue = 9
	,DenominatorValue = 502
where Measure_Result_sysid = 42

UPDATE EM_MeasureResult
set NumeratorValue = 429
	,DenominatorValue = 471
where Measure_Result_sysid = 43

UPDATE EM_MeasureResult
set NumeratorValue = 407
	,DenominatorValue = 502
where Measure_Result_sysid = 44

UPDATE EM_MeasureResult
set NumeratorValue = 471
	,DenominatorValue = 1 
where Measure_Result_sysid = 45

UPDATE EM_MeasureResult
set NumeratorValue = 502
	,DenominatorValue = 1
where Measure_Result_sysid = 46


select *
from EM_MeasureResult
where Measure_Result_sysid between 41 and 46



/*
41	4
42	5
43	3
44	2
45	23
46	22
*/