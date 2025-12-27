USE [HPXR]
GO
/****** Object:  StoredProcedure [dbo].[spInsightDALProcess]    Script Date: 2/7/2018 9:39:03 PM ******/
DROP PROCEDURE IF EXISTS [dbo].[spInsightDALProcess]
GO

/****** Object:  StoredProcedure [dbo].[spInsightDALProcess]    Script Date: 2/7/2018 9:39:03 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[spInsightDALProcess]  
	@periodStartDateRangeBegin datetime
	,@periodStartDateRangeEnd datetime
	,@tableName varchar(50)

AS
/* test

exec spInsightDALProcess
	@periodStartDateRangeBegin = '01/01/2016'
	,@periodStartDateRangeEnd = '09/30/2018'
	,@tableName = 'INSIGHT_FACT_DAL_ED'
	
select top 1000 * from INSIGHT_FACT_DAL_TEST_4_4 where IS_CURRENT_IND = 'Y' order by MEM_KEY, RESULTS_TERM_DT	--where [HEDIS Quality Gaps Percentage DEN] is not null and [Completed IP Days - COB Claims Excluded NBR] is not null

select *
from INSIGHT_FACT_DAL_TEST_4_4
where MEM_KEY = 18820056

select count(*) from INSIGHT_FACT_DAL_TEST_4_3
--1,683,426
select count(*) from INSIGHT_FACT_DAL_TEST_4_3_ARCHIVE

select *
from INSIGHT_FACT_DAL_TEST_4_4--_ARCHIVE
order by MEM_KEY,REPORT_YEARMO, RESULTS_EFF_DT

select RESULTS_EFF_DT,count(*) from INSIGHT_FACT_DAL_TEST_4_4 group by RESULTS_EFF_DT order by RESULTS_EFF_DT

select RESULTS_EFF_DT,RESULTS_TERM_DT,IS_CURRENT_IND,MAX_PRD_QLFR_DT_IND,count(*) from [dbo].[INSIGHT_FACT_DAL_ONE_PAGE] group by RESULTS_EFF_DT,RESULTS_TERM_DT,IS_CURRENT_IND,MAX_PRD_QLFR_DT_IND order by RESULTS_EFF_DT
select RESULTS_EFF_DT,RESULTS_TERM_DT,IS_CURRENT_IND,MAX_PRD_QLFR_DT_IND,count(*) from [dbo].[INSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE] group by RESULTS_EFF_DT,RESULTS_TERM_DT,IS_CURRENT_IND,MAX_PRD_QLFR_DT_IND order by RESULTS_EFF_DT

select 
	YTD_PERIOD_START_DT_KEY
	,MONTH_PERIOD_START_DT_KEY
	,PERIOD_END_DT_KEY
	,PERIOD_QLFR_DT_KEY
	,MAX_PRD_QLFR_DT_IND
	,IS_CURRENT_IND
	,count(*) 
from [dbo].[INSIGHT_FACT_DAL_MEMBER_CNTS]
group by
	YTD_PERIOD_START_DT_KEY
	,MONTH_PERIOD_START_DT_KEY
	,PERIOD_END_DT_KEY
	,PERIOD_QLFR_DT_KEY
	,MAX_PRD_QLFR_DT_IND
	,IS_CURRENT_IND
order by 
	YTD_PERIOD_START_DT_KEY
	,MONTH_PERIOD_START_DT_KEY
	,PERIOD_END_DT_KEY
	,PERIOD_QLFR_DT_KEY
	,MAX_PRD_QLFR_DT_IND
	,IS_CURRENT_IND

*/
-- ============================================================================
-- Name:    spInsightDALProcess.SQL
-- Auth:    James Hanson
-- Date:    2017-08-17
-- Desc:    
--          
-- Modifications:
-- Date			Name			Description
-- 2017-08-17	James Hanson	Initial Creation of Sproc
-- 2017-08-28	James Hanson	Updates, Documenation, etc... finalizing v1
-- 2017-08-31	James Hanson	Updates, Documenation, etc... finalizing v1
--								Tweaking left join logic to try and improve performance
-- 2017-09-01	James Hanson	Added Indexes to #DAL_MEM_RESULTS... logical reads goes down quite a bit (225 mil to 51 mil but CPU time increases). Going to leave in since reads is more telling than CPU Time
-- 2017-09-26	James Hanson	Removed FK creation so we could add a Clustered Columnstore Index
--								Change PK from Clustered to NonClustered
--								Made fixes to PK naming in Archive table
-- 2017-10-09	James Hanson	Added scripts to drop CCI Index prior to loading and then creating it after
-- 2018-01-15	James Hanson	Added DAL Default Value logic in to handle member records that are not present for certain insights.
-- 2018-01-19	James Hanson	Added addtl indexes for Update query support. Tweaked Update queries to perform better
-- 2018-02-09	James Hanson	Changed #DAL_MEM_RESULTS to HPXR_STAGE.stage.DAL_MEM_RESULTS (tempdb maxing out on QA). Could also speed it up in general. Need to be carefult hough as this will prevent the ability
--								to run this sproc in parallel
--								Changed all temp tables used in final insert query to be physical tables. Even when indexes were dropped tempdb woudl get maxed out on QA
--								Changed Member and Provider attribute keys to pull from new INSIGHT_MEM_ATT_DIM and INSIGHT_PROV_ATT_DIM
-- 2018-02-28	James Hanson	Fixed a few bugs regarding altering a table and checking that the PK is present (was trying to readd)
-- 2018-06-18	James Hanson	Added logic to integrate target data for measures that have assigned targets
-- 2018-06-19	James Hanson	Modified process to always pull the max period qualifer date per Insight Measure and to populate the target table with the MIN non Zero value. This will allow us to not be required to sync up run out
--								and what not (period qualifier date) on every type of measure
-- 2018-10-17	James Hanson	Modfied Target process to utilize new Target definition that includes the INSIGHT_DEF_SYSID and the INSIGHT_INSTANCE_DEF_SYSID
-- 2018-11-05	James Hanson	Additional tweaks to sproc to pull in the proper Period Qlfr Date.
-- 2018-12-13	James Hanson	Temporarily removing Target join (select already removed) due to issues with the target source data. Getting targets properly added in is next on my list.
--
-- ============================================================================


BEGIN

    SET NOCOUNT ON


/*********************************************************************************************************
Parameter Inits and Table Management
*********************************************************************************************************/
declare @script varchar(max)
set @script = 'USE HPXR' + CHAR(13) + CHAR(10)
--donkey

declare @indexAdds varchar(max)
	,@indexDrops varchar(max)

set @indexAdds = ''
set @indexDrops = ''

declare @log varchar(max)
	,@runDateStart datetime

set @log = ''
set @runDateStart  = getdate()

set @log = 'Start DateTime = ' + convert(varchar(10), @runDateStart,101) + ' ' + convert(varchar(12), @runDateStart,114)
+ CHAR(13) + CHAR(10)
+'@periodStartDateRangeBegin = ' + convert(varchar(10), @periodStartDateRangeBegin, 101)
+ CHAR(13) + CHAR(10)
+ '@periodStartDateRangeEnd = ' + convert(varchar(10), @periodStartDateRangeEnd, 101)
+ CHAR(13) + CHAR(10)
--+ '@periodQualDate = ' + convert(varchar(10), @periodQualDate, 101)
--+ CHAR(13) + CHAR(10)
+ '@tableName = ' + @tableName
+ CHAR(13) + CHAR(10)



declare --@periodStartDateRangeBegin datetime
		--,@periodStartDateRangeEnd datetime
		--,@periodQualDate  datetime
		@periodStartDateRangeBeginYYYYMMDD varchar(8)
		,@periodStartDateRangeEndYYYYMMDD varchar(8)
		--,@periodQualDateYYYYMMDD varchar(8)
		--,@tableName varchar(50)
		,@tableArchiveName varchar(58)
		,@tablePKField varchar(54)
		,@tablePKConstraint varchar(52)
		,@tablePKConstraintArchive varchar(52)

--set @periodStartDateRangeBegin = '5/1/2017'
--set @periodStartDateRangeEnd = '6/30/2017'
--set @periodQualDate = '6/30/2017'
--set @tableName = 'INSIGHT_FACT_DAL_TEST_4_3'

set @periodStartDateRangeBeginYYYYMMDD = CONVERT(varchar(8),@periodStartDateRangeBegin,112)
set @periodStartDateRangeEndYYYYMMDD = CONVERT(varchar(8),@periodStartDateRangeEnd,112)
--set @periodQualDateYYYYMMDD = CONVERT(varchar(8),@periodQualDate,112)
set @tableArchiveName = @tableName + '_ARCHIVE'
set @tablePKField = @tableName + '_KEY'
set @tablePKConstraint = 'PK' + @tableName
set @tablePKConstraintArchive = @tablePKConstraint

DROP TABLE IF EXISTS #TableDesignCalcd
DROP TABLE IF EXISTS #TableDesignCalcd_Ordered
DROP TABLE IF EXISTS #TableCompare
DROP TABLE IF EXISTS #TableDesignFinal

