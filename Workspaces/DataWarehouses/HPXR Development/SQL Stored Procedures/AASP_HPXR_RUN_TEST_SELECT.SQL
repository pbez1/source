IF OBJECT_ID('dbo.AASP_HPXR_RUN_TEST_SELECT') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.AASP_HPXR_RUN_TEST_SELECT
    IF OBJECT_ID('dbo.AASP_HPXR_RUN_TEST_SELECT') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.AASP_HPXR_RUN_TEST_SELECT >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.AASP_HPXR_RUN_TEST_SELECT >>>'
END
go

CREATE PROCEDURE dbo.AASP_HPXR_RUN_TEST_SELECT    @p_test_sql1 VARCHAR(500), 
                                    @p_test_sql2 VARCHAR(500) = ' ',
				    				@p_test_sql_type VARCHAR(20), 
                                    @p_test_result VARCHAR(255) OUTPUT,
                                    @p_test_result_datatype VARCHAR(20),
									@p_test_parameter_datatype VARCHAR(20) = 'NONE',
                                    @p_test_database VARCHAR(30) OUTPUT,
                                    @p_test_server VARCHAR(30) OUTPUT,
				    				@p_test_run_date DATETIME OUTPUT
AS

-- ============================================================================
-- Name:    AASP_HPXR_RUN_TEST_SELECT.SQL
-- Auth:    Stefan Estus
-- Date:    10/21/2006
-- Desc:    Create the primary MSSQL stored procedure that will execute
--          the SQL stored in the TEST_LIBRARY table.
--	    An instance of this stored procedure should be placed
--          in each database to be validated.
--          
-- Vers:    1.0
--
-- Modifications:
-- Date			Name			Description
-- 3/5/2010		Jody Pilsworth	Increased SQL vars to 500
-- ============================================================================

DECLARE

    @v_test_result_datatype     VARCHAR(20),
    @v_test_parameter_datatype 	VARCHAR(20),
	@v_test_sql_type			VARCHAR(20),
	@v_return					INT,
	@v_proc_output				VARCHAR(255),
	@v_proc_output_money		MONEY,
	@v_test_sql2_money			MONEY,
	@v_today					DATETIME					

BEGIN

    SET NOCOUNT ON
 
-- Set up a few variables to make life easier.
    SET @v_test_result_datatype = UPPER(@p_test_result_datatype)
    SET @v_test_parameter_datatype = UPPER(@p_test_parameter_datatype)
	SET @v_test_sql_type = UPPER(@p_test_sql_type)

-- Check to make sure all the parameters are correct.
    IF @v_test_result_datatype IS NULL OR @v_test_result_datatype = ''
    BEGIN
        RAISERROR ('ERROR: AASP_HPXR_RUN_TEST_SELECT: No value supplied for parameter @p_test_result_datatype.', 16, 1)
        RETURN -1
    END

    IF @v_test_result_datatype NOT IN ('INT', 'CHAR', 'VARCHAR', 'DATETIME', 'MONEY')
    BEGIN
        RAISERROR ('ERROR: AASP_HPXR_RUN_TEST_SELECT: @p_test_result_datatype must be one of {INT, CHAR, VARCHAR, DATETIME, MONEY}.', 16, 1)
        RETURN -1
    END

    IF @v_test_sql_type = 'PROCEDURE' AND @p_test_sql2 IS NOT NULL 
	   AND @v_test_parameter_datatype NOT IN ('INT', 'CHAR', 'VARCHAR', 'DATETIME', 'MONEY')
    BEGIN
        RAISERROR ('ERROR: AASP_HPXR_RUN_TEST_SELECT: @p_test_parameter_datatype must be one of {INT, CHAR, VARCHAR, DATETIME, MONEY}.', 16, 1)
        RETURN -1
    END

    IF @v_test_sql_type IS NULL OR @v_test_sql_type = ''
    BEGIN
        RAISERROR ('ERROR: AASP_HPXR_RUN_TEST_SELECT: No value supplied for parameter @p_test_sql_type.', 16, 1)
        RETURN -1
    END

    IF @v_test_sql_type NOT IN ('SQL', 'PROCEDURE')
    BEGIN
        RAISERROR ('ERROR: AASP_HPXR_RUN_TEST_SELECT: @p_test_sql_type must be one of {SQL, PROCEDURE}.', 16, 1)
        RETURN -1
    END

