use HPXR_STAGE

INSERT INTO [stage].[MEASURE_REFERENCE]
select *
--from ReportAux.dbo.MEASURE_REFERENCE_DIM
from ReportAux.dbo.MEASUREREFERENCE_DIM


INSERT INTO [stage].[MEASURE_METRIX]
select 
	*
	,0 as DELETED
	,null as DELETED_DT
--from ReportAux.dbo.MEASURE_METRIX_STG
from ReportAux.dbo.MEASUREMETRIX_FACT
