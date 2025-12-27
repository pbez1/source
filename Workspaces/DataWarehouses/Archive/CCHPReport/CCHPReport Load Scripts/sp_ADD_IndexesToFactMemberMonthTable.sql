USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactMemberMonthTable]    Script Date: 03/18/2009 11:35:08 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToFactMemberMonthTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToFactMemberMonthTable]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_ADD_IndexesToFactMemberMonthTable]
	
AS

BEGIN



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'CI_tblFactMemberMonth_CalendarDayKey')
CREATE CLUSTERED INDEX [CI_tblFactMemberMonth_CalendarDayKey] ON [dbo].[tblFactMemberMonth] 
(
	[sysDimCalendarIdDayKey] ASC
)
WITH (IGNORE_DUP_KEY = OFF)  ON  [Primary]



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Member')
CREATE NONCLUSTERED INDEX [AI_tblFactMemberMonth_Member] ON [dbo].[tblFactMemberMonth] 
(
	[sysdimMemberId] ASC
)
INCLUDE ( [sysId])
WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex] 



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_BenefitPlan')
CREATE NONCLUSTERED INDEX [AI_tblFactMemberMonth_BenefitPlan] ON [dbo].[tblFactMemberMonth] 
(
	[sysDimBenefitPlanId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactMemberMonth_Group] ON [dbo].[tblFactMemberMonth] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Relationship')
CREATE NONCLUSTERED INDEX [AI_tblFactMemberMonth_Relationship] ON [dbo].[tblFactMemberMonth] 
(
	[sysDimRelationshipId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Source')
CREATE NONCLUSTERED INDEX [AI_tblFactMemberMonth_Source] ON [dbo].[tblFactMemberMonth] 
(
	[sysDimSourceId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_SourceActual')
CREATE NONCLUSTERED INDEX [AI_tblFactMemberMonth_SourceActual] ON [dbo].[tblFactMemberMonth] 
(
	[sysDimSourceIdActual] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonth]') AND name = N'AI_tblFactMemberMonth_Tier')
CREATE NONCLUSTERED INDEX [AI_tblFactMemberMonth_Tier] ON [dbo].[tblFactMemberMonth] 
(
	[sysDimTierId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]




END








