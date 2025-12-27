use HPXR


drop table if exists #ClaimRxAdjIDs

select 
	CLCL_ID
	,ClaimType
	,DocumentNumber
	,case when ltrim(rtrim(ClaimType)) = 'AA'
	then AdjustmentDate
	else RecapProcessDate
	end as PaidDate
	,(ROW_NUMBER() OVER (
						Partition by CLCL_ID,case when ltrim(rtrim(ClaimType)) = 'RV' then 'RV' else '20' end 
						order by 
							case when ltrim(rtrim(ClaimType)) = 'AA'
								then AdjustmentDate
							else RecapProcessDate
						end)) - 1 as RowNum
INTO #ClaimRxAdjIDs
from PSE.dbo.ClaimRx
where ProcessStatus = '99'
and CLCL_ID is not null and CLCL_ID <> ''

--group by		
--	CLCL_ID
--	,case when ltrim(rtrim(ClaimType)) = 'AA'
--	then AdjustmentDate
--	else RecapProcessDate
--	end
order by 
	CLCL_ID
	,case 
		when ltrim(rtrim(ClaimType)) = 'AA'
			then AdjustmentDate
		else RecapProcessDate
	end
	,ClaimType desc

drop table if exists #ClaimRxAdjIDsFullCLID

select
	convert(varchar(10),left(CLCL_ID,10))+'0'+convert(varchar(10),RowNum) as FULL_CLCL_ID
	,*
INTO #ClaimRxAdjIDsFullCLID
from #ClaimRxAdjIDs

create clustered index ClaimRxAdjIDsFullCLID_index1 on #ClaimRxAdjIDsFullCLID(FULL_CLCL_ID)
create nonclustered index ClaimRxAdjIDsFullCLID_index2 on #ClaimRxAdjIDsFullCLID(DocumentNumber)


	drop table if exists #resTempCrmk

select distinct	
	cf.CLAIM_FACT_KEY
	,cf.CLAIM_ID
	,cf.CLAIM_NUM
	,cd.REVERSAL_IND
	,rf.DATA_SOURCE_ID
	,convert(varchar(200),'1:1') as MATCH_CD
	,convert(varchar(200),'One to One Match Between CLAIM_FACT and RXCLAIMLINE_FACT') as MATCH_DESC
	,cd.SOURCE_CD
	,rd.DATA_SOURCE_CD
	,0 as INS
	,0 as UPD
INTO #resTempCrmk
from --HPXR.stage.CMC_CLCL_CLAIM clcl
	--join 
	#ClaimRxAdjIDsFullCLID xwalk
	join CLAIM_FACT cf 
		on cf.CLAIM_ID = xwalk.FULL_CLCL_ID
	--	on cf.CLAIM_ID = clcl.CLCL_ID
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
		and case when xwalk.ClaimType = 'RV' then 'Y' else 'N' end = cd.REVERSAL_IND
	join PROVIDER_DIM servPrv
		on cf.SERV_PROV_KEY = servPrv.PROV_KEY
	join PRODUCT_DIM prod
		on cf.PROD_KEY = prod.PROD_KEY	
	join RXCLAIMLINE_FACT rf
		on rf.REFERENCE_ID = xwalk.DocumentNumber
		and left(rf.CLAIM_ID,10) = left(cf.CLAIM_ID,10)
		and rf.DATA_SOURCE_ID <> ''
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
where

	--cf.CLAIM_ID like '1340105018%' and
	--cf.SERV_FROM_DT_KEY between 20180101 and 20180131 and
	prod.PROD_CAT_CD = 'K'	--Pharmacy Claims
order by cf.CLAIM_ID,REVERSAL_IND

