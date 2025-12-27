USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesTotblFactClaimICD9Procedure]    Script Date: 03/18/2009 09:55:36 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesTotblFactClaimICD9Procedure]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesTotblFactClaimICD9Procedure]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO


CREATE PROCEDURE [dbo].[sp_ADD_IndexesTotblFactClaimICD9Procedure]
	
AS

BEGIN



/****** Object:  Index [CI_tblFactClaimICD9Procedure_Claim]    Script Date: 03/11/2009 11:00:52 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]') AND name = N'CI_tblFactClaimICD9Procedure_Claim')

CREATE CLUSTERED INDEX [CI_tblFactClaimICD9Procedure_Claim] ON [dbo].[tblFactClaimICD9Procedure] 
(
	[sysFactClaimId] ASC
)WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]



/****** Object:  Index [AI_tblFactClaimICD9Procedure_Calendar]    Script Date: 03/11/2009 11:00:26 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]') AND name = N'AI_tblFactClaimICD9Procedure_Calendar')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimICD9Procedure_Calendar] ON [dbo].[tblFactClaimICD9Procedure] 
(
	[sysDimCalendarIdICD9Procedure] ASC
)
INCLUDE ( [sysId]) WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]



/****** Object:  Index [AI_tblFactClaimICD9Procedure_ICD9Procedure]    Script Date: 03/11/2009 11:00:30 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimICD9Procedure]') AND name = N'AI_tblFactClaimICD9Procedure_ICD9Procedure')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimICD9Procedure_ICD9Procedure] ON [dbo].[tblFactClaimICD9Procedure] 
(
	[sysDimICD9ProcedureId] ASC
)
INCLUDE ( [sysId]) WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]










END












