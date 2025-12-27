-- Create VIEWS to physical database FACETS in a views-only database.
-- The views have the same name as the physical table they reflect. This is to prototype
-- masking Wave 2 data (CICI_ID starting or not starting with 'H') from view.

-- Base database >> FACETS 
-- Wave 1  >>  FACETS_WAVE1
-- Wave 2  >>  FACETS_WAVE2 
-- SBA  >>  FACETS_SBA 


-- Modifications:
-- 04/30/2008	Pilsworth	Added SBA exclusion in WAVE 2 views
-- 05/29/2008	Pilsworth	Added LOB test for WAVE 1 views
-- 08/22/2008	Pilsworth	Added SBA view DB
-- 10/27/2008	Pilsworth	Excluded CMC_BLDI_DISCRETN
-- 10/28/2008	Pilsworth	Added logic to remove views prior to recreating them
--							(note that I did this instead of conditionally dropping
--							 in case there were objects eliminated from Facets)
-- 01/08/2009	Pilsworth	Added SBA external check claims exclusion
-- 04/17/2009	Pilsworth	Added code to refresh views for 2005 (exec sp_refreshview <view name>)
-- 07/28/2009	Pilsworth	Changed SBA External Check Exclusion Subquery per Request from Sunil
-- 09/30/2009	Pilsworth	Added exclusions for CMC_CSCI_CONTACT regarding GRGR_CK
-- 10/30/2009	Pilsworth	Removed Client ID 'HS' from SBA views and included in Wave II views, Made views logic inclusive
-- 12/02/2009	Pilsworth	Excluded CDS_BEIN_BL_INDIC From getting any CICI_ID Restrictions; Added '''' to CICI_ID for AFA groups
-- 12/03/2009	Pilsworth	Further addition '''' to CICI_ID to accomodate for AFA groups
-- 05/27/2010	Pilsworth	Added Washington CICI_ID "WI"
-- 06/23/2010	Pilsworth	Added BGBG_CK exclusion for table CMC_PDBL_PROD_BILL
-- 02/16/2011	Bond		Commented out _SBA and _WAVE2 code, these are no longer used
-- ========================================

-- FACETS_WAVE1 is the Production view showing non wave 2 data
USE FACETS_WAVE1

-- Declare Program Variables
DECLARE @name varchar(500)
DECLARE @where varchar(500)
DECLARE @ViewName varchar(500)
DECLARE @uid integer
DECLARE @owner varchar(40)

-- Cursor to drop all views
-- ========================

DECLARE views CURSOR
FOR 
	select Rtrim(Ltrim(u.name)) + '.' + Rtrim(Ltrim(o.[name])) AS ObjectName
	from dbo.sysobjects o Inner Join dbo.sysusers u On o.uid = u.uid
	where o.xtype in ('V')
	and o.[name] not in ('syssegments','sysconstraints')
	order by Rtrim(Ltrim(u.name)) + '.' + Rtrim(Ltrim(o.[name]))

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

--Drop View dbo.CER_PZUU_PROUSER_U


-- Cursor to create views
-- ========================

-- Set variables:
--DECLARE @name varchar(100)
--DECLARE @where varchar(255)
--DECLARE @uid integer
--DECLARE @owner varchar(40)

