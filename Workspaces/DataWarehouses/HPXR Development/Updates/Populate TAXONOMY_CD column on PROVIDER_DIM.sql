
-- =================================
-- Populate TAXONOMY_CD column on PROVIDER_DIM.sql
-- Created By: James Hanson
-- Created Date: 2012-04-03
-- 
-- Edits:
-- 2012-04-03: Created Script to add column to table
-- =================================


begin tran foo

--10 seconds ETL dev
Update dbo.PROVIDER_DIM
set TAXONOMY_CD = CMC_PRPR_PROV.PRPR_TAXONOMY_CD
from FACETS.dbo.CMC_PRPR_PROV
where
	PROVIDER_DIM.PROV_SRCKEY = CMC_PRPR_PROV.PRPR_ID

select top 10000 *
FROM dbo.PROVIDER_DIM

--rollback tran foo
commit tran foo

