USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_TruncateStagingTables]    Script Date: 03/02/2010 10:56:33 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_TruncateStagingTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_TruncateStagingTables]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_TruncateStagingTables]    Script Date: 03/02/2010 10:56:33 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[sp_TruncateStagingTables]  

AS

/*	This Stored Proc is designed to make the size of the Mephitic Database smaller 
	So nightly backups and restores are much easier.  At the time of testing,
	This shrunk the DB down from 49 Gig to 18 Gig									*/

--TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactClaimLineSTAGING]

TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactClaimLineDiagnosisSTAGING]

TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactClaimSTAGING]

TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactClaimLineEditSTAGING]

TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactMemberMonthSTAGING]

TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactClaimDiagnosisSTAGING]

TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactClaimLineModifierSTAGING]

TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactAuthorizationLineSTAGING]

TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactAuthorizationSTAGING]
GO


