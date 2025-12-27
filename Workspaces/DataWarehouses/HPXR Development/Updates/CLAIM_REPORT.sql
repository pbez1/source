
/*

Script: CLAIM_REPORT.SQL
Developer:  Jody Pilsworth
Date:  8/30/2013

Purpose:  Script to load/update the claims with procedure base reporting categories as extracted from Patrick, AUA

*/

Use HPXR
GO

IF OBJECT_ID('dbo.CLAIM_REPORT') IS NOT NULL Drop Table dbo.CLAIM_REPORT;
GO
CREATE TABLE dbo.CLAIM_REPORT
(
	[CLAIM_ID] [varchar](20) NOT NULL,
	[CLAIM_NUM] [int] NOT NULL,
	[CLAIM_KEY] [int] NOT NULL,
	[CLAIM_TYPE_CD] [varchar](10) NOT NULL,
	[CLAIM_TYPE_DESC] [varchar](100) NULL,
	[CLAIM_PROC_LEVEL_1] [varchar](100) NULL,
	[CLAIM_PROC_LEVEL_2] [varchar](100) NULL,
	[CLAIM_PROC_LEVEL_3] [varchar](100) NULL,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
	CONSTRAINT [CLAIM_REPORT_PK] PRIMARY KEY CLUSTERED 
	(
		[CLAIM_ID] ASC,
		[CLAIM_NUM] ASC
	)
)
GO

IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX01_CLAIM_REPORT')
    DROP INDEX IX01_CLAIM_REPORT ON dbo.CLAIM_REPORT;
GO
CREATE INDEX IX01_CLAIM_REPORT ON dbo.CLAIM_REPORT (CLAIM_KEY); 
GO


-- Testing:  
-- Select Top 500 * From dbo.CLAIM_REPORT
-- Select CLAIM_TYPE_CD,CLAIM_TYPE_DESC,Count(*) From dbo.CLAIM_REPORT Group By CLAIM_TYPE_CD,CLAIM_TYPE_DESC

-- Truncate Table dbo.CLAIM_REPORT