--Prepare Calcd Table Design Temp Table
create table #TableDesignCalcd
(
	Category varchar(20)
	,CategoryOrder int
	,PreMeasureInd bit
	,ColumnOrder int
	,JoinNumber int
	,InsightNameShort varchar(250)
	,ResultField varchar(250)
	,ColumnName varchar(250)
	,ColumnType varchar(50)
	,NullInd	bit
	,SelectClause varchar(max)
	,INSIGHT_DEF_SRCKEY bigint
	,INSIGHT_INSTANCE_SRCKEY bigint
)

--Pop Calcd Table Design Temp Table with default\known fields
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1, 1,null,'','',	'IFK_ATTRIB', 'bigint', 0					, 'i.INSIGHT_FACT_KEY as [IFK_ATTRIB]',null,null UNION
	select 'Non Measures', 1, 1, 2,null,'','', 'REPORT_YEARMO', 'int', 0					, ',i.REPORT_YEARMO',null,null UNION
	select 'Non Measures', 1, 1, 3,null,'','', 'MONTH_PERIOD_START_DT_KEY', 'int',1		, ',isnull(periodDatesMonth.PERIOD_START_DT_KEY,0) as MONTH_PERIOD_START_DT_KEY',null,null UNION
	select 'Non Measures', 1, 1, 4,null,'','', 'YTD_PERIOD_START_DT_KEY', 'int',1			, ',isnull(periodDatesYTD.PERIOD_START_DT_KEY,0) as YTD_PERIOD_START_DT_KEY',null,null UNION
	select 'Non Measures', 1, 1, 5,null,'','', 'PERIOD_END_DT_KEY', 'int', 0				, ',i.PERIOD_END_DT_KEY',null,null UNION
	select 'Non Measures', 1, 1, 6,null,'','', 'PERIOD_QLFR_DT_KEY', 'int',1				, ',isnull(periodQlfrDate.PERIOD_QLFR_DT_KEY,0) as PERIOD_QLFR_DT_KEY',null,null UNION
	select 'Non Measures', 1, 1, 7,null,'','', 'PROV_KEY', 'int', 0						, ',provatt.PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 8,null,'','', 'PROV_GRP_PROV_KEY', 'int', 0				, ',provatt.PROV_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 9,null,'','', 'SUPER_GRP_PROV_KEY', 'int', 0				, ',provatt.SUPER_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 10,null,'','', 'MEM_KEY', 'int', 0						, ',mematt.MEM_KEY',null,null UNION
	select 'Non Measures', 1, 1, 11,null,'','', 'MED_PROD_KEY', 'int', 0					, ',mematt.MED_PROD_KEY',null,null UNION
	select 'Non Measures', 1, 1, 12,null,'','', 'PLAN_KEY', 'int', 0						, ',mematt.PLAN_KEY',null,null UNION
	select 'Non Measures', 1, 1, 13,null,'','', 'GRP_SUBGRP_KEY', 'int', 0					, ',mematt.GRP_SUBGRP_KEY',null,null UNION
	select 'Non Measures', 1, 1, 14,null,'','', 'BUS_SEG_SHORT_KEY', 'bigint', 0			, ',mematt.BUS_SEG_SHORT_KEY',null,null UNION
	select 'Non Measures', 1, 1, 15,null,'','', 'PCP_ASGN_PROV_KEY', 'int', 0				, ',mematt.PCP_ASGN_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 16,null,'','', 'PCP_ASGN_GRP_PROV_KEY', 'int', 0			, ',mematt.PCP_ASGN_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 17,null,'','', 'PCP_ASGN_SUPER_GRP_PROV_KEY', 'int', 0	, ',mematt.PCP_ASGN_SUPER_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 18,null,'','', 'PCP_ATT_PROV_KEY', 'int', 0				, ',mematt.PCP_ATT_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 19,null,'','', 'PCP_ATT_GRP_PROV_KEY', 'int', 0			, ',mematt.PCP_ATT_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 20,null,'','', 'PCP_ATT_SUPER_GRP_PROV_KEY', 'int', 0		, ',mematt.PCP_ATT_SUPER_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 21,null,'','', 'PCP_FINAL_PROV_KEY', 'int', 0				, ',mematt.PCP_FINAL_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 22,null,'','', 'PCP_FINAL_GRP_PROV_KEY', 'int', 0			, ',mematt.PCP_FINAL_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 23,null,'','', 'PCP_FINAL_SUPER_GRP_PROV_KEY', 'int', 0	, ',mematt.PCP_FINAL_SUPER_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 24,null,'','', 'PDP_ASGN_PROV_KEY', 'int', 0				, ',mematt.PDP_ASGN_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 25,null,'','', 'PDP_ASGN_GRP_PROV_KEY', 'int', 0			, ',mematt.PDP_ASGN_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 26,null,'','', 'PDP_ASGN_SUPER_GRP_PROV_KEY', 'int', 0	, ',mematt.PDP_ASGN_SUPER_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 27,null,'','', 'PMHP_ASGN_PROV_KEY', 'int', 0				, ',mematt.PMHP_ASGN_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 28,null,'','', 'PMHP_ASGN_GRP_PROV_KEY', 'int', 0			, ',mematt.PMHP_ASGN_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 29,null,'','', 'PMHP_ASGN_SUPER_GRP_PROV_KEY', 'int', 0	, ',mematt.PMHP_ASGN_SUPER_GRP_PROV_KEY',null,null UNION
	select 'Non Measures', 1, 1, 30,null,'','', 'MAX_PRD_QLFR_DT_IND', 'char(1)', 0		, ',''Y''',null,null UNION
	select 'Non Measures', 1, 1, 31,null,'','', 'RESULTS_EFF_DT', 'datetime', 0			, ',''01/01/1900''',null,null UNION
	select 'Non Measures', 1, 1, 32,null,'','', 'RESULTS_TERM_DT', 'datetime', 0			, ',''12/31/9999''',null,null UNION
	select 'Non Measures', 1, 1, 33,null,'','', 'IS_CURRENT_IND', 'char(1)', 0				, ',''Y''',null,null UNION
	--Added after initial DAL Creation	--need to add to end of attribute list
	select 'Non Measures', 1, 1, 34,null,'','', 'MEDICAID_KEY', 'int', 0					, ',mematt.MEDICAID_KEY',null,null 
	
/*********************************************************************************************************
END Parameter Inits and Table Management
*********************************************************************************************************/


/*********************************************************************************************************
Get List of Insight Measures to Include
*********************************************************************************************************/
--List of Insights to Include in this DAL Table
DROP TABLE IF EXISTS #INSIGHTS_INCLUDE

select 
	INSIGHT_KEY
	,INSIGHT_DEF_SRCKEY
	,INSIGHT_INSTANCE_SRCKEY
	,INSIGHT_NAME
	,id.INSIGHT_NAME_SHORT
	,RESULT_NUM_NAME
	,RESULT_DEN_NAME
	,RESULT_TEXT_NAME
	,RESULT_DATE_NAME
	,RESULT_NBR_NAME
	,DAL_DEFAULT_VALUE
	--,t.INSIGHT_NAME_SHORT_MLTPLR
INTO #INSIGHTS_INCLUDE
FROM HPXR_STAGE.stage.INSIGHT_DAL_DEF dal
	join HPXR.dbo.INSIGHT_DIM id
		on dal.INSIGHT_DEF_SYSID = id.INSIGHT_DEF_SRCKEY
		and dal.INSIGHT_INST_DEF_SYSID = id.INSIGHT_INSTANCE_SRCKEY
--	left join HPXR_STAGE.stage.INSIGHT_TARGET t
	--	on t.[INSIGHT_NAME_SHORT] = id.INSIGHT_NAME_SHORT
where
	dal.TABLE_NAME = @tableName
	and
	IS_CURRENT_IND = 'Y'



