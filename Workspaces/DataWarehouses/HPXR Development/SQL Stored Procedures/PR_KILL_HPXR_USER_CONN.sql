
/* Testing:  
EXEC PR_KILL_HPXR_USER_CONN
*/

USE [HPXR]
GO

if object_id('[dbo].[PR_KILL_HPXR_USER_CONN]') is not null
begin
	DROP PROCEDURE [dbo].[PR_KILL_HPXR_USER_CONN]
end
GO

CREATE PROCEDURE PR_KILL_HPXR_USER_CONN		

--@DBName varchar(50), @withmsg bit=1

AS

SET NOCOUNT ON

DECLARE @kill varchar(8000) = '';  
DECLARE @DBName varchar(50);

SET @DBName = 'HPXR';

IF db_id(@DBName) < 4 
BEGIN
	PRINT 'Connections to system databases cannot be killed'
	RETURN
END

/* Testing
DECLARE @DBName varchar(50);
SET @DBName = 'HPXR'
Select * 
From sys.dm_exec_sessions
Where 
	database_id  = db_id('HPXR')
	AND nt_user_name Like 'e%'
	AND nt_user_name Not Like 'etl%'
	AND nt_user_name Not Like 'ecs%'
	--AND nt_username Not In ('e0698','e1004')
	--program_name Like '%SAS%'
*/

SELECT @kill = @kill + 'kill ' + CONVERT(varchar(5), session_id) + ';'  
FROM sys.dm_exec_sessions
WHERE database_id  = db_id('HPXR')
	AND nt_user_name Like 'e%'
	AND nt_user_name Not Like 'etl%'
	AND nt_user_name Not Like 'ecs%';

PRINT @kill;

EXEC(@kill);


GO

-- Setting Permissions to Kill User Conns
USE master
GO
GRANT ALTER ANY CONNECTION TO [infoadmin];
GO
GRANT ALTER ANY CONNECTION TO [PACIFICSOURCE\informatica_service];
GO
--GRANT ALTER ANY CONNECTION TO [PACIFICSOURCE\etlqa];
--GO
--GRANT ALTER ANY CONNECTION TO [PACIFICSOURCE\etldv];
--GO
GRANT ALTER ANY CONNECTION TO [PACIFICSOURCE\etlprod];
GO
