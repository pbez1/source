use HPXR


sp_rename 'INSIGHT_FACT','INSIGHT_FACT_bu'
sp_rename 'INSIGHT_FACT_TEMP','INSIGHT_FACT'


drop table INSIGHT_FACT_bu