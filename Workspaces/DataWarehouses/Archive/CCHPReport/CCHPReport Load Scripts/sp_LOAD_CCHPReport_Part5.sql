USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part5]    Script Date: 03/18/2009 11:03:01 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part5]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part5]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part5]
	
AS

BEGIN

/*Under 5 minutes for FactClaim Data and Index*/
EXEC CCHPREPORT.dbo.[sp_INSERT_tblFactClaim]
EXEC CCHPREPORT.dbo.[sp_ADD_IndexesToFactClaimTable]


/*  All this was removed for CCHPReport Build 1.5.1 - AJS  */

/*


	/*10 seconds for FactAuth Data and Index*/
	EXEC CCHPREPORT.dbo.[sp_INSERT_tblFactAuthorization]
	EXEC CCHPREPORT.dbo.[sp_ADD_IndexesToFactAuthorizationTable]


*/


/*  Auth Data added for CCHPReport Build 1.7.0 - AJS  */
	EXEC CCHPREPORT.dbo.sp_INSERT_tblFactAuthorization
	EXEC CCHPREPORT.dbo.sp_INSERT_tblFactAuthorizationLine
	EXEC CCHPREPORT.dbo.sp_ADD_IndexesToFactAuthorizationTable



/*3 minutes for FactMemberMonth Data and Index*/
EXEC CCHPREPORT.dbo.[sp_INSERT_tblFactMemberMonth]
EXEC CCHPREPORT.dbo.[sp_ADD_IndexesToFactMemberMonthTable]


/*Qnxt Claim Edit Fact Table - added 2011-02-17 CCHPReport Buidl 3.0.0 jrh) */

--2012-01-30 (jrh): removing.. this was used for production only
--execute sp_INSERT_tblFactClaimLineEditDetail_Qnxt


END



















