USE HPXR


--Total Time: 02:55:53 on Dev
/**************************************************************/
--temp able to store Medicare Contract Class info
select CLASS_KEY,right(rtrim([CLASS_ID]),4) as CONT
INTO #MedicareContract
from CLASS_DIM
where 
	right(rtrim([CLASS_ID]),4) IN ('3864','4754')

create clustered index index1 on #MedicareContract(CLASS_KEY)

/**************************************************************/

/**************************************************************/
--Populate BUS_SEG_KEY on MEMBER_MONTH_FACT
--00:01:15 for one month
--01:16:48 for all records in MEMBER_MONTH_FACT (dev)
UPDATE mm
set BUS_SEG_KEY = isnull(bus.BUS_SEG_KEY,0)
from MEMBER_MONTH_FACT mm
	join GROUP_SUBGRP_DIM g
		on mm.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join PRODUCT_DIM prd
		on mm.PROD_KEY = prd.PROD_KEY
	left join #MedicareContract pbp
		on mm.CLASS_KEY = pbp.CLASS_KEY
	left join BUS_SEG_DIM bus
		on g.GRP_ID = bus.GRP_ID
		and isnull(pbp.CONT,'') = isnull(bus.MCARE_CONT,'')
		and prd.PROD_CAT_CD = bus.PROD_CAT_CD
		and	mm.YEAR_MONTH = bus.YEAR_MONTH
--where mm.BUS_SEG_KEY is null

/**************************************************************/

/**************************************************************/
--Populate BUS_SEG_KEY on CLAIM_FACT
--00:03:25 for one month
--00:35:30 for all records in CLAIM_FACT (dev)
UPDATE cf
set BUS_SEG_KEY = isnull(bus.BUS_SEG_KEY,0)
from CLAIM_FACT cf
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join AUDIT_DIM audit
		on cf.[INS_AUDIT_KEY] = audit.AUDIT_KEY
	join PRODUCT_DIM prd
		on cf.PROD_KEY = prd.PROD_KEY
	left join #MedicareContract pbp
		on cf.CLASS_KEY = pbp.CLASS_KEY
	left join BUS_SEG_DIM bus
		on g.GRP_ID = bus.GRP_ID
		and isnull(pbp.CONT,'') = isnull(bus.MCARE_CONT,'')
		and isnull(prd.PROD_CAT_CD,'') = isnull(bus.PROD_CAT_CD,'')
		and	left(cf.[SERV_FROM_DT_KEY],6) = bus.YEAR_MONTH
--where left(cf.[SERV_FROM_DT_KEY],6) = 201401
UPDATE CLAIM_FACT
set BUS_SEG_KEY = 0
where CLAIM_ID = '147104405200'


--17759
UPDATE cf
set BUS_SEG_KEY = isnull(bus.BUS_SEG_KEY,0)

from CLAIM_FACT cf
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join AUDIT_DIM audit
		on cf.[INS_AUDIT_KEY] = audit.AUDIT_KEY
	join PRODUCT_DIM prd
		on cf.PROD_KEY = prd.PROD_KEY
	left join #MedicareContract pbp
		on cf.CLASS_KEY = pbp.CLASS_KEY
	left join BUS_SEG_DIM bus
		on g.GRP_ID = bus.GRP_ID
		and isnull(pbp.CONT,'') = isnull(bus.MCARE_CONT,'')
		and isnull(prd.PROD_CAT_CD,'') = isnull(bus.PROD_CAT_CD,'')
--		and	left(cf.[SERV_FROM_DT_KEY],6) = bus.YEAR_MONTH
where
	cf.BUS_SEG_KEY = 0
	and
	--Pull in most recent Year Month based on when the claim was loaded
	--This will emulate the Business Rule that states to apply to most current 
	--	Business Segment when a claim was loaded if no year-month match can be found
	bus.YEAR_MONTH =
	(
		select max(sub.YEAR_MONTH)
		from BUS_SEG_DIM sub
		where
			bus.GRP_ID = sub.GRP_ID
			and
			isnull(bus.MCARE_CONT,'') = isnull(sub.MCARE_CONT,'')
			and 
			isnull(sub.PROD_CAT_CD,'') = isnull(bus.PROD_CAT_CD,'')
			and
			sub.YEAR_MONTH <= convert(varchar(6),audit.RUN_DT,112)

	)
	and cf.CLAIM_ID = '147104405200'


