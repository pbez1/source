-- Testing: EXEC dbo.PR_RUN_POST_ETL_JOBS
USE HPXR
GO

IF OBJECT_ID('dbo.PR_RUN_POST_ETL_JOBS') IS NOT NULL
BEGIN 
    DROP PROCEDURE dbo.PR_RUN_POST_ETL_JOBS
    IF OBJECT_ID('dbo.PR_RUN_POST_ETL_JOBS') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_RUN_POST_ETL_JOBS >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_RUN_POST_ETL_JOBS >>>'
END
GO


CREATE PROCEDURE dbo.PR_RUN_POST_ETL_JOBS

AS

-- ==============================================================================================
-- ==============================================================================================
-- Name: PR_RUN_POST_ETL_JOBS.SQL
-- Auth: Jody Pilsworth
-- Date: 10/31/2008 (Halloween)
-- Desc: Script to run post ETL stored Procs or other jobs
--
-- Modifications:
-- Author:		Date:		Description:
-- Pilsworth	06/02/2009	Added population of PaidBasisBILLING_FACT_SASCopy
-- Pilsworth	01/20/2010	Added section to execute dbo.spLoadINCOME_AGG
-- Pilsworth	04/12/2010	Changed name of SP to be more broad for post ETL jobs;
--							Added EXEC spLoadEXPENSE_AGG 'LOAD_INCR',NULL,NULL
-- Pilsworth	07/01/2010	Added RETURN Status and other error handling code 
-- Pilsworth	07/06/2010	Added Try..Catch Logic to get errors from called SPs
-- Pilsworth	10/05/2010	Moved EXPENSE_AGG refresh to run on 1st and commented out run on 6th
-- Pilsworth	04/01/2016	Added Start and Complete Emails for the First of the month Paidbasis refresh
-- Pilsworth	04/01/2016	Added Error Email
-- Pilsworth	05/12/2016	Fixed Error Email
-- Pilsworth	11/29/2017	Added AFA PaidBasis processing Email
-- Pilsworth	02/04/2019	Added Kevin Stine to email recipient list
--
-- ==============================================================================================
-- ==============================================================================================


BEGIN TRY

	-- Declare and Set Working Vars
	DECLARE @ErrorCode integer
	DECLARE @ErrorSave integer
	DECLARE @ReturnStatus integer
	DECLARE @startmsg VARCHAR(1000)
	DECLARE @endmsg VARCHAR(1000)
	SET @ErrorCode = 0
	SET @ErrorSave = 0
	SET @ReturnStatus = 0

	-- On the 1st of each month, Run the regular Paid Basis Billing SP
	IF DATENAME(day,GetDate()) = 1 --OR DATENAME(day,GetDate()) = 8
	 BEGIN 

		-- Sending Start Email for PaidBasis Refresh
		--DECLARE @startmsg VARCHAR(1000)
		SET @startmsg = 'The email notification is an automated update from Informatica that the first of the month PaidBasis refresh has started.' + CHAR(13) + CHAR(13) + 'Please do not reply to this email.' + CHAR(13) + CHAR(13)+ CHAR(13) + 'Thank you.'
		EXECUTE msdb.dbo.sp_send_dbmail
			@profile_name = 'Exchange'
			,@recipients = 'etladmins@pacificsource.com;e0022@pacificsource.com;e0020@pacificsource.com;e0125@pacificsource.com;e2514@pacificsource.com'
			,@body = @startmsg
			,@subject = 'First of the Month PaidBasis Refresh Started';

		PRINT ' Executing spPaidBasis'
		--EXEC dbo.spPaidBasis 
		EXEC @ReturnStatus = dbo.spPaidBasis 
		SET @ErrorCode = @@ERROR
		SET @ErrorSave = @ErrorSave + @ErrorCode
		SET @ErrorSave = @ErrorSave + @ReturnStatus
		PRINT ' Executing spLoadINCOME_AGG'
		--EXEC dbo.spLoadINCOME_AGG 'LOAD_INCR',NULL,NULL
		EXEC @ReturnStatus = dbo.spLoadINCOME_AGG 'LOAD_INCR',NULL,NULL
		SET @ErrorCode = @@ERROR
		SET @ErrorSave = @ErrorSave + @ErrorCode
		SET @ErrorSave = @ErrorSave + @ReturnStatus
		PRINT ' Executing spLoadEXPENSE_AGG'
		--EXEC dbo.spLoadEXPENSE_AGG 'LOAD_INCR',NULL,NULL 
		EXEC @ReturnStatus = dbo.spLoadEXPENSE_AGG 'LOAD_INCR',NULL,NULL 
		SET @ErrorCode = @@ERROR
		SET @ErrorSave = @ErrorSave + @ErrorCode
		SET @ErrorSave = @ErrorSave + @ReturnStatus
		TRUNCATE TABLE dbo.PaidBasisBILLING_FACT_SASCopy
		INSERT INTO dbo.PaidBasisBILLING_FACT_SASCopy SELECT * FROM dbo.PaidBasisBILLING_FACT
		SET @ErrorCode = @@ERROR
		SET @ErrorSave = @ErrorSave + @ErrorCode

		-- Sending Completion Email for PaidBasis Refresh
		--DECLARE @endmsg VARCHAR(1000)
		SET @endmsg = 'The email notification is an automated update from Informatica that the first of the month PaidBasis refresh has completed.' + CHAR(13) + CHAR(13) + 'Please do not reply to this email.' + CHAR(13) + CHAR(13)+ CHAR(13) + 'Thank you.'
		EXECUTE msdb.dbo.sp_send_dbmail
			@profile_name = 'Exchange'
			,@recipients = 'etladmins@pacificsource.com;e0022@pacificsource.com;e0020@pacificsource.com;e0125@pacificsource.com;e2514@pacificsource.com'
			,@body = @endmsg
			,@subject = 'First of the Month PaidBasis Refresh Completed';

	 END

	-- On the 2nd and 8th of each month, Run the AFA Paid Basis Billing SP
	IF DATENAME(day,GetDate()) = 2 OR DATENAME(day,GetDate()) = 8
	 BEGIN 

		-- Sending Start Email for AFA PaidBasis Refresh
		--DECLARE @startmsg VARCHAR(1000)
		SET @startmsg = 'The email notification is an automated update from Informatica that the 2nd/8th of the month AFA PaidBasis refresh has started.' + CHAR(13) + CHAR(13) + 'Please do not reply to this email.' + CHAR(13) + CHAR(13)+ CHAR(13) + 'Thank you.'
		EXECUTE msdb.dbo.sp_send_dbmail
			@profile_name = 'Exchange'
			,@recipients = 'etladmins@pacificsource.com;e0022@pacificsource.com;e0020@pacificsource.com;e0125@pacificsource.com;e2514@pacificsource.com'
			,@body = @startmsg
			,@subject = '2nd/8th of the Month AFA PaidBasis Refresh Started';

		PRINT ' Executing spAFAPaidBasis'
		--EXEC dbo.spAFAPaidBasis 
		EXEC @ReturnStatus = dbo.spAFAPaidBasis 
		SET @ErrorCode = @@ERROR
		SET @ErrorSave = @ErrorSave + @ErrorCode
		SET @ErrorSave = @ErrorSave + @ReturnStatus

		-- Sending Completion Email for AFA PaidBasis Refresh
		--DECLARE @endmsg VARCHAR(1000)
		SET @endmsg = 'The email notification is an automated update from Informatica that the 2nd/8th of the month AFA PaidBasis refresh has completed.' + CHAR(13) + CHAR(13) + 'Please do not reply to this email.' + CHAR(13) + CHAR(13)+ CHAR(13) + 'Thank you.'
		EXECUTE msdb.dbo.sp_send_dbmail
			@profile_name = 'Exchange'
			,@recipients = 'etladmins@pacificsource.com;e0022@pacificsource.com;e0020@pacificsource.com;e0125@pacificsource.com;e2514@pacificsource.com'
			,@body = @endmsg
			,@subject = '2nd/8th of the Month AFA PaidBasis Refresh Completed';

	 END

	-- On the 6th of each month as that is when commissions batches run
	-- Execute spLoadEXPENSE_AGG
