USE HPXR
GO

IF OBJECT_ID('dbo.PR_POPULATE_STAGE_GROUP_CONTACT') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_STAGE_GROUP_CONTACT
    IF OBJECT_ID('dbo.PR_POPULATE_STAGE_GROUP_CONTACT') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_STAGE_GROUP_CONTACT >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_STAGE_GROUP_CONTACT >>>'
END
GO


CREATE PROCEDURE [dbo].[PR_POPULATE_STAGE_GROUP_CONTACT]

AS 

-- ************************************************************************************************
-- Procedure Name: PR_POPULATE_STAGE_GROUP_CONTACT					
-- Creation Date: 5/31/2013							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: Build Group/Subgroup Email Contact Data Set
-- 									
-- Dependencies: <list any programming dependencies - tables, etc.>	
--
--		1. Facets database must live on same db server as HPXR
--									
-- Input Parameters: <list any input parameters>			
--									
-- Output Parameters: <list any output parameters>			
--									
-- Return Status: <list any return codes>				
--									
-- Usage: <a sample usage statement>					
--									
-- Local Variables/Tables: <list all local variables/tables used>	
--									
-- Called By: <what this is called by>					
--									
-- Calls: <anything this script calls>					
--									
-- Data Modifications: <any modifications to tables>			
--									
-- Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	05/31/2013	Jody Pilsworth	Created
--  06/07/2013	Jody Pilsworth	Ready for QA Testing
--	06/19/2013	Jody Pilsworth	Hard Coded entries into RoleTypeDescription due to bad Facets data
--  12/12/2019	Jody Pilsworth  Cleaned up code, triaging dup county codes
-- ************************************************************************************************

-- Testing: EXEC dbo.PR_POPULATE_STAGE_GROUP_CONTACT

-- Declare and initialize a variable to hold @@ERROR.
DECLARE @ErrorSave int
SET @ErrorSave = 0

-- Error Catch Statement to Follow SQL Statements
--IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Building Group GRGR Email Contact Temp Table
DROP TABLE IF EXISTS #GR;
SELECT DISTINCT
	LOWER(REPLACE(GRGR.GRGR_EMAIL,' ','')) AS GRGR_EMAIL
	,GRGR.GRGR_ID
	,GRGR.GRGR_CK
	,'' AS SGSG_ID
	,NULL AS SGSG_CK
	,ATXR.ATXR_CREATE_DT
	,ATXR.ATXR_LAST_UPD_DT
	,ATXR.ATXR_DEST_ID
	,RTRIM(ATXR.ATXR_DESC) AS ATXR_DESC
	,RTRIM(ATSY.ATSY_DESC) AS ATSY_DESC
	,RTRIM(ATCT.ATCT_LAST_NAME) AS ATCT_LAST_NAME
	,RTRIM(ATCT.ATCT_FIRST_NAME) AS ATCT_FIRST_NAME
	,RTRIM(ATCT.ATCT_MID_INIT) AS ATCT_MID_INIT
	,ATCT.ATCT_PHONE
	,ATCT.ATCT_PHONE_EXT
	,ATCT.ATCT_FAX
	,ATCT.ATCT_FAX_EXT
INTO #GR
FROM 
	FACETS.dbo.CMC_GRGR_GROUP AS GRGR
	INNER JOIN FACETS.dbo.CER_ATXR_ATTACH_U AS ATXR 
		ON GRGR.ATXR_SOURCE_ID=ATXR.ATXR_SOURCE_ID 
			--AND ATXR.ATSY_ID ='ETHN'
	INNER JOIN FACETS.dbo.CER_ATSY_STYLE_D AS ATSY
		ON ATXR.ATSY_ID = ATSY.ATSY_ID
	LEFT JOIN FACETS.dbo.CER_ATCT_CONTACT_D AS ATCT
		ON ATXR.ATSY_ID = ATCT.ATSY_ID
			AND ATXR.ATXR_DEST_ID = ATCT.ATXR_DEST_ID
WHERE
	GRGR.GRGR_EMAIL <> ''
	AND CHARINDEX('@', GRGR.GRGR_EMAIL) <> 0 
	--GRGR.GRGR_ID = 'G0017880'
	AND ATXR.ATSY_ID = '1201'	-- Group Admin
	--ATXR.ATSY_ID = 'ATCT'		--'1201'	-- Group Admin
ORDER BY
	GRGR_EMAIL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

--Select * From #GR
/*
-- Checking for dups 12/12/2019 JEP
Select GRGR_ID, Count(GRGR_EMAIL)
From #GR
Group By GRGR_ID
Having Count(GRGR_EMAIL) < 1
*/

-- Building Subgroup SGSG Email Contact Temp Table
DROP TABLE IF EXISTS #SG;
SELECT DISTINCT
	LOWER(REPLACE(SGSG.SGSG_EMAIL,' ','')) AS SGSG_EMAIL
	,GRGR.GRGR_ID
	,GRGR.GRGR_CK
	,SGSG.SGSG_ID
	,SGSG.SGSG_CK
	,ATXR.ATXR_CREATE_DT
	,ATXR.ATXR_LAST_UPD_DT
	,ATXR.ATXR_DEST_ID
	,RTRIM(ATXR.ATXR_DESC) AS ATXR_DESC
	,RTRIM(ATSY.ATSY_DESC) AS ATSY_DESC
	,RTRIM(ATCT.ATCT_LAST_NAME) AS ATCT_LAST_NAME
	,RTRIM(ATCT.ATCT_FIRST_NAME) AS ATCT_FIRST_NAME
	,RTRIM(ATCT.ATCT_MID_INIT) AS ATCT_MID_INIT
	,ATCT.ATCT_PHONE
	,ATCT.ATCT_PHONE_EXT
	,ATCT.ATCT_FAX
	,ATCT.ATCT_FAX_EXT
