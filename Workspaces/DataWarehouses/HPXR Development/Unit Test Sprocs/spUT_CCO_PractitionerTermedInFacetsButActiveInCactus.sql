USE HPXR
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:	 James Hanson
-- Create date: 9/27/2019

-- =============================================
--exec spUT_CCO_PractitionerTermedInFacetsButActiveInCactus
CREATE OR ALTER PROCEDURE dbo.spUT_CCO_PractitionerTermedInFacetsButActiveInCactus
AS
BEGIN
	
	SET NOCOUNT ON;

	drop table if exists #foo
select distinct *
INTO #foo
from
(
 select distinct
  rtrim(cred.PRCR_ID) as FacetsPRCR_ID
  ,rtrim(pn.PRPR_ID) as FacetsPRPR_ID
  ,rtrim(prv.PRPR_NAME) as FacetsProviderName
  ,rtrim(prv.PRPR_NPI) as FacetsProviderNPI
  ,max(pn.NWPR_TERM_DT) as MaxTermDate
  --,cred.*
 --into #donkey
 from FACETS.dbo.CMC_NWPR_RELATION pn
  join FACETS.dbo.CMC_PRPR_PROV prv
   on pn.PRPR_ID = prv.PRPR_ID
  join FACETS.dbo.CMC_PRCR_CREDEN cred
   on prv.PRCR_ID = cred.PRCR_ID
 

 where
  pn.NWNW_ID like 'OHP%'
  and
  pn.NWPR_EFF_DT <> pn.NWPR_TERM_DT
  and
  prv.PRPR_ENTITY in ('P')
  
  --look for an active record... for that common prac, if an active record exists then don't include (not termed, duh!)
  and not exists
  (
   select top 1 1
   from  FACETS.dbo.CMC_NWPR_RELATION subPn
    join FACETS.dbo.CMC_PRPR_PROV subPrv
     on subPn.PRPR_ID = subPrv.PRPR_ID
   where 
    subPn.NWPR_TERM_DT >= getdate() 
    and 
    subPn.NWPR_EFF_DT <> subPn.NWPR_TERM_DT
    and
    subPrv.PRCR_ID = prv.PRCR_ID
  )
 group by 
  rtrim(cred.PRCR_ID)
  ,rtrim(pn.PRPR_ID)
  ,rtrim(prv.PRPR_NAME)
  ,rtrim(prv.PRPR_NPI) 
) facets
join --Inner Join.... pulling active from Cactus so if not Active in Cactus then assume termed
(
 select 
  p.PROVIDER_K as CactusPROVIDER_K
  ,rtrim(p.ID) as CactusPRCR_ID
  ,rtrim(p.NPI) as CactusProviderNPI
  ,rtrim(p.LONGNAME) as CactusProviderName
  ,ea.STATUS_RTK as CactusStatusRTK
  ,rtrim(sts.DESCRIPTION) as CactusStatusDescription
  ,ea.TERMINATION_DATE as CactusTerminationDate
 --INTO #anal
 from VISUALCACTUS.VISUALCACTUS.PROVIDERS p
  left join VISUALCACTUS.VISUALCACTUS.ENTITYASSIGNMENTS ea
   on p.PROVIDER_K = ea.PROVIDER_K
   --and p.ID = ea.ID
  join VISUALCACTUS.VISUALCACTUS.REFTABLE sts
   on ea.STATUS_RTK = sts.REFTABLE_K
 where 
  ea.RECORDTYPE = 'E'
  and
  sts.DESCRIPTION <> 'Termed' --Find Active Providers in Cactus
) cactii
  on 
  (
   facets.FacetsPRCR_ID = cactii.CactusPRCR_ID collate SQL_Latin1_General_CP1_CI_AS
   and
   cactii.CactusPRCR_ID <> ''
  )
  OR
  (
   facets.FacetsProviderNPI = cactii.CactusProviderNPI collate SQL_Latin1_General_CP1_CI_AS
   and cactii.CactusProviderNPI <> ''
   and cactii.CactusPRCR_ID = ''
  )

select count(*)
from #foo

END
GO
