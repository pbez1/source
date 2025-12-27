/*
 * ER/Studio Data Architect 9.0 SQL Code Generation
 * Company :      PS
 * Project :      CustomerContact.DM1
 * Author :       PS
 *
 * Date Created : Wednesday, April 04, 2012 08:12:07
 * Target DBMS : Microsoft SQL Server 2008
 */

IF OBJECT_ID('dbo.FK_Contact_ContactMasterKey') IS NOT NULL
ALTER TABLE Contact
DROP CONSTRAINT FK_Contact_ContactMasterKey
go

IF OBJECT_ID('dbo.FK_Contact_ContactTypeKey') IS NOT NULL
ALTER TABLE Contact
DROP CONSTRAINT FK_Contact_ContactTypeKey
go

IF OBJECT_ID('dbo.FK_Contact_SourceSystemTypeKey') IS NOT NULL
ALTER TABLE Contact
DROP CONSTRAINT FK_Contact_SourceSystemTypeKey
go

IF OBJECT_ID('FK_ContactAddress_AddressTypeKey') IS NOT NULL
ALTER TABLE ContactAddress
DROP CONSTRAINT FK_ContactAddress_AddressTypeKey
go

IF OBJECT_ID('FK_ContactAddress_ContactKey') IS NOT NULL
ALTER TABLE ContactAddress
DROP CONSTRAINT FK_ContactAddress_ContactKey
go

IF OBJECT_ID('FK_ContactAffiliation_AffiliationTypeKey') IS NOT NULL
ALTER TABLE ContactAffiliation
DROP CONSTRAINT FK_ContactAffiliation_AffiliationTypeKey
go

IF OBJECT_ID('FK_ContactAffiliation_ContactKey') IS NOT NULL
ALTER TABLE ContactAffiliation
DROP CONSTRAINT FK_ContactAffiliation_ContactKey
go

IF OBJECT_ID('dbo.FK_ContactMaster_ContactMasterPreference_ContactMasterKey') IS NOT NULL
ALTER TABLE ContactMasterPreference
DROP CONSTRAINT FK_ContactMaster_ContactMasterPreference_ContactMasterKey
go

IF OBJECT_ID('dbo.FK_ContactMasterPreference_PreferenceTypeKey') IS NOT NULL
ALTER TABLE ContactMasterPreference
DROP CONSTRAINT FK_ContactMasterPreference_PreferenceTypeKey
go

IF OBJECT_ID('FK_ContactMember_ContactKey') IS NOT NULL
ALTER TABLE ContactMember
DROP CONSTRAINT FK_ContactMember_ContactKey
go

IF OBJECT_ID('dbo.FK_ContactMessageTypeCategoryPreference_ContactKey') IS NOT NULL
ALTER TABLE ContactMessageTypeCategoryPreference
DROP CONSTRAINT FK_ContactMessageTypeCategoryPreference_ContactKey
go

IF OBJECT_ID('dbo.FK_ContactMessageTypePreference_ContactKey') IS NOT NULL
ALTER TABLE ContactMessageTypePreference
DROP CONSTRAINT FK_ContactMessageTypePreference_ContactKey
go

IF OBJECT_ID('dbo.FK_Contact_ContactPreference_ContactKey') IS NOT NULL
ALTER TABLE ContactPreference
DROP CONSTRAINT FK_Contact_ContactPreference_ContactKey
go

IF OBJECT_ID('dbo.FK_ContactPreference_PreferenceTypeKey') IS NOT NULL
ALTER TABLE ContactPreference
DROP CONSTRAINT FK_ContactPreference_PreferenceTypeKey
go

IF OBJECT_ID('FK_PreferenceType_PreferenceCategoryKey') IS NOT NULL
ALTER TABLE PreferenceType
DROP CONSTRAINT FK_PreferenceType_PreferenceCategoryKey
go

IF OBJECT_ID('vw_ContactEobPaperPreference') IS NOT NULL
BEGIN
    DROP VIEW vw_ContactEobPaperPreference
    PRINT '<<< DROPPED VIEW vw_ContactEobPaperPreference >>>'
END
go
IF OBJECT_ID('STAGE_PROVIDER_DIM') IS NOT NULL
BEGIN
    DROP TABLE STAGE_PROVIDER_DIM
    PRINT '<<< DROPPED TABLE STAGE_PROVIDER_DIM >>>'
END
go
IF OBJECT_ID('STAGE_PROVIDER_ADDRESS') IS NOT NULL
BEGIN
    DROP TABLE STAGE_PROVIDER_ADDRESS
    PRINT '<<< DROPPED TABLE STAGE_PROVIDER_ADDRESS >>>'
END
go
IF OBJECT_ID('STAGE_MEMBER_ELIGIBILITY') IS NOT NULL
BEGIN
    DROP TABLE STAGE_MEMBER_ELIGIBILITY
    PRINT '<<< DROPPED TABLE STAGE_MEMBER_ELIGIBILITY >>>'
END
go
IF OBJECT_ID('STAGE_MEMBER_DIM') IS NOT NULL
BEGIN
    DROP TABLE STAGE_MEMBER_DIM
    PRINT '<<< DROPPED TABLE STAGE_MEMBER_DIM >>>'
END
go
IF OBJECT_ID('STAGE_MEMBER_CURRENT_PRODUCT') IS NOT NULL
BEGIN
    DROP TABLE STAGE_MEMBER_CURRENT_PRODUCT
    PRINT '<<< DROPPED TABLE STAGE_MEMBER_CURRENT_PRODUCT >>>'
END
go
IF OBJECT_ID('STAGE_MEMBER_COB') IS NOT NULL
BEGIN
    DROP TABLE STAGE_MEMBER_COB
    PRINT '<<< DROPPED TABLE STAGE_MEMBER_COB >>>'
END
go
IF OBJECT_ID('STAGE_GROUP_SUBGRP_DIM') IS NOT NULL
BEGIN
    DROP TABLE STAGE_GROUP_SUBGRP_DIM
    PRINT '<<< DROPPED TABLE STAGE_GROUP_SUBGRP_DIM >>>'
END
go
IF OBJECT_ID('STAGE_CODE_MGT') IS NOT NULL
BEGIN
    DROP TABLE STAGE_CODE_MGT
    PRINT '<<< DROPPED TABLE STAGE_CODE_MGT >>>'
END
go
IF OBJECT_ID('ContactPreference') IS NOT NULL
BEGIN
    DROP TABLE ContactPreference
    PRINT '<<< DROPPED TABLE ContactPreference >>>'
END
go
IF OBJECT_ID('ContactMessageTypePreference') IS NOT NULL
BEGIN
    DROP TABLE ContactMessageTypePreference
    PRINT '<<< DROPPED TABLE ContactMessageTypePreference >>>'
END
go
IF OBJECT_ID('ContactMessageTypeCategoryPreference') IS NOT NULL
BEGIN
    DROP TABLE ContactMessageTypeCategoryPreference
    PRINT '<<< DROPPED TABLE ContactMessageTypeCategoryPreference >>>'
END
go
IF OBJECT_ID('ContactMember') IS NOT NULL
BEGIN
    DROP TABLE ContactMember
    PRINT '<<< DROPPED TABLE ContactMember >>>'
END
go
IF OBJECT_ID('ContactMasterPreference') IS NOT NULL
BEGIN
    DROP TABLE ContactMasterPreference
    PRINT '<<< DROPPED TABLE ContactMasterPreference >>>'
END
go
IF OBJECT_ID('PreferenceType') IS NOT NULL
BEGIN
    DROP TABLE PreferenceType
    PRINT '<<< DROPPED TABLE PreferenceType >>>'
END
go
IF OBJECT_ID('PreferenceTypeCategory') IS NOT NULL
BEGIN
    DROP TABLE PreferenceTypeCategory
    PRINT '<<< DROPPED TABLE PreferenceTypeCategory >>>'
END
go
IF OBJECT_ID('ContactAffiliation') IS NOT NULL
BEGIN
    DROP TABLE ContactAffiliation
    PRINT '<<< DROPPED TABLE ContactAffiliation >>>'
END
go
IF OBJECT_ID('ContactAddress') IS NOT NULL
BEGIN
    DROP TABLE ContactAddress
    PRINT '<<< DROPPED TABLE ContactAddress >>>'
END
go
IF OBJECT_ID('Contact') IS NOT NULL
BEGIN
    DROP TABLE Contact
    PRINT '<<< DROPPED TABLE Contact >>>'
END
go
IF OBJECT_ID('SourceSystemType') IS NOT NULL
BEGIN
    DROP TABLE SourceSystemType
    PRINT '<<< DROPPED TABLE SourceSystemType >>>'
END
go
IF OBJECT_ID('ContactType') IS NOT NULL
BEGIN
    DROP TABLE ContactType
    PRINT '<<< DROPPED TABLE ContactType >>>'
END
go
IF OBJECT_ID('ContactMaster') IS NOT NULL
BEGIN
    DROP TABLE ContactMaster
    PRINT '<<< DROPPED TABLE ContactMaster >>>'
END
go
IF OBJECT_ID('AffiliationType') IS NOT NULL
BEGIN
    DROP TABLE AffiliationType
    PRINT '<<< DROPPED TABLE AffiliationType >>>'
END
go
IF OBJECT_ID('AddressType') IS NOT NULL
BEGIN
    DROP TABLE AddressType
    PRINT '<<< DROPPED TABLE AddressType >>>'
