USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part3]    Script Date: 03/18/2009 11:00:26 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part3]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part3]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part3]
	
AS

BEGIN


--THIS WILL LOAD STAGING TABLES  

EXEC MEPHITIC.dbo.sp_DROP_IndexesFromStagingTables

EXEC dbo.sp_INSERT_tblFactClaimLineSTAGING

EXEC dbo.sp_INSERT_tblFactClaimSTAGING

/*  All this was removed for CCHPReport Build 1.5.1 - AJS  */

/*

	EXEC dbo.sp_INSERT_tblFactAuthorizationSTAGING

*/


EXEC dbo.sp_INSERT_tblFactBilledPremiumGroupSTAGING

EXEC dbo.sp_INSERT_tblFactMemberMonthSTAGING



/*  Added build 1.8.0 AJS  */
	EXEC MEPHITIC.dbo.sp_ADD_IndexesToStagingTables



EXEC dbo.sp_INSERT_tblFactClaimDiagnosisSTAGING

EXEC dbo.sp_INSERT_tblFactClaimLineDiagnosisSTAGING

EXEC dbo.sp_INSERT_tblFactClaimLineEditSTAGING

EXEC dbo.sp_INSERT_tblFactClaimLineModifierSTAGING

EXEC dbo.sp_INSERT_tblFactClaimICD9ProcedureSTAGING



/*  Auth Tables Added CCHPReport Build 1.7.0 - AJS  */

	EXEC dbo.sp_INSERT_tblFactAuthorizationSTAGING

	EXEC dbo.sp_INSERT_tblFactAuthorizationLineSTAGING


/* 2011-02-17 (jrh): CCHPReport Build 3.3.0 - Qnxt claim edit staging table */

	--execute sp_INSERT_tblFactClaimLineEditDetailSTAGING_QNXT



END






























