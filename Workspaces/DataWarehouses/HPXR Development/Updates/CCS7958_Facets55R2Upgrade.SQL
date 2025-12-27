/*

Created Date: 6/5/2018
Created By:  Jody Pilsworth

Purpose: Facets 5.5R2 Upgrade Steps

Deployment Steps:
1. Update impacted Infa Facets dbo/audit sources and stage objects
2. Deploy Schema changes and updates (this script)
3. Revalidate all impacted ETL objects in Repository Mgr (use query)
4. Deploy ETL updates


Modifications:
Date		Developer	Change
---------------------------------------------------------------------------
06/05/2018	JEP			Created

*/


USE HPXR
GO



ALTER TABLE [stage].[CMC_CLEB_EOB_AMTS]
	DROP COLUMN 
		[CLEB_MEAC_AMT1]
		,[CLEB_MEAC_AMT2]
		,[CLEB_FAAC_AMT1]
		,[CLEB_FAAC_AMT2]
		,[CLEB_FAAC_CTR1]
		,[CLEB_LOCK_TOKEN]
GO

ALTER TABLE [stage].[CMC_CLEB_EOB_AMTS]
	ADD
		[CLEB_MATX_AMT1] [money] NULL,
		[CLEB_MATX_AMT2] [money] NULL,
		[CLEB_FATX_AMT1] [money] NULL,
		[CLEB_FATX_AMT2] [money] NULL,
		[CLEB_FATX_CTR1] [numeric](13, 2) NULL,
		[CLEB_LOCK_TOKEN] [smallint] NULL,
		[CLEB_FATX_CTR2_NVL] [numeric](13, 2) NULL,
		[CLEB_MATX_CTR1_NVL] [numeric](13, 2) NULL,
		[CLEB_MATX_CTR2_NVL] [numeric](13, 2) NULL,
		[CLEB_FATX_PERSONS_NVL] [smallint] NULL
GO