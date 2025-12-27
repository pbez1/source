USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaim]    Script Date: 03/18/2009 11:31:20 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaim]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaim]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaim]
	
AS

BEGIN

/* Begin tblFactClaim */
/*Ran in under 4 minutes to load 3.4 million rows*/
/*LOADED 3.5 million rows in 8 minutes at 4pm on december 9*/

PRINT 'Inserting Claims'
INSERT INTO tblFactClaim
SELECT DISTINCT
	tblFactClaimSTAGING.txtClaimNumber
	, tblFactClaimSTAGING.txtFormattedClaimNumber
	, startdate.sysid
	, enddate.sysid
	, DIAG1.SYSID
	, DIAG2.SYSID
	, DIAG3.SYSID
	, DIAG4.SYSID
	, DIAG5.SYSID
	, DIAG6.SYSID
	, DIAG7.SYSID
	, DIAG8.SYSID
	, DIAG9.SYSID
	, DIAGADMIT.SYSID

FROM MEPHITIC.DBO.tblFactClaimSTAGING tblFactClaimSTAGING

LEFT OUTER JOIN tbldimCalendar startdate
	ON tblFactClaimSTAGING.sysdimCalendarIdStart = startdate.datDate 

LEFT OUTER JOIN tbldimCalendar enddate
	ON tblFactClaimSTAGING.sysdimCalendarIdEnd = enddate.datDate 

LEFT OUTER JOIN tbldimDiagnosis DIAG1
	ON tblFactClaimSTAGING.txtdiagnosticname1 = DIAG1.txtDiagnosisCODE 
--	AND tblFactClaimSTAGING.txtdiagnosticname1 <> ''
LEFT OUTER JOIN tbldimDiagnosis DIAG2
	ON tblFactClaimSTAGING.txtdiagnosticname2 = DIAG2.txtDiagnosisCODE
--	AND tblFactClaimSTAGING.txtdiagnosticname2 <> ''
LEFT OUTER JOIN tbldimDiagnosis DIAG3
	ON tblFactClaimSTAGING.txtdiagnosticname3 = DIAG3.txtDiagnosisCODE
--	AND tblFactClaimSTAGING.txtdiagnosticname3 <> ''
LEFT OUTER JOIN tbldimDiagnosis DIAG4
	ON tblFactClaimSTAGING.txtdiagnosticname4 = DIAG4.txtDiagnosisCODE
--	AND tblFactClaimSTAGING.txtdiagnosticname4 <> ''
LEFT OUTER JOIN tbldimDiagnosis DIAG5
	ON tblFactClaimSTAGING.txtdiagnosticname5 = DIAG5.txtDiagnosisCODE
--	AND tblFactClaimSTAGING.txtdiagnosticname5 <> ''
LEFT OUTER JOIN tbldimDiagnosis DIAG6
	ON tblFactClaimSTAGING.txtdiagnosticname6 = DIAG6.txtDiagnosisCODE
--	AND tblFactClaimSTAGING.txtdiagnosticname6 <> ''
LEFT OUTER JOIN tbldimDiagnosis DIAG7
	ON tblFactClaimSTAGING.txtdiagnosticname7 = DIAG7.txtDiagnosisCODE
--	AND tblFactClaimSTAGING.txtdiagnosticname7 <> ''
LEFT OUTER JOIN tbldimDiagnosis DIAG8
	ON tblFactClaimSTAGING.txtdiagnosticname8 = DIAG8.txtDiagnosisCODE
--	AND tblFactClaimSTAGING.txtdiagnosticname8 <> ''
LEFT OUTER JOIN tbldimDiagnosis DIAG9
	ON tblFactClaimSTAGING.txtdiagnosticname9 = DIAG9.txtDiagnosisCODE
--	AND tblFactClaimSTAGING.txtdiagnosticname9 <> ''
LEFT OUTER JOIN tbldimDiagnosis DIAGAdmit
	ON tblFactClaimSTAGING.txtdiagnosticnameAdmit = DIAGAdmit.txtDiagnosisCODE
--	AND tblFactClaimSTAGING.txtdiagnosticnameAdmit <> ''
                  
/* End tblFactClaim */



END