END
go
/* 
 * TABLE: AddressType 
 */

CREATE TABLE AddressType(
    AddressTypeKey            int             IDENTITY(1,1),
    AddressTypeID             varchar(20)     NULL,
    AddressTypeDescription    varchar(100)    NULL,
    AddressTypeCategory       varchar(100)    NULL,
    ModifyDate                datetime        NULL,
    CONSTRAINT PK_AddressType PRIMARY KEY CLUSTERED (AddressTypeKey),
    CONSTRAINT AK_AddressType  UNIQUE (AddressTypeID)
)
go



IF OBJECT_ID('AddressType') IS NOT NULL
    PRINT '<<< CREATED TABLE AddressType >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE AddressType >>>'
go

/* 
 * TABLE: AffiliationType 
 */

CREATE TABLE AffiliationType(
    AffiliationTypeKey            int             IDENTITY(1,1),
    AffiliationTypeID             varchar(20)     NULL,
    AffiliationTypeDescription    varchar(100)    NULL,
    AffiliationTypeCategory       varchar(100)    NULL,
    ModifyDate                    datetime        NULL,
    CONSTRAINT PK_AffiliationType PRIMARY KEY CLUSTERED (AffiliationTypeKey),
    CONSTRAINT AK_AffiliationType  UNIQUE (AffiliationTypeID)
)
go



IF OBJECT_ID('AffiliationType') IS NOT NULL
    PRINT '<<< CREATED TABLE AffiliationType >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE AffiliationType >>>'
go

/* 
 * TABLE: ContactMaster 
 */

CREATE TABLE ContactMaster(
    ContactMasterKey    int             IDENTITY(1,1),
    UniversalID         varchar(20)     NULL,
    ContactName         varchar(100)    NULL,
    ContactStatus       varchar(20)     NULL,
    FirstName           varchar(50)     NULL,
    LastName            varchar(50)     NULL,
    MiddleName          varchar(50)     NULL,
    BirthDate           datetime        NULL,
    Gender              char(1)         NULL,
    Prefix              varchar(50)     NULL,
    Suffix              varchar(50)     NULL,
    Credentials         varchar(20)     NULL,
    Phone               varchar(20)     NULL,
    MobilePhone         varchar(20)     NULL,
    Fax                 varchar(20)     NULL,
    Email               varchar(50)     NULL,
    Address1            varchar(100)    NULL,
    Address2            varchar(100)    NULL,
    Address3            varchar(100)    NULL,
    City                varchar(30)     NULL,
    State               char(2)         NULL,
    StateName           varchar(30)     NULL,
    Zip                 varchar(20)     NULL,
    County              varchar(20)     NULL,
    CountyName          varchar(100)    NULL,
    Country             varchar(20)     NULL,
    ModifyDate          datetime        NULL,
    CONSTRAINT PK_ContactMaster PRIMARY KEY CLUSTERED (ContactMasterKey),
    CONSTRAINT AK_ContactMaster  UNIQUE (UniversalID)
)
go



IF OBJECT_ID('ContactMaster') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactMaster >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactMaster >>>'
go

/* 
 * TABLE: ContactType 
 */

CREATE TABLE ContactType(
    ContactTypeKey            int             IDENTITY(1,1),
    ContactTypeID             varchar(20)     NULL,
    ContactTypeDescription    varchar(100)    NULL,
    ContactTypeCategory       varchar(100)    NULL,
    ModifyDate                datetime        NULL,
    CONSTRAINT PK_ContactType PRIMARY KEY CLUSTERED (ContactTypeKey),
    CONSTRAINT AK_ContactType  UNIQUE (ContactTypeID)
)
go



IF OBJECT_ID('ContactType') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactType >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactType >>>'
go

/* 
 * TABLE: SourceSystemType 
 */

CREATE TABLE SourceSystemType(
    SourceSystemTypeKey            int             IDENTITY(1,1),
    SourceSystemTypeID             varchar(20)     NULL,
    SourceSystemTypeDescription    varchar(100)    NULL,
    SourceSystemTypeCategory       varchar(100)    NULL,
    ModifyDate                     datetime        NULL,
    CONSTRAINT PK_SourceSystemType PRIMARY KEY CLUSTERED (SourceSystemTypeKey),
    CONSTRAINT AK_SourceSystemType  UNIQUE (SourceSystemTypeID)
)
go



IF OBJECT_ID('SourceSystemType') IS NOT NULL
    PRINT '<<< CREATED TABLE SourceSystemType >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE SourceSystemType >>>'
go

/* 
 * TABLE: Contact 
 */

CREATE TABLE Contact(
    ContactKey             int             IDENTITY(1,1),
    ContactMasterKey       int             NOT NULL,
    ContactTypeKey         int             NULL,
    SourceSystemTypeKey    int             NULL,
    SourceSystemID         varchar(20)     NULL,
    UniversalID            varchar(20)     NULL,
    ContactName            varchar(100)    NULL,
    ContactStatus          varchar(20)     NULL,
    FirstName              varchar(50)     NULL,
    LastName               varchar(50)     NULL,
    MiddleName             varchar(50)     NULL,
    BirthDate              datetime        NULL,
    Gender                 char(1)         NULL,
    Prefix                 varchar(20)     NULL,
    Suffix                 varchar(20)     NULL,
    Credentials            varchar(20)     NULL,
    Phone                  varchar(20)     NULL,
    MobilePhone            varchar(20)     NULL,
    Fax                    varchar(20)     NULL,
    Email                  varchar(50)     NULL,
    PreferredLanguage      varchar(20)     NULL,
    ModifyDate             datetime        NULL,
    CONSTRAINT PK_Contact PRIMARY KEY CLUSTERED (ContactKey), 
    CONSTRAINT FK_Contact_ContactMasterKey FOREIGN KEY (ContactMasterKey)
    REFERENCES ContactMaster(ContactMasterKey),
    CONSTRAINT FK_Contact_ContactTypeKey FOREIGN KEY (ContactTypeKey)
    REFERENCES ContactType(ContactTypeKey),
    CONSTRAINT FK_Contact_SourceSystemTypeKey FOREIGN KEY (SourceSystemTypeKey)
    REFERENCES SourceSystemType(SourceSystemTypeKey)
)
go



IF OBJECT_ID('Contact') IS NOT NULL
    PRINT '<<< CREATED TABLE Contact >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE Contact >>>'
go

/* 
 * TABLE: ContactAddress 
 */

CREATE TABLE ContactAddress(
    ContactKey        int             NOT NULL,
    AddressTypeKey    int             NOT NULL,
    UniversalID       varchar(20)     NULL,
    Address1          varchar(100)    NULL,
    Address2          varchar(100)    NULL,
    Address3          varchar(100)    NULL,
    City              varchar(30)     NULL,
    State             char(2)         NULL,
    StateName         varchar(30)     NULL,
    Zip               varchar(20)     NULL,
    Phone             varchar(20)     NULL,
    PhoneExt          varchar(10)     NULL,
    Fax               varchar(20)     NULL,
    FaxExt            varchar(10)     NULL,
    Email             varchar(50)     NULL,
    County            varchar(20)     NULL,
    CountyName        varchar(100)    NULL,
    Country           varchar(20)     NULL,
    ModifyDate        datetime        NULL,
    CONSTRAINT PK_ContactAddress PRIMARY KEY CLUSTERED (ContactKey, AddressTypeKey), 
    CONSTRAINT FK_ContactAddress_AddressTypeKey FOREIGN KEY (AddressTypeKey)
    REFERENCES AddressType(AddressTypeKey),
    CONSTRAINT FK_ContactAddress_ContactKey FOREIGN KEY (ContactKey)
    REFERENCES Contact(ContactKey)
)
go



IF OBJECT_ID('ContactAddress') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactAddress >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactAddress >>>'
go

/* 
 * TABLE: ContactAffiliation 
 */

CREATE TABLE ContactAffiliation(
    ContactKey            int            NOT NULL,
    AffiliationTypeKey    int            NOT NULL,
    UniversalID           varchar(20)    NULL,
    AffiliationID         varchar(20)    NULL,
    AffiliationName       varchar(50)    NULL,
    FirstName             varchar(30)    NULL,
    LastName              varchar(30)    NULL,
    MiddleName            varchar(30)    NULL,
    BirthDate             datetime       NULL,
    Gender                char(1)        NULL,
    BusinessLine          varchar(20)    NULL,
    ModifyDate            datetime       NULL,
    CONSTRAINT PK_ContactAffiliation PRIMARY KEY CLUSTERED (ContactKey, AffiliationTypeKey), 
    CONSTRAINT FK_ContactAffiliation_AffiliationTypeKey FOREIGN KEY (AffiliationTypeKey)
    REFERENCES AffiliationType(AffiliationTypeKey),
    CONSTRAINT FK_ContactAffiliation_ContactKey FOREIGN KEY (ContactKey)
    REFERENCES Contact(ContactKey)
)
go



IF OBJECT_ID('ContactAffiliation') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactAffiliation >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactAffiliation >>>'
go

/* 
 * TABLE: PreferenceTypeCategory 
 */

