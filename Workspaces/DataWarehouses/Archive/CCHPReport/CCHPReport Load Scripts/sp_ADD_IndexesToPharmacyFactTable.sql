USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToPharmacyFactTable]    Script Date: 03/18/2009 09:54:32 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToPharmacyFactTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToPharmacyFactTable]

GO
-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================


CREATE PROCEDURE [dbo].[sp_ADD_IndexesToPharmacyFactTable]
	
AS

BEGIN




/****** Object:  Index [AI_tblFactPharmacyClaim_CalendarBilling]    Script Date: 03/09/2009 11:38:49 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') 
AND name = N'CI_tblFactPharmacyClaim_CalendarFilled')
CREATE CLUSTERED INDEX [CI_tblFactPharmacyClaim_CalendarFilled] ON [dbo].[tblFactPharmacyClaim] 
(
	[sysDimCalendarIdFilled] ASC
)
WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [Primary]







/****** Object:  Index [AI_tblFactPharmacyClaim_NDCNumber]    Script Date: 03/09/2009 11:38:49 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') 
AND name = N'AI_tblFactPharmacyClaim_NDCNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactPharmacyClaim_NDCNumber] ON [dbo].[tblFactPharmacyClaim] 
(
	[sysDimRxNDCNumberId] ASC
)
INCLUDE ( [sysId]) WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]



/****** Object:  Index [AI_tblFactPharmacyClaim_Pharmacy]    Script Date: 03/09/2009 11:38:49 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') 
AND name = N'AI_tblFactPharmacyClaim_Pharmacy')
CREATE NONCLUSTERED INDEX [AI_tblFactPharmacyClaim_Pharmacy] ON [dbo].[tblFactPharmacyClaim] 
(
	[sysDimRxPharmacyId] ASC
)
INCLUDE ( [sysId]) WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]



/****** Object:  Index [AI_tblFactPharmacyClaim_Member]    Script Date: 03/09/2009 11:38:49 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') 
AND name = N'AI_tblFactPharmacyClaim_Member')
CREATE NONCLUSTERED INDEX [AI_tblFactPharmacyClaim_Member] ON [dbo].[tblFactPharmacyClaim] 
(
	[sysDimMemberId] ASC
)
INCLUDE ( [sysId]) WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]


/****** Object:  Index [AI_tblFactPharmacyClaim_MemberCoverage]    Script Date: 03/09/2009 11:38:49 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') 
AND name = N'AI_tblFactPharmacyClaim_MemberCoverage')
CREATE NONCLUSTERED INDEX [AI_tblFactPharmacyClaim_MemberCoverage] ON [dbo].[tblFactPharmacyClaim] 
(
	[sysDimMemberCoverageId] ASC
)
INCLUDE ( [sysId]) WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]


/****** Object:  Index [AI_tblFactPharmacyClaim_Group]    Script Date: 03/09/2009 11:38:49 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') 
AND name = N'AI_tblFactPharmacyClaim_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactPharmacyClaim_Group] ON [dbo].[tblFactPharmacyClaim] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId]) WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]


/****** Object:  Index [AI_tblFactPharmacyClaim_Provider]    Script Date: 03/09/2009 11:38:49 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') 
AND name = N'AI_tblFactPharmacyClaim_Provider')
CREATE NONCLUSTERED INDEX [AI_tblFactPharmacyClaim_Provider] ON [dbo].[tblFactPharmacyClaim] 
(
	[sysDimProviderId] ASC
)
INCLUDE ( [sysId]) WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]


/****** Object:  Index [AI_tblFactPharmacyClaim_CalendarBilling]    Script Date: 03/09/2009 11:38:49 ******/
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') 
AND name = N'AI_tblFactPharmacyClaim_CalendarBilling')
CREATE NONCLUSTERED INDEX [AI_tblFactPharmacyClaim_CalendarBilling] ON [dbo].[tblFactPharmacyClaim] 
(
	[sysDimCalendarIdBilling] ASC
)
INCLUDE ( [sysId]) WITH (SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF) ON [ReportClaimIndex]












END







