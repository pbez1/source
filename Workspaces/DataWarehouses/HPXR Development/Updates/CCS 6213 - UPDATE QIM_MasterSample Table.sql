use ANALYTICS_ADHOC

--Update table - add in Identity field, DELETED flag and DELETED Datetime

select *
into dbo.QIM_MasterSample_20161130
from dbo.QIM_MasterSample


drop table dbo.QIM_MasterSample

create table dbo.QIM_MasterSample
	(QIM_SAMPLE_SYSID int identity(1,1) primary key
	,RUN_TYPE varchar(10) not null
	,REPORT_START date not null
	,REPORT_END date not null
	,YEAR_MONTH_START int
	,YEAR_MONTH_END int
	,MEASURE_ID char(3) not null
	,MEDICAID_NUM varchar(20) not null
	,MEM_SRCKEY varchar(20)
	,GRP_SRCKEY varchar(20)
	,SUBGRP_SRCKEY varchar(20) not null
	,SUBGRP_NAME varchar(100)
	,PCP_PROV_SRCKEY varchar(20)
	,PCPGRP_PROV_SRCKEY varchar(20)
	,SERV_PROV_SRCKEY varchar(20)
	,FIRST_NAME varchar(20)
	,MID_INIT char(1)
	,LAST_NAME varchar(40)
	,BIRTH_DT date
	,AGE tinyint
	,AGEGROUP char(5)
	,SEX_CD char(1)
	,EVENT_DT date not null
	,NUMER_COMPLIANT_DT date
	,NUMER float
	,DENOM float
	,DT_STAMP datetime default getdate()
	,DELETED bit default 0
	,DELETED_DT datetime)


alter table dbo.QIM_MasterSample
	add constraint ix_QIM_MasterSample unique (RUN_TYPE, REPORT_START, REPORT_END,
		MEASURE_ID, MEDICAID_NUM, SUBGRP_SRCKEY, EVENT_DT, DELETED, DELETED_DT)


insert into QIM_MasterSample
	(RUN_TYPE
	,REPORT_START
	,REPORT_END
	,YEAR_MONTH_START
	,YEAR_MONTH_END
	,MEASURE_ID
	,MEDICAID_NUM
	,MEM_SRCKEY
	,GRP_SRCKEY
	,SUBGRP_SRCKEY
	,SUBGRP_NAME
	,PCP_PROV_SRCKEY
	,PCPGRP_PROV_SRCKEY
	,SERV_PROV_SRCKEY
	,FIRST_NAME
	,MID_INIT
	,LAST_NAME
	,BIRTH_DT
	,AGE
	,AGEGROUP
	,SEX_CD
	,EVENT_DT
	,NUMER_COMPLIANT_DT
	,NUMER
	,DENOM
	,DT_STAMP)
select RUN_TYPE
	,REPORT_START
	,REPORT_END
	,YEAR_MONTH_START
	,YEAR_MONTH_END
	,MEASURE_ID
	,MEDICAID_NUM
	,MEM_SRCKEY
	,GRP_SRCKEY
	,SUBGRP_SRCKEY
	,SUBGRP_NAME
	,PCP_PROV_SRCKEY
	,PCPGRP_PROV_SRCKEY
	,SERV_PROV_SRCKEY
	,FIRST_NAME
	,MID_INIT
	,LAST_NAME
	,BIRTH_DT
	,AGE
	,AGEGROUP
	,SEX_CD
	,EVENT_DT
	,NUMER_COMPLIANT_DT
	,NUMER
	,DENOM
	,DT_STAMP
from QIM_MasterSample_20161130

drop table QIM_MasterSample_20161130