--Flatten List
declare @InsightIncludesFlat varchar(max)
set @InsightIncludesFlat = 
(	
	select STUFF((
			select '		,' 
				+ convert(varchar(100),INSIGHT_KEY) 
				+ '	--' 
					+ 'INSIGHT_DEF_SRCKEY = ' + convert(varchar(100),INSIGHT_DEF_SRCKEY) 
					+ ', '
					+ 'INSIGHT_INSTANCE_SRCKEY = ' + convert(varchar(100),INSIGHT_INSTANCE_SRCKEY) 
					+ ', '
				+ replace(INSIGHT_NAME,'''','''''') 
				+ CHAR(13) + CHAR(10)
			from #INSIGHTS_INCLUDE
			FOR XML PATH(''), type
        ).value('.', 'nvarchar(max)'
		),3, 1, '')			 as InsightIncludesFlat
)

--print @InsightIncludesFlat

set @log = @log + 'Flatted List of Insights to Include: ' 
+ CHAR(13) + CHAR(10)
--+ @InsightIncludesFlat

+ CHAR(13) + CHAR(10)

/*********************************************************************************************************
END Get List of Insight Measures to Include
*********************************************************************************************************/

/*********************************************************************************************************
Create JOIN statements and Insight Meaure Field Order
*********************************************************************************************************/

--cursor to create join statements in final query
declare @joins varchar(max)
	,@selectFields varchar(max)
	,@tableMeasureColumns varchar(max)
	,@cntr int 
	,@fieldCntr int 
	,@INSIGHT_DEF_SRCKEY bigint
	,@INSIGHT_INSTANCE_SRCKEY bigint
	,@INSIGHT_NAME_SHORT varchar(100)
	,@RESULT_NUM_NAME varchar(30)
	,@RESULT_DEN_NAME varchar(30)
	,@RESULT_TEXT_NAME varchar(30)
	,@RESULT_DATE_NAME varchar(30)
	,@RESULT_NBR_NAME varchar(30)
	,@DAL_DEFAULT_VALUE varchar(100)
	--,@INSIGHT_NAME_SHORT_MLTPLR varchar(100)
	--,@tgtJoins varchar(max)

set @joins = ''
set @selectFields = ''
set @tableMeasureColumns = ''
set @cntr = 1
set @fieldCntr = 1
--set @tgtJoins = ''

declare joinsCursor cursor for
	select 
		INSIGHT_DEF_SRCKEY
		,INSIGHT_INSTANCE_SRCKEY
		,INSIGHT_NAME_SHORT
		,RESULT_NUM_NAME
		,RESULT_DEN_NAME
		,RESULT_TEXT_NAME
		,RESULT_DATE_NAME
		,RESULT_NBR_NAME
		,DAL_DEFAULT_VALUE
		--,INSIGHT_NAME_SHORT_MLTPLR
	from #INSIGHTS_INCLUDE

OPEN joinsCursor

fetch next from joinsCursor 
into 
	@INSIGHT_DEF_SRCKEY
	,@INSIGHT_INSTANCE_SRCKEY
	,@INSIGHT_NAME_SHORT
	,@RESULT_NUM_NAME
	,@RESULT_DEN_NAME
	,@RESULT_TEXT_NAME
	,@RESULT_DATE_NAME
	,@RESULT_NBR_NAME
	,@DAL_DEFAULT_VALUE
	--,@INSIGHT_NAME_SHORT_MLTPLR

while @@FETCH_STATUS = 0
begin

	set @joins = @joins +
	'	left join HPXR_STAGE.stage.DAL_MEM_RESULTS s' + convert(varchar,@cntr)
	+ CHAR(13) + CHAR(10)
	+'		on'
	+' s' + convert(varchar,@cntr) + '.INSIGHT_DEF_SRCKEY = ' + convert(varchar,@INSIGHT_DEF_SRCKEY)
	+ CHAR(13) + CHAR(10)
	+ '			and s' + convert(varchar,@cntr) + '.INSIGHT_INSTANCE_SRCKEY = ' + convert(varchar,@INSIGHT_INSTANCE_SRCKEY)
	+ '
			and i.INSIGHT_MEM_ATT_KEY = s' + convert(varchar,@cntr) + '.INSIGHT_MEM_ATT_KEY
			and i.INSIGHT_PROV_ATT_KEY = s' + convert(varchar,@cntr) + '.INSIGHT_PROV_ATT_KEY
			and i.PERIOD_END_DT_KEY = s' + convert(varchar,@cntr) + '.PERIOD_END_DT_KEY
			--and 
				--case 
					--when s' + convert(varchar,@cntr) + '.PERIOD_QLFR_DT_NAME = ''''	--no period date qualifier applicable
						--then 0	--return 0 so we can link
					--else @periodQualDateYYYYMMDD --return period qual date so we can link on proper qualifier date
				--end = s' + convert(varchar,@cntr) + '.PERIOD_QLFR_DT_KEY'
		
	+ CHAR(13) + CHAR(10)
	+ CHAR(13) + CHAR(10)

	--Target Join
	/* temporarily commenting out target join due to issues with source data causing duplicates
	IF EXISTS 
		(
			select 1 
			from HPXR_STAGE.stage.INSIGHT_TARGET t
			where @INSIGHT_INSTANCE_SRCKEY = t.INSIGHT_INST_DEF_SYSID
			and @INSIGHT_DEF_SRCKEY = t.INSIGHT_DEF_SYSID
		)
	BEGIN
		set @joins = @joins +
		'	left join HPXR_STAGE.stage.INSIGHT_TARGET t' + convert(varchar,@cntr)
		+ CHAR(13) + CHAR(10)
		+'		on'
		+' t' + convert(varchar,@cntr) + '.INSIGHT_DEF_SYSID = ' + convert(varchar,@INSIGHT_DEF_SRCKEY)
		+ CHAR(13) + CHAR(10)
		+'			and t' + convert(varchar,@cntr) + '.INSIGHT_INST_DEF_SYSID = ' + convert(varchar,@INSIGHT_INSTANCE_SRCKEY)
		+ CHAR(13) + CHAR(10)
		+ '			and t' + convert(varchar,@cntr) + '.BUS_SEG_1 = bs.BUS_SEG_1'
		+ CHAR(13) + CHAR(10)
		+ '			and t' + convert(varchar,@cntr) + '.STATE_CD = g.AREA_CD'
		+ CHAR(13) + CHAR(10)
		+ '			and i.PERIOD_END_DT_KEY between convert(varchar(10),t' + convert(varchar,@cntr) + '.EFF_DATE,112) and convert(varchar(10),t' + convert(varchar,@cntr) + '.TERM_DATE,112)'
		+ CHAR(13) + CHAR(10)
		+ CHAR(13) + CHAR(10)
	END
	*/

	--Select clause (measures)
	
	--Numerator
	IF @RESULT_NUM_NAME <> ''
	BEGIN
		--set @selectFields = @selectFields
		--+ '	,s' + convert(varchar,@cntr) + '.RESULT_NUM as [' + @INSIGHT_NAME_SHORT + ' NUM]' + CHAR(13) + CHAR(10)
	
		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @fieldCntr,@cntr, @INSIGHT_NAME_SHORT,'RESULT_NUM', @INSIGHT_NAME_SHORT + ' NUM', 'decimal(18,6)', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_NUM, ' + @DAL_DEFAULT_VALUE + ') as [' + @INSIGHT_NAME_SHORT + ' NUM]' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END


	--Denominator
	IF @RESULT_DEN_NAME <> ''
	BEGIN
		--set @selectFields = @selectFields
		 --+ '	,s' + convert(varchar,@cntr) + '.RESULT_DEN as [' + @INSIGHT_NAME_SHORT + ' DEN]' + CHAR(13) + CHAR(10)
	
		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @fieldCntr,@cntr, @INSIGHT_NAME_SHORT,'RESULT_DEN', @INSIGHT_NAME_SHORT + ' DEN', 'decimal(18,6)', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_DEN, ' + @DAL_DEFAULT_VALUE + ') as [' + @INSIGHT_NAME_SHORT + ' DEN]' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END

	--Text
	IF @RESULT_TEXT_NAME <> ''
	BEGIN
		--set @selectFields = @selectFields
		--+'	,s' + convert(varchar,@cntr) + '.RESULT_TEXT as [' + @INSIGHT_NAME_SHORT + ' TEXT]' + CHAR(13) + CHAR(10)

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @fieldCntr,@cntr, @INSIGHT_NAME_SHORT,'RESULT_TEXT', @INSIGHT_NAME_SHORT + ' TEXT', 'varchar(100)', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_TEXT, ' + @DAL_DEFAULT_VALUE + ') as [' + @INSIGHT_NAME_SHORT + ' TEXT]' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY
	
		set @fieldCntr = @fieldCntr + 1
	end


	--Date
	IF @RESULT_DATE_NAME <> '' 
	BEGIN
		--set @selectFields = @selectFields
		--+ '	,s' + convert(varchar,@cntr) + '.RESULT_DATE as [' + @INSIGHT_NAME_SHORT + ' DATE]' + CHAR(13) + CHAR(10)

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @fieldCntr,@cntr, @INSIGHT_NAME_SHORT,'RESULT_DATE', @INSIGHT_NAME_SHORT + ' DATE', 'datetime', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_DATE, ' + @DAL_DEFAULT_VALUE + ') as [' + @INSIGHT_NAME_SHORT + ' DATE]' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END


	--Number
	IF @RESULT_NBR_NAME <> ''
	BEGIN
		--set @selectFields = @selectFields
		--+ '	,s' + convert(varchar,@cntr) + '.RESULT_NBR as [' + @INSIGHT_NAME_SHORT + ' NBR]' + CHAR(13) + CHAR(10)

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @fieldCntr,@cntr, @INSIGHT_NAME_SHORT,'RESULT_NBR', @INSIGHT_NAME_SHORT + ' NBR', 'decimal(18,6)', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_NBR, ' + @DAL_DEFAULT_VALUE + ') as [' + @INSIGHT_NAME_SHORT + ' NBR]' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END

	--Target, pull in target value and multiple by the Multiplier Measure (usually something like Medical Member Months)
	/* temporarily removing target logic due to issues with source data causing duplicates
	IF EXISTS 
		(
			select 1 
			from HPXR_STAGE.stage.INSIGHT_TARGET t
			where @INSIGHT_INSTANCE_SRCKEY = t.INSIGHT_INST_DEF_SYSID
			and @INSIGHT_DEF_SRCKEY = t.INSIGHT_DEF_SYSID
			and 1 = 2	--excluding targets for the moment
	
		)
	BEGIN
		--set @selectFields = @selectFields
		--+ '	,s' + convert(varchar,@cntr) + '.RESULT_NBR as [' + @INSIGHT_NAME_SHORT + ' NBR]' + CHAR(13) + CHAR(10)

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @fieldCntr,@cntr,@INSIGHT_NAME_SHORT,'TGT', @INSIGHT_NAME_SHORT + ' TGT', 'decimal(18,6)', 0
				,'	,t' + convert(varchar,@cntr) + '.TGT ' + '* <MULTIPLIER> as [' + @INSIGHT_NAME_SHORT + ' TGT]' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END
	*/


	INSERT INTO #TableDesignCalcd
		select 'Measures', 2, null, @fieldCntr,@cntr,'','', 'IFK_' + @INSIGHT_NAME_SHORT, 'bigint', 0
			,'	,s' + convert(varchar,@cntr) + '.INSIGHT_FACT_KEY as [IFK_' + @INSIGHT_NAME_SHORT + ']' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

	set @fieldCntr = @fieldCntr + 1

	INSERT INTO #TableDesignCalcd
		select 'Measures', 2, null, @fieldCntr,@cntr,'', '','IK_' + @INSIGHT_NAME_SHORT, 'bigint', 0
			,'	,s' + convert(varchar,@cntr) + '.INSIGHT_KEY as [IK_' + @INSIGHT_NAME_SHORT + ']' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

	set @fieldCntr = @fieldCntr + 1

	set @cntr = @cntr + 1

	fetch next from joinsCursor 
	into 
		@INSIGHT_DEF_SRCKEY
		,@INSIGHT_INSTANCE_SRCKEY
		,@INSIGHT_NAME_SHORT
		,@RESULT_NUM_NAME
		,@RESULT_DEN_NAME
		,@RESULT_TEXT_NAME
		,@RESULT_DATE_NAME
		,@RESULT_NBR_NAME
		,@DAL_DEFAULT_VALUE

