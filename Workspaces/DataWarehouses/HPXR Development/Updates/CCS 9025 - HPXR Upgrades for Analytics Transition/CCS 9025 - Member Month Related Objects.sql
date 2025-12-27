use HPXR



--ALTER TABLE MEMBER_DIM
--	ADD SIMPLE_RELAT_CD varchar(1)
--		,SIMPLE_RELAT_DESC varchar(1)
--GO
--ALTER TABLE MEMBER_DIM
--	ADD MEM_AGE	int
--GO


Truncate table [dbo].[MEMBER_ADDRESS]
Truncate table HPXR.dbo.MEMBER_MONTH_FACT
Truncate table HPXR.dbo.ELIGIBILITY_FACT
Truncate table HPXR_STAGE.stage.CDC_MEPE_EXT
Truncate table HPXR_STAGE.stage.CDC_MEPE_EXT_EF
Truncate table HPXR_STAGE.stage.MEMBER_MONTH_FACT_PRELOAD
GO

ALTER TABLE [dbo].[MEMBER_ADDRESS]
 ADD 
	[GEO_MATCH_STS_CD] varchar(8) not null
	,GEO_MATCH_LEVEL varchar(15) not null
	,GEO_MATCH_SCORE decimal(5,1) null
	,LATITUDE float null
	,LONGITUDE float null
	,MEMBER_ADDRESS_KEY bigint not null
GO

CREATE UNIQUE NONCLUSTERED  INDEX MEMBER_ADDRESS_AK on MEMBER_ADDRESS(MEMBER_ADDRESS_KEY)
GO 


ALTER TABLE [dbo].[MEMBER_ADDRESS]
 ADD 
	ADDRESS_GEO_HASH binary(64)
	,DELETED char(1)
GO

ALTER TABLE [dbo].[MEMBER_ADDRESS] DROP CONSTRAINT IF EXISTS [MEMBER_ADDRESS_PK] WITH ( ONLINE = OFF )
GO

SET ANSI_PADDING ON
GO

ALTER TABLE [dbo].[MEMBER_ADDRESS] ADD  CONSTRAINT [MEMBER_ADDRESS_PK] PRIMARY KEY CLUSTERED 
(
	[MEMBER_ADDRESS_KEY] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 80) ON [PRIMARY]
GO


DROP INDEX IF EXISTS dbo.[MEMBER_ADDRESS].[MEMBER_ADDRESS_AK] 
GO

--ALTER TABLE [dbo].[MEMBER_ADDRESS] DROP CONSTRAINT [MEMBER_ADDRESS_AK]
--GO


SET ANSI_PADDING ON
GO

/****** Object:  Index [MEMBER_ADDRESS_PK]    Script Date: 10/22/2019 10:21:00 AM ******/
ALTER TABLE [dbo].[MEMBER_ADDRESS] ADD  CONSTRAINT [MEMBER_ADDRESS_AK] UNIQUE NONCLUSTERED
(
	[MEM_KEY] ASC,
	[ADDR_TYPE_CD] ASC,
	[EFF_DT] ASC,
	[TERM_DT] ASC,
	DELETED
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 80) ON [PRIMARY]
GO

/****** Object:  Table [stage].[AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea]    Script Date: 10/22/2019 11:07:52 AM ******/
DROP TABLE IF EXISTS HPXR_STAGE.[stage].[AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea]
GO

/****** Object:  Table [stage].[AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea]    Script Date: 10/22/2019 11:07:52 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE HPXR_STAGE.[stage].[AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea](
	[MEME_CK] [int] NULL,
	[SBSB_CK] [int] NULL,
	AddressAssginment varchar(40) not null,
	[SBAD_TYPE] [char](1) NULL,
	[CASS_AddressPlusSuite] [varchar](64) NULL,
	[CASS_Address2] [varchar](64) NULL,
	[CASS_City] [varchar](64) NULL,
	[CASS_State] [char](2) NULL,
	[CASS_CountyFIPS] [char](5) NULL,
	[CASS_CountyName] [varchar](25) NULL,
	[CASS_ZIP] [char](7) NULL,
	[CASS_Plus4] [char](4) NULL,
	[GeoLevel] [char](15) NULL,
	[Lat] [float] NULL,
	[Lon] [float] NULL,
	[MatchStatus] [char](8) NULL,
	[Score] [decimal](5, 1) NULL,
	[ValidFrom] [datetime] NULL,
	[ValidTo] [datetime] NULL,
	[PS_RatingArea] [nvarchar](100) NOT NULL,
	[PSE_RatingArea] [varchar](4) NULL,
	[CMS_RatingArea] [varchar](3) NULL,
	[ACA_RatingArea] [varchar](4) NULL,
	[UniqueAddressGeoRatingAreaId] [binary](64) NULL
) ON [PRIMARY]
GO

CREATE UNIQUE CLUSTERED INDEX AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea_PK on HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea(MEME_CK,AddressAssginment,SBAD_TYPE,ValidTo,ValidFrom)
CREATE UNIQUE NONCLUSTERED INDEX AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea_AK on HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea(UniqueAddressGeoRatingAreaId)



/****** Object:  Table [stage].[MEPE_BEN_COV_STAGE]    Script Date: 9/25/2019 12:57:51 PM ******/
DROP TABLE IF EXISTS HPXR_STAGE.[stage].[MEPE_BEN_COV_STAGE]
GO

