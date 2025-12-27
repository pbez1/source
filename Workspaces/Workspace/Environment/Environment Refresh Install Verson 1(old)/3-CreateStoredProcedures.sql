USE [admin]
GO

/****** Object:  StoredProcedure [dbo].[sp_hexadecimal]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_hexadecimal]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_hexadecimal]
GO

/****** Object:  StoredProcedure [dbo].[sp_help_revlogin]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_help_revlogin]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_help_revlogin]
GO

/****** Object:  StoredProcedure [dbo].[RefreshRunRefresh]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshRunRefresh]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshRunRefresh]
GO

/****** Object:  StoredProcedure [dbo].[RefreshGetCurrentJobId]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshGetCurrentJobId]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshGetCurrentJobId]
GO

/****** Object:  StoredProcedure [dbo].[RefreshGenerateRestoreScript]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshGenerateRestoreScript]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshGenerateRestoreScript]
GO

/****** Object:  StoredProcedure [dbo].[RefreshFixOrphanedUsers]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshFixOrphanedUsers]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshFixOrphanedUsers]
GO

/****** Object:  StoredProcedure [dbo].[RefreshDropSourceEnvironmentUsers]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshDropSourceEnvironmentUsers]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshDropSourceEnvironmentUsers]
GO

/****** Object:  StoredProcedure [dbo].[RefreshCreateLog]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshCreateLog]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshCreateLog]
GO

/****** Object:  StoredProcedure [dbo].[RefreshCreateJob]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshCreateJob]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshCreateJob]
GO

/****** Object:  StoredProcedure [dbo].[RefreshCloseLogStep]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshCloseLogStep]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshCloseLogStep]
GO

/****** Object:  StoredProcedure [dbo].[RefreshCloseJob]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshCloseJob]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshCloseJob]
GO

/****** Object:  StoredProcedure [dbo].[RefreshBuildGeneratePermissionScript_old]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshBuildGeneratePermissionScript_old]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshBuildGeneratePermissionScript_old]
GO

/****** Object:  StoredProcedure [dbo].[RefreshBuildGeneratePermissionScript]    Script Date: 4/16/2015 9:53:30 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshBuildGeneratePermissionScript]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[RefreshBuildGeneratePermissionScript]
GO

/****** Object:  StoredProcedure [dbo].[RefreshBuildGeneratePermissionScript]    Script Date: 4/16/2015 9:53:30 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshBuildGeneratePermissionScript]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'CREATE PROCEDURE [dbo].[RefreshBuildGeneratePermissionScript] (
	@DatabaseName varchar(100),
	@SqlScript varchar(max) OUTPUT
)

AS
BEGIN
	SET NOCOUNT ON

	CREATE TABLE #DbDeployRoleTbl (RoleExists INT)

	DECLARE @ScriptTbl TABLE (script varchar(max))

	INSERT INTO @ScriptTbl 
	SELECT CONVERT(VARCHAR(MAX),''
	IF OBJECT_ID(''''tempdb..#RefreshJobMessages'''') IS NULL
	BEGIN
		CREATE TABLE #RefreshJobMessages (DatabaseName VARCHAR(100), Step VARCHAR(100), Msg VARCHAR(MAX))
	END
	
	DECLARE @errMsg varchar(max)
	'')

	INSERT INTO @ScriptTbl
	EXEC(''SELECT ''''IF NOT EXISTS(SELECT * FROM sys.database_principals WHERE name='''''''''''' + RTrim(u.name) + '''''''''''')
		CREATE USER ['''' + RTrim(u.name) + ''''] FOR LOGIN ['''' + RTrim(l.name) COLLATE DATABASE_DEFAULT + ''''] WITH DEFAULT_SCHEMA = dbo'''' as AddUser
	FROM '' + @DatabaseName + ''.sys.sysusers u 
	INNER JOIN '' + @DatabaseName + ''.sys.syslogins l 
	 ON u.sid = l.sid
	INNER JOIN '' + @DatabaseName + ''.sys.database_principals p
	 ON u.sid = p.sid
	WHERE u.islogin = 1
	 AND u.hasdbaccess = 1
	 AND u.name NOT IN (''''dbo'''',''''guest'''',''''audit'''')
	 AND u.name NOT LIKE ''''##%''''
	 AND p.default_schema_name IS NOT NULL
	ORDER BY u.name'')

	INSERT INTO @ScriptTbl
	EXEC(''SELECT ''''IF NOT EXISTS(SELECT * FROM sys.database_principals WHERE name='''''''''''' + RTrim(u.name) + '''''''''''')
		CREATE USER ['''' + RTrim(u.name) + ''''] FOR LOGIN ['''' + RTrim(l.name) COLLATE DATABASE_DEFAULT + '''']'''' as AddGroup
	FROM '' + @DatabaseName + ''.sys.sysusers u 
	INNER JOIN '' + @DatabaseName + ''.sys.syslogins l 
	 ON u.sid = l.sid
	INNER JOIN '' + @DatabaseName + ''.sys.database_principals p
	 ON u.sid = p.sid
	WHERE u.islogin = 1
	 AND u.hasdbaccess = 1
	 AND u.name NOT IN (''''dbo'''',''''guest'''',''''audit'''')
	 AND u.name NOT LIKE ''''##%''''
	 AND p.default_schema_name IS NULL
	ORDER BY u.name'')


	INSERT INTO @ScriptTbl 
	EXEC(''SELECT ''''IF NOT EXISTS(select 1 
	from '' + @DatabaseName + ''.sys.database_principals u 
	inner join sys.database_role_members ur 
		on u.principal_id = ur.member_principal_id 
	inner join sys.database_principals r 
		on ur.role_principal_id = r.principal_id 
	where r.name = '''''''''''' + RTrim(r.name) + ''''''''''''
	and u.name = '''''''''''' + RTrim(u.name) + '''''''''''')
			BEGIN
				BEGIN TRY BEGIN TRANSACTION EXEC sp_addrolemember '''''''''''' + RTrim(r.name) + '''''''''''','''''''''''' + RTrim(u.name) + ''''''''''''; COMMIT; END TRY BEGIN CATCH ROLLBACK; SET @errMsg=(SELECT ERROR_MESSAGE()); INSERT INTO #RefreshJobMessages VALUES ('''''''''' + @DatabaseName + '''''''''',''''''''PERMISSIONS'''''''',@errMsg); END CATCH
			END'''' as AddRole

	FROM '' + @DatabaseName + ''.sys.database_principals u
	INNER JOIN '' + @DatabaseName + ''.sys.sysmembers m
	 ON u.principal_id = m.memberuid
	INNER JOIN '' + @DatabaseName + ''.sys.sysusers r
	 ON m.groupuid = r.uid
	--INNER JOIN master.sys.syslogins l
	-- ON u.sid = l.sid
	WHERE r.issqlrole = 1
	 AND u.name NOT IN (''''dbo'''',''''guest'''',''''audit'''')
	 AND r.name LIKE ''''%'''' AND r.name NOT LIKE ''''MSMerge%''''
	ORDER BY r.name,u.name'')

	--EXEC sp_addrolemember '''''''''''' + RTrim(r.name) + '''''''''''','''''''''''' + RTrim(Coalesce(u.name,l.name) COLLATE DATABASE_DEFAULT) + '''''''''''''''' as AddRole

	-- Assign Database Roles/Permissions
	DECLARE @script varchar(MAX)
	SET @script=''''
	SET @SqlScript = CONVERT(VARCHAR(max),''USE '' + CONVERT(VARCHAR(max),@DatabaseName) + ''

	'')

	DECLARE RoleCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
	SELECT script FROM @ScriptTbl

	OPEN RoleCur

	FETCH NEXT FROM RoleCur INTO @script

	WHILE @@FETCH_STATUS = 0 BEGIN

		SET @SqlScript = @SqlScript + @script + ''
	
	''
		FETCH NEXT FROM RoleCur INTO @script
	END

	CLOSE RoleCur
	DEALLOCATE RoleCur


	DECLARE @UserScripts TABLE (SqlScript varchar(MAX))
	INSERT INTO @UserScripts 
	EXEC(''USE '' + @DatabaseName + ''
	SELECT CAST(
	(SELECT 
		ISNULL((''''BEGIN TRY BEGIN TRANSACTION '''' + q2.PermissionState + '''' '''' + PermissionType + '''' ON ['''' + q2.[Schema] + ''''].['''' + q2.ObjectName + ''''] TO '''' + 
		(CASE WHEN q2.Provision IN (''''ROLE'''',''''PUBLIC'''') THEN [Role]
			WHEN q2.Provision=''''DIRECT'''' THEN q2.[UserName] 
			ELSE '''''''' END) + ''''; COMMIT; END TRY BEGIN CATCH ROLLBACK; SET @errMsg=(SELECT ERROR_MESSAGE()); INSERT INTO #RefreshJobMessages VALUES ('''''''''' + @DatabaseName + '''''''''',''''''''PERMISSIONS'''''''',@errMsg); END CATCH'''' + char(10)),'''''''')-- AS SqlScript
		FROM (
			SELECT DISTINCT [PermissionState],[PermissionType],[Schema],[ObjectName],[Provision],[Role],[UserName]
			FROM (
				--List all access provisioned to a sql user or windows user/group directly 
				SELECT  
					[UserName] = CASE princ.[type] 
									WHEN ''''S'''' THEN princ.[name]
									WHEN ''''U'''' THEN ulogin.[name] COLLATE Latin1_General_CI_AI
								 END,
					[UserType] = CASE princ.[type]
									WHEN ''''S'''' THEN ''''SQL User''''
									WHEN ''''U'''' THEN ''''Windows User''''
								 END,  
					[DatabaseUserName] = princ.[name],       
					[Role] = null,      
					[PermissionType] = perm.[permission_name],       
					[PermissionState] = perm.[state_desc],       
					[ObjectType] = obj.type_desc,--perm.[class_desc], 
					s.name as [Schema],     
					[ObjectName] = OBJECT_NAME(perm.major_id),
					[ColumnName] = col.[name],
					[Provision] = ''''DIRECT''''
				FROM    
					--database user
					sys.database_principals princ  
				LEFT JOIN
					--Login accounts
					sys.login_token ulogin on princ.[sid] = ulogin.[sid]
				LEFT JOIN        
					--Permissions
					master.sys.database_permissions perm ON perm.[grantee_principal_id] = princ.[principal_id]
				LEFT JOIN
					--Table columns
					sys.columns col ON col.[object_id] = perm.major_id 
									AND col.[column_id] = perm.[minor_id]
				LEFT JOIN
					sys.objects obj ON perm.[major_id] = obj.[object_id]
				LEFT JOIN 
					sys.schemas s ON s.schema_id=obj.schema_id
				WHERE 
					princ.[type] in (''''S'''',''''U'''') --AND perm.[permission_name]<>''''CONNECT''''
				UNION
				--List all access provisioned to a sql user or windows user/group through a database or application role
				SELECT DISTINCT
					--[UserName] = CASE memberprinc.[type] 
					--                WHEN ''''S'''' THEN memberprinc.[name]
					--                WHEN ''''U'''' THEN ulogin.[name] COLLATE Latin1_General_CI_AI
					--             END,
					[UserName] = '''''''',
					[UserType] = CASE memberprinc.[type]
									WHEN ''''S'''' THEN ''''SQL User''''
									WHEN ''''U'''' THEN ''''Windows User''''
								 END, 
					[DatabaseUserName] = '''''''', --memberprinc.[name],   
					[Role] = roleprinc.[name],      
					[PermissionType] = perm.[permission_name],       
					[PermissionState] = perm.[state_desc],       
					[ObjectType] = obj.type_desc,--perm.[class_desc],  
					s.name as [Schema], 
					[ObjectName] = OBJECT_NAME(perm.major_id),
					[ColumnName] = col.[name],
					[Provision] = ''''ROLE''''
				FROM    
					--Role/member associations
					sys.database_role_members members
				JOIN
					--Roles
					sys.database_principals roleprinc ON roleprinc.[principal_id] = members.[role_principal_id]
				JOIN
					--Role members (database users)
					sys.database_principals memberprinc ON memberprinc.[principal_id] = members.[member_principal_id]
				LEFT JOIN
					--Login accounts
					sys.login_token ulogin on memberprinc.[sid] = ulogin.[sid]
				LEFT JOIN        
					--Permissions
					sys.database_permissions perm ON perm.[grantee_principal_id] = roleprinc.[principal_id]
				LEFT JOIN
					--Table columns
					sys.columns col on col.[object_id] = perm.major_id 
									AND col.[column_id] = perm.[minor_id]
				LEFT JOIN
					sys.objects obj ON perm.[major_id] = obj.[object_id]
				LEFT JOIN 
					sys.schemas s ON s.schema_id=obj.schema_id
				UNION
				--List all access provisioned to the public role, which everyone gets by default
				SELECT  
					[UserName] = ''''{All Users}'''',
					[UserType] = ''''{All Users}'''', 
					[DatabaseUserName] = ''''{All Users}'''',       
					[Role] = roleprinc.[name],      
					[PermissionType] = perm.[permission_name],       
					[PermissionState] = perm.[state_desc],       
					[ObjectType] = obj.type_desc,--perm.[class_desc], 
					s.name as [Schema], 
					[ObjectName] = OBJECT_NAME(perm.major_id),
					[ColumnName] = col.[name],
					[Provision] = ''''PUBLIC''''
				FROM    
					--Roles
					sys.database_principals roleprinc
				LEFT JOIN        
					--Role permissions
					sys.database_permissions perm ON perm.[grantee_principal_id] = roleprinc.[principal_id]
				LEFT JOIN
					--Table columns
					sys.columns col on col.[object_id] = perm.major_id 
									AND col.[column_id] = perm.[minor_id]                   
				JOIN 
					--All objects   
					sys.objects obj ON obj.[object_id] = perm.[major_id]
				LEFT JOIN 
					sys.schemas s ON s.schema_id=obj.schema_id
				WHERE
					--Only roles
					roleprinc.[type] = ''''R'''' AND
					--Only public role
					roleprinc.[name] = ''''public'''' AND
					--Only objects of ours, not the MS objects
					obj.is_ms_shipped = 0
			) q
		)q2
		WHERE q2.PermissionType IS NOT NULL AND q2.ObjectName IS NOT NULL
		ORDER BY q2.Provision
		FOR XML PATH('''''''')
	) AS varchar(MAX))
	'')

	SET @SqlScript=@SqlScript + CONVERT(varchar(max),ISNULL((SELECT TOP 1 SqlScript FROM @UserScripts),''''))

	--SET dbDeploy ROLE RIGHTS

	

	DECLARE @dbDSql VARCHAR(500)
	SET @dbDSql=N''SELECT 1 FROM '' + @DatabaseName + N''.sys.database_principals WHERE type_desc = ''''DATABASE_ROLE'''' AND name = ''''dbDeploy''''''	
	EXEC(''INSERT INTO #DbDeployRoleTbl (RoleExists)
	'' + @dbDSql)

	IF (SELECT COUNT(*) FROM #DbDeployRoleTbl ddrt WHERE ddrt.RoleExists=1)>0
	BEGIN
	SET @SqlScript=@SqlScript + CONVERT(VARCHAR(max),''
	ALTER AUTHORIZATION ON SCHEMA::[db_accessadmin] TO [dbDeploy]
	ALTER AUTHORIZATION ON SCHEMA::[db_securityadmin] TO [dbDeploy]
	GRANT ALTER ANY SCHEMA TO [dbDeploy]
	GRANT CONTROL TO [dbDeploy]
	GRANT CREATE PROCEDURE TO [dbDeploy]
	GRANT CREATE SCHEMA TO [dbDeploy]
	GRANT CREATE TABLE TO [dbDeploy]
	GRANT CREATE VIEW TO [dbDeploy]
	GRANT EXECUTE TO [dbDeploy]
	GRANT INSERT TO [dbDeploy]
	GRANT SELECT TO [dbDeploy]
	GRANT UPDATE TO [dbDeploy]
	GRANT VIEW DEFINITION TO [dbDeploy]
	'')
	END

	DROP TABLE #DbDeployRoleTbl

	SET NOCOUNT OFF
END' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshBuildGeneratePermissionScript_old]    Script Date: 4/16/2015 9:53:30 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshBuildGeneratePermissionScript_old]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'
CREATE PROCEDURE [dbo].[RefreshBuildGeneratePermissionScript_old] (
	@DatabaseName varchar(100),
	@SqlScript varchar(max) OUTPUT
)

AS
BEGIN
	SET NOCOUNT ON

	SET @SqlScript = ''-- Scripted from '' + @@SERVERNAME + ''.'' + DB_NAME() + ''
	-- by '' + SYSTEM_USER + '' -- '' + CAST(GETDATE() AS VARCHAR) + ''


	USE '' + @DatabaseName + ''

	''

	DECLARE @ScriptTbl TABLE (script varchar(max))

	INSERT INTO @ScriptTbl
	EXEC(''SELECT ''''IF NOT EXISTS(SELECT * FROM sys.database_principals WHERE name='''''''''''' + RTrim(u.name) + '''''''''''')
		CREATE USER ['''' + RTrim(u.name) + ''''] FOR LOGIN ['''' + RTrim(l.name) COLLATE DATABASE_DEFAULT + ''''] WITH DEFAULT_SCHEMA = dbo'''' as AddUser
	FROM '' + @DatabaseName + ''.sys.sysusers u 
	INNER JOIN '' + @DatabaseName + ''.sys.syslogins l 
	 ON u.sid = l.sid
	INNER JOIN '' + @DatabaseName + ''.sys.database_principals p
	 ON u.sid = p.sid
	WHERE u.islogin = 1
	 AND u.hasdbaccess = 1
	 AND u.name NOT IN (''''dbo'''',''''guest'''',''''audit'''')
	 AND u.name NOT LIKE ''''##%''''
	 AND p.default_schema_name IS NOT NULL
	ORDER BY u.name'')

	INSERT INTO @ScriptTbl
	EXEC(''SELECT ''''IF NOT EXISTS(SELECT * FROM sys.database_principals WHERE name='''''''''''' + RTrim(u.name) + '''''''''''')
		CREATE USER ['''' + RTrim(u.name) + ''''] FOR LOGIN ['''' + RTrim(l.name) COLLATE DATABASE_DEFAULT + '''']'''' as AddGroup
	FROM '' + @DatabaseName + ''.sys.sysusers u 
	INNER JOIN '' + @DatabaseName + ''.sys.syslogins l 
	 ON u.sid = l.sid
	INNER JOIN '' + @DatabaseName + ''.sys.database_principals p
	 ON u.sid = p.sid
	WHERE u.islogin = 1
	 AND u.hasdbaccess = 1
	 AND u.name NOT IN (''''dbo'''',''''guest'''',''''audit'''')
	 AND u.name NOT LIKE ''''##%''''
	 AND p.default_schema_name IS NULL
	ORDER BY u.name'')


	INSERT INTO @ScriptTbl 
	EXEC(''SELECT ''''IF NOT EXISTS(select 1 
	from '' + @DatabaseName + ''.sys.database_principals u 
	inner join sys.database_role_members ur 
		on u.principal_id = ur.member_principal_id 
	inner join sys.database_principals r 
		on ur.role_principal_id = r.principal_id 
	where r.name = '''''''''''' + RTrim(r.name) + '''''''''''' 
	and u.name = '''''''''''' + RTrim(Coalesce(u.name,l.name) COLLATE DATABASE_DEFAULT) + '''''''''''')
			EXEC sp_addrolemember '''''''''''' + RTrim(r.name) + '''''''''''','''''''''''' + RTrim(Coalesce(u.name,l.name) COLLATE DATABASE_DEFAULT) + '''''''''''''''' as AddRole

	FROM '' + @DatabaseName + ''.sys.sysusers u
	INNER JOIN '' + @DatabaseName + ''.sys.sysmembers m
	 ON u.uid = m.memberuid
	INNER JOIN '' + @DatabaseName + ''.sys.sysusers r
	 ON m.groupuid = r.uid
	INNER JOIN master.sys.syslogins l
	 ON u.sid = l.sid
	WHERE r.issqlrole = 1
	 AND u.name NOT IN (''''dbo'''',''''guest'''',''''audit'''')
	 AND r.name LIKE ''''%''''
	ORDER BY r.name,u.name'')




	-- Assign Database Roles/Permissions
	DECLARE @script varchar(MAX)
	SET @script=''''

	DECLARE RoleCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
	SELECT script FROM @ScriptTbl

	OPEN RoleCur

	FETCH NEXT FROM RoleCur INTO @script

	WHILE @@FETCH_STATUS = 0 BEGIN

		SET @SqlScript = @SqlScript + @script + ''
	
	''
		FETCH NEXT FROM RoleCur INTO @script
	END

	CLOSE RoleCur
	DEALLOCATE RoleCur

	DECLARE @UserScripts TABLE (SqlScript varchar(MAX))
	INSERT INTO @UserScripts 
	EXEC(''USE '' + @DatabaseName + ''
	SELECT CAST(
	(SELECT 
		ISNULL((''''BEGIN TRY '''' + q2.PermissionState + '''' '''' + PermissionType + '''' ON '''' + q2.[Schema] + ''''.'''' + q2.ObjectName + '''' TO '''' + 
		(CASE WHEN q2.Provision IN (''''ROLE'''',''''PUBLIC'''') THEN [Role]
			WHEN q2.Provision=''''DIRECT'''' THEN q2.[UserName] 
			ELSE '''''''' END) + ''''; END TRY BEGIN CATCH PRINT ERROR_MESSAGE(); END CATCH'''' + char(10)),'''''''')-- AS SqlScript
		FROM (
			SELECT DISTINCT [PermissionState],[PermissionType],[Schema],[ObjectName],[Provision],[Role],[UserName]
			FROM (
				--List all access provisioned to a sql user or windows user/group directly 
				SELECT  
					[UserName] = CASE princ.[type] 
									WHEN ''''S'''' THEN princ.[name]
									WHEN ''''U'''' THEN ulogin.[name] COLLATE Latin1_General_CI_AI
								 END,
					[UserType] = CASE princ.[type]
									WHEN ''''S'''' THEN ''''SQL User''''
									WHEN ''''U'''' THEN ''''Windows User''''
								 END,  
					[DatabaseUserName] = princ.[name],       
					[Role] = null,      
					[PermissionType] = perm.[permission_name],       
					[PermissionState] = perm.[state_desc],       
					[ObjectType] = obj.type_desc,--perm.[class_desc], 
					s.name as [Schema],     
					[ObjectName] = OBJECT_NAME(perm.major_id),
					[ColumnName] = col.[name],
					[Provision] = ''''DIRECT''''
				FROM    
					--database user
					sys.database_principals princ  
				LEFT JOIN
					--Login accounts
					sys.login_token ulogin on princ.[sid] = ulogin.[sid]
				LEFT JOIN        
					--Permissions
					master.sys.database_permissions perm ON perm.[grantee_principal_id] = princ.[principal_id]
				LEFT JOIN
					--Table columns
					sys.columns col ON col.[object_id] = perm.major_id 
									AND col.[column_id] = perm.[minor_id]
				LEFT JOIN
					sys.objects obj ON perm.[major_id] = obj.[object_id]
				LEFT JOIN 
					sys.schemas s ON s.schema_id=obj.schema_id
				WHERE 
					princ.[type] in (''''S'''',''''U'''') --AND perm.[permission_name]<>''''CONNECT''''
				UNION
				--List all access provisioned to a sql user or windows user/group through a database or application role
				SELECT DISTINCT
					--[UserName] = CASE memberprinc.[type] 
					--                WHEN ''''S'''' THEN memberprinc.[name]
					--                WHEN ''''U'''' THEN ulogin.[name] COLLATE Latin1_General_CI_AI
					--             END,
					[UserName] = '''''''',
					[UserType] = CASE memberprinc.[type]
									WHEN ''''S'''' THEN ''''SQL User''''
									WHEN ''''U'''' THEN ''''Windows User''''
								 END, 
					[DatabaseUserName] = '''''''', --memberprinc.[name],   
					[Role] = roleprinc.[name],      
					[PermissionType] = perm.[permission_name],       
					[PermissionState] = perm.[state_desc],       
					[ObjectType] = obj.type_desc,--perm.[class_desc],  
					s.name as [Schema], 
					[ObjectName] = OBJECT_NAME(perm.major_id),
					[ColumnName] = col.[name],
					[Provision] = ''''ROLE''''
				FROM    
					--Role/member associations
					sys.database_role_members members
				JOIN
					--Roles
					sys.database_principals roleprinc ON roleprinc.[principal_id] = members.[role_principal_id]
				JOIN
					--Role members (database users)
					sys.database_principals memberprinc ON memberprinc.[principal_id] = members.[member_principal_id]
				LEFT JOIN
					--Login accounts
					sys.login_token ulogin on memberprinc.[sid] = ulogin.[sid]
				LEFT JOIN        
					--Permissions
					sys.database_permissions perm ON perm.[grantee_principal_id] = roleprinc.[principal_id]
				LEFT JOIN
					--Table columns
					sys.columns col on col.[object_id] = perm.major_id 
									AND col.[column_id] = perm.[minor_id]
				LEFT JOIN
					sys.objects obj ON perm.[major_id] = obj.[object_id]
				LEFT JOIN 
					sys.schemas s ON s.schema_id=obj.schema_id
				UNION
				--List all access provisioned to the public role, which everyone gets by default
				SELECT  
					[UserName] = ''''{All Users}'''',
					[UserType] = ''''{All Users}'''', 
					[DatabaseUserName] = ''''{All Users}'''',       
					[Role] = roleprinc.[name],      
					[PermissionType] = perm.[permission_name],       
					[PermissionState] = perm.[state_desc],       
					[ObjectType] = obj.type_desc,--perm.[class_desc], 
					s.name as [Schema], 
					[ObjectName] = OBJECT_NAME(perm.major_id),
					[ColumnName] = col.[name],
					[Provision] = ''''PUBLIC''''
				FROM    
					--Roles
					sys.database_principals roleprinc
				LEFT JOIN        
					--Role permissions
					sys.database_permissions perm ON perm.[grantee_principal_id] = roleprinc.[principal_id]
				LEFT JOIN
					--Table columns
					sys.columns col on col.[object_id] = perm.major_id 
									AND col.[column_id] = perm.[minor_id]                   
				JOIN 
					--All objects   
					sys.objects obj ON obj.[object_id] = perm.[major_id]
				LEFT JOIN 
					sys.schemas s ON s.schema_id=obj.schema_id
				WHERE
					--Only roles
					roleprinc.[type] = ''''R'''' AND
					--Only public role
					roleprinc.[name] = ''''public'''' AND
					--Only objects of ours, not the MS objects
					obj.is_ms_shipped = 0
			) q
		)q2
		WHERE q2.PermissionType IS NOT NULL AND q2.ObjectName IS NOT NULL
		ORDER BY q2.Provision
		FOR XML PATH('''''''')
	) AS varchar(MAX))
	'')

	SET @SqlScript=@SqlScript + ISNULL((SELECT TOP 1 SqlScript FROM @UserScripts),'''')

END' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshCloseJob]    Script Date: 4/16/2015 9:53:30 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshCloseJob]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'
CREATE PROCEDURE [dbo].[RefreshCloseJob] (
	@JobId int
)
AS 
BEGIN
	UPDATE RefreshJob SET JobEndTime=GETDATE() WHERE Id=@JobId
END' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshCloseLogStep]    Script Date: 4/16/2015 9:53:30 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshCloseLogStep]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'CREATE PROCEDURE [dbo].[RefreshCloseLogStep] (
	@LogId int
)
AS 
BEGIN
	UPDATE RefreshLog SET StepEndTime=GETDATE() WHERE Id=@LogId
END' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshCreateJob]    Script Date: 4/16/2015 9:53:30 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshCreateJob]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'CREATE PROCEDURE [dbo].[RefreshCreateJob] (
	@JobId int OUTPUT,@GroupId INT=1
)
AS
BEGIN
	INSERT INTO RefreshJob (JobStartTime,GroupId) VALUES (GETDATE(),@GroupId)

	SELECT @JobId=SCOPE_IDENTITY()
	RETURN @JobId
END
' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshCreateLog]    Script Date: 4/16/2015 9:53:31 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshCreateLog]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'
CREATE PROCEDURE [dbo].[RefreshCreateLog] (
	@RefreshJobId int,
	@DatabaseName varchar(100),
	@StepName varchar(100),
	@LogId int OUTPUT
)
AS
BEGIN
	INSERT INTO RefreshLog (RefreshJobId,DatabaseName,StepName)
	VALUES (@RefreshJobId, @DatabaseName,@StepName)

	SELECT @LogId=SCOPE_IDENTITY()
	RETURN @LogId
END

' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshDropSourceEnvironmentUsers]    Script Date: 4/16/2015 9:53:31 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshDropSourceEnvironmentUsers]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'CREATE PROCEDURE [dbo].[RefreshDropSourceEnvironmentUsers] (
	@DatabaseName varchar(100),
	@SqlScript varchar(MAX) OUTPUT
)
AS
BEGIN

	SET @SqlScript = ''	USE '' + @DatabaseName + ''
	SET NOCOUNT ON
	-- Declarations and Setup
	DECLARE @ExecuteThis	VARCHAR(200)
	--DECLARE @UserName		VARCHAR(50)
	DECLARE @UserName		VARCHAR(100)
	DECLARE @SchemaBound	BIT

	DECLARE @DropList TABLE (
		CommandNum			INT,
		DropCommand			VARCHAR(200),
		--UserName			VARCHAR(50),
		UserName			VARCHAR(100),
		SchemaBound			BIT
		)

	DECLARE @AddList TABLE (
		CommandNum			INT,
		AddCommand			VARCHAR(200)
		)

	DECLARE @SchemaList	TABLE (
		SchemaName			VARCHAR(50)
		)
		

	-- Add code to prevent running this on system databases.
	IF ('''''' + @DatabaseName + '''''' IN (''''master'''', ''''model'''', ''''msdb'''', ''''tempdb''''))
	BEGIN
		PRINT ''''Script Aborted: Cannot drop users on a system database''''
	END
	ELSE
	BEGIN
	
		-- Get list of schemas on this database
		INSERT @SchemaList (SchemaName)
		SELECT DISTINCT SCHEMA_NAME(schema_id) AS SchemaName 
		FROM ''+ @DatabaseName +''.sys.objects
	
		-- Create drop command list
		INSERT @DropList (CommandNum, DropCommand, UserName, SchemaBound)
		SELECT
			ROW_NUMBER() OVER (ORDER BY u.Name),
			CHAR(10) + ''''DROP USER ['''' + RTRIM(u.Name) + '''']'''' AS ''''Command'''',
			u.Name,
			CASE WHEN s.SchemaName IS NULL THEN 0 ELSE 1 END
		FROM ''+ @DatabaseName +''.dbo.sysusers u
		LEFT JOIN @SchemaList s  
			ON s.SchemaName = u.Name COLLATE DATABASE_DEFAULT
		WHERE u.islogin = 1
			AND u.hasdbaccess = 1
			AND u.name NOT IN (''''dbo'''',''''guest'''',''''audit'''')
			AND u.name NOT LIKE ''''##%''''
		ORDER BY u.name 

		-- Create add command list
		INSERT @AddList (CommandNum, AddCommand)
		SELECT ROW_NUMBER() OVER (ORDER BY x.Name1, x.CommandOrder, x.Name2),
			x.AddCommand
		FROM (
			SELECT
				1 AS ''''CommandOrder'''',
				u.name AS ''''Name1'''',
				u.name AS ''''Name2'''',
				CHAR(10) + ''''CREATE USER ['''' + RTrim(u.name) + ''''] FOR LOGIN ['''' + RTrim(l.name) COLLATE DATABASE_DEFAULT + '''']'''' AS ''''AddCommand''''
			FROM ''+ @DatabaseName +''.dbo.sysusers u 
			INNER JOIN ''+ @DatabaseName +''.sys.syslogins l 
			 ON u.sid = l.sid
			WHERE u.islogin = 1
			 AND u.hasdbaccess = 1
			 AND u.name COLLATE Latin1_General_BIN NOT IN (''''dbo'''',''''guest'''',''''audit'''')
			 AND u.name COLLATE Latin1_General_BIN NOT LIKE ''''##%''''

			UNION ALL

			SELECT
				5 AS ''''CommandOrder'''',
				u.name AS ''''Name1'''',
				r.name AS ''''Name2'''',
				''''EXEC sp_addrolemember '''''''''''' + RTrim(r.name) + '''''''''''','''''''''''' + RTrim(Coalesce(u.name,l.name) COLLATE DATABASE_DEFAULT) + '''''''''''''''' AS ''''AddCommand''''
			FROM ''+ @DatabaseName +''.dbo.sysusers u
			INNER JOIN ''+ @DatabaseName +''.dbo.sysmembers m
			 ON u.uid = m.memberuid
			INNER JOIN ''+ @DatabaseName +''.dbo.sysusers r
			 ON m.groupuid = r.uid
			INNER JOIN master.dbo.syslogins l
			 ON u.sid = l.sid
			WHERE r.issqlrole = 1
			 AND u.name COLLATE Latin1_General_BIN NOT IN (''''dbo'''',''''guest'''',''''audit'''')
			 AND r.name COLLATE Latin1_General_BIN LIKE ''''%''''
			--	ORDER BY r.name,u.name
			) AS x
		WHERE x.Name1 COLLATE Latin1_General_BIN NOT IN (SELECT SchemaName FROM @SchemaList)
		ORDER BY x.Name1, x.CommandOrder, x.Name2

	
		DECLARE @DropScript varchar(max)=''''''''
		WHILE EXISTS (SELECT 1 FROM @DropList)
			BEGIN
				SELECT TOP 1 
					@ExecuteThis = DropCommand, 
					@UserName= UserName, 
					@SchemaBound = SchemaBound 
				FROM @DropList
		
			
				IF (@SchemaBound=1)
				BEGIN
				PRINT ''''''''
				PRINT ''''WARNING: The user ['''' + @UserName + ''''] is NOT BEING DROPPED because there are dependent schema objects! ''''
				END
				ELSE
				BEGIN
					--PRINT @ExecuteThis
				
					BEGIN TRY
						EXEC (@ExecuteThis)		
					END TRY
					BEGIN CATCH
						PRINT ERROR_MESSAGE()
				END CATCH
				
			END

				DELETE @DropList
				WHERE CommandNum = (SELECT TOP 1 CommandNum FROM @DropList)
			END
	END''
END' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshFixOrphanedUsers]    Script Date: 4/16/2015 9:53:31 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshFixOrphanedUsers]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'CREATE PROCEDURE [dbo].[RefreshFixOrphanedUsers]
	@DatabaseName varchar(100)
AS
BEGIN
	EXEC(''USE '' + @DatabaseName + ''

	DECLARE @Users TABLE (UserName varchar(100),UserSID varbinary(100))

	--Get list of orphaned users
	INSERT INTO @Users
	EXEC sp_change_users_login ''''Report''''

	DECLARE @UserName varchar(100)

	DECLARE OrphansCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
		SELECT UserName FROM @Users

	OPEN OrphansCur

	FETCH NEXT FROM OrphansCur INTO @UserName

	WHILE @@FETCH_STATUS = 0 BEGIN
	
		BEGIN TRY
			--Fix User
			EXEC sp_change_users_login @Action= ''''update_one'''', @UserNamePattern=@UserName , @LoginName=@UserName ;
		END TRY
		BEGIN CATCH
			PRINT ''''Orphaned user '''' + @UserName + '''' cannot be fixed.''''
		END CATCH

		FETCH NEXT FROM OrphansCur INTO @UserName

	END

	CLOSE OrphansCur
	DEALLOCATE OrphansCur
'')

END

' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshGenerateRestoreScript]    Script Date: 4/16/2015 9:53:31 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshGenerateRestoreScript]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'CREATE PROCEDURE [dbo].[RefreshGenerateRestoreScript] (
	@ServerName VARCHAR(250),
	@DatabaseName VARCHAR(250),
	@SourceDbName varchar(250),
	@NetworkBackupFilePath VARCHAR(500),
	@RecoveryMode varchar(50)=''SIMPLE'',
	@WithReplace BIT=1,
	@SqlScript varchar(MAX) OUTPUT
)
AS
BEGIN
	--DECLARE @ServerName VARCHAR(250)=''SPF-SV-SQLEAM1'',
	--@DatabaseName VARCHAR(250)=''EAM'',
	--@NetworkBackupFilePath VARCHAR(500)=''\\bnd-sv-backup2\BackupVolD\EAM\'',
	--@RecoveryMode varchar(50)=''SIMPLE'',
	--@SqlScript varchar(MAX)



	DECLARE @MdfFileName varchar(250)
	DECLARE @LdfFileName varchar(250)
	DECLARE @MdfLocation varchar(500)
	DECLARE @LdfLocation varchar(500)
	DECLARE @FullBackupFile NVARCHAR(260)=''''
	DECLARE @DiffBackupFile NVARCHAR(260)=''''
	DECLARE @Restore varchar(max)
	DECLARE @Restore2 varchar(max)
	DECLARE @KillStmt VARCHAR(8000)
	DECLARE @FileNameTbl TABLE (bkpType varchar(25), FileName varchar(250))
	DECLARE @FullBackupDate varchar(25)
	DECLARE @DiffBackupDate varchar(25)
	--DECLARE @PhysicalBackupPath varchar(500)=''''

	DECLARE @DataFiles TABLE (fileName varchar(250), fileLocation VARCHAR(500))
	--------------------------------
	--Get Database File Names
	--------------------------------
	CREATE TABLE #DbFiles (name varchar(200), type_desc varchar(50),physical_name varchar(500))

	INSERT INTO #DbFiles
	EXEC(''select name,type_desc,physical_name from '' + @DatabaseName + ''.sys.database_files'') 

	INSERT INTO @DataFiles (fileName, fileLocation)
	SELECT name,physical_name FROM #DbFiles WHERE type_desc=''ROWS''

	--SELECT @MdfFileName=name,@MdfLocation=physical_name FROM #DbFiles WHERE type_desc=''ROWS''
	SELECT @LdfFileName=name,@LdfLocation=physical_name FROM #DbFiles WHERE type_desc=''LOG''


	CREATE TABLE #DirectoryTree (
		   id int IDENTITY( 1,1 )
		  ,subdirectory nvarchar(512 )
		  ,depth int
		  ,isfile bit);

	DECLARE @DBBackups TABLE (BackupFile varchar(260), BackupType varchar(25), BackupDate varchar(25))

	INSERT INTO #DirectoryTree (subdirectory, depth,isfile )
	EXEC sys.xp_dirtree @NetworkBackupFilePath, 0 , 1

	INSERT INTO @DBBackups (BackupFile, BackupType)
	(SELECT MAX(subdirectory) AS BackupFile, ''FULL'' AS BackupType
	FROM #DirectoryTree
	WHERE isfile = 1
	AND subdirectory LIKE @SourceDbName + ''_Full%''
	UNION ALL
	SELECT MAX(subdirectory) AS BackupFile , ''DIFF'' AS BackupType
	FROM #DirectoryTree
	WHERE isfile = 1
	AND subdirectory LIKE @SourceDbName + ''_Diff%'')

	UPDATE @DBBackups SET BackupDate=REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(BackupFile,@SourceDbName + ''_'', ''''),''Full_'',''''),''Diff_'',''''),''.bak'',''''),''.diff'','''')


	--THIS IS TO ACCOUNT FOR BACKUP FILES THAT DO NOT FOLLOW THE NAMING STANDARD. IT WILL ASSUME ALL ARE FULL BACKUPS.
	IF (SELECT COUNT(*) FROM @DBBackups WHERE BackupFile IS NOT NULL)=0
	BEGIN
		DELETE FROM @DBBackups

		INSERT INTO @DBBackups (BackupFile, BackupType, BackupDate)
		SELECT MAX(subdirectory) AS BackupFile, ''FULL'' AS BackupType, convert(varchar, getdate(), 112)
		FROM #DirectoryTree
		WHERE isfile = 1
		AND subdirectory LIKE @DatabaseName + ''_%''
	END


	--------------------------------
	--Get latest full bkp file name
	--------------------------------

	SELECT TOP 1 @FullBackupFile=BackupFile,@FullBackupDate=BackupDate
	FROM @DBBackups WHERE BackupType=''FULL''
	

	--------------------------------
	--Get latest diff bkp file name
	--------------------------------

	SELECT TOP 1 @DiffBackupFile=BackupFile,@DiffBackupDate=BackupDate
	FROM @DBBackups WHERE BackupType=''DIFF''

	---------------------------
	--Strip out bkp file names
	---------------------------

	--SET @FullBackupFile = REPLACE(@FullBackupFile, @PhysicalBackupPath, '''')
	--SET @DiffBackupFile = REPLACE(@DiffBackupFile, @PhysicalBackupPath, '''')

	--SET @FullBackupFile = (SELECT TOP 1 item FROM dbo.fnSplit(@FullBackupFile, ''\'') ORDER BY id DESC)
	--SET @DiffBackupFile = (SELECT TOP 1 item FROM dbo.fnSplit(@DiffBackupFile, ''\'') ORDER BY id DESC)

	SET @SqlScript = ''	USE master

	''

	----------------------------
	--Create KILL Command
	----------------------------

	IF @WithReplace=1
	BEGIN

	SET @SqlScript = @SqlScript + ''DECLARE @cmdKill VARCHAR(50)

	DECLARE killCursor CURSOR FOR
	SELECT ''''KILL '''' + Convert(VARCHAR(5), p.spid)
	FROM master.sys.sysprocesses AS p
	WHERE p.dbid = db_id('''''' + @DatabaseName + '''''')

	OPEN killCursor
	FETCH killCursor INTO @cmdKill

	WHILE 0 = @@fetch_status
	BEGIN
	EXECUTE (@cmdKill) 
	FETCH killCursor INTO @cmdKill
	END

	CLOSE killCursor
	DEALLOCATE killCursor 

	ALTER DATABASE '' + @DatabaseName + '' SET OFFLINE WITH ROLLBACK IMMEDIATE;

	''
	END
	----------------------------
	--Create FULL restore script
	----------------------------
	SET @SqlScript = @SqlScript + ''
	-----------------
	--Full Bkp
	-----------------
	EXECUTE master.dbo.xp_restore_database 
	@database = ''''''+ @DatabaseName +'''''',
	@filename = ''''''+ @NetworkBackupFilePath + '''' + @FullBackupFile + '''''',
	@filenumber = 1,
	''

	IF @WithReplace=1
	BEGIN
	SET @SqlScript = @SqlScript + ''@with = ''''REPLACE'''',
	''
	END
	SET @SqlScript = @SqlScript + ''@with = ''''STATS = 10'''',
	''
	IF (@DiffBackupDate>@FullBackupDate)
		SET @SqlScript = @SqlScript + ''	@with = ''''NORECOVERY'''',
	''
	
	DECLARE @mdfName VARCHAR(250), @mdfLoc VARCHAR(500)
    
    DECLARE mdfCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
    	SELECT fileName,fileLocation FROM @DataFiles
    
    OPEN mdfCur
    
    FETCH NEXT FROM mdfCur INTO @mdfName,@mdfLoc	
    
    WHILE @@FETCH_STATUS = 0 BEGIN
    
    SET @SqlScript = @SqlScript + ''	@with = ''''MOVE '''''''''' + @mdfName + '''''''''' TO ''''''''''+ @mdfLoc +'''''''''''''',
	''
    	FETCH NEXT FROM mdfCur INTO @mdfName,@mdfLoc	
    
    END
    
    CLOSE mdfCur
    DEALLOCATE mdfCur



	--SET @SqlScript = @SqlScript + ''	@with = ''''MOVE '''''''''' + @MdfFileName + '''''''''' TO ''''''''''+ @MdfLocation +'''''''''''''',
	--''
	SET @SqlScript = @SqlScript + ''	@with = ''''MOVE '''''''''' + @LdfFileName + '''''''''' TO '''''''''' + @LdfLocation + '''''''''''''',
	@affinity = 0,
	@logging = 0

	''

	SET @mdfName=''''
	SET @mdfLoc=''''

	----------------------------
	--Create Diff restore script
	----------------------------
	SET @Restore2 = ''EXECUTE master.dbo.xp_restore_database 
	@database = ''''''+ @DatabaseName +'''''',
	@filename = ''''''+ @NetworkBackupFilePath + '''' + @DiffBackupFile + '''''',
	@filenumber = 1,
	@with = ''''REPLACE'''',
	@with = ''''STATS = 10'''',
	''
	DECLARE mdfCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
    	SELECT fileName,fileLocation FROM @DataFiles
    
    OPEN mdfCur
    
    FETCH NEXT FROM mdfCur INTO @mdfName,@mdfLoc	
    
    WHILE @@FETCH_STATUS = 0 BEGIN
    
    SET @Restore2 = @Restore2 + ''	@with = ''''MOVE '''''''''' + @mdfName + '''''''''' TO ''''''''''+ @mdfLoc +'''''''''''''',
	''
    	FETCH NEXT FROM mdfCur INTO @mdfName,@mdfLoc	
    
    END
    
    CLOSE mdfCur
    DEALLOCATE mdfCur

	--@with = ''''MOVE '''''''''' + @MdfFileName + '''''''''' TO ''''''''''+ @MdfLocation +'''''''''''''',
	SET @Restore2 = @Restore2 + ''	@with = ''''MOVE '''''''''' + @LdfFileName + '''''''''' TO '''''''''' + @LdfLocation + '''''''''''''',
	@affinity = 0,
	@logging = 0
	''


	--DO NOT INCLUDE DIFF RESTORE IF THE LAST DIFF BACKUP 
	--IS OLDER THAN THE LAST FULL BACKUP
	IF (@DiffBackupDate>@FullBackupDate)
	BEGIN
		SET @SqlScript = @SqlScript + ''
		---------------
		--differential
		---------------
		''
		SET @SqlScript = @SqlScript + @Restore2
	END
	ELSE
	BEGIN
		SET @SqlScript = @SqlScript + ''
	---------------------------------------------------------
	--differential backup has not run since last full backup
	---------------------------------------------------------
		''
	END



	----------------------------
	--Set db to simple recovery
	----------------------------

	SET @SqlScript = @SqlScript + ''

	ALTER DATABASE '' + @DatabaseName + ''
	SET RECOVERY '' + @RecoveryMode + '';

	

	---------------------------------
	-- Shrink the truncated log file. 
	---------------------------------
	EXEC(''''USE '' + @DatabaseName + ''

	DBCC SHRINKFILE (['' +@LdfFileName + ''], 1) WITH NO_INFOMSGS;'''')	

	''

	--RETURN @SqlScript
	DROP TABLE #DbFiles
	DROP table #DirectoryTree
END
' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshGetCurrentJobId]    Script Date: 4/16/2015 9:53:31 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshGetCurrentJobId]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'
CREATE PROCEDURE [dbo].[RefreshGetCurrentJobId] (
	@CurrentJobId int OUTPUT,@GroupId INT=1
)
AS
BEGIN
	SET @CurrentJobId=ISNULL((SELECT (CASE WHEN j.JobEndTime IS NULL THEN JobId ELSE -1 END)
	FROM (
		SELECT TOP 1 Id AS JobId, JobEndTime
		FROM RefreshJob 
		WHERE GroupId=@GroupId
		ORDER BY JobStartTime DESC) j),-1)
	
	RETURN @CurrentJobId
END
' 
END
GO

/****** Object:  StoredProcedure [dbo].[RefreshRunRefresh]    Script Date: 4/16/2015 9:53:31 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshRunRefresh]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'-- =============================================
-- Author:		Aaron Gilmore
-- Create date: 11/3/2014
-- Description:	Runs Refresh Process
-- =============================================
CREATE PROCEDURE [dbo].[RefreshRunRefresh] (
	@BackupRestoreUsers bit=1,
	@ReturnMessages BIT=0,
	@GenerateScriptsOnly BIT=0,
	@ReplaceDatabase BIT=1,
	@Group INT=1,
	@RefreshSpecificDatabases BIT=0,
	@SpecificDatabaseList VARCHAR(MAX)='''',
	@Delimiter CHAR(1)='','',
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

	DECLARE @DatabaseName varchar(100),@DbRecoveryMode varchar(25),@NetworkBackupFilePath varchar(260)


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
					SELECT DISTINCT rep.DatabaseName, ISNULL(NULLIF(@BackupFileLocation,''''),rep.NetworkBackupFilePath),rep.RecoveryMode,rep.RestoreFromServer,rep.SourceDbName
					FROM admin.dbo.RefreshEnvironmentParameters rep
					INNER JOIN @SpecificDBs s ON s.dbName=rep.DatabaseName
		END
		ELSE
		BEGIN
			DECLARE envrCur CURSOR FAST_FORWARD READ_ONLY LOCAL FOR
					SELECT DatabaseName, ISNULL(NULLIF(@BackupFileLocation,''''),NetworkBackupFilePath),RecoveryMode,RestoreFromServer,SourceDbName
					FROM admin.dbo.RefreshEnvironmentParameters WHERE Active=1 AND GroupId=@Group
		END


		OPEN envrCur

		FETCH NEXT FROM envrCur INTO @DatabaseName, @NetworkBackupFilePath,@DbRecoveryMode,@RestoreFromServer,@SourceDb

		WHILE @@FETCH_STATUS = 0 BEGIN
	
			
				----------------------------------------------------------------------------------
				-- GENERATE PERMISSION SCRIPTS
				----------------------------------------------------------------------------------
				PRINT ''GENERATING PERMISSION SCRIPTS FOR '' + @DatabaseName

				IF(@GenerateScriptsOnly=0 AND @BackupRestoreUsers=1)
				BEGIN
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = ''Generate Permission Scripts'',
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
				PRINT ''GENERATING RESTORE SCRIPT FOR '' + @DatabaseName
				IF(@GenerateScriptsOnly=0)
				BEGIN
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = ''Generate Restore Script'',
											@LogId = @StepLogId OUTPUT
				END
				
				EXEC admin.dbo.RefreshGenerateRestoreScript	@ServerName = @RestoreFromServer /* varchar(250) */,
											@DatabaseName = @DatabaseName /* varchar(250) */,
											@SourceDbName=@SourceDb,
											@NetworkBackupFilePath = @NetworkBackupFilePath /* varchar(500) */,
											@RecoveryMode = @DbRecoveryMode,
											@WithReplace=@ReplaceDatabase,
											@SqlScript=@RestoreScript OUTPUT

				IF(@GenerateScriptsOnly=0)
				BEGIN
					EXEC admin.dbo.RefreshCloseLogStep @StepLogId

					INSERT INTO admin.dbo.RefreshRestoreScripts (CreateDate, JobId, DatabaseName, GeneratedScript)
					VALUES (GETDATE(),@CurrentJobId,@DatabaseName,@RestoreScript);


					--RUN RESTORE
					PRINT ''RUNNING RESTORE SCRIPT: '' + CONVERT(varchar(50),GETDATE()) + '' ...''
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = ''Execute DB Restore Script'',
											@LogId = @StepLogId OUTPUT
			
					--DECLARE @restoreSql nvarchar(MAX) = (CAST(@RestoreScript as nvarchar(max)))
					EXEC(@RestoreScript)
					--SELECT @RestoreScript

					EXEC admin.dbo.RefreshCloseLogStep @StepLogId
					PRINT ''RESTORE OF '' + @DatabaseName + '' IS COMPLETE. '' + CONVERT(varchar(50),GETDATE())
				END


				----------------------------------------------------------------------------------
				-- ADDITIONAL TASKS
				----------------------------------------------------------------------------------
				PRINT ''PROCESSING ADDITIONAL TASKS: '' + CONVERT(varchar(50),GETDATE()) + '' ...''
				DECLARE @AdditionalTasks VARCHAR(MAX)
				SET @AdditionalTasks=''''

				IF(@GenerateScriptsOnly=0)
				BEGIN
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = ''Additional Tasks'',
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
					PRINT ''ADDITIONAL TASKS EXECUTED: '' + CONVERT(varchar(50),GETDATE())
					EXEC admin.dbo.RefreshCloseLogStep @StepLogId
				END



				----------------------------------------------------------------------------------
				-- DROP USERS
				----------------------------------------------------------------------------------
				IF(@BackupRestoreUsers=1)
				BEGIN
					PRINT ''GENERATING DROP USER SCRIPT: '' + CONVERT(varchar(50),GETDATE()) + '' ...''

					IF(@GenerateScriptsOnly=0)
					BEGIN
						EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
												@DatabaseName = @DatabaseName,
												@StepName = ''Drop Users From Backup'',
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
						PRINT ''USERS DROPPED: '' + CONVERT(varchar(50),GETDATE())
					END
				END

				----------------------------------------------------------------------------------
				-- RESTORE USERS
				----------------------------------------------------------------------------------
				IF(@GenerateScriptsOnly=0 AND @BackupRestoreUsers=1)
				BEGIN
					PRINT ''RESTORING ENVIRONMENT USERS: '' + CONVERT(varchar(50),GETDATE()) + '' ...''
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = ''Restore Environment Users'',
											@LogId = @StepLogId OUTPUT
			

					--DECLARE @restoreUsersSql nvarchar(max)=(CAST(@PermissionScript as nvarchar(MAX)))
					--EXEC sys.sp_executesql @restoreUsersSql

					EXEC (@PermissionScript)
					--SELECT @PermissionScript

					PRINT ''USERS RESTORED: '' + CONVERT(varchar(50),GETDATE())
					EXEC admin.dbo.RefreshCloseLogStep @StepLogId
				END


				----------------------------------------------------------------------------------
				-- FIX ORPHANED USERS
				----------------------------------------------------------------------------------
				IF(@GenerateScriptsOnly=0)
				BEGIN
					PRINT ''FIXING ORPHANED USERS: '' + CONVERT(varchar(50),GETDATE()) + '' ...''
					EXEC admin.dbo.RefreshCreateLog	@RefreshJobId = @CurrentJobId,
											@DatabaseName = @DatabaseName,
											@StepName = ''Fix Orphaned Users'',
											@LogId = @StepLogId OUTPUT

					EXEC admin.dbo.RefreshFixOrphanedUsers @DatabaseName			
			
					PRINT ''ORPHANED USERS FIXED: '' + CONVERT(varchar(50),GETDATE())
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
			SET @StepLogId=''''
			SET @StepName=''''
			SET @PermissionScript=''''
			SET @DropUsersScript=''''
			SET @RestoreScript=''''
			SET @SourceDb=''''
			SET @AdditionalTasks=''''

			FETCH NEXT FROM envrCur INTO @DatabaseName, @NetworkBackupFilePath,@DbRecoveryMode,@RestoreFromServer,@SourceDb

		END

		CLOSE envrCur
		DEALLOCATE envrCur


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
			SELECT 	DatabaseName,
					CONVERT(xml,PermissionScript) AS PermissionScript,
					RestoreScript,
					CONVERT(xml,AdditionalTasks) AS AdditionalTasks,
					DropUserScript FROM #ScriptTbl
		END

	END
	ELSE 
	BEGIN
		PRINT ''*** Cannot create a new job to refresh '' + @@servername + ''.''
		PRINT ''There is either another job running, the @AllowConcurrentJobs parameter was not set to 1, or the previous job was not properly closed. ***''
		PRINT ''If there are no other refresh jobs running, execute the following script to close out the previous job.''
		PRINT ''--UPDATE admin.dbo.RefreshJob SET JobEndTime='''''' + CONVERT(VARCHAR(25),GETDATE(),121) + '''''', CompletedWithErrors=1 WHERE Id='' + CONVERT(VARCHAR(10),@CurrentJobId)
	END

	----------------------------------------------------------------------------------
	-- CLEANUP
	----------------------------------------------------------------------------------
	DROP TABLE #RefreshJobMessages
	DROP TABLE #ScriptTbl

	SET NOCOUNT OFF
