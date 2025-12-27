
USE [HPXR]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

-- Testing: EXEC dbo.spPaidBasis

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = object_id(N'[dbo].spPaidBasis') and type in ('P') )
BEGIN
    DROP PROCEDURE dbo.spPaidBasis
    IF EXISTS (SELECT * FROM sys.objects WHERE object_id = object_id(N'[dbo].spPaidBasis') and type in ('P') )
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spPaidBasis >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spPaidBasis >>>'
END
GO

----------------------------------------------------Premium-------------------------------------------------------------
CREATE PROCEDURE [dbo].[spPaidBasis]

AS

/*******************************************************************************
HEADER_BEGIN;

AUTHOR: Tim Cooper
;
REVISION_HISTORY:

Date		Modified By	Version		Description
----------------------------------------------------------------------------------------------------------------------------------------------------------
7-18-2007  T. Cooper    1.0         Initially written
7-30-2007  T. Cooper    1.0         Fix to Subscriber Commission, Case 2
8-27-2007  T. Cooper    1.0         Added DiscretionaryCommission
11-19-2007  T. Cooper    1.0        Short term coverage support
12-7-2007	J. Pilsworth	1.0 Changed db references to get rid of "_BASE"
01-14-2008	Chitra		1.1 Commented the Short Term Support code as it has not been tested in SIT 	
03-04-2007 	Sunil Kantilal	1.2 Correction to the Commission  Calculations
03-12-2007 	Sunil Kantilal	1.2 Removed redundant use of temp tables and vwBillingFact
04-17-2007 	Sunil Kantilal	1.3 Added Jody changes to backup the table before truncation with datestamp
04-16-2008  Chitra          1.4 Changed to fetch the L1 Fees Posted in the reporting month rather than for due date 
04-17-2008 	Sunil Kantilal	1.5 Corrected Discretionary Commission Expression and did some performance tuning of the procedure
04-17-2008 	Sunil Kantilal	2.0 Baselined Version for Wave 1
04-22-2008 	Sunil Kantilal	2.1 Accomadate the Wave 2 data in Wave 1 reports
06-11-2008  Sunil Kantilal  2.2 Commission code changed to take care of schedule ID changing over time for give entity
06-19-2008  Sunil Kantilal  2.3 Changes to the Discretionary Premium based on the changes to the production
09-16-2008  Sunil Kantilal  2.4 added Restro group income. Changes to the suspense allocation rules as per latest change request. All receipt 
							allocation is summarized as of month end. This change applies to the Cash ADjustment and Cash Receipts.
09-22-2008  Sunil Kantilal  2.4 Defect on using the RCPT_CREATE_DT to catgeorize the receipt columns. Replaced it with the ACOUNTING_FACT.CREATE_DT
10-22-2008  Sunil Kantilal  2.4 Converted and encapsulated the script into procedure
10-22-2008  Sunil Kantilal  3.0 Baselining of the Wave 2 part without the commission implementation
11-11-2008  Sunil Kantilal	3.1 Change request to modify the logic on Commissin to pick the last arrangement for a given Plan even when terminated while billing
11-20-2008  Sunil Kantilal  3.2 Modified the Premium Considered for commission to exlude the ASO premium components.
05-06-2009  Sunil Kantilal  3.3 Modification to the Receipts peices to remove the CMC_RCPT_RECEIPTS facets references and improve performance by creating temp table.
05-18-2009  Sunil Kantilal  3.4 maintenance and tuning of the code. Removal of FACETS tables,  code changes for optmizing the script.
08-12-2009  Sunil Kantilal  3.5 Defect fixing on the Lockbox receipts getting double added when they are posted back into the correct billing entity.
03-04-2010  Sunil Kantilal  3.6 Defect on one of the DBI for 10/01/2008 missing for Group G0020340 for 32.31. Due to the loading of empty matrix of billing records.
05-26-2010  Sunil Kantilal  3.7 The DBI rows from the 'C' level details in the matrix for individual records had SUB_KEY=0. This mapped to SUB record from member dim.
11-01-2011	Jody Pilsworth	3.8	Facets COST.COST_PCT Cast to Float conversion failing; Removed Cast conversion and respecified.
11-11-2011  Pam Long        3.9 HD 73233, treat LEP (late enrollment penalty) premium as a pass through like HSA. 
03-11-2013	Jody Pilsworth	4.0	Added two temp tables for Cash Receipts updates and supporting indexes against temp and target tables
03-18-2013	Jody Pilsworth	4.1	Added Print statements to better track procedure segment runtimes; Added more temp tables and supporting indexes
03-20-2013	Jody Pilsworth	4.2	Added Temp Table by BILLENT_KEY/PaidBasisReportDt to speed updates;	Consolidated two commission updates to one
03-21-2013	Jody Pilsworth	4.3	Moved updates to HSADiscretionaryFees; 
								Moved the update to the Main PaidBasis table from #BE_PaidBasisBilling_FACT;
								Reset updates for PreviousBalanceForward and CurrentEndingBalance
12-03-2013	Jody Pilsworth	4.4	Added BILL_LVL_CD 'B' for 'Billing Group' to catch APTC related BILLENT_ID's; ONLY billing and not Receipt or Commission
09-02-2015	Jody Pilsworth	4.5 Added temp Table index as well as an index on ACCOUNTING_FACT to speed up queries
03-24-2016	Jody Pilsworth	4.6 Modified Date filters for the subscriber due date being more than one month prior to invoice date
								Sections:
									--Create Temp Table to be used for CASE 1 Loading of the Billing Premium amounts for HSA and Non-HAS
									--CASE 2 Loading of the Billing Premium Amount for HSA and Non-HSA
									--Derive Commissions for CASE 1 Subscriber Premium
04-15-2016	Jody Pilsworth	4.7 Backing out commission changes due to dups
									--Derive Commissions for CASE 1 Subscriber Premium
06-13-2016	Jody Pilsworth	4.8 Fixed Index Drop/Recreate statement
05-15-2017	Jody Pilsworth	4.9 Adding logic in to summarize billing invoices further then the current two months;
								Adding in drop and recreate of Clustered Columnstore index; 
								Adding updates to populate missing GRPSUBGRP_KEYs;
								Also fixing first update for SUB_KEY's of zero, to not create duplicates.
07-28-2017	Jody Pilsworth	5.0 Adding to LEP premium logic by adding 'P','T' to AD.ACCT_TYPE_CD IN ('F','D','P','T')
								Added 'B" to BILL_LVL_CD IN ('S','T','I','B') for APTC premium
10-10-2017	Jody Pilsworth	5.1 Adding group bill level code ‘B’ into Paid Basis on the receipts section to get the APTC
12-01-2018  Jody Pilsworth  5.2 Added filter to exclude RECEIPT_FACT.RCPT_CREAT_DT_KEY being equal to zero
                            5.3 Hyde Amendment Changes!
--------------------------------------------------------------------------------------------------------------------------------------------------------------------

;
CURRENT_VERSION: 5.2
;
DESCRIPTION:
   Populates Pacificsource custom table to HPXR, PaidBasisBILLING_FACT from
   Facets and HPXR data.
;
REQUIREMENTS: Finance Income for each billing entity with A/R and balance details running through every month.

;   
INPUTS: HPxR Datawarehouse billing tables and dimensions.

;
OUTPUTS:
    PaidBasisBILLING_FACT data
;
RETURN_VALUES:
    none
;
HEADER_END;
*******************************************************************************/


-- Creating Backup Table
Declare @SQL nvarchar(500)
Select @SQL = ' Select *'
Select @SQL = @SQL + ' Into dbo.PaidBasisBILLING_FACT_' + Rtrim(Ltrim(Convert(varchar(23),GetDate(),112))) + '_'
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),1,2) + '_'	-- Hour
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),4,2) + '_'	-- Minute
Select @SQL = @SQL + SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),7,2)		-- Seconds
Select @SQL = @SQL + ' From dbo.PaidBasisBILLING_FACT'
-- Testing: Select @SQL
Select 'Backup Table Created: ' + 'dbo.PaidBasisBILLING_FACT_' + Rtrim(Ltrim(Convert(varchar(23),GetDate(),112))) + '_' +
		SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),1,2) + '_' +	-- Hour
		SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),4,2) + '_' +	-- Minute
		SubString(Rtrim(Ltrim(Convert(varchar(23),GetDate(),114))),7,2)			-- Seconds
Execute sp_executesql @SQL

/*=========================================================================================
  ====================================== begin load =======================================*/

TRUNCATE TABLE dbo.PaidBasisBILLING_FACT

PRINT '------------------------------------------------------------------------'
PRINT 'Starting Paid Basis loading'
PRINT getdate()
PRINT '------------------------------------------------------------------------'

-- 3/11/2013 JEP // Drop Index to aid Inserts
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX1_PaidBasisBILLING_FACT' AND object_id = OBJECT_ID('dbo.PaidBasisBILLING_FACT')) DROP INDEX IX1_PaidBasisBILLING_FACT ON dbo.PaidBasisBILLING_FACT
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX2_PaidBasisBILLING_FACT' AND object_id = OBJECT_ID('dbo.PaidBasisBILLING_FACT')) DROP INDEX IX2_PaidBasisBILLING_FACT ON dbo.PaidBasisBILLING_FACT
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX3_PaidBasisBILLING_FACT' AND object_id = OBJECT_ID('dbo.PaidBasisBILLING_FACT')) DROP INDEX IX3_PaidBasisBILLING_FACT ON dbo.PaidBasisBILLING_FACT

-- 5/15/2017 JEP // Adding drop of Clustered Columnstore index
DROP INDEX IF EXISTS [CCI_PaidBasisBILLING_FACT] ON [dbo].[PaidBasisBILLING_FACT];

/*
-- 5/20/2020 JEP:  Make sure and create this on the live table if its been lost!
ALTER TABLE PaidBasisBILLING_FACT ADD CONSTRAINT [PK_PaidBasisBILLING_FACT] PRIMARY KEY NONCLUSTERED 
(
	  [BILLENT_KEY]
      ,[PROD_KEY]
      ,[SUB_KEY]
      ,[LOB_KEY]
      ,[CLASS_KEY]
      ,[PaidBasisReportDt]
      ,[PLAN_KEY]
      ,[BILLENT_ID]
      ,[GRP_SUBGRP_KEY]
) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 100) ON [PRIMARY]
GO
*/

/*
TRUNCATE TABLE dbo.PaidBasisBILLING_FACT;
DROP TABLE #Seed1_PaidBasisBILLING_FACT;
DROP TABLE #Seed2_PaidBasisBILLING_FACT;
*/

--INSERT INTO dbo.PaidBasisBILLING_FACT
SELECT DISTINCT
	 FINAL.BILLENT_KEY
	,FINAL.PROD_KEY
	,FINAL.SUB_KEY
	,FINAL.LOB_KEY
	,FINAL.CLASS_KEY
	--,DATE_DIM.DATE_VALUE AS PaidBasisReportDt
	,LASTDAY.DATE_VALUE AS PaidBasisReportDt
	,FINAL.PLAN_KEY
	,FINAL.BILLENT_ID
	,FINAL.GRP_SUBGRP_KEY
	,0 AS [PaidBasisSUBSB_SUB_PREM_AMT]
	,0 AS [PaidBasisSUBSB_DPNDT_PREM_AMT]
	,0 AS [PaidBasisSUB_CNT]
	,0 AS [PaidBasisDPNDT_CNT]

	,0 AS [PaidBasisDiscretionarySUB_CNT]
	,0 AS [PaidBasisDiscretionaryDPNDT_CNT]
	,0 AS [PaidBasisDiscretionarySUBSB_SUB_PREM_AMT]
	,0 AS [PaidBasisDiscretionarySUBSB_DPNDT_PREM_AMT]

	-- 5/20/2020 New Columns added for Hyde Amendment
	,0 AS [PaidBasisHydeSUBSB_SUB_PREM_AMT]
	,0 AS [PaidBasisHydeSUBSB_DPNDT_PREM_AMT]

	,0 as L1Fees
	,0 as HSAFees
	,0 as HSADiscretionaryFees
	,0 as FeesAndDiscounts
	,0 as PreviousBalanceForward
	,0 as CurrentCashAdjustments
	,0 as CurrentCashReceipts
	,0 as CurrentEndingBalance
	,0 as CurrentBillings

	,0 AS  HSA_SUBSB_SUB_CNT
	,0 AS  HSA_SUBSB_DPNDT_CNT
	,0 AS  HSA_SUBSB_SUB_PREM_AMT
	,0 AS  HSA_SUBSB_DPNDT_PREM_AMT

	,0 as SubscriberCommission
	,0 as CurrentCommission
	,0 as DiscretionaryCommission

INTO #Seed1_PaidBasisBILLING_FACT

FROM 
	(	 
		SELECT DISTINCT
			BILLENT_KEY   
			,PROD_KEY      
			,SUB_KEY       
			,LOB_KEY       
			,CLASS_KEY     
			,PLAN_KEY      
			,BILLENT_ID    
			,GRP_SUBGRP_KEY
			--,MIN(SUBSB_COV_DUE_DT_KEY) SUBSB_COV_DUE_DT_KEY
			,SUBSB_COV_DUE_DT_KEY
		FROM
				(
					SELECT 
 						BF.BILLENT_KEY						AS BILLENT_KEY
 					,isnull(BF.PROD_KEY,0)             AS PROD_KEY
 					,isnull(BF.SUB_KEY,0)              AS SUB_KEY
 					,isnull(BF.LOB_KEY,0)			   AS LOB_KEY
 					,isnull(BF.CLASS_KEY,0)            AS CLASS_KEY
 					,isnull(BF.PLAN_KEY,0)             AS PLAN_KEY
 					,isnull(BF.BILLENT_ID,'')          AS BILLENT_ID
 					,isnull(BF.GRP_SUBGRP_KEY,0)       AS GRP_SUBGRP_KEY
					,(BF.SUBSB_COV_DUE_DT_KEY)		   AS SUBSB_COV_DUE_DT_KEY
				FROM BILLING_FACT BF 
				WHERE DETAIL_LVL_CD = 'S' --AND SUB_KEY = 20048231

				UNION

				SELECT
					coalesce(FINAL.BILLENT_KEY,FINAL2.BILLENT_KEY)         AS BILLENT_KEY
					,coalesce(FINAL.PROD_KEY,FINAL2.PROD_KEY,0)             AS PROD_KEY
					,coalesce(FINAL.SUB_KEY,0)								AS SUB_KEY
					,coalesce(FINAL.LOB_KEY,FINAL2.LOB_KEY)					AS LOB_KEY
					,ISNULL(FINAL.CLASS_KEY,0)								AS CLASS_KEY
					,coalesce(FINAL.PLAN_KEY,FINAL2.PLAN_KEY,0)             AS PLAN_KEY
					,coalesce(FINAL.BILLENT_ID,FINAL2.BILLENT_ID)           As BILLENT_ID
					,coalesce(FINAL.GRP_SUBGRP_KEY,FINAL2.GRP_SUBGRP_KEY,0) AS GRP_SUBGRP_KEY
					,(FINAL2.COV_DUE_DT_KEY)								AS SUBSB_COV_DUE_DT_KEY
				FROM
					BILLING_FACT AS FINAL2 
					LEFT OUTER JOIN	BILLING_FACT AS FINAL 
						ON 
							FINAL.BILLENT_KEY     =     FINAL2.BILLENT_KEY   
							AND FINAL.PROD_KEY        =     FINAL2.PROD_KEY      
							AND FINAL.PLAN_KEY        =     FINAL2.PLAN_KEY      
							AND FINAL.GRP_SUBGRP_KEY  =     FINAL2.GRP_SUBGRP_KEY
							AND FINAL.SUBSB_COV_DUE_DT_KEY = FINAL2.COV_DUE_DT_KEY  
							AND FINAL.DETAIL_LVL_CD='S' 
				WHERE 
				FINAL2.DETAIL_LVL_CD='C' 
				AND coalesce(FINAL.CLASS_KEY,0)=0 
				--AND FINAL2.SUB_KEY = 20048231
				--AND FINAL.SUB_KEY = 20048231
		) FINAL_INNER
		--GROUP BY 
		--		 BILLENT_KEY   
		--		,PROD_KEY      
		--		,SUB_KEY       
		--		,LOB_KEY       
		--		,CLASS_KEY     
		--		,PLAN_KEY      
		--		,BILLENT_ID    
		--		,GRP_SUBGRP_KEY
	) FINAL 
	INNER JOIN DATE_DIM AS SUBCOV_DT 
		ON 
			FINAL.SUBSB_COV_DUE_DT_KEY=SUBCOV_DT.DT_KEY AND 
			SUBCOV_DT.YEAR_VALUE >= 2000 AND 
			SUBCOV_DT.DT_KEY < 21991101
	INNER JOIN (SELECT YEAR_VALUE, MONTH_NUMBER, DATE_VALUE FROM DATE_DIM WHERE LAST_DAY_IN_MONTH = 1 AND YEAR_VALUE >= 2000 AND YEAR_VALUE <= 2199) AS LASTDAY
		ON SUBCOV_DT.YEAR_VALUE = LASTDAY.YEAR_VALUE AND SUBCOV_DT.MONTH_NUMBER = LASTDAY.MONTH_NUMBER  
;

SELECT DISTINCT
	 FINAL.BILLENT_KEY
	,FINAL.PROD_KEY
	,FINAL.SUB_KEY
	,FINAL.LOB_KEY
	,FINAL.CLASS_KEY
	,DATE_DIM.DATE_VALUE AS PaidBasisReportDt
	,FINAL.PLAN_KEY
	,FINAL.BILLENT_ID
	,FINAL.GRP_SUBGRP_KEY
	,0 AS [PaidBasisSUBSB_SUB_PREM_AMT]
	,0 AS [PaidBasisSUBSB_DPNDT_PREM_AMT]
	,0 AS [PaidBasisSUB_CNT]
	,0 AS [PaidBasisDPNDT_CNT]

	,0 AS [PaidBasisDiscretionarySUB_CNT]
	,0 AS [PaidBasisDiscretionaryDPNDT_CNT]
	,0 AS [PaidBasisDiscretionarySUBSB_SUB_PREM_AMT]
	,0 AS [PaidBasisDiscretionarySUBSB_DPNDT_PREM_AMT]

	-- 5/20/2020 New Columns added for Hyde Amendment
	,0 AS [PaidBasisHydeSUBSB_SUB_PREM_AMT]
	,0 AS [PaidBasisHydeSUBSB_DPNDT_PREM_AMT]

	,0 as L1Fees
	,0 as HSAFees
	,0 as HSADiscretionaryFees
	,0 as FeesAndDiscounts
	,0 as PreviousBalanceForward
	,0 as CurrentCashAdjustments
	,0 as CurrentCashReceipts
	,0 as CurrentEndingBalance
	,0 as CurrentBillings

	,0 AS  HSA_SUBSB_SUB_CNT
	,0 AS  HSA_SUBSB_DPNDT_CNT
	,0 AS  HSA_SUBSB_SUB_PREM_AMT
	,0 AS  HSA_SUBSB_DPNDT_PREM_AMT

	,0 as SubscriberCommission
	,0 as CurrentCommission
	,0 as DiscretionaryCommission

INTO #Seed2_PaidBasisBILLING_FACT

FROM 
	(	 
		SELECT DISTINCT
			BILLENT_KEY   
			,PROD_KEY      
			,SUB_KEY       
			,LOB_KEY       
			,CLASS_KEY     
			,PLAN_KEY      
			,BILLENT_ID    
			,GRP_SUBGRP_KEY
			,MIN(PaidBasisReportDt) AS PaidBasisReportDt
		FROM
			#Seed1_PaidBasisBILLING_FACT
		GROUP BY
			BILLENT_KEY   
			,PROD_KEY      
			,SUB_KEY       
			,LOB_KEY       
			,CLASS_KEY     
			,PLAN_KEY      
			,BILLENT_ID    
			,GRP_SUBGRP_KEY
	) FINAL
	CROSS JOIN DATE_DIM AS DATE_DIM
