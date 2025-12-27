USE [admin]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_CreateFacetsUnifyingViews]
AS
BEGIN

	SET NOCOUNT ON;

	DECLARE @message VARCHAR(8000)

	DECLARE @BaseTableSchema SYSNAME = 'base'

	IF NOT EXISTS
	(
		SELECT 1 
		FROM FACETS.sys.schemas 
		WHERE name = @BaseTableSchema
	)
	BEGIN
		DECLARE @CreateSchema NVARCHAR(4000) = 'CREATE SCHEMA [' + @BaseTableSchema + ']'
		
		--PRINT @CreateSchema
		
		EXEC FACETS.dbo.sp_executesql @CreateSchema
	END
	--ELSE
	--BEGIN
	--	SET @message = 'Schema ' + @BaseTableSchema + ' already created'
	--	PRINT @message
	--END

	-- move base tables into this schema
	DECLARE @AlterSchemaTemplate NVARCHAR(MAX) = 
'
IF EXISTS
(
	SELECT 1
	FROM INFORMATION_SCHEMA.TABLES
	WHERE 
		TABLE_NAME = ''@TableName''
		AND TABLE_SCHEMA = ''dbo''
)
BEGIN
	ALTER SCHEMA [' + @BaseTableSchema + ']
	TRANSFER [dbo].[@TableName]
END
'

	-- template for creating synonym for FACETSar table
	DECLARE @SynonymTemplate NVARCHAR(MAX) =
'
IF NOT EXISTS
(
	SELECT 1
	FROM sys.synonyms SYN
		INNER JOIN sys.schemas SCH
			ON SYN.schema_id = SCH.schema_id
	WHERE 
		SYN.[name] = ''synARCHIVED_@TableName''
		AND SCH.[name] = ''dbo''
)
BEGIN
	CREATE SYNONYM [dbo].[synARCHIVED_@TableName] FOR [FACETSar].[dbo].[@TableName]
END
'
	
	-- template for creating a unifying view using the Facets live table and the synonym pointed at the archive table
	DECLARE @ViewTemplate NVARCHAR(MAX) = 
'
CREATE OR ALTER VIEW [dbo].[@TableName] AS

	SELECT @ColumnList, 0 AS [ArchivedFlag]
	FROM [' + @BaseTableSchema + '].[@TableName]

	UNION ALL

	SELECT @ColumnList, 1 AS [ArchivedFlag]
	FROM [dbo].[synARCHIVED_@TableName]

GO
'

	DECLARE @TestCountsTemplate NVARCHAR(MAX) =
'
DECLARE @ArchiveCount BIGINT = (SELECT COUNT(*) FROM FACETSar.dbo.[@TableName])
DECLARE @LiveCount BIGINT = (SELECT COUNT(*) FROM base.[@TableName])
DECLARE @CountMismatch BIT

SELECT
	@CountMismatch = 
		CASE
			WHEN SUM(CASE WHEN ArchivedFlag = 1 THEN 1 ELSE 0 END) <> @ArchiveCount THEN 1
			WHEN SUM(CASE WHEN ArchivedFlag = 0 THEN 1 ELSE 0 END) <> @LiveCount THEN 1
			WHEN COUNT(*) <> @ArchiveCount + @LiveCount THEN 1
			ELSE 0 
		END
