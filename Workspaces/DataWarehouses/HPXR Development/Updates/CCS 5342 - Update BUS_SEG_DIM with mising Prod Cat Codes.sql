use HPXR

/****************************************************************************/
	--create table to hold valid product category values
	declare @PROD_CAT_CD_LIST table 
		(
			PROD_CAT_CD varchar(3)
		)

		--create a list of valid product category codes to add
		insert into @PROD_CAT_CD_LIST
		select 'M'
		UNION
		select 'D'
		UNION
		select 'V'
		UNION
		select 'K'
		UNION
		select ''
		UNION
		select 'UNK'

/************************************************************/

		select distinct
			bs.GRP_ID
			,bs.MCARE_CONT
			,prd.PROD_CAT_CD
			,bs.YEAR_MONTH
			,bs.EFF_DT
			,bs.TERM_DT
			,convert(varchar(255),'') as BUS_SEG_1
			,convert(varchar(255),'') as BUS_SEG_2
			,convert(varchar(255),'') as BUS_SEG_3
			,convert(varchar(255),'') as BUS_SEG_4
			,convert(varchar(255),'') as BUS_SEG_5
			,0 as INS_AUDIT_KEY
			,0 as UPD_AUDIT_KEY
			,bs.SUBGRP_ID
		INTO #bsAdd
		from BUS_SEG_DIM bs
			join @PROD_CAT_CD_LIST prd
				on bs.PROD_CAT_CD <> prd.PROD_CAT_CD
		where
			prd.PROD_CAT_CD not in	--make sure record doesn't already exist
			(
				select sub.PROD_CAT_CD
				from BUS_SEG_DIM sub
				where
					sub.GRP_ID = bs.GRP_ID
					and sub.YEAR_MONTH = bs.YEAR_MONTH
					and sub.MCARE_CONT = bs.MCARE_CONT
					and sub.SUBGRP_ID = bs.SUBGRP_ID
					and sub.EFF_DT = bs.EFF_DT
					and sub.TERM_DT = bs.TERM_DT
				
			)

--select * from #bsAdd order by GRP_ID,YEAR_MONTH,PROD_CAT_CD

/************************************************************/

--Update all records based on M if M is not blank
UPDATE #bsAdd
set BUS_SEG_1 = bs2.BUS_SEG_1
	,BUS_SEG_2 = bs2.BUS_SEG_2
	,BUS_SEG_3 = bs2.BUS_SEG_3
	,BUS_SEG_4 = bs2.BUS_SEG_4
	,BUS_SEG_5 = bs2.BUS_SEG_5
from #bsAdd bs
	join BUS_SEG_DIM bs2
		on bs.GRP_ID = bs2.GRP_ID
		and bs.YEAR_MONTH = bs2.YEAR_MONTH
		and bs.MCARE_CONT = bs2.MCARE_CONT
		and bs.SUBGRP_ID = bs2.SUBGRP_ID
		and bs.EFF_DT = bs2.EFF_DT
		and bs.TERM_DT = bs2.TERM_DT
where
	bs2.PROD_CAT_CD = 'M'	--use medical to update!
	and
	bs2.BUS_SEG_1 <> ''	--make sure medical isn't blank!
	and
	bs.BUS_SEG_5 = ''	--update only blanks!

/************************************************************/

--Update all records based on D if D is not blank
UPDATE #bsAdd
set BUS_SEG_1 = bs2.BUS_SEG_1
	,BUS_SEG_2 = bs2.BUS_SEG_2
	,BUS_SEG_3 = bs2.BUS_SEG_3
	,BUS_SEG_4 = bs2.BUS_SEG_4
	,BUS_SEG_5 = bs2.BUS_SEG_5
from #bsAdd bs
	join BUS_SEG_DIM bs2
		on bs.GRP_ID = bs2.GRP_ID
		and bs.YEAR_MONTH = bs2.YEAR_MONTH
		and bs.MCARE_CONT = bs2.MCARE_CONT
		and bs.SUBGRP_ID = bs2.SUBGRP_ID
		and bs.EFF_DT = bs2.EFF_DT
		and bs.TERM_DT = bs2.TERM_DT