END
' 
END
GO

/****** Object:  StoredProcedure [dbo].[sp_help_revlogin]    Script Date: 4/16/2015 9:53:31 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_help_revlogin]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'CREATE PROCEDURE [dbo].[sp_help_revlogin] @login_name sysname = NULL, @login_script varchar(max) OUTPUT AS
DECLARE @name sysname
DECLARE @type varchar (1)
DECLARE @hasaccess int
DECLARE @denylogin int
DECLARE @is_disabled int
DECLARE @PWD_varbinary  varbinary (256)
DECLARE @PWD_string  varchar (514)
DECLARE @SID_varbinary varbinary (85)
DECLARE @SID_string varchar (514)
DECLARE @tmpstr  varchar (1024)
DECLARE @is_policy_checked varchar (3)
DECLARE @is_expiration_checked varchar (3)
DECLARE @defaultdb SYSNAME
SET @login_script=''''
 
IF (@login_name IS NULL)
  DECLARE login_curs CURSOR FOR
SELECT p. sid, p .name, p.type , p. is_disabled, p.default_database_name, l.hasaccess , l. denylogin FROM
sys.server_principals p LEFT JOIN sys .syslogins l
      ON ( l .name = p.name ) WHERE p.type IN ( ''S'' , ''G'' , ''U'' ) AND p.name <> ''sa''
ELSE
  DECLARE login_curs CURSOR FOR
SELECT p. sid, p .name, p.type , p. is_disabled, p.default_database_name, l.hasaccess , l. denylogin FROM
sys.server_principals p LEFT JOIN sys .syslogins l
      ON ( l .name = p.name ) WHERE p.type IN ( ''S'' , ''G'' , ''U'' ) AND p.name = @login_name
OPEN login_curs
FETCH NEXT FROM login_curs INTO @SID_varbinary, @name, @type , @is_disabled, @defaultdb, @hasaccess, @denylogin
IF (@@fetch_status = -1)
BEGIN
  --PRINT ''No login(s) found.''
  CLOSE login_curs
  DEALLOCATE login_curs
  RETURN -1
END
SET @tmpstr = ''/* sp_help_revlogin script ''
--PRINT @tmpstr
SET @tmpstr = ''** Generated '' + CONVERT (varchar , GETDATE ()) + '' on '' + @@SERVERNAME + '' */''
--PRINT @tmpstr
--PRINT ''''
WHILE (@@fetch_status <> -1)
BEGIN
  IF ( @@fetch_status <> -2 )
  BEGIN
    --PRINT ''''
    SET @tmpstr = ''-- Login: '' + @name
	SET @login_script=@login_script+ ''
