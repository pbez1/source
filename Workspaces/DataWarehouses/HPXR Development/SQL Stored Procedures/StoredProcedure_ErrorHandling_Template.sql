USE <Enter DatabaseName here>;
GO

IF OBJECT_ID('<Enter StoredProcedureSchema here>.<Enter StoredProcedureName here>', N'P') IS NULL
BEGIN
	EXEC('CREATE PROCEDURE <Enter StoredProcedureSchema here>.<Enter StoredProcedureName here> AS RETURN 0;');
END
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

ALTER PROC <Enter StoredProcedureSchema here>.<Enter StoredProcedureName here>
	-- other parameters
	@LogExecutionFlag bit = 1
AS

/****************************************************
Brief description of what this procedure does

modification history:
2015-01-01 gvr Initial creation


****************************************************/

SET NOCOUNT ON;
SET ARITHABORT ON;

DECLARE @EventDescription varchar(1000),
	@SchemaName sysname = OBJECT_SCHEMA_NAME(@@PROCID),
	@ExecutableName sysname = OBJECT_NAME(@@PROCID),
	@ExecutableType char(6) = 'PROC',
	@DatabaseName sysname = DB_NAME(),
	@DeadlockRetryCount tinyint = 3,
	@RowCount int;

-- Always log the start of the procedure
IF @LogExecutionFlag = 1
BEGIN;
	SET @EventDescription = 'Start';
	INSERT INTO admin.dbo.ExecutionLog (EventDescription, DatabaseName, SchemaName, ExecutableName, ExecutableType)
		VALUES (@EventDescription, @DatabaseName, @SchemaName, @ExecutableName, @ExecutableType);
END;

WHILE @DeadlockRetryCount > 0
BEGIN
BEGIN TRY

/****************************************

Stored Procedure body

Immediately after every non-trivial DML statement,
include these lines (revising @EventDescription for each)

SET @RowCount = @@ROWCOUNT;
IF @LogExecutionFlag = 1
BEGIN
	SET @EventDescription = 'Short helpful message of what DML just completed.';
	INSERT INTO admin.dbo.ExecutionLog (EventDescription, DatabaseName, SchemaName, ExecutableName, ExecutableType, RowsAffected)
		VALUES (@EventDescription, @DatabaseName, @SchemaName, @ExecutableName, @ExecutableType, @RowCount);
END;

****************************************/

SET @DeadlockRetryCount = 0

END TRY
BEGIN CATCH
	IF XACT_STATE() <> 0 ROLLBACK;
	-- if a deadlock victim, reduce the @Retry variable
	IF ERROR_NUMBER() = 1205 AND @DeadlockRetryCount > 1
	BEGIN;
		SET @DeadlockRetryCount = @DeadlockRetryCount - 1;

		IF @LogExecutionFlag = 1
		BEGIN
			SET @EventDescription = 'DEADLOCK!';
			INSERT INTO admin.dbo.ExecutionLog (EventDescription, DatabaseName, SchemaName, ExecutableName, ExecutableType)
				VALUES (@EventDescription, @DatabaseName, @SchemaName, @ExecutableName, @ExecutableType);
		END
	END
	ELSE
	BEGIN;
		THROW;
		RETURN 1;
	END;
END CATCH;

END; -- WHILE @DeadlockRetryCount > 0

-- Always log the finish of the procedure
IF @LogExecutionFlag = 1
BEGIN;
	SET @EventDescription = 'Finish';
	INSERT INTO admin.dbo.ExecutionLog (EventDescription, DatabaseName, SchemaName, ExecutableName, ExecutableType)
		VALUES (@EventDescription, @DatabaseName, @SchemaName, @ExecutableName, @ExecutableType);
END;
 
GO