CREATE TABLE PreferenceTypeCategory(
    PreferenceCategoryKey            int             IDENTITY(1,1),
    PreferenceCategoryID             varchar(20)     NULL,
    PreferenceCategoryDescription    varchar(100)    NULL,
    ModifyDate                       datetime        NULL,
    CONSTRAINT PK_PreferenceTypeCategory PRIMARY KEY CLUSTERED (PreferenceCategoryKey),
    CONSTRAINT AK_PreferenceTypeCategory_PreferenceCategoryID  UNIQUE (PreferenceCategoryID)
)
go



IF OBJECT_ID('PreferenceTypeCategory') IS NOT NULL
    PRINT '<<< CREATED TABLE PreferenceTypeCategory >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE PreferenceTypeCategory >>>'
go

/* 
 * TABLE: PreferenceType 
 */

CREATE TABLE PreferenceType(
    PreferenceTypeKey            int             IDENTITY(1,1),
    PreferenceCategoryKey        int             NOT NULL,
    PreferenceTypeID             varchar(20)     NULL,
    PreferenceTypeDescription    varchar(100)    NULL,
    ModifyDate                   datetime        NULL,
    CONSTRAINT PK_PreferenceType PRIMARY KEY CLUSTERED (PreferenceTypeKey),
    CONSTRAINT AK_PreferenceType  UNIQUE (PreferenceTypeID), 
    CONSTRAINT FK_PreferenceType_PreferenceCategoryKey FOREIGN KEY (PreferenceCategoryKey)
    REFERENCES PreferenceTypeCategory(PreferenceCategoryKey)
)
go



IF OBJECT_ID('PreferenceType') IS NOT NULL
    PRINT '<<< CREATED TABLE PreferenceType >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE PreferenceType >>>'
go

/* 
 * TABLE: ContactMasterPreference 
 */

CREATE TABLE ContactMasterPreference(
    ContactMasterKey     int               NOT NULL,
    PreferenceTypeKey    int               NOT NULL,
    UserValueText        varchar(512)      NULL,
    UserValueBool        bit               NULL,
    UserValueNumeric     float             NULL,
    UserValueDate        datetime          NULL,
    UserValueBinary      varbinary(max)    NULL,
    ModifyDate           datetime          NULL,
    CONSTRAINT PK_ContactPreference_1 PRIMARY KEY NONCLUSTERED (ContactMasterKey, PreferenceTypeKey), 
    CONSTRAINT FK_ContactMaster_ContactMasterPreference_ContactMasterKey FOREIGN KEY (ContactMasterKey)
    REFERENCES ContactMaster(ContactMasterKey),
    CONSTRAINT FK_ContactMasterPreference_PreferenceTypeKey FOREIGN KEY (PreferenceTypeKey)
    REFERENCES PreferenceType(PreferenceTypeKey)
)
go



IF OBJECT_ID('ContactMasterPreference') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactMasterPreference >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactMasterPreference >>>'
go

/* 
 * TABLE: ContactMember 
 */

CREATE TABLE ContactMember(
    ContactKey                int             NOT NULL,
    MedicareFlag              bit             NULL,
    BusinessLine              varchar(100)    NULL,
    RelationCode              varchar(20)     NULL,
    RelationDescription       varchar(100)    NULL,
    LanguageCode              varchar(20)     NULL,
    LanguageDescription       varchar(100)    NULL,
    PrimaryMedicalCoverage    char(1)         NULL,
    PrimaryDentalCoverage     char(1)         NULL,
    MemberID1                 int             NULL,
    MemberID1Type             varchar(30)     NULL,
    MemberID2                 varchar(20)     NULL,
    MemberID2Type             varchar(30)     NULL,
    ModifyDate                datetime        NULL,
    CONSTRAINT PK_ContactMember PRIMARY KEY NONCLUSTERED (ContactKey), 
    CONSTRAINT FK_ContactMember_ContactKey FOREIGN KEY (ContactKey)
    REFERENCES Contact(ContactKey)
)
go



IF OBJECT_ID('ContactMember') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactMember >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactMember >>>'
go

/* 
 * TABLE: ContactMessageTypeCategoryPreference 
 */

CREATE TABLE ContactMessageTypeCategoryPreference(
    ContactKey                 int            NOT NULL,
    MessageTypeCategoryCode    varchar(20)    NOT NULL,
    ReceiveEmail               bit            NULL,
    ReceiveSms                 bit            NULL,
    ReceivePaper               bit            NULL,
    ModifyDate                 datetime       NOT NULL,
    CONSTRAINT PK_ContactMessageTypeCategoryPreference PRIMARY KEY CLUSTERED (MessageTypeCategoryCode, ContactKey), 
    CONSTRAINT FK_ContactMessageTypeCategoryPreference_ContactKey FOREIGN KEY (ContactKey)
    REFERENCES Contact(ContactKey)
)
go



IF OBJECT_ID('ContactMessageTypeCategoryPreference') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactMessageTypeCategoryPreference >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactMessageTypeCategoryPreference >>>'
go

/* 
 * TABLE: ContactMessageTypePreference 
 */

CREATE TABLE ContactMessageTypePreference(
    ContactKey         int            NOT NULL,
    MessageTypeCode    varchar(20)    NOT NULL,
    ReceiveEmail       bit            NULL,
    ReceiveSms         bit            NULL,
    ReceivePaper       bit            NULL,
    ModifyDate         datetime       NOT NULL,
    CONSTRAINT PK_ContactMessageTypePreference PRIMARY KEY CLUSTERED (MessageTypeCode, ContactKey), 
    CONSTRAINT FK_ContactMessageTypePreference_ContactKey FOREIGN KEY (ContactKey)
    REFERENCES Contact(ContactKey)
)
go



IF OBJECT_ID('ContactMessageTypePreference') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactMessageTypePreference >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactMessageTypePreference >>>'
go

/* 
 * TABLE: ContactPreference 
 */

CREATE TABLE ContactPreference(
    ContactKey           int               NOT NULL,
    PreferenceTypeKey    int               NOT NULL,
    UserValueText        varchar(512)      NULL,
    UserValueBool        bit               NULL,
    UserValueNumeric     float             NULL,
    UserValueDate        datetime          NULL,
    UserValueBinary      varbinary(max)    NULL,
    ModifyDate           datetime          NULL,
    CONSTRAINT PK_ContactPreference PRIMARY KEY NONCLUSTERED (ContactKey, PreferenceTypeKey), 
    CONSTRAINT FK_Contact_ContactPreference_ContactKey FOREIGN KEY (ContactKey)
    REFERENCES Contact(ContactKey),
    CONSTRAINT FK_ContactPreference_PreferenceTypeKey FOREIGN KEY (PreferenceTypeKey)
    REFERENCES PreferenceType(PreferenceTypeKey)
)
go



IF OBJECT_ID('ContactPreference') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactPreference >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactPreference >>>'
go

/* 
 * TABLE: STAGE_CODE_MGT 
 */

CREATE TABLE STAGE_CODE_MGT(
    CODE_KEY         int             NOT NULL,
    CODE_TYPE        varchar(50)     NOT NULL,
    CODE_CATEGORY    varchar(50)     NULL,
    CODE_VALUE       varchar(20)     NOT NULL,
    CODE_DESC        varchar(255)    NOT NULL,
    EFF_DATE         datetime        NOT NULL,
    END_DATE         datetime        NOT NULL,
    SOURCE           varchar(50)     NOT NULL,
    CONSTRAINT PK_STAGE_CODE_MGT PRIMARY KEY CLUSTERED (CODE_KEY)
)
go



IF OBJECT_ID('STAGE_CODE_MGT') IS NOT NULL
    PRINT '<<< CREATED TABLE STAGE_CODE_MGT >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE STAGE_CODE_MGT >>>'
go

/* 
 * TABLE: STAGE_GROUP_SUBGRP_DIM 
 */

