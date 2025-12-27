USE HPXR

--Default Pops for INSIGHT dims... for POC... these aren't needed for POC but will be used in future

DELETE INSIGHT_DATA_SRC_DIM

INSERT INTO [dbo].[INSIGHT_DATA_SRC_DIM]
select
	0 as [INSIGHT_DATA_SRC_KEY]
	,'UNKNOWN' as [DATA_SRC_CD]
	,'Unknown'
	,'UNKNOWN'
	,'Unknown'
	,0 as [INS_AUDIT_KEY]
	,0 as [UPD_AUDIT_KEY]
GO

DELETE [INSIGHT_SUBMODEL_IND_DIM]

INSERT INTO [dbo].[INSIGHT_SUBMODEL_IND_DIM]
select
	0 as [INSIGHT_SUBMODEL_IND_KEY]
	,'N' as [SUBMODEL_IND]
	,0 as [INS_AUDIT_KEY]
	,0 as [UPD_AUDIT_KEY]
GO

DELETE [INSIGHT_SUB_CAT_DIM]

INSERT INTO [dbo].[INSIGHT_SUB_CAT_DIM]
select
	0 as [INSIGHT_SUB_CAT_KEY]
    ,null as [INSIGHT_SUB_CAT_1]
    ,null as [INSIGHT_SUB_CAT_2]
    ,null as [INSIGHT_SUB_CAT_3]
    ,null as [INSIGHT_SUB_CAT_4]
    ,null as [INSIGHT_SUB_CAT_5]
	,0 as [INS_AUDIT_KEY]
	,0 as [UPD_AUDIT_KEY]


/*
DELETE BENCHMARK_DIM

INSERT INTO dbo.BENCHMARK_DIM
select
	0 as [BENCHMARK_KEY]
	,'' as [BENCHMARK_CD]
	,'' as [BENCHMARK_NAME]
	,null as [EXCEEDED_NBR]
	,null as [EXCEEDED_TEXT]
	,null as [EXCEEDED_DATE]
	,null as [MET_NBR]
	,null as [MET_TEXT]
	,null as [MET_DATE]
	,null as [PARTIALLY_MET_NBR]
	,null as [PARTIALLY_MET_TEXT]
	,null as [PARTIALLY_MET_DATE]
	,'NA' as [COMP_OPERATOR_VAL]
	,'No Comparison' as [COMP_OPERATOR_NAME]
	,null as [RANGE_MIN_NBR]
	,null as [RANGE_MIN_DATE]
	,null as [RANGE_MAX_NBR]
	,null as [RANGE_MAX_DATE]
	,'1/1/1900' as [BENCHMARK_EFF_DT]
	,'12/31/9999' as [BENCHMARK_TERM_DT]
	,0 as [IS_CURRENT_IND]
	,0 as [INS_AUDIT_KEY]
	,0 as [UPD_AUDIT_KEY]

--30 Day Readmission Rate by Member and  Provider and Service Date
INSERT INTO [dbo].[BENCHMARK_DIM]
select
	1 as [BENCHMARK_KEY]
	,'30DayReadmitMemProv' as [BENCHMARK_CD]
	,'30 Day Readmission Rate by Member and Provider' as [BENCHMARK_NAME]
	,null as [EXCEEDED_NBR]
	,null as [EXCEEDED_TEXT]
	,null as [EXCEEDED_DATE]
	,0 as [MET_NBR]
	,null as [MET_TEXT]
	,null as [MET_DATE]
	,null as [PARTIALLY_MET_NBR]
	,null as [PARTIALLY_MET_TEXT]
	,null as [PARTIALLY_MET_DATE]
	,'<=' as [COMP_OPERATOR_VAL]
	,'Less Than or Equal To' as [COMP_OPERATOR_NAME]
	,0 as [RANGE_MIN_NBR]
	,null as [RANGE_MIN_DATE]
	,null as [RANGE_MAX_NBR]
	,null as [RANGE_MAX_DATE]
	,'1/1/1900' as [BENCHMARK_EFF_DT]
	,'12/31/9999' as [BENCHMARK_TERM_DT]
	,'Y' as [IS_CURRENT_IND]
	,0 as[INS_AUDIT_KEY]
	,0 as[UPD_AUDIT_KEY]


--Medical Allowed Amount by Member and Service Date
INSERT INTO [dbo].[BENCHMARK_DIM]
select
	2 as [BENCHMARK_KEY]
	,'MedAllowRollYearSvc' as [BENCHMARK_CD]
	,'Medical Allowed Amount by Member and Service Date' as [BENCHMARK_NAME]
	,null as [EXCEEDED_NBR]
	,null as [EXCEEDED_TEXT]
	,null as [EXCEEDED_DATE]
	,1000 as [MET_NBR]
	,null as [MET_TEXT]
	,null as [MET_DATE]
	,1500 as [PARTIALLY_MET_NBR]
	,null as [PARTIALLY_MET_TEXT]
	,null as [PARTIALLY_MET_DATE]
	,'<=' as [COMP_OPERATOR_VAL]
	,'Less Than or Equal To' as [COMP_OPERATOR_NAME]
	,0 as [RANGE_MIN_NBR]
	,null as [RANGE_MIN_DATE]
	,null as [RANGE_MAX_NBR]
	,null as [RANGE_MAX_DATE]
	,'1/1/1900' as [BENCHMARK_EFF_DT]
	,'12/31/9999' as [BENCHMARK_TERM_DT]
	,'Y' as [IS_CURRENT_IND]
	,0 as[INS_AUDIT_KEY]
	,0 as[UPD_AUDIT_KEY]
	


--Rx Allowed Amount by Member and Service Date
INSERT INTO [dbo].[BENCHMARK_DIM]
select
	3 as [BENCHMARK_KEY]
	,'RxAllowRollYearSvc' as [BENCHMARK_CD]
	,'Rx Allowed Amount by Member and Service Date' as [BENCHMARK_NAME]
	,null as [EXCEEDED_NBR]
	,null as [EXCEEDED_TEXT]
	,null as [EXCEEDED_DATE]
	,500 as [MET_NBR]
	,null as [MET_TEXT]
	,null as [MET_DATE]
	,750 as [PARTIALLY_MET_NBR]
	,null as [PARTIALLY_MET_TEXT]
	,null as [PARTIALLY_MET_DATE]
	,'<=' as [COMP_OPERATOR_VAL]
	,'Less Than or Equal To' as [COMP_OPERATOR_NAME]
	,0 as [RANGE_MIN_NBR]
	,null as [RANGE_MIN_DATE]
	,null as [RANGE_MAX_NBR]
	,null as [RANGE_MAX_DATE]
	,'1/1/1900' as [BENCHMARK_EFF_DT]
	,'12/31/9999' as [BENCHMARK_TERM_DT]
	,'Y' as [IS_CURRENT_IND]
	,0 as[INS_AUDIT_KEY]
	,0 as[UPD_AUDIT_KEY]
*/