'' + CONVERT(VARCHAR(MAX),@tmpstr)
    --PRINT @tmpstr
    IF (@type IN ( ''G'', ''U''))
    BEGIN -- NT authenticated account/group
SET @tmpstr = ''CREATE LOGIN '' + QUOTENAME ( @name ) + '' FROM WINDOWS WITH DEFAULT_DATABASE = ['' + @defaultdb + '']''
    END
    ELSE BEGIN -- SQL Server authentication
        -- obtain password and sid
            SET @PWD_varbinary = CAST( LOGINPROPERTY( @name, ''PasswordHash'' ) AS varbinary (256 ) )
        EXEC sp_hexadecimal @PWD_varbinary, @PWD_string OUT
        EXEC sp_hexadecimal @SID_varbinary,@SID_string OUT
 
        -- obtain password policy state
        SELECT @is_policy_checked = CASE is_policy_checked WHEN 1 THEN ''ON'' WHEN 0 THEN ''OFF'' ELSE NULL END FROM sys. sql_logins WHERE name = @name
        SELECT @is_expiration_checked = CASE is_expiration_checked WHEN 1 THEN ''ON'' WHEN 0 THEN ''OFF'' ELSE NULL END FROM sys.sql_logins WHERE name = @name
 
            SET @tmpstr = ''CREATE LOGIN '' + QUOTENAME ( @name ) + '' WITH PASSWORD = '' + @PWD_string + '' HASHED, SID = '' + @SID_string + '', DEFAULT_DATABASE = ['' + @defaultdb + '']''
