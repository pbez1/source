USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblDimProvider]    Script Date: 1/8/2015 9:31:04 AM ******/
DROP PROCEDURE [dbo].[sp_INSERT_tblDimProvider]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblDimProvider]    Script Date: 1/8/2015 9:31:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--execute [dbo].[sp_INSERT_tblDimProvider] 
CREATE PROCEDURE [dbo].[sp_INSERT_tblDimProvider] 

AS


PRINT 'Loading Affiliation STAGING Tables'

TRUNCATE TABLE	MEPHITIC.DBO.tbldimProviderAffiliationNetworkSTAGING

INSERT INTO		MEPHITIC.DBO.tbldimProviderAffiliationNetworkSTAGING

SELECT DISTINCT	affiliation.provid AS sysDimProviderId,
				affiliation.affiliateid AS sysDimNetworkID,
				CONVERT(VARCHAR(10),affiliation.effdate,101) AS DatEffective,
				CONVERT(VARCHAR(10),affiliation.termdate,101) AS DatExpiration,
				CONVERT(VARCHAR(10),affiliation.createdate,101) as DatCreate,
				CONVERT(VARCHAR(10),affiliation.lastupdate,101) as DatLastUpdated

FROM			PLANDATA_CLR.DBO.AFFILIATION affiliation

WHERE			affiliation.affiltype = 'Network'
				AND
				affiliation.provid <> ''


TRUNCATE TABLE	MEPHITIC.DBO.tbldimProviderAffiliationVENDORSTAGING

INSERT INTO		MEPHITIC.DBO.tbldimProviderAffiliationVENDORSTAGING

SELECT DISTINCT	affiliation.provid AS sysDimProviderId,
				affiliation.affiliateid AS sysDimVendorID,
				CONVERT(VARCHAR(10),affiliation.effdate,101) AS DatEffective,
				CONVERT(VARCHAR(10),affiliation.termdate,101) AS DatExpiration,
				CONVERT(VARCHAR(10),affiliation.createdate,101) as DatCreate,
				CONVERT(VARCHAR(10),affiliation.lastupdate,101) as DatLastUpdated

FROM			PLANDATA_CLR.DBO.AFFILIATION affiliation

WHERE			affiliation.affiltype IN ('GROUP','DIRECT')
				AND
				affiliation.provid <> ''


PRINT 'Dropping Foreign Key Relationships of Affiliation Tables'

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimProviderAffiliationNetwork_tblDimNetwork]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimProviderAffiliationNetwork]'))
ALTER TABLE [dbo].[tblDimProviderAffiliationNetwork] DROP CONSTRAINT [FK_tblDimProviderAffiliationNetwork_tblDimNetwork]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimProviderAffiliationNetwork_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimProviderAffiliationNetwork]'))
ALTER TABLE [dbo].[tblDimProviderAffiliationNetwork] DROP CONSTRAINT [FK_tblDimProviderAffiliationNetwork_tblDimProvider]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimProviderAffiliationVendor_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimProviderAffiliationVendor]'))
ALTER TABLE [dbo].[tblDimProviderAffiliationVendor] DROP CONSTRAINT [FK_tblDimProviderAffiliationVendor_tblDimProvider]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblDimProviderAffiliationVendor_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblDimProviderAffiliationVendor]'))
ALTER TABLE [dbo].[tblDimProviderAffiliationVendor] DROP CONSTRAINT [FK_tblDimProviderAffiliationVendor_tblDimVendor]


/*  Begin dbo.tblDimProvider  */

PRINT 'Inserting providers'

TRUNCATE TABLE tblDimProvider


/*********Begin Powerstepp Provider Load**************/

		INSERT INTO tblDimProvider

		   SELECT DISTINCT
			null AS sysdimProviderIdParentProvider
			,Provider.provno AS [txtProviderCode]
			  ,case when fornam = '2' then rtrim(ltrim(fstnam))+' '+rtrim(ltrim(midnam))+' '+rtrim(ltrim(lstnam))+' '+rtrim(ltrim(titlcd)) 
						when fornam = '3' then rtrim(ltrim(fstnam))+' '+rtrim(ltrim(midnam))+' '+rtrim(ltrim(lstnam)) 
						when fornam = '9' then rtrim(ltrim(lstnam))+rtrim(ltrim(fstnam))+rtrim(ltrim(midnam))+rtrim(ltrim(titlcd)) 
							else rtrim(ltrim(lstnam)) 
					end AS  [txtProviderName]
			  ,NULL AS [txtProviderDescription]
			  ,case when fornam = '2' then rtrim(ltrim(fstnam))+' '+rtrim(ltrim(midnam))+' '+rtrim(ltrim(lstnam))+' '+rtrim(ltrim(titlcd)) 
						when fornam = '3' then rtrim(ltrim(fstnam))+' '+rtrim(ltrim(midnam))+' '+rtrim(ltrim(lstnam)) 
						when fornam = '9' then rtrim(ltrim(lstnam))+rtrim(ltrim(fstnam))+rtrim(ltrim(midnam))+rtrim(ltrim(titlcd)) 
							else rtrim(ltrim(lstnam)) 
					end AS [txtFullName]
			  ,rtrim(provider.lstnam) AS [txtLastName]
			  ,rtrim(provider.fstnam) AS [txtFirstName]
			  ,rtrim(provider.midnam) AS [txtMiddleName]
			  /*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
			  ,isnull(provider.titlcd,'') AS [txtTitle]
			  ,NULL AS [sysOrganizationId]
			  ,NULL AS [sysPersonId]
			  ,NULL AS [txtRefNamePrefix]
			  ,NULL AS [sysRefNamePrefixId]
			  ,NULL AS [sysGeoGeographyIdMailing]
			  ,provider.adrln1 AS [txtMailingAddress1]
			  ,provider.adrln2 AS [txtMailingAddress2]
			  ,provider.citycd AS [txtMailingCityName]
			  ,provider.stacod AS [txtMailingStateName]
			  ,provider.zipcod AS [txtMailingZipCodeName]
			  ,rtrim(provider.citycd)+', '+rtrim(provider.stacod)+' '+rtrim(provider.zipcod) AS [txtMailingCityStateZipName]
			  ,null --max(geo.County) AS [txtMailingCountyName]
			  ,NULL AS [sysGeoGeographyIdPhysical]
			  ,provider.adrln1 AS [txtPhysicalAddress1]
			  ,provider.adrln2 AS [txtPhysicalAddress2]
			  ,provider.citycd AS [txtPhysicalCityName]
			  ,provider.stacod AS [txtPhysicalStateName]
			  ,provider.zipcod AS [txtPhysicalZipCodeName]
			  ,rtrim(provider.citycd)+', '+rtrim(provider.stacod)+' '+rtrim(provider.zipcod) AS [txtPhysicalCityStateZipName]
			  ,null --geo.County) AS [txtPhysicalCountyName]
			  /*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
			  ,REPLACE(REPLACE(REPLACE(REPLACE(provider.workph,'-',''),'(',''),')',''),'.','') AS [txtPhoneNumber]
			  ,npi.npi AS [txtNPI]
			  ,provider.fednum AS [txtFederalTaxID]
			  ,provider.prvupn as [txtUPIN]
			  ,provider.liceno as [txtLicenseNumber]
			  ,provider.fdanum as [txtFDANumber]
			  ,provider.prvtyp as [txtProviderTypeCode]
			  ,provtype.descrp as [txtProviderTypeName]
			  ,provider.specd1 as [txtProviderSpecialtyCode1]
			  ,primaryspecialty.descrp as [txtProviderSpecialtyName1]
			  ,provider.specd2 as [txtProviderSpecialtyCode2]
			  ,secondaryspecialty.descrp as [txtProviderSpecialtyName2]
			  ,1 AS [flgProviderValidated]
			  ,NULL AS [sysDimSourceId]
			  ,'COI' AS [txtDimSourceCode]
			  ,NULL AS [sysDimSourceIdActual]
			  ,'COI' AS [txtDimSourceCodeActual]

			FROM
				coistepp.dbo.Provider provider WITH (NOLOCK)
				LEFT OUTER JOIN coistepp.dbo.providerNPI npi WITH (NOLOCK)
					ON npi.ProviderNumber = provider.provno
				LEFT OUTER JOIN coistepp.dbo.spectype primaryspecialty WITH (NOLOCK)
					ON primaryspecialty.speccd = provider.specd1 
				LEFT OUTER JOIN coistepp.dbo.spectype secondaryspecialty WITH (NOLOCK)
					ON secondaryspecialty.speccd = provider.specd2 
			--	LEFT OUTER JOIN OR1SQL02.ClearChoiceV2.dbo.vw_geoinformation geo  WITH (NOLOCK)
			--		ON geo.zipcode = provider.zipcod
				LEFT OUTER JOIN coistepp.dbo.provtype provtype WITH (NOLOCK)
					ON provtype.prvtyp = provider.prvtyp 

			WHERE provider.provno <> ''




		UPDATE tblDimProvider
		SET [txtProviderSpecialtyCode1] = x1.txttargetspecialtycode
		FROM MEPHITIC.DBO.tblcrossspecialtycode x1
		where [txtProviderSpecialtyCode1] = x1.txtsourcespecialtycode

		UPDATE tblDimProvider
		SET [txtProviderSpecialtyCode2] = x2.txttargetspecialtycode
		FROM MEPHITIC.DBO.tblcrossspecialtycode x2
		where [txtProviderSpecialtyCode2] = x2.txtsourcespecialtycode




/*********END Powerstepp Provider Load**************/