FROM dbo.[@TableName]
'

	-- get tables with data from FACETSar

	DROP TABLE IF EXISTS #ArchiveTablesWithData

	CREATE TABLE #ArchiveTablesWithData 
	( 
		TABLE_NAME SYSNAME NOT NULL,
		TABLE_SCHEMA SYSNAME NOT NULL
	)

	DECLARE @TableHasDataScript NVARCHAR(500) = 
	'SELECT @HasData = CASE WHEN EXISTS (SELECT 1 FROM dbo.[@TableName]) THEN 1 ELSE 0 END'

	DECLARE curs CURSOR FOR
	SELECT 
		TABLE_NAME,
		TABLE_SCHEMA
	FROM FACETSar.INFORMATION_SCHEMA.TABLES
	WHERE 
		TABLE_SCHEMA = 'dbo'
		AND TABLE_TYPE = 'BASE TABLE'
		AND TABLE_NAME NOT LIKE 'aa%'
		AND TABLE_NAME NOT LIKE 'TEMP%'
		AND TABLE_NAME <> 'CER_PUTT_TARGET_TABLES'
		AND TABLE_NAME NOT IN ('CMC_CLCL_CLAIM', 'CMC_CDML_CL_LINE', 'CMC_CLST_STATUS', 'CMC_CLHP_HOSP')

	OPEN curs

	DECLARE @TableName SYSNAME
	DECLARE @TableSchema SYSNAME
	DECLARE @HasData BIT = NULL
	DECLARE @Script NVARCHAR(500)

	FETCH NEXT FROM curs 
	INTO @TableName, @TableSchema

	WHILE @@FETCH_STATUS = 0
	BEGIN
	
		SET @Script = REPLACE(@TableHasDataScript, '@TableName', @TableName)

		EXEC FACETSar.dbo.sp_executesql @stmt = @Script, @params = N'@HasData BIT OUTPUT', @HasData = @HasData OUTPUT

		IF @HasData = 1
		BEGIN

			INSERT INTO #ArchiveTablesWithData (TABLE_NAME, TABLE_SCHEMA)
			VALUES (@TableName, @TableSchema)

		END

		SET @HasData = NULL

		FETCH NEXT FROM curs
		INTO @TableName, @TableSchema

	END

	CLOSE curs
	DEALLOCATE curs

	DROP TABLE IF EXISTS #Scripts

	IF EXISTS
	(
		SELECT 1
		FROM #ArchiveTablesWithData
		WHERE TABLE_SCHEMA <> 'dbo'
	)
	THROW 50000, 'Non-dbo schema in the set.  This sproc was only written for tables in dbo', 1

	-- check that the table schemas are the same between databases
	
	DROP TABLE IF EXISTS #TestResults

	;WITH FACETS AS
	(
		SELECT 
			T.TABLE_NAME, 
			C.COLUMN_NAME, 
			C.ORDINAL_POSITION
		FROM FACETS.INFORMATION_SCHEMA.TABLES T
			INNER JOIN #ArchiveTablesWithData FAT
				ON T.TABLE_NAME = FAT.TABLE_NAME
			INNER JOIN FACETS.INFORMATION_SCHEMA.COLUMNS C
				ON T.TABLE_NAME = C.TABLE_NAME
				AND T.TABLE_SCHEMA = C.TABLE_SCHEMA
		WHERE 
			T.TABLE_SCHEMA = 'dbo'
			AND T.TABLE_TYPE = 'BASE TABLE'
	),

	FACETSar AS
	(
		SELECT 
			T.TABLE_NAME, 
			C.COLUMN_NAME, 
			C.ORDINAL_POSITION
		FROM #ArchiveTablesWithData T
			INNER JOIN FACETS.INFORMATION_SCHEMA.TABLES FT
				ON T.TABLE_NAME = FT.TABLE_NAME
			INNER JOIN FACETSar.INFORMATION_SCHEMA.COLUMNS C
				ON FT.TABLE_NAME = C.TABLE_NAME
				AND FT.TABLE_SCHEMA = C.TABLE_SCHEMA
		WHERE 
			FT.TABLE_SCHEMA = 'dbo'
			AND FT.TABLE_TYPE = 'BASE TABLE'
	)

	SELECT F.TABLE_NAME
	INTO #TestResults
	FROM FACETS F
		FULL OUTER JOIN FACETSar FA
			ON F.TABLE_NAME = FA.TABLE_NAME
			AND F.COLUMN_NAME = FA.COLUMN_NAME
	WHERE 
		(
			F.COLUMN_NAME IS NULL 
			OR FA.COLUMN_NAME IS NULL
		)

	IF EXISTS
	(
		SELECT 1
		FROM #TestResults
	)
	THROW 50000, 'There is a table to be unioned that does not have the same columns in the FACETS version and the FACETSar version', 1

	-- Get tables that exist in both FACETS and FACETSar
	;WITH ColumnData AS
	(
		SELECT 
			FC.TABLE_NAME, 
			FC.COLUMN_NAME, 
			FC.ORDINAL_POSITION
		FROM FACETS.INFORMATION_SCHEMA.TABLES FT
			INNER JOIN FACETS.INFORMATION_SCHEMA.COLUMNS FC
				ON FT.TABLE_NAME = FC.TABLE_NAME
				AND FT.TABLE_SCHEMA = FC.TABLE_SCHEMA
			INNER JOIN #ArchiveTablesWithData FAT
				ON FC.TABLE_NAME = FAT.TABLE_NAME
				AND FC.TABLE_SCHEMA = FAT.TABLE_SCHEMA
		WHERE FT.TABLE_TYPE = 'BASE TABLE'
	),

	-- create a column list for each table
	GetColumnLists AS
	(
		SELECT DISTINCT
			TABLE_NAME,
			STUFF(
			(
				SELECT 
					',[' + COLUMN_NAME + ']' 
				FROM ColumnData B
				WHERE A.TABLE_NAME = B.TABLE_NAME
				ORDER BY ORDINAL_POSITION
				-- for XML path allows the column names to be joined together
				FOR XML PATH ('')
			), 1, 1, '') AS ColumnList
		FROM ColumnData A
	)

	SELECT
		-- set table name in the synonym template
		REPLACE(@SynonymTemplate, '@TableName', TABLE_NAME) AS SynonymScript,
		-- set table name and the column list in the view template
		REPLACE(
			REPLACE(@ViewTemplate, '@ColumnList', ColumnList),
			'@TableName', 
			TABLE_NAME) AS ViewScript,
		-- set table name in the alter schema script
		REPLACE(
			@AlterSchemaTemplate,
			'@TableName',
			TABLE_NAME
		) AS AlterSchemaScript,
		-- set table name in the count test script
		REPLACE(
			@TestCountsTemplate,
			'@TableName',
			TABLE_NAME
		) AS CountTestScript
	INTO #Scripts
	FROM GetColumnLists

	DECLARE scripts CURSOR FOR 
	SELECT 
		SynonymScript,
		ViewScript,
		AlterSchemaScript,
		CountTestScript
	FROM #Scripts

	DECLARE @SynonymScript NVARCHAR(MAX)
	DECLARE @ViewScript NVARCHAR(MAX)
	DECLARE @AlterSchemaScript NVARCHAR(MAX)
	DECLARE @CountTestScript NVARCHAR(MAX)

	DECLARE @ErrorMessage NVARCHAR(MAX)
	DECLARE @ErrorLine INT
	DECLARE @ErrorSeverity INT
	DECLARE @ErrorState INT

	OPEN scripts

	FETCH NEXT FROM scripts INTO
		@SynonymScript,
		@ViewScript,
		@AlterSchemaScript,
		@CountTestScript

	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		-- use try/catch to propagate errors
		BEGIN TRY

			--PRINT '--------------------------------------------------'
	
			--PRINT @SynonymScript

			-- create the synonyms referencing the archive tables
			EXEC FACETS.dbo.sp_executesql @SynonymScript

			--PRINT @AlterSchemaScript

			-- move the base table to the base schema
			EXEC FACETS.dbo.sp_executesql @AlterSchemaScript

			--PRINT @ViewScript

			-- create the views
			EXEC FACETS.dbo.sp_executesql @ViewScript

			--PRINT @CountTestScript

			-- test that the view is pulling the correct number of rows
			EXEC FACETS.dbo.sp_executesql @CountTestScript

		END TRY
		BEGIN CATCH
		
			SET @ErrorLine = ERROR_LINE()
			SET @ErrorMessage = 'Line ' + CAST(@ErrorLine AS VARCHAR(10)) + ':' + ERROR_MESSAGE()
			SET @ErrorSeverity = ERROR_SEVERITY()
			SET @ErrorState = ERROR_STATE()

			RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);

			-- remove at a later date.  Adding this to immediately stop sproc at first error but ultimately,
			-- this should be done via RAISERROR with a  different severity code
			THROW 50000, 'Stopping stored procedure at first error', 1

		END CATCH

		FETCH NEXT FROM scripts INTO
			@SynonymScript,
			@ViewScript,
			@AlterSchemaScript,
			@CountTestScript

	END

	CLOSE scripts
	DEALLOCATE scripts

	IF EXISTS
	(
		SELECT 1
		FROM #ArchiveTablesWithData AR
			LEFT OUTER JOIN FACETS.INFORMATION_SCHEMA.TABLES BASE
				ON AR.TABLE_NAME = BASE.TABLE_NAME
				AND BASE.TABLE_TYPE = 'BASE TABLE'
				AND BASE.TABLE_SCHEMA = 'base'
		WHERE
			BASE.TABLE_NAME IS NULL
	)
	THROW 50000, 'A base table was not moved into the base table schema.', 1

	IF EXISTS
	(
		SELECT 1
		FROM #ArchiveTablesWithData AR
			LEFT OUTER JOIN FACETS.INFORMATION_SCHEMA.TABLES VW
				ON AR.TABLE_NAME = VW.TABLE_NAME
				AND VW.TABLE_TYPE = 'VIEW'
				AND VW.TABLE_SCHEMA = 'dbo'
		WHERE
			VW.TABLE_NAME IS NULL
	)
	THROW 50000, 'A view was not created.', 1

	IF EXISTS
	(
		SELECT 1
		FROM #ArchiveTablesWithData AR
			LEFT OUTER JOIN FACETS.sys.synonyms SYN
				ON 'synARCHIVED_' + AR.TABLE_NAME = SYN.[name]
				AND SCHEMA_NAME(SYN.schema_id) = 'dbo'
		WHERE
			SYN.[name] IS NULL
	)
	THROW 50000, 'A synonym was not created.', 1

END
GO