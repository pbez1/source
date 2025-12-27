USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_PharmacyDimensions]    Script Date: 10/26/2012 9:11:09 AM ******/
DROP PROCEDURE [dbo].[sp_INSERT_PharmacyDimensions]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_PharmacyDimensions]    Script Date: 10/26/2012 9:11:09 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/*	CHANGE LOG
Date		Developer		Description
2013-03-01	James Hanson	Added in Caremark Pal dimension inserts
2014-01-20	James Hanson	Updated Caremark tblDimRxPharmacy logic to not pull in most current record (prevents duplicates)
2014-10-30	James Hanson	Fixed issue with Caremark NDC Description (using wrong field)

*/

--execute [dbo].[sp_INSERT_PharmacyDimensions] 
CREATE PROCEDURE [dbo].[sp_INSERT_PharmacyDimensions] 

AS

TRUNCATE TABLE [tblDimRxPharmacy]

	INSERT INTO [tblDimRxPharmacy]
	
		SELECT DISTINCT
			pharmacy_no AS [txtPharmacyNumber]
			,pharmacy_nm AS [txtPharmacyName]
			,pharmacy_addr_txt AS [txtPharmacyAddress1]
			,pharmacy_addr2_alt_txt AS [txtPharmacyAddress2]
			,pharmacy_city_nm as [txtPharmacyCity]
			,pharmacy_state_cd as [txtPharmacyState]
			,pharmacy_zip_cd as [txtPharmacyZipCode]
			,pharmacy_phone_no as [txtPhoneNumber]
			,pharm_corp_no as [txtCorporateNumber]
			,pharm_corp_name as [txtCorporateName]
			,pharm_corp_addr as [txtCorporateAddress1]
			,pharm_corp_addr2 as [txtCorporateAddress2]
			,pharm_corp_city as [txtCorporateCity]
			,pharm_corp_state as [txtCorporateState]
			,pharm_corp_zip_code as [txtCorporateZipCode]
			,federal_tax_no as [txtFederalTaxId]
			, '' as txtNPI
			, 1 as flgPharmacyValidated
			FROM ESI_INPUT.DBO.esi_billing_pharm_hist h

			WHERE h.lastupdate =	(
										SELECT max(x.lastupdate) 
										FROM ESI_INPUT.DBO.esi_billing_pharm_hist x
										WHERE x.pharmacy_no = h.pharmacy_no
									)

				and pharmacy_no <> ''


		UNION
		--Caremark PAL (eff 1/1/2013)
		select DISTINCT
			PharmacyID as [txtPharmacyNumber]
			,PharmacyName as [txtPharmacyName]
			,PharmacyAddr1 as [txtPharmacyAddress1]
			,PharmacyAddr2 as [txtPharmacyAddress2]
			,PharmacyCity as [txtPharmacyCity]
			,PharmacyState as [txtPharmacyState]
			,PharmacyZip as [txtPharmacyZipCode]
			,PharmacyPhone as [txtPhoneNumber]
			,NULL as [txtCorporateNumber]
			,NULL as [txtCorporateName]
			,NULL as [txtCorporateAddress1]
			,NULL as [txtCorporateAddress2]
			,NULL as [txtCorporateCity]
			,NULL as [txtCorporateState]
			,NULL as [txtCorporateZipCode]
			,NULL as [txtFederalTaxId]
			,case 
				when PharmacyIDQualifier = '01'
					then PharmacyID
				else NULL
			end as txtNPI
			, 1 as flgPharmacyValidated
		FROM Mephitic.dbo.aaCaremarkRxClaimDetail
		where AdjudicationDate =	--pull in most current record
			(
			select max(sub.AdjudicationDate)
			from Mephitic.dbo.aaCaremarkRxClaimDetail sub
			where 
				aaCaremarkRxClaimDetail.PharmacyID = sub.PharmacyID
			)

		UNION

		SELECT DISTINCT
			'' AS [txtPharmacyNumber]
			,'No Value' AS [txtPharmacyName]
			,'' AS [txtPharmacyAddress1]
			,'' AS [txtPharmacyAddress2]
			,'' as [txtPharmacyCity]
			,'' as [txtPharmacyState]
			,'' as [txtPharmacyZipCode]
			,'' as [txtPhoneNumber]
			,'' as [txtCorporateNumber]
			,'' as [txtCorporateName]
			,'' as [txtCorporateAddress1]
			,'' as [txtCorporateAddress2]
			,'' as [txtCorporateCity]
			,'' as [txtCorporateState]
			,'' as [txtCorporateZipCode]
			,'' as [txtFederalTaxId]
			, '' as txtNPI
			, 1 as flgPharmacyValidated


--pulling most recent npi record from claims to populate on pharmacy record
UPDATE [tblDimRxPharmacy]
SET txtNPI  = rx.[txtPharmacyNPI]
FROM (select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx UNION select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx) rx
WHERE rx.[sysDimCalendarIdBilling] =	(	SELECT MAX(x.[sysDimCalendarIdBilling])
											FROM MEPHITIC.DBO.tblFactPharmacyClaimSTAGING x
											where rx.[sysDimRxPharmacyId] = x.[sysDimRxPharmacyId]
											AND LEN(x.[txtPharmacyNPI]) > 9
										)
	and rx.[sysDimRxPharmacyId] = [tblDimRxPharmacy].[txtPharmacyNumber]


