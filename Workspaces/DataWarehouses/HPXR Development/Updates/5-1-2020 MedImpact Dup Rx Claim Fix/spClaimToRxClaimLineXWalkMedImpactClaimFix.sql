USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spClaimToRxClaimLineXWalk]    Script Date: 5/1/2020 5:25:31 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:		James Hanson
-- Create date: 2018-04-03
-- Description:	Identifies how to loink CLAIM FACT and RXCLAIMLINE FACT and returns the results (results to be loaded into CLAIM_XWALK_RXCLAIMLINE via ETL mapping)
--				Used for Caremark PAL claims, NCPDP (NWPS and MedImpact) claims, 711 claims and claims were the original was entered in Facets
-- Change Log
-- Date			User			Description of Change
-- 2018-04-03	James Hanson	Created Sproc
-- 2018-11-28	James Hanson	Added in override for Claim Id 05218311000045... issue claim that is matching but returning as Unknown Match due to claim id difference
-- 2020-05-01	Bill Vernon		Added in MedImpact claims that need to be reprocessed
-- =============================================
/*testing
	exec spClaimToRxClaimLineXWalk
	
*/
CREATE PROCEDURE [dbo].[spClaimToRxClaimLineXWalkMedImpactClaimFix]
	
as
BEGIN

	set nocount on;
	
	drop table if exists #resTemp
	drop table if exists #NonActiveRx

	select distinct left(crmk.CLCL_ID,10) as CLAIM_ID_10
	INTO #NonActiveRx
	from PSE.dbo.ClaimRx crmk
	where ProcessStatus= '99'
	and crmk.CLCL_ID is not null
	UNION ALL
	select distinct left(esi.CLCL_ID,10)
	from FACETS.dbo.aaESIBillingPharmacyClaim esi
	where ProcessStatus= '99'
	and esi.CLCL_ID is not null
	UNION ALL
	select distinct left(esiconv.CLCL_ID,10)
	from FACETS.dbo.[aaESIClaimsConverted] esiconv
	where esiconv.CLCL_ID is not null

	create unique clustered  index NonActiveRx_PK on #NonActiveRx(CLAIM_ID_10)

	select distinct	
		cf.CLAIM_FACT_KEY
		,cf.CLAIM_ID
		,cf.CLAIM_NUM
		,cd.REVERSAL_IND
		,isnull(rf.DATA_SOURCE_ID,'')
		,case 
			when cf.CLAIM_ID = rf.FULL_CLAIM_ID and case when rd.RX_CLAIM_TYPE_CD = 'RV' then 'Y' else 'N' end = cd.REVERSAL_IND
				then '1:1' 
			when cf.CLAIM_ID = rf.FULL_CLAIM_ID and case when rd.RX_CLAIM_TYPE_CD = 'RV' then 'Y' else 'N' end <> cd.REVERSAL_IND
				then 'NMORIGREV' 
			when cf.CLAIM_ID <> rf.FULL_CLAIM_ID and left(cf.CLAIM_ID,10) = left(rf.FULL_CLAIM_ID,10)
				then 'NMORIGADJ' 
			when rf.DATA_SOURCE_ID is null
				then 'NM'
			when cf.CLAIM_ID = '05218311000045'	--override for issue claim
				then '1:1'
			else 'UNK'
		end as MATCH_CD
		,case 
			when cf.CLAIM_ID = rf.FULL_CLAIM_ID and case when rd.RX_CLAIM_TYPE_CD = 'RV' then 'Y' else 'N' end = cd.REVERSAL_IND
				then 'One to One Match Between CLAIM_FACT and RXCLAIMLINE_FACT'
		
			when cf.CLAIM_ID = rf.FULL_CLAIM_ID and case when rd.RX_CLAIM_TYPE_CD = 'RV' then 'Y' else 'N' end <> cd.REVERSAL_IND
				then 'Reversal not in Rx - Match to Original' 

			when cf.CLAIM_ID <> rf.FULL_CLAIM_ID and left(cf.CLAIM_ID,10) = left(rf.FULL_CLAIM_ID,10)
				then 'Adjustment not in Rx - Match to Original' 
		
			when rf.DATA_SOURCE_ID is null
				then 'No Match Could be Found'
			when cf.CLAIM_ID = '05218311000045'		--override for issue claim
				then 'One to One Match Between CLAIM_FACT and RXCLAIMLINE_FACT'
			else 'UNK'
		end as MATCH_DESC
		,cd.SOURCE_CD
		,rd.DATA_SOURCE_CD
		,0 as INS
		,0 as UPD
	
	from 
		CLAIM_FACT cf 
		join CLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
		join PROVIDER_DIM servPrv
			on cf.SERV_PROV_KEY = servPrv.PROV_KEY
		join PRODUCT_DIM prod
			on cf.PROD_KEY = prod.PROD_KEY
		left join RXCLAIMLINE_FACT rf
			on cf.MICRFLM_ID = rf.DATA_SOURCE_ID
			and rf.DATA_SOURCE_ID <> ''
		left join RXCLAIMLINE_DIM rd
			on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
		left join #NonActiveRx na
			on left(cf.CLAIM_ID,10)  = na.CLAIM_ID_10
	where

		--cf.CLAIM_ID like '1340105018%' and
		--cf.SERV_FROM_DT_KEY between 20180101 and 20180131 and
		prod.PROD_CAT_CD = 'K'	--Pharmacy Claims
		and na.CLAIM_ID_10 is null
		and cf.CLAIM_ID in
		(
			select CLCL_ID
			from stage.CMC_CLCL_CLAIM
			-- added for fix
			UNION

			SELECT CLCL_ID
			FROM FACETS.dbo.CMC_CLCL_CLAIM
			WHERE IIF(LEN(CLCL_ID) < 2, CLCL_ID, SUBSTRING(CLCL_ID, 1, LEN(CLCL_ID) - 2)) IN 
			(
				SELECT SUBSTRING(FULL_CLAIM_ID, 1, LEN(FULL_CLAIM_ID) - 2)
				FROM HPXR_STAGE.stage.aaRxNCPDPFormattedDuplicates_20200325

			)
			-- end added for fix

			UNION
			select CLAIM_ID
			from HPXR_STAGE.stage.RX_711_PRELOAD
			UNION
			select FULL_CLAIM_ID
			from HPXR_STAGE.stage.aaRxNCPDPFormatted
			where aaRxNCPDPFormatted.ModifiedDate >= '20200318'	--look back to before the dup claims on 3/19, 3/20
			UNION
			select FULL_CLCL_ID
			from HPXR_STAGE.stage.aaCaremarkRxClaimDetailwContrived
			where aaCaremarkRxClaimDetailwContrived.ModifiedDate >= dateadd(dd,-7,getdate())	--look back seven days

		)
	order by cf.CLAIM_ID,REVERSAL_IND
END


GO


