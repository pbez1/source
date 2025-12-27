use HPXR

--begin tran foo

--555087
DELETE CLAIM_FACT
from CLAIM_FACT
	join CLAIM_DIM
		on CLAIM_FACT.CLAIM_KEY = CLAIM_DIM.CLAIM_KEY
where SOURCE_CD = 'RX711'

--574029
DELETE CLAIM_DIM
where SOURCE_CD = 'RX711'

--rollback tran foo
--commit tran foo

/*
select count(*)
from CLAIM_FACT
	join CLAIM_DIM
		on CLAIM_FACT.CLAIM_KEY = CLAIM_DIM.CLAIM_KEY
where SOURCE_CD = 'RX711'


select count(*)
from CLAIM_DIM
where SOURCE_CD = 'RX711'

*/