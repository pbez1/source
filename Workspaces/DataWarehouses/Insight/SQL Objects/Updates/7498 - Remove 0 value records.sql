use HPXR

--nbr
while 
EXISTS (
select top 1 INSIGHT_FACT_KEY
	from INSIGHT_FACT
	where 
		RESULT_NBR = 0
		and 
		INSIGHT_KEY not in (7,8)
)

BEGIN
	delete INSIGHT_FACT
	where INSIGHT_FACT_KEY in
	(
		select top 1000000 INSIGHT_FACT_KEY
		from INSIGHT_FACT
		where 
			RESULT_NBR = 0
			and 
			INSIGHT_KEY not in (7,8)
			
	)
END
	

--num/den
while 
EXISTS (
select top 1 INSIGHT_FACT_KEY
	from INSIGHT_FACT
	where 
		RESULT_NUM = 0
		and
		RESULT_DEN = 0

)

BEGIN
	delete INSIGHT_FACT
	where INSIGHT_FACT_KEY in
	(
		select top 1000000 INSIGHT_FACT_KEY
		from INSIGHT_FACT
		where 
			RESULT_NUM = 0
			and
			RESULT_DEN = 0
	)
END

	