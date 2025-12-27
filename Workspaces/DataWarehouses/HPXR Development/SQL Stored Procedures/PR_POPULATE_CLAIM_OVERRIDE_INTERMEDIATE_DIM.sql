USE [HPXR]
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[PR_POPULATE_CLAIM_OVERRIDE_INTERMEDIATE_DIM]') AND type in (N'P', N'PC'))
DROP PROCEDURE dbo.PR_POPULATE_CLAIM_OVERRIDE_INTERMEDIATE_DIM
GO

CREATE PROCEDURE dbo.PR_POPULATE_CLAIM_OVERRIDE_INTERMEDIATE_DIM
AS

/***************************************************************************************************
Created by: Carol Rucker
Created on: 12/31/2015
Purpose: Populate the CLAIM_OVERRIDE_INTERMEDIATE_DIM table so the work is done
		 before cube load
****************************************************************************************************/
--- DEV TIME Initial run 08:19 --61954800 -- second run no data 02:13
INSERT [dbo].[CLAIM_OVERRIDE_INTERMEDIATE_DIM]
(
	CLAIM_ID_CLAIM_NUM_INT
)
SELECT  DISTINCT
	--cfc.CLAIM_ID_CLAIM_NUM_INT 
	cfc.CLAIM_FACT_KEY AS CLAIM_ID_CLAIM_NUM_INT
FROM dbo.vwCLAIM_FACT_CUBE_FEED cfc
LEFT JOIN dbo.CLAIM_OVERRIDE_INTERMEDIATE_DIM cod
	ON cfc.CLAIM_ID_CLAIM_NUM_INT = cod.CLAIM_ID_CLAIM_NUM_INT
WHERE cod.CLAIM_ID_CLAIM_NUM_INT IS NULL


