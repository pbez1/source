use HPXR

--begin tran foo

--965439
DELETE CLAIM_FACT
from CLAIM_FACT
	join CLAIM_DIM
		on CLAIM_FACT.CLAIM_KEY = CLAIM_DIM.CLAIM_KEY
where SOURCE_GRP = 'PHTech PSCS DCO'

--305121
DELETE CLAIM_DIM
where SOURCE_GRP = 'PHTech PSCS DCO'

--rollback tran foo
--commit tran foo

/*
select count(*)
from CLAIM_FACT
	join CLAIM_DIM
		on CLAIM_FACT.CLAIM_KEY = CLAIM_DIM.CLAIM_KEY
where SOURCE_GRP = 'PHTech PSCS DCO'


select count(*)
from CLAIM_DIM
where SOURCE_GRP = 'PHTech PSCS DCO'

*/