WHERE  
   DATE_DIM.DT_KEY > 19991231 AND 
   DATE_DIM.DT_KEY < 21991101 AND 
   DATE_DIM.DATE_VALUE >= FINAL.PaidBasisReportDt AND
   DATE_DIM.DATE_VALUE <= DATEADD(MM,3,GETDATE()) AND
   --DATE_DIM.DAY_OF_MONTH = '1' AND
   DATE_DIM.LAST_DAY_IN_MONTH = '1' AND 
   DATE_DIM.YEAR_VALUE >= 2000;

-- Inserting Final Shell Records
INSERT INTO dbo.PaidBasisBILLING_FACT
SELECT * FROM #Seed1_PaidBasisBILLING_FACT; 
INSERT INTO dbo.PaidBasisBILLING_FACT
SELECT S2.* 
FROM #Seed2_PaidBasisBILLING_FACT AS S2
	Left Join #Seed1_PaidBasisBILLING_FACT AS S1
		ON 	 
			S1.BILLENT_KEY = S2.BILLENT_KEY
			AND S1.PROD_KEY = S2.PROD_KEY
			AND S1.SUB_KEY = S2.SUB_KEY
			AND S1.LOB_KEY = S2.LOB_KEY
			AND S1.CLASS_KEY = S2.CLASS_KEY
			AND S1.PaidBasisReportDt = S2.PaidBasisReportDt
			AND S1.PLAN_KEY = S2.PLAN_KEY
			AND S1.BILLENT_ID = S2.BILLENT_ID
			AND S1.GRP_SUBGRP_KEY = S2.GRP_SUBGRP_KEY
WHERE S1.PaidBasisReportDt IS NULL
; 
Print 'Main PaidBasis Insert Completed .... ' + CONVERT(char(25),GetDate(),121)

--SELECT DISTINCT *
--FROM 
--	(Select * From #Seed1_PaidBasisBILLING_FACT 
--	 Union 
--	 Select * From #Seed2_PaidBasisBILLING_FACT
--	) AS T1;

--Select * From dbo.PaidBasisBILLING_FACT Where SUB_KEY = 20048231
--Select DATEADD(MM,2,GETDATE())
--Select * From DATE_DIM

--INNER JOIN DATE_DIM SUBCOV_DT ON FINAL.SUBSB_COV_DUE_DT_KEY=SUBCOV_DT.DT_KEY AND SUBCOV_DT.YEAR_VALUE >= 2000 AND SUBCOV_DT.DT_KEY < 21991101
--FULL OUTER JOIN DATE_DIM AS DATE_DIM
--	ON 
--	   DATE_DIM.DT_KEY > 19991231 AND DATE_DIM.DT_KEY < 21991101 AND 
--	   DATE_DIM.DT_KEY >= CONVERT(INT,CONVERT(nvarchar(8), DATEADD(MM,-1,SUBCOV_DT.DATE_VALUE), 112)) AND
--	   DATE_DIM.DATE_VALUE <= DATEADD(MM,2,GETDATE()) AND
--	   DATE_DIM.LAST_DAY_IN_MONTH = '1' AND 
--	   DATE_DIM.YEAR_VALUE >= 2000
--WHERE  
--	FINAL.SUB_KEY = 20048231


/*
CROSS JOIN DATE_DIM 
WHERE  
   DATE_DIM.DT_KEY > 19991231 AND DATE_DIM.DT_KEY < 21991101 AND 
   DATE_DIM.DT_KEY >= CONVERT(INT,CONVERT(nvarchar(8), DATEADD(MM,-1,SUBCOV_DT.DATE_VALUE), 112)) AND
   DATE_DIM.DATE_VALUE <= DATEADD(MM,2,GETDATE()) AND
   DATE_DIM.LAST_DAY_IN_MONTH = '1' AND 
   DATE_DIM.YEAR_VALUE >= 2000
   AND FINAL.SUB_KEY = 20048231
*/

--Select * From dbo.PaidBasisBILLING_FACT Order By PaidBasisReportDt DESC

-- For accounting with no receipts and no billing, insert rows at invoice level
INSERT INTO PaidBasisBILLING_FACT
SELECT
R.BILLENT_KEY
,0 PROD_KEY
,R.SUB_KEY
,0 LOB_KEY
,0 CLASS_KEY 
,R.PaidBasisReportDt
,0 PLAN_KEY 
,0 BILLENT_ID
,R.GRP_SUBGRP_KEY
,0 AS [PaidBasisSUBSB_SUB_PREM_AMT]
,0 AS [PaidBasisSUBSB_DPNDT_PREM_AMT]
,0 AS [PaidBasisSUB_CNT]
,0 AS [PaidBasisDPNDT_CNT]

,0 AS [PaidBasisDiscretionarySUB_CNT]
,0 AS [PaidBasisDiscretionaryDPNDT_CNT]
,0 AS [PaidBasisDiscretionarySUBSB_SUB_PREM_AMT]
,0 AS [PaidBasisDiscretionarySUBSB_DPNDT_PREM_AMT]

-- 5/20/2020 New Columns added for Hyde Amendment
,0 AS [PaidBasisHydeSUBSB_SUB_PREM_AMT]
,0 AS [PaidBasisHydeSUBSB_DPNDT_PREM_AMT]

,0 as L1Fees
,0 as HSAFees
,0 as HSADiscretionaryFees
,0 as FeesAndDiscounts
,0 as PreviousBalanceForward
,0 as CurrentCashAdjustments
,0 as CurrentCashReceipts
,0 as CurrentEndingBalance
,0 as CurrentBillings

,0 AS  HSA_SUBSB_SUB_CNT
,0 AS  HSA_SUBSB_DPNDT_CNT
,0 AS  HSA_SUBSB_SUB_PREM_AMT
,0 AS  HSA_SUBSB_DPNDT_PREM_AMT

,0 as SubscriberCommission
,0 as CurrentCommission
,0 as DiscretionaryCommission
FROM
 (
			SELECT DISTINCT AF.BILLENT_KEY
			   ,ISNULL(SD.MEM_KEY,0) AS SUB_KEY
			   ,DATE_DIM.DATE_VALUE as PaidBasisReportDt
			   ,ISNULL(BK.GRP_SUBGRP_KEY,0) AS GRP_SUBGRP_KEY 
			FROM			  (SELECT BILLENT_KEY,MIN(CREAT_DT_KEY) CREAT_DT_KEY FROM ACCOUNTING_FACT group by BILLENT_KEY)AF 
				INNER JOIN	  DATE_DIM CREAT_DT ON CREAT_DT.DT_KEY=AF.CREAT_DT_KEY 
				INNER JOIN    BILLENT_DIM BK ON BK.BILLENT_KEY = AF.BILLENT_KEY
				LEFT JOIN    MEMBER_DIM SD ON SD.SUB_ID = BK.SUB_ID AND SD.RELAT_CD = 'M' 
				CROSS JOIN	  DATE_DIM DATE_DIM
			where DATE_DIM.LAST_DAY_IN_MONTH = '1' AND 
			   DATE_DIM.DATE_VALUE >= DATEADD(MM,-5,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,CREAT_DT.DATE_VALUE)+1,0))) AND 
			   DATE_DIM.DATE_VALUE <= DATEADD(MM,2,GETDATE()) AND
			   NOT EXISTS (select DISTINCT BILLENT_KEY from PaidBasisBILLING_FACT BF
							WHERE BF.BILLENT_KEY = AF.BILLENT_KEY AND
							BF.PaidBasisReportDt = DATE_DIM.DATE_VALUE )
				--AND SD.MEM_KEY = 20048231
 ) AS R
OPTION (FORCE ORDER)
Print 'PaidBasis Insert For Accounting With No Receipts and No Billing Completed .... ' + CONVERT(char(25),GetDate(),121)

--Select * From dbo.PaidBasisBILLING_FACT Order By PaidBasisReportDt DESC

-- For receipts with no billing, insert rows at invoice level
INSERT INTO PaidBasisBILLING_FACT
SELECT
R.BILLENT_KEY
,0 PROD_KEY
,R.SUB_KEY
,0 LOB_KEY
,0 CLASS_KEY 
,R.PaidBasisReportDt
,0 PLAN_KEY 
,0 BILLENT_ID
,R.GRP_SUBGRP_KEY
,0 AS [PaidBasisSUBSB_SUB_PREM_AMT]
,0 AS [PaidBasisSUBSB_DPNDT_PREM_AMT]
,0 AS [PaidBasisSUB_CNT]
,0 AS [PaidBasisDPNDT_CNT]

,0 AS [PaidBasisDiscretionarySUB_CNT]
,0 AS [PaidBasisDiscretionaryDPNDT_CNT]
,0 AS [PaidBasisDiscretionarySUBSB_SUB_PREM_AMT]
,0 AS [PaidBasisDiscretionarySUBSB_DPNDT_PREM_AMT]

-- 5/20/2020 New Columns added for Hyde Amendment
,0 AS [PaidBasisHydeSUBSB_SUB_PREM_AMT]
,0 AS [PaidBasisHydeSUBSB_DPNDT_PREM_AMT]

,0 as L1Fees
,0 as HSAFees
,0 as HSADiscretionaryFees
,0 as FeesAndDiscounts
,0 as PreviousBalanceForward
,0 as CurrentCashAdjustments
,0 as CurrentCashReceipts
,0 as CurrentEndingBalance
,0 as CurrentBillings

,0 AS  HSA_SUBSB_SUB_CNT
,0 AS  HSA_SUBSB_DPNDT_CNT
,0 AS  HSA_SUBSB_SUB_PREM_AMT
,0 AS  HSA_SUBSB_DPNDT_PREM_AMT

,0 as SubscriberCommission	
,0 as CurrentCommission
,0 as DiscretionaryCommission
FROM
(
		SELECT DISTINCT RF.BILLENT_KEY
		   ,ISNULL(SD.MEM_KEY,0) AS SUB_KEY
		   ,DATE_VALUE as PaidBasisReportDt
		   ,RF.GRP_SUBGRP_KEY
		FROM (SELECT BILLENT_KEY, GRP_SUBGRP_KEY, MIN(RCPT_CREAT_DT_KEY) RCPT_CREAT_DT_KEY FROM RECEIPT_FACT WHERE RCPT_CREAT_DT_KEY <> 0 GROUP BY BILLENT_KEY,GRP_SUBGRP_KEY) RF 
			 INNER JOIN BILLENT_DIM BK ON BK.BILLENT_KEY = RF.BILLENT_KEY
			 LEFT JOIN MEMBER_DIM SD ON SD.SUB_ID = BK.SUB_ID AND SD.RELAT_CD = 'M' 
		   CROSS JOIN DATE_DIM 
		where NOT EXISTS (select DISTINCT BILLENT_KEY from PaidBasisBILLING_FACT BF
			   WHERE BF.BILLENT_KEY = RF.BILLENT_KEY AND
					 BF.PaidBasisReportDt = DATE_VALUE
					 ) AND
		   DATE_DIM.LAST_DAY_IN_MONTH = '1' AND 
		   DATE_DIM.DATE_VALUE >= DATEADD(MM,-5,dateadd(dd,-1,dateadd(mm,1,cast(substring(cast(RCPT_CREAT_DT_KEY as char(8)),5,2) + '/1/' + substring(cast(RCPT_CREAT_DT_KEY as char(8)),1,4) as datetime)))) AND 
		   DATE_DIM.DATE_VALUE <= DATEADD(MM,2,GETDATE() )
		   --AND SD.MEM_KEY = 20048231
  ) AS R
OPTION (FORCE ORDER)
Print 'PaidBasis Insert For Receipts With No billing At Invoice Level Completed .... ' + CONVERT(char(25),GetDate(),121)

-- 3/11/2013 JEP // Create Indexes to help future updates
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX1_PaidBasisBILLING_FACT' AND object_id = OBJECT_ID('dbo.PaidBasisBILLING_FACT')) 
CREATE NONCLUSTERED INDEX IX1_PaidBasisBILLING_FACT ON dbo.PaidBasisBILLING_FACT (BILLENT_KEY,SUB_KEY,PROD_KEY,PLAN_KEY,CLASS_KEY,PaidBasisReportDt)
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX2_PaidBasisBILLING_FACT' AND object_id = OBJECT_ID('dbo.PaidBasisBILLING_FACT')) 
CREATE NONCLUSTERED INDEX IX2_PaidBasisBILLING_FACT ON dbo.PaidBasisBILLING_FACT (BILLENT_KEY,PROD_KEY,PLAN_KEY,PaidBasisReportDt)
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX3_PaidBasisBILLING_FACT' AND object_id = OBJECT_ID('dbo.PaidBasisBILLING_FACT')) 
CREATE NONCLUSTERED INDEX IX3_PaidBasisBILLING_FACT ON dbo.PaidBasisBILLING_FACT (BILLENT_KEY,PaidBasisReportDt)

-- There are records for some DBI coming from 'C' level that have their SUB_KEY=0 for the individuals. We lookup 
-- to the MEMBER_DIM to populate those records with thier respective SUB_KEY. This is to remove discrepency in the Individual 
-- detail (@ind level) and summary reports.

--UPDATE PaidBasisBILLING_FACT
--SET SUB_KEY=x.SUB_KEY
--FROM
--	(
--	Select DISTINCT
--		PF.BILLENT_KEY,
--		MD.MEM_KEY SUB_KEY,
--		PaidBasisReportDt
--	From 
--		PaidBasisBILLING_FACT PF,
--		BILLENT_DIM BD,
--		MEMBER_DIM MD
--	Where 
--		--BD.BILLENT_KEY=1787427
--		PF.BILLENT_KEY = BD.BILLENT_KEY
--		AND PF.BILLENT_ID = MD.SUB_ID 
--		AND MD.SUFFIX = 0
--		AND BD.BILL_LVL_CD = 'I'
--		AND PF.SUB_KEY = 0
--	) x
--WHERE
--	x.BILLENT_KEY=[PaidBasisBILLING_FACT].BILLENT_KEY 
--	AND [PaidBasisBILLING_FACT].SUB_KEY=0
--	AND [PaidBasisBILLING_FACT].PaidBasisReportDt=x.PaidBasisReportDt
--Print 'PaidBasis Update Completed - SUB_KEY .... ' + CONVERT(char(25),GetDate(),121)

UPDATE PaidBasisBILLING_FACT
SET SUB_KEY=x.SUB_KEY
FROM
	(
	Select DISTINCT
		PF.BILLENT_KEY,
		MD.MEM_KEY SUB_KEY,
		PaidBasisReportDt
	From 
		PaidBasisBILLING_FACT PF,
		BILLENT_DIM BD,
		MEMBER_DIM MD
	Where 
		--BD.BILLENT_KEY=1787427
		PF.BILLENT_KEY = BD.BILLENT_KEY
		AND PF.BILLENT_ID = MD.SUB_ID 
		AND MD.SUFFIX = 0
		AND BD.BILL_LVL_CD = 'I'
		AND PF.SUB_KEY = 0
		AND NOT EXISTS
			(
				Select 1
					--BILLENT_KEY,
					--SUB_KEY,
					--PLAN_KEY,
					--PROD_KEY,
					--CLASS_KEY,
					--GRP_SUBGRP_KEY,
					--LOB_KEY,
					--PaidBasisReportDt
				From 
					PaidBasisBILLING_FACT PFNE 
				WHERE
					PFNE.BILLENT_KEY = PF.BILLENT_KEY
					AND PFNE.SUB_KEY = MD.MEM_KEY
					AND PFNE.SUB_KEY > 0
					AND PF.SUB_KEY = 0
					AND PFNE.PLAN_KEY = PF.PLAN_KEY
					AND PFNE.PROD_KEY = PF.PROD_KEY
					AND PFNE.CLASS_KEY = PF.CLASS_KEY
					--AND PFNE.GRP_SUBGRP_KEY = PF.GRP_SUBGRP_KEY		-- 4/15 This is the issue causing dups!!
					--AND PFNE.LOB_KEY = PF.LOB_KEY
					AND PFNE.PaidBasisReportDt = PF.PaidBasisReportDt
					--AND PFNE.BILLENT_KEY = 1888746 
			)
	) x
WHERE
	x.BILLENT_KEY=[PaidBasisBILLING_FACT].BILLENT_KEY 
	AND [PaidBasisBILLING_FACT].SUB_KEY=0
	AND [PaidBasisBILLING_FACT].PaidBasisReportDt=x.PaidBasisReportDt
Print 'PaidBasis Update Completed - SUB_KEY .... ' + CONVERT(char(25),GetDate(),121)

--Select * From dbo.PaidBasisBILLING_FACT Order By PaidBasisReportDt DESC


-- Update for missing GRP_SUBGRP_KEY
UPDATE PaidBasisBILLING_FACT
SET GRP_SUBGRP_KEY = x.GRP_SUBGRP_KEY
FROM dbo.PaidBasisBILLING_FACT AS PaidBasisBILLING_FACT
		INNER JOIN dbo.PaidBasisBILLING_FACT AS x
	ON
		PaidBasisBILLING_FACT.BILLENT_KEY = x.BILLENT_KEY 
		--AND PaidBasisBILLING_FACT.SUB_KEY = x.SUB_KEY
		AND PaidBasisBILLING_FACT.PLAN_KEY = x.PLAN_KEY
		AND PaidBasisBILLING_FACT.PROD_KEY = x.PROD_KEY		
		AND PaidBasisBILLING_FACT.PaidBasisReportDt = x.PaidBasisReportDt
		AND PaidBasisBILLING_FACT.GRP_SUBGRP_KEY = 0
		AND x.GRP_SUBGRP_KEY > 0
		AND PaidBasisBILLING_FACT.PLAN_KEY > 0
		AND PaidBasisBILLING_FACT.PROD_KEY > 0
Print 'PaidBasis Update Completed - GRP_SUBGRP_KEY .... ' + CONVERT(char(25),GetDate(),121)


PRINT '------------------------------------------------------------------------'
PRINT 'Finished Creation of Matrix records for Paid Basis'
PRINT getdate()
PRINT '------------------------------------------------------------------------'


