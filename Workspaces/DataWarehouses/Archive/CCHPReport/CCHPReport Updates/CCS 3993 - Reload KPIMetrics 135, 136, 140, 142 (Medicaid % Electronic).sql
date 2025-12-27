use KPI

--Reload KPIMetrics 135, 136, 140, 142 (Medicaid % Electronic)

--remove records
delete from [dbo].[tbl_KPIResults]
where KPIMetricID in
(
	135
	,136
	,140
	,142
)


declare @startDate datetime
	,@endDate datetime

set @startDate = '2011-03-01'
set @endDate = '2011-03-31'

--reload records
while @endDate <= '2014-10-31'
BEGIN

	execute dbo.sp_insert_KPIResults_Electronic @startDate,@endDate, 'Month'

	set @startDate = dateadd(mm,1,@startDate)
	set @endDate = dateadd(dd,-1,dateadd(mm,1,@startDate))


END
