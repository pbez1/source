USE HPXR;

-- Loop to assign view permissions to role vw_user
DECLARE @on varchar(300) 
DECLARE @count int
DECLARE @username varchar(300)
SET @username = 'vw_user'
SET @count = 0
PRINT 'Granting access to user ' + @username + ' on the following objects:'
DECLARE c CURSOR FOR 
SELECT TABLE_SCHEMA + '.' + TABLE_NAME AS ViewName 
FROM INFORMATION_SCHEMA.VIEWS 
WHERE TABLE_NAME NOT IN ('vwHRA_DATA_EXTRACT')
ORDER BY ViewName
OPEN c 
FETCH NEXT FROM c INTO @on 
WHILE @@FETCH_STATUS = 0 
BEGIN 
 SET @count = @count + 1
 EXEC('GRANT REFERENCES,VIEW DEFINITION,SELECT ON ' + @on + ' TO [' + @username + ']') 
 PRINT @on
 FETCH NEXT FROM c INTO @on 
END 
CLOSE c 
DEALLOCATE c
PRINT 'Granted access to ' + cast(@count as varchar(4)) + ' object(s).';

-- Loop to assign view permissions to role vw_cms_user
--DECLARE @on varchar(300) 
--DECLARE @count int
--DECLARE @username varchar(300)
SET @username = 'vw_cms_user'
SET @count = 0
PRINT 'Granting access to user ' + @username + ' on the following objects:'
DECLARE c CURSOR FOR 
SELECT TABLE_SCHEMA + '.' + TABLE_NAME AS ViewName 
FROM INFORMATION_SCHEMA.VIEWS 
WHERE TABLE_NAME NOT IN ('vwHRA_DATA_EXTRACT') AND TABLE_SCHEMA = 'stage'
ORDER BY ViewName
OPEN c 
FETCH NEXT FROM c INTO @on 
WHILE @@FETCH_STATUS = 0 
BEGIN 
 SET @count = @count + 1
 EXEC('GRANT REFERENCES,VIEW DEFINITION,SELECT ON ' + @on + ' TO [' + @username + ']') 
 PRINT @on
 FETCH NEXT FROM c INTO @on 
END 
CLOSE c 
DEALLOCATE c
PRINT 'Granted access to ' + cast(@count as varchar(4)) + ' object(s).';