--pull remaining to original
INSERT INTO #resTempCrmk
select distinct	
	cf.CLAIM_FACT_KEY
	,cf.CLAIM_ID
	,cf.CLAIM_NUM
	,cd.REVERSAL_IND
	,rf.DATA_SOURCE_ID
	, case 
		when cd.REVERSAL_IND = 'Y' 
			then 'NMORIGREV' 
		when cd.REVERSAL_IND = 'N' 
			then 'NMORIGADJ' 
		else 'NM'
	end as MATCH_CD

	 ,case 
		when cd.REVERSAL_IND = 'Y' 
			then 'Reversal not in Rx - Match to Original'
		when cd.REVERSAL_IND = 'N' 
			then 'Adjustment not in Rx - Match to Original' 
		else 'No Match Could be Found'
	end  as MATCH_DESC
	,cd.SOURCE_CD
	,rd.DATA_SOURCE_CD
	,0 as INS
	,0 as UPD

from --HPXR.stage.CMC_CLCL_CLAIM clcl
	--join 
	#ClaimRxAdjIDsFullCLID xwalk
	join CLAIM_FACT cf 
		on left(cf.CLAIM_ID,10) = left(xwalk.FULL_CLCL_ID,10)
	--	on cf.CLAIM_ID = clcl.CLCL_ID
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
		--and case when xwalk.ClaimType = 'RV' then 'Y' else 'N' end = cd.REVERSAL_IND
	join PROVIDER_DIM servPrv
		on cf.SERV_PROV_KEY = servPrv.PROV_KEY
	join PRODUCT_DIM prod
		on cf.PROD_KEY = prod.PROD_KEY	
	join RXCLAIMLINE_FACT rf
		on rf.REFERENCE_ID = xwalk.DocumentNumber
		and left(rf.CLAIM_ID,10) = left(cf.CLAIM_ID,10)
		and rf.DATA_SOURCE_ID <> ''
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
	left join #resTempCrmk ya
		on cf.CLAIM_FACT_KEY = ya.CLAIM_FACT_KEY
where
	xwalk.FULL_CLCL_ID like '%00'	--pull original
	and
	xwalk.ClaimType <> 'RV'
	and
	xwalk.ClaimType <> 'AA'
	and
	--cf.CLAIM_ID like '1340105018%' and
	--cf.SERV_FROM_DT_KEY between 20180101 and 20180131 and
	prod.PROD_CAT_CD = 'K'	--Pharmacy Claims
	and
	ya.CLAIM_ID is null	--not already in table
order by cf.CLAIM_ID,REVERSAL_IND

--put in claims wih no original (rather the original is an adjustment)
INSERT INTO #resTempCrmk
select distinct	
	cf.CLAIM_FACT_KEY
	,cf.CLAIM_ID
	,cf.CLAIM_NUM
	,cd.REVERSAL_IND
	,rf.DATA_SOURCE_ID
	, case 
		when cd.REVERSAL_IND = 'Y' 
			then 'NMORIGREV' 
		when cd.REVERSAL_IND = 'N' 
			then 'NMORIGADJ' 
		else 'NM'
	end as MATCH_CD

	 ,case 
		when cd.REVERSAL_IND = 'Y' 
			then 'Reversal not in Rx - Match to Original'
		when cd.REVERSAL_IND = 'N' 
			then 'Adjustment not in Rx - Match to Original' 
		else 'No Match Could be Found'
	end  as MATCH_DESC
	,cd.SOURCE_CD
	,rd.DATA_SOURCE_CD
	,0 as INS
	,0 as UPD
from --HPXR.stage.CMC_CLCL_CLAIM clcl
	--join 
	#ClaimRxAdjIDsFullCLID xwalk
	join CLAIM_FACT cf 
		on left(cf.CLAIM_ID,10) = left(xwalk.FULL_CLCL_ID,10)
	--	on cf.CLAIM_ID = clcl.CLCL_ID
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
		--and case when xwalk.ClaimType = 'RV' then 'Y' else 'N' end = cd.REVERSAL_IND
	join PROVIDER_DIM servPrv
		on cf.SERV_PROV_KEY = servPrv.PROV_KEY
	join PRODUCT_DIM prod
		on cf.PROD_KEY = prod.PROD_KEY	
	join RXCLAIMLINE_FACT rf
		on rf.REFERENCE_ID = xwalk.DocumentNumber
		and left(rf.CLAIM_ID,10) = left(cf.CLAIM_ID,10)
		and rf.DATA_SOURCE_ID <> ''
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
	left join #resTempCrmk ya
		on cf.CLAIM_FACT_KEY = ya.CLAIM_FACT_KEY