/****** Object:  Table [stage].[MEPE_BEN_COV_STAGE]    Script Date: 9/25/2019 12:57:51 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE HPXR_STAGE.[stage].[MEPE_BEN_COV_STAGE](
	[MEME_CK] [int] NULL,
	[GRGR_ID] [varchar](8) NULL,
	[GRGR_CK] [int] NULL,
	[MEPE_EFF_DT] [datetime] NULL,
	[MEPE_TERM_DT] [datetime] NULL,
	[CSPD_CAT] [varchar](10) NULL,
	[CSCS_ID] [varchar](4) NULL,
	[CSPI_ID] [varchar](8) NULL,
	[PDPD_ID] [varchar](8) NULL,
	[MED_BEN_IND] [varchar](1) NULL,
	[RX_BEN_IND] [varchar](1) NULL,
	[RX_PART_B_ONLY_BEN_IND] [varchar](1) NULL,
	[VIS_BEN_IND] [varchar](1) NULL,
	[VIS_EXAM_ONLY_BEN_IND] [varchar](1) NULL,
	[PED_VIS_BEN_IND] [varchar](1) NULL,
	[DEN_BEN_IND] [varchar](1) NULL,
	[PED_DEN_BEN_IND] [varchar](1) NULL,
	[PREV_ONLY_DEN_BEN] [varchar](1) NULL,
	[ORTHOD_BEN_IND] [varchar](1) NULL,
	[ADTL_ACCID_BEN_IND] [varchar](1) NULL,
	[CHIRO_BEN_IND] [varchar](1) NULL,
	[ALT_CARE_BEN_IND] [varchar](1) NULL
) ON [PRIMARY]
GO


CREATE UNIQUE CLUSTERED INDEX MEPE_BEN_COV_STAGE_PK on HPXR_STAGE.stage.MEPE_BEN_COV_STAGE
(
	MEME_CK
	,GRGR_CK
	,CSPD_CAT
	,MEPE_EFF_DT
	,MEPE_TERM_DT
)
GO




ALTER TABLE HPXR_STAGE.stage.MEPE_EXT_FULL
	ADD [GRP_SIZE_CD] [varchar](2) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[DEN_ONLY_IND] [char](1) NULL



ALTER TABLE HPXR_STAGE.stage.CDC_MEPE_EXT
	ADD [GRP_SIZE_CD] [varchar](2) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[DEN_ONLY_IND] [char](1) NULL

ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_PRELOAD]
	ADD [GRP_SIZE_CD] [varchar](2) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[DEN_ONLY_IND] [char](1) NULL

ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_ORPHAN]
	ADD [GRP_SIZE_CD] [varchar](2) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[DEN_ONLY_IND] [char](1) NULL


ALTER TABLE HPXR_STAGE.stage.CDC_MEPE_EXT
	ADD [MED_BEN_IND] char(1) NULL
	,[RX_BEN_IND] char(1) NULL
	,[RX_PART_B_ONLY_BEN_IND] char(1) NULL
	,[VIS_BEN_IND] char(1) NULL
	,[VIS_EXAM_ONLY_BEN_IND] char(1) NULL
	,[PED_VIS_BEN_IND] char(1) NULL
	,[DEN_BEN_IND] char(1) NULL
	,[PED_DEN_BEN_IND] char(1) NULL
	,[PREV_ONLY_DEN_BEN] char(1) NULL
	,[ORTHOD_BEN_IND] char(1) NULL
	,[ADTL_ACCID_BEN_IND] char(1) NULL
	,[CHIRO_BEN_IND] char(1) NULL
	,[ALT_CARE_BEN_IND] char(1) NULL


ALTER TABLE HPXR_STAGE.stage.MEPE_EXT_FULL
	ADD [MED_BEN_IND] char(1) NULL
	,[RX_BEN_IND] char(1) NULL
	,[RX_PART_B_ONLY_BEN_IND] char(1) NULL
	,[VIS_BEN_IND] char(1) NULL
	,[VIS_EXAM_ONLY_BEN_IND] char(1) NULL
	,[PED_VIS_BEN_IND] char(1) NULL
	,[DEN_BEN_IND] char(1) NULL
	,[PED_DEN_BEN_IND] char(1) NULL
	,[PREV_ONLY_DEN_BEN] char(1) NULL
	,[ORTHOD_BEN_IND] char(1) NULL
	,[ADTL_ACCID_BEN_IND] char(1) NULL
	,[CHIRO_BEN_IND] char(1) NULL
	,[ALT_CARE_BEN_IND] char(1) NULL

ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_PRELOAD]
	ADD [MED_BEN_IND] char(1) NULL
	,[RX_BEN_IND] char(1) NULL
	,[RX_PART_B_ONLY_BEN_IND] char(1) NULL
	,[VIS_BEN_IND] char(1) NULL
	,[VIS_EXAM_ONLY_BEN_IND] char(1) NULL
	,[PED_VIS_BEN_IND] char(1) NULL
	,[DEN_BEN_IND] char(1) NULL
	,[PED_DEN_BEN_IND] char(1) NULL
	,[PREV_ONLY_DEN_BEN] char(1) NULL
	,[ORTHOD_BEN_IND] char(1) NULL
	,[ADTL_ACCID_BEN_IND] char(1) NULL
	,[CHIRO_BEN_IND] char(1) NULL
	,[ALT_CARE_BEN_IND] char(1) NULL

ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_ORPHAN]
	ADD [MED_BEN_IND] char(1) NULL
	,[RX_BEN_IND] char(1) NULL
	,[RX_PART_B_ONLY_BEN_IND] char(1) NULL
	,[VIS_BEN_IND] char(1) NULL
	,[VIS_EXAM_ONLY_BEN_IND] char(1) NULL
	,[PED_VIS_BEN_IND] char(1) NULL
	,[DEN_BEN_IND] char(1) NULL
	,[PED_DEN_BEN_IND] char(1) NULL
	,[PREV_ONLY_DEN_BEN] char(1) NULL
	,[ORTHOD_BEN_IND] char(1) NULL
	,[ADTL_ACCID_BEN_IND] char(1) NULL
	,[CHIRO_BEN_IND] char(1) NULL
	,[ALT_CARE_BEN_IND] char(1) NULL

ALTER TABLE HPXR_STAGE.stage.CDC_MEPE_EXT
	ADD	
	--[SBAD_TYPE] [char](1) NULL,
	--[PHYSICAL_ADDRESS1] [varchar](64) NULL,
	--[PHYSICAL_ADDRESS2] [varchar](64) NULL,
	--[PHYSICAL_CITY] [varchar](64) NULL,
	--[PHYSICAL_STATE] [char](2) NULL,
	--[PHYSICAL_COUNTY_FIPS] [char](5) NULL,
	--[PHYSICAL_COUNTY_NAME] [varchar](25) NULL,
	--[PHYSICAL_ZIP5] [char](7) NULL,
	--[PHYSICAL_PLUS4] [char](4) NULL,
	--[PHYSICAL_ADDY_EFF_DT] [datetime] NULL,
	--[PHYSICAL_ADDY_TERM_DT] [datetime] NULL,
	--GEO_MATCH_LEVEL [char](15) NULL,
	--LATITUDE [float] NULL,
	--LONGITUDE [float] NULL,
	--GEO_MATCH_STATUS [char](8) NULL,
	--[GEO_MATCH_SCORE][decimal](5, 1) NULL
	[UniqueAddressGeoRatingAreaId] binary(64)

ALTER TABLE HPXR_STAGE.stage.MEPE_EXT_FULL
	ADD	
	--[SBAD_TYPE] [char](1) NULL,
	--[PHYSICAL_ADDRESS1] [varchar](64) NULL,
	--[PHYSICAL_ADDRESS2] [varchar](64) NULL,
	--[PHYSICAL_CITY] [varchar](64) NULL,
	--[PHYSICAL_STATE] [char](2) NULL,
	--[PHYSICAL_COUNTY_FIPS] [char](5) NULL,
	--[PHYSICAL_COUNTY_NAME] [varchar](25) NULL,
	--[PHYSICAL_ZIP5] [char](7) NULL,
	--[PHYSICAL_PLUS4] [char](4) NULL,
	--[PHYSICAL_ADDY_EFF_DT] [datetime] NULL,
	--[PHYSICAL_ADDY_TERM_DT] [datetime] NULL,
	--GEO_MATCH_LEVEL [char](15) NULL,
	--LATITUDE [float] NULL,
	--LONGITUDE [float] NULL,
	--GEO_MATCH_STATUS [char](8) NULL,
	--[GEO_MATCH_SCORE][decimal](5, 1) NULL
	[UniqueAddressGeoRatingAreaId] binary(64)

ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_PRELOAD]
	ADD
		[UniqueAddressGeoRatingAreaId] binary(64)

		
ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_ORPHAN]
	ADD
		[UniqueAddressGeoRatingAreaId] binary(64)


ALTER TABLE HPXR_STAGE.stage.CDC_MEPE_EXT
	ADD	
	ActuarialRisk decimal(6,3)
	,ProspectiveRisk decimal(6,3)
	,DemographicRisk decimal(6,3)

ALTER TABLE HPXR_STAGE.stage.MEPE_EXT_FULL
	ADD	
	ActuarialRisk decimal(6,3)
	,ProspectiveRisk decimal(6,3)
	,DemographicRisk decimal(6,3)


ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_PRELOAD]
ADD	
	ActuarialRisk decimal(6,3)
	,ProspectiveRisk decimal(6,3)
	,DemographicRisk decimal(6,3)


ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_ORPHAN]
ADD	
	ActuarialRisk decimal(6,3)
	,ProspectiveRisk decimal(6,3)
	,DemographicRisk decimal(6,3)


ALTER TABLE HPXR_STAGE.stage.CDC_MEPE_EXT
	ADD	
	SMOKER_IND char(1)


ALTER TABLE HPXR_STAGE.stage.MEPE_EXT_FULL
	ADD	
	SMOKER_IND char(1)
	


ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_PRELOAD]
ADD	
	SMOKER_IND char(1)


ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_ORPHAN]
ADD	
	SMOKER_IND char(1)

ALTER TABLE HPXR_STAGE.stage.CDC_MEPE_EXT
	ADD	
	CMS_Rating_Area varchar(4)


ALTER TABLE HPXR_STAGE.stage.MEPE_EXT_FULL
	ADD	
	CMS_Rating_Area varchar(4)
	


ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_PRELOAD]
ADD	
	CMS_Rating_Area varchar(4)

ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_ORPHAN]
ADD	
	CMS_Rating_Area varchar(4)


/***********************************************************************************/

ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT
ADD
	GROUP_HIST_KEY bigint
	,BEN_COV_KEY bigint
	,MEMBER_ADDRESS_KEY bigint
	,RATE_AREA_KEY bigint
	,ACTUARIAL_RISK_SCORE decimal(6,3)
	,PROSPECTIVE_RISK_SCORE decimal(6,3)
	,DEMO_RISK_SCORE decimal(6,3)
	,MEMBER_MONTH_KEY bigint