/*********Add '' Record for FK relationships to unknown**************/

		INSERT INTO tblDimProvider

			SELECT
			null AS sysdimProviderIdParentProvider
				, '' AS [txtProviderCode]
				,'No Value' AS [txtProviderName]
				,NULL AS [txtProviderDescription]
				,'No Value' AS [txtFullName]
				,'No Value' AS [txtLastName]
				,'' AS [txtFirstName]
				,'' AS [txtMiddleName]
				 /*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
				,'' AS [txtTitle]
				,NULL AS [sysOrganizationId]
				,NULL AS [sysPersonId]
				,NULL AS [txtRefNamePrefix]
				,NULL AS [sysRefNamePrefixId]
				,NULL AS [sysGeoGeographyIdMailing]
				,'' AS [txtMailingAddress1]
				,'' AS [txtMailingAddress2]
				,'' AS [txtMailingCityName]
				,'' AS [txtMailingStateName]
				,'' AS [txtMailingZipCodeName]
				,'' AS [txtMailingCityStateZipName]
				,null --geo.County) AS [txtMailingCountyName]
				,NULL AS [sysGeoGeographyIdPhysical]
				,'' AS [txtPhysicalAddress1]
				,'' AS [txtPhysicalAddress2]
				,'' AS [txtPhysicalCityName]
				,'' AS [txtPhysicalStateName]
				,'' AS [txtPhysicalZipCodeName]
				,'' AS [txtPhysicalCityStateZipName]
				,null --geo.County) AS [txtPhysicalCountyName]
				/*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
			    ,'' AS [txtPhoneNumber]
				,'' AS [txtNPI]
				,'' AS [txtFederalTaxID]
				,'' as [txtUPIN]
				,'' as [txtLicenseNumber]
				,'' as [txtFDANumber]
				,'' as [txtProviderTypeCode]
				,'' as [txtProviderTypeName]
				, '' as [txtProviderSpecialtyCode1]
				,'' as [txtProviderSpecialtyName1]
				,'' as [txtProviderSpecialtyCode2]
				,'' as [txtProviderSpecialtyName2]
				,1 AS [flgProviderValidated]
				,NULL AS [sysDimSourceId]
				,'' AS [txtDimSourceCode]
				,NULL AS [sysDimSourceIdActual]
				,'' AS [txtDimSourceCodeActual]




/*********Begin PHTECH Provider Load**************/

		INSERT INTO tblDimProvider

			SELECT DISTINCT
			null AS sysdimProviderIdParentProvider
				, provider.provider_id AS [txtProviderCode]
				,CASE WHEN provider.first_name is null or provider.first_name = ''
						THEN RTRIM(isnull(provider.last_name,'')) 
							ELSE
								ltrim(rtrim(isnull(provider.first_name,'')))+ ' ' +
								case 
									when datalength(ltrim(rtrim(isnull(provider.middle_name,'')))) = 0 then ltrim(rtrim(isnull(provider.last_name,'')))
									else ltrim(rtrim(isnull(provider.middle_name,''))) + ' ' +
									ltrim(rtrim(isnull(provider.last_name,''))) 
								end
				end   AS [txtProviderName]
				,NULL AS [txtProviderDescription]
				,CASE WHEN provider.first_name is null or provider.first_name = ''
						THEN RTRIM(isnull(provider.last_name,'')) 
							ELSE
								ltrim(rtrim(isnull(provider.first_name,'')))+ ' ' +
								case 
									when datalength(ltrim(rtrim(isnull(provider.middle_name,'')))) = 0 then ltrim(rtrim(isnull(provider.last_name,'')))
									else ltrim(rtrim(isnull(provider.middle_name,''))) + ' ' +
									ltrim(rtrim(isnull(provider.last_name,''))) 
								end 
				end AS [txtFullName]
				,isnull(provider.last_name,'') AS [txtLastName]
				,isnull(provider.first_name,'') AS [txtFirstName]
				,isnull(provider.middle_name,'') AS [txtMiddleName]
				 /*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
				,ISNULL(provider.Name_Suffix,'') AS [txtTitle]
				,NULL AS [sysOrganizationId]
				,NULL AS [sysPersonId]
				,NULL AS [txtRefNamePrefix]
				,NULL AS [sysRefNamePrefixId]
				,NULL AS [sysGeoGeographyIdMailing]
				,'' AS [txtMailingAddress1]
				,'' AS [txtMailingAddress2]
				,'' AS [txtMailingCityName]
				,'' AS [txtMailingStateName]
				,'' AS [txtMailingZipCodeName]
				,'' AS [txtMailingCityStateZipName]
				,null --geo.County) AS [txtMailingCountyName]
				,NULL AS [sysGeoGeographyIdPhysical]
				,'' AS [txtPhysicalAddress1]
				,'' AS [txtPhysicalAddress2]
				,'' AS [txtPhysicalCityName]
				,'' AS [txtPhysicalStateName]
				,'' AS [txtPhysicalZipCodeName]
				,'' AS [txtPhysicalCityStateZipName]
				,null --geo.County) AS [txtPhysicalCountyName]
				/*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
			    ,'' AS [txtPhoneNumber]
				,'' as txtNPI --npi.provider_id_map_ud AS [txtNPI]
				,'' as txtFederalTaxId -- tin.provider_id_map_ud AS [txtFederalTaxID]
				,'' as txtUPIN -- upin.provider_id_map_ud as [txtUPIN]
				,'' as [txtLicenseNumber]
				,'' as [txtFDANumber]
				,'' as [txtProviderTypeCode]
				,'' as [txtProviderTypeName]
				,'' as [txtProviderSpecialtyCode1] -- ISNULL(specialty1.specialty_ud,'') as [txtProviderSpecialtyCode1]
				,'' as [txtProviderSpecialtyName1] -- ISNULL(specialty1.specialty_nm,'') as [txtProviderSpecialtyName1]
				--update below due to dupes
				,'' as [txtProviderSpecialtyCode2]
				,'' as [txtProviderSpecialtyName2]
				,1 AS [flgProviderValidated]
				,NULL AS [sysDimSourceId]
				,'PHT' AS [txtDimSourceCode]
				,NULL AS [sysDimSourceIdActual]
				,'PHT' AS [txtDimSourceCodeActual]


		FROM PHTECHFULL.DBO.provider provider 

		WHERE provider.provider_id <> ''


		--update address info 
		UPDATE tblDimProvider
		set [txtMailingAddress1] = address1
			, [txtMailingAddress2] = address2
			, [txtMailingCityName] = city
			, [txtMailingStateName] = state
			, [txtMailingZipCodeName] = zip
			, [txtMailingCityStateZipName] = rtrim(CITY) + ', ' + RTRIM(STATE) + ' ' + RTRIM(ZIP)
			, [txtPhysicalAddress1] = address1
			, [txtPhysicalAddress2] = address2
			, [txtPhysicalCityName] = city
			,  [txtPhysicalStateName] = state 
			, [txtPhysicalZipCodeName] = zip
			, [txtPhysicalCityStateZipName] = rtrim(CITY) + ', ' + RTRIM(STATE) + ' ' + RTRIM(ZIP)


		FROM	(
					select provider.provider_id AS providercode
						, po.address1 AS address1
						, po.address2 AS address2
						, po.city as city
						, po.state as state
						, po.zipcode AS zip
					FROM PHTECHFULL.DBO.PROVIDER provider
						join PHTECHFULL.DBO.PROVIDER_PRACTICE_OFFICE ppo 
							on provider.provider_id = ppo.provider_id
		--					and ppo.default_practice_office = 1
						join PHTECHFULL.DBO.PRACTICE_OFFICE po
							on po.practice_office_id = ppo.practice_office_id


					where po.address1 <> ''
				) addressinfo

		where txtdimsourcecode = 'PHT'
			AND addressinfo.providercode = txtprovidercode


		UPDATE tblDimProvider
		set txtNPI = npi.npi

		FROM	(
					select distinct
						provider.provider_id AS providercode
						, npi.provider_id_map_ud as npi
					FROM PHTECHFULL.DBO.PROVIDER provider
						join PHTECHFULL.DBO.provider_id_map npi 
							on provider.provider_id = npi.provider_id
							and npi.provider_id_map_category_id = 3


					where npi.provider_id_map_ud <> ''
				) npi

		where txtdimsourcecode = 'PHT'
			AND npi.providercode = txtprovidercode




		UPDATE tblDimProvider
		set txtFederalTaxId = taxid.taxid

		FROM	(
					select distinct 
						provider.provider_id AS providercode
						, taxid.provider_id_map_ud as taxid
					FROM PHTECHFULL.DBO.PROVIDER provider
						join PHTECHFULL.DBO.provider_id_map taxid 
							on provider.provider_id = taxid.provider_id
							and taxid.provider_id_map_category_id = 4


					where taxid.provider_id_map_ud <> ''
				) taxid

		where txtdimsourcecode = 'PHT'
			AND taxid.providercode = txtprovidercode





		UPDATE tblDimProvider
		set txtUPIN = upin.upin

		FROM	(
					select distinct 
						provider.provider_id AS providercode
						, upin.provider_id_map_ud as upin
					FROM PHTECHFULL.DBO.PROVIDER provider
						join PHTECHFULL.DBO.provider_id_map upin 
							on provider.provider_id = upin.provider_id
							and upin.provider_id_map_category_id = 5


					where upin.provider_id_map_ud <> ''
				) upin

		where txtdimsourcecode = 'PHT'
			AND upin.providercode = txtprovidercode




		UPDATE tblDimProvider
		set txtProviderSpecialtyCode1 = specialty1.code
			, txtProviderSpecialtyName1 = specialty1.[name]

		FROM	(
					select distinct 
						provider.provider_id AS providercode
						, specialty.specialty_ud as code
						, specialty.specialty_nm AS [name]
					
					FROM PHTECHFULL.DBO.PROVIDER provider
						join PHTECHFULL.DBO.provider_specialty  provider_specialty
							on provider.provider_id = provider_specialty.provider_id
							and provider_specialty.primary_specialty = 1

						join PHTECHFULL.DBO.specialty  specialty
							on specialty.specialty_id = provider_specialty.specialty_id

				) specialty1

		where txtdimsourcecode = 'PHT'
			AND specialty1.providercode = txtprovidercode


		--second round of specialty 1's for those not assigned as primary
		UPDATE tblDimProvider
		set txtProviderSpecialtyCode1 = specialty1.code
			, txtProviderSpecialtyName1 = specialty1.[name]

		FROM	(
					select distinct 
						provider.provider_id AS providercode
						, specialty.specialty_ud as code
						, specialty.specialty_nm AS [name]
					
					FROM PHTECHFULL.DBO.PROVIDER provider
						join PHTECHFULL.DBO.provider_specialty  provider_specialty
							on provider.provider_id = provider_specialty.provider_id

						join PHTECHFULL.DBO.specialty  specialty
							on specialty.specialty_id = provider_specialty.specialty_id

				) specialty1

		where txtdimsourcecode = 'PHT'
			AND specialty1.providercode = txtprovidercode
			and txtProviderSpecialtyCode1 = ''




		--CHANGING legacy coi specialtyies to standard taxonomies
		UPDATE tblDimProvider
		SET [txtProviderSpecialtyCode1] = x1.txttargetspecialtycode
		FROM MEPHITIC.DBO.tblcrossspecialtycode x1
		where [txtProviderSpecialtyCode1] = x1.txtsourcespecialtycode




/*********End PHTECH Provider Load**************/




