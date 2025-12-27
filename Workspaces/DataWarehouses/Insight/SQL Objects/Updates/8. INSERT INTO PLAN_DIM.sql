use HPXR
GO

INSERT INTO PLAN_DIM
select
	-1  as PLAN_KEY
	,'NA' as [CLASS_PLAN_ID]
	,'Not Applicable' as [CLASS_PLAN_DESC]
	,null as [MCKENZIE_PLAN_IND]
	,0 as [INS_AUDIT_KEY]
	,0 as [UPD_AUDIT_KEY]

GO

select *
from PLAN_DIM
order by PLAN_KEY
GO
