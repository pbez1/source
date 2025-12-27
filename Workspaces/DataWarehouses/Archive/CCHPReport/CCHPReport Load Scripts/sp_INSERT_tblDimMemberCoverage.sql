USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblDimMemberCoverage]    Script Date: 03/18/2009 10:03:02 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblDimMemberCoverage]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblDimMemberCoverage]

--execute [sp_INSERT_tblDimMemberCoverage]
-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--									Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
--	2013-03-01		James Hanson	Commented out the dateeff <> dateexp on the PHtech load... this will be handled in staging... issues are caused if handled this late in the process
--
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblDimMemberCoverage] 

AS
BEGIN

TRUNCATE TABLE tblDimMemberCoverage

	INSERT INTO tblDimMemberCoverage

		/*************************************************************************************

		Loading our COIHS Population


		*************************************************************************************/

		/********************PHTECH Data Load*******************/
		SELECT DISTINCT 
			[txtCoverageNumber] as [txtCoverageNumber]
			,null as sysdimmemberid
			,[txtMemberNumber] as [txtMemberNumber]
			,[txtMemberCardNumber] as [txtMemberCardNumber]
			,[txtGroupNumber] as [txtGroupNumber]
			,null as [sysDimGroupId]
			--COI RECORDS WILL BE ACCURATE BEFORE THIS DATE AND WILL TIE TO CLAIMS BETTER
			,CASE 
				WHEN [datEffective] < '1/1/2007'
				then '1/1/2007'
				else [datEffective]
			 END as [datEffective]
			,[datExpiration] as [datExpiration]
			,[txtSubscriberNumber] as [txtSubscriberNumber]
			,[txtSubscriberCardNumber] as [txtSubscriberCardNumber]
			,[datHireDate] as [datHireDate]
			,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
			,null as [sysDimBenefitPlanId]
			,[txtDimRelationshipCode] as [txtDimRelationshipCode]
			,null as [sysDimRelationshipId]
			,[txtDimTierCode] as [txtDimTierCode]
			,null as [sysDimTierId]
			,[flgStudent][flgStudent]
			,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
			,null as [sysDimMaritalStatusId]
			,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
			,[txtMembershipTypeName] as [txtMembershipTypeName]
			,[txtPCPNumber] as [txtPCPNumber]
			,null as [sysDimProviderIdPCP]
			,[flgMedical] as [flgMedical]
			,[flgPharmacy] as [flgPharmacy]
			,[flgDental] as [flgDental]
			,[flgVision] as [flgVision]
			,[flgAlternativeCare] as [flgAlternativeCare]
			,[flgChiropractic] as [flgChiropractic]
			,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
			,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
			,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
			, null, null, null, null, null, null, null, null, null, null
			, null, null, null, null, null, null, null, null, null, null
			, null, null, null, null, null, null, null, null, null, null
			, null, null, 'PHT', null, 'PHT'
			,[txtPCPVendorNumber] as [txtPCPVendorNumber]
			,null as [sysDimVendorIdPCP]
		--	,[txtFullName] as [txtFullName]
		--	,[txtLastName] as [txtLastName]
		--	,[txtFirstName] as [txtFirstName]
		--	,[txtMiddleName] as [txtMiddleName]
		--	,null as [sysPersonId]
		--	,[txtRefNamePrefix] as [txtRefNamePrefix]
		--	,null as [sysRefNamePrefixId]
		--	,null as [sysGeoGeographyIdMailing]
		--	,[txtMailingAddress1] as [txtMailingAddress1]
		--	,[txtMailingAddress2] as [txtMailingAddress2]
		--	,[txtMailingCityName] as [txtMailingCityName]
		--	,[txtMailingStateName] as [txtMailingStateName]
		--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
		--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
		--	,[txtMailingCountyName] as [txtMailingCountyName]
		--	,null as [sysGeoGeographyIdPhysical]
		--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
		--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
		--	,[txtPhysicalCityName] as [txtPhysicalCityName]
		--	,[txtPhysicalStateName] as [txtPhysicalStateName]
		--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
		--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
		--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
		--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
		--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
		--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
		--	,[datBirth] as [datBirth]
		--	,[datDeath] as [datDeath]
		--	,[txtRefGenderName] as [txtRefGenderName]
		--	,null as [sysRefGenderId]
		--	,[flgMemberValidated] as [flgMemberValidated]
		--	,null as [sysDimSourceId]
		--	,[txtDimSourceCode] as [txtDimSourceCode]
		--	,null as [sysDimSourceIdActual]
		--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]

		FROM mephitic.dbo.tblSourcePHTECH_DimMemberCoverage
		--Don't need old stuff since pulling COI data
		WHERE datExpiration >= '1/1/2007'
			--and dateffective <> datexpiration



--
--
--/********************PHTECH Data Load*******************/
--/*
--This will load members who are on claims in 2006 but have no
--associated record in coistepp but do have one in phtech, possibly
--a retro enroll
--**********************************************************/
--
--
--	INSERT INTO tblDimMemberCoverage
--
--
--		SELECT DISTINCT 
--			[txtCoverageNumber] as [txtCoverageNumber]
--			,null as sysdimmemberid
--			,[txtMemberNumber] as [txtMemberNumber]
--			,[txtMemberCardNumber] as [txtMemberCardNumber]
--			,[txtGroupNumber] as [txtGroupNumber]
--			,null as [sysDimGroupId]
--			,[datEffective] as [datEffective]
--			,[datExpiration] as [datExpiration]
--			,[txtSubscriberNumber] as [txtSubscriberNumber]
--			,[txtSubscriberCardNumber] as [txtSubscriberCardNumber]
--			,[datHireDate] as [datHireDate]
--			,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
--			,null as [sysDimBenefitPlanId]
--			,[txtDimRelationshipCode] as [txtDimRelationshipCode]
--			,null as [sysDimRelationshipId]
--			,[txtDimTierCode] as [txtDimTierCode]
--			,null as [sysDimTierId]
--			,[flgStudent][flgStudent]
--			,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
--			,null as [sysDimMaritalStatusId]
--			,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
--			,[txtMembershipTypeName] as [txtMembershipTypeName]
--			,[txtPCPNumber] as [txtPCPNumber]
--			,null as [sysDimProviderIdPCP]
--			,[flgMedical] as [flgMedical]
--			,[flgPharmacy] as [flgPharmacy]
--			,[flgDental] as [flgDental]
--			,[flgVision] as [flgVision]
--			,[flgAlternativeCare] as [flgAlternativeCare]
--			,[flgChiropractic] as [flgChiropractic]
--			,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
--			,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
--			,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
--			, null, null, null, null, null, null, null, null, null, null
--			, null, null, null, null, null, null, null, null, null, null
--			, null, null, null, null, null, null, null, null, null, null
--			, null, null, 'PHT', null, 'PHT'
--		--	,[txtFullName] as [txtFullName]
--		--	,[txtLastName] as [txtLastName]
--		--	,[txtFirstName] as [txtFirstName]
--		--	,[txtMiddleName] as [txtMiddleName]
--		--	,null as [sysPersonId]
--		--	,[txtRefNamePrefix] as [txtRefNamePrefix]
--		--	,null as [sysRefNamePrefixId]
--		--	,null as [sysGeoGeographyIdMailing]
--		--	,[txtMailingAddress1] as [txtMailingAddress1]
--		--	,[txtMailingAddress2] as [txtMailingAddress2]
--		--	,[txtMailingCityName] as [txtMailingCityName]
--		--	,[txtMailingStateName] as [txtMailingStateName]
--		--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
--		--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
--		--	,[txtMailingCountyName] as [txtMailingCountyName]
--		--	,null as [sysGeoGeographyIdPhysical]
--		--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
--		--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
--		--	,[txtPhysicalCityName] as [txtPhysicalCityName]
--		--	,[txtPhysicalStateName] as [txtPhysicalStateName]
--		--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
--		--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
--		--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
--		--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
--		--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
--		--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
--		--	,[datBirth] as [datBirth]
--		--	,[datDeath] as [datDeath]
--		--	,[txtRefGenderName] as [txtRefGenderName]
--		--	,null as [sysRefGenderId]
--		--	,[flgMemberValidated] as [flgMemberValidated]
--		--	,null as [sysDimSourceId]
--		--	,[txtDimSourceCode] as [txtDimSourceCode]
--		--	,null as [sysDimSourceIdActual]
--		--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]
--
--		
--		FROM mephitic.dbo.tblSourcePHTECH_DimMemberCoverage
--
--		WHERE txtcoveragenumber IN 
--				(
--				select DISTINCT sysdimmembercoverageid from 
--				mephitic.dbo.tblSourcePHTECH_FactClaimLine
--				where sysdimcalendaridservice between '1/1/2006' and '12/31/2006'
--				and sysdimmembercoverageid not like 'coi%'
--				)
--			and datexpiration < '1/1/2007'





