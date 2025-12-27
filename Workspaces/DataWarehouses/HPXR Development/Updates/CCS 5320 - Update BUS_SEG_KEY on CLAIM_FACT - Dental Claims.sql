use HPXR

select distinct
	left(cf.SERV_FROM_DT_KEY,6) as YEARMONTH
	,g.GRP_ID
	,bs.BUS_SEG_1
	,prod.PROD_CAT_CD
	,case when g.GRP_ID like 'NA%' then cls.CLASS_ID else '' end as MCARE_CONT
	,cf.CLAIM_ID
	
INTO #UpdateClaims
from CLAIM_FACT cf
	join BUS_SEG_DIM bs
		on cf.BUS_SEG_KEY = bs.BUS_SEG_KEY
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join PRODUCT_DIM prod
		on cf.PROD_KEY = prod.PROD_KEY
	join CLASS_DIM cls
		on cf.CLASS_KEY = cls.CLASS_KEY
where
	bs.BUS_SEG_1 = 'Unclassified'
	and
	prod.PROD_CAT_CD = 'D'
	and
	g.CLIENT_ID not in ('GK')
	
order by
	left(cf.SERV_FROM_DT_KEY,6)
	,cf.CLAIM_ID

begin tran foo
UPDATE CLAIM_FACT
set BUS_SEG_KEY = lkp.BUS_SEG_KEY
from CLAIM_FACT
	join #UpdateClaims upd
		on CLAIM_FACT.CLAIM_ID = upd.CLAIM_ID
	join BUS_SEG_DIM lkp
		on upd.GRP_ID = lkp.GRP_ID
		and upd.YEARMONTH = lkp.YEAR_MONTH
		and upd.PROD_CAT_CD = lkp.PROD_CAT_CD
		and upd.MCARE_CONT = lkp.MCARE_CONT
	


commit tran foo
--rollback tran foo
--drop table #UpdateClaims

--select * from #UpdateClaims order by GRP_ID