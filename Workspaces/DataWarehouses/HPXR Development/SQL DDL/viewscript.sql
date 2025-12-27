
/*

Script to Create views of Select tables in HPXR

Modifications:
11/10/2011	Bond		  Hacked from Jody's Wave1 view script
08/04/2016  J Hanson	  Added vwELIGIBILITY_FACT_FACETS to exception list
08/18/2016	J Hanson	  Added vwELIGIBILITY_FACT to exception list
09/02/2016	J Hanson	  Removed vwELIGIBILITY_FACT - we rolled back changes and custom view is no longer required, default is fine
10/26/2016  J Pilsworth   Added exclusion for vwACXIOM_RAW_DATA
04/06/2017	K Milob		  Added exclusion for vwRXCLAIMLINE_DIM
11/29/2017	J Hanson	  Added vwINSIGHT_FACT_DAL_ONE_PAGE exclusion
01/03/2018	J Hanson	  Added vwPROVIDER_DIM_TABLEAU exclusion
						  Added vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE exclusion
12/14/2018	J Hanson	  Adding in more Insight exclusions
10/02/2019  J Pilsworth   Commented out Drop and changed to use Create Or Alter (SQL 2016)
10/10/2019	J Hanson	  Added in exclusion for PROVIDER_DIM
12/05/2019	J Pilsworth   Added new exclusions for HPXR archiving and special claim fact views
12/09/2019	J Pilsworth   Added new stage views for CMS tables
12/20/2019	J Hanson	  Added MEDICAID_DIM to exclusion list
*/

--==================================================================================


USE HPXR;

-- Declare Program Variables
DECLARE @name varchar(500)
DECLARE @where varchar(500)
DECLARE @ViewName varchar(500)
DECLARE @owner varchar(100)
SET @owner = 'dbo.'

-- Cursor to drop all views
-- ========================

--DECLARE views CURSOR
--FOR 
--	select o.[name]
--	from dbo.sysobjects o 
--	where o.xtype in ('V') and uid=1
--	and o.[name] not in ('syssegments','sysconstraints')
--	and o.[name] not in 
--	(
--		'VW_CLAIM_FACT',
--		'VW_COMMISSION_FACT_LOOKUP',
--		'VW_PRODUCT_LOOKUP',
--		'VW_SQ_ELIG_MO_FACT',
--		'VW_VALIDATION_DEFINITION',
--		'VW_VALIDATION_RESULT',
--		'VW_WORKING_CLAIM_ADJ',
--		'vwMEMBER_DIM',
--		'vwCOMMISSION_RATE',
--		'vwLast13MonthsExposure',
--		'vwCLAIM_FACT_CUBE_FEED',
--		'vwELIGIBILITY_FACT_FACETS',
--		'vwACXIOM_RAW_DATA',
--		'vwRXCLAIMLINE_DIM',
--		'vwPROVIDER_DIM_TABLEAU'
		
--	)
--	and o.name not like 'vwMIPI%'
--	and o.name not like 'vwINSIGHT_FACT_DAL_%'
--	order by o.[name]

--OPEN views

--FETCH NEXT FROM views INTO @name
--WHILE (@@fetch_status <> -1)
--BEGIN
--	IF (@@fetch_status <> -2)
--	 BEGIN
--		EXECUTE ('DROP VIEW ' + @name + '');
--	 END
--	PRINT 'Dropped View ' + @name
--	FETCH NEXT FROM views INTO @name
--END

--CLOSE views
--DEALLOCATE views


-- Cursor to create dbo views
-- ===========================

DECLARE tables CURSOR
FOR 
    select o.[name]
	from HPXR.dbo.sysobjects o 
	where o.xtype in ('U') and uid=1
	and o.[name] not in ('syssegments','sysconstraints')
	and o.[name] not in 
	(
		'MEMBER_DIM'
		,'RXCLAIMLINE_DIM'
		,'dtproperties'
		,'PROVIDER_DIM'
		,'MEDICAID_DIM'
	)
	--and o.name not like 'INSIGHT_FACT_DAL_%'
	and o.name not like 'AFAPaidBasisBILLING_FACT_%'
	and UPPER(o.name) not like '%BACKUP%'
	and o.name not like 'CLAIM_FACT%'
	and UPPER(o.name) not like 'ZZ%'
	and o.name not like 'zINSIGHT%'
	and o.name not like 'PaidBasisBILLING_FACT_2%'
	and o.name not in ('CMS_DTRR_Detail','CMS_DTRR_Verbatim')
	order by o.[name]

OPEN tables

FETCH NEXT FROM tables INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		EXECUTE 
		('CREATE OR ALTER VIEW dbo.vw' + @name + ' AS 
		  Select * From HPXR.dbo.' + @name + '' )

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + 'vw'+ @name
		EXEC sp_refreshview @ViewName

	END

	print @ViewName
	FETCH NEXT FROM tables INTO @name

END

CLOSE tables
DEALLOCATE tables


-- Cursor to create stage views
-- ============================

Declare @viewname_upper varchar(500) 
SET @owner = 'stage.'

DECLARE tables CURSOR
FOR 
SELECT UPPER(TABLE_NAME) AS TABLE_NAME_UPPER, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'stage' And TABLE_NAME Like 'CMS%'

OPEN tables

FETCH NEXT FROM tables INTO @viewname_upper, @name
WHILE (@@fetch_status <> -1)
BEGIN
	IF (@@fetch_status <> -2)
	BEGIN
		EXECUTE 
		('CREATE OR ALTER VIEW stage.vw' + @viewname_upper + ' AS 
		  Select * From HPXR.stage.' + @name + '' )

		-- Section added to refresh view metadata // 20090417 JEP
		SET @ViewName = @owner + 'vw'+ @viewname_upper
		EXEC sp_refreshview @ViewName

	END

	print @ViewName
	FETCH NEXT FROM tables INTO @viewname_upper, @name

END

CLOSE tables
DEALLOCATE tables

