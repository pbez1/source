USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactBilledPremiumGroupTable]    Script Date: 03/18/2009 11:40:14 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToFactBilledPremiumGroupTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToFactBilledPremiumGroupTable]
-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_ADD_IndexesToFactBilledPremiumGroupTable]
	
AS

BEGIN


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]') AND name = N'CI_tblFactBilledPremiumGroup_CalendarPremium')
CREATE CLUSTERED INDEX [CI_tblFactBilledPremiumGroup_CalendarPremium] ON [dbo].[tblFactBilledPremiumGroup] 
(
	[sysDimCalendarIdPremium] ASC
)
ON [Primary]



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]') AND name = N'AI_tblFactBilledPremiumGroup_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumGroup_Group] ON [dbo].[tblFactBilledPremiumGroup] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId])
WITH (IGNORE_DUP_KEY = OFF) ON [ReportCoreIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroup]') AND name = N'AI_tblFactBilledPremiumGroup_CalendarBilled')
CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumGroup_CalendarBilled] ON [dbo].[tblFactBilledPremiumGroup] 
(
	[sysDimCalendarIdBilled] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF) ON [ReportCoreIndex]


END








