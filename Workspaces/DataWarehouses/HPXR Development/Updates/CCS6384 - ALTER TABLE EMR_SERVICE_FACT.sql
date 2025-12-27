USE HPXR
GO 
/*****************************************************
Created on: 01/13/2017
Created by: Kelsang Milob
Purpose:	Add columns to EMR_SERVICE_FACT for Rx
*****************************************************/

IF NOT EXISTS
(
	select c.name from sys.columns c join sys.tables t on c.object_id = t.object_id
	where t.name = 'EMR_SERVICE_FACT' 
	and c.name = 'DRUG_KEY'
)
	BEGIN

	-----------------------------------------------
	-- Create column not null with default
	-- to populate zero values for existing data
	-----------------------------------------------
	ALTER TABLE [dbo].[EMR_SERVICE_FACT]
	ADD DRUG_KEY INT CONSTRAINT TEMP_EMR_SERVICE_FACT DEFAULT(0)  NOT NULL

	-----------------------------------------------------
	-- Drop the default constraint - not longer needed
	----------------------------------------------------

	ALTER TABLE [dbo].[EMR_SERVICE_FACT] DROP CONSTRAINT [TEMP_EMR_SERVICE_FACT]

	-----------------------------------------------------
	-- Create the foreign key to DRUG_DIM
	----------------------------------------------------
	ALTER TABLE [dbo].[EMR_SERVICE_FACT]  WITH CHECK ADD  CONSTRAINT [EMR_SERVICE_FACT_FK21] FOREIGN KEY([DRUG_KEY])
	REFERENCES [dbo].[DRUG_DIM] ([DRUG_KEY])


	ALTER TABLE [dbo].[EMR_SERVICE_FACT] CHECK CONSTRAINT [EMR_SERVICE_FACT_FK21]


END

IF NOT EXISTS
(
	select c.name from sys.columns c join sys.tables t on c.object_id = t.object_id
	where t.name = 'EMR_SERVICE_FACT' 
	and c.name = 'NDC_UNITS'
)
	ALTER TABLE [dbo].[EMR_SERVICE_FACT]
	ADD NDC_UNITS DEC(10,2)

IF NOT EXISTS
(
	select c.name from sys.columns c join sys.tables t on c.object_id = t.object_id
	where t.name = 'EMR_SERVICE_FACT' 
	and c.name = 'NDC_DAYS_SUPPLY'
)
	ALTER TABLE [dbo].[EMR_SERVICE_FACT]
	ADD NDC_DAYS_SUPPLY DEC(10,2)


IF NOT EXISTS
(
	select df.name
	from sys.columns c 
	join sys.tables t 
		on c.object_id = t.object_id
	join sys.default_constraints df
		on df.parent_object_id = c.object_id
		and df.parent_column_id = c.column_id
	where t.name = 'EMR_SERVICE_FACT' 
	and c.name = 'DRUG_KEY'
	and df.name = 'DF_EMR_SERVICE_FACT_DRUG_KEY'
)
ALTER TABLE EMR_SERVICE_FACT
ADD CONSTRAINT DF_EMR_SERVICE_FACT_DRUG_KEY
DEFAULT (0) FOR DRUG_KEY

--ALTER TABLE [dbo].[EMR_SERVICE_FACT] DROP CONSTRAINT [TEMP_EMR_SERVICE_FACT]
--GO

--ALTER TABLE [dbo].[EMR_SERVICE_FACT] DROP CONSTRAINT [EMR_SERVICE_FACT_FK21]
--GO

--ALTER TABLE [dbo].[EMR_SERVICE_FACT]
--DROP COLUMN DRUG_KEY 
