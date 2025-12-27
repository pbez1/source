SET XACT_ABORT ON

IF EXISTS
(
	SELECT 1
	FROM HPXR_STAGE.stage.aaRxNCPDPFormattedDuplicates_20200325
	WHERE FULL_CLAIM_ID NOT LIKE '%00'
)
THROW 50000, 'There is an adjusted claim in the duplicate set.  This is unexpected', 1

DROP TABLE IF EXISTS #BaseCLCLs

SELECT DISTINCT SUBSTRING(DUP.FULL_CLAIM_ID, 1, LEN(DUP.FULL_CLAIM_ID) - 2) AS BaseCLCL, Sender
INTO #BaseCLCLs
FROM HPXR_STAGE.stage.aaRxNCPDPFormattedDuplicates_20200325 DUP

CREATE CLUSTERED INDEX IX_#BaseCLCLs ON #BaseCLCLs(BaseCLCL)

-- backup the rows to be deleted from staging
SELECT NCPDP.*
INTO HPXR_STAGE.stage.aaRxNCPDPFormatted_DeletedBV
FROM HPXR_STAGE.stage.aaRxNCPDPFormatted NCPDP
	INNER JOIN #BaseCLCLs
		ON NCPDP.CLCL_ID LIKE #BaseCLCLs.BaseCLCL + '__'

-- are all claims to be deleted related to the set of duplicates
IF EXISTS
(
	SELECT 1
	FROM HPXR_STAGE.stage.aaRxNCPDPFormatted_DeletedBV
	WHERE LEFT(FULL_CLAIM_ID, 10) NOT IN 
	(
		SELECT LEFT(FULL_CLAIM_ID, 10)
		FROM HPXR_STAGE.stage.aaRxNCPDPFormattedDuplicates_20200325
	)
)
THROW 50000, 'A claim not related to the duplicates is going to be dleeted from aaRxNCPDPFormatted.', 1
	
-- backup the staging table
SELECT NCPDP.*
INTO HPXR_STAGE.stage.aaRxNCPDPFormatted_FullBackupBV
FROM HPXR_STAGE.stage.aaRxNCPDPFormatted NCPDP

BEGIN TRAN

	DELETE NCPDP
	FROM HPXR_STAGE.stage.aaRxNCPDPFormatted NCPDP
		INNER JOIN HPXR_STAGE.stage.aaRxNCPDPFormatted_DeletedBV ToDelete
			ON NCPDP.FULL_CLAIM_ID =  ToDelete.FULL_CLAIM_ID
			AND NCPDP.ID = ToDelete.ID
			AND NCPDP.ClaimCategory_RecordStatusCode = ToDelete.ClaimCategory_RecordStatusCode

	IF EXISTS
	(
		SELECT 1
		FROM HPXR_STAGE.stage.aaRxNCPDPFormatted
		WHERE LEFT(FULL_CLAIM_ID, 10) IN 
		(
			SELECT LEFT(FULL_CLAIM_ID, 10)
			FROM HPXR_STAGE.stage.aaRxNCPDPFormattedDuplicates_20200325
		)
	)
	THROW 50000, 'Not all duplicate related claims were deleted from aaRxNCPDPFormatted', 1

COMMIT TRAN

-- backup the rows to be deleted from RXCLAIMLINE_FACT
SELECT RF.*
INTO HPXR_STAGE.stage.RXCLAIMLINE_FACT_DeletedBV
FROM HPXR.dbo.RXCLAIMLINE_FACT RF
WHERE IIF(LEN(RF.FULL_CLAIM_ID) < 2, RF.FULL_CLAIM_ID, SUBSTRING(RF.FULL_CLAIM_ID, 1, LEN(RF.FULL_CLAIM_ID) - 2)) IN
(
	SELECT BaseCLCL
	FROM #BaseCLCLs
)

