/*
 * ER/Studio Data Architect 9.0 SQL Code Generation
 * Company :      PS
 * Project :      CustomerContact.DM1
 * Author :       PS
 *
 * Date Created : Friday, February 10, 2012 08:24:25
 * Target DBMS : Microsoft SQL Server 2005
 */

IF OBJECT_ID('CodeManagement') IS NOT NULL
BEGIN
    DROP TABLE CodeManagement
    PRINT '<<< DROPPED TABLE CodeManagement >>>'
END
go
IF OBJECT_ID('ContactAddress') IS NOT NULL
BEGIN
    DROP TABLE ContactAddress
    PRINT '<<< DROPPED TABLE ContactAddress >>>'
END
go
IF OBJECT_ID('ContactAffiliation') IS NOT NULL
BEGIN
    DROP TABLE ContactAffiliation
    PRINT '<<< DROPPED TABLE ContactAffiliation >>>'
END
go
IF OBJECT_ID('Contact') IS NOT NULL
BEGIN
    DROP TABLE Contact
    PRINT '<<< DROPPED TABLE Contact >>>'
END
go
IF OBJECT_ID('ContactMaster') IS NOT NULL
BEGIN
    DROP TABLE ContactMaster
    PRINT '<<< DROPPED TABLE ContactMaster >>>'
END
go


/* 
 * TABLE: CodeManagement 
 */

CREATE TABLE CodeManagement(
    CodeKey            int             NOT NULL,
    CodeType           varchar(20)     NULL,
    CodeDescription    varchar(100)    NULL,
    CodeSource         varchar(20)     NULL,
    CodeAcronym        varchar(10)     NULL,
    CreateDate         datetime        NULL,
    ModifyDate         datetime        NULL,
    ArchiveDate        datetime        NULL,
    CONSTRAINT PK_CodeManagement PRIMARY KEY CLUSTERED (CodeKey)
)
go



IF OBJECT_ID('CodeManagement') IS NOT NULL
    PRINT '<<< CREATED TABLE CodeManagement >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE CodeManagement >>>'
go

/* 
 * TABLE: Contact 
 */

CREATE TABLE Contact(
    ContactKey                int             NOT NULL,
    ContactMasterKey          int             NOT NULL,
    SourceSystemTypeKey       varchar(20)     NULL,
    SourceSystemID            varchar(20)     NULL,
    UniversalID               varchar(20)     NULL,
    ContactName               varchar(100)    NULL,
    ContactStatus             varchar(20)     NULL,
    ContactRelation           varchar(100)    NULL,
    FirstName                 varchar(50)     NULL,
    LastName                  varchar(50)     NULL,
    MiddleName                varchar(50)     NULL,
    BirthDate                 datetime        NULL,
    Gender                    char(1)         NULL,
    Prefix                    varchar(20)     NULL,
    Suffix                    varchar(20)     NULL,
    Phone                     varchar(50)     NULL,
    CellPhone                 varchar(50)     NULL,
    Fax                       char(10)        NULL,
    Email                     varchar(50)     NULL,
    PreferredLanguage         varchar(20)     NULL,
    PrimaryMedicalCoverage    varchar(20)     NULL,
    PrimaryDentalCoverage     varchar(20)     NULL,
    BusinessLine              varchar(20)     NULL,
    ModifyDate                datetime        NULL,
    CONSTRAINT PK_Contact PRIMARY KEY CLUSTERED (ContactKey, ContactMasterKey)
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
    ContactKey          int             NOT NULL,
    ContactMasterKey    int             NOT NULL,
    AddressTypeKey      int             NOT NULL,
    Address1            varchar(100)    NULL,
    Address2            varchar(100)    NULL,
    Address3            varchar(100)    NULL,
    City                varchar(30)     NULL,
    State               char(2)         NULL,
    StateName           varchar(30)     NULL,
    Zip                 varchar(20)     NULL,
    Phone               varchar(20)     NULL,
    PhoneExt            varchar(10)     NULL,
    Fax                 varchar(20)     NULL,
    FaxExt              varchar(10)     NULL,
    Email               varchar(50)     NULL,
    County              varchar(20)     NULL,
    CountyName          varchar(100)    NULL,
    Country             varchar(20)     NULL,
    ModifyDate          datetime        NULL,
    CONSTRAINT PK_ContactAddress PRIMARY KEY CLUSTERED (ContactKey, ContactMasterKey, AddressTypeKey)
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
    ContactMasterKey      int            NOT NULL,
    AffiliationTypeKey    varchar(20)    NOT NULL,
    AffiliationID         varchar(20)    NULL,
    AffiliationName       varchar(50)    NULL,
    FirstName             varchar(30)    NULL,
    LastName              varchar(30)    NULL,
    MiddleName            varchar(30)    NULL,
    BirthDate             datetime       NULL,
    Gender                char(1)        NULL,
    BusinessLine          varchar(20)    NULL,
    ModifyDate            datetime       NULL,
    CONSTRAINT PK_ContactAffiliation PRIMARY KEY CLUSTERED (ContactKey, ContactMasterKey, AffiliationTypeKey)
)
go



IF OBJECT_ID('ContactAffiliation') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactAffiliation >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactAffiliation >>>'
go

/* 
 * TABLE: ContactMaster 
 */

CREATE TABLE ContactMaster(
    ContactMasterKey    int             NOT NULL,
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
    Phone               varchar(50)     NULL,
    MobilePhone         varchar(50)     NULL,
    Fax                 char(10)        NULL,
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
    CONSTRAINT PK_ContactMaster PRIMARY KEY CLUSTERED (ContactMasterKey)
)
go



IF OBJECT_ID('ContactMaster') IS NOT NULL
    PRINT '<<< CREATED TABLE ContactMaster >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE ContactMaster >>>'
go

/* 
 * TABLE: Contact 
 */

ALTER TABLE Contact ADD CONSTRAINT FK_Contact_ContactMaster_ContactMasterKey 
    FOREIGN KEY (ContactMasterKey)
    REFERENCES ContactMaster(ContactMasterKey)
go


/* 
 * TABLE: ContactAddress 
 */

ALTER TABLE ContactAddress ADD CONSTRAINT RefContact32 
    FOREIGN KEY (ContactKey, ContactMasterKey)
    REFERENCES Contact(ContactKey, ContactMasterKey)
go


/* 
 * TABLE: ContactAffiliation 
 */

ALTER TABLE ContactAffiliation ADD CONSTRAINT RefContact33 
    FOREIGN KEY (ContactKey, ContactMasterKey)
    REFERENCES Contact(ContactKey, ContactMasterKey)
go