INTO #SG
FROM 
	FACETS.dbo.CMC_GRGR_GROUP AS GRGR
	INNER JOIN FACETS.dbo.CMC_SGSG_SUB_GROUP AS SGSG
		ON GRGR.GRGR_CK = SGSG.GRGR_CK
	INNER JOIN FACETS.dbo.CER_ATXR_ATTACH_U AS ATXR 
		ON SGSG.ATXR_SOURCE_ID=ATXR.ATXR_SOURCE_ID 
			--AND ATXR.ATSY_ID ='ETHN'
	INNER JOIN FACETS.dbo.CER_ATSY_STYLE_D AS ATSY
		ON ATXR.ATSY_ID = ATSY.ATSY_ID
	LEFT JOIN FACETS.dbo.CER_ATCT_CONTACT_D AS ATCT
		ON ATXR.ATSY_ID = ATCT.ATSY_ID
			AND ATXR.ATXR_DEST_ID = ATCT.ATXR_DEST_ID
WHERE
	SGSG.SGSG_EMAIL <> ''
	AND CHARINDEX('@', SGSG.SGSG_EMAIL) <> 0 
	--SGSG.SGSG_EMAIL = '6dguild@comcast.net                     '
--	GRGR.GRGR_ID = 'G0017880'
	AND ATXR.ATSY_ID = '1202'	-- Subgroup Contact
ORDER BY
	SGSG_EMAIL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Select * From #SG Order By SGSG_EMAIL
-- Select * From FACETS.dbo.CMC_SGSG_SUB_GROUP
/*
-- Checking for dups 12/12/2019 JEP
Select GRGR_ID, Count(SGSG_EMAIL)
From #SG
Group By GRGR_ID
Having Count(SGSG_EMAIL) < 1
*/


-- Merged List of GRGR and SGSG Email Contact Data
DROP TABLE IF EXISTS #GRGRSGSG;
Select *
Into #GRGRSGSG
From
(
	--GRGR
	Select 
		'GRGR' AS EMAIL_SOURCE
		,GRGR.GRGR_EMAIL AS EMAIL
		,GRGR.*
	From
	(
	Select GR.*
	From #GR AS GR
	Where GRGR_EMAIL NOT IN
	(
		Select GRGR_EMAIL
		From #GR
		Group By GRGR_EMAIL
		Having Count(GRGR_EMAIL) > 1
	)
	Union
	Select GR.*
	From #GR AS GR
		Inner Join
			(
				Select 
					GRGR_EMAIL
					,MAX(ATXR_DEST_ID) AS MAX_ATXR_DEST_ID
				From #GR
				Where GRGR_EMAIL IN
				(
					Select GRGR_EMAIL
					From #GR
					Group By GRGR_EMAIL
					Having Count(GRGR_EMAIL) > 1
				)
				Group By
					GRGR_EMAIL
			) AS GR_UNIQUE
			ON GR.GRGR_EMAIL = GR_UNIQUE.GRGR_EMAIL AND GR.ATXR_DEST_ID = GR_UNIQUE.MAX_ATXR_DEST_ID
	) AS GRGR
	Union 
	--SGSG
	Select 
		'SGSG' AS EMAIL_SOURCE
		,SGSG.SGSG_EMAIL AS EMAIL
		,SGSG.*
	From
	(
	Select SG.*
	From #SG AS SG
	Where SGSG_EMAIL NOT IN
	(
		Select SGSG_EMAIL
		From #SG
		Group By SGSG_EMAIL
		Having Count(SGSG_EMAIL) > 1
	)
	Union
	Select SG.*
	From #SG AS SG
		Inner Join
			(
				Select 
					SGSG_EMAIL
					,MAX(ATXR_DEST_ID) AS MAX_ATXR_DEST_ID
				From #SG
				Where SGSG_EMAIL IN
				(
					Select SGSG_EMAIL
					From #SG
					Group By SGSG_EMAIL
					Having Count(SGSG_EMAIL) > 1
				)
				Group By
					SGSG_EMAIL
			) AS SG_UNIQUE
			ON SG.SGSG_EMAIL = SG_UNIQUE.SGSG_EMAIL AND SG.ATXR_DEST_ID = SG_UNIQUE.MAX_ATXR_DEST_ID
	) AS SGSG
) AS GRGRSGSG
Order By
	GRGRSGSG.GRGR_EMAIL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

/*
-- Checking for dups 12/12/2019 JEP
Select * From #GRGRSGSG

Select GRGR_ID, Count(EMAIL)
From #GRGRSGSG
Group By GRGR_ID
Having Count(EMAIL) < 1
*/


-- Email Dups
DROP TABLE IF EXISTS #EMAIL_DUPS;
Select EMAIL
Into
	#EMAIL_DUPS
