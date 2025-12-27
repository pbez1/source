USE [AUX_DATA]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [bi].[MillimanBenchmarkingInput](
	[MillimanBenchmarkingInputID] [bigint] IDENTITY(1,1) NOT NULL,
	[DateLoaded] [datetime] NOT NULL,
	[UserDefField1] [varchar](100) NULL,
	[UserDefField2] [varchar](100) NULL,
	[UserDefField3] [varchar](100) NULL,
	[LOB] [varchar](50) NULL,
	[PayerType] [varchar](3) NULL,
	[BENCH_YM] [varchar](6) NULL,
	[ZIP3] [varchar](3) NULL,
	[GENDER] [varchar](1) NULL,
	[AGE] [varchar](3) NULL,
	[MM_UNITS] [int] NULL,
	[RX_UNITS] [int] NULL,
	[DN_UNITS] [int] NULL,
	[VS_UNITS] [int] NULL,
	[PROD_ID] [varchar](20) NULL,
	[PCP_COPAY] [money] NULL,
	[SPEC_COPAY] [money] NULL,
	[ER_COPAY] [money] NULL,
	[URGENT_COPAY] [money] NULL,
 CONSTRAINT [PK_MillimanBenchmarkingInput] PRIMARY KEY CLUSTERED 
(
	[MillimanBenchmarkingInputID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO




USE [AUX_STAGE]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [bi].[MillimanBenchmarkingInputStaging](
	[UserDefField1] [varchar](100) NULL,
	[UserDefField2] [varchar](100) NULL,
	[UserDefField3] [varchar](100) NULL,
	[LOB] [varchar](50) NULL,
	[PayerType] [varchar](3) NULL,
	[BENCH_YM] [int] NULL,
	[ZIP3] [varchar](3) NULL,
	[GENDER] [varchar](1) NULL,
	[AGE] [varchar](3) NULL,
	[MM_UNITS] [int] NULL,
	[RX_UNITS] [int] NULL,
	[DN_UNITS] [int] NULL,
	[VS_UNITS] [int] NULL,
	[PROD_ID] [varchar](20) NULL,
	[PCP_COPAY] [money] NULL,
	[SPEC_COPAY] [money] NULL,
	[ER_COPAY] [money] NULL,
	[URGENT_COPAY] [money] NULL
) ON [PRIMARY]
GO




USE [AUX_STAGE]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [bi].[MillimanBMMedicaidPayerTypeXWalk](
	[PERCCode] [varchar](2) NOT NULL,
	[GroupCode] [varchar](1) NOT NULL,
	[MillimanBenchmarkingPayerTypeCode] [varchar](3) NOT NULL,
 CONSTRAINT [PK_MillimanBMMedicaidPayerTypeXWalk] PRIMARY KEY CLUSTERED 
(
	[PERCCode] ASC,
	[GroupCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO




USE [AUX_STAGE]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [bi].[MillimanBenchmarkingCensusFileDataConfig](
	[MillimanBenchmarkingCensusFileDataConfigID] [smallint] IDENTITY(1,1) NOT NULL,
	[CohortDescription] [varchar](500) NOT NULL,
	[StartYearMonth] [int] NULL,
	[EndYearMonth] [int] NULL,
	[SeparateFilesByYear] [bit] NOT NULL,
	[Active] [bit] NOT NULL,
 CONSTRAINT [PK_MillimanBenchmarkingCensusFileDataConfig] PRIMARY KEY CLUSTERED 
(
	[MillimanBenchmarkingCensusFileDataConfigID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

INSERT INTO bi.MillimanBenchmarkingCensusFileDataConfig 
	(CohortDescription, StartYearMonth, EndYearMonth, SeparateFilesByYear, Active)
VALUES
	('Commercial', 201810, 201810, 1, 0),
	('Commercial by State', 201810, 201810, 1, 0),
	('Commercial - Individual', 201810, 201810, 1, 0),
	('Commercial - Self-Funded', 201810, 201810, 1, 0),
	('Commercial - Small Group', 201810, 201810, 1, 0),
	('Commercial - Large Group', 201810, 201810, 1, 0),
	('Commercial - Association', 201810, 201810, 1, 0),
	('Commercial - Student Health Plan', 201810, 201810, 1, 0),
	('Medicare', 201810, 201810, 1, 0),
	('Medicare by State', 201810, 201810, 1, 0),
	('Medicare by Contract', 201810, 201810, 1, 0),
	('Medicaid', 201810, 201810, 1, 0),
	('Medicaid by CCO', 201810, 201810, 1, 0),
	('Legacy Employee Health Plan', 201810, 201810, 1, 0),
	('Legacy Network', 201810, 201810, 1, 0)





USE [AUX_STAGE]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [bi].[MillimanBenchmarkingCensusFileData](
	[MillimanBenchmarkingCensusFileDataID] [int] IDENTITY(1,1) NOT NULL,
	[MillimanBenchmarkingCensusFileDataConfigID] [smallint] NOT NULL,
	[UserDefField1] [varchar](100) NOT NULL,
	[UserDefField2] [varchar](100) NOT NULL,
	[UserDefField3] [varchar](100) NOT NULL,
	[LOB] [varchar](10) NOT NULL,
	[PayerType] [varchar](3) NOT NULL,
	[BENCH_YM] [varchar](6) NOT NULL,
	[ZIP3] [varchar](3) NOT NULL,
	[GENDER] [varchar](1) NOT NULL,
	[AGE] [varchar](3) NOT NULL,
	[MM_UNITS] [int] NOT NULL,
	[PROD_ID] [varchar](20) NOT NULL,
	[LastDayYearMonth] [date] NOT NULL,
 CONSTRAINT [PK_MillimanBenchmarkingCensusFileData] PRIMARY KEY CLUSTERED 
(
	[MillimanBenchmarkingCensusFileDataID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [bi].[MillimanBenchmarkingCensusFileData]  WITH CHECK ADD  CONSTRAINT [FK_MillimanBenchmarkingCensusFileData_MillimanBenchmarkingCensusFileDataConfig] FOREIGN KEY([MillimanBenchmarkingCensusFileDataConfigID])
REFERENCES [bi].[MillimanBenchmarkingCensusFileDataConfig] ([MillimanBenchmarkingCensusFileDataConfigID])
GO

ALTER TABLE [bi].[MillimanBenchmarkingCensusFileData] CHECK CONSTRAINT [FK_MillimanBenchmarkingCensusFileData_MillimanBenchmarkingCensusFileDataConfig]
GO




USE [AUX_STAGE]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/*
 *  Use to bucket members into specific cohorts for Milliman HCG, benchmarking, and Waste Calculator
 */
CREATE VIEW [bi].[vwMillimanCohortMembers] AS

	WITH RawData AS
	(
		-- get relevant member month data for selected date range
		SELECT
			-- ??? How are we going to handle member months?  For example, if a member occurs twice or more in a month for a cohort, should
			-- ??? that be considered two member months or one.  Distinct MEM_SRCKEY or count occurrences per month?
			MEMBER_MONTH_FACT.MEM_KEY,
			-- we're going to group by year/month later
			MEMBER_MONTH_FACT.YEAR_MONTH,
			MEMBER_MONTH_FACT.YEAR_MONTH_DT_KEY,
			-- need to determine commercial payer types
			PRODUCT_DIM.PROD_TYPE_DESC,
			CASE
				WHEN GROUP_SUBGRP_DIM.AREA_DESC IS NULL OR GROUP_SUBGRP_DIM.AREA_DESC = '' THEN 'Unknown State'
				ELSE GROUP_SUBGRP_DIM.AREA_DESC
			END AS PolicyState,
			CAST(IIF(BUS_SEG_DIM.BUS_SEG_1 = 'Commercial', 1, 0) AS BIT) AS IsCommercial,
			CAST(IIF(BUS_SEG_DIM.BUS_SEG_1 = 'Medicare', 1, 0) AS BIT) AS IsMedicare,
			CAST(IIF(BUS_SEG_DIM.BUS_SEG_1 = 'Medicaid', 1, 0) AS BIT) AS IsMedicaid,
			CAST(IIF(BUS_SEG_DIM.BUS_SEG_3 = 'Individual', 1, 0) AS BIT) AS IsIndividual,
			CAST(IIF(BUS_SEG_DIM.BUS_SEG_2 = 'Self Funded', 1, 0) AS BIT) AS IsSelfFunded,
			CAST(IIF(BUS_SEG_DIM.BUS_SEG_3 = 'Small Group', 1, 0) AS BIT) AS IsSmallGroup,
			CAST(IIF(BUS_SEG_DIM.BUS_SEG_3 = 'Large Group', 1, 0) AS BIT) AS IsLargeGroup,
			CAST(IIF(BUS_SEG_DIM.BUS_SEG_3 = 'Association', 1, 0) AS BIT) AS IsAssociation,
			CAST(IIF(BUS_SEG_DIM.BUS_SEG_4 = 'Student Health Plan', 1, 0) AS BIT) AS IsStudentHealthPlan,
			CAST(IIF(GROUP_SUBGRP_DIM.GRP_ID = 'G0035912', 1, 0) AS BIT) AS IsLegacyEmployeeHealthPlan,
			CAST(IIF(PLAN_DIM.NETWORK_NAME = 'Legacy', 1, 0) AS BIT) AS IsLegacyNetwork,
			BUS_SEG_DIM.BUS_SEG_4,
			CLASS_DIM.CLASS_ID, 
			PRODUCT_DIM.PROD_ID,
			XWALK.MillimanBenchmarkingPayerTypeCode AS MedicaidPayerTypeCode
		FROM HPXR.dbo.vwMEMBER_MONTH_FACT MEMBER_MONTH_FACT
			INNER JOIN HPXR.dbo.vwBUS_SEG_DIM BUS_SEG_DIM 
				ON MEMBER_MONTH_FACT.BUS_SEG_KEY = BUS_SEG_DIM.BUS_SEG_KEY
			INNER JOIN HPXR.dbo.vwGROUP_SUBGRP_DIM GROUP_SUBGRP_DIM 
				ON MEMBER_MONTH_FACT.GRP_SUBGRP_KEY = GROUP_SUBGRP_DIM.GRP_SUBGRP_KEY
			INNER JOIN HPXR.dbo.vwPRODUCT_DIM PRODUCT_DIM 
				ON MEMBER_MONTH_FACT.PROD_KEY = PRODUCT_DIM.PROD_KEY
			INNER JOIN HPXR.dbo.vwPLAN_DIM PLAN_DIM
				ON MEMBER_MONTH_FACT.PLAN_KEY = PLAN_DIM.PLAN_KEY
			INNER JOIN HPXR.dbo.vwCLASS_DIM CLASS_DIM
				ON MEMBER_MONTH_FACT.CLASS_KEY = CLASS_DIM.CLASS_KEY
			INNER JOIN HPXR.dbo.vwMEDICAID_DIM MEDICAID
				ON MEMBER_MONTH_FACT.MEDICAID_KEY = MEDICAID.MEDICAID_KEY
			-- MillimanBMMedicaidPayerTypeXWalk is stored in a MDS table.  It maps PERC codes and rate category codes to the 
			-- correct Milliman defined Medicaid payer types.
			LEFT OUTER JOIN bi.MillimanBMMedicaidPayerTypeXWalk XWALK
				ON MEDICAID.PERC_CD = XWALK.PERCCode
				AND MEDICAID.RATE_CATEGORY_CD = XWALK.GroupCode
				AND MEDICAID.MEDICAID_KEY NOT IN (-1, 0)
		WHERE 
			-- only consider medical products
			PRODUCT_DIM.PROD_CAT_CD = 'M'
			AND 
			(
				-- for commercial, filter our 'Medicare Supplement' (Medi-shield)
				-- filter on relevant payer types defined in Milliman spec
				(
					BUS_SEG_DIM.BUS_SEG_1 = 'Commercial' 
					AND BUS_SEG_DIM.BUS_SEG_4 <> 'Medicare Supplement' 
					AND PRODUCT_DIM.PROD_TYPE_DESC IN ('PPO', 'POS', 'HMO')
				)
				-- per cohort notes, only include CCO A and CCO B
				OR 
				(
					BUS_SEG_DIM.BUS_SEG_1 = 'Medicaid' 
					AND PRODUCT_DIM.CCO_TYPE IN ('A', 'B')
				)
				OR BUS_SEG_DIM.BUS_SEG_1 = 'Medicare'
			)
	),

	CTE2 AS
	(
		SELECT
			MEM_KEY,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			CASE
				WHEN IsMedicaid = 1 THEN MedicaidPayerTypeCode
				WHEN IsMedicare = 1 THEN
					CASE CLASS_ID
						WHEN '3864' THEN 'HMO'
						WHEN '4754' THEN 'PPO'
						ELSE NULL
					END 
				WHEN IsCommercial = 1 AND PROD_TYPE_DESC IN ('PPO', 'HMO', 'POS') THEN PROD_TYPE_DESC
				ELSE NULL
			END AS PayerCode,
			PolicyState,
			IsCommercial,
			IsMedicare,
			IsMedicaid,
			IsIndividual,
			IsSelfFunded,
			IsSmallGroup,
			IsLargeGroup,
			IsAssociation,
			IsStudentHealthPlan,
			IsLegacyEmployeeHealthPlan,
			IsLegacyNetwork,
			CASE
				WHEN IsMedicaid = 1 THEN BUS_SEG_4
				ELSE NULL
			END AS CCOName,
			CASE
				WHEN IsMedicare = 1 AND CLASS_ID IN ('3864', '4754') THEN 'H' + CLASS_ID
				ELSE NULL
			END AS MedicareContract,
			PROD_ID
		FROM RawData
	),

	CTE3 AS
	(
		SELECT
		MEM_KEY,
		YEAR_MONTH,
		YEAR_MONTH_DT_KEY,
		PayerCode,
		PolicyState,
		IsCommercial,
		IsMedicare,
		IsMedicaid,
		IsIndividual,
		IsSelfFunded,
		IsSmallGroup,
		IsLargeGroup,
		IsAssociation,
		IsStudentHealthPlan,
		IsLegacyEmployeeHealthPlan,
		IsLegacyNetwork,
		CCOName,
		MedicareContract,
		PROD_ID
	FROM CTE2
	WHERE 
		-- milliman won't process records with invalid payer codes
		PayerCode IS NOT NULL 
		AND PayerCode <> ''
	),

	CohortData AS
	(
		-- Commercial
		SELECT
			MEM_KEY,
			'Commercial' AS CohortDescription,
			'Commercial' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsCommercial = 1

		UNION ALL

		-- Commercial by State
		SELECT
			MEM_KEY,
			'Commercial by State' AS CohortDescription,
			'Commercial~' + PolicyState AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsCommercial = 1

		UNION ALL

		-- Commercial - Individual
		SELECT
			MEM_KEY,
			'Commercial - Individual' AS CohortDescription,
			'Commercial~Individual' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsCommercial = 1
			AND IsIndividual = 1

		UNION ALL

		-- Commercial - Self funded
		SELECT
			MEM_KEY,
			'Commercial - Self-Funded' AS CohortDescription,
			'Commercial~Self-Funded' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsCommercial = 1
			-- per Jeanette, 10/18/2018, do not include student health plans in this since the cohorts are so different
			AND IsSelfFunded = 1
			AND IsStudentHealthPlan = 0

		UNION ALL

		-- Commercial - Small group
		SELECT
			MEM_KEY,
			'Commercial - Small Group' AS CohortDescription,
			'Commercial~Small Group' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsCommercial = 1
			AND IsSmallGroup = 1

		UNION ALL

		-- Commercial - Large Group
		SELECT
			MEM_KEY,
			'Commercial - Large Group' AS CohortDescription,
			'Commercial~Large Group' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsCommercial = 1
			-- requested that associations not be included in this - see email from Jeanette and Clara Comes from 10/18/2018
			AND IsLargeGroup = 1
			AND IsAssociation = 0

		UNION ALL

		-- Commercial - Association
		SELECT
			MEM_KEY,
			'Commercial - Association' AS CohortDescription,
			'Commercial~Assocation' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsCommercial = 1
			-- requested that large groups not be included in this - see email from Jeanette and Clara 10/18/2018
			AND IsAssociation = 1
			AND IsLargeGroup = 0

		UNION ALL

		-- Commercial - Student Health Plan
		SELECT
			MEM_KEY,
			'Commercial - Student Health Plan' AS CohortDescription,
			'Commercial~Student Health Plan' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsCommercial = 1
			AND IsStudentHealthPlan = 1
			AND IsSelfFunded = 0

		UNION ALL

		-- Medicare
		SELECT
			MEM_KEY,
			'Medicare' AS CohortDescription,
			'Medicare' AS Cohort,
			'Medicare' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsMedicare = 1

		UNION ALL

		-- Medicare
		SELECT
			MEM_KEY,
			'Medicare by State' AS CohortDescription,
			'Medicare~' + PolicyState AS Cohort,
			'Medicare' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsMedicare = 1

		UNION ALL

		-- Medicare by Contract
		SELECT
			MEM_KEY,
			'Medicare by Contract' AS CohortDescription,
			'Medicare~By Contract~' + MedicareContract AS Cohort,
			'Medicare' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsMedicare = 1
		
		UNION ALL

		-- Medicaid
		SELECT
			MEM_KEY,
			'Medicaid' AS CohortDescription,
			'Medicaid' AS Cohort,
			'Medicaid' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsMedicaid = 1

		UNION ALL

		-- Medicaid by CCO
		SELECT
			MEM_KEY,
			'Medicaid by CCO' AS CohortDescription,
			'Medicaid~' + CCOName AS Cohort,
			'Medicaid' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsMedicaid = 1

		UNION ALL

		-- Legacy Employee Health Plan
		SELECT
			MEM_KEY,
			'Legacy Employee Health Plan' AS CohortDescription,
			'LEHP' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsLegacyEmployeeHealthPlan = 1

		UNION ALL

		SELECT
			MEM_KEY,
			'Legacy Network' AS CohortDescription,
			'Legacy Network' AS Cohort,
			'Commercial' AS LineOfBusiness,
			PayerCode,
			YEAR_MONTH,
			YEAR_MONTH_DT_KEY,
			PROD_ID
		FROM CTE3
		WHERE 
			IsLegacyNetwork = 1
	)

	SELECT
		MEM_KEY,
		CohortDescription,
		Cohort,
		LineOfBusiness,
		PayerCode,
		YEAR_MONTH,
		YEAR_MONTH_DT_KEY, -- last day of year/month
		PROD_ID
	FROM CohortData CD

GO




USE [AUX_STAGE]
GO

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
CREATE PROCEDURE [bi].[spMillimanBenchmarkingGetDataForCohort]
	@MillimanBenchmarkingCensusFileDataConfigID SMALLINT,  -- use to pull the correct configuration data from stage.MillimanBenchmarkingCensusFileDataConfig
	@StartYearMonth INT, -- the first year/month to pull data for, must be of the form YYYYMM
	@EndYearMonth INT -- the last year/month to pull data for, must be of the form YYYYMM
AS
BEGIN
	
	SET NOCOUNT ON;

	DROP TABLE IF EXISTS #MemberMonths
	DROP TABLE IF EXISTS #Results

	-- validate parameters
	IF @StartYearMonth IS NULL OR @EndYearMonth IS NULL OR @MillimanBenchmarkingCensusFileDataConfigID IS NULL
		THROW 50000, 'Null parameter', 1

	IF @StartYearMonth > @EndYearMonth
		THROW 50000, 'Start year/month after end year/month. No results will be returned.', 1

	-- According to Milliman, the start year must be 2011 or later.
	IF @StartYearMonth / 100 < 2011
		THROW 50000, 'Start year must be no earlier than 2011', 1;

	DECLARE @CohortDescription VARCHAR(500)

	SELECT @CohortDescription = CohortDescription
	FROM bi.MillimanBenchmarkingCensusFileDataConfig
	WHERE MillimanBenchmarkingCensusFileDataConfigID = @MillimanBenchmarkingCensusFileDataConfigID

	IF @CohortDescription IS NULL
		THROW 50000, 'Could not find cohort name', 1

	-- get data for specific cohort and date range
	SELECT
		A.MEM_KEY,
		A.Cohort,
		A.LineOfBusiness,
		A.PayerCode,
		A.YEAR_MONTH,
		A.YEAR_MONTH_DT_KEY,
		A.PROD_ID
	INTO #MemberMonths
	FROM bi.vwMillimanCohortMembers A
	WHERE
		A.CohortDescription = @CohortDescription
		AND A.YEAR_MONTH BETWEEN @StartYearMonth AND @EndYearMonth

	-- data validation
	IF EXISTS
	(
		SELECT 1
		FROM #MemberMonths
		WHERE ISNULL(PayerCode, '') = ''
	)
	THROW 50000, 'Missing payer type', 1

	-- tie demographic data into cohort data
	;WITH WithDemographicData AS
	(
		SELECT
			MM.*,
			MD.MEM_DERIVED_ID,
			CASE 
				-- when zip code is invalid or unknown, then benchmarking engine uses '*'
				WHEN MA.ZIP_CD IS NULL OR LEN(MA.ZIP_CD) < 3 OR ISNUMERIC(LEFT(ZIP_CD, 5)) = 0 THEN '*'
				-- Milliman spec only wants first 3 digits
				ELSE LEFT(MA.ZIP_CD, 3)
			END AS Zip3,
			-- calculate age at end of member month
			CASE
				-- if age cannot be determined or born after the end of the record's month (age is negative), benchmarking engine uses '*'
				WHEN MD.BIRTH_DT IS NULL OR CAST(MD.BIRTH_DT AS DATE) > CAST(DD.DATE_VALUE AS DATE) THEN '*'
				-- YEAR_MONTH_DT_KEY is the integer representation of YYYYMMDD for the last day of the MEMBER_MONTH
				-- subtracting the YYYYMMDD version of the member's birthdate and dividing the difference by 10000 yields
				-- the age in years
				ELSE CAST((YEAR_MONTH_DT_KEY - CAST(CONVERT(VARCHAR(8), MD.BIRTH_DT, 112) AS INT)) / 10000 AS VARCHAR(3))
			END AS AgeAtEndOfMemberMonth,
			CASE 
				-- benchmarking engine only supports M/F
				WHEN MD.SEX_CD IN ('M', 'F') THEN MD.SEX_CD
				-- when gender is unknown, then Milliman says to use '*'
				ELSE '*'
			END AS Gender,
			ROW_NUMBER() 
					OVER (
						-- for each member and year/month, determine the address history record that is closest
						-- to the year/month in time
						PARTITION BY MM.MEM_KEY, MM.YEAR_MONTH
						-- Order by minimum distance from a date range - use absolute value because distance in days shouldn't be negative here
						ORDER BY 
							CASE 
								-- when the end of the month overlaps the address date range, prioritize this first
								WHEN CAST(DD.DATE_VALUE AS DATE) BETWEEN MA.EFF_DT AND MA.TERM_DT THEN 0
								-- otherwise find minimum number of days from the start and end of the address date range
								-- when minimum is the from the start of the date range
								WHEN ABS(DATEDIFF(DAY, DD.DATE_VALUE, MA.EFF_DT)) <= ABS(DATEDIFF(DAY, DD.DATE_VALUE, MA.TERM_DT))
									THEN ABS(DATEDIFF(DAY, DD.DATE_VALUE, MA.EFF_DT))
								-- else minimum must be from the end of the date range
								ELSE ABS(DATEDIFF(DAY, DD.DATE_VALUE, MA.TERM_DT))
							END,
							-- if there is a tie, prioritize 'H' over '1'
							-- H is the home address, 1 is the mailing address if different than the home address
							CASE 
								WHEN MA.ADDR_TYPE_CD ='H' THEN 1
								WHEN MA.ADDR_TYPE_CD = '1' THEN 2
								ELSE 3
							END
					) AS AddressRanking,
			CAST(DD.DATE_VALUE AS DATE) AS LastDayYearMonth
		FROM #MemberMonths MM
		INNER JOIN HPXR.dbo.vwMEMBER_DIM MD
			ON MM.MEM_KEY = MD.MEM_KEY
		INNER JOIN HPXR.dbo.vwDATE_DIM DD
			ON MM.YEAR_MONTH_DT_KEY = DD.DT_KEY
		LEFT OUTER JOIN HPXR.dbo.vwMEMBER_ADDRESS MA
			ON MM.MEM_KEY = MA.MEM_KEY
			-- per FBS, only 'H' and '1' should be used.  Anything else is an error
			AND MA.ADDR_TYPE_CD IN ('H', '1')
	)

	SELECT
		@MillimanBenchmarkingCensusFileDataConfigID AS MillimanBenchmarkingCensusFileDataConfigID,
		Cohort AS UserDefField1,
		'' AS UserDefField2,
		'' AS UserDefField3,
		LineOfBusiness AS LOB,
		PayerCode,
		YEAR_MONTH AS BENCH_YM,
		Zip3,
		Gender,
		AgeAtEndOfMemberMonth AS Age,
		COUNT(DISTINCT MEM_DERIVED_ID) AS MemberMonths,
		PROD_ID,
		LastDayYearMonth
	INTO #Results
	FROM WithDemographicData A
	WHERE AddressRanking = 1
	GROUP BY
		Cohort,
		LineOfBusiness,
		PayerCode,
		YEAR_MONTH,
		Zip3,
		Gender,
		AgeAtEndOfMemberMonth,
		PROD_ID,
		LastDayYearMonth
	
	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE Gender NOT IN ('M', 'F', '*')
	)
	THROW 50000, 'Invalid value for gender', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			TRY_CAST(Age AS INT) IS NULL
			AND Age <> '*'
	)
	THROW 50000, 'Invalid value age', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			ISNULL(TRY_CAST(Age AS INT), 1) < 0
	)
	THROW 50000, 'Negative age', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			Zip3 <> '*'
			AND LEN(Zip3) <> 3
	)
	THROW 50000, 'Invalid Zip3 value', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			LOB IS NULL
			OR LOB NOT IN ('Commercial', 'Medicare', 'Medicaid')
	)
	THROW 50000, 'Invalid line of business', 1

	IF EXISTS
	(
		SELECT 1 
		FROM #Results
		WHERE 
			LOB IS NULL
			OR PayerCode NOT IN ('HMO', 'PPO', 'POS', 'CHP', 'MD', 'ME', 'MLI', 'MR', 'SN3')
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
	THROW 50000, 'Invalid BENCH_YM', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results 
		WHERE 
			Zip3 IS NULL
			OR 
			(
				Zip3 <> '*'
				AND 
				(
					ISNUMERIC(Zip3) = 0
					OR LEN(Zip3) <> 3
				)
			)
	)
	THROW 50000, 'Invalid value for Zip3', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			Age IS NULL 
			OR 
			(
				Age <> '*'
				AND 
				(
					ISNUMERIC(Age) = 0
					OR TRY_CAST(Age AS INT) NOT BETWEEN 0 AND 130
				)
			)
	)
	THROW 50000, 'Invalid value for Age', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			Gender IS NULL 
			OR Gender NOT IN ('M', 'F', '*')
	)
	THROW 50000, 'Invalid value for Gender', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			MemberMonths IS NULL
			OR ISNUMERIC(MemberMonths) = 0 
			OR TRY_CAST(MemberMonths AS INT) < 0
	)
	THROW 50000, 'Invalid value for MemberMonths', 1

	IF EXISTS
	(
		SELECT 1
		FROM #Results
		WHERE 
			UserDefField1 IS NULL
			OR UserDefField1 = ''
	)
	THROW 50000, 'Invalid miscellaneous value', 1

	SELECT *
	FROM #Results

END
GO




USE [AUX_STAGE]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		Bill Vernon
-- Create date: 10/12/2018
-- Description:	Stage data for the Milliman Benchmarking census file based on the 
--				parameters in HPXR.stage.MillimanBenchmarkingCensusFileDataConfig
--				@LoadPriorRangeType determines how to handle NULL values in the configuration table date range fields.
--					If the start date is null, then start date set to the prior month when 'M'
--					If the start date is null, then start date set to the first month of the prior month's year when 'Y'
--					If the end date is null, then end date set to the prior month when 'M'
--					If the end date is null, then end date set to the prior month when 'Y'
-- =============================================
CREATE PROCEDURE [bi].[spMillimanBenchmarkingStageCensusFileData]
	@LoadPriorRangeType CHAR(1) 
AS
BEGIN

	SET NOCOUNT ON;

	-- validate parameter
	IF @LoadPriorRangeType NOT IN ('M', 'Y') OR @LoadPriorRangeType IS NULL
		THROW 50000, 'Invalid value for @LoadPriorRangeType.  Must be either ''M'' (month) or ''Y'' (year)', 1

	-- clear data from prior execution
	TRUNCATE TABLE bi.MillimanBenchmarkingCensusFileData

	-- reset identity field
	DBCC CHECKIDENT ('bi.MillimanBenchmarkingCensusFileData', RESEED, 1)

	DECLARE @MillimanBenchmarkingCensusFileDataConfigID SMALLINT
	DECLARE @StartYearMonth INT
	DECLARE @EndYearMonth INT
	DECLARE @Now DATETIME = GETDATE()
	DECLARE @LastMonth DATETIME = DATEADD(MONTH, -1, GETDATE())

	-- get cohort reporting configurations
	DECLARE curs CURSOR FOR 
	SELECT 
		MillimanBenchmarkingCensusFileDataConfigID,
		StartYearMonth,
		EndYearMonth
	FROM bi.MillimanBenchmarkingCensusFileDataConfig
	WHERE 
		-- limit to active cohort configurations
		Active = 1

	OPEN curs

	FETCH NEXT FROM curs INTO @MillimanBenchmarkingCensusFileDataConfigID, @StartYearMonth, @EndYearMonth

	-- handle null start and end values

	-- limit to prior month if values are null
	IF @LoadPriorRangeType = 'M'
	BEGIN
		SET @StartYearMonth = ISNULL(@StartYearMonth, YEAR(@LastMonth) * 100 + MONTH(@LastMonth))
		SET @EndYearMonth = ISNULL(@EndYearMonth, YEAR(@LastMonth) * 100 + MONTH(@LastMonth))
	END
	
	-- limit to start of prior month's year to prior month if values are null
	IF @LoadPriorRangeType = 'Y'
	BEGIN
		SET @StartYearMonth = ISNULL(@StartYearMonth, YEAR(@LastMonth) * 100 + 1)
		SET @EndYearMonth = ISNULL(@EndYearMonth, YEAR(@LastMonth) * 100 + MONTH(@LastMonth))
	END

	IF @StartYearMonth > @EndYearMonth 
		THROW 50000, '@StartYearMonth > @EndYearMonth.  This may be because if the StartYearMonth or EndYearMonth values is null in the configuration table, these values are set by this procedure', 1

	-- iterate over required cohorts to populate the staging table
	WHILE @@FETCH_STATUS = 0
	BEGIN

		INSERT INTO bi.MillimanBenchmarkingCensusFileData
		(
			MillimanBenchmarkingCensusFileDataConfigID,
			UserDefField1,
			UserDefField2,
			UserDefField3,
			LOB,
			PayerType,
			BENCH_YM,
			ZIP3,
			GENDER,
			AGE,
			MM_UNITS,
			PROD_ID,
			LastDayYearMonth
		)
		EXEC bi.spMillimanBenchmarkingGetDataForCohort 
			@MillimanBenchmarkingCensusFileDataConfigID = @MillimanBenchmarkingCensusFileDataConfigID, 
			@StartYearMonth = @StartYearMonth, 
			@EndYearMonth = @EndYearMonth
		
		FETCH NEXT FROM curs INTO @MillimanBenchmarkingCensusFileDataConfigID, @StartYearMonth, @EndYearMonth

	END

	CLOSE curs

	DEALLOCATE curs

END
GO




USE [AUX_STAGE]
GO

/****** Object:  StoredProcedure [bi].[spMillimanBenchmarkingLoadStagedOutputData]    Script Date: 11/20/2018 9:02:03 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		Bill Vernon
-- Create date: 11/16/2018
-- Description:	Load the staged Milliman benchmarking output data into the benchmarking output table.
--				For every cohort in staging, the corresponding cohort in the output table is deleted and
--				replaced with the cohort data from staging.
-- =============================================
CREATE PROCEDURE [bi].[spMillimanBenchmarkingLoadStagedOutputData]
AS
BEGIN
	
	SET NOCOUNT ON;

    DELETE A
	FROM AUX_DATA.bi.MillimanBenchmarkingInput A
	INNER JOIN bi.MillimanBenchmarkingInputStaging B
		ON A.UserDefField1 = B.UserDefField1
		AND A.UserDefField2 = B.UserDefField2
		AND A.UserDefField3 = B.UserDefField3

	DECLARE @LoadDateTime DATETIME = GETDATE()

	INSERT INTO AUX_DATA.bi.MillimanBenchmarkingInput
	(
	   [DateLoaded]
	  ,[UserDefField1]
      ,[UserDefField2]
      ,[UserDefField3]
      ,[LOB]
      ,[PayerType]
      ,[BENCH_YM]
      ,[ZIP3]
      ,[GENDER]
      ,[AGE]
      ,[MM_UNITS]
      ,[RX_UNITS]
      ,[DN_UNITS]
      ,[VS_UNITS]
      ,[PROD_ID]
      ,[PCP_COPAY]
      ,[SPEC_COPAY]
      ,[ER_COPAY]
      ,[URGENT_COPAY]
	)
	SELECT
		@LoadDateTime
		,[UserDefField1]
		,[UserDefField2]
		,[UserDefField3]
		,[LOB]
		,[PayerType]
		,[BENCH_YM]
		,[ZIP3]
		,[GENDER]
		,[AGE]
		,[MM_UNITS]
		,[RX_UNITS]
		,[DN_UNITS]
		,[VS_UNITS]
		,[PROD_ID]
		,[PCP_COPAY]
		,[SPEC_COPAY]
		,[ER_COPAY]
		,[URGENT_COPAY]
	FROM bi.MillimanBenchmarkingInputStaging

	TRUNCATE TABLE bi.MillimanBenchmarkingInputStaging

END
GO




--USE HPXR
--GO

--DROP TABLE IF EXISTS stage.MillimanBenchmarkingCensusFileData
--GO

--DROP TABLE IF EXISTS stage.MillimanBenchmarkingCensusFileDataConfig
--GO

--DROP PROCEDURE IF EXISTS stage.spMillimanBenchmarkingGetDataForCohort
--GO

--DROP PROCEDURE IF EXISTS stage.spMillimanBenchmarkingStageCensusFileData
--GO