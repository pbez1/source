use HPXR

--Query to get FKs that hit USER_DIM
select t.name as TableWithForeignKey, fk.constraint_column_id as FK_PartNo , c.name as ForeignKeyColumn 
from sys.foreign_key_columns as fk
inner join sys.tables as t on fk.parent_object_id = t.object_id
inner join sys.columns as c on fk.parent_object_id = c.object_id and fk.parent_column_id = c.column_id
where fk.referenced_object_id = (select object_id from sys.tables where name = 'USER_DIM')
order by TableWithForeignKey, FK_PartNo


/*
--Tables that have a USER_KEY assigned
--Uses FK
ALT_FUND_FACT	1	USER_KEY
AUTHORIZATION_FACT	1	PRIM_RVW_USER_KEY
AUTHORIZATION_FACT	1	LST_STS_USER_KEY
AUTHORIZATION_FACT	1	INPUT_USER_KEY
AUTHORIZATION_FACT	1	RVW_ROUTED_USER_KEY
CLAIM_FACT	1	USER_KEY
CUSTSERV_FACT	1	INPUT_USER_KEY
CUSTSERV_FACT	1	INITATG_USER_KEY
CUSTSERV_FACT	1	CLOSED_USER_KEY
CUSTSERV_FACT	1	ASGND_USER_KEY
CUSTSERV_FACT	1	LAST_UPD_USER_KEY
CUSTSERV_FACT	1	STS_USER_KEY
CUSTSERV_FACT	1	STS_ASGN_USER_KEY
LETTER_FACT	1		REQ_USER_KEY
RECEIPT_FACT	1	PMT_USER_KEY
RECEIPT_FACT	1	RCPT_USER_KEY
REDUCTION_FACT	1	USER_KEY

--Not using an FK
CLAIM_PSA_FACT	USER_KEY
CLAIM_STATUS	USER_KEY
RECEIPT_FACT_HOLD_ACCT_KEY	PMT_USER_KEY	
RECEIPT_FACT_HOLD_ACCT_KEY	RCPT_USER_KEY	

*/

select 
	max(USER_KEY) as MAX_USER_KEY
	,min(USER_KEY) as MIN_USER_KEY
	,USER_ID as USER_ID
	,count(*) as Cnt
INTO #MULT_USER_ID
from USER_DIM
group by 
	USER_ID
having count(*) > 1
order by USER_ID asc


create clustered index MULT_USER_ID_index1 on #MULT_USER_ID (USER_ID)
create unique nonclustered index MULT_USER_ID_index2 on #MULT_USER_ID (MAX_USER_KEY)
create unique nonclustered index MULT_USER_ID_index3 on #MULT_USER_ID (MIN_USER_KEY)


select *
from #MULT_USER_ID

--ALT_FUND_FACT, USER_KEY
--5512
begin tran foo
UPDATE ALT_FUND_FACT
set USER_KEY = c.MAX_USER_KEY
from ALT_FUND_FACT a
	join USER_DIM b
		on a.USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.USER_KEY <> 0
	and a.USER_KEY <> c.MAX_USER_KEY
commit tran foo

--AUTHORIZATION_FACT, PRIM_RVW_USER_KEY
--442,316
begin tran foo
UPDATE AUTHORIZATION_FACT
set PRIM_RVW_USER_KEY = c.MAX_USER_KEY
from AUTHORIZATION_FACT a
	join USER_DIM b
		on a.PRIM_RVW_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.PRIM_RVW_USER_KEY <> 0
	and a.PRIM_RVW_USER_KEY <> c.MAX_USER_KEY
commit tran foo



--AUTHORIZATION_FACT, LST_STS_USER_KEY
--441,863
begin tran foo
UPDATE AUTHORIZATION_FACT
set LST_STS_USER_KEY = c.MAX_USER_KEY
from AUTHORIZATION_FACT a
	join USER_DIM b
		on a.LST_STS_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.LST_STS_USER_KEY <> 0
	and a.LST_STS_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--AUTHORIZATION_FACT, INPUT_USER_KEY