CREATE TABLE STAGE_GROUP_SUBGRP_DIM(
    GRP_SUBGRP_KEY            int             NOT NULL,
    GRP_SRCKEY                varchar(20)     NOT NULL,
    GRP_ID                    varchar(20)     NOT NULL,
    GRP_NAME                  varchar(100)    NOT NULL,
    GRP_TYPE                  varchar(30)     NULL,
    TOT_EMP_NUM               int             NULL,
    EMP_NUM_BND_CD            varchar(10)     NULL,
    STS_CD                    varchar(20)     NULL,
    STS_DESC                  varchar(100)    NULL,
    ADDR_LINE1                varchar(40)     NOT NULL,
    ADDR_LINE2                varchar(40)     NULL,
    ADDR_LINE3                varchar(40)     NULL,
    CITY_NAME                 varchar(30)     NOT NULL,
    STATE_CD                  varchar(2)      NOT NULL,
    POSTL_CD                  varchar(10)     NOT NULL,
    COUNTY_CD                 varchar(10)     NULL,
    COUNTY_DESC               varchar(100)    NULL,
    PHONE_NUM                 varchar(20)     NULL,
    SUBGRP_SRCKEY             varchar(20)     NULL,
    SUBGRP_ID                 varchar(20)     NULL,
    SUBGRP_NAME               varchar(100)    NULL,
    PARNT_GRP_SRCKEY          varchar(20)     NULL,
    PARNT_GRP_ID              varchar(20)     NULL,
    PARNT_GRP_NAME            varchar(100)    NULL,
    CLIENT_STATE_CD           varchar(10)     NULL,
    RNWL_MO_DAY_NUM           varchar(100)    NULL,
    BILL_LVL_CD               varchar(10)     NULL,
    ORIG_EFF_DT               datetime        NULL,
    REC_CNCL_DT               datetime        NULL,
    RNSTMT_DT                 datetime        NULL,
    REC_CNCLN_ENTERD_DT       datetime        NULL,
    CNCLN_RSN_CD              varchar(10)     NULL,
    CNCLN_RSN_DESC            varchar(100)    NULL,
    EXPLAN_CD                 varchar(10)     NULL,
    EXPLAN_DESC               varchar(100)    NULL,
    TERM_DT                   datetime        NULL,
    POLICY_NUM                varchar(30)     NULL,
    GRP_POLICY_NAME           varchar(100)    NULL,
    PHONE_EXT                 varchar(4)      NULL,
    FAX_NUM                   varchar(20)     NULL,
    FAX_EXT                   varchar(4)      NULL,
    EMAIL                     varchar(40)     NULL,
    CLIENT_ID                 char(2)         NULL,
    CLIENT_NAME               varchar(100)    NULL,
    VIP_TYPE_CD               varchar(20)     NULL,
    VIP_TYPE_DESC             varchar(100)    NULL,
    MEMB_REL_ENT_ID           varchar(20)     NULL,
    MEMB_REL_ENT_NAME         varchar(100)    NULL,
    MKTG_REL_ENT_ID           varchar(20)     NULL,
    MKTG_REL_ENT_NAME         varchar(100)    NULL,
    SRVC_ENT_REL_ID           varchar(20)     NULL,
    SRVC_ENT_REL_NAME         varchar(100)    NULL,
    GRP_PRIOR_ANVRSRY_DT      datetime        NULL,
    GRP_CURR_ANVRSRY_DT       datetime        NULL,
    GRP_NEXT_ANVRSRY_DT       datetime        NULL,
    CONTRACT_ANCHOR_DT        datetime        NULL,
    PLAN_MATERIALS_SENT_DT    datetime        NULL,
    CONTACT_LAST_NAME         varchar(40)     NULL,
    CONTACT_FIRST_NAME        varchar(20)     NULL,
    CONTACT_MID_INIT          char(1)         NULL,
    INS_AUDIT_KEY             int             NOT NULL,
    UPD_AUDIT_KEY             int             NOT NULL,
    RENEW_MONTH               varchar(50)     NULL,
    AREA_CD                   varchar(10)     NULL,
    AREA_DESC                 varchar(100)    NULL,
    BUS_TYPE                  varchar(100)    NULL,
    BUS_LINE                  varchar(100)    NULL,
    BUS_CLIENT                varchar(100)    NULL,
    CONSTRAINT PK_STAGE_GROUP_SUBGRP_DIM PRIMARY KEY CLUSTERED (GRP_SUBGRP_KEY),
    CONSTRAINT AK_STAGE_GROUP_SUBGRP_DIM  UNIQUE (GRP_ID)
)
go



IF OBJECT_ID('STAGE_GROUP_SUBGRP_DIM') IS NOT NULL
    PRINT '<<< CREATED TABLE STAGE_GROUP_SUBGRP_DIM >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE STAGE_GROUP_SUBGRP_DIM >>>'
go

/* 
 * TABLE: STAGE_MEMBER_COB 
 */

CREATE TABLE STAGE_MEMBER_COB(
    MEM_DERIVED_ID        varchar(25)     NULL,
    MEM_KEY               int             NULL,
    MEM_SRCKEY            varchar(20)     NULL,
    FULL_NAME             varchar(100)    NULL,
    BIRTH_DT              datetime        NULL,
    INSUR_TYPE_CD         varchar(20)     NULL,
    INSUR_TYPE_DESC       varchar(100)    NULL,
    INSUR_ORDER_CD        varchar(20)     NULL,
    INSUR_ORDER_DESC      varchar(100)    NULL,
    INSUR_CARRIER_ID      varchar(20)     NULL,
    INSUR_CARRIER_NAME    varchar(100)    NULL,
    COB_EFF_DT            datetime        NULL,
    COB_TERM_DT           datetime        NULL,
    INSUR_POLICY_ID       varchar(25)     NULL
)
go



IF OBJECT_ID('STAGE_MEMBER_COB') IS NOT NULL
    PRINT '<<< CREATED TABLE STAGE_MEMBER_COB >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE STAGE_MEMBER_COB >>>'
go

/* 
 * TABLE: STAGE_MEMBER_CURRENT_PRODUCT 
 */

CREATE TABLE STAGE_MEMBER_CURRENT_PRODUCT(
    MEM_KEY               int             NULL,
    ELIG_TERM_DATE_KEY    int             NULL,
    PROD_CAT_CD           varchar(10)     NULL,
    PROD_CAT_DESC         varchar(100)    NULL
)
go



IF OBJECT_ID('STAGE_MEMBER_CURRENT_PRODUCT') IS NOT NULL
    PRINT '<<< CREATED TABLE STAGE_MEMBER_CURRENT_PRODUCT >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE STAGE_MEMBER_CURRENT_PRODUCT >>>'
go

/* 
 * TABLE: STAGE_MEMBER_DIM 
 */

CREATE TABLE STAGE_MEMBER_DIM(
    MEM_KEY                  int             NOT NULL,
    MEM_SRCKEY               varchar(20)     NOT NULL,
    MEM_DERIVED_ID           varchar(25)     NULL,
    MEM_RECORD_NUM           varchar(11)     NULL,
    SEX_CD                   varchar(1)      NULL,
    SSN                      varchar(9)      NULL,
    DEATH_DT                 datetime        NULL,
    BIRTH_DT                 datetime        NULL,
    CASE_ID                  varchar(20)     NULL,
    RELAT_CD                 varchar(10)     NULL,
    RELAT_DESC               varchar(100)    NULL,
    COMP_RELAT_CD            varchar(10)     NULL,
    COMP_RELAT_DESC          varchar(100)    NULL,
    SUFFIX                   int             NULL,
    SUB_SRCKEY               varchar(20)     NOT NULL,
    SUB_ID                   varchar(20)     NOT NULL,
    TITLE                    varchar(20)     NULL,
    FIRST_NAME               varchar(20)     NOT NULL,
    LAST_NAME                varchar(40)     NOT NULL,
    MID_INIT                 varchar(1)      NULL,
    ADDR_LN_1                varchar(100)    NULL,
    ADDR_LN_2                varchar(100)    NULL,
    ADDR_LN_3                varchar(100)    NULL,
    CITY_NAME                varchar(100)    NULL,
    STATE_CD                 varchar(10)     NULL,
    STATE_NAME               varchar(100)    NULL,
    POSTL_CD                 varchar(10)     NULL,
    CNTY_CD                  varchar(10)     NULL,
    CNTY_NAME                varchar(100)    NULL,
    LANG_CD                  varchar(10)     NULL,
    LANG_DESC                varchar(100)    NULL,
    STUD_IND                 char(1)         NOT NULL,
    LST_STUD_VRFN_DT         datetime        NULL,
    SUB_HIRE_DT              datetime        NULL,
    SUB_ORIG_EFF_DT          datetime        NULL,
    SUB_APPL_RCVD_DT         datetime        NULL,
    MEM_ADDED_DT             datetime        NULL,
    EMP_IND                  char(1)         NULL,
    BILLENT_KEY              int             NOT NULL,
    FULL_NAME                varchar(60)     NOT NULL,
    LAST_FIRST_NAME          varchar(60)     NOT NULL,
    MEDICAID_NUM             varchar(20)     NULL,
    MEDICARE_ELIG_IND        char(1)         NULL,
    CASE_MGT_IND             char(1)         NULL,
    STS_CD                   varchar(10)     NULL,
    STS_DESC                 varchar(100)    NULL,
    FAMILY_LINK_ID           varchar(20)     NULL,
    WORK_PHONE               varchar(20)     NULL,
    WORK_PHONE_EXT           varchar(4)      NULL,
    HANDICAP_CD              varchar(20)     NULL,
    HANDICAP_DESC            varchar(100)    NULL,
    HANDICAP_EFF_DT          datetime        NULL,
    HANDICAP_TERM_DT         datetime        NULL,
    HANDICAP_ORIG_CD         varchar(20)     NULL,
    HANDICAP_ORIG_DESC       varchar(100)    NULL,
    HANDICAP_ORIG_EFF_DT     datetime        NULL,
    HANDICAP_ORIG_TERM_DT    datetime        NULL,
    ORIG_EFF_DT              datetime        NULL,
    PREXIST_EFF_DT           datetime        NULL,
    PREXIST_TERM_DT          datetime        NULL,
    PREV_PREXIST_EFF_DT      datetime        NULL,
    PREV_PREXIST_TERM_DT     datetime        NULL,
    STU_TYPE_CD              varchar(20)     NULL,
    STU_TYPE_DESC            varchar(100)    NULL,
    SUB_VIP_CD               varchar(20)     NULL,
    SUB_VIP_DESC             varchar(100)    NULL,
    USER_ID                  varchar(20)     NULL,
    LST_ADDR_UPDATE_DT       datetime        NULL,
    LST_MEM_UPDATE_DT        datetime        NULL,
    DPNDT_COVG_CD            varchar(20)     NULL,
    DPNDT_COVG_DESC          varchar(100)    NULL,
    ID_CARD_REQUEST_DT       datetime        NULL,
    ORIG_MEM_ID              varchar(20)     NULL,
    MARITAL_STS_CD           varchar(20)     NULL,
    MARITAL_STS_DESC         varchar(100)    NULL,
    MEM_APP_IMAGE            varchar(100)    NULL,
    MEM_RESTRICTED_IND       char(1)         NULL,
    APPLICANT_TYPE_CD        char(4)         NULL,
    APPLICANT_TYPE_DESC      varchar(100)    NULL,
    INS_AUDIT_KEY            int             NOT NULL,
    UPD_AUDIT_KEY            int             NOT NULL,
    EMAIL                    varchar(50)     NULL,
    PRIVACY_IND              char(1)         NULL,
    PHONE                    varchar(20)     NULL,
    PHONE_EXT                varchar(4)      NULL,
    GRP_SRCKEY               varchar(20)     NULL,
    GRP_ID                   varchar(20)     NULL,
    MAIL_ADDR_LN_1           varchar(100)    NULL,
    MAIL_ADDR_LN_2           varchar(100)    NULL,
    MAIL_ADDR_LN_3           varchar(100)    NULL,
    MAIL_CITY_NAME           varchar(100)    NULL,
    MAIL_STATE_CD            varchar(10)     NULL,
    MAIL_STATE_NAME          varchar(100)    NULL,
    MAIL_POSTL_CD            varchar(10)     NULL,
    MAIL_CNTY_CD             varchar(10)     NULL,
    MAIL_CNTY_NAME           varchar(100)    NULL,
    HIC_NUM                  varchar(20)     NULL,
    ORIG_HIC_NUM             varchar(20)     NULL,
    MASTER_MEM_ID            varchar(20)     NULL,
    CONSTRAINT PK_STAGE_MEMBER_DIM PRIMARY KEY CLUSTERED (MEM_KEY)
)
go



