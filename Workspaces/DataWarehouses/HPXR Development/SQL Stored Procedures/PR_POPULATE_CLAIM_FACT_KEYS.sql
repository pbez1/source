USE [HPXR]
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[PR_POPULATE_CLAIM_FACT_KEYS]') AND type in (N'P', N'PC'))
DROP PROCEDURE dbo.PR_POPULATE_CLAIM_FACT_KEYS
GO

CREATE PROCEDURE dbo.PR_POPULATE_CLAIM_FACT_KEYS
AS
/***************************************************************************************************
Created by: Carol Rucker
Created on: 12/15/2015
Purpose: Populate CLAIM_FACT_KEYS so we have a table with the keys used for cube processing

-- initial load dev 42:59 with all indexes on table
-- 50 seconds with left join to find no new rows
--61954800
****************************************************************************************************/

INSERT CLAIM_FACT_KEYS
(
       CLAIM_ID_CLAIM_NUM_INT
	  ,CLAIM_ID_CLAIM_KEY_INT
      ,CLAIM_ID
      ,CLAIM_NUM
      ,SERV_FROM_DT_KEY
)
SELECT
	CLAIM_ID_CLAIM_NUM_INT = CAST(HASHBYTES('SHA1', CONVERT(varchar, cf.CLAIM_ID) + CONVERT(varchar, cf.CLAIM_NUM)) AS BIGINT),
	CLAIM_ID_CLAIM_KEY_INT = CAST(HASHBYTES('SHA1', CONVERT (varchar,cf.CLAIM_ID) + CONVERT (varchar,cf.CLAIM_KEY)) AS BIGINT),	
	cf.CLAIM_ID,
	cf.CLAIM_NUM,
	cf.SERV_FROM_DT_KEY
FROM dbo.CLAIM_FACT cf
LEFT JOIN CLAIM_FACT_KEYS cfk
ON cf.CLAIM_ID = cfk.CLAIM_ID
AND cf.CLAIM_NUM = cfk.CLAIM_NUM
WHERE cf.SERV_FROM_DT_KEY >= 20090101
AND cfk.CLAIM_ID IS NULL