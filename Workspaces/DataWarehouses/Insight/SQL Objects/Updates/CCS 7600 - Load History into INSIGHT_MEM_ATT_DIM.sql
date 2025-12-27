use HPXR

truncate table INSIGHT_MEM_ATT_DIM

--Load Historical attribute assignments into INSIGHT_MEM_ATT_DIM
INSERT INTO INSIGHT_MEM_ATT_DIM
select distinct
	convert(bigint,
		convert(varchar(255),1)	--Everything is Member level so far... so default to 1
		+convert(varchar(255),i.MEM_KEY) 
		+convert(varchar(255),i.PERIOD_END_DT_KEY)
	) as [INSIGHT_MEM_ATT_KEY]
	,'Member' as [MEM_LVL]
	,i.PERIOD_END_DT_KEY as  [MEM_DT_KEY]
	,i.MEM_KEY as [MEM_LVL_KEY]
	,[MEM_KEY]
	,0 as [MEDICAID_KEY]
	,[MED_PROD_KEY]
	,[PLAN_KEY]
	,[GRP_SUBGRP_KEY]
	,[BUS_SEG_SHORT_KEY]
	,[PCP_ASGN_PROV_KEY]
	,[PCP_ASGN_GRP_PROV_KEY]
	,[PCP_ASGN_SUPER_GRP_PROV_KEY]
	,[PCP_ATT_PROV_KEY]
	,[PCP_ATT_GRP_PROV_KEY]
	,[PCP_ATT_SUPER_GRP_PROV_KEY]
	,[PCP_FINAL_PROV_KEY]
	,[PCP_FINAL_GRP_PROV_KEY]
	,[PCP_FINAL_SUPER_GRP_PROV_KEY]
	,[PDP_ASGN_PROV_KEY]
	,[PDP_ASGN_GRP_PROV_KEY]
	,[PDP_ASGN_SUPER_GRP_PROV_KEY]
	,[PMHP_ASGN_PROV_KEY]
	,[PMHP_ASGN_GRP_PROV_KEY]
	,[PMHP_ASGN_SUPER_GRP_PROV_KEY]
	,i.RESULTS_EFF_DT as [MEM_ATT_EFF_DT]
	,i.RESULTS_TERM_DT as [MEM_ATT_TERM_DT]
	,[IS_CURRENT_IND]
	,0 as [UPD_AUDIT_KEY]
	,0 as [INS_AUDIT_KEY]
from vwINSIGHT_FACT_DAL_ONE_PAGE i
--already filtered for most current

select top 100 *
from INSIGHT_MEM_ATT_DIM
order by MEM_DT_KEY,MEM_ATT_EFF_DT

--truncate table INSIGHT_MEM_ATT_DIM