IF OBJECT_ID('STAGE_MEMBER_DIM') IS NOT NULL
    PRINT '<<< CREATED TABLE STAGE_MEMBER_DIM >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE STAGE_MEMBER_DIM >>>'
go

/* 
 * TABLE: STAGE_MEMBER_ELIGIBILITY 
 */

CREATE TABLE STAGE_MEMBER_ELIGIBILITY(
    MEM_KEY                           int            NOT NULL,
    MEM_SRCKEY                        varchar(20)    NOT NULL,
    MASTER_MEM_ID                     varchar(20)    NULL,
    BIRTH_DT                          datetime       NULL,
    FULL_NAME                         varchar(60)    NOT NULL,
    SUB_DEP_IND                       varchar(1)     NOT NULL,
    CURR_ELIG_IND                     varchar(1)     NOT NULL,
    MAX_ELIG_MED_TERM_DT_KEY          int            NULL,
    MAX_ELIG_MED_EFF_DT_KEY           int            NULL,
    MAX_ELIG_NONMED_TERM_DT_KEY       int            NULL,
    MAX_ELIG_NONMED_EFF_DT_KEY        int            NULL,
    MAX_NONELIG_MED_TERM_DT_KEY       int            NULL,
    MAX_NONELIG_MED_EFF_DT_KEY        int            NULL,
    MAX_NONELIG_NONMED_TERM_DT_KEY    int            NULL,
    MAX_NONELIG_NONMED_EFF_DT_KEY     int            NULL
)
go



IF OBJECT_ID('STAGE_MEMBER_ELIGIBILITY') IS NOT NULL
    PRINT '<<< CREATED TABLE STAGE_MEMBER_ELIGIBILITY >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE STAGE_MEMBER_ELIGIBILITY >>>'
go

/* 
 * TABLE: STAGE_PROVIDER_ADDRESS 
 */

CREATE TABLE STAGE_PROVIDER_ADDRESS(
    PROV_ADDR_KEY              int             NOT NULL,
    PROV_KEY                   int             NOT NULL,
    PROV_ADDR_SRCKEY           varchar(12)     NOT NULL,
    ADDR_TYPE_CD               varchar(3)      NULL,
    ADDR_TYPE_DESC             varchar(100)    NULL,
    ADDR_EFF_DT                datetime        NULL,
    ADDR_TERM_DT               datetime        NULL,
    ADDR_LN_1                  varchar(40)     NULL,
    ADDR_LN_2                  varchar(40)     NULL,
    ADDR_LN_3                  varchar(40)     NULL,
    ADDR_CITY                  varchar(19)     NULL,
    ADDR_STATE                 varchar(2)      NULL,
    ADDR_POSTAL_CD             varchar(11)     NULL,
    ADDR_COUNTY                varchar(20)     NULL,
    PHONE_NUM                  varchar(20)     NULL,
    PHONE_EXT                  varchar(4)      NULL,
    FAX_NUM                    varchar(20)     NULL,
    FAX_EXT                    varchar(4)      NULL,
    EMAIL                      varchar(40)     NULL,
    PRACTICE_IND               char(1)         NULL,
    MAIL_TYPE_CD               varchar(3)      NULL,
    TERM_RSN_CD                varchar(4)      NULL,
    TERM_RSN_DESC              varchar(100)    NULL,
    PROVIDER_DIRECTORY_IND     char(1)         NULL,
    PROVIDER_DIRECTORY_DESC    varchar(50)     NULL,
    ADDR_LONGITUDE             int             NULL,
    ADDR_LATITUDE              int             NULL,
    GEOACCESS_RTRN_CD          varchar(3)      NULL,
    GEOACCESS_RTRN_DESC        varchar(100)    NULL,
    INS_AUDIT_KEY              int             NOT NULL,
    UPD_AUDIT_KEY              int             NOT NULL,
    CONSTRAINT PK_STAGE_PROVIDER_ADDRESS PRIMARY KEY CLUSTERED (PROV_ADDR_KEY)
)
go



IF OBJECT_ID('STAGE_PROVIDER_ADDRESS') IS NOT NULL
    PRINT '<<< CREATED TABLE STAGE_PROVIDER_ADDRESS >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE STAGE_PROVIDER_ADDRESS >>>'
go

/* 
 * TABLE: STAGE_PROVIDER_DIM 
 */

CREATE TABLE STAGE_PROVIDER_DIM(
    PROV_KEY            int             NOT NULL,
    PROV_SRCKEY         varchar(20)     NOT NULL,
    ENTITY_TYPE_DESC    varchar(40)     NULL,
    PROV_TYPE_CD        varchar(10)     NULL,
    PROV_TYPE_DESC      varchar(100)    NULL,
    PROV_NAME           varchar(100)    NULL,
    PRIM_SPEC_CD        varchar(10)     NULL,
    PRIM_SPEC_DESC      varchar(100)    NULL,
    PRIM_SPEC2_CD       varchar(10)     NULL,
    PRIM_SPEC2_DESC     varchar(100)    NULL,
    LGCY_PROV_ID        varchar(20)     NULL,
    NATL_PROV_ID        varchar(20)     NULL,
    FIRST_NAME          varchar(30)     NULL,
    LAST_NAME           varchar(40)     NULL,
    MID_INIT            varchar(1)      NULL,
    COMM_PRAC_ID        varchar(20)     NULL,
    TAX_ID              varchar(20)     NULL,
    SSN                 varchar(9)      NULL,
    STATUS              varchar(2)      NULL,
    SEX                 char(1)         NULL,
    BIRTH_DT            datetime        NULL,
    LANGUAGE_CD         varchar(10)     NULL,
    LANGUAGE_DESC       varchar(100)    NULL,
    TERM_DT             datetime        NULL,
    TERM_REAS_CD        varchar(10)     NULL,
    TERM_REAS_DESC      varchar(100)    NULL,
    ADDR_SRCKEY         varchar(20)     NULL,
    PRIM_ADDR_TYPE      varchar(20)     NULL,
    ENTITY_TYPE_CODE    varchar(10)     NULL,
    PRIM_ADDR_LINE1     varchar(100)    NULL,
    PRIM_ADDR_LINE2     varchar(100)    NULL,
    PRIM_ADDR_LINE3     varchar(100)    NULL,
    PRIM_CITY_NAME      varchar(30)     NULL,
    PRIM_COUNTY         varchar(30)     NULL,
    PRIM_STATE_CD       varchar(2)      NULL,
    PRIM_POSTAL_CD      varchar(20)     NULL,
    PRIM_CTRY_CD        varchar(10)     NULL,
    PRIM_PHONE_NUM      varchar(20)     NULL,
    PRIM_PHONE_EXT      varchar(10)     NULL,
    REMIT_ADDR_LINE1    varchar(100)    NULL,
    REMIT_ADDR_LINE2    varchar(100)    NULL,
    REMIT_ADDR_LINE3    varchar(100)    NULL,
    REMIT_CITY_NAME     varchar(30)     NULL,
    REMIT_COUNTY        varchar(30)     NULL,
    REMIT_STATE_CD      varchar(2)      NULL,
    REMIT_POSTAL_CD     varchar(20)     NULL,
    REMIT_COUNTRY_CD    varchar(10)     NULL,
    REMIT_PHONE_NUM     varchar(20)     NULL,
    REMIT_PHONE_EXT     varchar(10)     NULL,
    SERVICE_REP         varchar(50)     NULL,
    NON_PAR_EFF_DT      datetime        NULL,
    NON_PAR_TERM_DT     datetime        NULL,
    EDI_DEST_ID         varchar(20)     NULL,
    INS_AUDIT_KEY       int             NOT NULL,
    UPD_AUDIT_KEY       int             NOT NULL,
    CLAIM_EFT_CD        varchar(10)     NULL,
    CLAIM_EFT_DESC      varchar(100)    NULL,
    CONSTRAINT PK_STAGE_PROVIDER_DIM PRIMARY KEY CLUSTERED (PROV_KEY)
)
go



