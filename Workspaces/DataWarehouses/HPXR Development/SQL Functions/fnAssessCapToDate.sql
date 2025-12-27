USE HPXR
GO
DROP FUNCTION dbo.fnAssessCapToDate
GO
CREATE FUNCTION dbo.fnAssessCapToDate
(
	@IN_CRME_COV_FROM_DT DATETIME
	,@IN_CRME_ME_MONTHS DECIMAL(12,4)
) RETURNS DATETIME
/**********************************************************************
Author:			Jody Pilsworth
Create date:	11/18/2016
Description:	Function to pass in Cap FROM Date and the Cap member
				months and assess and return a Cap TO date

Assumptions:	Range for partial months is between -1 and 1.
				Two records > 1 were found but those were old.

-----------------------------------------------------------------------
Change Log:
Date		Developer		Change
-----------------------------------------------------------------------
11/18/2016	JPilsworth		Created
**********************************************************************/
BEGIN

	--Test Execution:  Select Test1 = dbo.fnAssessCapToDate ('2016-11-01',-.5)

	-- Declare Working Variables
	DECLARE @ABS_CRME_ME_MONTHS AS DECIMAL(12,4)
	DECLARE @DAYS_FROM_START AS INTEGER
	DECLARE @CRME_COV_FROM_DT DATETIME
	DECLARE @CAP_TO_DATE AS DATETIME
	DECLARE @END_DT1 AS DATETIME
	DECLARE @END_DT2 AS DATETIME
	--DECLARE @END_DT3 AS DATETIME
	--DECLARE @END_DT4 AS DATETIME
	--DECLARE @END_DT5 AS DATETIME
	--DECLARE @END_DT6 AS DATETIME

	-- Testing:
	--DECLARE @IN_CRME_COV_FROM_DT DATETIME
	--DECLARE @IN_CRME_ME_MONTHS DECIMAL(12,4)
	--SET @IN_CRME_ME_MONTHS = -.5
	--SET @IN_CRME_COV_FROM_DT = '2016-11-01 00:00:00.000'

	-- Set Working Variables
	SET @ABS_CRME_ME_MONTHS = ABS(@IN_CRME_ME_MONTHS)
	SET @END_DT1 = EOMONTH(@IN_CRME_COV_FROM_DT)
	SET @END_DT2 = EOMONTH(DATEADD(MONTH,1,(@IN_CRME_COV_FROM_DT)))
	--SET @END_DT3 = EOMONTH(DATEADD(MONTH,2,(@IN_CRME_COV_FROM_DT)))
	--SET @END_DT4 = EOMONTH(DATEADD(MONTH,3,(@IN_CRME_COV_FROM_DT)))
	--SET @END_DT5 = EOMONTH(DATEADD(MONTH,4,(@IN_CRME_COV_FROM_DT)))
	--SET @END_DT6 = EOMONTH(DATEADD(MONTH,5,(@IN_CRME_COV_FROM_DT)))

	-- Calculating Days from start variable
	SELECT @DAYS_FROM_START =
	 CASE 
		WHEN @ABS_CRME_ME_MONTHS = 0 
			THEN DAY(@IN_CRME_COV_FROM_DT)
		WHEN @ABS_CRME_ME_MONTHS > 0 and @ABS_CRME_ME_MONTHS < 1 
			THEN ROUND((@ABS_CRME_ME_MONTHS * DAY(@END_DT1)),0)
		WHEN @ABS_CRME_ME_MONTHS = 1 
			THEN DAY(@END_DT1)
		WHEN @ABS_CRME_ME_MONTHS > 1 and @ABS_CRME_ME_MONTHS < 2 
			THEN ROUND((@ABS_CRME_ME_MONTHS * (DAY(@END_DT1) + DAY(@END_DT2))),0)
		WHEN @ABS_CRME_ME_MONTHS = 2	--Special limited case
			THEN DAY(@END_DT1) + DAY(@END_DT2)
		ELSE DAY(@END_DT1)
	 END 

	-- Calculating Cap TO Date 
	SELECT @CAP_TO_DATE =
	 CASE 
		WHEN @ABS_CRME_ME_MONTHS = 0 
			THEN @IN_CRME_COV_FROM_DT
		WHEN @ABS_CRME_ME_MONTHS > 0 and @ABS_CRME_ME_MONTHS < 1 
			THEN DATEADD(DAY,ROUND((@ABS_CRME_ME_MONTHS * DAY(@END_DT1)),0)-1,@IN_CRME_COV_FROM_DT)
		WHEN @ABS_CRME_ME_MONTHS = 1 
			THEN @END_DT1
		WHEN @ABS_CRME_ME_MONTHS > 1 and @ABS_CRME_ME_MONTHS < 2 
			THEN DATEADD(DAY,ROUND((@ABS_CRME_ME_MONTHS * (DAY(@END_DT1) + DAY(@END_DT2))),0)-1,@IN_CRME_COV_FROM_DT)
		WHEN @ABS_CRME_ME_MONTHS = 2
			THEN @END_DT2
		ELSE @END_DT1
	 END 

	-- Testing Output and calculations
	--SELECT 
	--	@IN_CRME_ME_MONTHS AS MM
	--	,@ABS_CRME_ME_MONTHS AS ABS_MM
	--	,@IN_CRME_COV_FROM_DT AS CapFromDate
	--	,@END_DT1 AS CapToDate1
	--	,@END_DT2 AS CapToDate2
	--	--,@END_DT3 AS CapToDate3
	--	--,@END_DT4 AS CapToDate4
	--	--,@END_DT5 AS CapToDate5
	--	--,@END_DT6 AS CapToDate6
	--	,@DAYS_FROM_START AS DaysFromStart
	--	,@CAP_TO_DATE AS CalcCapToDate

	-- Final output Select
	RETURN (SELECT @CAP_TO_DATE)

END;
GO