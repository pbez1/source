USE [admin]
GO

DROP PROCEDURE [dbo].[RefreshGenerateRestoreScript]
GO

/****** Object:  StoredProcedure [dbo].[RefreshGenerateRestoreScript]    Script Date: 3/7/2016 3:42:25 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		Aaron Gilmore
-- Create date: 11/3/2014
-- Description:	Runs Retore Scripts
-- History:     03/01/2016 - Added a parameters WithEncryption and EncrytionKey.
--                           The WithEncryption parameter is passed to RefreshGenerateRestoreScript from RefreshRunRefresh if the parameter = 1 the restore script includes 
--                           the encryption key, otherwise
--                           no encryptionkey is added. --Susan Goldberg
-- =============================================



CREATE PROCEDURE [dbo].[RefreshGenerateRestoreScript] (
	@ServerName VARCHAR(250),
	@DatabaseName VARCHAR(250),
	@SourceDbName varchar(250),
	@NetworkBackupFilePath VARCHAR(500),
	@RecoveryMode varchar(50)='SIMPLE',
	@WithReplace BIT=1,
	@WithEncryption BIT = 0,
	@SqlScript varchar(MAX) OUTPUT
)
AS
BEGIN
	--DECLARE @ServerName VARCHAR(250)='SPF-SV-SQLEAM1',
	--@DatabaseName VARCHAR(250)='EAM',
	--@NetworkBackupFilePath VARCHAR(500)='\\bnd-sv-backup2\BackupVolD\EAM\',
	--@RecoveryMode varchar(50)='SIMPLE',
	--@SqlScript varchar(MAX)



	DECLARE @MdfFileName varchar(250)
	DECLARE @LdfFileName varchar(250)
	DECLARE @MdfLocation varchar(500)
	DECLARE @LdfLocation varchar(500)
	DECLARE @FullBackupFile NVARCHAR(260)=''
	DECLARE @DiffBackupFile NVARCHAR(260)=''
	DECLARE @Restore varchar(max)
	DECLARE @Restore2 varchar(max)
	DECLARE @KillStmt VARCHAR(8000)
	DECLARE @FileNameTbl TABLE (bkpType varchar(25), FileName varchar(250))
	DECLARE @FullBackupDate varchar(25)
	DECLARE @DiffBackupDate varchar(25)
	--DECLARE @PhysicalBackupPath varchar(500)=''

	DECLARE @DataFiles TABLE (fileName varchar(250), fileLocation VARCHAR(500))

	DECLARE @EncryptionKey nvarchar(max) 

	IF (@WithEncryption=1) SET @EncryptionKey = 'm#3rY@SP'
	--------------------------------
	--Get Database File Names
	--------------------------------
	CREATE TABLE #DbFiles (name varchar(200), type_desc varchar(50),physical_name varchar(500))

	INSERT INTO #DbFiles
	EXEC('select name,type_desc,physical_name from ' + @DatabaseName + '.sys.database_files') 

	INSERT INTO @DataFiles (fileName, fileLocation)
	SELECT name,physical_name FROM #DbFiles WHERE type_desc='ROWS'

	--SELECT @MdfFileName=name,@MdfLocation=physical_name FROM #DbFiles WHERE type_desc='ROWS'
	SELECT @LdfFileName=name,@LdfLocation=physical_name FROM #DbFiles WHERE type_desc='LOG'


	CREATE TABLE #DirectoryTree (
		   id int IDENTITY( 1,1 )
		  ,subdirectory nvarchar(512 )
		  ,depth int
		  ,isfile bit);

	DECLARE @DBBackups TABLE (BackupFile varchar(260), BackupType varchar(25), BackupDate varchar(25))

	INSERT INTO #DirectoryTree (subdirectory, depth,isfile )
	EXEC sys.xp_dirtree @NetworkBackupFilePath, 0 , 1

	INSERT INTO @DBBackups (BackupFile, BackupType)
	(SELECT MAX(subdirectory) AS BackupFile, 'FULL' AS BackupType
	FROM #DirectoryTree
	WHERE isfile = 1
	AND subdirectory LIKE @SourceDbName + '_Full%'
	UNION ALL
	SELECT MAX(subdirectory) AS BackupFile , 'DIFF' AS BackupType
	FROM #DirectoryTree
	WHERE isfile = 1
	AND subdirectory LIKE @SourceDbName + '_Diff%')

	UPDATE @DBBackups SET BackupDate=REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(BackupFile,@SourceDbName + '_', ''),'Full_',''),'Diff_',''),'.bak',''),'.diff','')


	--THIS IS TO ACCOUNT FOR BACKUP FILES THAT DO NOT FOLLOW THE NAMING STANDARD. IT WILL ASSUME ALL ARE FULL BACKUPS.
	IF (SELECT COUNT(*) FROM @DBBackups WHERE BackupFile IS NOT NULL)=0
	BEGIN
		DELETE FROM @DBBackups

		INSERT INTO @DBBackups (BackupFile, BackupType, BackupDate)
		SELECT MAX(subdirectory) AS BackupFile, 'FULL' AS BackupType, convert(varchar, getdate(), 112)
		FROM #DirectoryTree
		WHERE isfile = 1
		AND subdirectory LIKE @DatabaseName + '_%'
	END


	--------------------------------
	--Get latest full bkp file name
	--------------------------------

	SELECT TOP 1 @FullBackupFile=BackupFile,@FullBackupDate=BackupDate
	FROM @DBBackups WHERE BackupType='FULL'
	

	--------------------------------
	--Get latest diff bkp file name
	--------------------------------

	SELECT TOP 1 @DiffBackupFile=BackupFile,@DiffBackupDate=BackupDate
	FROM @DBBackups WHERE BackupType='DIFF'

	---------------------------
	--Strip out bkp file names
	---------------------------

	--SET @FullBackupFile = REPLACE(@FullBackupFile, @PhysicalBackupPath, '')
	--SET @DiffBackupFile = REPLACE(@DiffBackupFile, @PhysicalBackupPath, '')

	--SET @FullBackupFile = (SELECT TOP 1 item FROM dbo.fnSplit(@FullBackupFile, '\') ORDER BY id DESC)
	--SET @DiffBackupFile = (SELECT TOP 1 item FROM dbo.fnSplit(@DiffBackupFile, '\') ORDER BY id DESC)

	SET @SqlScript = '	USE master

	'

	----------------------------
	--Create KILL Command
	----------------------------

	IF @WithReplace=1
	BEGIN

	SET @SqlScript = @SqlScript + 'DECLARE @cmdKill VARCHAR(50)

	DECLARE killCursor CURSOR FOR
	SELECT ''KILL '' + Convert(VARCHAR(5), p.spid)
	FROM master.sys.sysprocesses AS p
	WHERE p.dbid = db_id(''' + @DatabaseName + ''')

	OPEN killCursor
	FETCH killCursor INTO @cmdKill

	WHILE 0 = @@fetch_status
	BEGIN
	EXECUTE (@cmdKill) 
	FETCH killCursor INTO @cmdKill
	END

	CLOSE killCursor
	DEALLOCATE killCursor 

	ALTER DATABASE ' + @DatabaseName + ' SET OFFLINE WITH ROLLBACK IMMEDIATE;

	'
	END
	----------------------------
	--Create FULL restore script
	----------------------------
	SET @SqlScript = @SqlScript + '
	-----------------
	--Full Bkp
	-----------------
	EXECUTE master.dbo.xp_restore_database 
	@database = '''+ @DatabaseName +''',
	@filename = '''+ @NetworkBackupFilePath + '' + @FullBackupFile + ''',
	@filenumber = 1,
	'

	IF @WithReplace=1
	BEGIN
	SET @SqlScript = @SqlScript + '@with = ''REPLACE'',
	'
	END
	SET @SqlScript = @SqlScript + '@with = ''STATS = 10'',
	'
	IF (@DiffBackupDate>@FullBackupDate)
		SET @SqlScript = @SqlScript + '	@with = ''NORECOVERY'',
	'
	
			-- sg modification
			IF @WithEncryption=1
			BEGIN
			SET @SqlScript = @SqlScript + '@EncryptionKey = N''' + @EncryptionKey +''',
			'
			END
			-- sg end modification

	DECLARE @mdfName VARCHAR(250), @mdfLoc VARCHAR(500)
    
    DECLARE mdfCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
    	SELECT fileName,fileLocation FROM @DataFiles
    
    OPEN mdfCur
    
    FETCH NEXT FROM mdfCur INTO @mdfName,@mdfLoc	
    
    WHILE @@FETCH_STATUS = 0 BEGIN
    
    SET @SqlScript = @SqlScript + '	@with = ''MOVE ''''' + @mdfName + ''''' TO '''''+ @mdfLoc +''''''',
	'
    	FETCH NEXT FROM mdfCur INTO @mdfName,@mdfLoc	
    
    END
    
    CLOSE mdfCur
    DEALLOCATE mdfCur



	--SET @SqlScript = @SqlScript + '	@with = ''MOVE ''''' + @MdfFileName + ''''' TO '''''+ @MdfLocation +''''''',
	--'
	SET @SqlScript = @SqlScript + '	@with = ''MOVE ''''' + @LdfFileName + ''''' TO ''''' + @LdfLocation + ''''''',
	@affinity = 0,
	@logging = 0

	'

	SET @mdfName=''
	SET @mdfLoc=''

	----------------------------
	--Create Diff restore script
	----------------------------
	SET @Restore2 = 'EXECUTE master.dbo.xp_restore_database 
	@database = '''+ @DatabaseName +''',
	@filename = '''+ @NetworkBackupFilePath + '' + @DiffBackupFile + ''',
	@filenumber = 1,
	@with = ''REPLACE'',
	@with = ''STATS = 10'',
	'
                        -- sg modification
			IF @WithEncryption=1
			BEGIN
			SET @Restore2 = @Restore2 + '@EncryptionKey = N''' + @EncryptionKey +''',
			'
			END
			-- sg end modification

	DECLARE mdfCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
    	SELECT fileName,fileLocation FROM @DataFiles
    
    OPEN mdfCur
    
    FETCH NEXT FROM mdfCur INTO @mdfName,@mdfLoc	
    
    WHILE @@FETCH_STATUS = 0 BEGIN
    
    SET @Restore2 = @Restore2 + '	@with = ''MOVE ''''' + @mdfName + ''''' TO '''''+ @mdfLoc +''''''',
	'
    	FETCH NEXT FROM mdfCur INTO @mdfName,@mdfLoc	
    
    END
    
    CLOSE mdfCur
    DEALLOCATE mdfCur

	--@with = ''MOVE ''''' + @MdfFileName + ''''' TO '''''+ @MdfLocation +''''''',
	SET @Restore2 = @Restore2 + '	@with = ''MOVE ''''' + @LdfFileName + ''''' TO ''''' + @LdfLocation + ''''''',
	@affinity = 0,
	@logging = 0
	'


	--DO NOT INCLUDE DIFF RESTORE IF THE LAST DIFF BACKUP 
	--IS OLDER THAN THE LAST FULL BACKUP
	IF (@DiffBackupDate>@FullBackupDate)
	BEGIN
		SET @SqlScript = @SqlScript + '
		---------------
		--differential
		---------------
		'
		SET @SqlScript = @SqlScript + @Restore2
	END
	ELSE
	BEGIN
		SET @SqlScript = @SqlScript + '
	---------------------------------------------------------
	--differential backup has not run since last full backup
	---------------------------------------------------------
		'
	END



	----------------------------
	--Set db to simple recovery
	----------------------------

	SET @SqlScript = @SqlScript + '

	ALTER DATABASE ' + @DatabaseName + '
	SET RECOVERY ' + @RecoveryMode + ';

	

	---------------------------------
	-- Shrink the truncated log file. 
	---------------------------------
	EXEC(''USE ' + @DatabaseName + '

	DBCC SHRINKFILE ([' +@LdfFileName + '], 1) WITH NO_INFOMSGS;'')	

	'

	--RETURN @SqlScript
	DROP TABLE #DbFiles
	DROP table #DirectoryTree
END





GO