/*********Being qvi Provider Load**************/
		INSERT INTO tblDimProvider

			SELECT DISTINCT
			null AS sysdimProviderIdParentProvider
				, provider.provno AS [txtProviderCode]
				,provider.[name] AS [txtProviderName]
				,NULL AS [txtProviderDescription]
				,provider.[name] AS [txtFullName]
				,provider.[name] AS [txtLastName]
				,'' AS [txtFirstName]
				,'' AS [txtMiddleName]
				 /*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
				,provider.titlcd AS [txtTitle]
				,NULL AS [sysOrganizationId]
				,NULL AS [sysPersonId]
				,NULL AS [txtRefNamePrefix]
				,NULL AS [sysRefNamePrefixId]
				,NULL AS [sysGeoGeographyIdMailing]
				,provider.adrln1 AS [txtMailingAddress1]
				,provider.adrln2 AS [txtMailingAddress2]
				,provider.citycd AS [txtMailingCityName]
				,provider.stacd AS [txtMailingStateName]
				,provider.zipcod AS [txtMailingZipCodeName]
				,rtrim(provider.citycd)+', '+rtrim(provider.stacd)+' '+rtrim(provider.zipcod)  AS [txtMailingCityStateZipName]
				,null --geo.County) AS [txtMailingCountyName]
				,NULL AS [sysGeoGeographyIdPhysical]
				,provider.adrln1 AS [txtPhysicalAddress1]
				,provider.adrln2 AS [txtPhysicalAddress2]
				,provider.citycd AS [txtPhysicalCityName]
				,provider.stacd AS [txtPhysicalStateName]
				,provider.zipcod AS [txtPhysicalZipCodeName]
				,rtrim(provider.citycd)+', '+rtrim(provider.stacd)+' '+rtrim(provider.zipcod)  AS [txtPhysicalCityStateZipName]
				,null --geo.County) AS [txtPhysicalCountyName]
				/*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
			    , REPLACE(REPLACE(REPLACE(REPLACE(provider.workph,'-',''),'(',''),')',''),'.','') AS [txtPhoneNumber]
				,'' as txtNPI --npi.provider_id_map_ud AS [txtNPI]
				,'' as txtFederalTaxId -- tin.provider_id_map_ud AS [txtFederalTaxID]
				,'' as txtUPIN -- upin.provider_id_map_ud as [txtUPIN]
				,'' as [txtLicenseNumber]
				,'' as [txtFDANumber]
				,'' as [txtProviderTypeCode]
				,'' as [txtProviderTypeName]
				,'' as [txtProviderSpecialtyCode1] -- ISNULL(specialty1.specialty_ud,'') as [txtProviderSpecialtyCode1]
				,'' as [txtProviderSpecialtyName1] -- ISNULL(specialty1.specialty_nm,'') as [txtProviderSpecialtyName1]
				--update below due to dupes
				,'' as [txtProviderSpecialtyCode2]
				,'' as [txtProviderSpecialtyName2]
				,1 AS [flgProviderValidated]
				,NULL AS [sysDimSourceId]
				,'QVI' AS [txtDimSourceCode]
				,NULL AS [sysDimSourceIdActual]
				,'QVI' AS [txtDimSourceCodeActual]


		from 
				COISTEPP.DBO.qvi_prov_raw PROVIDER


		where	
			qvi_raw_recd = 
						(
							select max(qvi_raw_recd) 
							from COISTEPP.DBO.qvi_prov_raw
							--meaningless JOIN due to server compatibility bug between 2000 and 2005
							left join CCHPREPORT.dbo.tbldimprovider x1
								on qvi_prov_raw.provno = x1.sysid
							where provno=PROVIDER.provno
						) 
			and provno not in
							(
								select provno 
								from COISTEPP.DBO.qvi_prov_raw 
								--meaningless JOIN due to server compatibility bug between 2000 and 2005
								left join CCHPREPORT.dbo.tbldimprovider x2
									on qvi_prov_raw.provno = x2.sysid

								where qvi_raw_recd = 
													(
														select max(qvi_raw_recd) 
														from COISTEPP.DBO.qvi_prov_raw
														--meaningless JOIN due to server compatibility bug between 2000 and 2005
														left join CCHPREPORT.dbo.tbldimprovider x3
															on qvi_prov_raw.provno = x3.sysid
														where provno=PROVIDER.provno
													) 
								group by provno having count(1)>1
							)

			and  provider.provno <> ''

/*********End qvi Provider Load**************/



