USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_DROP_IndexesOffPharmacyFactTable]    Script Date: 03/18/2009 09:57:26 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_IndexesOffPharmacyFactTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_IndexesOffPharmacyFactTable]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_DROP_IndexesOffPharmacyFactTable]
	
AS

BEGIN

/****** Object:  Index [AI_tblFactPharmacyClaim_CalendarBilling]    Script Date: 03/09/2009 11:48:44 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') AND name = N'AI_tblFactPharmacyClaim_CalendarBilling')
DROP INDEX [AI_tblFactPharmacyClaim_CalendarBilling] ON [dbo].[tblFactPharmacyClaim] WITH ( ONLINE = OFF )

/****** Object:  Index [AI_tblFactPharmacyClaim_CalendarFilled]    Script Date: 03/09/2009 11:48:48 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') AND name = N'CI_tblFactPharmacyClaim_CalendarFilled')
DROP INDEX [CI_tblFactPharmacyClaim_CalendarFilled] ON [dbo].[tblFactPharmacyClaim] WITH ( ONLINE = OFF )

/****** Object:  Index [AI_tblFactPharmacyClaim_Group]    Script Date: 03/09/2009 11:48:54 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') AND name = N'AI_tblFactPharmacyClaim_Group')
DROP INDEX [AI_tblFactPharmacyClaim_Group] ON [dbo].[tblFactPharmacyClaim] WITH ( ONLINE = OFF )

/****** Object:  Index [AI_tblFactPharmacyClaim_Member]    Script Date: 03/09/2009 11:48:58 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') AND name = N'AI_tblFactPharmacyClaim_Member')
DROP INDEX [AI_tblFactPharmacyClaim_Member] ON [dbo].[tblFactPharmacyClaim] WITH ( ONLINE = OFF )

/****** Object:  Index [AI_tblFactPharmacyClaim_MemberCoverage]    Script Date: 03/09/2009 11:49:03 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') AND name = N'AI_tblFactPharmacyClaim_MemberCoverage')
DROP INDEX [AI_tblFactPharmacyClaim_MemberCoverage] ON [dbo].[tblFactPharmacyClaim] WITH ( ONLINE = OFF )

/****** Object:  Index [AI_tblFactPharmacyClaim_NDCNumber]    Script Date: 03/09/2009 11:49:08 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') AND name = N'AI_tblFactPharmacyClaim_NDCNumber')
DROP INDEX [AI_tblFactPharmacyClaim_NDCNumber] ON [dbo].[tblFactPharmacyClaim] WITH ( ONLINE = OFF )

/****** Object:  Index [AI_tblFactPharmacyClaim_Pharmacy]    Script Date: 03/09/2009 11:49:12 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') AND name = N'AI_tblFactPharmacyClaim_Pharmacy')
DROP INDEX [AI_tblFactPharmacyClaim_Pharmacy] ON [dbo].[tblFactPharmacyClaim] WITH ( ONLINE = OFF )

/****** Object:  Index [AI_tblFactPharmacyClaim_Provider]    Script Date: 03/09/2009 11:49:16 ******/
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]') AND name = N'AI_tblFactPharmacyClaim_Provider')
DROP INDEX [AI_tblFactPharmacyClaim_Provider] ON [dbo].[tblFactPharmacyClaim] WITH ( ONLINE = OFF )








END