IF OBJECT_ID('STAGE_PROVIDER_DIM') IS NOT NULL
    PRINT '<<< CREATED TABLE STAGE_PROVIDER_DIM >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE STAGE_PROVIDER_DIM >>>'
go

/* 
 * VIEW: vw_ContactEobPaperPreference 
 */

CREATE VIEW vw_ContactEobPaperPreference AS
SELECT     dbo.Contact.ContactKey, dbo.Contact.ContactName, dbo.Contact.SourceSystemID, dbo.SourceSystemType.SourceSystemTypeID, 
                      dbo.SourceSystemType.SourceSystemTypeDescription, dbo.ContactType.ContactTypeID, dbo.ContactType.ContactTypeDescription, 
                      dbo.ContactMessageTypePreference.MessageTypeCode, dbo.ContactMessageTypePreference.ReceivePaper, ContactMember.MemberID1, ContactMember.MemberID1Type, ContactMember.MemberID2, ContactMember.MemberID2Type
FROM         dbo.Contact INNER JOIN
                      dbo.ContactMessageTypePreference ON dbo.Contact.ContactKey = dbo.ContactMessageTypePreference.ContactKey INNER JOIN
                      dbo.SourceSystemType ON dbo.Contact.SourceSystemTypeKey = dbo.SourceSystemType.SourceSystemTypeKey INNER JOIN
                      dbo.ContactType ON dbo.Contact.ContactTypeKey = dbo.ContactType.ContactTypeKey INNER JOIN dbo.ContactMember ON dbo.ContactMember.ContactKey = dbo.Contact.ContactKey
go

IF OBJECT_ID('vw_ContactEobPaperPreference') IS NOT NULL
    PRINT '<<< CREATED VIEW vw_ContactEobPaperPreference >>>'
ELSE
    PRINT '<<< FAILED CREATING VIEW vw_ContactEobPaperPreference >>>'
go

/* 
 * INDEX: AK_Contact 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('Contact') AND name='AK_Contact')
BEGIN
    DROP INDEX Contact.AK_Contact
    PRINT '<<< DROPPED INDEX Contact.AK_Contact >>>'
END
go

/* 
 * INDEX: IX_Contact_SourceSystemID 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('Contact') AND name='IX_Contact_SourceSystemID')
BEGIN
    DROP INDEX Contact.IX_Contact_SourceSystemID
    PRINT '<<< DROPPED INDEX Contact.IX_Contact_SourceSystemID >>>'
END
go

/* 
 * INDEX: AK_Contact 
 */

CREATE UNIQUE INDEX AK_Contact ON Contact(SourceSystemTypeKey, SourceSystemID)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('Contact') AND name='AK_Contact')
    PRINT '<<< CREATED INDEX Contact.AK_Contact >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX Contact.AK_Contact >>>'
go

/* 
 * INDEX: IX_Contact_SourceSystemID 
 */

CREATE INDEX IX_Contact_SourceSystemID ON Contact(SourceSystemID)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('Contact') AND name='IX_Contact_SourceSystemID')
    PRINT '<<< CREATED INDEX Contact.IX_Contact_SourceSystemID >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX Contact.IX_Contact_SourceSystemID >>>'
go

/* 
 * INDEX: AK_CODE_MGT 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_CODE_MGT') AND name='AK_CODE_MGT')
BEGIN
    DROP INDEX STAGE_CODE_MGT.AK_CODE_MGT
    PRINT '<<< DROPPED INDEX STAGE_CODE_MGT.AK_CODE_MGT >>>'
END
go

/* 
 * INDEX: AK_CODE_MGT 
 */

CREATE UNIQUE INDEX AK_CODE_MGT ON STAGE_CODE_MGT(CODE_CATEGORY, CODE_TYPE, CODE_VALUE)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_CODE_MGT') AND name='AK_CODE_MGT')
    PRINT '<<< CREATED INDEX STAGE_CODE_MGT.AK_CODE_MGT >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_CODE_MGT.AK_CODE_MGT >>>'
go

/* 
 * INDEX: IX_MEMBER_COB_MEM_KEY 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_COB') AND name='IX_MEMBER_COB_MEM_KEY')
BEGIN
    DROP INDEX STAGE_MEMBER_COB.IX_MEMBER_COB_MEM_KEY
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_COB.IX_MEMBER_COB_MEM_KEY >>>'
END
go

/* 
 * INDEX: IX_MEMBER_COB_MEM_DERIVED_ID 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_COB') AND name='IX_MEMBER_COB_MEM_DERIVED_ID')
BEGIN
    DROP INDEX STAGE_MEMBER_COB.IX_MEMBER_COB_MEM_DERIVED_ID
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_COB.IX_MEMBER_COB_MEM_DERIVED_ID >>>'
END
go

/* 
 * INDEX: IX_MEMBER_COB_MEM_KEY 
 */

CREATE INDEX IX_MEMBER_COB_MEM_KEY ON STAGE_MEMBER_COB(MEM_KEY)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_COB') AND name='IX_MEMBER_COB_MEM_KEY')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_COB.IX_MEMBER_COB_MEM_KEY >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_COB.IX_MEMBER_COB_MEM_KEY >>>'
go

/* 
 * INDEX: IX_MEMBER_COB_MEM_DERIVED_ID 
 */

CREATE INDEX IX_MEMBER_COB_MEM_DERIVED_ID ON STAGE_MEMBER_COB(MEM_DERIVED_ID)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_COB') AND name='IX_MEMBER_COB_MEM_DERIVED_ID')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_COB.IX_MEMBER_COB_MEM_DERIVED_ID >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_COB.IX_MEMBER_COB_MEM_DERIVED_ID >>>'
go

/* 
 * INDEX: IX_MEMBER_CURRENT_PRODUCT_MEM_KEY 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_CURRENT_PRODUCT') AND name='IX_MEMBER_CURRENT_PRODUCT_MEM_KEY')
BEGIN
    DROP INDEX STAGE_MEMBER_CURRENT_PRODUCT.IX_MEMBER_CURRENT_PRODUCT_MEM_KEY
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_CURRENT_PRODUCT.IX_MEMBER_CURRENT_PRODUCT_MEM_KEY >>>'
END
go

/* 
 * INDEX: IX_MEMBER_CURRENT_PRODUCT_MEM_KEY 
 */

CREATE INDEX IX_MEMBER_CURRENT_PRODUCT_MEM_KEY ON STAGE_MEMBER_CURRENT_PRODUCT(MEM_KEY)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_CURRENT_PRODUCT') AND name='IX_MEMBER_CURRENT_PRODUCT_MEM_KEY')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_CURRENT_PRODUCT.IX_MEMBER_CURRENT_PRODUCT_MEM_KEY >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_CURRENT_PRODUCT.IX_MEMBER_CURRENT_PRODUCT_MEM_KEY >>>'
go

/* 
 * INDEX: IX_MEMBER_DIM_MEM_SRCKEY 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_MEM_SRCKEY')
BEGIN
    DROP INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_SRCKEY
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_SRCKEY >>>'
END
go

/* 
 * INDEX: IX_MEMBER_DIM_MASTER_MEM_ID 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_MASTER_MEM_ID')
BEGIN
    DROP INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MASTER_MEM_ID
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MASTER_MEM_ID >>>'
END
go

/* 
 * INDEX: IX_MEMBER_DIM_MEM_KEY 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_MEM_KEY')
BEGIN
    DROP INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_KEY
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_KEY >>>'
END
go

/* 
 * INDEX: IX_MEMBER_DIM_GRP_ID 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_GRP_ID')
BEGIN
    DROP INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_GRP_ID
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_GRP_ID >>>'
END
go

/* 
 * INDEX: IX_MEMBER_DIM_MEM_DERIVED_ID 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_MEM_DERIVED_ID')
BEGIN
    DROP INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_DERIVED_ID
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_DERIVED_ID >>>'
END
go

/* 
 * INDEX: IX_MEMBER_DIM_MEM_SRCKEY 
 */

CREATE INDEX IX_MEMBER_DIM_MEM_SRCKEY ON STAGE_MEMBER_DIM(MEM_SRCKEY)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_MEM_SRCKEY')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_SRCKEY >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_SRCKEY >>>'
go

/* 
 * INDEX: IX_MEMBER_DIM_MASTER_MEM_ID 
 */

CREATE INDEX IX_MEMBER_DIM_MASTER_MEM_ID ON STAGE_MEMBER_DIM(MASTER_MEM_ID)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_MASTER_MEM_ID')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MASTER_MEM_ID >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MASTER_MEM_ID >>>'
go

/* 
 * INDEX: IX_MEMBER_DIM_MEM_KEY 
 */

CREATE INDEX IX_MEMBER_DIM_MEM_KEY ON STAGE_MEMBER_DIM(MEM_KEY)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_MEM_KEY')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_KEY >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_KEY >>>'
go

/* 
 * INDEX: IX_MEMBER_DIM_GRP_ID 
 */

CREATE INDEX IX_MEMBER_DIM_GRP_ID ON STAGE_MEMBER_DIM(GRP_ID)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_GRP_ID')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_GRP_ID >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_GRP_ID >>>'
go

