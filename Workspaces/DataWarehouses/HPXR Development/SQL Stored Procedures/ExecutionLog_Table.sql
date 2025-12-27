
/**************************************** 
ExecutionLog table
****************************************/

USE admin;
GO

IF OBJECT_ID('dbo.ExecutionLog', N'U') IS NOT NULL DROP TABLE dbo.ExecutionLog;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
GO

CREATE TABLE dbo.ExecutionLog(
	ExecutionLogID int IDENTITY(1,1) NOT NULL,
	EventTimestamp datetime2(7) NOT NULL
		CONSTRAINT DF_ExecutionLog_EventTimestamp DEFAULT SYSDATETIME(),
	DatabaseName varchar(128) NOT NULL,
	SchemaName varchar(128) NOT NULL,
	ExecutableName varchar(128) NOT NULL,
	ExecutableType char(4) NOT NULL,
	EventDescription varchar(max) NOT NULL,
	SessionID int NOT NULL
		CONSTRAINT DF_ExecutionLog_SessionID DEFAULT @@SPID,
	UserName nvarchar(128) NOT NULL
		CONSTRAINT DF_ExecutionLog_UserName DEFAULT SUSER_SNAME(),
	RowsAffected int NULL,
 CONSTRAINT PK_ExecutionLog PRIMARY KEY CLUSTERED
	( ExecutionLogID ASC ));
GO

ALTER TABLE dbo.ExecutionLog WITH CHECK
	ADD CONSTRAINT CK_ExecutionLog_ExecutableType
	CHECK  (ExecutableType IN ('PROC','SSIS'));
GO