/**************************************************************/
--Populate BUS_SEG_KEY on RXCLAIMLINE_FACT
--update RXCLAIMLINE_FACT set BUS_SEG_KEY = 0
--00:01:46 on Dev
--10097727 row(s) affected
--Populate Non Medicare
UPDATE rx
set BUS_SEG_KEY = isnull(bus.BUS_SEG_KEY,0)
from RXCLAIMLINE_FACT rx
	join GROUP_SUBGRP_DIM g
		on rx.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	left join BUS_SEG_DIM bus
		on g.GRP_ID = bus.GRP_ID
		and 'K' = bus.PROD_CAT_CD
		and	left(rx.RXFILLEDDATEKEY,6) = bus.YEAR_MONTH
where 
	g.CLIENT_ID <> 'GA'	--Don't update Medicare yet
	--and left(rx.RXFILLEDDATEKEY,6) = 201403	--one month update test

--00:01:27 on Dev
--00 Records
UPDATE rx
set BUS_SEG_KEY = isnull(bus.BUS_SEG_KEY,0)
from RXCLAIMLINE_FACT rx
	join GROUP_SUBGRP_DIM g
		on rx.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join AUDIT_DIM audit
		on rx.[INS_AUDIT_KEY] = audit.AUDIT_KEY
	left join BUS_SEG_DIM bus
		on g.GRP_ID = bus.GRP_ID
		and 'K' = bus.PROD_CAT_CD
where
	rx.BUS_SEG_KEY = 0
	and
	g.CLIENT_ID <> 'GA' --Don't update Medicare yet
	and
	--left(rx.RXFILLEDDATEKEY,6) = 201403	--one month update test
	--and
	--Pull in most recent Year Month based on the load date
	bus.YEAR_MONTH =
	(
		select max(sub.YEAR_MONTH)
		from BUS_SEG_DIM sub
		where
			bus.GRP_ID = sub.GRP_ID
			and
			isnull(bus.MCARE_CONT,'') = isnull(sub.MCARE_CONT,'')
			and 'K' = sub.PROD_CAT_CD
			and
			sub.YEAR_MONTH <= convert(varchar(6),audit.RUN_DT,112)

	)


--Update Medicare
--Get Class Key for all members
--00:01:47 on Dev
--2418154 row(s) affected
select mm.MEM_KEY,mm.YEAR_MONTH,cls.CLASS_KEY,cls.CLASS_ID
INTO #MACLASS
from [dbo].[MEMBER_MONTH_FACT] mm
	join CLASS_DIM cls 
		on mm.CLASS_KEY = cls.CLASS_KEY
	join GROUP_SUBGRP_DIM g
		on mm.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
where
	g.CLIENT_ID = 'GA'

create clustered index MACLASS_index1 on #MACLASS(MEM_KEY,YEAR_MONTH,CLASS_ID)

--update medicare based on yearmonth
--00:07:58 on dev
--3467020 rows
UPDATE rx
set BUS_SEG_KEY = isnull(bus.BUS_SEG_KEY,0)
from RXCLAIMLINE_FACT rx
	join GROUP_SUBGRP_DIM g
		on rx.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	left join #MACLASS cls
		on rx.MEM_KEY = cls.MEM_KEY
		and left(rx.RXFILLEDDATEKEY,6) = cls.YEAR_MONTH
	left join BUS_SEG_DIM bus
		on g.GRP_ID = bus.GRP_ID
		and isnull(cls.CLASS_ID,'') = isnull(bus.MCARE_CONT,'')
		and 'K' = bus.PROD_CAT_CD
		and	left(rx.RXFILLEDDATEKEY,6) = bus.YEAR_MONTH
where 
	g.CLIENT_ID = 'GA'	--Medicare Only
	--and left(rx.RXFILLEDDATEKEY,6) = 201403	--one month update test


