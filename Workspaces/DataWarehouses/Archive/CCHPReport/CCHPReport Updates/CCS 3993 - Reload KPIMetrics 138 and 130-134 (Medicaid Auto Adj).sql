use KPI

--Reload KPIMetrics 138 and 130-134 (Medicaid Auto Adj)

--remove records
delete from [dbo].[tbl_KPIResults]
where KPIMetricID in
(
	138
	,130
	,131
	,132
	,133
	,134
)


declare @startDate datetime
	,@endDate datetime

set @startDate = '2011-03-01'
set @endDate = '2011-03-31'

--reload records (month)
while @endDate <= '2014-10-31'
BEGIN

	execute dbo.sp_insert_KPIResults_AutoAdjudication @startDate,@endDate, 'Month'

	set @startDate = dateadd(mm,1,@startDate)
	set @endDate = dateadd(dd,-1,dateadd(mm,1,@startDate))


END


set @startDate = '2011-01-03 00:00:00.000'
set @endDate = '2011-01-09 23:59:59.000'

--reload records (week)
while @endDate <= '2014-11-24'
BEGIN

	--select @startDate,@endDate
	
	execute dbo.sp_insert_KPIResults_AutoAdjudication @startDate,@endDate, 'Week'

	set @startDate = dateadd(dd,7,@startDate)
	set @endDate = dateadd(dd,7,@endDate)
	


END
