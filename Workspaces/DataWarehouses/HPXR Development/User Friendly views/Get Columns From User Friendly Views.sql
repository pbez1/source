DROP TABLE IF EXISTS #temp

SELECT DISTINCT
	E.[name] AS SOURCE_TABLE, 
	A.[name] AS VIEW_NAME, 
	B.[definition] AS VIEW_DEFINITION
INTO #temp
FROM sys.objects A
	INNER JOIN sys.sql_modules B
		ON A.object_id = B.object_id
	INNER JOIN sys.schemas C
		ON A.schema_id = C.schema_id
	INNER JOIN sys.sql_dependencies D
		ON A.object_id = D.object_id
	INNER JOIN sys.objects E
		ON D.referenced_major_id = E.object_id
WHERE A.type_desc = 'VIEW'
AND C.name = 'dw'
AND E.type_desc IN ('USER_TABLE', 'VIEW')

--select * from #temp


SELECT DISTINCT
--SOURCE_TABLE,
--VIEW_NAME
SOURCE_TABLE + '|' + SourceColumn AS LKP,
ViewColumn
FROM
(
	SELECT 
		IIF(SOURCE_TABLE IN ('vwMEMBER_DIM'), 'MEMBER_DIM', SOURCE_TABLE) AS SOURCE_TABLE,
		VIEW_NAME,
		--LeftHalf,
		LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(LeftHalf, ',', ''), ' ', ''), CHAR(10), ''), CHAR(9), ''), ']', ''), '[', ''))) AS SourceColumn,
		--RightHalf,
		LTRIM(RTRIM(REPLACE(REPLACE(
		CASE 
			WHEN CHARINDEX('--', RightHalf) = 0 THEN RightHalf
			ELSE SUBSTRING(RightHalf, 1, CHARINDEX('--', RightHalf) - 1)
		END, ']', ''), '[', '')))AS ViewColumn
		--[value]
	FROM 
	(
		SELECT
			A.SOURCE_TABLE,
			A.VIEW_NAME,
			B.*
		FROM #temp A
			CROSS APPLY 
			(
				SELECT 
					[value],
					CASE 
						WHEN CHARINDEX(' AS ', UPPER([value])) > 0 THEN LEFT([value], CHARINDEX(' AS ', UPPER([value])) - 1)
						WHEN CHARINDEX(CHAR(13) + 'AS', UPPER([value])) > 0 THEN LEFT([value], CHARINDEX(CHAR(13) + 'AS', UPPER([value])) - 1)
						WHEN CHARINDEX(CHAR(10) + 'AS', UPPER([value])) > 0 THEN LEFT([value], CHARINDEX(CHAR(10) + 'AS', UPPER([value])) - 1)
						WHEN CHARINDEX(CHAR(9) + 'AS', UPPER([value])) > 0 THEN LEFT([value], CHARINDEX(CHAR(9) + 'AS', UPPER([value])) - 1)
						ELSE NULL
					END AS LeftHalf,
					CASE 
						WHEN CHARINDEX(' AS ', UPPER([value])) > 0 THEN RIGHT([value], LEN([value]) - (CHARINDEX(' AS ', UPPER([value])) + 2))
						WHEN CHARINDEX(CHAR(13) + 'AS', UPPER([value])) > 0 THEN RIGHT([value], LEN([value]) - (CHARINDEX(CHAR(13) + 'AS', UPPER([value])) + 2))
						WHEN CHARINDEX(CHAR(10) + 'AS', UPPER([value])) > 0 THEN RIGHT([value], LEN([value]) - (CHARINDEX(CHAR(10) + 'AS', UPPER([value])) + 2))
						WHEN CHARINDEX(CHAR(9) + 'AS', UPPER([value])) > 0 THEN RIGHT([value], LEN([value]) - (CHARINDEX(CHAR(9) + 'AS', UPPER([value])) + 2))
						ELSE NULL
					END AS RightHalf
				FROM string_split(
					(
						SELECT VIEW_DEFINITION 
						FROM #temp B 
						WHERE A.VIEW_NAME = B.VIEW_NAME
					), CHAR(13))
				WHERE [value] NOT LIKE '%CREATE VIEW%'
				AND [value] NOT LIKE '%SELECT%'
				AND LTRIM(RTRIM([value])) <> CHAR(10)
				AND 
				(
					[value] not like '%FROM%'
					OR [value] like '%_FROM_%'
				)
				AND UPPER([value]) LIKE '%AS%'
				AND [value] NOT LIKE '%--,%'
				AND [value] NOT LIKE '%-- ,%'
			) B
	) T
) V
ORDER BY LKP

