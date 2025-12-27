--Add databases to RefreshEnvironmentParameters table.  Add a row for each databases that will be refreshed.
--Only databases with the Active flag set to 1 will be included in the refresh job.

/*
--SCRIPT TO GET BACKUP LOCATION OF LAST BACKUP FOR EACH DATABASE ON THE SOURCE SERVER

USE master

SELECT DISTINCT d.name as DatabaseName, MAX(m.physical_device_name),MAX(backup_start_date) AS lastBackupDate
FROM msdb.dbo.backupset s 
inner join msdb.dbo.backupmediafamily m	ON s.media_set_id = m.media_set_id
INNER JOIN sys.databases d ON d.name=s.database_name
WHERE s.[type] = 'D'
GROUP BY  d.name
ORDER BY d.name
*/


USE admin


INSERT INTO RefreshEnvironmentParameters (CreateDate,DatabaseName,NetworkBackupFilePath,RestoreFromServer,RecoveryMode,LastModDate,Active,SourceDbName, WithEncryption)
VALUES (GETDATE(),'DatabaseName1','\\fir\sql-bkups$\[servername]\','[servername]','SIMPLE',GETDATE(),1,'[sourcedbname]',1)
,(GETDATE(),'DatabaseName2','\\fir\sql-bkups$\[servername]\','[servername]','SIMPLE',GETDATE(),1,'[sourcedbname]',1)
,(GETDATE(),'DatabaseName3','\\fir\sql-bkups$\[servername]\','[servername]','SIMPLE',GETDATE(),1,'[sourcedbname]',0)



--USE THE FOLLOWING SCRIPT TO ADD A CHECK FOR THE dbDeploy ROLE AFTER DATABASES HAVE BEEN ENTERED INTO THE RefreshEnvironmentParameters TABLE.
USE admin

DECLARE @DatabaseName varchar(100),@maxSort int

DECLARE ParamCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
	SELECT DISTINCT rep.DatabaseName, ISNULL(rat.mSort,0)
	FROM admin.dbo.RefreshEnvironmentParameters rep 
	CROSS APPLY (SELECT MAX(Sort) as mSort FROM admin.dbo.RefreshAdditionalTasks WHERE DatabaseName=rep.DatabaseName) rat
	CROSS APPLY (SELECT COUNT(*) AS rCnt FROM admin.dbo.RefreshAdditionalTasks rat1 
		WHERE rat1.DatabaseName=rep.DatabaseName AND rat1.TaskScript LIKE '%PACIFICSOURCE\DBD_PD%') rChk
	WHERE rChk.rCnt=0

OPEN ParamCur

FETCH NEXT FROM ParamCur INTO @DatabaseName,@maxSort

WHILE @@FETCH_STATUS = 0 BEGIN

	INSERT INTO RefreshAdditionalTasks (CreateDate, DatabaseName, TaskScript, Sort, Active, LastModDate)
		VALUES (GETDATE() /* 'YYYY-MM-DD hh:mm:ss[.nnn]' CreateDate - datetime NOT NULL */
		, @DatabaseName /* DatabaseName - varchar(100) NOT NULL */
		, 'USE ' + @DatabaseName + '

IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = N''dbDeploy'' AND type = ''R'')
BEGIN
	CREATE ROLE [dbDeploy]

	EXEC sys.sp_addrolemember ''db_accessadmin'',''dbDeploy''
	EXEC sys.sp_addrolemember ''db_securityadmin'',''dbDeploy''
END

--IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = N''PACIFICSOURCE\DBD_PD'')
--BEGIN
--	CREATE USER [PACIFICSOURCE\DBD_PD] FOR LOGIN [PACIFICSOURCE\DBD_PD] WITH DEFAULT_SCHEMA=[dbo]

--	EXEC sys.sp_addrolemember ''dbDeploy'',''PACIFICSOURCE\DBD_PD''
--END
' /* TaskScript - varchar(max) */
		, (@maxSort+1) /* Sort - int NOT NULL */
		, 1 /* Active - bit NOT NULL */
		, GETDATE() /* 'YYYY-MM-DD hh:mm:ss[.nnn]' LastModDate - datetime NOT NULL */);

	FETCH NEXT FROM ParamCur INTO @DatabaseName,@maxSort

END

CLOSE ParamCur
DEALLOCATE ParamCur
