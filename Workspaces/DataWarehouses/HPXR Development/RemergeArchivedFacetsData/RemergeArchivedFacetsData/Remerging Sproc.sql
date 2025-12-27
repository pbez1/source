USE [admin]
GO

/****** Object:  StoredProcedure [dbo].[sp_ReunifyFacetsArchiveData]    Script Date: 3/13/2020 11:10:17 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		Bill Vernon
-- Create date: 1/24/2020
-- Description:	Remerges the data in the archived Facets table back into the live Facets table.
--				Drops all indexes and triggers on the live Facets table before copying the data from the archive table.
-- =============================================
CREATE PROCEDURE [dbo].[sp_ReunifyFacetsArchiveData]
	@SourceSchema SYSNAME,
	@TargetSchema SYSNAME,
	@SourceTable SYSNAME,
	@TargetTable SYSNAME,
	@OnlyPrintScripts BIT = 0
AS
BEGIN

	SET XACT_ABORT ON

	SET NOCOUNT ON

	-- VALIDATE INPUTS

	-- use these variables which will hold the validated parameter values
	-- in order to avoid SQL injection in the dynamic SQL
	DECLARE @ValidatedSourceSchema SYSNAME
	DECLARE @ValidatedTargetSchema SYSNAME
	DECLARE @ValidatedSourceTable SYSNAME
	DECLARE @ValidatedTargetTable SYSNAME

	SELECT
		@ValidatedSourceSchema = TABLE_SCHEMA,
		@ValidatedSourceTable = TABLE_NAME
	FROM FACETSar.INFORMATION_SCHEMA.TABLES
	WHERE 
		TABLE_SCHEMA = @SourceSchema
		AND TABLE_NAME = @SourceTable

	IF @ValidatedSourceSchema IS NULL OR @ValidatedSourceTable IS NULL
		THROW 50000, 'Cannot find the specified source table', 1

	SELECT
		@ValidatedTargetSchema = TABLE_SCHEMA,
		@ValidatedTargetTable = TABLE_NAME
	FROM FACETS.INFORMATION_SCHEMA.TABLES
	WHERE 
		TABLE_SCHEMA = @TargetSchema
		AND TABLE_NAME = @TargetTable

	IF @ValidatedTargetSchema IS NULL OR @ValidatedTargetTable IS NULL
		THROW 50000, 'Invalid source or target table supplied as parameters', 1

	-- set these to null in case they're accidentally used in the dynamic SQL later
	SET @SourceSchema = NULL
	SET @TargetSchema = NULL
	SET @SourceTable = NULL
	SET @TargetTable = NULL



	-- COMPARE SOURCE AND TARGET TABLE SCHEMAS

	IF EXISTS
	(
		SELECT 1
		FROM 
		(
			SELECT *
			FROM FACETS.INFORMATION_SCHEMA.COLUMNS C
			WHERE
				C.TABLE_SCHEMA = @ValidatedTargetSchema
				AND C.TABLE_NAME = @ValidatedTargetTable
		) S
		LEFT OUTER JOIN 
		(
			SELECT *
			FROM FACETSar.INFORMATION_SCHEMA.COLUMNS C
			WHERE
				C.TABLE_SCHEMA = @ValidatedSourceSchema
				AND C.TABLE_NAME = @ValidatedSourceTable
		) T
			ON S.COLUMN_NAME = T.COLUMN_NAME
			AND ISNULL(NULLIF(S.IS_NULLABLE, T.IS_NULLABLE), NULLIF(T.IS_NULLABLE, S.IS_NULLABLE)) IS NULL
			AND ISNULL(NULLIF(S.DATA_TYPE, T.DATA_TYPE), NULLIF(T.DATA_TYPE, S.DATA_TYPE)) IS NULL
			AND ISNULL(NULLIF(S.CHARACTER_MAXIMUM_LENGTH, T.CHARACTER_MAXIMUM_LENGTH), NULLIF(T.CHARACTER_MAXIMUM_LENGTH, S.CHARACTER_MAXIMUM_LENGTH)) IS NULL
			AND ISNULL(NULLIF(S.CHARACTER_OCTET_LENGTH, T.CHARACTER_OCTET_LENGTH), NULLIF(T.CHARACTER_OCTET_LENGTH, S.CHARACTER_OCTET_LENGTH)) IS NULL
			AND ISNULL(NULLIF(S.NUMERIC_PRECISION, T.NUMERIC_PRECISION), NULLIF(T.NUMERIC_PRECISION, S.NUMERIC_PRECISION)) IS NULL
			AND ISNULL(NULLIF(S.NUMERIC_PRECISION_RADIX, T.NUMERIC_PRECISION_RADIX), NULLIF(T.NUMERIC_PRECISION_RADIX, S.NUMERIC_PRECISION_RADIX)) IS NULL
			AND ISNULL(NULLIF(S.NUMERIC_SCALE, T.NUMERIC_SCALE), NULLIF(T.NUMERIC_SCALE, S.NUMERIC_SCALE)) IS NULL
			AND ISNULL(NULLIF(S.DATETIME_PRECISION, T.DATETIME_PRECISION), NULLIF(T.DATETIME_PRECISION, S.DATETIME_PRECISION)) IS NULL
			AND ISNULL(NULLIF(S.CHARACTER_SET_CATALOG, T.CHARACTER_SET_CATALOG), NULLIF(T.CHARACTER_SET_CATALOG, S.CHARACTER_SET_CATALOG)) IS NULL
			AND ISNULL(NULLIF(S.CHARACTER_SET_SCHEMA, T.CHARACTER_SET_SCHEMA), NULLIF(T.CHARACTER_SET_SCHEMA, S.CHARACTER_SET_SCHEMA)) IS NULL
			AND ISNULL(NULLIF(S.CHARACTER_SET_NAME, T.CHARACTER_SET_NAME), NULLIF(T.CHARACTER_SET_NAME, S.CHARACTER_SET_NAME)) IS NULL
			AND ISNULL(NULLIF(S.COLLATION_CATALOG, T.COLLATION_CATALOG), NULLIF(T.COLLATION_CATALOG, S.COLLATION_CATALOG)) IS NULL
			AND ISNULL(NULLIF(S.COLLATION_SCHEMA, T.COLLATION_SCHEMA), NULLIF(T.COLLATION_SCHEMA, S.COLLATION_SCHEMA)) IS NULL
			AND ISNULL(NULLIF(S.COLLATION_NAME, T.COLLATION_NAME), NULLIF(T.COLLATION_NAME, S.COLLATION_NAME)) IS NULL
		WHERE T.COLUMN_NAME IS NULL
	) 
	THROW 50000, 'There are column level schema differences between the FACETS and FACETSar tables', 1



	-- DEFINE SCRIPT TEMPLATES

	DECLARE @DropPrimaryKeyTemplate NVARCHAR(MAX) =
	'ALTER TABLE [@SchemaName].[@TableName] DROP CONSTRAINT [@PrimaryKeyName]'

	DECLARE @DropNonclusteredIndexTemplate NVARCHAR(MAX) =
	'DROP INDEX [@IndexName] ON [@SchemaName].[@TableName]'

	DECLARE @DropClusteredIndexTemplate NVARCHAR(MAX) = 
	'DROP INDEX [@IndexName] ON [@SchemaName].[@TableName] WITH (ONLINE = OFF)'

	DECLARE @DropTriggerTemplate NVARCHAR(MAX) = 
	'DROP TRIGGER [@SchemaName].[@TriggerName]'

	DECLARE @InsertScriptTemplate NVARCHAR(MAX) =
	'INSERT INTO [@TargetSchema].[@TargetTable] WITH (TABLOCK) (@ColumnList)
	SELECT @ColumnList
	FROM FACETSar.[@SourceSchema].[@SourceTable];
	
	UPDATE STATISTICS [@TargetSchema].[@TargetTable]'

	DECLARE @DropPrimaryKeyScript NVARCHAR(MAX)

	-- Drop PK constraint
	SELECT @DropPrimaryKeyScript =
		REPLACE(
			REPLACE(
				REPLACE(
					@DropPrimaryKeyTemplate, 
					'@SchemaName', 
					S.[name]
				),
				'@TableName',
				T.[name]
			),
			'@PrimaryKeyName',
			C.[name]
		)
	FROM FACETS.sys.tables T
		INNER JOIN FACETS.sys.schemas S
			ON T.schema_id = S.schema_id
		INNER JOIN FACETS.sys.key_constraints C
			ON C.parent_object_id = T.object_id
	WHERE 
		T.[name] = @ValidatedTargetTable
		AND S.[name] = @ValidatedTargetSchema
		AND C.[type] = 'PK'

	-- DROP PRIMARY KEY

	PRINT @DropPrimaryKeyScript

	IF @OnlyPrintScripts = 0 AND @DropPrimaryKeyScript IS NOT NULL
	BEGIN

		EXEC FACETS.dbo.sp_executesql @stmt = @DropPrimaryKeyScript

	END

	-- GET INDEXES TO DROP

	DROP TABLE IF EXISTS #DropIndexScripts

	;WITH IndexInfo AS
	(
		SELECT 
			S.[name] AS SchemaName,
			T.[name] AS TableName,
			I.[name] AS IndexName,
			IIF(I.[type_desc] = 'CLUSTERED', 1, 0) AS IsClusteredIndex
		FROM FACETS.sys.indexes I
			INNER JOIN FACETS.sys.tables T
				ON I.object_id = T.object_id
			INNER JOIN FACETS.sys.schemas S
				ON T.schema_id = S.schema_id
		WHERE 
			S.[name] = @ValidatedTargetSchema
			AND T.[name] = @ValidatedTargetTable
			AND I.is_primary_key = 0
	)

	-- generate index dropping scripts
	SELECT
		*,
		REPLACE(
			REPLACE(
				REPLACE(
					IIF(IsClusteredIndex = 1, @DropClusteredIndexTemplate, @DropNonclusteredIndexTemplate),
					'@SchemaName', 
					SchemaName
				),
				'@TableName',
				TableName
			),
			'@IndexName',
			IndexName
		) AS DropIndexScript
	INTO #DropIndexScripts
	FROM IndexInfo

-- DROP INDEXES

	DECLARE @DropIndexScript NVARCHAR(MAX)

	DECLARE DropIndexScriptCursor CURSOR FOR
	SELECT DropIndexScript
	FROM #DropIndexScripts

	OPEN DropIndexScriptCursor

	FETCH NEXT
	FROM DropIndexScriptCursor
	INTO @DropIndexScript

	WHILE @@FETCH_STATUS = 0
	BEGIN

		PRINT @DropIndexScript

		IF @OnlyPrintScripts = 0
		BEGIN

			EXEC FACETS.dbo.sp_executesql @stmt = @DropIndexScript

		END

		FETCH NEXT
		FROM DropIndexScriptCursor
		INTO @DropIndexScript

	END

	CLOSE DropIndexScriptCursor

	DEALLOCATE DropIndexScriptCursor

	DROP TABLE #DropIndexScripts

	-- GET TRIGGERS TO DROP

	DROP TABLE IF EXISTS #DropTriggerScripts

	;WITH TriggerInfo AS
	(
		SELECT 
			S.[name] SchemaName,
			TR.[name] AS TriggerName
		FROM FACETS.sys.triggers TR
			INNER JOIN FACETS.sys.tables TB
				ON TR.parent_id = TB.object_id
			INNER JOIN FACETS.sys.schemas S
				ON TB.schema_id = S.schema_id
		WHERE 
			S.[name] = @ValidatedTargetSchema
			AND TB.[name] = @ValidatedTargetTable
	)

	-- create trigger dropping scripts
	SELECT
		REPLACE(
			REPLACE(
				@DropTriggerTemplate, 
				'@SchemaName', 
				SchemaName),
			'@TriggerName', 
			TriggerName
		) AS DropTriggerScript
	INTO #DropTriggerScripts
	FROM TriggerInfo

	-- DROP TRIGGERS

	DECLARE @DropTriggerScript NVARCHAR(MAX)

	DECLARE DropTriggerScriptCursor CURSOR FOR
	SELECT DropTriggerScript
	FROM #DropTriggerScripts

	OPEN DropTriggerScriptCursor

	FETCH NEXT
	FROM DropTriggerScriptCursor
	INTO @DropTriggerScript

	WHILE @@FETCH_STATUS = 0
	BEGIN

		PRINT @DropTriggerScript

		IF @OnlyPrintScripts = 0
		BEGIN

			EXEC FACETS.dbo.sp_executesql @stmt = @DropTriggerScript

		END


		FETCH NEXT
		FROM DropTriggerScriptCursor
		INTO @DropTriggerScript

	END

	CLOSE DropTriggerScriptCursor

	DEALLOCATE DropTriggerScriptCursor

	DROP TABLE #DropTriggerScripts
	
	-- GENERATE INSERT STATEMENT

	DECLARE @InsertScript NVARCHAR(MAX)

	DROP TABLE IF EXISTS #InsertScript

	;WITH ColumnData AS
	(
		SELECT 
			TABLE_NAME, 
			TABLE_SCHEMA,
			COLUMN_NAME, 
			ORDINAL_POSITION
		FROM FACETS.INFORMATION_SCHEMA.COLUMNS
		WHERE 
			TABLE_SCHEMA = @ValidatedTargetSchema
			AND TABLE_NAME = @ValidatedTargetTable
	),

	GetColumnLists AS
	(
		SELECT DISTINCT
			TABLE_NAME,
			TABLE_SCHEMA,
			STUFF(
			(
				SELECT 
					',[' + COLUMN_NAME + ']' 
				FROM ColumnData B
				WHERE A.TABLE_NAME = B.TABLE_NAME
				ORDER BY ORDINAL_POSITION
				FOR XML PATH ('')
			), 1, 1, '') AS ColumnList
		FROM ColumnData A
	)

	SELECT
		REPLACE(
			REPLACE(
				REPLACE(
					REPLACE(
						REPLACE(
							@InsertScriptTemplate, 
							'@TargetSchema',
							TABLE_SCHEMA
						),
						'@SourceSchema',
						@ValidatedSourceSchema
					),
					'@SourceTable',
					@ValidatedSourceTable
				),
				'@TargetTable',
				TABLE_NAME
			),
			'@ColumnList',
			ColumnList
		) AS InsertScript
	INTO #InsertScripts
	FROM GetColumnLists

	IF (SELECT COUNT(*) FROM #InsertScripts) > 1
		THROW 50000, 'More than 1 insert script was created', 1

	-- TRANSFER DATA

	SELECT TOP 1 @InsertScript = InsertScript 
	FROM #InsertScripts

	DROP TABLE #InsertScripts

	PRINT @InsertScript

	IF @OnlyPrintScripts = 0
	BEGIN

		EXEC FACETS.dbo.sp_executesql @stmt = @InsertScript

	END

END
GO