INSERT INTO tblDimMemberCoverage



		/********************coi medicaid Data Load*******************/
		SELECT DISTINCT 
			[txtCoverageNumber] as [txtCoverageNumber]
			,null as sysdimmemberid
			,coalesce(e.member_id,[txtMemberNumber]) as [txtMemberNumber]
			--this was added 2/18/09 ajs
			,CASE 
				WHEN txtAlternateMemberNumber LIKE '[a-z][a-z]%' 
				THEN txtAlternateMemberNumber
				ELSE txtmembercardnumber
			end as [txtMemberCardNumber]
--			,[txtMemberCardNumber] as [txtMemberCardNumber]
			,[txtGroupNumber] as [txtGroupNumber]
			,null as [sysDimGroupId]
			--COI RECORDS WILL BE ACCURATE BEFORE THIS DATE AND WILL TIE TO CLAIMS BETTER
			,[datEffective] as [datEffective]
			,[datExpiration] as [datExpiration]
			,coalesce(e.member_id,[txtSubscriberNumber]) as [txtSubscriberNumber]
			,[txtSubscriberCardNumber] as [txtSubscriberCardNumber]
			,[datHireDate] as [datHireDate]
			,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
			,null as [sysDimBenefitPlanId]
			,[txtDimRelationshipCode] as [txtDimRelationshipCode]
			,null as [sysDimRelationshipId]
			,[txtDimTierCode] as [txtDimTierCode]
			,null as [sysDimTierId]
			,[flgStudent][flgStudent]
			,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
			,null as [sysDimMaritalStatusId]
			,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
			,[txtMembershipTypeName] as [txtMembershipTypeName]
			,[txtPCPNumber] as [txtPCPNumber]
			,null as [sysDimProviderIdPCP]
			,[flgMedical] as [flgMedical]
			,[flgPharmacy] as [flgPharmacy]
			,[flgDental] as [flgDental]
			,[flgVision] as [flgVision]
			,[flgAlternativeCare] as [flgAlternativeCare]
			,[flgChiropractic] as [flgChiropractic]
			,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
			,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
			,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
			, null, null, null, null, null, null, null, null, null, null
			, null, null, null, null, null, null, null, null, null, null
			, null, null, null, null, null, null, null, null, null, null
			, null, null, 'COI', null, 'COI'
			,[txtPCPVendorNumber] as [txtPCPVendorNumber]
			,null as [sysDimVendorIdPCP]
		--	,[txtFullName] as [txtFullName]
		--	,[txtLastName] as [txtLastName]
		--	,[txtFirstName] as [txtFirstName]
		--	,[txtMiddleName] as [txtMiddleName]
		--	,null as [sysPersonId]
		--	,[txtRefNamePrefix] as [txtRefNamePrefix]
		--	,null as [sysRefNamePrefixId]
		--	,null as [sysGeoGeographyIdMailing]
		--	,[txtMailingAddress1] as [txtMailingAddress1]
		--	,[txtMailingAddress2] as [txtMailingAddress2]
		--	,[txtMailingCityName] as [txtMailingCityName]
		--	,[txtMailingStateName] as [txtMailingStateName]
		--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
		--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
		--	,[txtMailingCountyName] as [txtMailingCountyName]
		--	,null as [sysGeoGeographyIdPhysical]
		--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
		--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
		--	,[txtPhysicalCityName] as [txtPhysicalCityName]
		--	,[txtPhysicalStateName] as [txtPhysicalStateName]
		--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
		--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
		--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
		--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
		--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
		--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
		--	,[datBirth] as [datBirth]
		--	,[datDeath] as [datDeath]
		--	,[txtRefGenderName] as [txtRefGenderName]
		--	,null as [sysRefGenderId]
		--	,[flgMemberValidated] as [flgMemberValidated]
		--	,null as [sysDimSourceId]
		--	,[txtDimSourceCode] as [txtDimSourceCode]
		--	,null as [sysDimSourceIdActual]
		--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]

		FROM mephitic.dbo.tblSourceCOI_DimMemberCoverage

			-- added max on member id due to dupes in source data 1/29/2010 ajs
			LEFT JOIN 
				(
					select distinct 
						max(cast(m.member_id as varchar)) as member_id, 
						e.eligibility_ud
					FROM 
						PHTECHFULL.dbo.member m 
						join PHTECHFULL.dbo.eligibility e
							ON m.member_id = e.member_id
					GROUP BY e.eligibility_ud
				) e ON


			--LEFT JOIN 
			--	(select distinct cast(m.member_id as varchar) as member_id, e.eligibility_ud
			--	FROM PHTECHFULL.dbo.member m 
			--	join PHTECHFULL.dbo.eligibility e
			--		ON m.member_id = e.member_id
			--	) e ON
--				e.eligibility_ud = tblSourceCOI_DimMemberCoverage.txtmembernumber
				--new join to pick up dual members here below, still don't have feasible way to tie back to medicare member
				-- but at least this will pull these across and tie them to phtech member id's.  
				e.eligibility_ud = CASE 
										WHEN txtAlternateMemberNumber LIKE '[a-z][a-z]%' 
										THEN txtAlternateMemberNumber
										ELSE txtmembercardnumber
									end
		WHERE 
			--datExpiration >= '1/1/2005'
			--and 
			dateffective <> datexpiration
			and [txtDimTierCode] = 'SNGL'
			AND 
				([txtmembernumber] like '[a-z][a-z]%' or txtalternatemembernumber like '[a-z][a-z]%')



