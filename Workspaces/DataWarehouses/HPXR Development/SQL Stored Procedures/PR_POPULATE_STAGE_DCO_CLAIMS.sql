USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[PR_POPULATE_STAGE_DCO_CLAIMS]    Script Date: 8/28/2015 1:37:52 PM ******/
DROP PROCEDURE [dbo].[PR_POPULATE_STAGE_DCO_CLAIMS]
GO

/****** Object:  StoredProcedure [dbo].[PR_POPULATE_STAGE_DCO_CLAIMS]    Script Date: 8/28/2015 1:37:52 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--exec [PR_POPULATE_STAGE_DCO_CLAIMS] '1/1/2000'
CREATE PROCEDURE [dbo].[PR_POPULATE_STAGE_DCO_CLAIMS]
(
	@ModifiedDate datetime
)

AS 

-- ************************************************************************
-- Procedure Name: PR_POPULATE_STAGE_DCO_CLAIMS						
-- Creation Date: 2015-07/08						
-- Copyright: PacificSource					
-- Written by: James Hanson			
--									
-- Purpose: Returns Dental DCO data from the PHTECH PSCSExtract database. To be used for HPXR ETL.
-- 										
--									
-- Change Log:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
-- 2015-07-08	James Hanson	Pulls in Dental DCO Data
-- 2015-08-05	James Hanson	Added filter to bring in last two months of paid data
-- 2015-08-18	James Hanson	Changed filter to bring in past six months of data... this week new claims were present that had a paid date four months old.
-- 2015-12-21	James Hanson	Modifying to bring in 12 months of data... we just received claims paid older than six months ago
-- 2016-05-23	Milob (Carol	Modifying to bring in 24 months of data... we receive claims back to July 2014
--				     Rucker)
-- 2016-05-23	Milob (Carol	Setting back to 12 months. The older claims were "duplicates"
--				     Rucker)
-- 2016-08-03	James Hanson	Adding in logic ot exclue a specifc set of claims. These are claims that were loaded twice and are exact dups (which causes inflated measures)
--								These can be found via the claim_submitter_file_ud field on the claim table - the value is 32DCF6F0-67AE-0132-1772-005056A85295
--								Also, modifying 
-- 2018-01-29	James Hanson	Added in ICN 
--								Adding a parameter to do incremental loading (PHTech recently added a Last Modified field to it's claim tables
--								Adding exclusion for a single claim (duplicate of another claim)
--								Added in a buffer for the modified date since we only get these extracts once a week
--2018-02-05	James Hanson	Adding back in filter on check_date is not null. We only want to load in completed claims
--2018-02-05	James Hanson	Changing lookback (@ModifiedDate) to a solid month to play it even safer (finding modidfied date of 1/18/2018 in most recent trans)
--2018-03-09	James Hanson	Modified so that ClaimLineNumber and AdjustedClaimLineNumber are numbered starting with 1 on each claim (referenced in the fields starting with New)
--2018-07-18	James Hanson	Modified query to correct issue with Capitated claim flag (the capitated flag would not exist on a reversal of a claim that was capitated)
--
-- ************************************************************************
-- For Testing:
-- EXEC dbo.PR_POPULATE_STAGE_DCO_CLAIMS '1/1/1900'

-- Declare and initialize a variable to hold @@ERROR.
	DECLARE @ErrorSave int
	SET @ErrorSave = 0

	--remove time portion (pscsextract stores mod date without time) 
	set @ModifiedDate = convert(datetime,convert(varchar,@ModifiedDate,112))

	--since we only get data once a week we need to add a buffer to ensure we load new claims since the prior db restore (setting to 13 days to be safe)
	set @ModifiedDate = dateadd(mm,-1,@ModifiedDate)

	--for full load
	--set @ModifiedDate = '1/1/2013'

	IF OBJECT_ID('HPXR_STAGE.stage.DCO_CLAIMS_PRELOAD', 'U') IS NOT NULL
		DROP TABLE HPXR_STAGE.stage.DCO_CLAIMS_PRELOAD
	
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


	SELECT 
		claim.claim_number AS ClaimNumber
		,claim_procedure.claim_procedure_id as ClaimLineNumber
		,claim_procedure.adjusted_claim_procedure_id as AdjustedClaimLineNumber
		,ISNULL(claim_procedure_status.claim_procedure_status_ud,'') as ClaimStatus
		,eligibility.eligibility_ud as MedicaidID
		,CAST(claim.eligibility_id as varchar) AS EligibilityID
		,case 
			when claim_procedure_eob.eob_ud = '24' 
				then 1 
			when claim_procedure_eob_adjusted.eob_ud = '24' and claim_procedure.adjusted_claim_procedure_id is not null	--for adjusted to claims (aka voids) pull cap flag from original claim
				then 1 
			else 0 
		end as Capitated	--validated logic is still valid as of 6/16/2015		
		,CASE 
			WHEN claim_procedure.umbrella_ud = 'COIHS' 
				THEN claim_procedure.umbrella_ud 
			ELSE isnull(claim_procedure.carrier_ud,'')	
			END as GroupID
		,ISNULL(claim.rendering_provider_id,'') as ProviderID
		,provider.provider_ud
		,provider.last_name
		,provider.first_name
		,provider.middle_name
		,provider.name_prefix
		,provider.name_suffix
		,provider.gender
		,provider.dob
		,provider.npi
		,ISNULL(vendor.vendor_id,'') as VendorID
		,vendor.vendor_nm
		,vendor.tax_id
		,convert(datetime,ISNULL(CONVERT(VARCHAR(10),claim_procedure.check_date,101),'1/1/1900')) as PaidDate							
		,convert(datetime,ISNULL(CONVERT(VARCHAR(10),claim_procedure.from_service_date,101),'1/1/1900')) as ServiceFromDate
		,convert(datetime,ISNULL(CONVERT(VARCHAR(10),claim.received_date,101),'1/1/1900')) as ReceivedDate
		--,ISNULL(CONVERT(VARCHAR(10),claim_procedure.date_created,101),'1/1/1900') as sysDimCalendarIdCreate
		,convert(datetime,ISNULL(CONVERT(VARCHAR(10),claim_procedure.to_service_date,101),'1/1/1900')) as ServiceToDate
		,CASE 
			WHEN LEN(RTRIM(claim_procedure.revenuecode_ud)) = 3 
			THEN CONVERT(CHAR(1),0)+claim_procedure.revenuecode_ud 
			ELSE ISNULL(claim_procedure.revenuecode_ud ,'') 
			END as RevenueCode
				
		,CASE 
			WHEN claim_procedure.procedurecode_ud LIKE 'RV%'
			THEN ''
			ELSE ISNULL(claim_procedure.procedurecode_ud,'')
			END AS ServiceCode
				
		,ISNULL(convert(decimal(10,3),claim_procedure.units),0) as UnitCount
		,CASE
			WHEN claim.claim_type_ud = 'I' THEN 'U'	--UB
			WHEN claim.claim_type_ud = 'D' THEN 'D'	--Dental
			ELSE 'H' -- Default to HCFA/Professional
			END AS Form										
		,ISNULL(place_of_service.place_of_service_ud,'') as PlaceOfService
		,isnull(claim.diagnosis_code_system,'') as DiagVersion
		,ISNULL(claim_diagnosis1.diagnosiscode_ud,'') as DiagnosisName1
		,ISNULL(claim_diagnosis2.diagnosiscode_ud,'') as DiagnosisName2
		,ISNULL(claim_diagnosis3.diagnosiscode_ud,'') as DiagnosisName3
		,ISNULL(claim_procedure.modifier_1,'') AS Modifier1
		,ISNULL(claim_procedure.modifier_2,'') as Modifier2
		,ISNULL(claim_procedure.modifier_3,'') as Modifier3
		,ISNULL(drg.drg_ud,'') as txtDrgCode
		, CASE WHEN contract.par_contract = '0'
				THEN 'Out'
				ELSE 'In'
			END AS ParContract
		,ISNULL(claim_procedure.charges, 0)  as BilledAmount
		,ISNULL(claim_procedure.contract_amount, 0) as AllowedAmount
		,ISNULL(claim_procedure.net_amount, 0) + ISNULL(claim_procedure.withhold_amount, 0) as PaidAmount	--need to add withhold to conform to Facets Paid Amount (which includes withhold)
		,ISNULL(claim_procedure.withhold_amount, 0) as WithholdAmount
		,ISNULL(claim_procedure.deductible, 0) as DeductibleAmount
		,ISNULL(claim_procedure.copay_amount, 0) as CopayAmount
		,ISNULL(claim_procedure.coinsurance_amount, 0) as CoinsuranceAmount
		,ISNULL(claim_procedure.cob_deducted, 0) as COBAmount
		,ISNULL(claim_procedure.ineligible_amount, 0) as NonCoveredAmount
		,ISNULL(claim_procedure.ffs_equivalent_amount,0) as FeeForServiceEquivelant
		,isnull(vendor.npi,'') as vendor_npi
		,isnull(claim.invoice_number,'') as InvoiceNumber
		,case 
			when claim.claim_submitter_ud in 
				(
					'MB000736-ADV',
					'MB000736-ODS',
					'MB000741-ADV',
					'MB000741-ODS',
					'MB000741-WD'
				) -- these are the dental encounter only claims
				then claim.claim_submitter_ud
			when claim.carrier_ud LIKE '%CDC'--- this defines capitol dental claims
				then 'CD'
			else ''
		end as ClaimSource
	,isnull(claim.icn,'') as ICN
	,convert(int,null) as NewClaimLineNumber
	,convert(int,null) as NewAdjustedClaimLineNumber
	INTO HPXR_STAGE.stage.DCO_CLAIMS_PRELOAD
	FROM  
		PSCSExtract.DBO.claim claim
		LEFT JOIN PSCSExtract.DBO.claim_procedure claim_procedure
			ON claim_procedure.claim_id = claim.claim_id		
		LEFT JOIN PSCSExtract.DBO.claim_procedure_eob claim_procedure_eob
			on claim_procedure.claim_procedure_id = claim_procedure_eob.claim_procedure_id
			and claim_procedure_eob.eob_ud = '24'

		--capitated flag not populated on voids so look back to the original claim to get the capitated flag for voids
		left join PSCSExtract.DBO.claim_procedure_eob as claim_procedure_eob_adjusted
			on claim_procedure.adjusted_claim_procedure_id = claim_procedure_eob_adjusted.claim_procedure_id
			and claim_procedure_eob_adjusted.eob_ud = '24'

		LEFT JOIN PSCSExtract.DBO.provider
			on claim.rendering_provider_id = provider.provider_id
		LEFT JOIN PSCSExtract.DBO.referral referral
			ON claim.referral_id = referral.referral_id
		LEFT JOIN PSCSExtract.DBO.vendor vendor
			ON vendor.vendor_id = claim_procedure.vendor_id
		LEFT JOIN PSCSExtract.DBO.place_of_service place_of_service
			ON place_of_service.place_of_service_ud = claim_procedure.place_of_service_ud
		LEFT JOIN PSCSExtract.DBO.claim_procedure_status claim_procedure_status
			ON claim_procedure_status.CLAIM_PROCEDURE_STATUS_id = claim_procedure.CLAIM_PROCEDURE_STATUS_id
		LEFT JOIN PSCSExtract.DBO.claim_diagnosis claim_diagnosis1
			ON claim_procedure.claim_id = claim_diagnosis1.claim_id
			AND claim_procedure.diagnosis_1 = claim_diagnosis1.sequence
		LEFT JOIN PSCSExtract.DBO.claim_diagnosis claim_diagnosis2
			ON claim_procedure.claim_id = claim_diagnosis2.claim_id
			AND claim_procedure.diagnosis_2 = claim_diagnosis2.sequence
		LEFT JOIN PSCSExtract.DBO.claim_diagnosis claim_diagnosis3
			ON claim_procedure.claim_id = claim_diagnosis3.claim_id
			AND claim_procedure.diagnosis_3 = claim_diagnosis3.sequence
		LEFT JOIN PSCSExtract.DBO.drg drg
			ON claim.drg_id = drg.drg_id
		LEFT JOIN PSCSExtract.DBO.contract contract
			ON contract.contract_id = claim_procedure.contract_id
		left join PSCSExtract.dbo.eligibility eligibility
			on claim.eligibility_id = eligibility.eligibility_id					
		
	WHERE
		claim.claim_type_ud = 'D'	--Dental Claims
		and
		claim_procedure.from_service_date >= '1/1/2013'	--only pull claims in after 1/1/2013
		and
		claim_procedure.check_date is not null	--don't load null check dates (only should be getting and loading claims fully processed)
		and
		--load in twelve months of paid data
		--convert(datetime,ISNULL(CONVERT(VARCHAR(10),claim_procedure.check_date,101),'1/1/1900')) >= dateadd(mm,-12,getdate())
		--and
		claim.claim_submitter_file_ud <> '32DCF6F0-67AE-0132-1772-005056A85295'	--this is a duplicate claims file, exclude from loading into HPXR
		and
		claim.claim_id <> 7124115	--Dup of 7313427
		and
		--Pull in Dental DCO claims only (logic provided by Rebecca Preston at PHTech)
		(
			claim.claim_submitter_ud in 
				('MB000736-ADV',
				'MB000736-ODS',
				'MB000741-ADV',
				'MB000741-ODS',
				'MB000741-WD') -- these are the dental encounter only claims
			OR 
			claim.carrier_ud LIKE '%CDC'--- this defines capitol dental claims
		)
		and 
		(
			claim.modified_date >= @ModifiedDate
			or
			claim_procedure.modified_date >= @ModifiedDate
		)
	/* commenting out for the moment... not sure this is the best route to go for these claims)
	--this section will create reversal records for claims that are reversed but not all lines were included and then insert a line to reprocess that claim
	drop table if exists #reversals
	drop table if exists #ClaimsWithMissingReversals

	--get reversals
	select distinct
		claim.claim_number AS ClaimNumber
	INTO #reversals
	FROM  PSCSExtract.DBO.claim claim
		JOIN PSCSExtract.DBO.claim_procedure claim_procedure
			ON claim_procedure.claim_id = claim.claim_id	
	where 
		claim_procedure.claim_procedure_id in
		(
			select DCO_CLAIMS_PRELOAD.AdjustedClaimLineNumber
			from HPXR_STAGE.stage.DCO_CLAIMS_PRELOAD
			where AdjustedClaimLineNumber is not null
		)

	--get reversal details
	select distinct
		claim.claim_number AS ClaimNumber
		,claim_procedure.claim_procedure_id
		,claim_procedureRev.adjusted_claim_procedure_id
	INTO #ClaimsWithMissingReversals
	FROM  PSCSExtract.DBO.claim claim
		JOIN PSCSExtract.DBO.claim_procedure claim_procedure
			ON claim_procedure.claim_id = claim.claim_id	

		left join PSCSExtract.DBO.claim_procedure claim_procedureRev
			on claim_procedure.claim_procedure_id = claim_procedureRev.adjusted_claim_procedure_id

	where 
		claim.claim_number in (select * from #reversals)
		and 
		claim_procedure.claim_procedure_status_ud not in ('REFUND RECEIVED','REFUND REQUEST','VOIDED')

		
	--Insert missing reversal records
	INSERT INTO HPXR_STAGE.stage.DCO_CLAIMS_PRELOAD
	SELECT 
		claim.claim_number AS ClaimNumber
		,convert(int,'9' + convert(varchar(255),claim_procedure.claim_procedure_id)) as ClaimLineNumber
		,claim_procedure.claim_procedure_id as AdjustedClaimLineNumber
		,'VOIDED' as ClaimStatus
		,eligibility.eligibility_ud as MedicaidID
		,CAST(claim.eligibility_id as varchar) AS EligibilityID
		,case when claim_procedure_eob.eob_ud = '24' then 1 else 0 end as Capitated	--validated logic is still valid as of 6/16/2015		
		,CASE 
			WHEN claim_procedure.umbrella_ud = 'COIHS' 
				THEN claim_procedure.umbrella_ud 
			ELSE isnull(claim_procedure.carrier_ud,'')	
			END as GroupID
		,ISNULL(claim.rendering_provider_id,'') as ProviderID
		,provider.provider_ud
		,provider.last_name
		,provider.first_name
		,provider.middle_name
		,provider.name_prefix
		,provider.name_suffix
		,provider.gender
		,provider.dob
		,provider.npi
		,ISNULL(vendor.vendor_id,'') as VendorID
		,vendor.vendor_nm
		,vendor.tax_id
		,convert(datetime,ISNULL(CONVERT(VARCHAR(10),claim_procedure.check_date,101),'1/1/1900')) as PaidDate							
		,convert(datetime,ISNULL(CONVERT(VARCHAR(10),claim_procedure.from_service_date,101),'1/1/1900')) as ServiceFromDate
		,convert(datetime,ISNULL(CONVERT(VARCHAR(10),claim.received_date,101),'1/1/1900')) as ReceivedDate
		--,ISNULL(CONVERT(VARCHAR(10),claim_procedure.date_created,101),'1/1/1900') as sysDimCalendarIdCreate
		,convert(datetime,ISNULL(CONVERT(VARCHAR(10),claim_procedure.to_service_date,101),'1/1/1900')) as ServiceToDate
		,CASE 
			WHEN LEN(RTRIM(claim_procedure.revenuecode_ud)) = 3 
			THEN CONVERT(CHAR(1),0)+claim_procedure.revenuecode_ud 
			ELSE ISNULL(claim_procedure.revenuecode_ud ,'') 
			END as RevenueCode
				
		,CASE 
			WHEN claim_procedure.procedurecode_ud LIKE 'RV%'
			THEN ''
			ELSE ISNULL(claim_procedure.procedurecode_ud,'')
			END AS ServiceCode
				
		,ISNULL(convert(decimal(10,3),claim_procedure.units),0) as UnitCount
		,CASE
			WHEN claim.claim_type_ud = 'I' THEN 'U'	--UB
			WHEN claim.claim_type_ud = 'D' THEN 'D'	--Dental
			ELSE 'H' -- Default to HCFA/Professional
			END AS Form										
		,ISNULL(place_of_service.place_of_service_ud,'') as PlaceOfService
		,isnull(claim.diagnosis_code_system,'') as DiagVersion
		,ISNULL(claim_diagnosis1.diagnosiscode_ud,'') as DiagnosisName1
		,ISNULL(claim_diagnosis2.diagnosiscode_ud,'') as DiagnosisName2
		,ISNULL(claim_diagnosis3.diagnosiscode_ud,'') as DiagnosisName3
		,ISNULL(claim_procedure.modifier_1,'') AS Modifier1
		,ISNULL(claim_procedure.modifier_2,'') as Modifier2
		,ISNULL(claim_procedure.modifier_3,'') as Modifier3
		,ISNULL(drg.drg_ud,'') as txtDrgCode
		, CASE WHEN contract.par_contract = '0'
				THEN 'Out'
				ELSE 'In'
			END AS ParContract
		,ISNULL(claim_procedure.charges, 0)  as BilledAmount
		,ISNULL(claim_procedure.contract_amount, 0) as AllowedAmount
		,ISNULL(claim_procedure.net_amount, 0) + ISNULL(claim_procedure.withhold_amount, 0) as PaidAmount	--need to add withhold to conform to Facets Paid Amount (which includes withhold)
		,ISNULL(claim_procedure.withhold_amount, 0) as WithholdAmount
		,ISNULL(claim_procedure.deductible, 0) as DeductibleAmount
		,ISNULL(claim_procedure.copay_amount, 0) as CopayAmount
		,ISNULL(claim_procedure.coinsurance_amount, 0) as CoinsuranceAmount
		,ISNULL(claim_procedure.cob_deducted, 0) as COBAmount
		,ISNULL(claim_procedure.ineligible_amount, 0) as NonCoveredAmount
		,ISNULL(claim_procedure.ffs_equivalent_amount,0) as FeeForServiceEquivelant
		,isnull(vendor.npi,'') as vendor_npi
		,isnull(claim.invoice_number,'') as InvoiceNumber
		,case 
			when claim.claim_submitter_ud in 
				(
					'MB000736-ADV',
					'MB000736-ODS',
					'MB000741-ADV',
					'MB000741-ODS',
					'MB000741-WD'
				) -- these are the dental encounter only claims
				then claim.claim_submitter_ud
			when claim.carrier_ud LIKE '%CDC'--- this defines capitol dental claims
				then 'CD'
			else ''
		end as ClaimSource
	,isnull(claim.icn,'') as ICN
	,convert(int,null) as NewClaimLineNumber
	,convert(int,null) as NewAdjustedClaimLineNumber
	FROM  
		PSCSExtract.DBO.claim claim
		LEFT JOIN PSCSExtract.DBO.claim_procedure claim_procedure
			ON claim_procedure.claim_id = claim.claim_id	
		join #ClaimsWithMissingReversals rev
			on rev.ClaimNumber = claim.claim_number
			and claim_procedure.claim_procedure_id = rev.claim_procedure_id
			and rev.adjusted_claim_procedure_id is null
		LEFT JOIN PSCSExtract.DBO.claim_procedure_eob claim_procedure_eob
			on claim_procedure.claim_procedure_id = claim_procedure_eob.claim_procedure_id
			and claim_procedure_eob.eob_ud = '24'
		LEFT JOIN PSCSExtract.DBO.provider
			on claim.rendering_provider_id = provider.provider_id
		LEFT JOIN PSCSExtract.DBO.referral referral
			ON claim.referral_id = referral.referral_id
		LEFT JOIN PSCSExtract.DBO.vendor vendor
			ON vendor.vendor_id = claim_procedure.vendor_id
		LEFT JOIN PSCSExtract.DBO.place_of_service place_of_service
			ON place_of_service.place_of_service_ud = claim_procedure.place_of_service_ud
		LEFT JOIN PSCSExtract.DBO.claim_procedure_status claim_procedure_status
			ON claim_procedure_status.CLAIM_PROCEDURE_STATUS_id = claim_procedure.CLAIM_PROCEDURE_STATUS_id
		LEFT JOIN PSCSExtract.DBO.claim_diagnosis claim_diagnosis1
			ON claim_procedure.claim_id = claim_diagnosis1.claim_id
			AND claim_procedure.diagnosis_1 = claim_diagnosis1.sequence
		LEFT JOIN PSCSExtract.DBO.claim_diagnosis claim_diagnosis2
			ON claim_procedure.claim_id = claim_diagnosis2.claim_id
			AND claim_procedure.diagnosis_2 = claim_diagnosis2.sequence
		LEFT JOIN PSCSExtract.DBO.claim_diagnosis claim_diagnosis3
			ON claim_procedure.claim_id = claim_diagnosis3.claim_id
			AND claim_procedure.diagnosis_3 = claim_diagnosis3.sequence
		LEFT JOIN PSCSExtract.DBO.drg drg
			ON claim.drg_id = drg.drg_id
		LEFT JOIN PSCSExtract.DBO.contract contract
			ON contract.contract_id = claim_procedure.contract_id
		left join PSCSExtract.dbo.eligibility eligibility
			on claim.eligibility_id = eligibility.eligibility_id		


		drop table if exists #reversals
		drop table if exists #ClaimsWithMissingReversals

*/
	--this next section will update the ClaimLineNumber and AdjustedClaimLineNumber to match how we do this in Facets e.g. 1, 2, 3, 4... n
	drop table if exists #ClaimLineOrder

	select distinct
		ClaimNumber,ClaimLineNumber
	INTO #ClaimLineOrder
	from HPXR_STAGE.stage.DCO_CLAIMS_PRELOAD


	insert into #ClaimLineOrder
	select distinct
		claim.claim_number AS ClaimNumber
		,claim_procedure.claim_procedure_id as ClaimLineNumber
	FROM  PSCSExtract.DBO.claim claim
		JOIN PSCSExtract.DBO.claim_procedure claim_procedure
			ON claim_procedure.claim_id = claim.claim_id	
		left join #ClaimLineOrder cor
			on claim.claim_number = cor.ClaimNumber
			and claim_procedure.claim_procedure_id = cor.ClaimLineNumber
	where 
		cor.ClaimNumber is null	--not already in table
		and
		claim_procedure.claim_procedure_id in
		(
			select DCO_CLAIMS_PRELOAD.AdjustedClaimLineNumber
			from HPXR_STAGE.stage.DCO_CLAIMS_PRELOAD
			where AdjustedClaimLineNumber is not null
		)
	
		select 
			*
			,ROW_NUMBER() OVER(PARTITION BY ClaimNumber ORDER BY ClaimLineNumber) as NewClaimLineNumber
		INTO #NewClaimLineOrder
		from #ClaimLineOrder

		UPDATE HPXR_STAGE.stage.DCO_CLAIMS_PRELOAD
		set NewClaimLineNumber = ncl.NewClaimLineNumber
		from #NewClaimLineOrder ncl
		where DCO_CLAIMS_PRELOAD.ClaimLineNumber = ncl.ClaimLineNumber

		UPDATE HPXR_STAGE.stage.DCO_CLAIMS_PRELOAD
		set NewAdjustedClaimLineNumber = ncl.NewClaimLineNumber
			,NewClaimLineNumber = ncl.NewClaimLineNumber
		from #NewClaimLineOrder ncl
		where DCO_CLAIMS_PRELOAD.AdjustedClaimLineNumber = ncl.ClaimLineNumber
		and AdjustedClaimLineNumber <> ''
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
/************************************************************************************************/
	--return value (success or failure)
	IF @ErrorSave > 0
		BEGIN 
			RETURN 1		-- Error detected in procedure
		END
	ELSE
		BEGIN
			RETURN 0		-- No Error detected in procedure
		END
/************************************************************************************************/

GO