IF EXISTS
(
	-- should be only MedImpact claims that were selected to delete.  should return 0
	SELECT *
	FROM HPXR_STAGE.stage.RXCLAIMLINE_FACT_DeletedBV RF
		INNER JOIN HPXR.dbo.RXCLAIMLINE_DIM RD
			ON RF.RXCLAIMLINE_KEY = RD.RXCLAIMLINE_KEY
	WHERE RD.DATA_SOURCE_CD NOT IN ('MEDIMPACT', 'MEDIMPA_FC')
)
THROW 50000, 'Non-MedImpact claim in set to be deleted', 1

IF EXISTS
(
	-- should be 0 - all claims to be deleted from the fact table should all be from NCPDP staging table
	SELECT 1
	FROM HPXR_STAGE.stage.RXCLAIMLINE_FACT_DeletedBV RF
		LEFT OUTER JOIN HPXR_STAGE.stage.aaRxNCPDPFormatted_FullBackupBV NCPDP
			ON RF.FULL_CLAIM_ID = NCPDP.FULL_CLAIM_ID
	WHERE NCPDP.FULL_CLAIM_ID IS NULL
)
THROW 50000, 'Non-NCPDP claim to be deleted', 1

BEGIN TRAN

	-- delete any claim from the fact table that is of a claim lineage started with the duplicate claims
	DELETE RF
	FROM HPXR.dbo.RXCLAIMLINE_FACT RF
		INNER JOIN HPXR_STAGE.stage.RXCLAIMLINE_FACT_DeletedBV ToDelete
			ON RF.DATA_SOURCE_ID = ToDelete.DATA_SOURCE_ID

	IF EXISTS
	(
		SELECT 1
		FROM HPXR.dbo.RXCLAIMLINE_FACT RF
		WHERE LEFT(FULL_CLAIM_ID, 10) IN
		(
			SELECT LEFT(FULL_CLAIM_ID, 10)
			FROM HPXR_STAGE.stage.aaRxNCPDPFormattedDuplicates_20200325
		)
	)
	THROW 50000, 'A duplicate related claim was not removed from RXCLAIMLINE_FACT', 1

COMMIT TRAN

-- this table will be used for translating a duplicate claim and a specific transaction ID to a new transaction ID
CREATE TABLE HPXR_STAGE.stage.aaRxNCPDP_DuplicateClaims
(
	BaseClaimID varchar(50) NOT NULL,
	OriginalTransactionID varchar(30) NOT NULL,
	NewTransactionID varchar(33) NULL,
	Explanation varchar(148) NOT NULL,
	CONSTRAINT PK_aaRxNCPDP_DuplicateClaims PRIMARY KEY CLUSTERED 
	(
		BaseClaimID ASC
	),
	CONSTRAINT UQ_TransactionID UNIQUE NONCLUSTERED 
	(
		OriginalTransactionID ASC
	)
)

-- insert the base claim ID and the transaction ID for the 3/19 claims.  Also add a new transaction ID 
-- consisting of the old transaction ID + 'DUP'.  This will be used to make the transaction IDs unique for this
-- set of claims in the ETL.  The 3/19 set of claims is the one that is being mostly reversed by the claims team 
INSERT INTO HPXR_STAGE.stage.aaRxNCPDP_DuplicateClaims
(
	BaseClaimID,
	OriginalTransactionID,
	NewTransactionID,
	Explanation
)
SELECT 
	SUBSTRING(FULL_CLAIM_ID, 1, LEN(FULL_CLAIM_ID) - 2),
	Reference_TransactionID,
	Reference_TransactionID + 'DUP',  -- append dup to differentiate that this is a duplicate claim
	'Assign new trans IDs for the 3/19/20 claims in the duplicate claims set that was inserted on 3/19/20 and 3/20/20'
FROM HPXR_STAGE.stage.aaRxNCPDPFormattedDuplicates_20200325
-- the claims team is reversing the 3/19 claims manually
WHERE CAST(DateInserted AS DATE) = '3/19/2020'

IF (SELECT COUNT(*) FROM HPXR_STAGE.stage.aaRxNCPDP_DuplicateClaims) <> 6177
	THROW 50000, 'Unexpected number of claims input into aaRxNCPDP_DuplicateClaims', 1