/*************************************************************************************

Loading our Dental Vision TPA Population

*************************************************************************************/

	/*Loading Data Not Converted to Qnxt, Dental Vision TPA's who went to QVI
	, terming records 6/30 as qvi has new record/id for each member */


	INSERT INTO tblDimMemberCoverage

	SELECT DISTINCT 

		[txtCoverageNumber] as [txtCoverageNumber]
		,null as sysdimmemberid
		,coalesce(xc.qvi_id,[txtMemberNumber]) as [txtMemberNumber]
		,[txtMemberCardNumber] as [txtMemberCardNumber]
		,[txtGroupNumber] as [txtGroupNumber]
		,null as [sysDimGroupId]
		,[datEffective] as [datEffective]
		,CASE 
			WHEN datExpiration > '2008-06-30 23:59:59.000'
			THEN '2008-06-30 23:59:59.000'
			ELSE [datExpiration] 
		 END as [datExpiration]
		,[txtSubscriberNumber] as [txtSubscriberNumber]
		,[txtSubscriberCardNumber] as [txtSubscriberCardNumber]
		,[datHireDate] as [datHireDate]
		,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
		,null as [sysDimBenefitPlanId]
		,[txtDimRelationshipCode] as [txtDimRelationshipCode]
		,null as [sysDimRelationshipId]
		,[txtDimTierCode] as [txtDimTierCode]
		,null as [sysDimTierId]
		,[flgStudent][flgStudent]
		,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
		,null as [sysDimMaritalStatusId]
		,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
		,[txtMembershipTypeName] as [txtMembershipTypeName]
		,[txtPCPNumber] as [txtPCPNumber]
		,null as [sysDimProviderIdPCP]
		,[flgMedical] as [flgMedical]
		,[flgPharmacy] as [flgPharmacy]
		,[flgDental] as [flgDental]
		,[flgVision] as [flgVision]
		,[flgAlternativeCare] as [flgAlternativeCare]
		,[flgChiropractic] as [flgChiropractic]
		,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
		,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
		,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
		, null, null, null, null, null, null, null, null, null, null
		, null, null, null, null, null, null, null, null, null, null
		, null, null, null, null, null, null, null, null, null, null
		, null, null, 'COI', null, 'COI'
		,[txtPCPVendorNumber] as [txtPCPVendorNumber]
			,null as [sysDimVendorIdPCP]
	--	,[txtFullName] as [txtFullName]
	--	,[txtLastName] as [txtLastName]
	--	,[txtFirstName] as [txtFirstName]
	--	,[txtMiddleName] as [txtMiddleName]
	--	,null as [sysPersonId]
	--	,[txtRefNamePrefix] as [txtRefNamePrefix]
	--	,null as [sysRefNamePrefixId]
	--	,null as [sysGeoGeographyIdMailing]
	--	,[txtMailingAddress1] as [txtMailingAddress1]
	--	,[txtMailingAddress2] as [txtMailingAddress2]
	--	,[txtMailingCityName] as [txtMailingCityName]
	--	,[txtMailingStateName] as [txtMailingStateName]
	--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
	--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
	--	,[txtMailingCountyName] as [txtMailingCountyName]
	--	,null as [sysGeoGeographyIdPhysical]
	--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
	--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
	--	,[txtPhysicalCityName] as [txtPhysicalCityName]
	--	,[txtPhysicalStateName] as [txtPhysicalStateName]
	--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
	--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
	--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
	--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
	--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
	--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
	--	,[datBirth] as [datBirth]
	--	,[datDeath] as [datDeath]
	--	,[txtRefGenderName] as [txtRefGenderName]
	--	,null as [sysRefGenderId]
	--	,[flgMemberValidated] as [flgMemberValidated]
	--	,null as [sysDimSourceId]
	--	,[txtDimSourceCode] as [txtDimSourceCode]
	--	,null as [sysDimSourceIdActual]
	--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]

	FROM mephitic.dbo.tblSourceCOI_DimMemberCoverage
		left outer join COISTEPP.dbo.QVI_COI_Member_CrossWalk XC
			on tblSourceCOI_DimMemberCoverage.txtmembernumber = xc.coi_id

	WHERE 
		[txtGroupNumber] IN 
							(
								SELECT grpnum
								from coistepp.dbo.groups
								where compno in (6,8,9)
							)
		--AND datExpiration >=  '1/1/2005'
			and dateffective <> datexpiration


	/*Load QVI Data, current source of truth*/
	INSERT INTO tblDimMemberCoverage

	SELECT DISTINCT 

		[txtCoverageNumber] as [txtCoverageNumber]
			,null as sysdimmemberid
		,[txtMemberNumber] as [txtMemberNumber]
		,[txtMemberCardNumber] as [txtMemberCardNumber]
		,[txtGroupNumber] as [txtGroupNumber]
		,null as [sysDimGroupId]
		/*  Logic for dental vision tpa groups so as not to overlap coi data  */
		,CASE
			WHEN datEffective < '2008-07-01 00:00:00.000' 
			THEN '2008-07-01 00:00:00.000'
			ELSE [datEffective] 
		 END as [datEffective]
		,CASE 
			WHEN [txtGroupNumber] like 'cfblsd%' AND datexpiration > '9/30/2008' then '9/30/2008'
			WHEN (txtGroupNumber LIKE 'CSKAR%') AND datexpiration > '12/31/2009'  THEN '12/31/2009' -- Removed the esd from this grouping 4/21/2010 ajs
			WHEN (txtGroupNumber LIKE 'CSNOS%' OR txtGroupNumber LIKE 'CSPEN%') AND datexpiration > '8/31/2009'	  THEN '8/31/2009'
			ELSE dateadd(dd,-1,[datExpiration])  
		 END as [datExpiration]
		,[txtSubscriberNumber] as [txtSubscriberNumber]
		,[txtSubscriberCardNumber] as [txtSubscriberCardNumber]
		,[datHireDate] as [datHireDate]
		,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
		,null as [sysDimBenefitPlanId]
		,[txtDimRelationshipCode] as [txtDimRelationshipCode]
		,null as [sysDimRelationshipId]
		,[txtDimTierCode] as [txtDimTierCode]
		,null as [sysDimTierId]
		,[flgStudent][flgStudent]
		,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
		,null as [sysDimMaritalStatusId]
		,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
		,[txtMembershipTypeName] as [txtMembershipTypeName]
		,[txtPCPNumber] as [txtPCPNumber]
		,null as [sysDimProviderIdPCP]
		--Overwriting the below as this is only dental vision tpa.  
		,0 as  [flgMedical]
		,[flgPharmacy] as [flgPharmacy]
		,1 as  [flgDental]
		,1 as  [flgVision]
		,0 as [flgAlternativeCare]
		,0 as  [flgChiropractic]
		,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
		,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
		,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
		, null, null, null, null, null, null, null, null, null, null
		, null, null, null, null, null, null, null, null, null, null
		, null, null, null, null, null, null, null, null, null, null
		, null, null, 'QVI', null, 'QVI'
		,[txtPCPVendorNumber] as [txtPCPVendorNumber]
			,null as [sysDimVendorIdPCP]
	--	,[txtFullName] as [txtFullName]
	--	,[txtLastName] as [txtLastName]
	--	,[txtFirstName] as [txtFirstName]
	--	,[txtMiddleName] as [txtMiddleName]
	--	,null as [sysPersonId]
	--	,[txtRefNamePrefix] as [txtRefNamePrefix]
	--	,null as [sysRefNamePrefixId]
	--	,null as [sysGeoGeographyIdMailing]
	--	,[txtMailingAddress1] as [txtMailingAddress1]
	--	,[txtMailingAddress2] as [txtMailingAddress2]
	--	,[txtMailingCityName] as [txtMailingCityName]
	--	,[txtMailingStateName] as [txtMailingStateName]
	--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
	--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
	--	,[txtMailingCountyName] as [txtMailingCountyName]
	--	,null as [sysGeoGeographyIdPhysical]
	--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
	--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
	--	,[txtPhysicalCityName] as [txtPhysicalCityName]
	--	,[txtPhysicalStateName] as [txtPhysicalStateName]
	--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
	--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
	--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
	--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
	--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
	--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
	--	,[datBirth] as [datBirth]
	--	,[datDeath] as [datDeath]
	--	,[txtRefGenderName] as [txtRefGenderName]
	--	,null as [sysRefGenderId]
	--	,[flgMemberValidated] as [flgMemberValidated]
	--	,null as [sysDimSourceId]
	--	,[txtDimSourceCode] as [txtDimSourceCode]
	--	,null as [sysDimSourceIdActual]
	--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]

	FROM mephitic.dbo.tblSourceQVI_DimMemberCoverage

	WHERE	(
				[txtGroupNumber] LIKE 'CSKAR%' 
				or [txtGroupNumber] LIKE 'CSPEN%' 
				OR [txtGroupNumber] LIKE 'CSNOS%'
			)
			and dateffective <> datexpiration
				

/******************************************************************************


Load QVI Medical Data


******************************************************************************/
INSERT INTO tblDimMemberCoverage

