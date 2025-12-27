use HPXR

UPDATE MEMBER_MONTH_FACT
set HIX_KEY = 0
where HIX_KEY <> 0

UPDATE ELIGIBILITY_FACT
set HIX_KEY = 0
where HIX_KEY <> 0

UPDATE EXCHANGE_EMS_FACT
set HIX_KEY = 0
where HIX_KEY <> 0

delete from HEALTH_EXCHANGE_DIM
where HIX_KEY <> 0

--remove all records from MEMBER_MONTH_FACT for a reload
truncate table MEMBER_MONTH_FACT

--Once complete rerun ETL for these Fact Tables

/* --testing
select count(*)
from MEMBER_MONTH_FACT

select *
from HEALTH_EXCHANGE_DIM

select p.PROD_ID,p.PROD_DESC,HIX_KEY,*
from EXCHANGE_EMS_FACT f
	join PRODUCT_DIM p
		on f.PROD_KEY = p.PROD_KEY
where HIX_KEY = 0 --= 0



select p.PROD_ID,p.PROD_DESC,HIX_KEY,*
from ELIGIBILITY_FACT f
	join PRODUCT_DIM p
		on f.PROD_KEY = p.PROD_KEY
	join GROUP_SUBGRP_DIM g
		on f.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
where g.GRP_ID like 'NE%'	--Individual Exchange Only
--where g.GRP_ID like 'GE%'	--Group Exchange Only	
and HIX_KEY = 0 --<> 0




select p.PROD_ID,p.PROD_DESC,HIX_KEY,*
from MEMBER_MONTH_FACT f
	join PRODUCT_DIM p
		on f.PROD_KEY = p.PROD_KEY
	join GROUP_SUBGRP_DIM g
		on f.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
where g.GRP_ID like 'NE%'	--Individual Exchange Only
--where g.GRP_ID like 'GE%'	--Group Exchange Only	
and HIX_KEY = 0 --<> 0

select prd.PROD_ID,count(*)
from ELIGIBILITY_FACT ef
	join ELIGIBILITY_DIM ed
		on ef.ELIG_KEY = ed.ELIG_KEY
	join GROUP_SUBGRP_DIM g
		on ef.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join PRODUCT_DIM prd
		on ef.PROD_KEY = prd.PROD_KEY
where g.GRP_ID like 'NE%'
and ed.ELIG_IND = 'Y'
and HIX_KEY = 0
group by prd.PROD_ID
order by prd.PROD_ID

select *
from HPXR.dbo.HEALTH_EXCHANGE_DIM
where HIX_PLAN_ID = '60597ID0170002-06'

select *
from GROUP_SUBGRP_DIM g
where g.GRP_ID like 'NE%'

*/


