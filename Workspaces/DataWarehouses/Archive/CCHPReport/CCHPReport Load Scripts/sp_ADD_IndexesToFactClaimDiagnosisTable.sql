USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactClaimDiagnosisTable]    Script Date: 03/18/2009 11:41:25 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToFactClaimDiagnosisTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimDiagnosisTable]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimDiagnosisTable]
	
AS

BEGIN




IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'CI_tblFactClaimDiagnosis_Claim')
CREATE CLUSTERED INDEX [CI_tblFactClaimDiagnosis_Claim] ON [dbo].[tblFactClaimDiagnosis] 
(
	[sysFactClaimId] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimDiagnosis] ON [dbo].[tblFactClaimDiagnosis] 
(
	[sysDimVendorId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Diagnosis')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimDiagnosis_Diagnosis] ON [dbo].[tblFactClaimDiagnosis] 
(
	[sysDimDiagnosisId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_DiagnosisFunction')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimDiagnosis_DiagnosisFunction] ON [dbo].[tblFactClaimDiagnosis] 
(
	[sysDimDiagnosisFunctionId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimDiagnosis_Group] ON [dbo].[tblFactClaimDiagnosis] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Member')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimDiagnosis_Member] ON [dbo].[tblFactClaimDiagnosis] 
(
	[sysDimMemberId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Provider')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimDiagnosis_Provider] ON [dbo].[tblFactClaimDiagnosis] 
(
	[sysDimProviderId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosis]') AND name = N'AI_tblFactClaimDiagnosis_Vendor')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimDiagnosis_Vendor] ON [dbo].[tblFactClaimDiagnosis] 
(
	[sysDimVendorId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]



END