--update Medicare based on Most Current business segment info (for records that didn't match to specific yearmo)
--00:01:16 on dev
--5817 rows
UPDATE rx
set BUS_SEG_KEY = isnull(bus.BUS_SEG_KEY,0)
from RXCLAIMLINE_FACT rx
	join GROUP_SUBGRP_DIM g
		on rx.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join AUDIT_DIM audit
		on rx.[INS_AUDIT_KEY] = audit.AUDIT_KEY
	left join #MACLASS cls
		on rx.MEM_KEY = cls.MEM_KEY
	left join BUS_SEG_DIM bus
		on g.GRP_ID = bus.GRP_ID
		and 'K' = bus.PROD_CAT_CD
		and isnull(cls.CLASS_ID,'') = isnull(bus.MCARE_CONT,'')
where
	rx.BUS_SEG_KEY = 0
	and
	g.CLIENT_ID = 'GA' --Medicare Only
	--and left(rx.RXFILLEDDATEKEY,6) = 201403	--one month update test
	and
	--Pull in most recent Member Year Month based on the Load Date 
	cls.YEAR_MONTH =
	(
		select max(sub.YEAR_MONTH)
		from #MACLASS sub
		where
			cls.MEM_KEY = sub.MEM_KEY
			and 
			isnull(cls.CLASS_ID,'') = isnull(sub.CLASS_ID,'')
			and
			sub.YEAR_MONTH <= convert(varchar(6),audit.RUN_DT,112)
	)
	and
	--Pull in most recent Year Month based on the Load Date 
	bus.YEAR_MONTH =
	(
		select max(sub.YEAR_MONTH)
		from BUS_SEG_DIM sub
		where
			bus.GRP_ID = sub.GRP_ID
			and
			isnull(bus.MCARE_CONT,'') = isnull(sub.MCARE_CONT,'')
			and
			'K' = sub.PROD_CAT_CD
			and
			sub.YEAR_MONTH <= convert(varchar(6),audit.RUN_DT,112)

	)

/**************************************************************/
Drop table #MedicareContract
Drop table #MACLASS

/**************************************************************/
/* testing
--Member Month query to compare pre ETL to post ETL
select 
	bus.BUS_SEG_5,mm.YEAR_MONTH,count(*)
from MEMBER_MONTH_FACT mm
	join GROUP_SUBGRP_DIM g
		on mm.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join BUS_SEG_DIM bus
		on mm.BUS_SEG_KEY = bus.BUS_SEG_KEY
group by bus.BUS_SEG_5,mm.YEAR_MONTH
order by mm.[YEAR_MONTH],bus.BUS_SEG_5

--Claim Fact query to compare pre ETL to post ETL
select 
	bus.BUS_SEG_5,left([SERV_FROM_DT_KEY],6),count(*)
from CLAIM_FACT cf
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join BUS_SEG_DIM bus
		on cf.BUS_SEG_KEY = bus.BUS_SEG_KEY
group by bus.BUS_SEG_5,left([SERV_FROM_DT_KEY],6)
order by left([SERV_FROM_DT_KEY],6),bus.BUS_SEG_5

--Rx Claim Line Fact query to compare pre ETL to post ETL
select 
	bus.BUS_SEG_5,left([RXFILLEDDATEKEY],6),count(*)
from RXCLAIMLINE_FACT cf
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join BUS_SEG_DIM bus
		on cf.BUS_SEG_KEY = bus.BUS_SEG_KEY
group by bus.BUS_SEG_5,left([RXFILLEDDATEKEY],6)
order by left([RXFILLEDDATEKEY],6),bus.BUS_SEG_5



select 
	g.GRP_ID,mm.*
from MEMBER_MONTH_FACT mm
	join GROUP_SUBGRP_DIM g
		on mm.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
and BUS_SEG_KEY = 0
order by YEAR_MONTH

--3944
select 
	g.GRP_ID,left(SERV_TO_DT_KEY,6),sum([ADJ_CLAIM_ALWD_AMT]),sum([ADJ_CLAIM_PD_AMT])
from CLAIM_FACT cf
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
and BUS_SEG_KEY = 0
group by g.GRP_ID,left(SERV_TO_DT_KEY,6)
order by left(SERV_TO_DT_KEY,6),g.GRP_ID

select 
	bus.GRP_ID,left(SERV_TO_DT_KEY,6),sum([ADJ_CLAIM_ALWD_AMT]),sum([ADJ_CLAIM_PD_AMT])
from CLAIM_FACT cf
	join BUS_SEG_DIM bus
		on cf.BUS_SEG_KEY = bus.BUS_SEG_KEY
where bus.BUS_SEG_5 = 'Large - Size Unknown'
group by bus.GRP_ID,left(SERV_TO_DT_KEY,6)
order by left(SERV_TO_DT_KEY,6),bus.GRP_ID

select 
	bus.BUS_SEG_1
	,bus.BUS_SEG_2
	,bus.BUS_SEG_3
	,bus.BUS_SEG_4
	,bus.BUS_SEG_5
	,sum([ADJ_CLAIM_ALWD_AMT])
	,sum([ADJ_CLAIM_PD_AMT])
	,count(*)
from CLAIM_FACT cf
	join BUS_SEG_DIM bus
		on cf.BUS_SEG_KEY = bus.BUS_SEG_KEY
where
	SERV_TO_DT_KEY between '20130101' and '20140228'
group by
	bus.BUS_SEG_1
	,bus.BUS_SEG_2
	,bus.BUS_SEG_3
	,bus.BUS_SEG_4
	,bus.BUS_SEG_5
order by
	bus.BUS_SEG_1
	,bus.BUS_SEG_2
	,bus.BUS_SEG_3
	,bus.BUS_SEG_4
	,bus.BUS_SEG_5

select
	CMC_GRGR_GROUP.GRGR_ID as GRP_ID
	,COUNT(*) as Cnt
	
FROM 
	FACETS.dbo.CMC_MEME_MEMBER AS CMC_MEME_MEMBER
		INNER JOIN FACETS.dbo.CMC_MEPE_PRCS_ELIG AS CMC_MEPE_PRCS_ELIG
			ON CMC_MEME_MEMBER.MEME_CK = CMC_MEPE_PRCS_ELIG.MEME_CK
		INNER JOIN FACETS.dbo.CMC_SBSB_SUBSC AS CMC_SBSB_SUBSC
			ON CMC_MEME_MEMBER.SBSB_CK = CMC_SBSB_SUBSC.SBSB_CK
		INNER JOIN FACETS.dbo.CMC_GRGR_GROUP
			on CMC_MEME_MEMBER.GRGR_CK = CMC_GRGR_GROUP.GRGR_CK
		INNER JOIN FACETS.dbo.CMC_PDDS_PROD_DESC
			on CMC_MEPE_PRCS_ELIG.PDPD_ID = CMC_PDDS_PROD_DESC.PDPD_ID
					
	----pull in only large groups
	--join #TR_GroupSize_BusinessSegment busSeg
	--	on CMC_GRGR_GROUP.GRGR_ID = busSeg.GRP_ID
	--	and busSeg.BusinessSegment5 = 'Large'
where
	CMC_GRGR_GROUP.GRGR_ID = 'G0016750'
	and 
	CMC_MEPE_PRCS_ELIG.CSPD_CAT = 'M'	--Medical Only
	and
	MEPE_ELIG_IND = 'Y'
	and 
	'2014-01-01' between  MEPE_EFF_DT and MEPE_TERM_DT
	and 
	MEME_SFX = 0	--subscriber only
					
group by
	CMC_GRGR_GROUP.GRGR_ID
--having count(*) > 0	--make sure they have more than 0 subs covered (since they might not have 12 months of history)
order by
	CMC_GRGR_GROUP.GRGR_ID





select 
	g.GRP_ID,left([SERV_TO_DT_KEY],6),count(*)
from CLAIM_FACT cf
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
--and BUS_SEG_KEY = 0
group by g.GRP_ID,left([SERV_TO_DT_KEY],6)
order by left([SERV_TO_DT_KEY],6),g.GRP_ID


select 
	BUS_SEG_KEY,*
from RXCLAIMLINE_FACT cf
	join GROUP_SUBGRP_DIM g
		on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
where
 BUS_SEG_KEY = 0
 and 

 GRP_ID = 'NA000002'
 and left([RXFILLEDDATEKEY],6) = 201401
 and CLAIM_ID = '144009750400'

 SELECT CLASS_DIM.CLASS_KEY as CLASS_KEY
, CLASS_DIM.CLASS_DESC as CLASS_DESC
, CLASS_DIM.GRP_SRCKEY as GRP_SRCKEY
, CLASS_DIM.CLASS_ID as CLASS_ID 
, right(rtrim(CLASS_DIM.[CLASS_ID]),4) as MCARE_CONT
FROM CLASS_DIM 
where right(rtrim(CLASS_DIM.[CLASS_ID]),4) in ('3864','4754')
and GRP_SRCKEY = 13030

select *
from MEMBER_DIM
where MEM_KEY = 19634049

select 
	CMC_MEPE_PRCS_ELIG.MEME_CK as MEME_CK
	,CMC_MEPE_PRCS_ELIG.CSCS_ID as CSCS_ID
	,CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT as MEPE_EFF_DT
	,CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT as MEPE_TERM_DT
	,CMC_MEPE_PRCS_ELIG.GRGR_CK as GRGR_CK
from FACETS.dbo.CMC_MEPE_PRCS_ELIG
	join  FACETS.dbo.CMC_GRGR_GROUP
		on FACETS.dbo.CMC_MEPE_PRCS_ELIG.GRGR_CK = CMC_GRGR_GROUP.GRGR_CK
where 
	CMC_MEPE_PRCS_ELIG.MEPE_ELIG_IND = 'Y'
	and CMC_MEPE_PRCS_ELIG.CSPD_CAT = 'M'
	and CMC_GRGR_GROUP.CICI_ID = 'GA'
	and MEME_CK = '25337650'


	select *
	from GROUP_SUBGRP_DIM
	where GRP_SRCKEY = '13032'
*/
/**************************************************************/







