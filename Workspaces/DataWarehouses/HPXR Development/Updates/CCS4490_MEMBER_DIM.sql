
/*

Script:  CCS4490_MEMBER_DIM.sql
Developer:  Jody Pilsworth
Date: 5/26/2015

Description: Script for adding new Attachment Fields to MEMBER_DIM HPXR table
				* Pregnancy Due Date
				* Also adding small outrigger table to house multiple Pregnancy Due Dates by member

Ticket:  CCS#4490

Update Log:
Change Date		Developer			Change description
-------------------------------------------------------------------------------
05/26/2015		Jody Pilsworth		Created


*/

USE HPXR
GO

-- Adding Current/Last Known Pregnancy Due Date
ALTER TABLE HPXR.dbo.MEMBER_DIM
ADD PREG_DUE_DT DATETIME NULL
GO


-- Adding Outrigger Table for Pregnancy Due Dates sourced from Facets Attachment Data
-- ==================================================================================

/*********************************************
	STEP 1: Drop tables/views if they exist
**********************************************/

/*
IF OBJECT_ID('dbo.MEMBER_PREGNANCY', 'U') IS NOT NULL
DROP TABLE dbo.MEMBER_PREGNANCY
GO
*/

IF OBJECT_ID('dbo.MEMBER_ATTACHMENT', 'U') IS NOT NULL
DROP TABLE dbo.MEMBER_ATTACHMENT
GO

/*********************************************
	STEP 2: Create New Tables
**********************************************/

/*
CREATE TABLE dbo.MEMBER_PREGNANCY_DUEDATE
(
	MEM_PREG_KEY BIGINT NOT NULL,
	MEM_KEY BIGINT NOT NULL,
	PREG_DUE_DT DATETIME NOT NULL,
	PREG_DUE_DT_KEY BIGINT NOT NULL,
	--CURRENT_IND CHAR(1) NOT NULL,	-- Y/N reflecting whether Due Date is in the present/future or past, tied to ETL run
    INS_AUDIT_KEY BIGINT NOT NULL,
    UPD_AUDIT_KEY BIGINT NOT NULL,
    CONSTRAINT PK_MEMBER_PREGNANCY_DUEDATE PRIMARY KEY NONCLUSTERED (MEM_PREG_KEY)
)
GO

-- Create Alternate Key to limit bad Facets data (oh no that never happens!)
CREATE UNIQUE NONCLUSTERED INDEX AK_MEMBER_PREGNANCY_DUEDATE
ON dbo.MEMBER_PREGNANCY_DUEDATE 
(
	MEM_KEY ASC,
	PREG_DUE_DT_KEY ASC
)
GO
*/

CREATE TABLE dbo.MEMBER_ATTACHMENT
(
	MEM_ATTACH_KEY BIGINT NOT NULL,
	MEM_KEY INT NOT NULL,
	ATTACH_SOURCE_ID DATETIME NOT NULL,
	ATTACH_TARGET_ID DATETIME NOT NULL,
	ATTACH_STYLE_CD	VARCHAR(20) NULL,
	ATTACH_STYLE_DESC VARCHAR(100) NULL,
	ATTACH_TEXT1 VARCHAR(100) NULL,
	ATTACH_TEXT2 VARCHAR(100) NULL,
	ATTACH_TEXT3 VARCHAR(100) NULL,
	ATTACH_NUM1 INTEGER NULL,
	ATTACH_NUM2 INTEGER NULL,
	ATTACH_NUM3 INTEGER NULL,
	ATTACH_MONEY1 MONEY NULL,
	ATTACH_MONEY2 MONEY NULL,
	ATTACH_MONEY3 MONEY NULL,
	ATTACH_DT1 DATETIME NULL,
	ATTACH_DT2 DATETIME NULL,
	ATTACH_DT3 DATETIME NULL,
    INS_AUDIT_KEY BIGINT NOT NULL,
    UPD_AUDIT_KEY BIGINT NOT NULL,
    CONSTRAINT PK_MEMBER_ATTACHMENT PRIMARY KEY NONCLUSTERED (MEM_ATTACH_KEY)
)
GO

-- Create Alternate Key to limit bad Facets data (oh no that never happens!)
CREATE UNIQUE NONCLUSTERED INDEX AK_MEMBER_ATTACHMENT
ON dbo.MEMBER_ATTACHMENT 
(
	MEM_KEY ASC,
	ATTACH_STYLE_CD ASC,
	ATTACH_TARGET_ID ASC
)
GO

/*

-- Testing:

Select * From dbo.MEMBER_ATTACHMENT 

Select PREG_DUE_DT,*
From HPXR.dbo.MEMBER_DIM
Where PREG_DUE_DT is not null

*/