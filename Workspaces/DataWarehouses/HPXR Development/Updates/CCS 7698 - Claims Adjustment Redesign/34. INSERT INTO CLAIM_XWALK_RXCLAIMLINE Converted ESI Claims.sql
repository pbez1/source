use HPXR

--701,664
INSERT INTO CLAIM_XWALK_RXCLAIMLINE
select distinct
	cf.CLAIM_FACT_KEY
	,cf.CLAIM_ID
	,cf.CLAIM_NUM
	,cd.REVERSAL_IND
	,rf.DATA_SOURCE_ID
	,'1:1'  as MATCH_CD
	,'One to One Match Between CLAIM_FACT and RXCLAIMLINE_FACT' as MATCH_DESC
	,0 as INS
	,0 as UPD
from FACETS.[dbo].[aaESIClaimsConverted] esi
	join CLAIM_FACT cf
		on esi.CLCL_ID = cf.CLAIM_ID
	join CLAIM_DIM cd
		on cf.CLAIM_KEY = cd.CLAIM_KEY
		and cd.REVERSAL_IND = 'N'
	join RXCLAIMLINE_FACT rf
		on esi.esi_ref_no = rf.REFERENCE_ID
		and left(esi.CLCL_ID,10) = left(rf.CLAIM_ID,10)