SELECT DISTINCT 

	[txtCoverageNumber] as [txtCoverageNumber]
			,null as sysdimmemberid
	,[txtMemberNumber] as [txtMemberNumber]
	,[txtMemberCardNumber] as [txtMemberCardNumber]
	,[txtGroupNumber] as [txtGroupNumber]
	,null as [sysDimGroupId]
	,datEffective as [datEffective]
	--Terming bend lapine schools
	,CASE 
		WHEN [txtGroupNumber] like 'cfblsd%' AND datexpiration > '9/30/2008' then '9/30/2008'
		WHEN (txtGroupNumber LIKE 'CSKAR%') AND datexpiration > '12/31/2009'  THEN '12/31/2009'  -- Removed esd from this grouping 4/21/2010 ajs
		WHEN (txtGroupNumber LIKE 'CSNOS%' OR txtGroupNumber LIKE 'CSPEN%') AND datexpiration > '8/31/2009'	  THEN '8/31/2009'
		--2011-02-24 (jrh): terming TPSC and QVI members as they don't give us any updated... terming when group termed
		WHEN (txtGroupNumber = 'QHDD' and datExpiration >= '2010-09-30') THEN '2010-09-30 00:00:00.000' 
		WHEN (txtGroupNumber LIKE 'CFC001%' and datExpiration >= '2007-12-31') THEN '2007-12-31 00:00:00.000'
		WHEN (txtGroupNumber LIKE 'CFHD001%' and datExpiration >= '2010-09-30 00:00:00.000') THEN '2010-09-30 00:00:00.000'
		WHEN (txtGroupNumber LIKE 'CFRA002%' and datExpiration >= '2008-09-30 00:00:00.000') THEN '2008-09-30 00:00:00.000'
		WHEN (txtGroupNumber LIKE 'CFBLSD1%' and datExpiration >= '2008-09-30 00:00:00.000') THEN '2008-09-30 00:00:00.000'
		
		
		ELSE dateadd(dd,-1,[datExpiration])  
	 END as [datExpiration]
	,[txtSubscriberNumber] as [txtSubscriberNumber]
	,[txtSubscriberCardNumber] as [txtSubscriberCardNumber]
	,[datHireDate] as [datHireDate]
	,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
	,null as [sysDimBenefitPlanId]
	,[txtDimRelationshipCode] as [txtDimRelationshipCode]
	,null as [sysDimRelationshipId]
	,[txtDimTierCode] as [txtDimTierCode]
	,null as [sysDimTierId]
	,[flgStudent][flgStudent]
	,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
	,null as [sysDimMaritalStatusId]
	,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
	,[txtMembershipTypeName] as [txtMembershipTypeName]
	,[txtPCPNumber] as [txtPCPNumber]
	,null as [sysDimProviderIdPCP]
	,1 as  [flgMedical]
	,[flgPharmacy] as [flgPharmacy]
	,[flgDental] as  [flgDental]
	,[flgVision] as  [flgVision]
	,[flgAlternativeCare] as [flgAlternativeCare]
	,[flgChiropractic] as  [flgChiropractic]
	,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
	,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
	,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
	, null, null, null, null, null, null, null, null, null, null
	, null, null, null, null, null, null, null, null, null, null
	, null, null, null, null, null, null, null, null, null, null
	, null, null, 'QVI', null, 'QVI'
	,[txtPCPVendorNumber] as [txtPCPVendorNumber]
			,null as [sysDimVendorIdPCP]
--	,[txtFullName] as [txtFullName]
--	,[txtLastName] as [txtLastName]
--	,[txtFirstName] as [txtFirstName]
--	,[txtMiddleName] as [txtMiddleName]
--	,null as [sysPersonId]
--	,[txtRefNamePrefix] as [txtRefNamePrefix]
--	,null as [sysRefNamePrefixId]
--	,null as [sysGeoGeographyIdMailing]
--	,[txtMailingAddress1] as [txtMailingAddress1]
--	,[txtMailingAddress2] as [txtMailingAddress2]
--	,[txtMailingCityName] as [txtMailingCityName]
--	,[txtMailingStateName] as [txtMailingStateName]
--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
--	,[txtMailingCountyName] as [txtMailingCountyName]
--	,null as [sysGeoGeographyIdPhysical]
--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
--	,[txtPhysicalCityName] as [txtPhysicalCityName]
--	,[txtPhysicalStateName] as [txtPhysicalStateName]
--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
--	,[datBirth] as [datBirth]
--	,[datDeath] as [datDeath]
--	,[txtRefGenderName] as [txtRefGenderName]
--	,null as [sysRefGenderId]
--	,[flgMemberValidated] as [flgMemberValidated]
--	,null as [sysDimSourceId]
--	,[txtDimSourceCode] as [txtDimSourceCode]
--	,null as [sysDimSourceIdActual]
--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]

FROM mephitic.dbo.tblSourceQVI_DimMemberCoverage

WHERE	(
			[txtGroupNumber] NOT LIKE 'CSKAR%' 
			AND [txtGroupNumber] NOT LIKE 'CSPEN%' 
			AND [txtGroupNumber] NOT LIKE 'CSNOS%'
		)
			and dateffective <> datexpiration



/*************************************************************************************

Loading our Termed TPA Population not converted to qnxt or qvi


*************************************************************************************/


/*Loading Data Not Converted to Qnxt Termed TPA's*/
INSERT INTO tblDimMemberCoverage
SELECT DISTINCT 

	[txtCoverageNumber] as [txtCoverageNumber]
			,null as sysdimmemberid
	,[txtMemberNumber] as [txtMemberNumber]
	,[txtMemberCardNumber] as [txtMemberCardNumber]
	,[txtGroupNumber] as [txtGroupNumber]
	,null as [sysDimGroupId]
	,[datEffective] as [datEffective]
	,[datExpiration] as [datExpiration]
	,[txtSubscriberNumber] as [txtSubscriberNumber]
	,[txtSubscriberCardNumber] as [txtSubscriberCardNumber]
	,[datHireDate] as [datHireDate]
	,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
	,null as [sysDimBenefitPlanId]
	,[txtDimRelationshipCode] as [txtDimRelationshipCode]
	,null as [sysDimRelationshipId]
	,[txtDimTierCode] as [txtDimTierCode]
	,null as [sysDimTierId]
	,[flgStudent][flgStudent]
	,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
	,null as [sysDimMaritalStatusId]
	,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
	,[txtMembershipTypeName] as [txtMembershipTypeName]
	,[txtPCPNumber] as [txtPCPNumber]
	,null as [sysDimProviderIdPCP]
	,[flgMedical] as [flgMedical]
	,[flgPharmacy] as [flgPharmacy]
	,[flgDental] as [flgDental]
	,[flgVision] as [flgVision]
	,[flgAlternativeCare] as [flgAlternativeCare]
	,[flgChiropractic] as [flgChiropractic]
	,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
	,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
	,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
	, null, null, null, null, null, null, null, null, null, null
	, null, null, null, null, null, null, null, null, null, null
	, null, null, null, null, null, null, null, null, null, null
	, null, null, 'COI', null, 'COI'
	,[txtPCPVendorNumber] as [txtPCPVendorNumber]
			,null as [sysDimVendorIdPCP]
--	,[txtFullName] as [txtFullName]
--	,[txtLastName] as [txtLastName]
--	,[txtFirstName] as [txtFirstName]
--	,[txtMiddleName] as [txtMiddleName]
--	,null as [sysPersonId]
--	,[txtRefNamePrefix] as [txtRefNamePrefix]
--	,null as [sysRefNamePrefixId]
--	,null as [sysGeoGeographyIdMailing]
--	,[txtMailingAddress1] as [txtMailingAddress1]
--	,[txtMailingAddress2] as [txtMailingAddress2]
--	,[txtMailingCityName] as [txtMailingCityName]
--	,[txtMailingStateName] as [txtMailingStateName]
--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
--	,[txtMailingCountyName] as [txtMailingCountyName]
--	,null as [sysGeoGeographyIdPhysical]
--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
--	,[txtPhysicalCityName] as [txtPhysicalCityName]
--	,[txtPhysicalStateName] as [txtPhysicalStateName]
--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
--	,[datBirth] as [datBirth]
--	,[datDeath] as [datDeath]
--	,[txtRefGenderName] as [txtRefGenderName]
--	,null as [sysRefGenderId]
--	,[flgMemberValidated] as [flgMemberValidated]
--	,null as [sysDimSourceId]
--	,[txtDimSourceCode] as [txtDimSourceCode]
--	,null as [sysDimSourceIdActual]
--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]

FROM mephitic.dbo.tblSourceCOI_DimMemberCoverage

WHERE 
	[txtGroupNumber] IN 
						(
							SELECT grpnum
							from coistepp.dbo.groups
							where compno in (7,10,11,12)
						)
	--AND datExpiration >=  '1/1/2005'
			and dateffective <> datexpiration

/* added 2010-01-05 (jrh): sets qvi/tpsc term dates = group expiration date where the member has open eneded coverage */
update cchpreport.DBO.tblDimMemberCoverage
set datExpiration = g.datExpiration	--set membercoverage expiration to group expiration
from cchpreport.DBO.tblDimMemberCoverage
		join cchpreport.dbo.tblDimGroup g
			on tblDimMemberCoverage.txtGroupnumber = g.txtGroupNumber
	where 
		tblDimMemberCoverage.txtDimSourceCode = 'QVI'
		and 
		tblDimMemberCoverage.datExpiration = '9999-12-30 00:00:00.000'
		
		
		
/******************************************************************************


Load QNXT Data


******************************************************************************/

/* sTART QNXT LOAD*/
INSERT INTO tblDimMemberCoverage

