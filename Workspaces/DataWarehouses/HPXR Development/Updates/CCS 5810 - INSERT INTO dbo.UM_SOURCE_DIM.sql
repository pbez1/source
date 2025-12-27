USE HPXR

INSERT INTO UM_SOURCE_DIM
select
	5 as UM_SOURCE_KEY
	,'CT_PRIOR_AUTH'as SOURCE_CD
	,'CaseTrakker Prior Authorization' as SOURCE_NAME
	,'CaseTrakker' as SOURCE_GRP
	,'' as FROM_PORTAL
	,0
	,0
UNION
select
	6 as UM_SOURCE_KEY
	,'CT_PRIOR_AUTH_AIM'as SOURCE_CD
	,'CaseTrakker Prior Authorization - AIM' as SOURCE_NAME
	,'CaseTrakker' as SOURCE_GRP
	,'' as FROM_PORTAL
	,0
	,0

GO