--441,786
begin tran foo
UPDATE AUTHORIZATION_FACT
set INPUT_USER_KEY = c.MAX_USER_KEY
from AUTHORIZATION_FACT a
	join USER_DIM b
		on a.INPUT_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.INPUT_USER_KEY <> 0
	and a.INPUT_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--AUTHORIZATION_FACT, RVW_ROUTED_USER_KEY
--0
begin tran foo
UPDATE AUTHORIZATION_FACT
set RVW_ROUTED_USER_KEY = c.MAX_USER_KEY
from AUTHORIZATION_FACT a
	join USER_DIM b
		on a.RVW_ROUTED_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.RVW_ROUTED_USER_KEY <> 0
	and a.RVW_ROUTED_USER_KEY <> c.MAX_USER_KEY
commit tran foo


--CLAIM_FACT, USER_KEY
--18,343,586
begin tran foo
UPDATE CLAIM_FACT
set USER_KEY = c.MAX_USER_KEY
from CLAIM_FACT a
	join USER_DIM b
		on a.USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.USER_KEY <> 0
	and a.USER_KEY <> c.MAX_USER_KEY
commit tran foo


--CUSTSERV_FACT, INPUT_USER_KEY
--18,827,951
begin tran foo
UPDATE CUSTSERV_FACT
set INPUT_USER_KEY = c.MAX_USER_KEY
from CUSTSERV_FACT a
	join USER_DIM b
		on a.INPUT_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.INPUT_USER_KEY <> 0
	and a.INPUT_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--CUSTSERV_FACT, INITATG_USER_KEY
--18,819,561
begin tran foo
UPDATE CUSTSERV_FACT
set INITATG_USER_KEY = c.MAX_USER_KEY
from CUSTSERV_FACT a
	join USER_DIM b
		on a.INITATG_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.INITATG_USER_KEY <> 0
	and a.INITATG_USER_KEY <> c.MAX_USER_KEY
commit tran foo



--CUSTSERV_FACT, CLOSED_USER_KEY
--1,8819,517
begin tran foo
UPDATE CUSTSERV_FACT
set CLOSED_USER_KEY = c.MAX_USER_KEY
from CUSTSERV_FACT a
	join USER_DIM b
		on a.CLOSED_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.CLOSED_USER_KEY <> 0
	and a.INITATG_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--CUSTSERV_FACT, ASGND_USER_KEY
--7,021
begin tran foo
UPDATE CUSTSERV_FACT
set ASGND_USER_KEY = c.MAX_USER_KEY
from CUSTSERV_FACT a
	join USER_DIM b
		on a.ASGND_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.ASGND_USER_KEY <> 0
	and a.ASGND_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--CUSTSERV_FACT, LAST_UPD_USER_KEY
--
begin tran foo
UPDATE CUSTSERV_FACT
set LAST_UPD_USER_KEY = c.MAX_USER_KEY
from CUSTSERV_FACT a
	join USER_DIM b
		on a.LAST_UPD_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.LAST_UPD_USER_KEY <> 0
	and a.LAST_UPD_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--CUSTSERV_FACT, STS_USER_KEY
--18,819,561
begin tran foo
UPDATE CUSTSERV_FACT
set STS_USER_KEY = c.MAX_USER_KEY
from CUSTSERV_FACT a
	join USER_DIM b
		on a.STS_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.STS_USER_KEY <> 0
	and a.STS_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--CUSTSERV_FACT, STS_ASGN_USER_KEY
--28
begin tran foo
UPDATE CUSTSERV_FACT
set STS_ASGN_USER_KEY = c.MAX_USER_KEY
from CUSTSERV_FACT a
	join USER_DIM b
		on a.STS_ASGN_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.STS_ASGN_USER_KEY <> 0
	and a.STS_ASGN_USER_KEY <> c.MAX_USER_KEY
commit tran foo



--LETTER_FACT, REQ_USER_KEY
--212,362
begin tran foo
UPDATE LETTER_FACT
set REQ_USER_KEY = c.MAX_USER_KEY
from LETTER_FACT a
	join USER_DIM b
		on a.REQ_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.REQ_USER_KEY <> 0
	and a.REQ_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--RECEIPT_FACT, REQ_USER_KEY
