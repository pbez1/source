USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part7]    Script Date: 03/18/2009 11:21:32 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part7]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part7]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part7]
	
AS

BEGIN


/*12 Minutes to load the whole thing 1/23/2009*/

EXEC CCHPREPORT.dbo.[sp_INSERT_tblFactClaimDiagnosis]



EXEC CCHPREPORT.dbo.[sp_ADD_IndexesToFactClaimDiagnosisTable]



EXEC CCHPREPORT.dbo.[sp_INSERT_tblFactClaimLineDiagnosis]



EXEC CCHPREPORT.dbo.[sp_ADD_IndexesToFactClaimLineDiagnosisTable]



END



















