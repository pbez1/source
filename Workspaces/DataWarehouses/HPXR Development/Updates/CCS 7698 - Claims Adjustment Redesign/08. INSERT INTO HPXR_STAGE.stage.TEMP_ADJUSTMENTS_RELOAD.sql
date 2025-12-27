use HPXR

truncate table stage.CMC_CDML_CL_LINE
truncate table [stage].[CMC_CLST_STATUS]
truncate table [stage].[CMC_CLCL_CLAIM]

drop table if exists HPXR_STAGE.stage.TEMP_ADJUSMENTS_RELOAD

--11,052,135 records in dwetldv
--Pull all Adjustments
select distinct cf.CLAIM_ID
INTO HPXR_STAGE.stage.TEMP_ADJUSMENTS_RELOAD
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where
	cd.SOURCE_CD = 'FACETS'
	and
	isnull(cf.CREATED_FROM_CLAIM_ID,'') <> ''
UNION
select distinct cf.CLAIM_ID
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where
	cd.SOURCE_CD = 'FACETS'
	and
	isnull(cf.ADJSTD_CLAIM_ID,'') <> ''
UNION
select distinct cf.CLAIM_ID
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where
	cd.SOURCE_CD = 'FACETS'
	and
	isnull(cf.CORRECTED_CLAIM_ID,'') <> ''