end 

close joinsCursor
deallocate joinsCursor

/* --removing temporarily
UPDATE t1
set SelectClause = replace(t1.SelectClause,'<MULTIPLIER>','s' + convert(varchar,t2.JoinNumber) + '.' + t2.ResultField)
from #TableDesignCalcd t1
	join HPXR_STAGE.stage.INSIGHT_TARGET tgt
		on t1.INSIGHT_DEF_SRCKEY = tgt.INSIGHT_DEF_SYSID
		and t1.INSIGHT_INSTANCE_SRCKEY = tgt.INSIGHT_INST_DEF_SYSID
	join #TableDesignCalcd t2
		on tgt.MULTIPLIER_INSIGHT_DEF_SYSID = t2.INSIGHT_DEF_SRCKEY
		and tgt.MULTIPLIER_INSIGHT_INST_DEF_SYSID = t2.INSIGHT_INSTANCE_SRCKEY
where
	t1.SelectClause like '%<MULTIPLIER>%'
*/

/*********************************************************************************************************
END Create JOIN statements and Insight Meaure Field Order
*********************************************************************************************************/

--print @joins
--select * from #TableDesignCalcd

/*********************************************************************************************************
Validate Columns Comparison (Can't have less columns that Before
*********************************************************************************************************/

declare @columnCntr int
	,@columnTotalCount int

set @columnCntr = 0
set @columnTotalCount = (select count(*) from #TableDesignCalcd)


declare @currTableColumnTotalCount int
set @currTableColumnTotalCount =
(
	SELECT COUNT(*)
	FROM INFORMATION_SCHEMA.COLUMNS
	WHERE TABLE_NAME = @tableName AND TABLE_SCHEMA='dbo'
)

IF @columnTotalCount = (@currTableColumnTotalCount-1)	--removing one record for the PK FACT_KEY
	set @log = @log + 'Cloumn Count Match: Matched'
	+ CHAR(13) + CHAR(10)
	


IF @columnTotalCount < (@currTableColumnTotalCount-1)	--removing one record for the PK FACT_KEY
BEGIN
	set @log = @log + 'Cloumn Count Match: Error - Less Columns'
	+ CHAR(13) + CHAR(10)
	
END

IF @columnTotalCount > (@currTableColumnTotalCount-1)	--removing one record for the PK FACT_KEY
	set @log = @log + 'Cloumn Count Match: New Columns Found'
	+ CHAR(13) + CHAR(10)
	

/*********************************************************************************************************
END Validate Columns Comparison (Can't have less columns that Before
*********************************************************************************************************/

/*********************************************************************************************************
Finalize Table Design Order and script the Create or Alter Statement
*********************************************************************************************************/
select
	ROW_NUMBER() OVER(
		ORDER BY 
			case 
				when PreMeasureInd = 1 and CategoryOrder = 1 then 1	--Non Measures that are pre measures
				when CategoryOrder = 2 then 2	--Measures
				when PreMeasureInd = 0 and CategoryOrder = 1 then 3	--Non Measures that are post measures
			end
				,ColumnOrder
		) as RowNum
	,Category
	,CategoryOrder
	,PreMeasureInd
	,ColumnOrder
	,ColumnName
	,ColumnType
	,NullInd
	,SelectClause
INTO #TableDesignCalcd_Ordered
from #TableDesignCalcd
order by 
	RowNum


select 
	tdc.*
	,curr.*
	,case
		when curr.COLUMN_NAME is null
			then 'New'
		else 'Exists'
	end as ColumnStatus
INTO #TableCompare
from #TableDesignCalcd_Ordered tdc
	left join 
	(
		SELECT ORDINAL_POSITION,COLUMN_NAME
		FROM INFORMATION_SCHEMA.COLUMNS
		WHERE TABLE_NAME = @tableName AND TABLE_SCHEMA='dbo'
		--order by ORDINAL_POSITION
	) curr
		on tdc.ColumnName = curr.COLUMN_NAME



select 
	ORDINAL_POSITION as RowNum
	,Category as Category
	,CategoryOrder as CategoryOrder
	,PreMeasureInd as PreMeasureInd
	,COLUMN_NAME as ColumnName
	,ColumnType as ColumnType
	,NullInd as NullInd
	,ColumnStatus as ColumnStatus
	,SelectClause as SelectClause
INTO #TableDesignFinal
from #TableCompare
where ColumnStatus = 'Exists'


INSERT INTO #TableDesignFinal
select 
	@currTableColumnTotalCount + 
	ROW_NUMBER() OVER(
			ORDER BY 
				case 
					when PreMeasureInd = 1 and CategoryOrder = 1 then 1	--Non Measures that are pre measures
					when CategoryOrder = 2 then 2	--Measures
					when PreMeasureInd = 0 and CategoryOrder = 1 then 3	--Non Measures that are post measures
				end
					,ColumnOrder
			) as RowNum
	,Category as Category
	,CategoryOrder as CategoryOrder
	,PreMeasureInd as PreMeasureInd
	,ColumnName as ColumnName
	,ColumnType as ColumnType
	,NullInd as NullInd
	,ColumnStatus as ColumnStatus
	,SelectClause as SelectClause
from #TableCompare
where ColumnStatus = 'New'

--determine select list from the DAL table for insert into archive

--select * from #TableDesignFinal

--Flatten List
declare @selectClauseDALTable varchar(max)
set @selectClauseDALTable = 
(	
	select STUFF(
	(
			select '		,[' 
				+ convert(varchar(100),ColumnName) 
				+ ']'
				+ CHAR(13) + CHAR(10)
				
			from #TableDesignFinal
			order by RowNum asc
			FOR XML PATH(''), type
        ).value('.', 'nvarchar(max)'
		),3, 1, '')			 
		as selectClauseDALTable
)

--print @selectClauseDALTable

declare @tableScript varchar(max)
set @tableScript = ''

--Write out Table Script... either Creating a New Table, Adding Columns or doing nothing (table already present in necessary form)
--New Table!
IF OBJECT_ID (@tableName, N'U') IS NULL 
BEGIN
	--Write out Table Creation Script
	set @tableScript = @tableScript 
	--+ CHAR(13) + CHAR(10)
	--+ 'DROP TABLE IF EXISTS dbo.' + @tableName
	+ CHAR(13) + CHAR(10)
	+ 'CREATE TABLE dbo.' + @tableName + ' ('
	+ CHAR(13) + CHAR(10)
	+ @tablePKField + ' bigint IDENTITY(1,1) NOT NULL,'
	+ CHAR(13) + CHAR(10)

	set @log = @log + 'Create or Alter Table: Create'
	+ CHAR(13) + CHAR(10)
	
END
--New Columns!
ELSE IF @columnTotalCount > (@currTableColumnTotalCount-1)	--removing one record for the PK FACT_KEY
BEGIN
--Write out Table Alter Script
	set @tableScript = @tableScript +
	'ALTER TABLE dbo.' + @tableName + ' ADD '
	+ CHAR(13) + CHAR(10)

	set @log = @log + 'Create or Alter Table: Alter'
	+ CHAR(13) + CHAR(10)
	
	
END
ELSE
BEGIN
	set @log = @log + 'Create or Alter Table: Neither'
	+ CHAR(13) + CHAR(10)
	
END


declare
	@Category varchar(20)
	,@CategoryOrder int
	,@PreMeasureInd bit
	--,@ColumnOrder int
	,@ColumnName varchar(250)
	,@ColumnType varchar(50)
	,@NullInd	bit
	,@ColumnStatus varchar(50)
	,@SelectClause varchar(max)

declare tableCursor cursor for
	select 
		Category
		,CategoryOrder
		,PreMeasureInd
		--,ColumnOrder
		,ColumnName
		,ColumnType
		,NullInd
		,ColumnStatus
		,SelectClause
	from #TableDesignFinal
	order by 
		RowNum

OPEN tableCursor

fetch next from tableCursor 
into 
	@Category
	,@CategoryOrder
	,@PreMeasureInd
	--,@ColumnOrder
	,@ColumnName
	,@ColumnType
	,@NullInd
	,@ColumnStatus
	,@SelectClause

while @@FETCH_STATUS = 0
begin

	--write out the Select script (for all fields)
	IF @Category = 'Measures'
		set @selectFields = @selectFields + @SelectClause

	IF @Category = 'Non Measures'
		set @selectFields = @selectFields + '	' + @SelectClause + CHAR(13) + CHAR(10)

	--New Table!
	IF OBJECT_ID (@tableName, N'U') IS NULL 
	BEGIN
		set @tableScript = @tableScript
			+ '[' + @ColumnName + '] ' + @ColumnType + ' ' 
			+ case @NullInd when 0 then 'NULL' when 1 then 'NOT NULL' end 
			+ case when @columnCntr+1 <> @columnTotalCount then ',' else '' end
			+ CHAR(13) + CHAR(10)

			
	END
	--New Columns!
	ELSE IF @columnTotalCount > (@currTableColumnTotalCount-1)	--removing one record for the PK FACT_KEY 
			AND @ColumnStatus = 'New'
	BEGIN
		set @tableScript = @tableScript
		+ '	[' + @ColumnName + '] ' + @ColumnType + ' ' 
		+ case @NullInd when 0 then 'NULL' when 1 then 'NOT NULL' end 
		+ case when @columnCntr+1 <> @columnTotalCount then ',' else '' end
		+ CHAR(13) + CHAR(10)
	END

	set @columnCntr = @columnCntr + 1

	fetch next from tableCursor 
	into 
		@Category
		,@CategoryOrder
		,@PreMeasureInd
		--,@ColumnOrder
		,@ColumnName
		,@ColumnType
		,@NullInd
		,@ColumnStatus
		,@SelectClause

end

close tableCursor
deallocate tableCursor

IF OBJECT_ID (@tableName, N'U') IS NULL --table needs to be created
	BEGIN
		set @tableScript = @tableScript 
		+ 'CONSTRAINT ['+ @tablePKConstraint + '] PRIMARY KEY NONCLUSTERED 
		(
			[' + @tablePKField + '] ASC
		)'
		+ ')'
		+ CHAR(13) + CHAR(10)
		+ CHAR(13) + CHAR(10)
		--add in the Indexes
		+ CHAR(13) + CHAR(10)
END

--set @tableScript = @tableScript

set @indexAdds = @indexAdds + '

--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''PK' + @tableName +''') 
--	ALTER TABLE ' + @tableName + ' ADD CONSTRAINT PK' + @tableName + ' PRIMARY KEY NONCLUSTERED ([INSIGHT_FACT_DAL_ONE_PAGE_TEMP1_KEY] ASC) 