SELECT DISTINCT 
	[txtCoverageNumber] as [txtCoverageNumber]
	,null as sysdimmemberid
	,[txtMemberNumber] as [txtMemberNumber]
	,[txtMemberCardNumber] as [txtMemberCardNumber]
	,[txtGroupNumber] as [txtGroupNumber]
	,null as [sysDimGroupId]
	,CASE
		WHEN datEffective < '2008-07-01 00:00:00.000' 
		THEN '2008-07-01 00:00:00.000'
		ELSE [datEffective] 
	 END as [datEffective]
	,[datExpiration] as [datExpiration]
	,[txtSubscriberNumber] as [txtSubscriberNumber]
	,[txtSubscriberCardNumber] as [txtSubscriberCardNumber]
	,[datHireDate] as [datHireDate]
	,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
	,null as [sysDimBenefitPlanId]
	,[txtDimRelationshipCode] as [txtDimRelationshipCode]
	,null as [sysDimRelationshipId]
	,[txtDimTierCode] as [txtDimTierCode]
	,null as [sysDimTierId]
	,[flgStudent][flgStudent]
	,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
	,null as [sysDimMaritalStatusId]
	,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
	,[txtMembershipTypeName] as [txtMembershipTypeName]
	,[txtPCPNumber] as [txtPCPNumber]
	,null as [sysDimProviderIdPCP]
	,[flgMedical] as [flgMedical]
	,[flgPharmacy] as [flgPharmacy]
	,[flgDental] as [flgDental]
	,[flgVision] as [flgVision]
	,[flgAlternativeCare] as [flgAlternativeCare]
	,[flgChiropractic] as [flgChiropractic]
	,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
	,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
	,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
	, null, null, null, null, null, null, null, null, null, null
	, null, null, null, null, null, null, null, null, null, null
	, null, null, null, null, null, null, null, null, null, null
	, null, null, 'QNX', null, 'QNX'
	,[txtPCPVendorNumber] as [txtPCPVendorNumber]
			,null as [sysDimVendorIdPCP]
--	,[txtFullName] as [txtFullName]
--	,[txtLastName] as [txtLastName]
--	,[txtFirstName] as [txtFirstName]
--	,[txtMiddleName] as [txtMiddleName]
--	,null as [sysPersonId]
--	,[txtRefNamePrefix] as [txtRefNamePrefix]
--	,null as [sysRefNamePrefixId]
--	,null as [sysGeoGeographyIdMailing]
--	,[txtMailingAddress1] as [txtMailingAddress1]
--	,[txtMailingAddress2] as [txtMailingAddress2]
--	,[txtMailingCityName] as [txtMailingCityName]
--	,[txtMailingStateName] as [txtMailingStateName]
--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
--	,[txtMailingCountyName] as [txtMailingCountyName]
--	,null as [sysGeoGeographyIdPhysical]
--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
--	,[txtPhysicalCityName] as [txtPhysicalCityName]
--	,[txtPhysicalStateName] as [txtPhysicalStateName]
--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
--	,[datBirth] as [datBirth]
--	,[datDeath] as [datDeath]
--	,[txtRefGenderName] as [txtRefGenderName]
--	,null as [sysRefGenderId]
--	,[flgMemberValidated] as [flgMemberValidated]
--	,null as [sysDimSourceId]
--	,[txtDimSourceCode] as [txtDimSourceCode]
--	,null as [sysDimSourceIdActual]
--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]

FROM mephitic.dbo.tblSourceQNXT_DimMemberCoverage
WHERE datexpiration > '2008-06-30 23:59:59.000'
--	and datEffective <> datExpiration



--add in ek records tied to claims not in above query
--these are needed to tie back to claims that are tied to them
INSERT INTO tblDimMemberCoverage

SELECT DISTINCT 
	[txtCoverageNumber] as [txtCoverageNumber]
	,null as sysdimmemberid
	,[txtMemberNumber] as [txtMemberNumber]
	,[txtMemberCardNumber] as [txtMemberCardNumber]
	,[txtGroupNumber] as [txtGroupNumber]
	,null as [sysDimGroupId]
	,[datEffective] as [datEffective]
	,[datExpiration] as [datExpiration]
	,[txtSubscriberNumber] as [txtSubscriberNumber]
	,[txtSubscriberCardNumber] as [txtSubscriberCardNumber]
	,[datHireDate] as [datHireDate]
	,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
	,null as [sysDimBenefitPlanId]
	,[txtDimRelationshipCode] as [txtDimRelationshipCode]
	,null as [sysDimRelationshipId]
	,[txtDimTierCode] as [txtDimTierCode]
	,null as [sysDimTierId]
	,[flgStudent][flgStudent]
	,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
	,null as [sysDimMaritalStatusId]
	,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
	,[txtMembershipTypeName] as [txtMembershipTypeName]
	,[txtPCPNumber] as [txtPCPNumber]
	,null as [sysDimProviderIdPCP]
	,[flgMedical] as [flgMedical]
	,[flgPharmacy] as [flgPharmacy]
	,[flgDental] as [flgDental]
	,[flgVision] as [flgVision]
	,[flgAlternativeCare] as [flgAlternativeCare]
	,[flgChiropractic] as [flgChiropractic]
	,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
	,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
	,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
	, null, null, null, null, null, null, null, null, null, null
	, null, null, null, null, null, null, null, null, null, null
	, null, null, null, null, null, null, null, null, null, null
	, null, null, 'QNX', null, 'QNX'
	,[txtPCPVendorNumber] as [txtPCPVendorNumber]
			,null as [sysDimVendorIdPCP]
--	,[txtFullName] as [txtFullName]
--	,[txtLastName] as [txtLastName]
--	,[txtFirstName] as [txtFirstName]
--	,[txtMiddleName] as [txtMiddleName]
--	,null as [sysPersonId]
--	,[txtRefNamePrefix] as [txtRefNamePrefix]
--	,null as [sysRefNamePrefixId]
--	,null as [sysGeoGeographyIdMailing]
--	,[txtMailingAddress1] as [txtMailingAddress1]
--	,[txtMailingAddress2] as [txtMailingAddress2]
--	,[txtMailingCityName] as [txtMailingCityName]
--	,[txtMailingStateName] as [txtMailingStateName]
--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
--	,[txtMailingCountyName] as [txtMailingCountyName]
--	,null as [sysGeoGeographyIdPhysical]
--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
--	,[txtPhysicalCityName] as [txtPhysicalCityName]
--	,[txtPhysicalStateName] as [txtPhysicalStateName]
--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
--	,[datBirth] as [datBirth]
--	,[datDeath] as [datDeath]
--	,[txtRefGenderName] as [txtRefGenderName]
--	,null as [sysRefGenderId]
--	,[flgMemberValidated] as [flgMemberValidated]
--	,null as [sysDimSourceId]
--	,[txtDimSourceCode] as [txtDimSourceCode]
--	,null as [sysDimSourceIdActual]
--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]


FROM mephitic.dbo.tblSourceQNXT_DimMemberCoverage MCS
LEFT JOIN 
	(
		select distinct txtcoveragenumber coverage
		from cchpreport.dbo.tblDimMemberCoverage
		where flgmembercoveragevalidated = 1
	) MC on mcs.txtcoveragenumber = mc.coverage
JOIN	(
			select distinct enrollid
			from PLANDATA_CLR.DBO.claim
		) claimenrollkeys 
	ON claimenrollkeys.enrollid = Replace(mcs.txtcoveragenumber,'qnx','') collate SQL_Latin1_General_Pref_CP1_CI_AS

where mc.coverage is null
	and (	mcs.dateffective = mcs.datexpiration
		)


/******************************************************************************


Load POWERSTEPP Data


******************************************************************************/

INSERT INTO tblDimMemberCoverage


		SELECT DISTINCT 

			[txtCoverageNumber] as [txtCoverageNumber]
			,null as sysdimmemberid
			, CASE 
				WHEN memberID1.qnxtmemid is not null 
				THEN memberID1.qnxtmemid
				ELSE 
					CASE
						WHEN memberid2.qnxtmemid IS NOT NULL
						THEN memberid2.qnxtmemid
						ELSE
							CASE
								WHEN memberid3.qnxtmemid IS NOT NULL
								THEN memberid3.qnxtmemid
								ELSE 
									CASE 
										WHEN memberid4.qnxtmemid is not null
										THEN memberid4.qnxtmemid
										else [txtMemberNumber] 
									end
							END
					END
			  END as [txtMemberNumber]

			,CASE 
				WHEN (txtAlternateMemberNumber LIKE '38%' or txtAlternateMemberNumber LIKE 'h0427%')
						AND (txtgroupnumber LIKE '38%' or txtgroupnumber like '27%')
				THEN txtAlternateMemberNumber
				ELSE txtmembercardnumber
			 END