GO

ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT WITH NOCHECK ADD CONSTRAINT FK_MEMBER_MONTH_FACT_GROUP_HIST_KEY
    FOREIGN KEY (GROUP_HIST_KEY)
    REFERENCES GROUP_HIST_DIM(GROUP_HIST_KEY)
go

ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT CHECK CONSTRAINT FK_MEMBER_MONTH_FACT_GROUP_HIST_KEY
GO


ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT WITH NOCHECK ADD CONSTRAINT FK_MEMBER_MONTH_FACT_BEN_COV_KEY
    FOREIGN KEY (BEN_COV_KEY)
    REFERENCES BEN_COV_DIM(BEN_COV_KEY)
go

ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT CHECK CONSTRAINT FK_MEMBER_MONTH_FACT_BEN_COV_KEY
GO


ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT WITH NOCHECK ADD CONSTRAINT FK_MEMBER_MONTH_FACT_MEMBER_ADDRESS_KEY
    FOREIGN KEY (MEMBER_ADDRESS_KEY)
    REFERENCES MEMBER_ADDRESS(MEMBER_ADDRESS_KEY)
go

ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT CHECK CONSTRAINT FK_MEMBER_MONTH_FACT_MEMBER_ADDRESS_KEY
GO



ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT WITH NOCHECK ADD CONSTRAINT FK_MEMBER_MONTH_FACT_RATE_AREA_KEY
    FOREIGN KEY (RATE_AREA_KEY)
    REFERENCES RATE_AREA_DIM(RATE_AREA_KEY)