-- Create Temp Table to be used for CASE 1 Loading of the Billing Premium amounts for HSA and Non-HSA
SELECT 
	SUM(CASE WHEN BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' THEN SUBSB_SUB_PREM_AMT ELSE 0 END)  AS SUBSB_SUB_PREM_AMT,
	SUM(CASE WHEN BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' THEN SUBSB_DPNDT_PREM_AMT ELSE 0 END) AS SUBSB_DPNDT_PREM_AMT,
	SUM(CASE WHEN BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' THEN SUB_CNT ELSE 0 END)		AS SUBSB_SUB_CNT,
	SUM(CASE WHEN BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' THEN DPNDT_CNT ELSE 0 END)	AS SUBSB_DPNDT_CNT,
	SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HSA%' OR BILL_COMPNT_CD LIKE 'LEP%') THEN SUBSB_SUB_PREM_AMT ELSE 0 END)   AS HSA_BLSB_PREM_SB,
	SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HSA%' OR BILL_COMPNT_CD LIKE 'LEP%') THEN SUBSB_DPNDT_PREM_AMT ELSE 0 END)  AS HSA_BLSB_PREM_DEP,
	SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HSA%' OR BILL_COMPNT_CD LIKE 'LEP%') THEN SUB_CNT ELSE 0 END)  AS HSA_SUB_CNT,
	SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HSA%' OR BILL_COMPNT_CD LIKE 'LEP%') THEN DPNDT_CNT ELSE 0 END) AS HSA_DPNDT_CNT,
	--DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
	--			CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' 
	--			+ BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
	--	) AS PaidBasisReportDt,
	CASE
		WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		THEN DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		THEN DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		THEN DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        -------------
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,4,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,4,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,5,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,5,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,6,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,6,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,7,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,7,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,8,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,8,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,9,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,9,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,10,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,10,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,11,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,11,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,12,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,12,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,13,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,13,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	 END AS PaidBasisReportDt,
	BF.BILLENT_KEY,
	PD.PROD_KEY,
	PLD.PLAN_KEY,
	CLS.CLASS_KEY,
	MD.MEM_KEY AS SUB_KEY
INTO
	#CASE1HSA
FROM 
	BILLING_FACT BF INNER JOIN
	DATE_DIM SUBSB_COV_DUE_DT ON BF.SUBSB_COV_DUE_DT_KEY = SUBSB_COV_DUE_DT.DT_KEY 
		AND SUBSB_COV_DUE_DT.DT_KEY > 17530131 AND SUBSB_COV_DUE_DT.DT_KEY < 21991201 INNER JOIN 
	DATE_DIM BLSB_INV_DT ON BF.INV_DT_KEY	= BLSB_INV_DT.DT_KEY 
		AND BLSB_INV_DT.DT_KEY > 17530131 AND BLSB_INV_DT.DT_KEY < 21991201 INNER JOIN
	MEMBER_DIM  MD  ON BF.SUB_KEY   = MD.MEM_KEY AND MD.RELAT_CD = 'M' INNER JOIN
	PRODUCT_DIM PD ON PD.PROD_KEY = BF.PROD_KEY 					INNER JOIN
	CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY                                INNER JOIN
	PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
	BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 				INNER JOIN
	BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY
WHERE 
	/* To get details for Subscriber billing hit the 'S' level grain in BILLING_FACT */
	BF.DETAIL_LVL_CD = 'S'
	AND BD.BILL_LVL_CD IN ('S','T','I','B')		-- 12/3/2013 JEP: Added BILL_LVL_CD 'B' for 'Billing Group'
	AND BILL_COMPNT_CD NOT LIKE 'A%'
	--AND BF.SUB_KEY = 20048231
	--AND SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
	--													CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' 
	--													+ BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
	--										   )-- BLSB_INVOICE_DTM
	AND 
	  (
		SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
		OR 
		SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
		OR
		SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        -----------
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,4,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,5,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,6,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,7,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,8,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,9,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,10,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,11,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,12,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
        OR
        SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,13,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
	  )
GROUP BY
	--DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
	--						CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' 
	--						+ BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
	--  )
	CASE
		WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		THEN DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		THEN DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
		THEN DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        --------------------
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,4,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,4,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,5,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,5,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,6,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,6,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,7,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,7,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,8,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,8,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,9,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,9,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,10,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,10,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,11,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,11,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,12,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,12,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,13,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
        THEN DATEADD(DD,-1,DATEADD(MM,13,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	 END
	,BF.BILLENT_KEY
	,CLS.CLASS_KEY
	,PLD.PLAN_KEY
	,PD.PROD_KEY
	,MD.MEM_KEY

CREATE INDEX IX1_CASE1HSA ON #CASE1HSA (BILLENT_KEY,SUB_KEY,PROD_KEY,PLAN_KEY,CLASS_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create Temp Table to be used for CASE 1 Loading of the Billing Premium amounts for HSA and Non-HSA .... ' + CONVERT(char(25),GetDate(),121)

--Select * From dbo.PaidBasisBILLING_FACT Order By PaidBasisReportDt DESC


--CASE 1 Loading of the Billing Premium amounts for HSA and Non-HSA
UPDATE [PaidBasisBILLING_FACT]
SET PaidBasisSUBSB_SUB_PREM_AMT   = X.SUBSB_SUB_PREM_AMT
   ,PaidBasisSUBSB_DPNDT_PREM_AMT = X.SUBSB_DPNDT_PREM_AMT
   ,PaidBasisSUBSB_SUB_CNT        = X.SUBSB_SUB_CNT
   ,PaidBasisSUBSB_DPNDT_CNT      = X.SUBSB_DPNDT_CNT
   ,HSA_SUBSB_SUB_CNT			  = X.HSA_SUB_CNT
   ,HSA_SUBSB_DPNDT_CNT           = X.HSA_DPNDT_CNT
   ,HSA_SUBSB_SUB_PREM_AMT        = X.HSA_BLSB_PREM_SB
   ,HSA_SUBSB_DPNDT_PREM_AMT      = X.HSA_BLSB_PREM_DEP
FROM 
	#CASE1HSA AS X
WHERE 
	X.SUB_KEY = [PaidBasisBILLING_FACT].SUB_KEY
	AND X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
	AND X.PROD_KEY = [PaidBasisBILLING_FACT].PROD_KEY
	AND X.PLAN_KEY = [PaidBasisBILLING_FACT].PLAN_KEY
	AND X.CLASS_KEY = [PaidBasisBILLING_FACT].CLASS_KEY
	AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
Print 'PaidBasis Update Completed - CASE 1 Loading of the Billing Premium amounts for HSA and Non-HSA .... ' + CONVERT(char(25),GetDate(),121)

--Select * From dbo.PaidBasisBILLING_FACT Order By PaidBasisReportDt DESC

-- Create Temp Table to be used for CASE 2 Loading of the Billing Premium Amount for HSA and Non-HSA
SELECT 
	SUM(CASE WHEN BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' THEN SUBSB_SUB_PREM_AMT ELSE 0 END)  AS SUBSB_SUB_PREM_AMT,
	SUM(CASE WHEN BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' THEN SUBSB_DPNDT_PREM_AMT ELSE 0 END) AS SUBSB_DPNDT_PREM_AMT,

	-- 5/20/2020 Potentially need to change so not counting Hyde prem related sub/dep counts
	SUM(CASE WHEN BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' THEN SUB_CNT ELSE 0 END)		AS SUBSB_SUB_CNT,
	SUM(CASE WHEN BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' THEN DPNDT_CNT ELSE 0 END)	AS SUBSB_DPNDT_CNT,

	-- 5/20/2020 Potentially Add ??
	--SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HYDE%') THEN SUBSB_SUB_PREM_AMT ELSE 0 END)   AS HYDE_BLSB_PREM_SB,
	--SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HYDE%') THEN SUBSB_DPNDT_PREM_AMT ELSE 0 END)  AS HYDE_BLSB_PREM_DEP,

	SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HSA%' OR BILL_COMPNT_CD LIKE 'LEP%') THEN SUBSB_SUB_PREM_AMT ELSE 0 END)   AS HSA_BLSB_PREM_SB,
	SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HSA%' OR BILL_COMPNT_CD LIKE 'LEP%') THEN SUBSB_DPNDT_PREM_AMT ELSE 0 END)  AS HSA_BLSB_PREM_DEP,
	SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HSA%' OR BILL_COMPNT_CD LIKE 'LEP%') THEN SUB_CNT ELSE 0 END)  AS HSA_SUB_CNT,
	SUM(CASE WHEN (BILL_COMPNT_CD LIKE 'HSA%' OR BILL_COMPNT_CD LIKE 'LEP%') THEN DPNDT_CNT ELSE 0 END) AS HSA_DPNDT_CNT,
	DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
								   CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' 
								   + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
				  )            AS PaidBasisReportDt,
	BF.BILLENT_KEY,
	PD.PROD_KEY,
	PLD.PLAN_KEY,
	CLS.CLASS_KEY,
	MD.MEM_KEY AS SUB_KEY
INTO
	#CASE2HSA
FROM 
	BILLING_FACT BF INNER JOIN
	DATE_DIM SUBSB_COV_DUE_DT ON BF.SUBSB_COV_DUE_DT_KEY = SUBSB_COV_DUE_DT.DT_KEY 
	AND SUBSB_COV_DUE_DT.DT_KEY > 17530131 AND SUBSB_COV_DUE_DT.DT_KEY < 21991201 INNER JOIN 
	DATE_DIM BLSB_INV_DT ON BF.INV_DT_KEY	= BLSB_INV_DT.DT_KEY 
	AND BLSB_INV_DT.DT_KEY > 17530131 AND BLSB_INV_DT.DT_KEY < 21991201 INNER JOIN
	MEMBER_DIM  MD  ON BF.SUB_KEY = MD.MEM_KEY AND MD.RELAT_CD = 'M' INNER JOIN
	PRODUCT_DIM PD  ON PD.PROD_KEY = BF.PROD_KEY   INNER JOIN
	PLAN_DIM    PLD ON BF.PLAN_KEY = PLD.PLAN_KEY 	INNER JOIN
	CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY INNER JOIN
	BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY INNER JOIN
	BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY
WHERE 
	BF.DETAIL_LVL_CD = 'S'
	AND BD.BILL_LVL_CD IN ('S','T','I','B')		-- 12/3/2013 JEP: Added BILL_LVL_CD 'B' for 'Billing Group'
	AND BILL_COMPNT_CD NOT LIKE 'A%'
	AND DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
		  CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
		  ) =
	DATEADD(DD,-1,DATEADD(MM,1, -- END OF DUE DATE MONTH
	   CAST((SUBSB_COV_DUE_DT.MONTH_NUMBER + '/01/' + SUBSB_COV_DUE_DT.YEAR_VALUE) AS DATETIME ))
		  )
GROUP BY
	DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
					   CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' 
					   + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
	  ),
	BF.BILLENT_KEY,CLS.CLASS_KEY,PLD.PLAN_KEY,PD.PROD_KEY,MD.MEM_KEY

CREATE INDEX IX1_CASE2HSA ON #CASE2HSA (BILLENT_KEY,SUB_KEY,PROD_KEY,PLAN_KEY,CLASS_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create Temp Table to be used for CASE 2 Loading of the Billing Premium Amount for HSA and Non-HSA .... ' + CONVERT(char(25),GetDate(),121)

-- CASE 2 Loading of the Billing Premium Amount for HSA and Non-HSA
UPDATE PaidBasisBILLING_FACT
SET PaidBasisSUBSB_SUB_PREM_AMT   = PaidBasisSUBSB_SUB_PREM_AMT + X.SUBSB_SUB_PREM_AMT
   ,PaidBasisSUBSB_DPNDT_PREM_AMT = PaidBasisSUBSB_DPNDT_PREM_AMT + X.SUBSB_DPNDT_PREM_AMT
   ,PaidBasisSUBSB_SUB_CNT   = PaidBasisSUBSB_SUB_CNT + X.SUBSB_SUB_CNT
   ,PaidBasisSUBSB_DPNDT_CNT = PaidBasisSUBSB_DPNDT_CNT + X.SUBSB_DPNDT_CNT
   ,HSA_SUBSB_SUB_CNT         = HSA_SUBSB_SUB_CNT +X.HSA_SUB_CNT
   ,HSA_SUBSB_DPNDT_CNT       = HSA_SUBSB_DPNDT_CNT + X.HSA_DPNDT_CNT
   ,HSA_SUBSB_SUB_PREM_AMT    = HSA_SUBSB_SUB_PREM_AMT +X.HSA_BLSB_PREM_SB
   ,HSA_SUBSB_DPNDT_PREM_AMT  = HSA_SUBSB_DPNDT_PREM_AMT + X.HSA_BLSB_PREM_DEP
FROM 
	PaidBasisBILLING_FACT AS PaidBasisBILLING_FACT
	Inner Join #CASE2HSA AS X 
		ON 	X.SUB_KEY = [PaidBasisBILLING_FACT].SUB_KEY
			AND X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
			AND X.PROD_KEY = [PaidBasisBILLING_FACT].PROD_KEY
			AND X.PLAN_KEY = [PaidBasisBILLING_FACT].PLAN_KEY
			AND X.CLASS_KEY = [PaidBasisBILLING_FACT].CLASS_KEY
			AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
	Left Join #CASE1HSA AS X1 
		ON 	X1.SUB_KEY = [PaidBasisBILLING_FACT].SUB_KEY
			AND X1.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
			AND X1.PROD_KEY = [PaidBasisBILLING_FACT].PROD_KEY
			AND X1.PLAN_KEY = [PaidBasisBILLING_FACT].PLAN_KEY
			AND X1.CLASS_KEY = [PaidBasisBILLING_FACT].CLASS_KEY
			AND X1.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
WHERE 
	X1.SUB_KEY IS NULL
Drop Table #CASE1HSA
Drop Table #CASE2HSA
Print 'PaidBasis Update Completed - CASE 2 Loading of the Billing Premium Amount for HSA and Non-HSA .... ' + CONVERT(char(25),GetDate(),121)


--====================================

-- Create Temp Table for CASE 1 Loading of the Discretionary Non-HSA premium and retrospective (self billed) group premium
SELECT 
	SUM(SUB_PREM_AMT) AS SUB_PREM_AMT,
	SUM(DPNDT_PREM_AMT) AS DPNDT_PREM_AMT,
	
	-- 5/20/2020 Possible correction for not including Hyde counts
	--SUM(CASE When BILL_COMPNT_CD = 'HYDE' THEN 0 Else SUB_CNT End) AS SUB_CNT,
	
	SUM(SUB_CNT) AS SUB_CNT,
	SUM(DPNDT_CNT) AS DPNDT_CNT,
	DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
		 CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
		) AS PaidBasisReportDt,
	BF.BILLENT_KEY,
	PD.PROD_KEY,
	PLD.PLAN_KEY
INTO
	#CASE1NONHSA
FROM 
	 BILLING_FACT BF INNER JOIN
	 DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
		AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
	 DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
		AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
	 PRODUCT_DIM PD ON PD.PROD_KEY = BF.PROD_KEY 					INNER JOIN
	 PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
	 CLASS_DIM   CLS ON BF.CLASS_KEY  = CLS.CLASS_KEY 				INNER JOIN
	 BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 			INNER JOIN
	 BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY					LEFT JOIN
	 (Select DISTINCT BLEI_CK From FACETS.dbo.CMC_BLDF_BL_DEFINE Where BLDF_BL_TYPE = 'S') SELF_BILL  ON BD.BILLENT_SRCKEY=SELF_BILL.BLEI_CK
WHERE 
	BF.DETAIL_LVL_CD = 'C'
	AND BD.BILL_LVL_CD IN ('S','T','I','B')		-- 12/3/2013 JEP: Added BILL_LVL_CD 'B' for 'Billing Group'
	AND BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' 
	AND BILL_COMPNT_CD NOT LIKE 'A%'
	AND BLBL_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
	   CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
	) --BLCT_INVOICE_DTM
	AND (BLD.BILL_CONTR_SRC_CD = 'D' OR SELF_BILL.BLEI_CK IS NOT NULL)
GROUP BY 
	DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
		  CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
		) ,
	BF.BILLENT_KEY,
	PD.PROD_KEY,
	PLD.PLAN_KEY

CREATE INDEX IX1_CASE1NONHSA ON #CASE1NONHSA (BILLENT_KEY,PROD_KEY,PLAN_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create Temp Table to be used for CASE 1 Loading of the Discretionary Non-HSA premium and retrospective (self billed) group premium .... ' + CONVERT(char(25),GetDate(),121)


--CASE 1 Loading of the Discretionary Non-HSA premium and retrospective (self billed) group premium
UPDATE [PaidBasisBILLING_FACT] -- F
SET PaidBasisDiscretionarySUB_PREM_AMT   = X.SUB_PREM_AMT
   ,PaidBasisDiscretionaryDPNDT_PREM_AMT = X.DPNDT_PREM_AMT
   ,PaidBasisDiscretionarySUB_CNT        = X.SUB_CNT
   ,PaidBasisDiscretionaryDPNDT_CNT      = X.DPNDT_CNT
FROM 
	#CASE1NONHSA AS X
--(SELECT 
-- SUM(SUB_PREM_AMT) AS SUB_PREM_AMT,
-- SUM(DPNDT_PREM_AMT) AS DPNDT_PREM_AMT,
-- SUM(SUB_CNT) AS SUB_CNT,
-- SUM(DPNDT_CNT) AS DPNDT_CNT,
-- DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
--         CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--        ) AS PaidBasisReportDt,
-- BF.BILLENT_KEY,
-- PD.PROD_KEY,
-- PLD.PLAN_KEY
-- FROM 
-- BILLING_FACT BF INNER JOIN
-- DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
--	AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
-- DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
--	AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
-- PRODUCT_DIM PD ON PD.PROD_KEY = BF.PROD_KEY 					INNER JOIN
-- PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
-- CLASS_DIM   CLS ON BF.CLASS_KEY  = CLS.CLASS_KEY 				INNER JOIN
-- BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 			INNER JOIN
-- BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY					LEFT JOIN
-- (select DISTINCT BLEI_CK from FACETS.dbo.CMC_BLDF_BL_DEFINE WHERE BLDF_BL_TYPE = 'S') SELF_BILL  ON BD.BILLENT_SRCKEY=SELF_BILL.BLEI_CK
-- WHERE BF.DETAIL_LVL_CD = 'C'
--       AND BD.BILL_LVL_CD IN ('S','T','I','B')
--       AND BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' 
--       AND BILL_COMPNT_CD NOT LIKE 'A%'
--       AND BLBL_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
--           CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--        ) --BLCT_INVOICE_DTM
--       AND (BLD.BILL_CONTR_SRC_CD = 'D' OR SELF_BILL.BLEI_CK IS NOT NULL)
-- GROUP BY DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
--          CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--        ) ,
-- BF.BILLENT_KEY,
-- PD.PROD_KEY,
-- PLD.PLAN_KEY
--) X 
WHERE X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
  AND X.PROD_KEY = [PaidBasisBILLING_FACT].PROD_KEY
  AND X.PLAN_KEY = [PaidBasisBILLING_FACT].PLAN_KEY
  AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
Drop Table #CASE1NONHSA
Print 'PaidBasis Update Completed - CASE 1 Loading of the Discretionary Non-HSA premium and retrospective (self billed) group premium .... ' + CONVERT(char(25),GetDate(),121)


-- Create Temp Table For CASE 2 Loading of the Discretionary Non-HSA premium and retrospective (self billed) group premium
SELECT 
	SUM(SUB_PREM_AMT) AS SUB_PREM_AMT,
	SUM(DPNDT_PREM_AMT) AS DPNDT_PREM_AMT,
	SUM(SUB_CNT) AS SUB_CNT,
	SUM(DPNDT_CNT) AS DPNDT_CNT,
	DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
	   CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
		) AS PaidBasisReportDt,
	BF.BILLENT_KEY,
	PD.PROD_KEY,
	PLD.PLAN_KEY
INTO
	#CASE2NONHSA
FROM 
	BILLING_FACT BF INNER JOIN
	DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
	AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
	DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
	AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
	PRODUCT_DIM PD ON PD.PROD_KEY = BF.PROD_KEY 					INNER JOIN
	PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
	CLASS_DIM   CLS ON BF.CLASS_KEY  = CLS.CLASS_KEY 				INNER JOIN
	BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 			INNER JOIN
	BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY					LEFT JOIN
	(Select DISTINCT BLEI_CK From FACETS.dbo.CMC_BLDF_BL_DEFINE Where BLDF_BL_TYPE = 'S') SELF_BILL  ON BD.BILLENT_SRCKEY=SELF_BILL.BLEI_CK
WHERE 
	BF.DETAIL_LVL_CD = 'C'
	AND BD.BILL_LVL_CD IN ('S','T','I','B')		-- 12/3/2013 JEP: Added BILL_LVL_CD 'B' for 'Billing Group'
	AND (BLD.BILL_CONTR_SRC_CD = 'D' OR SELF_BILL.BLEI_CK IS NOT NULL)
	AND BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' 
	AND BILL_COMPNT_CD NOT LIKE 'A%'
	AND DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
		 CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
			  ) =
	   DATEADD(DD,-1,DATEADD(MM,1, -- END OF DUE DATE MONTH
						CAST((BLBL_DUE_DT.MONTH_NUMBER + '/01/' + BLBL_DUE_DT.YEAR_VALUE) AS DATETIME ))
			  )
