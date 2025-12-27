use HPXR

select 
	cf.CLAIM_ID
INTO HPXR_STAGE.stage.TEMP_LEGACY_RELOAD
from CLAIM_FACT cf
	join CLAIM_IND_DIM cid
		on cf.CLAIM_IND_KEY = cid.CLAIM_IND_KEY
	join CLAIM_LINE_DIM cld
		on cf.CLAIM_LINE_KEY = cld.CLAIM_LINE_KEY
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
where 
	g.GRP_SRCKEY =17595
	and
	cf.PD_DT_KEY <= 20170724



truncate table stage.CMC_CDML_CL_LINE
truncate table [stage].[CMC_CLST_STATUS]
truncate table [stage].[CMC_CLCL_CLAIM]