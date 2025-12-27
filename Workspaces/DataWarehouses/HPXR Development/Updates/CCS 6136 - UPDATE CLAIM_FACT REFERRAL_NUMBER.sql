
--CDML_UMAUTH_ID column for PAs and CDML_UMREF_ID for Referrals on the  table! Doing an inner join to UMUM_REF_ID on CMC_UMUM_UTIL_MGT 
--In CMC_UMUM_UTIL_MGT, there are rows for PAs, IPs, and Referrals from Dynamo all together. All the Dynamo PA, Referral, and IP Stay numbers are padded so they have 9 digits, and each event type has a different first digit. 
--Referrals start with “1”, PAs start with “4”, IPs start with “6”. For example, a PA in Dynamo with a number of 785433 becomes 400785433 in CMC_UMUM_UTIL_MGMT. We’ve talked about converting all of our UM numbers into what Facets holds, but that’s still on the horizon.
use HPXR

--159,661 records on Dev
--3m 35 sec on dev
select
	cl.CLCL_ID
	,cl.CDML_SEQ_NO
	,cl.CDML_UMREF_ID
	,case 
		when ISNUMERIC(CDML_UMREF_ID) = 1
			then convert(varchar(10),convert(bigint,right(cl.CDML_UMREF_ID,8)))
		else CDML_UMREF_ID
	end as REF_NUM
INTO #Referrals
from FACETS.dbo.CMC_CDML_CL_LINE cl
	join FACETS.dbo.CMC_UMUM_UTIL_MGT um
		on cl.CDML_UMREF_ID = um.UMUM_REF_ID
where
	CDML_UMREF_ID <> ''
	and
	CDML_UMREF_ID like '1%'
order by CLCL_ID,CDML_SEQ_NO desc

create clustered index Auth_Index1 on #Referrals(CLCL_ID,CDML_SEQ_NO)

--set Auth Number on Claims
--check that the number of updates here matches total records in #Auths
--3:25
UPDATE CLAIM_FACT
set REFERRAL_NUMBER = r.REF_NUM
from #Referrals r
where
	CLAIM_FACT.CLAIM_ID = r.CLCL_ID
	and CLAIM_FACT.CLAIM_NUM = r.CDML_SEQ_NO

Drop Table #Referrals