IF EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''CCI_' + @tableName +''') 
	DROP INDEX CCI_' + @tableName + ' ON ' + @tableName + '

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F01_' + @tableName +''') 
	CREATE INDEX X1F01_' + @tableName + ' ON ' + @tableName + '(MONTH_PERIOD_START_DT_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F02_' + @tableName + ''') 
	CREATE INDEX X1F02_' + @tableName + ' ON ' + @tableName + '(YTD_PERIOD_START_DT_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F03_' + @tableName + ''') 
	CREATE INDEX X1F03_' + @tableName + ' ON ' + @tableName + '(PERIOD_END_DT_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F04_' + @tableName + ''') 
	CREATE INDEX X1F04_' + @tableName + ' ON ' + @tableName + '(MEM_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F05_' + @tableName + ''') 
	CREATE INDEX X1F05_' + @tableName + ' ON ' + @tableName + '(BUS_SEG_SHORT_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F06_' + @tableName + ''') 
	CREATE INDEX X1F06_' + @tableName + ' ON ' + @tableName + '(GRP_SUBGRP_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F07_' + @tableName + ''') 
	CREATE INDEX X1F07_' + @tableName + ' ON ' + @tableName + '(PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F08_' + @tableName + ''') 
	CREATE INDEX X1F08_' + @tableName + ' ON ' + @tableName + '(PROV_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F09_' + @tableName + ''') 
	CREATE INDEX X1F09_' + @tableName + ' ON ' + @tableName + '(PCP_ASGN_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F10_' + @tableName + ''') 
	CREATE INDEX X1F10_' + @tableName + ' ON ' + @tableName + '(PCP_ASGN_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F11_' + @tableName + ''') 
	CREATE INDEX X1F11_' + @tableName + ' ON ' + @tableName + '(PCP_ATT_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F12_' + @tableName + ''') 
	CREATE INDEX X1F12_' + @tableName + ' ON ' + @tableName + '(PCP_ATT_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F13_' + @tableName + ''') 
	CREATE INDEX X1F13_' + @tableName + ' ON ' + @tableName + '(PCP_FINAL_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F14_' + @tableName + ''') 
	CREATE INDEX X1F14_' + @tableName + ' ON ' + @tableName + '(PCP_FINAL_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F15_' + @tableName + ''') 
	CREATE INDEX X1F15_' + @tableName + ' ON ' + @tableName + '(PDP_ASGN_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F16_' + @tableName + ''') 
	CREATE INDEX X1F16_' + @tableName + ' ON ' + @tableName + '(PDP_ASGN_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F17_' + @tableName + ''') 
	CREATE INDEX X1F17_' + @tableName + ' ON ' + @tableName + '(PMHP_ASGN_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F18_' + @tableName + ''') 
	CREATE INDEX X1F18_' + @tableName + ' ON ' + @tableName + '(PMHP_ASGN_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F19_' + @tableName + ''') 
	CREATE INDEX X1F19_' + @tableName + ' ON ' + @tableName + '(SUPER_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F20_' + @tableName + ''') 
	CREATE INDEX X1F20_' + @tableName + ' ON ' + @tableName + '(PCP_ASGN_SUPER_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F21_' + @tableName + ''') 
	CREATE INDEX X1F21_' + @tableName + ' ON ' + @tableName + '(PCP_ATT_SUPER_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F22_' + @tableName + ''') 
	CREATE INDEX X1F22_' + @tableName + ' ON ' + @tableName + '(PCP_FINAL_SUPER_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F23_' + @tableName + ''') 
	CREATE INDEX X1F23_' + @tableName + ' ON ' + @tableName + '(PDP_ASGN_SUPER_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F24_' + @tableName + ''') 
	CREATE INDEX X1F24_' + @tableName + ' ON ' + @tableName + '(PMHP_ASGN_SUPER_GRP_PROV_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F25_' + @tableName + ''') 
	CREATE INDEX X1F25_' + @tableName + ' ON ' + @tableName + '(RESULTS_EFF_DT,RESULTS_TERM_DT)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F26_' + @tableName + ''') 
	CREATE INDEX X1F26_' + @tableName + ' ON ' + @tableName + '(IS_CURRENT_IND)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F27_' + @tableName + ''') 
	CREATE INDEX X1F27_' + @tableName + ' ON ' + @tableName + '(PERIOD_QLFR_DT_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F28_' + @tableName + ''') 
	CREATE INDEX X1F28_' + @tableName + ' ON ' + @tableName + '(MED_PROD_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F29_' + @tableName + ''') 
	CREATE INDEX X1F29_' + @tableName + ' ON ' + @tableName + '(PLAN_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F29_' + @tableName + ''') 
	CREATE INDEX X1F29_' + @tableName + ' ON ' + @tableName + '(PLAN_KEY)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F30_' + @tableName + ''') 
	CREATE INDEX X1F30_' + @tableName + ' ON ' + @tableName + '
	(
		[PROV_KEY] ASC,
		[PROV_GRP_PROV_KEY] ASC,
		[PCP_ASGN_PROV_KEY] ASC,
		[PCP_ASGN_GRP_PROV_KEY] ASC,
		[PCP_ATT_PROV_KEY] ASC,
		[PCP_ATT_GRP_PROV_KEY] ASC,
		[PCP_FINAL_PROV_KEY] ASC,
		[PCP_FINAL_GRP_PROV_KEY] ASC,
		[PDP_ASGN_PROV_KEY] ASC,
		[PDP_ASGN_GRP_PROV_KEY] ASC,
		[PMHP_ASGN_PROV_KEY] ASC,
		[PMHP_ASGN_GRP_PROV_KEY] ASC,
		[SUPER_GRP_PROV_KEY] ASC,
		[PCP_ASGN_SUPER_GRP_PROV_KEY] ASC,
		[PCP_FINAL_SUPER_GRP_PROV_KEY] ASC,
		[PDP_ASGN_SUPER_GRP_PROV_KEY] ASC,
		[PMHP_ASGN_SUPER_GRP_PROV_KEY] ASC,
		[PCP_ATT_SUPER_GRP_PROV_KEY] ASC,
		[MONTH_PERIOD_START_DT_KEY] ASC,
		[YTD_PERIOD_START_DT_KEY] ASC,
		[PERIOD_END_DT_KEY] ASC,
		[PERIOD_QLFR_DT_KEY] ASC,
		[MEM_KEY] ASC,
		[PLAN_KEY] ASC,
		[MED_PROD_KEY] ASC,
		[MEDICAID_KEY] ASC,
		[GRP_SUBGRP_KEY] ASC,
		[BUS_SEG_SHORT_KEY] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
			

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F31_' + @tableName + ''') 
	CREATE NONCLUSTERED INDEX X1F31_' + @tableName + ' ON ' + @tableName + '([IS_CURRENT_IND],[RESULTS_TERM_DT],[RESULTS_EFF_DT],[PERIOD_END_DT_KEY],[PERIOD_QLFR_DT_KEY])

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F32_' + @tableName + ''') 
	CREATE INDEX X1F32_' + @tableName + ' ON ' + @tableName + '(MEDICAID_KEY)'


