use HPXR

select SUBSCRIBER_ID,MIN(EXCHANGE_EMS_SUBSCRIBER_KEY) as MinKey, MAX(EXCHANGE_EMS_SUBSCRIBER_KEY) as MaxKey
INTO #ExchangeSubDups
from [dbo].[EXCHANGE_EMS_SUBSCRIBER_DIM]
group by SUBSCRIBER_ID
having count(*) > 1


UPDATE dbo.EXCHANGE_EMS_FACT
set EXCHANGE_EMS_SUBSCRIBER_KEY = MaxKey
from #ExchangeSubDups dup
where
	EXCHANGE_EMS_FACT.EXCHANGE_EMS_SUBSCRIBER_KEY = MinKey

delete from [dbo].[EXCHANGE_EMS_SUBSCRIBER_DIM]
where EXCHANGE_EMS_SUBSCRIBER_KEY in
(
	select MinKey
	from #ExchangeSubDups
)

drop table #ExchangeSubDups
