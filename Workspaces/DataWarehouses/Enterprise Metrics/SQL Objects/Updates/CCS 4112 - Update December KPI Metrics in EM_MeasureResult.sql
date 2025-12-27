USE ReportAux
GO
--Update Medicaid Average Turnaround Time
update [dbo].[EM_MeasureResult]
	set NumeratorValue = 731776
		,DenominatorValue = 40493.00000
where [Measure_Result_sysid] = 110158
GO

--Update Medicaid Claims Processed within 30 days
update [dbo].[EM_MeasureResult]
	set NumeratorValue = 55712
		,DenominatorValue = 57793
where [Measure_Result_sysid] = 110165

