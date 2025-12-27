
/*

Script: CCS3045_AltegraExtractUpdates.SQL
Developer:  Jody Pilsworth
Date:  2/6/2014

Purpose:  Script to update the HPXR table housing the Altegra Claims Extract data sent 1X monthly

Change Log:
02/06/2014	JEP	Created;
				Dropping AK due to request from Andy Beckham so they can reload files;
				Added 3 new fields
*/

Use HPXR
GO

-- Dropping AK Index 
IF EXISTS (SELECT name from sys.indexes WHERE name = N'AK_ALTEGRA_EXTRACT_FILE_EXTRACT_FILE_NAME')
    DROP INDEX AK_ALTEGRA_EXTRACT_FILE_EXTRACT_FILE_NAME ON dbo.ALTEGRA_EXTRACT_FILE;
GO

ALTER TABLE dbo.ALTEGRA_EXTRACT_CLAIM
ADD AUX_TYPE VARCHAR(2) NULL
GO

ALTER TABLE dbo.ALTEGRA_EXTRACT_CLAIM
ADD CLINICAL_SETTING_FLAG CHAR(1) NULL
GO

ALTER TABLE dbo.ALTEGRA_EXTRACT_CLAIM
ADD ANNUAL_WELLNESS_VISIT_FLAG CHAR(1) NULL
GO



