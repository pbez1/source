
--CDML_UMAUTH_ID column for PAs and CDML_UMREF_ID for Referrals on the  table! Doing an inner join to UMUM_REF_ID on CMC_UMUM_UTIL_MGT 
--In CMC_UMUM_UTIL_MGT, there are rows for PAs, IPs, and Referrals from Dynamo all together. All the Dynamo PA, Referral, and IP Stay numbers are padded so they have 9 digits, and each event type has a different first digit. 
--Referrals start with “1”, PAs start with “4”, IPs start with “6”. For example, a PA in Dynamo with a number of 785433 becomes 400785433 in CMC_UMUM_UTIL_MGMT. We’ve talked about converting all of our UM numbers into what Facets holds, but that’s still on the horizon.
use HPXR

--566,994 records on Dev
select
	cl.CLCL_ID
	,cl.CDML_SEQ_NO
	,cl.CDML_UMAUTH_ID
	,case 
		when ISNUMERIC(CDML_UMAUTH_ID) = 1
			then convert(varchar(10),convert(bigint,right(cl.CDML_UMAUTH_ID,8)))
		else CDML_UMAUTH_ID
	end as AUTH_NUM
INTO #Auths
from FACETS.dbo.CMC_CDML_CL_LINE cl
	join FACETS.dbo.CMC_UMUM_UTIL_MGT um
		on cl.CDML_UMAUTH_ID = um.UMUM_REF_ID
where
	CDML_UMAUTH_ID <> ''
	and
	CDML_UMAUTH_ID like '4%'
order by CLCL_ID,CDML_SEQ_NO desc

create clustered index Auth_Index1 on #Auths(CLCL_ID,CDML_SEQ_NO)

--set Auth Number on Claims
--check that the number of updates here matches total records in #Auths

--4m 55s in Dev
UPDATE CLAIM_FACT
set PRIOR_AUTH_NUMBER = a.AUTH_NUM
from #Auths a
where
	CLAIM_FACT.CLAIM_ID = a.CLCL_ID
	and CLAIM_FACT.CLAIM_NUM = a.CDML_SEQ_NO

Drop Table #Auths