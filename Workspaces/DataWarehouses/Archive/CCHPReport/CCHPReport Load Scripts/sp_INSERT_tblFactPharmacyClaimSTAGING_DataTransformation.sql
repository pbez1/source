USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_DataTransformation]    Script Date: 03/18/2009 10:47:45 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_DataTransformation]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_DataTransformation]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--									Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
--	2014-07-28		James Hanson	Added in logic to exclude Capitol Dental plans from being assigned to Rx claims. The assignment should be the regular CCO/CCOA eligiblity
--
-- =============================================
GO


CREATE PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaimSTAGING_DataTransformation] 

AS


				--1729202
				/*Beginning Group Number Conversion*/
				PRINT 'Beginning Group Number Conversion'

							--2011-10-17 (jrh): convert medicare PPO oregon group numbers
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = 'ELG1006191-PPO'
							where sysDimGroupID IN
							(
								'01278075BPL1009310'                             
								,'01278075BPL1009311'
								,'01278075BPL1009320'                             
								,'01278075BPL1009321'
								,'01278076BPL1009310'
								,'01278076BPL1009311'
								,'01278076BPL1009312'
								,'01278076BPL1009314'
								,'01278076BPL1009320'
								,'01278076BPL1009321'
								,'01278076BPL1009322'
								,'01278076BPL1009324'
							)
				
							--2011-10-17 (jrh): convert medicare Eseentials RX HMO oregon group numbers
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = 'ELG1006191-HMO'
							where sysDimGroupID IN
							(
								'01284761BPL1009400'
								,'01284761BPL1009401'
								,'01284761BPL1009402'
								,'01284761BPL1009403'
								,'01284761BPL1009404'
								,'01284761BPL1009440'
								,'01284761BPL1009441'
								,'01284761BPL1009442'
								,'01284761BPL1009443'
								,'01284763BPL1009400'
								,'01284763BPL1009401'
								,'01284763BPL1009402'
								,'01284763BPL1009403'
								,'01284763BPL1009404'
								,'01284763BPL1009440'
								,'01284763BPL1009441'
								,'01284763BPL1009442'
								,'01284763BPL1009443'
							)

							--convert medicare oregon group numbers
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = 'ELG1006191'
							WHERE [sysDimGroupId] LIKE '38%'
								AND LEN([sysDimGroupId]) < 17
								


							--convert medicare montana group numbers
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = 'ELG1009554'
							WHERE [sysDimGroupId] LIKE '27%'
								AND LEN([sysDimGroupId]) < 17

							--convert qnxt esi groups back to groups
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = op.eligibleorgid
							FROM 
								(
									SELECT DISTINCT 
										REPLACE(REPLACE(orgpolicyid,'C',''),'Q','') as orgpolicy	--jrh 20100915 - added in replace Q with ''... new orgpolicies since TZG took over administration start with Q
										, eligibleorgid
									FROM PLANDATA_CLR.DBO.orgpolicy
								) op
							WHERE [sysDimGroupId] LIKE '%bpl%'
								AND LEN([sysDimGroupId]) > 15
								AND orgpolicy collate SQL_Latin1_General_Pref_CP1_CI_AS = left([sysDimGroupId],8)	--number so it matches!


							--2nd tier match to convert qnxt esi groups back to groups
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = op.eligibleorgid
							FROM 
								(
									SELECT DISTINCT 
										planid as planid
										, eligibleorgid
									FROM PLANDATA_CLR.DBO.enrollkeys
								) op
							WHERE [sysDimGroupId] LIKE '%bpl%'
								AND LEN([sysDimGroupId]) > 15
								AND replace(planid,'Q','') collate SQL_Latin1_General_Pref_CP1_CI_AS = substring(sysdimgroupid,9,9)	--2011-10-17 (jrh): add replace (replace(planid,'Q','')) to remove the Q as ESI groups do not have the Q in it
								
							
							
							--convert qnxt memid to groups
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = ek.eligibleorgid
							FROM PLANDATA_CLR.DBO.ENROLLKEYS ek
							WHERE 
								(
									[sysDimGroupId] LIKE 'mbr1%'
									OR
									--ADDED FOR CCHPREPORT BUILD 1.8.0 -- New id's for Trizetto
									[sysDimGroupId] LIKE 'Qmbr1%'				
								)	
								AND ek.memid collate SQL_Latin1_General_Pref_CP1_CI_AS = [sysDimGroupId]


							--convert qnxt carriermemid to groups
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = ek.eligibleorgid
							FROM PLANDATA_CLR.DBO.ENROLLKEYS ek
							WHERE [sysDimGroupId] LIKE '%hp[1-9]%'	--2011-10-17: added a % before HP to account for QHP (though none currently exist... just in case)
								AND ek.carriermemid collate SQL_Latin1_General_Pref_CP1_CI_AS = [sysDimGroupId]


							--convert coihs groups to COIHS parent group
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = 'COIHS'
							WHERE [sysDimGroupId] LIKE 'h2%'

							--convert coihs groups to COIHS parent group (CCO)
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = 'COIHS'
							where 
								sysDimGroupID like 'E%'
								and sysDimCalendarIdFilled >= '20110101'	--added 7/29/2013
								and sysDimGroupID not like 'ELG%'	--added 7/29/2013


							--Standardize ALL GroupNumbers
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysDimGroupId] = X.TARGETGROUPNUMBER
							FROM mephitic.dbo.tblCrossGroupNumber X
							WHERE [sysDimGroupId] = X.SOURCEGROUPNUMBER


				--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
				--			SET [sysDimGroupId] = g.[groupnumber]
				--			FROM vsdimgroup g
				--			WHERE [sysDimGroupId] = g.[groupnumber]

				
				
							/* 2011-10-17(jrh): commenting out as logic doesn't work
								--2011-05-16 (jrh): moving PPO and HMO Group updating to Group transformation section
								--added 2010-12-07 (jrh): better way to id MA PPO members (removed old way which was based on BenefitPlan which change a lot)
							PRINT '**************FIND all medicare PPO members and update their records with correct group  **********'

									select DISTINCT
										'QNX'+CAST(enrollid AS VARCHAR) AS coverageid
									INTO 
										#tmpMedicarePPOMembers
									from 
										PLANDATA_CLR.DBO.enrollkeys 
									WHERE 
										programid  = 'PGM1000046'	--Medicare PPO                                                


									update mephitic.DBO.tblFactPharmacyClaimSTAGING
									SET [sysDimGroupId] = 'ELG1006191-PPO'
									FROM #tmpMedicarePPOMembers #tmpMedicarePPOMembers
									WHERE [sysDimMemberCoverageId] collate SQL_Latin1_General_Pref_CP1_CI_AS = coverageid


									DROP TABLE 
										#tmpMedicarePPOMembers


							--added 2010-12-07 (jrh): ID MA Essentials HMO members
							PRINT '**************FIND all medicare Essentials HMO members and update their records with correct group  **********'

									select DISTINCT
										'QNX'+CAST(enrollid AS VARCHAR) AS coverageid
									INTO 
										#tmpMedicareHMOMembers
									from 
										PLANDATA_CLR.DBO.enrollkeys 
									WHERE 
										programid  = 'PGM1000047'	--MA Essentials HMO + RX                                                                                   

									update mephitic.DBO.tblFactPharmacyClaimSTAGING
									SET [sysDimGroupId] = 'ELG1006191-HMO'
									FROM #tmpMedicareHMOMembers #tmpMedicareHMOMembers
									WHERE [sysDimMemberCoverageId] collate SQL_Latin1_General_Pref_CP1_CI_AS = coverageid


									DROP TABLE 
										#tmpMedicareHMOMembers
						*/	
				
				/*End Group Number Conversion*/


				/*Beginning Member Number Conversion*/
				--1720159 out of 1729202 matched 
				PRINT 'Beginning Member Number Conversion'


							--Update QVI member numbers in esi data back to what they truly are
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmemberid] = LEFT(LTRIM(RTRIM([sysdimmemberid])), 11) + RIGHT(LTRIM(RTRIM([sysdimmemberid])), 1) 
							WHERE LEN(LTRIM(RTRIM([sysdimmemberid]))) = 13  
								AND SUBSTRING(LTRIM(RTRIM([sysdimmemberid])),12,1) = '0'
								and [sysdimmemberid] like 'c%'

							--convert member numbers to standard membernumbers
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmemberid] = mc.[membernumber]
							FROM vsdimmembercoverage mc
							WHERE [sysdimmemberid] = mc.membercardnumber

							--convert medicare member numbers to standard membernumbers
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmemberid] = m.[membernumber]
							FROM vsdimmember m
							WHERE [sysdimmemberid] = m.medicarehicnnumber
							--make sure and pull current qnxt member record rather than old coi record if after qnxt conversion
							and
								case
									when sysDimCalendarIDFilled >= 20080701
										then 'QNX'	--qnxt record find
									else 'COI'	--powerstepp record
								end
								= m.SourceCode
							

							--convert alternate member numbers to standard membernumbers
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmemberid] = mc.[membernumber]
							FROM vsdimmembercoverage mc
							WHERE [sysdimmemberid] = mc.alternatemembernumber


				--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
				--			SET [sysdimmemberid] = m.[membernumber]
				--			FROM vsdimmember m
				--			WHERE [sysdimmemberid] = m.membernumber


				/*End Member Number Conversion*/


				/*Beginning MemberCoverage Conversion*/
				-- 1710962 out of 1729202 matched 
				PRINT 'Beginning MemberCoverage Conversion'

							--Update QVI member numbesr in esi data back to what they truly are
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = LEFT(LTRIM(RTRIM([sysdimmembercoverageid])), 11) + RIGHT(LTRIM(RTRIM([sysdimmembercoverageid])), 1) 
							WHERE LEN(LTRIM(RTRIM([sysdimmembercoverageid]))) = 13  
								AND SUBSTRING(LTRIM(RTRIM([sysdimmembercoverageid])),12,1) = '0'
								and [sysdimmembercoverageid] like 'c%'

				--2012-01-12 (jrh): pull in plan to carrier link so we can prioritize matching logic
				select distinct benefitplan_ud, carrier_ud
				into #carrier_benefitplan
				from PHTECHFULL.dbo.benefitplan bp	
					join PHTECHFULL.dbo.carrier c
						on bp.carrier_id = c.carrier_id
	
					


				--337331 matches
							--Find Coverage Records based on datefilled and membercardnumber, group number
							--best known match
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = mc.[coveragenumber]
							FROM vsdimmembercoverage mc
							WHERE [sysdimmembercoverageid] = mc.membercardnumber
								and sysdimgroupid = mc.groupnumber
								and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
								--2012-01-13 (jrh): don't match rx to medicaid CD or MH only
								and mc.BenefitPlanCode not in
								(
									select benefitplan_ud
									from #carrier_benefitplan
									where carrier_ud in
									(
										'COIHS_CD_DJC'
										,'COIHS_MHO_DJC'
										,'PSCS_CCOA_GORGE_CDC'	--do not assign rx claims to Capitol Dental Elig record
										,'PSCS_CCOA_CENTRAL_CDC'	--do not assign rx claims to Capitol Dental Elig record
									)
								)
								
								
				--279815 matches
							--Find Coverage Records based on datefilled and HICN, group number
							--best known match for medicare members
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = mc.[coveragenumber]
							FROM vsdimmembercoverage mc
								join vsdimmember m on mc.dimmemberid = m.sysid
							WHERE [sysdimmembercoverageid] = m.medicarehicnnumber
								and sysdimgroupid = mc.groupnumber
								and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
								--2012-01-13 (jrh): don't match rx to medicaid CD or MH only
								and mc.BenefitPlanCode not in
								(
									select benefitplan_ud
									from #carrier_benefitplan
									where carrier_ud in
									(
										'COIHS_CD_DJC'
										,'COIHS_MHO_DJC'
										,'PSCS_CCOA_GORGE_CDC'	--do not assign rx claims to Capitol Dental Elig record
										,'PSCS_CCOA_CENTRAL_CDC'	--do not assign rx claims to Capitol Dental Elig record
									)
								)
				--6406 matches
							--Find Coverage Records based on datefilled and membercardnumber
							--2nd best known match
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = mc.[coveragenumber]
							FROM vsdimmembercoverage mc
							WHERE [sysdimmembercoverageid] = mc.membercardnumber
								and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
								--2012-01-13 (jrh): don't match rx to medicaid CD or MH only
								and mc.BenefitPlanCode not in
								(
									select benefitplan_ud
									from #carrier_benefitplan
									where carrier_ud in
									(
										'COIHS_CD_DJC'
										,'COIHS_MHO_DJC'
										,'PSCS_CCOA_GORGE_CDC'	--do not assign rx claims to Capitol Dental Elig record
										,'PSCS_CCOA_CENTRAL_CDC'	--do not assign rx claims to Capitol Dental Elig record
									)
								)

				
							--Find Coverage Records based on datefilled and sysDimMemberID and sysDimGroupID that's already been determined
							--2011-10-17 (jrh): added to improve joins to member coverage record
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = mc.[coveragenumber]
							FROM vsdimmembercoverage mc
							WHERE 
								sysDimMemberID = mc.[membernumber]
								and sysdimgroupid = mc.groupnumber
								and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
								--don't update records already update
								and not exists
								(
									select 1
									from vsDimMemberCoverage mcSub
									where [sysdimmembercoverageid] = mcSub.coveragenumber
									
								)
								--2012-01-13 (jrh): don't match rx to medicaid CD or MH only
								and mc.BenefitPlanCode not in
								(
									select benefitplan_ud
									from #carrier_benefitplan
									where carrier_ud in
									(
										'COIHS_CD_DJC'
										,'COIHS_MHO_DJC'
										,'PSCS_CCOA_GORGE_CDC'	--do not assign rx claims to Capitol Dental Elig record
										,'PSCS_CCOA_CENTRAL_CDC'	--do not assign rx claims to Capitol Dental Elig record
									)
								)
								
							--Find Coverage Records based on datefilled and sysDimMemberID that's already been determined
							--2011-10-17 (jrh): added to improve joins to member coverage record
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = mc.[coveragenumber]
							FROM vsdimmembercoverage mc
							WHERE 
								sysDimMemberID = mc.[membernumber]
								and [sysDimCalendarIdFilled] between mc.effectivedate and mc.expirationdate
								and not exists
								(
									select 1
									from vsDimMemberCoverage mcSub
									where [sysdimmembercoverageid] = mcSub.coveragenumber
									
								)
								--2012-01-13 (jrh): don't match rx to medicaid CD or MH only
								and mc.BenefitPlanCode not in
								(
									select benefitplan_ud
									from #carrier_benefitplan
									where carrier_ud in
									(
										'COIHS_CD_DJC'
										,'COIHS_MHO_DJC'
										,'PSCS_CCOA_GORGE_CDC'	--do not assign rx claims to Capitol Dental Elig record
										,'PSCS_CCOA_CENTRAL_CDC'	--do not assign rx claims to Capitol Dental Elig record
									)
								)
							
							--2011-10-26 (jrh): added to fill out joins better (MA plans joining to old coverage records when no covearage exists for DOS)
							--Find Coverage Records based on hicn, memberID and group number
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = mc.[coveragenumber]
							FROM vsdimmembercoverage mc
								join vsdimmember m on mc.dimmemberid = m.sysid
							WHERE [sysdimmembercoverageid] = m.medicarehicnnumber
								and sysDimMemberID = mc.[membernumber]
								and sysdimgroupid = mc.groupnumber	
								and expirationdate =
								(
									select max(mcSub.expirationdate)
									from vsdimmembercoverage mcSub
										join vsdimmember mSub on mc.dimmemberid = m.sysid
									where 
										mSub.medicarehicnnumber = m.medicarehicnnumber
										and mcSub.[membernumber] = mc.[membernumber]
										and mcSub.groupnumber = mc.groupnumber	
								)
								--2012-01-13 (jrh): don't match rx to medicaid CD or MH only
								and mc.BenefitPlanCode not in
								(
									select benefitplan_ud
									from #carrier_benefitplan
									where carrier_ud in
									(
										'COIHS_CD_DJC'
										,'COIHS_MHO_DJC'
										,'PSCS_CCOA_GORGE_CDC'	--do not assign rx claims to Capitol Dental Elig record
										,'PSCS_CCOA_CENTRAL_CDC'	--do not assign rx claims to Capitol Dental Elig record
									)
								)
							
							--Find Coverage Records based on memberid, group number
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = mc.[coveragenumber]
							FROM vsdimmembercoverage mc
							WHERE [sysdimmembercoverageid] = mc.membercardnumber
								and sysdimgroupid = mc.groupnumber
								--2012-01-13 (jrh): don't match rx to medicaid CD or MH only
								and mc.BenefitPlanCode not in
								(
									select benefitplan_ud
									from #carrier_benefitplan
									where carrier_ud in
									(
										'COIHS_CD_DJC'
										,'COIHS_MHO_DJC'
										,'PSCS_CCOA_GORGE_CDC'	--do not assign rx claims to Capitol Dental Elig record
										,'PSCS_CCOA_CENTRAL_CDC'	--do not assign rx claims to Capitol Dental Elig record
									)
								)	

							--Find Coverage Records based on hicn, group number
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = mc.[coveragenumber]
							FROM vsdimmembercoverage mc
								join vsdimmember m on mc.dimmemberid = m.sysid
							WHERE [sysdimmembercoverageid] = m.medicarehicnnumber
								and sysdimgroupid = mc.groupnumber
								--2012-01-13 (jrh): don't match rx to medicaid CD or MH only
								and mc.BenefitPlanCode not in
								(
									select benefitplan_ud
									from #carrier_benefitplan
									where carrier_ud in
									(
										'COIHS_CD_DJC'
										,'COIHS_MHO_DJC'
										,'PSCS_CCOA_GORGE_CDC'	--do not assign rx claims to Capitol Dental Elig record
										,'PSCS_CCOA_CENTRAL_CDC'	--do not assign rx claims to Capitol Dental Elig record
									)
								)





							--Setting Coverage Records back to '' so not to muddy up the coverage table 
							--with fake records.  Will still have these unknowns in dimmember if needed
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimmembercoverageid] = ''
							FROM 
								( SELECT DISTINCT [sysdimmembercoverageid] as invalidcoverages
								  FROM MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx
									left join vsdimmembercoverage mc
										on rx.[sysdimmembercoverageid] = mc.coveragenumber
								  WHERE mc.coveragenumber is null
								) mc
							WHERE [sysdimmembercoverageid] = mc.invalidcoverages

							drop table #carrier_benefitplan

				--			UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
				--			SET [sysdimmembercoverageid] = mc.[coveragenumber]
				--			FROM vsdimmembercoverage mc
				--			WHERE [sysdimmembercoverageid] = mc.[coveragenumber]
								

				/*End MemberCoverage Conversion*/


				/*Beginning Provider Conversion*/
				PRINT 'Beginning Provider Conversion'


				--match Medicaid records to Phtech Providers
				UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
				SET [sysdimproviderid] = txtProviderCode
				FROM tblDimProvider 
				where 
					txtPrescriberNPI = txtNPI
					and txtDimSourceCode = 'PHT'
					and sysDimGroupID = 'COIHS'	--only update Medicaid Records

				--match Medicaid records to Phtech Providers
				UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
				SET [sysdimproviderid] = txtProviderCode
				FROM tblDimProvider 
				where 
					txtPrescriberID = txtFDANumber
					and txtDimSourceCode = 'PHT'
					and sysDimGroupID = 'COIHS'	--only update Medicaid Records
					and [sysdimproviderid] = ''


				--1501618 MATCHES
							--matching prescribing doctor record from qnxt data
							--based on DEA number Match
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimproviderid] = dea.provid
							FROM PLANDATA_cLR.DBO.DEA dea
							WHERe [txtPrescriberId] = dea.deanumber collate SQL_Latin1_General_CP1_CI_AS
							and [sysdimproviderid] = ''


				--208415
							--matching prescribing doctor record from qnxt data
							--based on NPI number Match for practictioner type providers
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimproviderid] = prov.provid
							FROM 
								(
									SELECT DISTINCT provid, npi
									from PLANDATA_clr.DBO.provider provider 
									join PLANDATA_clr.DBO.providertype providertype 
										on providertype.provtype =  provider.provtype
									where providertype.provclass = 'PRACTITIONER'
								) prov
							WHERE [txtPrescriberNPI] = prov.npi collate SQL_Latin1_General_CP1_CI_AS
							and [sysdimproviderid] = ''


				--2035
							--matching prescribing doctor record from qnxt data
							--based on NPI number Match for all provider types
							UPDATE MEPHITIC.DBO.tblFactPharmacyClaimSTAGING
							SET [sysdimproviderid] = prov.provid
							FROM 
								(
									SELECT DISTINCT provid, npi
									from PLANDATA_clr.DBO.provider provider 
									join PLANDATA_clr.DBO.providertype providertype 
										on providertype.provtype =  provider.provtype
								) prov
							WHERE [txtPrescriberNPI] = prov.npi collate SQL_Latin1_General_CP1_CI_AS
							and [sysdimproviderid] = ''


--2011-10-17 (jrh): removed HKC logic to pull in new group numbers for HKC becuase there are multiple hKC group numbers now and the update is not needed


		




















