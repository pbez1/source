use ReportAux
GO

--Flags the following records as deleted so they don't get loaded into the Enterprise Metrics DW & Cube:
--	The PHTech Call Center records that are invalid due to not having the necessary data.
--	The measures will be manually rerun and loaded once the correceted data from PHTech is loaded

Update [dbo].[EM_MeasureResult]
Set Deleted = 1
where Measure_Definition_Code in
(
	4
	,5
	,3
	,2
	,23
	,22
)
and 
(	PeriodDateStart >= '4/20/2014'
	OR
	(PeriodDateStart = '4/1/2014 00:00:00.000' and PeriodDateEnd = '4/30/2014 23:59:59.000'))
	
GO
