
-- Testing: EXEC dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING

IF OBJECT_ID('dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING') IS NOT NULL
BEGIN 
    DROP PROCEDURE dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING
    IF OBJECT_ID('dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING >>>'
END
GO


CREATE PROCEDURE dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING

AS

-- =================================================================================
-- =================================================================================
-- Name: PR_RUN_POST_ETL_PAID_BASIS_BILLING.SQL
-- Auth: Jody Pilsworth
-- Date: 10/31/2008 (Halloween)
-- Desc: Script to run post ETL stored Procs or other jobs
--
-- Modifications:
-- Author:		Date:		Description:
-- Pilsworth	06/02/2009	Added population of PaidBasisBILLING_FACT_SASCopy
-- Pilsworth	01/20/2010	Added section to execute dbo.spLoadINCOME_AGG
--
-- =================================================================================
-- =================================================================================


-- Declare and Set Working Vars
DECLARE @ErrorCode INT
DECLARE @ReturnStatus INT
SET @ErrorCode = 0

-- On the 1st of each month, Run the regular Paid Basis Billing SP
IF DATENAME(day,GetDate()) = 1 --OR DATENAME(day,GetDate()) = 8
 BEGIN 
	PRINT ' Executing spPaidBasis'
	EXEC dbo.spPaidBasis 
	--EXEC @ReturnStatus = dbo.spPaidBasis 
	--SET @ErrorCode = @ErrorCode + @ReturnStatus
	SET @ErrorCode = @ErrorCode + @@ERROR
	PRINT 'Error running spPaidBasis:' + STR(@ErrorCode)
	EXEC dbo.spLoadINCOME_AGG 'LOAD_INCR',NULL,NULL
	SET @ErrorCode = @ErrorCode + @@ERROR
	PRINT 'Error running spLoadINCOME_AGG:' + STR(@ErrorCode)
	TRUNCATE TABLE dbo.PaidBasisBILLING_FACT_SASCopy
	INSERT INTO dbo.PaidBasisBILLING_FACT_SASCopy SELECT * FROM dbo.PaidBasisBILLING_FACT
 END

-- On the 2nd of each month, Run the AFA Paid Basis Billing SP
IF DATENAME(day,GetDate()) = 2 OR DATENAME(day,GetDate()) = 8
 BEGIN 
	PRINT ' Executing spAFAPaidBasis'
	EXEC dbo.spAFAPaidBasis 
	--EXEC @ReturnStatus = dbo.spAFAPaidBasis 
	--SET @ErrorCode = @ErrorCode + @ReturnStatus
	SET @ErrorCode = @ErrorCode + @@ERROR
	PRINT 'Error running spAFAPaidBasis:' + STR(@ErrorCode)
 END

-- Error Handling Instructions
IF @ErrorCode <> 0
     PRINT 'An error occurred'
ELSE
      PRINT 'No Script errors'



SET NOCOUNT OFF
GO


IF OBJECT_ID('dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_RUN_POST_ETL_PAID_BASIS_BILLING >>>'
GO