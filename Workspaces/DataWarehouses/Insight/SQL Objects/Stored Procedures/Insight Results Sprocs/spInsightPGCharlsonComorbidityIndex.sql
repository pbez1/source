USE HPXR
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGCharlsonComorbidityIndex') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGCharlsonComorbidityIndex
    IF OBJECT_ID('dbo.spInsightPGCharlsonComorbidityIndex') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGCharlsonComorbidityIndex >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGCharlsonComorbidityIndex >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date:  2018-05-24
Description:  Gathers the Charlson Comorbidity Longitudinal Index Score
Insight Process Group:  Charlson Comorbidity Index
Insight Names, Instances:

		Charlson Comorbidity Index - by Member
		Alternate Comorbidity Score for LACE - by Member
		Adjusted Alternate Comorbidity Index for LACE - by Member

Change Log:
Date			User				Description of Change
2018-05-24	Jeff Stevens	Created Sproc
2018-10-03	Jeff Stevens	Added @pdEndDate as PERIOD_QLFR_DATE in output
2018-10-17	Jeff Stevens	Added two alternate comorbidity indexes for LACE calculation
2018-11-12	Jeff Stevens	Straightened out LACE fields in output
***********************************************************************************************************************************/

--Test Script
--exec spInsightPGCharlsonComorbidityIndex '01/01/2015','12/31/2017','03/31/2018','Rolling 36'

CREATE PROCEDURE dbo.spInsightPGCharlsonComorbidityIndex
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @incBeginDate datetime = '01/01/2015'
	--	,@incEndDate datetime = '12/31/2017'
	--	,@pdEndDate datetime = '03/31/2018'
	--	,@periodCode varchar(25) = 'Rolling 36'


	/***********************************************************
	Temp tables
	***********************************************************/

	drop table if exists #activemem
	drop table if exists #cci
	
	create table #activemem
		(MEM_KEY int primary key)

	create table #cci
		(MEM_KEY int primary key
		,CCI_LongitudinalIndex tinyint
		,LACE_ComorbScore tinyint
		,LACE_AdjComorbIndex tinyint)

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	declare @incFirstOfLastMonth datetime = dateadd(mm,-1,dateadd(dd,1,@incEndDate))

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	-- Members with medical coverage in the last month of incurred period
	insert into #activemem
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers
		@incFirstOfLastMonth,
		@incEndDate,
		'M'	-- Medical Coverage

	-- Charlson Comorbidity Index records for appropriate time period and runout
	insert into #cci
		(MEM_KEY
		,CCI_LongitudinalIndex
		,LACE_ComorbScore
		,LACE_AdjComorbIndex)
	select MEM_KEY
		,CCI_LongitudinalIndex
		,LACE_ComorbScore
		,LACE_AdjComorbIndex
	from AUX_DATA.bi.CCI_CharlsonComorbidityIndex
	where IncurredStartDate = @incBeginDate
		and IncurredEndDate = @incEndDate
		and PaidEndDate = @pdEndDate

	/*********************************************************************************************************
	Begin Insight Return data for ETL load INTO stage.INSIGHT_RESULTS
	*********************************************************************************************************/
	
	/*********************************************************************************************
	Begin Charlson Comorbidity Index
	*********************************************************************************************/
	/***********************************************************
	Begin Charlson Comorbidity Index - by Member
	***********************************************************/

	select
		221 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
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
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,cci.CCI_LongitudinalIndex as [RESULT_NBR]
	from #cci cci
		inner join #activemem actMem 
			on cci.MEM_KEY = actMem.MEM_KEY
		inner join HPXR.dbo.MEMBER_DIM mem
			on cci.MEM_KEY = mem.MEM_KEY

	/***********************************************************
	End Charlson Comorbidity Index - by Member
	***********************************************************/
	/*********************************************************************************************
	End Charlson Comorbidity Index
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Begin Alternate Comorbidity Score for LACE
	*********************************************************************************************/
	/***********************************************************
	Begin Alternate Comorbidity Score for LACE - by Member
	***********************************************************/

	select
		240 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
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
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,cci.LACE_ComorbScore as [RESULT_NBR]
	from #cci cci
		inner join #activemem actMem 
			on cci.MEM_KEY = actMem.MEM_KEY
		inner join HPXR.dbo.MEMBER_DIM mem
			on cci.MEM_KEY = mem.MEM_KEY

	/***********************************************************
	End Alternate Comorbidity Score for LACE - by Member
	***********************************************************/
	/*********************************************************************************************
	End Alternate Comorbidity Score for LACE
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Begin Adjusted Alternate Comorbidity Index for LACE
	*********************************************************************************************/
	/***********************************************************
	Begin Adjusted Alternate Comorbidity Index for LACE - by Member
	***********************************************************/

	select
		241 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,14 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_ASS_GRP_PROV_ID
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
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,cci.LACE_AdjComorbIndex as [RESULT_NBR]
	from #cci cci
		inner join #activemem actMem 
			on cci.MEM_KEY = actMem.MEM_KEY
		inner join HPXR.dbo.MEMBER_DIM mem
			on cci.MEM_KEY = mem.MEM_KEY

	/***********************************************************
	End Adjusted Alternate Comorbidity Index for LACE - by Member
	***********************************************************/
	/*********************************************************************************************
	End Adjusted Alternate Comorbidity Index for LACE
	*********************************************************************************************/


	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/

	drop table if exists #activemem
	drop table if exists #cci


END
GO

 IF OBJECT_ID('dbo.spInsightPGCharlsonComorbidityIndex') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGCharlsonComorbidityIndex >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGCharlsonComorbidityIndex >>>'
GO
