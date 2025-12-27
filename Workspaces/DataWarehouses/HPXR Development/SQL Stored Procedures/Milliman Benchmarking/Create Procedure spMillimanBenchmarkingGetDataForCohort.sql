USE [HPXR]
GO

/****** Object:  StoredProcedure [stage].[spMillimanBenchmarkingGetDataForCohort]    Script Date: 10/17/2018 9:58:59 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:		Bill Vernon
-- Create date: 9/13/2018
-- Description:	Compile the cohort data for the Milliman benchmarking file.  See the Milliman benchmarking 
--				specification for more information.  This is based of the 2018 v1 Benchmarking spec.
-- =============================================
CREATE PROCEDURE [stage].[spMillimanBenchmarkingGetDataForCohort]
	@MillimanBenchmarkingCensusFileDataConfigID SMALLINT  -- use to pull the correct configuration data from stage.MillimanBenchmarkingCensusFileDataConfig
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE @StartYearMonth INT
	DECLARE @EndYearMonth INT

	SELECT 
		@StartYearMonth = StartYearMonth,
		@EndYearMonth = EndYearMonth
	FROM stage.MillimanBenchmarkingCensusFileDataConfig
	WHERE 
		Active = 1
		AND MillimanBenchmarkingCensusFileDataConfigID = @MillimanBenchmarkingCensusFileDataConfigID

	IF @StartYearMonth IS NULL
		THROW 50000, 'Cannot find corresponding Milliman benchmarking census file configuration data', 1

	/*

	ISSUES:

	Need to deploy PLAN_DIM.NETWORK_NAME to production.
	Add this to a stored procedure that takes a start YYYYMM and an end YYYYMM
	I'm getting multiple historic addresses returned for the same member month.  May need to add a filter to the join clause (don't use where because it will filter out non-matches)
	Need to rank rows by address type and pick the top row for each member to determine appropriate zip code.  Need address definitions from FACETS

	QUESTIONS:
	
	How do I handle the Oregon/Idaho split mentioned in the cohort sheet under small group -> commercial -> exchange/direct

	-- Checking with Analytics
	What are we using for the Medicaid age?  Plan or actual member age?
	Medicare payer type is determined by contract for HMO and PPO. Do we have any of the other payer types for Medicare that milliman lists.
	Checking with Sarah Kingston about Medicaid payer mapping.  She checked with Julie Farrow about this.  Need Sarah to clear what Julie asked up.

	-- FOR LATER
	Check with Milliman whether Canadian zip codes can be processed?

	-- Notes: 
	In dev, there are only 3402 members in Idaho small group.  It was a concern that this was too small
	Need to fix invalid SEX_CD value in member dim
	Need to fix GRP_ID capitalization in GROUP_SUBGRP_DIM
	Need to handle invalid birthdates

	*/

	IF OBJECT_ID('tempdb..#MemberMonths') IS NOT NULL
		DROP TABLE #MemberMonths

	IF OBJECT_ID('tempdb..#Results') IS NOT NULL
		DROP TABLE #Results;

	CREATE TABLE #MemberMonths
	(
		MEM_SRCKEY VARCHAR(20) NOT NULL,
		YearMonth INT NOT NULL,
		PayerType VARCHAR(100) NOT NULL,
		Zip3 VARCHAR(3) NOT NULL,
		AgeAtEndOfMemberMonth VARCHAR(3) NOT NULL,
		Gender CHAR(1) NOT NULL,
		StateName VARCHAR(100) NOT NULL,
		IsCommercial BIT NOT NULL,
		IsMedicare BIT NOT NULL,
		IsMedicaid BIT NOT NULL,
		IsIndividual BIT NOT NULL,
		IsSelfFunded BIT NOT NULL,
		IsSmallGroup BIT NOT NULL,
		IsLargeGroup BIT NOT NULL,
		IsAssociation BIT NOT NULL,
		IsStudentHealthPlan BIT NOT NULL,
		IsMetalPlan BIT NOT NULL,
		IsExchange BIT NOT NULL,
		IsGrandfathered  BIT NOT NULL,
		CCOType VARCHAR(1),
		--NetworkName VARCHAR(100) NOT NULL,
		MedicareContract VARCHAR(5),
		MedicarePBPCode VARCHAR(4)
	);

	IF @StartYearMonth > @EndYearMonth
		THROW 50000, 'Start year/month after end year/month. No results will be returned.', 1

	-- According to Milliman, the start year must be 2011 or later.
	IF @StartYearMonth / 100 < 2011
		THROW 50000, 'Start year must be no earlier than 2011', 1;

	WITH CTE1 AS
	(
		-- get relevant member month data for selected date range
		SELECT
			MD.MEM_SRCKEY,
			MMF.YEAR_MONTH AS YearMonth,
			PD.PROD_TYPE_DESC AS PayerType, -- will need to redo this to handle Medicaid and Medicare payer types for the Milliman payer type codes
			CASE 
				WHEN MA.ZIP_CD IS NULL OR LEN(MA.ZIP_CD) < 3 THEN '*'
				ELSE LEFT(MA.ZIP_CD, 3)
			END AS Zip3,
			-- calculate age at end of member month
			CASE
				WHEN MD.BIRTH_DT IS NULL 
					-- if born after the end of the record's month
					OR TRY_CAST(MD.BIRTH_DT AS DATE) > CAST(CAST(YEAR_MONTH_DT_KEY AS VARCHAR(8)) AS DATE) THEN '*'
					-- YEAR_MONTH_DT_KEY is the integer representation of YYYYMMDD for the last day of the MEMBER_MONTH
					-- subtracting the YYYYMMDD int version of member's birthdate and dividing by 10000 yields the age
				ELSE CAST(((YEAR_MONTH_DT_KEY - CAST(CAST(CONVERT(CHAR(8), CAST(MD.BIRTH_DT AS DATE), 112) AS VARCHAR(8)) AS INT)) / 10000) AS VARCHAR(3))
			END AS AgeAtEndOfMemberMonth,
			CASE 
				WHEN MD.SEX_CD IN ('M', 'F') THEN MD.SEX_CD
				ELSE '*'
			END AS Gender,
			CASE
				WHEN MA.STATE_NAME IS NULL OR MA.STATE_NAME = '' THEN 'Unknown'
				ELSE MA.STATE_NAME
			END AS StateName,
			CAST(IIF(BSD.BUS_SEG_1 = 'Commercial', 1, 0) AS BIT) AS IsCommercial,
			CAST(IIF(BSD.BUS_SEG_1 = 'Medicare', 1, 0) AS BIT) AS IsMedicare,
			CAST(IIF(BSD.BUS_SEG_1 = 'Medicaid', 1, 0) AS BIT) AS IsMedicaid,
			CAST(IIF(BSD.BUS_SEG_3 = 'Individual', 1, 0) AS BIT) AS IsIndividual,
			CAST(IIF(BSD.BUS_SEG_3 = 'Self-Funded', 1, 0) AS BIT) AS IsSelfFunded,
			CAST(IIF(BSD.BUS_SEG_3 = 'Small Group', 1, 0) AS BIT) AS IsSmallGroup,
			CAST(IIF(BSD.BUS_SEG_3 = 'Large Group', 1, 0) AS BIT) AS IsLargeGroup,
			CAST(IIF(BSD.BUS_SEG_3 = 'Association', 1, 0) AS BIT) AS IsAssociation,
			CAST(IIF(BSD.BUS_SEG_4 = 'Student Health Plan', 1, 0) AS BIT) AS IsStudentHealthPlan,
			CAST(IIF(LEFT(GSD.GRP_ID, 2) = 'NE', 1, 0) AS BIT) AS IsExchange, -- if no hios key, then grandfathered
			CAST(IIF(ISNULL(MMF.HIOS_KEY, 0) <> 0, 1, 0) AS BIT) AS IsMetalPlan, -- Pam says NE is Individual exchange and NO is standard individual
			ISNULL(PD.CCO_TYPE, '') AS CCOType,
			--ISNULL(PLD.NETWORK_NAME, '') AS NetworkName,
			'H' + CD.CLASS_ID AS MedicareContract,
			ISNULL(PD.PROD_ID, '') AS PROD_ID,
			MMF.HIOS_KEY,
			-- Use row number to determine which address is closest in time to the end of the member month.
			-- This will allow us to handle where we do not have member address history for that member month.
			ROW_NUMBER() 
				OVER (
					PARTITION BY MMF.MEM_KEY, MMF.YEAR_MONTH
					ORDER BY 
						CASE 
							-- Order by minimum distance from a date range
							WHEN ABS(DATEDIFF(DAY, D.DATE_VALUE, MA.EFF_DT)) <= ABS(DATEDIFF(DAY, D.DATE_VALUE, MA.TERM_DT))
								THEN ABS(DATEDIFF(DAY, D.DATE_VALUE, MA.EFF_DT))
							ELSE ABS(DATEDIFF(DAY, D.DATE_VALUE, MA.TERM_DT))
						END
						-- need to figure out which record to pick when there are ties
				) AS RowNum

			-- need to add Risk Groups for commercial and Medicare breakouts
			-- Need to get Medicaid payer type mapping
		FROM MEMBER_MONTH_FACT MMF
			INNER JOIN DATE_DIM D
				ON MMF.YEAR_MONTH_DT_KEY = D.DT_KEY
			INNER JOIN BUS_SEG_DIM BSD 
				ON MMF.BUS_SEG_KEY = BSD.BUS_SEG_KEY
			INNER JOIN GROUP_SUBGRP_DIM GSD 
				ON MMF.GRP_SUBGRP_KEY = GSD.GRP_SUBGRP_KEY
			INNER JOIN PRODUCT_DIM PD 
				ON MMF.PROD_KEY = PD.PROD_KEY
			INNER JOIN MEMBER_DIM MD
				ON MMF.MEM_KEY = MD.MEM_KEY
			INNER JOIN PLAN_DIM PLD
				ON MMF.PLAN_KEY = PLD.PLAN_KEY
			LEFT OUTER JOIN MEMBER_ADDRESS MA
				ON MMF.MEM_KEY = MA.MEM_KEY
			LEFT OUTER JOIN CLASS_DIM CD
				ON MMF.CLASS_KEY = CD.CLASS_KEY
				-- these are the two medicare contract codes
				AND CLASS_ID IN ('3864', '4754')
		WHERE 
			MMF.YEAR_MONTH BETWEEN @StartYearMonth AND @EndYearMonth
			AND 
			(
				-- for commercial, filter our 'Medicare Supplement' (Medishield)
				-- filter on relevant payer types defined in Milliman spec
				(BSD.BUS_SEG_1 = 'Commercial' AND BSD.BUS_SEG_4 <> 'Medicare Supplement' AND PD.PROD_TYPE_DESC IN ('PPO', 'POS', 'HMO'))
				-- only include CCO A and CCO B since those are the medical CCO plans
				OR (BSD.BUS_SEG_1 = 'Medicaid' AND CCO_TYPE IN ('A', 'B'))
				OR BSD.BUS_SEG_1 = 'Medicare'
			)
			-- filter out non-medical products
			AND PD.PROD_CAT_CD = 'M'
	)

	INSERT INTO #MemberMonths
	(
		MEM_SRCKEY,
		YearMonth,
		PayerType,
		Zip3,
		AgeAtEndOfMemberMonth,
		Gender,
		StateName,
		IsCommercial,
		IsMedicare,
		IsMedicaid,
		IsIndividual,
		IsSelfFunded,
		IsSmallGroup,
		IsLargeGroup,
		IsAssociation,
		IsStudentHealthPlan,
		IsMetalPlan,
		IsExchange,
		IsGrandfathered,
		CCOType,
		--NetworkName,
		MedicareContract,
		MedicarePBPCode 
	)
	SELECT
		MEM_SRCKEY,
		YearMonth,
		PayerType,
		-- filter out Canadian zip codes or any other garbage that may have entered
		IIF(ISNUMERIC(Zip3) = 0, '*', Zip3) AS Zip3,
		-- handle negative ages if they come up
		IIF(AgeAtEndOfMemberMonth < 0, '*', AgeAtEndOfMemberMonth) AS AgeAtEndOfMemberMonth,
		Gender,
		StateName,
		IsCommercial,
		IsMedicare,
		IsMedicaid,
		IsIndividual,
		IsSelfFunded,
		IsSmallGroup,
		IsLargeGroup,
		IsAssociation,
		IsStudentHealthPlan,
		IsMetalPlan,
		IsExchange,
		IIF(IsExchange = 1 AND HIOS_KEY = 0, 1, 0) AS IsGrandfathered,
		IIF(IsMedicaid = 1, CCOType, NULL) AS CCOType,
		--NetworkName,
		IIF(IsMedicare = 1, MedicareContract, NULL) AS MedicareContract,
		CASE
			WHEN IsMedicare = 1 THEN SUBSTRING(PROD_ID, 4, 3)
			ELSE NULL
		END AS MedicarePBPCode -- james looking for a mapping here 8/23
	FROM CTE1
	WHERE RowNum = 1;

	-- data validation
	IF EXISTS
	(
		SELECT 1
		FROM #MemberMonths
		WHERE CAST(IsCommercial AS INT) + CAST(IsMedicaid AS INT) + CAST(IsMedicare AS INT) <> 1
	)
	THROW 50000, 'Records exist with no designation or more than 1 designation for the line of business.', 1

	IF EXISTS
	(
		SELECT 1
		FROM #MemberMonths
		WHERE Gender NOT IN ('M', 'F', '*')
	)
	THROW 50000, 'Invalid value for gender', 1

	IF EXISTS
	(
		SELECT 1
		FROM #MemberMonths
		WHERE 
			TRY_CAST(AgeAtEndOfMemberMonth AS INT) IS NULL
			AND AgeAtEndOfMemberMonth <> '*'
	)
	THROW 50000, 'Invalid value age', 1

	IF EXISTS
	(
		SELECT 1
		FROM #MemberMonths
		WHERE 
			ISNULL(TRY_CAST(AgeAtEndOfMemberMonth AS INT), 1) < 0
	)
	THROW 50000, 'Negative age', 1

	IF EXISTS
	(
		SELECT 1
		FROM #MemberMonths
		WHERE CAST(IsSelfFunded AS INT) + CAST(IsSmallGroup AS INT) + CAST(IsLargeGroup AS INT) + CAST(IsIndividual AS INT) + CAST(IsAssociation AS INT) > 1
	)
	THROW 50000, 'Records exist with no designation or more than 1 designation for the plan type.', 1

	IF EXISTS
	(
		SELECT 1
		FROM #MemberMonths
		WHERE 
			Zip3 <> '*'
			AND LEN(Zip3) <> 3
	)
	THROW 50000, 'Invalid Zip3 value', 1

	IF EXISTS
	(
		SELECT 1
		FROM #MemberMonths
		WHERE 
			IsMedicare = 1
			AND MedicareContract NOT IN ('H3864', 'H4754')
	)
	THROW 50000, 'Invalid medicare contract', 1

	IF EXISTS
	(
		SELECT 1
		FROM #MemberMonths
		WHERE 
			IsMedicaid = 1
			AND CCOType NOT IN ('A', 'B')
	)
	THROW 50000, 'Invalid CCO Type', 1;

	WITH Cohorts AS
	(
		-- Commercial
		SELECT
			MEM_SRCKEY,
			'Commercial' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerType,
			YearMonth,
			Zip3,
			AgeAtEndOfMemberMonth,
			Gender
		FROM #MemberMonths
		WHERE 
			IsCommercial = 1
			AND @MillimanBenchmarkingCensusFileDataConfigID = 1 -- 1 for Commercial cohort in stage.MillimanBenchmarkingCohorts
	)

	SELECT
		@MillimanBenchmarkingCensusFileDataConfigID AS MillimanBenchmarkingCohortID,
		Cohort + '~' + CAST(YearMonth AS VARCHAR(6)) AS UserDefField1, -- Milliman recommended adding the year month to the cohort,
		'' AS UserDefField2,
		'' AS UserDefField3,
		LineOfBusiness AS LOB,
		PayerType,
		YearMonth AS BENCH_YM,
		Zip3 AS ZIP3,
		Gender AS GENDER,
		AgeAtEndOfMemberMonth AS AGE,
		COUNT(DISTINCT MEM_SRCKEY) AS MM_UNITS, -- count of medical member months,
		'' AS BENEFIT_ID
	INTO #Results  -- remove in production
	FROM Cohorts
	GROUP BY
		Cohort,
		LineOfBusiness,
		PayerType,
		YearMonth,
		Zip3,
		AgeAtEndOfMemberMonth,
		Gender
	ORDER BY 
		Cohort, 
		LineOfBusiness,
		PayerType,
		YearMonth, 
		Zip3,
		AgeAtEndOfMemberMonth,
		Gender

	-- UNIT TESTING 

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			LOB IS NULL
			OR LOB NOT IN ('Commercial')
	)
	THROW 50000, 'Invalid line of business', 1

	IF EXISTS
	(
		SELECT 1 
		FROM #Results
		WHERE 
			LOB IS NULL
			OR PayerType NOT IN ('HMO', 'PPO')
	)
	THROW 50000, 'Invalid payer type', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results 
		WHERE 
			BENCH_YM IS NULL
			OR BENCH_YM / 100 NOT BETWEEN @StartYearMonth / 100 AND @EndYearMonth / 100
			OR BENCH_YM % 100 NOT BETWEEN 1 AND 12
	)
	THROW 50000, 'Invalid year/month', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results 
		WHERE RIGHT(UserDefField1, 6) <> CAST(BENCH_YM AS VARCHAR(6))
	)
	THROW 50000, 'Year/month not appended to cohort', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results 
		WHERE 
			ZIP3 IS NULL
			OR 
			(
				ZIP3 <> '*'
				AND 
				(
					ISNUMERIC(ZIP3) = 0
					OR LEN(ZIP3) <> 3
				)
			)
	)
	THROW 50000, 'Invalid value for ZIP3', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			AGE IS NULL 
			OR 
			(
				AGE <> '*'
				AND 
				(
					ISNUMERIC(AGE) = 0
					OR TRY_CAST(AGE AS INT) NOT BETWEEN 0 AND 130
				)
			)
	)
	THROW 50000, 'Invalid value for AGE', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			GENDER IS NULL 
			OR GENDER NOT IN ('M', 'F', '*')
	)
	THROW 50000, 'Invalid value for GENDER', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			MM_UNITS IS NULL
			OR ISNUMERIC(MM_UNITS) = 0 
			OR TRY_CAST(MM_UNITS AS INT) < 0
	)
	THROW 50000, 'Invalid value for MM_UNITS', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			UserDefField1 IS NULL
			OR UserDefField2 IS NULL
			OR UserDefField2 <> ''
			OR UserDefField3 IS NULL
			OR UserDefField3 <> ''
			OR BENEFIT_ID IS NULL
			OR BENEFIT_ID <> ''
	)
	THROW 50000, 'Invalid miscellaneous value', 1

	SELECT *
	FROM #Results

	--SELECT
	--	MillimanBenchmarkingCohortID,
	--	UserDefField1, -- Milliman recommended adding the year month to the cohort,
	--	UserDefField2,
	--	UserDefField3,
	--	LOB,
	--	PayerType,
	--	BENCH_YM,
	--	ZIP3,
	--	GENDER,
	--	AGE,
	--	MM_UNITS, -- count of medical member months,
	--	BENEFIT_ID
	--FROM 
	--(
	--	SELECT *,
	--	ROW_NUMBER() OVER (PARTITION BY BENCH_YM ORDER BY BENCH_YM) RowNum
	--	FROM #Results
	--) T
	--WHERE RowNum < 3

END
GO


