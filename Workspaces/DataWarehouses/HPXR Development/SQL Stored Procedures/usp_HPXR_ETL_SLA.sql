-- Testing: EXEC dbo.usp_HPXR_ETL_SLA
-- Testing: EXEC dbo.usp_HPXR_ETL_SLA 2012,4
-- Testing: EXEC dbo.usp_HPXR_ETL_SLA 2012,3

-- Production Informatica Repository Database
--USE REP_910_HPXR_PROD
--GO

IF OBJECT_ID('dbo.usp_HPXR_ETL_SLA') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.usp_HPXR_ETL_SLA
    IF OBJECT_ID('dbo.usp_HPXR_ETL_SLA') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.usp_HPXR_ETL_SLA >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.usp_HPXR_ETL_SLA >>>'
END
GO

CREATE PROCEDURE dbo.usp_HPXR_ETL_SLA

	-- Required Parameters:
	@Year integer = NULL,
	@Month integer = NULL
	-- Optional Parameters:
	-- None currently

AS 

-- ************************************************************************
-- Procedure Name: dbo.usp_HPXR_ETL_SLA					
-- Creation Date: 5/18/2012							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: Compiles HPXR ETL Refresh Time SLA statistics
--
-- Dependencies: <list any programming dependencies - tables, etc.>	
--			1. dbo.vwREP_WORKLET_SUMMARY
--			2. dbo.vwREP_SESSION_SUMMARY
--									
-- Input Parameters: <list any input parameters>			
--									
-- Output Parameters: <list any output parameters>			
--									
-- Return Status: <list any return codes>				
--									
-- Usage: <a sample usage statement>					
--									
-- Local Variables/Tables: <list all local variables/tables used>	
--									
-- Called By: <what this is called by>					
--									
-- Calls: <anything this script calls>					
--									
-- Data Modifications: <any modifications to tables>			
--									
-- Last Development/Refinement Edit: 5/18/2012				
--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	05/18/2012	Jody Pilsworth	Created
--
-- ************************************************************************

SET NOCOUNT ON

-- Testing:
--Declare @Month integer, @Year integer
Declare @YearParm table (MeasureYear integer)
Declare @MonthParm table (MeasureMonth integer)
--Set @Year = NULL
--Set @Month = NULL
--Set @Year = 2012
--Set @Month = 4
-- Setting Default Parm values
--Select @Year =
--	CASE
--		WHEN ISNULL(@Year,0)=0 THEN YEAR(GetDate())
--		ELSE @Year
--	END
--Select @Month =
--	CASE
--		WHEN ISNULL(@Month,0)=0 THEN MONTH(GetDate())
--		ELSE @Month
--	END

-- Declare and initialize a variable to hold @@ERROR.
DECLARE @ErrorSave INT
SET @ErrorSave = 0

-- Save any nonzero @@ERROR value.
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR

-- Creating Default Temp Parm Tables when no parms supplied at runtime
IF ISNULL(@Year,0)=0
 BEGIN
	Insert Into @YearParm
	Select Distinct YEAR(START_DT)
	From dbo.vwREP_SESSION_SUMMARY
 END
ELSE
 BEGIN
	Insert Into @YearParm Select @Year
 END
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR

IF ISNULL(@Month,0)=0
 BEGIN
	Insert Into @MonthParm
	Select Distinct MONTH(START_DT) AS MeasureMonth
	From dbo.vwREP_SESSION_SUMMARY
 END
ELSE
 BEGIN
	Insert Into @MonthParm Select @Month
 END
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR

--Select * From @YearParm
--Select * From @MonthParm

-- HPXR ETL SLA Stats Query
Select 
	StartMonthYear
	,StartMonth
	,StartMonthNumber
	,Count(*) as TotalDays
	,Sum(SLAMet) DaysSLAMet
	,(1.00 * SUM(SLAMet) / Count(*)) as SLAPercentage
	,AVG(ETL_Minutes) as AVGETLMinutes
	,AVG(ETL_HOURS) as AVGETLHours 