/*********Begin QNXT Provider Load**************/

		INSERT INTO tblDimProvider

			SELECT DISTINCT
			null AS sysdimProviderIdParentProvider
				, provider.provid AS [txtProviderCode]
				,CASE WHEN entity.firstname is null or entity.firstname = ''
						THEN RTRIM(isnull(entity.lastname,'')) 
							ELSE
								ltrim(rtrim(isnull(entity.firstname,'')))+ ' ' +
								case 
									when datalength(ltrim(rtrim(isnull(entity.middlename,'')))) = 0 then ltrim(rtrim(isnull(entity.lastname,''))) 
									else ltrim(rtrim(isnull(entity.middlename,''))) + ' ' +
									ltrim(rtrim(isnull(entity.lastname,''))) 
								end
				end   AS [txtProviderName]
				,NULL AS [txtProviderDescription]
				,CASE WHEN entity.firstname is null or entity.firstname = ''
						THEN RTRIM(isnull(entity.lastname,'')) 
							ELSE
								ltrim(rtrim(isnull(entity.firstname,'')))+ ' ' +
								case 
									when datalength(ltrim(rtrim(isnull(entity.middlename,'')))) = 0 then ltrim(rtrim(isnull(entity.lastname,''))) 
									else ltrim(rtrim(isnull(entity.middlename,''))) + ' ' +
									ltrim(rtrim(isnull(entity.lastname,''))) 
								end
				 end    AS [txtFullName]
				,entity.lastname AS [txtLastName]
				,entity.firstname AS [txtFirstName]
				,entity.middlename AS [txtMiddleName]
				,provider.profdesig AS [txtTitle]
				,NULL AS [sysOrganizationId]
				,NULL AS [sysPersonId]
				,NULL AS [txtRefNamePrefix]
				,NULL AS [sysRefNamePrefixId]
				,NULL AS [sysGeoGeographyIdMailing]
				,entity.addr1 AS [txtMailingAddress1]
				,entity.addr2 AS [txtMailingAddress2]
				,entity.city AS [txtMailingCityName]
				,entity.state AS [txtMailingStateName]
				,entity.zip AS [txtMailingZipCodeName]
				,rtrim(entity.city)+', '+rtrim(entity.state)+' '+rtrim(entity.zip)  AS [txtMailingCityStateZipName]
				,county --geo.County) AS [txtMailingCountyName]	--2012-04-11 (jrh): added county name back in
				,NULL AS [sysGeoGeographyIdPhysical]
				,entity.phyaddr1 AS [txtPhysicalAddress1]
				,entity.phyaddr2 AS [txtPhysicalAddress2]
				,entity.phycity AS [txtPhysicalCityName]
				,entity.phystate AS [txtPhysicalStateName]
				,entity.phyzip AS [txtPhysicalZipCodeName]
				--2012-04-11 (jrh): added county name back in
				,rtrim(entity.phycity)+', '+rtrim(entity.phystate)+' '+rtrim(entity.phyzip)  AS [txtPhysicalCityStateZipName]
				,phycounty --geo.County) AS [txtPhysicalCountyName]
				/*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
			    ,entity.phone AS [txtPhoneNumber]
				,PROVIDER.NPI as txtNPI 
				,PROVIDER.FEDID as txtFederalTaxId 
				,PROVIDER.UPIN as txtUPIN 
				,'' AS TXTLICENSENUMBER 
				,ISNULL(dea.deanumber,'') as [txtFDANumber]
				,'' as [txtProviderTypeCode]
				,'' as [txtProviderTypeName]
				,'' as [txtProviderSpecialtyCode1] -- ISNULL(specialty1.specialty_ud,'') as [txtProviderSpecialtyCode1]
				,'' as [txtProviderSpecialtyName1] -- ISNULL(specialty1.specialty_nm,'') as [txtProviderSpecialtyName1]
				,'' as [txtProviderSpecialtyCode2]
				,'' as [txtProviderSpecialtyName2]
				,1 AS [flgProviderValidated]
				,NULL AS [sysDimSourceId]
				,'QNX' AS [txtDimSourceCode]
				,NULL AS [sysDimSourceIdActual]
				,'QNX' AS [txtDimSourceCodeActual]


		from plandata_clr.dbo.affiliation affiliation
			join PLANDATA_CLR.DBO.provider provider
				on affiliation.provid = provider.provid
			join PLANDATA_CLR.DBO.entity entity 
				ON provider.entityid = entity.entid
			left join plandata_clr.dbo.dea dea
				on dea.provid = provider.provid


		where affiliation.affiltype in ('group','direct')

		and  provider.provid <> ''


/*********Adding in provid's off claims with no affiliation tied to them **************/

		INSERT INTO tblDimProvider

			SELECT DISTINCT
			null AS sysdimProviderIdParentProvider
				, provider.provid AS [txtProviderCode]
				,CASE WHEN entity.firstname is null or entity.firstname = ''
						THEN RTRIM(isnull(entity.lastname,'')) 
							ELSE
								ltrim(rtrim(isnull(entity.firstname,'')))+ ' ' +
								case 
									when datalength(ltrim(rtrim(isnull(entity.middlename,'')))) = 0 then ''
									else ltrim(rtrim(isnull(entity.middlename,''))) + ' ' +
									ltrim(rtrim(isnull(entity.lastname,''))) 
								end
				end   AS [txtProviderName]
				,NULL AS [txtProviderDescription]
				,CASE WHEN entity.firstname is null or entity.firstname = ''
						THEN RTRIM(isnull(entity.lastname,'')) 
							ELSE
								ltrim(rtrim(isnull(entity.firstname,'')))+ ' ' +
								case 
									when datalength(ltrim(rtrim(isnull(entity.middlename,'')))) = 0 then ''
									else ltrim(rtrim(isnull(entity.middlename,''))) + ' ' +
									ltrim(rtrim(isnull(entity.lastname,''))) 
								end
				 end    AS [txtFullName]
				,entity.lastname AS [txtLastName]
				,entity.firstname AS [txtFirstName]
				,entity.middlename AS [txtMiddleName]
				,provider.profdesig AS [txtTitle]
				,NULL AS [sysOrganizationId]
				,NULL AS [sysPersonId]
				,NULL AS [txtRefNamePrefix]
				,NULL AS [sysRefNamePrefixId]
				,NULL AS [sysGeoGeographyIdMailing]
				,entity.addr1 AS [txtMailingAddress1]
				,entity.addr2 AS [txtMailingAddress2]
				,entity.city AS [txtMailingCityName]
				,entity.state AS [txtMailingStateName]
				,entity.zip AS [txtMailingZipCodeName]
				,rtrim(entity.city)+', '+rtrim(entity.state)+' '+rtrim(entity.zip)  AS [txtMailingCityStateZipName]
				,county --geo.County) AS [txtMailingCountyName]	--2012-04-11 (jrh): added county name back in
				,NULL AS [sysGeoGeographyIdPhysical]
				,entity.phyaddr1 AS [txtPhysicalAddress1]
				,entity.phyaddr2 AS [txtPhysicalAddress2]
				,entity.phycity AS [txtPhysicalCityName]
				,entity.phystate AS [txtPhysicalStateName]
				,entity.phyzip AS [txtPhysicalZipCodeName]
				,rtrim(entity.phycity)+', '+rtrim(entity.phystate)+' '+rtrim(entity.phyzip)  AS [txtPhysicalCityStateZipName]
				--2012-04-11 (jrh): added county name back in
				,phycounty --geo.County) AS [txtPhysicalCountyName]
				/*  Added 4-23-2009 - ajs - CCHPReport -  Build 1.0.1  */
			    ,entity.phone AS [txtPhoneNumber]
				,PROVIDER.NPI as txtNPI 
				,PROVIDER.FEDID as txtFederalTaxId 
				,PROVIDER.UPIN as txtUPIN 
				,'' AS TXTLICENSENUMBER 
				,ISNULL(dea.deanumber,'') as [txtFDANumber]
				,'' as [txtProviderTypeCode]
				,'' as [txtProviderTypeName]
				,'' as [txtProviderSpecialtyCode1] -- ISNULL(specialty1.specialty_ud,'') as [txtProviderSpecialtyCode1]
				,'' as [txtProviderSpecialtyName1] -- ISNULL(specialty1.specialty_nm,'') as [txtProviderSpecialtyName1]
				,'' as [txtProviderSpecialtyCode2]
				,'' as [txtProviderSpecialtyName2]
				,1 AS [flgProviderValidated]
				,NULL AS [sysDimSourceId]
				,'QNX' AS [txtDimSourceCode]
				,NULL AS [sysDimSourceIdActual]
				,'QNX' AS [txtDimSourceCodeActual]

		FROM 
			Plandata_clr.dbo.claim c
			 left join Plandata_clr.dbo.affiliation a on 
				  c.provid = a.provid
				  and a.affiltype in ('group','direct')
			 join Plandata_clr.dbo.PROVIDER provider 
			  ON c.provid = provider.provid
			 join Plandata_clr.dbo.entity entity
			  on provider.entityid = entity.entid
			left join plandata_clr.dbo.dea dea
				on dea.provid = provider.provid
		WHERE 
			a.provid is null AND
			provider.provid <> '' AND
			provider.provid COLLATE SQL_Latin1_General_CP1_CI_AS 
					NOT IN (
								select distinct 
									txtprovidercode 
								FROM 
									CCHPREPORT.DBO.tbldimProvider

							)




		/*********Update QNXT Provider Load Data**************/

		UPDATE tblDimProvider
		set txtProviderSpecialtyCode1 = specialty1.code


		FROM	(
					select distinct 
						PROVID as providercode
						, specialtycode as code
					
					FROM plandata_clr.dbo.provspecialty
					where spectype = 'primary'

				) specialty1

		where txtdimsourcecode = 'QNX'
			AND specialty1.providercode collate SQL_Latin1_General_CP1_CI_AS = txtprovidercode
			and txtProviderSpecialtyCode1 = ''


		--second round specialtymatch
		UPDATE tblDimProvider
		set txtProviderSpecialtyCode1 = specialty1.code


		FROM	(
					select distinct 
						PROVID as providercode
						, specialtycode as code
					
					FROM plandata_clr.dbo.provspecialty
				) specialty1

		where txtdimsourcecode = 'QNX'
			AND specialty1.providercode collate SQL_Latin1_General_CP1_CI_AS = txtprovidercode
			and txtProviderSpecialtyCode1 = ''


		--license find
		UPDATE tblDimProvider
		set TXTLICENSENUMBER = license.licenseid
		from plandata_clr.dbo.license license
		where txtdimsourcecode = 'QNX'
			AND license.provid collate SQL_Latin1_General_CP1_CI_AS = txtprovidercode


/*********End QNXT Provider Load**************/


PRINT 'Insert No PCP Assinged into tblDimProvider'
INSERT INTO [CCHPReport].[dbo].[tblDimProvider]
     VALUES
     (
			null
          ,'NoPCPAssigned'
           ,'No PCP Assigned'
           ,'No PCP Assigned'
           ,'No PCP Assigned'
           ,'No PCP Assigned'
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
          ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,1
           ,''
           ,''
           ,''
           ,''
           
	)
/**********standardize all specialtycodes*******/

		UPDATE tbldimProvider
		set txtproviderspecialtyname1 = taxonomy.txttaxonomyname
		from tbldimTaxonomy taxonomy
		where txtproviderspecialtycode1 = taxonomy.txttaxonomycode


		UPDATE tbldimProvider
		set txtproviderspecialtyname2 = taxonomy.txttaxonomyname
		from tbldimTaxonomy taxonomy
		where txtproviderspecialtycode2 = taxonomy.txttaxonomycode


		--SETTING NAMES TO '' IF NO VALUE  
		UPDATE tbldimProvider
		set txtproviderspecialtyname1 = ''
		where txtproviderspecialtyname1 = 'No Value'

		UPDATE tbldimProvider
		set txtproviderspecialtyname2 = ''
		where txtproviderspecialtyname2 = 'No Value'




