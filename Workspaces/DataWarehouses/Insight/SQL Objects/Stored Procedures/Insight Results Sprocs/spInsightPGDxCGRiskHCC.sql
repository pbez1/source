USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGDxCGRiskHCC') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGDxCGRiskHCC
    IF OBJECT_ID('dbo.spInsightPGDxCGRiskHCC') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGDxCGRiskHCC >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGDxCGRiskHCC >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date: 2019-07-09
Description: Returns DxCG Risk Score and HCC % Contribution
Insight Process Group: DxCG Risk and HCC % Contribution
Insight Names, Instances:
	Risk Score (Risk Score 56 from BUB – Commercial – Predictive Modeling Using Rx and Medical Model Group)
		by Member
	Modified Risk Score
		by Member
	Risk Stratification
		by Member
	HCC Risk Driver 1
		by Member
	HCC Risk Driver 1 Percentage
		by Member
	HCC Risk Driver 2
		by Member
	HCC Risk Driver 2 Percentage
		by Member
	HCC Risk Driver 3
		by Member
	HCC Risk Driver 3 Percentage
		by Member
	HCC Risk Driver 4
		by Member
	HCC Risk Driver 4 Percentage
		by Member
	HCC Risk Driver 5
		by Member
	HCC Risk Driver 5 Percentage
		by Member

Change Log:
Date			User				Description of Change
2019-07-09	Jeff Stevens	Created initial sproc
2019-07-10	Jeff Stevens	Adjusted risk stratification cut points per Patrick
2019-07-15	James Hanson	Removed the appending of the HCC code on the end of the HCC Contribution Text result (the actual HCC code is already in the description and the Code value in the table is just a surrogate key)
2019-07-16	James Hanson	Added filters for the Period Code when looking up ACA Condition information
***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGDxCGRiskHCC '07/01/2018','06/30/2019','06/30/2019'

