use HPXR

--Find HIOS DIM records to remove
--91 in devdb2
select DISTINCT HIOS_KEY
INTO #HIOS_DELETES
from HPXR.dbo.HIOS_DIM
	left join 
	(
		select distinct aaExchangePlanXwalk.ExchangePlanID, aaExchangePlanXwalk.PDPD_ID, aaExchangePlanXwalk.EffectiveDt, aaExchangePlanXwalk.TermDt
		from FACETS.dbo.aaExchangePlanXwalk aaExchangePlanXwalk
		join FACETS.dbo.CMC_PDDS_PROD_DESC AS PDDS
			 on aaExchangePlanXwalk.PDPD_ID = PDDS.PDPD_ID
		Join FACETS.dbo.CMC_MCTR_CD_TRANS AS MCTR 
			ON PDDS.PDDS_MCTR_VAL2 = MCTR.MCTR_VALUE
			and RTRIM(LTRIM(aaExchangePlanXwalk.ExchangePlanID)) = RTRIM(LTRIM(MCTR.MCTR_DESC))
		Where 
			MCTR.MCTR_ENTITY='PDDS' 
			and MCTR.MCTR_TYPE='VAL' 
			and PDDS.PDDS_MCTR_VAL2 <> ''
			and len(MCTR_DESC) = 17
	) aaExchangePlanXwalk
		on HIOS_DIM.HIOS_PLAN_ID = aaExchangePlanXwalk.ExchangePlanID
		and HIOS_DIM.PROD_ID = aaExchangePlanXwalk.PDPD_ID
		and HIOS_DIM.EFF_DATE = aaExchangePlanXwalk.EffectiveDt
		and HIOS_DIM.TERM_DATE = aaExchangePlanXwalk.TermDt
where
	aaExchangePlanXwalk.ExchangePlanID is null
	and HIOS_DIM.HIOS_KEY <> 0


UPDATE ELIGIBILITY_FACT
set HIOS_KEY = 0
FROM #HIOS_DELETES del
where ELIGIBILITY_FACT.HIOS_KEY = del.HIOS_KEY

UPDATE MEMBER_MONTH_FACT
set HIOS_KEY = 0
FROM #HIOS_DELETES del
where MEMBER_MONTH_FACT.HIOS_KEY = del.HIOS_KEY

--Remove bad records from HIOS_DIM
delete from HIOS_DIM
where HIOS_KEY in 
(
	select HIOS_KEY
	from #HIOS_DELETES
)

drop table #HIOS_DELETES

--update records in MMF not assigned appropriatley
UPDATE MEMBER_MONTH_FACT
	SET HIOS_KEY = hios.HIOS_KEY
from MEMBER_MONTH_FACT mmf
	join PRODUCT_DIM prd
		on mmf.PROD_KEY = prd.PROD_KEY
	join HIOS_DIM hios
		on prd.PROD_ID = hios.PROD_ID
		and mmf.YEAR_MONTH_DT_KEY between convert(varchar(8),hios.EFF_DATE,112) and convert(varchar(8),hios.TERM_DATE,112)
where
	hios.HIOS_KEY <> mmf.HIOS_KEY


--find records in EF not assigned appropriatley
UPDATE ELIGIBILITY_FACT
	SET HIOS_KEY = hios.HIOS_KEY
from ELIGIBILITY_FACT ef
	join PRODUCT_DIM prd
		on ef.PROD_KEY = prd.PROD_KEY
	join HIOS_DIM hios
		on prd.PROD_ID = hios.PROD_ID
		and ef.ELIG_DT_KEY <= convert(varchar(8),hios.TERM_DATE,112)
		and ef.REC_CNCL_DT_KEY >= convert(varchar(8),hios.EFF_DATE,112)
where
	hios.HIOS_KEY <> ef.HIOS_KEY

