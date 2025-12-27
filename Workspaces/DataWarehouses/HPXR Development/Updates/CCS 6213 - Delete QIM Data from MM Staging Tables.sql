use HPXR_STAGE
GO

--Remove all Non HEDIS (QIM) data - this will be sourced from the QIM tables on ANALYTICS_ADHOC directly

Delete stage.MEASURE_METRIX
where MEASURESOURCE <> 'HEDIS'
GO

Delete stage.MEASURE_REFERENCE
where MEASURESOURCE <> 'HEDIS'
GO