/**********standardize all county info*******/

		UPDATE tbldimProvider
		set [txtMailingCountyName] = geo.MCZT_COUNTY_NAME
		from mephitic.dbo.tblCrossZiptoCounty geo
		where left(tbldimprovider.txtMailingZipcodename,5) = geo.MCZT_ZIP_CODE
			and isnull([txtMailingCountyName],'') = ''
	
		
		UPDATE tbldimProvider
		set [txtPhysicalCountyName] = geo.MCZT_COUNTY_NAME
		from mephitic.dbo.tblCrossZiptoCounty geo
		where left(tbldimprovider.txtPhysicalZipCodename,5) = geo.MCZT_ZIP_CODE
			and isnull([txtPhysicalCountyName],'') = ''





/*  Begin dbo.tblDimNetwork*/
		
		PRINT 'Inserting Networks'

		TRUNCATE TABLE tblDimNetwork

		INSERT INTO tblDimNetwork
			SELECT  'Out', 'Out Of Network',0,1
			UNION ALL 
			SELECT  'In','In Network',1,1 
			--  The following were removed as it was determined that QNXT did not track
			--  at the claim level what networks a particular claim line hit, therefore,
			--  it was decided to use a generic In or Out of network template for the 
			--  time being.  AJS  11-8-2008

			--	UNION ALL SELECT  'AMP' , 'COI','American Pine','Yes', 'COI',1 
			--	UNION ALL SELECT  'BMC' , 'COI','Bend Memorial Clinic','Yes', 'COI',1 
			--	UNION ALL SELECT  'CCHP', 'COI','CCHP Medicare Advantage','Yes', 'COI',1
			--	UNION ALL SELECT  'CIN' , 'COI','Consider In Network','Yes', 'COI',1
			--	UNION ALL SELECT  'CTWS', 'COI','Confeterated Tribes ','Yes', 'COI',1
			--	UNION ALL SELECT  'HCD' , 'COI','HC Direct','Yes', 'COI',1
			--	UNION ALL SELECT  'HDHP', 'COI','HDHP Preferred PPO','Yes', 'COI',1
			--	UNION ALL SELECT  'HLT' , 'COI','Healthscape','Yes', 'COI',1
			--	UNION ALL SELECT  'IPA' , 'COI','IPA','Yes', 'COI',1
			--	UNION ALL SELECT  'IPN' , 'COI','Idaho Physicians Network','Yes', 'COI',1
			--	UNION ALL SELECT  'MDCR', 'COI','CCHP Medicare Advantage','Yes', 'COI',1
			--	UNION ALL SELECT  'MHN' , 'COI','Healthscape','Yes', 'COI',1
			--	UNION ALL SELECT  'MTP' , 'COI','Multi-Plan','Yes', 'COI',1
			--	UNION ALL SELECT  'MVPS', 'COI','Mid-Valley Physicians','Yes', 'COI',1
			--	UNION ALL SELECT  'NNW' , 'COI','National Network','Yes', 'COI',1
			--	UNION ALL SELECT  'OHP' , 'COI','COIHS','Yes', 'COI',1
			--	UNION ALL SELECT  'OMAP', 'COI','COIHS','Yes', 'COI',1
			--	UNION ALL SELECT  'PERS', 'COI','PERS','Yes', 'COI',1
			--	UNION ALL SELECT  'PORT', 'COI','Portability','Yes', 'COI',1
			--	UNION ALL SELECT  'POS' , 'COI','Select - POS','Yes', 'COI',1
			--	UNION ALL SELECT  'PPO' , 'COI','Preferred PPO','Yes', 'COI',1
			--	UNION ALL SELECT  '', 'QVI', 'Out Of Network','No', 'QVI',1
			--	UNION ALL SELECT  'BMCH', 'QVI','Bend Memorial Clinic Vision Hardware','Yes', 'QVI',1
			--	UNION ALL SELECT  'BMCV', 'QVI','Bend Memorial Clinic Vision Exam','Yes', 'QVI',1
			--	UNION ALL SELECT  'CC10', 'QVI','Select - POS','Yes', 'QVI',1
			--	UNION ALL SELECT  'CCOE', 'QVI','Exceptions Approved By CCHP','Yes', 'QVI',1
			--	UNION ALL SELECT  'CCOP', 'QVI','Contracted Rented Network','Yes', 'QVI',1
			--	UNION ALL SELECT  'CCOS', 'QVI','Coalition America','Yes', 'QVI',1
			--	UNION ALL SELECT  'CCPF', 'QVI','Preferred PPO','Yes', 'QVI',1
			--	UNION ALL SELECT  'ESI', 'ESI','Express Scripts','Yes', 'ESI',1


		--ADDING QNXT NETWORKS INTO TBLDIMNETWORK    

		INSERT INTO tblDimNetwork
			SELECT DISTINCT
				network.provid AS txtNetworkCode,
				network.fullname AS txtNetworkName,
				NULL AS flgInNetwork,
				1 AS flgNetworkValidated
			FROM 
				PLANDATA_CLR.DBO.AFFILIATION affiliation
				JOIN PLANDATA_CLR.DBO.provider network
					ON affiliation.affiliateid = network.provid
			WHERE 
				affiliation.affiltype = 'NETWORK'



		PRINT 'Adding Unknown Networks'


		INSERT INTO tblDimNetwork
			SELECT  sysdimnetworkid,
					'Unknown',
					NULL,
					0
			FROM	(	SELECT DISTINCT
								sysdimnetworkid
							FROM
								mephitic.dbo.tblFactClaimLineSTAGING
					 ) asdf
			WHERE   sysdimnetworkid NOT IN		(	SELECT DISTINCT
														txtNetworkCode
													FROM
														dbo.tblDimNetwork
												)		


		PRINT 'Adding Unknown Networks from Provider Affiliation Table'

		INSERT INTO tblDimNetwork
			SELECT  sysdimnetworkid,
					'Unknown',
					NULL,
					0
			FROM	(	SELECT DISTINCT
								sysdimnetworkid
							FROM
								mephitic.dbo.tbldimProviderAffiliationNetworkSTAGING
					 ) asdf
			WHERE   sysdimnetworkid NOT IN		(	SELECT DISTINCT
														txtNetworkCode
													FROM
														dbo.tblDimNetwork
												)		


/*  End dbo.tblDimNetwork  */





