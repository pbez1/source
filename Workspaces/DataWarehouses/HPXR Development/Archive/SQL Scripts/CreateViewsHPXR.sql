/*
Create alternate view databases to the physical HPXR database.
Wave 1  >>  HPXR_WAVE1 
Wave 2  >>  HPXR_WAVE2 
SBA		>>	HPXR_SBA

Modifications:
04/30/2008	Pilsworth	Added SBA exclusion in WAVE 2 views
05/29/2008  Pilsworth	Added LOB test for WAVE 1 views
09/05/2008	Pilsworth	Added programming to populate HPXR_SBA
01/08/2009	Pilsworth	Added SBA external check claims exclusion
01/22/2009	Pilsworth	Commenting out HPXR_WAVE2
01/22/2009	Pilsworth	Adding code for HPXR_STAGE_WAVE1 and HPXR_STAGE_SBA
						** Note that need to uncomment/comment as needed because
						** these db's only are for production currently
04/17/2009	Pilsworth	Added code to refresh views for 2005 (exec sp_refreshview <view name>)
07/28/2009	Pilsworth	Changed SBA External Check MEMBER_DIM Exclusion Subquery per Request from Sunil
09/30/2009	Pilsworth	Added BILLENT_KEY MEMBER_DIM Exclusion to all view db's per Request from Sunil
10/30/2009	Pilsworth	Removed Client ID 'HS' from SBA views and included in Wave II views; made views logic inclusive 
12/02/2009	Pilsworth	Added '''' to CLIENT_ID to accomodate for AFA groups
12/03/2009	Pilsworth	Further addition '''' to CLIENT_ID to accomodate for AFA groups; Added HPXR_STAGE_WAVE2 Logic
05/27/2010	Pilsworth	Added Washington Client ID -- CICI_ID "WI"
02/16/2011	Bond		Commented out _SBA and _WAVE2 view create code, these are no longer used

*/

--==================================================================================


USE HPXR_WAVE1

-- Declare Program Variables
DECLARE @name varchar(500)
DECLARE @where varchar(500)
DECLARE @ViewName varchar(500)
DECLARE @owner varchar(100)
SET @owner = 'dbo.'

-- Cursor to drop all views
-- ========================

