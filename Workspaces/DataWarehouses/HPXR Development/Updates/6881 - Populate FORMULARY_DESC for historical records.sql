use HPXR

--Populate FORMULARY_DESC for historical records

begin tran foo

Select distinct
	FORMULARY_IND
	,FORMULARY_DESC
	,DATA_SOURCE_CD
	,count(*)
from RXCLAIMLINE_DIM
group by
	FORMULARY_IND
	,FORMULARY_DESC
	,DATA_SOURCE_CD
order by 
	FORMULARY_IND
	,FORMULARY_DESC
	,DATA_SOURCE_CD


UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug on Formulary; Non‐Preferred'
where FORMULARY_IND = 'I'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug not on Formulary; Non‐Preferred'
where FORMULARY_IND = 'J'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug not on Formulary; Preferred'
where FORMULARY_IND = 'K'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug not on Formulary; Neutral'
where FORMULARY_IND = 'N'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug on Formulary'
where FORMULARY_IND = 'P'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug not on Formulary'
where FORMULARY_IND = 'Q'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug on Formulary; Preferred'
where FORMULARY_IND = 'T'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug on Formulary; Neutral'
where FORMULARY_IND = 'Y'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug not on Formulary'
where FORMULARY_IND = '0'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Drug on Formulary'
where FORMULARY_IND = '1'

UPDATE RXCLAIMLINE_DIM
set FORMULARY_DESC = 'Not Specified'
where FORMULARY_IND = ''



Select distinct
	FORMULARY_IND
	,FORMULARY_DESC
	,DATA_SOURCE_CD
	,count(*)
from RXCLAIMLINE_DIM
group by
	FORMULARY_IND
	,FORMULARY_DESC
	,DATA_SOURCE_CD
order by 
	FORMULARY_IND
	,FORMULARY_DESC
	,DATA_SOURCE_CD

--commit tran foo
--rollback tran foo