--			,CASE 
--				WHEN memberID1.qnxtcarriermemid is not null AND memberid1.qnxtcarriermemid = txtmembercardnumber
--				THEN memberID1.qnxtcarriermemid
--				ELSE
--					CASE WHEN memberID2.qnxtcarriermemid is not null AND memberid2.qnxtcarriermemid = txtmembercardnumber
--						THEN memberid2.qnxtcarriermemid
--						ELSE
--							CASE 
--								WHEN memberid3.qnxtcarriermemid is not null and memberid3.qnxtcarriermemid = txtmembercardnumber
--								then memberid3.qnxtcarriermemid
--								ELSE
--									CASE 
--										WHEN memberid1.qnxtcarriermemid is not null
--										THEN memberid1.qnxtcarriermemid
--										ELSE 
--											CASE 
--												WHEN memberid4.qnxtCARRIERmemid is not null
--												THEN memberid4.qnxtCARRIERmemid
--												ELSE txtmembercardnumber
--											END
--									END
--							END
--					END
--			END as [txtMemberCardNumber]
			,[txtGroupNumber] as [txtGroupNumber]
			,null as [sysDimGroupId]
			,[datEffective] as [datEffective]
			,CASE 
				WHEN datExpiration > '2008-06-30 23:59:59.000'
				THEN '2008-06-30 23:59:59.000'
				ELSE [datExpiration] 
			 END  as [datExpiration]
			,CASE 
				WHEN subscriberID1.qnxtmemid is not null 
				THEN subscriberID1.qnxtmemid
				ELSE 
					CASE
						WHEN subscriberID2.qnxtmemid IS NOT NULL
						THEN subscriberID2.qnxtmemid
						ELSE
							CASE
								WHEN subscriberID3.qnxtmemid IS NOT NULL
								THEN subscriberID3.qnxtmemid
								ELSE 
									CASE 
										WHEN subscriberid4.qnxtmemid is not null
										THEN subscriberid4.qnxtmemid
										ELSE [txtSubscriberNumber] 
									END
							END
					END
			  END  as [txtSubscriberNumber]
			,CASE 
				WHEN (txtAlternateMemberNumber LIKE '38%' or txtAlternateMemberNumber LIKE 'h0427%')
						AND (txtgroupnumber LIKE '38%' or txtgroupnumber like '27%')
				THEN txtAlternateMemberNumber
				ELSE txtSubscriberCardNumber
			 END
--			,CASE 
--				WHEN subscriberID1.qnxtcarriermemid is not null AND subscriberid1.qnxtcarriermemid = txtsubscribercardnumber
--				THEN subscriberID1.qnxtcarriermemid
--				ELSE
--					CASE WHEN subscriberID2.qnxtcarriermemid is not null AND subscriberid2.qnxtcarriermemid = txtsubscribercardnumber
--						THEN subscriberid2.qnxtcarriermemid
--						ELSE
--							CASE 
--								WHEN subscriberid3.qnxtcarriermemid is not null and subscriberid3.qnxtcarriermemid = txtsubscribercardnumber
--								then subscriberid3.qnxtcarriermemid
--								ELSE
--									CASE 
--										WHEN subscriberid1.qnxtcarriermemid is not null
--										THEN subscriberid1.qnxtcarriermemid
--										ELSE 
--											CASE 
--												WHEN subscriberid4.qnxtCARRIERmemid is not null
--												THEN subscriberid4.qnxtCARRIERmemid
--												ELSE txtsubscribercardnumber
--											END
--									END
--							END
--					END
--			END as [txtSubscriberCardNumber]
			,[datHireDate] as [datHireDate]
			,[txtDimBenefitPlanCode] as [txtDimBenefitPlanCode]
			,null as [sysDimBenefitPlanId]
			,[txtDimRelationshipCode] as [txtDimRelationshipCode]
			,null as [sysDimRelationshipId]
			,[txtDimTierCode] as [txtDimTierCode]
			,null as [sysDimTierId]
			,[flgStudent][flgStudent]
			,[txtDimMaritalStatusName] as [txtDimMaritalStatusName]
			,null as [sysDimMaritalStatusId]
			,[txtAlternateMemberNumber] as [txtAlternateMemberNumber]
			,[txtMembershipTypeName] as [txtMembershipTypeName]
			,[txtPCPNumber] as [txtPCPNumber]
			,null as [sysDimProviderIdPCP]
			,[flgMedical] as [flgMedical]
			,[flgPharmacy] as [flgPharmacy]
			,[flgDental] as [flgDental]
			,[flgVision] as [flgVision]
			,[flgAlternativeCare] as [flgAlternativeCare]
			,[flgChiropractic] as [flgChiropractic]
			,[txtMedicaidCoverageCode] as [txtMedicaidCoverageCode]
			,[txtMedicaidConditionCode] as [txtMedicaidConditionCode]
			,[flgMemberCoverageValidated] as [flgMemberCoverageValidated]
			, null, null, null, null, null, null, null, null, null, null
			, null, null, null, null, null, null, null, null, null, null
			, null, null, null, null, null, null, null, null, null, null
			, null, null, 'COI', null, 'COI'
			,[txtPCPVendorNumber] as [txtPCPVendorNumber]
			,null as [sysDimVendorIdPCP]


		FROM mephitic.dbo.tblSourceCOI_DimMemberCoverage mc
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk memberID1
			ON mc.[txtMemberNumber] = memberID1.PowerSTEPPMembno1
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk memberID2
			ON mc.[txtMemberNumber] = memberID2.PowerSTEPPMembno2
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk memberID3
			ON mc.[txtMemberNumber] = memberID3.PowerSTEPPMembno3
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk memberID4
			ON mc.[txtMemberNumber] = memberID4.QNXTCarriermemid
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk subscriberID1
			ON mc.[txtSubscriberNumber] = subscriberID1.PowerSTEPPMembno1
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk subscriberID2
			ON mc.[txtSubscriberNumber] = subscriberID2.PowerSTEPPMembno2
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk subscriberID3
			ON mc.[txtSubscriberNumber] = subscriberID3.PowerSTEPPMembno3
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk subscriberID4
			ON mc.[txtSubscriberNumber] = subscriberID4.QNXTCarriermemid

		WHERE 
			datEffective <> datExpiration
			and
			[txtGroupNumber] IN 
								(
									SELECT grpnum
									from coistepp.dbo.groups
									where compno in (2,4,14,5,15,13)
								)
			--AND datExpiration >=  '1/1/2005'

--	,[txtFullName] as [txtFullName]
--	,[txtLastName] as [txtLastName]
--	,[txtFirstName] as [txtFirstName]
--	,[txtMiddleName] as [txtMiddleName]
--	,null as [sysPersonId]
--	,[txtRefNamePrefix] as [txtRefNamePrefix]
--	,null as [sysRefNamePrefixId]
--	,null as [sysGeoGeographyIdMailing]
--	,[txtMailingAddress1] as [txtMailingAddress1]
--	,[txtMailingAddress2] as [txtMailingAddress2]
--	,[txtMailingCityName] as [txtMailingCityName]
--	,[txtMailingStateName] as [txtMailingStateName]
--	,[txtMailingZipCodeName] as [txtMailingZipCodeName]
--	,[txtMailingCityStateZipName] as [txtMailingCityStateZipName]
--	,[txtMailingCountyName] as [txtMailingCountyName]
--	,null as [sysGeoGeographyIdPhysical]
--	,[txtPhysicalAddress1] as [txtPhysicalAddress1]
--	,[txtPhysicalAddress2] as [txtPhysicalAddress2]
--	,[txtPhysicalCityName] as [txtPhysicalCityName]
--	,[txtPhysicalStateName] as [txtPhysicalStateName]
--	,[txtPhysicalZipCodeName] as [txtPhysicalZipCodeName]
--	,[txtPhysicalCityStateZipName] as [txtPhysicalCityStateZipName]
--	,[txtPhysicalCountyName] as [txtPhysicalCountyName]
--	,[txtHomePhoneNumber] as [txtHomePhoneNumber]
--	,[txtMedicareHicnNumber] as [txtMedicareHicnNumber]
--	,[txtSocialSecurityNumber] as [txtSocialSecurityNumber]
--	,[datBirth] as [datBirth]
--	,[datDeath] as [datDeath]
--	,[txtRefGenderName] as [txtRefGenderName]
--	,null as [sysRefGenderId]
--	,[flgMemberValidated] as [flgMemberValidated]
--	,null as [sysDimSourceId]
--	,[txtDimSourceCode] as [txtDimSourceCode]
--	,null as [sysDimSourceIdActual]
--	,[txtDimSourceCodeActual] as [txtDimSourceCodeActual]