From
(
	Select Distinct
		EMAIL AS EMAIL
		,ATCT_LAST_NAME
		,ATCT_FIRST_NAME
		,ATCT_MID_INIT
		,ATCT_PHONE
		,ATCT_PHONE_EXT
		,ATCT_FAX
		,ATCT_FAX_EXT
	From 
		#GRGRSGSG
) AS EMAIL_DISTINCT
Group By EMAIL
Having Count(*) > 1
Order By EMAIL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

/*
-- Testing:
--Select * From #EMAIL_DUPS
--Select * From #GRGRSGSG Order By GRGR_ID
--Select GS.*
--From
--	#GRGRSGSG AS GS
--		Inner Join #EMAIL_DUPS AS D
--			ON GS.EMAIL = D.EMAIL
--Order By EMAIL,EMAIL_SOURCE

-- Duplicate Checking:
--Select EMAIL, Count(*) From #GRGRSGSG AS GS Group By EMAIL Having Count(*) > 2
--Select EMAIL, Count(*) From #GRGRSGSG AS GS Group By EMAIL Having Count(*) > 1
--Select EMAIL,EMAIL_SOURCE,Count(*) From #GRGRSGSG AS GS Group By EMAIL,EMAIL_SOURCE Having Count(*) > 1

--Select *
--From #GRGRSGSG
--Where EMAIL IN ('Debra.Beckstrom@mmhnet.org','HOGUECPA@BENDCABLE.COM','JOAKEY@RIVERBENDSAND.COM','KSEGO@ETHICSPOINT.COM')
*/

-- Create Temp Table to allow determination to be made to use GRGR or SGSG record for Contact and ContactMaster
Drop Table IF EXISTS #EMAIL_MASTER;
Select 
	GRGR.GRGR_ID AS GRGR_GRGR_ID
	,GRGR.EMAIL AS GRGR_EMAIL
	,GRGR.EMAIL_SOURCE AS GRGR_EMAIL_SOURCE
	,GRGR.ATXR_DEST_ID AS GRGR_ATXR_DEST_ID
	,SGSG.GRGR_ID AS SGSG_GRGR_ID
	,SGSG.EMAIL AS SGSG_EMAIL
	,SGSG.EMAIL_SOURCE AS SGSG_EMAIL_SOURCE
	,SGSG.ATXR_DEST_ID AS SGSG_ATXR_DEST_ID
Into #EMAIL_MASTER
From 
	(
	Select GRGR_ID,EMAIL,EMAIL_SOURCE,ATXR_DEST_ID
	From #GRGRSGSG
	Where EMAIL_SOURCE = 'GRGR'
	) AS GRGR
	FULL OUTER JOIN 
	(
	Select GRGR_ID,EMAIL,EMAIL_SOURCE,ATXR_DEST_ID
	From #GRGRSGSG
	Where EMAIL_SOURCE = 'SGSG'
	) AS SGSG
	ON GRGR.GRGR_ID = SGSG.GRGR_ID
		AND GRGR.EMAIL = SGSG.EMAIL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

/*
Select * From #EMAIL_MASTER

*/

-- Email Contact used to represent more than one group
Drop Table IF EXISTS #EMAIL_MULTGRPS;
Select 
	EMAIL
	,MAX(ATXR_DEST_ID) AS MAX_ATXR_DEST_ID
	--,Count(GRGR_ID) AS RecordCount	
Into #EMAIL_MULTGRPS
From
	(
	-- Group Contact Email
	Select 
		GRGR_GRGR_ID AS GRGR_ID
		,GRGR_EMAIL AS EMAIL
		,GRGR_EMAIL_SOURCE AS EMAIL_SOURCE
		,GRGR_ATXR_DEST_ID AS ATXR_DEST_ID
	From #EMAIL_MASTER
	Where GRGR_EMAIL_SOURCE = 'GRGR'
	UNION
	-- Subgroup Contact Email !! Where no Group Contact exists
	Select 
		SGSG_GRGR_ID
		,SGSG_EMAIL
		,SGSG_EMAIL_SOURCE
		,SGSG_ATXR_DEST_ID
	From #EMAIL_MASTER
	Where SGSG_EMAIL_SOURCE = 'SGSG' And GRGR_EMAIL_SOURCE IS NULL
	) AS T1
Group By EMAIL
Having Count(GRGR_ID) > 1
Order By EMAIL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

/*
--Select * From #GRGRSGSG
--Where EMAIL IN
--(
--'AAJESSE@COMCAST.NET'                     
--,'JWISE@WSSI.COM'                          
--,'STFPBO@QWEST.NET'                        
--,'accounting@smeed.com'                    
--,'amawhi@malagon.com'                      
--,'aupdike@hp-benefits.com'                 
--)
--Order By EMAIL
*/

-- Temp Table for State Names Lookup
DROP TABLE IF EXISTS #LKP_STATE;
Select Distinct STATE_CD,STATE_NAME
Into #LKP_STATE
From HPXR.dbo.MEMBER_DIM
Where STATE_CD <> '' AND STATE_NAME <> '' AND STATE_NAME IS NOT NULL
--Order By STATE_CD

-- Temp Table for County Lookup
DROP TABLE IF EXISTS #LKP_COUNTY
Select Distinct STATE_CD,CNTY_CD,CNTY_NAME
Into #LKP_COUNTY
From HPXR.dbo.MEMBER_DIM
Where STATE_CD <> '' AND CNTY_CD <> '' AND CNTY_NAME <> '' AND CNTY_NAME IS NOT NULL
--Order By STATE_CD,CNTY_CD

