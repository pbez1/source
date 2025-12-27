USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactClaimLineDiagnosisTable]    Script Date: 03/18/2009 11:43:14 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToFactClaimLineDiagnosisTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimLineDiagnosisTable]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO


CREATE PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimLineDiagnosisTable]
	
AS

BEGIN



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'CI_tblFactClaimLineDiagnosis_ClaimLine')
CREATE CLUSTERED INDEX [CI_tblFactClaimLineDiagnosis_ClaimLine] ON [dbo].[tblFactClaimLineDiagnosis] 
(
	[sysFactClaimLineId] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Diagnosis')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineDiagnosis_Diagnosis] ON [dbo].[tblFactClaimLineDiagnosis] 
(
	[sysDimDiagnosisId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_DiagnosisFunction')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineDiagnosis_DiagnosisFunction] ON [dbo].[tblFactClaimLineDiagnosis] 
(
	[sysDimDiagnosisFunctionId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineDiagnosis_Group] ON [dbo].[tblFactClaimLineDiagnosis] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Member')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineDiagnosis_Member] ON [dbo].[tblFactClaimLineDiagnosis] 
(
	[sysDimMemberId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Provider')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineDiagnosis_Provider] ON [dbo].[tblFactClaimLineDiagnosis] 
(
	[sysDimProviderId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosis]') AND name = N'AI_tblFactClaimLineDiagnosis_Vendor')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineDiagnosis_Vendor] ON [dbo].[tblFactClaimLineDiagnosis] 
(
	[sysDimVendorId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]



END









