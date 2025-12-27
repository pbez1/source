use HPXR
GO

INSERT INTO PRODUCT_DIM
select
	-1  as PROD_KEY
	,'NA' as [PROD_ID]
	,'Not Applicable' as [PROD_DESC]
	,'' as [PROD_CAT_CD]
	,'' as [PROD_CAT_DESC]
	,'' as [PROD_TYPE_CD]
	,'' as [PROD_TYPE_DESC]
	,'' as [PROD_PREM_IND]
	,'' as [PROD_PREM_DESC]
	,null as [PLAN_EFF_DT]
	,null as [PLAN_TERM_DT]
	,0 as [INS_AUDIT_KEY]
	,0 as [UPD_AUDIT_KEY]
	,'' as [MKTG_PROD_DESC]
	,'' as [HIX_METAL_CD]
	,'' as [HIX_METAL_DESC]
	,'' as [HIX_PLAN_ID]
	,'' as [CCO_TYPE]
GO

select *
from PRODUCT_DIM
order by PROD_KEY
GO