set @indexAdds = @indexAdds
+ CHAR(13) + CHAR(10)
		--foreign keys
		/* --removing FKs so we can use a CCI
		+'
	
		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_MEM_KEY 
			FOREIGN KEY (MEM_KEY)
			REFERENCES MEMBER_DIM(MEM_KEY)
		--

		--ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PROD_KEY 
		--	FOREIGN KEY (MED_PROD_KEY)
		--	REFERENCES PRODUCT_DIM(PROD_KEY)
		--

		--ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PLAN_KEY 
		--	FOREIGN KEY (PLAN_KEY)
		--	REFERENCES PLAN_DIM(PLAN_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_MONTH_PERIOD_START_DT_KEY 
			FOREIGN KEY (MONTH_PERIOD_START_DT_KEY)
			REFERENCES DATE_DIM(DT_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_YTD_PERIOD_START_DT_KEY 
			FOREIGN KEY (YTD_PERIOD_START_DT_KEY)
			REFERENCES DATE_DIM(DT_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PERIOD_END_DT_KEY 
			FOREIGN KEY (PERIOD_END_DT_KEY)
			REFERENCES DATE_DIM(DT_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_BUS_SEG_SHORT_KEY 
			FOREIGN KEY (BUS_SEG_SHORT_KEY)
			REFERENCES BUS_SEG_SHORT_DIM(BUS_SEG_SHORT_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_GRP_SUBGRP_KEY 
			FOREIGN KEY (GRP_SUBGRP_KEY)
			REFERENCES GROUP_SUBGRP_DIM(GRP_SUBGRP_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PROV_KEY 
			FOREIGN KEY (PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PROV_GRP_PROV_KEY 
			FOREIGN KEY (PROV_GRP_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PCP_ASGN_PROV_KEY 
			FOREIGN KEY (PCP_ASGN_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PCP_ASGN_GRP_PROV_KEY 
			FOREIGN KEY (PCP_ASGN_GRP_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PCP_ATT_PROV_KEY 
			FOREIGN KEY (PCP_ATT_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PCP_ATT_GRP_PROV_KEY 
			FOREIGN KEY (PCP_ATT_GRP_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PCP_FINAL_PROV_KEY 
			FOREIGN KEY (PCP_FINAL_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PCP_FINAL_GRP_PROV_KEY 
			FOREIGN KEY (PCP_FINAL_GRP_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PDP_ASGN_PROV_KEY 
			FOREIGN KEY (PDP_ASGN_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PDP_ASGN_GRP_PROV_KEY 
			FOREIGN KEY (PDP_ASGN_GRP_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PMHP_ASGN_PROV_KEY 
			FOREIGN KEY (PMHP_ASGN_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PMHP_ASGN_GRP_PROV_KEY 
			FOREIGN KEY (PMHP_ASGN_GRP_PROV_KEY)
			REFERENCES PROVIDER_DIM(PROV_KEY)
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_SUPER_GRP_PROV_KEY 
			FOREIGN KEY (SUPER_GRP_PROV_KEY)
			REFERENCES [dbo].[PROV_SUPER_GRP_DIM] ([PROV_SUPER_GRP_KEY])
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PCP_ASGN_SUPER_GRP_PROV_KEY 
			FOREIGN KEY (PCP_ASGN_SUPER_GRP_PROV_KEY)
			REFERENCES [dbo].[PROV_SUPER_GRP_DIM] ([PROV_SUPER_GRP_KEY])
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PCP_ATT_SUPER_GRP_PROV_KEY 
			FOREIGN KEY (PCP_ATT_SUPER_GRP_PROV_KEY)
			REFERENCES [dbo].[PROV_SUPER_GRP_DIM] ([PROV_SUPER_GRP_KEY])
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PCP_FINAL_SUPER_GRP_PROV_KEY 
			FOREIGN KEY (PCP_FINAL_SUPER_GRP_PROV_KEY)
			REFERENCES [dbo].[PROV_SUPER_GRP_DIM] ([PROV_SUPER_GRP_KEY])
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PDP_ASGN_SUPER_GRP_PROV_KEY 
			FOREIGN KEY (PDP_ASGN_SUPER_GRP_PROV_KEY)
			REFERENCES [dbo].[PROV_SUPER_GRP_DIM] ([PROV_SUPER_GRP_KEY])
		--

		ALTER TABLE ' + @tableName + ' ADD CONSTRAINT FK_' + @tableName + '_PMHP_ASGN_SUPER_GRP_PROV_KEY 
			FOREIGN KEY (PMHP_ASGN_SUPER_GRP_PROV_KEY)
		   REFERENCES [dbo].[PROV_SUPER_GRP_DIM] ([PROV_SUPER_GRP_KEY])
		--'
		*/
	
	/*
	set @indexDrops = @indexDrops + '
--IF EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''PK' + @tableName +''') 
--	ALTER TABLE ' + @tableName + ' DROP CONSTRAINT PK' + @tableName + '

--IF EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''CCI_' + @tableName +''') 
--		DROP INDEX CCI_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F01_' + @tableName + ''') 
--		DROP INDEX X1F01_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F02_' + @tableName + ''') 
--	DROP INDEX X1F02_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F03_' + @tableName + ''') 
--	DROP INDEX X1F03_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F04_' + @tableName + ''') 
--	DROP INDEX X1F04_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F05_' + @tableName + ''') 
--	DROP INDEX X1F05_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F06_' + @tableName + ''') 
--	DROP INDEX X1F06_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F07_' + @tableName + ''') 
--	DROP INDEX X1F07_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F08_' + @tableName + ''') 
--	DROP INDEX X1F08_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F09_' + @tableName + ''') 
--	DROP INDEX X1F09_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F10_' + @tableName + ''') 
--	DROP INDEX X1F10_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F11_' + @tableName + ''') 
--	DROP INDEX X1F11_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F12_' + @tableName + ''') 
--	DROP INDEX X1F12_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F13_' + @tableName + ''') 
--	DROP INDEX X1F13_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F14_' + @tableName + ''') 
--	DROP INDEX X1F14_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F15_' + @tableName + ''') 
--	DROP INDEX X1F15_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F16_' + @tableName + ''') 
--	DROP INDEX X1F16_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F17_' + @tableName + ''') 
--	DROP INDEX X1F17_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F18_' + @tableName + ''') 
--	DROP INDEX X1F18_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F19_' + @tableName + ''') 
--	DROP INDEX X1F19_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F20_' + @tableName + ''') 
--	DROP INDEX X1F20_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F21_' + @tableName + ''') 
--	DROP INDEX X1F21_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F22_' + @tableName + ''') 
--	DROP INDEX X1F22_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F23_' + @tableName + ''') 
--	DROP INDEX X1F23_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F24_' + @tableName + ''') 
--	DROP INDEX X1F24_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F25_' + @tableName + ''') 
--	DROP INDEX X1F25_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F26_' + @tableName + ''') 
--	DROP INDEX X1F26_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F27_' + @tableName + ''') 
--	DROP INDEX X1F27_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F28_' + @tableName + ''') 
--	DROP INDEX X1F28_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F29_' + @tableName + ''') 
--	DROP INDEX X1F29_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F30_' + @tableName + ''') 
--	DROP INDEX X1F30_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F31_' + @tableName + ''') 
--	DROP INDEX X1F31_' + @tableName + ' ON ' + @tableName + '

--IF  EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F32_' + @tableName + ''') 
--	DROP INDEX X1F32_' + @tableName + ' ON ' + @tableName + ''
+ CHAR(13) + CHAR(10)
*/
--Copy Table Script and make one for the Archive Table
declare @tableArchiveScript varchar(max)
set @tableArchiveScript = (select replace(@tableScript,@tableName,@tableArchiveName))	--change table name 
set @tableArchiveScript = (select replace(@tableArchiveScript,@tablePKConstraint,@tablePKConstraintArchive))	--change PK
set @tableArchiveScript = (select replace(@tableArchiveScript,'IDENTITY(1,1)',''))	--remove identity
set @tableArchiveScript = (select replace(@tableArchiveScript,'_ARCHIVE_KEY','_KEY'))	--change this back

--set @tableArchiveScript = (select replace(@indexAdds,@tableName,@tableArchiveName))
--set @tableArchiveScript = (select replace(@indexAdds,@tablePKConstraint,@tablePKConstraintArchive))	--change PK
 

