IF OBJECT_ID('dbo.PR_VALIDATE') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_VALIDATE
    IF OBJECT_ID('dbo.PR_VALIDATE') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_VALIDATE >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_VALIDATE >>>'
END
go

CREATE PROCEDURE dbo.PR_VALIDATE    @p_validation_key   INT,
                                    @p_pass_ind VARCHAR(10) OUTPUT,
                                    @p_source_result VARCHAR(255) OUTPUT,
                                    @p_target_result VARCHAR(255) OUTPUT

AS


-- ===========================================================
-- Name:	PR_VALIDATE.SQL
-- Auth:    Stefan Estus
-- Date:    07/21/2006
-- Desc:    Procedure evaluates the results from two tests.
-- Vers:    1.0
--
-- Modifications:
-- Date	   Name		Description
--
-- ===========================================================


DECLARE

    @v_val_source_test_library_key  INT,
    @v_val_target_test_library_key  INT,
    @v_val_source_result            VARCHAR(255),
	@v_val_target_result            VARCHAR(255),
    @v_val_result                   VARCHAR(255),
    @v_val_source_expected_result   VARCHAR(255),
    @v_val_target_expected_result   VARCHAR(255),
	@v_val_source_allow_zero        VARCHAR(1),
	@v_val_target_allow_zero        VARCHAR(1),
	@v_val_source_allow_null        VARCHAR(1),
    @v_val_target_allow_null        VARCHAR(1),
	@v_val_operator                 VARCHAR(20),
	@v_val_pass_ind                 CHAR(1),
	@v_return                       INT,
	@v_error                        INT,
	@v_rowcount                     INT			

BEGIN

    SET NOCOUNT ON
 
	SET @v_val_pass_ind = 'Y'

-- Gather information for the source and target tests.
    SELECT  @v_val_source_test_library_key = SOURCE_TEST_LIBRARY_KEY,
            @v_val_target_test_library_key = TARGET_TEST_LIBRARY_KEY,
            @v_val_source_expected_result = SOURCE_EXPECTED_RESULT,
            @v_val_target_expected_result = TARGET_EXPECTED_RESULT,
            @v_val_source_allow_null = SOURCE_ALLOW_NULL_IND,
            @v_val_target_allow_null = TARGET_ALLOW_NULL_IND,
            @v_val_source_allow_zero = SOURCE_ALLOW_ZERO_IND,
            @v_val_target_allow_zero = TARGET_ALLOW_ZERO_IND,
            @v_val_operator = VALIDATION_OPERATOR
    FROM    VALIDATION_DEFINITION
    WHERE   VALIDATION_KEY = @p_validation_key

-- Special case - if expected result = 'SYSDATE' then substitute the current date and time.
	IF @v_val_source_expected_result = 'SYSDATE'
	BEGIN
		SET @v_val_source_expected_result = CONVERT(VARCHAR, GETDATE(), 100)
	END

-- Get information for the source and target results.
    SELECT  @v_val_source_result = RESULT
    FROM    TEST_RESULT
    WHERE   TEST_LIBRARY_KEY = @v_val_source_test_library_key
    AND     RESULT_DT = (SELECT MAX(RESULT_DT) FROM TEST_RESULT
                         WHERE TEST_LIBRARY_KEY = @v_val_source_test_library_key)

	SELECT @v_error = @@ERROR, @v_rowcount = @@ROWCOUNT

	IF @v_error > 0 or @v_rowcount = 0
	BEGIN
	   	RAISERROR ('ERROR: PR_VALIDATE: Can not fetch details for test result. (VAL_KEY %d)', 16, 1, @p_validation_key)
	   	RETURN -1
	END

	IF @v_val_target_test_library_key IS NOT NULL
    BEGIN
        SELECT  @v_val_target_result = RESULT
        FROM    TEST_RESULT
        WHERE   TEST_LIBRARY_KEY = @v_val_target_test_library_key
        AND     RESULT_DT = (SELECT MAX(RESULT_DT) FROM TEST_RESULT
                            WHERE TEST_LIBRARY_KEY = @v_val_target_test_library_key)

	IF @v_error > 0 or @v_rowcount = 0
	BEGIN
	   	RAISERROR ('ERROR: PR_VALIDATE: Can not fetch details for test result. (VAL_KEY %d)', 16, 1, @p_validation_key)
	   	RETURN -1
	END

    END

-- If the validation is not informational.
    IF @v_val_operator IS NOT NULL
    BEGIN

-- The source is always compared to the target value or the source expected
-- value. The target expected value does nothing at this point.
-- We can take advantage of this by placing the value to compare against in
-- a variable and comparing against that rather than the target/expect value
-- fields. We will only need one set of logic to compare most of the
-- combinations.
        IF @v_val_target_test_library_key IS NULL
        BEGIN
            set @v_val_result = @v_val_source_expected_result
        END
        ELSE
        BEGIN
            set @v_val_result = @v_val_target_result
        END

-- Check to see if the definition passed or not.
		SELECT @v_val_pass_ind =
      	CASE 
        	WHEN @v_val_operator = '=' AND (@v_val_source_result = @v_val_result) THEN 'Y'
        	WHEN @v_val_operator = '!=' AND (@v_val_source_result != @v_val_result) THEN 'Y'
        	WHEN @v_val_operator = '>' AND (@v_val_source_result > @v_val_result) THEN 'Y'
        	WHEN @v_val_operator = '<' AND (@v_val_source_result < @v_val_result) THEN 'Y'
        	WHEN @v_val_operator = '>=' AND (@v_val_source_result >= @v_val_result) THEN 'Y'
        	WHEN @v_val_operator = '<=' AND (@v_val_source_result <= @v_val_result) THEN 'Y'
        	WHEN @v_val_operator = 'IS NULL' AND (@v_val_source_result IS NULL) THEN 'Y'
        	WHEN @v_val_operator = 'NOT NULL' AND (@v_val_source_result IS NOT NULL) THEN 'Y'
            WHEN @v_val_operator = 'IN' AND (CHARINDEX (@v_val_source_result, @v_val_result) > 0) THEN 'Y'
            WHEN @v_val_operator = 'NONE' THEN 'Y'
        	WHEN @v_val_operator IS NULL THEN 'Y'
        	ELSE 'N'
      	END

		IF @@ERROR > 0
		BEGIN
	       	RAISERROR ('ERROR: PR_VALIDATE: Can not apply validation operator (VAL_KEY %d)', 16, 1, @p_validation_key)
	       	RETURN -1
	    END

-- Check the NULL and ZERO options for this entry. 
		IF @v_val_source_allow_null = 'N' AND @v_val_source_result IS NULL
		BEGIN
			SET @v_val_pass_ind = 'N'
		END

		IF @v_val_source_allow_zero = 'N' AND @v_val_source_result = '0'
		BEGIN
			SET @v_val_pass_ind = 'N'
		END

        IF @v_val_target_test_library_key IS NOT NULL
        BEGIN

    		IF @v_val_target_allow_null = 'N' AND @v_val_result IS NULL
    		BEGIN
    			SET @v_val_pass_ind = 'N'
    		END

    		IF @v_val_target_allow_zero = 'N' AND @v_val_result = '0'
    		BEGIN
    			SET @v_val_pass_ind = 'N'
    		END
        END

    END

    SET @p_pass_ind = @v_val_pass_ind
    SET @p_source_result = @v_val_source_result
    SET @p_target_result = @v_val_target_result

    RETURN 0
END
GO

IF OBJECT_ID('dbo.PR_VALIDATE') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_VALIDATE >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_VALIDATE >>>'
go