IF ( @is_policy_checked IS NOT NULL )
        BEGIN
          SET @tmpstr = @tmpstr + '', CHECK_POLICY = '' + @is_policy_checked
        END
        IF ( @is_expiration_checked IS NOT NULL )
        BEGIN
          SET @tmpstr = @tmpstr + '', CHECK_EXPIRATION = '' + @is_expiration_checked
        END
    END
    IF (@denylogin = 1)
    BEGIN -- login is denied access
      SET @tmpstr = @tmpstr + ''; DENY CONNECT SQL TO '' + QUOTENAME( @name )
    END
    ELSE IF (@hasaccess = 0)
    BEGIN -- login exists but does not have access
      SET @tmpstr = @tmpstr + ''; REVOKE CONNECT SQL TO '' + QUOTENAME( @name )
    END

    IF (@is_disabled = 1)
    BEGIN -- login is disabled
      SET @tmpstr = @tmpstr + ''; ALTER LOGIN '' + QUOTENAME( @name ) + '' DISABLE''
    END
    --PRINT @tmpstr
	SET @login_script=@login_script+ ''
'' + CONVERT(VARCHAR(MAX),@tmpstr)
  END
FETCH NEXT FROM login_curs INTO @SID_varbinary , @name, @type, @is_disabled, @defaultdb, @hasaccess, @denylogin
   END
