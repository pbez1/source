USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spInsightDALCreation]    Script Date: 1/28/2019 11:38:38 AM ******/
DROP PROCEDURE IF EXISTS [dbo].[spInsightDALCreation]
GO

/****** Object:  StoredProcedure [dbo].[spInsightDALCreation]    Script Date: 1/28/2019 11:38:38 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[spInsightDALCreation]  
	@periodStartDateRangeBegin datetime
	,@periodStartDateRangeEnd datetime
	,@tableName varchar(50)
	,@memberLevel varchar(30)
	,@providerLevel varchar(30)
	,@providerRole varchar(50)

AS
--exec spInsightDALCreation '8/1/2018','7/31/2019','INSIGHT_FACT_DAL_IP_MEMBER','Member','NA','NA'

-- ============================================================================
-- Name:    spInsightDALCreation.SQL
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
-- 2019-03-08	James Hanson	Modifications from old Sproc to pull in additional infomration: targets, period names, etc. Also, we are now truncating and reloading the data each month - history can be reviewed by going back to INSIGHT_FACT
-- 2019-08-20	James Hanson	Adding in logic to delete and load the date range passed in... this way we don't have to reload the full table each time
--
-- ============================================================================


BEGIN
    SET NOCOUNT ON


/*********************************************************************************************************
Parameter Inits and Table Management
*********************************************************************************************************/
declare @log varchar(max)
	,@runDateStart datetime

set @log = ''
set @runDateStart  = getdate()

declare 
	@script varchar(max)
	,@indexAdds varchar(max)
	,@indexDrops varchar(max)
	,@tableScript varchar(max)

set @script = 'USE HPXR' + CHAR(13) + CHAR(10)
set @indexAdds = 'USE HPXR' + CHAR(13) + CHAR(10)
set @indexDrops = 'USE HPXR' + CHAR(13) + CHAR(10)
set @tableScript = 'USE HPXR' + CHAR(13) + CHAR(10)


--this is where you can find the secret donkey =>^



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
		--@periodStartDateRangeBeginAggregate datetime
		@periodStartDateRangeBeginYYYYMMDD varchar(8)
		--,@periodStartDateRangeBeginAggregateYYYYMMDD varchar(8)
		,@periodStartDateRangeEndYYYYMMDD varchar(8)
		--,@periodQualDateYYYYMMDD varchar(8)
		--,@tableName varchar(50)
		--,@tableArchiveName varchar(58)
		,@tablePKField varchar(54)
		,@tablePKConstraint varchar(52)
		--,@tablePKConstraintArchive varchar(52)
		--,@PERIOD_AGG_CALC_NUM_MAX int
		--,@PERIOD_CD_AGG_CALC_NUM_MAX varchar(25)



--set @periodStartDateRangeBegin = '5/1/2017'
--set @periodStartDateRangeEnd = '6/30/2017'
--set @periodQualDate = '6/30/2017'
--set @tableName = 'INSIGHT_FACT_DAL_TEST_4_3'

set @periodStartDateRangeBeginYYYYMMDD = CONVERT(varchar(8),@periodStartDateRangeBegin,112)
set @periodStartDateRangeEndYYYYMMDD = CONVERT(varchar(8),@periodStartDateRangeEnd,112)

set @tablePKField = @tableName + '_KEY'
set @tablePKConstraint = 'PK' + @tableName

--Prepare Calcd Table Design Temp Table

--Create #DateParts Table to store DatePart Ranking
drop table if exists #DateParts

select 1 as DatePartRank, 'Year' as DatePartValue INTO #DateParts UNION
select 2 as DatePartRank, 'Quarter' as DatePartValue UNION
select 3 as DatePartRank, 'Month' as DatePartValue UNION
select 4 as DatePartRank, 'Week' as DatePartValue UNION
select 5 as DatePartRank, 'Day' as DatePartValue
	

--table to store targets (only wnat to include once)
create table #TargetsAdded
(
	INSIGHT_DEF_SRCKEY int
	,INSIGHT_INSTANCE_SRCKEY int

)

--Prepare Calcd Table Design Temp Table
create table #TableDesignCalcd
(
	ColumnOrder int identity (1,1)
	,Category varchar(20)
	,CategoryOrder int
	,PreMeasureInd bit
	,JoinNumber int
	,InsightNameShort varchar(250)
	,ResultField varchar(250)
	,ColumnName varchar(250)
	,ColumnType varchar(50)
	,NullInd	bit
	,SelectClause varchar(max)
	,SelectColumn varchar(max)
	,INSIGHT_DEF_SRCKEY bigint
	,INSIGHT_INSTANCE_SRCKEY bigint
)

