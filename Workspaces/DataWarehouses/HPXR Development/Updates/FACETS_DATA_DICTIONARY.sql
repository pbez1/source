
-- Creating Main Facets DD Table in HPXR
-- =====================================

USE HPXR
GO

IF OBJECT_ID('dbo.FACETS_DATA_DICTIONARY') IS NOT NULL Drop Table dbo.FACETS_DATA_DICTIONARY
GO

Create Table dbo.FACETS_DATA_DICTIONARY
(
SUBJECT_AREA_CD char(4) Not Null
,SUBJECT_AREA_DESC varchar(100) Not Null
,RELEASE_NUM varchar(50) Not Null
,TABLE_NAME varchar(100) Not Null
,TABLE_DESC varchar(1000) Not Null
,COLUMN_NAME varchar(100) Not Null
,COLUMN_SEQ_NUM int Not Null
,COLUMN_DESC varchar(500) Not Null
,COLUMN_HELP_DEF varchar(1000) Not Null
,COLUMN_DATA_DEF varchar(1000) Not Null
,COLUMN_DATA_TYPE varchar(50) Not Null
,COLUMN_DATA_ATTRIBUTE varchar(50) Not Null
--,COLUMN_REQUIRED_IND varchar(500) Not Null
--,COLUMN_FOREIGN_KEY_IND varchar(50) Not Null
--,COLUMN_PRIMARY_KEY_IND varchar(50) Not Null
,COLUMN_REQUIRED_IND char(1) Not Null
,COLUMN_FOREIGN_KEY_IND char(1) Not Null
,COLUMN_PRIMARY_KEY_IND char(1) Not Null
,COLUMN_VALUE varchar(50) Not Null
,COLUMN_VALUE_DESC varchar(500) Not Null
,COLUMN_LAST_UPDATE_DT datetime Null
)
GO

-- Testing
--Select * From dbo.FACETS_DATA_DICTIONARY

-- Creating Stage Tables
-- =====================

USE HPXR_STAGE
GO

IF OBJECT_ID('stage.FACETS_DD_VALUES') IS NOT NULL Drop Table stage.FACETS_DD_VALUES
IF OBJECT_ID('stage.FACETS_DD_MAIN') IS NOT NULL Drop Table stage.FACETS_DD_MAIN
IF OBJECT_ID('stage.FACETS_DD_SUBJECT_AREAS') IS NOT NULL Drop Table stage.FACETS_DD_SUBJECT_AREAS
IF OBJECT_ID('stage.FACETS_DD_TABLE_DESC') IS NOT NULL Drop Table stage.FACETS_DD_TABLE_DESC
GO

CREATE TABLE stage.FACETS_DD_VALUES
(
    [Functional_Area] nvarchar(4),
    [TableName]       nvarchar(30),
    [ColumnName]          nvarchar(30),
    [Value]           nvarchar(15),
    [Description]     nvarchar(90),
    [Release]         nvarchar(5),
    [Userid]          nvarchar(8),
    [Last_Update]     datetime
)
GO

CREATE TABLE stage.FACETS_DD_MAIN
(
    Functional_Area nvarchar(4),
    [TableName]       nvarchar(30),
    [ColumnName]        nvarchar(30),
    Column_SeqNo    float,
    Logical_Desc    nvarchar(70),
    [Definition]  ntext,
    Def_Disp        ntext,
    PD_Definition   ntext,
    Data_Type       nvarchar(15),
    Data_Attributes nvarchar(15),
    Sybase_Update   datetime,
    [Required]        nvarchar(1),
    Foreign_Key     bit NOT NULL,
    Primary_Key     bit NOT NULL,
    GUI_Name        nvarchar(70),
    GUI_Control     nvarchar(70),
    Default_Value   nvarchar(70),
    Edit_Criteria   ntext,
    Related_Field   nvarchar(30),
    ViewColumnName  nvarchar(30),
    Release         nvarchar(8),
    Note            ntext,
    FormerRelease   nvarchar(8),
    FormerTable     nvarchar(30),
    FormerName      nvarchar(30),
    Userid          nvarchar(8),
    Last_Update     datetime
)
GO

CREATE TABLE stage.FACETS_DD_SUBJECT_AREAS
(
    Functional_Area nvarchar(4),
    Functional_Desc        nvarchar(50)
)
GO

CREATE TABLE stage.FACETS_DD_TABLE_DESC
(
    Functional_Area nvarchar(4),
    [TableName]       nvarchar(30),
    [Description]   ntext,
    Logical_Name    nvarchar(70),
    View_Name       nvarchar(30),
    Auditing        bit NOT NULL,
    Release         nvarchar(8),
    Userid          nvarchar(8),
    Last_Update     datetime
)
GO