CLOSE login_curs
DEALLOCATE login_curs
RETURN 0
' 
END
GO

/****** Object:  StoredProcedure [dbo].[sp_hexadecimal]    Script Date: 4/16/2015 9:53:31 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_hexadecimal]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'CREATE PROCEDURE [dbo].[sp_hexadecimal]
    @binvalue varbinary(256),
    @hexvalue varchar(256) OUTPUT
AS
DECLARE @charvalue varchar(256)
DECLARE @i int
DECLARE @length int
DECLARE @hexstring char(16)
SELECT @charvalue = ''0x''
SELECT @i = 1
SELECT @length = DATALENGTH (@binvalue)
SELECT @hexstring = ''0123456789ABCDEF''
WHILE (@i <= @length)
BEGIN
  DECLARE @tempint int
  DECLARE @firstint int
  DECLARE @secondint int
  SELECT @tempint = CONVERT(int, SUBSTRING(@binvalue,@i,1))
  SELECT @firstint = FLOOR(@tempint/16)
  SELECT @secondint = @tempint - (@firstint*16)
  SELECT @charvalue = @charvalue +
    SUBSTRING(@hexstring, @firstint+1, 1) +
    SUBSTRING(@hexstring, @secondint+1, 1)
  SELECT @i = @i + 1
END
SELECT @hexvalue = @charvalue
' 
END
GO

