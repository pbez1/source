use CCHPReport

declare @startDate datetime
	,@endDate datetime

set @startDate = '2012-08-01'
set @endDate = '2012-08-31'

--reload records (month)
while @endDate <= '2014-10-31'
BEGIN

	execute dbo.spEM_MedicaidCCOPaidWithin30Days @startDate, @endDate

	set @startDate = dateadd(mm,1,@startDate)
	set @endDate = dateadd(dd,-1,dateadd(mm,1,@startDate))


END
