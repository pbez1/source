--Testing: EXEC dbo.usp_PopulateContactData

IF OBJECT_ID('dbo.usp_PopulateContactData') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.usp_PopulateContactData
    IF OBJECT_ID('dbo.usp_PopulateContactData') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.usp_PopulateContactData >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.usp_PopulateContactData >>>'
END
GO

CREATE PROCEDURE dbo.usp_PopulateContactData    

AS

-- =====================================================================
-- Name:	usp_PopulateContactData.SQL
-- Auth:    Jody Pilsworth
-- Date:    02/15/2012
-- Desc:    Procedure to populate the CustomerContact Tables from HPXR Data
--
-- High Level Data Integration Flow:
--			0. CodeManagement 
--			1. ContactMaster << IF UniversalID Exists THEN Update ELSE Insert
--			2. Contact << IF SourceSystemID Exists THEN Update ELSE Insert
--					* Lookup to ContactMaster via UniversalID to pull in ContactMasterKey
--			3. ContactAddress << IF address type exists THEN Update ELSE Insert
--			4. ContactAffiliation << IF affiliation type exists THEN Update ELSE Insert
--			5. ContactPreferences << No inserts but updates???
--
-- Dependencies: 
--			* Stage Tables
--				- dbo.STAGE_CODE_MGT
--				- dbo.STAGE_GROUP_SUBGRP_DIM
--				- dbo.STAGE_MEMBER_DIM
--				- dbo.STAGE_MEMBER_ELIGIBILITY
--				- dbo.STAGE_PROVIDER_ADDRESS
--				- dbo.STAGE_PROVIDER_DIM
--				- dbo.STAGE_GrpContactMaster
--				- dbo.STAGE_GrpContact
--				- dbo.STAGE_GrpContactGroup
--
-- Modifications:
-- Date			Version		Name			Description
-- ---------------------------------------------------------------------
-- 02/15/2012		1.0		Jody Pilsworth	Initial creation
-- 02/21/2012		1.1		Jody Pilsworth	Adding SBSB_ID and Suffix (MEMBER_DIM.MEM_DERIVED_ID);
--											Added ContactType codes to CodeManagement
-- 02/23/2012		1.2		Jody Pilsworth	Broke out CodeManagement into separate "Type" tables;
--											Broke out member specific attributes into ContactMember;
--											Added PreferenceType and PreferenceCategory tables
-- 03/02/2012		1.2		Jody Pilsworth	Added in logic to populate ContactMember data
-- 03/26/2012		1.3		Jody Pilsworth	Added in logic to populate PreferenceType and PreferenceCategoryType tables;
--											Added new tables from Messaging:
--												* dbo.ContactMessageTypePreference
--												* dbo.ContactMessageTypeCategoryPreference
-- 03/27/2012		1.4		Jody Pilsworth	Optimized the Insert into Contact logic;
--											Renamed proc to usp_PopulateContactData
-- 04/04/2012		1.5		Jody Pilsworth	Added MemberID# field(s) to ContactMember to store Facets MEME_CK
-- 05/01/2012		1.6		Jody Pilsworth	Added/Changed Preference Types
-- 05/15/2012		1.7		Jody Pilsworth	Added Default Preference Load
-- 08/06/2012		1.8		Jody Pilsworth	CCS1505 - Changed default preferences code at end of proc, per Steven
-- 08/23/2012		1.9		Jody Pilsworth	CCS1538 - Added new Preference Types: MSSG_LANG_ES,IS_BAD_ADDR,IS_BAD_NBR
-- 10/05/2012		2.0		Jody Pilsworth	CCS1538 - Dropped new Preference Type: MSSG_LANG_ES; Modified insert into ContactMessageTypePreference
-- 10/25/2012		2.1		Jody Pilsworth	CCS1740 - Commented out Default Preference Load sql; Added insert/update for ContactMember GroupID and HICN
-- 05/09/2013		2.3		Jody Pilsworth	CCS1913 - Adding in Updates for Group Contact Data
-- 06/10/2013		2.3		Jody Pilsworth	CCS1913 - Ready for QA testing
-- 06/10/2013		2.4		Jody Pilsworth	Added error checking
-- =====================================================================


BEGIN

SET NOCOUNT ON

-- Declare and initialize a variable to hold @@ERROR.
DECLARE @ErrorSave int
SET @ErrorSave = 0

-- Error Catch Statement to Follow SQL Statements
--IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- =====================================
-- Begin Task - Populate Code Tables


-- Creating Temp Table
IF OBJECT_ID('tempdb.dbo.#CodeManagement') IS NOT NULL
DROP TABLE #CodeManagement
CREATE TABLE #CodeManagement(
    CodeID             varchar(20)     NULL,
    CodeName	       varchar(100)    NULL,
    CodeDescription    varchar(100)    NULL,
    CodeCategory       varchar(100)     NULL,
    CodeSource         varchar(100)     NULL,
    CreateDate         datetime        NULL,
    ModifyDate         datetime        NULL,
    ArchiveDate        datetime        NULL
)
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

--Testing:
--Select * From #CodeManagement

--TRUNCATE TABLE dbo.CodeManagement