go

ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT CHECK CONSTRAINT FK_MEMBER_MONTH_FACT_RATE_AREA_KEY
GO

ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT WITH NOCHECK ADD CONSTRAINT FK_MEMBER_MONTH_FACT_MEMBER_MONTH_KEY
    FOREIGN KEY (MEMBER_MONTH_KEY)
    REFERENCES MEMBER_MONTH_DIM(MEMBER_MONTH_KEY)
go

ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT CHECK CONSTRAINT FK_MEMBER_MONTH_FACT_MEMBER_MONTH_KEY
GO


DROP VIEW IF EXISTS dw.vwDimMember
GO
CREATE VIEW dw.vwDimMember AS

	SELECT 
		 MEM_KEY                 	 AS DimMemberKey
		,MEM_SRCKEY              	 AS MemberSourceKey
		,MEM_DERIVED_ID          	 AS MemberID
		,MEM_RECORD_NUM          	 AS MemberRecordNumber
		,SEX_CD                  	 AS SexCode
		,SSN                     	 AS SSN
		,BIRTH_DT                	 AS BirthDate
		,DEATH_DT                	 AS DeathDate
		,CASE_ID                 	 AS CaseID
		,RELAT_CD                	 AS RelationshipCode
		,RELAT_DESC              	 AS RelationshipDescription
		,COMP_RELAT_CD           	 AS ComprehensiveRelationshipCode
		,COMP_RELAT_DESC         	 AS ComprehensiveRelationshipDescription
		,SUFFIX                  	 AS MemberSuffix
		,SUB_SRCKEY              	 AS SubscriberSourceKey
		,SUB_ID                  	 AS SubscriberID
		,TITLE                   	 AS Title
		,FIRST_NAME              	 AS FirstName
		,LAST_FIRST_NAME         	 AS LastFirstName
		,LAST_NAME               	 AS LastName
		,MID_INIT                	 AS MiddleInitial
		,FULL_NAME               	 AS FullName
		,ADDR_LN_1               	 AS PhysicalAddressLine1
		,ADDR_LN_2               	 AS PhysicalAddressLine2
		,ADDR_LN_3               	 AS PhysicalAddressLine3
		,CITY_NAME               	 AS PhysicalCityName
		,STATE_CD                	 AS PhysicalStateCode
		,STATE_NAME              	 AS PhysicalStateName
		,POSTL_CD                	 AS PhysicalPostalCode
		,CNTY_CD                 	 AS PhysicalCountyCode
		,CNTY_NAME               	 AS PhysicalCountyName
		,LANG_CD                 	 AS LanguageCode
		,LANG_DESC               	 AS LanguageDescription
		,STUD_IND                	 AS StudentFlag
		,LST_STUD_VRFN_DT        	 AS LastStudentVerificationDate
		,SUB_HIRE_DT             	 AS SubscriberHireDate
		,SUB_ORIG_EFF_DT         	 AS SubscriberOriginalEffectiveDate
		,SUB_APPL_RCVD_DT        	 AS SubscriberApplicationReceivedDate
		,MEM_ADDED_DT            	 AS MemberAddedDate
		,EMP_IND                 	 AS EmployeeFlag
		,BILLENT_KEY             	 AS DimBillingEntityKey
		,MEDICAID_NUM            	 AS MedicaidNumber
		,MEDICARE_ELIG_IND       	 AS HasMedicareEligibility
		,CASE_MGT_IND            	 AS InCaseMangementFlag
		--,STS_CD                  	 AS StatusCode	--Jrh, Pretty sure these are not up to date
		--,STS_DESC                	 AS StatusDESC	--Jrh, Pretty sure these are not up to date
		,FAMILY_LINK_ID          	 AS FamilyLinkID
		,WORK_PHONE              	 AS WorkPhoneNumber
		,WORK_PHONE_EXT          	 AS WorkPhoneExtension
		,HANDICAP_CD             	 AS HandicapCode
		,HANDICAP_DESC           	 AS HandicapDescription
		,HANDICAP_EFF_DT         	 AS HandicapEffectiveDate
		,HANDICAP_TERM_DT        	 AS HandicapTermDate
		,HANDICAP_ORIG_CD        	 AS HandicapOriginalCode
		,HANDICAP_ORIG_DESC      	 AS HandicapOriginalDescription
		,HANDICAP_ORIG_EFF_DT    	 AS HandicapOriginalEffectiveDate
		,HANDICAP_ORIG_TERM_DT   	 AS HandicapOriginalTermDate
		,ORIG_EFF_DT             	 AS OriginalEffectiveDate
		,PREXIST_EFF_DT          	 AS PreexistingEffectiveDate
		,PREXIST_TERM_DT         	 AS PreexistingTermDate
		,PREV_PREXIST_EFF_DT     	 AS PreviousPreexistingEffectiveDate
		,PREV_PREXIST_TERM_DT    	 AS PreviousPreexistingTermDate
		,STU_TYPE_CD             	 AS StudentTypeCode
		,STU_TYPE_DESC           	 AS StuentTypeDescription
		--,SUB_VIP_CD              	 AS SubscriberVIP_Code	--jrh pretty much no data populated... not adding to the view
		--,SUB_VIP_DESC            	 AS SubscriberVIP_DESC	--jrh pretty much no data populated... not adding to the view
		,[USER_ID]                 	 AS ModifiedByUserID
		,LST_ADDR_UPDATE_DT      	 AS LastAddressUpdateDate
		,LST_MEM_UPDATE_DT       	 AS LastMemberUpdateDate
		--,DPNDT_COVG_CD           	 AS DependentCoverageCode	--jrh, not populated for any active members, removing
		--,DPNDT_COVG_DESC         	 AS DependentCoverageDESC	--jrh, not populated for any active members, removing
		,ID_CARD_REQUEST_DT      	 AS ID_CardRequestedDate
		--,ORIG_MEM_ID             	 AS OriginalMemberID	--jrh, rarely populated (3 active members), removing... can always add in later if need be
		,MARITAL_STS_CD          	 AS MaritalStatusCode
		,MARITAL_STS_DESC        	 AS MaritalStatusDescription
		--,MEM_APP_IMAGE           	 AS MemberApplicationImage	--jrh, not populated, removing
		,MEM_RESTRICTED_IND      	 AS RestrictedMemberFlag
		,APPLICANT_TYPE_CD       	 AS ApplicantTypeCode
		,APPLICANT_TYPE_DESC     	 AS ApplicantTypeDescription
		,EMAIL                   	 AS EmailAddress
		,PRIVACY_IND             	 AS PrivacyIndicator
		,PHONE                   	 AS PhoneNumber
		,PHONE_EXT               	 AS PhoneExtension
		,GRP_SRCKEY              	 AS GroupSourceKey
		,GRP_ID                  	 AS GroupID
		,MAIL_ADDR_LN_1          	 AS MailingAddressLine1
		,MAIL_ADDR_LN_2          	 AS MailingAddressLine2
		,MAIL_ADDR_LN_3          	 AS MailingAddressLine3
		,MAIL_CITY_NAME          	 AS MailingCityName
		,MAIL_STATE_CD           	 AS MailingStateCode
		,MAIL_STATE_NAME         	 AS MailingStateName
		,MAIL_POSTL_CD           	 AS MailingPostalCode
		,MAIL_CNTY_CD            	 AS MailingCountyCode
		,MAIL_CNTY_NAME          	 AS MailingCountyName
		,HIC_NUM                 	 AS HIC_Number
		,ORIG_HIC_NUM            	 AS OriginalHIC_Nubmer
		,MASTER_MEM_ID           	 AS MasterMemberID
		,RACE_FACETS_CD          	 AS RaceFacetsCode
		,RACE_FACETS_DESC        	 AS RaceFacetsDescription
		,RACE_CMS_CD             	 AS RaceCMS_Code
		,RACE_CMS_DESC           	 AS RaceCMS_Description
		,RACE_NCQA_CD            	 AS RaceNCQA_Code
		,RACE_NCQA_DESC          	 AS RaceNCQA_Description
		,RACE_OR_MCAID_CD        	 AS RaceOregonMedicaidCode
		,RACE_OR_MCAID_DESC      	 AS RaceOregonMedicaidDescription
		,RACE_EDI_CD             	 AS RaceEDI_Code
		,RACE_EDI_DESC           	 AS RaceEDI_Description
		--,PREG_DUE_DT             	 AS PregnancyDueDate
		,MEDICARE_NUM            	 AS MedicareNumber
		,MBI_HICN_IND            	 AS MBI_HICN_Indicator
		,REGIONAL_CARE_TEAM                     	 AS RegionalCareTeam
		,PERSNX_LS_CLSTR_CD      	 AS PersonicxClusterCode
		,PERSNX_LS_CLSTR_DESC    	 AS PersonicxClusterDescription
		,PERSNX_LS_GRP_CD        	 AS PersonicxGroupCode
		,PERSNX_LS_GRP_DESC      	 AS PersonicxGroupDescription
		,PERSNX_LS_INSUR_GRP_CD  	 AS PersonicsInsuranceGroupCode
		,PERSNX_LS_INSUR_GRP_DESC	 AS PersonicsInsuranceGroupDescription
		,GEO_MATCH_STS_CD        	 AS PhysicalGeoMatchStatusCode
		,LATT                    	 AS PhysicalLatitude
		,LONG                    	 AS PhysicalLongitude
		,MAIL_GEO_MATCH_STS_CD   	 AS MailingGeoMatchStatusCode
		,MAIL_LATT               	 AS MailingLatitude
		,MAIL_LONG               	 AS MailingLongitude
		,INS_AUDIT_KEY           	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY           	 AS UpdateDimAuditKey
		,SIMPLE_RELAT_CD			AS SimpleRelationshipCode
		,SIMPLE_RELAT_DESC			AS SimpleRelationshipDescription
		,MEM_AGE					AS MemberAge
	-- this needs to point to the view rather than the table in order to preserve 
	-- the security model built into the MEMBER_DIM view that masks PHI
	FROM dbo.vwMEMBER_DIM

