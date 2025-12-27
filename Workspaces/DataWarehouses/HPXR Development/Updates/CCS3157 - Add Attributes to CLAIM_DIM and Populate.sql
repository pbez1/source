use HPXR

--Add SUBMISSION_TYPE Column to CLAIM_DIM
ALTER TABLE dbo.CLAIM_DIM 
	ADD SUBMISSION_TYPE VARCHAR(25) NULL
GO
--add NUM_TOUCHES to CLAIM_DIM
ALTER TABLE dbo.CLAIM_DIM 
	ADD NUM_TOUCHES int	NULL
GO
--add TOUCHES_RANGE to CLAIM_DIM
ALTER TABLE dbo.CLAIM_DIM 
		ADD TOUCHES_RANGE varchar(25) NULL
GO
--add TOUCHES_RANGE to CLAIM_DIM
ALTER TABLE dbo.CLAIM_DIM 
		ADD STS_GRP varchar(25) NULL
GO
--Populate SUBMISSION_TYPE based on defined logic
--17:06 on dev
UPDATE CLAIM_DIM
set SUBMISSION_TYPE = 
	CASE 
         WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) IN ( '0', '1', '2', '3', '5' ) THEN 
         'Manual' 
         WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) = '7' 
              AND CF.MICRFLM_ID = '' THEN 'Electronic' 
         WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) = '7' 
              AND CF.MICRFLM_ID <> '' THEN 'OCR' 
         WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) = '6' THEN 'OCR' 
         WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) = '4' THEN 'Pharmacy' 
		 else 'Other'
       END
from CLAIM_FACT CF
where 
	CF.CLAIM_ID = CLAIM_DIM.CLAIM_ID



--Populate NUM_TOUCHES and TOUCHES_RANGE
--00:06 on dev
select 
	CLCL_ID
	,Count(CLST_SEQ_NO) as NUM_TOUCHES
	, CASE 
         WHEN Count(CLST_SEQ_NO) IS NULL THEN '0 Touches' 
         WHEN Count(CLST_SEQ_NO) BETWEEN 1 AND 3 THEN '1 - 3 Touches' 
         WHEN Count(CLST_SEQ_NO) BETWEEN 4 AND 6 THEN '4 - 6 Touches' 
         WHEN Count(CLST_SEQ_NO) > 6 THEN '7+ Touches' 
         ELSE 'Unknown' 
       END as TOUCHES_RANGE
INTO #ClaimTouches   
from FACETS.dbo.CMC_CLST_STATUS
where 
	USUS_ID <> 'batch_user'
group by 
	CLCL_ID

create clustered index index1 on #ClaimTouches(CLCL_ID)

--06:46 on Dev
UPDATE CLAIM_DIM
set NUM_TOUCHES = ClaimTouches.NUM_TOUCHES
,TOUCHES_RANGE = ClaimTouches.TOUCHES_RANGE
from #ClaimTouches ClaimTouches
where CLAIM_DIM.CLAIM_ID = ClaimTouches.CLCL_ID
--and CLAIM_DIM.CLAIM_ID in (select distinct CMC_CLCL_CLAIM.CLCL_ID from HPXR.[stage].[CMC_CLCL_CLAIM])	--validation for Dev ETL to Dev Update script

--01:55 on dev
UPDATE CLAIM_DIM
set NUM_TOUCHES = 0
	,TOUCHES_RANGE = '0 Touches'
where NUM_TOUCHES is null

drop table #ClaimTouches


--Populate STS_GRP
--02:51 on Dev
UPDATE CLAIM_DIM
set STS_GRP =
	case STS_CD
		when '01' then 'Unprocessed'
		when '02' then 'Processed'
		when '10' then 'Pended'
		when '11' then 'Pended'
		when '13' then 'Unclassified'
		when '14' then 'Unclassified'
		when '15' then 'Pended'
		when '16' then 'Pended'
		when '17' then 'Unclassified'
		when '18' then 'Unclassified'
		when '19' then 'Unclassified'
		when '81' then 'Processed'
		when '82' then 'Unclassified'
		when '88' then 'Unclassified'
		when '89' then 'Processed'
		when '91' then 'Processed'
		when '92' then 'Unclassified'
		when '93' then 'Unclassified'
		when '95' then 'Unclassified'
		when '97' then 'Unclassified'
		when '99' then 'Unclassified'
	else 'Unclassified'
	end
where STS_GRP is null

/* test query - compare to ClaimsProcessingCube 
select 
	left(PD_DT_KEY,6),cd.SUBMISSION_TYPE,count(distinct cf.CLAIM_ID)
from CLAIM_FACT cf
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where
	--cf.PD_DT_KEY between 20120101 and 20121231
	--and cf.[RCVD_DT_KEY] >= 20110101
	--and 
	SUBMISSION_TYPE is null
group by cd.SUBMISSION_TYPE,left(PD_DT_KEY,6)
order by cd.SUBMISSION_TYPE,left(PD_DT_KEY,6)



select TOUCHES_RANGE,count(distinct cf.CLAIM_ID),count(*)
from HPXR.dbo.CLAIM_FACT cf
	join HPXR.dbo.CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where 
	cf.PD_DT_KEY between 20120101 and 20121231
	and
	cf.[SERV_TO_DT_KEY] >= 20090101
group by TOUCHES_RANGE
order by TOUCHES_RANGE

select TOUCHES_RANGE,count(distinct cf.CLAIM_ID),count(*)
from HPXR.dbo.CLAIM_FACT cf
	join HPXR.dbo.CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
where cf.CLAIM_ID in (select distinct CMC_CLCL_CLAIM.CLCL_ID from HPXR.[stage].[CMC_CLCL_CLAIM])
group by TOUCHES_RANGE
order by TOUCHES_RANGE


select STS_GRP,count(*),count(distinct cf.CLAIM_ID)
from CLAIM_FACT cf
join HPXR.dbo.CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
	where cf.CLAIM_ID in (select distinct CMC_CLCL_CLAIM.CLCL_ID from HPXR.[stage].[CMC_CLCL_CLAIM])
group by STS_GRP

select STS_CD,STS_GRP,count(*)
from CLAIM_DIM
group by STS_CD,STS_GRP

--end test */

/*
	
TOUCHES_RANGE	(No column name)	(No column name)
0 Touches	22427	34825
1 - 3 Touches	6136	17498
4 - 6 Touches	291	1118
7+ Touches	26	144

STS_GRP	(No column name)	(No column name)
Pended	13342	4880
Processed	13502	12457
Unclassified	71	19
Unprocessed	26670	11524

*/
