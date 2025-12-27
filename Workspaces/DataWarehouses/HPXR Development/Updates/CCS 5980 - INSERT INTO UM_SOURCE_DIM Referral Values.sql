use HPXR

select *
from UM_SOURCE_DIM

INSERT INTO UM_SOURCE_DIM
select
	7
	,'CT_REFERRAL'
	,'CaseTrakker Referral'
	,'CaseTrakker'
	,'Y'
	,0
	,0

INSERT INTO UM_SOURCE_DIM
select
	8
	,'CT_REFERRAL'
	,'CaseTrakker Referral'
	,'CaseTrakker'
	,'N'
	,0
	,0

select *
from UM_SOURCE_DIM
