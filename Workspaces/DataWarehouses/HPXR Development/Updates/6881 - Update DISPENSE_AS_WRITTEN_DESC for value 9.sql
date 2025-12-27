use HPXR

--Update DISPENSE_AS_WRITTEN_DESC for value 9

begin tran foo

select distinct
	DISPENSE_AS_WRITTEN_CD
	,DISPENSE_AS_WRITTEN_DESC
	,DATA_SOURCE_CD
from RXCLAIMLINE_DIM
where
	DISPENSE_AS_WRITTEN_CD = '9' 


UPDATE RXCLAIMLINE_DIM
set DISPENSE_AS_WRITTEN_DESC = 'Substitution Allowed By Prescriber but Plan Requests Brand'
where 
	DISPENSE_AS_WRITTEN_CD = '9' 


select distinct
	DISPENSE_AS_WRITTEN_CD
	,DISPENSE_AS_WRITTEN_DESC
	,DATA_SOURCE_CD
from RXCLAIMLINE_DIM
where
	DISPENSE_AS_WRITTEN_CD = '9' 

--rollback tran foo
--commit tran foo