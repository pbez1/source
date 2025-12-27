IF OBJECT_ID('dbo.aaspRunUnitTest') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.aaspRunUnitTest
    IF OBJECT_ID('dbo.aaspRunUnitTest') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.aaspRunUnitTest >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.aaspRunUnitTest >>>'
END
go

CREATE PROCEDURE dbo.aaspRunUnitTest  
	@scriptType varchar(255)
	,@script varchar(max)
	,@testResult decimal(27,4) OUTPUT

AS
/* test

exec aaspRunUnitTest
	'TSQL'
	,'exec unitTestSprocTest'
	--,'SELeCT 99999999999'
	,null
*/
-- ============================================================================
-- Name:    aaspRunUnitTest.SQL
-- Auth:    James Hanson
-- Date:    10/21/2006
-- Desc:    Executes Unit Test Script
--          
-- Modifications:
-- Date			Name			Description
-- 2014-02-28	James Hanson	Initial Creation of Sproc
-- 2014-03-12	James Hanson	Added in logic for Stored Procedure (TSQL that starts with Exec)
--
-- ============================================================================


BEGIN

    SET NOCOUNT ON
 

-- Check to make sure all the parameters are correct.
    IF isnull(@scriptType,'') = '' or isnull(@script,'') = ''
    BEGIN
        RAISERROR ('ERROR: aaspRunUnitTest: All values not suppplied', 16, 1)
        RETURN -1
    END

	CREATE TABLE #HPXRRunTest
    	(  	TEST_RESULT	decimal(27,4) NULL
    	)


-- If the validation is TSQL then run query
	IF @scriptType = 'TSQL' and upper(@script) not like 'EXEC%'--indicates stored proc
	BEGIN
    	
	-- Insert a row into the temp table. It is easier to update this row with the value
	-- from the dynamic SQL rather than doing an insert. It also protects against
	-- running DML statements.
    	INSERT INTO #HPXRRunTest VALUES (0)

    	IF @@ERROR > 0
    	BEGIN
        	RAISERROR('ERROR: aaspRunUnitTest: Could not insert row into #HPXRRunTest.',16,1)
        	RETURN -1
    	END

		
-- Execute the validate SQL inside an UPDATE statement.
			EXECUTE ('UPDATE #HPXRRunTest SET TEST_RESULT = CONVERT(VARCHAR, (' + @script + '))')

			IF @@ERROR > 0
	    	BEGIN
       		RAISERROR('ERROR: aaspRunUnitTest: Could not execute validate query.',16,1)
	       		RETURN -1
	    	END
		

   
	
	END
	
	--stored proc call (used for complex queries that need to use temp tables, etc)
	else IF @scriptType = 'TSQL' and upper(@script) like 'EXEC%'
	BEGIN
		INSERT INTO #HPXRRunTest
			EXECUTE  (@script)
		IF @@ERROR > 0
	    		BEGIN
	       			RAISERROR('ERROR: aaspRunUnitTest: Could not execute procedure.',16,1)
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

IF OBJECT_ID('dbo.aaspRunUnitTest') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.aaspRunUnitTest >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.aaspRunUnitTest >>>'
go


GRANT EXECUTE on dbo.aaspRunUnitTest to infoadmin
GO