GROUP BY 
	DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
			CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
				 ) ,
	BF.BILLENT_KEY,
	PD.PROD_KEY,
	PLD.PLAN_KEY

CREATE INDEX IX1_CASE2NONHSA ON #CASE2NONHSA (BILLENT_KEY,PROD_KEY,PLAN_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create Temp Table to be used for CASE 2 Loading of the Discretionary Non-HSA premium and retrospective (self billed) group premium .... ' + CONVERT(char(25),GetDate(),121)


-- CASE 2 Loading of the Discretionary Non-HSA premium and retrospective (self billed) group premium
UPDATE [PaidBasisBILLING_FACT]
SET PaidBasisDiscretionarySUB_PREM_AMT   = PaidBasisDiscretionarySUB_PREM_AMT + X.SUB_PREM_AMT
   ,PaidBasisDiscretionaryDPNDT_PREM_AMT = PaidBasisDiscretionaryDPNDT_PREM_AMT + X.DPNDT_PREM_AMT
   ,PaidBasisDiscretionarySUB_CNT        = PaidBasisDiscretionarySUB_CNT + X.SUB_CNT
   ,PaidBasisDiscretionaryDPNDT_CNT      = PaidBasisDiscretionaryDPNDT_CNT + X.DPNDT_CNT
FROM 
	#CASE2NONHSA AS X
--(SELECT 
-- SUM(SUB_PREM_AMT) AS SUB_PREM_AMT,
-- SUM(DPNDT_PREM_AMT) AS DPNDT_PREM_AMT,
-- SUM(SUB_CNT) AS SUB_CNT,
-- SUM(DPNDT_CNT) AS DPNDT_CNT,
-- DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
--       CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--        ) AS PaidBasisReportDt,
-- BF.BILLENT_KEY,
-- PD.PROD_KEY,
-- PLD.PLAN_KEY
-- FROM 
-- BILLING_FACT BF INNER JOIN
-- DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
--	AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
-- DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
--	AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
-- PRODUCT_DIM PD ON PD.PROD_KEY = BF.PROD_KEY 					INNER JOIN
-- PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
-- CLASS_DIM   CLS ON BF.CLASS_KEY  = CLS.CLASS_KEY 				INNER JOIN
-- BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 			INNER JOIN
-- BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY					LEFT JOIN
-- (select DISTINCT BLEI_CK from FACETS.dbo.CMC_BLDF_BL_DEFINE WHERE BLDF_BL_TYPE = 'S') SELF_BILL  ON BD.BILLENT_SRCKEY=SELF_BILL.BLEI_CK
--WHERE BF.DETAIL_LVL_CD = 'C'
--       AND BD.BILL_LVL_CD IN ('S','T','I','B')
--       AND (BLD.BILL_CONTR_SRC_CD = 'D' OR SELF_BILL.BLEI_CK IS NOT NULL)
--       AND BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' 
--       AND BILL_COMPNT_CD NOT LIKE 'A%'
--       AND DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
--             CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--	              ) =
--           DATEADD(DD,-1,DATEADD(MM,1, -- END OF DUE DATE MONTH
--	                        CAST((BLBL_DUE_DT.MONTH_NUMBER + '/01/' + BLBL_DUE_DT.YEAR_VALUE) AS DATETIME ))
--	              )
-- GROUP BY DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
--			CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--				 ) ,
-- BF.BILLENT_KEY,
-- PD.PROD_KEY,
-- PLD.PLAN_KEY
--) X 
WHERE X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
  AND X.PROD_KEY = [PaidBasisBILLING_FACT].PROD_KEY
  AND X.PLAN_KEY = [PaidBasisBILLING_FACT].PLAN_KEY
  AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
-- END OF CASE 2
Drop Table #CASE2NONHSA
Print 'PaidBasis Update Completed - CASE 2 Loading of the Discretionary Non-HSA premium and retrospective (self billed) group premium .... ' + CONVERT(char(25),GetDate(),121)

----CASE 1 Derive the HSA Discretionary Fees
--UPDATE [PaidBasisBILLING_FACT]
--SET HSADiscretionaryFees = SUB_PREM_AMT + DPNDT_PREM_AMT
--FROM 
--	(
--	SELECT 
--		SUM(SUB_PREM_AMT)  AS SUB_PREM_AMT,
--		SUM(DPNDT_PREM_AMT) AS DPNDT_PREM_AMT,
--		DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
--					CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--			) AS PaidBasisReportDt,
--		BF.BILLENT_KEY
--	FROM 
--		BILLING_FACT BF INNER JOIN
--		DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
--		AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
--		DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
--		AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
--		PRODUCT_DIM PD ON PD.PROD_KEY = BF.PROD_KEY 					INNER JOIN
--		PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
--		CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY INNER JOIN
--		BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 				INNER JOIN
--		BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY
--	WHERE
--		BF.DETAIL_LVL_CD = 'C'
--		AND BD.BILL_LVL_CD IN ('S','T','I','B')
--		AND substring(BILL_COMPNT_CD,1,3)IN ('HSA','LEP')
--		AND BLBL_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
--		 CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--		)-- BLCT_INVOICE_DTM
--		AND BILL_CONTR_SRC_CD = 'D'
--	GROUP BY 
--		DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
--			 CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--			) ,
--		BF.BILLENT_KEY
--	) X 
--WHERE X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
--  AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
--Print 'PaidBasis Update Completed - CASE 1 Derive the HSA Discretionary Fees .... ' + CONVERT(char(25),GetDate(),121)

---- CASE 2 Derive the HSADiscretionary Fees
---- Exe time 3 Sec
--UPDATE [PaidBasisBILLING_FACT]
--SET HSADiscretionaryFees = HSADiscretionaryFees + SUB_PREM_AMT + DPNDT_PREM_AMT
--FROM 
--	(
--	SELECT 
--		SUM(SUB_PREM_AMT)  AS SUB_PREM_AMT,
--		SUM(DPNDT_PREM_AMT) AS DPNDT_PREM_AMT,
--		DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
--					CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--			) AS PaidBasisReportDt,
--		BF.BILLENT_KEY
--	FROM 
--		BILLING_FACT BF INNER JOIN
--		DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
--		AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
--		DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
--		AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
--		PRODUCT_DIM PD ON PD.PROD_KEY = BF.PROD_KEY 					INNER JOIN
--		PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
--		CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY INNER JOIN
--		BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 				INNER JOIN
--		BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY
--	WHERE 
--		BF.DETAIL_LVL_CD = 'C'
--		AND BD.BILL_LVL_CD IN ('S','T','I','B')
--		AND BILL_CONTR_SRC_CD = 'D'
--		AND substring(BILL_COMPNT_CD,1,3)IN ('HSA','LEP')
--		AND DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
--						CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--				  ) =
--		   DATEADD(DD,-1,DATEADD(MM,1, -- END OF DUE DATE MONTH
--						CAST((BLBL_DUE_DT.MONTH_NUMBER + '/01/' + BLBL_DUE_DT.YEAR_VALUE) AS DATETIME ))
--				  )
--	GROUP BY 
--		DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
--				CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
--			) ,
--		BF.BILLENT_KEY
--	) X 
--WHERE X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
--  AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
---- END OF CASE 2
--Print 'PaidBasis Update Completed - CASE 2 Derive the HSA Discretionary Fees .... ' + CONVERT(char(25),GetDate(),121)

PRINT '------------------------------------------------------------------------'
PRINT 'Finished Premium Loading'
PRINT getdate()
PRINT '------------------------------------------------------------------------'

/*
Additional populations:

-- LOB_KEY BASED ON PROD_KEY
-- Exe time 7 Sec
UPDATE PaidBasisBILLING_FACT
SET LOB_KEY =
isnull((select LOB_KEY
  FROM LINEOFBUS_DIM LD
  WHERE LD.LOB_ID IN (SELECT LOBD_ID FROM FACETS.dbo.CMC_PDPD_PRODUCT WHERE PDPD_TERM_DT > GETDATE() AND 
                       PDPD_ID = ( SELECT PROD_ID AS PDPD_ID FROM PRODUCT_DIM PD
                                   WHERE PD.PROD_KEY = PaidBasisBILLING_FACT.PROD_KEY 
                                 ) 
                    ) 
  ),0)
*/



-- Create Temp table by Billing Entity and PaidBasis Report Date for smaller Updates
-- =================================================================================
-- 3/20/2013 JEP

CREATE TABLE #BE_PaidBasisBILLING_FACT
(
	[BILLENT_KEY] [int] NOT NULL,
	[PaidBasisReportDt] [datetime] NOT NULL,
	[L1Fees] [money] NULL,
	[FeesAndDiscounts] [money] NULL,
	[HSAFees] [money] NULL,
	[HSADiscretionaryFees] [money] NULL,
	[PreviousBalanceForward] [money] NULL,
	[CurrentCashAdjustments] [money] NULL,
	[CurrentCashReceipts] [money] NULL,
	[CurrentEndingBalance] [money] NULL,
	[CurrentBillings] [money] NULL
)

INSERT INTO #BE_PaidBasisBILLING_FACT
(
	[BILLENT_KEY]
	,[PaidBasisReportDt]
	,[L1Fees]
	,[FeesAndDiscounts]
	,[HSAFees]
	,[HSADiscretionaryFees]
	,[PreviousBalanceForward]
	,[CurrentCashAdjustments]
	,[CurrentCashReceipts]
	,[CurrentEndingBalance]
	,[CurrentBillings]
)
SELECT
	BILLENT_KEY
	,PaidBasisReportDt
	,SUM(L1Fees) AS L1Fees
	,SUM(FeesAndDiscounts) AS FeesAndDiscounts
	,SUM(HSAFees) AS HSAFees
	,SUM(HSADiscretionaryFees) AS HSADiscretionaryFees
	,SUM(PreviousBalanceForward) AS PreviousBalanceForward
	,SUM(CurrentCashAdjustments) AS CurrentCashAdjustments
	,SUM(CurrentCashReceipts) AS CurrentCashReceipts
	,SUM(CurrentEndingBalance) AS CurrentEndingBalance
	,SUM(CurrentBillings) AS CurrentBillings
FROM
	dbo.PaidBasisBILLING_FACT
GROUP BY
	BILLENT_KEY
	,PaidBasisReportDt

CREATE INDEX IX1_BE_PaidBasisBILLING_FACT ON #BE_PaidBasisBILLING_FACT (BILLENT_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create Temp Table #BE_PaidBasisBILLING_FACT for smaller updates and performance .... ' + CONVERT(char(25),GetDate(),121)


--CASE 1 Derive the HSA Discretionary Fees
UPDATE #BE_PaidBasisBILLING_FACT
SET HSADiscretionaryFees = SUB_PREM_AMT + DPNDT_PREM_AMT
FROM 
	(
	SELECT 
		SUM(SUB_PREM_AMT)  AS SUB_PREM_AMT,
		SUM(DPNDT_PREM_AMT) AS DPNDT_PREM_AMT,
		DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
					CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
			) AS PaidBasisReportDt,
		BF.BILLENT_KEY
	FROM 
		BILLING_FACT BF INNER JOIN
		DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
		AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
		DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
		AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
		PRODUCT_DIM PD ON PD.PROD_KEY = BF.PROD_KEY 					INNER JOIN
		PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
		CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY INNER JOIN
		BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 				INNER JOIN
		BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY
	WHERE
		BF.DETAIL_LVL_CD = 'C'
		AND BD.BILL_LVL_CD IN ('S','T','I','B')		-- 12/3/2013 JEP: Added BILL_LVL_CD 'B' for 'Billing Group'
		AND substring(BILL_COMPNT_CD,1,3)IN ('HSA','LEP')
		AND BLBL_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
		 CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
		)-- BLCT_INVOICE_DTM
		AND BILL_CONTR_SRC_CD = 'D'
	GROUP BY 
		DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
			 CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
			) ,
		BF.BILLENT_KEY
	) X 
WHERE X.BILLENT_KEY = #BE_PaidBasisBILLING_FACT.BILLENT_KEY
  AND X.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Print 'PaidBasis Update Completed - CASE 1 Derive the HSA Discretionary Fees .... ' + CONVERT(char(25),GetDate(),121)

-- CASE 2 Derive the HSADiscretionary Fees
-- Exe time 3 Sec
UPDATE #BE_PaidBasisBILLING_FACT
SET HSADiscretionaryFees = HSADiscretionaryFees + SUB_PREM_AMT + DPNDT_PREM_AMT
FROM 
	(
	SELECT 
		SUM(SUB_PREM_AMT)  AS SUB_PREM_AMT,
		SUM(DPNDT_PREM_AMT) AS DPNDT_PREM_AMT,
		DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
					CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
			) AS PaidBasisReportDt,
		BF.BILLENT_KEY
	FROM 
		BILLING_FACT BF INNER JOIN
		DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
		AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
		DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
		AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
		PRODUCT_DIM PD ON PD.PROD_KEY = BF.PROD_KEY 					INNER JOIN
		PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
		CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY INNER JOIN
		BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 				INNER JOIN
		BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY
	WHERE 
		BF.DETAIL_LVL_CD = 'C'
		AND BD.BILL_LVL_CD IN ('S','T','I','B')		-- 12/3/2013 JEP: Added BILL_LVL_CD 'B' for 'Billing Group'
		AND BILL_CONTR_SRC_CD = 'D'
		AND substring(BILL_COMPNT_CD,1,3)IN ('HSA','LEP')
		AND DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
						CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
				  ) =
		   DATEADD(DD,-1,DATEADD(MM,1, -- END OF DUE DATE MONTH
						CAST((BLBL_DUE_DT.MONTH_NUMBER + '/01/' + BLBL_DUE_DT.YEAR_VALUE) AS DATETIME ))
				  )
	GROUP BY 
		DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
				CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
			) ,
		BF.BILLENT_KEY
	) X 
WHERE X.BILLENT_KEY = #BE_PaidBasisBILLING_FACT.BILLENT_KEY
  AND X.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
-- END OF CASE 2
Print 'PaidBasis Update Completed - CASE 2 Derive the HSA Discretionary Fees .... ' + CONVERT(char(25),GetDate(),121)


-- Create temp table for CurrentBillings: Invoice level, total of [PaidBasisTOT_PREM_AMT] plus all L1 fees
Select 
	BILLENT_KEY
	,PaidBasisReportDt
	,SUM(PaidBasisDiscretionarySUB_PREM_AMT + PaidBasisDiscretionaryDPNDT_PREM_AMT) AS DiscretionaryFees
Into
	#BILLENTSUM
From 
	(
		Select Distinct BILLENT_KEY,PaidBasisReportDt,PROD_KEY,PLAN_KEY,PaidBasisDiscretionarySUB_PREM_AMT, PaidBasisDiscretionaryDPNDT_PREM_AMT 
		From PaidBasisBILLING_FACT  
	) T1
Group By BILLENT_KEY,PaidBasisReportDt

SELECT 
	BF.BILLENT_KEY
	,BF.PaidBasisReportDt
	,BS.DiscretionaryFees
	,SUM(BF.PaidBasisSUBSB_SUB_PREM_AMT + BF.PaidBasisSUBSB_DPNDT_PREM_AMT) AS CurrentBillings
INTO
	#CURRBILL
FROM 
	PaidBasisBILLING_FACT AS BF 
	  Inner Join #BILLENTSUM AS BS
		ON BF.BILLENT_KEY = BS.BILLENT_KEY  and
		   BF.PaidBasisReportDt = BS.PaidBasisReportDt 
	--(
 --         SELECT 
	--  BILLENT_KEY,PaidBasisReportDt,
	--  SUM(PaidBasisDiscretionarySUB_PREM_AMT + PaidBasisDiscretionaryDPNDT_PREM_AMT ) AS DiscretionaryFees
	--  from (select distinct BILLENT_KEY,PaidBasisReportDt,PROD_KEY,PLAN_KEY,
	--        PaidBasisDiscretionarySUB_PREM_AMT, PaidBasisDiscretionaryDPNDT_PREM_AMT 
 --               from PaidBasisBILLING_FACT  
 --              ) PaidBasisBILLING_FACT
	--  group by BILLENT_KEY,PaidBasisReportDt
 --        ) discr
	--	  on BF.BILLENT_KEY = discr.BILLENT_KEY  and
	--	     BF.PaidBasisReportDt = discr.PaidBasisReportDt  
GROUP BY 
	BF.BILLENT_KEY
	,BF.PaidBasisReportDt
	,BS.DiscretionaryFees

CREATE INDEX IX1_CURRBILL ON #CURRBILL (BILLENT_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create Temp Table to be used for CurrentBillings: Invoice level, total of PaidBasisTOT_PREM_AMT plus all L1 fees .... ' + CONVERT(char(25),GetDate(),121)


-- CurrentBillings: Invoice level, total of PaidBasisTOT_PREM_AMT plus all L1 fees
Update #BE_PaidBasisBILLING_FACT
--Update PaidBasisBILLING_FACT
Set CurrentBillings = x.CurrentBillings + x.DiscretionaryFees
FROM 
	#CURRBILL AS x
--(SELECT BF.BILLENT_KEY
--,BF.PaidBasisReportDt
--,sum(PaidBasisSUBSB_SUB_PREM_AMT + PaidBasisSUBSB_DPNDT_PREM_AMT)   AS CurrentBillings
--,DiscretionaryFees
--FROM PaidBasisBILLING_FACT  BF inner join
--	(
--          SELECT 
--	  BILLENT_KEY,PaidBasisReportDt,
--	  SUM(PaidBasisDiscretionarySUB_PREM_AMT + PaidBasisDiscretionaryDPNDT_PREM_AMT ) AS DiscretionaryFees
--	  from (select distinct BILLENT_KEY,PaidBasisReportDt,PROD_KEY,PLAN_KEY,
--	        PaidBasisDiscretionarySUB_PREM_AMT, PaidBasisDiscretionaryDPNDT_PREM_AMT 
--                from PaidBasisBILLING_FACT  
--               ) PaidBasisBILLING_FACT
--	  group by BILLENT_KEY,PaidBasisReportDt
--         ) discr
--		  on BF.BILLENT_KEY = discr.BILLENT_KEY  and
--		     BF.PaidBasisReportDt = discr.PaidBasisReportDt  
 
--	group by BF.BILLENT_KEY,BF.PaidBasisReportDt,DiscretionaryFees
--) x
Where x.BILLENT_KEY = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
       x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Drop table #BILLENTSUM
Drop Table #CURRBILL
Print 'PaidBasis Update Completed - CurrentBillings: Invoice level, total of PaidBasisTOT_PREM_AMT plus all L1 fees .... ' + CONVERT(char(25),GetDate(),121)

-- Derive Current Billing total
Update #BE_PaidBasisBILLING_FACT 
--Update PaidBasisBILLING_FACT
Set 
	CurrentBillings = #BE_PaidBasisBILLING_FACT.CurrentBillings + x.L1,
	L1Fees =  x.L1
FROM 
	(SELECT AF.BILLENT_KEY
	   ,dateadd(dd,-1,dateadd(mm,1,cast(substring(cast(POST_DT_KEY as char(8)),5,2) + '/1/' + substring(cast(POST_DT_KEY as char(8)),1,4) as datetime))) as PaidBasisReportDt
	   ,SUM(CREDIT_AMT - DEBIT_AMT) as L1 
	 FROM  ACCOUNTING_FACT AF INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
	/* There was a request to include the L2 fees into the PaidBasis. Avoided creating another column for 
	   L2 added that to existing L1 column */
	 WHERE FEE_DISC_CD IN ('L1','L2')
	AND ACCT_ACTIV_SRC_CD = 'B' 
	AND ACTIV_TYPE_CD = 'B' 
	AND AD.ACCT_TYPE_CD IN ('F','D','P','T')
	  GROUP BY BILLENT_KEY,dateadd(dd,-1,dateadd(mm,1,cast(substring(cast(POST_DT_KEY as char(8)),5,2) + '/1/' + substring(cast(POST_DT_KEY as char(8)),1,4) as datetime)))
	) x