--Standardize GroupNumbers
update tblDimMemberCoverage
SET txtGroupnumber = X.TARGETGROUPNUMBER
FROM mephitic.dbo.tblCrossGroupNumber X
WHERE txtGroupnumber = X.SOURCEGROUPNUMBER
--	AND txtDimSourceCode =  x.sourcecode


--Standardize Relationship Codes
update tblDimMemberCoverage
SET txtdimrelationshipcode = X.targetrelationshipcode
FROM mephitic.dbo.tblCrossRelationshipCode X
WHERE TXTDIMRELATIONSHIPCODE = X.SourceRelationshipcode
	AND txtDimSourceCode =  x.sourcecode

/* 2010-12-07 (REMOVED) this is included in the staging table
-- 2010-07-27 (jrh): added in BPL QBPL100931 and BPL100810
--Change medicare PPO members to ppo group from advantage group
update tblDimMemberCoverage
SET txtGroupNumber = 'ELG1006191-PPO'
WHERE [txtDimBenefitPlanCode] in 
(
	'QBPL100931'     	--2010 Explorer + RX Plan (PPO)                               
	,'BPL100810'      	--Explorer + Rx (PPO) M                                       
	,'BPL100782'      	--z - DO NOT USE - Explorer + Rx Plan (PPO)   
)
*/



--ADDING BLANK ROW
INSERT INTO tblDimMemberCoverage

SELECT 
	'' as txtCoverageNumber
			,null as sysdimmemberid
	,'' as[txtMemberNumber]
	,'' as[txtMemberCardNumber]
      ,'' as [txtGroupNumber]
	, NULL AS GROUPID
      ,'' as [datEffective]
      ,'' as [datExpiration]
      ,'' as [txtSubscriberNumber]
	,'' as[txtSubscriberCardNumber]
      ,null as hiredate --MAX(d.hirdat) as [datHireDate]
      ,'' as [txtDimBenefitPlanName]
	  ,null as benefitplanid --MAX(benefitplan.sysid) AS [sysDimBenefirPlanId]  ----  Primary Key for BenefitPlans
      ,'' AS [txtDimRelationshipName]
	  , NULL AS [sysDimRelationshipId]   --- Primary Key for RelationshipCodes
      ,'' AS [txtDimTierName]
	  ,null as tiercode --MAX(tiercode.sysid) AS [sysDimTierId]   ------ Primary Key fro Tier Codes
      ,null as flgstudent --MAX(CASE WHEN d.memsta = 's' then 1 ELSE 0 END) as [flgStudent]
      ,NULL AS [txtDimMaritalStatusName]
	  , null AS [sysDimMaritalStatusId] 
      ,null as altnum -- MAX(d.altnum) AS [txtAlternateMemberNumber]
      ,NULL as [txtMembershipTypeName]  -- Place holder for cobra/retiree/active members
      ,null as pcpnumber -- MAX(pcp.provno) as [txtPCPNumber]
	  , null as pcpid
      ,1 as [flgMedical]
      ,null as [flgPharmacy]
      ,null as [flgDental]
      ,null as [flgVision]
      ,null as [flgAlternative]
      ,null as [flgChiropractic]
	  ,null as txtMedicaidCoverageCode
	  ,null as txtMedicaidConditionCode
      ,1 as [flgMemberCoverageValidated]
      ,'' AS [txtFullName]
      ,'' AS [txtLastName]
      ,'' AS [txtFirstName]
      ,'' AS [txtMiddleName]
      ,NULL AS [sysPersonId]
      ,NULL AS [txtRefNamePrefix]
      ,NULL AS [sysRefNamePrefixId]
      ,NULL AS [sysGeoGeographyIdMailing]
      ,null -- MAX(RTRIM(d.adrln1)) as [txtMailingAddress1]
      ,null -- MAX(RTRIM(d.adrln2)) as [txtMailingAddress2]
      ,null -- MAX(d.citycd) as [txtMailingCityName]
      ,null -- MAX(d.stacod) as [txtMailingStateName]
      ,null -- MAX(d.zipcod) as [txtMailingZipCodeName]
      ,null -- MAX(RTRIM(d.citycd) + ', ' + RTRIM(d.stacod) + ' ' + RTRIM(d.zipcod)) as [txtMailingCityStateZipName]
      ,null -- MAX(geo.County) as [txtMailingCountyName]
      ,null as [sysGeoGeographyIdPhysical]
      ,null -- MAX(RTRIM(d.adrln1)) as [txtPhysicalAddress1]
      ,null -- MAX(RTRIM(d.adrln2)) as [txtPhysicalddress2]
      ,null -- MAX(d.citycd) as [txtPhysicalCityName]
      ,null -- MAX(d.stacod) as [txtPhysicalStateName]
      ,null -- MAX(d.zipcod) as [txtPhysicalZipCodeName]
      ,null -- MAX(RTRIM(d.citycd) + ', ' + RTRIM(d.stacod) + ' ' + RTRIM(d.zipcod)) as [txtPhysicalCityStateZipName]
      ,null -- MAX(geo.County) as [txtPhysicalCountyName]
	  ,null as txtHomePhoneNumber
      ,null as txtMedicareHicnNumber
      ,null -- MAX(d.socsec) as [txtSocialSecurityNumber]
      ,null -- MAX(d.bthdat) as [datBirth]
	  ,null as datdeath
      ,null -- MAX(d.sexcod) as [txtRefGenderName]
      ,null as [sysRefGenderId]
      ,NULL--1 as [flgMemberValidated]
      ,null as [sysDimSourceId]
      ,'' as [txtDimSourceCode]
      ,null as [sysDimSourceIdActual]
      ,'' as [txtDimSourceCodeActual]
      ,null as [txtPCPVendorNumber]
		,null as [sysDimVendorIdPCP]


PRINT 'Inserting Unknown MemberCoverage Records From Claims'

INSERT  INTO tblDimMemberCoverage
        SELECT sysdimmembercoverageid,'',sysdimmemberid,'','','','','','','','','','','','','','','','','','','','','','',''
								,'','','','','','',0,'','','','','','','','','',''
								,'','','','','','','','','','','','','','','','','','','',''
								,0,'','','','','',0
               
        FROM    ( SELECT DISTINCT
                            sysdimmemberid, sysdimmembercoverageid
					FROM    mephitic.dbo.tblFactClaimLineSTAGING 
                ) asdf
        WHERE   sysdimmembercoverageid NOT IN (	SELECT DISTINCT
													txtcoveragenumber
												FROM
													 dbo.tblDimMemberCoverage
												)



PRINT 'Inserting Unknown MemberCoverage Records From Auths'

INSERT  INTO tblDimMemberCoverage
        SELECT sysdimmembercoverageid,'',sysdimmemberid,'','','','','','','','','','','','','','','','','','','','','','',''
								,'','','','','','',0,'','','','','','','','','',''
								,'','','','','','','','','','','','','','','','','','','',''
								,0,'','','','','',0
               
        FROM    ( SELECT DISTINCT
                            sysdimmemberid, sysdimmembercoverageid
					FROM    mephitic.dbo.tblFactAuthorizationSTAGING 
                ) asdf
        WHERE   sysdimmembercoverageid NOT IN (	SELECT DISTINCT
													txtcoveragenumber
												FROM
													 dbo.tblDimMemberCoverage
												)