--Adding addl pharmacies not in pharmacy table
INSERT INTO [tblDimRxPharmacy]
		SELECT DISTINCT
			[sysDimRxPharmacyId] AS [txtPharmacyNumber]
			,'Unknown' AS [txtPharmacyName]
			,'' AS [txtPharmacyAddress1]
			,'' AS [txtPharmacyAddress2]
			,'' as [txtPharmacyCity]
			,'' as [txtPharmacyState]
			,'' as [txtPharmacyZipCode]
			,'' as [txtPhoneNumber]
			,'' as [txtCorporateNumber]
			,'' as [txtCorporateName]
			,'' as [txtCorporateAddress1]
			,'' as [txtCorporateAddress2]
			,'' as [txtCorporateCity]
			,'' as [txtCorporateState]
			,'' as [txtCorporateZipCode]
			,'' as [txtFederalTaxId]
			, '' as txtNPI
			, 0 as flgPharmacyValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from Mephitic.dbo.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRxPharmacyId] not in 
											(
											 SELECT DISTINCT [txtPharmacyNumber]
											 FROM [tblDimRxPharmacy]
											)
		

TRUNCATE TABLE [tblDimRxNDCNumber]

	INSERT INTO [tblDimRxNDCNumber]

		SELECT DISTINCT
			ndc_no AS [txtNDCNumber]
			, MAX(drug_desc) AS [txtDrugDescription]
			, 1 as flgNDCNumberValidated
		FROM 
			ESI_INPUT.dbo.esi_billing_claim_hist
		WHERE
			ndc_no <> ''
		GROUP BY 
			ndc_no


		UNION

		SELECT 
			'' AS [txtNDCNumber]
			, 'No Value' as [txtDrugDescription]
			, 1 as flgNDCNumberValidated

	--711 Data, added 2012-06-18
	INSERT INTO [tblDimRxNDCNumber]
	select distinct
		ndc_no  AS [txtNDCNumber]
		,ndc_description as  [txtDrugDescription]
		, 1 as flgNDCNumberValidated
	FROM [711Rx_INPUT].dbo.[711Rx_NDC]
	where ndc_no not in (select [txtNDCNumber] from [tblDimRxNDCNumber])

	--Caremark PAL Data, added 2012-02-27
	INSERT INTO [tblDimRxNDCNumber]
	select distinct
		ProductID  AS [txtNDCNumber]
		,ProductName as  [txtDrugDescription]
		, 1 as flgNDCNumberValidated
	FROM Mephitic.dbo.aaCaremarkRxClaimDetail
	where ProductID not in (select [txtNDCNumber] from [tblDimRxNDCNumber])
	
	
--insert unknown ndc numbers  
INSERT INTO [tblDimRxNDCNumber]

		SELECT DISTINCT
			[sysDimRxNDCNumberId] AS [txtNDCNumber]
			, 'Unknown' AS [txtDrugDescription]
			, 0 as flgNDCNumberValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRxNDCNumberId] not in 
											(
											 SELECT DISTINCT [txtNDCNumber]
											 FROM [tblDimRxNDCNumber]
											)




--insert unknown BOCD numbers
INSERT INTO dbo.tblDimRxBasisOfCostDetermination

		SELECT DISTINCT
			[sysDimRxBasisOfCostDeTerminationId] AS txtBasisOfCostDeterminationCode
			, 'Unknown' AS txtBasisOfCostDeterminationDescription
			, 0 as flgBasisOfCostDeterminationValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx
		where [sysDimRxBasisOfCostDeTerminationId] not in 
											(
											 SELECT DISTINCT txtBasisOfCostDeterminationCode
											 FROM dbo.tblDimRxBasisOfCostDetermination
											)

--insert unknown billed basis codes numbers
INSERT INTO dbo.tblDimRxBilledBasis

		SELECT DISTINCT
			[sysDimRxBilledBasisId] AS txtBilledBasisCode
			, 'Unknown' AS txtBilledBasisDescription
			, 0  as flgBilledBasisValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRxBilledBasisId] not in 
											(
											 SELECT DISTINCT txtBilledBasisCode
											 FROM tblDimRxBilledBasis
											)



--insert unknown claim type codes
INSERT INTO dbo.tblDimRxClaimType

		SELECT DISTINCT
			[sysDimRXClaimTypeId] AS txtClaimTypeCode
			, 'Unknown' AS txtClaimTypeDescription
			, 0  as flgClaimTypeValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRXClaimTypeId] not in 
											(
											 SELECT DISTINCT txtClaimTypeCode
											 FROM tblDimRxClaimType
											)




--insert unknown compound codes
INSERT INTO dbo.tblDimRxCompound

		SELECT DISTINCT
			[sysDimRXCompoundId] AS txtCompoundCode
			, 'Unknown' AS txtCompoundDescription
			, 0  as flgCompoundValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRXCompoundId] not in 
											(
											 SELECT DISTINCT txtCompoundCode
											 FROM tblDimRxCompound
											)





