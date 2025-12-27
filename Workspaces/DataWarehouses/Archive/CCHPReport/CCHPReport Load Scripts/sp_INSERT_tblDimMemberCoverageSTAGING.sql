USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--execute [sp_INSERT_tblDimMemberCoverageSTAGING]
/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblDimMemberCoverageSTAGING]    Script Date: 03/18/2009 10:04:06 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblDimMemberCoverageSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblDimMemberCoverageSTAGING]

--execute [dbo].[sp_INSERT_tblDimMemberCoverageSTAGING] 
-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--									Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblDimMemberCoverageSTAGING] 

AS
BEGIN

TRUNCATE TABLE mephitic.DBO.tblDimMemberCoverageSTAGING

	INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING

		/*************************************************************************************

		Loading our COIHS Population


		*************************************************************************************/

		/********************PHTECH Data Load*******************/
		SELECT DISTINCT 
			[txtCoverageNumber] as [txtCoverageNumber]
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




--
--/********************PHTECH Data Load*******************/
--/*
--This will load members who are on claims in 2006 but have no
--associated record in coistepp but do have one in phtech, possibly
--a retro enroll
--**********************************************************/
--
--
--INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING
--
--		SELECT DISTINCT 
--			[txtCoverageNumber] as [txtCoverageNumber]
--			,[txtMemberNumber] as [txtMemberNumber]
--			,[txtMemberCardNumber] as [txtMemberCardNumber]
--			,[txtGroupNumber] as [txtGroupNumber]
--			,null as [sysDimGroupId]
--			,[datEffective]as [datEffective]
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
--		FROM mephitic.dbo.tblSourcePHTECH_DimMemberCoverage
--		
--		WHERE txtcoveragenumber IN 
--				(
--					select DISTINCT sysdimmembercoverageid from 
--					mephitic.dbo.tblSourcePHTECH_FactClaimLine
--					where sysdimcalendaridservice between '1/1/2006' and '12/31/2006'
--					and sysdimmembercoverageid not like 'coi%'
--				)
--			and datexpiration < '1/1/2007'


/********************coi medicaid Data Load*******************/

INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING

		SELECT DISTINCT 
			[txtCoverageNumber] as [txtCoverageNumber]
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


	INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING

	SELECT DISTINCT 

		[txtCoverageNumber] as [txtCoverageNumber]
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
		--AND datExpiration >= '1/1/2005'


	/*Load QVI Data, current source of truth*/
	INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING

	SELECT DISTINCT 

		[txtCoverageNumber] as [txtCoverageNumber]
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
			WHEN (txtGroupNumber LIKE 'CSKAR%') AND datexpiration > '12/31/2009'  THEN '12/31/2009'  -- removed esd fromt hsi grouping 4/21/2010 ajs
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
				

/******************************************************************************


Load QVI Medical Data


******************************************************************************/
INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING

SELECT DISTINCT 

	[txtCoverageNumber] as [txtCoverageNumber]
	,[txtMemberNumber] as [txtMemberNumber]
	,[txtMemberCardNumber] as [txtMemberCardNumber]
	,[txtGroupNumber] as [txtGroupNumber]
	,null as [sysDimGroupId]
	,datEffective as [datEffective]
	--Terming bend lapine schools
	,CASE 
		WHEN [txtGroupNumber] like 'cfblsd%' AND datexpiration > '9/30/2008' then '9/30/2008'
		WHEN (txtGroupNumber LIKE 'CSKAR%') AND datexpiration > '12/31/2009'  THEN '12/31/2009' -- removed esd from this grouping 4/21/2010 ajs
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



/*************************************************************************************

Loading our Termed TPA Population not converted to qnxt or qvi


*************************************************************************************/


/*Loading Data Not Converted to Qnxt Termed TPA's*/
INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING
SELECT DISTINCT 

	[txtCoverageNumber] as [txtCoverageNumber]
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
	--AND datExpiration >= '1/1/2005'



/* added 2010-01-05 (jrh): sets qvi/tpsc term dates = group expiration date where the member has open eneded coverage */
update mephitic.DBO.tblDimMemberCoverageSTAGING
set datExpiration = g.datExpiration	--set membercoverage expiration to group expiration
from mephitic.DBO.tblDimMemberCoverageSTAGING
		join cchpreport.dbo.tblDimGroup g
			on tblDimMemberCoverageSTAGING.txtGroupnumber = g.txtGroupNumber
	where 
		tblDimMemberCoverageSTAGING.txtDimSourceCode = 'QVI'
		and 
		tblDimMemberCoverageSTAGING.datExpiration = '9999-12-30 00:00:00.000'
		


/******************************************************************************


Load QNXT Data


******************************************************************************/

/* sTART QNXT LOAD*/
--insert production data
INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING

SELECT DISTINCT 

	[txtCoverageNumber] as [txtCoverageNumber]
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
INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING

SELECT DISTINCT 

	[txtCoverageNumber] as [txtCoverageNumber]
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
		from mephitic.dbo.tblDimMemberCoverageStaging
		where flgmembercoveragevalidated = 1
	) MC on mcs.txtcoveragenumber = mc.coverage
JOIN	(
			select distinct enrollid
			from PLANDATA_CLR.DBO.claim
		) claimenrollkeys 
	ON claimenrollkeys.enrollid = Replace(mcs.txtcoveragenumber,'QNX','') collate SQL_Latin1_General_Pref_CP1_CI_AS

where mc.coverage is null
	and (	mcs.dateffective = mcs.datexpiration
		)



/******************************************************************************


Load POWERSTEPP Data


******************************************************************************/

INSERT INTO mephitic.DBO.tblDimMemberCoverageSTAGING


		SELECT DISTINCT 
			[txtCoverageNumber] as [txtCoverageNumber]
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
			--AND datExpiration >= '1/1/2005'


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
update mephitic.DBO.tblDimMemberCoverageSTAGING
SET txtGroupnumber = X.TARGETGROUPNUMBER
FROM mephitic.dbo.tblCrossGroupNumber X
WHERE txtGroupnumber = X.SOURCEGROUPNUMBER
--	AND txtDimSourceCode =  x.sourcecode


--Standardize Relationship Codes
update mephitic.DBO.tblDimMemberCoverageSTAGING
SET txtdimrelationshipcode = X.targetrelationshipcode
FROM mephitic.dbo.tblCrossRelationshipCode X
WHERE TXTDIMRELATIONSHIPCODE = X.SourceRelationshipcode
	AND txtDimSourceCode =  x.sourcecode


/* 2010-12-07 (jrh): REMOVED... see below for better way to determine members)
-- 2010-07-27 (jrh): added in BPL QBPL100931 and BPL100810
--Change medicare PPO members to ppo group from advantage group
update mephitic.DBO.tblDimMemberCoverageSTAGING
SET txtGroupNumber = 'ELG1006191-PPO'
WHERE [txtDimBenefitPlanCode] in 
(
	'QBPL100931'     	--2010 Explorer + RX Plan (PPO)                               
	,'BPL100810'      	--Explorer + Rx (PPO) M                                       
	,'BPL100782'      	--z - DO NOT USE - Explorer + Rx Plan (PPO)   
)
*/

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


		update mephitic.DBO.tblDimMemberCoverageSTAGING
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

		update mephitic.DBO.tblDimMemberCoverageSTAGING
		SET txtGroupNumber = 'ELG1006191-HMO'
		FROM #tmpMedicareHMOMembers #tmpMedicareHMOMembers
		WHERE txtCoverageNumber collate SQL_Latin1_General_Pref_CP1_CI_AS = coverageid


		DROP TABLE 
			#tmpMedicareHMOMembers


END














