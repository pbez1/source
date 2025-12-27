USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part10]    Script Date: 11/04/2009 11:46:56 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part10]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part10]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part10]    Script Date: 11/04/2009 11:46:56 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part10]

AS

/*  AGG TABLE LOADS  */

EXEC dbo.sp_INSERT_tblFactClaimLine_Aggregate

EXEC dbo.sp_INSERT_tblFactPharmacyClaim_Aggregate


/*  Added 11/24/2009 AJS */  /*This adds new records to MemberReporting Number table on Mephitic */
EXEC sp_INSERT_tblCrossMemberReportingNumber


/*  Added FK additions to here and removed from Part_4 to increases load times of fact tables  ajs build 1.11.0   */

	EXEC CCHPREPORT.dbo.[sp_ADD_ForeignKeysToFactTables]

	/* Auth Data added cchpreport build 1.7.0 AJS */
		EXEC CCHPREPORT.dbo.sp_ADD_ForeignKeysToAuthorizationFactTables

	/*Agg Tables Added CCHPReport build 1.9.0 AJS */

		EXEC CCHPREPORT.dbo.sp_ADD_ForeignKeysToClaimLine_Aggregate

		EXEC CCHPREPORT.dbo.sp_ADD_ForeignKeysToPharmacyClaim_Aggregate
	
	/*Qnxt Claim Edit Fact Table - CCHPReport Build 3.0.0 jrh */

		--execute sp_ADD_ForeignKeysTo_tblFactClaimLineEditDetail_Qnxt

EXEC sp_TruncateStagingTables


GO


