--delete RXCLAIMLINE_KEY record no longer needed (that have PART B and D indicators set to NULL)
delete
from RXCLAIMLINE_DIM
where 
	RXCLAIMLINE_KEY not in (select RXCLAIMLINE_KEY from CLAIM_FACT)
	and
	RXCLAIMLINE_KEY not in (select RXCLAIMLINE_KEY from RXCLAIMLINE_FACT)
	and 
	PART_B_IND is null
	and
	PART_D_IND is null