where
	bs2.PROD_CAT_CD = 'D'	--use medical to update!
	and
	bs2.BUS_SEG_1 <> ''	--make sure medical isn't blank!
	and
	bs.BUS_SEG_5 = ''	--update only blanks!


/************************************************************/

--Update all records based on V if V is not blank
UPDATE #bsAdd
set BUS_SEG_1 = bs2.BUS_SEG_1
	,BUS_SEG_2 = bs2.BUS_SEG_2
	,BUS_SEG_3 = bs2.BUS_SEG_3
	,BUS_SEG_4 = bs2.BUS_SEG_4
	,BUS_SEG_5 = bs2.BUS_SEG_5
from #bsAdd bs
	join BUS_SEG_DIM bs2
		on bs.GRP_ID = bs2.GRP_ID
		and bs.YEAR_MONTH = bs2.YEAR_MONTH
		and bs.MCARE_CONT = bs2.MCARE_CONT
		and bs.SUBGRP_ID = bs2.SUBGRP_ID
		and bs.EFF_DT = bs2.EFF_DT
		and bs.TERM_DT = bs2.TERM_DT
where
	bs2.PROD_CAT_CD = 'V'	--use medical to update!
	and
	bs2.BUS_SEG_1 <> ''	--make sure medical isn't blank!
	and
	bs.BUS_SEG_5 = ''	--update only blanks!

/************************************************************/

--Update all records based on K if K is not blank
UPDATE #bsAdd
set BUS_SEG_1 = bs2.BUS_SEG_1
	,BUS_SEG_2 = bs2.BUS_SEG_2
	,BUS_SEG_3 = bs2.BUS_SEG_3
	,BUS_SEG_4 = bs2.BUS_SEG_4
	,BUS_SEG_5 = bs2.BUS_SEG_5
from #bsAdd bs
	join BUS_SEG_DIM bs2
		on bs.GRP_ID = bs2.GRP_ID
		and bs.YEAR_MONTH = bs2.YEAR_MONTH
		and bs.MCARE_CONT = bs2.MCARE_CONT
		and bs.SUBGRP_ID = bs2.SUBGRP_ID
		and bs.EFF_DT = bs2.EFF_DT
		and bs.TERM_DT = bs2.TERM_DT
where
	bs2.PROD_CAT_CD = 'K'	--use medical to update!
	and
	bs2.BUS_SEG_1 <> ''	--make sure medical isn't blank!
	and
	bs.BUS_SEG_5 = ''	--update only blanks!

/************************************************************/

--Update all records based on '' if '' is not blank
UPDATE #bsAdd
set BUS_SEG_1 = bs2.BUS_SEG_1
	,BUS_SEG_2 = bs2.BUS_SEG_2
	,BUS_SEG_3 = bs2.BUS_SEG_3
	,BUS_SEG_4 = bs2.BUS_SEG_4
	,BUS_SEG_5 = bs2.BUS_SEG_5
from #bsAdd bs
	join BUS_SEG_DIM bs2
		on bs.GRP_ID = bs2.GRP_ID
		and bs.YEAR_MONTH = bs2.YEAR_MONTH
		and bs.MCARE_CONT = bs2.MCARE_CONT
		and bs.SUBGRP_ID = bs2.SUBGRP_ID
		and bs.EFF_DT = bs2.EFF_DT
		and bs.TERM_DT = bs2.TERM_DT
where
	bs2.PROD_CAT_CD = ''	--use medical to update!
	and
	bs2.BUS_SEG_1 <> ''	--make sure medical isn't blank!
	and
	bs.BUS_SEG_5 = ''	--update only blanks!

/************************************************************/

--select * from #bsAdd where BUS_SEG_1 = ''
select 
	0 as BUS_SEG_KEY
	,*
INTO HPXR_STAGE.stage.BUS_SEG_onetimeload20160127
from #bsAdd


drop table #bsAdd

