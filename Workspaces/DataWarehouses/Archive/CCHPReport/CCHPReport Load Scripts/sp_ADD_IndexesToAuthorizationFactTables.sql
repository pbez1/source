USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactAuthorizationTable]    Script Date: 09/16/2009 13:16:58 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToFactAuthorizationTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToFactAuthorizationTable]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactAuthorizationTable]    Script Date: 09/16/2009 13:16:58 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[sp_ADD_IndexesToFactAuthorizationTable]
	
AS

BEGIN


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'CI_tblFactAuthorization_EffectiveDate')
CREATE CLUSTERED INDEX [CI_tblFactAuthorization_EffectiveDate] ON [dbo].[tblFactAuthorization] 
(
	[sysDimCalendarIdEffective] ASC
)
ON [Primary]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_ReferralNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorization_ReferralNumber] ON [dbo].[tblFactAuthorization] 
(
	[txtReferralNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [Primary]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_AuthorizationNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorization_AuthorizationNumber] ON [dbo].[tblFactAuthorization] 
(
	[txtAuthorizationNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [Primary]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_Member')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorization_Member] ON [dbo].[tblFactAuthorization] 
(
	[sysDimMemberID] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [Primary]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_MemberCoverage')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorization_MemberCoverage] ON [dbo].[tblFactAuthorization] 
(
	[sysDimMemberCoverageID] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [Primary]




IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorization_Group] ON [dbo].[tblFactAuthorization] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [Primary]




IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_ProviderReferring')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorization_ProviderReferring] ON [dbo].[tblFactAuthorization] 
(
	[sysDimProviderIdReferring] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [Primary]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]') AND name = N'AI_tblFactAuthorization_ProviderReferTo')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorization_ProviderReferTo] ON [dbo].[tblFactAuthorization] 
(
	[sysDimProviderIdReferTo] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [Primary]





/*  Now we'll index the auth line table  */

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]') AND name = N'CI_tblFactAuthorizationLine_EffectiveDate')
CREATE CLUSTERED INDEX [CI_tblFactAuthorizationLine_EffectiveDate] ON [dbo].[tblFactAuthorizationLine] 
(
	[sysDimCalendarIdEffective] ASC
)
 ON [Primary]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]') AND name = N'AI_tblFactAuthorizationLine_ReferralNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorizationLine_ReferralNumber] ON [dbo].[tblFactAuthorizationLine] 
(
	[txtReferralNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [Primary]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]') AND name = N'AI_tblFactAuthorizationLine_AuthorizationNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorizationLine_AuthorizationNumber] ON [dbo].[tblFactAuthorizationLine] 
(
	[txtAuthorizationNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [Primary]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]') AND name = N'AI_tblFactAuthorizationLine_Member')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorizationLine_Member] ON [dbo].[tblFactAuthorizationLine] 
(
	[sysDimMemberID] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [Primary]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]') AND name = N'AI_tblFactAuthorizationLine_MemberCoverage')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorizationLine_MemberCoverage] ON [dbo].[tblFactAuthorizationLine] 
(
	[sysDimMemberCoverageID] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [Primary]




IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]') AND name = N'AI_tblFactAuthorizationLine_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorizationLine_Group] ON [dbo].[tblFactAuthorizationLine] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [Primary]




IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]') AND name = N'AI_tblFactAuthorizationLine_ProviderReferring')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorizationLine_ProviderReferring] ON [dbo].[tblFactAuthorizationLine] 
(
	[sysDimProviderIdReferring] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [Primary]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]') AND name = N'AI_tblFactAuthorizationLine_ProviderReferTo')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorizationLine_ProviderReferTo] ON [dbo].[tblFactAuthorizationLine] 
(
	[sysDimProviderIdReferTo] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [Primary]





IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]') AND name = N'AI_tblFactAuthorizationLine_ServiceCode')
CREATE NONCLUSTERED INDEX [AI_tblFactAuthorizationLine_ServiceCode] ON [dbo].[tblFactAuthorizationLine] 
(
	[sysDimServiceIdSpecific] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [Primary]




END