/*
Select * From #LKP_COUNTY Where CNTY_CD IN ('41017','01741')
Select CNTY_CD,* From HPXR.dbo.MEMBER_DIM Where CNTY_CD IN ('41017','01741') Order By MEM_KEY

With #DupTest
AS 
(
Select Distinct STATE_CD,CNTY_CD,CNTY_NAME 
From HPXR.dbo.MEMBER_DIM
Where (STATE_CD <> '' AND CNTY_CD <> '' AND CNTY_NAME <> '' AND CNTY_NAME IS NOT NULL)
)
Select D1.* 
From #DupTest AS D1
	Inner Join #DupTest AS D2
		ON D1.CNTY_NAME = D2.CNTY_NAME
		   AND D1.STATE_CD = D2.STATE_CD
		   AND D1.CNTY_CD <> D2.CNTY_CD

*/

-- Populating stage table for Group ContactMaster Data
TRUNCATE TABLE HPXR_STAGE.stage.GrpContactMaster

-- Inserting Group Contact
INSERT INTO HPXR_STAGE.stage.GrpContactMaster
		(
			[UniversalID]
           ,[ContactName]
           ,[ContactStatus]
           ,[FirstName]
           ,[LastName]
           ,[MiddleName]
           ,[BirthDate]
           ,[Gender]
           ,[Prefix]
           ,[Suffix]
           ,[Credentials]
           ,[Phone]
           ,[MobilePhone]
           ,[Fax]
           ,[Email]
           ,[Address1]
           ,[Address2]
           ,[Address3]
           ,[City]
           ,[State]
           ,[StateName]
           ,[Zip]
           ,[County]
           ,[CountyName]
           ,[Country]
           ,[ModifyDate]
		)
--DROP TABLE IF EXISTS #Test;
Select 
	RTRIM(GS.EMAIL) AS UniversalID
	,CASE 
		WHEN GS.ATCT_LAST_NAME <> '' AND GS.ATCT_FIRST_NAME <> '' THEN (RTRIM(GS.ATCT_LAST_NAME) + ', ' + RTRIM(GS.ATCT_FIRST_NAME) + ' ' + RTRIM(GS.ATCT_MID_INIT)) 
		WHEN GS.ATCT_LAST_NAME <> '' AND GS.ATCT_FIRST_NAME = '' THEN RTRIM(GS.ATCT_LAST_NAME)
		WHEN GS.ATCT_LAST_NAME = '' AND GS.ATCT_FIRST_NAME <> '' THEN RTRIM(GS.ATCT_FIRST_NAME)
		ELSE NULL
	 END AS ContactName
	,CASE 
		WHEN GSD_GR.STS_CD = 'AC' THEN 'Active' 
		WHEN GSD_GR.STS_CD = 'TM' THEN 'Inactive' 
		ELSE 'Unknown' 
	 END AS ContactStatus
	,RTRIM(GS.ATCT_FIRST_NAME) AS FirstName
	,RTRIM(GS.ATCT_LAST_NAME) AS LastName
	,RTRIM(GS.ATCT_MID_INIT) AS MiddleName
	,NULL AS BirthDate
	,NULL AS Gender
	,NULL AS Prefix
	,NULL AS Suffix
	,NULL AS [Credentials]
	,CASE 
		WHEN GS.ATCT_PHONE <> '' AND GS.ATCT_PHONE_EXT <> '' THEN RTRIM(GS.ATCT_PHONE) + ' X' + RTRIM(GS.ATCT_PHONE_EXT)
		WHEN GS.ATCT_PHONE <> '' AND GS.ATCT_PHONE_EXT = '' THEN RTRIM(GS.ATCT_PHONE)
		ELSE NULL
	 END AS Phone
	,NULL AS MobilePhone
	,CASE 
		WHEN GS.ATCT_FAX <> '' AND GS.ATCT_FAX_EXT <> '' THEN RTRIM(GS.ATCT_FAX) + ' X' + RTRIM(GS.ATCT_FAX_EXT)
		WHEN GS.ATCT_FAX <> '' AND GS.ATCT_FAX_EXT = '' THEN RTRIM(GS.ATCT_FAX)
		ELSE NULL
	 END AS Fax
	,RTRIM(GS.EMAIL) AS Email
	,RTRIM(GSD_SG.ADDR_LINE1) AS Address1
	,RTRIM(GSD_SG.ADDR_LINE2) AS Address2
	,RTRIM(GSD_SG.ADDR_LINE3) AS Address3
	,RTRIM(GSD_SG.CITY_NAME) AS City
	,GSD_SG.STATE_CD AS [State]
	,RTRIM(S.STATE_NAME) AS StateName
	,RTRIM(GSD_SG.POSTL_CD) AS Zip
	,C.CNTY_CD AS County
	,RTRIM(GSD_SG.COUNTY_DESC) AS CountyName
	,NULL AS Country
	,GetDate() AS ModifyDate