--441,567
begin tran foo
UPDATE RECEIPT_FACT
set PMT_USER_KEY = c.MAX_USER_KEY
from RECEIPT_FACT a
	join USER_DIM b
		on a.PMT_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.PMT_USER_KEY <> 0
	and a.PMT_USER_KEY <> c.MAX_USER_KEY
commit tran foo



--RECEIPT_FACT, REQ_USER_KEY
--621,639
begin tran foo
UPDATE RECEIPT_FACT
set RCPT_USER_KEY = c.MAX_USER_KEY
from RECEIPT_FACT a
	join USER_DIM b
		on a.RCPT_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.RCPT_USER_KEY <> 0
	and a.RCPT_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--REDUCTION_FACT, USER_KEY
--198,558
begin tran foo
UPDATE REDUCTION_FACT
set USER_KEY = c.MAX_USER_KEY
from REDUCTION_FACT a
	join USER_DIM b
		on a.USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.USER_KEY <> 0
	and a.USER_KEY <> c.MAX_USER_KEY
commit tran foo

--BILLING_FACT, USER_KEY
--9,299
begin tran foo
UPDATE BILLING_FACT
set USER_KEY = c.MAX_USER_KEY
from BILLING_FACT a
	join USER_DIM b
		on a.USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.USER_KEY <> 0
	and a.USER_KEY <> c.MAX_USER_KEY
commit tran foo

--CLAIM_PSA_FACT, USER_KEY
--3,451,857
begin tran foo
UPDATE CLAIM_PSA_FACT
set USER_KEY = c.MAX_USER_KEY
from CLAIM_PSA_FACT a
	join USER_DIM b
		on a.USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.USER_KEY <> 0
	and a.USER_KEY <> c.MAX_USER_KEY
commit tran foo

--CLAIM_STATUS, USER_KEY
--15,791,423
begin tran foo
UPDATE CLAIM_STATUS
set USER_KEY = c.MAX_USER_KEY
from CLAIM_STATUS a
	join USER_DIM b
		on a.USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.USER_KEY <> 0
	and a.USER_KEY <> c.MAX_USER_KEY
commit tran foo

--RECEIPT_FACT_HOLD_ACCT_KEY, PMT_USER_KEY
--1
begin tran foo
UPDATE RECEIPT_FACT_HOLD_ACCT_KEY
set PMT_USER_KEY = c.MAX_USER_KEY
from RECEIPT_FACT_HOLD_ACCT_KEY a
	join USER_DIM b
		on a.PMT_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.PMT_USER_KEY <> 0
	and a.PMT_USER_KEY <> c.MAX_USER_KEY
commit tran foo

--RECEIPT_FACT_HOLD_ACCT_KEY, RCPT_USER_KEY
--1
begin tran foo
UPDATE RECEIPT_FACT_HOLD_ACCT_KEY
set RCPT_USER_KEY = c.MAX_USER_KEY
from RECEIPT_FACT_HOLD_ACCT_KEY a
	join USER_DIM b
		on a.RCPT_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where 
	a.RCPT_USER_KEY <> 0
	and a.RCPT_USER_KEY <> c.MAX_USER_KEY
commit tran foo


--rollback script if needed
--rollback tran foo

--Remove records in USER_DIM that are for multiple USER_IDs and the USER_KEY is not the most recent (the most recently updated value)
begin tran foo
delete USER_DIM
from USER_DIM u
	join #MULT_USER_ID mult
		on u.USER_ID = mult.USER_ID
where
	u.USER_KEY <> mult.MAX_USER_KEY
commit tran foo

select *
from USER_DIM u
	join #MULT_USER_ID mult
		on u.USER_ID = mult.USER_ID
where
	u.USER_KEY <> mult.MAX_USER_KEY

/*
--test query to check number of impacted rows
select count(*)--a.USER_KEY,b.USER_KEY,b.USER_ID,c.*
from CUSTSERV_FACT a
	join USER_DIM b
		on a.INPUT_USER_KEY = b.USER_KEY
	join #MULT_USER_ID c
		on b.USER_ID = c.USER_ID
where a.INPUT_USER_KEY <> 0
and a.INPUT_USER_KEY <> c.MAX_USER_KEY
*/


drop table #MULT_USER_ID