--	IF DATENAME(day,GetDate()) = 6
--	 BEGIN 
--		PRINT ' Executing spLoadEXPENSE_AGG'
--		--EXEC dbo.spLoadEXPENSE_AGG 'LOAD_INCR',NULL,NULL 
--		EXEC @ReturnStatus = dbo.spLoadEXPENSE_AGG 'LOAD_INCR',NULL,NULL 
--		SET @ErrorCode = @@ERROR
--		SET @ErrorSave = @ErrorSave + @ErrorCode
--		SET @ErrorSave = @ErrorSave + @ReturnStatus
--	 END

	-- Testing ability to catch error
--	EXEC @ReturnStatus = dbo.PR_TESTERROR
--    PRINT 'Generate divide-by-zero error'
--    SELECT 1/0	
--		SET @ErrorCode = @@ERROR
--		SET @ErrorSave = @ErrorSave + @ErrorCode
--		SET @ErrorSave = @ErrorSave + @ReturnStatus

END TRY

BEGIN CATCH

	--Raising Error
	RAISERROR('ERROR Catch - Executing PR_RUN_POST_ETL_JOBS',16,1)
	RETURN -1

END CATCH

----Returning Final Error Assessment
IF @ErrorSave > 0
BEGIN
	-- Sending error message
	DECLARE @errmsg VARCHAR(1000)
	SET @errmsg = 'Please check the PR_RUN_POST_ETL_JOBS run; An error was registered.' + CHAR(13) + CHAR(13) + 'Please do not reply to this email.' + CHAR(13) + CHAR(13)+ CHAR(13) + 'Thank you.'
	EXECUTE msdb.dbo.sp_send_dbmail
		@profile_name = 'Exchange'
		,@recipients = 'etladmins@pacificsource.com'
		,@body = @errmsg
		,@subject = 'Issue with HPXR PR_RUN_POST_ETL_JOBS Run, Please Check';

	RAISERROR('ERROR Variable - Executing PR_RUN_POST_ETL_JOBS',16,1)
	RETURN -1
END

SET NOCOUNT OFF
GO


IF OBJECT_ID('dbo.PR_RUN_POST_ETL_JOBS') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_RUN_POST_ETL_JOBS >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_RUN_POST_ETL_JOBS >>>'
GO
