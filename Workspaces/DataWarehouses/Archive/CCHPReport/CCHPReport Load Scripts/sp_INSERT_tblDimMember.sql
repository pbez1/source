USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblDimMember]    Script Date: 03/18/2009 10:02:08 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblDimMember]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblDimMember]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblDimMember] 

AS

TRUNCATE TABLE tblDimMember

		/*********************PowerStepp Load***************************/

	INSERT INTO tblDimMember
	
		SELECT DISTINCT
				m.[txtMemberNumber] AS [txtMemberNumber]
				,m.[txtFullName] AS [txtFullName]
				,m.[txtLastName] AS [txtLastName]
				,m.[txtFirstName] AS [txtFirstName]
				,m.[txtMiddleName] AS [txtMiddleName]
				,null as [sysPersonId]
				,null as [txtRefNamePrefix]
				,null as [sysRefNamePrefixId]
				,null as [sysGeoGeographyIdMailing]
				,m.[txtMailingAddress1] AS [txtMailingAddress1]
				,m.[txtMailingAddress2] AS [txtMailingAddress2]
				,m.[txtMailingCityName] AS [txtMailingCityName]
				,m.[txtMailingStateName] AS [txtMailingStateName]
				,m.[txtMailingZipCodeName] AS [txtMailingZipCodeName]
				,m.[txtMailingCityStateZipName] AS [txtMailingCityStateZipName]
				,m.[txtMailingCountyName] AS [txtMailingCountyName]
				,null AS [sysGeoGeographyIdPhysical]
				,m.[txtPhysicalAddress1] AS [txtPhysicalAddress1]
				,m.[txtPhysicalddress2] AS [txtPhysicalAddress2]
				,m.[txtPhysicalCityName] AS [txtPhysicalCityName]
				,m.[txtPhysicalStateName] AS [txtPhysicalStateName]
				,m.[txtPhysicalZipCodeName] AS [txtPhysicalZipCodeName]
				,m.[txtPhysicalCityStateZipName] AS [txtPhysicalCityStateZipName]
				,m.[txtPhysicalCountyName] AS [txtPhysicalCountyName]
				,m.[txtHomePhoneNumber] AS [txtHomePhoneNumber]
				,m.[txtMedicareHICNNumber] AS [txtMedicareHICNNumber]
				,m.[txtSocialSecurityNumber] AS [txtSocialSecurityNumber]
				,m.[datBirth] AS [datBirth]
				,m.[datDeath] AS [datDeath]
				,m.[txtRefGenderName] AS [txtRefGenderName]
				,null as [sysRefGenderId]
				,m.[flgMemberValidated] AS [flgMemberValidated]
				,NULL AS [sysDimSourceId]
				,m.[txtDimSourceCode] AS [txtDimSourceCode]
				,NULL AS [sysDimSourceIdActual]
				,m.[txtDimSourceCode] AS [txtDimSourceCodeActual]
			FROM 
				mephitic.dbo.tblSourceCOI_DimMember m
			LEFT JOIN 
				mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno
				ON qmembno.powersteppmembno1 = m.txtmembernumber
			LEFT JOIN 
				mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno2
				ON qmembno2.powersteppmembno2 = m.txtmembernumber
			LEFT JOIN 
				mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno3
				ON qmembno3.powersteppmembno3 = m.txtmembernumber
			LEFT JOIN 
				mephitic.dbo.tblSourceQNXT_DimMemberCoverage qnmc
				ON qnmc.txtmembercardnumber = m.txtmembernumber
			LEFT JOIN 
				mephitic.dbo.tblSourcePHTECH_DimMembercoverage pmc
				ON pmc.txtmembercardnumber = m.txtmembernumber
			LEFT JOIN 
				mephitic.dbo.tblSourceQVI_DimMember qmc
				ON qmc.txtmembernumber = m.txtmembernumber

			WHERE
				qnmc.txtmembercardnumber is null
				and pmc.txtmembernumber is null
				and qmc.txtmembernumber is null
				and qmembno.powersteppmembno1 is null
				and qmembno2.powersteppmembno2 is null
				and qmembno3.powersteppmembno3 is null
			
		


			/*********************PHTECH Load***************************/

	INSERT INTO tblDimMember

			SELECT DISTINCT
				[txtMemberNumber] AS [txtMemberNumber]
				,[txtFullName] AS [txtFullName]
				,[txtLastName] AS [txtLastName]
				,[txtFirstName] AS [txtFirstName]
				,[txtMiddleName] AS [txtMiddleName]
				,null as [sysPersonId]
				,null as [txtRefNamePrefix]
				,null as [sysRefNamePrefixId]
				,null as [sysGeoGeographyIdMailing]
				,[txtMailingAddress1] AS [txtMailingAddress1]
				,[txtMailingAddress2] AS [txtMailingAddress2]
				,[txtMailingCityName] AS [txtMailingCityName]
				,[txtMailingStateName] AS [txtMailingStateName]
				,[txtMailingZipCodeName] AS [txtMailingZipCodeName]
				,[txtMailingCityStateZipName] AS [txtMailingCityStateZipName]
				,[txtMailingCountyName] AS [txtMailingCountyName]
				,null AS [sysGeoGeographyIdPhysical]
				,[txtPhysicalAddress1] AS [txtPhysicalAddress1]
				,[txtPhysicalddress2] AS [txtPhysicalAddress2]
				,[txtPhysicalCityName] AS [txtPhysicalCityName]
				,[txtPhysicalStateName] AS [txtPhysicalStateName]
				,[txtPhysicalZipCodeName] AS [txtPhysicalZipCodeName]
				,[txtPhysicalCityStateZipName] AS [txtPhysicalCityStateZipName]
				,[txtPhysicalCountyName] AS [txtPhysicalCountyName]
				,[txtHomePhoneNumber] AS [txtHomePhoneNumber]
				,[txtMedicareHICNNumber] AS [txtMedicareHICNNumber]
				,[txtSocialSecurityNumber] AS [txtSocialSecurityNumber]
				,[datBirth] AS [datBirth]
				,[datDeath] AS [datDeath]
				,[txtRefGenderName] AS [txtRefGenderName]
				,null as [sysRefGenderId]
				,[flgMemberValidated] AS [flgMemberValidated]
				,NULL AS [sysDimSourceId]
				,[txtDimSourceCode] AS [txtDimSourceCode]
				,NULL AS [sysDimSourceIdActual]
				,[txtDimSourceCode] AS [txtDimSourceCodeActual]
			FROM 
				mephitic.dbo.tblSourcePHTECH_DimMember



			/*********************QVI Load***************************/

	INSERT INTO tblDimMember
			SELECT DISTINCT
				[txtMemberNumber] AS [txtMemberNumber]
				,[txtFullName] AS [txtFullName]
				,[txtLastName] AS [txtLastName]
				,[txtFirstName] AS [txtFirstName]
				,[txtMiddleName] AS [txtMiddleName]
				,null as [sysPersonId]
				,null as [txtRefNamePrefix]
				,null as [sysRefNamePrefixId]
				,null as [sysGeoGeographyIdMailing]
				,[txtMailingAddress1] AS [txtMailingAddress1]
				,[txtMailingAddress2] AS [txtMailingAddress2]
				,[txtMailingCityName] AS [txtMailingCityName]
				,[txtMailingStateName] AS [txtMailingStateName]
				,[txtMailingZipCodeName] AS [txtMailingZipCodeName]
				,[txtMailingCityStateZipName] AS [txtMailingCityStateZipName]
				,[txtMailingCountyName] AS [txtMailingCountyName]
				,null AS [sysGeoGeographyIdPhysical]
				,[txtPhysicalAddress1] AS [txtPhysicalAddress1]
				,[txtPhysicalddress2] AS [txtPhysicalAddress2]
				,[txtPhysicalCityName] AS [txtPhysicalCityName]
				,[txtPhysicalStateName] AS [txtPhysicalStateName]
				,[txtPhysicalZipCodeName] AS [txtPhysicalZipCodeName]
				,[txtPhysicalCityStateZipName] AS [txtPhysicalCityStateZipName]
				,[txtPhysicalCountyName] AS [txtPhysicalCountyName]
				,[txtHomePhoneNumber] AS [txtHomePhoneNumber]
				,[txtMedicareHICNNumber] AS [txtMedicareHICNNumber]
				,[txtSocialSecurityNumber] AS [txtSocialSecurityNumber]
				,[datBirth] AS [datBirth]
				,[datDeath] AS [datDeath]
				,[txtRefGenderName] AS [txtRefGenderName]
				,null as [sysRefGenderId]
				,[flgMemberValidated] AS [flgMemberValidated]
				,NULL AS [sysDimSourceId]
				,[txtDimSourceCode] AS [txtDimSourceCode]
				,NULL AS [sysDimSourceIdActual]
				,[txtDimSourceCode] AS [txtDimSourceCodeActual]
			FROM 
				mephitic.dbo.tblSourceQVI_DimMember



			/*********************QNXT Load***************************/

	INSERT INTO tblDimMember
			SELECT DISTINCT
				[txtMemberNumber] AS [txtMemberNumber]
				,[txtFullName] AS [txtFullName]
				,[txtLastName] AS [txtLastName]
				,[txtFirstName] AS [txtFirstName]
				,[txtMiddleName] AS [txtMiddleName]
				,null as [sysPersonId]
				,null as [txtRefNamePrefix]
				,null as [sysRefNamePrefixId]
				,null as [sysGeoGeographyIdMailing]
				,[txtMailingAddress1] AS [txtMailingAddress1]
				,[txtMailingAddress2] AS [txtMailingAddress2]
				,[txtMailingCityName] AS [txtMailingCityName]
				,[txtMailingStateName] AS [txtMailingStateName]
				,[txtMailingZipCodeName] AS [txtMailingZipCodeName]
				,[txtMailingCityStateZipName] AS [txtMailingCityStateZipName]
				,[txtMailingCountyName] AS [txtMailingCountyName]
				,null AS [sysGeoGeographyIdPhysical]
				,[txtPhysicalAddress1] AS [txtPhysicalAddress1]
				,[txtPhysicalddress2] AS [txtPhysicalAddress2]
				,[txtPhysicalCityName] AS [txtPhysicalCityName]
				,[txtPhysicalStateName] AS [txtPhysicalStateName]
				,[txtPhysicalZipCodeName] AS [txtPhysicalZipCodeName]
				,[txtPhysicalCityStateZipName] AS [txtPhysicalCityStateZipName]
				,[txtPhysicalCountyName] AS [txtPhysicalCountyName]
				,[txtHomePhoneNumber] AS [txtHomePhoneNumber]
				,[txtMedicareHICNNumber] AS [txtMedicareHICNNumber]
				,[txtSocialSecurityNumber] AS [txtSocialSecurityNumber]
				,[datBirth] AS [datBirth]
				,[datDeath] AS [datDeath]
				,[txtRefGenderName] AS [txtRefGenderName]
				,null as [sysRefGenderId]
				,[flgMemberValidated] AS [flgMemberValidated]
				,NULL AS [sysDimSourceId]
				,[txtDimSourceCode] AS [txtDimSourceCode]
				,NULL AS [sysDimSourceIdActual]
				,[txtDimSourceCode] AS [txtDimSourceCodeActual]
			FROM 
				mephitic.dbo.tblSourceQNXT_DimMember

		UPDATE tblDimMember
		set [txtMailingCountyName] = geo.county
		from OR1SQL02.CLEARCHOICEV2.dbo.vw_geoinformation geo
		where left(tblDimMember.txtMailingZipcodename,5) = geo.zipcode

		UPDATE tblDimMember
		set [txtPhysicalCountyName] = geo.county
		from OR1SQL02.CLEARCHOICEV2.dbo.vw_geoinformation geo
		where left(tblDimMember.txtPhysicalZipCodename,5) = geo.zipcode


