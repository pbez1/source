USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spUTDuplicateDentalDCOClaims]    Script Date: 8/4/2016 3:48:58 PM ******/
DROP PROCEDURE [dbo].[spUTDuplicateDentalDCOClaims]
GO

/****** Object:  StoredProcedure [dbo].[spUTDuplicateDentalDCOClaims]    Script Date: 8/4/2016 3:48:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 2016-08-04
-- Description:	Finds "duplicate" Dental DCO records in HPXR. These are claims that are exactly the same but have different IDs.
--				This can occur when the same file is loaded twice into PSCSExtract (PHTech managed)
-- Change Log
-- Date			User			Description of Change
-- 2016-08-07	James Hanson	Created Sproc
-- 2018-02-01	James Hanson	Added in a where clause to exclude claims we have found to be dups and are forcing to be excluded from loading into CLAIM_FACT (if we don't add to here the UT will still find the other claim)
-- =============================================
/*testing
	exec dbo.spUTDuplicateDentalDCOClaims
	
*/
CREATE PROCEDURE [dbo].[spUTDuplicateDentalDCOClaims]
as BEGIN

select count(*)
from HPXR.dbo.CLAIM_FACT
where CLAIM_ID COLLATE SQL_Latin1_General_CP1_CI_AS in
(
	select c.claim_number
	from PSCSExtract.dbo.claim c
	join 
	(
		SELECT
			  max(claim.claim_id) as MaxClaimID
			  ,min(claim.claim_id) as MinClaimID
			  ,min(claim.claim_submitter_file_ud) as MinSubmitterFileUD
			  ,max(claim.claim_submitter_file_ud) as MaxSubmitterFileUD
			  ,min(claim.claim_submitter_file_nm) as MinSubmitterFileName
			  ,max(claim.claim_submitter_file_nm) as MaxSubmitterFileName
			  ,claim.client_ud as c_client_ud
			  ,claim.client_nm as c_client_nm
			  ,claim.umbrella_ud  as c_umbrella_ud 
			  ,claim.umbrella_nm as c_umbrella_nm
			  ,claim.carrier_ud as c_carrier_ud
			  ,claim.carrier_nm as c_carrier_nm
			  ,claim.benefitplan_id as c_benefitplan_id
			  ,claim.benefitplan_ud as c_benefitplan_ud
			  ,claim.benefitplan_nm as c_benefitplan_nm
			  ,claim.eligibility_id as c_eligibility_id
			  ,claim.eligibility_ud as c_eligibility_ud
			  ,claim.claim_type_id as c_claim_type_id
			  ,claim.claim_type_ud as c_claim_type_ud
			  ,claim.claim_type_nm as c_claim_type_nm
			  ,claim.received_date as c_received_date
			  ,claim.invoice_number as c_invoice_number
			  ,claim.attending_provider_id as c_attending_provider_id
			  ,claim.rendering_provider_id as c_rendering_provider_id
			  ,claim.drg_id as c_drg_id
			  ,claim.drg_ud as c_drg_ud
			  ,claim.drg_nm as c_drg_nm
			  ,claim.drg_wgt as c_drg_wgt
			  ,claim.mdc_id as c_mdc_id
			  ,claim.drg_ms as c_drg_ms
			  ,claim.drg_year as c_drg_year
			  ,claim.first_from_service_date as c_first_from_service_date
			  ,claim.last_to_service_date as c_last_to_service_date
			  ,claim.member_age as c_member_age
			  ,claim.referral_id as c_referral_id
			  ,claim.original_claim_id as c_original_claim_id
			  ,claim.claim_process_type as c_claim_process_type
			  ,claim.diagnosis_code_system as c_diagnosis_code_system
			  ,claim.claim_submitter_file_nm as c_claim_submitter_file_nm
			  ,claim.claim_submitter_ud as c_claim_submitter_ud
			  ,claim.claim_submitter_nm as c_claim_submitter_nm
			  ,claim.claim_loc_nm as c_claim_loc_nm
			  ,claim.claim_address1 as c_claim_address1
			  ,claim.claim_address2 as c_claim_address2
			  ,claim.claim_city as c_claim_city
			  ,claim.claim_state as c_claim_state
			  ,claim.claim_zipcode as c_claim_zipcode
			  ,claim_procedure.client_ud as cp_client_ud
			  ,claim_procedure.client_nm
			  ,claim_procedure.umbrella_ud
			  ,claim_procedure.umbrella_nm
			  ,claim_procedure.carrier_ud
			  ,claim_procedure.carrier_nm
			  ,claim_procedure.benefitplan_id
			  ,claim_procedure.benefitplan_ud
			  ,claim_procedure.benefitplan_nm
			  ,claim_procedure.eligibility_id
			  ,claim_procedure.from_service_date
			  ,claim_procedure.to_service_date
			  ,claim_procedure.place_of_service_ud
			  ,claim_procedure.claim_procedure_status_id
			  ,claim_procedure.claim_procedure_status_ud
			  ,claim_procedure.claim_procedure_status_nm
			  ,claim_procedure.status_type
			  ,claim_procedure.procedurecode_ud
			  ,claim_procedure.revenuecode_ud
			  ,claim_procedure.charges
			  ,claim_procedure.units
			  ,claim_procedure.cob
			  ,claim_procedure.vendor_id
			  ,claim_procedure.contract_id
			  ,claim_procedure.net_amount
			  ,claim_procedure.withhold_amount
			  ,claim_procedure.amount_paid
			  ,claim_procedure.amount_withheld
			  ,claim_procedure.check_number
			  ,claim_procedure.check_date
			  ,claim_procedure.write_off
			  ,claim_procedure.cob_added
			  ,claim_procedure.cob_deducted
			  ,claim_procedure.copay_amount
			  ,claim_procedure.coinsurance_amount
			  ,claim_procedure.ffs_equivalent_amount
			  ,claim_procedure.deductible
			  ,claim_procedure.fee_schedule_id
			  ,claim_procedure.fee_schedule_modifier_id
			  ,claim_procedure.contract_amount
			  ,claim_procedure.ffs_eq_contract_id
			  ,claim_procedure.unique_visit
			  ,claim_procedure.rvus
			  ,claim_procedure.management_fee
			  ,claim_procedure.carrier_vendor_id
			  ,claim_procedure.adjusted_claim_procedure_id
			  ,claim_procedure.ap_accounting_run_id
			  ,claim_procedure.approve_for_accounting_date
			  ,claim_procedure.adjudication_date
			  ,claim_procedure.ineligible_amount
			  ,claim_procedure.date_imported
			  ,claim_procedure.line_item_control_number
			  ,claim_procedure.add_patient_resp
			  ,claim_procedure.patient_responsibility
			  ,claim_procedure.break_amount
			  ,claim_procedure.denied_amount
			  ,claim_procedure.interest_amount
			  ,claim_procedure.tooth_number
			  ,claim_procedure.taxonomy_code
			  ,claim_procedure.diagnosis_1
			  ,claim_procedure.diagnosis_2
			  ,claim_procedure.diagnosis_3
			  ,claim_procedure.diagnosis_4
			  ,claim_procedure.modifier_1
			  ,claim_procedure.modifier_2
			  ,claim_procedure.modifier_3
			  ,claim_procedure.modifier_4
			  ,claim_procedure.ndc_ud
			  ,claim_procedure.ndc_unit
			  ,claim_procedure.ndc_quantity
			  ,claim_procedure.primary_withhold
			  ,claim_procedure.pricing_fee_schedule_id
			  ,claim_procedure.provider_contract_selector_id
			  ,claim_procedure.hipps_code
			  ,count(*) as ClmCnt
		  FROM PSCSExtract.dbo.claim
			join PSCSExtract.dbo.claim_procedure
				on claim.claim_id = claim_procedure.claim_id
		where 
			--claims found to be dups of another... we are restricing these claims from loading so no need to check for them in this UT (otherwise the other one would show up)
			claim.claim_id not in (7124115)	--Dup of 7313427
		group by
			claim.client_ud
			  ,claim.client_nm
			  ,claim.umbrella_ud
			  ,claim.umbrella_nm
			  ,claim.carrier_ud
			  ,claim.carrier_nm
			  ,claim.benefitplan_id
			  ,claim.benefitplan_ud
			  ,claim.benefitplan_nm
			  ,claim.eligibility_id
			  ,claim.eligibility_ud
			  ,claim.claim_type_id
			  ,claim.claim_type_ud
			  ,claim.claim_type_nm
			  ,claim.received_date
			  ,claim.invoice_number
			  ,claim.attending_provider_id
			  ,claim.rendering_provider_id
			  ,claim.drg_id
			  ,claim.drg_ud
			  ,claim.drg_nm
			  ,claim.drg_wgt
			  ,claim.mdc_id
			  ,claim.drg_ms
			  ,claim.drg_year
			  ,claim.first_from_service_date
			  ,claim.last_to_service_date
			  ,claim.member_age
			  ,claim.referral_id
			  ,claim.original_claim_id
			  ,claim.claim_process_type
			  ,claim.diagnosis_code_system
			  ,claim.claim_submitter_file_nm
			  ,claim.claim_submitter_ud
			  ,claim.claim_submitter_nm
			  ,claim.claim_loc_nm
			  ,claim.claim_address1
			  ,claim.claim_address2
			  ,claim.claim_city
			  ,claim.claim_state
			  ,claim.claim_zipcode
			  ,claim_procedure.client_ud
			  ,claim_procedure.client_nm
			  ,claim_procedure.umbrella_ud
			  ,claim_procedure.umbrella_nm
			  ,claim_procedure.carrier_ud
			  ,claim_procedure.carrier_nm
			  ,claim_procedure.benefitplan_id
			  ,claim_procedure.benefitplan_ud
			  ,claim_procedure.benefitplan_nm
			  ,claim_procedure.eligibility_id
			  ,claim_procedure.from_service_date
			  ,claim_procedure.to_service_date
			  ,claim_procedure.place_of_service_ud
			  ,claim_procedure.claim_procedure_status_id
			  ,claim_procedure.claim_procedure_status_ud
			  ,claim_procedure.claim_procedure_status_nm
			  ,claim_procedure.status_type
			  ,claim_procedure.procedurecode_ud
			  ,claim_procedure.revenuecode_ud
			  ,claim_procedure.charges
			  ,claim_procedure.units
			  ,claim_procedure.cob
			  ,claim_procedure.vendor_id
			  ,claim_procedure.contract_id
			  ,claim_procedure.net_amount
			  ,claim_procedure.withhold_amount
			  ,claim_procedure.amount_paid
			  ,claim_procedure.amount_withheld
			  ,claim_procedure.check_number
			  ,claim_procedure.check_date
			  ,claim_procedure.write_off
			  ,claim_procedure.cob_added
			  ,claim_procedure.cob_deducted
			  ,claim_procedure.copay_amount
			  ,claim_procedure.coinsurance_amount
			  ,claim_procedure.ffs_equivalent_amount
			  ,claim_procedure.deductible
			  ,claim_procedure.fee_schedule_id
			  ,claim_procedure.fee_schedule_modifier_id
			  ,claim_procedure.contract_amount
			  ,claim_procedure.ffs_eq_contract_id
			  ,claim_procedure.unique_visit
			  ,claim_procedure.rvus
			  ,claim_procedure.management_fee
			  ,claim_procedure.carrier_vendor_id
			  ,claim_procedure.adjusted_claim_procedure_id
			  ,claim_procedure.ap_accounting_run_id
			  ,claim_procedure.approve_for_accounting_date
			  ,claim_procedure.adjudication_date
			  ,claim_procedure.ineligible_amount
			  ,claim_procedure.date_imported
			  ,claim_procedure.line_item_control_number
			  ,claim_procedure.add_patient_resp
			  ,claim_procedure.patient_responsibility
			  ,claim_procedure.break_amount
			  ,claim_procedure.denied_amount
			  ,claim_procedure.interest_amount
			  ,claim_procedure.tooth_number
			  ,claim_procedure.taxonomy_code
			  ,claim_procedure.diagnosis_1
			  ,claim_procedure.diagnosis_2
			  ,claim_procedure.diagnosis_3
			  ,claim_procedure.diagnosis_4
			  ,claim_procedure.modifier_1
			  ,claim_procedure.modifier_2
			  ,claim_procedure.modifier_3
			  ,claim_procedure.modifier_4
			  ,claim_procedure.ndc_ud
			  ,claim_procedure.ndc_unit
			  ,claim_procedure.ndc_quantity
			  ,claim_procedure.primary_withhold
			  ,claim_procedure.pricing_fee_schedule_id
			  ,claim_procedure.provider_contract_selector_id
			  ,claim_procedure.hipps_code
		having 
			count(*) > 1
			and 
			min(claim.claim_submitter_file_ud) <> max(claim.claim_submitter_file_ud)
		) dupclaims
	on c.claim_id = dupclaims.MaxClaimID
)	

END
GO
