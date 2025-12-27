use ReportAux

--------------------------------------
-- For populating PSE quote history --
--------------------------------------

declare @dToday datetime = getdate()

-- Temp table
if object_id ('tempdb..#em') is not null drop table #em

create table #em
	(Measure_Definition_Code bigint
	,NumeratorValue decimal(18, 5)
	,DenominatorValue decimal(18, 5)
	,PeriodDateStart datetime
	,PeriodDateEnd datetime
	,Deleted tinyint
	,Comments varchar(max))


-- Append historical data to temp table
insert into #em
	(Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	,Deleted
	,Comments)
exec spEM_PSEMetrics '06/01/2007', @dToday


-- Append historical data to EM_MeasureResult
insert into ReportAux.dbo.EM_MeasureResult
	(Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	,Deleted
	,Comments)
select Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	,Deleted
	,Comments
from #em

