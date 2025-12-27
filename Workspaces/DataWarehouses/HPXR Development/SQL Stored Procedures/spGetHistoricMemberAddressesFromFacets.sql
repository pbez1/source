USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spGetHistoricMemberAddressesFromFacets]    Script Date: 9/14/2018 2:44:49 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Bill Vernon
-- Create date: 9/11/2018	
-- Description:	Get historic address data from Facets, merge the overlapping records, and clean up the address data.
-- =============================================
CREATE PROCEDURE [dbo].[spGetHistoricMemberAddressesFromFacets]
AS
BEGIN

	SET NOCOUNT ON;

    IF OBJECT_ID('tempdb.dbo.#temp') IS NOT NULL
		DROP TABLE #temp;

	-- get the historic address data and clean it up some
	WITH CTE AS
	(
		SELECT
			 SBSB_CK
			,SBAD_TYPE
			,CAST(SBAD_EFF_DT AS DATE) AS SBAD_EFF_DT
			,CAST(SBAD_TERM_DT AS DATE) AS SBAD_TERM_DT
			-- add spaces before some of the following fields so we can first letters needing to be upper-cased can be
			-- identified by a space followed by a letter
			,' ' + LOWER(LTRIM(RTRIM(ISNULL(CAST(SBAD_ADDR1 AS VARCHAR(40)), '')))) AS SBAD_ADDR1
			,' ' + LOWER(LTRIM(RTRIM(ISNULL(CAST(SBAD_ADDR2 AS VARCHAR(40)), '')))) AS SBAD_ADDR2
			,' ' + LOWER(LTRIM(RTRIM(ISNULL(CAST(SBAD_ADDR3 AS VARCHAR(40)), '')))) AS SBAD_ADDR3
			,' ' + LOWER(LTRIM(RTRIM(ISNULL(CAST(SBAD_CITY AS VARCHAR(19)), '')))) AS SBAD_CITY
			,UPPER(LTRIM(RTRIM(ISNULL(CAST(SBAD_STATE AS VARCHAR(2)), '')))) AS SBAD_STATE
			-- only care about first 5 zip characters
			,CAST(LEFT(LTRIM(RTRIM(ISNULL(CAST(SBAD_ZIP AS VARCHAR(11)), ''))), 5) AS VARCHAR(5)) AS SBAD_ZIP
			,' ' + LOWER(LTRIM(RTRIM(ISNULL(CAST(SBAD_COUNTY AS VARCHAR(20)), '')))) AS SBAD_COUNTY
			-- If there are multiple records with overlapping effective dates, choose the longest one.  
			-- If there is more than one longest, just sort by the other columns
			,ROW_NUMBER() 
				OVER (
					PARTITION BY SBSB_CK, SBAD_TYPE, SBAD_EFF_DT 
					ORDER BY 
						 DATEDIFF(DAY, SBAD_EFF_DT, SBAD_TERM_DT) DESC
						,SBAD_ADDR1 
						,SBAD_ADDR2
						,SBAD_ADDR3
						,SBAD_CITY
						,SBAD_STATE
						,SBAD_ZIP
						,SBAD_COUNTY DESC
				) AS Ranking
		FROM FACETS.dbo.AA_CMC_SBAD_ADDR_HISTORICAL A
		WHERE 
			SBAD_TYPE IS NOT NULL
			AND SBSB_CK IS NOT NULL
			AND SBAD_EFF_DT IS NOT NULL
			AND SBAD_TERM_DT IS NOT NULL
	),

	CTE1 AS
	(
		SELECT *
		FROM CTE
		WHERE Ranking = 1
	),

	CTE2 AS
	(
		SELECT *,
			-- Identify mergeable recors for a member that have the same addresses by comparing the current record to the prior record.
			-- If the addresses are identical and the date ranges overlap, they should be merged.  The first time a record is identifed as
			-- having changed from the previous record, it gets assigned a 1.  Otherwise it gets a 0.  In the next step, summation
			-- over the previous records will assign the correct grouping number to each record.
			CASE
				WHEN 
					LAG(SBAD_EFF_DT) OVER (PARTITION BY SBSB_CK, SBAD_TYPE ORDER BY SBAD_EFF_DT, SBAD_TERM_DT) <= SBAD_TERM_DT
					AND LAG(SBAD_TERM_DT) OVER (PARTITION BY SBSB_CK, SBAD_TYPE ORDER BY SBAD_EFF_DT, SBAD_TERM_DT) >= DATEADD(DAY, -1, SBAD_EFF_DT)
					AND LAG(UPPER(SBAD_ADDR1)) OVER (PARTITION BY SBSB_CK, SBAD_TYPE ORDER BY SBAD_EFF_DT, SBAD_TERM_DT) = UPPER(SBAD_ADDR1)
					AND LAG(UPPER(SBAD_ADDR2)) OVER (PARTITION BY SBSB_CK, SBAD_TYPE ORDER BY SBAD_EFF_DT, SBAD_TERM_DT) = UPPER(SBAD_ADDR2) 
					AND LAG(UPPER(SBAD_ADDR3)) OVER (PARTITION BY SBSB_CK, SBAD_TYPE ORDER BY SBAD_EFF_DT, SBAD_TERM_DT) = UPPER(SBAD_ADDR3) 
					AND LAG(UPPER(SBAD_CITY)) OVER (PARTITION BY SBSB_CK, SBAD_TYPE ORDER BY SBAD_EFF_DT, SBAD_TERM_DT) = UPPER(SBAD_CITY) 
					AND LAG(UPPER(SBAD_STATE)) OVER (PARTITION BY SBSB_CK, SBAD_TYPE ORDER BY SBAD_EFF_DT, SBAD_TERM_DT) = UPPER(SBAD_STATE) 
					AND LAG(UPPER(SBAD_ZIP)) OVER (PARTITION BY SBSB_CK, SBAD_TYPE ORDER BY SBAD_EFF_DT, SBAD_TERM_DT) = UPPER(SBAD_ZIP) 
					AND LAG(UPPER(SBAD_COUNTY)) OVER (PARTITION BY SBSB_CK, SBAD_TYPE ORDER BY SBAD_EFF_DT, SBAD_TERM_DT) = UPPER(SBAD_COUNTY) 
					THEN 0
				ELSE 1
			END AS ChangedFromPrevious
		FROM CTE1
	),

	CTE3 AS
	(
		SELECT *,
			SUM(ChangedFromPrevious)
			OVER (
				PARTITION BY 
					SBSB_CK, 
					SBAD_TYPE 
				ORDER BY 
					SBAD_EFF_DT, 
					SBAD_TERM_DT
				-- only sum over this and preceding rows
				ROWS UNBOUNDED PRECEDING
			) AS GroupNumber	
		FROM CTE2
	)

	SELECT 
		 SBSB_CK
		,SBAD_TYPE
		-- select the minimum effective date in a grouping
		,MIN(SBAD_EFF_DT) AS SBAD_EFF_DT
		-- select the maximum term date in a grouping
		,MAX(SBAD_TERM_DT) AS SBAD_TERM_DT
		,SBAD_ADDR1 
		,SBAD_ADDR2
		,SBAD_ADDR3
		,SBAD_CITY
		,SBAD_STATE
		,SBAD_ZIP
		,SBAD_COUNTY
	INTO #temp
	FROM CTE3
	GROUP BY
		 SBSB_CK
		,SBAD_TYPE
		,SBAD_ADDR1 
		,SBAD_ADDR2
		,SBAD_ADDR3
		,SBAD_CITY
		,SBAD_STATE
		,SBAD_ZIP
		,SBAD_COUNTY
		,GroupNumber;

	-- handle special cases where more than first letter of a word should be capitalized
	UPDATE #temp
	SET SBAD_ADDR1 = 
		REPLACE(
			REPLACE(
				REPLACE(
					REPLACE(
						REPLACE(
							REPLACE(
								SBAD_ADDR1, 
								' nw ', 
								' NW '),
							' sw ', 
							' SW '),
						' ne ',
						' NE '),
					' se ',
					' SE '),
				' pmb ',
				' PMB '),
			' po ',
			' PO '),
		SBAD_ADDR2 = 
			REPLACE(
				REPLACE(
					REPLACE(
						REPLACE(
							REPLACE(
								REPLACE(
									SBAD_ADDR2, 
									' nw ', 
									' NW '),
								' sw ', 
								' SW '),
							' ne ',
							' NE '),
						' se ',
						' SE '),
					' pmb ',
					' PMB '),
				' po ',
				' PO '),
		SBAD_ADDR3 = 
			REPLACE(
				REPLACE(
					REPLACE(
						REPLACE(
							REPLACE(
								REPLACE(
									SBAD_ADDR3, 
									' nw ', 
									' NW '),
								' sw ', 
								' SW '),
							' ne ',
							' NE '),
						' se ',
						' SE '),
					' pmb ',
					' PMB '),
				' po ',
				' PO ')

	-- handle special cases where more than first letter of a word should be capitalized
	UPDATE #temp
	SET 
		SBAD_ADDR1 = 
			REPLACE(
				REPLACE(
					REPLACE(
						REPLACE(
							REPLACE(
								REPLACE(
									SBAD_ADDR1, 
									' nw. ', 
									' NW. '),
								' sw. ', 
								' SW. '),
							' ne. ',
							' NE. '),
						' se. ',
						' SE. '),
					' pmb. ',
					' PMB. '),
				' po. ',
				' PO. '),
		SBAD_ADDR2 = 
			REPLACE(
				REPLACE(
					REPLACE(
						REPLACE(
							REPLACE(
								REPLACE(
									SBAD_ADDR2, 
									' nw. ', 
									' NW. '),
								' sw. ', 
								' SW. '),
							' ne. ',
							' NE. '),
						' se. ',
						' SE. '),
					' pmb. ',
					' PMB. '),
				' po. ',
				' PO. '),
		SBAD_ADDR3 = 
			REPLACE(
				REPLACE(
					REPLACE(
						REPLACE(
							REPLACE(
								REPLACE(
									SBAD_ADDR3, 
									' nw. ', 
									' NW. '),
								' sw. ', 
								' SW. '),
							' ne. ',
							' NE. '),
						' se. ',
						' SE. '),
					' pmb. ',
					' PMB. '),
				' po. ',
				' PO. ')

	-- while there are characters to capitalize
	WHILE EXISTS 
	(
		SELECT 1 
		FROM #temp A
		WHERE 
			SBAD_ADDR1 LIKE '% [a-z]%'
			OR SBAD_ADDR2 LIKE '% [a-z]%'
			OR SBAD_ADDR2 LIKE '% [a-z]%'
			OR SBAD_ADDR3 LIKE '% [a-z]%'
			OR A.SBAD_CITY LIKE '% [a-z]%'
			OR A.SBAD_COUNTY LIKE '% [a-z]%'
	)
	BEGIN

		-- capitalize where necessary
		UPDATE #temp
		SET SBAD_ADDR1 = 
				CASE
					WHEN SBAD_ADDR1 LIKE '% [a-z]%' THEN 
						STUFF(SBAD_ADDR1, PATINDEX('% [a-z]%', SBAD_ADDR1), 2, ' ' + UPPER(SUBSTRING(SBAD_ADDR1, PATINDEX('% [a-z]%', SBAD_ADDR1) + 1, 1)))
					ELSE SBAD_ADDR1
				END,
			SBAD_ADDR2 =
				CASE
					WHEN SBAD_ADDR2 LIKE '% [a-z]%' THEN 
						STUFF(SBAD_ADDR2, PATINDEX('% [a-z]%', SBAD_ADDR2), 2, ' ' + UPPER(SUBSTRING(SBAD_ADDR2, PATINDEX('% [a-z]%', SBAD_ADDR2) + 1, 1)))
					ELSE SBAD_ADDR2
				END,
			SBAD_ADDR3 = 
				CASE
					WHEN SBAD_ADDR3 LIKE '% [a-z]%'
						THEN STUFF(SBAD_ADDR3, PATINDEX('% [a-z]%', SBAD_ADDR3), 2, ' ' + UPPER(SUBSTRING(SBAD_ADDR3, PATINDEX('% [a-z]%', SBAD_ADDR3) + 1, 1)))
					ELSE SBAD_ADDR3
				END,
			SBAD_CITY = 
				CASE
					WHEN SBAD_CITY LIKE '% [a-z]%' THEN
						STUFF(SBAD_CITY, PATINDEX('% [a-z]%', SBAD_CITY), 2, ' ' + UPPER(SUBSTRING(SBAD_CITY, PATINDEX('% [a-z]%', SBAD_CITY) + 1, 1)))
					ELSE SBAD_CITY
				END,
			SBAD_COUNTY = 
				CASE
					WHEN SBAD_COUNTY LIKE '% [a-z]%' THEN
						STUFF(SBAD_COUNTY, PATINDEX('% [a-z]%', SBAD_COUNTY), 2, ' ' + UPPER(SUBSTRING(SBAD_COUNTY, PATINDEX('% [a-z]%', SBAD_COUNTY) + 1, 1)))
					ELSE SBAD_COUNTY
				END
		WHERE 
			SBAD_ADDR1 LIKE '% [a-z]%'
			OR SBAD_ADDR2 LIKE '% [a-z]%'
			OR SBAD_ADDR2 LIKE '% [a-z]%'
			OR SBAD_ADDR3 LIKE '% [a-z]%'
			OR SBAD_CITY LIKE '% [a-z]%'
			OR SBAD_COUNTY LIKE '% [a-z]%'
	END

	-- handle care-ofs
	UPDATE #temp 
	SET
		SBAD_ADDR1 = 
			CASE
				WHEN LOWER(SBAD_ADDR1) LIKE '%c/o%' THEN STUFF(SBAD_ADDR1, PATINDEX('%c/o%', LOWER(SBAD_ADDR1)), 3, 'c/o')
				ELSE SBAD_ADDR1
			END,
		SBAD_ADDR2 = 
			CASE
				WHEN LOWER(SBAD_ADDR2) LIKE '%c/o%' THEN STUFF(SBAD_ADDR2, PATINDEX('%c/o%', LOWER(SBAD_ADDR2)), 3, 'c/o')
				ELSE SBAD_ADDR2
			END,
		SBAD_ADDR3 = 
			CASE
				WHEN LOWER(SBAD_ADDR3) LIKE '%c/o%' THEN STUFF(SBAD_ADDR3, PATINDEX('%c/o%', LOWER(SBAD_ADDR3)), 3, 'c/o')
				ELSE SBAD_ADDR3
			END
	WHERE 
		SBAD_ADDR1 LIKE '%c/o%'
		OR SBAD_ADDR2 LIKE '%c/o%'
		OR SBAD_ADDR3 like '%c/o%'

	SELECT
		SBSB_CK,
		SBAD_TYPE,
		SBAD_EFF_DT,
		SBAD_TERM_DT,
		LTRIM(SBAD_ADDR1) AS SBAD_ADDR1,
		LTRIM(SBAD_ADDR2) AS SBAD_ADDR2,
		LTRIM(SBAD_ADDR3) AS SBAD_ADDR3,
		LTRIM(SBAD_CITY) AS SBAD_CITY,
		SBAD_STATE,
		SBAD_ZIP,
		LTRIM(SBAD_COUNTY) AS SBAD_COUNTY
	FROM #temp a
	ORDER BY 
		SBSB_CK,
		SBAD_TYPE
END
GO