Where x.BILLENT_KEY = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Print 'PaidBasis Update Completed - Derive Current Billing total .... ' + CONVERT(char(25),GetDate(),121)

-- Create Temp Table for Updates - Derive HSA fees from the HSA premium amounts calculated in previous SQL
Select 
	BILLENT_KEY
	,PaidBasisReportDt
	,SUM(HSA_SUBSB_SUB_PREM_AMT + HSA_SUBSB_DPNDT_PREM_AMT) AS HSAFees
Into
	#HSAFEES
From 
	dbo.PaidBasisBILLING_FACT
Group By 
	BILLENT_KEY
	,PaidBasisReportDt

CREATE INDEX IX1_HSAFEES ON #HSAFEES (BILLENT_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create Temp Table to be used to Derive HSA fees from the HSA premium amounts calculated in previous SQL .... ' + CONVERT(char(25),GetDate(),121)

-- Derive HSA fees from the HSA premium amounts calculated in previous SQL
Update #BE_PaidBasisBILLING_FACT
--Update PaidBasisBILLING_FACT
Set HSAFees = x.HSAFees
From
	#HSAFEES AS x
--(
--select BILLENT_KEY,PaidBasisReportDt,sum(HSA_SUBSB_SUB_PREM_AMT + HSA_SUBSB_DPNDT_PREM_AMT) as HSAFees
--from dbo.PaidBasisBILLING_FACT
--group by BILLENT_KEY,PaidBasisReportDt
--) x
Where x.BILLENT_KEY       = #BE_PaidBasisBILLING_FACT.BILLENT_KEY and 
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Drop Table #HSAFEES
Print 'PaidBasis Update Completed - Derive HSA fees from the HSA premium amounts calculated in previous SQL .... ' + CONVERT(char(25),GetDate(),121)

--FeesAndDiscounts: From ACCOUNTING_FACT, excluding L1 
--We also need to take care of RCPT_RCPT_CD W and X 
--by including the transactions (DEBIT for W and CREDIT for X) from RECEIPT_DIM
Update #BE_PaidBasisBILLING_FACT 
--Update PaidBasisBILLING_FACT
Set FeesAndDiscounts = x.FeesAndDiscounts 
From 
	(SELECT AF.BILLENT_KEY
	   ,dateadd(dd,-1,dateadd(mm,1,cast(substring(cast(CREAT_DT_KEY as char(8)),5,2) + '/1/' + substring(cast(CREAT_DT_KEY as char(8)),1,4) as datetime))) as PaidBasisReportDt
	   ,SUM(CREDIT_AMT - DEBIT_AMT) as FeesAndDiscounts 
	 FROM  ACCOUNTING_FACT AF INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
	 WHERE FEE_DISC_CD NOT IN ('L1','L2') AND FEE_DISC_CD NOT LIKE 'D%' AND FEE_DISC_CD NOT LIKE 'F%' 
 				   AND FEE_DISC_CD NOT LIKE 'G%'
	AND ACCT_ACTIV_SRC_CD = 'B' 
	AND ACTIV_TYPE_CD = 'B' 
	AND AD.ACCT_TYPE_CD IN ('F','D','P','T')
	 GROUP BY AF.BILLENT_KEY,dateadd(dd,-1,dateadd(mm,1,cast(substring(cast(CREAT_DT_KEY as char(8)),5,2) + '/1/' + substring(cast(CREAT_DT_KEY as char(8)),1,4) as datetime)))
	) x
Where x.BILLENT_KEY = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Print 'PaidBasis Update Completed - FeesAndDiscounts: From ACCOUNTING_FACT, excluding L1 .... ' + CONVERT(char(25),GetDate(),121)

PRINT '------------------------------------------------------------------------'
PRINT 'Finished updating the Premium to Paid Basis'
PRINT getdate()
PRINT '------------------------------------------------------------------------'

-------------------------------------------------------------------------------------
-- Creation of the TEMP TABLE for receipt sequence to be processed.
-------------------------------------------------------------------------------------

-- DROP TABLE #RCPT_PMT_SEQ_RANK;
CREATE TABLE #RCPT_PMT_SEQ_RANK
(
PMT_BILLENT_KEY [int] NOT NULL , 
RCPT_ID [varchar] (20) collate Latin1_General_BIN, 
RCPT_CREAT_DT_KEY [int] NOT NULL ,
PMT_SEQ_NUM  [int] NOT NULL
PRIMARY KEY (PMT_BILLENT_KEY, RCPT_ID, PMT_SEQ_NUM, RCPT_CREAT_DT_KEY)
); 

--Insert into #RCPT_PMT_SEQ_RANK
INSERT INTO #RCPT_PMT_SEQ_RANK
SELECT PMT_BILLENT_KEY, RCPT_ID, RCPT_CREAT_DT_KEY,PMT_SEQ_NUM 
FROM 
	(
	  SELECT 
		PMT_BILLENT_KEY
		,RCPT_ID
		,RCPT_CREAT_DT_KEY
		,PMT_SEQ_NUM
		,RANK() over (PARTITION by PMT_BILLENT_KEY, RCPT_ID, RCPT_CREAT_DT_KEY ORDER BY PMT_SEQ_NUM DESC) as RANKING
	  FROM RECEIPT_FACT RF1
	  --WHERE PMT_BILLENT_KEY NOT IN (SELECT BILLENT_KEY FROM BILLENT_DIM WHERE BILL_LVL_CD = 'B')		-- 10/10/2017 JEP
	  GROUP BY PMT_BILLENT_KEY, RCPT_ID, RCPT_CREAT_DT_KEY ,PMT_SEQ_NUM 
	 ) TEST 
WHERE 
	RANKING=1
;
Print 'PaidBasis Process Completed - Creation of the TEMP TABLE for receipt sequence to be processed .... ' + CONVERT(char(25),GetDate(),121)

CREATE NONCLUSTERED INDEX IX1_#RCPT_PMT_SEQ_RANK
ON #RCPT_PMT_SEQ_RANK ([RCPT_ID])
INCLUDE ([PMT_BILLENT_KEY],[RCPT_CREAT_DT_KEY],[PMT_SEQ_NUM])

-------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------
/* Add all transaction having receipt code 'W','X' from BLAC to the fees and discount */
Update #BE_PaidBasisBILLING_FACT
--Update PaidBasisBILLING_FACT
Set FeesAndDiscounts = #BE_PaidBasisBILLING_FACT.FeesAndDiscounts + x.FeesAndDiscounts 
From 
	(SELECT AF.BILLENT_KEY
	   ,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt
	   ,SUM(DEBIT_AMT - CREDIT_AMT) as FeesAndDiscounts 
	FROM
	  	RECEIPT_DIM RCPT 
		INNER JOIN RECEIPT_FACT RF ON RF.RCPT_KEY = RCPT.RCPT_KEY 
		INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ ON  RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
					AND RF.RCPT_ID = RFSEQ.RCPT_ID 
					AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
					AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
		INNER JOIN ACCOUNTING_FACT AF ON RF.RCPT_ID=AF.RCPT_ID AND AF.BILLENT_KEY = RF.BILLENT_KEY 
		INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
		INNER JOIN BILLENT_DIM BD ON RF.BILLENT_KEY=BD.BILLENT_KEY
		INNER JOIN DATE_DIM RCPT_CREAT_DT ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY 
	WHERE 
		AF.BILL_COMPNT_CD NOT LIKE 'A%'
		AND BD.BILL_LVL_CD IN ('S','T','I','B')
		AND FEE_DISC_CD NOT LIKE 'D%' 
		AND FEE_DISC_CD NOT LIKE 'F%' 
  		AND FEE_DISC_CD NOT LIKE 'G%'
		AND ACTIV_TYPE_CD = 'R' 
		AND AD.ACCT_TYPE_CD= 'T'
		AND RCPT.RCPT_TYPE_CD IN ('W','X')
	GROUP BY 
		AF.BILLENT_KEY,
		DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))
	) x
where x.BILLENT_KEY = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Print 'PaidBasis Update Completed - Add all transaction having receipt code W,X from BLAC to the fees and discount .... ' + CONVERT(char(25),GetDate(),121)


/* Need to also add to fees and discount any suspense amount if any for 'W','X' based on the allocation rules */
Update #BE_PaidBasisBILLING_FACT
--Update PaidBasisBILLING_FACT
Set FeesAndDiscounts = #BE_PaidBasisBILLING_FACT.FeesAndDiscounts + x.SuspenseFeesAndDiscounts 
From 
	(
	SELECT 
		RF.BILLENT_KEY
		,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) AS PaidBasisReportDt
		,SUM(AF.DEBIT_AMT-AF.CREDIT_AMT) AS SuspenseFeesAndDiscounts
	FROM 
		RECEIPT_DIM RCPT 
		INNER JOIN RECEIPT_FACT RF ON RF.RCPT_KEY = RCPT.RCPT_KEY 
		INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ ON  RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
					AND RF.RCPT_ID = RFSEQ.RCPT_ID 
					AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
					AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
		INNER JOIN ACCOUNTING_FACT AF ON RF.RCPT_ID=AF.RCPT_ID AND AF.BILLENT_KEY = RF.BILLENT_KEY 
		INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
		INNER JOIN BILLENT_DIM BD ON RF.BILLENT_KEY=BD.BILLENT_KEY
		INNER JOIN DATE_DIM RCPT_CREAT_DT ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY 
	WHERE
		 BD.BILL_LVL_CD IN ('S','T','I','B') AND
		RCPT.RCPT_TYPE_CD IN ('W','X') AND
		((ACTIV_TYPE_CD = 'R' AND AD.ACCT_TYPE_CD='S') OR (ACTIV_TYPE_CD='R' AND ACCT_ACTIV_SRC_CD='B' AND AD.ACCT_TYPE_CD='C'))
	GROUP BY
		RF.BILLENT_KEY,
		DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))
	) x
Where x.BILLENT_KEY       = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Print 'PaidBasis Update Completed - add to fees and discount any suspense amount if any for W,X based on the allocation rules .... ' + CONVERT(char(25),GetDate(),121)

-- BELOW UPDATE STATEMENT HAS BEEN COMMENTED IN PRODUCTION TILL THE TESTING IS COMPLETED
-- IN DEVELOPMENT
--  Update for Short Term Medical
/*
update dbo.PaidBasisBILLING_FACT
SET  PaidBasisDiscretionarySUB_PREM_AMT = 0
, PaidBasisDiscretionaryDPNDT_PREM_AMT = 0
, PaidBasisSUBSB_SUB_PREM_AMT = (x.PaidBasisSUBSB_SUB_PREM_AMT / daysOfEligibility) * 
      ( -- DAYS OF ELIGIBILITY IN MONTH OF PaidBasisReportDt   
       DAY(PaidBasisReportDt) - ( CASE WHEN ELIG_DATE >= DATEADD(DD, -1 * (DAY(PaidBasisReportDt) - 1),PaidBasisReportDt)
                                         THEN DAY(ELIG_DATE) - 1
                                         ELSE 0
                                    END
                                  ) -- DAYS OF INELIGIBILITY FROM FIRST PART OF MONTH, IF ANY
                                - ( CASE WHEN REC_CNCL_DATE < PaidBasisReportDt
                                         THEN ABS(DATEDIFF(DD,PaidBasisReportDt,REC_CNCL_DATE))
                                         ELSE 0
                                    END
                                  ) -- DAYS OF INELIGIBILITY FROM LAST PART OF MONTH, IF ANY

      )
, PaidBasisSUBSB_DPNDT_PREM_AMT = (x.PaidBasisSUBSB_DPNDT_PREM_AMT / daysOfEligibility) * 
      ( -- DAYS OF ELIGIBILITY IN MONTH OF PaidBasisReportDt   
       DAY(PaidBasisReportDt) - ( CASE WHEN ELIG_DATE >= DATEADD(DD,DAY(PaidBasisReportDt)+1,PaidBasisReportDt)
                                         THEN DAY(ELIG_DATE) - 1
                                         ELSE 0
                                    END
                                  ) -- DAYS OF INELIGIBILITY FROM FIRST PART OF MONTH, IF ANY
                                - ( CASE WHEN REC_CNCL_DATE < PaidBasisReportDt
                                         THEN ABS(DATEDIFF(DD,PaidBasisReportDt,REC_CNCL_DATE))
                                         ELSE 0
                                    END
                                  ) -- DAYS OF INELIGIBILITY FROM LAST PART OF MONTH, IF ANY

      )

from 
(
select
  BF.BILLENT_KEY
, BF.PROD_KEY
, BF.SUB_KEY
, BF.LOB_KEY
, BF.PLAN_KEY
, BF.BILLENT_ID
, BF.GRP_SUBGRP_KEY
, BF.CLASS_KEY
, ELIG.DATE_VALUE AS ELIG_DATE
, REC_CNCL.DATE_VALUE AS REC_CNCL_DATE

, sum(PaidBasisSUBSB_SUB_PREM_AMT) + sum(PaidBasisDiscretionarySUB_PREM_AMT) as PaidBasisSUBSB_SUB_PREM_AMT
, sum(PaidBasisSUBSB_DPNDT_PREM_AMT) + sum(PaidBasisDiscretionaryDPNDT_PREM_AMT) as PaidBasisSUBSB_DPNDT_PREM_AMT
, (DATEDIFF(dd,ELIG.DATE_VALUE,REC_CNCL.DATE_VALUE) + 1) as daysOfEligibility

FROM dbo.PaidBasisBILLING_FACT BF INNER JOIN
     dbo.ELIGIBILITY_FACT EF ON EF.MEM_KEY   = BF.SUB_KEY  AND
                                EF.PLAN_KEY  = BF.PLAN_KEY AND 
                                EF.PROD_KEY  = BF.PROD_KEY AND
                                EF.CLASS_KEY = BF.CLASS_KEY AND                               
(( YEAR(PaidBasisReportDt) * 100) + (MONTH(PaidBasisReportDt) )  )
 BETWEEN floor(ELIG_DT_KEY / 100)     AND 
         floor(REC_CNCL_DT_KEY / 100)    INNER JOIN
dbo.ELIGIBILITY_DIM ED ON ED.ELIG_KEY = EF.ELIG_KEY INNER JOIN

dbo.DATE_DIM ELIG ON EF.ELIG_DT_KEY = ELIG.DT_KEY INNER JOIN
dbo.DATE_DIM REC_CNCL ON EF.REC_CNCL_DT_KEY = REC_CNCL.DT_KEY 

--SELECT * FROM dbo.PaidBasisBILLING_FACT BF 
where BF.GRP_SUBGRP_KEY IN (SELECT GRP_SUBGRP_KEY 
                         FROM dbo.GROUP_SUBGRP_DIM
                         WHERE GRP_ID = 'N0010004') AND
      ED.ELIG_IND = 'Y'

group by
  BF.BILLENT_KEY
, BF.PROD_KEY
, BF.SUB_KEY
, BF.LOB_KEY
, BF.PLAN_KEY
, BF.BILLENT_ID
, BF.GRP_SUBGRP_KEY
, BF.CLASS_KEY
, ELIG.DATE_VALUE 
, REC_CNCL.DATE_VALUE
,(DATEDIFF(dd,ELIG.DATE_VALUE,REC_CNCL.DATE_VALUE) + 1)
) x,
ELIGIBILITY_FACT EF,
ELIGIBILITY_DIM ED
where  x.BILLENT_KEY  = PaidBasisBILLING_FACT.BILLENT_KEY
and x.PROD_KEY  = PaidBasisBILLING_FACT.PROD_KEY
and x.SUB_KEY  = PaidBasisBILLING_FACT.SUB_KEY
and x.LOB_KEY  = PaidBasisBILLING_FACT.LOB_KEY
and x.PLAN_KEY  = PaidBasisBILLING_FACT.PLAN_KEY
and x.BILLENT_ID  = PaidBasisBILLING_FACT.BILLENT_ID
and x.GRP_SUBGRP_KEY  = PaidBasisBILLING_FACT.GRP_SUBGRP_KEY
and x.CLASS_KEY  = PaidBasisBILLING_FACT.CLASS_KEY

and EF.PROD_KEY  = PaidBasisBILLING_FACT.PROD_KEY
and EF.MEM_KEY  = PaidBasisBILLING_FACT.SUB_KEY
and EF.PLAN_KEY  = PaidBasisBILLING_FACT.PLAN_KEY
and EF.CLASS_KEY  = PaidBasisBILLING_FACT.CLASS_KEY anD 
(( YEAR(PaidBasisReportDt) * 100) + (MONTH(PaidBasisReportDt) )  )
 BETWEEN floor(ELIG_DT_KEY / 100)     AND 
         floor(REC_CNCL_DT_KEY / 100)  and
  ED.ELIG_KEY = EF.ELIG_KEY 
and ED.ELIG_IND = 'Y'

*/

---------------------------------------------------
-- Derive the total Fees and Discount 
-- Exe time 3 sec
Update #BE_PaidBasisBILLING_FACT
--Update PaidBasisBILLING_FACT
Set FeesAndDiscounts = FeesAndDiscounts + HSAFees + HSADiscretionaryFees
Print 'PaidBasis Update Completed - Derive the total Fees and Discount .... ' + CONVERT(char(25),GetDate(),121)

-----------------------------------------------------
--CurrentCashAdjustments: for PaidBasisReportingDate month,  
--                        all cash recepts received and 
--                            recorded in RECEIPTS_FACT excluding  RCPT_RCPT_CD of B, C, and P, W and X

-- Create Temp Table to SUBTRACT ALL ADJUSTMENT CODES EXCEPT TRANSFER IN AND WRITE-OFFS
SELECT 
	RF.BILLENT_KEY
	,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt
	,SUM(DEBIT_AMT - CREDIT_AMT) CurrentCashAdjustments 
INTO
	#CURRCASH
FROM
	RECEIPT_FACT RF 
	INNER JOIN RECEIPT_DIM RCPT 
	  ON RF.RCPT_KEY = RCPT.RCPT_KEY 
		AND RCPT.RCPT_TYPE_CD NOT IN ('B','C','P','W','X','I')
	INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ 
	  ON  RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
		AND RF.RCPT_ID = RFSEQ.RCPT_ID 
		AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
		AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
	INNER JOIN ACCOUNTING_FACT AF 
	   ON RF.RCPT_ID=AF.RCPT_ID 
		AND AF.BILLENT_KEY = RF.BILLENT_KEY 
		AND AF.BILL_COMPNT_CD NOT LIKE 'A%'
	INNER JOIN ACCOUNTING_DIM AD 
	   ON AF.ACCT_KEY = AD.ACCT_KEY
		AND AD.FEE_DISC_CD NOT LIKE 'D%' 
		AND AD.FEE_DISC_CD NOT LIKE 'F%' 
		AND AD.FEE_DISC_CD NOT LIKE 'G%'
		AND AD.ACTIV_TYPE_CD = 'R' 
		AND AD.ACCT_TYPE_CD='T'
	INNER JOIN BILLENT_DIM BD 
	   ON RF.BILLENT_KEY=BD.BILLENT_KEY
		AND BD.BILL_LVL_CD IN ('S','T','I','B')
	INNER JOIN DATE_DIM RCPT_CREAT_DT ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY 