/*  Begin  dbo.tblDimVendor */
		print 'Inserting Vendor Records'


		TRUNCATE TABLE tblDimVendor

		--adding phtech recrods not found in coi data entered above  
		INSERT INTO tbldimvendor

			--2012-02-12 (jrh): updating vendor addresses to pull from new phtech vendor address tables
			SELECT DISTINCT	--[address].*,
				   vendor.vendor_ud as [txtVendorCode]
				  ,vendor.vendor_nm as [txtVendorName]
				  ,null as [txtVendorDescription]
				  ,vendor.vendor_nm as [txtFullName]
				  ,vendor.vendor_nm as [txtLastName]
				  ,'' as [txtFirstName]
				  ,'' as [txtMiddleName]
				  ,null as [sysOrganizationId]
				  ,null as [sysPersonId]
				  ,null as [txtRefNamePrefix]
				  ,null as [sysRefNamePrefixId]
				  ,null as [sysGeoGeographyIdMailing]
				  ,address_billing.address1 as [txtMailingAddress1]
				  ,address_billing.address2 as [txtMailingAddress2]
				  ,address_billing.city as [txtMailingCityName]
				  ,address_billing.state as [txtMailingStateName]
				  ,address_billing.zipcode as [txtMailingZipCodeName]
				  ,rtrim(address_billing.city) +', ' + rtrim(address_billing.state) + ' ' + rtrim(address_billing.zipcode)  as [txtMailingCityStateZipName]
				  ,NULL -- geo.County as [txtMailingCountyName]
				  ,null as [sysGeoGeographyIdPhysical]
				  ,address_physical.address1 as   [txtPhysicalAddress1]
				  ,address_physical.address2 as [txtPhysicalddress2]
				  ,address_physical.city as [txtPhysicalCityName]
				  ,address_physical.state  as [txtPhysicalStateName]
				  ,address_physical.zipcode as [txtPhysicalZipCodeName]
				  ,rtrim(address_physical.city) +', ' + rtrim(address_physical.state) + ' ' + rtrim(address_physical.zipcode) as [txtPhysicalCityStateZipName]
				  ,NULL -- geo.County as [txtPhysicalCountyName]
				  ,vendor.npi as [txtNPI]
				  ,vendor.tax_id as [txtFederalTaxID]
				  ,1 as [flgVendorValidated]
				  ,null as [sysDimSourceId]
				  ,'PHT' as [txtDimSourceCode]
				  ,null as [sysDimSourceIdActual]
				  ,'PHT' as [txDimSourceCodeActual]

			FROM PHTECHFULL.DBO.VENDOR
				--physical
				LEFT JOIN  PHTECHFULL.DBO.vendor_address as vendor_address_physical
					  ON vendor.vendor_id = vendor_address_physical.vendor_id
					  and vendor_address_physical.address_type_id = 3	--physical address
				LEFT JOIN  PHTECHFULL.DBO.[address] as address_physical
					  ON vendor_address_physical.address_id = address_physical.address_id
				--mailing
				LEFT JOIN  PHTECHFULL.DBO.vendor_address as vendor_address_billing
					  ON vendor.vendor_id = vendor_address_billing.vendor_id
					  and vendor_address_billing.address_type_id = 1	--mailing
				LEFT JOIN  PHTECHFULL.DBO.[address] as address_billing
					  ON vendor_address_billing.address_id = address_billing.address_id
			where vendor_ud <> ''

				UNION

			SELECT
			   '' as [txtVendorCode]
			  ,'No Value' as [txtVendorName]
			  ,null as [txtVendorDescription]
			  ,'No Value' as [txtFullName]
			  ,'No Value' as [txtLastName]
			  ,'' as [txtFirstName]
			  ,'' as [txtMiddleName]
			  ,null as [sysOrganizationId]
			  ,null as [sysPersonId]
			  ,null as [txtRefNamePrefix]
			  ,null as [sysRefNamePrefixId]
			  ,null as [sysGeoGeographyIdMailing]
			  ,'' as [txtMailingAddress1]
			  ,'' as [txtMailingAddress2]
			  ,'' as [txtMailingCityName]
			  ,'' as [txtMailingStateName]
			  ,'' as [txtMailingZipCodeName]
			  ,'' as [txtMailingCityStateZipName]
			  ,NULL -- geo.County as [txtMailingCountyName]
			  ,null as [sysGeoGeographyIdPhysical]
			  ,'' as   [txtPhysicalAddress1]
			  ,'' as [txtPhysicalddress2]
			  ,'' as [txtPhysicalCityName]
			  ,'' as [txtPhysicalStateName]
			  ,'' as [txtPhysicalZipCodeName]
			  ,'' as [txtPhysicalCityStateZipName]
			  ,NULL -- geo.County as [txtPhysicalCountyName]
			  ,'' as [txtNPI]
			  ,'' as [txtFederalTaxID]
			  ,1 as [flgVendorValidated]
			  ,null as [sysDimSourceId]
			  ,'' as [txtDimSourceCode]
			  ,null as [sysDimSourceIdActual]
			  ,'' as [txDimSourceCodeActual]


		INSERT INTO tblDimVendor
			--adding COI recrods not found in phtech data entered above  
			SELECT  DISTINCT
			   vendor.vendor as [txtVendorCode]
				, case when fmtcod = '2' then rtrim(ltrim(fstnam))+' '+rtrim(ltrim(midnam))+' '+rtrim(ltrim(lstnam))+' '+rtrim(ltrim(titlcd)) 
						when fmtcod = '3' then rtrim(ltrim(fstnam))+' '+rtrim(ltrim(midnam))+' '+rtrim(ltrim(lstnam)) 
						when fmtcod = '9' then rtrim(ltrim(lstnam))+rtrim(ltrim(fstnam))+rtrim(ltrim(midnam))+rtrim(ltrim(titlcd)) 
						else rtrim(ltrim(lstnam)) 
				end as [txtVendorName]
			  ,null as [txtVendorDescription]
			  , case when fmtcod = '2' then rtrim(ltrim(fstnam))+' '+rtrim(ltrim(midnam))+' '+rtrim(ltrim(lstnam))+' '+rtrim(ltrim(titlcd)) 
						when fmtcod = '3' then rtrim(ltrim(fstnam))+' '+rtrim(ltrim(midnam))+' '+rtrim(ltrim(lstnam)) 
						when fmtcod = '9' then rtrim(ltrim(lstnam))+rtrim(ltrim(fstnam))+rtrim(ltrim(midnam))+rtrim(ltrim(titlcd)) 
						else rtrim(ltrim(lstnam)) 
				end as [txtFullName]
			  ,rtrim(vendor.lstnam) as [txtLastName]
			  ,rtrim(vendor.fstnam) as [txtFirstName]
			  ,rtrim(vendor.midnam) as [txtMiddleName]
			  ,null as [sysOrganizationId]
			  ,null as [sysPersonId]
			  ,null as [txtRefNamePrefix]
			  ,null as [sysRefNamePrefixId]
			  ,null as [sysGeoGeographyIdMailing]
			  ,vendor.adrln1 as [txtMailingAddress1]
			  ,vendor.adrln2 as [txtMailingAddress2]
			  ,vendor.citycd as [txtMailingCityName]
			  ,vendor.stacod as [txtMailingStateName]
			  ,vendor.zipcod as [txtMailingZipCodeName]
			  ,rtrim(vendor.citycd)+', '+rtrim(vendor.stacod)+' '+rtrim(vendor.zipcod) as [txtMailingCityStateZipName]
			  ,NULL -- geo.County as [txtMailingCountyName]
			  ,null as [sysGeoGeographyIdPhysical]
			  ,vendor.adrln1 as   [txtPhysicalAddress1]
			  ,vendor.adrln2 as [txtPhysicalddress2]
			  ,vendor.citycd as [txtPhysicalCityName]
			  ,vendor.stacod as [txtPhysicalStateName]
			  ,vendor.zipcod as [txtPhysicalZipCodeName]
			  ,rtrim(vendor.citycd)+', '+rtrim(vendor.stacod)+' '+rtrim(vendor.zipcod) as [txtPhysicalCityStateZipName]
			  ,NULL -- geo.County as [txtPhysicalCountyName]
			  ,'' as [txtNPI]
			  ,vendor.fedtax as [txtFederalTaxID]
			  ,1 as [flgVendorValidated]
			  ,null as [sysDimSourceId]
			  ,'COI' as [txtDimSourceCode]
			  ,null as [sysDimSourceIdActual]
			  ,'COI' as [txDimSourceCodeActual]

			 FROM   COISTEPP.DBO.vendor vendor WITH (NOLOCK)
			--		LEFT OUTER JOIN OR1SQL02.ClearChoiceV2.dbo.vw_geoinformation geo WITH (NOLOCK)
			--				ON geo.zipcode = vendor.zipcod

			WHERE 
				vendor.vendor <> ''
				and vendor.vendor NOT IN (SELECT txtvendorcode from tbldimvendor)
				



		--	 FROM   COISTEPP_REPORTING.dbo.vw_all_vendor vendor WITH (NOLOCK)
		--	--		LEFT OUTER JOIN OR1SQL02.ClearChoiceV2.dbo.vw_geoinformation geo WITH (NOLOCK)
		--	--				ON geo.zipcode = vendor.zipcod



		



		--adding qnxt vendor codes
		INSERT INTO tblDimVendor

			SELECT DISTINCT
			   provider.provid as [txtVendorCode]
			  ,CASE WHEN entity.firstname is null or entity.firstname = ''
								THEN RTRIM(isnull(entity.lastname,'')) 
									ELSE
										ltrim(rtrim(isnull(entity.firstname,'')))+ ' ' +
										case 
											when datalength(ltrim(rtrim(isnull(entity.middlename,'')))) = 0 then ltrim(rtrim(isnull(entity.lastname,''))) 
											else ltrim(rtrim(isnull(entity.middlename,''))) + ' ' +
											ltrim(rtrim(isnull(entity.lastname,''))) 
										end
						end   as [txtVendorName]
			  ,null as [txtVendorDescription]
			  ,CASE WHEN entity.firstname is null or entity.firstname = ''
								THEN RTRIM(isnull(entity.lastname,'')) 
									ELSE
										ltrim(rtrim(isnull(entity.firstname,'')))+ ' ' +
										case 
											when datalength(ltrim(rtrim(isnull(entity.middlename,'')))) = 0 then ltrim(rtrim(isnull(entity.lastname,''))) 
											else ltrim(rtrim(isnull(entity.middlename,''))) + ' ' +
											ltrim(rtrim(isnull(entity.lastname,''))) 
										end
						end    as [txtFullName]
			  ,entity.lastname as [txtLastName]
			  ,entity.firstname as [txtFirstName]
			  ,entity.middlename as [txtMiddleName]
			  ,null as [sysOrganizationId]
			  ,null as [sysPersonId]
			  ,null as [txtRefNamePrefix]
			  ,null as [sysRefNamePrefixId]
			  ,null as [sysGeoGeographyIdMailing]
			  ,entity.addr1 AS [txtMailingAddress1]
			  ,entity.addr2 AS [txtMailingAddress2]
			  ,entity.city AS [txtMailingCityName]
			  ,entity.state AS [txtMailingStateName]
			  ,entity.zip AS [txtMailingZipCodeName]
			  ,rtrim(entity.city)+', '+rtrim(entity.state)+' '+rtrim(entity.zip)  AS [txtMailingCityStateZipName]
			  ,county -- geo.County as [txtMailingCountyName]	 --2012-04-11 (jrh): added back in
			  ,null as [sysGeoGeographyIdPhysical]
				,entity.phyaddr1 AS [txtPhysicalAddress1]
				,entity.phyaddr2 AS [txtPhysicalddress2]
				,entity.phycity AS [txtPhysicalCityName]
				,entity.phystate AS [txtPhysicalStateName]
				,entity.phyzip AS [txtPhysicalZipCodeName]
				,rtrim(entity.phycity)+', '+rtrim(entity.phystate)+' '+rtrim(entity.phyzip)  AS [txtPhysicalCityStateZipName]
			  ,phycounty -- geo.County as [txtPhysicalCountyName] --2012-04-11 (jrh): added back in
			  ,provider.npi as [txtNPI]
			  ,provider.fedid as [txtFederalTaxID]
			  ,1 as [flgVendorValidated]
			  ,null as [sysDimSourceId]
			  ,'QNX' as [txtDimSourceCode]
			  ,null as [sysDimSourceIdActual]
			  ,'QNX' as [txDimSourceCodeActual]


				from plandata_clr.dbo.affiliation affiliation
					join PLANDATA_CLR.DBO.provider provider
						on affiliation.affiliateid = provider.provid
					join PLANDATA_CLR.DBO.entity entity 
						ON provider.entityid = entity.entid

				where affiliation.affiltype in ('group','direct')
				and  provider.provid <> ''


		

		--
		--
		--/*Adding Pharmacy Providers*/
		--INSERT  INTO tblDimVendor
		--SELECT DISTINCT 
		--
		--	   esi.pharmacynumber as [txtVendorCode]
		--      ,MAX(esi.pharmacyname) as [txtVendorName]
		--      ,null as [txtVendorDescription]
		--      ,MAX(esi.pharmacyname) as [txtFullName]
		--      ,MAX(esi.pharmacyname) as [txtLastName]
		--      ,'' as [txtFirstName]
		--      ,'' as [txtMiddleName]
		--      ,null as [sysOrganizationId]
		--      ,null as [sysPersonId]
		--      ,null as [txtRefNamePrefix]
		--      ,null as [sysRefNamePrefixId]
		--      ,null as [sysGeoGeographyIdMailing]
		--      ,MAX(esi.PharmacyAddress) as [txtMailingAddress1]
		--      ,'' as [txtMailingAddress2]
		--      ,MAX(esi.PharmacyLocationCity) as [txtMailingCityName]
		--      ,MAX(esi.PharmacyLocationState) as [txtMailingStateName]
		--      ,MAX(esi.PharmacyZipCode) as [txtMailingZipCodeName]
		--      ,MAX(rtrim(esi.PharmacyLocationCity)+', '+rtrim(esi.PharmacyLocationState)+' '+rtrim(esi.PharmacyZipCode)) as [txtMailingCityStateZipName]
		--      ,NULL -- max(geo.County) as [txtMailingCountyName]
		--      ,null as [sysGeoGeographyIdPhysical]
		--      ,MAX(esi.PharmacyAddress)  as [txtPhysicalAddress1]
		--      ,'' as [txtPhysicalddress2]
		--      ,MAX(esi.PharmacyLocationCity) as [txtPhysicalCityName]
		--      ,MAX(esi.PharmacyLocationState) as [txtPhysicalStateName]
		--      ,MAX(esi.PharmacyZipCode) as [txtPhysicalZipCodeName]
		--      ,MAX(rtrim(esi.PharmacyLocationCity)+', '+rtrim(esi.PharmacyLocationState)+' '+rtrim(esi.PharmacyZipCode)) as [txtPhysicalCityStateZipName]
		--      ,NULL --MAX(geo.County) as [txtPhysicalCountyName]
		--      ,'' as [txtNPI]
		--      ,MAX(esi.ProviderFederalTaxID) as [txtFederalTaxID]
		--      ,1 as [flgVendorValidated]
		--      ,null as [sysDimSourceId]
		--      ,'ESI' as [txtDimSourceCode]
		--      ,null as [sysDimSourceIdActual]
		--      ,'ESI' as [txDimSourceCodeActual]
		--    
		--
		--FROM    COISTEPP_REPORTING.dbo.vw_all_esi_pharmacyclaimrecord esi WITH (NOLOCK)
		----		LEFT OUTER JOIN OR1SQL02.ClearChoiceV2.dbo.vw_geoinformation geo WITH (NOLOCK)
		----			ON geo.zipcode = esi.PharmacyZipCode
		--WHERE esi.datefilled >= '1/1/2006' and esi.pharmacynumber <> ''
		--GROUP BY esi.pharmacynumber


		UPDATE tbldimVendor
		set [txtMailingCountyName] = geo.MCZT_COUNTY_NAME
		from mephitic.dbo.tblCrossZiptoCounty geo
		where left(tbldimVendor.txtMailingZipcodename,5) = geo.MCZT_ZIP_CODE
		and isnull(txtMailingCountyName,'') = ''
		
		UPDATE tbldimVendor
		set [txtPhysicalCountyName] = geo.MCZT_COUNTY_NAME
		from mephitic.dbo.tblCrossZiptoCounty geo
		where left(tbldimVendor.txtPhysicalZipCodename,5) = geo.MCZT_ZIP_CODE
		and isnull(txtPhysicalCountyName,'') = ''




		PRINT 'Inserting Unknown Vendors'

		INSERT  INTO tblDimVendor
				SELECT  sysdimvendorid,'Unknown','','Unknown','Unknown','','','','','','','','','','','',''
										,'','','','','','','','','','','','',0 AS VALIDATED,'','','',''
		               
				FROM    ( SELECT DISTINCT
									sysdimvendorid
							FROM    mephitic.dbo.tblFactClaimLineSTAGING 
						) asdf
				WHERE   sysdimvendorid NOT IN (	SELECT DISTINCT
														txtVendorCode
													FROM
														 dbo.tblDimVendor
												)