/* 
 * INDEX: IX_MEMBER_DIM_MEM_DERIVED_ID 
 */

CREATE INDEX IX_MEMBER_DIM_MEM_DERIVED_ID ON STAGE_MEMBER_DIM(MEM_DERIVED_ID)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_DIM') AND name='IX_MEMBER_DIM_MEM_DERIVED_ID')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_DERIVED_ID >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_DIM.IX_MEMBER_DIM_MEM_DERIVED_ID >>>'
go

/* 
 * INDEX: IX_ME_MEM_KEY 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_ELIGIBILITY') AND name='IX_ME_MEM_KEY')
BEGIN
    DROP INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MEM_KEY
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MEM_KEY >>>'
END
go

/* 
 * INDEX: IX_ME_MEM_SRCKEY 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_ELIGIBILITY') AND name='IX_ME_MEM_SRCKEY')
BEGIN
    DROP INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MEM_SRCKEY
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MEM_SRCKEY >>>'
END
go

/* 
 * INDEX: IX_ME_MASTER_MEM_ID 
 */

IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_ELIGIBILITY') AND name='IX_ME_MASTER_MEM_ID')
BEGIN
    DROP INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MASTER_MEM_ID
    PRINT '<<< DROPPED INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MASTER_MEM_ID >>>'
END
go

/* 
 * INDEX: IX_ME_MEM_KEY 
 */

CREATE INDEX IX_ME_MEM_KEY ON STAGE_MEMBER_ELIGIBILITY(MEM_KEY)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_ELIGIBILITY') AND name='IX_ME_MEM_KEY')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MEM_KEY >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MEM_KEY >>>'
go

/* 
 * INDEX: IX_ME_MEM_SRCKEY 
 */

CREATE INDEX IX_ME_MEM_SRCKEY ON STAGE_MEMBER_ELIGIBILITY(MEM_SRCKEY)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_ELIGIBILITY') AND name='IX_ME_MEM_SRCKEY')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MEM_SRCKEY >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MEM_SRCKEY >>>'
go

/* 
 * INDEX: IX_ME_MASTER_MEM_ID 
 */

CREATE INDEX IX_ME_MASTER_MEM_ID ON STAGE_MEMBER_ELIGIBILITY(MASTER_MEM_ID)
go
IF EXISTS (SELECT * FROM sys.indexes WHERE object_id=OBJECT_ID('STAGE_MEMBER_ELIGIBILITY') AND name='IX_ME_MASTER_MEM_ID')
    PRINT '<<< CREATED INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MASTER_MEM_ID >>>'
ELSE
    PRINT '<<< FAILED CREATING INDEX STAGE_MEMBER_ELIGIBILITY.IX_ME_MASTER_MEM_ID >>>'
go

/* 
 * FUNCTION: fnConvertToProperCase 
 */

IF OBJECT_ID('fnConvertToProperCase') IS NOT NULL
BEGIN
    DROP FUNCTION fnConvertToProperCase
    PRINT '<<< DROPPED FUNCTION fnConvertToProperCase >>>'
END
go

Create Function  fnConvertToProperCase 
                    (@Value          varchar(100)) 
                     Returns         varchar(100)

/**************************************************************************************************
*
* Procedure............... fnConvertToProperCase
* Purpose................. Convert text from UPPER CASE to Proper Case (Mixed Case)
* Parameters.............. @Value          -- Text to be converted to Proper Case
* Returns................. @ProperCaseText -- Output value that has been converted to Proper Case
* Dependencies............ none
* Tables.................. none  
* Procedures Called....... none
*                         
*
*************************************************************************************************** 
*  Revision History  
*************************************************************************************************** 
*  Version  Date     Developer         Description
*  -------  -------- ----------------  ------------------------------------------------------------
*  1.00.00  01.05.09 Aaron Gray        Initial version
*  1.01.00  06.24.09 Bryan Goodwin	   Converted to function
*  1.02.00  03.08.11 Bryan Goodwin     Add address abbrev. PMB to always be uppercase
*  1.02.00  02.18.12 Jody Pilsworth	   Copied (stole really) from Facets db for CustomerContact
***************************************************************************************************/

BEGIN
  DECLARE @Word           varchar(100)  -- Temp variable for each word
  DECLARE @c              char(1)       -- Storage for each character
  DECLARE @i              int           -- counter
  DECLARE @IsWhiteSpace   as bit        -- Flag to indicate a white space
  Declare @ProperCaseText varchar(100)  -- Return value

  SET @ProperCaseText = ''
  SET @Word           = ''
  SET @i              = 1
  SET @IsWhiteSpace   = 1
  SET @Value          = LOWER(@Value)  --Convert every character to lower Case



  -- Loop while the counter is less than the length of the text

  WHILE (@i <= len(@Value) + 1)
  BEGIN --Begin while
    SET @c = SUBSTRING(@Value,@i,1)         -- Get the current character in the word
    IF @IsWhiteSpace = 1 SET @c = UPPER(@c)   
    SET @IsWhiteSpace = case 
                          when (ASCII(@c) between 48 and 58)  then 0
                          when (ASCII(@c) between 64 and 90)  then 0
                          when (ASCII(@c) between 96 and 123) then 0
                          else 1
                        end --end case
    IF @IsWhiteSpace = 0
      BEGIN
        SET @Word = @Word + @c                -- Append character to @Word if it is not a whitespace
      END
    ELSE
      BEGIN
        --Deal with any exceptions
        SET @Word = CASE
                WHEN SUBSTRING(@Word,1,2) = 'Mc'  AND LEN(@Word) > 2 THEN STUFF(@Word, 3, 1, UPPER(SUBSTRING(@Word, 3, 1)))
                WHEN @Word = 'Pmb' THEN 'PMB'
                WHEN @Word = 'Nw'  THEN 'NW'
                WHEN @Word = 'Sw'  THEN 'SW'
                WHEN @Word = 'Ne'  THEN 'NE'
                WHEN @Word = 'Se'  THEN 'SE'
                WHEN @Word = 'Po'  THEN 'PO'
              ELSE @Word
              END 
        SET @ProperCaseText = @ProperCaseText + @Word + @c
        SET @Word = ''                          -- Reset @Word for next word
      END
      SET @i = @i + 1                           -- Increment the counter
  END -- end while

  Return @ProperCaseText
END

go
IF OBJECT_ID('fnConvertToProperCase') IS NOT NULL
    PRINT '<<< CREATED FUNCTION fnConvertToProperCase >>>'
ELSE
    PRINT '<<< FAILED CREATING FUNCTION fnConvertToProperCase >>>'
go


/* 
 * PROCEDURE: usp_ContactMessageTypeCategoryPreferenceDelete 
 */

IF OBJECT_ID('usp_ContactMessageTypeCategoryPreferenceDelete') IS NOT NULL
BEGIN
    DROP PROCEDURE usp_ContactMessageTypeCategoryPreferenceDelete
    PRINT '<<< DROPPED PROCEDURE usp_ContactMessageTypeCategoryPreferenceDelete >>>'
END
go

CREATE PROC [usp_ContactMessageTypeCategoryPreferenceDelete] 
    @ContactKey int,
    @MessageTypeCategoryCode varchar(20)
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	
	BEGIN TRAN

	DELETE
	FROM   [dbo].[ContactMessageTypeCategoryPreference]
	WHERE  [ContactKey] = @ContactKey
	       AND [MessageTypeCategoryCode] = @MessageTypeCategoryCode

	COMMIT
go
IF OBJECT_ID('usp_ContactMessageTypeCategoryPreferenceDelete') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE usp_ContactMessageTypeCategoryPreferenceDelete >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE usp_ContactMessageTypeCategoryPreferenceDelete >>>'
go


/* 
 * PROCEDURE: usp_ContactMessageTypeCategoryPreferenceInsert 
 */

IF OBJECT_ID('usp_ContactMessageTypeCategoryPreferenceInsert') IS NOT NULL
BEGIN
    DROP PROCEDURE usp_ContactMessageTypeCategoryPreferenceInsert
    PRINT '<<< DROPPED PROCEDURE usp_ContactMessageTypeCategoryPreferenceInsert >>>'
END
go

CREATE PROC [usp_ContactMessageTypeCategoryPreferenceInsert] 
    @ContactKey int,
    @MessageTypeCategoryCode varchar(20),
    @ReceiveEmail bit,
    @ReceiveSms bit,
    @ReceivePaper bit,
    @ModifyDate datetime
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	
	BEGIN TRAN
	
	INSERT INTO [dbo].[ContactMessageTypeCategoryPreference] ([ContactKey], [MessageTypeCategoryCode], [ReceiveEmail], [ReceiveSms], [ReceivePaper], [ModifyDate])
	SELECT @ContactKey, @MessageTypeCategoryCode, @ReceiveEmail, @ReceiveSms, @ReceivePaper, @ModifyDate
	
	-- Begin Return Select <- do not remove
	SELECT [ContactKey], [MessageTypeCategoryCode], [ReceiveEmail], [ReceiveSms], [ReceivePaper], [ModifyDate]
	FROM   [dbo].[ContactMessageTypeCategoryPreference]
	WHERE  [ContactKey] = @ContactKey
	       AND [MessageTypeCategoryCode] = @MessageTypeCategoryCode
	-- End Return Select <- do not remove
               
	COMMIT
