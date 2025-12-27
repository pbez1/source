

USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spOrphanedRxClaims]    Script Date: 3/24/2014 3:24:29 PM ******/
IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp837DCODataFinal')
	DROP PROCEDURE [dbo].sp837DCODataFinal
GO

/****** Object:  StoredProcedure [dbo].[sp837DCODataFinal]    Script Date: 3/24/2014 3:24:29 PM ******/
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
-- 2019-01-22	James Hanson	Modified logic to look exclude dups, add in some new fields
--								Added some logic for dups, PKs, AKs, etc
-- 2019-02-25	James Hanson	Added some manual adjustmen crosswalks that Jill Z researched for me
-- 2019-02-27	James Hanson	Made some mods to how the Claim IDs for Adjustments are set
--
-- =============================================
/*testing
	exec sp837DCODataFinal '1/1/2018'
	
*/
CREATE PROCEDURE [dbo].[sp837DCODataFinal] 
	 @updateDate datetime
--WITH RECOMPILE
as
BEGIN

	--set nocount on;
/********************************************************************************************************************************************************************************************************************/
	/*
	truncate table HPXR_STAGE.stage.aa837DCODataStep2
	truncate table HPXR_STAGE.stage.[aa837DCODataFinal]
	truncate table HPXR_STAGE.[stage].[aa837DCODataAdjustmentLink]
	*/