CREATE PROCEDURE dbo.spInsightPGDxCGRiskHCC
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @incBeginDate datetime = '06/01/2019'
	--	,@incEndDate datetime = '06/30/2019'
	--	,@pdEndDate datetime = '06/30/2019'

		IF dateadd(yy,-1,dateadd(dd,1,@incEndDate)) <> @incBeginDate
		return 0

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	drop table if exists #activemem
	drop table if exists #dxcg
	drop table if exists #MentalIllness
	drop table if exists #TwoACAConditions
	drop table if exists #MIScore
	drop table if exists #ModifiedRiskScore
	
	create table #activemem
		(MEM_KEY int primary key)


	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	
	-- Active members with medical coverage in date range
	insert into #activemem
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers
		@incBeginDate,
		@incEndDate,
		'M'	-- Medical Only

	-- Risk scores and % contribution for active members
	select md.MEM_SRCKEY
		,dxcg.RiskScore56
		,dxcg.RiskDriver56Category1
		,dxcg.RiskDriver56PercentContribution1
		,dxcg.RiskDriver56Category2
		,dxcg.RiskDriver56PercentContribution2
		,dxcg.RiskDriver56Category3
		,dxcg.RiskDriver56PercentContribution3
		,dxcg.RiskDriver56Category4
		,dxcg.RiskDriver56PercentContribution4
		,dxcg.RiskDriver56Category5
		,dxcg.RiskDriver56PercentContribution5
	into #dxcg
	from AUX_DATA.dbo.vwDxCG_BUB_CommercialPredictiveModelingUsingRxAndAllMedical dxcg
		inner join AUX_DATA.dbo.vwDxCG_BUB_CommercialPredictiveModelingUsingRxAndAllMedicalFileControl fc
			on dxcg.FileControlSysID = fc.FileControlSysID
		inner join HPXR.dbo.vwMEMBER_DIM md
			on dxcg.MemberID = md.MASTER_MEM_ID
		inner join #activemem actmem
			on md.MEM_KEY = actmem.MEM_KEY
	where fc.ServiceToDate = @incEndDate
		and fc.PaidThroughDate = @pdEndDate
		and fc.ServiceFromDate = @incBeginDate

	-- Members with serious mental illness, "M"
	select distinct mem.MEM_SRCKEY
	into #MentalIllness
	from HPXR.dbo.INSIGHT_FACT i
		inner join HPXR.dbo.INSIGHT_DIM id
			on i.INSIGHT_KEY = id.INSIGHT_KEY
		inner join HPXR.dbo.DATE_DIM endDate
			on i.PERIOD_END_DT_KEY = endDate.DT_KEY
		inner join HPXR.dbo.DATE_DIM pQualDate
			on i.PERIOD_QLFR_DT_KEY = pQualDate.DT_KEY
		inner join HPXR.dbo.INSIGHT_RUN_DIM run
			on i.INSIGHT_RUN_KEY = run.INSIGHT_RUN_KEY
		inner join HPXR.dbo.INSIGHT_MEM_ATT_DIM mematt
			on i.INSIGHT_MEM_ATT_KEY = mematt.INSIGHT_MEM_ATT_KEY
		inner join HPXR.dbo.MEMBER_DIM mem
			on mematt.MEM_KEY = mem.MEM_KEY
		inner join HPXR.dbo.PERIOD_DIM prd
			on i.PERIOD_KEY = prd.PERIOD_KEY
	where i.IS_CURRENT_IND = 'Y'   -- Most current run version
		and run.IND_MAX_PRD_QLFR_DT = 'Y'   -- Most current paid period for measure
		and mematt.IS_CURRENT_IND = 'Y'   -- Only pull in current member information
		and id.INSIGHT_DEF_SRCKEY = 160   -- ACA Condition: Serious Mental Illness
		and id.INSIGHT_INSTANCE_SRCKEY = 2
		and endDate.DATE_VALUE = @incEndDate
		and pQualDate.DATE_VALUE = @incEndDate
		and prd.PERIOD_CD = 'Rolling Year'

	-- Members with ACA disease count >= 2
	-- Excludes K (ChronicKidneyDisease), S (CancerAdultMedicareSelected), Y (MultipleSclerosis)
	select distinct mem.MEM_SRCKEY
	into #TwoACAConditions
	from HPXR.dbo.INSIGHT_FACT i
		join HPXR.dbo.INSIGHT_DIM id
			on i.INSIGHT_KEY = id.INSIGHT_KEY
		join HPXR.dbo.DATE_DIM endDate
			on i.PERIOD_END_DT_KEY = endDate.DT_KEY
		join HPXR.dbo.DATE_DIM pQualDate
			on i.PERIOD_QLFR_DT_KEY = pQualDate.DT_KEY
		join HPXR.dbo.INSIGHT_RUN_DIM run
			on i.INSIGHT_RUN_KEY = run.INSIGHT_RUN_KEY
		join HPXR.dbo.INSIGHT_MEM_ATT_DIM mematt
			on i.INSIGHT_MEM_ATT_KEY = mematt.INSIGHT_MEM_ATT_KEY
		join HPXR.dbo.MEMBER_DIM mem
			on mematt.MEM_KEY = mem.MEM_KEY
		join HPXR.dbo.PERIOD_DIM prd
			on i.PERIOD_KEY = prd.PERIOD_KEY
	where i.IS_CURRENT_IND = 'Y'   -- Most current run version
		and run.IND_MAX_PRD_QLFR_DT = 'Y'   -- Most current paid period for measure
		and mematt.IS_CURRENT_IND = 'Y'   -- Only pull in current member information
		and id.INSIGHT_DEF_SRCKEY = '159'  -- ACA Disease Count
		and id.INSIGHT_INSTANCE_SRCKEY = 2
		and endDate.DATE_VALUE = @incEndDate
		and pQualDate.DATE_VALUE = @incEndDate
		and prd.PERIOD_CD = 'Rolling Year'
		and i.RESULT_NBR >= 2

	-- Calculate additional score for members with mental illness and >= 2 ACA disease conditions
	select risk.MEM_SRCKEY
		,case
			when round(risk.RiskScore56/3,3) > 5 then 5
			else round(risk.RiskScore56/3,3)
		end as mi_score
	into #MIScore
	from #dxcg risk
		inner join #MentalIllness mi
			on risk.MEM_SRCKEY = mi.MEM_SRCKEY
		inner join #TwoACAConditions dc
			on risk.MEM_SRCKEY = dc.MEM_SRCKEY

	-- Calculate final modified score
	select risk.MEM_SRCKEY
		,risk.RiskScore56
		,risk.RiskScore56 + isnull(mis.mi_score,0) as RiskScore56Modified
	into #ModifiedRiskScore
	from #dxcg risk
		left join #MIScore mis
			on risk.MEM_SRCKEY = mis.MEM_SRCKEY


	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/

	/*********************************************************************************************
	Risk Score
	*********************************************************************************************/
	/***********************************************************
	Risk Score - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		299 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),RiskScore56) as RESULT_NBR
	from #dxcg

	/***********************************************************
	END Risk Score - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Risk Score
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Modified Risk Score
	*********************************************************************************************/
	/***********************************************************
	Modified Risk Score - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		300 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),RiskScore56Modified) as RESULT_NBR
	from #ModifiedRiskScore

	/***********************************************************
	END Modified Risk Score - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Modified Risk Score
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Risk Stratification
	*********************************************************************************************/
	/***********************************************************
	Risk Stratification - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		301 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,case 
			when RiskScore56 >= 0    and RiskScore56 < 0.40 then 'HEALTHY'
			when RiskScore56 >= 0.40 and RiskScore56 < 1.00 then 'STABLE'
			when RiskScore56 >= 1.00 and RiskScore56 < 2.00 then 'AT RISK'
			when RiskScore56 >= 2.00 and RiskScore56 < 6.00 then 'STRUGGLING'
			when RiskScore56 >= 6.00 and RiskScore56 < 9000.00 then 'IN CRISIS'
			else 'UNKNOWN'
		end as RESULT_TEXT
		,null as RESULT_DATE
		,null as RESULT_NBR
	from #dxcg

	/***********************************************************
	END Risk Stratification - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Risk Stratification
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 1
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 1 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		302 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(dxcg.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,cc.CC_Description as RESULT_TEXT
		,null as RESULT_DATE
		,null as RESULT_NBR
	from #dxcg dxcg
		inner join AUX_DATA.bi.DxCG_CC_Description cc
			on dxcg.RiskDriver56Category1 = cc.CC_Code
	where dxcg.RiskDriver56Category1 <> ''

	/***********************************************************
	END HCC Risk Driver 1 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 1
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 1 Percentage
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 1 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		303 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),RiskDriver56PercentContribution1) as RESULT_NBR
	from #dxcg
	where RiskDriver56PercentContribution1 is not null

	/***********************************************************
	END HCC Risk Driver 1 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 1 Percentage
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 2
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 2 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		304 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(dxcg.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,cc.CC_Description as RESULT_TEXT
		,null as RESULT_DATE
		,null as RESULT_NBR
	from #dxcg dxcg
		inner join AUX_DATA.bi.DxCG_CC_Description cc
			on dxcg.RiskDriver56Category2 = cc.CC_Code
	where dxcg.RiskDriver56Category2 <> ''

	/***********************************************************
	END HCC Risk Driver 2 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 2
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 2 Percentage
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 2 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		305 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),RiskDriver56PercentContribution2) as RESULT_NBR
	from #dxcg
	where RiskDriver56PercentContribution2 is not null

	/***********************************************************
	END HCC Risk Driver 2 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 2 Percentage
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 3
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 3 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		306 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(dxcg.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,cc.CC_Description as RESULT_TEXT
		,null as RESULT_DATE
		,null as RESULT_NBR
	from #dxcg dxcg
		inner join AUX_DATA.bi.DxCG_CC_Description cc
			on dxcg.RiskDriver56Category3 = cc.CC_Code
	where dxcg.RiskDriver56Category3 <> ''

	/***********************************************************
	END HCC Risk Driver 3 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 3
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 3 Percentage
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 3 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		307 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),RiskDriver56PercentContribution3) as RESULT_NBR
	from #dxcg
	where RiskDriver56PercentContribution3 is not null

	/***********************************************************
	END HCC Risk Driver 3 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 3 Percentage
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 4
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 4 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		308 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(dxcg.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,cc.CC_Description as RESULT_TEXT
		,null as RESULT_DATE
		,null as RESULT_NBR
	from #dxcg dxcg
		inner join AUX_DATA.bi.DxCG_CC_Description cc
			on dxcg.RiskDriver56Category4 = cc.CC_Code
	where dxcg.RiskDriver56Category4 <> ''

	/***********************************************************
	END HCC Risk Driver 4 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 4
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 4 Percentage
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 4 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		309 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),RiskDriver56PercentContribution4) as RESULT_NBR
	from #dxcg
	where RiskDriver56PercentContribution4 is not null

	/***********************************************************
	END HCC Risk Driver 4 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 4 Percentage
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 5
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 5 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		310 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(dxcg.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,cc.CC_Description as RESULT_TEXT
		,null as RESULT_DATE
		,null as RESULT_NBR
	from #dxcg dxcg
		inner join AUX_DATA.bi.DxCG_CC_Description cc
			on dxcg.RiskDriver56Category5 = cc.CC_Code
	where dxcg.RiskDriver56Category5 <> ''

	/***********************************************************
	END HCC Risk Driver 5 - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 5
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	HCC Risk Driver 5 Percentage
	*********************************************************************************************/
	/***********************************************************
	HCC Risk Driver 5 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		311 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,15 as INSIGHT_DATA_SRC_SYSID
		,15 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as PERIOD_START_DATE
		,@incEndDate as PERIOD_END_DATE
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),RiskDriver56PercentContribution5) as RESULT_NBR
	from #dxcg
	where RiskDriver56PercentContribution5 is not null

	/***********************************************************
	END HCC Risk Driver 5 Percentage - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END HCC Risk Driver 5 Percentage
	*********************************************************************************************/


	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/
	
	drop table if exists #activemem
	drop table if exists #prior
	drop table if exists #dxcg
	drop table if exists #MentalIllness
	drop table if exists #TwoACAConditions
	drop table if exists #MIScore
	drop table if exists #ModifiedRiskScore


END
GO

 IF OBJECT_ID('dbo.spInsightPGDxCGRiskHCC') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGDxCGRiskHCC >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGDxCGRiskHCC >>>'
GO