--insert unknown daw codes
INSERT INTO dbo.tblDimRxDAWProductSelection

		SELECT DISTINCT
			[sysDimRxDAWProductSelectionId] AS txtDAWProductSelectionCode
			, 'Unknown' AS txtDAWProductSelectionDescription
			, 0  as flgDAWProductSelection

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRxDAWProductSelectionId] not in 
											(
											 SELECT DISTINCT txtDAWProductSelectionCode
											 FROM tblDimRxDAWProductSelection
											)



--insert unknown drug types
INSERT INTO dbo.tblDimRxDrugType

		SELECT DISTINCT
			[sysDimRxDrugTypeId] AS txtDrugTypeCode
			, 'Unknown' AS txtDrugTypeDescription
			, 0  as flgDrugTypeValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRxDrugTypeId] not in 
											(
											 SELECT DISTINCT txtDrugTypeCode
											 FROM tblDimRxDrugType
											)




--insert unknown fed drug classes
INSERT INTO dbo.tblDimRxFederalDrugClass

		SELECT DISTINCT
			[sysDimRxFederalDrugClassId] AS txtFederalDrugClassCode
			, 'Unknown' AS txtFederalDrugClassDescription
			, 0  as flgFederalDrugClassValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRxFederalDrugClassId] not in 
											(
											 SELECT DISTINCT txtFederalDrugClassCode
											 FROM tblDimRxFederalDrugClass
											)



--insert unknown formulary flag
INSERT INTO dbo.tblDimRXFormularyFlag

		SELECT DISTINCT
			[sysDimRxFormularyFlagId] AS txtFormularyFlag
			, 'Unknown' AS txtFormularyFlagDescription
			, 0  as flgFormularyFlagValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRxFormularyFlagId] not in 
											(
											 SELECT DISTINCT txtFormularyFlagCode
											 FROM tblDimRXFormularyFlag
											)



--insert unknown oth cov types
INSERT INTO dbo.tblDimRxOtherCoverage

		SELECT DISTINCT
			[sysDimRXOtherCoverageId] AS txtOtherCoverageCode
			, 'Unknown' AS txtOtherCoverageDescription
			, 0  as flgOtherCoverageValidated

		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRXOtherCoverageId] not in 
											(
											 SELECT DISTINCT txtOtherCoverageCode
											 FROM tblDimRxOtherCoverage
											)



--insert unknown pharmacy types
INSERT INTO dbo.tblDimRxPharmacyType

		SELECT DISTINCT
			[sysDimRxPharmacyTypeId] AS txtPharmacyTypeCode
			, 'Unknown' AS txtPharmacyTypeDescription
			, 0  as flgPharmacyTypeValidated


		FROM (
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
				UNION 
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
				UNION
				select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
			) rx

		where [sysDimRxPharmacyTypeId] not in 
											(
											 SELECT DISTINCT txtPharmacyTypeCode
											 FROM tblDimRxPharmacyType
											)

		


PRINT 'Inserting Unknown Members From Rx Claims'

INSERT  INTO tblDimMember
        SELECT  sysdimmemberid,'Unknown','Unknown','','','','','','','','','','','','','',''
						,'','','','','','','','','','','','','','',0,'','','',''
               
        FROM    ( SELECT DISTINCT
                            sysdimmemberid
					FROM    (
								select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
								UNION 
								select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
								UNION
								select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
							) rx
                ) asdf
        WHERE   sysdimmemberid NOT IN	(	SELECT DISTINCT
												txtMemberNumber
											FROM
												 dbo.tblDimMember
										)
	



		
PRINT 'Inserting Unknown Group Numbers On Rx Claims'

INSERT  INTO tblDimGroup
        SELECT  sysdimgroupid,
                'Unknown',
                NULL,
                NULL,
                '',
                'Unknown',
                'Unknown',
                'Unknown',
				'',
				'',
				'',
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				0,
				NULL,
				NULL,
				NULL,
				NULL,
				'Unknown',
				NULL,
				NULL,
				NULL
						
        FROM    (	SELECT DISTINCT
                        sysdimgroupid
					FROM
						(
							select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
							UNION 
							select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
							UNION
							select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
						) rx
                ) asdf
        WHERE   sysdimgroupid NOT IN	(	SELECT DISTINCT
												txtGroupNumber
											FROM    
												dbo.tblDimGroup 
										)








PRINT 'Inserting Unknown Formulary Status Codes into rxformularystatus'

INSERT  INTO dbo.tblDimRxFormularyStatus
        SELECT  sysdimRxFormularyStatusid,'Unknown',0
               
        FROM    ( SELECT DISTINCT
                            sysdimRxFormularyStatusid
					FROM    (
								select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING rx 
								UNION 
								select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_711Rx
								UNION
								select * from MEPHITIC.DBO.tblFactPharmacyClaimSTAGING_CaremarkPAL
							) rx
                ) asdf
        WHERE   sysdimRxFormularyStatusid NOT IN	(	SELECT DISTINCT
												txtFormularyStatusCode
											FROM
												 dbo.tblDimRxFormularyStatus
										)











GO


