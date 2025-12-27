use HPXR

/*******************************************************************************/
--create temp table with necessary values for updating the SRVC_CAT_KEY
--1:55 minutes
select
	cf.CLAIM_ID
	,cf.CLAIM_NUM
	,sd.SERV_KEY
	,scat.SERV_CAT_CD
	,scat.SERV_CAT_DESC 
	,scat.SERV_SUBCAT_DESC 
	,scd.SRVC_CAT_KEY
	--,rev.REV_CD
into #ClaimTemp
from CLAIM_FACT cf with (nolock)
	join SERVICE_DIM sd with (nolock)
		on cf.SERV_KEY = sd.SERV_KEY
	--join REVENUE_DIM rev with (nolock)
	--	on cf.REV_KEY = rev.REV_KEY
	join DATE_DIM serviceDate with (nolock)
		on cf.SERV_FROM_DT_KEY = serviceDate.DT_KEY
	join stage.CDC_SEDS_SCAT scat with (nolock)
		on sd.SERV_CD = scat.SERV_CD
		and scat.CURRENT_IND = 'Y'
	join SERVICE_CAT_DIM scd with (nolock)	--join based on new logic so we can assign the new serv_cat_key
		on scat.SERV_SUBCAT_CD = scd.SRVC_CAT_CD
where
	scd.SRVC_CAT_KEY <> cf.SRVC_CAT_KEY	--don't bother to update unless it has changed
--drop table #ClaimTemp

--00:08 minutes
create clustered index index1 on #ClaimTemp(CLAIM_ID,CLAIM_NUM)

/*******************************************************************************/

--update SRVC_CAT_KEY to new mapping
--begin tran foo

--08:24 minutes in projectdv
UPDATE CLAIM_FACT
set SRVC_CAT_KEY = ct.SRVC_CAT_KEY
from #ClaimTemp ct
where
	CLAIM_FACT.CLAIM_ID = ct.CLAIM_ID
	and 
	CLAIM_FACT.CLAIM_NUM = ct.CLAIM_NUM
	and
	CLAIM_FACT.SRVC_CAT_KEY <> ct.SRVC_CAT_KEY
	


drop table #ClaimTemp
	
--commit tran foo
--rollback tran foo


/*
select CLAIM_FACT.SRVC_CAT_KEY,CLAIM_FACT.ORIG_SERV_CAT_KEY
from CLAIM_FACT
where CLAIM_FACT.SRVC_CAT_KEY <> CLAIM_FACT.ORIG_SERV_CAT_KEY
*/	
	

/*******************************************************************************/
--update records to Inpatient Surgery

--pull in records to update with IP surgery SCAT code
--
/* jrh, commenting out as we no longer are going to do this
select CLAIM_ID
INTO #IPSurgClaims
from #ClaimTemp
where SERV_CAT_DESC = 'Inpatient Hospital'
and REV_CD in
(
	'0360'
	,'0361'
	,'0362'
	,'0367'
	,'0369'
)


create clustered index index1 on #IPSurgClaims(CLAIM_ID)


declare @svcCatKey int

--get IP Hosptial SCAT code
select @svcCatKey = SRVC_CAT_KEY
from SERVICE_CAT_DIM 
where 
	SRVC_CAT_CD = '1020'
	and 
	MAJOR_SRVC_CAT_DESC = 'Inpatient Hospital'
	and 
	MINOR_SRVC_CAT_DESC = 'Surgical'


--begin tran foo2

--update srvc_cat_key with IP override SCAT code
update CLAIM_FACT
set SRVC_CAT_KEY = @svcCatKey
from #IPSurgClaims ip
where CLAIM_FACT.CLAIM_ID = ip.CLAIM_ID
	*/


--commit tran foo2
--rollback tran foo2

/*******************************************************************************/

/*

drop table #IPSurgClaims
*/

/*******************************************************************************/

--33355333 records in CLAIM_FACT