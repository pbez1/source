/*

Script:  
Created Date: 12/20/2016
Created By:  Jody Pilsworth

Modifications:
Date		Developer	Change
---------------------------------------------------------------------------
12/20/2016	JEP			Created

*/


USE HPXR
GO

-- Saving off old table
--Select *
--Into stage.CMS_MMR_Backup20161220
--From [stage].[CMS_MMR];
--GO

-- Adding new column
ALTER TABLE [stage].[CMS_MMR]
ADD MTM_ADDON_AMT varchar(10) Null; 
GO

UPDATE [stage].[CMS_MMR]
SET [MSA_PART_A_DEP_AMT] = NULL
WHERE RUN_DATE >= '20160312';

UPDATE [stage].[CMS_MMR]
SET [MSA_PART_B_DEP_AMT] = NULL
WHERE RUN_DATE >= '20160312';


/*

-- Checking old mapping:
Select [RUN_DATE],[MSA_PART_A_DEP_AMT],[MSA_PART_B_DEP_AMT],Count(*)
From HPXR.[stage].[CMS_MMR]
Group By [RUN_DATE],[MSA_PART_A_DEP_AMT],[MSA_PART_B_DEP_AMT]
Order By [RUN_DATE]

-- No data for these fields was ever loadedfrom past files!

-- Checking Load
Select [MTM_ADDON_AMT],Count(*)
From HPXR.[stage].[CMS_MMR]
Group By [MTM_ADDON_AMT]


*/
