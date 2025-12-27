--Here are some scripts I use to check on the refresh while it's running.

--Gets last last job and steps with duration
SELECT TOP 1 *,DATEADD(ss,datediff(ss,rj.JobStartTime, ISNULL(rj.JobEndTime,GETDATE())),CAST('00:00:00' AS TIME)) AS Duration  
FROM admin.dbo.RefreshJob rj ORDER BY Id desc
SELECT 	rl.*,DATEADD(ss,datediff(ss,rl.StepStartTime, ISNULL(rl.StepEndTime,GETDATE())),CAST('00:00:00' AS TIME)) AS Duration 
FROM admin.dbo.RefreshLog rl WHERE rl.RefreshJobId IN (SELECT TOP 1 Id FROM admin.dbo.RefreshJob rj 
ORDER BY Id DESC) ORDER BY Id DESC


--Listing of all the databases and additonal tasks that will included in the refresh
SELECT * FROM RefreshEnvironmentParameters rep
SELECT * FROM RefreshAdditionalTasks rat ORDER BY rat.DatabaseName,Sort


--Listing of currently or last running job and  related job steps (log)
SELECT TOP 1 * FROM RefreshJob rj ORDER BY Id desc
SELECT * FROM RefreshLog rl WHERE rl.RefreshJobId=(SELECT TOP 1 Id FROM RefreshJob rj ORDER BY Id DESC)


--In the event the job failes, I used the below to get the full job message as it can sometimes get truncated with viewing job history.
--Please note that to use this, step 1 in the job has to have "Log to table" and "Include step output in history" enabled in the Advanced section.
USE msdb

EXEC dbo.sp_help_jobsteplog
@job_name = N'ADMIN: EnvironmentRefresh' ;


--If the job fails and you need to pick up where it left off, you will need to set the end time of the failed job 
--and turn off the databases that were refreshed successfully so that you don't refresh them again.


--EXAMPLE: Turn off the first 4 databases in the list
UPDATE RefreshEnvironmentParameters SET Active=0 WHERE Id<=4

-- Checking for Failed job with no enddate
Select * From admin.dbo.RefreshJob Order By JobEndTime

--Close failed job so that you can run the refresh job again.
UPDATE RefreshJob SET JobEndTime=GETDATE(),CompletedWithErrors=1 where Id=1
--OR
UPDATE RefreshJob SET JobEndTime=GETDATE(),CompletedWithErrors=1 where JobEndTime IS NULL


--Also, depending on where the job failed, you may have to manually run the additional tasks and permission scripts that did not complete for the database
--the job left off on.

--Get Drop Users script
DECLARE @sql varchar(MAX) 
EXEC admin.dbo.RefreshDropSourceEnvironmentUsers	@DatabaseName = 'TP_FACETS' /* varchar(100) */,
													@SqlScript =@sql OUTPUT
SELECT @sql


--Get last permissions script generated for a specified database
SELECT TOP 1 Id,DatabaseName,CreateDate,CONVERT(XML,GeneratedScript) as GeneratedScript 
FROM admin.dbo.RefreshPermissionScripts rps WHERE DatabaseName='FACETS'	ORDER BY Id desc


--Iterate through all permission scripts created on a certain day and execute them.
set nocount on;
declare @trancount int;
set @trancount = @@trancount;

DECLARE @sql VARCHAR(MAX),@dbName VARCHAR(100)

DECLARE cur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
SELECT DatabaseName,CreateDate,GeneratedScript FROM RefreshPermissionScripts rps WHERE CreateDate>=CONVERT(DATE,'20140902')
OPEN cur

FETCH NEXT FROM cur INTO @dbName,@sql 

WHILE @@FETCH_STATUS = 0 BEGIN

BEGIN TRANSACTION
	BEGIN TRY
		EXEC(@sql)

		if @trancount = 0
			COMMIT;
	END TRY
	BEGIN CATCH
		PRINT @dbName
		declare @error int, @message varchar(4000), @xstate int;
        select @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
        if @xstate = -1
            rollback;
        if @xstate = 1 and @trancount >= 0
            ROLLBACK

		DECLARE @msg VARCHAR(200)= @dbName + ': %d: %s'
        raiserror (@msg, 16, 1, @error, @message) ;
	END CATCH

	SET @trancount=0
	FETCH NEXT FROM cur INTO @dbName,@sql  

END

CLOSE cur
DEALLOCATE cur

