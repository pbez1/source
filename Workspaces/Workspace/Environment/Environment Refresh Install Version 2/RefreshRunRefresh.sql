USE [admin]
GO

/****** Object:  StoredProcedure [dbo].[RefreshRunRefresh]    Script Date: 3/24/2016 8:06:49 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:	Aaron Gilmore
-- Create date: 11/3/2014
-- Description:	Runs Refresh Process
-- History:     03/01/2016 - Added a check of column WithEncryption in the admin.RefreshEnvironmentParamaters table.
--                           The WithEncryption parameter is passed to RefreshGenerateRestoreScript which modifies to restore to include the encryptionkey if the parameter --                           = 1, otherwise
--                           no encryptionkey is added. --Susan Goldberg
--              03/24/2016 - Added Jody's fix to convert the permissions script to xml. This will avoid a problem with any special characters in the login 
--                           (for example:  PACIFICSOURCE\IT-Business Intelligence&Government Programs -- ampersand causing problems when generating scripts only) -- Susan Goldberg
-- =============================================
CREATE PROCEDURE [dbo].[RefreshRunRefresh] (
	@BackupRestoreUsers bit=1,
	@ReturnMessages BIT=0,
	@GenerateScriptsOnly BIT=0,
	@ReplaceDatabase BIT=1,
	@Group INT=1,
	@RefreshSpecificDatabases BIT=0,
	@SpecificDatabaseList VARCHAR(MAX)='',
	@Delimiter CHAR(1)=',',
	@BackupFileLocation VARCHAR(260)=NULL,
	@AllowConcurrentJobs BIT=0
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @CurrentJobId INT=-1
	
	CREATE TABLE #RefreshJobMessages (DatabaseName VARCHAR(100), Step VARCHAR(100), Msg VARCHAR(MAX))
	
	CREATE TABLE #ScriptTbl (DatabaseName VARCHAR(100), 
		PermissionScript VARCHAR(MAX), 
		RestoreScript VARCHAR(MAX),
		AdditionalTasks VARCHAR(MAX),
		DropUserScript VARCHAR(MAX)
	)
	
	DECLARE @DatabaseName varchar(100),@DbRecoveryMode varchar(25),@NetworkBackupFilePath varchar(260), @WithEncryption BIT, @EncryptionKey VARCHAR(260)


	DECLARE @StepLogId int,@StepName varchar(100),@RestoreScript varchar(MAX),@PermissionScript varchar(MAX),@DropUsersScript varchar(MAX),@RestoreFromServer varchar(100),@SourceDb varchar(250)

	IF (@AllowConcurrentJobs=0)
		EXEC admin.dbo.RefreshGetCurrentJobId @CurrentJobId OUTPUT,@Group

	IF (@CurrentJobId=-1 OR @GenerateScriptsOnly=1)
	BEGIN
		----------------------------------------------------------------------------------
		--  CREATE REFRESH JOB
		----------------------------------------------------------------------------------
		IF(@GenerateScriptsOnly=0)
		BEGIN
			EXEC admin.dbo.RefreshCreateJob @CurrentJobId OUTPUT,@Group
		END


		----------------------------------------------------------------------------------
		--  RESTORE DATABASES
		----------------------------------------------------------------------------------
		IF @RefreshSpecificDatabases=1
		BEGIN
			DECLARE @SpecificDBs TABLE (dbName VARCHAR(250))
			INSERT INTO @SpecificDBs (dbName)
			SELECT item FROM admin.dbo.fnSplit(@SpecificDatabaseList,@Delimiter)

			DECLARE envrCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
					SELECT DISTINCT rep.DatabaseName, ISNULL(NULLIF(@BackupFileLocation,''),rep.NetworkBackupFilePath),rep.RecoveryMode,rep.RestoreFromServer,rep.SourceDbName,
					rep.WithEncryption
					FROM admin.dbo.RefreshEnvironmentParameters rep
					INNER JOIN @SpecificDBs s ON s.dbName=rep.DatabaseName
		END
		ELSE
		BEGIN
			DECLARE envrCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
					SELECT DatabaseName, ISNULL(NULLIF(@BackupFileLocation,''),NetworkBackupFilePath),RecoveryMode,RestoreFromServer,SourceDbName, 
					WithEncryption
					FROM admin.dbo.RefreshEnvironmentParameters WHERE Active=1 AND GroupId=@Group
		END


		OPEN envrCur

		FETCH NEXT FROM envrCur INTO @DatabaseName, @NetworkBackupFilePath,@DbRecoveryMode,@RestoreFromServer,@SourceDb, @WithEncryption

		WHILE @@FETCH_STATUS = 0 BEGIN
	
			
				----------------------------------------------------------------------------------
				-- GENERATE PERMISSION SCRIPTS
				----------------------------------------------------------------------------------
				PRINT 'GENERATING PERMISSION SCRIPTS FOR ' + @DatabaseName

				IF(@GenerateScriptsOnly=0 AND @BackupRestoreUsers=1)
				BEGIN
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = 'Generate Permission Scripts',
											@LogId = @StepLogId OUTPUT
				END
				
				IF(@BackupRestoreUsers=1)
					EXEC admin.dbo.RefreshBuildGeneratePermissionScript @DatabaseName, @PermissionScript OUTPUT

				IF(@GenerateScriptsOnly=0 AND @BackupRestoreUsers=1)
				BEGIN	
					INSERT INTO admin.dbo.RefreshPermissionScripts (CreateDate, DatabaseName, GeneratedScript)
					VALUES (GETDATE(),@DatabaseName,@PermissionScript);

					EXEC admin.dbo.RefreshCloseLogStep @StepLogId
				END

				----------------------------------------------------------------------------------
				-- RESTORE DATABASE
				----------------------------------------------------------------------------------	
				PRINT 'GENERATING RESTORE SCRIPT FOR ' + @DatabaseName
				IF(@GenerateScriptsOnly=0)
				BEGIN
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = 'Generate Restore Script',
											@LogId = @StepLogId OUTPUT
				END
				
				
				EXEC admin.dbo.RefreshGenerateRestoreScript	@ServerName = @RestoreFromServer /* varchar(250) */,
											@DatabaseName = @DatabaseName /* varchar(250) */,
											@SourceDbName=@SourceDb,
											@NetworkBackupFilePath = @NetworkBackupFilePath /* varchar(500) */,
											@WithEncryption = @WithEncryption,
											--@EncryptionKey = @EncryptionKey,
											@RecoveryMode = @DbRecoveryMode,
											@WithReplace=@ReplaceDatabase,
											@SqlScript=@RestoreScript OUTPUT

				IF(@GenerateScriptsOnly=0)
				BEGIN
					EXEC admin.dbo.RefreshCloseLogStep @StepLogId

					INSERT INTO admin.dbo.RefreshRestoreScripts (CreateDate, JobId, DatabaseName, GeneratedScript)
					VALUES (GETDATE(),@CurrentJobId,@DatabaseName,@RestoreScript);


					--RUN RESTORE
					PRINT 'RUNNING RESTORE SCRIPT: ' + CONVERT(varchar(50),GETDATE()) + ' ...'
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = 'Execute DB Restore Script',
											@LogId = @StepLogId OUTPUT
			
					--DECLARE @restoreSql nvarchar(MAX) = (CAST(@RestoreScript as nvarchar(max)))
					EXEC(@RestoreScript)
					--SELECT @RestoreScript

					EXEC admin.dbo.RefreshCloseLogStep @StepLogId
					PRINT 'RESTORE OF ' + @DatabaseName + ' IS COMPLETE. ' + CONVERT(varchar(50),GETDATE())
				END


				----------------------------------------------------------------------------------
				-- ADDITIONAL TASKS
				----------------------------------------------------------------------------------
				PRINT 'PROCESSING ADDITIONAL TASKS: ' + CONVERT(varchar(50),GETDATE()) + ' ...'
				DECLARE @AdditionalTasks VARCHAR(MAX)
				SET @AdditionalTasks=''

				IF(@GenerateScriptsOnly=0)
				BEGIN
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = 'Additional Tasks',
											@LogId = @StepLogId OUTPUT
				END
			
				DECLARE @addlTaskScript varchar(MAX)
            
				DECLARE addlTaskCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
            		SELECT at.TaskScript
            		FROM admin.dbo.RefreshAdditionalTasks at WHERE at.DatabaseName=@DatabaseName
					AND at.Active=1 ORDER BY at.Sort
            
				OPEN addlTaskCur
            
				FETCH NEXT FROM addlTaskCur INTO @addlTaskScript
            
				WHILE @@FETCH_STATUS = 0 BEGIN
            
					IF (@GenerateScriptsOnly=0)
					BEGIN
            			EXEC(@addlTaskScript)
					END
					ELSE
					BEGIN
						SET @AdditionalTasks=@AdditionalTasks+@addlTaskScript
					END
            
            		FETCH NEXT FROM addlTaskCur INTO @addlTaskScript
            
				END
            
				CLOSE addlTaskCur
				DEALLOCATE addlTaskCur
				SET @addlTaskScript=NULL


				IF(@GenerateScriptsOnly=0)
				BEGIN
					PRINT 'ADDITIONAL TASKS EXECUTED: ' + CONVERT(varchar(50),GETDATE())
					EXEC admin.dbo.RefreshCloseLogStep @StepLogId
				END



				----------------------------------------------------------------------------------
				-- DROP USERS
				----------------------------------------------------------------------------------
				IF(@BackupRestoreUsers=1)
				BEGIN
					PRINT 'GENERATING DROP USER SCRIPT: ' + CONVERT(varchar(50),GETDATE()) + ' ...'

					IF(@GenerateScriptsOnly=0)
					BEGIN
						EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
												@DatabaseName = @DatabaseName,
												@StepName = 'Drop Users From Backup',
												@LogId = @StepLogId OUTPUT
					END

					EXEC admin.dbo.RefreshDropSourceEnvironmentUsers @DatabaseName, @DropUsersScript OUTPUT

					--PRINT @DropUsersScript
					--DECLARE @dropUsersSql nvarchar(max)=(CAST(@DropUsersScript as nvarchar(MAX)))
					--EXEC sys.sp_executesql @dropUsersSql

					IF(@GenerateScriptsOnly=0)
					BEGIN
						EXEC (@DropUsersScript)
			
						--SELECT @DropUsersScript

						EXEC admin.dbo.RefreshCloseLogStep @StepLogId
						PRINT 'USERS DROPPED: ' + CONVERT(varchar(50),GETDATE())
					END
				END

				----------------------------------------------------------------------------------
				-- RESTORE USERS
				----------------------------------------------------------------------------------
				IF(@GenerateScriptsOnly=0 AND @BackupRestoreUsers=1)
				BEGIN
					PRINT 'RESTORING ENVIRONMENT USERS: ' + CONVERT(varchar(50),GETDATE()) + ' ...'
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = 'Restore Environment Users',
											@LogId = @StepLogId OUTPUT
			

					--DECLARE @restoreUsersSql nvarchar(max)=(CAST(@PermissionScript as nvarchar(MAX)))
					--EXEC sys.sp_executesql @restoreUsersSql

					EXEC (@PermissionScript)
					--SELECT @PermissionScript

					PRINT 'USERS RESTORED: ' + CONVERT(varchar(50),GETDATE())
					EXEC admin.dbo.RefreshCloseLogStep @StepLogId
				END


				----------------------------------------------------------------------------------
				-- FIX ORPHANED USERS
				----------------------------------------------------------------------------------
				IF(@GenerateScriptsOnly=0)
				BEGIN
					PRINT 'FIXING ORPHANED USERS: ' + CONVERT(varchar(50),GETDATE()) + ' ...'
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = 'Fix Orphaned Users',
											@LogId = @StepLogId OUTPUT

					EXEC admin.dbo.RefreshFixOrphanedUsers @DatabaseName			
			
					PRINT 'ORPHANED USERS FIXED: ' + CONVERT(varchar(50),GETDATE())
					EXEC admin.dbo.RefreshCloseLogStep @StepLogId
				END



			IF(@GenerateScriptsOnly=1)
			BEGIN
				INSERT INTO #ScriptTbl (DatabaseName, PermissionScript, RestoreScript, AdditionalTasks, DropUserScript)
				VALUES (@DatabaseName, @PermissionScript, @RestoreScript, @AdditionalTasks, @DropUsersScript);
			END

			----------------------------------------------------------------------------------
			-- RESET VARIABLES
			----------------------------------------------------------------------------------
			SET @StepLogId=''
			SET @StepName=''
			SET @PermissionScript=''
			SET @DropUsersScript=''
			SET @RestoreScript=''
			SET @SourceDb=''
			SET @AdditionalTasks=''

			FETCH NEXT FROM envrCur INTO @DatabaseName, @NetworkBackupFilePath,@DbRecoveryMode,@RestoreFromServer,@SourceDb,@WithEncryption

		END

		


		----------------------------------------------------------------------------------
		-- CLOSE REFRESH JOB
		----------------------------------------------------------------------------------
		EXEC admin.dbo.RefreshCloseJob @CurrentJobId

		----------------------------------------------------------------------------------
		-- RETURN JOB MESSAGES
		----------------------------------------------------------------------------------
		IF @ReturnMessages=1
		BEGIN
			SELECT * FROM #RefreshJobMessages
		END

		----------------------------------------------------------------------------------
		-- RETURN SCRIPT TESTS
		----------------------------------------------------------------------------------
		IF @GenerateScriptsOnly=1
		BEGIN
			                     SELECT        DatabaseName,
                                  --CONVERT(xml,PermissionScript) AS PermissionScript,
                                  Convert(xml,'<xml><![CDATA[' + PermissionScript + ']]></xml>') AS PermissionScript,
                                  RestoreScript,
                                  CONVERT(xml,AdditionalTasks) AS AdditionalTasks,
                                  DropUserScript FROM #ScriptTbl

		END

	END
	ELSE 
	BEGIN
		PRINT '*** Cannot create a new job to refresh ' + @@servername + '.'
		PRINT 'There is either another job running, the @AllowConcurrentJobs parameter was not set to 1, or the previous job was not properly closed. ***'
		PRINT 'If there are no other refresh jobs running, execute the following script to close out the previous job.'
		PRINT '--UPDATE admin.dbo.RefreshJob SET JobEndTime=''' + CONVERT(VARCHAR(25),GETDATE(),121) + ''', CompletedWithErrors=1 WHERE Id=' + CONVERT(VARCHAR(10),@CurrentJobId)
	END

	----------------------------------------------------------------------------------
	-- CLEANUP
	----------------------------------------------------------------------------------
	DROP TABLE #RefreshJobMessages
	DROP TABLE #ScriptTbl

	SET NOCOUNT OFF
END





GO


