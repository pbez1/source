/**************************************************************************************************
Created on: 2/28/2016
Created by: Kelsang Milob
Purpose:	Add a flag to track records that are ready to load into the EMR model (ReadyforEMR). 
			Add an incremented Primary Key that will be used as the EMR_SERVICE_FACT RECORD_NUM.
			This ensures that the ETL process will not update any OPTUM HQPAF rows but will 
			treat each row as unique.

			This will also allow for OPTUM HQPAF interim files to be loaded into the staging table
			but have the ETL process only pick up final files for load into the EMR model.
			ReadyforEMR = 1 -- Load to EMR
			ReadyforEMR = 0 -- Don't load to EMR
			needed for OPTUM HQPAF because they sent a final file to replace any data we already
			loaded for 2016. Rather than do an actual delete that cannot be recovered if needed
			this flag was added to flag virtual deletes. Those are filtered out in wEMR_SERVICE_FACT 
****************************************************************************************************/
USE HPXR_STAGE
GO

IF NOT EXISTS(
		SELECT *
		FROM sys.tables t
		JOIN sys.columns c
		ON t.object_id = c.object_id
		JOIN sys.schemas s
		on t.schema_id = s.schema_id
		WHERE t.name = 'OPTUM_HQPAF'
		AND c.name = 'ReadyforEMR'
		AND s.name = 'stage'
	)
ALTER TABLE stage.OPTUM_HQPAF
ADD ReadyforEMR INT CONSTRAINT DF_OPTUM_HQPAF_ReadyforEMR DEFAULT(0) NOT NULL


IF NOT EXISTS(
		SELECT *
		FROM sys.tables t
		JOIN sys.columns c
		ON t.object_id = c.object_id
		JOIN sys.schemas s
		on t.schema_id = s.schema_id
		WHERE t.name = 'OPTUM_HQPAF'
		AND c.name = 'OPTUM_HQPAF_KEY'
		AND s.name = 'stage'
	)
BEGIN
	ALTER TABLE stage.OPTUM_HQPAF
	ADD OPTUM_HQPAF_KEY INT IDENTITY(1,1) NOT NULL

	ALTER TABLE stage.OPTUM_HQPAF
	ADD CONSTRAINT PK_OPTUM_HQPAF
	PRIMARY KEY CLUSTERED(OPTUM_HQPAF_KEY)

END



