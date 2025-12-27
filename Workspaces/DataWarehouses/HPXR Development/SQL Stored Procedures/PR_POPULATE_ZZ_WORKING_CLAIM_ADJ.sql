
USE HPXR;
GO

IF OBJECT_ID('dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ
    IF OBJECT_ID('dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ >>>'
END
go

Create Procedure dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ

AS 

-- ************************************************************************
-- Procedure Name:  PR_POPULATE_ZZ_WORKING_CLAIM_ADJ						
-- Creation Date: 7/30/2008							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: Truncate and refresh the table dbo.ZZ_WORKING_CLAIM_ADJ
--			* Holds CLAIM_ID's and Scenarios to drive the adj ETL			
-- 									
-- Dependencies: <list any programming dependencies - tables, etc.>	
--									
-- Input Parameters: <list any input parameters>			
--									
-- Output Parameters: <list any output parameters>			
--									
-- Return Status: <list any return codes>				
--									
-- Usage: <a sample usage statement>					
--									
-- Local Variables/Tables: <list all local variables/tables used>	
--									
-- Called By: <what this is called by>					
--									
-- Calls: <anything this script calls>					
--									
-- Data Modifications: <any modifications to tables>			
--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
-- 06/30/2009	Jody Pilsworth	Modified logic for excluding HX claims where 
--								claim lines differ
-- 07/14/2009	Jody Pilsworth	Modified logic for excluding HX claims where 
--								Hx claim lines < Adj to claim lines
-- 07/20/2009	Jody Pilsworth	Added Claim Fact Update Logic to reset Adj
--								fields to zero for certain claims
-- 07/21/2009	Jody Pilsworth	Further modified Claim Fact Update Logic to 
--								reset Adj fields to zero for certain claims
-- 07/23/2009	Jody Pilsworth	Added update for scenario 3/4 to Claim Fact to 
--								reset Adj fields to zero for 00 claims
-- 04/08/2010	Jody Pilsworth	Added status 97 whereever status 93 used (all prepricing)
-- 07/29/2010	Jody Pilsworth	Added ADJ_ORIG_CLAIM_PD_AMT to Claim_Fact Update SQL
-- 04/24/2012	Jody Pilsworth	Added ADJ_COB_AMT to Claim Fact Update;
--								Added dependency to stage.CMC_CLCL_CLAIM
-- 04/30/2012	Jody Pilsworth	Optimized Code
-- 05/04/2012	Jody Pilsworth	Added code to reset Adj Columns for claims in Stage CLCL Table
-- 05/08/2012	Jody Pilsworth	Tightened up code to reset all forward claims where adj from line count is more
--								and the historical (created from) line count has less (all < 500 claims); 
--								This way the dollars won't slide, but lose most accurate distribution
-- 05/09/2012	Jody Pilsworth	Retracted code to do incremental as discovered issue not seen in QA; will
--								have to review and reenable incremental code after further analysis
-- 02/22/2013	Jody Pilsworth	Added new field COB_CHG_AMT/ADJ_COB_CHG_AMT processing; 
--								Change to reprocess aggregate adjustments
-- 03/04/2013	Jody Pilsworth	Additional change to only reset the #A (Claim line Count diffs) adj-to claims amts to zero
-- 04/27/2013	Jody Pilsworth	Adding Original Risk Withhold columns due to Sequester 2% Logic Modifications to Claim Fact
-- 11/08/2013	Jody Pilsworth	Adding Create Index statements against Facets Source
-- 07/22/2015	Jody Pilsworth	Modifications for medicaid project and DCO and 711 RX claims; Note that we are currently
--								doing adjustment logic within the ETL and excluding DCO and 711 in this process
-- 12/23/2015	Jody Pilsworth	Adding Incremental Logic 
-- 03/22/2018	James hanson	Modifying to work with new Reversal logic being implmented. In short the only thing that needs to updates is ADJ_PD_DT_KEY and the Adjustments ETL will not need to run... just this sproc.
--
-- *************************************************************************************************************************

-- Testing:  EXEC dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ


-- Creating Temp Table to hold incremental claims list of records loaded or changed since previous successful ETL run
-- ==================================================================================================================

IF OBJECT_ID('tempdb..#ADJCLMS') IS NOT NULL DROP TABLE #ADJCLMS
Select Distinct CLAIM_ID AS ADJ_CLAIM_ID, SUBSTRING(CLAIM_ID,1,10) AS ADJ_CLAIM_ID_10, ADJ_TYPE
Into #ADJCLMS
From
  (
	-- CLAIM_FACT Adjusted To Claim ID
	SELECT [CLCL_ID_ADJ_TO] AS CLAIM_ID, 'ADJ_TO' AS ADJ_TYPE
	FROM [HPXR].[stage].[CMC_CLCL_CLAIM]
	WHERE [CLCL_ID_ADJ_TO] <> ''
	UNION
	SELECT [CLCL_ID] AS CLAIM_ID, 'ADJ_TO' AS ADJ_TYPE
	FROM [HPXR].[stage].[CMC_CLCL_CLAIM]
	WHERE [CLCL_ID_ADJ_FROM] <> '' OR [CLCL_ID_CRTE_FROM] <> ''
	--UNION
	--SELECT [CLCL_ID_ADJ_FROM] AS CLAIM_ID, 'ADJ_FROM' AS ADJ_TYPE
	--FROM [HPXR].[stage].[CMC_CLCL_CLAIM]
	--WHERE [CLCL_ID_ADJ_FROM] <> ''
	--UNION
	--SELECT [CLCL_ID_CRTE_FROM] AS CLAIM_ID, 'CREATED_FROM' AS ADJ_TYPE
	--FROM [HPXR].[stage].[CMC_CLCL_CLAIM]
	--WHERE [CLCL_ID_CRTE_FROM] <> ''
	--UNION
	--SELECT [CLCL_ID] AS CLAIM_ID, 'ADJ_FROM' AS ADJ_TYPE
	--FROM [HPXR].[stage].[CMC_CLCL_CLAIM]
	--WHERE [CLCL_ID_ADJ_TO] <> ''
  ) AS ADJCLMS

/* Testing:

Select * From #ADJCLMS Where ADJ_CLAIM_ID LIKE '1460128090%'
Select * From [HPXR].[stage].[CMC_CLCL_CLAIM] Where CLCL_ID LIKE '1460128090%'

Select *
From FACETS.dbo.CMC_CLCL_CLAIM
Where CLCL_ID LIKE '1460106067%'
Order By CLCL_ID

Select *
From HPXR.dbo.CLAIM_FACT AS CF
Where CLAIM_ID LIKE '1460106067%'
Order By CLAIM_ID

Select *
From FACETS.dbo.CMC_CLST_STATUS
Where CLCL_ID LIKE '1460106067%'
Order By CLCL_ID

-- Testing: Creating Backup Table
Declare @SQL nvarchar(500);
Select @SQL = ' Select *'
Select @SQL = @SQL + ' Into dbo.CLAIM_FACT_ADJ_INC_' + Rtrim(Ltrim(Convert(varchar(23),GetDate(),112))) + '_'
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),1,2) + '_'	-- Hour
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),4,2) + '_'	-- Minute
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),7,2)		-- Seconds
Select @SQL = @SQL + ' From dbo.CLAIM_FACT AS CF Inner Join #ADJCLMS AS A ON CF.CLAIM_ID = A.ADJ_CLAIM_ID'
Select @SQL;
Execute sp_executesql @SQL;

*/

-- Temp Full (comment out or delete to utilize incremental load)
/*
IF OBJECT_ID('tempdb..#ADJCLMS') IS NOT NULL DROP TABLE #ADJCLMS
Select Distinct CLAIM_ID AS ADJ_CLAIM_ID, SUBSTRING(CLAIM_ID,1,10) AS ADJ_CLAIM_ID_10, ADJ_TYPE
Into #ADJCLMS
From
  (
	SELECT [CLCL_ID_ADJ_TO] AS CLAIM_ID, 'ADJ_TO' AS ADJ_TYPE
	FROM [FACETS].[dbo].[CMC_CLCL_CLAIM]
	WHERE [CLCL_ID_ADJ_TO] <> ''
	UNION
	SELECT [CLCL_ID_ADJ_FROM] AS CLAIM_ID, 'ADJ_FROM' AS ADJ_TYPE
	FROM [FACETS].[dbo].[CMC_CLCL_CLAIM]
	WHERE [CLCL_ID_ADJ_FROM] <> ''
	UNION
	SELECT [CLCL_ID_CRTE_FROM] AS CLAIM_ID, 'CREATED_FROM' AS ADJ_TYPE
	FROM [FACETS].[dbo].[CMC_CLCL_CLAIM]
	WHERE [CLCL_ID_CRTE_FROM] <> ''
  ) AS ADJCLMS

-- Testing: Creating Backup Table
Declare @SQL nvarchar(500);
Select @SQL = ' Select *'
Select @SQL = @SQL + ' Into dbo.CLAIM_FACT_ADJ_FULL_' + Rtrim(Ltrim(Convert(varchar(23),GetDate(),112))) + '_'
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),1,2) + '_'	-- Hour
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),4,2) + '_'	-- Minute
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),7,2)		-- Seconds
Select @SQL = @SQL + ' From dbo.CLAIM_FACT AS CF Inner Join #ADJCLMS AS A ON CF.CLAIM_ID = A.ADJ_CLAIM_ID'
Select @SQL;
Execute sp_executesql @SQL;

*/

/* Old Qry -- JEP 20151203
--IF OBJECT_ID('tempdb..#ADJCLMS') IS NOT NULL DROP TABLE #ADJCLMS
--Select Distinct CLAIM_ID AS ADJ_CLAIM_ID, SUBSTRING(CLAIM_ID,1,10) AS ADJ_CLAIM_ID_10
--Into #ADJCLMS
--From
--  (
--	-- CLAIM_FACT Adjusted To Claim ID
--	Select Distinct CF.CORRECTED_CLAIM_ID AS CLAIM_ID 
--	From 
--		dbo.CLAIM_FACT AS CF Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' 
--	Where 
--		CF.CORRECTED_CLAIM_ID <> '' 
--	Union 
--	-- CLAIM_FACT Adjusted From Claim ID
--	Select Distinct CF.ADJSTD_CLAIM_ID AS CLAIM_ID 
--	From 
--		dbo.CLAIM_FACT AS CF Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' 
--	Where 
--		CF.ADJSTD_CLAIM_ID <> '' 
--	Union 
--	-- CLAIM_FACT Created From Claim ID
--	Select Distinct CF.CREATED_FROM_CLAIM_ID AS CLAIM_ID 
--	From 
--		dbo.CLAIM_FACT AS CF Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' 
--	Where 
--		CF.CREATED_FROM_CLAIM_ID <> '' 
--  ) AS ADJCLMS
*/

-- Select Top 500 * from #ADJCLMS

-- Updating Claims to be impacted; Resetting Adj Columns for claims in Stage CLCL Table
-- ====================================================================================

/* 2018-03-22, jrh, commenting out - no longer need for reversal logic
Update dbo.CLAIM_FACT
Set
	ADJ_PD_DT_KEY = PD_DT_KEY
	,ADJ_CLAIM_ALWD_AMT = CLAIM_ALWD_AMT
	,ADJ_CLAIM_CHRGD_AMT = CLAIM_CHRGD_AMT
	,ADJ_CLAIM_COIN_AMT = CLAIM_COIN_AMT
	,ADJ_CLAIM_COPAY_AMT = CLAIM_COPAY_AMT
	,ADJ_CLAIM_DSALWD_AMT = CLAIM_DSALWD_AMT
	,ADJ_CLAIM_PD_AMT = CLAIM_PD_AMT
	,ADJ_CNSDR_CHRG_AMT = CNSDR_CHRG_AMT
	,ADJ_DED_AMT = DED_AMT
	,ADJ_DISC_AMT = DISC_AMT
	,ADJ_PAT_PD_AMT = PAT_PD_AMT
	,ADJ_PROV_PD_AMT = PROV_PD_AMT
	,ADJ_RSK_WTHD_AMT = RSK_WTHD_AMT
	,ADJ_UNITS_OF_SERV_NUM = UNITS_OF_SERV_NUM
	,ADJ_ALWD_UNITS_OF_SERV_NUM = ALWD_UNITS_OF_SERV_NUM
	,ADJ_PAT_TOT_LIAB_AMT = PAT_TOT_LIAB_AMT
	,ADJ_PAT_LIAB_DSALWD_AMT = PAT_LIAB_DSALWD_AMT
	,ADJ_ORIG_CLAIM_PD_AMT = ORIG_CLAIM_PD_AMT
	,ADJ_COB_AMT = COB_AMT
	,ADJ_COB_CHG_AMT = COB_CHG_AMT
	,ADJ_ORIG_RSK_WTHD_AMT = ORIG_RSK_WTHD_AMT
From 
	dbo.CLAIM_FACT AS CF 
	  Inner Join dbo.CLAIM_DIM AS CD 
		ON CF.CLAIM_KEY = CD.CLAIM_KEY --AND CD.SOURCE_CD = 'FACETS' 
	--Inner Join #ADJCLMS AS ADJCLMS ON SUBSTRING(CF.CLAIM_ID,1,10) = ADJCLMS.ADJ_CLAIM_ID_10
	Inner Join #ADJCLMS AS ADJCLMS ON CF.CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID AND ADJCLMS.ADJ_TYPE = 'ADJ_TO'
--WHERE
--	CF.CORRECTED_CLAIM_ID <> '' 
--	OR CF.ADJSTD_CLAIM_ID <> '' 
--	OR CF.CREATED_FROM_CLAIM_ID <> '' 
*/
/* Testing:
Select CF.*
From 
	dbo.CLAIM_FACT AS CF 
	  Inner Join dbo.CLAIM_DIM AS CD 
		ON CF.CLAIM_KEY = CD.CLAIM_KEY --AND CD.SOURCE_CD = 'FACETS' 
	  --Inner Join #ADJCLMS AS ADJCLMS ON SUBSTRING(CF.CLAIM_ID,1,10) = ADJCLMS.ADJ_CLAIM_ID_10
	Inner Join #ADJCLMS AS ADJCLMS ON CF.CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID AND ADJCLMS.ADJ_TYPE = 'ADJ_TO'
--WHERE
--	CF.CORRECTED_CLAIM_ID <> '' 
--	OR CF.ADJSTD_CLAIM_ID <> '' 
--	OR CF.CREATED_FROM_CLAIM_ID <> '' 

*/

-- Creating Working Temp Tables
-- ============================

-- Claims where the adj to claims has fewer lines than the adj from claim
IF OBJECT_ID('tempdb.dbo.#A') IS NOT NULL DROP TABLE #A
Select 
	CF_ADJ_FROM.CLAIM_ID AS CREATED_FROM_CLAIM_ID
	,CF_ADJ_FROM.ClaimLineCount AS CREATED_FROM_LINE_COUNT
	,CF_ADJ_TO.CLAIM_ID AS CREATED_TO_CLAIM_ID 
	,CF_ADJ_TO.ClaimLineCount AS CREATED_TO_LINE_COUNT
Into #A
From
	(
	 --Select CF.CLAIM_ID, CF.CREATED_FROM_CLAIM_ID, Count(CF.CLAIM_ID) AS ClaimLineCount
	 --Select CF.CLAIM_ID, CF.ADJSTD_CLAIM_ID, CF.CREATED_FROM_CLAIM_ID, Count(CF.CLAIM_ID) AS ClaimLineCount
	 Select CF.CLAIM_ID, Count(*) AS ClaimLineCount
	 From dbo.CLAIM_FACT AS CF --Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' 
		join CLAIM_DIM CD on CF.CLAIM_KEY = CD.CLAIM_KEY and CD.REVERSAL_IND = 'N'
		Inner Join #ADJCLMS AS ADJCLMS ON CF.CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID AND ADJCLMS.ADJ_TYPE = 'ADJ_TO'	-- 12/21/15 JEP - Needed to only include incremental claims
	 Where CF.ADJSTD_CLAIM_ID <> '' OR CF.CREATED_FROM_CLAIM_ID <> ''
	 Group By CF.CLAIM_ID--, CF.ADJSTD_CLAIM_ID, CF.CREATED_FROM_CLAIM_ID
	 --Group By CF.CLAIM_ID, CF.CREATED_FROM_CLAIM_ID
	) AS CF_ADJ_TO
	Inner Join 
	(
	 Select CF.CLAIM_ID, CF.CORRECTED_CLAIM_ID, Count(CF.CLAIM_ID) AS ClaimLineCount
	 From dbo.CLAIM_FACT AS CF --Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS'  
		join CLAIM_DIM CD on CF.CLAIM_KEY = CD.CLAIM_KEY and CD.REVERSAL_IND = 'N'
		Inner Join #ADJCLMS AS ADJCLMS ON CF.CORRECTED_CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID AND ADJCLMS.ADJ_TYPE = 'ADJ_TO'	-- 12/21/15 JEP - Needed to only include incremental claims
	 Where CF.CORRECTED_CLAIM_ID <> ''
	 Group By CF.CLAIM_ID, CF.CORRECTED_CLAIM_ID
	) AS CF_ADJ_FROM
	ON CF_ADJ_FROM.CORRECTED_CLAIM_ID = CF_ADJ_TO.CLAIM_ID
--	   AND CF_ADJ_FROM.CLAIM_ID = CF_ADJ_TO.CREATED_FROM_CLAIM_ID
Where 
	--CF_ADJ_FROM.ClaimLineCount <> CF_ADJ_TO.ClaimLineCount
	CF_ADJ_FROM.ClaimLineCount > CF_ADJ_TO.ClaimLineCount

--	CF_HX.CLAIM_ID IN ('080770005301','080770005300','080770005302') OR CF_ADJ_TO.CLAIM_ID IN ('080770005301','080770005300','080770005302')
--Select * From #A Where CREATED_FROM_CLAIM_ID IN ('080770005301','080770005300','080770005302') OR CREATED_TO_CLAIM_ID IN ('080770005301','080770005300','080770005302')
--Select * From dbo.CLAIM_FACT Where CLAIM_ID Like '0807700053%' Order By CLAIM_ID,CLAIM_NUM
			
-- Claims where the adj to Claim has more lines than the Hx Claim
IF OBJECT_ID('tempdb.dbo.#B') IS NOT NULL DROP TABLE #B
Select 
	CF_HX.CLAIM_ID AS CREATED_FROM_CLAIM_ID
	,CF_HX.ClaimLineCount AS CREATED_FROM_LINE_COUNT
	,CF_ADJ_TO.CLAIM_ID AS CREATED_TO_CLAIM_ID 
	,CF_ADJ_TO.ClaimLineCount AS CREATED_TO_LINE_COUNT
Into #B
From
	(
	 Select CF.CLAIM_ID, CF.CREATED_FROM_CLAIM_ID, Count(CF.CLAIM_ID) AS ClaimLineCount
	 From dbo.CLAIM_FACT AS CF --Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY
		join CLAIM_DIM CD on CF.CLAIM_KEY = CD.CLAIM_KEY and CD.REVERSAL_IND = 'N'
		Inner Join #ADJCLMS AS ADJCLMS ON CF.CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID AND ADJCLMS.ADJ_TYPE = 'ADJ_TO'	-- 12/21/15 JEP - Needed to only include incremental claims
	 --Where CD.SOURCE_CD = 'FACETS' AND CF.CREATED_FROM_CLAIM_ID <> '' AND SubString(CF.CLAIM_ID,11,2) = '00'	-- AND CORRECTED_CLAIM_ID = ''
	 Where CF.CREATED_FROM_CLAIM_ID <> '' AND SubString(CF.CLAIM_ID,11,2) = '00'	-- AND CORRECTED_CLAIM_ID = ''
	 Group By CF.CLAIM_ID, CF.CREATED_FROM_CLAIM_ID
	) AS CF_ADJ_TO
	Inner Join 
	(
	 Select CF.CLAIM_ID, CF.CORRECTED_CLAIM_ID, Count(CF.CLAIM_ID) AS ClaimLineCount
	 From dbo.CLAIM_FACT AS CF --Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY
		join CLAIM_DIM CD on CF.CLAIM_KEY = CD.CLAIM_KEY and CD.REVERSAL_IND = 'N'
		Inner Join #ADJCLMS AS ADJCLMS ON CF.CORRECTED_CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID AND ADJCLMS.ADJ_TYPE = 'ADJ_TO'	-- 12/21/15 JEP - Needed to only include incremental claims
	 --Where CD.SOURCE_CD = 'FACETS' AND CF.CORRECTED_CLAIM_ID <> ''
	 Where CF.CORRECTED_CLAIM_ID <> ''
	 Group By CF.CLAIM_ID, CF.CORRECTED_CLAIM_ID
	) AS CF_HX
	ON CF_HX.CORRECTED_CLAIM_ID = CF_ADJ_TO.CLAIM_ID
	   AND CF_HX.CLAIM_ID = CF_ADJ_TO.CREATED_FROM_CLAIM_ID
Where 
	--CF_ADJ_FROM.ClaimLineCount <> CF_ADJ_TO.ClaimLineCount
	CF_HX.ClaimLineCount < CF_ADJ_TO.ClaimLineCount
Union
Select Distinct
	CF.CREATED_FROM_CLAIM_ID AS CREATED_FROM_CLAIM_ID
	,0 AS CREATED_FROM_LINE_COUNT
	,CF.CLAIM_ID AS CREATED_TO_CLAIM_ID 
	,0 AS CREATED_TO_LINE_COUNT
From
	dbo.CLAIM_FACT AS CF --Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' 
	join CLAIM_DIM CD on CF.CLAIM_KEY = CD.CLAIM_KEY and CD.REVERSAL_IND = 'N'
Where 
	CF.CREATED_FROM_CLAIM_ID IN 
		(
			Select 
				CF_HX.CLAIM_ID AS CREATED_FROM_CLAIM_ID
			From
				(
				 Select CF.CLAIM_ID, CF.CREATED_FROM_CLAIM_ID, Count(CF.CLAIM_ID) AS ClaimLineCount
				 From dbo.CLAIM_FACT AS CF --Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY
					join CLAIM_DIM CD on CF.CLAIM_KEY = CD.CLAIM_KEY and CD.REVERSAL_IND = 'N'
					Inner Join #ADJCLMS AS ADJCLMS ON CF.CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID AND ADJCLMS.ADJ_TYPE = 'ADJ_TO'	-- 12/21/15 JEP - Needed to only include incremental claims
				 Where CF.CREATED_FROM_CLAIM_ID <> '' AND SubString(CF.CLAIM_ID,11,2) = '00'	-- AND CORRECTED_CLAIM_ID = ''
				 --Where CD.SOURCE_CD = 'FACETS' AND CF.CREATED_FROM_CLAIM_ID <> '' AND SubString(CF.CLAIM_ID,11,2) = '00'	-- AND CORRECTED_CLAIM_ID = ''
				 Group By CF.CLAIM_ID, CF.CREATED_FROM_CLAIM_ID
				) AS CF_ADJ_TO
				Inner Join 
				(
				 Select CF.CLAIM_ID, CF.CORRECTED_CLAIM_ID, Count(CF.CLAIM_ID) AS ClaimLineCount
				 From dbo.CLAIM_FACT AS CF --Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY
					join CLAIM_DIM CD on CF.CLAIM_KEY = CD.CLAIM_KEY and CD.REVERSAL_IND = 'N'
					Inner Join #ADJCLMS AS ADJCLMS ON CF.CORRECTED_CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID AND ADJCLMS.ADJ_TYPE = 'ADJ_TO'	-- 12/21/15 JEP - Needed to only include incremental claims
				 Where CF.CORRECTED_CLAIM_ID <> ''
				 --Where CD.SOURCE_CD = 'FACETS' AND CF.CORRECTED_CLAIM_ID <> ''
				 Group By CF.CLAIM_ID, CF.CORRECTED_CLAIM_ID
				) AS CF_HX
				ON CF_HX.CORRECTED_CLAIM_ID = CF_ADJ_TO.CLAIM_ID
				   AND CF_HX.CLAIM_ID = CF_ADJ_TO.CREATED_FROM_CLAIM_ID
			Where 
				--CF_ADJ_FROM.ClaimLineCount <> CF_ADJ_TO.ClaimLineCount
				CF_HX.ClaimLineCount < CF_ADJ_TO.ClaimLineCount
		)
	AND SubString(CF.CLAIM_ID,11,2) > '00'
-- Select * From #B

-- Status 93/97 Claims and their Adj To Counterparts
IF OBJECT_ID('tempdb.dbo.#C') IS NOT NULL DROP TABLE #C
Select Distinct
	CF_ADJ_FROM.CLAIM_ID AS CREATED_FROM_CLAIM_ID
	,CF_ADJ_TO.CLAIM_ID AS CREATED_TO_CLAIM_ID 
Into #C
From
	(dbo.CLAIM_FACT AS CF_ADJ_FROM 
	 Inner Join dbo.CLAIM_DIM AS CD 
		ON CF_ADJ_FROM.CLAIM_KEY = CD.CLAIM_KEY
			AND CD.STS_CD IN ('93','97')
			AND CF_ADJ_FROM.CORRECTED_CLAIM_ID <> ''
			AND CD.SOURCE_CD = 'FACETS' 
			and CD.REVERSAL_IND = 'N'
	)
	Inner Join dbo.CLAIM_FACT AS CF_ADJ_TO
		ON CF_ADJ_FROM.CORRECTED_CLAIM_ID = CF_ADJ_TO.CLAIM_ID 
			AND CF_ADJ_TO.ADJSTD_CLAIM_ID <> ''
	join CLAIM_DIM CD_ADJ_TO on CF_ADJ_TO.CLAIM_KEY = CD_ADJ_TO.CLAIM_KEY and CD_ADJ_TO.REVERSAL_IND = 'N'
--Select * From #C

-- Populating Claims Adjustments Scenarios
-- =======================================

Truncate Table dbo.ZZ_WORKING_CLAIM_ADJ
--Drop Table dbo.ZZ_WORKING_CLAIM_ADJ

Insert Into dbo.ZZ_WORKING_CLAIM_ADJ
(
	ADJFROM_CLCL_ID
	,ADJFROM_CLCL_CUR_STS
	,ADJFROM_CLCL_LAST_ACT_DTM
	,ADJFROM_CLCL_PAID_DT
	,ADJFROM_CLCL_TOT_CHG
	,ADJFROM_CLCL_TOT_PAYABLE
	,ADJTO_CLCL_ID
	,HX_CLCL_ID
	,UPDATE_CD
	,ADJTO_LINES_FLAG
	,HX_ADJTO_LINES_FLAG
	,SOURCE_CD
	,SOURCE_DESC
	,SOURCE_GRP
)
	-- Adjusted From Claim Subquery
Select 
	CF.CLAIM_ID AS CLCL_ID,
	CD.STS_CD AS CLCL_CUR_STS,
	CF.LST_ACTN_DT_KEY AS CLCL_LAST_ACT_DTM,
	CF.PD_DT_KEY AS CLCL_PAID_DT,
	CF.HDR_TOT_CHRGD_AMT AS CLCL_TOT_CHG,
	CF.HDR_TOT_PAYBL_AMT AS CLCL_TOT_PAYABLE,
	ISNULL(CF.CORRECTED_CLAIM_ID,'') AS ADJTO_CLCL_ID,
	ISNULL(CF.CREATED_FROM_CLAIM_ID,'') AS CLCL_ID_CRTE_FROM,
	'' AS UPDATE_CD,
	'N' AS ADJTO_LINES_FLAG,
	'N' AS HX_ADJTO_LINES_FLAG,
	CD.SOURCE_CD AS SOURCE_CD,
	CD.SOURCE_DESC AS SOURCE_DESC,
	CD.SOURCE_GRP AS SOURCE_GRP
From dbo.CLAIM_FACT AS CF 
	Inner Join dbo.CLAIM_DIM AS CD 
		ON CF.CLAIM_KEY = CD.CLAIM_KEY 
			AND CD.SOURCE_CD = 'FACETS' 
			AND CF.HDR_IND = 'Y'
			and CD.REVERSAL_IND = 'N'
	Inner Join #ADJCLMS AS ADJCLMS ON CF.CORRECTED_CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID --AND ADJCLMS.ADJ_TYPE <> 'ADJ_TO'
Where 
	CF.CORRECTED_CLAIM_ID <> '' 
	--AND CF.CLAIM_ID like '1460106067%'

/* Testing:

Select * From dbo.ZZ_WORKING_CLAIM_ADJ Where HX_CLCL_ID <> ''

Select CF.*
From dbo.CLAIM_FACT AS CF 
	Inner Join dbo.CLAIM_DIM AS CD 
		ON CF.CLAIM_KEY = CD.CLAIM_KEY 
			AND CD.SOURCE_CD = 'FACETS' 
			AND CF.HDR_IND = 'Y'
	Inner Join #ADJCLMS AS ADJCLMS ON CF.CLAIM_ID = ADJCLMS.ADJ_CLAIM_ID AND ADJCLMS.ADJ_TYPE <> 'ADJ_TO'
Where 
	CF.CORRECTED_CLAIM_ID <> '' 

*/

-- Updates to Adjusted To Claim Fields
Update ADJ
Set	ADJTO_CLCL_CUR_STS = CD.STS_CD
	,ADJTO_CLCL_LAST_ACT_DTM = CF.LST_ACTN_DT_KEY
	,ADJTO_CLCL_PAID_DT = CF.PD_DT_KEY
	,ADJTO_CLCL_TOT_CHG = CF.HDR_TOT_CHRGD_AMT
	,ADJTO_CLCL_TOT_PAYABLE = CF.HDR_TOT_PAYBL_AMT
From dbo.ZZ_WORKING_CLAIM_ADJ AS ADJ
	Inner Join dbo.CLAIM_FACT AS CF ON ADJ.ADJTO_CLCL_ID = CF.CLAIM_ID AND CF.HDR_IND = 'Y'
	Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' and CD.REVERSAL_IND = 'N'

-- Updates to Hx Converted Claim Fields
Update ADJ
Set	HX_CLCL_CUR_STS = CD.STS_CD
	,HX_CLCL_LAST_ACT_DTM = CF.LST_ACTN_DT_KEY
	,HX_CLCL_PAID_DT = CF.PD_DT_KEY
	,HX_CLCL_TOT_CHG = CF.HDR_TOT_CHRGD_AMT
	,HX_CLCL_TOT_PAYABLE = CF.HDR_TOT_PAYBL_AMT
From dbo.ZZ_WORKING_CLAIM_ADJ AS ADJ
	Inner Join dbo.CLAIM_FACT AS CF ON ADJ.HX_CLCL_ID = CF.CLAIM_ID AND CF.HDR_IND = 'Y'
	Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' and CD.REVERSAL_IND = 'N'

-- Claims where the adj to claims has fewer lines than the adj from claim
Update ADJ
Set	ADJTO_LINES_FLAG = 
	CASE 
		WHEN A.CREATED_TO_CLAIM_ID IS NOT NULL AND A.CREATED_FROM_CLAIM_ID IS NOT NULL THEN 'Y'
		ELSE 'N'
	 END
From dbo.ZZ_WORKING_CLAIM_ADJ AS ADJ
	Inner Join #A AS A
		ON ADJ.ADJTO_CLCL_ID = A.CREATED_TO_CLAIM_ID
			OR ADJ.ADJFROM_CLCL_ID = A.CREATED_FROM_CLAIM_ID

-- Claims where the adj to Claim has more lines than the Hx Claim
Update ADJ
Set	HX_ADJTO_LINES_FLAG = 
	CASE 
		WHEN B.CREATED_TO_CLAIM_ID IS NOT NULL AND B.CREATED_FROM_CLAIM_ID IS NOT NULL THEN 'Y'
		ELSE 'N'
	 END
From dbo.ZZ_WORKING_CLAIM_ADJ AS ADJ
	Inner Join #B AS B
		ON ADJ.ADJTO_CLCL_ID = B.CREATED_TO_CLAIM_ID
			OR ADJ.ADJFROM_CLCL_ID = B.CREATED_FROM_CLAIM_ID

-- Status 93/97 Claims and their Adj To Counterparts
DELETE dbo.ZZ_WORKING_CLAIM_ADJ
From dbo.ZZ_WORKING_CLAIM_ADJ AS ADJ
	Inner Join #C AS C
		ON ADJ.ADJTO_CLCL_ID = C.CREATED_TO_CLAIM_ID
			OR ADJ.ADJFROM_CLCL_ID = C.CREATED_FROM_CLAIM_ID



-- ===============================================================================

-- Update Status 93/97 claims setting Adj fields to Zero as nothing was really paid
/* 2018-03-22, jrh, commenting out - no longer need for reversal logic
Update dbo.CLAIM_FACT
Set
	ADJ_PD_DT_KEY = PD_DT_KEY
	,ADJ_CLAIM_ALWD_AMT = 0
	,ADJ_CLAIM_CHRGD_AMT = 0
	,ADJ_CLAIM_COIN_AMT = 0
	,ADJ_CLAIM_COPAY_AMT = 0
	,ADJ_CLAIM_DSALWD_AMT = 0
	,ADJ_CLAIM_PD_AMT = 0
	,ADJ_CNSDR_CHRG_AMT = 0
	,ADJ_DED_AMT = 0
	,ADJ_DISC_AMT = 0
	,ADJ_PAT_PD_AMT = 0
	,ADJ_PROV_PD_AMT = 0
	,ADJ_RSK_WTHD_AMT = 0
	,ADJ_UNITS_OF_SERV_NUM = 0
	,ADJ_ALWD_UNITS_OF_SERV_NUM = 0
	,ADJ_PAT_TOT_LIAB_AMT = 0
	,ADJ_PAT_LIAB_DSALWD_AMT = 0
	,ADJ_ORIG_CLAIM_PD_AMT = 0
	,ADJ_COB_AMT = 0
	,ADJ_COB_CHG_AMT = 0
	,ADJ_ORIG_RSK_WTHD_AMT = 0
From 
	dbo.CLAIM_FACT AS CF 
		Inner Join dbo.CLAIM_DIM AS CD 
			ON CF.CLAIM_KEY = CD.CLAIM_KEY
				AND CD.STS_CD IN ('93','97')
				AND CD.SOURCE_CD = 'FACETS' 
Where 
	CF.CORRECTED_CLAIM_ID <> '' 
*/

-- Update to Claims where the adj to claims has fewer lines than the adj from claim 
/* 2018-03-22, jrh, commenting out - no longer need for reversal logic
Update dbo.CLAIM_FACT
Set
	ADJ_PD_DT_KEY = PD_DT_KEY
	,ADJ_CLAIM_ALWD_AMT = 0
	,ADJ_CLAIM_CHRGD_AMT = 0
	,ADJ_CLAIM_COIN_AMT = 0
	,ADJ_CLAIM_COPAY_AMT = 0
	,ADJ_CLAIM_DSALWD_AMT = 0
	,ADJ_CLAIM_PD_AMT = 0
	,ADJ_CNSDR_CHRG_AMT = 0
	,ADJ_DED_AMT = 0
	,ADJ_DISC_AMT = 0
	,ADJ_PAT_PD_AMT = 0
	,ADJ_PROV_PD_AMT = 0
	,ADJ_RSK_WTHD_AMT = 0
	,ADJ_UNITS_OF_SERV_NUM = 0
	,ADJ_ALWD_UNITS_OF_SERV_NUM = 0
	,ADJ_PAT_TOT_LIAB_AMT = 0
	,ADJ_PAT_LIAB_DSALWD_AMT = 0
	,ADJ_ORIG_CLAIM_PD_AMT = 0
	,ADJ_COB_AMT = 0
	,ADJ_COB_CHG_AMT = 0
	,ADJ_ORIG_RSK_WTHD_AMT = 0
From 
	dbo.CLAIM_FACT AS CF Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' 
Where 
	--SUBSTRING(CF.CLAIM_ID,1,10) IN (Select Distinct SUBSTRING(CREATED_TO_CLAIM_ID,1,10) From #A)
	--AND CF.CLAIM_ID NOT IN (Select CREATED_FROM_CLAIM_ID From #A)  -- Added JEP 5-8-2012, Commented out 3/4/2013 JEP
	CF.CLAIM_ID IN (Select CREATED_TO_CLAIM_ID From #A) -- Original JEP 5-8-2012, Uncommented 3/4/2013 JEP
*/
--Select * From #A

/* 2018-03-22, jrh, commenting out - no longer need for reversal logic
-- Update to Claims where the adj to Claim has more lines than the Hx Claim
-- Also includes Adj to Claims that have additionally been adjusted further 
Update dbo.CLAIM_FACT
Set
	ADJ_PD_DT_KEY = PD_DT_KEY
	,ADJ_CLAIM_ALWD_AMT = 0
	,ADJ_CLAIM_CHRGD_AMT = 0
	,ADJ_CLAIM_COIN_AMT = 0
	,ADJ_CLAIM_COPAY_AMT = 0
	,ADJ_CLAIM_DSALWD_AMT = 0
	,ADJ_CLAIM_PD_AMT = 0
	,ADJ_CNSDR_CHRG_AMT = 0
	,ADJ_DED_AMT = 0
	,ADJ_DISC_AMT = 0
	,ADJ_PAT_PD_AMT = 0
	,ADJ_PROV_PD_AMT = 0
	,ADJ_RSK_WTHD_AMT = 0
	,ADJ_UNITS_OF_SERV_NUM = 0
	,ADJ_ALWD_UNITS_OF_SERV_NUM = 0
	,ADJ_PAT_TOT_LIAB_AMT = 0
	,ADJ_PAT_LIAB_DSALWD_AMT = 0
	,ADJ_ORIG_CLAIM_PD_AMT = 0
	,ADJ_COB_AMT = 0
	,ADJ_COB_CHG_AMT = 0
	,ADJ_ORIG_RSK_WTHD_AMT = 0
From 
	dbo.CLAIM_FACT AS CF --Inner Join dbo.CLAIM_DIM AS CD ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' 
Where 
	--SUBSTRING(CF.CLAIM_ID,1,10) IN (Select Distinct SUBSTRING(CREATED_TO_CLAIM_ID,1,10) From #B)
	--AND CF.CLAIM_ID NOT IN (Select CREATED_FROM_CLAIM_ID From #B)  -- Added JEP 5-8-2012
	CF.CLAIM_ID IN (Select Distinct CREATED_TO_CLAIM_ID From #B) -- 12/21/2015 JEP - Enabled as only want incremental to deal with adjusted To Claim
*/
-- Select * From #B

-- ===============================================================================

/*
Update ZZ_WORKING_CLAIM_ADJ 
Set ADJTO_CLCL_ID = ISNULL(ADJTO_CLCL_ID,'')
	,HX_CLCL_ID = ISNULL(HX_CLCL_ID,'')
	,UPDATE_CD = ''
	,ADJTO_LINES_FLAG = ISNULL(ADJTO_LINES_FLAG,'N')
	,HX_ADJTO_LINES_FLAG = ISNULL(HX_ADJTO_LINES_FLAG,'N')
*/

-- ======================================================================================
-- Update Scenario 1: Case where you adjust 00 status 02 claim against its Hx counterpart
-- ======================================================================================
Update dbo.ZZ_WORKING_CLAIM_ADJ
Set UPDATE_CD = 'S1'
--Select * From dbo.ZZ_WORKING_CLAIM_ADJ
Where 
	(
		ADJTO_CLCL_CUR_STS = '02'
		AND SubString(ADJTO_CLCL_ID,11,2) = '00'
		AND SubString(HX_CLCL_ID,11,2) = ''
	)

	--AND SOURCE_CD = 'FACETS'


-- ======================================================================================================
-- Update Scenario 2: Where the 00 status 91 claim is adjusted against its Hx counterpart; Where at least
-- one of the amount fields differs between the 89 Hx claims and the 91 claim;
-- excludes 00 claims that have a 01 adjusted to claim that has the same exact values (small number)
-- ======================================================================================================
Update dbo.ZZ_WORKING_CLAIM_ADJ
Set UPDATE_CD = 'S2'
--Select * From dbo.ZZ_WORKING_CLAIM_ADJ
Where 
	ADJTO_CLCL_ID IN 
		(
			Select DISTINCT ADJFROM_CLCL_ID 
			From ZZ_WORKING_CLAIM_ADJ
			Where 
				HX_CLCL_ID <> '' 
				AND HX_CLCL_ID IS NOT NULL
				AND ADJFROM_CLCL_CUR_STS = '91'
				AND SubString(ADJFROM_CLCL_ID,11,2) = '00'
				AND SubString(HX_CLCL_ID,11,2) = ''	-- Added 7/15 JEP
				AND 
				(
				 --ABS(ADJFROM_CLCL_PA_PAID_AMT - HX_CLCL_PA_PAID_AMT) > .5
				 ABS(ADJFROM_CLCL_TOT_CHG - HX_CLCL_TOT_CHG) > .5
				 OR ABS(ADJFROM_CLCL_TOT_PAYABLE - HX_CLCL_TOT_PAYABLE) > .5
				)
				AND 
				(
				 --ABS(ADJFROM_CLCL_PA_PAID_AMT - ADJTO_CLCL_PA_PAID_AMT) > .5
				 ABS(ADJFROM_CLCL_TOT_CHG - ADJTO_CLCL_TOT_CHG) > .5
				 OR ABS(ADJFROM_CLCL_TOT_PAYABLE - ADJTO_CLCL_TOT_PAYABLE) > .5
				)
		)
	AND UPDATE_CD = ''


-- ========================================================================
-- Update Scenario 3/4: Where the 00 claim is equivalent to the 01 claim; 
-- In this case, we adjust the 01 claim directly against its Hx counterpart
-- And set the 00 claim's adjustment fields to zero
-- ========================================================================
Update dbo.ZZ_WORKING_CLAIM_ADJ
Set UPDATE_CD = 'S3'
--Select * From dbo.ZZ_WORKING_CLAIM_ADJ
Where 
	HX_CLCL_ID <> '' 
	AND HX_CLCL_ID IS NOT NULL
	AND ADJFROM_CLCL_CUR_STS = '91'
	AND SubString(ADJFROM_CLCL_ID,11,2) = '00'
	AND 
	(
	 --ABS(ADJFROM_CLCL_PA_PAID_AMT - HX_CLCL_PA_PAID_AMT) > .5
	 ABS(ADJFROM_CLCL_TOT_CHG - HX_CLCL_TOT_CHG) > .5
	 OR ABS(ADJFROM_CLCL_TOT_PAYABLE - HX_CLCL_TOT_PAYABLE) > .5
	)
	AND 
	(
	 --ABS(ADJFROM_CLCL_PA_PAID_AMT - ADJTO_CLCL_PA_PAID_AMT) <= .5
	 ABS(ADJFROM_CLCL_TOT_CHG - ADJTO_CLCL_TOT_CHG) <= .5
	 AND ABS(ADJFROM_CLCL_TOT_PAYABLE - ADJTO_CLCL_TOT_PAYABLE) <= .5
	)
	AND UPDATE_CD = ''

Update dbo.ZZ_WORKING_CLAIM_ADJ
Set UPDATE_CD = 'S4'
--Select * From dbo.ZZ_WORKING_CLAIM_ADJ
Where 
	ADJTO_CLCL_ID IN (Select ADJFROM_CLCL_ID From ZZ_WORKING_CLAIM_ADJ Where UPDATE_CD = 'S3')
	AND UPDATE_CD = ''

-- Update to 00 Claims to set the S3 related records Adj fields to zero
/* 2018-03-22, jrh, commenting out - no longer need for reversal logic
Update CF
Set
	ADJ_PD_DT_KEY = PD_DT_KEY
	,ADJ_CLAIM_ALWD_AMT = 0
	,ADJ_CLAIM_CHRGD_AMT = 0
	,ADJ_CLAIM_COIN_AMT = 0
	,ADJ_CLAIM_COPAY_AMT = 0
	,ADJ_CLAIM_DSALWD_AMT = 0
	,ADJ_CLAIM_PD_AMT = 0
	,ADJ_CNSDR_CHRG_AMT = 0
	,ADJ_DED_AMT = 0
	,ADJ_DISC_AMT = 0
	,ADJ_PAT_PD_AMT = 0
	,ADJ_PROV_PD_AMT = 0
	,ADJ_RSK_WTHD_AMT = 0
	,ADJ_UNITS_OF_SERV_NUM = 0
	,ADJ_ALWD_UNITS_OF_SERV_NUM = 0
	,ADJ_PAT_TOT_LIAB_AMT = 0
	,ADJ_PAT_LIAB_DSALWD_AMT = 0
	,ADJ_ORIG_CLAIM_PD_AMT = 0
	,ADJ_COB_AMT = 0
	,ADJ_COB_CHG_AMT = 0
	,ADJ_ORIG_RSK_WTHD_AMT = 0
From 
	dbo.CLAIM_FACT AS CF 
		Inner Join dbo.CLAIM_DIM AS CD 
			ON CF.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' 
		Inner Join 
		  (
			Select Distinct ADJTO_CLCL_ID
			From dbo.ZZ_WORKING_CLAIM_ADJ
			Where UPDATE_CD = 'S4'
		  ) AS A
			ON CF.CLAIM_ID = A.ADJTO_CLCL_ID
*/

-- ==============================================================================================================
-- Update Scenario 5/6: Where the 00 status 91 claim is equivalent to the Hx claim but the 01 claim is different; 
-- In this case, we adjust the 01 claim directly against its Hx counterpart and set the Hx claim
-- adjustment fields to zero and set the 00 claim's Adj Paid date to the HX paid date
-- CHANGE 7/15/2009: Nullifying the 00 claims Adj Fields and leaving Hx Adj Fields intact
-- ==============================================================================================================
Update dbo.ZZ_WORKING_CLAIM_ADJ
Set UPDATE_CD = 'S5'
--Select * From dbo.ZZ_WORKING_CLAIM_ADJ
Where 
	HX_CLCL_ID <> '' 
	AND HX_CLCL_ID IS NOT NULL
	AND ADJFROM_CLCL_CUR_STS = '91'
	AND SubString(ADJFROM_CLCL_ID,11,2) = '00'
	AND SubString(ADJTO_CLCL_ID,11,2) = '01'
	AND 
	(
	 --ABS(ADJFROM_CLCL_PA_PAID_AMT - HX_CLCL_PA_PAID_AMT) <= .5
	 ABS(ADJFROM_CLCL_TOT_CHG - HX_CLCL_TOT_CHG) <= .5
	 AND ABS(ADJFROM_CLCL_TOT_PAYABLE - HX_CLCL_TOT_PAYABLE) <= .5
	)
	AND 
	(
	 --ABS(ADJFROM_CLCL_PA_PAID_AMT - ADJTO_CLCL_PA_PAID_AMT) > .5
	 ABS(ADJFROM_CLCL_TOT_CHG - ADJTO_CLCL_TOT_CHG) > .5
	 OR ABS(ADJFROM_CLCL_TOT_PAYABLE - ADJTO_CLCL_TOT_PAYABLE) > .5
	)
	AND UPDATE_CD = ''

--Testing:  
--Select 
--	*
--	,ABS(ADJFROM_CLCL_PA_PAID_AMT - HX_CLCL_PA_PAID_AMT)
--	,ABS(ADJFROM_CLCL_TOT_CHG - HX_CLCL_TOT_CHG)
--	,ABS(ADJFROM_CLCL_TOT_PAYABLE - HX_CLCL_TOT_PAYABLE)
--From ZZ_WORKING_CLAIM_ADJ 
--Where ADJFROM_CLCL_ID = '072990023500'

Update dbo.ZZ_WORKING_CLAIM_ADJ
Set UPDATE_CD = 'S6'
--Select * From dbo.ZZ_WORKING_CLAIM_ADJ
Where 
	ADJFROM_CLCL_ID IN (Select HX_CLCL_ID From dbo.ZZ_WORKING_CLAIM_ADJ Where UPDATE_CD = 'S5')
	AND UPDATE_CD = ''


--Select * From dbo.ZZ_WORKING_CLAIM_ADJ Where HX_CLCL_ID = '0697097095'  
--Select * From dbo.ZZ_WORKING_CLAIM_ADJ Where ADJFROM_CLCL_ID = '081260025000'


-- =======================================================================================================================
-- Update Scenario 7: Where the adjusted to claim can be adjusted against its counterpart; excludes all other ID's flagged
-- =======================================================================================================================
Update dbo.ZZ_WORKING_CLAIM_ADJ
Set UPDATE_CD = 'S7'
--Select * From dbo.ZZ_WORKING_CLAIM_ADJ
Where
	( 
	 UPDATE_CD IS NULL
	 OR UPDATE_CD = ''
	)


-- =======================================================================================================================
-- Update ADJ_PD_DT_KEY on CLAIM_FACT. Only records with update code S4 or S6
-- =======================================================================================================================
UPDATE cfTo
	set ADJ_PD_DT_KEY = cfFrom.PD_DT_KEY
from CLAIM_FACT cfTo
	join [dbo].[VW_WORKING_CLAIM_ADJ] adj
		on adj.ADJTO_CLCL_ID = cfTo.CLAIM_ID
	join CLAIM_DIM cdTo
		on cfTo.CLAIM_KEY = cdTo.CLAIM_KEY
	join CLAIM_FACT cfFrom
		on adj.ADJFROM_CLCL_ID = cfFrom.CLAIM_ID
		and cfFrom.CLAIM_NUM = 1	--reduce the number of dups that actually return
	join CLAIM_DIM cdFrom
		on cfFrom.CLAIM_KEY = cdFrom.CLAIM_KEY
where UPDATE_CD in ('S4','S6')
	and cdTo.REVERSAL_IND = 'N'
	and cdFrom.REVERSAL_IND = 'N'


--Select *
--From ZZ_WORKING_CLAIM_ADJ
--Where 
--	UPDATE_CD = 'S5'
--	AND SubString(ADJTO_CLCL_ID,11,2) = '00'
--
--Select UPDATE_CD, Count(*)
--From ZZ_WORKING_CLAIM_ADJ
--Group By UPDATE_CD
--Order By UPDATE_CD
--
--
--Select * From FACETS.dbo.CMCV_CLCL_BASE Where CLCL_ID_ADJ_TO = '081260025000'
--Select * From FACETS.dbo.CMCV_CLCL_BASE Where CLCL_ID = '081260025000'
--Select * From FACETS.dbo.CMCV_CLCL_BASE Where CLCL_ID = '081260025001'

--Test Execution:
--UPDATE HPXR.dbo.CLAIM_FACT
--SET 
--	ADJ_PD_DT_KEY = PD_DT_KEY
--	,ADJ_CLAIM_ALWD_AMT = CLAIM_ALWD_AMT
--	,ADJ_CLAIM_CHRGD_AMT = CLAIM_CHRGD_AMT
--	,ADJ_CLAIM_COIN_AMT = CLAIM_COIN_AMT
--	,ADJ_CLAIM_COPAY_AMT = CLAIM_COPAY_AMT
--	,ADJ_CLAIM_DSALWD_AMT = CLAIM_DSALWD_AMT
--	,ADJ_CLAIM_PD_AMT = CLAIM_PD_AMT
--	,ADJ_CNSDR_CHRG_AMT = CNSDR_CHRG_AMT
--	,ADJ_DED_AMT = DED_AMT
--	,ADJ_DISC_AMT = DISC_AMT
--	,ADJ_PAT_PD_AMT = PAT_PD_AMT
--	,ADJ_PROV_PD_AMT = PROV_PD_AMT
--	,ADJ_RSK_WTHD_AMT = RSK_WTHD_AMT
--	,ADJ_UNITS_OF_SERV_NUM = UNITS_OF_SERV_NUM
--	,ADJ_ALWD_UNITS_OF_SERV_NUM = ALWD_UNITS_OF_SERV_NUM
--	,ADJ_PAT_TOT_LIAB_AMT = PAT_TOT_LIAB_AMT
--	,ADJ_PAT_LIAB_DSALWD_AMT = PAT_LIAB_DSALWD_AMT
--WHERE
--	CORRECTED_CLAIM_ID <> ''
--	OR ADJSTD_CLAIM_ID <> ''
--	OR CREATED_FROM_CLAIM_ID <> ''
--; TRUNCATE TABLE ZZ_WORKING_CLAIM_ADJ
--; EXEC PR_POPULATE_ZZ_WORKING_CLAIM_ADJ


-- Temporary Table Cleanup:
-- ========================
IF OBJECT_ID('tempdb.dbo.#A') IS NOT NULL DROP TABLE #A
IF OBJECT_ID('tempdb.dbo.#B') IS NOT NULL DROP TABLE #B
IF OBJECT_ID('tempdb.dbo.#C') IS NOT NULL DROP TABLE #C
IF OBJECT_ID('tempdb.dbo.#ADJCLMS') IS NOT NULL DROP TABLE #ADJCLMS


RETURN 0

GO

IF OBJECT_ID('dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_CLAIM_ADJ >>>'
go
