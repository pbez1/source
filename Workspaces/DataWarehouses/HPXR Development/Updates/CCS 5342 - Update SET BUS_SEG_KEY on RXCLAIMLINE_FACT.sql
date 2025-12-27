use HPXR

UPDATE RXCLAIMLINE_FACT
set BUS_SEG_KEY = newBs.BUS_SEG_KEY
from RXCLAIMLINE_FACT cf
	join BUS_SEG_DIM bs
		on cf.BUS_SEG_KEY = bs.BUS_SEG_KEY
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join RXCLAIMLINE_DIM rd
		on cf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
	join BUS_SEG_DIM newBs
		on newBs.GRP_ID = g.GRP_ID
		and newBs.SUBGRP_ID = g.SUBGRP_ID
		and newBs.YEAR_MONTH = left(cf.[RXFILLEDDATEKEY],6)
		and newBs.PROD_CAT_CD = 'K'	--Pharamacy
where
	bs.BUS_SEG_1 = 'Unclassified'
	and
	g.CLIENT_ID in ('GK')	--Medicaid
	and
	g.GRP_ID not in
	(
		'G0001721'
		,'G0022308'
		,'G999998'
		,'G9999999'
		,'GA999999'	--Dummy Government Claims Sendbacks
		,'-1'
	)