PRINT 'Inserting Unknown Members From Claims'

INSERT  INTO tblDimMember
        SELECT  sysdimmemberid,'Unknown','Unknown','','','','','','','','','','','','','',''
						,'','','','','','','','','','','','','','',0,'','','',''
               
        FROM    ( SELECT DISTINCT
                            sysdimmemberid
					FROM    mephitic.dbo.tblFactClaimLineSTAGING 
                ) asdf
        WHERE   sysdimmemberid NOT IN (	SELECT DISTINCT
												txtMemberNumber
											FROM
												 dbo.tblDimMember
										)

PRINT 'Inserting Unknown Members From MemberMonths'

INSERT  INTO tblDimMember
        SELECT  txtMemberNumber,'Unknown','Unknown','','','','','','','','','','','','','',''
						,'','','','','','','','','','','','','','',0,'','','',''
               
        FROM    ( SELECT DISTINCT
                            txtMemberNumber
					FROM    mephitic.dbo.tblFactMemberMonthSTAGING 
                ) asdf
        WHERE   txtMemberNumber NOT IN (	SELECT DISTINCT
												txtMemberNumber
											FROM
												 dbo.tblDimMember
										)


/*  All this removed for CCHPREPORT build 1.5.1  AJS  */

/*

	PRINT 'Inserting Unknown Members From Authorizations'

	INSERT  INTO tblDimMember
			SELECT  txtMemberNumber,'Unknown','Unknown','','','','','','','','','','','','','',''
							,'','','','','','','','','','','','','','',0,'','','',''
	               
			FROM    ( SELECT DISTINCT
								txtMemberNumber
						FROM    mephitic.dbo.tblFactAuthorizationSTAGING 
					) asdf
			WHERE   txtMemberNumber NOT IN (	SELECT DISTINCT
													txtMemberNumber
												FROM
													 dbo.tblDimMember
											)



*/



/*  Added cchpreport build 1.7.0  AJS  */


PRINT 'Inserting Unknown Members From Authorizazations'

INSERT  INTO tblDimMember
        SELECT  sysDimMemberId,'Unknown','Unknown','','','','','','','','','','','','','',''
						,'','','','','','','','','','','','','','',0,'','','',''
               
        FROM    (	SELECT DISTINCT
                            sysDimMemberId
					FROM   
							mephitic.dbo.tblFactAuthorizationSTAGING 
                ) asdf
        WHERE   sysDimMemberId NOT IN (	SELECT DISTINCT
												txtMemberNumber
											FROM
												 dbo.tblDimMember
										)

