--	select *
--	from HPXR_STAGE.stage.aa837DCODataStep2
--	where DCOSrc = 'CAP'
--/********************************************************************************************************************************************************************************************************************/

	--declare @updateDate datetime
	--set @updateDate = '11/5/2018'


	--used to determine which reversals info to include (exclused manual matches because its possible that these were entered sometime in between the last load
	declare @updateDateLink datetime
	set @updateDateLink = (select isnull(max(MATCH_DATE),'1/1/1900') from HPXR_STAGE.[stage].[aa837DCODataAdjustmentLink] where isnull([ADJ_HPXR_MATCH_MANUAL_IND],'') <> 'Y')
	
	declare @now datetime = getdate()

	/********************************************************************************************************************************************************************************************************************/
	/*
	drop table if exists #PHTechClaims

	--pull the submitted claim id out of line_item_control_number from PHTech so we can see what Advantage claims were already loaded through PHTech. We do not want to reload these.
	select distinct	
		claim_number
		,AdjFrom_claim_number
		,case
			when substring(line_item_control_number,8,1) = 'L'
				then substring(line_item_control_number,1,len(line_item_control_number)-7)
			else line_item_control_number
		end as line_item_control_number
	into #PHTechClaims
	from
	(
		select distinct 
			c.claim_number
			,adjFromC.claim_number as AdjFrom_claim_number
			,case 
				when left(cp.line_item_control_number,3) = '000'
					then substring(cp.line_item_control_number,4,len(cp.line_item_control_number)-3)
				else cp.line_item_control_number
			end as line_item_control_number
				from PSCSExtract.dbo.claim c
					join PSCSExtract.dbo.claim_procedure cp	
						on c.claim_id = cp.claim_id
					--find the claim id of the adjusted from claim
					left join PSCSExtract.dbo.claim_procedure adjFromCp
						on cp.adjusted_claim_procedure_id = adjFromCp.claim_procedure_id
					left join PSCSExtract.dbo.claim adjFromC
						on adjFromCp.claim_id = adjFromC.claim_id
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
	*/
/********************************************************************************************************************************************************************************************************************/
--Load Non Adjustments\Reversals
/********************************************************************************************************************************************************************************************************************/

	INSERT INTO HPXR_STAGE.stage.[aa837DCODataFinal]
	Select
		aa837DCODataStep2.aa837DCODataStep2SysId
		,ClaimId
		,[ClaimLineNo]
		,InputFileName
		,[PayorSequenceNum]
		,'00' as [AdjustmentNum]
		,SrcClaimId
		,'' as [AdjustedFromClaimID]
		,'' as [AdjustedToClaimID]
		,[LoadDate]
		,[TradingPartner]
		,[AdjustedClaimId]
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
		,[ServiceCodeModifier1]
		,[ServiceCodeModifier2]
		,[ServiceCodeModifier3]
		,[ServiceCodeModifier4]
		,[SubmittedUnits]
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
		,Payor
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
		,DCOSrc
		,'N' as REVERSAL_IND
		,'N' as ADJUSTED_IND
		,null as [ADJ_837_MATCH_DIRECT_IND]
		,null as [ADJ_PHTECH_MATCH_IND]
		,null as [ADJ_PHTECH_MATCH_CLAIM_ID]
		,'02'  as STS_CD
		,@now as [HPXR_STAGE_INS_DT]
		,@now as [HPXR_STAGE_UPD_DT]

	FROM HPXR_STAGE.stage.aa837DCODataStep2
	 where
		--left(ClaimId,3) = 'ADV'
		--and
		isnull(AdjustedClaimId,'') = ''	--will handle adjustments and reversals in seperate query
		and 
		FrequencyCode not in ('7','8')	--will handle adjustments and reversals in seperate query
		--and len(AdjustedClaimId) = 7
		--and ClaimId IN ('3961505','3961506')
		and
		aa837DCODataStep2.LoadDate >= @updateDate
		and
		aa837DCODataStep2.DuplicateFlag = 0
		and
		--make sure data isn't already loaded
		not exists
		(
			select top 1 1
			from HPXR_STAGE.stage.[aa837DCODataFinal] f
			where aa837DCODataStep2.aa837DCODataStep2SysId = f.aa837DCODataStep2SysId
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

/********************************************************************************************************************************************************************************************************************/
--Load Reversal and Adjustments (that match back to 837 source data)
/********************************************************************************************************************************************************************************************************************/


	--drop table if exists #Reversals
	
	INSERT INTO HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	select distinct
		aa837DCODataStep2.DCOSrc
		,aa837DCODataStep2.ClaimId
		,aa837DCODataStep2.PayorSequenceNum
		,null as AdjustmentNum
		--,aa837DCODataStep2.ClaimLineNo
		,aa837DCODataStep2.SrcClaimId
		,aa837DCODataStep2.AdjustedClaimId
		,null as HPXR_STAGE_ClaimId
		,null as [HPXR_STAGE_PayorSequenceNum]
		,null as [HPXR_STAGE_AdjustmentNum]
		,convert(varchar(1),null) as  ADJ_837_MATCH_DIRECT_IND
		,convert(varchar(1),null) as ADJ_837_MATCH_CALC_IND
		,convert(varchar(1),null) as ADJ_HPXR_MATCH_CALC_IND
		,convert(varchar(1),null) as ADJ_HPXR_MATCH_MANUAL_IND
		,aa837DCODataStep2.FrequencyCode as FrequencyCode
		,@now as CREATE_DATE
		,null as MATCH_DATE
	--INTO #Reversals
	FROM HPXR_STAGE.stage.aa837DCODataStep2 aa837DCODataStep2
	 where
		--left(aa837DCODataStep2.ClaimId,3) = 'ADV'
		--and
		isnull(aa837DCODataStep2.AdjustedClaimId,'') <> ''	-- handle reversals here
		and 
		aa837DCODataStep2.FrequencyCode in ('7','8')	-- reversals
		and
		aa837DCODataStep2.LoadDate >= @updateDate
		and
		aa837DCODataStep2.DuplicateFlag = 0
		and
		--only load new records
		not exists
		(
			select top 1 1
			from HPXR_STAGE.stage.aa837DCODataAdjustmentLink sub
			where 
				sub.SrcClaimId = aa837DCODataStep2.SrcClaimId
				and
				sub.DCOSrc = aa837DCODataStep2.DCOSrc
				and
				sub.PayorSequenceNum = aa837DCODataStep2.PayorSequenceNum
				and
				sub.FrequencyCode = aa837DCODataStep2.FrequencyCode
		)
		--and
		--aa837DCODataStep2.SrcClaimId not in (select aa837DCODataAdjustmentLink.SrcClaimId from HPXR_STAGE.stage.aa837DCODataAdjustmentLink)	--only new records!
		
/***********************************************************************************/
--Update Adjustment Link table with "manually defined" matches back to HPXR (e.g. in the initial set of data we had three we had to manually match
/***********************************************************************************/
/*
Jill Zertuche's Review of Unmatched on 1/28/2019:
ADV3946744-Failed Adjustment-ICN 2018323007521- Original ICN 7018235055707
ADV3961531-not in EM
ADV3961585-Failed adjustment-ICN 2018323007519- Original ICN 7018270089838
ADV3967842-Failed adjustment-ICN2018323007522- Original ICN 7018263008314
ADV3974307-Failed adjustment-ICN2018323007486-Original ICN 7018060034885
ADV3974309-In EM not in MMIS-Dup to above claim
ADV3974311-Failed Adjustment-ICN2018323007488-Original ICN 7018060034840
ADV3974313-Failed Adjustment-ICN2018323007489-Original ICN 7018060034854
ADV3979252-Failed Adjustment ICN2018323007516-Original ICN 7018284052283
ADV3979262-Failed Adjustment-ICN2018339044133-Original ICN 7018130027511? Difference in billed amount
ADV4119125- Not in EM
ADV4119126- Not in EM
CAP08202018E557306-ICN 7018339136040, adjusted 7018256026033
CAP09212018830009-ICN 7018339134904, adjusted 7018291046783
CAP10232018CC29306-ICN 6018339029334, adjusted 7018214029974
CAP10302018CC29307-ICN 6018339029336, adjusted 7018284056952
CAP11082018CC29312-ICN 6018339029331, adjusted 7018263007876
CAP11102018CC29315-ICN 6019003001849, adjusted 7018277109613
CAP11132018CC29320 Failed adjustment-ICN 2019003012108, original claim 7018291046923
CAP11192018CC29359-ICN 6019003001835, adjusted 7018298102969
ODS180742748101- ICN 6018330005353 adjusted 7018123015146
ODS181352858901-ICN 6018330005357 adjusted 7018165029584
ODS181432713001-ICN 7018330009962, adjusted 7018165031247
ODS181733171201- ICN 6019002005244 adjusted 7018214032550
ODS182015006001-ICN 7018330009763, adjusted 7018235052544
ODS182143245701-ICN 6019002005245, adjusted 7018235052183
ODS182143245701 dup to above
ODS182143260001-ICN 6019002005246, adjusted 7018235053508
ODS182143260001 dup to above
ODS182254243401-ICN 7018330009789, adjusted 7018291047817
ODS182254243501-ICN 7018330009792, adjusted 7018291047819
ODS182283192102-ICN 6018330005350, adjusted 7018242051354
ODS182283192102 dup to above
ODS182333510301-ICN 6018330005355 adjusted 7018291048561
ODS182342525201-ICN 6018330005351, adjusted 7018291048395
ODS182394376601-ICN 6018330005352, adjusted 7018298114683
ODS182412788801-ICN 6018330005356, adjusted 7018270087118
ODS182422552901-ICN 7019009036695, adjusted 7018270088623
ODS182422552901 dup to above
ODS182432690901-ICN 7018330010282, adjusted 7018270087208
ODS182502737401-ICN 6018330005359, adjusted 7018270087235
ODS182502958201-ICN 6018330005358, adjusted 7018270087214

I mapped all these two claim Ids but there are some that no claim exists:
ADV3961531	Not in EM
ADV3974309	Dup of ADV3974307
ADV4119125	Not in EM
ADV4119126	Not in EM
CAP09212018830009	Not in HPXR
CAP10302018CC29307	Not in HPXR
CAP11082018CC29312	Not in HPXR
CAP11102018CC29315	Not in HPXR
CAP11132018CC29320	Already Adjusted in HPXR
CAP11192018CC29359	JZ says ICN of Adj To is 7018298102969 but I can't find in EM DB

*/


Drop table if exists #temp

select 'ADV3946744' as Adj,'08212018E557960' as OrigHPXR
into #temp
UNION
select 'ADV3961585','09252018E786691' UNION
select 'ADV3967842','09182018E781802' UNION
select 'ADV3974307','02282018E340441' UNION
select 'ADV3974311','02282018E340427' UNION
select 'ADV3974313','02282018E340432' UNION
select 'ADV3979252','10092018E960606' UNION
select 'ADV3979262','05082018E882528' UNION
select 'CAP08202018E557306','08202018E557306' UNION
select 'CAP10232018CC29306','07242018E328706' UNION
select 'ODS180742748101','05022018E784454' UNION
select 'ODS181352858901','06132018E125819' UNION
select 'ODS181432713001','06132018E123331' UNION
select 'ODS181733171201','08012018E383627' UNION
select 'ODS182015006001','08162018E555594' UNION
--select 'ODS182143245701','08162018E555921' UNION	--multiple payors, need to pick one
--select 'ODS182143260001','08162018E556263' UNION	--multiple payors, need to pick one
select 'ODS182254243401','10152018E963903' UNION
select 'ODS182254243501','10152018E963909' UNION
--select 'ODS182283192102','08292018E646830' UNION	--multiple payors, need to pick one
select 'ODS182333510301','10162018E963212' UNION
select 'ODS182342525201','10152018E963858' UNION
select 'ODS182394376601','10242018E072841' UNION
select 'ODS182412788801','09262018E836979' UNION
--select 'ODS182422552901','09262018E836851' UNION	--multiple payors, need to pick one
select 'ODS182432690901','09262018E836977' UNION
select 'ODS182502737401','09262018E836989' UNION
select 'ODS182502958201','09262018E836985'

--Update Manually identified adjustment links
update a
set
	ClaimId = t.OrigHPXR
	,HPXR_STAGE_ClaimId = t.OrigHPXR
	,HPXR_STAGE_PayorSequenceNum = a.PayorSequenceNum 
	,MATCH_DATE = @now
	,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
	,AdjustmentNum = '01'
	,HPXR_STAGE_AdjustmentNum = '01'
	
from #temp t
	join HPXR_STAGE.stage.aa837DCODataAdjustmentLink a
		on t.Adj = a.SrcClaimId
where a.MATCH_DATE is null	--if already updated don't do it again

/*
	--Confirmed link with Jill Zertuche on 12/5
	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '09252018E786691'
		,HPXR_STAGE_ClaimId = '09252018E786691'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' 
		,PayorSequenceNum = '1' 
		,[HPXR_STAGE_AdjustmentNum] = '' 
		,[HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3961585'
		and MATCH_DATE is null

	--Confirmed link with Jill Zertuche on 12/6
	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '10092018E901994'
		,HPXR_STAGE_ClaimId = '10092018E901994'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3979178'
		and MATCH_DATE is null

	--Confirmed link with Jill Zertuche on 12/6
	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '10242018E070238'
		,HPXR_STAGE_ClaimId = '10242018E070238'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV4119172'
		and MATCH_DATE is null
*/
	--identified during original run 
	/*
	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '08212018E557960'
		,HPXR_STAGE_ClaimId = '08212018E557960'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3946744'
		and MATCH_DATE is null


	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '08212018E559159'
		,HPXR_STAGE_ClaimId = '08212018E559159'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3957233'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '05292018E040528'
		,HPXR_STAGE_ClaimId = '05292018E040528'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3958002'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '10092018E906467'
		,HPXR_STAGE_ClaimId = '10092018E906467'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3961513'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '10092018E906463'
		,HPXR_STAGE_ClaimId = '10092018E906463'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3961515'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '08292018E645718'
		,HPXR_STAGE_ClaimId = '08292018E645718'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3961523'
		and MATCH_DATE is null
	
	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '09252018E784907'
		,HPXR_STAGE_ClaimId = '09252018E784907'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3967842'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '02282018E340441'
		,HPXR_STAGE_ClaimId = '02282018E340441'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3974307'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '02282018E340437'
		,HPXR_STAGE_ClaimId = '02282018E340437'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3974309'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '02282018E340427'
		,HPXR_STAGE_ClaimId = '02282018E340427'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3974311'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '02282018E340432'
		,HPXR_STAGE_ClaimId = '02282018E340432'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3974313'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '10092018E901994'
		,HPXR_STAGE_ClaimId = '10092018E901994'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3979178'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '09252018E786972'
		,HPXR_STAGE_ClaimId = '09252018E786972'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3979251'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '09252018E787063'
		,HPXR_STAGE_ClaimId = '09252018E787063'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3979252'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '09252018E786975'
		,HPXR_STAGE_ClaimId = '09252018E786975'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3979259'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '09252018E787244'
		,HPXR_STAGE_ClaimId = '09252018E787244'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV3979270'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '02222018E333549'
		,HPXR_STAGE_ClaimId = '02222018E333549'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV4119073'
		and MATCH_DATE is null


	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '10242018E070238'
		,HPXR_STAGE_ClaimId = '10242018E070238'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV4119172'
		and MATCH_DATE is null

	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set ClaimId = '09252018E789827'
		,HPXR_STAGE_ClaimId = '09252018E789827'
		,ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		,AdjustmentNum = '01' , PayorSequenceNum = '1' , [HPXR_STAGE_AdjustmentNum] = '' , [HPXR_STAGE_PayorSequenceNum] = '1'
		,MATCH_DATE = @now
	where SrcClaimId = 'ADV4123228'
		and MATCH_DATE is null
	*/
/***********************************************************************************/
--Identify any of the adjustments that link directly back to the 837
/***********************************************************************************/
	UPDATE HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	set 
		ADJ_837_MATCH_DIRECT_IND = 
			case 
				when final.ClaimId is not null	--make sure there is a match
					then 'Y'
				else 'N'
			end
		,ClaimId = 
			case 
				when final.ClaimId is not null	--make sure there is a match
					then final.ClaimId
				else aa837DCODataAdjustmentLink.ClaimId
			end
		,HPXR_STAGE_ClaimId = 
			case 
				when final.ClaimId is not null	--make sure there is a match
					then final.ClaimId
				else null
			end
		,MATCH_DATE = 
			case 
				when final.ClaimId is not null	--make sure there is a match
					then @now
				else null
			end
		,AdjustmentNum = right('0'+convert(varchar(2),final.AdjustmentNum),2)
		,[HPXR_STAGE_PayorSequenceNum] = final.PayorSequenceNum
		,[HPXR_STAGE_AdjustmentNum]  = final.AdjustmentNum
	from HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	join HPXR_STAGE.stage.aa837DCODataStep2 aa837DCODataStep2
		on aa837DCODataAdjustmentLink.SrcClaimId = aa837DCODataStep2.SrcClaimId
		and aa837DCODataAdjustmentLink.DCOSrc = aa837DCODataStep2.DCOSrc
		and aa837DCODataAdjustmentLink.PayorSequenceNum = aa837DCODataStep2.PayorSequenceNum
		and	aa837DCODataStep2.DuplicateFlag = 0
	left join HPXR_STAGE.stage.aa837DCODataFinal final
		on final.SrcClaimId = aa837DCODataStep2.AdjustedClaimId
		and final.ClaimLineNo = aa837DCODataStep2.ClaimLineNo
		and final.PayorSequenceNum = aa837DCODataStep2.PayorSequenceNum
		and final.STS_CD = '02'
	where
		MATCH_DATE is null	--only non updated records

	--select * from stage.[aa837DCODataStep2] where AdjustedClaimId <> ''

	--Look for a lookup match back to teh 837 data
	--select rev.*
	--	,aa837DCODataStep2.ClaimId as AdjustedTo_ClaimId
	--	,aa837DCODataStep2.SrcClaimId as AdjustedTo_SrcClaimId
	--	,aa837DCODataStep2.ClaimLineNo as AdjustedTo_ClaimLineNo
	--	,aa837DCODataFinal.ClaimId as Adjustedfrom_ClaimId
	--	,aa837DCODataFinal.SrcClaimId as Adjustedfrom_SrcClaimId
	--	,aa837DCODataFinal.ClaimLineNo as Adjustedfrom_ClaimLineNo
	--Looks for matches back to the 837 data

	--select * from #Reversals
	--select * from HPXR_STAGE.stage.aa837DCODataStep2 where AdjustedClaimId = '2632193'

/***********************************************************************************/
--Update Adjustment Link table with "lookup\calculated" matches in the 837 
/***********************************************************************************/

	UPDATE rev
		set ADJ_837_MATCH_CALC_IND =
			case 
				when aa837DCODataFinal.ClaimId is not null	--make sure there is a match
					then 'Y'
				else 'N'
			end
		,ClaimId = 
			case 
				when aa837DCODataFinal.ClaimId is not null	--make sure there is a match
					then aa837DCODataFinal.ClaimId
				else rev.ClaimId
			end
		,HPXR_STAGE_ClaimId = 
			case 
				when aa837DCODataFinal.ClaimId is not null	--make sure there is a match
					then aa837DCODataFinal.ClaimId
				else null
			end
		,MATCH_DATE = 
			case 
				when aa837DCODataFinal.ClaimId is not null	--make sure there is a match
					then @now
				else null
			end
		,AdjustmentNum = right('0'+convert(varchar(2),aa837DCODataFinal.AdjustmentNum+1),2)
		,[HPXR_STAGE_PayorSequenceNum] = aa837DCODataFinal.PayorSequenceNum
		,[HPXR_STAGE_AdjustmentNum]  = aa837DCODataFinal.AdjustmentNum
		
	from HPXR_STAGE.stage.aa837DCODataAdjustmentLink rev
		join HPXR_STAGE.stage.aa837DCODataStep2 aa837DCODataStep2
			on rev.SrcClaimId = aa837DCODataStep2.SrcClaimId
			and rev.DCOSrc = aa837DCODataStep2.DCOSrc
			and rev.PayorSequenceNum = aa837DCODataStep2.PayorSequenceNum
			and	aa837DCODataStep2.DuplicateFlag = 0
		left join HPXR_STAGE.stage.aa837DCODataFinal aa837DCODataFinal
			on aa837DCODataStep2.TradingPartner = aa837DCODataFinal.TradingPartner
			and aa837DCODataStep2.MedicaidMemberId = aa837DCODataFinal.MedicaidMemberId
			and aa837DCODataStep2.ServicingProvNPI = aa837DCODataFinal.ServicingProvNPI
			and aa837DCODataStep2.PayToProvNPI = aa837DCODataFinal.PayToProvNPI
			and aa837DCODataStep2.ServiceFromDate = aa837DCODataFinal.ServiceFromDate
			and aa837DCODataStep2.ServiceCode = aa837DCODataFinal.ServiceCode
			and aa837DCODataStep2.ToothCode = aa837DCODataFinal.ToothCode
			and aa837DCODataStep2.ClaimLineNo = aa837DCODataFinal.ClaimLineNo
			and aa837DCODataStep2.PayorSequenceNum = aa837DCODataFinal.PayorSequenceNum
			and aa837DCODataStep2.PaidDate >= aa837DCODataFinal.PaidDate
			and aa837DCODataFinal.STS_CD = '02'
			and aa837DCODataFinal.PaidDate =
			(
				--Make sure that the record it matches to is the most recent
				select max(sub.PaidDate)
				from HPXR_STAGE.stage.aa837DCODataFinal sub
				where
					sub.TradingPartner = aa837DCODataFinal.TradingPartner
					and sub.MedicaidMemberId = aa837DCODataFinal.MedicaidMemberId
					and sub.ServicingProvNPI = aa837DCODataFinal.ServicingProvNPI
					and sub.PayToProvNPI = aa837DCODataFinal.PayToProvNPI
					and sub.ServiceFromDate = aa837DCODataFinal.ServiceFromDate
					and sub.ServiceCode = aa837DCODataFinal.ServiceCode
					and sub.ToothCode = aa837DCODataFinal.ToothCode
					and sub.ClaimLineNo = aa837DCODataFinal.ClaimLineNo
					and sub.PayorSequenceNum = aa837DCODataFinal.PayorSequenceNum
					and sub.STS_CD = '02'
				
			)
	where 
		MATCH_DATE is null	--only non updated records
		
	--order by 
	--	aa837DCODataStep2.SrcClaimId 
	--	,aa837DCODataStep2.ClaimLineNo

		--select * from #Reversals
		--order by SrcClaimId

/***********************************************************************************/
--Pull HPXR Dental DCO data from PHTech to look for adjustments\reversals that link back to that
/***********************************************************************************/

	drop table if exists #HPXR_DCO_PHTECH
	--37 minues on dwetldv (2:20 on dw)
	select 
		cf.CLAIM_ID as HPXR_CLAIM_ID
		,cf.CLAIM_NUM as HPXR_CLAIM_NUM
		,cd.REVERSAL_IND as HPXR_REVERSAL_IND
		,cd.STS_CD as HPXR_STS_CD
		,mem.MEDICAID_NUM as HPXR_MEDICAID_NUM
		,servFromDate.DATE_VALUE as HPXR_SERV_FROM_DT
		,pdDate.DATE_VALUE as HPXR_PAID_DT
		,prv.NATL_PROV_ID as HPXR_SERVICE_NPI
		,payPrv.NATL_PROV_ID as HPXR_PAYTO_NPI
		,prc.PROC_CD as HPXR_PROC_CD
		,prc.RLTD_PROC_CD as HPXR_RLTD_PROC_CD
		,cf.CLAIM_CHRGD_AMT as HPXR_CLAIM_CHRGD_AMT
		,cf.CLAIM_ALWD_AMT as HPXR_CLAIM_ALWD_AMT
		,cf.CLAIM_PD_AMT as HPXR_CLAIM_PD_AMT
		,cf.CLAIM_DSALWD_AMT as HPXR_CLAIM_DSALWD_AMT
		,cld.CAP_LINE_ITEM_CD
	INTO #HPXR_DCO_PHTECH
	from HPXR.dbo.CLAIM_FACT cf
		join HPXR.dbo.CLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
		join HPXR.dbo.PROVIDER_DIM prv
			on cf.SERV_PROV_KEY = prv.PROV_KEY
		join HPXR.dbo.PROVIDER_DIM payPrv
			on cf.PAYEE_PROV_KEY = payPrv.PROV_KEY
		join HPXR.dbo.PROCEDURE_DIM prc
			on cf.PROC_KEY = prc.PROC_KEY
		join HPXR.dbo.MEMBER_DIM mem
			on cf.MEM_KEY = mem.MEM_KEY
		join HPXR.dbo.DATE_DIM pdDate
			on cf.PD_DT_KEY = pdDate.DT_KEY
		join HPXR.dbo.DATE_DIM servFromDate
			on cf.SERV_FROM_DT_KEY = servFromDate.DT_KEY
		join HPXR.dbo.CLAIM_LINE_DIM cld
			on cf.CLAIM_LINE_KEY = cld.CLAIM_LINE_KEY
	where
		servFromDate.DATE_VALUE >= (select min(ServiceFromDate) from  HPXR_STAGE.stage.aa837DCODataStep2 where aa837DCODataStep2.LoadDate >= @updateDate)
		and
		cd.SOURCE_GRP = 'PHTech PSCS DCO'
		--and
		--cd.SOURCE_CD = 'ADV'
		and cd.STS_CD = '02'
	order by cf.PD_DT_KEY asc, cf.CLAIM_ID asc ,cd.REVERSAL_IND desc, CLAIM_NUM	--order so the most accurate record is last (and updates last) - hence the ascending orders


	--select * from stage.[aa837DCODataStep2] where AdjustedClaimId <> ''


	--select min(ServiceFromDate),min(PaidDate) from stage.[aa837DCODataStep2]

	--Look for a lookup match back to HPXR Data
	--select rev.*
	--	,aa837DCODataStep2.ClaimId as AdjustedTo_ClaimId
	--	,aa837DCODataStep2.SrcClaimId as AdjustedTo_SrcClaimId
	--	,aa837DCODataStep2.ClaimLineNo as AdjustedTo_ClaimLineNo
	--	,dw.HPXR_CLAIM_ID as Adjustedfrom_ClaimId
	--	,dw.HPXR_CLAIM_ID as Adjustedfrom_SrcClaimId
	--	,dw.HPXR_CLAIM_NUM as Adjustedfrom_ClaimLineNo
	--select * from #Reversals
	--Update Reversal Temp table with match to HPXR
	/*
	--Match to PHTech based on 837 Claim Id
	UPDATE rev
		set ADJ_HPXR_MATCH_CALC_IND =
			case 
				when cp.AdjFrom_claim_number is not null	--make sure there is a match
					then 'Y'
				else 'N'
			end
		,rev.ClaimId = 
			case 
				when cp.AdjFrom_claim_number is not null	--make sure there is a match
					then cp.AdjFrom_claim_number collate SQL_Latin1_General_CP1_CI_AS
				else rev.ClaimId
			end
		,rev.HPXR_STAGE_ClaimId = 
			case 
				when cp.AdjFrom_claim_number is not null	--make sure there is a match
					then cp.AdjFrom_claim_number collate SQL_Latin1_General_CP1_CI_AS
				else rev.HPXR_STAGE_ClaimId 
			end
		,CAP_LINE_ITEM_CD = ''
	from #Reversals rev
		join HPXR_STAGE.stage.aa837DCODataStep2 aa837DCODataStep2
			on rev.SrcClaimId = aa837DCODataStep2.SrcClaimId collate SQL_Latin1_General_CP1_CI_AS
			and rev.DCOSrc = aa837DCODataStep2.DCOSrc collate SQL_Latin1_General_CP1_CI_AS
		left join #PHTechClaims cp
			on cp.line_item_control_number collate SQL_Latin1_General_CP1_CI_AS = replace(aa837DCODataStep2.ClaimId,'ADV','') collate SQL_Latin1_General_CP1_CI_AS
	where 
		rev.ADJ_837_MATCH_DIRECT_IND = 'N'
		and
		rev.ADJ_837_MATCH_CALC_IND = 'N'
		and
		rev.ADJ_HPXR_MATCH_CALC_IND is null
		and
		rev.ADJ_HPXR_MATCH_MANUAL_IND is null
	*/
/***********************************************************************************/
--Update Adjustment Link table with "lookup\calculated" matches back to HPXR (e.g. many of the first adjustment reocrds we see from Advantage and Capitol
/***********************************************************************************/

	UPDATE rev
		set ADJ_HPXR_MATCH_CALC_IND =
			case 
				when dw.HPXR_CLAIM_ID is not null	--make sure there is a match
					then 'Y'
				else 'N'
			end
		,ClaimId = 
			case 
				when dw.HPXR_CLAIM_ID is not null	--make sure there is a match
					then dw.HPXR_CLAIM_ID
				else rev.ClaimId
			end
		,HPXR_STAGE_ClaimId = 
			case 
				when dw.HPXR_CLAIM_ID is not null	--make sure there is a match
					then dw.HPXR_CLAIM_ID
				else rev.HPXR_STAGE_ClaimId
			end
		,MATCH_DATE = 
			case 
				when dw.HPXR_CLAIM_ID is not null	--make sure there is a match
					then @now
				else null
			end
		,AdjustmentNum = '01'
		,[HPXR_STAGE_PayorSequenceNum] = aa837DCODataStep2.PayorSequenceNum
		,[HPXR_STAGE_AdjustmentNum]  = '01'
	from HPXR_STAGE.stage.aa837DCODataAdjustmentLink rev
		join HPXR_STAGE.stage.aa837DCODataStep2 aa837DCODataStep2
			on rev.SrcClaimId = aa837DCODataStep2.SrcClaimId
			and rev.DCOSrc = aa837DCODataStep2.DCOSrc
			and rev.PayorSequenceNum = aa837DCODataStep2.PayorSequenceNum
			and aa837DCODataStep2.DuplicateFlag = 0
		left join #HPXR_DCO_PHTECH dw
			on 
			--aa837DCODataStep2.TradingPartner = aa837DCODataFinal.TradingPartner
			--and 
			aa837DCODataStep2.MedicaidMemberId = dw.HPXR_MEDICAID_NUM
			and aa837DCODataStep2.ServicingProvNPI = dw.HPXR_SERVICE_NPI
			and aa837DCODataStep2.PayToProvNPI = dw.HPXR_PAYTO_NPI
			and aa837DCODataStep2.ServiceFromDate = dw.HPXR_SERV_FROM_DT
			and aa837DCODataStep2.ServiceCode = dw.HPXR_PROC_CD
			--and aa837DCODataStep2.ToothCode = aa837DCODataFinal.ToothCode
			and aa837DCODataStep2.ClaimLineNo = dw.HPXR_CLAIM_NUM
			and aa837DCODataStep2.PaidDate > dw.HPXR_PAID_DT
			and dw.HPXR_STS_CD = '02'
			and dw.HPXR_PAID_DT =
			(
				--Make sure that the record it matches to is the most recent
				select max(sub.HPXR_PAID_DT)
				from #HPXR_DCO_PHTECH sub
				where
					sub.HPXR_MEDICAID_NUM = dw.HPXR_MEDICAID_NUM
					and sub.HPXR_SERVICE_NPI = dw.HPXR_SERVICE_NPI
					and sub.HPXR_PAYTO_NPI = dw.HPXR_PAYTO_NPI
					and sub.HPXR_SERV_FROM_DT = dw.HPXR_SERV_FROM_DT
					and sub.HPXR_PROC_CD = dw.HPXR_PROC_CD
					--and aa837DCODataStep2.ToothCode = aa837DCODataFinal.ToothCode
					and sub.HPXR_CLAIM_NUM = dw.HPXR_CLAIM_NUM
					and sub.HPXR_STS_CD = '02'
				
			)
	where 
		MATCH_DATE is null	--only non updated records
		--and
		--rev.SrcClaimId = 'CAP10102018CC29291'
	--order by dw.HPXR_PAID_DT
	--select *
	--from #Reversals
	--where SrcClaimId = 'CAP10102018CC29291'
	--select * from #HPXR_DCO_PHTECH

	--select * from stage.aa837DCODataStep2



/***********************************************************************************/
--Insert new adjustment information from the temp table into stage.aa837DCODataAdjustmentLink
/***********************************************************************************/
	
	--INSERT INTO HPXR_STAGE.stage.aa837DCODataAdjustmentLink
	--select 
	--	[DCOSrc]
	--	,[ClaimId]
	--	,[SrcClaimId]
	--	,[AdjustedClaimId]
	--	,[HPXR_STAGE_ClaimId]
	--	,[ADJ_837_MATCH_DIRECT_IND]
	--	,[ADJ_837_MATCH_CALC_IND]
	--	,[ADJ_HPXR_MATCH_CALC_IND]
	--	,[ADJ_HPXR_MATCH_MANUAL_IND]
	--	,CAP_LINE_ITEM_CD
	--	,@now
		
	--from #Reversals
	--where ClaimId not in (select sub.ClaimId from HPXR_STAGE.stage.aa837DCODataAdjustmentLink sub)	--Not already entered


/***********************************************************************************/
--Find adjustment\reversal duplicate records and flag\remove
/***********************************************************************************/
	drop table if exists #AdjustmentDups
		
		--Find duplicate adjustments\reversals
		select 
			ClaimId
			,SrcClaimId
			,ROW_NUMBER() OVER(PARTITION BY ClaimId ORDER BY aa837DCODataAdjustmentLinkSysId asc) as RowNum--we will flag the ones without a 1 as duplicate and remove from teh adjustmentlink table	
		INTO #AdjustmentDups
		from HPXR_STAGE.stage.aa837DCODataAdjustmentLink l
		where 
			ClaimId in
			(
				select 
					l.ClaimId
				from HPXR_STAGE.stage.aa837DCODataAdjustmentLink l
				group by l.ClaimId
				having count(*) > 1
			)
		
			

		--Update Step2 table to indicate duplicate
		UPDATE HPXR_STAGE.stage.aa837DCODataStep2 
		set DuplicateFlag = 1
		where exists
		(
			select top 1 1
			from #AdjustmentDups adj
			where 
				aa837DCODataStep2.SrcClaimId = adj.SrcClaimId
				and adj.RowNum <> 1
				--and step2.aa837DCODataStep2SysId <> adj.MIN_aa837DCODataStep2SysId
				
		)
		and FrequencyCode in (7,8)


		--delete from adjustment link table
		delete HPXR_STAGE.stage.aa837DCODataAdjustmentLink
		where exists
		(
			select top 1 1
			from #AdjustmentDups adjt
			where 
				aa837DCODataAdjustmentLink.ClaimId = adjt.ClaimId
				and
				aa837DCODataAdjustmentLink.SrcClaimId = adjt.SrcClaimId
				and
				adjt.RowNum <> 1
				--and step2.aa837DCODataStep2SysId <> adj.MIN_aa837DCODataStep2SysId
				
		)
		and aa837DCODataAdjustmentLink.FrequencyCode in (7,8)

/***********************************************************************************/
--Add in Reversals for ones matching directly back to the 837 data or calcualted back to the 837 data
/***********************************************************************************/

	INSERT INTO HPXR_STAGE.stage.[aa837DCODataFinal]
	SELECT 
		aa837DCODataStep2.aa837DCODataStep2SysId
		,HPXR_STAGE_ClaimId
		,orig837.[ClaimLineNo]
		,aa837DCODataStep2.InputFileName
		,orig837.[PayorSequenceNum] 
		,orig837.[AdjustmentNum]
		,aa837DCODataStep2.ClaimId as SrcClaimId
		,HPXR_STAGE_ClaimId as AdjustedFromClaimId
		,case 
			when aa837DCODataStep2.FrequencyCode = '7'
				then HPXR_STAGE_ClaimId + '_01'
			else ''
		end as AdjustedToClaimId
			
		--,case 
		--	when aa837DCODataStep2.FrequencyCode = '7'
		--		then left(HPXR_STAGE_ClaimId,len(HPXR_STAGE_ClaimId)-1) + convert(varchar(2),convert(int,right(HPXR_STAGE_ClaimId,2))+1) 
		--else '' end as AdjustedToClaimId
		,aa837DCODataStep2.[LoadDate]
		,orig837.[TradingPartner]
		,HPXR_STAGE_ClaimId as [AdjustedClaimId]
		,orig837.[MedicaidMemberId]
		,aa837DCODataStep2.FrequencyCode
		,orig837.[SubscriberLastName]
		,orig837.[SubscriberFirstName]
		,orig837.[SubscriberMiddleName]
		,orig837.[SubscriberDateOfBirth]
		,orig837.[SubscriberGender]
		,orig837.[SubscriberSSN]
		,orig837.[SubscriberAddress1]
		,orig837.[SubscriberAddress2]
		,orig837.[SubscriberCity]
		,orig837.[SubscriberState]
		,orig837.[SubscriberCounty]
		,orig837.[SubscriberZip]
		,orig837.[ServicingProvNPI]
		,orig837.[ServicingProvTaxId]
		,orig837.[ServicingProvLastName]
		,orig837.[ServicingProvFirstName]
		,orig837.[ServicingProvMiddleName]
		,orig837.[ServicingProvTitle]
		,orig837.[ServicingProvAddress1]
		,orig837.[ServicingProvAddress2]
		,orig837.[ServicingProvCity]
		,orig837.[ServicingProvState]
		,orig837.[ServicingProvCounty]
		,orig837.[ServicingProvZip]
		,orig837.[PayToProvNPI]
		,orig837.[PayToProvTaxId]
		,orig837.[PayToProvLastName]
		,orig837.[PayToProvFirstName]
		,orig837.[PayToProvMiddleName]
		,orig837.[PayToProvTitle]
		,orig837.[PayToProvAddress1]
		,orig837.[PayToProvAddress2]
		,orig837.[PayToProvCity]
		,orig837.[PayToProvState]
		,orig837.[PayToProvCounty]
		,orig837.[PayToProvZip]
		,orig837.[CapitationFlag]
		,aa837DCODataStep2.[PaidDate]
		,aa837DCODataStep2.[ReceiveDate]
		,aa837DCODataStep2.[InputDate]
		,orig837.[ServiceFromDate]
		,orig837.[ServiceToDate]
		,orig837.[ServiceCode]
		,orig837.[ServiceCodeModifier1]
		,orig837.[ServiceCodeModifier2]
		,orig837.[ServiceCodeModifier3]
		,orig837.[ServiceCodeModifier4]
		,orig837.[SubmittedUnits]*-1
		,orig837.[PlaceOfServiceCode]
		,orig837.[ToothCode]
		,orig837.[SurfaceCode1]
		,orig837.[SurfaceCode2]
		,orig837.[SurfaceCode3]
		,orig837.[SurfaceCode4]
		,orig837.[SurfaceCode5]
		,orig837.[DiagnosisCode1]
		,orig837.[DiagnosisCode2]
		,orig837.[DiagnosisCode3]
		,orig837.[DiagnosisCode4]
		,orig837.[InNetworkFlag]
		--Advantage Sends Reverals
		--,case 
		--	when isnull(AdjustedClaimId,'') <> ''
		--		then [BilledAmount]*-1
		--	else BilledAmount
		--end as BilledAmount
		,orig837.BilledAmount*-1
		,orig837.Payor
		,orig837.[PaidAmount]*-1	
		,orig837.[WithholdAmount]*-1
		,orig837.[DeductibleAmount]*-1
		,orig837.[CopayAmount]*-1
		,orig837.[CoinsuranceAmount]*-1
		--,case 
		--	when isnull(AdjustedClaimId,'') <> ''
		--		then [NonCoveredAmount]*-1
		--	else [NonCoveredAmount]
		--end as [NonCoveredAmount]
		,orig837.[NonCoveredAmount]*-1
		,orig837.[PatientResponsibility]*-1
		,orig837.[COBAmount]*-1
		,orig837.[CapitatedAmount]*-1
		,aa837DCODataStep2.[ICN]
		,aa837DCODataStep2.DCOSrc
		,'Y' as REVERSAL_IND
		,'N' as ADJUSTED_IND
		,'Y' as [ADJ_837_MATCH_DIRECT_IND]
		,null as [ADJ_PHTECH_MATCH_IND]
		,null as [ADJ_PHTECH_MATCH_CLAIM_ID]
		,'91'  as STS_CD
		,getdate() as [HPXR_STAGE_INS_DT]
		,getdate() as [HPXR_STAGE_UPD_DT]

	FROM
	HPXR_STAGE.stage.aa837DCODataStep2 aa837DCODataStep2
		join HPXR_STAGE.stage.aa837DCODataAdjustmentLink rev
			on rev.SrcClaimId = aa837DCODataStep2.SrcClaimId
			and rev.PayorSequenceNum = aa837DCODataStep2.PayorSequenceNum
			--and aa837DCODataStep2.ClaimLineNo = rev.ClaimLineNo
			and (
				rev.ADJ_837_MATCH_DIRECT_IND = 'Y'
				OR
				rev.ADJ_837_MATCH_CALC_IND = 'Y'
			)
		--join back to original claim so that we can reverse it with the appropriate dollar amounts
		join HPXR_STAGE.stage.aa837DCODataFinal orig837
			on rev.HPXR_STAGE_ClaimId = orig837.ClaimId
			and aa837DCODataStep2.ClaimLineNo = orig837.ClaimLineNo
			and aa837DCODataStep2.PayorSequenceNum = orig837.PayorSequenceNum
			and orig837.STS_CD = '02'
	where
		aa837DCODataStep2.FrequencyCode in ('7','8')
		and
		rev.MATCH_DATE > @updateDateLink
		and
		aa837DCODataStep2.DuplicateFlag = 0
		and
		--shouldn't have more than one record already (would indicate that the original and reversal are already present)
		not exists
		(
			select top 1 1
				from HPXR_STAGE.stage.[aa837DCODataFinal] f
				where aa837DCODataStep2.aa837DCODataStep2SysId = f.aa837DCODataStep2SysId
				group by f.aa837DCODataStep2SysId
				having count(*) > 1
		)
	order by
		TradingPartner
		,MedicaidMemberId
		,ServicingProvNPI
		,PayToProvNPI
		,ServiceFromDate 
		,ServiceCode 
		,ToothCode
		,aa837DCODataStep2.ClaimId
		,aa837DCODataStep2.ClaimLineNo

		

/***********************************************************************************/
--Add in Reversals that link back (calculated) to HPXR records
/***********************************************************************************/
	
	INSERT INTO HPXR_STAGE.stage.[aa837DCODataFinal]
	SELECT 
		aa837DCODataStep2.aa837DCODataStep2SysId
		,HPXR_STAGE_ClaimId
		,cfHPXR.CLAIM_NUM
		,aa837DCODataStep2.InputFileName
		,aa837DCODataStep2.PayorSequenceNum as PayorSequenceNumber
		,'' as AdjustmentNum
		,aa837DCODataStep2.SrcClaimId as SrcClaimId
		,HPXR_STAGE_ClaimId as AdjustedFromClaimId
		,'' as AdjustedToClaimId
		,aa837DCODataStep2.[LoadDate]
		,aa837DCODataStep2.[TradingPartner]
		,HPXR_STAGE_ClaimId as [AdjustedClaimId]
		,aa837DCODataStep2.[MedicaidMemberId]
		,aa837DCODataStep2.FrequencyCode
		,aa837DCODataStep2.[SubscriberLastName]
		,aa837DCODataStep2.[SubscriberFirstName]
		,aa837DCODataStep2.[SubscriberMiddleName]
		,aa837DCODataStep2.[SubscriberDateOfBirth]
		,aa837DCODataStep2.[SubscriberGender]
		,aa837DCODataStep2.[SubscriberSSN]
		,aa837DCODataStep2.[SubscriberAddress1]
		,aa837DCODataStep2.[SubscriberAddress2]
		,aa837DCODataStep2.[SubscriberCity]
		,aa837DCODataStep2.[SubscriberState]
		,aa837DCODataStep2.[SubscriberCounty]
		,aa837DCODataStep2.[SubscriberZip]
		,aa837DCODataStep2.[ServicingProvNPI]
		,aa837DCODataStep2.[ServicingProvTaxId]
		,aa837DCODataStep2.[ServicingProvLastName]
		,aa837DCODataStep2.[ServicingProvFirstName]
		,aa837DCODataStep2.[ServicingProvMiddleName]
		,aa837DCODataStep2.[ServicingProvTitle]
		,aa837DCODataStep2.[ServicingProvAddress1]
		,aa837DCODataStep2.[ServicingProvAddress2]
		,aa837DCODataStep2.[ServicingProvCity]
		,aa837DCODataStep2.[ServicingProvState]
		,aa837DCODataStep2.[ServicingProvCounty]
		,aa837DCODataStep2.[ServicingProvZip]
		,aa837DCODataStep2.[PayToProvNPI]
		,aa837DCODataStep2.[PayToProvTaxId]
		,aa837DCODataStep2.[PayToProvLastName]
		,aa837DCODataStep2.[PayToProvFirstName]
		,aa837DCODataStep2.[PayToProvMiddleName]
		,aa837DCODataStep2.[PayToProvTitle]
		,aa837DCODataStep2.[PayToProvAddress1]
		,aa837DCODataStep2.[PayToProvAddress2]
		,aa837DCODataStep2.[PayToProvCity]
		,aa837DCODataStep2.[PayToProvState]
		,aa837DCODataStep2.[PayToProvCounty]
		,aa837DCODataStep2.[PayToProvZip]
		,case when cld.CAP_LINE_ITEM_CD = 'Y' then 'TRUE' when cld.CAP_LINE_ITEM_CD = 'N' then 'FALSE' else aa837DCODataStep2.[CapitationFlag] end as [CapitationFlag]
		,aa837DCODataStep2.[PaidDate]
		,aa837DCODataStep2.[ReceiveDate]
		,aa837DCODataStep2.[InputDate]
		,aa837DCODataStep2.[ServiceFromDate]
		,aa837DCODataStep2.[ServiceToDate]
		,aa837DCODataStep2.[ServiceCode]
		,aa837DCODataStep2.[ServiceCodeModifier1]
		,aa837DCODataStep2.[ServiceCodeModifier2]
		,aa837DCODataStep2.[ServiceCodeModifier3]
		,aa837DCODataStep2.[ServiceCodeModifier4]
		,cfHPXR.UNITS_OF_SERV_NUM*-1
		,aa837DCODataStep2.[PlaceOfServiceCode]
		,aa837DCODataStep2.[ToothCode]
		,aa837DCODataStep2.[SurfaceCode1]
		,aa837DCODataStep2.[SurfaceCode2]
		,aa837DCODataStep2.[SurfaceCode3]
		,aa837DCODataStep2.[SurfaceCode4]
		,aa837DCODataStep2.[SurfaceCode5]
		,aa837DCODataStep2.[DiagnosisCode1]
		,aa837DCODataStep2.[DiagnosisCode2]
		,aa837DCODataStep2.[DiagnosisCode3]
		,aa837DCODataStep2.[DiagnosisCode4]
		,aa837DCODataStep2.[InNetworkFlag]
		--Advantage Sends Reverals
		--,case 
		--	when isnull(AdjustedClaimId,'') <> ''
		--		then [BilledAmount]*-1
		--	else BilledAmount
		--end as BilledAmount
		,cfHPXR.CLAIM_CHRGD_AMT*-1
		,aa837DCODataStep2.Payor
		,(cfHPXR.CLAIM_PD_AMT-cfHPXR.RSK_WTHD_AMT)*-1	
		,cfHPXR.RSK_WTHD_AMT*-1
		,cfHPXR.DED_AMT*-1
		,cfHPXR.CLAIM_COPAY_AMT*-1
		,cfHPXR.CLAIM_COIN_AMT*-1
		--,case 
		--	when isnull(AdjustedClaimId,'') <> ''
		--		then [NonCoveredAmount]*-1
		--	else [NonCoveredAmount]
		--end as [NonCoveredAmount]
		,cfHPXR.CLAIM_DSALWD_AMT*-1
		,cfHPXR.PAT_TOT_LIAB_AMT*-1
		,cfHPXR.COB_AMT*-1
		,case when cld.CAP_LINE_ITEM_CD = 'Y' then (cfHPXR.CLAIM_ALWD_AMT-cfHPXR.RSK_WTHD_AMT)*-1 else 0 end
		,aa837DCODataStep2.[ICN]
		,aa837DCODataStep2.DCOSrc
		,'Y' as REVERSAL_IND
		,'N' as ADJUSTED_IND
		,rev.ADJ_837_MATCH_DIRECT_IND as [ADJ_837_MATCH_DIRECT_IND]
		,case 
			when rev.ADJ_HPXR_MATCH_CALC_IND = 'Y'
				then 'Y'
			else 'N' 
		end as [ADJ_PHTECH_MATCH_IND]
		,case 
			when rev.ADJ_HPXR_MATCH_CALC_IND = 'Y'
				then rev.HPXR_STAGE_ClaimId
			else null 
		end as [ADJ_PHTECH_MATCH_CLAIM_ID]
		,'91'  as STS_CD
		,getdate() as [HPXR_STAGE_INS_DT]
		,getdate() as [HPXR_STAGE_UPD_DT]

	FROM
	HPXR_STAGE.stage.aa837DCODataStep2 aa837DCODataStep2
		join HPXR_STAGE.stage.aa837DCODataAdjustmentLink rev
			on rev.SrcClaimId = aa837DCODataStep2.SrcClaimId
			and rev.PayorSequenceNum = aa837DCODataStep2.PayorSequenceNum
			--and aa837DCODataStep2.ClaimLineNo = rev.ClaimLineNo
			and (
					rev.ADJ_HPXR_MATCH_CALC_IND = 'Y'
					OR
					rev.ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
				)
			
		--join back to original claim so that we can reverse it with the appropriate dollar amounts
		join HPXR.dbo.CLAIM_FACT cfHPXR
			on rev.HPXR_STAGE_ClaimId = cfHPXR.CLAIM_ID
			and aa837DCODataStep2.ClaimLineNo = cfHPXR.CLAIM_NUM
		join HPXR.dbo.CLAIM_LINE_DIM cld
			on cfHPXR.CLAIM_LINE_KEY = cld.CLAIM_LINE_KEY

	where
		aa837DCODataStep2.FrequencyCode in ('7','8')
		and
		aa837DCODataStep2.DuplicateFlag = 0
		and
		rev.MATCH_DATE > @updateDateLink
		and
		--since this links back to HPXR we shouldn't have this Step2Sysid in the Final table yet
		not exists
		(
			select top 1 1
			from HPXR_STAGE.stage.[aa837DCODataFinal] f
			where aa837DCODataStep2.aa837DCODataStep2SysId = f.aa837DCODataStep2SysId
		)
	order by
		TradingPartner
		,MedicaidMemberId
		,ServicingProvNPI
		,PayToProvNPI
		,ServiceFromDate 
		,ServiceCode 
		,ToothCode
		,aa837DCODataStep2.ClaimId
		,aa837DCODataStep2.ClaimLineNo


		--select * from #Reversals
		--select * from HPXR_STAGE.stage.aa837DCODataStep2 where  ClaimId is null




/***********************************************************************************/
--Add in Adjustments (Frequency Code = 7) - Reversals were previously added for these, now we just need the new adjustment info
/***********************************************************************************/
	
	INSERT INTO HPXR_STAGE.stage.[aa837DCODataFinal]
		SELECT 
			aa837DCODataStep2.aa837DCODataStep2SysId
			--,left(aa837DCODataStep2.ClaimId,len(aa837DCODataStep2.ClaimId)-1) + convert(varchar(2),convert(int,right(aa837DCODataStep2.ClaimId,2))+1)
			
			,case 
				when aa837DCODataStep2.FrequencyCode = '7' and (rev.ADJ_HPXR_MATCH_CALC_IND = 'Y' OR rev.ADJ_HPXR_MATCH_MANUAL_IND = 'Y')
					then HPXR_STAGE_ClaimId
				when aa837DCODataStep2.FrequencyCode = '7'
					then HPXR_STAGE_ClaimId + '_01'
				else ''
			end as AdjustedToClaimId
			,aa837DCODataStep2.[ClaimLineNo]
			,aa837DCODataStep2.InputFileName
			,rev.PayorSequenceNum as PayorSequenceNumber
			,rev.AdjustmentNum as AdjustmentNum
			,rev.SrcClaimId as SrcClaimId
			,rev.HPXR_STAGE_ClaimId as AdjustedFromClaimId
			,'' as AdjustedToClaimId
			,aa837DCODataStep2.[LoadDate]
			,aa837DCODataStep2.[TradingPartner]
			,HPXR_STAGE_ClaimId as [AdjustedClaimId]
			,aa837DCODataStep2.[MedicaidMemberId]
			,aa837DCODataStep2.FrequencyCode
			,aa837DCODataStep2.[SubscriberLastName]
			,aa837DCODataStep2.[SubscriberFirstName]
			,aa837DCODataStep2.[SubscriberMiddleName]
			,aa837DCODataStep2.[SubscriberDateOfBirth]
			,aa837DCODataStep2.[SubscriberGender]
			,aa837DCODataStep2.[SubscriberSSN]
			,aa837DCODataStep2.[SubscriberAddress1]
			,aa837DCODataStep2.[SubscriberAddress2]
			,aa837DCODataStep2.[SubscriberCity]
			,aa837DCODataStep2.[SubscriberState]
			,aa837DCODataStep2.[SubscriberCounty]
			,aa837DCODataStep2.[SubscriberZip]
			,aa837DCODataStep2.[ServicingProvNPI]
			,aa837DCODataStep2.[ServicingProvTaxId]
			,aa837DCODataStep2.[ServicingProvLastName]
			,aa837DCODataStep2.[ServicingProvFirstName]
			,aa837DCODataStep2.[ServicingProvMiddleName]
			,aa837DCODataStep2.[ServicingProvTitle]
			,aa837DCODataStep2.[ServicingProvAddress1]
			,aa837DCODataStep2.[ServicingProvAddress2]
			,aa837DCODataStep2.[ServicingProvCity]
			,aa837DCODataStep2.[ServicingProvState]
			,aa837DCODataStep2.[ServicingProvCounty]
			,aa837DCODataStep2.[ServicingProvZip]
			,aa837DCODataStep2.[PayToProvNPI]
			,aa837DCODataStep2.[PayToProvTaxId]
			,aa837DCODataStep2.[PayToProvLastName]
			,aa837DCODataStep2.[PayToProvFirstName]
			,aa837DCODataStep2.[PayToProvMiddleName]
			,aa837DCODataStep2.[PayToProvTitle]
			,aa837DCODataStep2.[PayToProvAddress1]
			,aa837DCODataStep2.[PayToProvAddress2]
			,aa837DCODataStep2.[PayToProvCity]
			,aa837DCODataStep2.[PayToProvState]
			,aa837DCODataStep2.[PayToProvCounty]
			,aa837DCODataStep2.[PayToProvZip]
			,aa837DCODataStep2.[CapitationFlag]
			,aa837DCODataStep2.[PaidDate]
			,aa837DCODataStep2.[ReceiveDate]
			,aa837DCODataStep2.[InputDate]
			,aa837DCODataStep2.[ServiceFromDate]
			,aa837DCODataStep2.[ServiceToDate]
			,aa837DCODataStep2.[ServiceCode]
			,aa837DCODataStep2.[ServiceCodeModifier1]
			,aa837DCODataStep2.[ServiceCodeModifier2]
			,aa837DCODataStep2.[ServiceCodeModifier3]
			,aa837DCODataStep2.[ServiceCodeModifier4]
			,aa837DCODataStep2.[SubmittedUnits]
			,aa837DCODataStep2.[PlaceOfServiceCode]
			,aa837DCODataStep2.[ToothCode]
			,aa837DCODataStep2.[SurfaceCode1]
			,aa837DCODataStep2.[SurfaceCode2]
			,aa837DCODataStep2.[SurfaceCode3]
			,aa837DCODataStep2.[SurfaceCode4]
			,aa837DCODataStep2.[SurfaceCode5]
			,aa837DCODataStep2.[DiagnosisCode1]
			,aa837DCODataStep2.[DiagnosisCode2]
			,aa837DCODataStep2.[DiagnosisCode3]
			,aa837DCODataStep2.[DiagnosisCode4]
			,aa837DCODataStep2.[InNetworkFlag]
			,aa837DCODataStep2.BilledAmount
			,aa837DCODataStep2.Payor
			,aa837DCODataStep2.[PaidAmount]
			,aa837DCODataStep2.[WithholdAmount]
			,aa837DCODataStep2.[DeductibleAmount]
			,aa837DCODataStep2.[CopayAmount]
			,aa837DCODataStep2.[CoinsuranceAmount]
			,aa837DCODataStep2.[NonCoveredAmount]
			,aa837DCODataStep2.[PatientResponsibility]
			,aa837DCODataStep2.[COBAmount]
			,aa837DCODataStep2.[CapitatedAmount]
			,aa837DCODataStep2.[ICN]
			,aa837DCODataStep2.DCOSrc
			,'N' as REVERSAL_IND
			,'Y' as ADJUSTED_IND
			,case
				when rev.ADJ_837_MATCH_DIRECT_IND = 'Y'
					OR
					rev.ADJ_837_MATCH_CALC_IND = 'Y'
					then 'Y'
				else 'N'
			end as [ADJ_837_MATCH_IND]
			,case 
				when rev.ADJ_HPXR_MATCH_CALC_IND = 'Y'
					then 'Y'
				else 'N' 
			end as [ADJ_PHTECH_MATCH_IND]
			,case 
				when rev.ADJ_HPXR_MATCH_CALC_IND = 'Y' OR rev.ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
					then rev.HPXR_STAGE_ClaimId
				else null 
			end as [ADJ_PHTECH_MATCH_CLAIM_ID]
			,'02'  as STS_CD
			,getdate() as [HPXR_STAGE_INS_DT]
			,getdate() as [HPXR_STAGE_UPD_DT]

		FROM
		HPXR_STAGE.stage.aa837DCODataStep2 aa837DCODataStep2
			join HPXR_STAGE.stage.aa837DCODataAdjustmentLink rev
				on rev.SrcClaimId = aa837DCODataStep2.SrcClaimId
				and rev.PayorSequenceNum = aa837DCODataStep2.PayorSequenceNum
				--and aa837DCODataStep2.ClaimLineNo = rev.ClaimLineNo
				and (
					rev.ADJ_837_MATCH_DIRECT_IND = 'Y'
					OR
					rev.ADJ_837_MATCH_CALC_IND = 'Y'
					OR
					rev.ADJ_HPXR_MATCH_CALC_IND = 'Y'
					OR
					rev.ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
				)
			
				and aa837DCODataStep2.FrequencyCode = '7'	--Adjustment
				
		

		where
			rev.MATCH_DATE >  @updateDateLink
			and
			aa837DCODataStep2.DuplicateFlag = 0
			and
			--shouldn't have more than one record already (would indicate that the adjustment and reversal are already present)
			not exists
			(
				select top 1 1
				from HPXR_STAGE.stage.[aa837DCODataFinal] f
				where aa837DCODataStep2.aa837DCODataStep2SysId = f.aa837DCODataStep2SysId
				group by f.aa837DCODataStep2SysId
				having count(*) > 1
				
			)

		order by
			TradingPartner
			,MedicaidMemberId
			,ServicingProvNPI
			,PayToProvNPI
			,ServiceFromDate 
			,ServiceCode 
			,ToothCode
			,aa837DCODataStep2.ClaimId
			,aa837DCODataStep2.ClaimLineNo

/***********************************************************************************/
--Update Adjusted From Records in the aa837DCODataFinal table
/***********************************************************************************/
	
	update HPXR_STAGE.stage.aa837DCODataFinal
	set STS_CD = '91'
	
		,HPXR_STAGE_UPD_DT = getdate()
		,AdjustedToClaimID = 
			case 
				when (rev.ADJ_HPXR_MATCH_CALC_IND = 'Y' OR rev.ADJ_HPXR_MATCH_MANUAL_IND = 'Y')
					then rev.HPXR_STAGE_ClaimId
				else rev.HPXR_STAGE_ClaimId + '_01'
			end
	from HPXR_STAGE.stage.aa837DCODataAdjustmentLink rev
	where 
		rev.HPXR_STAGE_ClaimId = aa837DCODataFinal.ClaimId
		and rev.PayorSequenceNum = aa837DCODataFinal.PayorSequenceNum
		and 
		aa837DCODataFinal.REVERSAL_IND = 'N'
		and 
		rev.MATCH_DATE >  @updateDateLink
		and
		(
			rev.ADJ_837_MATCH_CALC_IND = 'Y'
			OR
			rev.ADJ_837_MATCH_DIRECT_IND = 'Y'
		)


		

--/***********************************************************************************/
----Update Adjusted From Records in HPXR (these are claims originally loaded in to HPXR through PHTech)
--/***********************************************************************************/

	update HPXR.dbo.CLAIM_DIM 
	set STS_CD = '91'
		,STS_DESC = 'Adjusted Processed Claim'
		--,HPXR_STAGE_UPD_DT = getdate()
	from HPXR_STAGE.stage.aa837DCODataAdjustmentLink rev
		join HPXR.dbo.CLAIM_FACT cf
			on rev.HPXR_STAGE_ClaimId = cf.CLAIM_ID
	where 
		cf.CLAIM_KEY = CLAIM_DIM.CLAIM_KEY
		and 
		CLAIM_DIM.REVERSAL_IND = 'N'
		and rev.MATCH_DATE >  @updateDateLink
		and
		(
			rev.ADJ_HPXR_MATCH_CALC_IND = 'Y'
			OR
			rev.ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		)
		
	update cf
	set CORRECTED_CLAIM_ID = rev.HPXR_STAGE_ClaimId
		--,HPXR_STAGE_UPD_DT = getdate()
	from HPXR_STAGE.stage.aa837DCODataAdjustmentLink rev
		join HPXR.dbo.CLAIM_FACT cf
			on rev.HPXR_STAGE_ClaimId = cf.CLAIM_ID
		join HPXR.dbo.CLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
	where 
		cd.REVERSAL_IND = 'N'
		and 
		rev.MATCH_DATE >  @updateDateLink
		and
		(
			rev.ADJ_HPXR_MATCH_CALC_IND = 'Y'
			OR
			rev.ADJ_HPXR_MATCH_MANUAL_IND = 'Y'
		)
	


	/***********************************************************************************/
	--Temp Fix for incorrect cap information (need to fix in code)

	
	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'FALSE'
	--where ClaimId = '02282018E340427' and ClaimLineNo in (2,4)

	
	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'TRUE'
	--where ClaimId = '02282018E340427' and ClaimLineNo in (1,3,5)

	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'FALSE'
	--where ClaimId = '02282018E340432' and ClaimLineNo in (2,4)


	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'FALSE'
	--where ClaimId = '02282018E340437' and ClaimLineNo in (2,3)

	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'TRUE'
	--where ClaimId = '02282018E340437' and ClaimLineNo in (1,4)


	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'FALSE'
	--where ClaimId = '02282018E340441' and ClaimLineNo in (2,3)

	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'TRUE'
	--where ClaimId = '02282018E340441' and ClaimLineNo in (1,4)


	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'FALSE'
	--where ClaimId = '09252018E784907' and ClaimLineNo in (2)


	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'TRUE'
	--where ClaimId = '10092018E906463' and ClaimLineNo in (4)

	
	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'FALSE'
	--where ClaimId = '10092018E906463' and ClaimLineNo in (1,2,3)

	--UPDATE HPXR_STAGE.stage.aa837DCODataFinal 
	--set CapitationFlag = 'FALSE'
	--where ClaimId = '08212018E557960' and ClaimLineNo in (3)

	/*PROD
	ClaimId	ClaimLineNo	CAP_LINE_ITEM_CD
	02282018E340427	2	N
	02282018E340427	4	N

	02282018E340432	2	N
	02282018E340432	4	N

	02282018E340437	2	N
	02282018E340437	3	N

	02282018E340441	2	N
	02282018E340441	3	N

	09252018E784907	2	N

	10092018E906463	4	Y

	
	ClaimId	ClaimLineNo	CAP_LINE_ITEM_CD
	02282018E340427	1	Y
	02282018E340427	3	Y
	02282018E340427	5	Y

	02282018E340437	1	Y
	02282018E340437	4	Y

	02282018E340441	1	Y
	02282018E340441	4	Y

	08212018E557960	3	N

	*/

	

	
END


GO


