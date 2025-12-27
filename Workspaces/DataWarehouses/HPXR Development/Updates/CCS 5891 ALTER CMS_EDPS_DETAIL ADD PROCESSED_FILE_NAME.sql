USE HPXR
GO
/*******************************************
KM added 8/17/2016 to capture the filename
without the full path. Used by the SSIS
Check_For_Loaded_Files package. The package
creates a new file list for informatica
that only has files that have not been 
loaded
********************************************/
ALTER TABLE [stage].[CMS_EDPS_DETAIL]
ADD [PROCESSED_FILE_NAME] VARCHAR(100) NULL