USE [HPXR]
GO


IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[PR_POPULATE_CLAIM_DIAGNOSIS_BRIDGE_INTERMEDIATE_DIM]') AND type in (N'P', N'PC'))
DROP PROCEDURE dbo.PR_POPULATE_CLAIM_DIAGNOSIS_BRIDGE_INTERMEDIATE_DIM
GO

CREATE PROCEDURE dbo.PR_POPULATE_CLAIM_DIAGNOSIS_BRIDGE_INTERMEDIATE_DIM
AS

/***************************************************************************************************
Created by: Carol Rucker
Created on: 12/15/2015
Purpose: Populate the CLAIM_DIAGNOSIS_BRIDGE_INTERMEDIATE_DIM table so the work is done
		 before cube load
****************************************************************************************************/
-- Initial DEV load 19:22 44740212 With all Indexes 
-- Left join after initial load - no new data 3:46

INSERT [dbo].[CLAIM_DIAGNOSIS_BRIDGE_INTERMEDIATE_DIM]
(
	--CLAIM_ID_CLAIM_KEY_INT,
	CLAIM_ID--,
	--CLAIM_KEY
)
SELECT
	--cf.CLAIM_ID_CLAIM_KEY_INT,
	cf.CLAIM_ID--,
	--cf.CLAIM_KEY
FROM dbo.vwCLAIM_FACT_CUBE_FEED cf
LEFT JOIN CLAIM_DIAGNOSIS_BRIDGE_INTERMEDIATE_DIM cdbi
	--ON cf.CLAIM_ID_CLAIM_KEY_INT = cdbi.CLAIM_ID_CLAIM_KEY_INT
	ON cf.CLAIM_ID = cdbi.CLAIM_ID
WHERE cdbi.CLAIM_ID IS NULL
UNION
SELECT DISTINCT
	--CAST(HASHBYTES('SHA1', CONVERT(varchar, cdb.CLAIM_ID) + CONVERT(varchar, cdb.CLAIM_KEY)) AS BIGINT) AS CLAIM_ID_CLAIM_KEY_INT,
	cdb.CLAIM_ID--,
	--cdb.CLAIM_KEY
FROM  CLAIM_DIAGNOSIS_BRIDGE cdb
LEFT JOIN CLAIM_DIAGNOSIS_BRIDGE_INTERMEDIATE_DIM cdbi
	ON cdb.CLAIM_ID = cdbi.CLAIM_ID
	--AND cdb.CLAIM_KEY = cdbi.CLAIM_KEY
WHERE cdbi.CLAIM_ID IS NULL