DECLARE tables CURSOR
FOR 
	select o.[name],o.[uid]
	from FACETS.dbo.sysobjects o 
	where o.xtype = 'U'				--('U','V') 
	  and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name, @uid
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		set @owner = case when @uid = '28' then 'audit.' else 'dbo.' end

		select @where = 'WHERE CICI_ID IN (''EI'',''PS'',''BI'',''WI'','''') ' 
		FROM FACETS.dbo.syscolumns c inner join 
			 FACETS.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  s.[uid]  = @uid and 
			  c.[name] = 'CICI_ID' 
			  --@name <> 'CDS_BEIN_BL_INDIC' 			-- Added 12/02/2008 // JEP


		if @where is null 
		 begin 
			select @where = 'WHERE GRGR_CK IN 
								 (
								  SELECT GRGR_CK FROM FACETS.dbo.CMC_GRGR_GROUP
								  WHERE CICI_ID IN (''EI'',''PS'',''BI'',''WI'','''')
								 )' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'GRGR_CK' and
				  --@name <> 'CDS_BEIN_BL_INDIC' and			-- Added 12/02/2008 // JEP
				  @name <> 'CMC_BLDI_DISCRETN' and			-- Added 10/27/2008 // JEP
				  @name <> 'CMC_CSCI_CONTACT'				-- Added 09/30/2009 // JEP
		 end

		if @where is null 
		 begin 
			select @where = 'WHERE BGBG_CK IN 
								 (
								  SELECT BGBG_CK FROM FACETS.dbo.CMC_BGBG_BIL_GROUP 
								  WHERE CICI_ID IN (''EI'',''PS'',''BI'',''WI'','''')
								 )
							 ' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'BGBG_CK' and
				  --@name <> 'CDS_BEIN_BL_INDIC' 			-- Added 12/02/2008 // JEP
				  @name <> 'CMC_PDBL_PROD_BILL' 			-- Added 6/23/2010 // JEP
		 end

		if @where is null 
		 begin 
			select @where = 'WHERE CKPY_REF_ID IN 
								 (
								  SELECT Distinct CKPY_REF_ID FROM FACETS.dbo.CMC_CKPY_PAYEE_SUM 
								  WHERE LOBD_ID like ''P%''
								 )
							 ' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] <> 'CMC_ACRH_RED_HIST' and
				  s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'CKPY_REF_ID'
		 end

		if @where is null 
		 begin 
			select @where = 'WHERE LOBD_ID like ''P%''' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] = 'CMC_ACPR_PYMT_RED' and
				  s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'LOBD_ID'
		 end

		if @where is null 
		 begin 
			set @where = '' 
		 end   
		          
		--execute ('DROP VIEW ' + @owner + @name + '')

		-- Testing:
--		Select 
--		('CREATE VIEW ' + @owner + @name + ' AS 
--		select * from FACETS.' + @owner + @name + '
--		' + 
--		@where 
--		)

		EXECUTE 
		--select 
		('CREATE VIEW ' + @owner + @name + ' AS 
		select * from FACETS.' + @owner + @name + '
		' + 
		@where 
		)
		EXECUTE ('GRANT SELECT ON ' + @owner + @name + ' to public')

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + @name
		EXEC sp_refreshview @ViewName

	END

	print @owner + @name
	print @where
			set @where = null
		FETCH NEXT FROM tables INTO @name, @uid
END

CLOSE tables
DEALLOCATE tables


--==============================================================================
/*
-- FACETS_WAVE2 is the Hold from Production view, showing no Production data

USE FACETS_WAVE2

-- Declare Program Variables
--DECLARE @name varchar(500)
--DECLARE @where varchar(500)
--DECLARE @ViewName varchar(500)
--DECLARE @uid integer
--DECLARE @owner varchar(40)

-- Cursor to drop all views
-- ========================

DECLARE views CURSOR
FOR 
	select Rtrim(Ltrim(u.name)) + '.' + Rtrim(Ltrim(o.[name])) AS ObjectName
	from dbo.sysobjects o Inner Join dbo.sysusers u On o.uid = u.uid
	where o.xtype in ('V')
	and o.[name] not in ('syssegments','sysconstraints')
	order by Rtrim(Ltrim(u.name)) + '.' + Rtrim(Ltrim(o.[name]))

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
	select o.[name],o.[uid]
	from FACETS.dbo.sysobjects o 
	where o.xtype = 'U'				--('U','V') 
	  and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name, @uid
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		set @owner = case when @uid = '28' then 'audit.' else 'dbo.' end

		select @where = 'WHERE CICI_ID IN (''HL'',''HS'','''') ' 
		FROM FACETS.dbo.syscolumns c inner join 
			 FACETS.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  s.[uid]  = @uid and 
			  c.[name] = 'CICI_ID' and
			  @name <> 'CDS_BEIN_BL_INDIC' 			-- Added 12/02/2008 // JEP


		if @where is null 
		 begin 
			select @where = 'WHERE GRGR_CK IN 
								 (
								  SELECT GRGR_CK FROM FACETS.dbo.CMC_GRGR_GROUP
								  WHERE CICI_ID IN (''HL'',''HS'','''')
								 )' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'GRGR_CK' and 
				  @name <> 'CDS_BEIN_BL_INDIC' and			-- Added 12/02/2008 // JEP
				  @name <> 'CMC_BLDI_DISCRETN' and			-- Added 09/30/2009 // JEP
				  @name <> 'CMC_CSCI_CONTACT'				-- Added 09/30/2009 // JEP
		 end

		if @where is null 
		 begin 
			select @where = 'WHERE BGBG_CK IN 
								 (
								  SELECT BGBG_CK FROM FACETS.dbo.CMC_BGBG_BIL_GROUP 
								  WHERE CICI_ID IN (''HL'',''HS'','''')
								 )
							 ' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'BGBG_CK' and
				  @name <> 'CDS_BEIN_BL_INDIC' and			-- Added 12/02/2008 // JEP
				  @name <> 'CMC_PDBL_PROD_BILL' 			-- Added 6/23/2010 // JEP
		end

		if @where is null 
		 begin 
			set @where = '' 
		 end   
		          
		--EXECUTE ('DROP VIEW ' + @owner + @name + '')

		EXECUTE 
		--select 
		('CREATE VIEW ' + @owner + @name + ' AS 
		select * from FACETS.' + @owner + @name + '
		' + 
		@where 
		)
		EXECUTE ('GRANT SELECT ON ' + @owner + @name + ' to public')

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + @name
		EXEC sp_refreshview @ViewName

	END

	print @owner + @name
	print @where
			set @where = null
		FETCH NEXT FROM tables INTO @name, @uid

END

CLOSE tables
DEALLOCATE tables


--========================================

-- FACETS_SBA is the Production view showing all SBA data

USE FACETS_SBA

-- Declare Program Variables
--DECLARE @name varchar(500)
--DECLARE @where varchar(500)
--DECLARE @ViewName varchar(500)
--DECLARE @uid integer
--DECLARE @owner varchar(40)

-- Cursor to drop all views
-- ========================

DECLARE views CURSOR
FOR 
	select Rtrim(Ltrim(u.name)) + '.' + Rtrim(Ltrim(o.[name])) AS ObjectName
	from dbo.sysobjects o Inner Join dbo.sysusers u On o.uid = u.uid
	where o.xtype in ('V')
	and o.[name] not in ('syssegments','sysconstraints')
	order by Rtrim(Ltrim(u.name)) + '.' + Rtrim(Ltrim(o.[name]))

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
	select o.[name],o.[uid]
	from FACETS.dbo.sysobjects o 
	where o.xtype = 'U'				--('U','V') 
	  and o.[name] not in ('syssegments','sysconstraints')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name, @uid
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		set @owner = case when @uid = '28' then 'audit.' else 'dbo.' end

		select @where = 'WHERE CICI_ID IN (''SB'','''') ' 
		FROM FACETS.dbo.syscolumns c inner join 
			 FACETS.dbo.sysobjects s on c.id = s.id
		where s.[name] = @name and
			  s.[uid]  = @uid and 
			  c.[name] = 'CICI_ID' and 
			  @name <> 'CDS_BEIN_BL_INDIC' 			-- Added 12/02/2008 // JEP


		if @where is null 
		 begin 
			select @where = 'WHERE GRGR_CK IN 
								 (
								  SELECT GRGR_CK FROM FACETS.dbo.CMC_GRGR_GROUP
								  WHERE CICI_ID IN (''SB'','''')
								 )' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'GRGR_CK' and
				  @name <> 'CDS_BEIN_BL_INDIC' and			-- Added 12/02/2008 // JEP
				  @name <> 'CMC_BLDI_DISCRETN' and			-- Added 09/30/2009 // JEP
				  @name <> 'CMC_CSCI_CONTACT'				-- Added 09/30/2009 // JEP
		 end

		if @where is null 
		 begin 
			select @where = 'WHERE BGBG_CK IN 
								 (
								  SELECT BGBG_CK FROM FACETS.dbo.CMC_BGBG_BIL_GROUP 
								  WHERE CICI_ID IN (''SB'','''')
								 )
							 ' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'BGBG_CK' and
				  @name <> 'CDS_BEIN_BL_INDIC' and			-- Added 12/02/2008 // JEP
				  @name <> 'CMC_PDBL_PROD_BILL' 			-- Added 6/23/2010 // JEP
		 end

		if @where is null 
		 begin 
			select @where = 'WHERE CKPY_REF_ID IN 
								 (
								  SELECT Distinct CKPY_REF_ID FROM FACETS.dbo.CMC_CKPY_PAYEE_SUM 
								  WHERE LOBD_ID like ''S%''
								 )
							 ' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] <> 'CMC_ACRH_RED_HIST' and
				  s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'CKPY_REF_ID'
		 end

		if @where is null 
		 begin 
			select @where = 'WHERE LOBD_ID like ''S%''' 
			FROM FACETS.dbo.syscolumns c inner join 
				 FACETS.dbo.sysobjects s on c.id = s.id
			where s.[name] = 'CMC_ACPR_PYMT_RED' and
				  s.[name] = @name and
				  s.[uid]  = @uid and 
				  c.[name] = 'LOBD_ID'
		 end


-- Old Code 7/28/2009
--										Select Distinct CLCL_ID
--										from FACETS.dbo.CMC_CLOR_CL_OVR
--										Where CLOR_OR_ID = ''BO'' AND EXCD_ID = ''6BZ'' AND SubString(CLCL_ID,11,2) = ''00'' 

-- New Code 7/28/2009
--										SELECT Distinct RTRIM(CLCL_ID) AS CLAIM_ID 
--										FROM FACETS.dbo.CMC_CLCK_CLM_CHECK 
--										WHERE CLCK_PYMT_OVRD_IND = ''X'' 
--										AND substring(LOBD_ID,1,1) = ''S'' 
--										AND  CLCK_NET_AMT > 0


		IF @where is null 
			BEGIN
				select @where = 'WHERE CLCL_ID NOT IN 
									 (
										SELECT Distinct RTRIM(CLCL_ID) AS CLAIM_ID 
										FROM FACETS.dbo.CMC_CLCK_CLM_CHECK 
										WHERE CLCK_PYMT_OVRD_IND = ''X'' 
										AND substring(LOBD_ID,1,1) = ''S'' 
										AND  CLCK_NET_AMT > 0
									 )' 
				FROM FACETS.dbo.syscolumns c inner join 
					 FACETS.dbo.sysobjects s on c.id = s.id
				where s.[name] = @name and
					  s.[uid]  = @uid and 
					  c.[name] = 'CLCL_ID'
			END
		ELSE
			BEGIN
				select @where = @where + ' AND CLCL_ID NOT IN 
									 (
										SELECT Distinct RTRIM(CLCL_ID) AS CLAIM_ID 
										FROM FACETS.dbo.CMC_CLCK_CLM_CHECK 
										WHERE CLCK_PYMT_OVRD_IND = ''X'' 
										AND substring(LOBD_ID,1,1) = ''S'' 
										AND  CLCK_NET_AMT > 0
									 )' 
				FROM FACETS.dbo.syscolumns c inner join 
					 FACETS.dbo.sysobjects s on c.id = s.id
				where s.[name] = @name and
					  s.[uid]  = @uid and 
					  c.[name] = 'CLCL_ID'
			END   

		if @where is null 
		 begin 
			set @where = '' 
		 end   
		          
		--execute ('DROP VIEW ' + @owner + @name + '')

		EXECUTE 
		--select 
		('CREATE VIEW ' + @owner + @name + ' AS 
		select * from FACETS.' + @owner + @name + '
		' + 
		@where 
		)
		execute ('GRANT SELECT ON ' + @owner + @name + ' to public')

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + @name
		EXEC sp_refreshview @ViewName

	END

	print @owner + @name
	print @where
			set @where = null
		FETCH NEXT FROM tables INTO @name, @uid
END

CLOSE tables
DEALLOCATE tables
GO
*/
-- Testing:  Select Top 5 * From FACETS_SBA.dbo.CMC_CLCL_CLAIM


-- Testing
-- ===========================================

-- Facets:
--select * --o.[name],o.[uid]
--from FACETS.dbo.sysobjects o 
----where 
------o.xtype  in ('U','V') 
------ and 
------o.[name] not in ('syssegments','sysconstraints')
------ and 
----o.name = 'aaTempClaimRxForCaremarkImportMemberCLCL'
--order by o.[name]

-- Facetsxc:
--select * --o.[name],o.[uid]
--from FACETSxc.dbo.sysobjects o 
--where 
----o.xtype  in ('U','V') 
---- and 
----o.[name] not in ('syssegments','sysconstraints')
---- and 
--o.name = 'aaTempClaimRxForCaremarkImportMemberCLCL'
--order by o.[name]
