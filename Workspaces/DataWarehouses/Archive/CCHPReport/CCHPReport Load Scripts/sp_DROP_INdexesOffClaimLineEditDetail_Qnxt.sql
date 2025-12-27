
USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_DROP_IndexesOffClaimLineEditDetail_Qnxt]    Script Date: 03/18/2009 11:30:49 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_IndexesOffClaimLineEditDetail_Qnxt]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_IndexesOffClaimLineEditDetail_Qnxt]
--execute [sp_DROP_IndexesOffClaimLineEditDetail_Qnxt]
-- =============================================
-- Author:		James Hanson
-- Create date: 2011-02-17
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_DROP_IndexesOffClaimLineEditDetail_Qnxt]
	
AS

BEGIN



IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]') AND name = N'AI_tblFactClaimLineEditDetail_Qnxt_sysDimCalendarIDClaimReceive')
DROP INDEX [AI_tblFactClaimLineEditDetail_Qnxt_sysDimCalendarIDClaimReceive] ON [dbo].[tblFactClaimLineEditDetail_Qnxt] WITH ( ONLINE = OFF )


IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]') AND name = N'AI_tblFactClaimLineEditDetail_Qnxt_sysDimCalendarIDClaimReceive_sysDimCalendarIDClaimCreate')
DROP INDEX [AI_tblFactClaimLineEditDetail_Qnxt_sysDimCalendarIDClaimReceive_sysDimCalendarIDClaimCreate] ON [dbo].[tblFactClaimLineEditDetail_Qnxt] WITH ( ONLINE = OFF )

IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]') AND name = N'AI_tblFactClaimLineEditDetail_Qnxt_txtClaimLineNumber')
DROP INDEX [AI_tblFactClaimLineEditDetail_Qnxt_txtClaimLineNumber] ON [dbo].[tblFactClaimLineEditDetail_Qnxt] WITH ( ONLINE = OFF )

IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]') AND name = N'AI_tblFactClaimLineEditDetail_Qnxt_txtClaimNumber')
DROP INDEX [AI_tblFactClaimLineEditDetail_Qnxt_txtClaimNumber] ON [dbo].[tblFactClaimLineEditDetail_Qnxt] WITH ( ONLINE = OFF )

END