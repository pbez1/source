USE HPXR
GO

ALTER TABLE [dbo].[RXCLAIMLINE_FACT]
ADD COINS_AMT money NULL
GO
/*
--testing
select rf.PD_QTY,rf.ORIG_QTY,*
from RXCLAIMLINE_FACT rf
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
where
	rd.DATA_SOURCE_CD = 'CRMRK-PAL'
	--rd.DATA_SOURCE_CD = 'ESI'
	and
	isnull(rf.PD_QTY,0)= 0


select rf.COINS_AMT,rf.EXCESS_COPAY_AMT, DEDUCTIBLE_AMT,*
from RXCLAIMLINE_FACT rf
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
where
	rd.DATA_SOURCE_CD = 'CRMRK-PAL'
	--rd.DATA_SOURCE_CD = 'ESI'
	and rf.COINS_AMT is null
	--and rf.EXCESS_COPAY_AMT <> 0
	--and CLAIM_ID like '1341663599%'



--target val
select sum(rf.COINS_AMT)
from RXCLAIMLINE_FACT rf
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
where
	rd.DATA_SOURCE_CD = 'CRMRK-PAL'

--source val
select sum([Coinsurance])
from FACETS.[dbo].[aaCaremarkRxClaimDetail]
where ProcessStatus = '99'

select *
from CLAIM_FACT
where CLAIM_ID like '1341663599%'
*/
--end testing