--Pop Calcd Table Design Temp Table with default\known fields
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'REPORT_YEARMO', 'int', 0					, 'InsightMeasuresDate.REPORT_YEARMO','REPORT_YEARMO',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PERIOD_END_DT_KEY', 'int', 0				, ',mermatt.MEM_DT_KEY',',PERIOD_END_DT_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'MIN_PERIOD_QLFR_DT_KEY', 'int',1				, ',InsightMeasuresDate.MIN_PERIOD_QLFR_DT_KEY',',MIN_PERIOD_QLFR_DT_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'MAX_PERIOD_QLFR_DT_KEY', 'int',1			, ',InsightMeasuresDate.MAX_PERIOD_QLFR_DT_KEY',',MAX_PERIOD_QLFR_DT_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'INSIGHT_MEM_ATT_KEY', 'bigint', 0				, ',mermatt.INSIGHT_MEM_ATT_KEY',',INSIGHT_MEM_ATT_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'INSIGHT_PROV_ATT_KEY', 'bigint', 0			, ',provatt.INSIGHT_PROV_ATT_KEY',',INSIGHT_PROV_ATT_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PROV_KEY', 'int', 0						, ',provatt.PROV_KEY',',PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PROV_GRP_PROV_KEY', 'int', 0				, ',provatt.PROV_GRP_PROV_KEY',',PROV_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'SUPER_GRP_PROV_KEY', 'bigint', 0				, ',provatt.SUPER_GRP_PROV_KEY',',SUPER_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'MEM_KEY', 'int', 0							, ',mermatt.MEM_KEY',',MEM_KEY',null,null
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'MED_PROD_KEY', 'int', 0					, ',mermatt.MED_PROD_KEY',',MED_PROD_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PLAN_KEY', 'int', 0						, ',mermatt.PLAN_KEY',',PLAN_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'GRP_SUBGRP_KEY', 'int', 0					, ',mermatt.GRP_SUBGRP_KEY',',GRP_SUBGRP_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'BUS_SEG_SHORT_KEY', 'bigint', 0			, ',mermatt.BUS_SEG_SHORT_KEY',',BUS_SEG_SHORT_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'MEDICAID_KEY', 'int', 0					, ',mermatt.MEDICAID_KEY',',MEDICAID_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PCP_ASGN_PROV_KEY', 'int', 0				, ',mermatt.PCP_ASGN_PROV_KEY',',PCP_ASGN_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PCP_ASGN_GRP_PROV_KEY', 'int', 0			, ',mermatt.PCP_ASGN_GRP_PROV_KEY',',PCP_ASGN_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PCP_ASGN_SUPER_GRP_PROV_KEY', 'int', 0		, ',mermatt.PCP_ASGN_SUPER_GRP_PROV_KEY',',PCP_ASGN_SUPER_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PCP_ATT_PROV_KEY', 'int', 0				, ',mermatt.PCP_ATT_PROV_KEY',',PCP_ATT_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PCP_ATT_GRP_PROV_KEY', 'int', 0			, ',mermatt.PCP_ATT_GRP_PROV_KEY',',PCP_ATT_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PCP_ATT_SUPER_GRP_PROV_KEY', 'int', 0		, ',mermatt.PCP_ATT_SUPER_GRP_PROV_KEY',',PCP_ATT_SUPER_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PCP_FINAL_PROV_KEY', 'int', 0				, ',mermatt.PCP_FINAL_PROV_KEY',',PCP_FINAL_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PCP_FINAL_GRP_PROV_KEY', 'int', 0			, ',mermatt.PCP_FINAL_GRP_PROV_KEY',',PCP_FINAL_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PCP_FINAL_SUPER_GRP_PROV_KEY', 'int', 0	, ',mermatt.PCP_FINAL_SUPER_GRP_PROV_KEY',',PCP_FINAL_SUPER_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PDP_ASGN_PROV_KEY', 'int', 0				, ',mermatt.PDP_ASGN_PROV_KEY',',PDP_ASGN_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PDP_ASGN_GRP_PROV_KEY', 'int', 0			, ',mermatt.PDP_ASGN_GRP_PROV_KEY',',PDP_ASGN_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PDP_ASGN_SUPER_GRP_PROV_KEY', 'int', 0		, ',mermatt.PDP_ASGN_SUPER_GRP_PROV_KEY',',PDP_ASGN_SUPER_GRP_PROV_KEY',null,null INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PMHP_ASGN_PROV_KEY', 'int', 0				, ',mermatt.PMHP_ASGN_PROV_KEY',',PMHP_ASGN_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PMHP_ASGN_GRP_PROV_KEY', 'int', 0			, ',mermatt.PMHP_ASGN_GRP_PROV_KEY',',PMHP_ASGN_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'PMHP_ASGN_SUPER_GRP_PROV_KEY', 'int', 0	, ',mermatt.PMHP_ASGN_SUPER_GRP_PROV_KEY',',PMHP_ASGN_SUPER_GRP_PROV_KEY',null,null 
INSERT INTO #TableDesignCalcd
	select 'Non Measures', 1, 1,null,'','', 'MAX_PRD_QLFR_DT_IND', 'char(1)', 0			, ',''Y''',',MAX_PRD_QLFR_DT_IND',null,null 
INSERT INTO #TableDesignCalcd	
	select 'Non Measures', 1, 1,null,'','', 'IS_CURRENT_IND', 'char(1)', 0				, ',''Y''',',IS_CURRENT_IND',null,null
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
	,PERIOD_CD
	--,PERIOD_AGG_CALC_IND
	--,PERIOD_AGG_CALC_NUM
	--,PERIOD_CD_AGG_CALC_NUM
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
	and
	getdate() between dal.EFF_DATE and dal.TERM_DATE


