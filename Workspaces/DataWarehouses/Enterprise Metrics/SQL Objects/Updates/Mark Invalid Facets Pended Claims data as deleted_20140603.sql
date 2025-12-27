Use ReportAux

--Sets Enterprise Metric Results as Deleted - these were ran twice by the Tidal Admins due to some issues with earlier runs. I've validated the earlier run has the correct dataset

UPDATE EM_MeasureResult
set Deleted = 1
where InsertDateTime = '2014-06-02 11:22:46.000'
and
Measure_Result_sysid in
(
	50757
	,50759
	,50748
	,50753
	,50746
	,50755
	,50739
	,50745
	,50756
	,50742
	,50749
	,50743
	,50752
	,50758
	,50760
	,50738
	,50744
	,50747
	,50754
	,50737
	,50740
	,50741
	,50750
	,50751
)