PRINT 'Inserting Unknown Vendors for PCP Affiliations'
	INSERT  INTO tblDimVendor
	VALUES
           ('UnknownVendorPCP'
           ,'Unknown Vendor PCP'
           ,'Unknown Vendor PCP'
           ,'Unknown Vendor PCP'
           ,'Unknown Vendor PCP'
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,1 
           ,''
           ,''
           ,''
           ,''
)


PRINT 'Inserting No PCP Assigned'
	INSERT  INTO tblDimVendor
	VALUES
           ('NoVendorPCP'
           ,'No Vendor PCP Assigned'
           ,'No Vendor PCP Assigned'
           ,'No Vendor PCP Assigned'
           ,'No Vendor PCP Assigned'
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,1 
           ,''
           ,''
           ,''
           ,''
)

/*  End dbo.tblDimVendor  */



/***********Find unknown values***************/


		PRINT 'Inserting Unknown Providers From Claims'


		INSERT  INTO tblDimProvider
				SELECT  NULL, sysdimproviderid,'','','','','','','','','','','','','','','','','','','','','','','','',
							'','','','','','','','','','','','','','','',0 AS validated,'','','',''
		               
				FROM    (  SELECT DISTINCT
								sysdimproviderid
							FROM
								mephitic.dbo.tblFactClaimLineSTAGING
						) asdf
				WHERE   sysdimproviderid  NOT IN	(	SELECT DISTINCT
															txtProviderCode
														FROM
															dbo.tblDimProvider
													)



		PRINT 'Inserting Unknown Providers From Rx Claims'


		INSERT  INTO tblDimProvider
				SELECT  NULL, sysdimproviderid,'','','','','','','','','','','','','','','','','','','','','','','','',
							'','','','','','','','','','','','','','','',0 AS validated,'','','',''
		               
				FROM    (  SELECT DISTINCT
								sysdimproviderid
							FROM
								mephitic.dbo.tblFactPharmacyClaimSTAGING
						) asdf
				WHERE   sysdimproviderid  NOT IN	(	SELECT DISTINCT
															txtProviderCode
														FROM
															dbo.tblDimProvider
													)



/*  All this removed for CCHPREPORT build 1.5.1  AJS  */

