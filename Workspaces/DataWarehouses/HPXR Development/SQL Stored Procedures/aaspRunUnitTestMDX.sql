IF OBJECT_ID('dbo.aaspRunUnitTestMDX') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.aaspRunUnitTestMDX
    IF OBJECT_ID('dbo.aaspRunUnitTestMDX') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.aaspRunUnitTestMDX >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.aaspRunUnitTestMDX >>>'
END
go

CREATE PROCEDURE dbo.aaspRunUnitTestMDX  
	@scriptType varchar(255)
	,@script varchar(max)
	,@dbName varchar(255)
	,@testResult decimal(27,4) OUTPUT

AS
/* test

exec aaspRunUnitTestMDX
	'MDX'
	,'select [Measures].[Member Months] on 0 from [Membership]'
	,'PS Enterprise Cube'
	,null
*/
-- ============================================================================
-- Name:    aaspRunUnitTestMDX.SQL
-- Auth:    James Hanson
-- Date:    10/21/2006
-- Desc:    Executes Unit Test Script
--          
-- Modifications:
-- Date			Name			Description
-- 2014-03-14	James Hanson	Initial Creation of Sproc
-- 2014-03-12	James Hanson	Added in logic for Stored Procedure (TSQL that starts with Exec)
-- 2015-04-20	James Hanson	Modified sproc names
-- ============================================================================


BEGIN

    SET NOCOUNT ON
 

-- Check to make sure all the parameters are correct.
    IF isnull(@scriptType,'') <> 'MDX' or isnull(@dbName,'') = ''
    BEGIN
        RAISERROR ('ERROR: aaspRunUnitTestMDX: All values not supplied', 16, 1)
        RETURN -1
    END


	CREATE TABLE #HPXRRunTest
    	(  	TEST_RESULT	decimal(24,4) NULL
    	)


	declare 
		@execCall varchar(max)
		,@query varchar(max)
		,@cubeServer varchar(255)
		,@connectionString varchar(max)
	
	set @execCall = ''
	set @query = @script
	--determine Cube server based on db servername where the sproc is being run. Currently we only have one set of dev/qa/prod servers for SSAS
	set @cubeServer=
	(
		select
			case 
				when upper(@@SERVERNAME) like '%DV%' then 'spf-sv-ssasdv1'
				when upper(@@SERVERNAME) like '%QA%' then 'spf-sv-ssasqa1'
				when upper(@@SERVERNAME) like '%PD%' then 'spf-sv-ssaspd1'
			else ''
		end
	)
	set @connectionString = 'DATA SOURCE = ' + @cubeServer + ';Initial Catalog = ' + @dbName + ';'
	set @execCall = 'Select * from OpenRowset(''MSOLAP'',''' + @connectionString + ''', ''' + @query + ''')'

-- If the script is MDX then run query
	IF @scriptType = 'MDX' and upper(@script) not like 'EXEC%'--indicates stored proc
	BEGIN
		
		-- Execute the MDX inside an UPDATE statement.
			--select @execCall

			INSERT INTO #HPXRRunTest
				exec(@execCall)


			IF @@ERROR > 0
	    	BEGIN
       		RAISERROR('ERROR: aaspRunUnitTestMDX: Could not execute validate query.',16,1)
	       		RETURN -1
	    	END
		

   
	
	END
	

	 --Set result as return value
	SELECT 	@testResult = TEST_RESULT
		FROM	#HPXRRunTest

	select *
	from #HPXRRunTest

	DROP TABLE #HPXRRunTest
	
    RETURN 
END
GO

IF OBJECT_ID('dbo.aaspRunUnitTestMDX') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.aaspRunUnitTestMDX >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.aaspRunUnitTestMDX >>>'
go

