use ReportAux
GO

select *
from [dbo].[EM_MeasureResult]
where [Measure_Definition_Code] = 6
GO

Update [dbo].[EM_MeasureResult]
set Deleted = 1
where [Measure_Definition_Code] = 6
GO

select *
from [dbo].[EM_MeasureResult]
where [Measure_Definition_Code] = 6
GO