--print @tableScript

--print @tableArchiveScript

/*********************************************************************************************************
END Finalize Table Design Order and script the Create or Alter Statement
*********************************************************************************************************/


/*********************************************************************************************************
Stitch the Dynamic Sql Query together
*********************************************************************************************************/

--Param Declarations
set @script = @script +
'--Param Declaration'
+ CHAR(13) + CHAR(10)
+ 'declare @periodStartDateRangeBegin datetime
	,@periodStartDateRangeEnd datetime
	--,@periodQualDate datetime
	,@periodStartDateRangeBeginYYYYMMDD varchar(8)
	,@periodStartDateRangeEndYYYYMMDD varchar(8)
	--,@periodQualDateYYYYMMDD varchar(8)
	,@currentDate datetime
	,@tableName varchar(50)
	,@periodQualDateMin int'

+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+ 'set @periodStartDateRangeBegin = '''
+ convert(varchar,@periodStartDateRangeBegin,101)
+ ''''
+ CHAR(13) + CHAR(10)
+ 'set @periodStartDateRangeEnd = '''
+ convert(varchar,@periodStartDateRangeEnd,101)
+ ''''
--+ CHAR(13) + CHAR(10)
--+ 'set @periodQualDate = '''
--+ convert(varchar,@periodQualDate,101)
--+ ''''

+ CHAR(13) + CHAR(10)
+ 'set @periodStartDateRangeBeginYYYYMMDD = '''
+ @periodStartDateRangeBeginYYYYMMDD
+ ''''

+ CHAR(13) + CHAR(10)
+ 'set @periodStartDateRangeEndYYYYMMDD = '''
+ @periodStartDateRangeEndYYYYMMDD
+ ''''

--+ CHAR(13) + CHAR(10)
--+ 'set @periodQualDateYYYYMMDD = '''
--+ @periodQualDateYYYYMMDD
--+ ''''

+ CHAR(13) + CHAR(10)
+ 'set @tableName = '''
+ @tableName
+ ''''

+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

--table drops
set @script = @script +
'--table drops
drop table if exists HPXR_STAGE.stage.INSIGHT_FACT_KEY_ATTRIBS
drop table if exists HPXR_STAGE.stage.DAL_MEM_RESULTS
drop table if exists HPXR_STAGE.stage.DAL_PERIOD_DATES
drop table if exists HPXR_STAGE.stage.DAL_PERIOD_DATES_MIN
drop table if exists HPXR_STAGE.stage.DAL_PERIOD_QLF_DATE_MIN'
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

--target table creation\update
--set @script = @script + @tableScript
--+ CHAR(13) + CHAR(10)
--+ CHAR(13) + CHAR(10)

--index drops
set @script = @script + @indexDrops
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

--archive table creation\update
--set @script = @script + @tableArchiveScript
--+ CHAR(13) + CHAR(10)
--+ CHAR(13) + CHAR(10)


set @script = @script +
'--pull the fields we need to join on and pull the results for all insights we will pivot on
select 
	i.INSIGHT_FACT_KEY
	,i.INSIGHT_KEY
	,id.INSIGHT_DEF_SRCKEY
	,id.INSIGHT_INSTANCE_SRCKEY
	,id.INSIGHT_NAME_SHORT
	,id.INSIGHT_NAME
	,id.PERIOD_DT_NAME
	,id.PERIOD_QLFR_DT_NAME
	,i.REPORT_YEARMO
	,i.PERIOD_START_DT_KEY
	,i.PERIOD_END_DT_KEY
	,i.PERIOD_QLFR_DT_KEY
	,provatt.INSIGHT_PROV_ATT_KEY
	,perd.PERIOD_CD
	,mematt.INSIGHT_MEM_ATT_KEY
	,i.RESULT_NUM
	,i.RESULT_DEN
	,i.RESULT_TEXT
	,i.RESULT_DATE
	,i.RESULT_NBR	--since results can be differnt we will need to use the insight def metadata to determine which field to pull
	,id.DAL_DEFAULT_VALUE
	,bs.BUS_SEG_1
	,g.AREA_CD
	,endDate.DATE_VALUE as PERIOD_END_DT
INTO HPXR_STAGE.stage.DAL_MEM_RESULTS
from INSIGHT_FACT i
	join INSIGHT_DIM id
		on i.INSIGHT_KEY = id.INSIGHT_KEY
	join DATE_DIM startDate
		on i.PERIOD_START_DT_KEY = startDate.DT_KEY
	join DATE_DIM endDate
		on i.PERIOD_END_DT_KEY = endDate.DT_KEY
	join DATE_DIM pQualDate
		on i.PERIOD_QLFR_DT_KEY = pQualDate.DT_KEY
	join INSIGHT_RUN_DIM run
		on i.INSIGHT_RUN_KEY = run.INSIGHT_RUN_KEY
	join PERIOD_DIM perd
		on i.PERIOD_KEY = perd.PERIOD_KEY
	join INSIGHT_MEM_ATT_DIM mematt
		on i.INSIGHT_MEM_ATT_KEY = mematt.INSIGHT_MEM_ATT_KEY
		and mematt.IS_CURRENT_IND = ''Y''
			join BUS_SEG_SHORT_DIM bs
				on mematt.BUS_SEG_SHORT_KEY = bs.BUS_SEG_SHORT_KEY
			join GROUP_SUBGRP_DIM g
				on mematt.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join INSIGHT_PROV_ATT_DIM provatt
		on i.INSIGHT_PROV_ATT_KEY = provatt.INSIGHT_PROV_ATT_KEY
		and provatt.IS_CURRENT_IND = ''Y''
	--left join HPXR_STAGE.stage.INSIGHT_TARGET tgt
	--	on id.INSIGHT_NAME_SHORT = tgt.[INSIGHT_NAME_SHORT_MLTPLR]
	--	and bs.BUS_SEG_1 = tgt.BUS_SEG_1
	--	and g.AREA_CD = tgt.STATE_CD
	--	and endDate.DATE_VALUE between tgt.EFF_DATE and TERM_DATE
where
	endDate.DATE_VALUE between @periodStartDateRangeBegin and @periodStartDateRangeEnd
	and
	run.IND_MAX_PRD_QLFR_DT = ''Y''
	and
	--pQualDate.DATE_VALUE  IN(''1753-01-01 00:00:00.000'',@periodQualDate)	--No Qualifier Date
	--and
	id.INSIGHT_KEY in
	('
	+ CHAR(13) + CHAR(10)
	+ 
	@InsightIncludesFlat

		--1	--Medical Member Month Exposure
		--,2	--Rx Member Month Exposure
		--,3	--Medical Member Count - Any Day
		--,4	--Rx Member Count - Any Day
		--,76	--Medical Member Count - Last Day Of Month
		--,77	--Rx Member Count - Last Day Of Month
		--,78	--HEDIS Quality Gaps Percentage
	+
	+ 
'	)
	and
	id.MEM_LVL = ''Member''
	and
	id.PROV_LVL = ''NA''
	and
	id.PROVIDER_ROLE = ''NA''
	and
	i.IS_CURRENT_IND = ''Y''	--What''s this? If a measure is rerun or reattributed the most curent version will be a Y, older version an N. This is for history tracking.
	--and
	--run.IND_MAX_PRD_QLFR_DT = ''Y'''	--we are passing in the period qualifer date as a param so don't need this (using this can throw things off when loading data
	+ CHAR(13) + CHAR(10)
	+ CHAR(13) + CHAR(10)
	+'Create Clustered Index DAL_MEM_RESULTS_Index1 on HPXR_STAGE.stage.DAL_MEM_RESULTS(INSIGHT_DEF_SRCKEY,INSIGHT_INSTANCE_SRCKEY)'
	+ CHAR(13) + CHAR(10)
	+'Create nonClustered Index DAL_MEM_RESULTS_Index2 on HPXR_STAGE.stage.DAL_MEM_RESULTS(INSIGHT_MEM_ATT_KEY,INSIGHT_PROV_ATT_KEY,PERIOD_END_DT_KEY)'
	+ CHAR(13) + CHAR(10)
	+'Create nonClustered Index DAL_MEM_RESULTS_Index3 on HPXR_STAGE.stage.DAL_MEM_RESULTS(INSIGHT_DEF_SRCKEY,INSIGHT_INSTANCE_SRCKEY,INSIGHT_MEM_ATT_KEY,INSIGHT_PROV_ATT_KEY,PERIOD_END_DT_KEY,PERIOD_QLFR_DT_NAME,PERIOD_QLFR_DT_KEY)'

set @script = @script 
+ '--find max insight reocrd by member and report yearmo to pull ensure we pull all members in set (may be able to change to pull from INSIGHT_MEM_ATT_DIM
select 
	INSIGHT_MEM_ATT_KEY
	,REPORT_YEARMO
	--,max(i.PERIOD_QLFR_DT_KEY) as MAX_PERIOD_QLFR_DT_KEY
	,max(INSIGHT_FACT_KEY) as MAX_INSIGHT_FACT_KEY	--pull the most recently entered record (we will pull PCP assignments, Group, etc from here)
