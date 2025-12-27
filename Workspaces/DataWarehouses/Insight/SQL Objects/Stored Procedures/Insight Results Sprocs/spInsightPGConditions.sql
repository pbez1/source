USE [HPXR]
GO


--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGConditions') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGConditions
    IF OBJECT_ID('dbo.spInsightPGConditions') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGConditions >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGConditions >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/***********************************************************************************************************************************
Author:	James Hanson
Create Date: 2018-02-13
Description: Pulls Condition Code information from Analytics Adhoc for loading into the Insight DM.
Insight Process Group: <Insight Process Group>
Insight Names, Instances:
	All Conditions
		Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	Primary Conditions
		Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	Condication Indicators: Condition: Other
							Condition: Hemophilia
							Condition: Multiple Sclerosis
							Condition: Rheumatoid Arthritis
							Condition: Crohns
							Condition: Ulcerative Colitis
							Condition: Seizures
							Condition: Cancer
							Condition: ESRD
							Condition: CHF
							Condition: COPD
							Condition: CKD
							Condition: CAD
							Condition: Hepatitis C
							Condition: HIV/AIDS
							Condition: Diabetes
							Condition: SPMI-no depression
							Condition: SPMI
							Condition: Substance Abuse
							Condition: Eating Disorders
							Condition: Depression
							Condition: Asthma
							Condition: Hypertension
							Condition: Pre-Diabetes
		Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY

Change Log:
Date		User			Description of Change
2018-02-13	James Hanson	Intial creation of sproc
2018-04-11	James Hanson	Changing dates to match what the data respresents (data is realoaded into DP_ALL table every month... contains data paid through the most current (prior) month)
2018-04-12	James hanson	Fixed issue with yearmonth selection on DP_ALL and on ALLMEM_NODUP. DP_ALL lists the yearmonth following the date period (e.g. data through 3/31 lists april in yearmonth) but we shoudl join to memsas table on the 3/31 date

***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGConditions '1/1/2017','12/31/2017','3/31/2018','Rolling Year'

CREATE PROCEDURE dbo.spInsightPGConditions
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;



	--check to make sure this is a rolling year... this the only period that the query will work for
	IF @periodCode <> 'Rolling Year' 
		return 0
	IF (select max(yearmonth) from ANALYTICS_DATA.dbo.DP_ALL dp) <> left(convert(varchar(6),dateadd(dd,1,@pdEndDate),112),6)
		return 0
	--IF @incEndDate <> @pdEndDate
	--	return 0
	IF dateadd(yy,-1,dateadd(dd,1,@incEndDate)) <> @incBeginDate
		return 0

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/
	DROP TABLE IF EXISTS #Conditions
	Drop table if exists #ConditionsAll


	Create Table #Conditions
	(
		ConditionCode varchar(1)
		,ConditionDesc	varchar(255)
		,PrimaryConditionOrder	int
		,InsightID int
	)
	INSERT INTO #Conditions select 'O','Other', 1, 134
	INSERT INTO #Conditions select 'H','Hemophilia',2, 135
	INSERT INTO #Conditions select 'M','Multiple Sclerosis',3,136
	INSERT INTO #Conditions select 'R','Rheumatoid Arthritis',4, 137
	INSERT INTO #Conditions select 'G','Crohns',5, 138
	INSERT INTO #Conditions select 'U','Ulcerative Colitis',6, 139
	INSERT INTO #Conditions select 'S','Seizures',7, 140
	INSERT INTO #Conditions select 'C','Cancer',8, 141
	INSERT INTO #Conditions select 'E','ESRD',9, 142
	INSERT INTO #Conditions select 'F','CHF',10, 143
	INSERT INTO #Conditions select 'P','COPD',11, 144
	INSERT INTO #Conditions select 'K','CKD',12, 145
	INSERT INTO #Conditions select 'B','CAD',13, 146
	INSERT INTO #Conditions select 'T','Hepatitis C',14, 147
	INSERT INTO #Conditions select 'V','HIV/AIDS',15, 148
	INSERT INTO #Conditions select 'D','Diabetes',16, 149
	INSERT INTO #Conditions select 'N','SPMI-no depression',17, 150
	INSERT INTO #Conditions select 'L','SPMI',18, 151
	INSERT INTO #Conditions select 'Z','Substance Abuse',19, 152
	INSERT INTO #Conditions select 'Q','Eating Disorders',20, 153
	INSERT INTO #Conditions select 'J','Depression',21, 154
	INSERT INTO #Conditions select 'A','Asthma',22, 155
	INSERT INTO #Conditions select 'Y','Hypertension',23, 156
	INSERT INTO #Conditions select 'I','Pre-Diabetes',24, 157
	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	
	select 
		mem.MEM_DERIVED_ID
		,mem.MEM_SRCKEY
		,dp.D_code
		,cond.ConditionCode
		,cond.ConditionDesc
		,cond.PrimaryConditionOrder
		,cond.InsightID
	INTO #ConditionsAll
	from ANALYTICS_DATA.dbo.DP_ALL dp
		join [ANALYTICS_DATA].dbo.[ALLMEM_NODUP] allMem
			on dp.memno = allMem.memno
			and allMem.yearmonth = convert(varchar(6),@incEndDate,112)
		join HPXR.dbo.MEMBER_DIM mem
			on replace(allMem.member_no,' ','-') = mem.MEM_DERIVED_ID
		join #Conditions cond
			on dp.D_code like '%'+cond.ConditionCode+'%'
	where 
		dp.yearmonth = convert(varchar(6),dateadd(dd,1,@incEndDate),112)	--adding one date to @incEndDate as the data is stored as the next yearmonth (e.g. data through 3/31 gets a year mo indicating april)
	order by 
		mem.MEM_SRCKEY
		,cond.PrimaryConditionOrder

	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/
	
	/*********************************************************************************************
	All Conditions
	*********************************************************************************************/
	/***********************************************************
	All Conditions: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY

	***********************************************************/
	select
		133 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,6 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'Rolling Year' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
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
		,dp.D_code as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]	--use prior month if current month is null
	from ANALYTICS_DATA.dbo.DP_ALL dp
		join [ANALYTICS_DATA].dbo.[ALLMEM_NODUP] allMem
			on dp.memno = allMem.memno
			and allMem.yearmonth = convert(varchar(6),@incEndDate,112)
		join HPXR.dbo.MEMBER_DIM mem
			on replace(allMem.member_no,' ','-') = mem.MEM_DERIVED_ID
	where 
		dp.yearmonth = convert(varchar(6),dateadd(dd,1,@incEndDate),112)	--adding one date to @incEndDate as the data is stored as the next yearmonth (e.g. data through 3/31 gets a year mo indicating april)
	/***********************************************************
	END All Conditions: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	/*********************************************************************************************
	END All Conditions
	*********************************************************************************************/
	/************************************************************************************************************************/

	/*********************************************************************************************
	Primary Condition
	*********************************************************************************************/
	/***********************************************************
	Primary Condition: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY

	***********************************************************/
	UNION ALL
	select
		132 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,6 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'Rolling Year' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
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
		,dp.CD as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]	--use prior month if current month is null
	from ANALYTICS_DATA.dbo.DP_ALL dp
		join [ANALYTICS_DATA].dbo.[ALLMEM_NODUP] allMem
			on dp.memno = allMem.memno
			and allMem.yearmonth = convert(varchar(6),@incEndDate,112)
		join HPXR.dbo.MEMBER_DIM mem
			on replace(allMem.member_no,' ','-') = mem.MEM_DERIVED_ID
	where 
		dp.yearmonth = convert(varchar(6),dateadd(dd,1,@incEndDate),112)	--adding one date to @incEndDate as the data is stored as the next yearmonth (e.g. data through 3/31 gets a year mo indicating april)
	/***********************************************************
	END Primary Condition: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	/*********************************************************************************************
	END Primary Condition
	*********************************************************************************************/

	/*********************************************************************************************
	Condition Indicators
	*********************************************************************************************/
	/***********************************************************
	Condition Indicators: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY

	***********************************************************/
	UNION ALL
	select
		condAll.InsightID as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,6 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'Rolling Year' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(condAll.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,1 as [RESULT_NBR]	--use prior month if current month is null
	from #ConditionsAll condAll
	
	/***********************************************************
	END Condition Indicators: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	/*********************************************************************************************
	END Condition Indicators
	*********************************************************************************************/
	/************************************************************************************************************************/

	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/
END
GO

 IF OBJECT_ID('dbo.spInsightPGConditions') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGConditions>>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGConditions>>>'
GO
