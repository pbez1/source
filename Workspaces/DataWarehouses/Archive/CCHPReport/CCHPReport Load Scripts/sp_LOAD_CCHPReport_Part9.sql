USE [CCHPReport]
GO
/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part9]    Script Date: 02/02/2012 07:49:50 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--2012-10-18	James Hanson	Added in 711Rx data inserts
--2013-03-01	James Hanson	Adding in Caremark PAL sprocs
ALTER PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part9]
	
AS

BEGIN
--total time 20 minutes


--4 Minutes
EXEC	dbo.sp_INSERT_tblFactPharmacyClaimSTAGING

--5.75 minutes 
EXEC	dbo.sp_INSERT_tblFactPharmacyClaimSTAGING_DataTransformation

EXEC dbo.sp_INSERT_tblFactPharmacyClaimSTAGING_711Rx

EXEC dbo.sp_INSERT_tblFactPharmacyClaimSTAGING_CaremarkPAL

--2 seconds
EXEC	dbo.[sp_DROP_ForeignKeysOffPharmacyFactTable]

--3.5 Minutes
EXEC	dbo.[sp_INSERT_PharmacyDimensions]

--0 seconds
EXEC	dbo.[sp_DROP_IndexesOffPharmacyFactTable]

--0 Seconds
EXEC	dbo.[sp_ADD_ForeignKeysToPharmacyFactTable]

--6 minutes
EXEC	dbo.sp_INSERT_tblFactPharmacyClaim

EXEC	dbo.sp_INSERT_tblFactPharmacyClaim_711Rx

EXEC	dbo.sp_INSERT_tblFactPharmacyClaim_CaremarkPAL

--20 seconds
EXEC	dbo.[sp_ADD_IndexesToPharmacyFactTable]


/* adding indexes to qnxt claim edit fact table: CCHPREport Buidl 3.0.0 jrh */

--execute [sp_ADD_IndexesOffClaimLineEditDetail_Qnxt]


/*	Adding this to Build 1.7.0 in case the user gets droped
	without it the reporting system goes down  */
	/*
	IF NOT EXISTS(SELECT * FROM sys.database_principals WHERE name = N'SSRS_USER')

	BEGIN

		  CREATE USER [SSRS_USER] FOR LOGIN [SSRS_USER] WITH DEFAULT_SCHEMA=[dbo]

		  EXEC sp_addrolemember 'db_datareader', 'SSRS_USER'

	END

	*/


END































