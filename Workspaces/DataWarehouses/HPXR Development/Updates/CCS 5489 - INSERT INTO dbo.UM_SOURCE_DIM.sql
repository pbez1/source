use HPXR
GO

delete from UM_SOURCE_DIM
GO

INSERT INTO UM_SOURCE_DIM
select
	1
	,'CT_IPSTAY'
	,'CaseTrakker Inpatient Stay'
	,'CaseTrakker'
	,'N'
	,0
	,0
UNION
select
	2
	,'CT_IPSTAY'
	,'CaseTrakker Inpatient Stay'
	,'CaseTrakker'
	,'Y'
	,0
	,0
UNION
select
	3
	,'CT_IPSTAY_CCR'
	,'CaseTrakker Inpatient Stay Concurrent Review'
	,'CaseTrakker'
	,'N'
	,0
	,0
UNION
select
	4
	,'CT_IPSTAY_CCR'
	,'CaseTrakker Inpatient Stay Concurrent Review'
	,'CaseTrakker'
	,'Y'
	,0
	,0
GO