--Into #Test
From
	#GRGRSGSG AS GS
		Inner Join 
			(
				-- Group Contact Email
				Select 
					GRGR_GRGR_ID AS GRGR_ID
					,GRGR_EMAIL AS EMAIL
					,GRGR_EMAIL_SOURCE AS EMAIL_SOURCE
				From #EMAIL_MASTER
				Where GRGR_EMAIL_SOURCE = 'GRGR'
					And GRGR_EMAIL NOT IN (Select EMAIL From #EMAIL_MULTGRPS)
				UNION
				-- Subgroup Contact Email !! Where no Group Contact exists
				Select 
					SGSG_GRGR_ID
					,SGSG_EMAIL
					,SGSG_EMAIL_SOURCE
				From #EMAIL_MASTER
				Where SGSG_EMAIL_SOURCE = 'SGSG' 
					And GRGR_EMAIL_SOURCE IS NULL
					And SGSG_EMAIL NOT IN (Select EMAIL From #EMAIL_MULTGRPS)
				UNION
				-- Group Contact Email where associated with multiple groups; Using the group's data with highest ATXR_DEST_ID
				Select 
					CASE WHEN EMI.GRGR_EMAIL_SOURCE = 'GRGR' THEN GRGR_GRGR_ID 
						ELSE SGSG_GRGR_ID
					END AS GRGR_ID
					,CASE WHEN EMI.GRGR_EMAIL_SOURCE = 'GRGR' THEN GRGR_EMAIL 
						ELSE SGSG_EMAIL
					 END AS EMAIL
					,CASE WHEN EMI.GRGR_EMAIL_SOURCE = 'GRGR' THEN GRGR_EMAIL_SOURCE 
						ELSE SGSG_EMAIL_SOURCE
					 END AS EMAIL_SOURCE
				From #EMAIL_MASTER AS EMI
					Inner Join #EMAIL_MULTGRPS AS MG
						ON (EMI.GRGR_EMAIL = MG.EMAIL OR EMI.SGSG_EMAIL = MG.EMAIL)
							AND (EMI.GRGR_ATXR_DEST_ID = MG.MAX_ATXR_DEST_ID OR EMI.SGSG_ATXR_DEST_ID = MG.MAX_ATXR_DEST_ID)
			) AS EM
			ON GS.GRGR_ID = EM.GRGR_ID
				AND GS.EMAIL = EM.EMAIL
				AND GS.EMAIL_SOURCE = EM.EMAIL_SOURCE
		Left Join HPXR.dbo.GROUP_SUBGRP_DIM AS GSD_SG
			ON GSD_SG.GRP_ID = GS.GRGR_ID
				AND ISNULL(GSD_SG.SUBGRP_ID,'') = GS.SGSG_ID 
		Left Join HPXR.dbo.GROUP_SUBGRP_DIM AS GSD_GR
			ON GSD_GR.GRP_ID = GS.GRGR_ID
				AND GSD_GR.SUBGRP_SRCKEY = 0
		Left Join #LKP_STATE AS S
			ON GSD_SG.STATE_CD = S.STATE_CD
		Left Join #LKP_COUNTY AS C
			ON GSD_SG.STATE_CD = C.STATE_CD
				AND RTRIM(GSD_SG.COUNTY_DESC) = C.CNTY_NAME
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

/*
-- Testing:
-- Select * From HPXR.dbo.GROUP_SUBGRP_DIM AS GSD
-- Select * From HPXR_STAGE.stage.GrpContactMaster

Select * From #Test

Select *
From #Test
Where UniversalID IN
(
	Select UniversalID--, count(*)
	From #Test
	Group By UniversalID
	Having count(*) > 1
)
Order By UniversalID

*/

-- Populating stage table for Group Contact Data
TRUNCATE TABLE HPXR_STAGE.stage.GrpContact

-- Inserting Group Contact
INSERT INTO HPXR_STAGE.stage.GrpContact
		(
			[SourceSystemID],
			[UniversalID],
			[ContactName],
			[ContactStatus],
			[FirstName],
			[LastName],
			[MiddleName],
			[BirthDate],
			[Gender],
			[Prefix],
			[Suffix],
			[Credentials],
			[Phone],
			[MobilePhone],
			[Fax],
			[Email],
			[PreferredLanguage],
			[ModifyDate]
		)
Select 
	RTRIM(GS.EMAIL) AS SourceSystemID
	,RTRIM(GS.EMAIL) AS UniversalID
	,CASE 
		WHEN GS.ATCT_LAST_NAME <> '' AND GS.ATCT_FIRST_NAME <> '' THEN (RTRIM(GS.ATCT_LAST_NAME) + ', ' + RTRIM(GS.ATCT_FIRST_NAME) + ' ' + RTRIM(GS.ATCT_MID_INIT)) 
		WHEN GS.ATCT_LAST_NAME <> '' AND GS.ATCT_FIRST_NAME = '' THEN RTRIM(GS.ATCT_LAST_NAME)
		WHEN GS.ATCT_LAST_NAME = '' AND GS.ATCT_FIRST_NAME <> '' THEN RTRIM(GS.ATCT_FIRST_NAME)
		ELSE NULL
	 END AS ContactName
	,CASE 
		WHEN GSD_GR.STS_CD = 'AC' THEN 'Active' 
		WHEN GSD_GR.STS_CD = 'TM' THEN 'Inactive' 
		ELSE 'Unknown' 
	 END AS ContactStatus
	,RTRIM(GS.ATCT_FIRST_NAME) AS FirstName
	,RTRIM(GS.ATCT_LAST_NAME) AS LastName
	,RTRIM(GS.ATCT_MID_INIT) AS MiddleName
	,NULL AS BirthDate
	,NULL AS Gender
	,NULL AS Prefix
	,NULL AS Suffix
	,NULL AS [Credentials]
	,CASE 
		WHEN GS.ATCT_PHONE <> '' AND GS.ATCT_PHONE_EXT <> '' THEN RTRIM(GS.ATCT_PHONE) + ' X' + RTRIM(GS.ATCT_PHONE_EXT)
		WHEN GS.ATCT_PHONE <> '' AND GS.ATCT_PHONE_EXT = '' THEN RTRIM(GS.ATCT_PHONE)
		ELSE NULL
	 END AS Phone
	,NULL AS MobilePhone
	,CASE 
		WHEN GS.ATCT_FAX <> '' AND GS.ATCT_FAX_EXT <> '' THEN RTRIM(GS.ATCT_FAX) + ' X' + RTRIM(GS.ATCT_FAX_EXT)
		WHEN GS.ATCT_FAX <> '' AND GS.ATCT_FAX_EXT = '' THEN RTRIM(GS.ATCT_FAX)
		ELSE NULL
	 END AS Fax
	,RTRIM(GS.EMAIL) AS Email
	,NULL AS PreferredLanguage
	,GetDate() AS ModifyDate
--Into #TestLen
From
	#GRGRSGSG AS GS
		Inner Join 
			(
				-- Group Contact Email
				Select 
					GRGR_GRGR_ID AS GRGR_ID
					,GRGR_EMAIL AS EMAIL
					,GRGR_EMAIL_SOURCE AS EMAIL_SOURCE
				From #EMAIL_MASTER
				Where GRGR_EMAIL_SOURCE = 'GRGR'
					And GRGR_EMAIL NOT IN (Select EMAIL From #EMAIL_MULTGRPS)
				UNION
				-- Subgroup Contact Email !! Where no Group Contact exists
				Select 
					SGSG_GRGR_ID
					,SGSG_EMAIL
					,SGSG_EMAIL_SOURCE
				From #EMAIL_MASTER
				Where SGSG_EMAIL_SOURCE = 'SGSG' 
					And GRGR_EMAIL_SOURCE IS NULL
					And SGSG_EMAIL NOT IN (Select EMAIL From #EMAIL_MULTGRPS)
				UNION
				-- Group Contact Email where associated with multiple groups; Using the group's data with highest ATXR_DEST_ID
				Select 
					CASE WHEN EMI.GRGR_EMAIL_SOURCE = 'GRGR' THEN GRGR_GRGR_ID 
						ELSE SGSG_GRGR_ID
					END AS GRGR_ID
					,CASE WHEN EMI.GRGR_EMAIL_SOURCE = 'GRGR' THEN GRGR_EMAIL 
						ELSE SGSG_EMAIL
					 END AS EMAIL
					,CASE WHEN EMI.GRGR_EMAIL_SOURCE = 'GRGR' THEN GRGR_EMAIL_SOURCE 
						ELSE SGSG_EMAIL_SOURCE
					 END AS EMAIL_SOURCE
				From #EMAIL_MASTER AS EMI
					Inner Join #EMAIL_MULTGRPS AS MG
						ON (EMI.GRGR_EMAIL = MG.EMAIL OR EMI.SGSG_EMAIL = MG.EMAIL)
							AND (EMI.GRGR_ATXR_DEST_ID = MG.MAX_ATXR_DEST_ID OR EMI.SGSG_ATXR_DEST_ID = MG.MAX_ATXR_DEST_ID)
			) AS EM
			ON GS.GRGR_ID = EM.GRGR_ID
				AND GS.EMAIL = EM.EMAIL
				AND GS.EMAIL_SOURCE = EM.EMAIL_SOURCE
		Left Join HPXR.dbo.GROUP_SUBGRP_DIM AS GSD_SG
			ON GSD_SG.GRP_ID = GS.GRGR_ID
				AND ISNULL(GSD_SG.SUBGRP_ID,'') = GS.SGSG_ID 
		Left Join HPXR.dbo.GROUP_SUBGRP_DIM AS GSD_GR
			ON GSD_GR.GRP_ID = GS.GRGR_ID
				AND GSD_GR.SUBGRP_SRCKEY = 0
		--Left Join #LKP_STATE AS S
		--	ON GSD_SG.STATE_CD = S.STATE_CD
		--Left Join #LKP_COUNTY AS C
		--	ON GSD_SG.STATE_CD = C.STATE_CD
		--		AND RTRIM(GSD_SG.COUNTY_DESC) = C.CNTY_NAME
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Testing:
--Select * From HPXR_STAGE.stage.GrpContact
--Select 
--	MAX(LEN([SourceSystemID]))
--	,MAX(LEN([UniversalID]))
--	,MAX(LEN([ContactName]))
--	,MAX(LEN([ContactStatus]))
--	,MAX(LEN([FirstName]))
--	,MAX(LEN([LastName]))
--	,MAX(LEN([MiddleName]))
--	,MAX(LEN([BirthDate]))
--	,MAX(LEN([Gender]))
--	,MAX(LEN([Prefix]))
--	,MAX(LEN([Suffix]))
--	,MAX(LEN([Credentials]))
--	,MAX(LEN([Phone]))
--	,MAX(LEN([MobilePhone]))
--	,MAX(LEN([Fax]))
--	,MAX(LEN([Email]))
--	,MAX(LEN([PreferredLanguage]))
--	,MAX(LEN([ModifyDate]))
--From #TestLen


-- Creating Temp Table for Group Membership Counts
Drop Table If Exists #GrpElig;
Select 
	GSD.GRP_ID
	,Count(Distinct MMF.SUB_KEY) AS SubCount 
	,Count(Distinct MMF.MEM_KEY)-Count(Distinct MMF.SUB_KEY) AS DepCount
Into #GrpElig
From 
	HPXR.dbo.MEMBER_MONTH_FACT AS MMF 
		Inner Join HPXR.dbo.GROUP_SUBGRP_DIM AS GSD ON MMF.GRP_SUBGRP_KEY = GSD.GRP_SUBGRP_KEY
		Inner Join (Select GRP_SUBGRP_KEY,MAX(YEAR_MONTH) AS YEAR_MONTH From HPXR.dbo.MEMBER_MONTH_FACT AS M Group By GRP_SUBGRP_KEY) AS GM 
			 ON MMF.GRP_SUBGRP_KEY = GM.GRP_SUBGRP_KEY AND MMF.YEAR_MONTH = GM.YEAR_MONTH
--Where 
--	YEAR_MONTH = Convert(char(6),GetDate(),112)		--201304
	--AND GSD.GRP_ID IN ('G0019156','G0019157')
	--And GSD.GRP_ID IN ('G0010020','G0010022')
Group By
	GSD.GRP_ID
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Testing:
--Select * From #GrpElig

-- Creating Temp Table for Group/Subgroup Membership Counts
Drop Table If Exists #SubGrpElig;
Select 
	GSD.GRP_ID
	,GSD.SUBGRP_ID
	,Count(Distinct MMF.SUB_KEY) As SubCount 
	,Count(Distinct MMF.MEM_KEY)-Count(Distinct MMF.SUB_KEY) AS DepCount
Into #SubGrpElig
From 
	dbo.MEMBER_MONTH_FACT AS MMF Inner Join dbo.GROUP_SUBGRP_DIM AS GSD ON MMF.GRP_SUBGRP_KEY = GSD.GRP_SUBGRP_KEY
		Inner Join (Select GRP_SUBGRP_KEY,MAX(YEAR_MONTH) AS YEAR_MONTH From HPXR.dbo.MEMBER_MONTH_FACT AS M Group By GRP_SUBGRP_KEY) AS GM 
			 ON MMF.GRP_SUBGRP_KEY = GM.GRP_SUBGRP_KEY AND MMF.YEAR_MONTH = GM.YEAR_MONTH
--Where 
--	YEAR_MONTH = Convert(char(6),GetDate(),112)		--201304
	--AND GSD.GRP_ID IN ('G0019156','G0019157')
	--And GSD.GRP_ID IN ('G0010020','G0010022')
Group By
	GSD.GRP_ID
	,GSD.SUBGRP_ID
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Populating stage table for ContactGroup Data
TRUNCATE TABLE HPXR_STAGE.stage.GrpContactGroup

-- Inserting ContactGroup Data
INSERT INTO HPXR_STAGE.stage.GrpContactGroup
(
	[UniversalID]
	,[GroupSystemKey]
	,[SubgroupSystemKey]
	,[GroupSubgroupContact]
	,[ContactGroupStatus]
	,[RoleTypeDescription]
	,[RoleDescription]
	,[GroupID]
	,[GroupName]
	,[GroupSubscriberCount]
	,[GroupDependentCount]
	,[SubgroupID]
	,[SubgroupName]
	,[SubgroupSubscriberCount]
	,[SubgroupDependentCount]
	,[BusinessLine]
	,[GroupSizeID]
	,[GroupSizeDescription]
	,[OperatingState]
	,[OperatingStateName]
	,[ModifyDate]
)
Select 
	RTRIM(GS.EMAIL) AS [UniversalID]
	,GS.GRGR_CK AS [GroupSystemKey]
	,ISNULL(GS.SGSG_CK,0) AS [SubgroupSystemKey]
	,CASE
		WHEN GS.EMAIL_SOURCE = 'GRGR' THEN 'Group'
		WHEN GS.EMAIL_SOURCE = 'SGSG' THEN 'Subgroup'
		ELSE 'Unknown'
	 END AS [GroupSubgroupContact]
	--,GSD_GR.STS_CD
	--,GSD_SG.STS_CD
	,CASE 
		-- Group only link
		WHEN GSD_GR.STS_CD = 'AC' AND GSD_SG.STS_CD IS NULL THEN 'Active'
		WHEN GSD_GR.STS_CD = 'TM' AND GSD_SG.STS_CD IS NULL THEN 'Inactive'
		-- SubGroup link
		WHEN GSD_GR.STS_CD = 'AC' AND GSD_SG.STS_CD = 'AC' THEN 'Active'
		WHEN GSD_GR.STS_CD = 'TM' AND GSD_SG.STS_CD = 'AC' THEN 'Inactive'
		WHEN GSD_GR.STS_CD = 'TM' AND GSD_SG.STS_CD = 'TM' THEN 'Inactive'
		WHEN GSD_GR.STS_CD = 'AC' AND GSD_SG.STS_CD = 'TM' THEN 'Inactive'
		ELSE 'Unknown'
	 END AS [ContactGroupStatus]
	,CASE
		WHEN GS.EMAIL_SOURCE = 'GRGR' THEN 'Group Contact'
		WHEN GS.EMAIL_SOURCE = 'SGSG' THEN 'Subgroup Contact'
		ELSE 'Unknown'
	 END AS [RoleTypeDescription]
	--,RTRIM(GS.ATXR_DESC) AS [RoleTypeDescription]
	,RTRIM(GS.ATSY_DESC) AS [RoleDescription]
	,RTRIM(GSD_GR.GRP_ID) AS [GroupID]
	,RTRIM(GSD_GR.GRP_NAME)[GroupName]
	,GE.SubCount AS [GroupSubscriberCount]
	,GE.DepCount AS [GroupDependentCount]
	,RTRIM(GSD_SG.SUBGRP_ID) AS [SubgroupID]
	,RTRIM(GSD_SG.SUBGRP_NAME) AS [SubgroupName]
	,SE.SubCount AS [SubgroupSubscriberCount]
	,SE.DepCount AS [SubgroupDependentCount]
	,RTRIM(GSD_GR.BUS_LINE) AS [BusinessLine]
	,NULL AS [GroupSizeID]
	,NULL AS [GroupSizeDescription]
	,RTRIM(GSD_GR.AREA_CD) AS [OperatingState]
	,RTRIM(GSD_GR.AREA_DESC)[OperatingStateName]
	,GetDate() AS [ModifyDate]
From
	#GRGRSGSG AS GS
		Left Join HPXR.dbo.GROUP_SUBGRP_DIM AS GSD_SG
			ON GSD_SG.GRP_ID = GS.GRGR_ID
				AND GSD_SG.SUBGRP_ID IS NOT NULL
				AND GSD_SG.SUBGRP_ID <> ''
				AND GSD_SG.SUBGRP_ID = GS.SGSG_ID 
		Left Join HPXR.dbo.GROUP_SUBGRP_DIM AS GSD_GR
			ON GSD_GR.GRP_ID = GS.GRGR_ID
				AND GSD_GR.SUBGRP_SRCKEY = 0
		Left Join #GrpElig AS GE
			ON GS.GRGR_ID = GE.GRP_ID
		Left Join #SubGrpElig AS SE
			ON GS.GRGR_ID = SE.GRP_ID
				AND GS.SGSG_ID = SE.SUBGRP_ID
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Testing:
--Select * From #GRGRSGSG

-- Creating Temp Table to house GroupExtended Information from PSE
Drop Table If Exists #GEI;
Select 
	GEI.GRGR_ID
	,GEI.GroupSizeID
	,GEI.GroupSizeDescription
Into #GEI
From 
	HPXR.dbo.GroupExtendedInformation AS GEI
		Inner Join (Select GRGR_ID,MAX(EndDate) AS EndDate From HPXR.dbo.GroupExtendedInformation Group By GRGR_ID) AS GEI_DISTINCT
			ON GEI.GRGR_ID = GEI_DISTINCT.GRGR_ID
				AND GEI.EndDate = GEI_DISTINCT.EndDate
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Update stage.GrpContactGroup
Update GCG 
Set GroupSizeID = GEI.GroupSizeID,
	GroupSizeDescription = GEI.GroupSizeDescription
From HPXR_STAGE.stage.GrpContactGroup AS GCG
	Inner Join #GEI AS GEI
		ON RTRIM(GCG.GroupID) = RTRIM(GEI.GRGR_ID)
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	

-- Testing:
--Select * From #GRGRSGSG AS GS
--Select * From HPXR_STAGE.stage.GrpContactGroup AS GCG Where GroupID = 'G0034600'
--Select * From #GrpElig Where GRP_ID = 'G0034600'
--Select * From #SubGrpElig Where GRP_ID = 'G0034600'
--Select * From #GEI Where GRGR_ID = 'G0034600'
--Select MMF.* 
--From 
--	HPXR.dbo.MEMBER_MONTH_FACT AS MMF 
--		Inner Join HPXR.dbo.GROUP_SUBGRP_DIM AS GSD ON MMF.GRP_SUBGRP_KEY = GSD.GRP_SUBGRP_KEY
--Where GSD.GRP_ID = 'G0034600'
 

-- Temporary Table Cleanup:
-- ========================
DROP TABLE IF EXISTS #GR			;
DROP TABLE IF EXISTS #SG			;
DROP TABLE IF EXISTS #GRGRSGSG		;
DROP TABLE IF EXISTS #EMAIL_DUPS	;
DROP TABLE IF EXISTS #EMAIL_MASTER	;
DROP TABLE IF EXISTS #EMAIL_MULTGRPS;
DROP TABLE IF EXISTS #LKP_STATE		;
DROP TABLE IF EXISTS #LKP_COUNTY	;
DROP TABLE IF EXISTS #GrpElig		;
DROP TABLE IF EXISTS #SubGrpElig	;
DROP TABLE IF EXISTS #GEI			;
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- Final Error Assessment:
-- ===========================================
-- Returns 0 if neither SELECT statement had
-- an error, otherwise returns the last error.

IF @ErrorSave > 0
	BEGIN 
		RETURN 1		-- Error detected in procedure
	END
ELSE
	BEGIN
		RETURN 0		-- No Error detected in procedure
	END

GO

IF OBJECT_ID('dbo.PR_POPULATE_STAGE_GROUP_CONTACT') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_STAGE_GROUP_CONTACT >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_STAGE_GROUP_CONTACT >>>'
GO
