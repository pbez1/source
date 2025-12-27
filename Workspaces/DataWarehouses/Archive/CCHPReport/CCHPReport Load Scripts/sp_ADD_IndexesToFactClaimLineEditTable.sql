USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactClaimLineEditTable]    Script Date: 03/18/2009 11:44:07 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToFactClaimLineEditTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimLineEditTable]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimLineEditTable]
	
AS

BEGIN


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'CI_tblFactClaimLineEdit_ClaimLine')
CREATE CLUSTERED INDEX [CI_tblFactClaimLineEdit_ClaimLine] ON [dbo].[tblFactClaimLineEdit] 
(
	[sysFactClaimLineId] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Edit')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineEdit_Edit] ON [dbo].[tblFactClaimLineEdit] 
(
	[sysDimEditId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineEdit_Group] ON [dbo].[tblFactClaimLineEdit] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Member')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineEdit_Member] ON [dbo].[tblFactClaimLineEdit] 
(
	[sysDimMemberId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Provider')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineEdit_Provider] ON [dbo].[tblFactClaimLineEdit] 
(
	[sysDimProviderId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEdit]') AND name = N'AI_tblFactClaimLineEdit_Vendor')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineEdit_Vendor] ON [dbo].[tblFactClaimLineEdit] 
(
	[sysDimVendorId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]



END