-- If the validation is a simple SQL then do the following.
	IF @v_test_sql_type = 'SQL'
	BEGIN

-- #TEMP_TEST will hold the result until we return it via the procs parameters.
    	CREATE TABLE #HPXRRunTest
    	(  	TEST_RESULT			VARCHAR(255) NULL
    	)

    	IF @@ERROR > 0
    	BEGIN
        	RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not create #TEMP_TEST table.',16,1)
        	RETURN -1
    	END

-- Insert a row into the temp table. It is easier to update this row with the value
-- from the dynamic SQL rather than doing an insert. It also protects against
-- running DML statements.
    	INSERT INTO #HPXRRunTest VALUES ('ERROR')

    	IF @@ERROR > 0
    	BEGIN
        	RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not insert row into #HPXRRunTest.',16,1)
        	RETURN -1
    	END

		IF @v_test_result_datatype != 'MONEY'
		BEGIN

-- Execute the validate SQL inside an UPDATE statement.
			EXECUTE ('UPDATE #HPXRRunTest SET TEST_RESULT = (' + @p_test_sql1 + @p_test_sql2 + ')')

			IF @@ERROR > 0
	    	BEGIN
	       		RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate query (!MONEY).',16,1)
	       		RETURN -1
	    	END
		END

		IF @v_test_result_datatype = 'MONEY'
		BEGIN

-- Execute the validate SQL inside an UPDATE statement.
			EXECUTE ('UPDATE #HPXRRunTest SET TEST_RESULT = CONVERT(VARCHAR, (' + @p_test_sql1 + @p_test_sql2 + '))')

			IF @@ERROR > 0
	    	BEGIN
       		RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate query (MONEY).',16,1)
	       		RETURN -1
	    	END
		END

-- Get the value from the temp table and put it into the output parameter.
		SELECT 	@p_test_result = TEST_RESULT
		FROM	#HPXRRunTest

		IF @@ERROR > 0
	    BEGIN
	       	RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate query.',16,1)
	       	RETURN -1
	    END

    	DROP TABLE #HPXRRunTest

	END

-- If a procedure call was passed then do the following.
-- @p_test_sql2 is assumed to be the a value to pass as a parameter.
-- For now the procedure can only pass back one parameter. The datatype
-- of the parameter is determined by @v_test_result_datatype
	IF @v_test_sql_type = 'PROCEDURE'
	BEGIN

-- If there are no parameters then do the following.
		IF @p_test_sql2 = ' ' 
		BEGIN

-- If the result datatype is MONEY we will need to do a conversion.
			IF @v_test_result_datatype != 'MONEY'
			BEGIN

				EXECUTE @v_return = @p_test_sql1 @v_proc_output OUTPUT
			
				IF @@ERROR > 0
	    		BEGIN
	       			RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate procedure (!MONEY).',16,1)
	       			RETURN -1
	    		END
			END
			ELSE
			BEGIN

				EXECUTE @v_return = @p_test_sql1 @v_proc_output_money OUTPUT
			
				IF @@ERROR > 0
	    		BEGIN
	       			RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate procedure (MONEY).',16,1)
	       			RETURN -1
	    		END

-- Convert the MONEY value to a VARCHAR so we can use the value.
				SET @v_proc_output = CONVERT(VARCHAR(255), @v_proc_output_money)

			END

			IF @v_return != 0 
			BEGIN
	       		RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Non zero return code from procedure call.' ,16,1)
	       		RETURN -1
			END

-- For a procedure call we do not need to use the temp table.
			SET @p_test_result = @v_proc_output

		END

