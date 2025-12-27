USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactClaimLineModifierTable]    Script Date: 03/18/2009 11:45:05 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToFactClaimLineModifierTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimLineModifierTable]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO


CREATE PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimLineModifierTable]
	
AS

BEGIN



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'CI_tblFactClaimLineModifier_ClaimLine')
CREATE CLUSTERED INDEX [CI_tblFactClaimLineModifier_ClaimLine] ON [dbo].[tblFactClaimLineModifier] 
(
	[sysFactClaimLineId] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineModifier_Group] ON [dbo].[tblFactClaimLineModifier] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Member')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineModifier_Member] ON [dbo].[tblFactClaimLineModifier] 
(
	[sysDimMemberId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Modifier')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineModifier_Modifier] ON [dbo].[tblFactClaimLineModifier] 
(
	[sysDimModifierId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Provider')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineModifier_Provider] ON [dbo].[tblFactClaimLineModifier] 
(
	[sysDimProviderId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifier]') AND name = N'AI_tblFactClaimLineModifier_Vendor')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineModifier_Vendor] ON [dbo].[tblFactClaimLineModifier] 
(
	[sysDimVendorId] ASC
)
INCLUDE ( [sysId],
[sysFactClaimLineId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportClaimIndex]



END









