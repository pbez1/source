use HPXR

select distinct
	cf.CLAIM_FACT_KEY
	,cf.CLAIM_ID
	,cf.CLAIM_NUM
	,cd.REVERSAL_IND
	,prv.PROV_NAME
INTO #nm
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
	join PRODUCT_DIM prd
		on cf.PROD_KEY = prd.PROD_KEY
	join PROVIDER_DIM prv
		on cf.SERV_PROV_KEY = prv.PROV_KEY
	left join CLAIM_XWALK_RXCLAIMLINE x
		on cf.CLAIM_FACT_KEY = x.CLAIM_FACT_KEY
where
	prd.PROD_CAT_CD = 'K'
	and
	x.CLAIM_FACT_KEY is null

--130
INSERT INTO CLAIM_XWALK_RXCLAIMLINE
select
	r.CLAIM_FACT_KEY
	,r.CLAIM_ID
	,r.CLAIM_NUM
	,r.REVERSAL_IND
	,null
	,'NM'
	,'No Match Could be Found'
	,0
	,0
from #nm r
