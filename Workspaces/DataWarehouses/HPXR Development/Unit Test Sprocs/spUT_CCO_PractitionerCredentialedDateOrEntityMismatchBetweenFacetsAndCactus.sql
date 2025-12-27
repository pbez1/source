USE HPXR
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:	 James Hanson
-- Create date: 11/05/2019

-- =============================================
--exec spUT_CCO_PractitionerCredentialedDateOrEntityMismatchBetweenFacetsAndCactus 'T'
CREATE OR ALTER PROCEDURE dbo.spUT_CCO_PractitionerCredentialedDateOrEntityMismatchBetweenFacetsAndCactus
	@SourceOrTarget varchar(1)	--S or T
AS
BEGIN
	
	SET NOCOUNT ON;

	IF @SourceOrTarget = 'S'
	BEGIN
	select 
		 count(*)
		from
		(
		 select distinct
		  rtrim(cred.PRCR_ID) as FacetsPRCR_ID
		  ,rtrim(prv.PRPR_NAME) as FacetsProviderName
		  ,rtrim(prv.PRPR_NPI) as FacetsProviderNPI
		  ,case
		   when cred.PRCR_LAST_CRED_DT = '1753-01-01 00:00:00.000'
			then cred.PRCR_INIT_CRED_DT
		   else cred.PRCR_LAST_CRED_DT
		  end as FacetsMostRecentCredentialDate
		  ,rtrim(cred.MCRE_ID) as FacetsCredentialingEntityCode
		  ,rtrim(ent.MCRE_DESC) as FacetsCredentialingEntityDescription
		  --,cred.*
		 --into #donkey
		 from FACETS.dbo.CMC_NWPR_RELATION pn
		  join FACETS.dbo.CMC_PRPR_PROV prv
		   on pn.PRPR_ID = prv.PRPR_ID
		  join HPXR.dbo.PROVIDER_DIM prvH
		   on prv.PRPR_ID = prvH.PROV_SRCKEY
		  left join FACETS.dbo.CMC_PRCR_CREDEN cred
		   on prv.PRCR_ID = cred.PRCR_ID
		  left join FACETS.dbo.CMC_MCRE_RELAT_ENT ent
		   on cred.MCRE_ID = ent.MCRE_ID


		 where
		  (
		   pn.NWNW_ID like 'OHP%'

		  )
		  and
		  prv.PRPR_ENTITY in ('P')
		  and
		  pn.NWPR_TERM_DT >= getdate() 
		  and 
		  pn.NWPR_EFF_DT <> pn.NWPR_TERM_DT
		  and
		  prvH.PRIM_SPEC_CD <> 'HSBP'
		  AND
		  prvH.PRIM_SPEC2_CD <> 'HSBP'
		  and 
		  --exclude as these are not credentialed in cactus at all
		  rtrim(cred.MCRE_ID) not in
		  (
		   'ADV'
		   ,'COPA'
		   ,'LHA'
		   ,'LHP'
		   ,'LMG'
		   ,'MRIPA'
		   ,'MTIPN'
		   ,'OMG'
		   ,'PSIPA'
		   ,'RBHCAM'
		   ,'RBHPAM'
		   ,'RMHN'
		   ,'UMG'
		   ,'lhs'

		  )
		 ) facets
		 left join
		 (
		  select 
		   p.PROVIDER_K as CactusPROVIDER_K
		   ,rtrim(p.ID) as CactusPRCR_ID
		   ,rtrim(p.NPI) as CactusProviderNPI
		   ,rtrim(p.LONGNAME) as CactusProviderName
		   ,ea.STATUS_RTK as CactusStatusRTK
		   ,rtrim(sts.DESCRIPTION) as CactusStatusDescription
		   ,case
			when ea.PRESENTDATE_FROM is null
			 then ea.ORIGINALAPPOINTMENTDATE
			else ea.PRESENTDATE_FROM 
		   end as CactusMostRecentCredentialDate
		   ,ea.TERMINATION_DATE as CactusTerminationDate
		   --,ea.TERMINATION_REASON_RTK as TerminationReasonRTK
		   --,termReas.DESCRIPTION as TerminationReason
		   ,ea.USERDEF_RTK2 as CactusCredentialingEntityRTK
		   ,rtrim(credEntity.SHORTDESCRIPTION) as CactusCredentialingEntityCode
		   ,rtrim(credEntity.DESCRIPTION) as CactusCredentialingEntityDescription
		  --INTO #anal
		  from VISUALCACTUS.VISUALCACTUS.PROVIDERS p
		   left join VISUALCACTUS.VISUALCACTUS.ENTITYASSIGNMENTS ea
			on p.PROVIDER_K = ea.PROVIDER_K
			--and p.ID = ea.ID
		   join VISUALCACTUS.VISUALCACTUS.REFTABLE sts
			on ea.STATUS_RTK = sts.REFTABLE_K
		   --left join VISUALCACTUS.VISUALCACTUS.REFTABLE termReas
		   -- on ea.TERMINATION_REASON_RTK = termReas.REFTABLE_K
		   left join VISUALCACTUS.VISUALCACTUS.REFTABLE credEntity
			on ea.USERDEF_RTK2 = credEntity.REFTABLE_K
		  where 
		   ea.RECORDTYPE = 'E'
		   and
		   sts.DESCRIPTION not in ('Hospital Based','Termed') --Hospital Based are Excluded from credentialing requirements, exclude Termed providers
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
		 --Exclusions, these are Termed and Retired credentialing entities, per Julie exclude these from the comparison Unit Test
		 left join
		 (
		  select 
		   p.PROVIDER_K as CactusPROVIDER_K
		   ,rtrim(p.ID) as CactusPRCR_ID
		   ,rtrim(p.NPI) as CactusProviderNPI
		   ,rtrim(p.LONGNAME) as CactusProviderName
		   ,ea.STATUS_RTK as CactusStatusRTK
		   ,rtrim(sts.DESCRIPTION) as CactusStatusDescription
		   ,case
			when ea.PRESENTDATE_FROM is null
			 then ea.ORIGINALAPPOINTMENTDATE
			else ea.PRESENTDATE_FROM 
		   end as CactusMostRecentCredentialDate
		   ,ea.TERMINATION_DATE as CactusTerminationDate
		   --,ea.TERMINATION_REASON_RTK as TerminationReasonRTK
		   --,termReas.DESCRIPTION as TerminationReason
		   ,ea.USERDEF_RTK2 as CactusCredentialingEntityRTK
		   ,rtrim(credEntity.SHORTDESCRIPTION) as CactusCredentialingEntityCode
		   ,rtrim(credEntity.DESCRIPTION) as CactusCredentialingEntityDescription
		  --INTO #anal
		  from VISUALCACTUS.VISUALCACTUS.PROVIDERS p
		   left join VISUALCACTUS.VISUALCACTUS.ENTITYASSIGNMENTS ea
			on p.PROVIDER_K = ea.PROVIDER_K
			--and p.ID = ea.ID
		   join VISUALCACTUS.VISUALCACTUS.REFTABLE sts
			on ea.STATUS_RTK = sts.REFTABLE_K
		   --left join VISUALCACTUS.VISUALCACTUS.REFTABLE termReas
		   -- on ea.TERMINATION_REASON_RTK = termReas.REFTABLE_K
		   left join VISUALCACTUS.VISUALCACTUS.REFTABLE credEntity
			on ea.USERDEF_RTK2 = credEntity.REFTABLE_K
		  where 
		   ea.RECORDTYPE = 'E'
		   and
		   sts.DESCRIPTION not in ('Hospital Based','Termed') --Hospital Based are Excluded from credentialing requirements, exclude Termed providers
		   and
		   rtrim(credEntity.SHORTDESCRIPTION) in
		   (
			'Architrave'
			,'BestCare-CCO'
			,'Deschutes Co-CCO'
			,'Deschutes Rec-CCO'
			,'Juniper Mt-CCO'
			,'Kairos NW'
			,'MCCFL'
			,'MHN'
			,'New Priority-CCO'
			,'Odyssey'
			,'Rimrock Trails-CCO'
			,'St Luke''s'
			,'The Next Door'
			,'Youth Villages'
		   )
		 ) cactiiExclude
		  on 
		  (
		   facets.FacetsPRCR_ID = cactiiExclude.CactusPRCR_ID collate SQL_Latin1_General_CP1_CI_AS
		   and
		   cactiiExclude.CactusPRCR_ID <> ''
		  )
  
		 where
		  cactiiExclude.CactusPROVIDER_K is null --m
		  and
		  (
		   --credential date is different
		   isnull(facets.FacetsMostRecentCredentialDate,'1/1/1753') not between isnull(cactii.CactusMostRecentCredentialDate,'1/1/1753') and dateadd(dd,1,eomonth(isnull(cactii.CactusMostRecentCredentialDate,'1/1/1753')))	--if they are missing that is fine... seperate UT should cover missing ones, look to the first of the new month and give some leeway as past process was to put in Facets at the start of the next month
		   OR
		   --credentialing entity
		   isnull(
			case facets.FacetsCredentialingEntityCode
			 when 'PS' then 1 when 'AHOHSU' then 2  when 'MRIPA' then 3  when 'BC' then 6 when 'COIPA' then 8 when 'FC' then 15 when 'FC' then 16 when 'FH' then 17   when 'IHPA' then 18   when 'IPN' then 19   when 'LHS' then 23
			 when 'MHN' then 25     when 'MCMC' then 26     when 'MHS' then 28     when 'NVA' then 31     when 'NWRA' then 32
			 when 'OHSU' then 34 --UMG and OHSU are same
			 when 'UMG' then 34 --UMG and OHSU are same
			 when 'PC' then 35  when 'MTPROV' then 36  when 'PS' then 37  when 'RBH' then 38  when 'Rimrock T' then 39  when 'RMHN' then 40  when 'RC' then 41  when 'TCC' then 43  when 'THA' then 44
			 when 'TRU' then 46     when 'ADV' then 48     when 'COPA' then 49     when 'LHA' then 50     when 'LHP' then 51     when 'LMG' then 52     when 'MRIPA' then 53     when 'MTIPN' then 54     when 'OMG' then 55     when 'PSIPA' then 56     when 'RBHCAM' then 57     when 'RBHPAM' then 58     when 'RMHN' then 59     when 'UMG' then 60     when 'lhs' then 61
			 else 0
			end
			,'')
		   <> 
		   isnull(
			case cactii.CactusCredentialingEntityCode 
			 when '[None or N/A]' then 1
			 when 'Adventist-OHSU' then 2
			 when 'AllCare' then 3
			 when 'Architrave' then 4
			 when 'BestCare-CCO' then 5
			 when 'Billings Clinic' then 6
			 when 'CHP Group' then 7
			 when 'COIPA' then 8
			 when 'DCO-Advantage' then 9
			 when 'DCO-Capitol' then 10
			 when 'DCO-ODS' then 11
			 when 'DCO-WDG' then 12
			 when 'Deschutes Co-CCO' then 13
			 when 'Deschutes Rec-CCO' then 14
			 when 'FC/MHS' then 15
			 when 'First Choice' then 16
			 when 'Firsthealth' then 17
			 when 'IHPA/PIPA' then 18
			 when 'IPN' then 19
			 when 'Juniper Mt-CCO' then 20
			 when 'Kairos NW' then 21
			 when 'Kaiser' then 22
			 when 'LHS' then 23
			 when 'MCCFL' then 24
			 when 'MHN' then 25
			 when 'Mid-Columbia MC' then 26
			 when 'Monida' then 27
			 when 'MultiCare Health' then 28
			 when 'New Priority-CCO' then 29
			 when 'NIHN' then 30
			 when 'NVA' then 31
			 when 'NWRA' then 32
			 when 'Odyssey' then 33
			 when 'OHSU' then 34
			 when 'PrimeCare' then 35
			 when 'Providence MT' then 36
			 when 'PS/MHS' then 37
			 when 'RBH' then 38
			 when 'Rimrock Trails-CCO' then 39
			 when 'RMHN' then 40
			 when 'Rockwood Clinic' then 41
			 when 'St Luke''s' then 42
			 when 'TCC' then 43
			 when 'THA' then 44
			 when 'The Next Door' then 45
			 when 'TruHearing' then 46
			 when 'Youth Villages' then 47
			else 999 
		   end
		   ,'') 
		  )
	END
	ELSE IF @SourceOrTarget = 'T'
	BEGIN
		select 
		 count(*)
		from
		(
		 select distinct
		  rtrim(cred.PRCR_ID) as FacetsPRCR_ID
		  ,rtrim(prv.PRPR_NAME) as FacetsProviderName
		  ,rtrim(prv.PRPR_NPI) as FacetsProviderNPI
		  ,case
		   when cred.PRCR_LAST_CRED_DT = '1753-01-01 00:00:00.000'
			then cred.PRCR_INIT_CRED_DT
		   else cred.PRCR_LAST_CRED_DT
		  end as FacetsMostRecentCredentialDate
		  ,rtrim(cred.MCRE_ID) as FacetsCredentialingEntityCode
		  ,rtrim(ent.MCRE_DESC) as FacetsCredentialingEntityDescription
		  --,cred.*
		 --into #donkey
		 from FACETS.dbo.CMC_NWPR_RELATION pn
		  join FACETS.dbo.CMC_PRPR_PROV prv
		   on pn.PRPR_ID = prv.PRPR_ID
		  join HPXR.dbo.PROVIDER_DIM prvH
		   on prv.PRPR_ID = prvH.PROV_SRCKEY
		  left join FACETS.dbo.CMC_PRCR_CREDEN cred
		   on prv.PRCR_ID = cred.PRCR_ID
		  left join FACETS.dbo.CMC_MCRE_RELAT_ENT ent
		   on cred.MCRE_ID = ent.MCRE_ID


		 where
		  (
		   pn.NWNW_ID like 'OHP%'

		  )
		  and
		  prv.PRPR_ENTITY in ('P')
		  and
		  pn.NWPR_TERM_DT >= getdate() 
		  and 
		  pn.NWPR_EFF_DT <> pn.NWPR_TERM_DT
		  and
		  prvH.PRIM_SPEC_CD <> 'HSBP'
		  AND
		  prvH.PRIM_SPEC2_CD <> 'HSBP'
		  and 
		  --exclude as these are not credentialed in cactus at all
		  rtrim(cred.MCRE_ID) not in
		  (
		   'ADV'
		   ,'COPA'
		   ,'LHA'
		   ,'LHP'
		   ,'LMG'
		   ,'MRIPA'
		   ,'MTIPN'
		   ,'OMG'
		   ,'PSIPA'
		   ,'RBHCAM'
		   ,'RBHPAM'
		   ,'RMHN'
		   ,'UMG'
		   ,'lhs'

		  )
		 ) facets
		 left join
		 (
		  select 
		   p.PROVIDER_K as CactusPROVIDER_K
		   ,rtrim(p.ID) as CactusPRCR_ID
		   ,rtrim(p.NPI) as CactusProviderNPI
		   ,rtrim(p.LONGNAME) as CactusProviderName
		   ,ea.STATUS_RTK as CactusStatusRTK
		   ,rtrim(sts.DESCRIPTION) as CactusStatusDescription
		   ,case
			when ea.PRESENTDATE_FROM is null
			 then ea.ORIGINALAPPOINTMENTDATE
			else ea.PRESENTDATE_FROM 
		   end as CactusMostRecentCredentialDate
		   ,ea.TERMINATION_DATE as CactusTerminationDate
		   --,ea.TERMINATION_REASON_RTK as TerminationReasonRTK
		   --,termReas.DESCRIPTION as TerminationReason
		   ,ea.USERDEF_RTK2 as CactusCredentialingEntityRTK
		   ,rtrim(credEntity.SHORTDESCRIPTION) as CactusCredentialingEntityCode
		   ,rtrim(credEntity.DESCRIPTION) as CactusCredentialingEntityDescription
		  --INTO #anal
		  from VISUALCACTUS.VISUALCACTUS.PROVIDERS p
		   left join VISUALCACTUS.VISUALCACTUS.ENTITYASSIGNMENTS ea
			on p.PROVIDER_K = ea.PROVIDER_K
			--and p.ID = ea.ID
		   join VISUALCACTUS.VISUALCACTUS.REFTABLE sts
			on ea.STATUS_RTK = sts.REFTABLE_K
		   --left join VISUALCACTUS.VISUALCACTUS.REFTABLE termReas
		   -- on ea.TERMINATION_REASON_RTK = termReas.REFTABLE_K
		   left join VISUALCACTUS.VISUALCACTUS.REFTABLE credEntity
			on ea.USERDEF_RTK2 = credEntity.REFTABLE_K
		  where 
		   ea.RECORDTYPE = 'E'
		   and
		   sts.DESCRIPTION not in ('Hospital Based','Termed') --Hospital Based are Excluded from credentialing requirements, exclude Termed providers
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
		 --Exclusions, these are Termed and Retired credentialing entities, per Julie exclude these from the comparison Unit Test
		 left join
		 (
		  select 
		   p.PROVIDER_K as CactusPROVIDER_K
		   ,rtrim(p.ID) as CactusPRCR_ID
		   ,rtrim(p.NPI) as CactusProviderNPI
		   ,rtrim(p.LONGNAME) as CactusProviderName
		   ,ea.STATUS_RTK as CactusStatusRTK
		   ,rtrim(sts.DESCRIPTION) as CactusStatusDescription
		   ,case
			when ea.PRESENTDATE_FROM is null
			 then ea.ORIGINALAPPOINTMENTDATE
			else ea.PRESENTDATE_FROM 
		   end as CactusMostRecentCredentialDate
		   ,ea.TERMINATION_DATE as CactusTerminationDate
		   --,ea.TERMINATION_REASON_RTK as TerminationReasonRTK
		   --,termReas.DESCRIPTION as TerminationReason
		   ,ea.USERDEF_RTK2 as CactusCredentialingEntityRTK
		   ,rtrim(credEntity.SHORTDESCRIPTION) as CactusCredentialingEntityCode
		   ,rtrim(credEntity.DESCRIPTION) as CactusCredentialingEntityDescription
		  --INTO #anal
		  from VISUALCACTUS.VISUALCACTUS.PROVIDERS p
		   left join VISUALCACTUS.VISUALCACTUS.ENTITYASSIGNMENTS ea
			on p.PROVIDER_K = ea.PROVIDER_K
			--and p.ID = ea.ID
		   join VISUALCACTUS.VISUALCACTUS.REFTABLE sts
			on ea.STATUS_RTK = sts.REFTABLE_K
		   --left join VISUALCACTUS.VISUALCACTUS.REFTABLE termReas
		   -- on ea.TERMINATION_REASON_RTK = termReas.REFTABLE_K
		   left join VISUALCACTUS.VISUALCACTUS.REFTABLE credEntity
			on ea.USERDEF_RTK2 = credEntity.REFTABLE_K
		  where 
		   ea.RECORDTYPE = 'E'
		   and
		   sts.DESCRIPTION not in ('Hospital Based','Termed') --Hospital Based are Excluded from credentialing requirements, exclude Termed providers
		   and
		   rtrim(credEntity.SHORTDESCRIPTION) in
		   (
			'Architrave'
			,'BestCare-CCO'
			,'Deschutes Co-CCO'
			,'Deschutes Rec-CCO'
			,'Juniper Mt-CCO'
			,'Kairos NW'
			,'MCCFL'
			,'MHN'
			,'New Priority-CCO'
			,'Odyssey'
			,'Rimrock Trails-CCO'
			,'St Luke''s'
			,'The Next Door'
			,'Youth Villages'
		   )
		 ) cactiiExclude
		  on 
		  (
		   facets.FacetsPRCR_ID = cactiiExclude.CactusPRCR_ID collate SQL_Latin1_General_CP1_CI_AS
		   and
		   cactiiExclude.CactusPRCR_ID <> ''
		  )
  
		 where
		  cactiiExclude.CactusPROVIDER_K is null

	END


END
GO
