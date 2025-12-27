USE HPXR_STAGE
GO

IF NOT EXISTS
(
	select c.name 
	from sys.columns c 
	join sys.tables t 
		on c.object_id = t.object_id
	join sys.schemas s
		on t.schema_id = s.schema_id
	where t.name = 'EMR_GENERIC' 
	and c.name = 'NDC'
	and s.name = 'stage'
)
	ALTER TABLE [stage].[EMR_GENERIC]
	ADD NDC VARCHAR(20)

IF NOT EXISTS
(
	select c.name 
	from sys.columns c 
	join sys.tables t 
		on c.object_id = t.object_id
	join sys.schemas s
		on t.schema_id = s.schema_id
	where t.name = 'EMR_GENERIC' 
	and c.name = 'NDCUnits'
	and s.name = 'stage'
)
	ALTER TABLE [stage].[EMR_GENERIC]
	ADD NDCUnits DEC(10,2)

IF NOT EXISTS
(
	select c.name 
	from sys.columns c 
	join sys.tables t 
		on c.object_id = t.object_id
	join sys.schemas s
		on t.schema_id = s.schema_id
	where t.name = 'EMR_GENERIC' 
	and c.name = 'NDCDaysSupply'
	and s.name = 'stage'
)
	ALTER TABLE [stage].[EMR_GENERIC]
	ADD NDCDaysSupply DEC(10,2)