use HPXR

--begin tran foo
--228497 on dev
delete RXCLAIMLINE_FACT
from RXCLAIMLINE_FACT rf
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
where
	DATA_SOURCE_CD in 
	('MEDIMPACT','NWPS','MEDIMPA_FC','NWPS_FC')

--5 in dev (before etl load)
delete RXCLAIMLINE_DIM 
where
		DATA_SOURCE_CD in 
	('MEDIMPACT','NWPS','MEDIMPA_FC','NWPS_FC')
	and RXCLAIMLINE_KEY not in
	(
	select RXCLAIMLINE_KEY
	from CLAIM_FACT
	)
--commit tran foo


/*
select DATA_SOURCE_CD,count(*)
from RXCLAIMLINE_FACT rf with (nolock)
	join RXCLAIMLINE_DIM rd with (nolock)
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
Group by DATA_SOURCE_CD
order by DATA_SOURCE_CD

*/