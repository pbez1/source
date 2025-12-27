use HPXR

--Records with issues
select cf.CLAIM_ID, cf.SERV_FROM_DT_KEY,bs.BUS_SEG_KEY,g.GRP_ID,prd.PROD_CAT_CD
from CLAIM_FACT cf 
	join BUS_SEG_DIM bs on cf.BUS_SEG_KEY = bs.BUS_SEG_KEY 
	join GROUP_SUBGRP_DIM g on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY 
	join CLASS_DIM cls on cf.CLASS_KEY = cls.CLASS_KEY 
	join PRODUCT_DIM prd on cf.PROD_KEY = prd.PROD_KEY
where 
	bs.BUS_SEG_KEY = 0 
	and g.GRP_ID not in ('G0001721','G0022308','G999998','G9999999','GA999999','-1','','NK999999') 
	and left(cf.SERV_FROM_DT_KEY,6) >= convert(varchar(6),g.ORIG_EFF_DT,112) 
	and left(SERV_FROM_DT_KEY,6) <= convert(varchar(6),dateadd(mm,2,getdate()),112) 
	and '' <> case when g.CLIENT_ID like 'GA' then isnull(cls.CLASS_ID,'') else 'No MA' end

--Fix BUS_SEG assignment on future service date claim, 166002245400
begin tran foo

UPDATE CLAIM_FACT
	set BUS_SEG_KEY = 25765408
where 
	CLAIM_ID = '166002245400'


select BUS_SEG_KEY
from CLAIM_FACT
where 
	CLAIM_ID = '166002245400'

commit tran foo

--Fix BUS_SEG assignment on grp id = G0035932, prod_cat_cd = V, YearMonth = 201608 , 167195343200
select *
from BUS_SEG_DIM
where GRP_ID = 'G0035932'
and PROD_CAT_CD = 'V'
and YEAR_MONTH = 201608

begin tran foo

UPDATE CLAIM_FACT
	set BUS_SEG_KEY = 25823146
where 
	CLAIM_ID = '167195343200'

select BUS_SEG_KEY
from CLAIM_FACT
where 
	CLAIM_ID = '167195343200'

commit tran foo

--Fix BUS_SEG assignment on grp id = G0035947, prod_cat_cd = V, YearMonth = 201608 , 167210395500
select *
from BUS_SEG_DIM
where GRP_ID = 'G0035947'
and PROD_CAT_CD = 'V'
and YEAR_MONTH = 201608

begin tran foo

UPDATE CLAIM_FACT
	set BUS_SEG_KEY = 25823181
where 
	CLAIM_ID = '167210395500'

select BUS_SEG_KEY
from CLAIM_FACT
where 
	CLAIM_ID = '167210395500'

commit tran foo
