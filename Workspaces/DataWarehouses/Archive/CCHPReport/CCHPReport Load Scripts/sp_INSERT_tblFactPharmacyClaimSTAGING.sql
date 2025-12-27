USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING]    Script Date: 12/05/2011 08:40:47 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING]    Script Date: 12/05/2011 08:40:47 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
/**********************************************************************************************************************/
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--	2013-06-20		James Hanson	Adding in txtUniqueRecordID and txtUniqueRecordIDBase
--
/**********************************************************************************************************************/
--exec [sp_INSERT_tblFactPharmacyClaimSTAGING]
CREATE PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING] 

AS


			DECLARE @maxESIdate datetime
			SELECT @maxESIdate = (SELECT max(CAST(CONVERT(VARCHAR(10),esi_billing_dt,101) AS DATETIME)) from ESI_INPUT.DBO.esi_billing_claim_hist)


			IF @maxESIdate <= (SELECT max(cast([sysDimCalendarIdBilling] as datetime)) FROM MEPHITIC.DBO.tblFactPharmacyClaimSTAGING)

				BEGIN 
					PRINT 'No New ESI Claims to Load Today'
				END
				
				ELSE
				
				BEGIN
					PRINT 'New Claims from ESI!, begin processing'




					TRUNCATE TABLE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING

					--Load all data prior to 10/1/2011 (MA termed 9/30/2011 in Qnxt... data will be in HPXR, not CCHPReport from that point foward)
					INSERT INTO MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
					SELECT  DISTINCT

						rx_no AS [txtPrescriptionNumber]
						,ndc_no AS [sysDimRxNDCNumberId]
						,pharm_no AS [sysDimRxPharmacyId]
						,ISNULL(cardholder_no,'') AS [sysDimMemberId]
						,ISNULL(cardholder_no,'') AS [sysDimMemberCoverageId]
						,ISNULL(group_no,'') AS [sysDimGroupId]
						,'' AS [sysDimProviderId]
						,esi_billing_dt AS [sysDimCalendarIdBilling]
						,filled_dt AS [sysDimCalendarIdFilled]
						,drug_type_cd AS [sysDimRxDrugTypeId]
						,formulary_cd AS [sysDimRxFormularyFlagId]
						,daw_prod_select_cd AS [sysDimRxDAWProductSelectionId]
						,CASE 
							WHEN len(rtrim(cost_basis_cd)) = 1 and
								  rtrim(cost_basis_cd) = '9'
							then '09'
							else cost_basis_cd
						 end  AS [sysDimRxBasisOfCostDeterminationId]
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
						,CASE partb_drug_cd 
							WHEN 'N' THEN 0
							WHEN 'Y' THEN 1
							ELSE -1
						 END AS [sysDimBooleanIdMedBDrug]
						,CASE partb_claim_cd 
							WHEN 'N' THEN 0
							WHEN 'Y' THEN 1
							ELSE -1
						 END  AS [sysdimBooleanIdMedBClaim]

						,CASE partd_covered_drug_cd 
							WHEN 'N' THEN 0
							WHEN 'Y' THEN 1
							ELSE -1
						 END  AS [sysDimBooleanIdMedicareDCoveredDrug]
						,claim_paid_rev_cd AS [sysDimRXClaimTypeId]

					--  QA then use this instead of below  ADD BACK IN JOIN BELOW!
						,  CASE 
								WHEN specialtydrug.ndc11number IS NOT NULL
									then '4'
								ELSE
									CASE
										WHEN formulary_cd = 'n'
										then '3'
										ELSE
											CASE 
												WHEN drug_type_cd IN ('1','2')
												THEN '2'
												WHEN drug_type_cd = '3'
												THEN '1'
												ELSE ''
											END
									END
							END 					
							 as sysdimRxFormularyStatusId
					----	Replace By Above 
					--	,  CASE WHEN formulary_cd = 'n'
					--			then '3'
					--			ELSE
					--				CASE 
					--					WHEN drug_type_cd IN ('1','2')
					--					THEN '2'
					--					WHEN drug_type_cd = '3'
					--					THEN '1'
					--					ELSE ''
					--				END
					--		END					
					--		 as sysdimRxFormularyStatusId
						,'ESI' AS [sysDimSourceId]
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
						,esi_ancillary_amt as [numESIAncillaryAmount]
						,claim_submit_amt as [numAmountClaimed]
						,disallow_amt as [numAmountDissalowed]
						,retro_lics_amt as [numRetroLICSAmount]
						,lics_amt as [numLICSSubsidyAmount]
						,esi_adjct_ref_no+'_'+convert(varchar,adjct_dt)+'_'+convert(varchar,claim_paid_rev_cd)+'_'+convert(varchar,rx_no) as txtUniqueRecordID
						,esi_adjct_ref_no+'_'+convert(varchar,rx_no) as txtUniqueRecordIDBase
					FROM 
						ESI_INPUT.DBO.esi_billing_claim_hist esi
						LEFT OUTER JOIN CCHPREPORT.dbo.vsdimRxSpecialtyDrug specialtydrug
							ON ESI.ndc_no COLLATE SQL_Latin1_General_CP1_CI_AS = specialtydrug.ndc11number

					WHERE
						esi_billing_dt <= 20110930	--2011-11-07 (jrh): all billing dates prior to 10/1/2011
						

				--Load all non MA data after 9/30/2011 (MA termed 9/30/2011 in Qnxt... data will be in HPXR, not CCHPReport from that point foward)
					INSERT INTO MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
					SELECT  DISTINCT

						rx_no AS [txtPrescriptionNumber]
						,ndc_no AS [sysDimRxNDCNumberId]
						,pharm_no AS [sysDimRxPharmacyId]
						,ISNULL(cardholder_no,'') AS [sysDimMemberId]
						,ISNULL(cardholder_no,'') AS [sysDimMemberCoverageId]
						,ISNULL(group_no,'') AS [sysDimGroupId]
						,'' AS [sysDimProviderId]
						,esi_billing_dt AS [sysDimCalendarIdBilling]
						,filled_dt AS [sysDimCalendarIdFilled]
						,drug_type_cd AS [sysDimRxDrugTypeId]
						,formulary_cd AS [sysDimRxFormularyFlagId]
						,daw_prod_select_cd AS [sysDimRxDAWProductSelectionId]
						,CASE 
							WHEN len(rtrim(cost_basis_cd)) = 1 and
								  rtrim(cost_basis_cd) = '9'
							then '09'
							else cost_basis_cd
						 end  AS [sysDimRxBasisOfCostDeterminationId]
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
						,CASE partb_drug_cd 
							WHEN 'N' THEN 0
							WHEN 'Y' THEN 1
							ELSE -1
						 END AS [sysDimBooleanIdMedBDrug]
						,CASE partb_claim_cd 
							WHEN 'N' THEN 0
							WHEN 'Y' THEN 1
							ELSE -1
						 END  AS [sysdimBooleanIdMedBClaim]

						,CASE partd_covered_drug_cd 
							WHEN 'N' THEN 0
							WHEN 'Y' THEN 1
							ELSE -1
						 END  AS [sysDimBooleanIdMedicareDCoveredDrug]
						,claim_paid_rev_cd AS [sysDimRXClaimTypeId]

					--  QA then use this instead of below  ADD BACK IN JOIN BELOW!
						,  CASE 
								WHEN specialtydrug.ndc11number IS NOT NULL
									then '4'
								ELSE
									CASE
										WHEN formulary_cd = 'n'
										then '3'
										ELSE
											CASE 
												WHEN drug_type_cd IN ('1','2')
												THEN '2'
												WHEN drug_type_cd = '3'
												THEN '1'
												ELSE ''
											END
									END
							END 					
							 as sysdimRxFormularyStatusId
					----	Replace By Above 
					--	,  CASE WHEN formulary_cd = 'n'
					--			then '3'
					--			ELSE
					--				CASE 
					--					WHEN drug_type_cd IN ('1','2')
					--					THEN '2'
					--					WHEN drug_type_cd = '3'
					--					THEN '1'
					--					ELSE ''
					--				END
					--		END					
					--		 as sysdimRxFormularyStatusId
						,'ESI' AS [sysDimSourceId]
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
						,esi_ancillary_amt as [numESIAncillaryAmount]
						,claim_submit_amt as [numAmountClaimed]
						,disallow_amt as [numAmountDissalowed]
						,retro_lics_amt as [numRetroLICSAmount]
						,lics_amt as [numLICSSubsidyAmount]
						,esi_adjct_ref_no+'_'+convert(varchar,adjct_dt)+'_'+convert(varchar,claim_paid_rev_cd)+'_'+convert(varchar,rx_no) as txtUniqueRecordID
						,esi_adjct_ref_no+'_'+convert(varchar,rx_no) as txtUniqueRecordIDBase
					FROM 
						ESI_INPUT.DBO.esi_billing_claim_hist esi
						LEFT OUTER JOIN CCHPREPORT.dbo.vsdimRxSpecialtyDrug specialtydrug
							ON ESI.ndc_no COLLATE SQL_Latin1_General_CP1_CI_AS = specialtydrug.ndc11number

					WHERE
						esi_billing_dt > 20110930	 --billing dates after 9/30/2011
						and
						plan_type_cd not IN ('0000000025','0000000024','0000000035','0000000034','0000000029')	--2011-11-07 (jrh): don't load medicare data
						
					/*  Added 11/10/2009 by AJS due to bad trizetto/adaptis data for ESI claims coming through, blowing up the fact table load  */

						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [sysDimCalendarIdBilling] = NULL
						WHERE isnumeric([sysDimCalendarIdBilling]) = 0

						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [sysDimCalendarIdFilled] = NULL
						WHERE isnumeric([sysDimCalendarIdFilled]) = 0

					
					--2011-11-07 (jrh): removed as this has been updated at source
					/*
					/* 2011-04-07 (jrh) - added to update rx number's on a few claims that were incorrect (per Josh Bishop in HD 61401) */
										
						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [txtPrescriptionNumber] = '006469336'
						WHERE
							[txtPrescriptionNumber] = '000006469'
							and [sysDimRxNDCNumberId] = '68382012205'
							and [sysDimCalendarIdFilled] = 20100821
							
						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [txtPrescriptionNumber] = '006469335'
						WHERE
							[txtPrescriptionNumber] = '000006469'
							and [sysDimRxNDCNumberId] = '00004003822'
							and [sysDimCalendarIdFilled] = 20100715
					
						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [txtPrescriptionNumber] = '006471845'
						WHERE
							[txtPrescriptionNumber] = '000006471'
							and [sysDimRxNDCNumberId] = '00781107810'
							and [sysDimCalendarIdFilled] = 20100727
							
						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [txtPrescriptionNumber] = '006471845'
						WHERE
							[txtPrescriptionNumber] = '000006471'
							and [sysDimRxNDCNumberId] = '00781107810'
							and [sysDimCalendarIdFilled] = 20100821
						
						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [txtPrescriptionNumber] = '006473473'
						WHERE
							[txtPrescriptionNumber] = '000006473'
							and [sysDimRxNDCNumberId] = '53746027105'
							and [sysDimCalendarIdFilled] = 20100807

						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [txtPrescriptionNumber] = '006475150'
						WHERE
							[txtPrescriptionNumber] = '000006475'
							and [sysDimRxNDCNumberId] = '51991045757'
							and [sysDimCalendarIdFilled] = 20100907
		
						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [txtPrescriptionNumber] = '006485569'
						WHERE
							[txtPrescriptionNumber] = '000006485'
							and [sysDimRxNDCNumberId] = '00004003822'
							and [sysDimCalendarIdFilled] = 20100907

						UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING 
						SET [txtPrescriptionNumber] = '006192030'
						WHERE
							[txtPrescriptionNumber] = '000006192'
							and [sysDimRxNDCNumberId] = '00004003822'
							and [sysDimCalendarIdFilled] = 20100814
							
					*/		
				END

