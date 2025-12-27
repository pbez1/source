use HPXR_STAGE
GO

DROP TABLE stage.MedicareServiceAreaMapping
GO

CREATE TABLE stage.MedicareServiceAreaMapping
(
ID int not null
,MUID uniqueidentifier not null
,VersionName nvarchar(50) not null
,VersionNumber int not null
,VersionFlag nvarchar(50) null
,Name nvarchar(250) null
,Code nvarchar(250) not null
,ChangeTrackingMask int not null
,[County Code] nvarchar(3) null
,[County Name] nvarchar(30) null
,[State Code] nvarchar(2) null
,[State Name] nvarchar(30) null
,[Service Area_Code] nvarchar(250) null
,[Service Area_Name] nvarchar(250) null
,[Service Area_ID] int null
,[Effective Date] datetime2(3) null
,[Expiration Date] datetime2(3) null
,EnterDateTime datetime2(3) not null
,EnterUserName nvarchar(100) null
,EnterVersionNumber int null
,LastChgDateTime datetime2(3) not null
,LastChgUserName nvarchar(100) null
,LastChgVersionNumber int null
,ValidationStatus nvarchar(250) null
)
GO