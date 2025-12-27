
-- Testing: EXEC dbo.PR_ETL_WRAPUP

IF OBJECT_ID('dbo.PR_ETL_WRAPUP') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_ETL_WRAPUP
    IF OBJECT_ID('dbo.PR_ETL_WRAPUP') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_ETL_WRAPUP >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_ETL_WRAPUP >>>'
END
GO

CREATE PROCEDURE dbo.PR_ETL_WRAPUP

AS

--**********************************************************************
-- Script Name: PR_ETL_WRAPUP.SQL						
-- Creation Date: 8/18/2009							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: This script simply runs various TSQL statements at the end
--			of the ETL, and allows for time tracking of commands
-- 									
-- Dependencies: ETL needs to have completed	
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
-- Last Development/Refinement Edit: 6/20/2012  // JEP					
--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ====================================================================	
-- 9/2/2009		Jody Pilsworth	Commented out Billing_Fact Index Rebuild
--								and included Index drop and recreate in
--								Informatica ETL 
-- 6/20/2012	Jody Pilsworth	Commented out Index rebuilds on Accounting 
--								and Eligibility Fact due to etl optimization
--
--**********************************************************************

--USE HPXR

-- Declare Table variable to capture tsql execution times
--DECLARE @TsqlExecTime table
--	(
--		TSQL_Cmd nvarchar(1000) NOT NULL
--		,TSQL_Start datetime NOT NULL
--		,TSQL_End datetime NOT NULL
--		,TSQL_RunTime_Mins decimal (12,4) NOT NULL
--	)

-- Create TSQL Results Table if doesn't exists
IF OBJECT_ID('dbo.TSQL_EXEC_TIME') IS NULL
BEGIN
	CREATE TABLE dbo.TSQL_EXEC_TIME
	(
		TSQL_Cmd nvarchar(1000) NOT NULL
		,TSQL_Start datetime NOT NULL
		,TSQL_End datetime NOT NULL
		,TSQL_RunTime_Mins decimal (12,4) NOT NULL
	)
END
IF OBJECT_ID('dbo.TSQL_EXEC_TIME') IS NOT NULL
BEGIN
	TRUNCATE TABLE dbo.TSQL_EXEC_TIME
END

-- Insert TSQL Commands
INSERT INTO dbo.TSQL_EXEC_TIME VALUES (N' EXEC dbo.PR_POST_ETL_TEMP_CORRECTIONS','1/1/1900','1/1/1900',0.0) 
INSERT INTO dbo.TSQL_EXEC_TIME VALUES (N' EXEC dbo.PR_HPXR_CODE_MGMT_POST_LOAD','1/1/1900','1/1/1900',0.0) 
--INSERT INTO dbo.TSQL_EXEC_TIME VALUES (N' ALTER INDEX ALL ON dbo.ACCOUNTING_FACT REBUILD WITH (FILLFACTOR = 90, SORT_IN_TEMPDB = ON,ONLINE = ON,STATISTICS_NORECOMPUTE = ON)','1/1/1900','1/1/1900',0.0) 
--INSERT INTO dbo.TSQL_EXEC_TIME VALUES (N' ALTER INDEX ALL ON dbo.BILLING_FACT REBUILD WITH (FILLFACTOR = 90, SORT_IN_TEMPDB = ON,ONLINE = ON,STATISTICS_NORECOMPUTE = ON)','1/1/1900','1/1/1900',0.0) 
--INSERT INTO dbo.TSQL_EXEC_TIME VALUES (N' ALTER INDEX ALL ON dbo.ELIGIBILITY_FACT REBUILD WITH (FILLFACTOR = 90, SORT_IN_TEMPDB = ON,ONLINE = ON,STATISTICS_NORECOMPUTE = ON)','1/1/1900','1/1/1900',0.0) 

-- Testing: Select * From dbo.TSQL_EXEC_TIME Order By TSQL_Cmd,TSQL_Start

-- Cursor to cycle through TSQL Commands
DECLARE @TSQL_Cmd nvarchar(1000),@TSQL_Start datetime,@TSQL_End datetime,@TSQL_RunTime_Mins Decimal (12,4)
DECLARE CTSQL CURSOR FOR SELECT TSQL_Cmd,TSQL_Start,TSQL_End,TSQL_RunTime_Mins FROM dbo.TSQL_EXEC_TIME
OPEN CTSQL
FETCH NEXT FROM CTSQL INTO @TSQL_Cmd,@TSQL_Start,@TSQL_End,@TSQL_RunTime_Mins
WHILE @@FETCH_STATUS = 0
   BEGIN
		-- Setting vars and executing TSQL
		--SELECT @TSQL_Cmd,@TSQL_Start,@TSQL_End,@TSQL_RunTime_Mins
		SELECT @TSQL_Start = GetDate()
		EXECUTE sp_executesql @TSQL_Cmd
		SELECT @TSQL_End = GetDate() 
		SELECT @TSQL_RunTime_Mins = (DATEDIFF(second,@TSQL_Start,@TSQL_End)*1.0)/60
		UPDATE dbo.TSQL_EXEC_TIME 
			SET TSQL_Start = @TSQL_Start
				,TSQL_End = @TSQL_End
				,TSQL_RunTime_Mins = @TSQL_RunTime_Mins
			WHERE CURRENT OF CTSQL
		--SELECT @TSQL_Cmd,@TSQL_Start,@TSQL_End,@TSQL_RunTime_Mins

		-- Fetching Next Record
		FETCH NEXT FROM CTSQL INTO @TSQL_Cmd,@TSQL_Start,@TSQL_End,@TSQL_RunTime_Mins
   END
CLOSE CTSQL
DEALLOCATE CTSQL


-- Send Updates via Email
--EXEC msdb.dbo.sp_send_dbmail
--    @recipients = 'jpilsworth@pacificsource.com',
--    @query = 'Select * From @TsqlExecTime' ,
--    @subject = 'Results -- PR_ETL_WRAPUP',
--    @attach_query_result_as_file = 1 

GO

IF OBJECT_ID('dbo.PR_ETL_WRAPUP') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_ETL_WRAPUP >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_ETL_WRAPUP >>>'
GO