/*

		PRINT 'Inserting Unknown Providers From Referto authorizations'


		INSERT  INTO tblDimProvider
				SELECT  NULL, txtProviderNameReferTo,'','','','','','','','','','','','','','','','','','','','','','','','',
							'','','','','','','','','','','','','','','',0 AS validated,'','','',''
		               
				FROM    (  SELECT DISTINCT
								txtProviderNameReferTo
							FROM
								mephitic.dbo.tblFactAuthorizationSTAGING
						) asdf
				WHERE   txtProviderNameReferTo NOT IN	(	SELECT DISTINCT
																txtProviderCode
															FROM
																dbo.tblDimProvider
														)

		PRINT 'Inserting Unknown Providers From Referring Providers on authorizations'


		INSERT  INTO tblDimProvider
				SELECT  NULL, txtProviderNameReferring,'','','','','','','','','','','','','','','','','','','','','','','','',
							'','','','','','','','','','','','','','','',0 AS validated,'','','',''
		               
				FROM    (  SELECT DISTINCT
								txtProviderNameReferring
							FROM
								mephitic.dbo.tblFactAuthorizationSTAGING
						) asdf
				WHERE   txtProviderNameReferring NOT IN	(	SELECT DISTINCT
																txtProviderCode
															FROM
																dbo.tblDimProvider
														)


*/




		PRINT 'Inserting Unknown Providers from Provider Affiliation Vendor Table'

		INSERT  INTO tblDimProvider
				SELECT  NULL, sysdimProviderId,'','','','','','','','','','','','','','','','','','','','','','','','',
							'','','','','','','','','','','','','','','',0 AS validated,'','','',''
		               
				FROM    (  SELECT DISTINCT
								sysdimProviderId
							FROM
								mephitic.dbo.tblDimProviderAffiliationVendorSTAGING
						) asdf
				WHERE   sysdimProviderId NOT IN	(	SELECT DISTINCT
																txtProviderCode
															FROM
																dbo.tblDimProvider
														)


		PRINT 'Inserting Unknown Providers from Provider Affiliation Network Table'

		INSERT  INTO tblDimProvider
				SELECT  NULL, sysdimProviderId,'','','','','','','','','','','','','','','','','','','','','','','','',
							'','','','','','','','','','','','','','','',0 AS validated,'','','',''
		               
				FROM    (  SELECT DISTINCT
								sysdimProviderId
							FROM
								mephitic.dbo.tblDimProviderAffiliationNetworkSTAGING
						) asdf
				WHERE   sysdimProviderId NOT IN	(	SELECT DISTINCT
																txtProviderCode
															FROM
																dbo.tblDimProvider
														)




	/*  Added for CCHPReport Build 1.7.0  AJS  */

	PRINT 'Inserting Unknown Providers from Auth Data'

			INSERT  INTO tblDimProvider
					SELECT  NULL, sysdimProviderIdReferring,'','','','','','','','','','','','','','','','','','','','','','','','',
								'','','','','','','','','','','','','','','',0 AS validated,'','','',''
			               
					FROM    (  SELECT DISTINCT
									sysdimProviderIdReferring
								FROM
									mephitic.dbo.tblFactAuthorizationSTAGING
							) asdf
					WHERE   sysdimProviderIdReferring NOT IN	(	SELECT DISTINCT
																		txtProviderCode
																	FROM
																		dbo.tblDimProvider
																)

			INSERT  INTO tblDimProvider
					SELECT  NULL, sysdimProviderIdReferring,'','','','','','','','','','','','','','','','','','','','','','','','',
								'','','','','','','','','','','','','','','',0 AS validated,'','','',''
			               
					FROM    (  SELECT DISTINCT
									sysdimProviderIdReferring
								FROM
									mephitic.dbo.tblFactAuthorizationLineSTAGING
							) asdf
					WHERE   sysdimProviderIdReferring NOT IN	(	SELECT DISTINCT
																		txtProviderCode
																	FROM
																		dbo.tblDimProvider
																)



		INSERT  INTO tblDimProvider
					SELECT  NULL, sysdimProviderIdReferTo,'','','','','','','','','','','','','','','','','','','','','','','','',
								'','','','','','','','','','','','','','','',0 AS validated,'','','',''
			               
					FROM    (  SELECT DISTINCT
									sysdimProviderIdReferTo
								FROM
									mephitic.dbo.tblFactAuthorizationSTAGING
							) asdf
					WHERE   sysdimProviderIdReferTo NOT IN	(	SELECT DISTINCT
																		txtProviderCode
																	FROM
																		dbo.tblDimProvider
																)

			PRINT 'Inserting Unknown Providers from Auth Data'

			INSERT  INTO tblDimProvider
					SELECT  NULL, sysdimProviderIdReferTo,'','','','','','','','','','','','','','','','','','','','','','','','',
								'','','','','','','','','','','','','','','',0 AS validated,'','','',''
			               
					FROM    (  SELECT DISTINCT
									sysdimProviderIdReferTo
								FROM
									mephitic.dbo.tblFactAuthorizationLineSTAGING
							) asdf
					WHERE   sysdimProviderIdReferTo NOT IN	(	SELECT DISTINCT
																		txtProviderCode
																	FROM
																		dbo.tblDimProvider
																)



/*  DEFINE PARENT CHILD HIEARCHY WITHING PROVIDER RECORDS  */

		--setting parent id for coistepp provider records based off of qnxt/coi crosswalk
		UPDATE tbldimProvider
		SET sysDimProviderIdParent = parentid
		FROM
			(
				SELECT distinct
					P.sysid as parentid
						, q.*
				from 
					vsdimprovider p
				join mephitic.dbo.tblCrossProviderSourcetoQnxtId q
					ON p.providercode = q.qnxtproviderid
				
			) parent

		WHERE tbldimProvider.txtprovidercode = parent.coisteppproviderid
		and tbldimProvider.txtDimSourceCOde = 'COI'
					
				

		--setting parent id for qvi provider records based off of qnxt/qvi crosswalk
		UPDATE tbldimProvider
		SET sysDimProviderIdParent = parentid
		FROM
			(
				SELECT distinct
					P.sysid as parentid
						, q.*
				from 
					vsdimprovider p
				join mephitic.dbo.tblCrossProviderSourcetoQnxtId q
					ON p.providercode = q.qnxtproviderid
			
			) parent

		WHERE tbldimProvider.txtprovidercode = parent.qviproviderid
		and tbldimProvider.txtDimSourceCOde = 'QVI'

		--2011-12-21 (jrh): removing phtech parent provider xwalk as Phtech is now the only active data source... we don't want this to map to old records
		/*
		--setting parent id for phtech provider records based off of qnxt/pht crosswalk
		UPDATE tbldimProvider
		SET sysDimProviderIdParent = parentid
		FROM
			(
				SELECT distinct
					P.sysid as parentid
						, q.*
				from 
					vsdimprovider p
				join mephitic.dbo.tblCrossProviderSourcetoQnxtId q
					ON p.providercode = q.qnxtproviderid
							) parent

		WHERE tbldimProvider.txtprovidercode = parent.phtechproviderid
		and tbldimProvider.txtDimSourceCOde = 'PHT'
		*/


/*  
	Provider Matching based on manually matched providers   
	added 9/24/2009

*/
		UPDATE tblDimProvider

		SET sysDimProviderIdParent = parentsysid
		FROM 
			(
				SELECT DISTINCT
					a.*,
					b.sysid as parentsysid,
					b.txtprovidercode as parentcode
				from
					mephitic.dbo.tblCrossProviderChildToParentRecord a
					JOIN CCHPREPORT.DBO.tblDimProvider b
						ON A.parent = b.txtprovidercode
			) match

		WHERE txtDimSourceCode = sourcecode
		AND txtprovidercode = providercode
		AND match.sourcecode <> 'qnx'
		and match.sourcecode <> 'PHT'	--2011-12-21 (jrh): added exclusion so Phtech providers are not xwalked as PHTech is only active data soruce left... we don't want to map to old data






		--setting parent id for all others to their own id as no hierarchy exists
		UPDATE tbldimProvider
		SET sysDimProviderIdParent = sysid
		WHERE sysDimProviderIdParent is null




PRINT 'Load Affiliation Tables'

TRUNCATE TABLE	tblDimProviderAffiliationNetwork

INSERT INTO		tblDimProviderAffiliationNetwork

SELECT DISTINCT	provider.sysid AS sysDimProviderId,
				network.sysid AS sysDimNetworkID,
				staging.datEffective AS DatEffective,
				staging.DatExpiration AS DatExpiration,
				staging.DatCreate as DatCreate,
				staging.DatLastUpdated as DatLastUpdated

FROM			MEPHITIC.DBO.tblDimProviderAffiliationNetworkSTAGING staging

 
JOIN			tbldimProvider provider 
				ON provider.txtproviderCode = staging.sysDimProviderId


JOIN			tbldimNetwork network
				ON network.txtNetworkCode = staging.sysDimNetworkID


TRUNCATE TABLE tblDimProviderAffiliationVendor

INSERT INTO		tblDimProviderAffiliationVendor

SELECT DISTINCT	provider.sysid AS sysDimProviderId,
				Vendor.sysid AS sysDimVendorID,
				staging.datEffective AS DatEffective,
				staging.DatExpiration AS DatExpiration,
				staging.DatCreate as DatCreate,
				staging.DatLastUpdated as DatLastUpdated

FROM			MEPHITIC.DBO.tblDimProviderAffiliationVendorSTAGING staging

JOIN			tbldimProvider provider 
				ON provider.txtproviderCode = staging.sysDimProviderId

JOIN			tbldimVendor Vendor
				ON Vendor.txtVendorCode = staging.sysDimVendorID






PRINT 'Adding Foreign Keys to Affiliation Tables'

ALTER TABLE [dbo].[tblDimProviderAffiliationNetwork]  WITH CHECK ADD  CONSTRAINT [FK_tblDimProviderAffiliationNetwork_tblDimNetwork] FOREIGN KEY([sysDimNetworkId])
REFERENCES [dbo].[tblDimNetwork] ([sysId])
ALTER TABLE [dbo].[tblDimProviderAffiliationNetwork] CHECK CONSTRAINT [FK_tblDimProviderAffiliationNetwork_tblDimNetwork]

ALTER TABLE [dbo].[tblDimProviderAffiliationNetwork]  WITH CHECK ADD  CONSTRAINT [FK_tblDimProviderAffiliationNetwork_tblDimProvider] FOREIGN KEY([sysDimProviderId])
REFERENCES [dbo].[tblDimProvider] ([sysId])
ALTER TABLE [dbo].[tblDimProviderAffiliationNetwork] CHECK CONSTRAINT [FK_tblDimProviderAffiliationNetwork_tblDimProvider]

ALTER TABLE [dbo].[tblDimProviderAffiliationVendor]  WITH CHECK ADD  CONSTRAINT [FK_tblDimProviderAffiliationVendor_tblDimProvider] FOREIGN KEY([sysDimProviderId])
REFERENCES [dbo].[tblDimProvider] ([sysId])
ALTER TABLE [dbo].[tblDimProviderAffiliationVendor] CHECK CONSTRAINT [FK_tblDimProviderAffiliationVendor_tblDimProvider]

ALTER TABLE [dbo].[tblDimProviderAffiliationVendor]  WITH CHECK ADD  CONSTRAINT [FK_tblDimProviderAffiliationVendor_tblDimVendor] FOREIGN KEY([sysDimVendorId])
REFERENCES [dbo].[tblDimVendor] ([sysId])
ALTER TABLE [dbo].[tblDimProviderAffiliationVendor] CHECK CONSTRAINT [FK_tblDimProviderAffiliationVendor_tblDimVendor]


GO


