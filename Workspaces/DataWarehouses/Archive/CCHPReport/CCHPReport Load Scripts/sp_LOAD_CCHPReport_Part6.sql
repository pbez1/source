USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part6]    Script Date: 03/18/2009 11:08:17 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part6]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part6]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO
CREATE PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part6]
	
AS

BEGIN

/*Whole thing ran in 56 minutes on 1/23/09 during day*/

EXEC CCHPREPORT.dbo.[sp_INSERT_tblFactClaimLine]

EXEC CCHPREPORT.dbo.[sp_ADD_IndexesToFactClaimLineTable]


EXEC CCHPREPORT.dbo.[sp_INSERT_tblFactBilledPremiumGroup]

EXEC CCHPREPORT.dbo.[sp_ADD_IndexesToFactBilledPremiumGroupTable]


END



















