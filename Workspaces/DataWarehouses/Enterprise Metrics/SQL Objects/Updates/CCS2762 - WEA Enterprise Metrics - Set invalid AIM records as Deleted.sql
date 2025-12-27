use ReportAux

--These code that creates the results had an issue in it. We need to mark these as deleted so we can re-insert corrected data
--The corrected data will be loaded directly into the EnterpriseMetrics MDS Model for simplicity's sake
--72 records show be Updated

select *
from EM_MeasureResult
where Measure_Definition_Code in
(
	194
	,195
	,196
	,221
	,222
	,223
	,224
	,225
)
and PeriodDateStart between '2013-11-25' and '2013-12-03'


UPDATE EM_MeasureResult
SET Deleted = 1
where Measure_Definition_Code in
(
	194
	,195
	,196
	,221
	,222
	,223
	,224
	,225
)
and PeriodDateStart between '2013-11-25' and '2013-12-03'

select *
from EM_MeasureResult
where Measure_Definition_Code in
(
	194
	,195
	,196
	,221
	,222
	,223
	,224
	,225
)
and PeriodDateStart between '2013-11-25' and '2013-12-03'