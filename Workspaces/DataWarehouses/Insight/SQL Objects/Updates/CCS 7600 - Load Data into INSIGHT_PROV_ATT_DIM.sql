USE HPXR

truncate table INSIGHT_PROV_ATT_DIM

INSERT INTO INSIGHT_PROV_ATT_DIM
select
	convert(bigint,
		convert(varchar(255),9)+	--Prov_LVL = NA so list as 9
		convert(varchar(255),abs(-1))+	--prov_key
		convert(varchar(255),DT_KEY)
		
	) *  -1	--prov_key
	 as [INSIGHT_PROV_ATT_KEY]
	,'NA' as [PROV_LVL]
	,DT_KEY as [PROV_DT_KEY]
	,-1 as [PROV_LVL_KEY]
	,-1 as [PROV_KEY]
	,-1 as [PROV_GRP_KEY]
	,-1 as [SUPER_GRP_PROV_KEY]
	,'1900-01-01 00:00:00.000' as [PROV_ATT_EFF_DT]
	,'9999-12-31 00:00:00.000' as [PROV_ATT_TERM_DT]
	,'Y' as [IS_CURRENT_IND]
	,0 as [UPD_AUDIT_KEY]
	,0 as [INS_AUDIT_KEY]
FROM DATE_DIM
where DATE_DIM.LAST_DAY_IN_MONTH = 1
and DATE_DIM.DT_KEY between 20150101 and 20301231 
order by DT_KEY
	
	/*
	declare @myInt int
	set @myInt = -1

	select @myInt % (abs(@myInt)-1)
	*/