INTO HPXR_STAGE.stage.INSIGHT_FACT_KEY_ATTRIBS
from HPXR_STAGE.stage.DAL_MEM_RESULTS
group by
	INSIGHT_MEM_ATT_KEY
	,REPORT_YEARMO'
 + CHAR(13) + CHAR(10)
 + CHAR(13) + CHAR(10)

 

 set @script = @script 
 +' --pull the appropriate period dates for each span/period type
select 
	REPORT_YEARMO
	,PERIOD_START_DT_KEY
	,PERIOD_END_DT_KEY
	,PERIOD_QLFR_DT_KEY
	,PERIOD_CD
	,count(*) as RecordCnt
INTO HPXR_STAGE.stage.DAL_PERIOD_DATES
from HPXR_STAGE.stage.DAL_MEM_RESULTS
group by
	REPORT_YEARMO
	,PERIOD_START_DT_KEY
	,PERIOD_END_DT_KEY
	,PERIOD_QLFR_DT_KEY
	,PERIOD_CD'
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+
'select 
	PERIOD_CD
	,REPORT_YEARMO
	,PERIOD_END_DT_KEY
	--,PERIOD_QLFR_DT_KEY
	,min(PERIOD_START_DT_KEY) as PERIOD_START_DT_KEY
INTO HPXR_STAGE.stage.DAL_PERIOD_DATES_MIN
from HPXR_STAGE.stage.DAL_PERIOD_DATES 
group by 
	PERIOD_CD
	,REPORT_YEARMO
	,PERIOD_END_DT_KEY
	--,PERIOD_QLFR_DT_KEY'
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+
'select 
	PERIOD_END_DT_KEY
	--,PERIOD_QLFR_DT_KEY
	,min(PERIOD_QLFR_DT_KEY) as PERIOD_QLFR_DT_KEY
INTO HPXR_STAGE.stage.DAL_PERIOD_QLF_DATE_MIN
from HPXR_STAGE.stage.DAL_PERIOD_DATES 
where PERIOD_QLFR_DT_KEY <> 0
group by 
	PERIOD_END_DT_KEY
	--,PERIOD_QLFR_DT_KEY'
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

--pull the approriate Period Qualifer Dates (since these coudl be different based on various history reqs we are going to pull the non 0 MIN
--set @script = @script +
--' select @periodQualDateMin = min(PERIOD_QLFR_DT_KEY) from HPXR_STAGE.stage.DAL_MEM_RESULTS where PERIOD_QLFR_DT_KEY <> 0'
--+ CHAR(13) + CHAR(10)
--+ CHAR(13) + CHAR(10)

+ '--flatten out results
INSERT INTO HPXR.dbo.' + @tableName
+ CHAR(13) + CHAR(10)
+ 'select'
+ CHAR(13) + CHAR(10)
+ @selectFields
--Post Insight Measures fields (added after DAL first created)
+ CHAR(13) + CHAR(10)
+'from HPXR_STAGE.stage.INSIGHT_FACT_KEY_ATTRIBS attrib
	join INSIGHT_FACT i
		on attrib.MAX_INSIGHT_FACT_KEY = i.INSIGHT_FACT_KEY
			
	join INSIGHT_MEM_ATT_DIM mematt
		on i.INSIGHT_MEM_ATT_KEY = mematt.INSIGHT_MEM_ATT_KEY
		and mematt.IS_CURRENT_IND = ''Y''

		join GROUP_SUBGRP_DIM g
			on mematt.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY

		join BUS_SEG_SHORT_DIM bs
			on mematt.BUS_SEG_SHORT_KEY = bs.BUS_SEG_SHORT_KEY

	join INSIGHT_PROV_ATT_DIM provatt
		on i.INSIGHT_PROV_ATT_KEY = provatt.INSIGHT_PROV_ATT_KEY
		and provatt.IS_CURRENT_IND = ''Y''

	left join HPXR_STAGE.stage.DAL_PERIOD_DATES_MIN periodDatesYTD
		on i.PERIOD_END_DT_KEY = periodDatesYTD.PERIOD_END_DT_KEY
		and periodDatesYTD.PERIOD_CD = ''YTD - Month End''
	left join HPXR_STAGE.stage.DAL_PERIOD_DATES_MIN periodDatesMonth
		on i.PERIOD_END_DT_KEY = periodDatesMonth.PERIOD_END_DT_KEY
		and periodDatesMonth.PERIOD_CD = ''Month''
	left join HPXR_STAGE.stage.DAL_PERIOD_QLF_DATE_MIN periodQlfrDate
		on i.PERIOD_END_DT_KEY = periodQlfrDate.PERIOD_END_DT_KEY'
	
+ CHAR(13) + CHAR(10) 
+ @joins
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+ @indexAdds
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+ 'set @currentDate = getdate()'
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+ 'Update HPXR.dbo.' + @tableName
+ CHAR(13) + CHAR(10)
+ 'SET RESULTS_EFF_DT = @currentDate
where RESULTS_EFF_DT = ''01/01/1900'''
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

+
'UPDATE UpdateMe
set RESULTS_TERM_DT = dateadd(ms,-3,@currentDate)
	,IS_CURRENT_IND = ''N''
FROM ' + @tableName + ' UpdateMe
	join ' + @tableName + ' MostRecentLoad
		on UpdateMe.[PERIOD_END_DT_KEY] = MostRecentLoad.[PERIOD_END_DT_KEY]
		and	UpdateMe.[PERIOD_QLFR_DT_KEY] = MostRecentLoad.[PERIOD_QLFR_DT_KEY]
		and UpdateMe.[RESULTS_EFF_DT] < MostRecentLoad.[RESULTS_EFF_DT]
where
	UpdateMe.IS_CURRENT_IND = ''Y''	--record still marked as current
	and 
	@currentDate between UpdateMe.RESULTS_EFF_DT and UpdateMe.RESULTS_TERM_DT	--record that is still active
	and
	MostRecentLoad.RESULTS_EFF_DT = @currentDate	--compare to the data most recently loaded'
	
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+
'UPDATE UpdateMe
set MAX_PRD_QLFR_DT_IND = ''N''
FROM ' + @tableName + ' UpdateMe
	join ' + @tableName + ' MostRecentLoad
		on UpdateMe.[PERIOD_END_DT_KEY] = MostRecentLoad.[PERIOD_END_DT_KEY]
		and	UpdateMe.[PERIOD_QLFR_DT_KEY] < MostRecentLoad.[PERIOD_QLFR_DT_KEY]
		
where
	MostRecentLoad.RESULTS_EFF_DT = @currentDate	--compare to the data most recently loaded
	and 
	UpdateMe.MAX_PRD_QLFR_DT_IND = ''Y''	--record still marked as current'
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

--Copy Records that need to be Archived to Archive table
+
'INSERT INTO HPXR.dbo.' + @tableArchiveName
+ CHAR(13) + CHAR(10)
+ 'select * from HPXR.dbo.' + @tableName
+ CHAR(13) + CHAR(10)
+ 'where IS_CURRENT_IND = ''N'''
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

--Delete Archived Records from Non Archive table
+ 'DELETE HPXR.dbo.' + @tableName
+ CHAR(13) + CHAR(10)
+ 'where IS_CURRENT_IND = ''N'''
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

-- add CCI indexes (slows down insertes a lot so we want to drop and recreate

+ '--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''CCI_' + @tableName + ''')
	--CREATE CLUSTERED COLUMNSTORE INDEX CCI_' + @tableName + ' ON ' + @tableName + '
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''CCI_' + @tableName + '_ARCHIVE'')
	--CREATE CLUSTERED COLUMNSTORE INDEX CCI_' + @tableName + '_ARCHIVE ON ' + @tableName + '_ARCHIVE'

+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)


--+ 'select * from HPXR_STAGE.stage.DAL_MEM_RESULTS where MEM_KEY = 18820056'
--+ CHAR(13) + CHAR(10)
--+ CHAR(13) + CHAR(10)

/*********************************************************************************************************
END Stitch the Dynamic Sql Query together
*********************************************************************************************************/
--print @script
--Call the DDL Scripts
execute(@tableScript)
execute(@tableArchiveScript)

--Call the Dynamic SQL Script
execute(@script)
  --  RETURN 

--Finalize and Insert the Log
declare @runDateEnd datetime
set @runDateEnd = getdate()

set @log = @log + 'End DateTime = ' + convert(varchar(10), @runDateEnd,101) + ' ' + convert(varchar(12), @runDateEnd,114)
+ CHAR(13) + CHAR(10)

set @log = @log + 'DDL Script:'
	+ CHAR(13) + CHAR(10)
	+ CHAR(13) + CHAR(10)
	+ @tableScript
	+ CHAR(13) + CHAR(10)
	+ CHAR(13) + CHAR(10)
	+ @tableArchiveScript
	+ CHAR(13) + CHAR(10)
	+ CHAR(13) + CHAR(10)


set @log = @log + 'Final Script:'
	+ CHAR(13) + CHAR(10)
	+ CHAR(13) + CHAR(10)
	+ @script
	+ CHAR(13) + CHAR(10)
	+ CHAR(13) + CHAR(10)


--Populate Log
INSERT INTO HPXR_STAGE.[stage].[INSIGHT_DAL_RUN]
select @runDateStart
	,@runDateEnd
	,@log

print @log

END
GO