DECLARE views CURSOR
FOR 
	select o.[name]
	from dbo.sysobjects o 
	where o.xtype in ('V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN views

FETCH NEXT FROM views INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	 BEGIN
		EXECUTE ('DROP VIEW ' + @name + '')
	 END
	PRINT 'Dropped View ' + @name
	FETCH NEXT FROM views INTO @name
END

CLOSE views
DEALLOCATE views


-- Cursor to create views
-- ========================

DECLARE tables CURSOR
FOR 
	select o.[name]
	from HPXR.dbo.sysobjects o 
	where o.xtype in ('U','V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		select @where = 'WHERE GRP_SUBGRP_KEY IN 
							 (
							  SELECT GRP_SUBGRP_KEY FROM HPXR.dbo.GROUP_SUBGRP_DIM 
							  WHERE CLIENT_ID IN (''EI'',''PS'',''BI'',''WI'','''')
							 )' 
		FROM HPXR.dbo.syscolumns c inner join 
			 HPXR.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  c.[name] = 'GRP_SUBGRP_KEY'

		if @where is null 
		 begin 
			select @where = 'WHERE BILLENT_KEY IN 
								 (
								  SELECT BILLENT_KEY FROM HPXR.dbo.BILLENT_DIM 
								  WHERE CLIENT_ID IN (''EI'',''PS'',''BI'',''WI'','''')
								 )
							 ' 
			FROM HPXR.dbo.syscolumns c inner join 
				 HPXR.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  c.[name] = 'BILLENT_KEY' and 
				  @name <> 'MEMBER_DIM'		-- Added exclusion due to qry issues
		 end

		if @where is null 
		 begin 
			select @where = 'WHERE LOB_KEY IN 
								 (
								  SELECT LOB_KEY FROM HPXR.dbo.LINEOFBUS_DIM 
								  WHERE LOB_ID like ''P%''
								 )
							 ' 
			FROM HPXR.dbo.syscolumns c inner join 
				 HPXR.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  c.[name] = 'LOB_KEY'
		 end

		if @where is null begin set @where = '' end   
		          
		--EXECUTE ('IF OBJECT_ID(dbo.' + @name + ') IS NOT NULL DROP VIEW dbo.' + @name + '')

		EXECUTE 
		--select 
		('CREATE VIEW dbo.' + @name + ' AS 
		select * from HPXR.dbo.' + @name + ' 
		 ' +
		@where 
		)

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + @name
		EXEC sp_refreshview @ViewName

	END

	print @name
	print @where
	set @where = null
	FETCH NEXT FROM tables INTO @name

END

CLOSE tables
DEALLOCATE tables

--==================================================================================
/*

USE HPXR_WAVE2

-- Cursor to drop all views
-- ========================

DECLARE views CURSOR
FOR 
	select o.[name]
	from dbo.sysobjects o 
	where o.xtype in ('V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN views

FETCH NEXT FROM views INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	 BEGIN
		EXECUTE ('DROP VIEW ' + @name + '')
	 END
	PRINT 'Dropped View ' + @name
	FETCH NEXT FROM views INTO @name
END

CLOSE views
DEALLOCATE views


-- Cursor to create views
-- ========================

DECLARE tables CURSOR
FOR 
	select o.[name]
	from HPXR.dbo.sysobjects o 
	where o.xtype in ('U','V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		select @where = 'WHERE GRP_SUBGRP_KEY IN 
							 (
							  SELECT GRP_SUBGRP_KEY FROM HPXR.dbo.GROUP_SUBGRP_DIM 
							  WHERE CLIENT_ID IN (''HL'',''HS'','''') 
							 )' 
		FROM HPXR.dbo.syscolumns c inner join 
			 HPXR.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  c.[name] = 'GRP_SUBGRP_KEY'

		if @where is null 
		begin 
		select @where = 'WHERE BILLENT_KEY IN 
							 (
							  SELECT BILLENT_KEY FROM HPXR.dbo.BILLENT_DIM 
							  WHERE CLIENT_ID IN (''HL'',''HS'','''')
							 )
						 ' 
		FROM HPXR.dbo.syscolumns c inner join 
			 HPXR.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name 
			  and c.[name] = 'BILLENT_KEY'
			  and @name <> 'MEMBER_DIM'		-- Added exclusion due to qry issues

		end

		if @where is null begin set @where = '' end   
		          
		--EXECUTE ('IF OBJECT_ID(dbo.' + @name + ') IS NOT NULL DROP VIEW dbo.' + @name + '')

		EXECUTE 
		--select 
		('CREATE VIEW dbo.' + @name + ' AS 
		 select * from HPXR.dbo.' + @name + ' 
		 ' +
		@where 
		)

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + @name
		EXEC sp_refreshview @ViewName

	END

	print @name
	print @where
	set @where = null
	FETCH NEXT FROM tables INTO @name

END

CLOSE tables
DEALLOCATE tables


--==================================================================================

USE HPXR_SBA

-- Testing: Declare Program Variables
--DECLARE @name varchar(500)
--DECLARE @where varchar(500)
--DECLARE @ViewName varchar(500)
--DECLARE @owner varchar(100)
--SET @owner = 'dbo.'

-- Cursor to drop all views
-- ========================

DECLARE views CURSOR
FOR 
	select o.[name]
	from dbo.sysobjects o 
	where o.xtype in ('V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN views

FETCH NEXT FROM views INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	 BEGIN
		EXECUTE ('DROP VIEW ' + @name + '')
	 END
	PRINT 'Dropped View ' + @name
	FETCH NEXT FROM views INTO @name
END

CLOSE views
DEALLOCATE views


-- Cursor to create views
-- ========================

DECLARE tables CURSOR
FOR 
	select o.[name]
	from HPXR.dbo.sysobjects o 
	where o.xtype in ('U','V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		select @where = 'WHERE GRP_SUBGRP_KEY IN 
							 (
							  SELECT GRP_SUBGRP_KEY FROM HPXR.dbo.GROUP_SUBGRP_DIM 
							  WHERE CLIENT_ID IN (''SB'','''')
							 )' 
		FROM HPXR.dbo.syscolumns c inner join 
			 HPXR.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  c.[name] = 'GRP_SUBGRP_KEY'

		if @where is null 
		begin 
		select @where = 'WHERE BILLENT_KEY IN 
							 (
							  SELECT BILLENT_KEY FROM HPXR.dbo.BILLENT_DIM 
							  WHERE CLIENT_ID IN (''SB'','''')
							 )' 
		FROM HPXR.dbo.syscolumns c inner join 
			 HPXR.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  c.[name] = 'BILLENT_KEY' and 
			  @name <> 'MEMBER_DIM'		-- Added exclusion due to qry issues

		end

		IF @where is null 
			BEGIN
				select @where = 'WHERE CLAIM_ID NOT IN 
									 (
										SELECT Distinct RTRIM(CLCL_ID) AS CLAIM_ID 
										FROM FACETS.dbo.CMC_CLCK_CLM_CHECK 
										WHERE CLCK_PYMT_OVRD_IND = ''X'' 
										AND substring(LOBD_ID,1,1) = ''S'' 
										AND  CLCK_NET_AMT > 0
									 )' 


-- Old Code 7/28/2009
--select @where = 'WHERE CLAIM_ID NOT IN 
--					 (
--						Select Distinct CLAIM_ID
--						From HPXR.dbo.CLAIM_OVERRIDE
--						Where OVERRIDE_TYPE = ''CLOR'' AND OVERRIDE_CD = ''BO'' AND EXCD_ID = ''6BZ'' AND SubString(CLAIM_ID,11,2) = ''00''
--					 )' 

-- Added per Sunil's Request 7/28/2009
--NOT IN 
--	(
--		SELECT Distinct RTRIM(CLCL_ID) AS CLAIM_ID  
--		FROM FACETS.dbo.CMC_CLCK_CLM_CHECK 
--		-- External check Indicator
--		WHERE CLCK_PYMT_OVRD_IND = 'X' 
--		-- External check only for SBA business
--		AND substring(LOBD_ID,1,1) = 'S' 
--		-- should not exclude any Claims with Overpayment refunds
--		AND  CLCK_NET_AMT > 0
--	)



				FROM HPXR.dbo.syscolumns c inner join 
					 HPXR.dbo.sysobjects s on c.id = s.id
				where s.[name] = @name and
					  c.[name] = 'CLAIM_ID'
			END
		ELSE
			BEGIN
				select @where = @where + ' AND CLAIM_ID NOT IN 
									 (
										SELECT Distinct RTRIM(CLCL_ID) AS CLAIM_ID 
										FROM FACETS.dbo.CMC_CLCK_CLM_CHECK 
										WHERE CLCK_PYMT_OVRD_IND = ''X'' 
										AND substring(LOBD_ID,1,1) = ''S'' 
										AND  CLCK_NET_AMT > 0
									 )' 
				FROM HPXR.dbo.syscolumns c inner join 
					 HPXR.dbo.sysobjects s on c.id = s.id
				where s.[name] = @name and
					  c.[name] = 'CLAIM_ID'
			END   

		if @where is null begin set @where = '' end   
		          
		--EXECUTE ('IF OBJECT_ID(dbo.' + @name + ') IS NOT NULL DROP VIEW dbo.' + @name + '')

		EXECUTE 
		--Select 
		('CREATE VIEW dbo.' + @name + ' AS 
		 select * from HPXR.dbo.' + @name + ' 
		 ' +
		@where 
		)

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + @name
		EXEC sp_refreshview @ViewName

	END

	print @name
	print @where
	set @where = null
	FETCH NEXT FROM tables INTO @name

END

CLOSE tables
DEALLOCATE tables

-- Testing: Select Top 50 * From HPXR_SBA.dbo.CLAIM_FACT

*/
--==================================================================================


USE HPXR_STAGE_WAVE1

-- Testing: Declare Program Variables
--DECLARE @name varchar(100)
--DECLARE @where varchar(500)

-- Cursor to drop all views
-- ========================

DECLARE views CURSOR
FOR 
	select o.[name]
	from dbo.sysobjects o 
	where o.xtype in ('V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN views

FETCH NEXT FROM views INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	 BEGIN
		EXECUTE ('DROP VIEW ' + @name + '')
	 END
	PRINT 'Dropped View ' + @name
	FETCH NEXT FROM views INTO @name
END

CLOSE views
DEALLOCATE views


-- Cursor to create views
-- ========================

DECLARE tables CURSOR
FOR 
	select o.[name]
	from HPXR_STAGE.dbo.sysobjects o 
	where o.xtype in ('U','V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		select @where = 'WHERE GRP_SUBGRP_KEY IN 
							 (
							  SELECT GRP_SUBGRP_KEY FROM HPXR_STAGE.dbo.GROUP_SUBGRP_DIM 
							  WHERE CLIENT_ID IN (''EI'',''PS'',''BI'',''WI'','''')											
							 )' 
		FROM HPXR_STAGE.dbo.syscolumns c inner join 
			 HPXR_STAGE.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  c.[name] = 'GRP_SUBGRP_KEY'

		if @where is null 
		 begin 
			select @where = 'WHERE BILLENT_KEY IN 
								 (
								  SELECT BILLENT_KEY FROM HPXR_STAGE.dbo.BILLENT_DIM 
								  WHERE CLIENT_ID IN (''EI'',''PS'',''BI'',''WI'','''')
								 )
							 ' 
			FROM HPXR_STAGE.dbo.syscolumns c inner join 
				 HPXR_STAGE.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  c.[name] = 'BILLENT_KEY' and 
				  @name <> 'MEMBER_DIM'		-- Added exclusion due to qry issues
		 end

		if @where is null 
		 begin 
			select @where = 'WHERE LOB_KEY IN 
								 (
								  SELECT LOB_KEY FROM HPXR_STAGE.dbo.LINEOFBUS_DIM 
								  WHERE LOB_ID like ''P%''
								 )
							 ' 
			FROM HPXR_STAGE.dbo.syscolumns c inner join 
				 HPXR_STAGE.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  c.[name] = 'LOB_KEY'
		 end

		if @where is null begin set @where = '' end   
		          
		--EXECUTE ('IF OBJECT_ID(dbo.' + @name + ') IS NOT NULL DROP VIEW dbo.' + @name + '')

		EXECUTE 
		--select 
		('CREATE VIEW dbo.' + @name + ' AS 
		select * from HPXR_STAGE.dbo.' + @name + ' 
		 ' +
		@where 
		)

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + @name
		EXEC sp_refreshview @ViewName

	END

	print @name
	print @where
	set @where = null
	FETCH NEXT FROM tables INTO @name

END

CLOSE tables
DEALLOCATE tables


--==================================================================================

/*
USE HPXR_STAGE_SBA

-- Testing: Declare Program Variables
--DECLARE @name varchar(100)
--DECLARE @where varchar(500)

-- Cursor to drop all views
-- ========================

DECLARE views CURSOR
FOR 
	select o.[name]
	from dbo.sysobjects o 
	where o.xtype in ('V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN views

FETCH NEXT FROM views INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	 BEGIN
		EXECUTE ('DROP VIEW ' + @name + '')
	 END
	PRINT 'Dropped View ' + @name
	FETCH NEXT FROM views INTO @name
END

CLOSE views
DEALLOCATE views


-- Cursor to create views
-- ========================

DECLARE tables CURSOR
FOR 
	select o.[name]
	from HPXR_STAGE.dbo.sysobjects o 
	where o.xtype in ('U','V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		select @where = 'WHERE GRP_SUBGRP_KEY IN 
							 (
							  SELECT GRP_SUBGRP_KEY FROM HPXR_STAGE.dbo.GROUP_SUBGRP_DIM 
							  WHERE CLIENT_ID IN (''SB'','''')
							 )' 
		FROM HPXR_STAGE.dbo.syscolumns c inner join 
			 HPXR_STAGE.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  c.[name] = 'GRP_SUBGRP_KEY'

		if @where is null 
		begin 
		select @where = 'WHERE BILLENT_KEY IN 
							 (
							  SELECT BILLENT_KEY FROM HPXR_STAGE.dbo.BILLENT_DIM 
							  WHERE CLIENT_ID IN (''SB'','''')
							 )' 
		FROM HPXR_STAGE.dbo.syscolumns c inner join 
			 HPXR_STAGE.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  c.[name] = 'BILLENT_KEY' and 
			  @name <> 'MEMBER_DIM'		-- Added exclusion due to qry issues

		end

		IF @where is null 
			BEGIN
				select @where = 'WHERE CLAIM_ID NOT IN 
									 (
										SELECT Distinct RTRIM(CLCL_ID) AS CLAIM_ID 
										FROM FACETS.dbo.CMC_CLCK_CLM_CHECK 
										WHERE CLCK_PYMT_OVRD_IND = ''X'' 
										AND substring(LOBD_ID,1,1) = ''S'' 
										AND  CLCK_NET_AMT > 0
									 )' 
				FROM HPXR_STAGE.dbo.syscolumns c inner join 
					 HPXR_STAGE.dbo.sysobjects s on c.id = s.id
				where s.[name] = @name and
					  c.[name] = 'CLAIM_ID'
			END
		ELSE
			BEGIN
				select @where = @where + ' AND CLAIM_ID NOT IN 
									 (
										SELECT Distinct RTRIM(CLCL_ID) AS CLAIM_ID 
										FROM FACETS.dbo.CMC_CLCK_CLM_CHECK 
										WHERE CLCK_PYMT_OVRD_IND = ''X'' 
										AND substring(LOBD_ID,1,1) = ''S'' 
										AND  CLCK_NET_AMT > 0
									 )' 
				FROM HPXR_STAGE.dbo.syscolumns c inner join 
					 HPXR_STAGE.dbo.sysobjects s on c.id = s.id
				where s.[name] = @name and
					  c.[name] = 'CLAIM_ID'
			END   

		if @where is null begin set @where = '' end   
		          
		--EXECUTE ('IF OBJECT_ID(dbo.' + @name + ') IS NOT NULL DROP VIEW dbo.' + @name + '')

		EXECUTE 
		--Select 
		('CREATE VIEW dbo.' + @name + ' AS 
		 select * from HPXR_STAGE.dbo.' + @name + ' 
		 ' +
		@where 
		)

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + @name
		EXEC sp_refreshview @ViewName

	END

	print @name
	print @where
	set @where = null
	FETCH NEXT FROM tables INTO @name

END

CLOSE tables
DEALLOCATE tables

-- Testing: Select Top 50 * From HPXR_STAGE_SBA.dbo.CLAIM_FACT


--==================================================================================

USE HPXR_STAGE_WAVE2

-- Declare Program Variables
--DECLARE @name varchar(500)
--DECLARE @where varchar(500)
--DECLARE @ViewName varchar(500)
--DECLARE @owner varchar(100)
--SET @owner = 'dbo.'

-- Cursor to drop all views
-- ========================

DECLARE views CURSOR
FOR 
	select o.[name]
	from dbo.sysobjects o 
	where o.xtype in ('V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN views

FETCH NEXT FROM views INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	 BEGIN
		EXECUTE ('DROP VIEW ' + @name + '')
	 END
	PRINT 'Dropped View ' + @name
	FETCH NEXT FROM views INTO @name
END

CLOSE views
DEALLOCATE views


-- Cursor to create views
-- ========================

DECLARE tables CURSOR
FOR 
	select o.[name]
	from HPXR.dbo.sysobjects o 
	where o.xtype in ('U','V') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		select @where = 'WHERE GRP_SUBGRP_KEY IN 
							 (
							  SELECT GRP_SUBGRP_KEY FROM HPXR.dbo.GROUP_SUBGRP_DIM 
							  WHERE CLIENT_ID IN (''HL'',''HS'','''') 
							 )' 
		FROM HPXR.dbo.syscolumns c inner join 
			 HPXR.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  c.[name] = 'GRP_SUBGRP_KEY'

		if @where is null 
		begin 
		select @where = 'WHERE BILLENT_KEY IN 
							 (
							  SELECT BILLENT_KEY FROM HPXR.dbo.BILLENT_DIM 
							  WHERE CLIENT_ID IN (''HL'',''HS'','''')
							 )
						 ' 
		FROM HPXR.dbo.syscolumns c inner join 
			 HPXR.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name 
			  and c.[name] = 'BILLENT_KEY'
			  and @name <> 'MEMBER_DIM'		-- Added exclusion due to qry issues

		end

		if @where is null begin set @where = '' end   
		          
		--EXECUTE ('IF OBJECT_ID(dbo.' + @name + ') IS NOT NULL DROP VIEW dbo.' + @name + '')

		EXECUTE 
		--select 
		('CREATE VIEW dbo.' + @name + ' AS 
		 select * from HPXR.dbo.' + @name + ' 
		 ' +
		@where 
		)

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + @name
		EXEC sp_refreshview @ViewName

	END

	print @name
	print @where
	set @where = null
	FETCH NEXT FROM tables INTO @name

END

CLOSE tables
DEALLOCATE tables
*/

-- ====================================================================================
-- ====================================================================================


-- Run DTS Packages to copy over relevent objects and users/roles/permissions from HPXR

--EXEC master.dbo.xp_cmdshell 'DTSRun /N "dtsTemporaryMoveObjects_HPXR_WAVE1" /S "ASPENQA" /E'
--EXEC master.dbo.xp_cmdshell 'DTSRun /N "dtsTemporaryMoveObjects_HPXR_WAVE2" /S "ASPENQA" /E'