GO



/****** Object:  Table [dbo].[MEMBER_MONTH_DIM]    Script Date: 11/13/2019 8:55:13 AM ******/
DROP TABLE IF EXISTS [dbo].[MEMBER_MONTH_DIM]
GO

/****** Object:  Table [dbo].[MEMBER_MONTH_DIM]    Script Date: 11/13/2019 8:55:13 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MEMBER_MONTH_DIM](
	MEMBER_MONTH_KEY [bigint] NOT NULL,
	SMOKER_IND char(1) not null,
	
 CONSTRAINT [PK_MEMBER_MONTH_DIM] PRIMARY KEY CLUSTERED 
(
	MEMBER_MONTH_KEY ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


DROP VIEW IF EXISTS dw.vwDimMemberMonth
GO
CREATE VIEW dw.vwDimMemberMonth AS
select
	MEMBER_MONTH_KEY as DimMemberMonthKey
	,SMOKER_IND  as SmokerFlag 
from dbo.[MEMBER_MONTH_DIM]
GO


create clustered index IX01_MEPE_EXT_EF_FULL on HPXR_STAGE.[stage].[MEPE_EXT_EF_FULL](MEME_CK,SBSB_CK,GRGR_CK,CSPD_CAT,New_EFF_DT,New_TERM_DT,MEPE_ELIG_IND)
GO

create clustered index IX01_MEPE_EXT_FULL on HPXR_STAGE.[stage].[MEPE_EXT_FULL](MEME_CK,SBSB_CK,GRGR_CK,CSPD_CAT,New_EFF_DT,New_TERM_DT,MEPE_ELIG_IND)
GO

create clustered index IX01_CDC_MEPE_EXT on HPXR_STAGE.[stage].CDC_MEPE_EXT(ACTION,MEME_CK,SBSB_CK,GRGR_CK,CSPD_CAT,New_EFF_DT,New_TERM_DT,MEPE_ELIG_IND)
GO

create clustered index IX01_CDC_MEPE_EXT_EF on HPXR_STAGE.[stage].CDC_MEPE_EXT_EF(ACTION,MEME_CK,SBSB_CK,GRGR_CK,CSPD_CAT,New_EFF_DT,New_TERM_DT,MEPE_ELIG_IND)
GO


ALTER TABLE HPXR_STAGE.stage.MEPE_EXT_FULL
	ADD RETRO_PREM_IND char(1) null
GO

ALTER TABLE HPXR_STAGE.stage.CDC_MEPE_EXT
	ADD RETRO_PREM_IND char(1) null
GO

ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_PRELOAD]
	ADD RETRO_PREM_IND char(1) null
GO

ALTER TABLE HPXR_STAGE.stage.[MEMBER_MONTH_FACT_ORPHAN]
	ADD RETRO_PREM_IND char(1) null
GO

ALTER TABLE HPXR_STAGE.stage.CDC_MEPE_EXT_EF
	ADD  NWST_PFX varchar(4) NULL
GO

ALTER TABLE HPXR_STAGE.stage.MEPE_EXT_EF_FULL
	ADD  NWST_PFX varchar(4) NULL
GO

ALTER TABLE HPXR_STAGE.stage.CDC_MEPE_EXT_EF
	ADD  GPAI_ID varchar(8) NULL
GO

ALTER TABLE HPXR_STAGE.stage.MEPE_EXT_EF_FULL
	ADD  GPAI_ID varchar(8) NULL
GO


DROP TABLE HPXR_STAGE.[stage].[AA_CMC_SBAD_ADDR_HISTORICAL_CDC]
GO

/****** Object:  Table [stage].[AA_CMC_SBAD_ADDR_HISTORICAL_CDC]    Script Date: 5/18/2020 11:37:32 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE HPXR_STAGE.[stage].[AA_CMC_SBAD_ADDR_HISTORICAL_CDC](
	[AA_CMC_SBAD_ADDR_HISTORICAL_CDC_SysID] [varchar](900) NOT NULL,
	[SBSB_CK] [int] NULL,
	[SBAD_TYPE] [char](1) NULL,
	[GRGR_CK] [int] NULL,
	[SBAD_ADDR1] [char](40) NULL,
	[SBAD_ADDR2] [char](40) NULL,
	[SBAD_ADDR3] [char](40) NULL,
	[SBAD_CITY] [char](256) NULL,
	[SBAD_STATE] [char](256) NULL,
	[SBAD_ZIP] [char](11) NULL,
	[SBAD_COUNTY] [char](20) NULL,
	[SBAD_CTRY_CD] [char](4) NULL,
	[SBAD_PHONE] [char](20) NULL,
	[SBAD_PHONE_EXT] [char](4) NULL,
	[SBAD_FAX] [char](20) NULL,
	[SBAD_FAX_EXT] [char](4) NULL,
	[SBAD_EMAIL] [char](40) NULL,
	[SBAD_CITY_XLOW] [char](8) NULL,
	[SBAD_LOCK_TOKEN] [smallint] NULL,
	[ATXR_SOURCE_ID] [datetime] NULL,
	[SBAD_EFF_DT] [datetime] NULL,
	[SBAD_TERM_DT] [datetime] NULL,
	[LAST_UPDATE_DTM] [varchar](18) NULL,
	[ADDR1_3] [varchar](256) NULL,
	[CASS_Address] [varchar](64) NULL,
	[CASS_Address2] [varchar](64) NULL,
	[CASS_AddressPlusSuite] [varchar](64) NULL,
	[CASS_AddressRange] [char](20) NULL,
	[CASS_AddressTypeCode] [char](1) NULL,
	[CASS_AddressTypeString] [varchar](29) NULL,
	[CASS_CarrierRoute] [char](4) NULL,
	[CASS_City] [varchar](64) NULL,
	[CASS_CityAbbreviation] [varchar](13) NULL,
	[CASS_CMRA] [char](1) NULL,
	[CASS_CongressionalDistrict] [char](2) NULL,
	[CASS_CountyFIPS] [char](5) NULL,
	[CASS_CountyName] [varchar](25) NULL,
	[CASS_DeliveryPointCheckDigit] [char](1) NULL,
	[CASS_DeliveryPointCode] [char](2) NULL,
	[CASS_ErrorCode] [char](1) NULL,
	[CASS_ErrorString] [varchar](32) NULL,
	[CASS_EWSFlag] [char](1) NULL,
	[CASS_LACS] [char](1) NULL,
	[CASS_LastLine] [varchar](80) NULL,
	[CASS_MSA] [char](4) NULL,
	[CASS_Plus4] [char](4) NULL,
	[CASS_PMSA] [char](4) NULL,
	[CASS_PostDirection] [char](2) NULL,
	[CASS_PreDirection] [char](2) NULL,
	[CASS_PrivateMailbox] [varchar](14) NULL,
	[CASS_PrivateMailboxName] [char](3) NULL,
	[CASS_PrivateMailboxNumber] [char](10) NULL,
	[CASS_State] [char](2) NULL,
	[CASS_StatusCode] [char](1) NULL,
	[CASS_StreetName] [char](40) NULL,
	[CASS_Suffix] [char](10) NULL,
	[CASS_Suite] [char](20) NULL,
	[CASS_SuiteName] [char](10) NULL,
	[CASS_SuiteRange] [char](10) NULL,
	[CASS_SuiteStatus] [char](1) NULL,
	[CASS_TimeZone] [varchar](20) NULL,
	[CASS_TimeZoneCode] [char](2) NULL,
	[CASS_Urbanization] [varchar](28) NULL,
	[CASS_ZIP] [char](7) NULL,
	[CASS_ZIPType] [char](1) NULL,
	[CASS_PostalCode] [char](7) NULL,
	[CASS_Province] [char](2) NULL,
	[CASS_Results] [varchar](64) NULL,
	[MatchStatus] [char](8) NULL,
	[Score] [decimal](5, 1) NULL,
	[SpatialObj] [geography] NULL,
	[Lat] [float] NULL,
	[Lon] [float] NULL,
	[GeoLevel] [char](15) NULL,
	[CensusId] [varchar](16) NULL,
	[Z9_Census_BLOCK] [char](4) NULL,
	[Z9_Census_ID] [char](15) NULL,
	[Z9_Census_TRACT] [char](6) NULL,
	[Z9_County_FIPS] [char](3) NULL,
	[Z9_Latitude] [float] NULL,
	[Z9_Longitude] [float] NULL,
	[Z9_Match_Code] [char](64) NULL,
	[Z9_Record_Type] [char](1) NULL,
	[Z9_State_FIPS] [char](2) NULL,
 CONSTRAINT [PK_AA_CMC_SBAD_ADDR_HISTORICAL_CDC] PRIMARY KEY CLUSTERED 
(
	[AA_CMC_SBAD_ADDR_HISTORICAL_CDC_SysID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