--WHERE 
--	RCPT.RCPT_TYPE_CD NOT IN ('B','C','P','W','X','I')
--	AND BD.BILL_LVL_CD IN ('S','T','I','B')
--	AND AF.BILL_COMPNT_CD NOT LIKE 'A%'
--	AND AD.FEE_DISC_CD NOT LIKE 'D%' 
--	AND AD.FEE_DISC_CD NOT LIKE 'F%' 
--	AND AD.FEE_DISC_CD NOT LIKE 'G%'
--	AND AD.ACTIV_TYPE_CD = 'R' 
--	AND AD.ACCT_TYPE_CD='T'
GROUP BY 
	RF.BILLENT_KEY
	,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))

CREATE INDEX IX1_CURRCASH ON #CURRCASH (BILLENT_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create Temp Table to be used to SUBTRACT ALL ADJUSTMENT CODES EXCEPT TRANSFER IN AND WRITE-OFFS .... ' + CONVERT(char(25),GetDate(),121)


-- SUBTRACT ALL ADJUSTMENT CODES EXCEPT TRANSFER IN AND WRITE-OFFS
Update #BE_PaidBasisBILLING_FACT 
--Update PaidBasisBILLING_FACT
Set CurrentCashAdjustments = x.CurrentCashAdjustments 
FROM 
	#CURRCASH AS x
--(
--SELECT RF.BILLENT_KEY
--   ,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt
--   ,SUM(DEBIT_AMT - CREDIT_AMT) CurrentCashAdjustments 
-- FROM  			   RECEIPT_DIM RCPT 
--	INNER JOIN RECEIPT_FACT RF ON RF.RCPT_KEY = RCPT.RCPT_KEY 
--	INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ ON  RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
--				AND RF.RCPT_ID = RFSEQ.RCPT_ID 
--				AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
--				AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
--	INNER JOIN ACCOUNTING_FACT AF ON RF.RCPT_ID=AF.RCPT_ID AND AF.BILLENT_KEY = RF.BILLENT_KEY 
--	INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
--	INNER JOIN BILLENT_DIM BD ON RF.BILLENT_KEY=BD.BILLENT_KEY
--	INNER JOIN DATE_DIM RCPT_CREAT_DT ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY 
-- WHERE 
--     RCPT.RCPT_TYPE_CD NOT IN ('B','C','P','W','X','I')
-- AND BD.BILL_LVL_CD IN ('S','T','I','B')
-- AND BILL_COMPNT_CD NOT LIKE 'A%'
-- AND FEE_DISC_CD NOT LIKE 'D%' AND FEE_DISC_CD NOT LIKE 'F%' AND FEE_DISC_CD NOT LIKE 'G%'
-- AND ACTIV_TYPE_CD = 'R' 
-- AND AD.ACCT_TYPE_CD='T'
-- GROUP BY RF.BILLENT_KEY
-- ,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))
--) x
where x.BILLENT_KEY       = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Drop Table #CURRCASH
Print 'PaidBasis Update Completed - CurrentCashAdjustments to SUBTRACT ALL ADJUSTMENT CODES EXCEPT TRANSFER IN AND WRITE-OFFS .... ' + CONVERT(char(25),GetDate(),121)

-- ADD the suspense AMOUNTS for the RECEIPTS with the Adjustments
Update #BE_PaidBasisBILLING_FACT
--Update PaidBasisBILLING_FACT
Set CurrentCashAdjustments = (#BE_PaidBasisBILLING_FACT.CurrentCashAdjustments + x.SuspenseAdjustments)
FROM 
	(
	SELECT 
		RF.BILLENT_KEY
		,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt
		,SUM(AF.DEBIT_AMT-AF.CREDIT_AMT) AS SuspenseAdjustments
	FROM 
		RECEIPT_DIM RCPT 
		INNER JOIN RECEIPT_FACT RF ON RF.RCPT_KEY = RCPT.RCPT_KEY 
		INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ ON  RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
					AND RF.RCPT_ID = RFSEQ.RCPT_ID 
					AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
					AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
		INNER JOIN ACCOUNTING_FACT AF ON RF.RCPT_ID=AF.RCPT_ID AND AF.BILLENT_KEY = RF.BILLENT_KEY 
		INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
		INNER JOIN BILLENT_DIM BD ON RF.BILLENT_KEY=BD.BILLENT_KEY
		INNER JOIN DATE_DIM RCPT_CREAT_DT ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY 
	WHERE
		BD.BILL_LVL_CD IN ('S','T','I','B') 
		AND	RCPT.RCPT_TYPE_CD NOT IN ('B','C','P','W','X','I') 
		AND ((ACTIV_TYPE_CD = 'R' AND AD.ACCT_TYPE_CD='S') OR (ACTIV_TYPE_CD='R' AND ACCT_ACTIV_SRC_CD='B' AND AD.ACCT_TYPE_CD='C'))
	GROUP BY
		RF.BILLENT_KEY,
		DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))
	) x
where x.BILLENT_KEY       = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Print 'PaidBasis Update Completed - CurrentCashAdjustments ADD the suspense AMOUNTS for the RECEIPTS with the Adjustments .... ' + CONVERT(char(25),GetDate(),121)

-- Suspense Adjustment SQL update ends here
-- ADD THE TRANSFER IN ADJUSTMENT CODES where RECEIPT_CODE='I'
Update #BE_PaidBasisBILLING_FACT
--Update PaidBasisBILLING_FACT
Set CurrentCashAdjustments = (#BE_PaidBasisBILLING_FACT.CurrentCashAdjustments - x.CurrentCashAdjustments)
FROM 
	(
	SELECT RF.BILLENT_KEY
	   ,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt
	   ,SUM(CREDIT_AMT - DEBIT_AMT) CurrentCashAdjustments 
	 FROM 	RECEIPT_DIM RCPT 
		INNER JOIN RECEIPT_FACT RF ON RF.RCPT_KEY = RCPT.RCPT_KEY 
		INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ ON  RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
					AND RF.RCPT_ID = RFSEQ.RCPT_ID 
					AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
					AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
		INNER JOIN ACCOUNTING_FACT AF ON RF.RCPT_ID=AF.RCPT_ID AND AF.BILLENT_KEY = RF.BILLENT_KEY 
		INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
		INNER JOIN BILLENT_DIM BD ON RF.BILLENT_KEY=BD.BILLENT_KEY
		INNER JOIN DATE_DIM RCPT_CREAT_DT ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY 
	 WHERE 
		RCPT.RCPT_TYPE_CD = 'I'
		AND BD.BILL_LVL_CD IN ('S','T','I','B')
		AND BILL_COMPNT_CD NOT LIKE 'A%'
		AND FEE_DISC_CD NOT LIKE 'D%' AND FEE_DISC_CD NOT LIKE 'F%' AND FEE_DISC_CD NOT LIKE 'G%'
		AND ACTIV_TYPE_CD = 'R' 
		AND AD.ACCT_TYPE_CD = 'T'
	 GROUP BY RF.BILLENT_KEY,
	DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))
	) x
where x.BILLENT_KEY       = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Print 'PaidBasis Update Completed - CurrentCashAdjustments ADD THE TRANSFER IN ADJUSTMENT CODES where RECEIPT_CODE=I .... ' + CONVERT(char(25),GetDate(),121)

-- ADD the suspense AMOUNTS for the RECEIPTS with the Transfer In
Update #BE_PaidBasisBILLING_FACT
--Update PaidBasisBILLING_FACT
Set CurrentCashAdjustments = (#BE_PaidBasisBILLING_FACT.CurrentCashAdjustments - x.TransferInSuspense)
FROM 
	(
	SELECT 
		RF.BILLENT_KEY
		,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt,
		SUM(AF.CREDIT_AMT-AF.DEBIT_AMT) AS TransferInSuspense
	FROM 
		RECEIPT_DIM RCPT 
		INNER JOIN RECEIPT_FACT RF ON RF.RCPT_KEY = RCPT.RCPT_KEY 
		INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ ON  RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
					AND RF.RCPT_ID = RFSEQ.RCPT_ID 
					AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
					AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
		INNER JOIN ACCOUNTING_FACT AF ON RF.RCPT_ID=AF.RCPT_ID AND AF.BILLENT_KEY = RF.BILLENT_KEY 
		INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
		INNER JOIN BILLENT_DIM BD ON RF.BILLENT_KEY=BD.BILLENT_KEY
		INNER JOIN DATE_DIM RCPT_CREAT_DT ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY 
	WHERE
		BD.BILL_LVL_CD IN ('S','T','I','B') 
		AND RCPT.RCPT_TYPE_CD = 'I' 
		AND ((ACTIV_TYPE_CD = 'R' AND AD.ACCT_TYPE_CD='S') OR (ACTIV_TYPE_CD='R' AND ACCT_ACTIV_SRC_CD='B' AND AD.ACCT_TYPE_CD='C'))
	GROUP BY
		RF.BILLENT_KEY,
		DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))
	) x
where x.BILLENT_KEY       = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
Print 'PaidBasis Update Completed - CurrentCashAdjustments ADD the suspense AMOUNTS for the RECEIPTS with the Transfer In .... ' + CONVERT(char(25),GetDate(),121)


PRINT '------------------------------------------------------------------------'
PRINT 'Starting Cash receipts updates to Paid Basis'
PRINT getdate()
PRINT '------------------------------------------------------------------------'

--Drop Table #CURRCASHRCPTS

-- 3/11/2013 JEP // Adding Temp table creation to be used in Update
SELECT 
	RF.BILLENT_KEY
   ,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt
   ,SUM(CREDIT_AMT - DEBIT_AMT) as CurrentCashReceipts 
INTO 
	#CURRCASHRCPTS
FROM   
	RECEIPT_DIM RCPT 
	INNER JOIN RECEIPT_FACT RF 
		ON RF.RCPT_KEY = RCPT.RCPT_KEY 
			AND RCPT.RCPT_TYPE_CD IN  ('B','C','P')
	INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ 
		ON RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
			AND RF.RCPT_ID = RFSEQ.RCPT_ID 
			AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
			AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
	INNER JOIN ACCOUNTING_FACT AF 
		ON RF.RCPT_ID=AF.RCPT_ID 
			AND AF.BILLENT_KEY = RF.BILLENT_KEY 
			AND AF.BILL_COMPNT_CD IN (Select Distinct BILL_COMPNT_CD From ACCOUNTING_FACT Where BILL_COMPNT_CD NOT LIKE 'A%')	--NOT LIKE 'A%'
	INNER JOIN ACCOUNTING_DIM AD 
		ON AF.ACCT_KEY = AD.ACCT_KEY
			AND AD.FEE_DISC_CD IN (Select Distinct FEE_DISC_CD From ACCOUNTING_DIM Where FEE_DISC_CD NOT LIKE 'D%' AND FEE_DISC_CD NOT LIKE 'F%' AND FEE_DISC_CD NOT LIKE 'G%') 
			--AND AD.FEE_DISC_CD NOT LIKE 'D%' 
			--AND AD.FEE_DISC_CD NOT LIKE 'F%' 
			--AND AD.FEE_DISC_CD NOT LIKE 'G%'
			AND AD.ACTIV_TYPE_CD = 'R' 
			AND AD.ACCT_TYPE_CD='T'
	INNER JOIN BILLENT_DIM BD 
		ON RF.BILLENT_KEY=BD.BILLENT_KEY 
			AND BD.BILL_LVL_CD IN ('S','T','I','B')
	INNER JOIN DATE_DIM RCPT_CREAT_DT 
		ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY  
--WHERE 
	--RCPT.RCPT_TYPE_CD IN  ('B','C','P') 
	--AND BD.BILL_LVL_CD IN ('S','T','I','B')
	--AND AF.BILL_COMPNT_CD NOT LIKE 'A%'
	--AND AD.FEE_DISC_CD NOT LIKE 'D%' 
	--AND AD.FEE_DISC_CD NOT LIKE 'F%' 
	--AND AD.FEE_DISC_CD NOT LIKE 'G%'
	--AND AD.ACTIV_TYPE_CD = 'R' 
	--AND AD.ACCT_TYPE_CD='T'
GROUP BY 
	RF.BILLENT_KEY
	,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))

CREATE INDEX IX1_CURRCASHRCPTS ON #CURRCASHRCPTS (BILLENT_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - CurrentCashAdjustments Temp Table to be used in Updates .... ' + CONVERT(char(25),GetDate(),121)

--CurrentCashReceipts:  for PaidBasisReportingDt month, 
--                        all cash recepts received and recorded in RECEIPTS_FACT 
--                        with RCPT_RCPT_CD of B, C, and P 
Update #BE_PaidBasisBILLING_FACT 
--UPDATE PaidBasisBILLING_FACT
SET CurrentCashReceipts = x.CurrentCashReceipts 
FROM 
	#CURRCASHRCPTS AS x
WHERE
	x.BILLENT_KEY = #BE_PaidBasisBILLING_FACT.BILLENT_KEY
	AND x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
--(
--SELECT RF.BILLENT_KEY
--   ,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt
--   ,SUM(CREDIT_AMT - DEBIT_AMT) as CurrentCashReceipts 
-- FROM   
--			   RECEIPT_DIM RCPT 
--	INNER JOIN RECEIPT_FACT RF ON RF.RCPT_KEY = RCPT.RCPT_KEY 
--	INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ ON  RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
--				AND RF.RCPT_ID = RFSEQ.RCPT_ID 
--				AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
--				AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
--	INNER JOIN ACCOUNTING_FACT AF ON RF.RCPT_ID=AF.RCPT_ID AND AF.BILLENT_KEY = RF.BILLENT_KEY 
--	INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
--	INNER JOIN BILLENT_DIM BD ON RF.BILLENT_KEY=BD.BILLENT_KEY
--	INNER JOIN DATE_DIM RCPT_CREAT_DT ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY  
-- WHERE 
--     RCPT.RCPT_TYPE_CD IN  ('B','C','P') 
-- AND BD.BILL_LVL_CD IN ('S','T','I','B')
-- AND BILL_COMPNT_CD NOT LIKE 'A%'
-- AND FEE_DISC_CD NOT LIKE 'D%' AND FEE_DISC_CD NOT LIKE 'F%' AND FEE_DISC_CD NOT LIKE 'G%'
-- AND ACTIV_TYPE_CD = 'R' 
-- AND AD.ACCT_TYPE_CD='T'
-- GROUP BY RF.BILLENT_KEY,
-- DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))
--) x
--where x.BILLENT_KEY = PaidBasisBILLING_FACT.BILLENT_KEY AND
--      x.PaidBasisReportDt = PaidBasisBILLING_FACT.PaidBasisReportDt
Drop Table #CURRCASHRCPTS
Print 'PaidBasis Update Completed - CurrentCashAdjustments for PaidBasisReportingDt month, all cash recepts received and recorded in RECEIPTS_FACT with RCPT_RCPT_CD of B, C, and P .... ' + CONVERT(char(25),GetDate(),121)


-----------------------------------------------------------------------------------------
-- Below uses the Suspense allocation rules defined to add to Cash receipts totals
-----------------------------------------------------------------------------------------

--3/11/2013 JEP // Creating temp table to help update
SELECT 
	RF.BILLENT_KEY
	,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt,
	SUM(AF.CREDIT_AMT-AF.DEBIT_AMT) AS SuspenseAllocation
INTO
	#CURRCASHRCPTSSUSP
FROM   
	RECEIPT_FACT RF 
	INNER JOIN RECEIPT_DIM RCPT 
		ON RF.RCPT_KEY = RCPT.RCPT_KEY 
			AND RCPT.RCPT_TYPE_CD IN  ('B','C','P')
	INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ 
		ON RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
			AND RF.RCPT_ID = RFSEQ.RCPT_ID 
			AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
			AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
	INNER JOIN BILLENT_DIM BD 
		ON RF.BILLENT_KEY=BD.BILLENT_KEY 
			AND BD.BILL_LVL_CD IN ('S','T','I','B')
	INNER JOIN ACCOUNTING_FACT AF 
		ON RF.RCPT_ID=AF.RCPT_ID 
			AND AF.BILLENT_KEY = RF.BILLENT_KEY 
	INNER JOIN ACCOUNTING_DIM AD 
		ON AF.ACCT_KEY = AD.ACCT_KEY 
			AND ((AD.ACTIV_TYPE_CD = 'R' AND AD.ACCT_TYPE_CD='S') OR (AD.ACTIV_TYPE_CD='R' AND AD.ACCT_ACTIV_SRC_CD='B' AND AD.ACCT_TYPE_CD='C'))
	INNER JOIN DATE_DIM RCPT_CREAT_DT 
		ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY  
--WHERE
--	BD.BILL_LVL_CD IN ('S','T','I','B')
--	AND RCPT.RCPT_TYPE_CD IN  ('B','C','P') 
--	AND ((AD.ACTIV_TYPE_CD = 'R' AND AD.ACCT_TYPE_CD='S') OR (AD.ACTIV_TYPE_CD='R' AND AD.ACCT_ACTIV_SRC_CD='B' AND AD.ACCT_TYPE_CD='C'))
GROUP BY
	RF.BILLENT_KEY,
	DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))

CREATE INDEX IX1_CURRCASHRCPTSSUSP ON #CURRCASHRCPTSSUSP (BILLENT_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - CurrentCashReceiptsSuspense Temp Table to be used in Updates .... ' + CONVERT(char(25),GetDate(),121)

Update #BE_PaidBasisBILLING_FACT 
--UPDATE PaidBasisBILLING_FACT
SET CurrentCashReceipts = #BE_PaidBasisBILLING_FACT.CurrentCashReceipts + x.SuspenseAllocation
FROM 
	#CURRCASHRCPTSSUSP AS x
WHERE x.BILLENT_KEY 	  = #BE_PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = #BE_PaidBasisBILLING_FACT.PaidBasisReportDt
--(
--SELECT 
--RF.BILLENT_KEY
--,DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0)) as PaidBasisReportDt,
--SUM(AF.CREDIT_AMT-AF.DEBIT_AMT) AS SuspenseAllocation
--FROM   
--			   RECEIPT_DIM RCPT 
--	INNER JOIN RECEIPT_FACT RF ON RF.RCPT_KEY = RCPT.RCPT_KEY 
--	INNER JOIN #RCPT_PMT_SEQ_RANK RFSEQ ON  RF.PMT_BILLENT_KEY = RFSEQ.PMT_BILLENT_KEY 
--				AND RF.RCPT_ID = RFSEQ.RCPT_ID 
--				AND RF.RCPT_CREAT_DT_KEY=RFSEQ.RCPT_CREAT_DT_KEY
--				AND RF.PMT_SEQ_NUM = RFSEQ.PMT_SEQ_NUM
--	INNER JOIN BILLENT_DIM BD ON RF.BILLENT_KEY=BD.BILLENT_KEY
--	INNER JOIN ACCOUNTING_FACT AF ON RF.RCPT_ID=AF.RCPT_ID AND AF.BILLENT_KEY = RF.BILLENT_KEY 
--	INNER JOIN ACCOUNTING_DIM AD ON AF.ACCT_KEY = AD.ACCT_KEY
--	INNER JOIN DATE_DIM RCPT_CREAT_DT ON RCPT_CREAT_DT.DT_KEY = RF.RCPT_CREAT_DT_KEY  
--WHERE
--     BD.BILL_LVL_CD IN ('S','T','I','B')
--AND RCPT.RCPT_TYPE_CD IN  ('B','C','P') 
--AND ((ACTIV_TYPE_CD = 'R' AND AD.ACCT_TYPE_CD='S') OR (ACTIV_TYPE_CD='R' AND ACCT_ACTIV_SRC_CD='B' AND AD.ACCT_TYPE_CD='C'))
--GROUP BY
--RF.BILLENT_KEY,
--DATEADD(dd,-1,DATEADD(mm, DATEDIFF(m,0,convert(datetime,convert(char(8),AF.CREAT_DT_KEY),112))+1,0))
--) x
--where x.BILLENT_KEY 	  = PaidBasisBILLING_FACT.BILLENT_KEY AND
--      x.PaidBasisReportDt = PaidBasisBILLING_FACT.PaidBasisReportDt

