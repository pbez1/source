USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part4]    Script Date: 03/18/2009 11:01:39 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part4]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part4]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO


CREATE PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part4]
	
AS

BEGIN


--This will load dimensions and remove and replace foreign keys

EXEC CCHPREPORT.dbo.sp_DROP_ForeignKeysOffFactTables

EXEC CCHPREPORT.dbo.sp_DROP_ForeignKeysOffPharmacyFactTable

/* Auth Data added cchpreport build 1.7.0 AJS */
	EXEC CCHPREPORT.dbo.sp_DROP_ForeignKeysOffAuthorizationLineFactTable	


/*Agg Tables Added CCHPReport build 1.9.0 AJS */

	EXEC CCHPREPORT.dbo.sp_DROP_ForeignKeysToClaimLine_Aggregate

	EXEC CCHPREPORT.dbo.sp_DROP_ForeignKeysToPharmacyClaim_Aggregate


/* drop foreign keys of the Qnxt CLaim Edit Fact Table - 2011-02-17 (jrh) CCHPReport Buidl 3.0.0*/

	execute sp_DROP_ForeignKeysOff_tblFactClaimLineEditDetail_Qnxt





EXEC CCHPREPORT.dbo.[sp_INSERT_Dimensions]

/* Auth Data added cchpreport build 1.7.0 AJS */
	EXEC CCHPREPORT.dbo.sp_INSERT_AuthorizationDimensions

EXEC CCHPREPORT.dbo.[sp_TRUNCATE_FactTables]

/* Auth Data added cchpreport build 1.7.0 AJS */
	EXEC CCHPREPORT.DBO.[sp_TRUNCATE_AuthorizationFactTables]

/*Agg Tables Added CCHPReport build 1.9.0 AJS */
	TRUNCATE TABLE CCHPREPORT.DBO.tblFactPharmacyClaim_Aggregate
	TRUNCATE TABLE CCHPREPORT.dbo.tblFactClaimLine_Aggregate


/*  Moved FK additions to end of load to see if it increases load times of fact tables  ajs build 1.11.0   

EXEC CCHPREPORT.dbo.[sp_ADD_ForeignKeysToFactTables]

/* Auth Data added cchpreport build 1.7.0 AJS */
	EXEC CCHPREPORT.dbo.sp_ADD_ForeignKeysToAuthorizationFactTables

/*Agg Tables Added CCHPReport build 1.9.0 AJS */

	EXEC CCHPREPORT.dbo.sp_ADD_ForeignKeysToClaimLine_Aggregate

	EXEC CCHPREPORT.dbo.sp_ADD_ForeignKeysToPharmacyClaim_Aggregate
*/

EXEC CCHPREPORT.dbo.[sp_DROP_IndexesOffFactTables]


/*drop indexes off claim line edit qnxt fact table - jrh cchpreport build 3.0.0 */

--execute [sp_DROP_IndexesOffClaimLineEditDetail_Qnxt]


END






