-- If there is a parameter then do the following.
		ELSE
		BEGIN

-- If the keyword GETDATE is present then use the current date and time.
			IF @p_test_sql2 = 'GETDATE'
			BEGIN

				SET @v_today = GETDATE()

				IF @v_test_result_datatype != 'MONEY'
				BEGIN
					EXECUTE @v_return = @p_test_sql1 @v_proc_output OUTPUT, @v_today

					IF @@ERROR > 0
	    			BEGIN
	       				RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate procedure (GETDATE).',16,1)
	       				RETURN -1
	    			END
				END
				ELSE
				BEGIN
					EXECUTE @v_return = @p_test_sql1 @v_proc_output_money OUTPUT, @v_today
					SET @v_proc_output = CONVERT(VARCHAR(255), @v_proc_output_money)
				
					IF @@ERROR > 0
	    			BEGIN
	       				RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate procedure (GETDATE, MONEY).',16,1)
	       				RETURN -1
	    			END
				END

			END
			ELSE
			BEGIN

-- There is a parameter and it is not the keyword GETDATE. Use @v_test_parameter_datatype
-- to properly set up the procedure call.	
-- All DATETIME parameters should be passed in the form 2006-07-20 16:22:48.560
				IF @v_test_parameter_datatype != 'MONEY'
				BEGIN

					IF @v_test_result_datatype != 'MONEY'
					BEGIN
						EXECUTE @v_return = @p_test_sql1 @v_proc_output OUTPUT, @p_test_sql2

						IF @@ERROR > 0
	    				BEGIN
	       					RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate procedure (!MONEY, PARM).',16,1)
	       					RETURN -1
	    				END
					END
					ELSE
					BEGIN
						EXECUTE @v_return = @p_test_sql1 @v_proc_output_money OUTPUT, @p_test_sql2
				
						IF @@ERROR > 0
	    				BEGIN
	       					RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate procedure (!MONEY, MONEY).',16,1)
	       					RETURN -1
	    				END

						SET @v_proc_output = CONVERT(VARCHAR(255), @v_proc_output_money)
					END
				END
				ELSE
				BEGIN

					SET @v_test_sql2_money = CONVERT(MONEY, @p_test_sql2)

					IF @v_test_result_datatype != 'MONEY'
					BEGIN

						EXECUTE @v_return = @p_test_sql1 @v_proc_output OUTPUT, @v_test_sql2_money

						IF @@ERROR > 0
	    				BEGIN
	       					RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate procedure (MONEY, PARM).',16,1)
	       					RETURN -1
	    				END

					END
					ELSE
					BEGIN

						EXECUTE @v_return = @p_test_sql1 @v_proc_output_money OUTPUT, @v_test_sql2_money

						IF @@ERROR > 0
	    				BEGIN
	       					RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Could not execute validate procedure (MONEY, PARM).',16,1)
	       					RETURN -1
	    				END

-- Convert the MONEY value to a VARCHAR so we can use the value.
						SET @v_proc_output = CONVERT(VARCHAR(255), @v_proc_output_money)
					END

				END		
			END

			SET @p_test_result = @v_proc_output
		END
	
		IF @v_return != 0 
		BEGIN
	       	RAISERROR('ERROR: AASP_HPXR_RUN_TEST_SELECT: Non zero return code from procedure call (PARM).' ,16,1)
	       	RETURN -1
		END	
	END

-- Get some additional inforamtion.
    SELECT @p_test_server = srvname
    FROM master.dbo.sysservers
	WHERE srvid = 0

    SELECT distinct @p_test_database = DB_NAME()
    FROM master.dbo.sysdatabases

    SET @p_test_run_date = getdate()

    RETURN 
END
GO

IF OBJECT_ID('dbo.AASP_HPXR_RUN_TEST_SELECT') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.AASP_HPXR_RUN_TEST_SELECT >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.AASP_HPXR_RUN_TEST_SELECT >>>'
go

