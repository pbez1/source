
-- ===================================================================
-- HPXR Schema Update script: CCS1913_ContactGroup.SQL
-- Purpose: To add Employer Group Contact data to CustomerContact to support ECS;
--			Changing the UniversalID, Email and SourceSystemID field size
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	5/9/2013		Created
-- Pilsworth	6/7/2013		Changing the UniversalID, Email and SourceSystemID field size to 100 to accomodate Emails;
--								Added ContactGroup.ContactGroupStatus to reflect the Facets system status of the group/subgroup
-- Pilsworth	6/10/2013		Changing the UniversalID field size to 100 for ContactAddress and ContactAffiliation for consistency
--
-- ===================================================================


USE CustomerContact
GO

IF OBJECT_ID('CustomerContact.dbo.ContactGroup') IS NOT NULL Drop Table CustomerContact.dbo.ContactGroup
GO
CREATE TABLE dbo.ContactGroup
(
    ContactKey                 int             NOT NULL,
    GroupSystemKey                   int             NOT NULL,
    SubgroupSystemKey                 int             NOT NULL,
    GroupSubgroupContact       varchar(10)     NOT NULL,
    ContactGroupStatus       varchar(20)     NOT NULL,
    RoleTypeDescription        varchar(100)    NULL,
    RoleDescription            varchar(100)    NULL,
    GroupID                    varchar(20)     NOT NULL,
    GroupName                  varchar(100)    NOT NULL,
    GroupSubscriberCount       int             NULL,
    GroupDependentCount        int             NULL,
    SubgroupID                 varchar(20)     NULL,
    SubgroupName               varchar(100)    NULL,
    SubgroupSubscriberCount    int             NULL,
    SubgroupDependentCount     int             NULL,
    BusinessLine               varchar(100)    NULL,
    GroupSizeID                varchar(20)     NULL,
    GroupSizeDescription       varchar(50)     NULL,
    OperatingState             char(2)         NULL,
    OperatingStateName         varchar(30)     NULL,
    ModifyDate                 datetime        NOT NULL,
    CONSTRAINT PK_ContactGroup PRIMARY KEY NONCLUSTERED (ContactKey, GroupSystemKey, SubgroupSystemKey), 
    CONSTRAINT FK_ContactGroup_ContactKey FOREIGN KEY (ContactKey)
    REFERENCES dbo.Contact(ContactKey)
)
GO

Alter Table dbo.ContactMaster
Alter Column UniversalID varchar(100) null
GO

Alter Table dbo.Contact
Alter Column UniversalID varchar(100) null
GO

Alter Table dbo.Contact
Alter Column SourceSystemID varchar(100) null
GO

Alter Table dbo.Contact
Alter Column Email varchar(100) null
GO

Alter Table dbo.ContactAddress
Alter Column UniversalID varchar(100) null
GO

Alter Table dbo.ContactAffiliation
Alter Column UniversalID varchar(100) null
GO
