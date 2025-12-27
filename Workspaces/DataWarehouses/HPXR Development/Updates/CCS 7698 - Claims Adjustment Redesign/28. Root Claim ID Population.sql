use HPXR

truncate table HPXR_STAGE.[stage].[CLAIM_ID_ROOT] 

--pull in all claims that are already the original
INSERT INTO HPXR_STAGE.[stage].[CLAIM_ID_ROOT] 
select distinct cf.CLAIM_ID, cf.CLAIM_ID
from CLAIM_FACT cf
where
	isnull(cf.CREATED_FROM_CLAIM_ID,'') = ''
	and
	isnull(cf.ADJSTD_CLAIM_ID,'') = ''
	
drop table if exists #CLAIM_ID_10

--get Facets Claims that are 12 digiits (can use first 10 then look for created from claim id to find root) and start with a number
select distinct cd.CLAIM_ID
INTO #CLAIM_ID_10
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
	left join HPXR_STAGE.[stage].[CLAIM_ID_ROOT] cr
		on cd.CLAIM_ID = cr.CLAIM_ID
where 
	cr.CLAIM_ID is null
	and
	len(cd.CLAIM_ID) = 12
	and 
	SOURCE_CD= 'FACETS'
	and
	left(cd.CLAIM_ID,1) like '[0-9]'	--only get ones that start with a digit
	and cd.REVERSAL_IND = 'N'
	and isnull(cf.CREATED_FROM_CLAIM_ID,'') = ''

create clustered index CLAIM_ID_10_index on #CLAIM_ID_10(CLAIM_ID)



--get the root for all Facets Claim IDs that are 12 in length
INSERT INTO HPXR_STAGE.stage.CLAIM_ID_ROOT
select distinct cf10.CLAIM_ID, case when isnull(cf.CREATED_FROM_CLAIM_ID,'') <> '' then cf.CREATED_FROM_CLAIM_ID else  left(cf.CLAIM_ID,10)+'00' end as CLAIM_ID_ROOT
from #CLAIM_ID_10 c10
	join CLAIM_FACT cf10
		on left(cf10.CLAIM_ID,10)+'00' = left(c10.CLAIM_ID,10)+'00'
	left join HPXR_STAGE.[stage].[CLAIM_ID_ROOT] cr
		on cf10.CLAIM_ID = cr.CLAIM_ID
	join CLAIM_FACT cf
		on cf.CLAIM_ID = c10.CLAIM_ID
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where
	cr.CLAIM_ID is null
	and
	cd.REVERSAL_IND = 'N'
	

drop table if exists #CLAIM_NON10

--get the remainder of the claims
select distinct cf.CLAIM_ID
INTO #CLAIM_NON10
from CLAIM_FACT cf
	left join HPXR_STAGE.stage.CLAIM_ID_ROOT c10
		on cf.CLAIM_ID = c10.CLAIM_ID
where
	c10.CLAIM_ID is null	--get the claims not already identified
	
create clustered index CLAIM_NON10_index on #CLAIM_NON10(CLAIM_ID)

INSERT INTO HPXR_STAGE.stage.CLAIM_ID_ROOT
select CLAIM_ID, ReportAux.dbo.fnOrigClaimID(CLAIM_ID,0)
from #CLAIM_NON10


UPDATE CLAIM_FACT
set ROOT_CLAIM_ID = CLAIM_ID_ROOT.ROOT_CLAIM_ID
from HPXR_STAGE.stage.CLAIM_ID_ROOT
where CLAIM_FACT.CLAIM_ID = CLAIM_ID_ROOT.CLAIM_ID
and isnull(CLAIM_FACT.ROOT_CLAIM_ID,'') <> CLAIM_ID_ROOT.ROOT_CLAIM_ID

/*

select *
from HPXR_STAGE.stage.CLAIM_ID_ROOT
where
CLAIM_ID Like '1702400265%'
	OR CLAIM_ID Like '1704400099%'
	OR CLAIM_ID Like 'F00084795300%'

select count(*)
from HPXR_STAGE.stage.CLAIM_ID_ROOT

select count(distinct CLAIM_ID)
from CLAIM_FACT


select *
from HPXR_STAGE.stage.CLAIM_ID_ROOT

select ReportAux.dbo.fnOrigClaimID('11292017E737723',0)


select distinct c.CLAIM_ID
INTO #lost
from CLAIM_FACT c
	left join HPXR_STAGE.stage.CLAIM_ID_ROOT r
		on c.CLAIM_ID = r.CLAIM_ID
where r.CLAIM_ID is null

CLAIM_ID = '11292017E737723'
select *
from CLAIM_FACT
where CLAIM_ID = '11292017E737723'


select distinct ADJSTD_CLAIM_ID
	from  HPXR.dbo.CLAIM_FACT 
	where CLAIM_ID = '11292017E737723'
		and isnull(CORRECTED_CLAIM_ID,'') = ''
		and CLAIM_ID <> '11292017E737723'


*/