--Determine the max look back range for measures that aggregate lower datepart measures
--this will be set in the dynamic sql code later in this sproc
--select
--	@PERIOD_AGG_CALC_NUM_MAX = PERIOD_AGG_CALC_NUM
--	,@PERIOD_CD_AGG_CALC_NUM_MAX = PERIOD_CD_AGG_CALC_NUM
--from
--(
--	select 
--		RANK() OVER (ORDER BY DatePartValue asc, PERIOD_AGG_CALC_NUM desc) as MaxDatePart
--		,PERIOD_AGG_CALC_NUM
--		,PERIOD_CD_AGG_CALC_NUM
--	from #INSIGHTS_INCLUDE i
--		join #DateParts dp
--			on i.PERIOD_CD_AGG_CALC_NUM = dp.DatePartValue
--	where PERIOD_AGG_CALC_IND = 'Y'
--) foo
--where MaxDatePart = 1

----Flatten List
--declare @InsightIncludesFlat varchar(max)
--set @InsightIncludesFlat = 
--(	
--	select STUFF((
--			select '		,' 
--				+ convert(varchar(100),INSIGHT_KEY) 
--				+ '	--' 
--					+ 'INSIGHT_DEF_SRCKEY = ' + convert(varchar(100),INSIGHT_DEF_SRCKEY) 
--					+ ', '
--					+ 'INSIGHT_INSTANCE_SRCKEY = ' + convert(varchar(100),INSIGHT_INSTANCE_SRCKEY) 
--					+ ', '
--				+ replace(INSIGHT_NAME,'''','''''') 
--				+ CHAR(13) + CHAR(10)
--			from #INSIGHTS_INCLUDE
--			FOR XML PATH(''), type
--        ).value('.', 'nvarchar(max)'
--		),3, 1, '')			 as InsightIncludesFlat
--)

--Flatten List
declare @InsightIncludesFlat varchar(max)
set @InsightIncludesFlat = 
(	
	select STUFF((
			select 
				'		OR'
				+ CHAR(13) + CHAR(10)
				+ '		(' 
				--+ convert(varchar(100),INSIGHT_KEY) 

				+ 'INSIGHT_DEF_SRCKEY = ' + convert(varchar(100),INSIGHT_DEF_SRCKEY) 
				+ ' AND '
				+ 'INSIGHT_INSTANCE_SRCKEY = ' + convert(varchar(100),INSIGHT_INSTANCE_SRCKEY) 
				+ ' AND '
				+ 'perd.PERIOD_CD = ''' + convert(varchar(25),PERIOD_CD) + ''''
				+ ')'
				+ '	--'
				+ replace(INSIGHT_NAME,'''','''''') 
				+ CHAR(13) + CHAR(10)
			from #INSIGHTS_INCLUDE
			--where PERIOD_AGG_CALC_IND <> 'Y'
			FOR XML PATH(''), type
        ).value('.', 'nvarchar(max)'
		),1, 4, '')			 as InsightIncludesFlat
)


--print @InsightIncludesFlat

--set @log = @log + 'Flattened List of Insights to Include: ' 
--+ CHAR(13) + CHAR(10)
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
	,@insertColumns varchar(max)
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
	,@PERIOD_CD varchar(25)
	,@INSIGHT_NAME_SHORT_DAL varchar(150)
	--,@PERIOD_AGG_CALC_IND char(1)
	--,@PERIOD_AGG_CALC_NUM int
	--,@PERIOD_CD_AGG_CALC_NUM varchar(25)
	--,@INSIGHT_NAME_SHORT_MLTPLR varchar(100)
	--,@tgtJoins varchar(max)

set @joins = ''
set @selectFields = ''
set @insertColumns = ''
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
		,PERIOD_CD
		--,PERIOD_AGG_CALC_IND
		--,PERIOD_AGG_CALC_NUM
		--,PERIOD_CD_AGG_CALC_NUM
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
	,@PERIOD_CD
	--,@PERIOD_AGG_CALC_IND
	--,@PERIOD_AGG_CALC_NUM
	--,@PERIOD_CD_AGG_CALC_NUM
	--,@INSIGHT_NAME_SHORT_MLTPLR

while @@FETCH_STATUS = 0
begin

	--IF @PERIOD_AGG_CALC_IND <> 'Y'
	--BEGIN
		set @joins = @joins +
		'	left join InsightMeasures s' + convert(varchar,@cntr)
		+ CHAR(13) + CHAR(10)
		+'		on'
		+' s' + convert(varchar,@cntr) + '.INSIGHT_DEF_SRCKEY = ' + convert(varchar,@INSIGHT_DEF_SRCKEY)
		+ CHAR(13) + CHAR(10)
		+ '			and s' + convert(varchar,@cntr) + '.INSIGHT_INSTANCE_SRCKEY = ' + convert(varchar,@INSIGHT_INSTANCE_SRCKEY)
		+ '
			and mermatt.INSIGHT_MEM_ATT_KEY = s' + convert(varchar,@cntr) + '.INSIGHT_MEM_ATT_KEY
			and provatt.INSIGHT_PROV_ATT_KEY = s' + convert(varchar,@cntr) + '.INSIGHT_PROV_ATT_KEY
			and mermatt.MEM_DT_KEY = s' + convert(varchar,@cntr) + '.PERIOD_END_DT_KEY
			and provatt.PROV_DT_KEY = s' + convert(varchar,@cntr) + '.PERIOD_END_DT_KEY
			and s' + convert(varchar,@cntr) + '.PERIOD_CD = ''' + @PERIOD_CD + ''''

		+ CHAR(13) + CHAR(10)
	--END

	--IF @PERIOD_AGG_CALC_IND = 'Y'
	--BEGIN

	--	set @joins = @joins +
	--	'	left join
	--(
	--	select
	--		MEM_KEY
	--		,PROV_KEY
	--		,PROV_LVL_KEY
	--		,PERIOD_END_DT_KEY
	--		,INSIGHT_KEY
	--		,-1 as INSIGHT_FACT_KEY
	--		,'
	--	+ case when @RESULT_NUM_NAME <> '' then 'sum(RESULT_NUM)' else '' end
	--	+ case when @RESULT_DEN_NAME <> '' then 'sum(RESULT_NUM)' else '' end
	--	+ case when @RESULT_NBR_NAME <> '' then 'sum(RESULT_NBR)' else '' end
	--	+ ' OVER (PARTITION BY MEM_KEY,PROV_KEY,PROV_LVL_KEY ORDER BY PERIOD_END_DT_KEY ROWS ' + convert(varchar(255),@PERIOD_AGG_CALC_NUM-1) + ' PRECEDING) '
	--	+ case when @RESULT_NUM_NAME <> '' then 'as RESULT_NUM' + CHAR(13) + CHAR(10) else '' end
	--	+ case when @RESULT_DEN_NAME <> '' then 'as RESULT_DEN' + CHAR(13) + CHAR(10) else '' end
	--	+ case when @RESULT_NBR_NAME <> '' then 'as RESULT_NBR' + CHAR(13) + CHAR(10) else '' end
	--	+ CHAR(13) + CHAR(10)
	--	+ '		from InsightMeasures s' + convert(varchar,@cntr)
	--	+ CHAR(13) + CHAR(10)
	--	+ '		where'
	--	+ CHAR(13) + CHAR(10)
	--	+'			s' + convert(varchar,@cntr) + '.INSIGHT_DEF_SRCKEY = ' + convert(varchar,@INSIGHT_DEF_SRCKEY)
	--	+ CHAR(13) + CHAR(10)
	--	+ '			and s' + convert(varchar,@cntr) + '.INSIGHT_INSTANCE_SRCKEY = ' + convert(varchar,@INSIGHT_INSTANCE_SRCKEY)
	--	+ CHAR(13) + CHAR(10)
	--	+ '			and s' + convert(varchar,@cntr) + '.PERIOD_CD = ''' + @PERIOD_CD_AGG_CALC_NUM + ''''
	--	+ CHAR(13) + CHAR(10)
	--	+ '			and PERIOD_END_DT_KEY between convert(int,convert(varchar(8),dateadd(' + @PERIOD_CD_AGG_CALC_NUM + ',' + convert(varchar,@PERIOD_AGG_CALC_NUM*-1+1) + ',@periodStartDateRangeBegin),112)) and @periodStartDateRangeEndYYYYMMDD'
	--	+ CHAR(13) + CHAR(10)
	--	+ '	) s' + convert(varchar,@cntr)
	--+ CHAR(13) + CHAR(10)
	--+ '		on mermatt.MEM_KEY = ' + 's' + convert(varchar,@cntr) + '.MEM_KEY
	--	and provatt.PROV_KEY = ' + 's' + convert(varchar,@cntr) + '.PROV_KEY
	--	and provatt.PROV_LVL_KEY = ' + 's' + convert(varchar,@cntr) + '.PROV_LVL_KEY
	--	and mermatt.MEM_DT_KEY = ' + 's' + convert(varchar,@cntr) + '.PERIOD_END_DT_KEY
	--	and provatt.PROV_DT_KEY = ' + 's' + convert(varchar,@cntr) + '.PERIOD_END_DT_KEY'
	--+ CHAR(13) + CHAR(10)
	--END



	--Target Join
	
	IF EXISTS 
		(
			select 1 
			from HPXR_STAGE.stage.INSIGHT_TARGET t
				left join #TargetsAdded ta
					on t.INSIGHT_DEF_SYSID = ta.INSIGHT_DEF_SRCKEY
					and t.INSIGHT_INST_DEF_SYSID = ta.INSIGHT_INSTANCE_SRCKEY
			where @INSIGHT_INSTANCE_SRCKEY = t.INSIGHT_INST_DEF_SYSID
			and @INSIGHT_DEF_SRCKEY = t.INSIGHT_DEF_SYSID
			and @PERIOD_CD = 'Month'
			and ta.INSIGHT_DEF_SRCKEY is null -- not already added
			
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
		+ '			and case when t' + convert(varchar,@cntr) + '.BUS_SEG_2 = ''ALL'' then bs.BUS_SEG_2 else t' + convert(varchar,@cntr) + '.BUS_SEG_2 end = bs.BUS_SEG_2'
		+ CHAR(13) + CHAR(10)
		+ '			and case when t' + convert(varchar,@cntr) + '.BUS_SEG_3 = ''ALL'' then bs.BUS_SEG_3 else t' + convert(varchar,@cntr) + '.BUS_SEG_3 end = bs.BUS_SEG_3'
		+ CHAR(13) + CHAR(10)
		+ '			and case when t' + convert(varchar,@cntr) + '.BUS_SEG_4 = ''ALL'' then bs.BUS_SEG_4 else t' + convert(varchar,@cntr) + '.BUS_SEG_4 end = bs.BUS_SEG_4'
		+ CHAR(13) + CHAR(10)
		+ '			and t' + convert(varchar,@cntr) + '.STATE_CD = g.AREA_CD'
		+ CHAR(13) + CHAR(10)
		+ '			and mermatt.MEM_DT_KEY between convert(varchar(10),t' + convert(varchar,@cntr) + '.EFF_DATE,112) and convert(varchar(10),t' + convert(varchar,@cntr) + '.TERM_DATE,112)'
		+ CHAR(13) + CHAR(10)
		+ CHAR(13) + CHAR(10)
	END
	

	--Select clause (measures)
	
	--Numerator
	IF @RESULT_NUM_NAME <> '' 
	BEGIN
		--set @selectFields = @selectFields
		--+ '	,s' + convert(varchar,@cntr) + '.RESULT_NUM as [' + @INSIGHT_NAME_SHORT + ' NUM]' + CHAR(13) + CHAR(10)
		set @INSIGHT_NAME_SHORT_DAL = @INSIGHT_NAME_SHORT + ' Numerator' + ' (' + case when @PERIOD_CD = 'Rolling Year' then '12 Months' else @PERIOD_CD end + ')'

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @cntr, @INSIGHT_NAME_SHORT,'RESULT_NUM', @INSIGHT_NAME_SHORT_DAL, 'decimal(18,6)', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_NUM, ' + @DAL_DEFAULT_VALUE + ')' + CHAR(13) + CHAR(10),',[' + @INSIGHT_NAME_SHORT_DAL + ']' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END


	--Denominator
	IF @RESULT_DEN_NAME <> '' 
	BEGIN
		--set @selectFields = @selectFields
		 --+ '	,s' + convert(varchar,@cntr) + '.RESULT_DEN as [' + @INSIGHT_NAME_SHORT + ' DEN]' + CHAR(13) + CHAR(10)
		set @INSIGHT_NAME_SHORT_DAL = @INSIGHT_NAME_SHORT + ' Denominator' + ' (' + case when @PERIOD_CD = 'Rolling Year' then '12 Months' else @PERIOD_CD end + ')'

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @cntr, @INSIGHT_NAME_SHORT,'RESULT_DEN', @INSIGHT_NAME_SHORT_DAL, 'decimal(18,6)', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_DEN, ' + @DAL_DEFAULT_VALUE + ')' + CHAR(13) + CHAR(10),',[' + @INSIGHT_NAME_SHORT_DAL + ']' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END

	--Text
	IF @RESULT_TEXT_NAME <> '' --and @PERIOD_AGG_CALC_IND <> 'Y'
	BEGIN
		--set @selectFields = @selectFields
		--+'	,s' + convert(varchar,@cntr) + '.RESULT_TEXT as [' + @INSIGHT_NAME_SHORT + ' TEXT]' + CHAR(13) + CHAR(10)
		set @INSIGHT_NAME_SHORT_DAL = @INSIGHT_NAME_SHORT + ' (' + case when @PERIOD_CD = 'Rolling Year' then '12 Months' else @PERIOD_CD end + ')'

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @cntr, @INSIGHT_NAME_SHORT,'RESULT_TEXT', @INSIGHT_NAME_SHORT_DAL, 'varchar(100)', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_TEXT, ' + @DAL_DEFAULT_VALUE + ')' + CHAR(13) + CHAR(10),',[' + @INSIGHT_NAME_SHORT_DAL + ']' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY
	
		set @fieldCntr = @fieldCntr + 1
	end


	--Date
	IF @RESULT_DATE_NAME <> ''  
	BEGIN
		--set @selectFields = @selectFields
		--+ '	,s' + convert(varchar,@cntr) + '.RESULT_DATE as [' + @INSIGHT_NAME_SHORT + ' DATE]' + CHAR(13) + CHAR(10)
		set @INSIGHT_NAME_SHORT_DAL = @INSIGHT_NAME_SHORT + ' (' + case when @PERIOD_CD = 'Rolling Year' then '12 Months' else @PERIOD_CD end + ')'

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @cntr, @INSIGHT_NAME_SHORT,'RESULT_DATE', @INSIGHT_NAME_SHORT_DAL, 'datetime', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_DATE, ' + @DAL_DEFAULT_VALUE + ')' + CHAR(13) + CHAR(10),',[' + @INSIGHT_NAME_SHORT_DAL + ']' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END


	--Number
	IF @RESULT_NBR_NAME <> '' 
	BEGIN
		--set @selectFields = @selectFields
		--+ '	,s' + convert(varchar,@cntr) + '.RESULT_NBR as [' + @INSIGHT_NAME_SHORT + ' NBR]' + CHAR(13) + CHAR(10)
		set @INSIGHT_NAME_SHORT_DAL = @INSIGHT_NAME_SHORT + ' (' + case when @PERIOD_CD = 'Rolling Year' then '12 Months' else @PERIOD_CD end + ')'

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @cntr, @INSIGHT_NAME_SHORT,'RESULT_NBR', @INSIGHT_NAME_SHORT_DAL, 'decimal(18,6)', 0
				,'	,isnull(s' + convert(varchar,@cntr) + '.RESULT_NBR, ' + @DAL_DEFAULT_VALUE + ')' + CHAR(13) + CHAR(10),',[' + @INSIGHT_NAME_SHORT_DAL + ']' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END

	--Target, pull in target value and multiply by the Multiplier Measure (usually something like Medical Member Months)
	
	IF EXISTS 
		(
			select 1 
			from HPXR_STAGE.stage.INSIGHT_TARGET t
				left join #TargetsAdded ta
					on t.INSIGHT_DEF_SYSID = ta.INSIGHT_DEF_SRCKEY
					and t.INSIGHT_INST_DEF_SYSID = ta.INSIGHT_INSTANCE_SRCKEY
			where @INSIGHT_INSTANCE_SRCKEY = t.INSIGHT_INST_DEF_SYSID
			and @INSIGHT_DEF_SRCKEY = t.INSIGHT_DEF_SYSID
			and @PERIOD_CD = 'Month'
			and ta.INSIGHT_DEF_SRCKEY is null -- not already added
	
		)
	BEGIN
		--set @selectFields = @selectFields
		--+ '	,s' + convert(varchar,@cntr) + '.RESULT_NBR as [' + @INSIGHT_NAME_SHORT + ' NBR]' + CHAR(13) + CHAR(10)

		INSERT INTO #TableDesignCalcd
			select 'Measures', 2, null, @cntr,@INSIGHT_NAME_SHORT + ' Projection (Month)','Projection', @INSIGHT_NAME_SHORT + ' Projection (Month)', 'decimal(18,6)', 0
				,'	,t' + convert(varchar,@cntr) + '.TGT ' + '* 1 /*<MULTIPLIER>*/ as [' + @INSIGHT_NAME_SHORT + ' Projection (Month)]' + CHAR(13) + CHAR(10),',[' + @INSIGHT_NAME_SHORT + ' Projection (Month)]' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY

		set @fieldCntr = @fieldCntr + 1
	END
	

	set @INSIGHT_NAME_SHORT_DAL = @INSIGHT_NAME_SHORT + ' (' + case when @PERIOD_CD = 'Rolling Year' then '12 Months' else @PERIOD_CD end + ')'

	
	INSERT INTO #TableDesignCalcd
		select 'Measures', 2, null, @cntr,'','', 'IFK_' + @INSIGHT_NAME_SHORT_DAL, 'bigint', 0
			,'	,s' + convert(varchar,@cntr) + '.INSIGHT_FACT_KEY' + CHAR(13) + CHAR(10),',[IFK_' + @INSIGHT_NAME_SHORT_DAL + ']' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY
	
	set @fieldCntr = @fieldCntr + 1
	
	
	INSERT INTO #TableDesignCalcd
		select 'Measures', 2, null, @cntr,'', '','IK_' + @INSIGHT_NAME_SHORT_DAL, 'bigint', 0
			,'	,s' + convert(varchar,@cntr) + '.INSIGHT_KEY' + CHAR(13) + CHAR(10),',[IK_' + @INSIGHT_NAME_SHORT_DAL + ']' + CHAR(13) + CHAR(10),@INSIGHT_DEF_SRCKEY,@INSIGHT_INSTANCE_SRCKEY
	
	IF EXISTS 
		(
			select 1 
			from HPXR_STAGE.stage.INSIGHT_TARGET t
				left join #TargetsAdded ta
					on t.INSIGHT_DEF_SYSID = ta.INSIGHT_DEF_SRCKEY
					and t.INSIGHT_INST_DEF_SYSID = ta.INSIGHT_INSTANCE_SRCKEY
			where @INSIGHT_INSTANCE_SRCKEY = t.INSIGHT_INST_DEF_SYSID
			and @INSIGHT_DEF_SRCKEY = t.INSIGHT_DEF_SYSID
			and @PERIOD_CD = 'Month'
			and ta.INSIGHT_DEF_SRCKEY is null -- not already added
	
		)
	BEGIN
		--Mark Targets already added
		INSERT INTO #TargetsAdded
		select
			@INSIGHT_DEF_SRCKEY
			,@INSIGHT_INSTANCE_SRCKEY
	END
	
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
		,@PERIOD_CD
		--,@PERIOD_AGG_CALC_IND
		--,@PERIOD_AGG_CALC_NUM
		--,@PERIOD_CD_AGG_CALC_NUM
end 

close joinsCursor
deallocate joinsCursor


--UPDATE t1
--set SelectClause = replace(t1.SelectClause,'<MULTIPLIER>','s' + convert(varchar,t2.JoinNumber) + '.' + t2.ResultField)
--from #TableDesignCalcd t1
--	join HPXR_STAGE.stage.INSIGHT_TARGET tgt
--		on t1.INSIGHT_DEF_SRCKEY = tgt.INSIGHT_DEF_SYSID
--		and t1.INSIGHT_INSTANCE_SRCKEY = tgt.INSIGHT_INST_DEF_SYSID
--	join #TableDesignCalcd t2
--		on tgt.MULTIPLIER_INSIGHT_DEF_SYSID = t2.INSIGHT_DEF_SRCKEY
--		and tgt.MULTIPLIER_INSIGHT_INST_DEF_SYSID = t2.INSIGHT_INSTANCE_SRCKEY
--where
--	t1.SelectClause like '%<MULTIPLIER>%'
--	and t1.SelectClause like '%(Month)%'


/*********************************************************************************************************
END Create JOIN statements and Insight Meaure Field Order
*********************************************************************************************************/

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
	set @log = @log + 'Column Count Match: Matched'
	+ CHAR(13) + CHAR(10)

	


IF @columnTotalCount < (@currTableColumnTotalCount-1)	--removing one record for the PK FACT_KEY
BEGIN
	set @log = @log + 'Column Count Match: Error - Less Columns'
	+ CHAR(13) + CHAR(10)
	select 'Fubar!'
	RETURN 
END

IF @columnTotalCount > (@currTableColumnTotalCount-1)	--removing one record for the PK FACT_KEY
	set @log = @log + 'Column Count Match: New Columns Found'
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
	,SelectColumn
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
	,convert(varchar(150),COLUMN_NAME) as ColumnName
	,ColumnType as ColumnType
	,NullInd as NullInd
	,ColumnStatus as ColumnStatus
	,SelectClause as SelectClause
	,SelectColumn as SelectColumn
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
	,SelectColumn as SelectColumn
from #TableCompare
where ColumnStatus = 'New'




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
	,@SelectColumn varchar(max)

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
		,SelectColumn
	from #TableDesignFinal
	order by 
		RowNum


set @columnCntr = 0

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
	,@SelectColumn

while @@FETCH_STATUS = 0
begin
	--write out the Select script (for all fields)
	IF @Category = 'Measures'
	BEGIN
		set @selectFields = @selectFields + @SelectClause
		set @insertColumns = @insertColumns + '	' + @SelectColumn
	END

	IF @Category = 'Non Measures'
	BEGIN
		set @selectFields = @selectFields + '	' + @SelectClause + CHAR(13) + CHAR(10)
		set @insertColumns = @insertColumns + '	' + @SelectColumn + CHAR(13) + CHAR(10)
	END
	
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
		,@SelectColumn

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

set @tableScript = @tableScript + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)

set @indexAdds = @indexAdds + '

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

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F26_' + @tableName + ''') 
	CREATE INDEX X1F26_' + @tableName + ' ON ' + @tableName + '(IS_CURRENT_IND)

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F27_' + @tableName + ''') 
	CREATE INDEX X1F27_' + @tableName + ' ON ' + @tableName + '(MIN_PERIOD_QLFR_DT_KEY)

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
		[PERIOD_END_DT_KEY] ASC,
		[MIN_PERIOD_QLFR_DT_KEY] ASC,
		[MEM_KEY] ASC,
		[PLAN_KEY] ASC,
		[MED_PROD_KEY] ASC,
		[MEDICAID_KEY] ASC,
		[GRP_SUBGRP_KEY] ASC,
		[BUS_SEG_SHORT_KEY] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
			

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F31_' + @tableName + ''') 
	CREATE NONCLUSTERED INDEX X1F31_' + @tableName + ' ON ' + @tableName + '([IS_CURRENT_IND],[PERIOD_END_DT_KEY],[MIN_PERIOD_QLFR_DT_KEY])

IF  NOT EXISTS (SELECT * FROM sys.indexes WHERE NAME = N''X1F32_' + @tableName + ''') 
	CREATE INDEX X1F32_' + @tableName + ' ON ' + @tableName + '(MEDICAID_KEY)'


set @indexAdds = @indexAdds + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)



