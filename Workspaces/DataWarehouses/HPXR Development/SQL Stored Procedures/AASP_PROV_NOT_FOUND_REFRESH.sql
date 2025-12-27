-- Testing: EXEC AASP_PROV_NOT_FOUND_REFRESH

IF OBJECT_ID('dbo.AASP_PROV_NOT_FOUND_REFRESH') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.AASP_PROV_NOT_FOUND_REFRESH
    IF OBJECT_ID('dbo.AASP_PROV_NOT_FOUND_REFRESH') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.AASP_PROV_NOT_FOUND_REFRESH >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.AASP_PROV_NOT_FOUND_REFRESH >>>'
END
GO

CREATE PROCEDURE dbo.AASP_PROV_NOT_FOUND_REFRESH

AS

/********************************************************
Name: AASP_PROV_NOT_FOUND_REFRESH

Procedure: PacificSource Provider Not Found stored proc.
	   This SP is designed to allow reporting of
	   turnaround time for 'Provider Not Found'
	   errored claims.  The Turnaround report can
	   hit the Homegrown table maintained by this SP.
	   This SP needs to run after all other claims
	   batches on a nightly basis. This should run
	   each night that the Provider Dept works their
	   'Attention List' queue correcting Provider Not
	   found claims.

Author:	   Aaron Thompson
Date:	   October, 10 2007

*********************************************************
Maintenance History
*********************************************************
10.10.2007 Aaron 	Initial Coding
10.17.2007 Aaron	Added section of coding called
					'For manually entered claims'
05.28.2008 Jody P	Adapted to run daily for HPXR refresh
10.22.2008 Jody P	Put code into SP (needs to be in FACETS db)

*********************************************************
*********************************************************

Note:	   PRIOR TO RUNNING PROC 1 TABLE MUST BE CREATED
*********************************************************

Script:	   CREATE TABLE dbo.AA_PROV_NOT_FOUND
	   (CLAIM_ID CHAR (12), INITIAL_DATE DATETIME,
		COMPLETED_DATE DATETIME)
*********************************************************
*********************************************************/


----------------------RECREATE FACETS WORKING TABLE------------------------------

--USE FACETS
--GO
IF OBJECT_ID('AA_PROV_NOT_FOUND') IS NOT NULL
	BEGIN
		DROP TABLE dbo.AA_PROV_NOT_FOUND
	END
--GO
CREATE TABLE dbo.AA_PROV_NOT_FOUND
(
	CLAIM_ID char(12) NULL,
	INITIAL_DATE datetime NULL,
	COMPLETED_DATE datetime NULL
) 
--GO

---------------------------------------------------------------------------------

-- Declare Working Vars
DECLARE @ErrorCode INT


PRINT '********Provider Not Found Begins Here********'

----------------------FOR MANUALLY ENTERED CLAIMS------------------------------

/*Set-up Temp Table With Data To Be Entered Into Homegrown Table Above*/

SELECT SUBSTRING(WMHS.WMHS_MESSAGE_ID,1,12) AS CLAIM_ID,
	WMHS.WMHS_INIT_RTE_DTM AS INITIAL_DATE,
	WWMS.WWMS_RESOLVED_DT AS COMPLETED_DATE
INTO dbo.#AA_MANUAL_ENTERED_DATA
FROM dbo.NWX_WMHS_MSG_HIST WMHS
JOIN dbo.NWX_WWMS_WARNMSG WWMS
ON SUBSTRING(WMHS.WMHS_MESSAGE_ID,1,12) = SUBSTRING(WWMS.WWMS_MESSAGE_ID,1,12)
	AND WMHS.WMHS_COMMENT_TEXT = WWMS.WRTR_REASON_DESC
WHERE WMHS.WRTR_REASON_ID = '144'

SET @ErrorCode = @@Error

PRINT 'Error Summary Subtotal SETUP TEMP TABLE FOR MANUAL PORTION:' + STR(@ErrorCode)

---------------------------------------------------------------------------------


/*Identify All Currently Pended Provider Not Found Claims (WQMS)*/

SELECT DISTINCT SUBSTRING(WQMS.WQMS_MESSAGE_ID,1,12) AS CLAIM_ID
INTO dbo.#AA_CURRENT_CLAIMS_WQMS
FROM dbo.NWX_WQMS_QUEUE_MSG WQMS
WHERE WQMS.WQDF_QUEUE_ID = '11'
AND WQMS.WROL_ROLE_ID IN ('44','65')

SET @ErrorCode = @ErrorCode+@@ERROR

PRINT 'Error Summary Subtotal IDENTIFY PROV_NOT_FND CLAIMS (WQMS):' + STR(@ErrorCode)


/*Identify All Currently Pended Provider Not Found Claims (WFLI)*/

SELECT DISTINCT SUBSTRING(WFLI.WQMS_MESSAGE_ID,1,12) AS CLAIM_ID
INTO dbo.#AA_CURRENT_CLAIMS_WFLI
FROM dbo.NWX_WFLI_LOCK_ITEM WFLI
WHERE WFLI.WFLI_QUEUE_ID = '11'
AND WFLI.WROL_ROLE_ID IN ('44','65')

SET @ErrorCode = @ErrorCode+@@ERROR

