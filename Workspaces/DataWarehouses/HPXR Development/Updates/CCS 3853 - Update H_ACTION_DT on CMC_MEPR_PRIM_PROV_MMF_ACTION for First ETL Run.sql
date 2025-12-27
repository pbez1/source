use HPXR_STAGE

--Use on after initial full load of data. Updates the H_ACTION_DT to before the last ETL run 
--this will prevent the 1st ETL run from updating all records again

begin tran foo

declare @theDateTime datetime
set @theDateTime = dateadd(dd,-1,getdate())	--subtracts one day to ensure time is before prior ETL run

select H_ACTION_CD,H_ACTION_DT,count(*)
from [stage].[CMC_MEPR_PRIM_PROV_MMF_ACTION]
group by H_ACTION_CD,H_ACTION_DT

UPDATE 
	[stage].[CMC_MEPR_PRIM_PROV_MMF_ACTION]
set H_ACTION_DT = @theDateTime

select H_ACTION_CD,H_ACTION_DT,count(*)
from [stage].[CMC_MEPR_PRIM_PROV_MMF_ACTION]
group by H_ACTION_CD,H_ACTION_DT

--rollback tran foo
commit tran foo

