use HPXR

/*
select 
	rd.DATA_SOURCE_CD,rd.DATA_SOURCE_DESC,count(*)
from RXCLAIMLINE_FACT rx
	join RXCLAIMLINE_DIM rd
		on rx.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
group by rd.DATA_SOURCE_CD,rd.DATA_SOURCE_DESC
*/

--55420 in dev
--begin tran foo
delete RXCLAIMLINE_FACT
from RXCLAIMLINE_FACT rx
	join RXCLAIMLINE_DIM rd
		on rx.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
where rd.DATA_SOURCE_CD IN ('CMK-PAL_FC','CRMRK-PAL')
--commit tran foo

--21,194,999 in dev
--begin tran foo
--delete RXCLAIMLINE_FACT
--from RXCLAIMLINE_FACT rx
--	join RXCLAIMLINE_DIM rd
--		on rx.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
--where rd.DATA_SOURCE_CD = 'CRMRK-PAL'
--commit tran foo

--select 
--	rd.DATA_SOURCE_CD,rd.DATA_SOURCE_DESC,count(*)
--from RXCLAIMLINE_FACT rx
--	join RXCLAIMLINE_DIM rd
--		on rx.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
--group by rd.DATA_SOURCE_CD,rd.DATA_SOURCE_DESC

delete RXCLAIMLINE_DIM
where DATA_SOURCE_CD in ('CMK-PAL_FC','CRMRK-PAL')