PRINT 'Error Summary Subtotal IDENTIFY PROV_NOT_FND CLAIMS (WFLI):' + STR(@ErrorCode)


/*Insert Rows That Are New To PROV_NOT_FOUND Table (WQMS)*/

INSERT INTO dbo.AA_PROV_NOT_FOUND
SELECT CLAIM_ID, GETDATE() AS INITIAL_DATE,
' ' AS COMPLETED_DATE
FROM dbo.#AA_CURRENT_CLAIMS_WQMS
WHERE CLAIM_ID NOT IN (SELECT CLAIM_ID FROM dbo.AA_PROV_NOT_FOUND)

SET @ErrorCode = @ErrorCode+@@ERROR

PRINT 'Error Summary Subtotal INSERT NEW ROWS TO PROV_NOT_FOUND TABLE (WQMS):' + STR(@ErrorCode)


/*Insert Rows That Are New To PROV_NOT_FOUND Table (WFLI)*/

INSERT INTO dbo.AA_PROV_NOT_FOUND
SELECT CLAIM_ID, GETDATE() AS INITIAL_DATE,
' ' AS COMPLETED_DATE
FROM dbo.#AA_CURRENT_CLAIMS_WFLI
WHERE CLAIM_ID NOT IN (SELECT CLAIM_ID FROM dbo.AA_PROV_NOT_FOUND)

SET @ErrorCode = @ErrorCode+@@ERROR

PRINT 'Error Summary Subtotal INSERT NEW ROWS TO PROV_NOT_FOUND TABLE (WFLI):' + STR(@ErrorCode)


/*Update PROV_NOT_FOUND Table COMPLETED_DATE For Claims Completed*/

UPDATE dbo.AA_PROV_NOT_FOUND
SET COMPLETED_DATE = GETDATE()
WHERE CLAIM_ID NOT IN (SELECT SUBSTRING(WQMS_MESSAGE_ID,1,12)
	FROM dbo.NWX_WQMS_QUEUE_MSG
	WHERE WQDF_QUEUE_ID = '11'
	AND WROL_ROLE_ID IN ('44','65'))
AND  CLAIM_ID NOT IN (SELECT SUBSTRING(WQMS_MESSAGE_ID,1,12)
	FROM dbo.NWX_WFLI_LOCK_ITEM
	WHERE WFLI_QUEUE_ID = '11'
	AND WROL_ROLE_ID IN ('44','65')) 
AND CLAIM_ID NOT IN (SELECT CLAIM_ID FROM dbo.#AA_MANUAL_ENTERED_DATA)

SET @ErrorCode = @ErrorCode+@@ERROR

PRINT 'Error Summary Subtotal UPDATE COMPLETE DT ON PROV_NOT_FOUND:' + STR(@ErrorCode)

----------------------------------------FOR MANUALLY ENTERED CLAIMS------------------------------------


/*Update PROV_NOT_FOUND Table With New Items*/

INSERT INTO dbo.AA_PROV_NOT_FOUND
SELECT * FROM dbo.#AA_MANUAL_ENTERED_DATA
WHERE CLAIM_ID NOT IN (SELECT CLAIM_ID FROM dbo.AA_PROV_NOT_FOUND)

SET @ErrorCode = @ErrorCode+@@ERROR

PRINT 'Error Summary Subtotal INSERT NEW MANUAL CLAIMS TO PROV_NOT_FOUND:' + STR(@ErrorCode)


/*Update PROV_NOT_FOUND With Existing Items*/

UPDATE PROV
SET PROV.COMPLETED_DATE = MANUAL.COMPLETED_DATE
FROM dbo.AA_PROV_NOT_FOUND PROV
JOIN dbo.#AA_MANUAL_ENTERED_DATA MANUAL
ON PROV.CLAIM_ID = MANUAL.CLAIM_ID
WHERE PROV.COMPLETED_DATE = '1/1/1900'
AND MANUAL.COMPLETED_DATE IS NOT NULL

SET @ErrorCode = @ErrorCode+@@ERROR

PRINT 'Error Summary Subtotal UPDATE EXISTING MANUAL CLAIMS TO PROV_NOT_FOUND:' + STR(@ErrorCode)


/*Update PROV_NOT_FOUND So Nulls From New Rows Are 1/1/1900*/

UPDATE dbo.AA_PROV_NOT_FOUND
SET COMPLETED_DATE = '1/1/1900'
WHERE COMPLETED_DATE IS NULL

SET @ErrorCode = @ErrorCode+@@ERROR

PRINT 'Error Summary Subtotal REMOVE NULLS:' + STR(@ErrorCode)
PRINT ''

/*Error Handling Instructions*/

IF @ErrorCode != 0
     PRINT 'An error occurred'
ELSE
      PRINT 'NO script errors'
--GO

-- Script Cleanup
DROP TABLE #AA_MANUAL_ENTERED_DATA
DROP TABLE #AA_CURRENT_CLAIMS_WQMS
DROP TABLE #AA_CURRENT_CLAIMS_WFLI
Print ''
Print 'Dropped Temp Working Tables'
GO


IF OBJECT_ID('dbo.AASP_PROV_NOT_FOUND_REFRESH') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.AASP_PROV_NOT_FOUND_REFRESH >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.AASP_PROV_NOT_FOUND_REFRESH >>>'
GO

