USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part8]    Script Date: 03/18/2009 11:22:07 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part8]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part8]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part8]
	
AS

BEGIN



/*Ran in 6 minutes */

EXEC CCHPREPORT.dbo.[sp_INSERT_tblFactClaimLineEdit]



EXEC CCHPREPORT.dbo.[sp_ADD_IndexesToFactClaimLineEditTable]



EXEC CCHPREPORT.dbo.[sp_INSERT_tblFactClaimLineModifier]



EXEC CCHPREPORT.dbo.[sp_ADD_IndexesToFactClaimLineModifierTable]


EXEC  CCHPREPORT.dbo.sp_INSERT_tblFactClaimICD9Procedure


EXEC CCHPREPORT.dbo.[sp_ADD_IndexesTotblFactClaimICD9Procedure]

END





