go
IF OBJECT_ID('usp_ContactMessageTypeCategoryPreferenceInsert') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE usp_ContactMessageTypeCategoryPreferenceInsert >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE usp_ContactMessageTypeCategoryPreferenceInsert >>>'
go


/* 
 * PROCEDURE: usp_ContactMessageTypeCategoryPreferenceSelect 
 */

IF OBJECT_ID('usp_ContactMessageTypeCategoryPreferenceSelect') IS NOT NULL
BEGIN
    DROP PROCEDURE usp_ContactMessageTypeCategoryPreferenceSelect
    PRINT '<<< DROPPED PROCEDURE usp_ContactMessageTypeCategoryPreferenceSelect >>>'
END
go

CREATE PROC [usp_ContactMessageTypeCategoryPreferenceSelect] 
    @ContactKey INT,
    @MessageTypeCategoryCode varchar(20)
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  

	BEGIN TRAN

	SELECT [ContactKey], [MessageTypeCategoryCode], [ReceiveEmail], [ReceiveSms], [ReceivePaper], [ModifyDate] 
	FROM   [dbo].[ContactMessageTypeCategoryPreference] 
	WHERE  ([ContactKey] = @ContactKey OR @ContactKey IS NULL) 
	       AND ([MessageTypeCategoryCode] = @MessageTypeCategoryCode OR @MessageTypeCategoryCode IS NULL) 

	COMMIT
go
IF OBJECT_ID('usp_ContactMessageTypeCategoryPreferenceSelect') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE usp_ContactMessageTypeCategoryPreferenceSelect >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE usp_ContactMessageTypeCategoryPreferenceSelect >>>'
go


/* 
 * PROCEDURE: usp_ContactMessageTypeCategoryPreferenceUpdate 
 */

IF OBJECT_ID('usp_ContactMessageTypeCategoryPreferenceUpdate') IS NOT NULL
BEGIN
    DROP PROCEDURE usp_ContactMessageTypeCategoryPreferenceUpdate
    PRINT '<<< DROPPED PROCEDURE usp_ContactMessageTypeCategoryPreferenceUpdate >>>'
END
go

CREATE PROC [usp_ContactMessageTypeCategoryPreferenceUpdate] 
    @ContactKey int,
    @MessageTypeCategoryCode varchar(20),
    @ReceiveEmail bit,
    @ReceiveSms bit,
    @ReceivePaper bit,
    @ModifyDate datetime
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	
	BEGIN TRAN

	UPDATE [dbo].[ContactMessageTypeCategoryPreference]
	SET    [ContactKey] = @ContactKey, [MessageTypeCategoryCode] = @MessageTypeCategoryCode, [ReceiveEmail] = @ReceiveEmail, [ReceiveSms] = @ReceiveSms, [ReceivePaper] = @ReceivePaper, [ModifyDate] = @ModifyDate
	WHERE  [ContactKey] = @ContactKey
	       AND [MessageTypeCategoryCode] = @MessageTypeCategoryCode
	
	-- Begin Return Select <- do not remove
	SELECT [ContactKey], [MessageTypeCategoryCode], [ReceiveEmail], [ReceiveSms], [ReceivePaper], [ModifyDate]
	FROM   [dbo].[ContactMessageTypeCategoryPreference]
	WHERE  [ContactKey] = @ContactKey
	       AND [MessageTypeCategoryCode] = @MessageTypeCategoryCode	
	-- End Return Select <- do not remove

	COMMIT
go
IF OBJECT_ID('usp_ContactMessageTypeCategoryPreferenceUpdate') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE usp_ContactMessageTypeCategoryPreferenceUpdate >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE usp_ContactMessageTypeCategoryPreferenceUpdate >>>'
go


/* 
 * PROCEDURE: usp_ContactMessageTypePreferenceDelete 
 */

IF OBJECT_ID('usp_ContactMessageTypePreferenceDelete') IS NOT NULL
BEGIN
    DROP PROCEDURE usp_ContactMessageTypePreferenceDelete
    PRINT '<<< DROPPED PROCEDURE usp_ContactMessageTypePreferenceDelete >>>'
END
go

CREATE PROC [usp_ContactMessageTypePreferenceDelete] 
    @ContactKey int,
    @MessageTypeCode varchar(20)
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	
	BEGIN TRAN

	DELETE
	FROM   [dbo].[ContactMessageTypePreference]
	WHERE  [ContactKey] = @ContactKey
	       AND [MessageTypeCode] = @MessageTypeCode

	COMMIT
go
IF OBJECT_ID('usp_ContactMessageTypePreferenceDelete') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE usp_ContactMessageTypePreferenceDelete >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE usp_ContactMessageTypePreferenceDelete >>>'
go


/* 
 * PROCEDURE: usp_ContactMessageTypePreferenceInsert 
 */

IF OBJECT_ID('usp_ContactMessageTypePreferenceInsert') IS NOT NULL
BEGIN
    DROP PROCEDURE usp_ContactMessageTypePreferenceInsert
    PRINT '<<< DROPPED PROCEDURE usp_ContactMessageTypePreferenceInsert >>>'
END
go

CREATE PROC [usp_ContactMessageTypePreferenceInsert] 
    @ContactKey int,
    @MessageTypeCode varchar(20),
    @ReceiveEmail bit,
    @ReceiveSms bit,
    @ReceivePaper bit,
    @ModifyDate datetime
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	
	BEGIN TRAN
	
	INSERT INTO [dbo].[ContactMessageTypePreference] ([ContactKey], [MessageTypeCode], [ReceiveEmail], [ReceiveSms], [ReceivePaper], [ModifyDate])
	SELECT @ContactKey, @MessageTypeCode, @ReceiveEmail, @ReceiveSms, @ReceivePaper, @ModifyDate
	
	-- Begin Return Select <- do not remove
	SELECT [ContactKey], [MessageTypeCode], [ReceiveEmail], [ReceiveSms], [ReceivePaper], [ModifyDate]
	FROM   [dbo].[ContactMessageTypePreference]
	WHERE  [ContactKey] = @ContactKey
	       AND [MessageTypeCode] = @MessageTypeCode
	-- End Return Select <- do not remove
               
	COMMIT
go
IF OBJECT_ID('usp_ContactMessageTypePreferenceInsert') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE usp_ContactMessageTypePreferenceInsert >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE usp_ContactMessageTypePreferenceInsert >>>'
go


/* 
 * PROCEDURE: usp_ContactMessageTypePreferenceSelect 
 */

IF OBJECT_ID('usp_ContactMessageTypePreferenceSelect') IS NOT NULL
BEGIN
    DROP PROCEDURE usp_ContactMessageTypePreferenceSelect
    PRINT '<<< DROPPED PROCEDURE usp_ContactMessageTypePreferenceSelect >>>'
END
go

CREATE PROC [usp_ContactMessageTypePreferenceSelect] 
    @ContactKey INT,
    @MessageTypeCode varchar(20)
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  

	BEGIN TRAN

	SELECT [ContactKey], [MessageTypeCode], [ReceiveEmail], [ReceiveSms], [ReceivePaper], [ModifyDate] 
	FROM   [dbo].[ContactMessageTypePreference] 
	WHERE  ([ContactKey] = @ContactKey OR @ContactKey IS NULL) 
	       AND ([MessageTypeCode] = @MessageTypeCode OR @MessageTypeCode IS NULL) 

	COMMIT
go
IF OBJECT_ID('usp_ContactMessageTypePreferenceSelect') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE usp_ContactMessageTypePreferenceSelect >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE usp_ContactMessageTypePreferenceSelect >>>'
go


/* 
 * PROCEDURE: usp_ContactMessageTypePreferenceUpdate 
 */

IF OBJECT_ID('usp_ContactMessageTypePreferenceUpdate') IS NOT NULL
BEGIN
    DROP PROCEDURE usp_ContactMessageTypePreferenceUpdate
    PRINT '<<< DROPPED PROCEDURE usp_ContactMessageTypePreferenceUpdate >>>'
END
go

CREATE PROC [usp_ContactMessageTypePreferenceUpdate] 
    @ContactKey int,
    @MessageTypeCode varchar(20),
    @ReceiveEmail bit,
    @ReceiveSms bit,
    @ReceivePaper bit,
    @ModifyDate datetime
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	
	BEGIN TRAN

	UPDATE [dbo].[ContactMessageTypePreference]
	SET    [ContactKey] = @ContactKey, [MessageTypeCode] = @MessageTypeCode, [ReceiveEmail] = @ReceiveEmail, [ReceiveSms] = @ReceiveSms, [ReceivePaper] = @ReceivePaper, [ModifyDate] = @ModifyDate
	WHERE  [ContactKey] = @ContactKey
	       AND [MessageTypeCode] = @MessageTypeCode
	
	-- Begin Return Select <- do not remove
	SELECT [ContactKey], [MessageTypeCode], [ReceiveEmail], [ReceiveSms], [ReceivePaper], [ModifyDate]
	FROM   [dbo].[ContactMessageTypePreference]
	WHERE  [ContactKey] = @ContactKey
	       AND [MessageTypeCode] = @MessageTypeCode	
	-- End Return Select <- do not remove

	COMMIT
go
IF OBJECT_ID('usp_ContactMessageTypePreferenceUpdate') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE usp_ContactMessageTypePreferenceUpdate >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE usp_ContactMessageTypePreferenceUpdate >>>'
go


