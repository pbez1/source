

USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spOrphanedRxClaims]    Script Date: 3/24/2014 3:24:29 PM ******/
IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp837DCODataStep2')
	DROP PROCEDURE [dbo].sp837DCODataStep2
GO

/****** Object:  StoredProcedure [dbo].[sp837DCODataStep2]    Script Date: 3/24/2014 3:24:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 
-- Description:	
-- Change Log
-- Date			User			Description of Change
-- 2019-01-22	James Hanson	Modified logic to look for dups, flag dups and handle claims with COB (look like dups but have different payors). Thank you Teena for adding the Payor field!
--								Added some logic to prevent reloading records already loaded
-- 2019-06-11	James Hanson	Added fix on claims where they are flagged as Capitated but have a non zero Paid Amount. These shoudl not exist (currently one does, 6/11/2019: CAP03192019E093055
--
-- =============================================
/*testing
	exec sp837DCODataStep2 '2010-06-10 00:00:00.000'
	
*/
CREATE PROCEDURE [dbo].[sp837DCODataStep2]
	@updateDate datetime
as
BEGIN

	set nocount on;
/********************************************************************************************************************************************************************************************************************/
	--truncate table HPXR_STAGE.stage.[aa837DCODataStep2]

	--declare @updateDate datetime
	--	set @updateDate = '11/2/2018'
/********************************************************************************************************************************************************************************************************************/
	--Add new Payors 
	INSERT INTO HPXR_STAGE.stage.aa837DCODataPayorId
	select distinct
		Payor
	from FACETS.dbo.aa837DCOData
	where 
		aa837DCOData.LoadDate > @updateDate
		and
		aa837DCOData.Payor not in 
		(
			select Payor
			from HPXR_STAGE.stage.aa837DCODataPayorId				
		)
	
	

/********************************************************************************************************************************************************************************************************************/
	--Temp Fix due to loading issues (teena fixed when we truncd and reloaded... can remove)
	/*
	UPDATE FACETS.dbo.aa837DCOData
	set ClaimId = 'ADV'+ClaimId
	where left(ClaimId,3) not in ('ADV','ODS','WIL','CAP')
	*/


	drop table if exists #temp

	--pull the submitted claim id out of line_item_control_number from PHTech so we can see what Advantage claims were already loaded through PHTech. We do not want to reload these.
	select distinct	
		case
			when substring(line_item_control_number,8,1) = 'L'
				then substring(line_item_control_number,1,len(line_item_control_number)-7)
			else line_item_control_number
		end as line_item_control_number
	into #temp
	from
	(
		select distinct 
			case 
				when left(line_item_control_number,3) = '000'
					then substring(line_item_control_number,4,len(line_item_control_number)-3)
				else line_item_control_number
			end as line_item_control_number
				from PSCSExtract.dbo.claim c
					join PSCSExtract.dbo.claim_procedure cp	
						on c.claim_id = cp.claim_id
				where
			
					c.claim_type_ud = 'D'	--Dental Claims
					and
					cp.from_service_date >= '1/1/2013'	--only pull claims in after 1/1/2013
					and
					cp.check_date is not null	--don't load null check dates (only should be getting and loading claims fully processed)
					and
					--Pull in Dental DCO claims only (logic provided by Rebecca Preston at PHTech)
					(
						c.claim_submitter_ud in 
							(
							'MB000736-ADV',
							--'MB000736-ODS',
							'MB000741-ADV'--,
							--'MB000741-ODS',
							--'MB000741-WD'
							) -- these are the dental encounter only claims
		
					)
	) foo
