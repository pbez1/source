USE HPXR

IF OBJECT_ID('dbo.spInsightEvaluateScheduleScript') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightEvaluateScheduleScript
    IF OBJECT_ID('dbo.spInsightEvaluateScheduleScript') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightEvaluateScheduleScript >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightEvaluateScheduleScript >>>'
END
go

CREATE PROCEDURE dbo.spInsightEvaluateScheduleScript  
	@script varchar(max)
	,@scheduleScriptResult bit OUTPUT

AS
/* test

exec spInsightEvaluateScheduleScript
	'select 1'
	,null
*/
-- ============================================================================
-- Name:    spInsightEvaluateScheduleScript.SQL
-- Auth:    James Hanson
-- Date:    10/21/2006
-- Desc:    Excutes a script that will return a bit. Used to determine if an Insight Process Group
--			schedule should be processed
--          
-- Modifications:
-- Date			Name			Description
-- 2017-01-31	James Hanson	Initial Creation of Sproc (ripped from aaspRunUnitTest
--
-- ============================================================================


BEGIN

    SET NOCOUNT ON

	declare @updateScript varchar(max)
		,@updateScriptTest varchar(max)
   
   	CREATE TABLE #ScheduleScriptResult
    	(  	ScheduleScriptResult bit NULL
    	)

	INSERT INTO #ScheduleScriptResult VALUES (0)

	-- Insert a row into the temp table. It is easier to update this row with the value
	-- from the dynamic SQL rather than doing an insert. It also protects against
	-- running DML statements.
    
	IF @@ERROR > 0
    BEGIN
        RAISERROR('ERROR: spInsightEvaluateScheduleScript: Could not insert row into #ScheduleScriptResult.',16,1)
        RETURN -1
    END	
		
--Set the Update Script
	set @updateScript =
		'UPDATE #ScheduleScriptResult SET ScheduleScriptResult = convert(bit,('
		+ @script
		+ '))'
		
--Evaluate the Script for fishiness (by no means is this a complete set... more work needs to be done if ever pointed externally)
	set @updateScriptTest = UPPER(@updateScript)

	IF @updateScriptTest like '%INSERT%' OR @updateScriptTest like '%DELETE%' or @updateScriptTest like '%DROP%'
		or @updateScriptTest not like UPPER('UPDATE #ScheduleScriptResult SET ScheduleScriptResult = convert(bit,(%))')
	BEGIN
    RAISERROR('ERROR: spInsightEvaluateScheduleScript: Script is suspicous.',16,1)
	    RETURN -1
	END

-- Execute the validate SQL inside an UPDATE statement.
	EXECUTE (@updateScript)
	
	IF @@ERROR > 0
	BEGIN
    RAISERROR('ERROR: spInsightEvaluateScheduleScript: Could not execute validate query.',16,1)
	    RETURN -1
	END
		
	 --Set result as return value
	SELECT 	@scheduleScriptResult = ScheduleScriptResult
		FROM	#ScheduleScriptResult

	select *
	from #ScheduleScriptResult

	DROP TABLE #ScheduleScriptResult
	
    RETURN 
END
GO

IF OBJECT_ID('dbo.spInsightEvaluateScheduleScript') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.spInsightEvaluateScheduleScript >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightEvaluateScheduleScript >>>'
go

