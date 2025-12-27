use ReportAux

select *
from EM_MeasureResult
where Measure_Result_sysid between 29 and 34


UPDATE EM_MeasureResult
set NumeratorValue = 21
	,DenominatorValue = 501 
where Measure_Result_sysid = 29

UPDATE EM_MeasureResult
set NumeratorValue = 17
	,DenominatorValue = 509
where Measure_Result_sysid = 30

UPDATE EM_MeasureResult
set NumeratorValue = 403
	,DenominatorValue = 501 
where Measure_Result_sysid = 31

UPDATE EM_MeasureResult
set NumeratorValue = 391
	,DenominatorValue = 501 
where Measure_Result_sysid = 32

UPDATE EM_MeasureResult
set NumeratorValue = 501
	,DenominatorValue = 1 
where Measure_Result_sysid = 33

UPDATE EM_MeasureResult
set NumeratorValue = 509
	,DenominatorValue = 1
where Measure_Result_sysid = 34


select *
from EM_MeasureResult
where Measure_Result_sysid between 29 and 34
