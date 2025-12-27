USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_711Rx]    Script Date: 06/18/2012 13:22:41 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_711Rx]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_711Rx]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_711Rx]    Script Date: 06/18/2012 13:22:41 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/**********************************************************************************************************************/
--	Date of Change	Name			Description
--	2012-06-18		James Hanson	Initital creation of 711rx sproc
--	2012-08-02		James Hanson	Continue Developement and began testing on prod data
--	2013-06-21		James Hanson	Adding in new files txtUniqueRecordID and txtUniqueRecordIDBase 
--
/**********************************************************************************************************************/

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_711Rx] 
--execute [sp_INSERT_tblFactPharmacyClaimSTAGING_711Rx]
AS
BEGIN

	TRUNCATE TABLE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx

	--Load all data prior to 10/1/2011 (MA termed 9/30/2011 in Qnxt... data will be in HPXR, not CCHPReport from that point foward)
	INSERT INTO MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
	SELECT  DISTINCT

		rx_no AS [txtPrescriptionNumber]
		,ndc_no AS [sysDimRxNDCNumberId]
		,'' AS [sysDimRxPharmacyId]
		,ISNULL(cardholder_no,'') AS [sysDimMemberId]
		,ISNULL(cardholder_no,'') AS [sysDimMemberCoverageId]
		,ISNULL(group_no,'') AS [sysDimGroupId]
		,'' AS [sysDimProviderId]
		,[711Rx_dt] AS [sysDimCalendarIdBilling]
		,filled_dt AS [sysDimCalendarIdFilled]
		,drug_type_cd AS [sysDimRxDrugTypeId]
		,formulary_cd AS [sysDimRxFormularyFlagId]
		,daw_prod_select_cd AS [sysDimRxDAWProductSelectionId]
		,'00'  AS [sysDimRxBasisOfCostDeterminationId]	--default to not specified
		,compound_cd AS [sysDimRXCompoundId]
		,pharm_type_cd AS [sysDimRxPharmacyTypeId]
		,CASE 
			WHEN len(rtrim(billed_basis_cd)) = 1 and 
				 rtrim(billed_basis_cd) = '9'
			THEN '09'
			ELSE billed_basis_cd
		 END AS [sysDimRxBilledBasisId]
		,oth_covrg_cd AS [sysDimRXOtherCoverageId]
		,fed_drug_class_cd AS [sysDimRxFederalDrugClassId]
		,0 as [sysDimBooleanIdMedBDrug]	--Medicaid claims, default to N
		,0 AS [sysdimBooleanIdMedBClaim]	--Medicaid claims, default to N
		,0 AS [sysDimBooleanIdMedicareDCoveredDrug]	--Medicaid claims, default to N
		,claim_paid_rev_cd AS [sysDimRXClaimTypeId]

	
		,'' as sysdimRxFormularyStatusId	--not able to determine
		,'711' AS [sysDimSourceId]
		,drug_strength_txt AS [txtDrugStrength]
		,therapy_class_cd AS [txtTherapeuticClassAHFS]
		,person_cd AS [txtPersonCode]
		,prescrbr_no AS [txtPrescriberId]
		,npi_prescrbr_no AS [txtPrescriberNPI]
		,npi_pharm_no as [txtPharmacyNPI]
		,bene_cd as [txtBenefitCode]
		,retro_lics_cd as [txtRetroLICSCode]
		,new_refill_cd AS txtNewRefillCode
		,metric_qty as [numMetricQuantity]
		--added case statement 11/10/2009 ajs 
		,CASE days_supply_cnt 
				WHEN 'P20' THEN 0
				ELSE days_supply_cnt
			end as [numDaysSupply]
		,ingred_cost_amt as [numIngredientCost]
		,dispense_fee_amt as [numDispensingFee]
		,copay_amt as [numPatientPayAmount]
		,billed_amt as [numBilledAmount]
		,admin_fee_amt as [numAdminFee]
		,sales_tax_amt as [numSalesTax]
		,full_awp_amt as [numFullAWP]
		,ucr_amt as [numUsualandCustomaryCharge]
		,esi_ancillary_amt as [num711RxAncillaryAmount]
		,claim_submit_amt as [numAmountClaimed]
		,disallow_amt as [numAmountDissalowed]
		,retro_lics_amt as [numRetroLICSAmount]
		,lics_amt as [numLICSSubsidyAmount]
		,rtrim(Rx_No)+'_'+convert(varchar,filled_dt)+'_'+rtrim(convert(varchar,ndc_no))+'_'+convert(varchar,[711Rx_dt])+'_'+convert(varchar,claim_paid_Rev_cd)  as txtUniqueRecordID
		,rtrim(Rx_No)+'_'+convert(varchar,filled_dt)+'_'+rtrim(convert(varchar,ndc_no))  as txtUniqueRecordIDBase

	FROM 
		[711Rx_INPUT].DBO.[711Rx_claim_hist] rx
		LEFT OUTER JOIN CCHPREPORT.dbo.vsdimRxSpecialtyDrug specialtydrug
			ON rx.ndc_no COLLATE SQL_Latin1_General_CP1_CI_AS = specialtydrug.ndc11number



		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx
		SET [sysDimCalendarIdBilling] = NULL
		WHERE isnumeric([sysDimCalendarIdBilling]) = 0

		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx 
		SET [sysDimCalendarIdFilled] = NULL
		WHERE isnumeric([sysDimCalendarIdFilled]) = 0

		--update group number to COIHS
		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx 
		SET sysDimGroupID = 'COIHS'

		
		--Update Pharmacy Number (match to ESI's data)
		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx 
		set [sysDimRxPharmacyId] = ph.txtPharmacyNumber
		from CCHPReport.dbo.tblDimRxPharmacy ph
		where ph.txtNPI = tblFactPharmacyClaimSTAGING_711rx.txtPharmacyNPI
			
			
		--Update Provider (on NPI)... use PHTEch first
		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx 
		set sysDimProviderID = prv.txtProviderCode
		from CCHPReport.dbo.tblDimProvider prv
		where prv.txtNPI = tblFactPharmacyClaimSTAGING_711rx.txtPrescriberNPI
		and prv.txtDimSourceCode = 'PHT'
		
		--Update Provider (on NPI)... use PHTEch first
		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx 
		set sysDimProviderID = prv.txtProviderCode
		from CCHPReport.dbo.tblDimProvider prv
		where prv.txtNPI = tblFactPharmacyClaimSTAGING_711rx.txtPrescriberNPI
		and prv.txtDimSourceCode = 'QNX'
		and tblFactPharmacyClaimSTAGING_711rx.sysDimProviderID = ''
		
		
		--update Member ID
		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx 
		SET [sysdimmemberid] = mc.[membernumber]
		FROM vsdimmembercoverage mc
		WHERE [sysdimmemberid] = mc.membercardnumber
		
		--pull in carrier link to ID MH and CD plans
		select distinct benefitplan_ud, carrier_ud
		into #carrier_benefitplan
		from PHTECHFULL.dbo.benefitplan bp	
			join PHTECHFULL.dbo.carrier c
				on bp.carrier_id = c.carrier_id
						
		--update member coverage, look for MH first
		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx
		SET [sysdimmembercoverageid] = mc.[coveragenumber]
		FROM vsdimmembercoverage mc
		WHERE [sysdimmembercoverageid] = mc.membercardnumber
			and sysdimgroupid = mc.groupnumber
			and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
			--find CD first
			and mc.BenefitPlanCode in
			(
				select benefitplan_ud
				from #carrier_benefitplan
				where carrier_ud in
				(
					
					'COIHS_MHO_DJC'
				)
			)
		
		--update member coverage, look for CD second
		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx
		SET [sysdimmembercoverageid] = mc.[coveragenumber]
		FROM vsdimmembercoverage mc
		WHERE [sysdimmembercoverageid] = mc.membercardnumber
			and sysdimgroupid = mc.groupnumber
			and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
			--find CD first
			and mc.BenefitPlanCode in
			(
				select benefitplan_ud
				from #carrier_benefitplan
				where carrier_ud in
				(
					'COIHS_CD_DJC'
					
				)
			)
			--not yet populated
			and [sysdimmembercoverageid] not in (select CoverageNumber from vsdimmembercoverage)
			
		--update member coverage, look for Phys Coverage third
		UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711rx
		SET [sysdimmembercoverageid] = mc.[coveragenumber]
		FROM vsdimmembercoverage mc
		WHERE [sysdimmembercoverageid] = mc.membercardnumber
			and sysdimgroupid = mc.groupnumber
			and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
			--find CD first
			and mc.BenefitPlanCode not in
			(
				select benefitplan_ud
				from #carrier_benefitplan
				where carrier_ud in
				(
					'COIHS_CD_DJC'
					,'COIHS_MHO_DJC'
				)
			)
			--not yet populated
			and [sysdimmembercoverageid] not in (select CoverageNumber from vsdimmembercoverage)
			
			
			
		drop table #carrier_benefitplan
	
	
END




















GO