--PreviousBalanceForward: up to the month prior to the PaidBasisReportingDate, 
--                          the total of PaidBasisBILLD_AMT - 
--                              total of CurrentCashReceipts + 
--                              total of FeesAndDiscounts + 
--                              total of CurrentCashAdjustments
Drop table #CURRCASHRCPTSSUSP
Print 'PaidBasis Update Completed - CurrentCashReceipts using the Suspense allocation rules defined to add to Cash receipts totals .... ' + CONVERT(char(25),GetDate(),121)


-- Final Update back to Main PaidBasisBILLING_FACT
-- ===============================================
-- Added 3/20/2013 JEP
UPDATE PaidBasisBILLING_FACT
SET 
	L1Fees = BE.L1Fees
	,FeesAndDiscounts = BE.FeesAndDiscounts
	,HSAFees = BE.HSAFees
	,HSADiscretionaryFees = BE.HSADiscretionaryFees
	,CurrentCashAdjustments = BE.CurrentCashAdjustments
	,CurrentCashReceipts = BE.CurrentCashReceipts
	,CurrentBillings = BE.CurrentBillings
	--,PreviousBalanceForward = BE.PreviousBalanceForward
	--,CurrentEndingBalance = BE.CurrentEndingBalance
FROM 
	#BE_PaidBasisBILLING_FACT AS BE
WHERE 
	PaidBasisBILLING_FACT.BILLENT_KEY = BE.BILLENT_KEY
	AND PaidBasisBILLING_FACT.PaidBasisReportDt = BE.PaidBasisReportDt

Print 'PaidBasis Update Completed - Final Update back to Main PaidBasisBILLING_FACT .... ' + CONVERT(char(25),GetDate(),121)


PRINT '------------------------------------------------------------------------'
PRINT 'Finished the receipts updates to Paid Basis'
PRINT getdate()
PRINT '------------------------------------------------------------------------'

/*
Drop Table #history
Drop Table #history_total
*/

CREATE TABLE #history  
(PaidBasisReportDt 		datetime
,BILLENT_KEY 			integer
,CurrentBillings 		money
,CurrentCashReceipts 		money
,FeesAndDiscounts 		money
,CurrentCashAdjustments 	money
PRIMARY KEY (PaidBasisReportDt,BILLENT_KEY))

INSERT INTO #history
SELECT       	  PaidBasisReportDt
				 ,BILLENT_KEY
                 ,min(CurrentBillings) CurrentBillings
                 ,min(CurrentCashReceipts) CurrentCashReceipts
                 ,min(FeesAndDiscounts) FeesAndDiscounts
                 ,min(CurrentCashAdjustments) CurrentCashAdjustments
       FROM PaidBasisBILLING_FACT
	   GROUP BY PaidBasisReportDt
				 ,BILLENT_KEY



CREATE TABLE #history_total
(PaidBasisReportDt 		datetime
,BILLENT_KEY 			integer
,CurrentBillings 		money
,CurrentCashReceipts 		money
,FeesAndDiscounts 		money
,CurrentCashAdjustments 	money
PRIMARY KEY (BILLENT_KEY,PaidBasisReportDt))
       
INSERT INTO #history_total
SELECT 
	PBBF.PaidBasisReportDt
	,PBBF.BILLENT_KEY
	,SUM(history.CurrentBillings) CurrentBillings
	,SUM(history.CurrentCashReceipts) CurrentCashReceipts
	,SUM(history.FeesAndDiscounts) FeesAndDiscounts
	,SUM(history.CurrentCashAdjustments) CurrentCashAdjustments
FROM #history PBBF 
	INNER JOIN #history history 
      ON PBBF.BILLENT_KEY = history.BILLENT_KEY 
		AND history.PaidBasisReportDt < PBBF.PaidBasisReportDt
GROUP BY PBBF.BILLENT_KEY,PBBF.PaidBasisReportDt

CREATE INDEX IX1_history_total ON #history_total (BILLENT_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create History Temp Table to be used in Updates .... ' + CONVERT(char(25),GetDate(),121)

-- Creating Temp Table for PreviousBalanceForward Update
SELECT DISTINCT			-- 3/20/2013 JEP - Added Distinct to stop unnecessary updates
    PBBF.BILLENT_KEY
   ,PBBF.PaidBasisReportDt
   ,HX.CurrentBillings CurrentBillings
   ,HX.CurrentCashReceipts CurrentCashReceipts
   ,HX.FeesAndDiscounts FeesAndDiscounts
   ,HX.CurrentCashAdjustments CurrentCashAdjustments
INTO
	#PREVBAL
FROM 
	PaidBasisBILLING_FACT AS PBBF 
	   INNER JOIN  #history_total AS HX
		  ON PBBF.BILLENT_KEY = HX.BILLENT_KEY 
			AND PBBF.PaidBasisReportDt = HX.PaidBasisReportDt 

CREATE INDEX IX1_PREVBAL ON #PREVBAL (BILLENT_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Create PreviousBalanceForward Temp Table to be used in Updates .... ' + CONVERT(char(25),GetDate(),121)

Update PaidBasisBILLING_FACT
-- Update dbo.PaidBasisBILLING_FACT
Set PreviousBalanceForward = ISNULL(x.CurrentBillings,0) - ISNULL(x.CurrentCashReceipts,0) + ISNULL(x.FeesAndDiscounts,0) + ISNULL(x.CurrentCashAdjustments,0)--+ISNULL(x.PaidBasisTOT_PREM_AMT,0)
From
	#PREVBAL AS x
 --(SELECT 
 --   PBBF.BILLENT_KEY
 --  ,PBBF.PaidBasisReportDt
 --  ,history.CurrentBillings CurrentBillings
 --  ,history.CurrentCashReceipts CurrentCashReceipts
 --  ,history.FeesAndDiscounts FeesAndDiscounts
 --  ,history.CurrentCashAdjustments CurrentCashAdjustments
 -- FROM PaidBasisBILLING_FACT PBBF INNER JOIN
 --     #history_total history
 --     ON PBBF.BILLENT_KEY = history.BILLENT_KEY 
 --     AND history.PaidBasisReportDt = PBBF.PaidBasisReportDt
 -- ) x
Where x.BILLENT_KEY = PaidBasisBILLING_FACT.BILLENT_KEY AND
      x.PaidBasisReportDt = PaidBasisBILLING_FACT.PaidBasisReportDt 
Drop Table #PREVBAL
Print 'PaidBasis Update Completed - PreviousBalanceForward .... ' + CONVERT(char(25),GetDate(),121)

--CurrentEndingBalance: Invoice level, PreviousBalanceForward + PaidBasisBILLD_AMT 
--                      + CurrentCashAdjustments - CurrentCashReceipts - FeesAndDiscounts + PaidBasisTOT_PREM_AMT
Update PaidBasisBILLING_FACT
Set CurrentEndingBalance = 
  PreviousBalanceForward  
+ CurrentBillings  
+ CurrentCashAdjustments  
- CurrentCashReceipts  
+ FeesAndDiscounts
Print 'PaidBasis Update Completed - CurrentEndingBalance .... ' + CONVERT(char(25),GetDate(),121)

PRINT '------------------------------------------------------------------------'
PRINT 'Finished the calculation of balances on Paid Basis'
PRINT getdate()
PRINT '------------------------------------------------------------------------'

--Select * From dbo.PaidBasisBILLING_FACT

---------------------------------------------------------------------------------------------------
-- Start loading of the Commissions data
---------------------------------------------------------------------------------------------------

CREATE TABLE #COMMISSION_RATE 
([Billing Entity Contrived Key]	[integer]
,[Product Category] 		[varchar] (10) collate Latin1_General_BIN
,[FeeCode]			[varchar] (10) collate Latin1_General_BIN
,[Plan ID] 			[varchar] (10) collate Latin1_General_BIN
,[Arrangement ID]		[varchar] (12) collate Latin1_General_BIN
,[Agreement Type]		[varchar] (10) collate Latin1_General_BIN
,[Commission Entity ID]		[varchar] (12) collate Latin1_General_BIN
,[Scheduled ID]			[varchar] (4) collate Latin1_General_BIN
,[Effective Date]		[datetime]
,[Termination Date]		[datetime]
,[Commission Percentage]	[decimal] (7,7)
,[Commission Flat Amount]	[money] 
,[Commission Calculation Method] [varchar] (1) collate Latin1_General_BIN
,[Schedule Effective Date]	[datetime]
,[Schedule Term Date]		[datetime]

PRIMARY KEY ([Billing Entity Contrived Key],
[Product Category],
[Plan ID],
[Arrangement ID],
[Commission Entity ID],
[Scheduled ID],
[Effective Date],
[Schedule Effective Date]
)
)

INSERT INTO #COMMISSION_RATE
Select DISTINCT
	blco.BLEI_CK  as [Billing Entity Contrived Key],
	case 
		when substring(blco.CSPI_ID,2,1) = 'M' then 'MEDICAL'
		when substring(blco.CSPI_ID,2,1) = 'V' then 'VISION'
		when substring(blco.CSPI_ID,2,1) ='R' then 'PHARMACY'
		when substring(blco.CSPI_ID,2,1) = 'D' then 'DENTAL'
		when blco.CSPI_ID IN ('PLX00011','PLX00012','PLX00013','PLX00014','PLX00015','PLX00016','PLX00017','PLX00018','PLX00019') then 'AD&D'
		when blco.CSPI_ID IN ('PLX00001','PLX00002','PLX00003','PLX00004','PLX00005','PLX00006','PLX00007','PLX00008','PLX00009') then 'LIFE'
		when substring(blco.CSPI_ID,2,1) =  'A' then 'AD&D'
		when substring(blco.CSPI_ID,2,1)  = 'S' then 'DISABILITY'
		ELSE 'OTHERS'
	end as [Product Category] ,
	blco.PMFA_ID as [FeeCode],
	blco.CSPI_ID as [Plan ID],
	blco.COAR_ID as [Arrangement ID ], 
	coag.COAG_MCTR_ETYP [Agreement Type],
	coag.COCE_ID as [Commission Entity ID],
	cost.COSC_ID as [Scheduled ID], 
	coag.COAG_EFF_DT as [Effective Date],
	coalesce(blco1.COAG_TERM_DT,coag.COAG_TERM_DT) as [Termination Date],
	--cast(cast(cost.COST_PCT as float)/1000000.000 as decimal(7,7)) as [Commission Percentage],	-- 11/1/2011 JEP - Data causing Cast to Float to fail; Unnecessary
	cost.COST_PCT/1000000.0 as [Commission Percentage],
	cost.COST_AMT as [Commission Flat Amount], 
	cost.COSC_CALC_METH as [Commission Calculation Method],
	cost.COSD_EFF_DT [Schedule Effective Date],
	cost.COSD_TERM_DT [Schedule Term Date]
From 
	FACETS.dbo.CMC_BLCO_COMM_ITEM blco inner join FACETS.dbo.CMC_BLEI_ENTY_INFO blei on 
	blco.BLEI_CK = blei.BLEI_CK inner join FACETS.dbo.CMC_COAG_AGREEMENT coag on 
	blco.COAR_ID = coag.COAR_ID  and coag.COAG_MCTR_ETYP <> 'SALE' inner join FACETS.dbo.CMC_COCE_COMM_ENTY coce on 
		coag.COCE_ID=coce.COCE_ID and COTD_ENTY_TYPE='PROD' inner join
(
SELECT cost4.COSC_ID,cost4.COST_AMT, cost4.COSC_CALC_METH, cost4.COST_PCT, cost4.COSD_EFF_DT, ISNULL(cost3.EFF2,'12/31/2199') COSD_TERM_DT
FROM
FACETS.dbo.CMC_COST_COSC_TIER cost4
LEFT JOIN
(
SELECT cost1.COSC_ID, cost1.COSD_EFF_DT EFF1, cost2.COSD_EFF_DT EFF2
FROM 
FACETS.dbo.CMC_COST_COSC_TIER cost1,
FACETS.dbo.CMC_COST_COSC_TIER cost2
WHERE cost1.COSD_EFF_DT < cost2.COSD_EFF_DT 
AND cost1.COSC_ID=cost2.COSC_ID
) cost3
ON cost3.COSC_ID=cost4.COSC_ID
and cost3.EFF1=cost4.COSD_EFF_DT
)
 cost on coag.COSC_ID = cost.COSC_ID 
left join 
(
select DISTINCT
BLCO1.BLEI_CK, 
BLCO1.CSPI_ID, 
'12/31/2198' COAG_TERM_DT,
MAX(COAG1.COAG_TERM_DT) MAX_COAG_TERM_DT
from
FACETS.dbo.CMC_BLCO_COMM_ITEM BLCO1,
FACETS.dbo.CMC_COAG_AGREEMENT COAG1 
where 
   BLCO1.COAR_ID = COAG1.COAR_ID 
group by
BLCO1.BLEI_CK, 
BLCO1.CSPI_ID
having MAX(COAG1.COAG_TERM_DT) < '01/01/2199'
) blco1 on blco1.BLEI_CK=blco.BLEI_CK and blco1.CSPI_ID=blco.CSPI_ID 
and blco1.MAX_COAG_TERM_DT = coag.COAG_TERM_DT 
where  
	blei.BLEI_BILL_LEVEL IN ('T','S','I')

Print 'PaidBasis Process Completed - Create COMMISSION_RATE Temp Table to be used in Updates .... ' + CONVERT(char(25),GetDate(),121)


--Derive Commissions for CASE 1 Subscriber Premium
-- Exe 1:30 hours
UPDATE [PaidBasisBILLING_FACT]
SET SubscriberCommission = X.SubscriberCommission
FROM 
(SELECT 
	DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
	       CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
	      ) AS PaidBasisReportDt,
	--CASE
	--	WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	THEN DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	THEN DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	THEN DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	END AS PaidBasisReportDt,
	BF.BILLENT_KEY,
	PD.PROD_KEY,
	PLD.PLAN_KEY,
	CLS.CLASS_KEY,
	MD.MEM_KEY AS SUB_KEY,
	SUM(
		( ( SUBSB_SUB_PREM_AMT + SUBSB_DPNDT_PREM_AMT) * COALESCE(CR.[Commission Percentage],MR.[Commission Percentage],0) ) + 
		( ( SUB_CNT + 
	     
				CASE WHEN  COALESCE( CR.[Commission Calculation Method],MR.[Commission Calculation Method],'') = 'D'
				THEN  DPNDT_CNT
				ELSE  0
			END
		)
				* COALESCE(CR.[Commission Flat Amount],MR.[Commission Flat Amount],0 ) 
			)
	) AS SubscriberCommission
 FROM 
	 BILLING_FACT BF INNER JOIN
	 BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 			INNER JOIN
	 BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY					INNER JOIN
	 MEMBER_DIM  MD  ON BF.SUB_KEY   = MD.MEM_KEY AND MD.RELAT_CD = 'M' INNER JOIN
	 PRODUCT_DIM PD  ON BF.PROD_KEY  = PD.PROD_KEY					INNER JOIN
	 PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
	 CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY				INNER JOIN
	 DATE_DIM SUBSB_COV_DUE_DT ON BF.SUBSB_COV_DUE_DT_KEY = SUBSB_COV_DUE_DT.DT_KEY 
		AND SUBSB_COV_DUE_DT.DT_KEY > 17530131 AND SUBSB_COV_DUE_DT.DT_KEY < 21991201 INNER JOIN 
	 DATE_DIM BLSB_INV_DT ON BF.INV_DT_KEY	= BLSB_INV_DT.DT_KEY 
		AND BLSB_INV_DT.DT_KEY > 17530131 AND BLSB_INV_DT.DT_KEY < 21991201
	LEFT OUTER JOIN #COMMISSION_RATE CR 
		ON BD.BILLENT_SRCKEY = CR.[Billing Entity Contrived Key] 
			AND DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))) BETWEEN CR.[Schedule Effective Date] AND CR.[Schedule Term Date]
 			--AND
				--(
				--	DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))) BETWEEN CR.[Schedule Effective Date] AND CR.[Schedule Term Date]
				--	OR
				--	DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))) BETWEEN CR.[Schedule Effective Date] AND CR.[Schedule Term Date]
				--	OR 
				--	DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))) BETWEEN CR.[Schedule Effective Date] AND CR.[Schedule Term Date]
				--)
			AND PLD.CLASS_PLAN_ID = CR.[Plan ID]
			AND SUBSB_COV_DUE_DT.DATE_VALUE BETWEEN CR.[Effective Date] AND CR.[Termination Date]
	LEFT OUTER JOIN	#COMMISSION_RATE MR 
		ON BD.BILLENT_SRCKEY = MR.[Billing Entity Contrived Key] 
			AND MR.[Product Category] = 'MEDICAL' 
			AND	-- Added a join to take PLAN and making a join to CR on commission entity into consideration - SUNIL 
				PLD.CLASS_PLAN_ID = MR.[Plan ID] 
			AND CR.[Commission Entity ID]=MR.[Commission Entity ID] 
			AND PD.PROD_CAT_CD IN ('M','V','R') 
			AND (
					(MR.[Commission Calculation Method] <> 'P' AND PD.PROD_CAT_CD = 'M') 
					OR
					MR.[Commission Calculation Method] = 'P'
				) 
			AND SUBSB_COV_DUE_DT.DATE_VALUE BETWEEN MR.[Effective Date] AND MR.[Termination Date]
			AND DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
								) BETWEEN MR.[Schedule Effective Date] AND MR.[Schedule Term Date]
 			--AND
				--(
				--	DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))) BETWEEN MR.[Schedule Effective Date] AND MR.[Schedule Term Date]
				--	OR
				--	DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))) BETWEEN MR.[Schedule Effective Date] AND MR.[Schedule Term Date]
				--	OR 
				--	DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))) BETWEEN MR.[Schedule Effective Date] AND MR.[Schedule Term Date]
				--)
 WHERE /* To get details for Subscriber billing hit the 'S' level grain in BILLING_FACT */
	BF.DETAIL_LVL_CD = 'S'
	AND BD.BILL_LVL_CD IN ('S','T','I','B')  
	AND BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' 
	AND BILL_COMPNT_CD NOT LIKE 'A%'
	AND SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
			CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))       
												)-- BLSB_INVOICE_DTM
	--AND 
	--  (
	--	SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
	--	OR 
	--	SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
	--	OR
	--	SUBSB_COV_DUE_DT.DATE_VALUE <=  DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))-- BLSB_INVOICE_DTM
	--  )
 GROUP BY  
	BF.BILLENT_KEY
	,PD.PROD_KEY
	,MD.MEM_KEY
	,PLD.PLAN_KEY
	,CLS.CLASS_KEY
	,DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
	                               CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
								)
	--,CASE
	--	WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	THEN DATEADD(DD,-1,DATEADD(MM,1,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	THEN DATEADD(DD,-1,DATEADD(MM,2,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	WHEN SUBSB_COV_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	--	THEN DATEADD(DD,-1,DATEADD(MM,3,CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME )))
	-- END
) X 
WHERE X.SUB_KEY = [PaidBasisBILLING_FACT].SUB_KEY
  AND X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
  AND X.PROD_KEY = [PaidBasisBILLING_FACT].PROD_KEY
  AND X.PLAN_KEY = [PaidBasisBILLING_FACT].PLAN_KEY
  AND X.CLASS_KEY = [PaidBasisBILLING_FACT].CLASS_KEY
  AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
Print 'PaidBasis Update Completed - Derive Commissions for CASE 1 Subscriber Premium .... ' + CONVERT(char(25),GetDate(),121)

--Commissions CASE 2
UPDATE [PaidBasisBILLING_FACT]
SET  SubscriberCommission = [PaidBasisBILLING_FACT].SubscriberCommission + X.SubscriberCommission
FROM 
(SELECT 
 DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
	                                CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' 
								   + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
	              )            AS PaidBasisReportDt,
 BF.BILLENT_KEY,
 PD.PROD_KEY,
 PLD.PLAN_KEY,
 CLS.CLASS_KEY,
 MD.MEM_KEY AS SUB_KEY,
SUM(
	 ( ( SUBSB_SUB_PREM_AMT + SUBSB_DPNDT_PREM_AMT) * COALESCE(CR.[Commission Percentage],MR.[Commission Percentage],0) ) + 
	 ( ( SUB_CNT + 
	     
              CASE WHEN  COALESCE( CR.[Commission Calculation Method],MR.[Commission Calculation Method],'') = 'D'
	           THEN  DPNDT_CNT
	           ELSE  0
	      END
	    )
             * COALESCE(CR.[Commission Flat Amount],MR.[Commission Flat Amount],0 ) 
         )
    ) AS SubscriberCommission
 FROM 
 BILLING_FACT BF INNER JOIN
 BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY INNER JOIN
 BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY INNER JOIN
 MEMBER_DIM  MD  ON BF.SUB_KEY = MD.MEM_KEY AND MD.RELAT_CD = 'M' INNER JOIN
 PRODUCT_DIM PD  ON PD.PROD_KEY = BF.PROD_KEY   INNER JOIN
 PLAN_DIM    PLD ON BF.PLAN_KEY = PLD.PLAN_KEY 	INNER JOIN
 CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY INNER JOIN
 DATE_DIM SUBSB_COV_DUE_DT ON BF.SUBSB_COV_DUE_DT_KEY = SUBSB_COV_DUE_DT.DT_KEY 
	AND SUBSB_COV_DUE_DT.DT_KEY > 17530131 AND SUBSB_COV_DUE_DT.DT_KEY < 21991201 INNER JOIN 
 DATE_DIM BLSB_INV_DT ON BF.INV_DT_KEY	= BLSB_INV_DT.DT_KEY 
	AND BLSB_INV_DT.DT_KEY > 17530131 AND BLSB_INV_DT.DT_KEY < 21991201
LEFT OUTER JOIN
 #COMMISSION_RATE CR ON 	BD.BILLENT_SRCKEY = CR.[Billing Entity Contrived Key] AND
 				PLD.CLASS_PLAN_ID = CR.[Plan ID] AND
				SUBSB_COV_DUE_DT.DATE_VALUE BETWEEN CR.[Effective Date] AND CR.[Termination Date]
				AND DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
	                                CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' 
								   + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
	              )  BETWEEN CR.[Schedule Effective Date] AND CR.[Schedule Term Date]   
LEFT OUTER JOIN
 #COMMISSION_RATE MR ON 	BD.BILLENT_SRCKEY = MR.[Billing Entity Contrived Key] AND
 				MR.[Product Category] = 'MEDICAL'  AND
-- Added a join to take PLAN and making a join to CR on commission entity into consideration - SUNIL 
				PLD.CLASS_PLAN_ID = MR.[Plan ID] AND
				CR.[Commission Entity ID]=MR.[Commission Entity ID] AND
                                PD.PROD_CAT_CD IN ('M','V','R') AND
                                ((MR.[Commission Calculation Method] <> 'P' AND PD.PROD_CAT_CD = 'M') OR
                                  MR.[Commission Calculation Method] = 'P') AND
                                SUBSB_COV_DUE_DT.DATE_VALUE BETWEEN MR.[Effective Date] AND MR.[Termination Date]
				AND DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
	                                CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' 
								   + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
	              )  BETWEEN MR.[Schedule Effective Date] AND MR.[Schedule Term Date]   

