use HPXR

INSERT INTO SYSTEM_PARAMETER
select
	1013
	,'TMP_LAST_RUN_DATE_CT_DYNAMO'
	,'BASE'
	,'Internal working parameter.'
	,null
UNION
select
	1014
	,'LAST_RUN_DATE_CT_DYNAMO'
	,'BASE'
	,'Last good run of the HPXR ETL CaseTrakker Dynamo process'
	,null



select *
from SYSTEM_PARAMETER