From 
	(	
		Select 
			  S.WORKFLOW_ID
			  ,S.WORKFLOW_NAME
			  ,S.START_DT_NOTIME
			  ,S.START_WEEKDAY
			  ,S.START_DT
			  ,DATEPART(year,S.START_DT) as StartMonthYear
			  ,DATEPART(month,S.START_DT) as StartMonthNumber
			  ,DATENAME(month,S.START_DT) as StartMonth
			  ,E.END_DT
			  ,S.ETL_START_TIME
			  ,E.ETL_END_TIME
			  ,CASE WHEN Cast(ETL_END_TIME AS Float) < 8 THEN 1 ELSE 0 END as SLAMet
			  ,(1.0*DATEDIFF(SECOND,S.START_DT,E.END_DT))/60/60 AS ETL_HOURS
			  ,(1.0*DATEDIFF(SECOND,S.START_DT,E.END_DT))/60 AS ETL_MINUTES
		From
			  (
					Select 
						  WORKFLOW_ID
						  ,WORKFLOW_NAME
						  ,START_DT_NOTIME
						  ,START_WEEKDAY
						  ,START_DT
						  ,Rtrim(Cast(DatePart(hour,START_DT) AS varchar(5))) + '.' + CASE WHEN Cast(DatePart(minute,START_DT) AS integer) < 10 THEN '0' + Rtrim(Cast(DatePart(minute,START_DT) AS varchar(5))) ELSE Rtrim(Cast(DatePart(minute,START_DT) AS varchar(5))) END AS ETL_START_TIME
						  --,cast((cast(DatePart(hour,START_DT) as varchar(5)) + '.' + cast(DatePart(minute,START_DT) as varchar(5))) as float)  AS ETL_START_TIME
					From dbo.vwREP_WORKLET_SUMMARY
					Where WORKLET_NAME = 'wl_INITIALIZE' --AND START_DT_NOTIME = '5/15/2012'
			  ) AS S
			  INNER JOIN
			  (
					Select 
						  WORKFLOW_ID
						  ,WORKFLOW_NAME
						  ,START_DT_NOTIME
						  ,START_WEEKDAY
						  ,END_DT
						  ,Rtrim(Cast(DatePart(hour,END_DT) AS varchar(5))) + '.' + CASE WHEN Cast(DatePart(minute,END_DT) AS integer) < 10 THEN '0' + Rtrim(Cast(DatePart(minute,END_DT) AS varchar(5))) ELSE Rtrim(Cast(DatePart(minute,END_DT) AS varchar(5))) END AS ETL_END_TIME
						  --,cast((cast(DatePart(hour,END_DT) as varchar(5)) + '.' + cast(DatePart(minute,END_DT) as varchar(5))) as float)  AS ETL_END_TIME
					From dbo.vwREP_WORKLET_SUMMARY
					Where WORKLET_NAME = 'wl_FACTS' --AND START_DT_NOTIME = '5/15/2012'
			  ) AS E
			  ON S.WORKFLOW_ID = E.WORKFLOW_ID
					AND S.START_DT_NOTIME = E.START_DT_NOTIME
					AND S.START_WEEKDAY = E.START_WEEKDAY
	) as SummaryLevel
Where 
	START_WEEKDAY NOT IN ('Saturday','Sunday')
	AND StartMonthYear IN (Select MeasureYear From @YearParm)
	AND StartMonthNumber IN (Select MeasureMonth From @MonthParm)
Group by 
	StartMonthYear
	, StartMonth 
	, StartMonthNumber
Order by 
	StartMonthYear
	, StartMonthNumber DESC

-- Save any nonzero @@ERROR value.
IF (@@ERROR <> 0)
   SET @ErrorSave = @@ERROR

-- Returns 0 if an error occurred; otherwise returns the last error.
RETURN @ErrorSave

SET NOCOUNT OFF

GO

IF OBJECT_ID('dbo.usp_HPXR_ETL_SLA') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.usp_HPXR_ETL_SLA >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.usp_HPXR_ETL_SLA >>>'
GO

