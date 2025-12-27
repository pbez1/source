USE HPXR
GO

IF OBJECT_ID('dbo.CASETRAKKER_CONTACT_EVENT') IS NOT NULL
	DROP TABLE dbo.CASETRAKKER_CONTACT_EVENT
go
CREATE TABLE dbo.CASETRAKKER_CONTACT_EVENT
(
	EVENT_KEY bigint NOT NULL
	,EVENT_ID varchar(40) NOT NULL
	,CODE_ID varchar(40) NOT NULL
	,STATUS_VALUE varchar(20) NULL
	,MEM_ID varchar(40) NULL
	,MEM_NAME varchar(75) NULL
	,SUB_ID varchar(40) NULL
	,MEM_SFX_CHAR varchar(10) NULL
	,MEM_SFX_INT int NULL
	,MEM_FIRST_NAME varchar(25) NULL
	,MEM_LAST_NAME varchar(25) NULL
	,MEM_MIDDLE_INIT varchar(25) NULL
	,NTYPE_ID varchar(40) NULL
	,NTYPE_NAME varchar(40) NULL
	,PTYPE_ID varchar(40) NULL
	,PTYPE_NAME varchar(40) NULL
	,PTYPE_VALUE varchar(20) NULL
	,PTYPE_DESC varchar(40) NULL
	,CREATE_DT datetime NULL
	,MODIFY_DT datetime NULL
	,MEM_KEY integer NULL
	,CREATE_DT_KEY integer NULL
	,MODIFY_DT_KEY integer NULL
	,INS_AUDIT_KEY  integer  NOT NULL 
	,UPD_AUDIT_KEY  integer  NOT NULL 
	,CONSTRAINT PK_CASETRAKKER_CONTACT_EVENT PRIMARY KEY (EVENT_KEY ASC)
)
go

CREATE UNIQUE INDEX AK_CASETRAKKER_CONTACT_EVENT ON dbo.CASETRAKKER_CONTACT_EVENT
(
	EVENT_ID  ASC,
	CODE_ID  ASC
)
go

IF OBJECT_ID('dbo.CASETRAKKER_RELATIONS') IS NOT NULL
	DROP TABLE dbo.CASETRAKKER_RELATIONS
go
CREATE TABLE dbo.CASETRAKKER_RELATIONS
(
	EVENT_ID varchar(40) NOT NULL		--ct_note.ct_id
	,REL_ID varchar(40) NOT NULL		--ct_entit.ct_id
	,REL_TYPE_ID varchar(40) NOT NULL	--ct_type.ct_id
	,REL_TYPE varchar(40) NOT NULL		--ct_entit <==> ct_type.name
	,REL_SUBTYPE varchar(40) NOT NULL	--ct_rstor <==> ct_type.name
	,REL_VALUE varchar(20) NULL			--ct_entit.entity_tag
	,REL_NAME VARCHAR(65) NULL			--ct_entit.name
	,REL_FIRST_NAME VARCHAR(25) NULL	--ct_entit.first_name
	,REL_LAST_NAME VARCHAR(25) NULL		--ct_entit.last_name
	,REL_MIDDLE_INIT VARCHAR(25) NULL	--ct_entit.middle_initial
	,REL_COMPANY VARCHAR(40) NULL		--ct_entit.company
	,REL_NPI VARCHAR(40) NULL			--ct_entit.company
	,REL_ROLE VARCHAR(40) NULL			--ct_entit.title
	,REL_STATUS VARCHAR(40) NULL		--ct_entit.country
	,REL_SSN VARCHAR(40) NULL			--ct_entit.salutation
	,REL_PROVIDER_TYPE VARCHAR(40) NULL	--ct_entit.salutation
	,REL_GENDER VARCHAR(10) NULL		--ct_entit.honorific 
	,REL_EFF_DT DATETIME NULL			--ct_entit.honorific 
	,REL_TERM_DT DATETIME NULL			--ct_entit.suffix 
	,REL_ADDR_1 VARCHAR(40) NULL		--ct_entit.address1
	,REL_ADDR_2 VARCHAR(40) NULL		--ct_entit.address2
	,REL_CITY VARCHAR(30) NULL			--ct_entit.city
	,REL_STATE VARCHAR(20) NULL			--ct_entit.state
	,REL_ZIPCODE VARCHAR(20) NULL		--ct_entit.zip
	,REL_COUNTY VARCHAR(40) NULL		--ct_entit.country 
	,REL_PHONE_MAIN VARCHAR(30) NULL	--ct_entit.main_phone
	,REL_FAX_MAIN VARCHAR(20) NULL		--ct_entit.main_fax
	,REL_EMAIL_WEB VARCHAR(255) NULL		--ct_entit.e_mail
	,REL_CREATE_DT DATETIME NULL		--ct_entit.ct_create
	,REL_UPDATE_DT DATETIME NULL		--ct_entit.ct_update
	,REL_ENTITY_ID VARCHAR(40) NULL		--ct_entit.unique_key AS entity_id
	,INS_AUDIT_KEY  integer  NOT NULL 
	,UPD_AUDIT_KEY  integer  NOT NULL 
	,CONSTRAINT PK_CASETRAKKER_RELATIONS PRIMARY KEY (EVENT_ID ASC,REL_ID ASC,REL_TYPE_ID ASC)
)
go


-- ** CaseTrakker Custom Field Definitions and Required Columns **
--ct_entit.company
--	When not like Provider% Then Company
--	When like Provider% Then NPI
--	Else NULL
--	Fields: NPI, Company
--ct_entit.honorific
--	When Member% Then Gender
--	When Provider% Then EffectiveDate
--	Else NULL
--	Fields: Gender, EffectiveDate
--ct_entit.country
--	When like Member% Or (like Provider% AND <> 'Provider Delegate%') Then County
--	When like PacificSource% AND like SBA% Then Status
--	Else NULL
--	Fields: County, Status
--ct_entit.salutation
--	When like Member% Then SSN
--	When = Provider Then ProviderType
--	Else NULL
--	Fields: SSN, ProviderType
--ct_entit.suffix
--	When = Provider Then TermDate
--	Else NULL
--	Fields: TermDate
--ct_entit.title
--	When like Member% Then MaritalStatus
--	When = 'PacificSource Staff' OR 'SBA Staff' Then Role
--	Else NULL
--	Fields: MaritalStatus,Role