-- Populate Contact Types
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MEMBER','Member Contact','Contact Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('PROVIDER','Provider Contact','Contact Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('AGENT','Agent/Broker Contact','Contact Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('GROUP','Group Administrator Contact','Contact Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('PROSPECT','Prospect Contact','Contact Type','Custom',GetDate(),'1/1/1900','1/1/1900')

-- Populate Source System Types
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('FACETS','Trizetto Facets','Source System Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ITM','InTouch for Members','Source System Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ITP','InTouch for Providers','Source System Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ITA','InTouch for Agents','Source System Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('PAYDIRECT','Manley Services - PayDirect','Source System Type','Custom',GetDate(),'1/1/1900','1/1/1900')

-- Populate Affiliation Types
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('AFFMEM1','Subscriber','Affiliation Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('AFFMEM2','Employer Group','Affiliation Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('AFFPROV1','Clinic','Affiliation Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('AFFPROV2','IPA','Affiliation Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('AFFPROV3','Network','Affiliation Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('AFFBKRAGT1','Agency','Affiliation Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('AFFBKRAGT2','Group','Affiliation Type','Custom',GetDate(),'1/1/1900','1/1/1900')

-- Populate Address Types
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDSUB1','Subscriber Home Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDSUB2','Subscriber Maill Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDPROV1','Provider Primary Practice Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDPROV2','Provider Remittance Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDCLINIC1','Clinic Primary Practice Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDCLINIC2','Clinic Remittance Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDBKRAGT1','Agency Check Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDBKRAGT2','Agency Mailing Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDITM1','InTouch Members Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('ADDITP1','InTouch Providers Address','Address Type','Custom',GetDate(),'1/1/1900','1/1/1900')

-- Populate Preference Category Types
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('','','Contact Preference Categories',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('GLB_EMAIL','Global Email Preferences','Contact Preference Categories','Preference Category Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('GLB_MOBILE','Global Mobile Preferences','Contact Preference Categories','Preference Category Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MBR_NOTIFY','Member Notification Preferences','Contact Preference Categories','Preference Category Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MKT_COMM','Marketing Communication Preferences','Contact Preference Categories','Preference Category Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MKT_WELL','Marketing Wellness Preferences','Contact Preference Categories','Preference Category Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MKT_FLU','Marketing FluShot Preferences','Contact Preference Categories','Preference Category Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MKT_DEN','Marketing Dental Preferences','Contact Preference Categories','Preference Category Types',GetDate(),'1/1/1900','1/1/1900')

-- Populate Preference Types
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('','','',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('EMAIL_FORMAT','Contact email format preference','GLB_EMAIL','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('RECV_EMAIL_ADDR','Contact specified email address for ECS','GLB_EMAIL','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('EMAIL_HTML','Send me HTML emails','GLB_EMAIL','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('EMAIL_HTML_MOBILE','Send me HTML mobile friendly emails','GLB_EMAIL','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('EMAIL_TEXT','Send me Text emails','GLB_EMAIL','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('EMAIL_NOTIFY','Send me Email notifications','GLB_EMAIL','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('SMS_NOTIFY','Send me SMS notifications','GLB_MOBILE','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('SMS_MAX_DAY','Maximum SMS to send me in a day','GLB_MOBILE','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('SMS_MAX_MONTH','Maximum SMS to send me in a month','GLB_MOBILE','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('SMS_QUIET_START','Start hour to not send me SMS messages','GLB_MOBILE','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('SMS_QUIET_END','End hour to not send me SMS messages','GLB_MOBILE','Preference Types',GetDate(),'1/1/1900','1/1/1900')

INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('RCV_SMS_NBR','Contact specified mobile number for ECS','GLB_MOBILE','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('CARRIER_SMS','Contact specified mobile carrier for ECS','GLB_MOBILE','Preference Types',GetDate(),'1/1/1900','1/1/1900')

--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MSSG_LANG_ES','Contact spanish language preference','MBR_NOTIFY','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('IS_BAD_ADDR','Contact email address is invalid','GLB_EMAIL','Preference Types',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('IS_BAD_NBR','Contact mobile number is invalid','GLB_MOBILE','Preference Types',GetDate(),'1/1/1900','1/1/1900')

--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('OPS_ALL','Send me all operational notifications','MBR_NOTIFY','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('EOB_EMAIL','Send me Email EOB notifications','MBR_NOTIFY','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('EOB_SMS','Send me SMS EOB notifications','MBR_NOTIFY','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('EOB_PAPER','Send me paper EOB notifications','MBR_NOTIFY','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MKT_ALL','Send me all Marketing communications','MKT_COMM','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MKT_NEWS1','Send me Wellness newsletters','MKT_WELL','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MKT_NEWS2','Send me FluShot newsletters','MKT_FLU','Preference Types',GetDate(),'1/1/1900','1/1/1900')
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MKT_NEWS3','Send me Dental newsletters','MKT_DEN','Preference Types',GetDate(),'1/1/1900','1/1/1900')


-- Populate Message Category Types
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('','','',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeName,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('MBR_OPS_MSSG','Operational Messages','Operational messages for members','','Message Category Types',GetDate(),'1/1/1900','1/1/1900')

-- Populate Message Types
--INSERT INTO #CodeManagement (CodeID,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('','','',GetDate(),'1/1/1900','1/1/1900')
INSERT INTO #CodeManagement (CodeID,CodeName,CodeDescription,CodeCategory,CodeSource,CreateDate,ModifyDate,ArchiveDate) VALUES ('EOB','EOB Notification','Notify member of new EOB','MBR_OPS_MSSG','Message Types',GetDate(),'1/1/1900','1/1/1900')

-- Testing: 
--Select * From #CodeManagement


-- Inserting New Codes into dbo.PreferenceTypeCategory
--DELETE dbo.PreferenceTypeCategory
INSERT INTO dbo.PreferenceTypeCategory
SELECT CM.CodeID,CM.CodeDescription,CM.CreateDate
FROM #CodeManagement AS CM LEFT JOIN dbo.PreferenceTypeCategory AS PTC ON CM.CodeID = PTC.PreferenceCategoryID
WHERE CM.CodeCategory = 'Contact Preference Categories' AND PTC.PreferenceCategoryKey IS NULL
-- Updating Existing Codes in dbo.PreferenceTypeCategory
UPDATE dbo.PreferenceTypeCategory
SET PreferenceCategoryDescription = CM.CodeDescription
	,ModifyDate = GetDate()
FROM #CodeManagement AS CM INNER JOIN dbo.PreferenceTypeCategory AS PTC ON CM.CodeID = PTC.PreferenceCategoryID
WHERE CM.CodeDescription <> PTC.PreferenceCategoryDescription AND CM.CodeCategory = 'Contact Preference Categories'

-- Testing: Select * From dbo.PreferenceTypeCategory


-- Inserting New Codes into dbo.PreferenceType
--DELETE dbo.PreferenceType
INSERT INTO dbo.PreferenceType
SELECT PTC.PreferenceCategoryKey,CM.CodeID,CM.CodeDescription,CM.CreateDate
FROM #CodeManagement AS CM 
	INNER JOIN dbo.PreferenceTypeCategory AS PTC ON CM.CodeCategory = PTC.PreferenceCategoryID
	LEFT JOIN dbo.PreferenceType AS PT ON CM.CodeID = PT.PreferenceTypeID
WHERE CM.CodeSource = 'Preference Types' AND PT.PreferenceTypeKey IS NULL
-- Updating Existing Codes in dbo.PreferenceType
UPDATE dbo.PreferenceType
SET PreferenceTypeDescription = CM.CodeDescription
	,PreferenceCategoryKey = PTC.PreferenceCategoryKey
	,ModifyDate = GetDate()
FROM #CodeManagement AS CM 
	INNER JOIN dbo.PreferenceTypeCategory AS PTC ON CM.CodeCategory = PTC.PreferenceCategoryID
	INNER JOIN dbo.PreferenceType AS PT ON CM.CodeID = PT.PreferenceTypeID
WHERE (CM.CodeDescription <> PT.PreferenceTypeDescription OR PT.PreferenceCategoryKey <> PTC.PreferenceCategoryKey) AND CM.CodeSource = 'Preference Types'

-- Testing: Select * From dbo.PreferenceType


-- Inserting New Codes into dbo.AddressType
INSERT INTO dbo.AddressType
SELECT CM.CodeID,CM.CodeDescription,CM.CodeCategory,CM.CreateDate
FROM #CodeManagement AS CM LEFT JOIN dbo.AddressType AS AT ON CM.CodeID = AT.AddressTypeID 
WHERE AT.AddressTypeID IS NULL AND CM.CodeCategory = 'Address Type'
-- Updating Existing Codes in dbo.AddressType
UPDATE dbo.AddressType
SET AddressTypeDescription = CM.CodeDescription
	,AddressTypeCategory = CM.CodeCategory
	,ModifyDate = GetDate()
FROM #CodeManagement AS CM LEFT JOIN dbo.AddressType AS AT ON CM.CodeID = AT.AddressTypeID
WHERE (CM.CodeDescription <> AT.AddressTypeDescription OR CM.CodeCategory <> AT.AddressTypeCategory) AND CM.CodeCategory = 'Address Type'


-- Inserting New Codes into dbo.AffiliationType
INSERT INTO dbo.AffiliationType
SELECT CM.CodeID,CM.CodeDescription,CM.CodeCategory,CM.CreateDate
FROM #CodeManagement AS CM LEFT JOIN dbo.AffiliationType AS AT ON CM.CodeID = AT.AffiliationTypeID 
WHERE AT.AffiliationTypeID IS NULL AND CM.CodeCategory = 'Affiliation Type'
-- Updating Existing Codes in dbo.AffiliationType
UPDATE dbo.AffiliationType
SET AffiliationTypeDescription = CM.CodeDescription
	,AffiliationTypeCategory = CM.CodeCategory
	,ModifyDate = GetDate()
FROM #CodeManagement AS CM LEFT JOIN dbo.AffiliationType AS AT ON CM.CodeID = AT.AffiliationTypeID 
WHERE (CM.CodeDescription <> AT.AffiliationTypeDescription OR CM.CodeCategory <> AT.AffiliationTypeCategory) AND CM.CodeCategory = 'Affiliation Type'


-- Inserting New Codes into dbo.ContactType
INSERT INTO dbo.ContactType
SELECT CM.CodeID,CM.CodeDescription,CM.CodeCategory,CM.CreateDate
FROM #CodeManagement AS CM LEFT JOIN dbo.ContactType AS CT ON CM.CodeID = CT.ContactTypeID 
WHERE CT.ContactTypeID IS NULL AND CM.CodeCategory = 'Contact Type'
-- Updating Existing Codes in dbo.ContactType
UPDATE dbo.ContactType
SET ContactTypeDescription = CM.CodeDescription
	,ContactTypeCategory = CM.CodeCategory
	,ModifyDate = GetDate()
FROM #CodeManagement AS CM LEFT JOIN dbo.ContactType AS CT ON CM.CodeID = CT.ContactTypeID 
WHERE (CM.CodeDescription <> CT.ContactTypeDescription OR CM.CodeCategory <> CT.ContactTypeCategory) AND CM.CodeCategory = 'Contact Type'


-- Inserting New Codes into dbo.SourceSystemType
INSERT INTO dbo.SourceSystemType
SELECT CM.CodeID,CM.CodeDescription,CM.CodeCategory,CM.CreateDate
FROM #CodeManagement AS CM LEFT JOIN dbo.SourceSystemType AS SST ON CM.CodeID = SST.SourceSystemTypeID 
WHERE SST.SourceSystemTypeID IS NULL AND CM.CodeCategory = 'Source System Type'
-- Updating Existing Codes in dbo.SourceSystemType
UPDATE dbo.SourceSystemType
SET SourceSystemTypeDescription = CM.CodeDescription
	,SourceSystemTypeCategory = CM.CodeCategory
	,ModifyDate = GetDate()
FROM #CodeManagement AS CM LEFT JOIN dbo.SourceSystemType AS SST ON CM.CodeID = SST.SourceSystemTypeID 
WHERE (CM.CodeDescription <> SST.SourceSystemTypeDescription OR CM.CodeCategory <> SST.SourceSystemTypeCategory) AND CM.CodeCategory = 'Source System Type'


-- Testing: 
--Select * From dbo.CodeManagement		
		

-- End Task - Populate Code Tables
-- =====================================


-- =====================================
-- Begin Task - Populate ContactMaster

-- Steps:
--  ** Bus Rule: Choose the member info for the most recent member account in Facets;
--		 		 In case of a tie, then try and use the subscriber record otherwise
--				 use the record with the max effective date;
--	1. Insert new records into ContactMaster
--  2. Update existing records in ContactMaster

-- Create ContactMaster Crosswalk Temp Table
IF OBJECT_ID('tempdb.dbo.#ContactMasterXwalk') IS NOT NULL
	DROP TABLE #ContactMasterXwalk
CREATE TABLE #ContactMasterXwalk
  (
   MASTER_MEM_ID varchar(20) NOT NULL
   ,MEM_SRCKEY varchar(20) NULL
  )
INSERT INTO #ContactMasterXwalk (MASTER_MEM_ID)
SELECT DISTINCT MASTER_MEM_ID FROM dbo.STAGE_MEMBER_DIM
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

CREATE INDEX IX_#ContactMasterXwalk_MEM_SRCKEY ON #ContactMasterXwalk (MEM_SRCKEY)
CREATE INDEX IX_#ContactMasterXwalk_MASTER_MEM_ID ON #ContactMasterXwalk (MASTER_MEM_ID)

-- Updates to set the crosswalk to the ID of the record 
-- chosen for survivorship:  There are 8 ordered updates.

-- Update #1 Medical, Eligible, Subscriber Record
UPDATE #ContactMasterXwalk
SET MEM_SRCKEY = E.MEM_SRCKEY
FROM #ContactMasterXwalk AS C
	INNER JOIN dbo.STAGE_MEMBER_ELIGIBILITY AS E
		ON C.MASTER_MEM_ID = E.MASTER_MEM_ID
			AND E.CURR_ELIG_IND = 'Y'
			AND E.SUB_DEP_IND = 'S'
			AND E.MAX_ELIG_MED_TERM_DT_KEY IS NOT NULL
WHERE C.MEM_SRCKEY IS NULL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Update #2 Medical, Eligible, Dependent Record
UPDATE #ContactMasterXwalk
SET MEM_SRCKEY = E.MEM_SRCKEY
FROM #ContactMasterXwalk AS C
	INNER JOIN 
	  (
	    SELECT 
			MEM_SRCKEY
			,MASTER_MEM_ID
			,MAX_ELIG_MED_TERM_DT_KEY
	    FROM dbo.STAGE_MEMBER_ELIGIBILITY AS ME
			INNER JOIN
				(
				 SELECT MEM_KEY,MAX(MAX_ELIG_MED_EFF_DT_KEY) AS MAX_ELIG_MED_EFF_DT_KEY
				 FROM dbo.STAGE_MEMBER_ELIGIBILITY
				 WHERE SUB_DEP_IND = 'D' AND CURR_ELIG_IND = 'Y' AND MAX_ELIG_MED_EFF_DT_KEY IS NOT NULL
				 GROUP BY MEM_KEY
				) AS C
				ON ME.MEM_KEY = C.MEM_KEY AND ME.MAX_ELIG_MED_EFF_DT_KEY = C.MAX_ELIG_MED_EFF_DT_KEY
	  ) AS E
		ON C.MASTER_MEM_ID = E.MASTER_MEM_ID
			--AND E.CURR_ELIG_IND = 'Y'
			--AND E.SUB_DEP_IND = 'D'
			AND E.MAX_ELIG_MED_TERM_DT_KEY IS NOT NULL
WHERE C.MEM_SRCKEY IS NULL 
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Update #3 NonMedical, Eligible, Subscriber Record
UPDATE #ContactMasterXwalk
SET MEM_SRCKEY = E.MEM_SRCKEY
FROM #ContactMasterXwalk AS C
	INNER JOIN dbo.STAGE_MEMBER_ELIGIBILITY AS E
		ON C.MASTER_MEM_ID = E.MASTER_MEM_ID
			AND E.CURR_ELIG_IND = 'Y'
			AND E.SUB_DEP_IND = 'S'
			--AND E.MAX_MED_TERM_DT_KEY IS NULL
			AND E.MAX_ELIG_NONMED_TERM_DT_KEY IS NOT NULL
WHERE C.MEM_SRCKEY IS NULL 
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Update #4 NonMedical, Eligible, Dependent Record
UPDATE #ContactMasterXwalk
SET MEM_SRCKEY = E.MEM_SRCKEY
FROM #ContactMasterXwalk AS C
	INNER JOIN 
	  (
	    SELECT 
			MEM_SRCKEY
			,MASTER_MEM_ID
			,MAX_ELIG_NONMED_TERM_DT_KEY
	    FROM dbo.STAGE_MEMBER_ELIGIBILITY AS ME
			INNER JOIN
				(
				 SELECT MEM_KEY,MAX(MAX_ELIG_NONMED_EFF_DT_KEY) AS MAX_ELIG_NONMED_EFF_DT_KEY
				 FROM dbo.STAGE_MEMBER_ELIGIBILITY
				 WHERE SUB_DEP_IND = 'D' AND CURR_ELIG_IND = 'Y' AND MAX_ELIG_NONMED_EFF_DT_KEY IS NOT NULL
				 GROUP BY MEM_KEY
				) AS C
				ON ME.MEM_KEY = C.MEM_KEY AND ME.MAX_ELIG_NONMED_EFF_DT_KEY = C.MAX_ELIG_NONMED_EFF_DT_KEY
	  ) AS E
		ON C.MASTER_MEM_ID = E.MASTER_MEM_ID
			--AND E.CURR_ELIG_IND = 'Y'
			--AND E.SUB_DEP_IND = 'D'
			AND E.MAX_ELIG_NONMED_TERM_DT_KEY IS NOT NULL
WHERE C.MEM_SRCKEY IS NULL 
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Update #5 Medical, NonEligible, Subscriber Record
UPDATE #ContactMasterXwalk
SET MEM_SRCKEY = E.MEM_SRCKEY
FROM #ContactMasterXwalk AS C
	INNER JOIN 
	  (
		SELECT 
			TOUT.MEM_SRCKEY
			,TOUT.MASTER_MEM_ID
			,CASE 
					WHEN TOUT.MAX_ELIG_MED_TERM_DT_KEY IS NULL THEN TOUT.MAX_NONELIG_MED_TERM_DT_KEY
					ELSE TOUT.MAX_ELIG_MED_TERM_DT_KEY
			 END AS MAX_MED_TERM_DT_KEY
		FROM dbo.STAGE_MEMBER_ELIGIBILITY TOUT
		   INNER JOIN
			(
				SELECT 
					ME.MASTER_MEM_ID
					,MAX( 
						 CASE 
							WHEN ME.MAX_ELIG_MED_TERM_DT_KEY IS NULL THEN ME.MAX_NONELIG_MED_TERM_DT_KEY
							ELSE ME.MAX_ELIG_MED_TERM_DT_KEY
						 END
					    )AS MAX_MED_TERM_DT_KEY
				FROM dbo.STAGE_MEMBER_ELIGIBILITY AS ME
					INNER JOIN
						(
						 SELECT 
							MEM_KEY
							,MAX(
								 CASE 
									WHEN MAX_ELIG_MED_EFF_DT_KEY IS NULL THEN MAX_NONELIG_MED_EFF_DT_KEY
									ELSE MAX_ELIG_MED_EFF_DT_KEY
								 END
								) AS MAX_MED_ELIG_DT_KEY
						 FROM dbo.STAGE_MEMBER_ELIGIBILITY
						 WHERE 
							SUB_DEP_IND = 'S' 
							AND CURR_ELIG_IND = 'N' 
							AND (MAX_ELIG_MED_EFF_DT_KEY IS NOT NULL OR MAX_NONELIG_MED_EFF_DT_KEY IS NOT NULL)
							--AND MASTER_MEM_ID = 'M1661950'
						 GROUP BY MEM_KEY
						) AS C
						ON ME.MEM_KEY = C.MEM_KEY 
							--AND 
							--  (
							--   ME.MAX_ELIG_MED_EFF_DT_KEY = C.MAX_MED_ELIG_DT_KEY
							--   OR ME.MAX_NONELIG_MED_TERM_DT_KEY = C.MAX_MED_ELIG_DT_KEY
							--  )
				WHERE 
					CASE 
						WHEN MAX_ELIG_MED_EFF_DT_KEY IS NULL THEN MAX_NONELIG_MED_EFF_DT_KEY
						ELSE MAX_ELIG_MED_EFF_DT_KEY
					END = C.MAX_MED_ELIG_DT_KEY
					--AND MASTER_MEM_ID = 'M1661950'
				GROUP BY ME.MASTER_MEM_ID
			) AS TIN
			ON TOUT.MASTER_MEM_ID = TIN.MASTER_MEM_ID 
		 WHERE 
			TOUT.SUB_DEP_IND = 'S' 
			AND TOUT.CURR_ELIG_IND = 'N' 
			AND (TOUT.MAX_ELIG_MED_EFF_DT_KEY IS NOT NULL OR TOUT.MAX_NONELIG_MED_EFF_DT_KEY IS NOT NULL)
			AND CASE 
					WHEN TOUT.MAX_ELIG_MED_TERM_DT_KEY IS NULL THEN TOUT.MAX_NONELIG_MED_TERM_DT_KEY
					ELSE TOUT.MAX_ELIG_MED_TERM_DT_KEY
				END = TIN.MAX_MED_TERM_DT_KEY
	  ) AS E
		ON C.MASTER_MEM_ID = E.MASTER_MEM_ID
			--AND E.CURR_ELIG_IND = 'Y'
			--AND E.SUB_DEP_IND = 'D'
			AND E.MAX_MED_TERM_DT_KEY IS NOT NULL
WHERE C.MEM_SRCKEY IS NULL 
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Update #6 Medical, NonEligible, Dependent Record
UPDATE #ContactMasterXwalk
SET MEM_SRCKEY = E.MEM_SRCKEY
FROM #ContactMasterXwalk AS C
	INNER JOIN 
	  (
		SELECT 
			TOUT.MEM_SRCKEY
			,TOUT.MASTER_MEM_ID
			,CASE 
					WHEN TOUT.MAX_ELIG_MED_TERM_DT_KEY IS NULL THEN TOUT.MAX_NONELIG_MED_TERM_DT_KEY
					ELSE TOUT.MAX_ELIG_MED_TERM_DT_KEY
			 END AS MAX_MED_TERM_DT_KEY
		FROM dbo.STAGE_MEMBER_ELIGIBILITY TOUT
		   INNER JOIN
			(
				SELECT 
					ME.MASTER_MEM_ID
					,MAX( 
						 CASE 
							WHEN ME.MAX_ELIG_MED_TERM_DT_KEY IS NULL THEN ME.MAX_NONELIG_MED_TERM_DT_KEY
							ELSE ME.MAX_ELIG_MED_TERM_DT_KEY
						 END
					    )AS MAX_MED_TERM_DT_KEY
				FROM dbo.STAGE_MEMBER_ELIGIBILITY AS ME
					INNER JOIN
						(
						 SELECT 
							MEM_KEY
							,MAX(
								 CASE 
									WHEN MAX_ELIG_MED_EFF_DT_KEY IS NULL THEN MAX_NONELIG_MED_EFF_DT_KEY
									ELSE MAX_ELIG_MED_EFF_DT_KEY
								 END
								) AS MAX_MED_ELIG_DT_KEY
						 FROM dbo.STAGE_MEMBER_ELIGIBILITY
						 WHERE 
							SUB_DEP_IND = 'D' 
							AND CURR_ELIG_IND = 'N' 
							AND (MAX_ELIG_MED_EFF_DT_KEY IS NOT NULL OR MAX_NONELIG_MED_EFF_DT_KEY IS NOT NULL)
							--AND MASTER_MEM_ID = 'M1661950'
						 GROUP BY MEM_KEY
						) AS C
						ON ME.MEM_KEY = C.MEM_KEY 
				WHERE 
					CASE 
						WHEN MAX_ELIG_MED_EFF_DT_KEY IS NULL THEN MAX_NONELIG_MED_EFF_DT_KEY
						ELSE MAX_ELIG_MED_EFF_DT_KEY
					END = C.MAX_MED_ELIG_DT_KEY
					--AND MASTER_MEM_ID = 'M1661950'
				GROUP BY ME.MASTER_MEM_ID
			) AS TIN
			ON TOUT.MASTER_MEM_ID = TIN.MASTER_MEM_ID 
		 WHERE 
			TOUT.SUB_DEP_IND = 'D' 
			AND TOUT.CURR_ELIG_IND = 'N' 
			AND (TOUT.MAX_ELIG_MED_EFF_DT_KEY IS NOT NULL OR TOUT.MAX_NONELIG_MED_EFF_DT_KEY IS NOT NULL)
			AND CASE 
					WHEN TOUT.MAX_ELIG_MED_TERM_DT_KEY IS NULL THEN TOUT.MAX_NONELIG_MED_TERM_DT_KEY
					ELSE TOUT.MAX_ELIG_MED_TERM_DT_KEY
				END = TIN.MAX_MED_TERM_DT_KEY
	  ) AS E
		ON C.MASTER_MEM_ID = E.MASTER_MEM_ID
			--AND E.CURR_ELIG_IND = 'Y'
			--AND E.SUB_DEP_IND = 'D'
			AND E.MAX_MED_TERM_DT_KEY IS NOT NULL
WHERE C.MEM_SRCKEY IS NULL 
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Update #7 NonMedical, NonEligible, Subscriber Record
UPDATE #ContactMasterXwalk
SET MEM_SRCKEY = E.MEM_SRCKEY
FROM #ContactMasterXwalk AS C
	INNER JOIN 
	  (
		SELECT 
			TOUT.MEM_SRCKEY
			,TOUT.MASTER_MEM_ID
			,CASE 
					WHEN TOUT.MAX_ELIG_NONMED_TERM_DT_KEY IS NULL THEN TOUT.MAX_NONELIG_NONMED_TERM_DT_KEY
					ELSE TOUT.MAX_ELIG_NONMED_TERM_DT_KEY
			 END AS MAX_NONMED_TERM_DT_KEY
		FROM dbo.STAGE_MEMBER_ELIGIBILITY TOUT
		   INNER JOIN
			(
				SELECT 
					ME.MASTER_MEM_ID
					,MAX( 
						 CASE 
							WHEN ME.MAX_ELIG_NONMED_TERM_DT_KEY IS NULL THEN ME.MAX_NONELIG_NONMED_TERM_DT_KEY
							ELSE ME.MAX_ELIG_NONMED_TERM_DT_KEY
						 END
					    )AS MAX_NONMED_TERM_DT_KEY
				FROM dbo.STAGE_MEMBER_ELIGIBILITY AS ME
					INNER JOIN
						(
						 SELECT 
							MEM_KEY
							,MAX(
								 CASE 
									WHEN MAX_ELIG_NONMED_EFF_DT_KEY IS NULL THEN MAX_NONELIG_NONMED_EFF_DT_KEY
									ELSE MAX_ELIG_NONMED_EFF_DT_KEY
								 END
								) AS MAX_NONMED_ELIG_DT_KEY
						 FROM dbo.STAGE_MEMBER_ELIGIBILITY
						 WHERE 
							SUB_DEP_IND = 'S' 
							AND CURR_ELIG_IND = 'N' 
							AND (MAX_ELIG_NONMED_EFF_DT_KEY IS NOT NULL OR MAX_NONELIG_NONMED_EFF_DT_KEY IS NOT NULL)
							--AND MASTER_MEM_ID = 'M1661950'
						 GROUP BY MEM_KEY
						) AS C
						ON ME.MEM_KEY = C.MEM_KEY 
				WHERE 
					CASE 
						WHEN MAX_ELIG_NONMED_EFF_DT_KEY IS NULL THEN MAX_NONELIG_NONMED_EFF_DT_KEY
						ELSE MAX_ELIG_NONMED_EFF_DT_KEY
					END = C.MAX_NONMED_ELIG_DT_KEY
					--AND MASTER_MEM_ID = 'M1661950'
				GROUP BY ME.MASTER_MEM_ID
			) AS TIN
			ON TOUT.MASTER_MEM_ID = TIN.MASTER_MEM_ID 
		 WHERE 
			TOUT.SUB_DEP_IND = 'S' 
			AND TOUT.CURR_ELIG_IND = 'N' 
			AND (TOUT.MAX_ELIG_NONMED_EFF_DT_KEY IS NOT NULL OR TOUT.MAX_NONELIG_NONMED_EFF_DT_KEY IS NOT NULL)
			AND CASE 
					WHEN TOUT.MAX_ELIG_NONMED_TERM_DT_KEY IS NULL THEN TOUT.MAX_NONELIG_NONMED_TERM_DT_KEY
					ELSE TOUT.MAX_ELIG_NONMED_TERM_DT_KEY
				END = TIN.MAX_NONMED_TERM_DT_KEY
	  ) AS E
		ON C.MASTER_MEM_ID = E.MASTER_MEM_ID
			--AND E.CURR_ELIG_IND = 'Y'
			--AND E.SUB_DEP_IND = 'S'
			AND E.MAX_NONMED_TERM_DT_KEY IS NOT NULL
WHERE C.MEM_SRCKEY IS NULL 
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Update #8 NonMedical, NonEligible, Dependent Record
UPDATE #ContactMasterXwalk
SET MEM_SRCKEY = E.MEM_SRCKEY
FROM #ContactMasterXwalk AS C
	INNER JOIN 
	  (
		SELECT 
			TOUT.MEM_SRCKEY
			,TOUT.MASTER_MEM_ID
			,CASE 
					WHEN TOUT.MAX_ELIG_NONMED_TERM_DT_KEY IS NULL THEN TOUT.MAX_NONELIG_NONMED_TERM_DT_KEY
					ELSE TOUT.MAX_ELIG_NONMED_TERM_DT_KEY
			 END AS MAX_NONMED_TERM_DT_KEY
		FROM dbo.STAGE_MEMBER_ELIGIBILITY TOUT
		   INNER JOIN
			(
				SELECT 
					ME.MASTER_MEM_ID
					,MAX( 
						 CASE 
							WHEN ME.MAX_ELIG_NONMED_TERM_DT_KEY IS NULL THEN ME.MAX_NONELIG_NONMED_TERM_DT_KEY
							ELSE ME.MAX_ELIG_NONMED_TERM_DT_KEY
						 END
					    )AS MAX_NONMED_TERM_DT_KEY
				FROM dbo.STAGE_MEMBER_ELIGIBILITY AS ME
					INNER JOIN
						(
						 SELECT 
							MEM_KEY
							,MAX(
								 CASE 
									WHEN MAX_ELIG_NONMED_EFF_DT_KEY IS NULL THEN MAX_NONELIG_NONMED_EFF_DT_KEY
									ELSE MAX_ELIG_NONMED_EFF_DT_KEY
								 END
								) AS MAX_NONMED_ELIG_DT_KEY
						 FROM dbo.STAGE_MEMBER_ELIGIBILITY
						 WHERE 
							SUB_DEP_IND = 'D' 
							AND CURR_ELIG_IND = 'N' 
							AND (MAX_ELIG_NONMED_EFF_DT_KEY IS NOT NULL OR MAX_NONELIG_NONMED_EFF_DT_KEY IS NOT NULL)
							--AND MASTER_MEM_ID = 'M1661950'
						 GROUP BY MEM_KEY
						) AS C
						ON ME.MEM_KEY = C.MEM_KEY 
				WHERE 
					CASE 
						WHEN MAX_ELIG_NONMED_EFF_DT_KEY IS NULL THEN MAX_NONELIG_NONMED_EFF_DT_KEY
						ELSE MAX_ELIG_NONMED_EFF_DT_KEY
					END = C.MAX_NONMED_ELIG_DT_KEY
					--AND MASTER_MEM_ID = 'M1661950'
				GROUP BY ME.MASTER_MEM_ID
			) AS TIN
			ON TOUT.MASTER_MEM_ID = TIN.MASTER_MEM_ID 
		 WHERE 
			TOUT.SUB_DEP_IND = 'D' 
			AND TOUT.CURR_ELIG_IND = 'N' 
			AND (TOUT.MAX_ELIG_NONMED_EFF_DT_KEY IS NOT NULL OR TOUT.MAX_NONELIG_NONMED_EFF_DT_KEY IS NOT NULL)
			AND CASE 
					WHEN TOUT.MAX_ELIG_NONMED_TERM_DT_KEY IS NULL THEN TOUT.MAX_NONELIG_NONMED_TERM_DT_KEY
					ELSE TOUT.MAX_ELIG_NONMED_TERM_DT_KEY
				END = TIN.MAX_NONMED_TERM_DT_KEY
	  ) AS E
		ON C.MASTER_MEM_ID = E.MASTER_MEM_ID
			--AND E.CURR_ELIG_IND = 'Y'
			--AND E.SUB_DEP_IND = 'D'
			AND E.MAX_NONMED_TERM_DT_KEY IS NOT NULL
WHERE C.MEM_SRCKEY IS NULL 
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Inserting New Records into ContactMaster
INSERT INTO dbo.ContactMaster
	([UniversalID]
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
	,[ModifyDate])
SELECT
	MD.MASTER_MEM_ID AS UniversalID
	,dbo.fnConvertToProperCase(MD.FULL_NAME) AS ContactName
	,CASE WHEN ME.MASTER_MEM_ID IS NOT NULL THEN 'Active' ELSE 'Inactive' END AS ContactStatus
	,dbo.fnConvertToProperCase(MD.FIRST_NAME) AS FirstName
	,dbo.fnConvertToProperCase(MD.LAST_NAME) AS LastName
	,dbo.fnConvertToProperCase(MD.MID_INIT) AS MiddleName
	,MD.BIRTH_DT AS BirthDate
	,MD.SEX_CD AS Gender
	,NULL AS Prefix
	,NULL AS Suffix
	,MD.TITLE AS [Credentials]
	,RTRIM(RTRIM(MD.PHONE) + CASE WHEN MD.PHONE_EXT <> '' THEN 'X' + MD.PHONE_EXT ELSE '' END) AS Phone
	,NULL AS MobilePhone
	,NULL AS Fax 
	,RTRIM(MD.EMAIL) AS Email
	,dbo.fnConvertToProperCase(MD.ADDR_LN_1) AS Address1
	,dbo.fnConvertToProperCase(MD.ADDR_LN_2) AS Address2
	,dbo.fnConvertToProperCase(MD.ADDR_LN_3) AS Address3
	,dbo.fnConvertToProperCase(MD.CITY_NAME) AS City
	,MD.STATE_CD AS State
	,dbo.fnConvertToProperCase(MD.STATE_NAME) AS StateName
	,MD.POSTL_CD AS Zip
	,MD.CNTY_CD AS County
	,dbo.fnConvertToProperCase(MD.CNTY_NAME) AS CountyName
	,NULL AS Country
	,GetDate() AS ModifyDate
FROM 
	dbo.STAGE_MEMBER_DIM AS MD
		INNER JOIN #ContactMasterXwalk AS X
			ON MD.MEM_SRCKEY = X.MEM_SRCKEY
		LEFT JOIN (Select Distinct MASTER_MEM_ID From dbo.STAGE_MEMBER_ELIGIBILITY Where CURR_ELIG_IND = 'Y') AS ME
			ON MD.MASTER_MEM_ID = ME.MASTER_MEM_ID
		LEFT JOIN dbo.ContactMaster AS CM
			ON X.MASTER_MEM_ID = CM.UniversalID
WHERE
	CM.UniversalID IS NULL
	--MD.MASTER_MEM_ID = 'M4085102'
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- Updating Existing Records in ContactMaster
UPDATE dbo.ContactMaster
SET ContactName = dbo.fnConvertToProperCase(MD.FULL_NAME)
	,ContactStatus = CASE WHEN ME.MASTER_MEM_ID IS NOT NULL THEN 'Active' ELSE 'Inactive' END 
	,FirstName = dbo.fnConvertToProperCase(MD.FIRST_NAME) 
	,LastName = dbo.fnConvertToProperCase(MD.LAST_NAME) 
	,MiddleName = dbo.fnConvertToProperCase(MD.MID_INIT)  
	,BirthDate = MD.BIRTH_DT 
	,Gender = MD.SEX_CD
	--,Prefix = NULL 
	--,Suffix = NULL
	,[Credentials] = MD.TITLE
	,Phone = RTRIM(RTRIM(MD.PHONE) + CASE WHEN MD.PHONE_EXT <> '' THEN 'X' + MD.PHONE_EXT ELSE '' END) 
	--,MobilePhone = NULL
	--,Fax = NULL
	,Email = RTRIM(MD.EMAIL)
	,Address1 = dbo.fnConvertToProperCase(MD.ADDR_LN_1)
	,Address2 = dbo.fnConvertToProperCase(MD.ADDR_LN_2)
	,Address3 = dbo.fnConvertToProperCase(MD.ADDR_LN_3)
	,City = dbo.fnConvertToProperCase(MD.CITY_NAME)
	,[State] = MD.STATE_CD  
	,StateName = dbo.fnConvertToProperCase(MD.STATE_NAME)
	,Zip = MD.POSTL_CD
	,County = MD.CNTY_CD
	,CountyName = dbo.fnConvertToProperCase(MD.CNTY_NAME)
	--,Country = NULL
	,ModifyDate = GetDate()
FROM 
	dbo.ContactMaster AS CM
		INNER JOIN #ContactMasterXwalk AS X
			ON X.MASTER_MEM_ID = CM.UniversalID
		INNER JOIN dbo.STAGE_MEMBER_DIM AS MD
			ON MD.MEM_SRCKEY = X.MEM_SRCKEY
		LEFT JOIN (Select Distinct MASTER_MEM_ID From dbo.STAGE_MEMBER_ELIGIBILITY Where CURR_ELIG_IND = 'Y') AS ME
			ON MD.MASTER_MEM_ID = ME.MASTER_MEM_ID
WHERE
	ContactName <> dbo.fnConvertToProperCase(MD.FULL_NAME)
	OR ContactStatus <> CASE WHEN ME.MASTER_MEM_ID IS NOT NULL THEN 'Active' ELSE 'Inactive' END 
	OR FirstName <> dbo.fnConvertToProperCase(MD.FIRST_NAME) 
	OR LastName <> dbo.fnConvertToProperCase(MD.LAST_NAME) 
	OR MiddleName <> dbo.fnConvertToProperCase(MD.MID_INIT)  
	OR BirthDate <> MD.BIRTH_DT 
	OR Gender <> MD.SEX_CD
	--OR Prefix <> NULL 
	--OR Suffix <> NULL
	OR [Credentials] <> MD.TITLE
	OR Phone <> RTRIM(RTRIM(MD.PHONE) + CASE WHEN MD.PHONE_EXT <> '' THEN 'X' + MD.PHONE_EXT ELSE '' END) 
	--OR MobilePhone <> NULL
	--OR Fax <> NULL
	OR Email <> RTRIM(MD.EMAIL)
	OR Address1 <> dbo.fnConvertToProperCase(MD.ADDR_LN_1)
	OR Address2 <> dbo.fnConvertToProperCase(MD.ADDR_LN_2)
	OR Address3 <> dbo.fnConvertToProperCase(MD.ADDR_LN_3)
	OR City <> dbo.fnConvertToProperCase(MD.CITY_NAME)
	OR [State] <> MD.STATE_CD  
	OR StateName <> dbo.fnConvertToProperCase(MD.STATE_NAME)
	OR Zip <> MD.POSTL_CD
	OR County <> MD.CNTY_CD
	OR CountyName <> dbo.fnConvertToProperCase(MD.CNTY_NAME)
	--OR Country <> NULL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Updating CustomerMaster Email Where missing on Survivorship Chosen Record
UPDATE dbo.ContactMaster
SET Email = RTRIM(MD.EMAIL)
--SELECT CM.UniversalID,MD.EMAIL
FROM
	dbo.ContactMaster AS CM
		INNER JOIN 
			(
			 SELECT
				M.MASTER_MEM_ID
				,M.EMAIL
			 FROM
				dbo.STAGE_MEMBER_DIM AS M
					INNER JOIN
						(
						 SELECT MASTER_MEM_ID,MAX(SUB_ORIG_EFF_DT) AS SUB_ORIG_EFF_DT
						 FROM dbo.STAGE_MEMBER_DIM
						 WHERE EMAIL IS NOT NULL AND EMAIL <> ''
						 GROUP BY MASTER_MEM_ID
						) AS MX
						ON M.MASTER_MEM_ID = MX.MASTER_MEM_ID
							AND M.SUB_ORIG_EFF_DT = MX.SUB_ORIG_EFF_DT
			 WHERE 
				M.EMAIL IS NOT NULL 
				AND M.EMAIL <> ''
				--AND M.MASTER_MEM_ID = 'M10008851'
			) AS MD
			ON CM.UniversalID = MD.MASTER_MEM_ID
WHERE
	(CM.Email IS NULL OR CM.Email = '')
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- Testing:
--Select *
--From dbo.ContactMaster
--Where UniversalID = 'M10008851'
--Select *
--From dbo.STAGE_MEMBER_ELIGIBILITY
--Where MASTER_MEM_ID = 'M10008851'
--Select *
--From dbo.STAGE_MEMBER_DIM
--Where MASTER_MEM_ID = 'M10008851'
--Select *
--From #ContactMasterXwalk
--Where MASTER_MEM_ID = 'M10008851'

--Select *
--From dbo.STAGE_MEMBER_DIM
--Where MASTER_MEM_ID = 'M4085102'
--Select *
--From #ContactMasterXwalk
--Where MASTER_MEM_ID = 'M4085102'


-- End Task - Populate ContactMaster
-- =====================================


-- =====================================
-- Begin Task - Populate Contact

UPDATE dbo.STAGE_MEMBER_DIM
SET FULL_NAME = RTRIM(dbo.fnConvertToProperCase(FULL_NAME))
	,FIRST_NAME = RTRIM(dbo.fnConvertToProperCase(FIRST_NAME))
	,LAST_NAME = RTRIM(dbo.fnConvertToProperCase(LAST_NAME))
	,MID_INIT = RTRIM(dbo.fnConvertToProperCase(MID_INIT))
	,LANG_DESC = RTRIM(dbo.fnConvertToProperCase(LANG_DESC))
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

-- Dropping FK/IXs
--IF OBJECT_ID('FK_Contact_ContactMasterKey') IS NOT NULL 
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_Contact_ContactMasterKey]') AND parent_object_id = OBJECT_ID(N'[dbo].[Contact]'))
ALTER TABLE dbo.Contact DROP CONSTRAINT FK_Contact_ContactMasterKey
--IF OBJECT_ID('FK_Contact_ContactTypeKey') IS NOT NULL 
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_Contact_ContactTypeKey]') AND parent_object_id = OBJECT_ID(N'[dbo].[Contact]'))
ALTER TABLE dbo.Contact DROP CONSTRAINT FK_Contact_ContactTypeKey
--IF OBJECT_ID('FK_Contact_SourceSystemTypeKey') IS NOT NULL 
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_Contact_SourceSystemTypeKey]') AND parent_object_id = OBJECT_ID(N'[dbo].[Contact]'))
ALTER TABLE dbo.Contact DROP CONSTRAINT FK_Contact_SourceSystemTypeKey
--IF OBJECT_ID('dbo.PK_Contact') IS NOT NULL ALTER TABLE dbo.Contact DROP CONSTRAINT PK_Contact
--IF OBJECT_ID('AK_Contact') IS NOT NULL 
--DROP INDEX dbo.Contact.AK_Contact
--IF OBJECT_ID('IX_Contact_SourceSystemID') IS NOT NULL 
--DROP INDEX IX_Contact_SourceSystemID ON dbo.Contact

--Delete Contact
--Select * From Contact

--DECLARE @ContactTypeKey int, @SourceSystemTypeKey int
--SELECT @ContactTypeKey = (Select ContactTypeKey From dbo.ContactType Where ContactTypeID = 'MEMBER')
--SELECT @SourceSystemTypeKey = (Select SourceSystemTypeKey From dbo.SourceSystemType Where SourceSystemTypeID = 'FACETS')

-- Inserting New Records into Contact
INSERT INTO dbo.Contact
	([ContactMasterKey]
	,[ContactTypeKey]
	,[SourceSystemTypeKey]
	,[SourceSystemID]
	,[UniversalID]
	,[ContactName]
	,[ContactStatus]
	--,[ContactRelation]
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
	,[PreferredLanguage]
	--,[PrimaryMedicalCoverage]
	--,[PrimaryDentalCoverage]
	--,[BusinessLine]
	,[ModifyDate])
SELECT
	CM.ContactMasterKey AS ContactMasterKey
	,(Select ContactTypeKey From dbo.ContactType Where ContactTypeID = 'MEMBER') AS ContactTypeKey
	,(Select SourceSystemTypeKey From dbo.SourceSystemType Where SourceSystemTypeID = 'FACETS') AS SourceSystemTypeKey
	--,@ContactTypeKey		
	--,@SourceSystemTypeKey	
	--,MD.MEM_SRCKEY AS SourceSystemID
	,RTRIM(MD.MEM_DERIVED_ID) AS SourceSystemID
	,RTRIM(MD.MASTER_MEM_ID) AS UniversalID
	--,RTRIM(dbo.fnConvertToProperCase(MD.FULL_NAME)) AS ContactName
	,MD.FULL_NAME AS ContactName
	,CASE WHEN ME.MEM_KEY IS NOT NULL THEN 'Active' ELSE 'Inactive' END AS ContactStatus
	--,'Inactive' AS ContactStatus
	--,RTRIM(MD.COMP_RELAT_CD) + '-' + RTRIM(COMP_RELAT_DESC) AS ContactRelation
	--,dbo.fnConvertToProperCase(MD.FIRST_NAME) AS FirstName
	--,dbo.fnConvertToProperCase(MD.LAST_NAME) AS LastName
	--,dbo.fnConvertToProperCase(MD.MID_INIT) AS MiddleName
	,MD.FIRST_NAME AS FirstName
	,MD.LAST_NAME AS LastName
	,MD.MID_INIT AS MiddleName
	,MD.BIRTH_DT AS BirthDate
	,RTRIM(MD.SEX_CD) AS Gender
	,NULL AS Prefix
	,NULL AS Suffix
	,RTRIM(MD.TITLE) AS [Credentials]
	,RTRIM(RTRIM(MD.PHONE) + CASE WHEN MD.PHONE_EXT <> '' THEN 'X' + MD.PHONE_EXT ELSE '' END) AS Phone
	,NULL AS MobilePhone
	,NULL AS Fax 
	,RTRIM(MD.EMAIL) AS Email
	--,RTRIM(dbo.fnConvertToProperCase(MD.LANG_DESC)) AS PreferredLanguage
	,MD.LANG_DESC AS PreferredLanguage
	--,NULL AS PrimaryMedicalCoverage
	--,NULL AS PrimaryDentalCoverage
	--,RTRIM(GSD.BUS_LINE) AS BusinessLine
	,GetDate() AS ModifyDate
FROM 
	dbo.STAGE_MEMBER_DIM AS MD
		INNER JOIN dbo.ContactMaster AS CM
			ON MD.MASTER_MEM_ID = CM.UniversalID
				AND MD.MEM_SRCKEY NOT IN 
					  (
						Select MIN(MEM_SRCKEY) AS MEM_SRCKEY
						From dbo.STAGE_MEMBER_DIM
						Group By MEM_DERIVED_ID
						Having Count(*) > 1
					  )
				AND MD.MEM_DERIVED_ID NOT IN (SELECT C.SourceSystemID From dbo.Contact AS C)
		--INNER JOIN dbo.STAGE_GROUP_SUBGRP_DIM AS GSD
		--	ON MD.GRP_ID = GSD.GRP_ID --AND GSD.SUBGRP_SRCKEY = 0
		LEFT JOIN (Select Distinct MEM_KEY From dbo.STAGE_MEMBER_ELIGIBILITY Where CURR_ELIG_IND = 'Y') AS ME
			ON MD.MEM_KEY = ME.MEM_KEY
--WHERE
	--MD.MEM_DERIVED_ID NOT IN (SELECT C.SourceSystemID From dbo.Contact AS C)
	--AND MD.MEM_DERIVED_ID = '600000670-00'
	--AND MD.MEM_SRCKEY NOT IN 
	--  (
	--	Select MIN(MEM_SRCKEY) AS MEM_SRCKEY
	--	From dbo.STAGE_MEMBER_DIM
	--	Group By MEM_DERIVED_ID
	--	Having Count(*) > 1
	--  )
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

--UPDATE dbo.Contact
--SET ContactStatus = 'Active'
--FROM dbo.Contact AS C 
--	Inner Join dbo.STAGE_MEMBER_DIM AS MD ON C.SourceSystemID = MD.MEM_DERIVED_ID
--	Inner Join dbo.STAGE_MEMBER_ELIGIBILITY AS ME ON MD.MEM_KEY = ME.MEM_KEY AND ME.CURR_ELIG_IND = 'Y'

-- Recreate PK,FK,IX and Check
--CREATE UNIQUE INDEX AK_Contact ON Contact(SourceSystemTypeKey, SourceSystemID)
--CREATE NONCLUSTERED INDEX IX_Contact_SourceSystemID ON dbo.Contact (SourceSystemID ASC)
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_Contact_ContactMasterKey]') AND parent_object_id = OBJECT_ID(N'[dbo].[Contact]'))
ALTER TABLE dbo.Contact WITH CHECK ADD CONSTRAINT FK_Contact_ContactMasterKey FOREIGN KEY(ContactMasterKey) REFERENCES dbo.ContactMaster (ContactMasterKey)
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_Contact_ContactTypeKey]') AND parent_object_id = OBJECT_ID(N'[dbo].[Contact]'))
ALTER TABLE dbo.Contact WITH CHECK ADD CONSTRAINT FK_Contact_ContactTypeKey FOREIGN KEY(ContactTypeKey) REFERENCES dbo.ContactType (ContactTypeKey)
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_Contact_SourceSystemTypeKey]') AND parent_object_id = OBJECT_ID(N'[dbo].[Contact]'))
ALTER TABLE dbo.Contact WITH CHECK ADD CONSTRAINT FK_Contact_SourceSystemTypeKey FOREIGN KEY(SourceSystemTypeKey) REFERENCES dbo.SourceSystemType (SourceSystemTypeKey)
ALTER TABLE dbo.Contact CHECK CONSTRAINT FK_Contact_ContactMasterKey
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
ALTER TABLE dbo.Contact CHECK CONSTRAINT FK_Contact_ContactTypeKey
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
ALTER TABLE dbo.Contact CHECK CONSTRAINT FK_Contact_SourceSystemTypeKey
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

--Testing:
--Select * From dbo.Contact
--Where UniversalID = 'M4085102'
--Select *
--From dbo.ContactMaster 
--Where UniversalID = 'M4085102'
--Select *
--From dbo.STAGE_MEMBER_DIM 

--Select *
--From dbo.STAGE_MEMBER_DIM
--Where MEM_DERIVED_ID = '600000670-00'

--Select MEM_DERIVED_ID,Count(*)
--From dbo.STAGE_MEMBER_DIM
--Group By MEM_DERIVED_ID
--Having count(*) > 1

--Select MEME_CK,GRGR.GRGR_ID,GRGR.GRGR_NAME,MEME_FIRST_NAME,MEME_LAST_NAME,MEME_BIRTH_DT,MEME_SSN,SBSB_ID,MEME_REL,MEME_SFX
--From FACETS.dbo.CMC_MEME_MEMBER AS MEME 
--	Inner Join FACETS.dbo.CMC_SBSB_SUBSC AS SBSB ON MEME.SBSB_CK = SBSB.SBSB_CK
--	Inner Join FACETS.dbo.CMC_GRGR_GROUP AS GRGR ON MEME.GRGR_CK = GRGR.GRGR_CK
--Where SBSB.SBSB_ID in ('600001105','600000670')

--Select MEME_CK,SBSB_ID,MEME_REL,MEME_SFX, MEME.*
--From FACETS.dbo.CMC_MEME_MEMBER As MEME Inner Join FACETS.dbo.CMC_SBSB_SUBSC AS SBSB ON MEME.SBSB_CK = SBSB.SBSB_CK
--Where MEME_CK IN (17044800,19033150,17066550,18848750)
--Order By MEME_LAST_NAME


-- Updating Existing Records in Contact

UPDATE dbo.Contact
SET 
	ContactMasterKey = CM.ContactMasterKey
	,UniversalID = RTRIM(MD.MASTER_MEM_ID) 
	,ContactName = MD.FULL_NAME 
	,ContactStatus = (CASE WHEN ME.MEM_KEY IS NOT NULL THEN 'Active' ELSE 'Inactive' END) 
	,FirstName = MD.FIRST_NAME
	,LastName = MD.LAST_NAME 
	,MiddleName = MD.MID_INIT 
	,BirthDate = MD.BIRTH_DT 
	,Gender = RTRIM(MD.SEX_CD) 
	,[Credentials] = RTRIM(MD.TITLE) 
	,Phone = RTRIM(RTRIM(MD.PHONE) + CASE WHEN MD.PHONE_EXT <> '' THEN 'X' + MD.PHONE_EXT ELSE '' END)
	,Email = RTRIM(MD.EMAIL)
	,PreferredLanguage = MD.LANG_DESC
	,ModifyDate = GetDate()
--SELECT C.* 
FROM 
	dbo.Contact AS C
		INNER JOIN dbo.STAGE_MEMBER_DIM AS MD
			ON MD.MEM_DERIVED_ID = C.SourceSystemID
		INNER JOIN dbo.STAGE_GROUP_SUBGRP_DIM AS GSD
			ON MD.GRP_ID = GSD.GRP_ID AND GSD.SUBGRP_SRCKEY = 0
		INNER JOIN dbo.ContactMaster AS CM
			ON MD.MASTER_MEM_ID = CM.UniversalID
		LEFT JOIN (Select Distinct MEM_KEY From dbo.STAGE_MEMBER_ELIGIBILITY Where CURR_ELIG_IND = 'Y') AS ME
			ON MD.MEM_KEY = ME.MEM_KEY
WHERE
	C.ContactMasterKey <> CM.ContactMasterKey
	OR C.UniversalID <> RTRIM(MD.MASTER_MEM_ID) 
	OR C.ContactName <> MD.FULL_NAME
	OR C.ContactStatus <> CASE WHEN ME.MEM_KEY IS NOT NULL THEN 'Active' ELSE 'Inactive' END
	OR C.FirstName <> MD.FIRST_NAME
	OR C.LastName <> MD.LAST_NAME 
	OR C.MiddleName <> MD.MID_INIT  
	OR C.BirthDate <> MD.BIRTH_DT 
	OR C.Gender <> RTRIM(MD.SEX_CD)
	OR C.Credentials <> RTRIM(MD.TITLE)
	OR C.Phone <> RTRIM(RTRIM(MD.PHONE) + CASE WHEN MD.PHONE_EXT <> '' THEN 'X' + MD.PHONE_EXT ELSE '' END) 
	OR C.Email <> RTRIM(MD.EMAIL)
	OR C.PreferredLanguage <> MD.LANG_DESC
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- End Task - Populate Contact
-- =====================================


-- =====================================
-- Begin Task - Populate ContactMember

--Truncate Table dbo.ContactMember

-- Inserting New Records into ContactMember
INSERT INTO dbo.ContactMember
	(
	[ContactKey]
	,[MedicareFlag]
	,[BusinessLine]
	,[RelationCode]
	,[RelationDescription]
	,[LanguageCode]
	,[LanguageDescription]
	,[PrimaryMedicalCoverage]
	,[PrimaryDentalCoverage]
	,[MemberID1]
	,[MemberID1Type]
	,[MemberID2]
	,[MemberID2Type]
	,[ModifyDate]
	,[GroupID]
	,[HICN]
	)
SELECT DISTINCT
	C.ContactKey
	,CASE WHEN UPPER(GSD.BUS_LINE) LIKE '%MEDICARE%' THEN 1 ELSE 0 END AS MedicareFlag
	,RTRIM(GSD.BUS_LINE) AS BusinessLine
	,RTRIM(MD.COMP_RELAT_CD) AS RelationCode
	,RTRIM(MD.COMP_RELAT_DESC) AS RelationDescription
	,CASE WHEN MD.LANG_CD = 'ENGL' THEN '' ELSE RTRIM(MD.LANG_CD) END AS LanguageCode
	,CASE WHEN MD.LANG_CD = 'ENGL' THEN '' ELSE RTRIM(dbo.fnConvertToProperCase(MD.LANG_DESC)) END AS LanguageDescription
	,CASE 
		WHEN --(MCM.INSUR_CARRIER_ID = 'PACS' OR (MCM.MEM_KEY IS NULL AND C.ContactStatus = 'Active')) 
			 MCM.MEM_KEY IS NULL 
			 AND C.ContactStatus = 'Active'
			 AND UPPER(GSD.BUS_LINE) NOT LIKE '%MEDICARE%'
			 AND MPM.PROD_CAT_CD = 'M'
			THEN 'Y' 
		WHEN MCM.MEM_KEY IS NOT NULL 
			 OR UPPER(GSD.BUS_LINE) LIKE '%MEDICARE%'
			THEN 'N'
		ELSE 'U' 
	 END AS PrimaryMedicalCoverage
	,CASE 
		WHEN --(MCD.INSUR_CARRIER_ID = 'PACS' OR (MCD.MEM_KEY IS NULL AND C.ContactStatus = 'Active')) 
			 MCD.MEM_KEY IS NULL
			 AND C.ContactStatus = 'Active'
			 AND MPD.PROD_CAT_CD = 'D'
			THEN 'Y' 
		WHEN MCD.MEM_KEY IS NOT NULL 
			THEN 'N'
		ELSE 'U' 
	 END AS PrimaryDentalCoverage
	,Convert(integer,MD.MEM_SRCKEY) AS MemberID1
	,'FACETS MEME_CK' AS MemberID1Type
	,MD.MEM_DERIVED_ID AS MemberID2
	,'FACETS SBSB_ID - MEME_SFX' AS MemberID2Type
	,GetDate() AS ModifyDate
	,RTRIM(MD.GRP_ID) AS GroupID
	,RTRIM(MD.HIC_NUM) AS HICN
	--,MPM.PROD_CAT_CD
	--,MPD.PROD_CAT_CD
	--,MCM.*
	--,MCD.*
--INTO #TESTCM
FROM 
	dbo.STAGE_MEMBER_DIM AS MD
		INNER JOIN dbo.STAGE_GROUP_SUBGRP_DIM AS GSD
			ON MD.GRP_ID = GSD.GRP_ID AND GSD.SUBGRP_SRCKEY = 0
		INNER JOIN dbo.Contact AS C
			ON MD.MEM_DERIVED_ID = C.SourceSystemID
				AND MD.MEM_SRCKEY NOT IN 
					  (
						Select MIN(MEM_SRCKEY) AS MEM_SRCKEY
						From dbo.STAGE_MEMBER_DIM
						Group By MEM_DERIVED_ID
						Having Count(*) > 1
					  )
		LEFT JOIN dbo.ContactMember AS CM
			ON C.ContactKey = CM.ContactKey
		LEFT JOIN dbo.STAGE_MEMBER_COB AS MCM
			ON MD.MEM_KEY = MCM.MEM_KEY 
				AND MCM.INSUR_TYPE_CD <> 'D'
				AND MCM.INSUR_CARRIER_ID <> 'PACS'
		LEFT JOIN dbo.STAGE_MEMBER_COB AS MCD
			ON MD.MEM_KEY = MCD.MEM_KEY 
				AND MCD.INSUR_TYPE_CD = 'D'
				AND MCD.INSUR_CARRIER_ID <> 'PACS' 
		LEFT JOIN dbo.STAGE_MEMBER_CURRENT_PRODUCT AS MPM
			ON MD.MEM_KEY = MPM.MEM_KEY
				AND MPM.PROD_CAT_CD = 'M'
		LEFT JOIN dbo.STAGE_MEMBER_CURRENT_PRODUCT AS MPD
			ON MD.MEM_KEY = MPD.MEM_KEY
				AND MPD.PROD_CAT_CD = 'D'
WHERE
	--C.ContactKey = 205137
	CM.ContactKey IS NULL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

--Testing:
--Select * From dbo.ContactMember
--Where UniversalID = 'M4085102'
--Select *
--From dbo.ContactMaster 
--Where UniversalID = 'M4085102'
--Select BUS_TYPE,BUS_LINE,BUS_CLIENT,count(*) 
--From dbo.STAGE_GROUP_SUBGRP_DIM
--Group By BUS_TYPE,BUS_LINE,BUS_CLIENT
--Select *
--From dbo.STAGE_MEMBER_COB
--Select *
--From dbo.STAGE_MEMBER_ELIGIBILITY
--Select *
--From dbo.STAGE_MEMBER_CURRENT_PRODUCT
--Select ContactKey, Count(*) From #TESTCM Group By ContactKey Having Count(*) > 1


-- Updating Existing Records in ContactMember

UPDATE dbo.ContactMember
SET 
	MedicareFlag = CASE WHEN UPPER(GSD.BUS_LINE) LIKE '%MEDICARE%' THEN 1 ELSE 0 END
	,BusinessLine = RTRIM(GSD.BUS_LINE)
	,RelationCode = RTRIM(MD.COMP_RELAT_CD)
	,RelationDescription = RTRIM(MD.COMP_RELAT_DESC)
	,LanguageCode = CASE WHEN MD.LANG_CD = 'ENGL' THEN '' ELSE RTRIM(MD.LANG_CD) END
	,LanguageDescription = CASE WHEN MD.LANG_CD = 'ENGL' THEN '' ELSE RTRIM(dbo.fnConvertToProperCase(MD.LANG_DESC)) END
	,PrimaryMedicalCoverage = CASE 
		WHEN --(MCM.INSUR_CARRIER_ID = 'PACS' OR (MCM.MEM_KEY IS NULL AND C.ContactStatus = 'Active')) 
			 MCM.MEM_KEY IS NULL 
			 AND C.ContactStatus = 'Active'
			 AND UPPER(GSD.BUS_LINE) NOT LIKE '%MEDICARE%'
			 AND MPM.PROD_CAT_CD = 'M'
			THEN 'Y' 
		WHEN MCM.MEM_KEY IS NOT NULL 
			 OR UPPER(GSD.BUS_LINE) LIKE '%MEDICARE%'
			THEN 'N'
		ELSE 'U' 
	 END
	,PrimaryDentalCoverage = CASE 
		WHEN --(MCD.INSUR_CARRIER_ID = 'PACS' OR (MCD.MEM_KEY IS NULL AND C.ContactStatus = 'Active')) 
			 MCD.MEM_KEY IS NULL
			 AND C.ContactStatus = 'Active'
			 AND MPD.PROD_CAT_CD = 'D'
			THEN 'Y' 
		WHEN MCD.MEM_KEY IS NOT NULL 
			THEN 'N'
		ELSE 'U' 
	 END
	,MemberID1 = Convert(integer,MD.MEM_SRCKEY)
	,MemberID1Type = 'FACETS MEME_CK'
	,MemberID2 = MD.MEM_DERIVED_ID 
	,MemberID2Type = 'FACETS SBSB_ID - MEME_SFX' 
	,ModifyDate = GetDate()
	,GroupID = RTRIM(MD.GRP_ID)
	,HICN = RTRIM(MD.HIC_NUM)
FROM 
	dbo.STAGE_MEMBER_DIM AS MD
		INNER JOIN dbo.STAGE_GROUP_SUBGRP_DIM AS GSD
			ON MD.GRP_ID = GSD.GRP_ID AND GSD.SUBGRP_SRCKEY = 0
		INNER JOIN dbo.Contact AS C
			ON MD.MEM_DERIVED_ID = C.SourceSystemID
				AND MD.MEM_SRCKEY NOT IN 
					  (
						Select MIN(MEM_SRCKEY) AS MEM_SRCKEY
						From dbo.STAGE_MEMBER_DIM
						Group By MEM_DERIVED_ID
						Having Count(*) > 1
					  )
		INNER JOIN dbo.ContactMember AS CM
			ON C.ContactKey = CM.ContactKey
		LEFT JOIN dbo.STAGE_MEMBER_COB AS MCM
			ON MD.MEM_KEY = MCM.MEM_KEY 
				AND MCM.INSUR_TYPE_CD <> 'D'
				AND MCM.INSUR_CARRIER_ID <> 'PACS'
		LEFT JOIN dbo.STAGE_MEMBER_COB AS MCD
			ON MD.MEM_KEY = MCD.MEM_KEY 
				AND MCD.INSUR_TYPE_CD = 'D'
				AND MCD.INSUR_CARRIER_ID <> 'PACS' 
		LEFT JOIN dbo.STAGE_MEMBER_CURRENT_PRODUCT AS MPM
			ON MD.MEM_KEY = MPM.MEM_KEY
				AND MPM.PROD_CAT_CD = 'M'
		LEFT JOIN dbo.STAGE_MEMBER_CURRENT_PRODUCT AS MPD
			ON MD.MEM_KEY = MPD.MEM_KEY
				AND MPD.PROD_CAT_CD = 'D'
WHERE
	CM.MedicareFlag <> CASE WHEN UPPER(GSD.BUS_LINE) LIKE '%MEDICARE%' THEN 1 ELSE 0 END
	OR CM.BusinessLine <> RTRIM(GSD.BUS_LINE)
	OR CM.RelationCode <> RTRIM(MD.COMP_RELAT_CD)
	OR CM.RelationDescription <> RTRIM(MD.COMP_RELAT_DESC)
	OR CM.LanguageCode <> CASE WHEN MD.LANG_CD = 'ENGL' THEN '' ELSE RTRIM(MD.LANG_CD) END
	OR CM.LanguageDescription <> CASE WHEN MD.LANG_CD = 'ENGL' THEN '' ELSE RTRIM(dbo.fnConvertToProperCase(MD.LANG_DESC)) END
	OR CM.PrimaryMedicalCoverage <> CASE 
		WHEN --(MCM.INSUR_CARRIER_ID = 'PACS' OR (MCM.MEM_KEY IS NULL AND C.ContactStatus = 'Active')) 
			 MCM.MEM_KEY IS NULL 
			 AND C.ContactStatus = 'Active'
			 AND UPPER(GSD.BUS_LINE) NOT LIKE '%MEDICARE%'
			 AND MPM.PROD_CAT_CD = 'M'
			THEN 'Y' 
		WHEN MCM.MEM_KEY IS NOT NULL 
			 OR UPPER(GSD.BUS_LINE) LIKE '%MEDICARE%'
			THEN 'N'
		ELSE 'U' 
	 END
	OR CM.PrimaryDentalCoverage <> CASE 
		WHEN --(MCD.INSUR_CARRIER_ID = 'PACS' OR (MCD.MEM_KEY IS NULL AND C.ContactStatus = 'Active')) 
			 MCD.MEM_KEY IS NULL
			 AND C.ContactStatus = 'Active'
			 AND MPD.PROD_CAT_CD = 'D'
			THEN 'Y' 
		WHEN MCD.MEM_KEY IS NOT NULL 
			THEN 'N'
		ELSE 'U' 
	 END
	OR CM.MemberID1 <> Convert(integer,MD.MEM_SRCKEY)
	OR CM.MemberID2 <> MD.MEM_DERIVED_ID 
	OR CM.GroupID <> MD.GRP_ID
	OR CM.HICN <> MD.HIC_NUM
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

--Select * From dbo.ContactMember
--Select Count(*) From dbo.Contact
--Select Count(*) From dbo.ContactMember

-- End Task - Populate ContactMember
-- =====================================


-- ===================================================================
-- ===================================================================

-- Section to Insert/Update Group Administrator Contact Data:

-- =====================================
-- Begin Task - Update/Insert Group Administrator Contact Data to ContactMaster

Update CM
Set 
	CM.ContactName = GCM.ContactName
	, CM.ContactStatus = GCM.ContactStatus
	, CM.FirstName = GCM.FirstName
	, CM.LastName = GCM.LastName
	, CM.MiddleName = GCM.MiddleName
	, CM.Phone = GCM.Phone
	, CM.Fax = GCM.Fax
	, CM.Email = GCM.Email
	, CM.Address1 = GCM.Address1
	, CM.Address2 = GCM.Address2
	, CM.Address3 = GCM.Address3
	, CM.City = GCM.City
	, CM.State = GCM.State
	, CM.StateName = GCM.StateName
	, CM.Zip = GCM.Zip
	, CM.County = GCM.County
	, CM.CountyName = GCM.CountyName
	, CM.ModifyDate = GCM.ModifyDate
From dbo.ContactMaster AS CM
	Inner Join dbo.STAGE_GrpContactMaster AS GCM ON CM.UniversalID = GCM.UniversalID
Where
	CM.ContactName <> GCM.ContactName
	OR CM.ContactStatus <> GCM.ContactStatus
	OR CM.FirstName <> GCM.FirstName
	OR CM.LastName <> GCM.LastName
	OR CM.MiddleName <> GCM.MiddleName
	OR CM.Phone <> GCM.Phone
	OR CM.Fax <> GCM.Fax
	OR CM.Email <> GCM.Email
	OR CM.Address1 <> GCM.Address1
	OR CM.Address2 <> GCM.Address2
	OR CM.Address3 <> GCM.Address3
	OR CM.City <> GCM.City
	OR CM.State <> GCM.State
	OR CM.StateName <> GCM.StateName
	OR CM.Zip <> GCM.Zip
	OR CM.County <> GCM.County
	OR CM.CountyName <> GCM.CountyName
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

Insert Into dbo.ContactMaster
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
Select 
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
From 
	dbo.STAGE_GrpContactMaster AS GCM
Where
	GCM.UniversalID Not In (Select Distinct UniversalID From dbo.ContactMaster)
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- End Task - Populate ContactMaster
-- =====================================

-- =====================================
-- Begin Task - Update/Insert Group Administrator Contact Data to Contact

Update C
Set
	[ContactName] = GC.ContactName
	,[ContactStatus] = GC.ContactStatus
	,[FirstName] = GC.FirstName
	,[LastName] = GC.LastName
	,[MiddleName] = GC.MiddleName
	,[Phone] = GC.Phone
	,[Fax] = GC.Fax
	,[ModifyDate] = GC.ModifyDate
From dbo.Contact AS C
	Inner Join dbo.STAGE_GrpContact AS GC
		ON C.UniversalID = GC.UniversalID
Where
	C.ContactName <> GC.ContactName
	OR C.ContactStatus <> GC.ContactStatus
	OR C.FirstName <> GC.FirstName
	OR C.LastName <> GC.LastName
	OR C.MiddleName <> GC.MiddleName
	OR C.Phone <> GC.Phone
	OR C.Fax <> GC.Fax
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

Insert Into dbo.Contact
	(
		[ContactMasterKey]
		,[ContactTypeKey]
		,[SourceSystemTypeKey]
		,[SourceSystemID]
		,[UniversalID]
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
		,[PreferredLanguage]
		,[ModifyDate]
	)
Select
	CM.ContactMasterKey AS [ContactMasterKey]
	,(Select ContactTypeKey From dbo.ContactType Where ContactTypeID = 'GROUP') AS ContactTypeKey						-- Group Administrator Contact
	,(Select SourceSystemTypeKey From dbo.SourceSystemType Where SourceSystemTypeID = 'FACETS') AS SourceSystemTypeKey	-- Facets
	,GC.SourceSystemID As [SourceSystemID]
	,GC.UniversalID AS [UniversalID]
	,GC.ContactName AS [ContactName]
	,GC.ContactStatus AS [ContactStatus]
	,GC.FirstName AS [FirstName]
	,GC.LastName AS [LastName]
	,GC.MiddleName AS [MiddleName]
	,GC.BirthDate AS [BirthDate]
	,GC.Gender AS [Gender]
	,GC.Prefix AS [Prefix]
	,GC.Suffix AS [Suffix]
	,GC.[Credentials] AS [Credentials]
	,GC.Phone AS [Phone]
	,GC.MobilePhone AS [MobilePhone]
	,GC.Fax AS [Fax]
	,GC.Email AS [Email]
	,GC.PreferredLanguage AS [PreferredLanguage]
	,GC.ModifyDate AS [ModifyDate]
From 
	dbo.STAGE_GrpContact AS GC
		Inner Join dbo.ContactMaster AS CM
			ON GC.UniversalID = CM.UniversalID
		Left Join dbo.Contact AS C
			ON GC.UniversalID = C.UniversalID
Where
	C.ContactKey IS NULL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- End Task - Populate Contact
-- =====================================


-- =====================================
-- Begin Task - Update/Insert Group Administrator Contact Data to  ContactGroup

Update CG
Set
	GroupSubgroupContact = GCG.GroupSubgroupContact
	,ContactGroupStatus = GCG.ContactGroupStatus
	,RoleTypeDescription = GCG.RoleTypeDescription
	,RoleDescription = GCG.RoleDescription
	,GroupName = GCG.GroupName
	,GroupSubscriberCount = GCG.GroupSubscriberCount
	,GroupDependentCount = GCG.GroupDependentCount
	,SubgroupName = GCG.SubgroupName
	,SubgroupSubscriberCount = GCG.SubgroupSubscriberCount
	,SubgroupDependentCount = GCG.SubgroupDependentCount
	,BusinessLine = GCG.BusinessLine
	,GroupSizeID = GCG.GroupSizeID
	,GroupSizeDescription = GCG.GroupSizeDescription
	,OperatingState = GCG.OperatingState
	,OperatingStateName = GCG.OperatingStateName
	,ModifyDate = GCG.ModifyDate
From dbo.ContactGroup AS CG
	Inner Join dbo.Contact AS C
		ON CG.ContactKey = C.ContactKey
	Inner Join dbo.STAGE_GrpContactGroup As GCG
		ON C.UniversalID = GCG.UniversalID
			AND CG.GroupSystemKey = GCG.GroupSystemKey
			AND CG.SubgroupSystemKey = GCG.SubgroupSystemKey
Where
	CG.GroupSubgroupContact <> GCG.GroupSubgroupContact
	OR CG.ContactGroupStatus <> GCG.ContactGroupStatus
	OR CG.RoleTypeDescription <> GCG.RoleTypeDescription
	OR CG.RoleDescription <> GCG.RoleDescription
	OR CG.GroupName <> GCG.GroupName
	OR CG.GroupSubscriberCount <> GCG.GroupSubscriberCount
	OR CG.GroupDependentCount <> GCG.GroupDependentCount
	OR CG.SubgroupName <> GCG.SubgroupName
	OR CG.SubgroupSubscriberCount <> GCG.SubgroupSubscriberCount
	OR CG.SubgroupDependentCount <> GCG.SubgroupDependentCount
	OR CG.BusinessLine <> GCG.BusinessLine
	OR CG.GroupSizeID <> GCG.GroupSizeID
	OR CG.GroupSizeDescription <> GCG.GroupSizeDescription
	OR CG.OperatingState <> GCG.OperatingState
	OR CG.OperatingStateName <> GCG.OperatingStateName
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

Insert Into dbo.ContactGroup
	(
		[ContactKey]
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
	C.ContactKey
	,GCG.GroupSystemKey
	,GCG.SubgroupSystemKey
	,GCG.GroupSubgroupContact
	,GCG.ContactGroupStatus
	,GCG.RoleTypeDescription
	,GCG.RoleDescription
	,GCG.GroupID
	,GCG.GroupName
	,GCG.GroupSubscriberCount
	,GCG.GroupDependentCount
	,GCG.SubgroupID
	,GCG.SubgroupName
	,GCG.SubgroupSubscriberCount
	,GCG.SubgroupDependentCount
	,GCG.BusinessLine
	,GCG.GroupSizeID
	,GCG.GroupSizeDescription
	,GCG.OperatingState
	,GCG.OperatingStateName
	,GCG.ModifyDate
From
	dbo.STAGE_GrpContactGroup AS GCG
		Inner Join dbo.Contact AS C
			ON GCG.UniversalID = C.UniversalID
		Left Join dbo.ContactGroup AS CG
			ON C.ContactKey = CG.ContactKey
				AND CG.GroupSystemKey = GCG.GroupSystemKey
				AND CG.SubgroupSystemKey = GCG.SubgroupSystemKey
Where
	CG.ContactKey IS NULL
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


-- End Task - Populate ContactGroup
-- =====================================


-- ===================================================================
-- ===================================================================




-- =====================================
-- Begin Task - Populate ContactAddress



-- End Task - Populate ContactAddress
-- =====================================


-- =====================================
-- Begin Task - Populate ContactAffiliation



-- End Task - Populate ContactAffiliation
-- =====================================


--Testing:
--UPDATE #ContactMasterXwalk
--SET MEM_SRCKEY = NULL
--WHERE MASTER_MEM_ID = 'M1047250'

--Select * From #ContactMasterXwalk Where MASTER_MEM_ID = 'M1661950'

--Select * From #ContactMasterXwalk Where MEM_SRCKEY IS NULL

--Select *
--From dbo.STAGE_MEMBER_ELIGIBILITY
--Where 
--	MASTER_MEM_ID = 'M1661950'
--	MEM_SRCKEY IN (5530351,1047250,2379000,2379050,9636602)

--Select Distinct BUS_LINE
--From dbo.STAGE_GROUP_SUBGRP_DIM

--Select *
--From dbo.STAGE_MEMBER_DIM
--Where UPPER(LAST_NAME) = 'PILSWORTH'

--Select * From dbo.ContactMaster
--Select * From dbo.Contact
--Select * From dbo.ContactMember


-- =====================================
-- Begin Task - Populate Default Preferences

-- Added 8/6/2012 JEP per Steven and CCS1505
-- Commentd out 10/25/2012 JEP per Steven and CCS1740

-- =============================================
-- Steve Thompson 2012-08-03
-- Seed contact message type preference.  This should be run daily with
-- Contact Db refresh from HPXR.
--
-- set message type preference so all non-ps employees and inactive members
-- are configured such as:
--		receive paper EOB = true
--		receive Email EOB = false
-- =============================================

--INSERT INTO ContactMessageTypePreference (ContactKey, MessageTypeCode, ReceiveEmail, ReceivePaper, PreferredLanguageCode, ModifyDate)
--SELECT 
--	ContactKey,'EOB',0,1,NULL,GETDATE()
--FROM
--	CustomerContact.dbo.Contact
--WHERE
--	ContactKey in
--	(
--		-- get all contacts that are not a PS employee or inactive
--		SELECT distinct ContactKey
--		FROM
--		(
--			SELECT ContactKey from CustomerContact.dbo.Contact where
--			SourceSystemID NOT IN
--			(
--				-- PS employees
--				select MEM_DERIVED_ID from HPXR.dbo.MEMBER_DIM
--				where GRP_SRCKEY=5498 and RELAT_CD='M' 
--			)
--			UNION ALL
--			-- inactive
--			SELECT ContactKey from CustomerContact.dbo.Contact WHERE ContactStatus='Inactive'
--		) as t1	
--	)
--	-- unless they already have a ContactMessageType preference for EOBs
--	AND ContactKey not in
--	(
--		SELECT
--			ContactKey
--		FROM
--			ContactMessageTypePreference
--		WHERE
--			MessageTypeCode='EOB'
--	)

-- End Task - Populate Default Preferences
-- =====================================

-- Temporary Table Cleanup:
-- ========================
--IF OBJECT_ID('tempdb.dbo.#A') IS NOT NULL DROP TABLE #A
IF OBJECT_ID('tempdb.dbo.#CodeManagement') IS NOT NULL DROP TABLE #CodeManagement
IF OBJECT_ID('tempdb.dbo.#ContactMasterXwalk') IS NOT NULL DROP TABLE #ContactMasterXwalk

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

SET NOCOUNT OFF

END

GO

IF OBJECT_ID('dbo.usp_PopulateContactData') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.usp_PopulateContactData >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.usp_PopulateContactData >>>'
GO