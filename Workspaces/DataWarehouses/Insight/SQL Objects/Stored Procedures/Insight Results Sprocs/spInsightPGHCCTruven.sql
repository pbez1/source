use HPXR
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGHCCTruven') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGHCCTruven
    IF OBJECT_ID('dbo.spInsightPGHCCTruven') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGHCCTruven >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGHCCTruven >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	James Hanson
Create Date:  2017-08-07
Description:  Returns Highest Truven HCC (Medicaid Only)
Insight Process Group:  ??????????????????????
Insight Names, Instances:
	Highest Truven HCC
		Highest Truven HCC - by Member
Change Log:
Date		User			Description of Change
2017-08-07	James Hanson	Created Sproc
2017-08-08	James Hanson	Updated code to assign record to all active member ids in a master member (memno)
2017-08-15	James Hanson	Updated Period Start Date to = @reportingPeriodBeginDate rather than mi.PAID_THROUGH
2017-12-11	James Hanson	This is actually a Rolling 12 month measures and not a YTD measure. Updates being made to correct.
2017-12-29	James Hanson	Updating code to not load records with no result
***********************************************************************************************************************************/

--Test Script
--exec spInsightPGHCCTruven '1/1/2017','4/30/2017','Rolling Year'

CREATE PROCEDURE dbo.spInsightPGHCCTruven
	@reportingPeriodBeginDate datetime     -- Period start (incurred start)
	,@reportingPeriodEndDate  datetime     -- Period end (incurred end)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @incBeginDate datetime = '01/01/2016'
	--	,@incEndDate datetime = '03/31/2016'
	--	,@pdEndDate datetime = '03/31/2016'
	--	,@periodCode varchar(25) = 'Quarter'


	/***********************************************************
	Temp tables
	***********************************************************/

	--if object_id('tempdb..#activemem') is not null drop table #activemem


	--create table #activemem
	--	(MEM_KEY int primary key)

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	---- Members with Medical coverage in date range
	--insert into #activemem
	--	(MEM_KEY)
	--exec HPXR.dbo.spInsightGetActiveMembers
	--	@reportingPeriodEndDate,	--use last date of period for anchor date 
	--	@reportingPeriodEndDate,
	--	'M'	-- Medical Coverage	

	

	/*********************************************************************************************************
	Begin Insight Return data for ETL load INTO stage.INSIGHT_RESULTS
	*********************************************************************************************************/

	/*********************************************************************************************
	Highest Truven HCC
	*********************************************************************************************/
	/***********************************************************
	Highest Truven HCC - by Member
	***********************************************************/

	select
		80 as INSIGHT_DEF_SYSID
		,5 as INSIGHT_INST_DEF_SYSID
		,7 as INSIGHT_DATA_SRC_SYSID
		,4 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),mi.PAID_THROUGH,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@reportingPeriodBeginDate as [PERIOD_START_DATE]
		,mi.PAID_THROUGH as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as [PCP_ASS_PROV_ID]	
		,null as [PCP_ASS_GRP_PROV_ID]
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] 
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]
		,null as [RESULT_DEN]
		,mi.Highest_HCC as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from ANALYTICS_ADHOC.dbo.MEMBER_INSIGHT mi
		join [ANALYTICS_DATA].dbo.[ALLMEM_NODUP] allMem
			on mi.memno = allMem.memno
		left join HPXR.dbo.MEMBER_DIM mem
			on replace(allMem.member_no,' ','-') = mem.MEM_DERIVED_ID
	where 
		mi.PAID_THROUGH = @reportingPeriodEndDate
		and 
		allMem.yearmonth = convert(varchar(6),@reportingPeriodEndDate,112)
		and
		mi.Highest_HCC is not null	--only load records with values
		and
		@periodCode = 'Rolling Year'	--only Period supported as of 12/2017
	/***********************************************************
	End Highest Truven HCC - by Member
	***********************************************************/
	/*********************************************************************************************
	End Highest Truven HCC
	*********************************************************************************************/


	-- Drop temp tables
	--if object_id('tempdb..#activemem') is not null drop table #activemem
	


END
GO

 IF OBJECT_ID('dbo.spInsightPGHCCTruven') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGHCCTruven >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGHCCTruven >>>'
GO
