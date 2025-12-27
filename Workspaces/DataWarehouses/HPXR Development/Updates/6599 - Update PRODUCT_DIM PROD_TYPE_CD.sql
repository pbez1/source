use HPXR


select PROD_TYPE_CD
	,PROD_TYPE_DESC
	,count(*)
from HPXR.dbo.PRODUCT_DIM
--where PROD_TYPE_DESC not in ('Medicaid','PPO','HMO')
group by 
	PROD_TYPE_CD
	,PROD_TYPE_DESC
order by PROD_TYPE_CD

--Changes to Unkonwn - these are PROD_IDs no longer in Facets source tables used to load dimension and shoudl not be used

UPDATE HPXR.dbo.PRODUCT_DIM
set PROD_TYPE_CD = 'UNK'
	,PROD_TYPE_DESC = 'Unknown'
where PROD_TYPE_DESC = 'Commercial PPO'

UPDATE HPXR.dbo.PRODUCT_DIM
set PROD_TYPE_CD = 'UNK'
	,PROD_TYPE_DESC = 'Unknown'
where PROD_TYPE_CD = 'N'

UPDATE HPXR.dbo.PRODUCT_DIM
set PROD_TYPE_CD = 'UNK'
	,PROD_TYPE_DESC = 'Unknown'
where PROD_TYPE_CD = 'M'


--Change all non Medical products to blank values
UPDATE HPXR.dbo.PRODUCT_DIM
set PROD_TYPE_CD = ''
	,PROD_TYPE_DESC = ''
where 
	PROD_CAT_CD not in ('M','')
	and
	substring(PROD_ID,2,1) <> 'M'



	
select PROD_TYPE_CD
	,PROD_TYPE_DESC
	,count(*)
from HPXR.dbo.PRODUCT_DIM
--where PROD_TYPE_DESC not in ('Medicaid','PPO','HMO')
group by 
	PROD_TYPE_CD
	,PROD_TYPE_DESC
order by PROD_TYPE_CD

--commit tran foo
--rollback tran foo
