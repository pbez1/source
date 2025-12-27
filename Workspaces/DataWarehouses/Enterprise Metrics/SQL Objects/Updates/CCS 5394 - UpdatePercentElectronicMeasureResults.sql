use ReportAux

---------------------------------
-- For fixing EM_MeasureResult --
---------------------------------


--update statement

--begin tran foo

-- These records to be marked deleted (30)
select *
from ReportAux.dbo.EM_MeasureResult
--update ReportAux.dbo.EM_MeasureResult
--set Deleted = 1
where Measure_Definition_Code in (342,343,344,345,371,372)
	and PeriodDateStart >= '08/01/2015'

update ReportAux.dbo.EM_MeasureResult
set Deleted = 1
where Measure_Definition_Code in (342,343,344,345,371,372)
	and PeriodDateStart >= '08/01/2015'

select *
from ReportAux.dbo.EM_MeasureResult
--update ReportAux.dbo.EM_MeasureResult
--set Deleted = 1
where Measure_Definition_Code in (342,343,344,345,371,372)
	and PeriodDateStart >= '08/01/2015'

--rollback tran foo
--commit tran foo



-- Create temp table for replacement records
if object_id ('tempdb..#em') is not null drop table #em

create table #em
	(Measure_Definition_Code bigint
	,NumeratorValue decimal(18,5)
	,DenominatorValue decimal(18,5)
	,PeriodDateStart datetime
	,PeriodDateEnd datetime
	,InsertDateTime datetime
	,UpdateDateTime datetime
	,Deleted tinyint
	,Comments varchar(max))

-- Append Aug
insert into #em
	(Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	--,InsertDateTime
	--,UpdateDateTime
	,Deleted
	,Comments)
exec ReportAux.dbo.spEM_PercentElectronic '08/01/2015 00:00:00', '08/31/2015 23:59:59.000'

-- Append Sep
insert into #em
	(Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	--,InsertDateTime
	--,UpdateDateTime
	,Deleted
	,Comments)
exec ReportAux.dbo.spEM_PercentElectronic '09/01/2015 00:00:00', '09/30/2015 23:59:59.000'

-- Append Oct
insert into #em
	(Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	--,InsertDateTime
	--,UpdateDateTime
	,Deleted
	,Comments)
exec ReportAux.dbo.spEM_PercentElectronic '10/01/2015 00:00:00', '10/31/2015 23:59:59.000'

-- Append Nov
insert into #em
	(Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	--,InsertDateTime
	--,UpdateDateTime
	,Deleted
	,Comments)
exec ReportAux.dbo.spEM_PercentElectronic '11/01/2015 00:00:00', '11/30/2015 23:59:59.000'

-- Append Dec
insert into #em
	(Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	--,InsertDateTime
	--,UpdateDateTime
	,Deleted
	,Comments)
exec ReportAux.dbo.spEM_PercentElectronic '12/01/2015 00:00:00', '12/31/2015 23:59:59.000'

-- Append Jan
insert into #em
	(Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	--,InsertDateTime
	--,UpdateDateTime
	,Deleted
	,Comments)
exec ReportAux.dbo.spEM_PercentElectronic '01/01/2016 00:00:00', '01/31/2016 23:59:59.000'


-- These are the 6 records that need to be updated in MDS
-- After updating in MDS, mark deleted so they don't get appended to EM_MeasureResult
--select *
--from #em
update #em
set Deleted = 1
where Measure_Definition_Code in (371,372)
	and PeriodDateStart <= '10/01/2015'

-- Append valid records to EM_MeasureResult
insert into ReportAux.dbo.EM_MeasureResult
	(
	Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	--,InsertDateTime
	--,UpdateDateTime
	,Deleted
	,Comments)
select 
	Measure_Definition_Code
	,NumeratorValue
	,DenominatorValue
	,PeriodDateStart
	,PeriodDateEnd
	--,InsertDateTime
	--,UpdateDateTime
	,Deleted
	,Comments
from #em
where Deleted = 0
