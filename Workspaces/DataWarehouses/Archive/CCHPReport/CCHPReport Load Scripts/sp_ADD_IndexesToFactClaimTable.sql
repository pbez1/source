USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactClaimTable]    Script Date: 03/18/2009 11:32:56 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToFactClaimTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimTable]
-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimTable]
	
AS

BEGIN



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') AND name = N'CI_tblFactClaim_CalendarStart')
CREATE CLUSTERED INDEX [CI_tblFactClaim_CalendarStart] ON [dbo].[tblFactClaim] 
(
	[sysDimCalendarIdStart] ASC
)
WITH (IGNORE_DUP_KEY = OFF)  ON  [Primary]



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') AND name = N'AI_tblFactClaim_txtClaimNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactClaim_txtClaimNumber] ON [dbo].[tblFactClaim] 
(
	[txtClaimNumber] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') AND name = N'AI_tblFactClaim_txtFormattedClaimNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactClaim_txtFormattedClaimNumber] ON [dbo].[tblFactClaim] 
(
	[txtFormattedClaimNumber] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





/************************************************************************************

added 10/28/2009


***********************************************************************************/








IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') AND name = N'AI_tblFactClaim_CalendarEnd')
CREATE NONCLUSTERED INDEX [AI_tblFactClaim_CalendarEnd] ON [dbo].[tblFactClaim] 
(
	[sysDimCalendarIdEnd] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_Diagnosis1')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_Diagnosis1] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisId1] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]




IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_Diagnosis2')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_Diagnosis2] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisId2] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_Diagnosis3')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_Diagnosis3] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisId3] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_Diagnosis4')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_Diagnosis4] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisId4] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_Diagnosis5')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_Diagnosis5] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisId5] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_Diagnosis6')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_Diagnosis6] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisId6] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]




IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_Diagnosis7')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_Diagnosis7] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisId7] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_Diagnosis8')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_Diagnosis8] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisId8] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]






IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_Diagnosis9')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_Diagnosis9] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisId9] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaim]') 

AND name = N'AI_tblFactClaim_DiagnosisAdmit')

CREATE NONCLUSTERED INDEX [AI_tblFactClaim_DiagnosisAdmit] ON [dbo].[tblFactClaim] 
(
	[sysDimDiagnosisIdAdmit] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]






END









