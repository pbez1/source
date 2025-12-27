USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimICD9Procedure]    Script Date: 03/18/2009 10:20:42 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimICD9Procedure]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimICD9Procedure]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimICD9Procedure]
	
AS

BEGIN

INSERT INTO tblFactClaimICD9Procedure

SELECT Distinct
	factclaim.sysid AS [sysFactClaimId]
	,factclaimprocedure.intProcedureSequence AS [intClaimICD9ProcedureSequence]
	,dimicd9procedure.sysid AS [sysDimICD9ProcedureId]
	,calendar.sysid AS [sysDimCalendarIdICD9Procedure]
 
FROM 
	MEPHITIC.[dbo].[tblFactClaimICD9ProcedureSTAGING] factclaimprocedure
JOIN tblFactClaim factclaim 
	ON factclaim.txtclaimnumber = factclaimprocedure.claimnumber
left join tbldimCalendar calendar 
	ON calendar.datDate = factclaimprocedure.datprocedure
left JOIN tbldimICD9Procedure dimicd9procedure 
	ON factclaimprocedure.txtProcedureCode = dimicd9procedure.txtICD9ProcedureCode


END