set @indexDrops = @indexDrops 
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F03_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F04_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F05_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F06_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F07_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F08_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F09_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F10_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F11_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F12_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F13_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F14_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F15_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F16_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F17_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F18_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F19_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F20_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F21_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F22_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F23_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F24_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F25_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F26_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F27_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F28_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F29_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F30_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F31_' + @tableName
+ CHAR(13) + CHAR(10)
+ 'DROP INDEX IF EXISTS ' + @tableName + '.X1F32_' + @tableName
+ CHAR(13) + CHAR(10)


set @indexDrops = @indexDrops + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)


--set @tableScript = @tableScript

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
	--,@periodStartDateRangeBeginAggregate datetime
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
+ CHAR(13) + CHAR(10)




+ CHAR(13) + CHAR(10)
+ 'set @periodStartDateRangeBeginYYYYMMDD = '''
+ @periodStartDateRangeBeginYYYYMMDD
+ ''''

+ CHAR(13) + CHAR(10)
+ 'set @periodStartDateRangeEndYYYYMMDD = '''
+ @periodStartDateRangeEndYYYYMMDD
+ ''''


+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

--set @script = @script + 'truncate table dbo.' + @tableName
set @script = @script + 'DELETE dbo.'  + @tableName + ' WHERE PERIOD_END_DT_KEY between ' + @periodStartDateRangeBeginYYYYMMDD + ' and ' + @periodStartDateRangeEndYYYYMMDD

+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)

set @script = @script +
'--Query to get zee data
drop table if exists #temp
--;with InsightMeasures As
--(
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
	,provatt.PROV_KEY
	,provatt.PROV_LVL_KEY
	,perd.PERIOD_CD
	,mematt.INSIGHT_MEM_ATT_KEY
	,mematt.MEM_KEY
	,i.RESULT_NUM
	,i.RESULT_DEN
	,i.RESULT_TEXT
	,i.RESULT_DATE
	,i.RESULT_NBR	--since results can be differnt we will need to use the insight def metadata to determine which field to pull
	,id.DAL_DEFAULT_VALUE
	,bs.BUS_SEG_1
	,bs.BUS_SEG_2
	,bs.BUS_SEG_3
	,bs.BUS_SEG_4
	,g.AREA_CD
	,endDate.DATE_VALUE as PERIOD_END_DT
INTO #temp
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
	--id.INSIGHT_KEY in
	('
	+ @InsightIncludesFlat
	+ 
'	)
	and
	id.MEM_LVL = '''
	+ @memberLevel
	+ '''
	and
	id.PROV_LVL = '''
	+ @providerLevel
	+ '''
	and
	id.PROVIDER_ROLE = '''
	+ @providerRole
	+'''
	and
	i.IS_CURRENT_IND = ''Y''	--What''s this? If a measure is rerun or reattributed the most curent version will be a Y, older version an N. This is for history tracking.
	--and
	--run.IND_MAX_PRD_QLFR_DT = ''Y''	--we are passing in the period qualifer date as a param so don''t need this (using this can throw things off when loading data
--)'
	+ CHAR(13) + CHAR(10)
	+ CHAR(13) + CHAR(10)
	+
'
;with InsightMeasures As
(
	select * from #temp
)
,InsightMeasuresDate AS
(
	select 
		max(PERIOD_QLFR_DT_KEY) as MAX_PERIOD_QLFR_DT_KEY
		,min(PERIOD_QLFR_DT_KEY) as MIN_PERIOD_QLFR_DT_KEY
		,max(REPORT_YEARMO) as REPORT_YEARMO
	from InsightMeasures
	where PERIOD_QLFR_DT_KEY <> 0
)
,InclusionRecords AS
(
	select
		INSIGHT_MEM_ATT_KEY
		,INSIGHT_PROV_ATT_KEY
	from InsightMeasures
	group by
		INSIGHT_MEM_ATT_KEY
		,INSIGHT_PROV_ATT_KEY
)'
+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)
+ 'INSERT INTO ' + @tableName
+ CHAR(13) + CHAR(10)
+ '('
+ CHAR(13) + CHAR(10)
+ @insertColumns
+ CHAR(13) + CHAR(10)
+ ')'
+ CHAR(13) + CHAR(10)
+ 'select'
+ CHAR(13) + CHAR(10)
+ @selectFields
--Post Insight Measures fields (added after DAL first created)
+ CHAR(13) + CHAR(10)
+'from HPXR.dbo.INSIGHT_MEM_ATT_DIM mermatt
	join HPXR.dbo.INSIGHT_PROV_ATT_DIM provatt
		on mermatt.MEM_DT_KEY = provatt.PROV_DT_KEY
	join HPXR.dbo.BUS_SEG_SHORT_DIM bs
		on mermatt.BUS_SEG_SHORT_KEY = bs.BUS_SEG_SHORT_KEY
	join HPXR.dbo.GROUP_SUBGRP_DIM g
		on mermatt.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	join InclusionRecords InclusionRecords
		on mermatt.INSIGHT_MEM_ATT_KEY = InclusionRecords.INSIGHT_MEM_ATT_KEY
		and provatt.INSIGHT_PROV_ATT_KEY = InclusionRecords.INSIGHT_PROV_ATT_KEY
	cross join InsightMeasuresDate'
+ CHAR(13) + CHAR(10) 
+ @joins
+ CHAR(13) + CHAR(10)
+
'where 
	getdate() between mermatt.MEM_ATT_EFF_DT and mermatt.MEM_ATT_TERM_DT
	and
	getdate() between provatt.PROV_ATT_EFF_DT and provatt.PROV_ATT_TERM_DT
	and 
	mermatt.MEM_DT_KEY between ' + @periodStartDateRangeBeginYYYYMMDD + ' and ' + @periodStartDateRangeEndYYYYMMDD
+ CHAR(13) + CHAR(10)
+ '	and' 
+ CHAR(13) + CHAR(10)
+	'	provatt.PROV_DT_KEY between ' + @periodStartDateRangeBeginYYYYMMDD + ' and ' + @periodStartDateRangeEndYYYYMMDD
+ CHAR(13) + CHAR(10)
+ '	and
	mermatt.MEM_LVL = '''
	+ @memberLevel
	+ '''
	and
	provatt.PROV_LVL = '''
	+ @providerLevel
	+ '''
	--and
	--provatt.PROVIDER_ROLE = '''
	+ @providerRole


+ CHAR(13) + CHAR(10)
+ CHAR(13) + CHAR(10)


/*********************************************************************************************************
END Stitch the Dynamic Sql Query together
*********************************************************************************************************/
print @log
set @log = 
	@log + CHAR(13) + CHAR(10)
	+ 'Table Script:' + CHAR(13) + CHAR(10)
	+ @tableScript + CHAR(13) + CHAR(10)
	+ 'Index Drops:' + CHAR(13) + CHAR(10)
	+ @indexDrops + CHAR(13) + CHAR(10)
	+ 'Insert Script:' + CHAR(13) + CHAR(10)
	+ @script + CHAR(13) + CHAR(10)
	+ 'Index Adds:' + CHAR(13) + CHAR(10)
	+ @indexAdds + CHAR(13) + CHAR(10)


execute(@tableScript)
execute(@indexDrops)
execute(@script)
execute(@indexAdds)

----Populate Log
INSERT INTO HPXR_STAGE.[stage].[INSIGHT_DAL_RUN]
select @runDateStart
	,getdate()
	,@log

--print @tableScript
--print @indexDrops

--print substring(@script,1,4000)
--print substring(@script,4001,len(@script)-4001)

--print @indexAdds

END
GO


