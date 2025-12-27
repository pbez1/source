USE HPXR
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Bill Vernon
-- Create date: 9/27/2019
-- Description:	1.  Tests that data exists for each expected month
--				2.  Tests that data exists for each possible OHP ID first letter
-- =============================================
CREATE PROCEDURE dbo.spUT_MEDICAID_820_PROCESSED
	@TestType VARCHAR(10) -- Use either MONTH, OHP ID
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE @Count INT
	SELECT @Count = COUNT(*) FROM HPXR.dbo.MEDICAID_820_PROCESSED

	WAITFOR DELAY '00:00:15'

	-- table still loading so return 0 to ignore for today
	IF @Count <> (SELECT COUNT(*) FROM dbo.vwMEDICAID_820_PROCESSED)
	BEGIN
		RETURN 0
	END

	IF LOWER(@TestType) = 'month' 
	BEGIN

		SELECT COUNT(DD.YEAR_MONTH) -- number of months with errors
		FROM 
		(
			SELECT DISTINCT YEAR_MONTH
			FROM dbo.vwDATE_DIM
		) DD
			-- join to check MEDICAID_820_PROCESSED for months with no data.
			LEFT OUTER JOIN
			(
				SELECT DISTINCT YEARMONTH
				FROM dbo.vwMEDICAID_820_PROCESSED
			) MED
			ON CAST(DD.YEAR_MONTH AS VARCHAR(6)) = MED.YEARMONTH
		WHERE
			-- find months with no data
			MED.YEARMONTH IS NULL
			-- earliest month of data is 10/2006
			AND DD.YEAR_MONTH BETWEEN 200610 AND 
			-- only check through month prior to current month
			(YEAR(GETDATE()) * 100 + MONTH(DATEADD(MONTH, -1, GETDATE())))
			AND 
			-- exclude these months
			DD.YEAR_MONTH NOT IN (200612, 200702)

	END
	ELSE IF LOWER(@TestType) = 'ohp id'
	BEGIN

			SELECT MAX(HasError)
			FROM 
			(
				SELECT 
					CASE
						WHEN COUNT(*) > 1 THEN 1 
						ELSE 0 
					END HasError
				FROM dbo.vwMEDICAID_820_PROCESSED 
				WHERE 
					LEFT(OMAP_ID, 1) NOT IN
						-- known OHP ID first letters
						('0','1','A','B','C','D','E','F','G','H','I','J','K','L',
						 'M','N','O','P','Q','R','S','T','U','V','W','X','Y','Z')

				UNION 

				SELECT 
					CASE 
						-- count not equal to the number of expected distinct OHP ID first letters
						WHEN COUNT(DISTINCT LEFT(OMAP_ID, 1)) <> 28 THEN 1 
						ELSE 0 
					END HasError
				FROM dbo.vwMEDICAID_820_PROCESSED
			) T

	END
	ELSE THROW 50000, 'Invalid test type parameter', 1

END
GO
