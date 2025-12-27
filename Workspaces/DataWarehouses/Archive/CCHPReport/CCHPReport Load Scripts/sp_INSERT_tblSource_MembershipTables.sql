USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblSource_MembershipTables]    Script Date: 03/23/2012 10:50:53 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblSource_MembershipTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblSource_MembershipTables]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblSource_MembershipTables]    Script Date: 03/23/2012 10:50:53 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/*********************************************************************************
Change Log:
2014-08-12	James Hanson	Updated PCP logic so Primary Dental Providers are not assigned to Medical eligiblity
2014-09-05	James Hanson	Updated CCOA logic to flag CCOA members as having Dental
2014-09-10	James Hanson	Revised logic so that PDP provider are not assigned to Medical Eligiblity
2014-09-23	James Hanson	Manually Excluded Capitol Dental PCP assignment by Provider ID
2014-11-11	James Hanson	Added in additional Dental Provider PCP exclusions

*********************************************************************************/


--execute [dbo].[sp_INSERT_tblSource_MembershipTables] 'PHT'
--exec [dbo].[sp_INSERT_tblDimMemberCoverage_test]
CREATE PROCEDURE [dbo].[sp_INSERT_tblSource_MembershipTables] 
	@src varchar(3) AS

BEGIN


/*Pick your source of data and it will load it into the Staging Membership Tables
COI = PowerSTEPP
QVI = QVI
PHT = PHTECH
QNX = QNXT Milliman
*/

	IF @src='COI'
		BEGIN 
			/************************************************************/

			/*					 PowerSTEPP Membership Loads				*/

			/*************************************************************/
			/*  Source Tables to Use
										demograp
										member
										membcovr
										membprov
			*/


			/*  

			Will need to pull all company 6-9, 10, 11, 12 stuff
			plus any mediciad membership with year(expdat) <=2005
			and company 2, 14, 13, 15, 4 stuff for 2006 and before.

			*/

			/*********************PowerStepp DimMember Load***************************/


			TRUNCATE TABLE mephitic.DBO.tblSourceCOI_DimMember

			INSERT INTO mephitic.DBO.tblSourceCOI_DimMember

			SELECT 
				*
			FROM 
				(
					SELECT DISTINCT
						demograp.membno AS [txtMemberNumber]
						,RTRIM(member.fstnam) + ' ' + isnull(rtrim(member.midnam),'') + ' ' + RTRIM(member.lstnam) as [txtFullName]
						,RTRIM(member.lstnam) as [txtLastName]
						,RTRIM(member.fstnam) as [txtFirstName]
						,isnull(rtrim(member.midnam),'') as [txtMiddleName]
						,NULL AS [txtRefNamePrefix]
						,demograp.adrln1 AS [txtMailingAddress1]
						,demograp.adrln2 as [txtMailingAddress2]
						,demograp.citycd as [txtMailingCityName]
						,demograp.stacod as [txtMailingStateName]
						,demograp.zipcod as [txtMailingZipCodeName]
						,RTRIM(demograp.citycd) + ' ' + rtrim(demograp.stacod)+ ', ' + rtrim(demograp.zipcod) AS [txtMailingCityStateZipName]
						,null as [txtMailingCountyName]
						,demograp.adrln1 AS [txtPhysicalAddress1]
						,demograp.adrln2 as [txtPhysicalddress2]
						,demograp.citycd as [txtPhysicalCityName]
						,demograp.stacod as [txtPhysicalStateName]
						,demograp.zipcod as [txtPhysicalZipCodeName]
						,RTRIM(demograp.citycd) + ' ' + rtrim(demograp.stacod)+ ', ' + rtrim(demograp.zipcod) AS [txtPhysicalCityStateZipName]
						,null as [txtPhysicalCountyName]
						,demograp.homeph as [txtHomePhoneNumber]
						,hicn.membno as [txtMedicareHICNNumber]
						,REPLACE(demograp.socsec,'z','') as [txtSocialSecurityNumber]
						,demograp.bthdat AS [datBirth]
						,demograp.dthdat AS [datDeath]
						,demograp.sexcod AS [txtRefGenderName]
						,1 as [flgMemberValidated]
						,'COI' AS [txtDimSourceCode]

					FROM COISTEPP.DBO.demograp demograp 

					--This will pull most recent name for each membno
					LEFT JOIN 
						(
							SELECT DISTINCT 
								membno,
								MAX(fstnam) AS fstnam,
								max(midnam) as midnam,
								max(lstnam) as lstnam
							FROM
								COISTEPP.DBO.member mem 
							WHERE 
								mem.expdat = (
													SELECT max(expdat)
													FROM COISTEPP.DBO.member member1
													WHERE mem.membno = member1.membno
											)
							GROUP BY
								membno
						) member						 
						on member.membno = demograp.membno

					--this will list out any member on a medicare plan 
					--so we can tie hicns even if the member also has a commercial id
					left join 
						(
							SELECT DISTINCT membno
							FROM COISTEPP.DBO.member member2
							JOIN COISTEPP.DBO.groups groups 
									on member2.grpnum = groups.grpnum
							WHERE groups.compno in (2,14)
						) HICN
							on member.membno = hicn.membno

				) TMP


			/*********************PowerStepp DimMemberCoverage Load***************************/
			TRUNCATE TABLE [mephitic].[dbo].[tblSourceCOI_DimMemberCoverage]

			INSERT INTO [mephitic].[dbo].[tblSourceCOI_DimMemberCoverage]
			SELECT 
				* 
			from 
				(
					SELECT DISTINCT
--						top 10000
						'COI'+CAST(membcovr.trnseq AS VARCHAR) AS [txtCoverageNumber]
						,membcovr.membno AS [txtMemberNumber]
						,membcovr.membno AS [txtMemberCardNumber]
						,membcovr.grpnum AS [txtGroupNumber]
						,membcovr.effdat as[datEffective]
						,membcovr.expdat AS [datExpiration]
						,subscriber.membno AS [txtSubscriberNumber]
						,subscriber.membno AS [txtSubscriberCardNumber]
						,demograp.hirdat AS [datHireDate]
						,membcovr.benpkg AS [txtDimBenefitPlanCode]
						,member.relcod AS [txtDimRelationshipCode]
						,membcovr.tiercd as [txtDimTierCode]
						,CASE WHEN demograp.memsta = 's'
							then 1 ELSE 0
							END as [flgStudent]
						,null as [txtDimMaritalStatusName]
						,demograp.altnum AS [txtAlternateMemberNumber]
						,CASE WHEN groups.commnt like '%COBRA%' THEN 'COBRA' ELSE 'ACTIVE' END as [txtMembershipTypeName]
						--WILL UPDATE pcp record below to avoid dupes
						,NULL as [txtPCPNumber]
						,CASE WHEN groups.compno in (6,7,8,9) THEN 0 ELSE 1 END as [flgMedical]
						,CASE WHEN groups.compno = 1 then 1
								else null 
							end as [flgPharmacy]
						,CASE WHEN membcovr.benrds like '%DEN%' OR groups.compno in (6,7,8,9) THEN 1 ELSE 0 END as [flgDental]
						,CASE WHEN membcovr.benrds like '%VIS%' OR  membcovr.benrds like '%V99%' OR groups.compno in (6,7,8,9) THEN 1 ELSE 0 END as [flgVision]
						,CASE WHEN membcovr.benrds like '%ACR%'  THEN 1 ELSE 0 END as [flgAlternativeCare]
						,CASE WHEN membcovr.benrds like '%CHR%'  THEN 1 ELSE 0 END as [flgChiropractic]
						,CASE WHEN groups.compno = 1 then RIGHT(rtrim(groups.grpnum),1) else null END as [txtMedicaidCoverageCode]
						,CASE WHEN groups.compno = 1 then LEFT(groups.grpnum,4) else null END as [txtMedicaidConditionCode]
						,1 as [flgMemberCoverageValidated]
						,'COI' as [txtDimSourceCode]
						, membcovr.member as [txtPowerSTEPPMemberField]
						, subscriber.member as [txtPowerSTEPPSubscriberMemberField]
						,null as [txtPCPVendorNumber]	--will add later to avoid dups


					FROM COISTEPP.DBO.membcovr membcovr
						LEFT JOIN COISTEPP.DBO.member member 
								/*Must use MEMBER column, not membno column for a 1 to 1 match on JOIN */
								ON membcovr.member = member.member
						LEFT JOIN COISTEPP.DBO.demograp demograp
								ON membcovr.membno = demograp.membno
						left join COISTEPP.DBO.groups groups 
								on membcovr.grpnum = groups.grpnum
						left join COISTEPP.DBO.member subscriber
								on member.subnum = subscriber.member
			--			left join COISTEPP.DBO.membprov membprov
			--					on membprov.member = membcovr.member
			--					and membcovr.expdat BETWEEN membprov.effdat and membprov.expdat
			--					and membprov.provno <> '>'
						--left join mephitic.dbo.tblSourceCOI_MemberProviderVendorPCP PCPVendor
						--	on membcovr.membno = PCPVendor.membno
						--	and membcovr.provno = PCPVendor.provno

				) tmp

			--updates the PCP Provider Number
			UPDATE 
				[mephitic].[dbo].tblSourceCOI_DimMemberCoverage
			SET 
				[txtPCPNumber] = mp.provno
			FROM 
				[COISTEPP].DBO.membprov mp
			WHERE 
				[txtMemberNumber] = mp.membno
				and datExpiration BETWEEN mp.effdat and isnull(mp.expdat,'12/31/9999')
				and mp.provno <> '>'
			
			--added 201-01-18 (jrh) for medical home reporting
			--call pcp vendor proc to determine member to provder and vendor pcp ties
			execute [sp_INSERT_tblSourceCOI_PCP_VENDOR]
			
		
			--added 201-01-18 (jrh) for medical home reporting
			--update PCP Vendor
			--time: 18 seconds!
			UPDATE 
				[mephitic].[dbo].tblSourceCOI_DimMemberCoverage
			SET
				[txtPCPVendorNumber] = pcpvendor.vendor
			FROM 
				mephitic.dbo.tblSourceCOI_MemberProviderVendorPCP pcpvendor
			WHERE
				txtPCPNumber = pcpvendor.provno
				and
				txtMemberCardNumber = pcpvendor.membno

			/*Begin Pharmcy Flag Update*/

					--setting non pharmacy tpa's to 0 for pharmacy coverage
					UPDATE 
						[mephitic].[dbo].tblSourceCOI_DimMemberCoverage
					SET 
						FLGPHARMACY = 0
					FROM 
						[COISTEPP].DBO.groups
					WHERE 
						[txtGroupNumber] = groups.grpnum
						AND groups.compno IN (10,6,7,8,9,12,13)
						and FLGPHARMACY is null

					--setting non part D medicare members to 0 for pharmacy coverage
					UPDATE 
						[mephitic].[dbo].tblSourceCOI_DimMemberCoverage
					SET 
						FLGPHARMACY = 0
					WHERE 
						[txtDimBenefitPlanCode] in ('MVAL','MTRA','MTRP','MPRS')--added MPRS for pers 20100331 by ajs 
						and FLGPHARMACY is null

					--Setting RX flag to 0 for commerical groups flagged by adaptis as not having RX
					UPDATE 
						[mephitic].[dbo].tblSourceCOI_DimMemberCoverage
					SET 
						[flgPharmacy] = 0
					FROM 
							(
								  SELECT DISTINCT
										m1.sourcegroupnumber
										, m2.RxCoverage
								  FROM
										MEPHITIC.DBO.tblCrossGroupNumber m1
										JOIN 
										MEPHITIC.DBO.TBLCROSSGROUPCOVERAGE M2
											ON m1.targetgroupnumber = m2.groupnumber
								  Where m2.Rxcoverage = 'n'
							) rxlookup
					WHERE 
						rxlookup.sourcegroupnumber = [txtGroupNumber]
						and [flgPharmacy] is null


					--setting rest to yes for RX
					UPDATE 
						[mephitic].[dbo].tblSourceCOI_DimMemberCoverage
					SET 
						FLGPHARMACY = 1
					WHERE 
						FLGPHARMACY is null

			/*End Pharmcy Flag Update*/


 		END

	IF @src='PHT'
		BEGIN 

			/************************************************************/

			/*					 PHTECH Membership Loads				*/

			/*************************************************************/
			/*

			Looks like PHTECH converted anybody who was a member ever 
			in 2006, so if they termed 1/31/2006, they converted the record back to 
			whenever it was effective, most likely in this case, back to 2/1/2005.
			Should be able to pull all records back to year(term_date) 2006
			and then pull year(expdat) <= 2005 from PowerSTEPP to get accurate Medicaid Info

			*/


			/*********************Load DimMember Source Data***************************/


			TRUNCATE TABLE mephitic.dbo.tblSourcePHTECH_DimMember

			INSERT INTO mephitic.dbo.tblSourcePHTECH_DimMember

			SELECT DISTINCT 
				member.member_id AS [txtMemberNumber]
				,RTRIM(member.first_name) + ' ' + isnull(rtrim(member.middle_name),'') + ' ' + RTRIM(member.last_name) as [txtFullName]
				,RTRIM(member.last_name) as [txtLastName]
				,RTRIM(member.first_name) AS [txtFirstName]
				,isnull(rtrim(member.middle_name),'') AS [txtMiddleName]
				,NULL AS [txtRefNamePrefix]
				,RTRIM(mailing.address1) as [txtMailingAddress1]
				,RTRIM(mailing.address2) as [txtMailingAddress2]
				,RTRIM(mailing.city) as [txtMailingCityName]
				,rtrim(mailing.state) as [txtMailingStateName]
				,rtrim(mailing.zipcode) as [txtMailingZipCodeName]
				,RTRIM(mailing.city) + ' ' + rtrim(mailing.state)+ ', ' + rtrim(mailing.zipcode) AS [txtMailingCityStateZipName]
				,'' as [txtMailingCountyName]
				,case 
					when physical.address1 is not null 
						then rtrim(physical.address1) 
					else RTRIM(mailing.address1) 
				end as [txtPhysicalAddress1]
				,case 
					when physical.address1 is not null 
						then rtrim(physical.address2) 
					else RTRIM(mailing.address2) 
				end as [txtPhysicalAddress2]
				,case 
					when physical.address1 is not null 
						then rtrim(physical.city) 
					else RTRIM(mailing.city) 
				end as [txtPhysicalCityName]
				,case 
					when physical.address1 is not null 
						then rtrim(physical.state) 
					else RTRIM(mailing.state) 
				end as [txtPhysicalStateName]
				,case 
					when physical.address1 is not null 
						then rtrim(physical.zipcode) 
					else RTRIM(mailing.zipcode) 
				end as [txtPhysicalZipCodeName]
				,case 
					when physical.address1 is not null 
						then RTRIM(physical.city) + ' ' + rtrim(physical.state)+ ', ' + rtrim(physical.zipcode)
					else RTRIM(mailing.city) + ' ' + rtrim(mailing.state)+ ', ' + rtrim(mailing.zipcode)
				end as [txtPhysicalCityStateZipName]
				,'' as [txtPhysicalCountyName]
				,member.phone as [txtHomePhoneNumber]
				,null as [txtMedicareHICNNumber]
				,RTRIM(member.ssn) as [txtSocialSecurityNumber]
				,member.dob as [datBirth]
				,member.dod as [datDeath]
				,member.gender as [txtRefGenderName]
				,1 as [flgMemberValidated]
				,'PHT' AS [txtDimSourceCode]
				

			FROM PHTECHFULL.DBO.member member
				LEFT JOIN
				(
					select 
						member.member_id
						,address.address1
						,address.address2
						,address.city
						,address.state
						,address.zipcode
					from PHTECHFULL.DBO.member member
						LEFT JOIN PHTECHFULL.dbo.member_address 
							ON member.member_id = member_address.member_id
						LEFT JOIN PHTECHFULL.dbo.address 
							ON member_address.address_id = address.address_id
						LEFT JOIN PHTECHFULL.dbo.address_type 
							ON member_address.address_type_id = address_type.address_type_id
					where
						member_address.address_type_id = 2
				) as mailing
					on member.member_id = mailing.member_id
				LEFT JOIN
				(
					select 
						member.member_id
						,address.address1
						,address.address2
						,address.city
						,address.state
						,address.zipcode
					from PHTECHFULL.DBO.member member
						LEFT JOIN PHTECHFULL.dbo.member_address 
							ON member.member_id = member_address.member_id
						LEFT JOIN PHTECHFULL.dbo.address 
							ON member_address.address_id = address.address_id
						LEFT JOIN PHTECHFULL.dbo.address_type 
							ON member_address.address_type_id = address_type.address_type_id
					where
						member_address.address_type_id = 3
						and
						address.address1 is not null
				) as physical
					on member.member_id = physical.member_id

			WHERE
				member.first_name not like 'test%' and member.last_name not like 'user%'	--removes phtech test users
				


			--set county name using crosswalk
			--mailing
			update mephitic.dbo.tblSourcePHTECH_DimMember
			set [txtMailingCountyName] = geo.MCZT_COUNTY_NAME
			from mephitic.dbo.tblCrossZiptoCounty geo
			where left(tblSourcePHTECH_DimMember.txtMailingZipCodeName,5) = geo.MCZT_ZIP_CODE
			and isnull([txtMailingCountyName],'') = ''

			--physical
			update mephitic.dbo.tblSourcePHTECH_DimMember
			set [txtMailingCountyName] = geo.MCZT_COUNTY_NAME
			from mephitic.dbo.tblCrossZiptoCounty geo
			where left(tblSourcePHTECH_DimMember.txtPhysicalZipCodeName,5) = geo.MCZT_ZIP_CODE
			and isnull([txtPhysicalCountyName],'') = ''

			/*********************Load DimMemberCoverage Source Data***************************/

		TRUNCATE TABLE [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
			--insert all records except for members with a CHS benefit plan (these will need to be consolidated as they have up to three enrollment segments at the same time - Medicaid 2011)
		SELECT DISTINCT
			'PHT'+CAST(elig.eligibility_id AS VARCHAR) as [txtCoverageNumber]
			,elig.member_id as [txtMemberNumber]
			,elig.eligibility_ud as [txtMemberCardNumber]
			,CASE 
				WHEN umbrella_ud = 'COIHS' 
					THEN umbrella_ud 
				ELSE carrier.carrier_ud 
			 END as [txtGroupNumber]
			,elig.eff_date as [datEffective]
			,isnull(elig.term_date,'12/31/9999') as [datExpiration]
			--setting member and subscriber id's the same for COIHS as all members are subscribers
			,elig.member_id as [txtSubscriberNumber]
			,elig.eligibility_ud as [txtSubscriberCardNumber]
			,null as [datHireDate]
			,elig.benefitplan_ud as [txtDimBenefitPlanCode]
			,'1' as [txtDimRelationshipCode]
			,'SNGL' as [txtDimTierCode]
			,NULL AS [flgStudent]
			,NULL AS [txtDimMaritalStatusName]
			,NULL AS [txtAlternateMemberNumber]
			,NULL AS [txtMembershipTypeName]
			,null as [txtPCPNumber]
			,1 as [flgMedical]
			,1 as [flgPharmacy]
			,CASE 
				WHEN elig.eligibility_ud LIKE 'HKC%' 
					THEN 1 
				WHEN benefitplan.benefitplan_ud like '%CCOA%'
					THEN 1
				ELSE 0 
			END as [flgDental] -- Updated from a hard coded 0 for healthy kids since they have dental
			,CASE WHEN elig.eligibility_ud LIKE 'HKC%' THEN 1 ELSE 0 END as [flgVision] -- Updated from a hard coded 0 for healthy kids since they have vision
			,0 as [flgAlternativeCare]
			,0 as [flgChiropractic]
			,elig.coverage_code AS  [txtMedicaidCoverageCode]
			,member.condition_code as [txtMedicaidConditionCode]
			,1 as [flgMemberCoverageValidated]
			,'PHT' AS [txtDimSourceCode]
			,NULL as [txtPCPVendorNumber]	--will add later to avoid dups

		INTO #PHTechMemberCoverage_Temp
		FROM PHTECHFULL.DBO.eligibility elig
			LEFT JOIN PHTECHFULL.DBO.member member on elig.member_id = member.member_id
			LEFT JOIN 
				PHTECHFULL.DBO.benefitplan benefitplan
				on elig.benefitplan_id = benefitplan.benefitplan_id
			LEFT JOIN PHTECHFULL.DBO.carrier carrier 
				ON benefitplan.carrier_id = carrier.carrier_id
			LEFT JOIN PHTECHFULL.DBO.umbrella umbrella
				ON umbrella.umbrella_id = carrier.umbrella_id

				
			
		WHERE
			member.first_name not like 'test%' and member.last_name not like 'user%'	--removes phtech test users
			and
				elig.eff_date <> isnull(elig.term_date,'12/31/9999')


		--2012-01-12 (jrh): pull in plan to carrier link so we can match pcp based on coverage type
		select distinct benefitplan_ud, carrier_ud
		into #carrier_benefitplan
		from PHTECHFULL.dbo.benefitplan bp	
			join PHTECHFULL.dbo.carrier c
				on bp.carrier_id = c.carrier_id
			
	select 
		pa.member_id
		,convert(datetime,convert(varchar,pa.eff_date,101)) as eff_date
		,convert(datetime,convert(varchar,isnull(pa.term_date,'12/31/9999'),101)) as term_date
		,pm.provider_id_map_ud
		,pm.provider_id
	INTO #pcpPHtech	
	from PHTECHFULL.dbo.member_provider_assign pa
		JOIN PHTECHFULL.dbo.provider_id_map pm 
			on pa.provider_id_map_id = pm.provider_id_map_id

	create nonclustered index index_pcpPHtech on #pcpPHtech(member_id, eff_date, term_date)
		


	select distinct
			cov.txtCoverageNumber
			,cov.datEffective
			,cov.datExpiration
			,coalesce(physPCP.provider_id,cdPCP.provider_id,mhPCP.provider_id) as PCP_ProviderID
			,coalesce(physPCP.eff_date,cdPCP.eff_date,mhPCP.eff_date) as PCPeff_date
			,coalesce(physPCP.term_date,cdPCP.term_date,mhPCP.term_date) as PCPterm_date
		INTO #PHTechMemberCoverage_Temp_2
		from #PHTechMemberCoverage_Temp cov
			--phys health cov
			left join #pcpPHtech physPCP
				on txtMemberNumber = physPCP.member_id
				and 
				physPCP.provider_id_map_ud not like '%-MH%'	-- no mental health
				and
				physPCP.provider_id_map_ud not like '%-CD%'	-- no Chemical Dependency
				and
				physPCP.provider_id_map_ud not in
				(
					'999999-ADV'
					,'999999-CDC'
					,'999999-ODS'
					,'999999-WDG'
				)	--no Dental PCP assignments
				and
				physPCP.provider_id not in
				(
					'15228'	--PureCare Dental
					,'17613'	--Willamette Dental Group DCO
					,'17614'	--Advantage Dental DCO
					,'17626'	--Capitol Dental Care DCO
				)
				and
				txtDimBenefitPlanCode not in	--physical health
				(
					select benefitplan_ud
					from #carrier_benefitplan cbp
					where 
						cbp.carrier_ud in	--not ch or mh
						(
							'COIHS_CD_DJC'	--Chemical Dependency Only
							,'COIHS_MHO_DJC'	--Mental Health Only
							,'PSCS_CCO_MH'	--CCO MH'
							,'PSCS_CCOA_GORGE_CDC'	--PSCS CCOA - GORGE - Capitol Dental
							,'PSCS_CCOA_CENTRAL_CDC'	--PSCS CCOA CENTRAL - Capitol Dental
						)
				)
				and 
				datEffective <= physPCP.term_date
				and
				datExpiration >= physPCP.eff_date
				and
				physPCP.term_date > physPCP.eff_date
			--chem dep
			left join #pcpPHtech cdPCP	
				on txtMemberNumber = cdPCP.member_id
				and 
				cdPCP.provider_id_map_ud like '%-CD%'	-- no Chemical Dependency
				and
				txtDimBenefitPlanCode in	--physical health
				(
					select benefitplan_ud
					from #carrier_benefitplan cbp
					where 
						cbp.carrier_ud in	--not ch or mh
						(
							'COIHS_CD_DJC'	--Chemical Dependency Only
							
						)
				)
				and 
				datEffective <= cdPCP.term_date
				and
				datExpiration >= cdPCP.eff_date
				and
				cdPCP.term_date > cdPCP.eff_date
			--mental health
			left join #pcpPHtech mhPCP	
				on txtMemberNumber = mhPCP.member_id
				and 
				mhPCP.provider_id_map_ud like '%-MH%'	-- no Chemical Dependency
				and
				txtDimBenefitPlanCode in	--physical health
				(
					select benefitplan_ud
					from #carrier_benefitplan cbp
					where 
						cbp.carrier_ud in	--not ch or mh
						(
							'COIHS_MHO_DJC'	--Chemical Dependency Only
							,'PSCS_CCO_MH'	--CCO MH
							
						)
				)
				and 
				datEffective <= mhPCP.term_date
				and
				datExpiration >= mhPCP.eff_date
				and
				mhPCP.term_date > mhPCP.eff_date
				


--align effective date
update #PHTechMemberCoverage_Temp_2
set PCPeff_date = datEffective
where PCPeff_date < datEffective

--align expiration date
update #PHTechMemberCoverage_Temp_2
set PCPterm_date = datExpiration
where PCPterm_date > datExpiration

--set null pcp dates to an actual date
update #PHTechMemberCoverage_Temp_2
set PCPeff_date = datEffective
	,PCPterm_date = datExpiration
where
	PCPeff_date is NULL
	and
	PCPterm_date is NULL
	and
	PCP_ProviderID is NULL
		
		--table to stuff into cursor

						
declare
	@txtCoverageNumber nvarchar(255)
	,@prior_txtCoverageNumber nvarchar(255)
	,@PCP_ProviderID nvarchar(255)
	,@prior_PCP_ProviderID nvarchar(255)
	,@datEffective datetime
	,@prior_datEffective datetime
	,@datExpiration datetime
	,@prior_datExpiration datetime
	,@PCPeff_date datetime
	,@prior_PCPeff_date datetime
	,@PCPterm_date datetime
	,@prior_PCPterm_date datetime
	
create table #eligTemp
(
	txtCoverageNumber nvarchar(255)
	,datEffective datetime
	,datExpiration datetime
	,PCP_ProviderID nvarchar(255)
)
	
declare eligCursor CURSOR  
FOR
select 
	txtCoverageNumber	--PK
	,datEffective
	,datExpiration
	,PCP_ProviderID 
	,PCPeff_date
	,PCPterm_date
FROM #PHTechMemberCoverage_Temp_2 
order by
	txtCoverageNumber
	,datEffective
	,datExpiration
	,PCPeff_date
	,PCPterm_date

Open eligCursor

FETCH NEXT FROM eligCursor INTO
	@txtCoverageNumber
	,@datEffective 
	,@datExpiration 
	,@PCP_ProviderID
	,@PCPeff_date 
	,@PCPterm_date 
	
/*
set @prior_txtCoverageNumber = @txtCoverageNumber
set @prior_datEffective = @datEffective
set @prior_datExpiration = @datExpiration
set @prior_PCP_ProviderID = @PCP_ProviderID
set @prior_PCPeff_date = @PCPeff_date
set @prior_PCPterm_date = @PCPterm_date
*/			
	WHILE (@@FETCH_STATUS <> -1)
	BEGIN
		
		--always insert the record!
		INSERT INTO #eligTemp
			select
				@txtCoverageNumber
				,@PCPeff_date 
				,@PCPterm_date 
				,@PCP_ProviderID
				
		--if coverage changes
		IF @txtCoverageNumber <> @prior_txtCoverageNumber
		BEGIN
			--if current record eff date does not match up with the pcp eff date then insert null pcp record
			IF @datEffective < @PCPeff_date
			BEGIN
				
				INSERT INTO #eligTemp
				select
					@txtCoverageNumber
					,@datEffective 
					,dateadd(dd,-1,@PCPeff_date)	--blank record to start of eff date
					,NULL
			END
			
			
		
			--if final record of last record terms after the pcp date then insert in a null pcp value
			IF @prior_datExpiration > @prior_PCPterm_date
			BEGIN
				
				INSERT INTO #eligTemp
				select
					@prior_txtCoverageNumber
					,case
						when @prior_PCPterm_date = '12/31/9999' then '12/31/9999'
							else dateadd(dd,1,@prior_PCPterm_date)
						end	--add one day to ensure the enrollment is congigous
					,@prior_datExpiration
					,NULL
			END
		END
		ELSE IF @txtCoverageNumber = @prior_txtCoverageNumber
		BEGIN
			--if there is a gap between this record and last, insert a null record
			IF case
					when @prior_PCPterm_date = '12/31/9999' then '12/31/9999'
						else dateadd(dd,1,@prior_PCPterm_date)
					end <> @PCPeff_date
			INSERT INTO #eligTemp
			select
				@prior_txtCoverageNumber
				,case
					when @prior_PCPterm_date = '12/31/9999' then '12/31/9999'
						else dateadd(dd,1,@prior_PCPterm_date)
					end 
				,dateadd(dd,-1,@PCPeff_date)
				,NULL
		END
		
		--reset everything
		set @prior_txtCoverageNumber = @txtCoverageNumber
		set @prior_datEffective = @datEffective
		set @prior_datExpiration = @datExpiration
		set @prior_PCP_ProviderID = @PCP_ProviderID
		set @prior_PCPeff_date = @PCPeff_date
		set @prior_PCPterm_date = @PCPterm_date
		
		--grab next line
		FETCH NEXT FROM eligCursor INTO
			@txtCoverageNumber
			,@datEffective 
			,@datExpiration 
			,@PCP_ProviderID
			,@PCPeff_date 
			,@PCPterm_date 
	
	END
	--final insert
	IF @prior_datExpiration > @prior_PCPterm_date
			BEGIN
				
				INSERT INTO #eligTemp
				select
					@prior_txtCoverageNumber
					,case
						when @prior_PCPterm_date = '12/31/9999' then '12/31/9999'
							else dateadd(dd,1,@prior_PCPterm_date)
						end	--add one day to ensure the enrollment is congigous
					,@prior_datExpiration
					,NULL
			END
			
	CLOSE eligCursor
	DEALLOCATE eligCursor		
	
	--final cursor, use to wrap up data that is contigous
	--declare only for testing, already declared above
	/*declare
		@txtCoverageNumber nvarchar(255)
		,@prior_txtCoverageNumber nvarchar(255)
		,@PCP_ProviderID nvarchar(255)
		,@prior_PCP_ProviderID nvarchar(255)
		,@datEffective datetime
		,@prior_datEffective datetime
		,@datExpiration datetime
		,@prior_datExpiration datetime
		,@PCPeff_date datetime
		,@prior_PCPeff_date datetime
		,@PCPterm_date datetime
		,@prior_PCPterm_date datetime
	
	*/
	create table #eligTempFinal
	(
		txtCoverageNumber nvarchar(255)
		,datEffective datetime
		,datExpiration datetime
		,PCP_ProviderID nvarchar(255)
	)

	declare eligCursorFinal CURSOR 
	FOR
		select *
		from #eligTemp
		order by 
			txtCoverageNumber
			,datEffective 
			,datExpiration 
			,PCP_ProviderID 
		
	Declare 
		@insert_txtCoverageNumber nvarchar(255)
		,@insert_datEffective datetime
		,@insert_datExpiration datetime
		,@insert_PCP_ProviderID nvarchar(255)
	
Open eligCursorFinal

FETCH NEXT FROM eligCursorFinal INTO
	@txtCoverageNumber
	,@datEffective 
	,@datExpiration 
	,@PCP_ProviderID
	
	
	set @prior_txtCoverageNumber = @txtCoverageNumber
	set @prior_datEffective = @datEffective
	set @prior_datExpiration = @datExpiration
	set @prior_PCP_ProviderID = @PCP_ProviderID
	
	set @insert_txtCoverageNumber = @txtCoverageNumber
	set @insert_datEffective = @datEffective
	set @insert_datExpiration = @datExpiration
	set @insert_PCP_ProviderID = @PCP_ProviderID
				
	WHILE (@@FETCH_STATUS <> -1)
	BEGIN
		--new value
		IF @prior_txtCoverageNumber = @txtCoverageNumber
			AND @prior_PCP_ProviderID = @PCP_ProviderID
			AND case
					when @prior_datExpiration = '12/31/9999' then '12/31/9999'
						else dateadd(dd,1,@prior_datExpiration)
					end = @datEffective
		BEGIN
			--extend the expriation date to current
			set @insert_datExpiration = @datExpiration
		END
		ELSE
		BEGIN
			insert INTO #eligTempFinal
			select
				@insert_txtCoverageNumber
				,@insert_datEffective 
				,@insert_datExpiration
				,@insert_PCP_ProviderID
				
			--reset insert values
			set @insert_txtCoverageNumber = @txtCoverageNumber
			set @insert_datEffective = @datEffective
			set @insert_datExpiration = @datExpiration
			set @insert_PCP_ProviderID = @PCP_ProviderID
		END
	
		--set prior values
		set @prior_txtCoverageNumber = @txtCoverageNumber
		set @prior_datEffective = @datEffective
		set @prior_datExpiration = @datExpiration
		set @prior_PCP_ProviderID = @PCP_ProviderID
		
		--fetch next
		FETCH NEXT FROM eligCursorFinal INTO
			@txtCoverageNumber
			,@datEffective 
			,@datExpiration 
			,@PCP_ProviderID
	END
	
	--final insert
	insert INTO #eligTempFinal
			select
				@insert_txtCoverageNumber
				,@insert_datEffective 
				,@insert_datExpiration
				,@insert_PCP_ProviderID
	
	CLOSE eligCursorFinal
	DEALLOCATE eligCursorFinal	


INSERT INTO [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
select distinct
	rtrim(elig.[txtCoverageNumber])+'_'+convert(varchar(8),elig.datEffective,112)
      ,[txtMemberNumber]
      ,[txtMemberCardNumber]
      ,[txtGroupNumber]
      ,elig.datEffective
      ,elig.datExpiration
      ,[txtSubscriberNumber]
      ,[txtSubscriberCardNumber]
      ,[datHireDate]
      ,[txtDimBenefitPlanCode]
      ,[txtDimRelationshipCode]
      ,[txtDimTierCode]
      ,[flgStudent]
      ,[txtDimMaritalStatusName]
      ,[txtAlternateMemberNumber]
      ,[txtMembershipTypeName]
      ,elig.PCP_ProviderID
      ,[flgMedical]
      ,[flgPharmacy]
      ,[flgDental]
      ,[flgVision]
      ,[flgAlternativeCare]
      ,[flgChiropractic]
      ,[txtMedicaidCoverageCode]
      ,[txtMedicaidConditionCode]
      ,[flgMemberCoverageValidated]
      ,[txtDimSourceCode]
      ,[txtPCPVendorNumber]
from #eligTempFinal elig
	join #PHTechMemberCoverage_Temp mc
		on elig.txtCoverageNumber = mc.txtCoverageNumber
		
	--remove duplciate eligbility reocrds caused by overalapping pcp segments (2012-03-23 jrh)
	
	--find  duplicate elgiblity segments (2012-03-23 jrh)
	delete from [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
	where sysId in
	(
		select min(mcSub2.sysid)
		from mephitic.dbo.tblSourcePHTECH_DimMemberCoverage mcSub2
			join mephitic.dbo.tblSourcePHTECH_DimMemberCoverage mcSub1
				on
				mcSub2.txtCoverageNumber = mcSub1.txtCoverageNumber
				and
				mcSub2.datEffective = mcSub1.datEffective
				and
				mcSub2.datExpiration = mcSub1.datExpiration
				--and 
				--mcSub2.datExpiration <> mcSub1.datExpiration
		where
			mcSub2.sysid <> mcSub1.sysid
			and
			mcSub1.txtDimBenefitPlanCode = mcSub2.txtDimBenefitPlanCode
		group by mcSub2.txtCoverageNumber, mcSub2.txtDimBenefitPlanCode
	)
		
		--find duplicate elgiblity segments where one is inside another!(2012-03-23 jrh)
	delete from [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
	where sysId in
	(
		select distinct mcSub2.sysid
		from mephitic.dbo.tblSourcePHTECH_DimMemberCoverage mcSub2
			join mephitic.dbo.tblSourcePHTECH_DimMemberCoverage mcSub1
				on
				mcSub2.txtCoverageNumber = mcSub1.txtCoverageNumber
				and
				mcSub2.datEffective between mcSub1.datEffective and mcSub1.datExpiration
				and
				mcSub2.datExpiration between mcSub1.datEffective and mcSub1.datExpiration
				
				
		where
			mcSub2.sysid <> mcSub1.sysid
			and
			mcSub1.txtDimBenefitPlanCode = mcSub2.txtDimBenefitPlanCode
			
			
	)
	AND
	txtGroupNumber = 'COIHS'	--Medicaid only (leave HKC alone)
	
	--finds even more duplicates... should not be many of these jrh, 2012-04-13
	delete
	from [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
	where sysId in
	(
		select distinct mcSub2.sysid
		from mephitic.dbo.tblSourcePHTECH_DimMemberCoverage mcSub2
			join mephitic.dbo.tblSourcePHTECH_DimMemberCoverage mcSub1
				on
				left(mcSub2.txtCoverageNumber,9) = left(mcSub1.txtCoverageNumber,9)
				and
				mcSub2.datEffective between mcSub1.datEffective and mcSub1.datExpiration
				and
				mcSub2.datExpiration between mcSub1.datEffective and mcSub1.datExpiration
				
				
		where
			mcSub2.sysid <> mcSub1.sysid
			and
			mcSub1.txtDimBenefitPlanCode = mcSub2.txtDimBenefitPlanCode
	)
	
	
	--remove any values where expiration < effective date
	delete from [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
	where datExpiration < datEffective
	
	drop table #eligTempFinal
	drop table #eligTemp
	
	drop table #pcpPHtech
	drop table #PHTechMemberCoverage_Temp
	drop table #PHTechMemberCoverage_Temp_2
			
			
				/* PCP Vendor Update */
					
			/*ADDING PCP-Vendor ASSIGN*/
			
			--phsyical health record
			Update [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
			set txtPCPVendorNumber = vendor.vendor_ud
			from [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage mc	
				left join PHTechFull.dbo.member_provider_assign mpa
					on mc.txtMemberNumber = mpa.member_id
					and case when isnull(mc.datExpiration,'12/31/9999') >= GETDATE() then GETDATE() else isnull(mc.datExpiration,'12/31/9999') end between mpa.eff_date and isnull(mpa.term_date,'12/31/9999')
				LEFT JOIN phtechfull.dbo.provider_id_map pmap
					on mpa.provider_id_map_id = pmap.provider_id_map_id
				left JOIN phtechfull.dbo.provider_contract_selector 
					ON pmap.provider_id_map_id = provider_contract_selector.provider_id_map_id
					and case when isnull(mc.datExpiration,'12/31/9999') >= GETDATE() then GETDATE() else isnull(mc.datExpiration,'12/31/9999')end between provider_contract_selector.eff_date and isnull(provider_contract_selector.term_date,'12/31/9999')
				LEFT JOIN phtechfull.dbo.vendor 
				   ON provider_contract_selector.vendor_id =  vendor.vendor_id
				LEFT JOIN phtechfull.dbo.carrier 
					ON provider_contract_selector.carrier_id = carrier.carrier_id
				LEFT JOIN PHTechFull.dbo.provider_category_assign --some old records do not have this assignment
					ON mpa.provider_category_assign_id = provider_category_assign.provider_category_assign_id
				LEFT JOIN PHTechFull.dbo.provider_category  --some old records do not have this assignment
					ON provider_category_assign.provider_category_id = provider_category.provider_category_id
				INNER JOIN PHTechFull.dbo.provider 
					ON pmap.provider_id = provider.provider_id

			where
				isnull(provider_category.provider_category_id,1) = 1	--PCP assignment only (only use if category assignment exists)
				AND provider.provider_id NOT IN ( 1088, 4312, 1167, 9980, 11350 )	--excludes MH/CD Providers
				and
				carrier.carrier_ud not in
				(
					'COIHS_CD_DJC'	--Chemical Dependency Only
					,'COIHS_MHO_DJC'	--Mental Health Only
					,'PSCS_CCO_MH'	--CCO MH'
					,'PSCS_CCOA_GORGE_CDC'	--PSCS CCOA - GORGE - Capitol Dental
					,'PSCS_CCOA_CENTRAL_CDC'	--PSCS CCOA CENTRAL - Capitol Dental
				)
				and
				txtDimBenefitPlanCode not in	--physical health
				(
					select benefitplan_ud
					from #carrier_benefitplan cbp
					where 
						cbp.carrier_ud in	--not ch or mh
						(
							'COIHS_CD_DJC'	--Chemical Dependency Only
							,'COIHS_MHO_DJC'	--Mental Health Only
							,'PSCS_CCO_MH'	--CCO MH
							,'PSCS_CCOA_GORGE_CDC'	--PSCS CCOA - GORGE - Capitol Dental
							,'PSCS_CCOA_CENTRAL_CDC'	--PSCS CCOA CENTRAL - Capitol Dental
						)
				)
			
			--chem dep only record
			Update [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
			set txtPCPVendorNumber = vendor.vendor_ud
			from [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage mc
				
				
				left join PHTechFull.dbo.member_provider_assign mpa
					on mc.txtMemberNumber = mpa.member_id
					and case when isnull(mc.datExpiration,'12/31/9999') >= GETDATE() then GETDATE() else isnull(mc.datExpiration,'12/31/9999') end between mpa.eff_date and isnull(mpa.term_date,'12/31/9999')
				LEFT JOIN phtechfull.dbo.provider_id_map pmap
					on mpa.provider_id_map_id = pmap.provider_id_map_id
				left JOIN phtechfull.dbo.provider_contract_selector 
					ON pmap.provider_id_map_id = provider_contract_selector.provider_id_map_id
					and case when isnull(mc.datExpiration,'12/31/9999') >= GETDATE() then GETDATE() else isnull(mc.datExpiration,'12/31/9999')end between provider_contract_selector.eff_date and isnull(provider_contract_selector.term_date,'12/31/9999')
				LEFT JOIN phtechfull.dbo.vendor 
				   ON provider_contract_selector.vendor_id =  vendor.vendor_id
				LEFT JOIN phtechfull.dbo.carrier 
					ON provider_contract_selector.carrier_id = carrier.carrier_id
				LEFT JOIN PHTechFull.dbo.provider_category_assign --some old records do not have this assignment
					ON mpa.provider_category_assign_id = provider_category_assign.provider_category_assign_id
				LEFT JOIN PHTechFull.dbo.provider_category  --some old records do not have this assignment
					ON provider_category_assign.provider_category_id = provider_category.provider_category_id
				INNER JOIN PHTechFull.dbo.provider 
					ON pmap.provider_id = provider.provider_id

			where
				
				carrier.carrier_ud in
				(
					'COIHS_CD_DJC'
				)
				and
				txtDimBenefitPlanCode in	--physical health
				(
					select benefitplan_ud
					from #carrier_benefitplan cbp
					where 
						cbp.carrier_ud in	--not ch or mh
						(
							'COIHS_CD_DJC'	--Chemical Dependency Only
							--,'COIHS_MHO_DJC'	--Mental Health Only
						)
				)
				
				--Mental health only record
			Update [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
			set txtPCPVendorNumber = vendor.vendor_ud
			from [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage mc
				
				
				left join PHTechFull.dbo.member_provider_assign mpa
					on mc.txtMemberNumber = mpa.member_id
					and case when isnull(mc.datExpiration,'12/31/9999') >= GETDATE() then GETDATE() else isnull(mc.datExpiration,'12/31/9999') end between mpa.eff_date and isnull(mpa.term_date,'12/31/9999')
				LEFT JOIN phtechfull.dbo.provider_id_map pmap
					on mpa.provider_id_map_id = pmap.provider_id_map_id
				left JOIN phtechfull.dbo.provider_contract_selector 
					ON pmap.provider_id_map_id = provider_contract_selector.provider_id_map_id
					and case when isnull(mc.datExpiration,'12/31/9999') >= GETDATE() then GETDATE() else isnull(mc.datExpiration,'12/31/9999')end between provider_contract_selector.eff_date and isnull(provider_contract_selector.term_date,'12/31/9999')
				LEFT JOIN phtechfull.dbo.vendor 
				   ON provider_contract_selector.vendor_id =  vendor.vendor_id
				LEFT JOIN phtechfull.dbo.carrier 
					ON provider_contract_selector.carrier_id = carrier.carrier_id
				LEFT JOIN PHTechFull.dbo.provider_category_assign --some old records do not have this assignment
					ON mpa.provider_category_assign_id = provider_category_assign.provider_category_assign_id
				LEFT JOIN PHTechFull.dbo.provider_category  --some old records do not have this assignment
					ON provider_category_assign.provider_category_id = provider_category.provider_category_id
				INNER JOIN PHTechFull.dbo.provider 
					ON pmap.provider_id = provider.provider_id

			where
				
				carrier.carrier_ud in
				(
					'COIHS_MHO_DJC'
					,'PSCS_CCO_MH'	--CCO MH
				)
				and
				txtDimBenefitPlanCode in	--physical health
				(
					select benefitplan_ud
					from #carrier_benefitplan cbp
					where 
						cbp.carrier_ud in	--not ch or mh
						(
							'COIHS_MHO_DJC'	--Mental Health Only
							,'PSCS_CCO_MH'	--CCO MH
							
						)
				)
			
			--if no PCP Vendor is assigned then set the PCP Provider assignment to NULL as not valid contract exists
			UPDATE [mephitic].dbo.tblSourcePHTECH_DimMemberCoverage
			set txtPCPNumber = NULL
			where
				txtPCPVendorNumber is NULL
			
			
			/*	--use provider contract selctor to determine vendor
			--determine member to provider to vendor pcp 
			execute [sp_INSERT_tblSourcePHT_PCP_VENDOR]
			
			--update the membercoverage table
			UPDATE 
				[mephitic].dbo.tblSourcePHTECH_DimMemberCoverage 
			SET 
				[txtPCPVendorNumber] = tblSourcePHT_MemberProviderVendorPCP.vendor
			FROM 
				mephitic.dbo.tblSourcePHT_MemberProviderVendorPCP tblSourcePHT_MemberProviderVendorPCP
			WHERE 
				tblSourcePHT_MemberProviderVendorPCP.membno = tblSourcePHTECH_DimMemberCoverage.txtMemberNumber
				and
				tblSourcePHT_MemberProviderVendorPCP.provno = tblSourcePHTECH_DimMemberCoverage.txtPCPNumber
			*/

		drop table #carrier_benefitplan
		
		END

		

	IF @src = 'QVI'
		BEGIN

			/************************************************************/

			/*					 QVI Membership Loads				*/

			/*************************************************************/
			--
			--/*  Source Tables to Use
			--							agg_qvi_demograp
			--							agg_qvi_member
			--							agg_qvi_membcovr_health
			--							agg_qvi_membprov
			--*/
			--


			/*********************QVI Dim Member Data***************************/

			TRUNCATE TABLE mephitic.DBO.tblSourceQVI_DimMember

			INSERT INTO mephitic.dbo.tblSourceQVI_DimMember

			SELECT DISTINCT
				member.membno AS [txtMemberNumber]
				,RTRIM(member.fstnam) + ' ' + isnull(rtrim(member.midnam),'') + ' ' + RTRIM(member.lstnam) as [txtFullName]
				,RTRIM(member.lstnam) as [txtLastName]
				,RTRIM(member.fstnam) as [txtFirstName]
				,isnull(rtrim(member.midnam),'') as [txtMiddleName]
				,NULL AS [txtRefNamePrefix]
				,demograp.adrln1 AS [txtMailingAddress1]
				,demograp.adrln2 as [txtMailingAddress2]
				,demograp.citycd as [txtMailingCityName]
				,demograp.stacod as [txtMailingStateName]
				,demograp.zipcod as [txtMailingZipCodeName]
				,RTRIM(demograp.citycd) + ' ' + rtrim(demograp.stacod)+ ', ' + rtrim(demograp.zipcod) AS [txtMailingCityStateZipName]
				,null as [txtMailingCountyName]
				,demograp.adrln1 AS [txtPhysicalAddress1]
				,demograp.adrln2 as [txtPhysicalddress2]
				,demograp.citycd as [txtPhysicalCityName]
				,demograp.stacod as [txtPhysicalStateName]
				,demograp.zipcod as [txtPhysicalZipCodeName]
				,RTRIM(demograp.citycd) + ' ' + rtrim(demograp.stacod)+ ', ' + rtrim(demograp.zipcod) AS [txtPhysicalCityStateZipName]
				,null as [txtPhysicalCountyName]
				,demograp.homeph as [txtHomePhoneNumber]
				,null as [txtMedicareHICNNumber]
				,demograp.socsec as [txtSocialSecurityNumber]
				,demograp.bthdat AS [datBirth]
				,demograp.dthdat AS [datDeath]
				,demograp.sexcod AS [txtRefGenderName]
				,1 as [flgMemberValidated]
				,'QVI' AS [txtDimSourceCode]

			FROM COISTEPP.DBO.agg_qvi_member member 
				LEFT JOIN COISTEPP.DBO.agg_qvi_demograp demograp 
					on member.membno = demograp.membno


			/*********************QVI Dim MemberCoverage Data***************************/
			TRUNCATE TABLE [mephitic].[dbo].[tblSourceQVI_DimMemberCoverage]

			INSERT INTO [mephitic].[dbo].[tblSourceQVI_DimMemberCoverage]

			SELECT DISTINCT
				'QVI'+CAST(membcovr.trnseq AS VARCHAR) AS [txtCoverageNumber]
				,membcovr.membno AS [txtMemberNumber]
				,membcovr.membno AS [txtMemberCardNumber]
				,membcovr.grpnum AS [txtGroupNumber]
				,membcovr.effdat as[datEffective]
				,membcovr.expdat AS [datExpiration]
				,member.subnum AS [txtSubscriberNumber]
				,member.subnum AS [txtSubscriberCardNumber]
				,demograp.hirdat AS [datHireDate]
				,membcovr.benpkg AS [txtDimBenefitPlanCode]
				,member.relcod AS [txtDimRelationshipCode]
				,membcovr.tiercd as [txtDimTierCode]
				,null as [flgStudent]
				,null as [txtDimMaritalStatusName]
				,demograp.altnum AS [txtAlternateMemberNumber]
				,CASE WHEN groups.commnt like '%COBRA%' then 'COBRA' else 'ACTIVE' END as [txtMembershipTypeName]
				,null as [txtPCPNumber]
				,1 as [flgMedical]
				,1 as [flgPharmacy]
				,0 as [flgDental]
				,1 as [flgVision]
				,1 as [flgAlternativeCare]
				,1 as [flgChiropractic]
				,null as [txtMedicaidCoverageCode]
				,null as [txtMedicaidConditionCode]
				,1 as [flgMemberCoverageValidated]
				,'QVI' as [txtDimSourceCode]
				,NULL as [txtPCPVendorNumber]	--will add later to avoid dups

			FROM COISTEPP.DBO.agg_qvi_membcovr_health membcovr
				LEFT JOIN COISTEPP.DBO.agg_qvi_member member 
						ON membcovr.membno = member.membno
				LEFT JOIN COISTEPP.DBO.agg_qvi_demograp demograp
						ON membcovr.membno = demograp.membno
				LEFT JOIN COISTEPP.dbo.qvi_groups_raw groups
						on membcovr.grpnum = groups.grpnum



			/*Adding QVI Dental/Vision MemberCoverage Records*/

			INSERT INTO [mephitic].[dbo].[tblSourceQVI_DimMemberCoverage]

			SELECT DISTINCT
				'QVI'+CAST(membcovr.trnseq AS VARCHAR) AS [txtCoverageNumber]
				,membcovr.membno AS [txtMemberNumber]
				,membcovr.membno AS [txtMemberCardNumber]
				,membcovr.grpnum AS [txtGroupNumber]
				,membcovr.effdat as [datEffective]
				,membcovr.expdat AS [datExpiration]
				,member.subnum AS [txtSubscriberNumber]
				,member.subnum AS [txtSubscriberCardNumber]
				,demograp.hirdat AS [datHireDate]
				,membcovr.benpkg AS [txtDimBenefitPlanCode]
				,member.relcod AS [txtDimRelationshipCode]
				,membcovr.tiercd as [txtDimTierCode]
				,null as [flgStudent]
				,null as [txtDimMaritalStatusName]
				,demograp.altnum AS [txtAlternateMemberNumber]
				,CASE WHEN groups.commnt like '%COBRA%' then 'COBRA' else 'ACTIVE' END as [txtMembershipTypeName]
				,null as [txtPCPNumber]
				,0 as [flgMedical]
				,0 as [flgPharmacy]
				,1 as [flgDental]
				,1 as [flgVision]
				,0 as [flgAlternativeCare]
				,0 as [flgChiropractic]
				,null as [txtMedicaidCoverageCode]
				,null as [txtMedicaidConditionCode]
				,1 as [flgMemberCoverageValidated]
				,'QVI' as [txtDimSourceCode]
				,NULL as [txtPCPVendorNumber]	--will add later to avoid dups

			FROM COISTEPP.DBO.agg_qvi_membcovr_vision membcovr
				LEFT JOIN COISTEPP.DBO.agg_qvi_member member 
						ON membcovr.membno = member.membno
				LEFT JOIN COISTEPP.DBO.agg_qvi_demograp demograp
						ON membcovr.membno = demograp.membno
				LEFT JOIN COISTEPP.dbo.qvi_groups_raw groups
						on membcovr.grpnum = groups.grpnum

			WHERE 
				(membcovr.grpnum LIKE 'CSKAR%' 
				or membcovr.grpnum LIKE 'CSPEN%' 
				OR membcovr.grpnum LIKE 'CSNOS%')
				and membcovr.expdat >= '2008-07-01 00:00:00.000'
				and membcovr.effdat <> membcovr.expdat

			/*ADDING PCP ASSIGN*/
			UPDATE 
				[mephitic].[dbo].tblSourceQVI_DimMemberCoverage
			SET 
				[txtPCPNumber] = mp.provno
			FROM 
				[COISTEPP].DBO.agg_qvi_membprov mp
			WHERE 
				[txtMemberNumber] = mp.membno
				and datExpiration BETWEEN mp.effdat and isnull(mp.expdat,'12/31/9999')

		
			/* PCP Vendor Update */

			--determine member to provider to vendor pcp 
			execute dbo.[sp_INSERT_tblSourceQVI_PCP_VENDOR]
			
			--update the membercoverage table
			UPDATE 
				[mephitic].dbo.tblSourceQVI_DimMemberCoverage 
			SET 
				[txtPCPVendorNumber] = tblSourceQVI_MemberProviderVendorPCP.vendor
			FROM 
				mephitic.dbo.tblSourceQVI_MemberProviderVendorPCP tblSourceQVI_MemberProviderVendorPCP
			WHERE 
				tblSourceQVI_MemberProviderVendorPCP.membno = tblSourceQVI_DimMemberCoverage.txtMemberNumber
				and
				tblSourceQVI_MemberProviderVendorPCP.provno = tblSourceQVI_DimMemberCoverage.txtPCPNumber
													
		
		END

	IF @src = 'QNX'
		BEGIN
			/************************************************************/

			/*					 QNXT Crosswalk Membership Loads					*/

			/*************************************************************/

			TRUNCATE TABLE mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk

			INSERT INTO mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk

			SELECT DISTINCT 
				*
			FROM
				(
				SELECT distinct 
				
					ek.carriermemid
					, member.memid
					, membno1.thevalue membno
					, membno2.thevalue membno2
					, membno3.thevalue membno3


				FROM  [PLANDATA_CLR].DBO.enrollkeys ek 
					JOIN [PLANDATA_CLR].DBO.MEMBER member 
						ON ek.memid = member.memid
					LEFT JOIN [PLANDATA_CLR].DBO.MEMBERATTRIBUTE membno1
						on member.memid = membno1.memid AND membno1.attributeid = 'C01076154'
					LEFT JOIN [PLANDATA_CLR].DBO.MEMBERATTRIBUTE membno2
						on member.memid = membno2.memid AND membno2.attributeid = 'C01076155'
					LEFT JOIN [PLANDATA_CLR].DBO.MEMBERATTRIBUTE membno3
						on member.memid = membno3.memid AND membno3.attributeid = 'C01076156'


				WHERE
					ek.planid not in 
									(
										'COBBP01',        
										'COBBP02',        
										'COBBP03',        
										'BP0004'         
									)
					AND ek.effdate <> ek.termdate
					AND ek.planid not in (SELECT planid from [PLANDATA_CLR].DBO.benefitplan where description like '%do not use%') 



				) TMP





				/************************************************************/

				/*					 QNXT  Membership Loads					*/

				/*************************************************************/

				TRUNCATE TABLE [mephitic].[dbo].[tblSourceQNXT_DimMember]

				INSERT INTO [mephitic].[dbo].[tblSourceQNXT_DimMember]

				SELECT DISTINCT 
					member.memid AS [txtMemberNumber]
					,RTRIM(ent.firstname) + ' ' + isnull(rtrim(ent.middlename),'') + ' ' + RTRIM(ent.lastname) as [txtFullName]
					,RTRIM(ent.lastname) as [txtLastName]
					,RTRIM(ent.firstname) as [txtFirstName]
					,isnull(rtrim(ent.middlename),'') as [txtMiddleName]
					,null as [txtRefNamePrefix]
					, CASE WHEN (ent.addr1 is null OR ent.addr1 = '')
							THEN ent.phyaddr1
							ELSE ent.addr1 
						END AS [txtMailingAddress1]
					,CASE WHEN (ent.addr1 is null OR ent.addr1 = '')
							THEN ent.phyaddr2
							ELSE ent.addr2
						END AS [txtMailingAddress2]
					,CASE WHEN (ent.addr1 is null OR ent.addr1 = '')
							THEN ent.phycity
							ELSE ent.city 
						END AS [txtMailingCityName]
					,CASE WHEN (ent.addr1 is null OR ent.addr1 = '')
							THEN ent.phystate
							ELSE ent.state 
						END AS [txtMailingStateName]
					,CASE WHEN (ent.addr1 is null OR ent.addr1 = '')
							THEN ent.phyzip
							ELSE ent.zip 
						END AS [txtMailingZipCodeName]
					,CASE WHEN (ent.addr1 is null OR ent.addr1 = '')
							THEN RTRIM(ent.phycity) + ' ' + RTRIM(ent.phystate) + ', ' + rtrim(ent.phyzip)
							ELSE RTRIM(ent.city) + ' ' + RTRIM(ent.state) + ', ' + rtrim(ent.zip)
						END AS [txtMailingCityStateZipName]
					,NULL AS [txtMailingCountyName]
					,ent.phyaddr1 AS [txtPhysicalAddress1]
					,ent.phyaddr2 AS [txtPhysicalddress2]
					,ent.phycity AS [txtPhysicalCityName]
					,ent.phystate  AS [txtPhysicalStateName]
					,ent.phyzip AS [txtPhysicalZipCodeName]
					,RTRIM(ent.phycity) + ' ' + RTRIM(ent.phystate) + ', ' + rtrim(ent.phyzip) AS [txtPhysicalCityStateZipName]
					,NULL AS [txtPhysicalCountyName]
					,ent.phone AS [txtHomePhoneNumber]
					,case member.memid
						when '' then null
						else hicn.thevalue 
					end AS [txtMedicareHICNNumber]
					,member.ssn AS [txtSocialSecurityNumber]
					,member.dob AS [datBirth]
					,member.deathdate AS  [datDeath]
					,member.sex AS [txtRefGenderName]
					,1 as [flgMemberValidated]
					,'QNX' as [txtDimSourceCode]

				FROM [PLANDATA_CLR].DBO.MEMBER member 
					LEFT JOIN [PLANDATA_CLR].DBO.entity ent 
						ON member.entityid = ent.entid
					LEFT JOIN 
						(

							SELECT memid, max(thevalue) as thevalue
							from [PLANDATA_CLR].DBO.MEMBERATTRIBUTE hicn 
							where attributeid = 'C01100904'
								--find the max term date to get the most current hicn if multiples exist!
								and	hicn.termdate =
								(
									select max(termdate)
									from [PLANDATA_CLR].DBO.MEMBERATTRIBUTE hicnMaxDate
									where 
										hicnMaxDate.memid = hicn.memid
										and
										hicnMaxDate.attributeid = 'C01100904'
								)
							group by memid


							union

							--picking up hicns as membno from conversion not converted as hicns
							select DISTINCT memid, max(rtrim(thevalue)) 
							from [PLANDATA_CLR].DBO.memberattribute 
							where attributeid = 'C01076154' 
								and memid not in (	select memid 
													from [PLANDATA_CLR].DBO.memberattribute 
													where attributeid = 'C01100904'
												 )
								--format of hicn 9digits folled by a-z
								and thevalue like '_________[a-z]%'
							group by memid


			
						) hicn
					
						on member.memid = hicn.memid


				TRUNCATE TABLE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]

				INSERT INTO [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]


				SELECT * FROM 
				(

				SELECT DISTINCT 
					'QNX'+CAST(ek.enrollid AS VARCHAR) AS [txtCoverageNumber]
					,member.memid AS [txtMemberNumber]
					,ek.carriermemid AS [txtMemberCardNumber]
					,ek.eligibleorgid AS [txtGroupNumber]
					,ek.effdate AS [datEffective]
					,ek.termdate AS [datExpiration]
					,ek.insuredid AS [txtSubscriberNumber]
					,CASE WHEN ek.memid = ek.insuredid
							then ek.carriermemid
						else
							subscriber.carriermemid 
						end AS [txtSubscriberCardNumber]
					,ek.hiredate AS [datHireDate]
					,ek.planid AS [txtDimBenefitPlanCode]
					,ek.enrolltype as [txtDimRelationshipCode]
					,CASE WHEN ek.ratecode is not null 
								and ek.ratecode NOT IN ('','DEFAULT')
						THEN ek.ratecode
						ELSE ec.ratecode 
					 END AS [txtDimTierCode]
					,CASE WHEN studentstatus.memid IS NOT NULL THEN 1
							ELSE 0
						END AS [flgStudent]
					,member.marital AS [txtDimMaritalStatusName]
							-- W = Widowed, M = Married, S = Single, '' = Unknown, D = Divorced
					,NULL AS [txtAlternateMemberNumber]
				  ,CASE 
						  WHEN orgpolicydesc like '%cobra members%'
							 OR (orgpolicydesc Like '%cobra%' and orgpolicydesc NOT LIKE '%active%')
							 OR (policynum like '%continuation%' )
						  THEN 'COBRA'
						  ELSE 'ACTIVE'
					 END as [txtMembershipTypeName]
					---- Removed AJS 10/5/2009
					--,CASE WHEN op.orgpolicydesc like '%COBRA%' THEN 'COBRA'
					--	ELSE 'ACTIVE'
					--	END AS [txtMembershipTypeName]
					, pcpProvider.provid AS [txtPCPNumber]
					,1 as [flgMedical]
					,null as [flgPharmacy]
					,CASE WHEN dental.riderid is not null then 1 else 0 end as [flgDental]
					,CASE WHEN vision.riderid is not null then 1 else 0 end as [flgVision]
					,CASE WHEN altcare.riderid is not null then 1 else 0 end as [flgAlternativeCare]
					,CASE WHEN altcare.riderid is not null then 1 else 0 end as [flgChiropractic]
					,null as [txtMedicaidCoverageCode]
					,null as [txtMedicaidConditionCode]
					,1 as [flgMemberCoverageValidated]
					,'QNX' as [txtDimSourceCode]
					,pcpvendor.provid as [txtPCPVendorNumber]	--2010-10-11 (jrh): adding for Medical Home program

				FROM 
					PLANDATA_CLR.DBO.ENROLLKEYS ek
					LEFT JOIN PLANDATA_CLR.DBO.member member 
						on member.memid = ek.memid
					left join 
						(
							SELECT enrollid
									, max(ratecode) as ratecode
							from PLANDATA_CLR.DBO.enrollcoverage
							where ratecode <> 'default'
							group by ENROLLID
						) ec
						on ec.enrollid = ek.enrollid

					LEFT JOIN PLANDATA_CLR.DBO.enrollkeys subscriber ON ek.insuredid = subscriber.memid
							and ek.eligibleorgid = subscriber.eligibleorgid
							and subscriber.enrolltype = 'i'
							and ek.effdate between subscriber.effdate and subscriber.termdate
							and subscriber.segtype = 'INT'       -- ADD : include only internal coverages   
					LEFT OUTER JOIN PLANDATA_CLR.DBO.studentstatus studentstatus 
						ON studentstatus.memid = ek.memid
						and ek.termdate between studentstatus.effdate and studentstatus.termdate
					left JOIN PLANDATA_CLR.DBO.memberpcp memberpcp 
						ON ek.enrollid = memberpcp.enrollid
						--and ek.termdate between memberpcp.effdate and memberpcp.termdate
						--jrh (2011-09-06): updated join so that any segment can be pulled (ones that term in the future but not 12/31/2078 where not being listed)
						and memberpcp.termdate >= ek.effdate and memberpcp.effdate <= ek.termdate
						and memberpcp.termdate > memberpcp.effdate
						and pcptype = 'pcp'
						--jrh (2011-09-06): ensures only the most current pcp tie is pulled
						and memberpcp.termdate =
						(
							select max(memberpcpSub.termdate)
							from PLANDATA_CLR.DBO.memberpcp memberpcpSub
							where 
								ek.enrollid = memberpcpSub.enrollid
								and memberpcpSub.termdate >= ek.effdate and memberpcpSub.effdate <= ek.termdate
								and memberpcpSub.pcptype = 'pcp'
								and memberpcpSub.termdate > memberpcpSub.effdate
								
								
						)
						--2011-09-06 (jrh): if more than one pcp record exists with the same pcp term date then pull the one most recently updated
						and memberpcp.lastupdate =
						(
							select max(pcpLastUpdate.lastupdate)
							from PLANDATA_CLR.DBO.memberpcp pcpLastUpdate
							where 
								memberpcp.enrollid = pcpLastUpdate.enrollid
								and memberpcp.termdate = pcpLastUpdate.termdate
								and pcpLastUpdate.pcptype = 'pcp'
								and pcpLastUpdate.termdate > pcpLastUpdate.effdate
						)
						/*
						--jrh (2010-09-01): if more than 1 pcp exists for the given segment then don't list any!
						and 1 =
						(
							select count(*)
							from PLANDATA_CLR.DBO.memberpcp memberpcpSub
							where 
								ek.enrollid = memberpcpSub.enrollid
								and ek.termdate between memberpcpSub.effdate and memberpcpSub.termdate
								and memberpcpSub.pcptype = 'pcp'
						)
						*/
					
					left JOIN PLANDATA_CLR.DBO.affiliation affiliation 
						on memberpcp.affiliationid = affiliation.affiliationid
					
					left join PLANDATA_CLR.DBO.provider pcpprovider
						on pcpprovider.provid = affiliation.provid
					
					--2010-10-11 (jrh): adds in associated vendor
					left join PLANDATA_CLR.DBO.provider pcpvendor
						on pcpvendor.provid = affiliation.affiliateid 
					
					left join PLANDATA_CLR.DBO.orgpolicy op 
							on ek.orgpolicyid = op.orgpolicyid
					left join PLANDATA_CLR.DBO.enrollrider ALTCARE
						on ek.enrollid = altcare.enrollid AND ALTCARE.riderid in	(
																						'RDR10000014',    
																						'RDR10000016',    
																						'RDR10000017',    
																						'RDR10000018'    
																					)

					left join PLANDATA_CLR.DBO.enrollrider VISION
						on ek.enrollid = VISION.enrollid AND VISION.riderid in	(
																					'RDR10000010'  
																				)
					left join PLANDATA_CLR.DBO.enrollrider DENTAL
						on ek.enrollid = DENTAL.enrollid AND DENTAL.riderid in	(
																					'RDR10000011'  
																				)
					WHERE 

						ek.segtype = 'INT'
				--		ek.termdate > '12/31/2006' 
						and
						ek.planid not in 
										(
											'COBBP01',        
											'COBBP02',        
											'COBBP03',        
											'BP0004'         
										)
						AND ek.effdate <> ek.termdate
						AND ek.planid not in	
											(
												SELECT planid 
												from [PLANDATA_CLR].DBO.benefitplan 
												where description like '%do not use%'
											) 


				) tmp


		--adding records on claims not in coverage table that are needed  -- added 3/19/2009 ajs  due to claims issues
		INSERT INTO [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]

			SELECT * FROM 
				(
				SELECT DISTINCT 
					'QNX'+CAST(ek.enrollid AS VARCHAR) AS [txtCoverageNumber]
					,member.memid AS [txtMemberNumber]
					,ek.carriermemid AS [txtMemberCardNumber]
					,ek.eligibleorgid AS [txtGroupNumber]
					,ek.effdate AS [datEffective]
					,ek.termdate AS [datExpiration]
					,ek.insuredid AS [txtSubscriberNumber]
					,CASE WHEN ek.memid = ek.insuredid
							then ek.carriermemid
						else
							subscriber.carriermemid 
						end AS [txtSubscriberCardNumber]
					,ek.hiredate AS [datHireDate]
					,ek.planid AS [txtDimBenefitPlanCode]
					,ek.enrolltype as [txtDimRelationshipCode]
					,CASE WHEN ek.ratecode is not null 
								and ek.ratecode NOT IN ('','DEFAULT')
						THEN ek.ratecode
						ELSE ec.ratecode 
					 END AS [txtDimTierCode]
					,CASE WHEN studentstatus.memid IS NOT NULL THEN 1
							ELSE 0
						END AS [flgStudent]
					,member.marital AS [txtDimMaritalStatusName]
							-- W = Widowed, M = Married, S = Single, '' = Unknown, D = Divorced
					,NULL AS [txtAlternateMemberNumber]
					,CASE 
						  WHEN orgpolicydesc like '%cobra members%'
							 OR (orgpolicydesc Like '%cobra%' and orgpolicydesc NOT LIKE '%active%')
							 OR (policynum like '%continuation%' )
						  THEN 'COBRA'
						  ELSE 'ACTIVE'
					 END as [txtMembershipTypeName]
					---- Removed AJS 10/5/2009
					--,CASE WHEN op.orgpolicydesc like '%COBRA%' THEN 'COBRA'
					--	ELSE 'ACTIVE'
					--	END AS [txtMembershipTypeName]
					, pcpProvider.provid AS [txtPCPNumber]
					,1 as [flgMedical]
					,null as [flgPharmacy]
					,CASE WHEN dental.riderid is not null then 1 else 0 end as [flgDental]
					,CASE WHEN vision.riderid is not null then 1 else 0 end as [flgVision]
					,CASE WHEN altcare.riderid is not null then 1 else 0 end as [flgAlternativeCare]
					,CASE WHEN altcare.riderid is not null then 1 else 0 end as [flgChiropractic]
					,null as [txtMedicaidCoverageCode]
					,null as [txtMedicaidConditionCode]
					,1 as [flgMemberCoverageValidated]
					,'QNX' as [txtDimSourceCode]
					,pcpvendor.provid as [txtPCPVendorNumber]	--2010-10-11 (jrh): adding for Medical Home program

				FROM 
					PLANDATA_CLR.DBO.ENROLLKEYS ek
					LEFT JOIN PLANDATA_CLR.DBO.member member 
						on member.memid = ek.memid
					left join 
						(
							SELECT enrollid
									, max(ratecode) as ratecode
							from PLANDATA_CLR.DBO.enrollcoverage
							where ratecode <> 'default'
							group by ENROLLID
						) ec
						on ec.enrollid = ek.enrollid

					LEFT JOIN PLANDATA_CLR.DBO.enrollkeys subscriber ON ek.insuredid = subscriber.memid
							and ek.eligibleorgid = subscriber.eligibleorgid
							and subscriber.enrolltype = 'i'
							and ek.effdate between subscriber.effdate and subscriber.termdate
							and subscriber.segtype = 'INT'       -- ADD : include only internal coverages   
					LEFT OUTER JOIN PLANDATA_CLR.DBO.studentstatus studentstatus 
						ON studentstatus.memid = ek.memid
						and ek.termdate between studentstatus.effdate and studentstatus.termdate
					left JOIN PLANDATA_CLR.DBO.memberpcp memberpcp 
						ON ek.enrollid = memberpcp.enrollid
						--and ek.termdate between memberpcp.effdate and memberpcp.termdate
						--jrh (2011-09-06): updated join so that any segment can be pulled (ones that term in the future but not 12/31/2078 where not being listed)
						and memberpcp.termdate >= ek.effdate and memberpcp.effdate <= ek.termdate
						and memberpcp.termdate > memberpcp.effdate
						and pcptype = 'pcp'
						--jrh (2011-09-06): ensures only the most current pcp tie is pulled
						and memberpcp.termdate =
						(
							select max(memberpcpSub.termdate)
							from PLANDATA_CLR.DBO.memberpcp memberpcpSub
							where 
								ek.enrollid = memberpcpSub.enrollid
								and memberpcpSub.termdate >= ek.effdate and memberpcpSub.effdate <= ek.termdate
								and memberpcpSub.pcptype = 'pcp'
								and memberpcpSub.termdate > memberpcpSub.effdate
								
								
						)
						--2011-09-06 (jrh): if more than one pcp record exists with the same pcp term date then pull the one most recently updated
						and memberpcp.lastupdate =
						(
							select max(pcpLastUpdate.lastupdate)
							from PLANDATA_CLR.DBO.memberpcp pcpLastUpdate
							where 
								memberpcp.enrollid = pcpLastUpdate.enrollid
								and memberpcp.termdate = pcpLastUpdate.termdate
								and pcpLastUpdate.termdate > pcpLastUpdate.effdate
						)
						/*
						--jrh (2010-09-01): if more than 1 pcp exists for the given segment then don't list any!
						and 1 =
						(
							select count(*)
							from PLANDATA_CLR.DBO.memberpcp memberpcpSub
							where 
								ek.enrollid = memberpcpSub.enrollid
								and ek.termdate between memberpcpSub.effdate and memberpcpSub.termdate
								and memberpcpSub.pcptype = 'pcp'
						)
						*/
					left JOIN PLANDATA_CLR.DBO.affiliation affiliation 
						on memberpcp.affiliationid = affiliation.affiliationid
					left join PLANDATA_CLR.DBO.provider pcpprovider
						on pcpprovider.provid = affiliation.provid
						
					--2010-10-11 (jrh): adds in associated vendor
					left join PLANDATA_CLR.DBO.provider pcpvendor
						on pcpvendor.provid = affiliation.affiliateid 
					
					
					left join PLANDATA_CLR.DBO.orgpolicy op 
							on ek.orgpolicyid = op.orgpolicyid
					left join PLANDATA_CLR.DBO.enrollrider ALTCARE
						on ek.enrollid = altcare.enrollid AND ALTCARE.riderid in	(
																						'RDR10000014',    
																						'RDR10000016',    
																						'RDR10000017',    
																						'RDR10000018'    
																					)

					left join PLANDATA_CLR.DBO.enrollrider VISION
						on ek.enrollid = VISION.enrollid AND VISION.riderid in	(
																					'RDR10000010'  
																				)
					left join PLANDATA_CLR.DBO.enrollrider DENTAL
						on ek.enrollid = DENTAL.enrollid AND DENTAL.riderid in	(
																					'RDR10000011'  
																				)
					
					--inner join includes only recrods from claims that are needed
					JOIN plandata_clr.dbo.claim claim
						ON claim.enrollid = ek.enrollid

					--excluding anything already in table
					left join [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]  MC
							on mc.txtcoveragenumber collate SQL_Latin1_General_CP1_CI_AS = 'QNX'+CAST(ek.enrollid AS VARCHAR)


					WHERE 
					mc.txtcoveragenumber is null
						and ek.enrollid <> ''



				) tmp


			/*Begin Pharmacy Flag Matching*/
					UPDATE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]
					SET [flgPharmacy] = 0
					FROM [mephitic].dbo.tblCrossBenefitPlanCoverage
					WHERE [txtDimBenefitPlanCode] = BenefitPlanCode
						and Rxcoverage = 'N'

					UPDATE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]
					SET [flgPharmacy] = 0
					FROM [mephitic].dbo.tblCrossGroupCoverage
					WHERE [txtGroupNumber] = gROUPNUMBER
						and Rxcoverage = 'n'

				


					/*  Updatede 20100331 by AJS to include pers and new benefit plan id's */  
					--setting non-part d plans to No for Rx
					UPDATE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]
					SET [flgPharmacy] = 0
					FROM plandata_clr.dbo.benefitplan
					
					WHERE 					
						txtDimBenefitPlanCode IN 	
						(
							'BPL100251', --PERS Traditional
							'BPL100042', --Traditional Plan  
							'BPL100043', --Value Plan      
							'BPL100785', --Value (HMO)    	
							'BPL100781', --PERS Traditional (HMO)     	
							'BPL100783'  --Traditional (HMO-POS) 

						)

					/*  Removed 20100331 and replaced by above statement  */
					----setting non-part d plans to No for Rx
					--UPDATE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]
					--SET [flgPharmacy] = 0
					--FROM plandata_clr.dbo.benefitplan
					
					--WHERE planid COLLATE SQL_Latin1_General_CP1_CI_AS = txtdimbenefitplancode
					--			and description in 
					--						('Traditional Plan','Value Plan')




					--flagging the rest of members as having RX
					UPDATE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]
					SET [flgPharmacy] = 1
					WHERE [FLGPHARMACY] IS NULL


			/*End Pharmacy Flag Matching*/


			/*Begin AltCare Flag Matching*/

					--set altcare bene's if have a flag in benefit plan lookup or group lookup
					UPDATE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]
					SET [flgAlternativeCare] = 1
						, flgChiropractic = 1
					FROM [mephitic].dbo.tblCrossBenefitPlanCoverage
					WHERE [txtDimBenefitPlanCode] = BenefitPlanCode
						and AltCareCoverage = 'Y'


					UPDATE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]
					SET [flgAlternativeCare] = 1
						, flgChiropractic = 1
					FROM [mephitic].dbo.tblCrossGroupCoverage
					WHERE [txtGroupNumber] = Groupnumber
						and AltCareCoverage = 'Y'
						and ([flgAlternativeCare] = 0 or flgChiropractic = 0)

			/*Begin AltCare Flag Matching*/

			/*Begin Chiro Flag Matching*/

					--set chiro bene's if have a flag in benefit plan lookup or group lookup
					UPDATE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]
					SET flgChiropractic = 1
					FROM [mephitic].dbo.tblCrossBenefitPlanCoverage
					WHERE [txtDimBenefitPlanCode] = BenefitPlanCode
						and ChiroCoverage = 'Y'


					UPDATE [mephitic].[dbo].[tblSourceQNXT_DimMemberCoverage]
					SET flgChiropractic = 1
					FROM [mephitic].dbo.tblCrossGroupCoverage
					WHERE [txtGroupNumber] = Groupnumber
						and ChiroCoverage = 'Y'
						and flgChiropractic = 0


			/*End Chiro Flag Matching*/



		--added 2010-12-07 (jrh): better way to id MA PPO members
		PRINT '**************FIND all medicare PPO members and update their records with correct group  **********'

				select DISTINCT
					'QNX'+CAST(enrollid AS VARCHAR) AS coverageid
				INTO 
					#tmpMedicarePPOMembers
				from 
					PLANDATA_CLR.DBO.enrollkeys 
				WHERE 
					programid  = 'PGM1000046'	--Medicare PPO                                                


				update mephitic.DBO.tblSourceQNXT_DimMemberCoverage
				SET txtGroupNumber = 'ELG1006191-PPO'
				FROM #tmpMedicarePPOMembers #tmpMedicarePPOMembers
				WHERE txtCoverageNumber collate SQL_Latin1_General_Pref_CP1_CI_AS = coverageid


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

				update mephitic.DBO.tblSourceQNXT_DimMemberCoverage
				SET txtGroupNumber = 'ELG1006191-HMO'
				FROM #tmpMedicareHMOMembers #tmpMedicareHMOMembers
				WHERE txtCoverageNumber collate SQL_Latin1_General_Pref_CP1_CI_AS = coverageid


				DROP TABLE 
					#tmpMedicareHMOMembers



		END








END
GO