--
--PRINT 'Inserting Unknown MemberCoverage Records From MemberMonths'
--
--INSERT  INTO tblDimMemberCoverage
--        SELECT  sysdimmembercoverageid,txtMemberNumber,'','','','','','','','','','','','','','','','','','','','','','',''
--								,'','','','','','',0,'','','','','','','','','',''
--								,'','','','','','','','','','','','','','','','','','','',''
--								,0,'','','',''
--               
--        FROM    ( SELECT DISTINCT
--                            txtMemberNumber, sysdimmembercoverageid
--					FROM    mephitic.dbo.tblFactMemberMonthSTAGING 
--                ) asdf
--        WHERE   sysdimmembercoverageid NOT IN (	SELECT DISTINCT
--												txtcoveragenumber
--											FROM
--												 dbo.tblDimMemberCoverage
--										)
--
--PRINT 'Inserting Unknown MemberCoverage Records From Authorizations'
--
--INSERT  INTO tblDimMemberCoverage
--        SELECT  sysdimmembercoverageid,txtMemberNumber,'','','','','','','','','','','','','','','','','','','','','','',''
--								,'','','','','','',0,'','','','','','','','','',''
--								,'','','','','','','','','','','','','','','','','','','',''
--								,0,'','','',''
--               
--        FROM    ( SELECT DISTINCT
--                            txtMemberNumber, sysdimmembercoverageid
--					FROM    mephitic.dbo.tblFactAuthorizationSTAGING 
--                ) asdf
--        WHERE   sysdimmembercoverageid NOT IN (	SELECT DISTINCT
--												txtcoveragenumber
--											FROM
--												 dbo.tblDimMemberCoverage
--										)



PRINT 'Inserting Unknown Providers From MemberCoverage PCP Numbers'


INSERT  INTO tblDimProvider
        SELECT  null, txtPCPNumber,'','','','','','','','','','','','','','','','','','','','','',
					'','','','','','','','','','','','','','','','','','',0 AS validated,'','','',''
               
        FROM    (  SELECT DISTINCT
                        txtPCPNumber
					FROM
						dbo.tblDimMemberCoverage
                ) asdf
        WHERE   txtPCPNumber NOT IN		(	SELECT DISTINCT
												txtProviderCode
											FROM
												dbo.tblDimProvider
										)
--SETTING PARENT ID FOR ORPHANED PROVIDERS
UPDATE tblDimProvider
	set sysDimProviderIdParent = sysid
	WHERE sysDimProviderIdParent IS NULL

PRINT 'Inserting Unknown RelationshipCodes'

INSERT INTO tblDimRelationship

	SELECT DISTINCT
		mc.txtDimRelationshipCode,
		'Unknown',
		0

	FROM dbo.tbldimmembercoverage mc
	left join tblDimRelationship r on r.txtRelationshipCode = mc.txtDimRelationshipCode
	where r.txtRelationshipCode is null

--
--INSERT  INTO tblDimRelationship
--        SELECT  txtDimRelationshipCode,
--                'Unknown',
--				0
--        FROM    ( SELECT DISTINCT
--                        txtDimRelationshipCode 
--                  FROM
--						dbo.tblDimMemberCoverage
--                ) asdf
--		WHERE   txtDimRelationshipCode NOT IN	(	SELECT DISTINCT
--														txtRelationshipCode 
--													FROM
--														dbo.tblDimRelationship
--												)


PRINT 'Inserting Unknown BenefitPlans'


INSERT  INTO tblDimBenefitPlan
        SELECT  txtDimBenefitPlanCode,
                'Unknown',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,
				0,
				null,
				null,
				'',
				null,
				''
        FROM    ( SELECT DISTINCT
                        txtDimBenefitPlanCode
                  FROM
						dbo.tblDimMemberCoverage
                ) asdf
		WHERE   txtDimBenefitPlanCode NOT IN	(	SELECT DISTINCT
														txtBenefitPlanCode
													FROM
														dbo.tblDimBenefitPlan
												)



PRINT 'Inserting Unknown Groupnumbers'


INSERT  INTO tbldimgroup
        SELECT  txtgroupnumber,
			'',
			NULL,
			NULL,
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			NULL,
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			null,
			'',
			'',
			'',
			'',
			'',
			'',
			'',
			NULL,
			0,
			NULL,
			'',
			'',
			'',
			'',
			'',
			'',
			''
			
        FROM    ( SELECT DISTINCT
                        txtgroupnumber
                  FROM
						dbo.tblDimMemberCoverage
                ) asdf
		WHERE   txtgroupnumber NOT IN	(	SELECT DISTINCT
														txtgroupnumber
													FROM
														dbo.tblDimgroup
										)






PRINT 'Inserting Unknown Members From MemberCoverage into dimmember'

INSERT  INTO tblDimMember
        SELECT  txtMemberNumber,'Unknown','Unknown','','','','','','','','','','','','','',''
						,'','','','','','','','','','','','','','',0,'','','',''
               
        FROM    ( SELECT DISTINCT
                            txtMemberNumber
					FROM    dbo.tbldimmembercoverage 
                ) asdf
        WHERE   txtMemberNumber NOT IN (	SELECT DISTINCT
												txtMemberNumber
											FROM
												 dbo.tblDimMember
										)




update tblDimMemberCoverage 
   set [sysDimMemberId] = ISNULL(member.sysid,'')
    from tbldimMember member with (nolock)
	where tblDimMemberCoverage.[txtmembernumber] = member.txtmembernumber




update tblDimMemberCoverage 
   set [sysDimBenefitPlanId] = ISNULL(benefitplan.sysid,'')
    from tblDimBenefitPlan benefitplan with (nolock)
	where [txtdimbenefitplanCode] = benefitplan.txtbenefitplancode



update tblDimMemberCoverage 
   set [sysDimTierId] = ISNULL(tiercode.sysid,'')
    from tblDimTier tiercode with (nolock)
	where [txtdimtiercode] = tiercode.txttiercode



update tblDimMemberCoverage 
   set [sysDimRelationshipId] = ISNULL(relation.sysid,'')
    from tblDimRelationship relation with (nolock)
	where [txtdimrelationshipcode] = relation.txtRelationshipCode


update tblDimMemberCoverage 
   set [sysDimGroupId] = ISNULL(groups.sysid,'')
    from tblDimGroup groups with (nolock)
	where tblDimMemberCoverage.[txtgroupnumber] = groups.txtgroupnumber



--2010-10-12 (jrh): added
update tblDimMemberCoverage
	set txtPCPNumber = 'NoPCPAssigned'
where
	txtPCPNumber is null


update tblDimMemberCoverage 
   set [sysDimProviderIdPCP] = ISNULL(pcp.sysid,'')
    from tblDimProvider PCP with (nolock)
	where 
		[txtPCPNumber] = pcp.txtProviderCode
		--2010-10-08 (jrh): added because some members were tying to a provider that has the same provider code on multiple sources... add source to sysid logic
		and
		(
			tblDimMemberCoverage.txtDimSourceCode = PCP.txtDimSourceCode
			OR -- Included for '' provider codes
			pcp.txtDimSourceCode = ''
		)


--2010-10-12 (jrh): added
--set Vendor PCP = 'UnknownVendorPCP' when a PCP provider is found but no vendor is listed
update tblDimMemberCoverage
	set txtPCPVendorNumber = 'UnknownVendorPCP'
where
	sysDimProviderIDPCP is not null	--has a pcp provider listed
	and
	txtPCPVendorNumber is null	--does nto have a vendor pcp listed

--2010-10-12 (jrh): added
--set Vendor PCP = 'UnknownVendorPCP' when a PCP provider is found but no vendor is listed
update tblDimMemberCoverage
	set txtPCPVendorNumber = 'NoVendorPCP'
where
	txtPCPNumber = 'NoPCPAssigned'	--No Provier pcp assigned so no vendor pcp is assigned
	
--2010-10-12 (jrh): added to update the key to hook up the vendor dim
--set the sysDimVendorIDPCP
update tblDimMemberCoverage 
   set [sysDimVendorIdPCP] = ISNULL(pcp.sysid,'')
    from tblDimVendor PCP with (nolock)
	where 
		[txtPCPVendorNumber] = pcp.txtVendorCode
		--leave out source code stuff becuase all vendor codes are unique
		
		--2010-10-08 (jrh): added because some members were tying to a provider that has the same provider code on multiple sources... add source to sysid logic
		--and
		--(
		--	tblDimMemberCoverage.txtDimSourceCode = PCP.txtDimSourceCode
		--	OR -- Included for '' provider codes
		--	pcp.txtDimSourceCode = ''
		--	OR
		--	(
		--		tblDimMemberCoverage.txtDimSourceCode = 'PHT'	--IF PHTech
		--		AND
		--		PCP.txtDimSourceCode = 'COI'
		--		--rtrim(PCP.txtVendorCode) like '######'	--six digit = converted from COI to PHTECH, only COI record exissts in vendor
		--	)
		--)

	


END
GO














