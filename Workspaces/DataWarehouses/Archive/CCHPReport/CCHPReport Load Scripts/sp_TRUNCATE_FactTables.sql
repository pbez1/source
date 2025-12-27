USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_TRUNCATE_FactTables]    Script Date: 03/18/2009 11:28:44 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_TRUNCATE_FactTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_TRUNCATE_FactTables]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_TRUNCATE_FactTables]
	
AS

BEGIN


PRINT 'TRUNCATE  FACT TABLES'

/*  All this was removed for CCHPReport Build 1.5.1 - AJS  */

/*
	TRUNCATE TABLE dbo.tblFactAuthorization --

*/


TRUNCATE TABLE dbo.tblFactBilledPremiumGroup --

TRUNCATE TABLE dbo.tblFactClaimDiagnosis --

TRUNCATE TABLE dbo.tblFactClaimLineDiagnosis --

TRUNCATE TABLE dbo.tblFactClaimLineEdit --

TRUNCATE TABLE dbo.tblFactClaimLineModifier --

TRUNCATE TABLE dbo.tblFactClaimLine --

TRUNCATE TABLE dbo.tblFactMemberMonth --

TRUNCATE TABLE dbo.tblFactClaim --

TRUNCATE TABLE dbo.tblFactPharmacyClaim --

TRUNCATE TABLE dbo.tblFactClaimICD9Procedure --
END