--DELETE from NETWORK_DIM

--INSERT INTO NETWORK_DIM
--select
--	0 as NETWORK_KEY
--	,'' as NETWORK_NAME
--	,'' as NETWORK_TYPE


DELETE from BUS_SEG_SHORT_DIM

INSERT INTO BUS_SEG_SHORT_DIM
select
	0
	,'Unclassified'
	,'Unclassified'
	,'Unclassified'
	,'Unclassified'
	,'Unclassified'
	,0
	,0
	
INSERT INTO BUS_SEG_SHORT_DIM
select
	-1
	,'Not Applicable'
	,'Not Applicable'
	,'Not Applicable'
	,'Not Applicable'
	,'Not Applicable'
	,0
	,0

INSERT INTO BUS_SEG_SHORT_DIM
select 
	ROW_NUMBER() OVER (order by [BUS_SEG_1])
	,[BUS_SEG_1]
	,[BUS_SEG_2]
	,[BUS_SEG_3]
	,[BUS_SEG_4]
	,[BUS_SEG_5]
	,[INS_AUDIT_KEY]
	,[UPD_AUDIT_KEY]
from 
(
	--all 5 business segs
	select distinct
		[BUS_SEG_1]
		,[BUS_SEG_2]
		,[BUS_SEG_3]
		,[BUS_SEG_4]
		,[BUS_SEG_5]
		,0 as [INS_AUDIT_KEY]
		,0 as [UPD_AUDIT_KEY]
	from BUS_SEG_DIM
	where 
		BUS_SEG_1 <> 'Unclassified'
	UNION ALL
	--just the first segment
	select distinct
		[BUS_SEG_1]
		,'Unclassified'
		,'Unclassified'
		,'Unclassified'
		,'Unclassified'
		,0 as [INS_AUDIT_KEY]
		,0 as [UPD_AUDIT_KEY]
	from BUS_SEG_DIM
	where 
		BUS_SEG_1 <> 'Unclassified'
	UNION ALL
	--first two
	select distinct
		[BUS_SEG_1]
		,[BUS_SEG_2]
		,'Unclassified'
		,'Unclassified'
		,'Unclassified'
		,0 as [INS_AUDIT_KEY]
		,0 as [UPD_AUDIT_KEY]
	from BUS_SEG_DIM
	where 
		BUS_SEG_1 <> 'Unclassified'
	UNION ALL
	--first three
	select distinct
		[BUS_SEG_1]
		,[BUS_SEG_2]
		,[BUS_SEG_3]
		,'Unclassified'
		,'Unclassified'
		,0 as [INS_AUDIT_KEY]
		,0 as [UPD_AUDIT_KEY]
	from BUS_SEG_DIM
	where 
		BUS_SEG_1 <> 'Unclassified'
	UNION ALL
	--first four
	select distinct
		[BUS_SEG_1]
		,[BUS_SEG_2]
		,[BUS_SEG_3]
		,[BUS_SEG_4]
		,'Unclassified'
		,0 as [INS_AUDIT_KEY]
		,0 as [UPD_AUDIT_KEY]
	from BUS_SEG_DIM
	where 
		BUS_SEG_1 <> 'Unclassified'
) foo


