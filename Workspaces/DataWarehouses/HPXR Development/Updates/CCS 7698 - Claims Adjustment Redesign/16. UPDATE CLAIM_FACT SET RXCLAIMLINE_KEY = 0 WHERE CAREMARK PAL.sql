use HPXR

--update all RXCLAIMLINE_KEY records to 0 (reset!)
--36,940,472 in dev
UPDATE CLAIM_FACT
set RXCLAIMLINE_KEY = 0
FROM CLAIM_FACT
	join CLAIM_DIM 
		on CLAIM_FACT.CLAIM_KEY = CLAIM_DIM.CLAIM_KEY
	join PROVIDER_DIM 
		on CLAIM_FACT.SERV_PROV_KEY = PROVIDER_DIM.PROV_KEY
where
	PROVIDER_DIM.PROV_SRCKEY IN
	(
			'3999992'	--Caremark Pharmacy
			,'3999996'	--Caremark Pharmacy Integrated
			,'3999999'	--Prescription Drugs (Member is over their Deductible - (Applied in full))
	)
	