WHERE BF.DETAIL_LVL_CD = 'S'
      AND BD.BILL_LVL_CD IN ('S','T','I','B')
      AND BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%' 
      AND BILL_COMPNT_CD NOT LIKE 'A%'
      AND DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
					CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
	              ) =
           DATEADD(DD,-1,DATEADD(MM,1, -- END OF DUE DATE MONTH
						CAST((SUBSB_COV_DUE_DT.MONTH_NUMBER + '/01/' + SUBSB_COV_DUE_DT.YEAR_VALUE) AS DATETIME ))
	              )
 GROUP BY  BF.BILLENT_KEY,MD.MEM_KEY,PD.PROD_KEY,PLD.PLAN_KEY,CLS.CLASS_KEY
				 ,DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
	                        CAST((BLSB_INV_DT.MONTH_NUMBER + '/01/' 
						    + BLSB_INV_DT.YEAR_VALUE) AS DATETIME ))
						 )
) X
WHERE X.SUB_KEY = [PaidBasisBILLING_FACT].SUB_KEY
  AND X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
  AND X.PROD_KEY = [PaidBasisBILLING_FACT].PROD_KEY
  AND X.PLAN_KEY = [PaidBasisBILLING_FACT].PLAN_KEY
  AND X.CLASS_KEY = [PaidBasisBILLING_FACT].CLASS_KEY
  AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
Print 'PaidBasis Update Completed - Derive Commissions for CASE 2 .... ' + CONVERT(char(25),GetDate(),121)

-- Discretionary Commissions CASE 1
UPDATE [PaidBasisBILLING_FACT]
SET DiscretionaryCommission = X.DiscretionaryCommission
FROM 
(SELECT 
  DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
			CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
        ) AS PaidBasisReportDt,
 BF.BILLENT_KEY,
 PD.PROD_KEY,
 PLD.PLAN_KEY,
 CLS.CLASS_KEY,
 SUM(
	 ( ( SUB_PREM_AMT + DPNDT_PREM_AMT) * COALESCE(CR.[Commission Percentage],MR.[Commission Percentage],0) ) + 
	 ( ( SUB_CNT + 
	     
              CASE WHEN  COALESCE( CR.[Commission Calculation Method],MR.[Commission Calculation Method],'') = 'D'
	           THEN  DPNDT_CNT
	           ELSE  0
	      END
	    )
             * COALESCE(CR.[Commission Flat Amount],MR.[Commission Flat Amount],0 ) 
         )
    ) AS DiscretionaryCommission
 FROM 
 BILLING_FACT BF INNER JOIN
 DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
	AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
 DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
	AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
 PRODUCT_DIM PD  ON PD.PROD_KEY  = BF.PROD_KEY					INNER JOIN
 PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
 CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY INNER JOIN
 BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 				INNER JOIN
 BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY					
LEFT OUTER JOIN
 #COMMISSION_RATE CR ON 	BD.BILLENT_SRCKEY = CR.[Billing Entity Contrived Key] AND
 				PLD.CLASS_PLAN_ID = CR.[Plan ID] AND
				BLBL_DUE_DT.DATE_VALUE BETWEEN CR.[Effective Date] AND CR.[Termination Date]
				AND   DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
         					CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
				       ) BETWEEN CR.[Schedule Effective Date] AND CR.[Schedule Term Date]   
LEFT OUTER JOIN
 #COMMISSION_RATE MR ON 	BD.BILLENT_SRCKEY = MR.[Billing Entity Contrived Key] AND
 				MR.[Product Category] = 'MEDICAL'  AND
-- Added a join to take PLAN and making a join to CR on commission entity into consideration - SUNIL 
				PLD.CLASS_PLAN_ID = MR.[Plan ID] AND
				CR.[Commission Entity ID]=MR.[Commission Entity ID] AND
                                PD.PROD_CAT_CD IN ('M','V','R') AND
                                ((MR.[Commission Calculation Method] <> 'P' AND PD.PROD_CAT_CD = 'M') OR
                                  MR.[Commission Calculation Method] = 'P') AND
                                BLBL_DUE_DT.DATE_VALUE BETWEEN MR.[Effective Date] AND MR.[Termination Date]
 				AND   DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
         						CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
							 ) BETWEEN MR.[Schedule Effective Date] AND MR.[Schedule Term Date]    
 WHERE 
	   BF.DETAIL_LVL_CD = 'C'
       AND BD.BILL_LVL_CD IN ('S','T','I','B')
       AND BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%'
       AND BILL_COMPNT_CD NOT LIKE 'A%'
       AND BLBL_DUE_DT.DATE_VALUE <= DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
			CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
        ) --BLCT_INVOICE_DTM
       AND BLD.BILL_CONTR_SRC_CD = 'D'
 GROUP BY DATEADD(DD,-1,DATEADD(MM,1, -- END OF INV_DT MONTH
				CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
				) ,
 BF.BILLENT_KEY,
 PD.PROD_KEY,
 CLS.CLASS_KEY,
 PLD.PLAN_KEY
) X 
WHERE X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
  AND X.PROD_KEY = [PaidBasisBILLING_FACT].PROD_KEY
  AND X.PLAN_KEY = [PaidBasisBILLING_FACT].PLAN_KEY
  AND X.CLASS_KEY = [PaidBasisBILLING_FACT].CLASS_KEY
  AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
Print 'PaidBasis Update Completed - Discretionary Commissions CASE 1 .... ' + CONVERT(char(25),GetDate(),121)

--Discretionary Commissions CASE 2
UPDATE [PaidBasisBILLING_FACT]
SET DiscretionaryCommission = PaidBasisBILLING_FACT.DiscretionaryCommission + X.DiscretionaryCommission
FROM 
(SELECT 
-- Modified the PaidBasisReportDt expression to bucket into the correct month from MM,1 to MM,2 - Sunil 04/17/2008 
  DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
			CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
        ) AS PaidBasisReportDt,
 BF.BILLENT_KEY,
 PD.PROD_KEY,
 PLD.PLAN_KEY,
 CLS.CLASS_KEY,
 SUM(
	 ( ( SUB_PREM_AMT + DPNDT_PREM_AMT) * COALESCE(CR.[Commission Percentage],MR.[Commission Percentage],0) ) + 
	 ( ( SUB_CNT + 
	     
              CASE WHEN  COALESCE( CR.[Commission Calculation Method],MR.[Commission Calculation Method],'') = 'D'
	           THEN  DPNDT_CNT
	           ELSE  0
	      END
	    )
             * COALESCE(CR.[Commission Flat Amount],MR.[Commission Flat Amount],0 ) 
         )
    ) AS DiscretionaryCommission

FROM
 BILLING_FACT BF INNER JOIN
 DATE_DIM BLBL_DUE_DT ON BF.COV_DUE_DT_KEY = BLBL_DUE_DT.DT_KEY 	
	AND BLBL_DUE_DT.DT_KEY > 17530131 AND BLBL_DUE_DT.DT_KEY < 21991201 INNER JOIN 
 DATE_DIM BLCT_INV_DT ON BF.INV_DT_KEY	= BLCT_INV_DT.DT_KEY 
	AND BLCT_INV_DT.DT_KEY > 17530131 AND BLCT_INV_DT.DT_KEY < 21991201 INNER JOIN
 PRODUCT_DIM PD  ON PD.PROD_KEY  = BF.PROD_KEY					INNER JOIN
 PLAN_DIM    PLD ON BF.PLAN_KEY  = PLD.PLAN_KEY 				INNER JOIN
 CLASS_DIM   CLS ON BF.CLASS_KEY = CLS.CLASS_KEY INNER JOIN
 BILLENT_DIM BD  ON BD.BILLENT_KEY = BF.BILLENT_KEY 				INNER JOIN
 BILLING_DIM BLD ON BF.BILL_KEY=BLD.BILL_KEY					
LEFT OUTER JOIN
 #COMMISSION_RATE CR ON 	BD.BILLENT_SRCKEY = CR.[Billing Entity Contrived Key] AND
 				PLD.CLASS_PLAN_ID = CR.[Plan ID] AND
				BLBL_DUE_DT.DATE_VALUE BETWEEN CR.[Effective Date] AND CR.[Termination Date]
				AND   DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
								CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
        					 ) BETWEEN CR.[Schedule Effective Date] AND CR.[Schedule Term Date]
LEFT OUTER JOIN
#COMMISSION_RATE MR ON 	BD.BILLENT_SRCKEY = MR.[Billing Entity Contrived Key] AND
 				MR.[Product Category] = 'MEDICAL'  AND
-- Added a join to take PLAN and making a join to CR on commission entity into consideration - SUNIL 
				PLD.CLASS_PLAN_ID = MR.[Plan ID] AND
				CR.[Commission Entity ID]=MR.[Commission Entity ID] AND
                                PD.PROD_CAT_CD IN ('M','V','R') AND
                                ((MR.[Commission Calculation Method] <> 'P' AND PD.PROD_CAT_CD = 'M') OR
                                  MR.[Commission Calculation Method] = 'P') AND
                                BLBL_DUE_DT.DATE_VALUE BETWEEN MR.[Effective Date] AND MR.[Termination Date]
				AND   DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
									CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
        					 ) BETWEEN MR.[Schedule Effective Date] AND MR.[Schedule Term Date]
 WHERE  BF.DETAIL_LVL_CD = 'C'
       AND BD.BILL_LVL_CD IN ('S','T','I','B')
       AND BLD.BILL_CONTR_SRC_CD = 'D'
       AND BILL_COMPNT_CD NOT LIKE 'HSA%' AND BILL_COMPNT_CD NOT LIKE 'LEP%'
       AND BILL_COMPNT_CD NOT LIKE 'A%'
       AND DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
							CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
	              ) =
           DATEADD(DD,-1,DATEADD(MM,1, -- END OF DUE DATE MONTH
						CAST((BLBL_DUE_DT.MONTH_NUMBER + '/01/' + BLBL_DUE_DT.YEAR_VALUE) AS DATETIME ))
				  )
 GROUP BY DATEADD(DD,-1,DATEADD(MM,2, -- END OF INV_DT MONTH
					CAST((BLCT_INV_DT.MONTH_NUMBER + '/01/' + BLCT_INV_DT.YEAR_VALUE) AS DATETIME ))
				  ) ,
 BF.BILLENT_KEY,
 PD.PROD_KEY,
 PLD.PLAN_KEY,
 CLS.CLASS_KEY
) X
WHERE X.BILLENT_KEY = [PaidBasisBILLING_FACT].BILLENT_KEY
  AND X.PROD_KEY = [PaidBasisBILLING_FACT].PROD_KEY
  AND X.PLAN_KEY = [PaidBasisBILLING_FACT].PLAN_KEY
  AND X.CLASS_KEY = [PaidBasisBILLING_FACT].CLASS_KEY
  AND X.PaidBasisReportDt = [PaidBasisBILLING_FACT].PaidBasisReportDt
Print 'PaidBasis Update Completed - Discretionary Commissions CASE 2 .... ' + CONVERT(char(25),GetDate(),121)

-- end of miracle

------------------------------------------------------------------------------------------

-- Creating Temp Table to Update CurrentCommission (Subscriber + Discretionary)
-- Added 3/20/2013 JEP
SELECT 
	BILLENT_KEY
	,PaidBasisReportDt
	,SUM(ISNULL(SubscriberCommission,0)) AS SUM_SubscriberCommission
	,SUM(ISNULL(DiscretionaryCommission,0)) AS SUM_DiscretionaryCommission
	,SUM(ISNULL(SubscriberCommission,0)) + SUM(ISNULL(DiscretionaryCommission,0)) AS CurrentCommission
INTO
	#CURRCOMM
FROM 
	dbo.PaidBasisBILLING_FACT
GROUP BY 
	BILLENT_KEY,
	PaidBasisReportDt

CREATE INDEX IX1_CURRCOMM ON #CURRCOMM (BILLENT_KEY,PaidBasisReportDt)

Print 'PaidBasis Process Completed - Creating Temp Table to Update CurrentCommission .... ' + CONVERT(char(25),GetDate(),121)

UPDATE dbo.PaidBasisBILLING_FACT
SET CurrentCommission = X.CurrentCommission 
FROM
	#CURRCOMM AS X
--(SELECT SUM(SubscriberCommission) AS CurrentCommission,
--  BILLENT_KEY,
--PaidBasisReportDt
--FROM dbo.PaidBasisBILLING_FACT
--GROUP BY BILLENT_KEY,
--PaidBasisReportDt) X
WHERE 
	X.BILLENT_KEY = dbo.PaidBasisBILLING_FACT.BILLENT_KEY 
	AND X.PaidBasisReportDt = dbo.PaidBasisBILLING_FACT.PaidBasisReportDt
Drop Table #CURRCOMM
Print 'PaidBasis Update Completed - Assessing Current Commissions .... ' + CONVERT(char(25),GetDate(),121)

-- Commission part ends here

PRINT '------------------------------------------------------------------------'
PRINT 'Finished the Commissions calculation on Paid Basis'
PRINT getdate()
PRINT '------------------------------------------------------------------------'

------------------------
-- Short term Medical coverage, allocated to each day of coverage
------------------------

DELETE FROM 
 dbo.PaidBasisBILLING_FACT
WHERE
[PaidBasisSUBSB_SUB_PREM_AMT] 		= 0 AND
[PaidBasisSUBSB_DPNDT_PREM_AMT] 	= 0 AND
[PaidBasisSUBSB_SUB_CNT] 		= 0 AND
[PaidBasisSUBSB_DPNDT_CNT] 		= 0 AND
[PaidBasisDiscretionarySUB_CNT] 	= 0 AND
[PaidBasisDiscretionaryDPNDT_CNT] 	= 0 AND
[PaidBasisDiscretionarySUB_PREM_AMT] 	= 0 AND
[PaidBasisDiscretionaryDPNDT_PREM_AMT] 	= 0 AND
L1Fees 					= 0 AND
FeesAndDiscounts 			= 0 AND
HSAFees 				= 0 AND
HSADiscretionaryFees 			= 0 AND
PreviousBalanceForward 			= 0 AND
CurrentCashAdjustments 			= 0 AND
CurrentCashReceipts 			= 0 AND
CurrentEndingBalance 			= 0 AND
CurrentBillings 			= 0 AND
HSA_SUBSB_SUB_CNT 			= 0 AND
HSA_SUBSB_DPNDT_CNT 			= 0 AND
HSA_SUBSB_SUB_PREM_AMT 			= 0 AND
HSA_SUBSB_DPNDT_PREM_AMT 		= 0 AND
[SubscriberCommission] 			= 0 AND
[CurrentCommission] 			= 0 AND
[DiscretionaryCommission] 		= 0 

Print 'PaidBasis Process Completed - Delete of nonconsequential records .... ' + CONVERT(char(25),GetDate(),121)

DROP TABLE #COMMISSION_RATE
DROP TABLE #RCPT_PMT_SEQ_RANK
DROP TABLE #history
DROP TABLE #history_total
DROP TABLE #BE_PaidBasisBILLING_FACT
DROP TABLE #Seed1_PaidBasisBILLING_FACT
DROP TABLE #Seed2_PaidBasisBILLING_FACT

--SELECT CCI_PaidBasisBILLING_FACT_StartCreateTime = GetDate();
CREATE CLUSTERED COLUMNSTORE INDEX CCI_PaidBasisBILLING_FACT ON [dbo].[PaidBasisBILLING_FACT];   
--SELECT CCI_PaidBasisBILLING_FACT_EndCreateTime = GetDate();


PRINT '------------------------------------------------------------------------'
PRINT 'Paid Basis loading COMPLETED' 
PRINT getdate()
PRINT '------------------------------------------------------------------------'


GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = object_id(N'[dbo].spPaidBasis') and type in ('P') )
	PRINT '<<< CREATED PROCEDURE dbo.spPaidBasis >>>'
ELSE
	PRINT '<<< FAILED TO CREATE PROCEDURE dbo.spPaidBasis >>>'
GO