--WHERE filled_dt < 20060101
--WHERE filled_dt >= 20060101


----1729202
--/*Beginning Group Number Conversion*/
--						
--			--convert medicare oregon group numbers
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysDimGroupId] = 'ELG1006191'
--			WHERE [sysDimGroupId] LIKE '38%'
--				AND LEN([sysDimGroupId]) < 17
--
--
--			--convert medicare montana group numbers
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysDimGroupId] = 'ELG1009554'
--			WHERE [sysDimGroupId] LIKE '27%'
--				AND LEN([sysDimGroupId]) < 17
--
--			--convert qnxt esi groups back to groups
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysDimGroupId] = op.eligibleorgid
--			FROM 
--				(
--					SELECT DISTINCT 
--						REPLACE(orgpolicyid,'C','') as orgpolicy
--						, eligibleorgid
--					FROM PLANDATA_CLR.DBO.orgpolicy
--				) op
--			WHERE [sysDimGroupId] LIKE '%bpl%'
--				AND LEN([sysDimGroupId]) > 15
--				AND orgpolicy collate SQL_Latin1_General_Pref_CP1_CI_AS = left([sysDimGroupId],8)
--
--
--			--2nd tier match to convert qnxt esi groups back to groups
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysDimGroupId] = op.eligibleorgid
--			FROM 
--				(
--					SELECT DISTINCT 
--						planid as planid
--						, eligibleorgid
--					FROM PLANDATA_CLR.DBO.enrollkeys
--				) op
--			WHERE [sysDimGroupId] LIKE '%bpl%'
--				AND LEN([sysDimGroupId]) > 15
--				AND planid collate SQL_Latin1_General_Pref_CP1_CI_AS = substring(sysdimgroupid,9,9)
--
--			--convert qnxt memid to groups
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysDimGroupId] = ek.eligibleorgid
--			FROM PLANDATA_CLR.DBO.ENROLLKEYS ek
--			WHERE [sysDimGroupId] LIKE 'mbr1%'
--				AND ek.memid collate SQL_Latin1_General_Pref_CP1_CI_AS = [sysDimGroupId]
--
--
--			--convert qnxt carriermemid to groups
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysDimGroupId] = ek.eligibleorgid
--			FROM PLANDATA_CLR.DBO.ENROLLKEYS ek
--			WHERE [sysDimGroupId] LIKE 'hp1%'
--				AND ek.carriermemid collate SQL_Latin1_General_Pref_CP1_CI_AS = [sysDimGroupId]
--
--
--			--convert coihs groups to COIHS parent group
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysDimGroupId] = 'COIHS'
--			WHERE [sysDimGroupId] LIKE 'h2%'
--
--
--			--Standardize ALL GroupNumbers
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysDimGroupId] = X.TARGETGROUPNUMBER
--			FROM mephitic.dbo.tblCrossGroupNumber X
--			WHERE [sysDimGroupId] = X.SOURCEGROUPNUMBER
--
--
----			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
----			SET [sysDimGroupId] = g.[groupnumber]
----			FROM vsdimgroup g
----			WHERE [sysDimGroupId] = g.[groupnumber]
--
--/*End Group Number Conversion*/
--
--
--/*Beginning Member Number Conversion*/
----1720159 out of 1729202 matched 
--
--
--			--Update QVI member numbers in esi data back to what they truly are
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmemberid] = LEFT(LTRIM(RTRIM([sysdimmemberid])), 11) + RIGHT(LTRIM(RTRIM([sysdimmemberid])), 1) 
--			WHERE LEN(LTRIM(RTRIM([sysdimmemberid]))) = 13  
--				AND SUBSTRING(LTRIM(RTRIM([sysdimmemberid])),12,1) = '0'
--				and [sysdimmemberid] like 'c%'
--
--			--convert member numbers to standard membernumbers
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmemberid] = mc.[membernumber]
--			FROM vsdimmembercoverage mc
--			WHERE [sysdimmemberid] = mc.membercardnumber
--
--			--convert medicare member numbers to standard membernumbers
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmemberid] = m.[membernumber]
--			FROM vsdimmember m
--			WHERE [sysdimmemberid] = m.medicarehicnnumber
--
--			--convert alternate member numbers to standard membernumbers
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmemberid] = mc.[membernumber]
--			FROM vsdimmembercoverage mc
--			WHERE [sysdimmemberid] = mc.alternatemembernumber
--
--
----			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
----			SET [sysdimmemberid] = m.[membernumber]
----			FROM vsdimmember m
----			WHERE [sysdimmemberid] = m.membernumber
--
--
--/*End Member Number Conversion*/
--
--
--/*Beginning MemberCoverage Conversion*/
---- 1710962 out of 1729202 matched 
--
--			--Update QVI member numbesr in esi data back to what they truly are
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmembercoverageid] = LEFT(LTRIM(RTRIM([sysdimmembercoverageid])), 11) + RIGHT(LTRIM(RTRIM([sysdimmembercoverageid])), 1) 
--			WHERE LEN(LTRIM(RTRIM([sysdimmembercoverageid]))) = 13  
--				AND SUBSTRING(LTRIM(RTRIM([sysdimmembercoverageid])),12,1) = '0'
--				and [sysdimmembercoverageid] like 'c%'
--
--
----337331 matches
--			--Find Coverage Records based on datefilled and memberid, group number
--			--best known match
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmembercoverageid] = mc.[coveragenumber]
--			FROM vsdimmembercoverage mc
--			WHERE [sysdimmembercoverageid] = mc.membercardnumber
--				and sysdimgroupid = mc.groupnumber
--				and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
--
----279815 matches
--			--Find Coverage Records based on datefilled and memberid, group number
--			--best known match for medicare members
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmembercoverageid] = mc.[coveragenumber]
--			FROM vsdimmembercoverage mc
--				join vsdimmember m on mc.dimmemberid = m.sysid
--			WHERE [sysdimmembercoverageid] = m.medicarehicnnumber
--				and sysdimgroupid = mc.groupnumber
--				and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
--
----6406 matches
--			--Find Coverage Records based on datefilled and memberid
--			--2nd best known match
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmembercoverageid] = mc.[coveragenumber]
--			FROM vsdimmembercoverage mc
--			WHERE [sysdimmembercoverageid] = mc.membercardnumber
--				and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
--
--
--			--Find Coverage Records based on memberid, group number
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmembercoverageid] = mc.[coveragenumber]
--			FROM vsdimmembercoverage mc
--			WHERE [sysdimmembercoverageid] = mc.membercardnumber
--				and sysdimgroupid = mc.groupnumber
--
--
--			--Find Coverage Records based on hicn, group number
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmembercoverageid] = mc.[coveragenumber]
--			FROM vsdimmembercoverage mc
--				join vsdimmember m on mc.dimmemberid = m.sysid
--			WHERE [sysdimmembercoverageid] = m.medicarehicnnumber
--				and sysdimgroupid = mc.groupnumber
--
--
--			--Setting Coverage Records back to '' so not to muddy up the coverage table 
--			--with fake records.  Will still have these unknowns in dimmember if needed
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimmembercoverageid] = ''
--			FROM 
--				( SELECT DISTINCT [sysdimmembercoverageid] as invalidcoverages
--				  FROM MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx
--					left join vsdimmembercoverage mc
--						on rx.[sysdimmembercoverageid] = mc.coveragenumber
--				  WHERE mc.coveragenumber is null
--				) mc
--			WHERE [sysdimmembercoverageid] = mc.invalidcoverages
--
--
----			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
----			SET [sysdimmembercoverageid] = mc.[coveragenumber]
----			FROM vsdimmembercoverage mc
----			WHERE [sysdimmembercoverageid] = mc.[coveragenumber]
--				
--
--/*End MemberCoverage Conversion*/
--
--
--/*Beginning Provider Conversion*/
--
--
----1501618 MATCHES
--			--matching prescribing doctor record from qnxt data
--			--based on DEA number Match
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimproviderid] = dea.provid
--			FROM PLANDATA_cLR.DBO.DEA dea
--			WHERe [txtPrescriberId] = dea.deanumber collate SQL_Latin1_General_CP1_CI_AS
--
--
----208415
--			--matching prescribing doctor record from qnxt data
--			--based on NPI number Match for practictioner type providers
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimproviderid] = prov.provid
--			FROM 
--				(
--					SELECT DISTINCT provid, npi
--					from PLANDATA_clr.DBO.provider provider 
--					join PLANDATA_clr.DBO.providertype providertype 
--						on providertype.provtype =  provider.provtype
--					where providertype.provclass = 'PRACTITIONER'
--				) prov
--			WHERE [txtPrescriberNPI] = prov.npi collate SQL_Latin1_General_CP1_CI_AS
--			and [sysdimproviderid] = ''
--
--
----2035
--			--matching prescribing doctor record from qnxt data
--			--based on NPI number Match for all provider types
--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
--			SET [sysdimproviderid] = prov.provid
--			FROM 
--				(
--					SELECT DISTINCT provid, npi
--					from PLANDATA_clr.DBO.provider provider 
--					join PLANDATA_clr.DBO.providertype providertype 
--						on providertype.provtype =  provider.provtype
--				) prov
--			WHERE [txtPrescriberNPI] = prov.npi collate SQL_Latin1_General_CP1_CI_AS
--			and [sysdimproviderid] = ''
--
--
--
--
--























GO


