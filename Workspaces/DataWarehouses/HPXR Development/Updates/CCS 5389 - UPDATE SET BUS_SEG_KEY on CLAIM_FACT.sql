use HPXR

--update Commercial
UPDATE CLAIM_FACT
set BUS_SEG_KEY = bs.BUS_SEG_KEY
from CLAIM_FACT cf
	join dbo.GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join dbo.CLASS_DIM cls
		on cf.CLASS_KEY = cls.CLASS_KEY
	join dbo.PRODUCT_DIM prd
		on cf.PROD_KEY = prd.PROD_KEY
	join dbo.BUS_SEG_DIM bsCurr
		on cf.BUS_SEG_KEY = bsCurr.BUS_SEG_KEY
	join dbo.BUS_SEG_DIM bs
		on g.GRP_ID = bs.GRP_ID
		and prd.PROD_CAT_CD = bs.PROD_CAT_CD
		and left(cf.SERV_FROM_DT_KEY,6) = bs.YEAR_MONTH
where
	--bsCurr.BUS_SEG_1 = 'Unclassified'
	cf.BUS_SEG_KEY = 0
	and
	g.CLIENT_ID not in ('GK','GA')	--not medicaid or medicare



--update Medicare
UPDATE CLAIM_FACT
set BUS_SEG_KEY = bs.BUS_SEG_KEY
from CLAIM_FACT cf
	join dbo.GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join dbo.CLASS_DIM cls
		on cf.CLASS_KEY = cls.CLASS_KEY
	join dbo.PRODUCT_DIM prd
		on cf.PROD_KEY = prd.PROD_KEY
	join dbo.BUS_SEG_DIM bs
		on g.GRP_ID = bs.GRP_ID
		and prd.PROD_CAT_CD = bs.PROD_CAT_CD
		and cls.CLASS_ID = bs.MCARE_CONT
		and left(cf.SERV_FROM_DT_KEY,6) = bs.YEAR_MONTH
where
	cf.BUS_SEG_KEY = 0
	and
	g.CLIENT_ID in ('GA')	--Medicare



--update Medicaid
UPDATE CLAIM_FACT
set BUS_SEG_KEY = bs.BUS_SEG_KEY
from CLAIM_FACT cf
	join dbo.GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join dbo.CLASS_DIM cls
		on cf.CLASS_KEY = cls.CLASS_KEY
	join dbo.PRODUCT_DIM prd
		on cf.PROD_KEY = prd.PROD_KEY
	join dbo.BUS_SEG_DIM bs
		on g.GRP_ID = bs.GRP_ID
		and prd.PROD_CAT_CD = bs.PROD_CAT_CD
		and g.SUBGRP_ID = bs.SUBGRP_ID
		and left(cf.SERV_FROM_DT_KEY,6) = bs.YEAR_MONTH
where
	cf.BUS_SEG_KEY = 0
	and
	g.CLIENT_ID in ('GK')	--Medicaid