where
	xwalk.FULL_CLCL_ID like '%00'	--pull original
	and
	xwalk.ClaimType <> 'RV'
	and
	xwalk.ClaimType = 'AA'	--pull in adjustment as original only (since we already tried using the non ajdustments\revs to link back
	and
	--cf.CLAIM_ID like '1340105018%' and
	--cf.SERV_FROM_DT_KEY between 20180101 and 20180131 and
	prod.PROD_CAT_CD = 'K'	--Pharmacy Claims
	and
	ya.CLAIM_ID is null	--not already in table
order by cf.CLAIM_ID,REVERSAL_IND


--put in claims wih no original (rather the original is a reversal)
INSERT INTO #resTempCrmk
select distinct	
	cf.CLAIM_FACT_KEY
	,cf.CLAIM_ID
	,cf.CLAIM_NUM
	,cd.REVERSAL_IND
	,rf.DATA_SOURCE_ID
	, case 
		when cd.REVERSAL_IND = 'Y' 
			then 'NMORIGREV' 
		when cd.REVERSAL_IND = 'N' 
			then 'NMORIGADJ' 
		else 'NM'
	end as MATCH_CD

	 ,case 
		when cd.REVERSAL_IND = 'Y' 
			then 'Reversal not in Rx - Match to Original'
		when cd.REVERSAL_IND = 'N' 
			then 'Adjustment not in Rx - Match to Original' 
		else 'No Match Could be Found'
	end  as MATCH_DESC
	,cd.SOURCE_CD
	,rd.DATA_SOURCE_CD
	,0 as INS
	,0 as UPD
from --HPXR.stage.CMC_CLCL_CLAIM clcl
	--join 
	#ClaimRxAdjIDsFullCLID xwalk
	join CLAIM_FACT cf 
		on left(cf.CLAIM_ID,10) = left(xwalk.FULL_CLCL_ID,10)
	--	on cf.CLAIM_ID = clcl.CLCL_ID
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
		--and case when xwalk.ClaimType = 'RV' then 'Y' else 'N' end = cd.REVERSAL_IND
	join PROVIDER_DIM servPrv
		on cf.SERV_PROV_KEY = servPrv.PROV_KEY
	join PRODUCT_DIM prod
		on cf.PROD_KEY = prod.PROD_KEY	
	join RXCLAIMLINE_FACT rf
		on rf.REFERENCE_ID = xwalk.DocumentNumber
		and left(rf.CLAIM_ID,10) = left(cf.CLAIM_ID,10)
		and rf.DATA_SOURCE_ID <> ''
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
	left join #resTempCrmk ya
		on cf.CLAIM_FACT_KEY = ya.CLAIM_FACT_KEY
where
	xwalk.FULL_CLCL_ID like '%00'	--pull original
	and
	xwalk.ClaimType = 'RV'
	and
	--cf.CLAIM_ID like '1340105018%' and
	--cf.SERV_FROM_DT_KEY between 20180101 and 20180131 and
	prod.PROD_CAT_CD = 'K'	--Pharmacy Claims
	and
	ya.CLAIM_ID is null	--not already in table
order by cf.CLAIM_ID,REVERSAL_IND


INSERT INTO CLAIM_XWALK_RXCLAIMLINE
select
	r.CLAIM_FACT_KEY
	,r.CLAIM_ID
	,r.CLAIM_NUM
	,r.REVERSAL_IND
	,r.DATA_SOURCE_ID
	,r.MATCH_CD
	,r.MATCH_DESC
	,r.INS
	,r.UPD
from #resTempCrmk r