/********************************************************************************************************************************************************************************************************************/
	--truncate table HPXR_STAGE.stage.[aa837DCODataStep2]
	--Load records with minor tweaks
	INSERT INTO HPXR_STAGE.stage.[aa837DCODataStep2]
		SELECT 
		ClaimId
		+ --'_' +
		convert(varchar,aa837DCODataPayorId.PayorId)
		--	--adding an incremental int to each claimid, claimline no becuase we can receive more than one record for each claimid, claimlineno. This occurs when a member has secondary coverage.
		--	--replacing original logic with an ID for the Payor...  
		--	convert(varchar(3),
		--		ROW_NUMBER() OVER 
		--		(
	
		--			PARTITION BY
		--				ClaimId,ClaimLineNo,FrequencyCode
		--			ORDER BY
		--				PaidDate asc
		--				,ServicingProvNPI
		--				,PayToProvNPI
		--				,case 
		--				when CapitationFlag = 'FALSE'
		--					then PaidAmount+WithholdAmount+DeductibleAmount+CopayAmount+CoinsuranceAmount 
		--				when CapitationFlag = 'TRUE'
		--					then CapitatedAmount+WithholdAmount+DeductibleAmount+CopayAmount+CoinsuranceAmount 
		--				end desc
		--				,NonCoveredAmount asc
		--				,BilledAmount 
						
		--			)
		--		)
		--	+'00'	--once adjustments come in for Capitol, Willamette and ODS that aren't already loaded we need to fix out the incremental logic (capitol replaces, not sure on will or ODS). Adv Dental does reversals.
		as ClaimId
		,[ClaimLineNo]
		,InputFileName
		--,convert(varchar(3),
		--	ROW_NUMBER() OVER 
		--	(
	
		--		PARTITION BY
		--			ClaimId,ClaimLineNo,FrequencyCode
		--		ORDER BY
		--			Payor
		--			,PaidDate asc
		--			,ServicingProvNPI
		--			,PayToProvNPI
		--			,case 
		--			when CapitationFlag = 'FALSE'
		--				then PaidAmount+WithholdAmount+DeductibleAmount+CopayAmount+CoinsuranceAmount 
		--			when CapitationFlag = 'TRUE'
		--				then CapitatedAmount+WithholdAmount+DeductibleAmount+CopayAmount+CoinsuranceAmount 
		--			end desc
		--			,NonCoveredAmount asc
		--			,BilledAmount 
						
		--		)
		--	) as PayorSequenceNum
		,aa837DCODataPayorId.PayorId as PayorSequenceNum
		,'00' as AdjustmentNum
		,ClaimId as SrcClaimId
		,[LoadDate]
		,[TradingPartner]
		,case 
			when isnull(AdjustedClaimId,'') <> '' and left(ClaimId,3) in ('ADV')	--ADV sends link back
				then left(ClaimId,3)+[AdjustedClaimId] --+ '00'
			when isnull(AdjustedClaimId,'') <> ''
				then AdjustedClaimId --+ '00'
			else ''
				-- + '_' +
				----adding an incremental int to each claimid, claimline no becuase we can receive more than one record for each claimid, claimlineno. This occurs when a member has secondary coverage.
				--convert(varchar(3),
				--	ROW_NUMBER() OVER 
				--	(
	
				--		PARTITION BY
				--			ClaimId,ClaimLineNo
				--		ORDER BY
				--			PaidDate asc
				--			,ServicingProvNPI
				--			,PayToProvNPI
				--			,case 
				--			when CapitationFlag = 'FALSE'
				--				then PaidAmount+WithholdAmount+DeductibleAmount+CopayAmount+CoinsuranceAmount 
				--			when CapitationFlag = 'TRUE'
				--				then CapitatedAmount+WithholdAmount+DeductibleAmount+CopayAmount+CoinsuranceAmount 
				--			end desc
				--			,NonCoveredAmount asc
				--			,BilledAmount 
						
				--		)
				--	)
		end as [AdjustedClaimId]
		,[MedicaidMemberId]
		,FrequencyCode
		,[SubscriberLastName]
		,[SubscriberFirstName]
		,[SubscriberMiddleName]
		,[SubscriberDateOfBirth]
		,[SubscriberGender]
		,[SubscriberSSN]
		,[SubscriberAddress1]
		,[SubscriberAddress2]
		,[SubscriberCity]
		,[SubscriberState]
		,[SubscriberCounty]
		,[SubscriberZip]
		,[ServicingProvNPI]
		,[ServicingProvTaxId]
		,[ServicingProvLastName]
		,[ServicingProvFirstName]
		,[ServicingProvMiddleName]
		,[ServicingProvTitle]
		,[ServicingProvAddress1]
		,[ServicingProvAddress2]
		,[ServicingProvCity]
		,[ServicingProvState]
		,[ServicingProvCounty]
		,[ServicingProvZip]
		,[PayToProvNPI]
		,[PayToProvTaxId]
		,[PayToProvLastName]
		,[PayToProvFirstName]
		,[PayToProvMiddleName]
		,[PayToProvTitle]
		,[PayToProvAddress1]
		,[PayToProvAddress2]
		,[PayToProvCity]
		,[PayToProvState]
		,[PayToProvCounty]
		,[PayToProvZip]
		,[CapitationFlag]
		,[PaidDate]
		,[ReceiveDate]
		,[InputDate]
		,[ServiceFromDate]
		,[ServiceToDate]
		,[ServiceCode]
		,case when [ServiceCodeModifier1] = '0' then '' else [ServiceCodeModifier1] end as [ServiceCodeModifier1]
		,case when [ServiceCodeModifier2] = '0' then '' else [ServiceCodeModifier2] end as [ServiceCodeModifier2]
		,case when [ServiceCodeModifier3] = '0' then '' else [ServiceCodeModifier3] end as [ServiceCodeModifier3]
		,case when [ServiceCodeModifier4] = '0' then '' else [ServiceCodeModifier4] end as [ServiceCodeModifier4]
		,case when [SubmittedUnits] = '0' then '1' else SubmittedUnits end as SubmittedUnits
		,[PlaceOfServiceCode]
		,[ToothCode]
		,[SurfaceCode1]
		,[SurfaceCode2]
		,[SurfaceCode3]
		,[SurfaceCode4]
		,[SurfaceCode5]
		,[DiagnosisCode1]
		,[DiagnosisCode2]
		,[DiagnosisCode3]
		,[DiagnosisCode4]
		,[InNetworkFlag]
		,BilledAmount
		,aa837DCOData.Payor
		,[PaidAmount]	
		,[WithholdAmount]
		,[DeductibleAmount]
		,[CopayAmount]
		,[CoinsuranceAmount]
		,[NonCoveredAmount]
		,[PatientResponsibility]
		,[COBAmount]
		,[CapitatedAmount]
		,[ICN]
		,left(ClaimId,3) as DCOSrc
		,0 as DuplicateFlag
		

	FROM
	 FACETS.dbo.aa837DCOData 
		left join HPXR_STAGE.stage.aa837DCODataPayorId
			on aa837DCOData.Payor = aa837DCODataPayorId.Payor
	where
		aa837DCOData.LoadDate > @updateDate
		and
		--These are claims that already were loaded through PHTech (we continued ot receive the PSCSExtract post 837 switch and since they processed Capitol Dental we ended up getting some claims and loading them
		--Note that PHTech does not actually create new claim records for adjustments... they just replace the one they have so the Claim id will likely always be the same. If we look at the Paid Date too though
		--we shoudl be able to validate that this is a new adjustment and not one that was processed by PHTech
		not exists
		(
			select top 1 1
			from HPXR.dbo.CLAIM_FACT cf
				join HPXR.dbo.CLAIM_DIM cd
					on cf.CLAIM_KEY = cd.CLAIM_KEY
			where
				cd.SOURCE_GRP = 'PHTech PSCS DCO'
				and 
				cf.CLAIM_ID = replace(aa837DCOData.ClaimId,'CAP','')
				and
				cf.PD_DT_KEY = convert(varchar(8),aa837DCOData.PaidDate,112)
				--and
				--cd.STS_CD = '02'
				--and
				--aa837DCOData.AdjustedClaimId = ''
		)
		and
		--These are claims that already were loaded through PHTech... it was unclear to me why we are getting them again as the information on them has not changed
		--These came through as a mistake by Advantage - they thought they hadn't been submitted yet but they were
		not  exists
		(
			select top 1 1
			from #temp cp
			where
				cp.line_item_control_number collate SQL_Latin1_General_CP1_CI_AS = replace(ClaimId,'ADV','')
			
			
		)
		and
		--exclude claims already loaded (some dups may exist from the source which are okay to bring in as we flag these as dups later)
		not exists 
		(
			select top 1 1
			from HPXR_STAGE.stage.aa837DCODataStep2 step2
			where
				aa837DCOData.ClaimId+convert(varchar,aa837DCODataPayorId.PayorId) = step2.ClaimId
				and 
				aa837DCOData.ClaimLineNo = step2.ClaimLineNo
				and 
				aa837DCOData.FrequencyCode = step2.FrequencyCode
				and 
				aa837DCOData.InputFileName = step2.InputFileName
				and 
				aa837DCOData.Payor = step2.Payor
				and
				aa837DCOData.PaidDate = step2.PaidDate
				and
				aa837DCOData.LoadDate = step2.LoadDate
		)

	order by
		TradingPartner
		,MedicaidMemberId
		,ServicingProvNPI
		,PayToProvNPI
		,ServiceFromDate 
		,ServiceCode 
		,ToothCode
		,ClaimId
		,ClaimLineNo

/*************************************************************************************/
--Remove Dups!

	drop table if exists #Dups

	--Find Dups
	select 
		ClaimId
		,ClaimLineNo
		,Payor
		,FrequencyCode
		,count(*) as Cnt
		, min(aa837DCODataStep2SysId) as MIN_aa837DCODataStep2SysId	--this is the one to keep... the original sent through, iignore all other dups
	INTO #Dups
	from HPXR_STAGE.stage.[aa837DCODataStep2]
	where DuplicateFlag = 0
	group by 
		ClaimId
		,ClaimLineNo
		,Payor 
		,FrequencyCode
	having count(*) > 1
	order by ClaimId desc
	
	--Flag dups
	UPDATE HPXR_STAGE.stage.aa837DCODataStep2
	set DuplicateFlag = 1
	from #Dups dup
	where 
		aa837DCODataStep2.ClaimId = dup.ClaimId
		and 
		aa837DCODataStep2.ClaimLineNo = dup.ClaimLineNo
		and
		aa837DCODataStep2.Payor = dup.Payor
		and
		aa837DCODataStep2.FrequencyCode = dup.FrequencyCode
		and 
		aa837DCODataStep2.aa837DCODataStep2SysId <> dup.MIN_aa837DCODataStep2SysId
		
/*************************************************************************************/

--Fix claims where they are flagged as Capitated but have a non zero Paid Amount. These shoudl not exist (currently one does, 6/11/2019: CAP03192019E093055
update HPXR_STAGE.stage.aa837DCODataStep2
set PaidAmount = 0
where CapitationFlag = 'TRUE'
and PaidAmount <> 0

/*************************************************************************************/

drop table #temp
drop table #Dups


/********************************************************************************************************************************************************************************************************************/
	
END


GO


