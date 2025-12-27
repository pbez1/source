use HPXR

--begin tran foo
--554,090 on dev
delete RXCLAIMLINE_FACT
from RXCLAIMLINE_FACT rf
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
where
	DATA_SOURCE_CD = 'RX711'

--5 in dev (before etl load)
delete RXCLAIMLINE_DIM 
where
	DATA_SOURCE_CD = 'RX711'
	and RXCLAIMLINE_KEY not in
	(
	select RXCLAIMLINE_KEY
	from CLAIM_FACT
	)
--commit tran foo

/*
select distinct DATA_SOURCE_CD
from RXCLAIMLINE_FACT rf
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY


	
select DATA_SOURCE_CD,count(*)
from RXCLAIMLINE_FACT rf
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
group by DATA_SOURCE_CD



select RXCLAIMLINE_KEY,count(*)
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where
	cd.SOURCE_CD = 'MEDIMPACT'
group by RXCLAIMLINE_KEY



select RXCLAIMLINE_KEY,count(*)
from CLAIM_FACT cf with (nolock)
	join CLAIM_DIM cd with (nolock)
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where
	cd.SOURCE_CD = 'RX711'
group by RXCLAIMLINE_KEY


select DRUG_KEY,count(*)
from CLAIM_FACT cf with (nolock)
	join CLAIM_DIM cd with (nolock)
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where
	cd.SOURCE_CD = 'RX711'
group by DRUG_KEY


SELECT 
	CLAIM_FACT.CLAIM_FACT_KEY as CLAIM_FACT_KEY
	,CLAIM_FACT.ROOT_CLAIM_ID as ROOT_CLAIM_ID
	,CLAIM_DIM.REVERSAL_IND as REVERSAL_IND 

FROM CLAIM_FACT
	join CLAIM_DIM 
		on CLAIM_FACT.CLAIM_KEY = CLAIM_DIM.CLAIM_KEY
	join PROVIDER_DIM 
		on CLAIM_FACT.SERV_PROV_KEY = PROVIDER_DIM.PROV_KEY
where
	PROVIDER_DIM.PROV_SRCKEY = '3999955'


select RXCLAIMLINE_KEY,count(*)
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
	join PROVIDER_DIM prv
		on cf.SERV_PROV_KEY = prv.PROV_KEY
where prv.PROV_SRCKEY	
	--= '3999955'
	IN (
			'3999992'	--Caremark Pharmacy
			,'3999996'	--Caremark Pharmacy Integrated
			,'3999999'	--Prescription Drugs (Member is over their Deductible - (Applied in full))
		)

group by RXCLAIMLINE_KEY

3,671,666

select RXCLAIMLINE_KEY,*
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
	join PROVIDER_DIM prv
		on cf.SERV_PROV_KEY = prv.PROV_KEY
where
	prv.PROV_SRCKEY 
	--= '3999955'
	IN
	(
			'3999992'	--Caremark Pharmacy
			,'3999996'	--Caremark Pharmacy Integrated
			,'3999999'	--Prescription Drugs (Member is over their Deductible - (Applied in full))
		)
	and RXCLAIMLINE_KEY = 0

select *
from RXCLAIMLINE_FACT
where CLAIM_ID = '172080014500'

select *
from HPXR_STAGE.stage.aaRxNCPDPFormatted
where CLCL_ID = '172080014500'

select RXCLAIMLINE_KEY,*
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
	join PROVIDER_DIM prv
		on cf.SERV_PROV_KEY = prv.PROV_KEY
where
	prv.PROV_SRCKEY = '3999955'


	select *
	from RXCLAIMLINE_DIM
	where RXCLAIMLINE_KEY = 1061591



SELECT 
	CLAIM_FACT.CLAIM_FACT_KEY as CLAIM_FACT_KEY
	,left(CLAIM_FACT.ROOT_CLAIM_ID,10) as ROOT_CLAIM_ID
	,CLAIM_DIM.REVERSAL_IND as REVERSAL_IND 

FROM CLAIM_FACT
	join CLAIM_DIM 
		on CLAIM_FACT.CLAIM_KEY = CLAIM_DIM.CLAIM_KEY
	join PROVIDER_DIM 
		on CLAIM_FACT.SERV_PROV_KEY = PROVIDER_DIM.PROV_KEY
where
	PROVIDER_DIM.PROV_SRCKEY = '3999955'

*/