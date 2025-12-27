USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spInsightPGTruvenRisk]    Script Date: 11/29/2017 9:01:08 AM ******/
DROP PROCEDURE IF EXISTS [dbo].[spInsightPGTruvenRisk]
GO

/****** Object:  StoredProcedure [dbo].[spInsightPGTruvenRisk]    Script Date: 11/29/2017 9:01:08 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/***********************************************************************************************************************************
Author:  James Hanson
Create Date:  2017-02-01
Description:  Gathers snapshot risk score related values from TRUVEN_ALL_FACTORS_MASTER table
Insight Process Group:  Risk Score
Insight Names, Instances:
	Modified Truven Risk Score
		by Member
	Truven Verisk Risk Score
		by Member
	Risk Stratification
		by Member

Change Log:
Date		User			Description of Change
2017-02-01	James Hanson	Created Sproc
2017-02-04	James Hanson	Added Risk Score
2017-03-15	Jeff Stevens	Updated to only pull three Truven risk insights
2017-03-16	James Hanson	Removed NETWORK_ID and PROV_ADDRESS_ID - these fields are not being used at this time. We likely will 
							add these in in 2018 or beyond but the way we have to identify them in here may be different.
2017-05-15	James Hanson	All numerical results need to be converted to a decimal(18,4) to prevent truncation and force rounding
							Making the necessary changes
2017-07-28	James Hanson	Adding PROD_DIM and CLASS_PLAN_DIM values (null so ETL will look them up)
2017-08-08	James Hanson	Updated code to assign record to all active member ids in a master member (memno)
2017-11-27	James Hanson	Modified sproc to pull Truven Risk Score and Rist Strat from TRUVEN_ALL_FACTORS_MASTER tables
							Modified to pull prior risk score if current month risk score does not exist
2018-02-28	James Hanson	Separated out subqueries as they were causing the sproc to no finish.
2018-10-11	Jeff Stevens	Removed dependence on MI table, and added dependence on Insight data to identify members with severe mental
										illness (160) and >= 2 ACA disease conditions (159) for use in calculating the modified risk score.
2018-10-30	Jeff Stevens	Added id.INSIGHT_INSTANCE_SRCKEY = 2 to Insight queries
***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGTruvenRisk '08/31/2018','08/01/2018'

CREATE PROCEDURE [dbo].[spInsightPGTruvenRisk]
	@asOfDate datetime
	,@memCovRangeStart datetime
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @asOfDate datetime = '08/31/2018'
	--	,@memCovRangeStart datetime = '08/01/2018'


	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/
	
	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	drop table if exists #activemem
	drop table if exists #TruvenRisk_Prior
	drop table if exists #TruvenRisk
	drop table if exists #MentalIllness
	drop table if exists #TwoACAConditions
	drop table if exists #MIScore
	drop table if exists #ModifiedRiskScore
	
	create table #activemem
		(MEM_KEY int primary key)

	/*********************************************************************************************************
	Insight Pre Processing
	*****************************************************************************************************/
	
	-- Members with medical coverage in date range
	insert into #activemem
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers
		@memCovRangeStart,
		@asOfDate,
		'M'	-- Medical Only

	-- Truven risk scores prior month
	select r.yearmonth
		,mem.MEM_SRCKEY
		,r.All_Com_HCC_NoLag_PrEx_NR
	into #TruvenRisk_Prior
	from ANALYTICS_DATA.dbo.TRUVEN_ALL_FACTORS_MASTER r
		inner join HPXR.dbo.MEMBER_DIM mem
			on replace(r.member_no,' ','-') = mem.MEM_DERIVED_ID
		inner join #activemem actMem
			on mem.MEM_KEY = actMem.MEM_KEY
	where r.yearmonth = convert(varchar(6),dateadd(mm,-1,@asOfDate),112)  -- Prior month

	-- Truven risk scores current month
	-- Use prior month if current month is null, use 0 if both are null
	select r.yearmonth
		,mem.MEM_SRCKEY
		,isnull(isnull(r.All_Com_HCC_NoLag_PrEx_NR,rprior.All_Com_HCC_NoLag_PrEx_NR),0) as All_Com_HCC_NoLag_PrEx_NR
	into #TruvenRisk
	from ANALYTICS_DATA.dbo.TRUVEN_ALL_FACTORS_MASTER r
		inner join HPXR.dbo.MEMBER_DIM mem
			on replace(r.member_no,' ','-') = mem.MEM_DERIVED_ID
		inner join #activemem actMem
			on mem.MEM_KEY = actMem.MEM_KEY
		left join #TruvenRisk_Prior rprior   -- Prior month risk scores
			on mem.MEM_SRCKEY = rprior.MEM_SRCKEY
	where r.yearmonth = convert(varchar(6),@asOfDate,112)

	---------------------------------------------------------------
	-- JRS 10/11/2018 Removed dependence on MEMBER_INSIGHT table --
	---------------------------------------------------------------
	----using override for 2016-11... this contains inaccurate data (wrong verisk score was used for the new risk score calculation) so overriding to pull in prior month
	--declare @asOfDateOverride datetime
	--set @asOfDateOverride = case when @asOfDate = '11/30/2016' then dateadd(dd,-1,dateadd(mm,-1,dateadd(dd,1,@asOfDate))) else @asOfDate end	--set to end of prior month

	----Get Prior Month Modified\New Risk Score
	--select
	--	miSub.PAID_THROUGH
	--	,memSub.MEM_SRCKEY
	--	,miSub.new_score
	--into #ModifiedRiskScore_Prior
	--from ANALYTICS_ADHOC.dbo.MEMBER_INSIGHT miSub
	--	join [ANALYTICS_DATA].dbo.[ALLMEM_NODUP] allMemSub
	--		on miSub.memno = allMemSub.memno
	--	left join HPXR.dbo.MEMBER_DIM memSub
	--		on replace(allMemSub.member_no,' ','-') = memSub.MEM_DERIVED_ID
	--where 
	--	miSub.PAID_THROUGH = dateadd(dd,-1,dateadd(mm,-1,dateadd(dd,1,@asOfDateOverride)))
	--	and
	--	allMemSub.yearmonth = convert(varchar(6),dateadd(dd,-1,dateadd(mm,-1,dateadd(dd,1,@asOfDateOverride))),112)

	----Get Current Month Modified\New Risk Score
	--select
	--	mi.PAID_THROUGH
	--	,mem.MEM_SRCKEY
	--	,mi.new_score
	--	,priormonth.PAID_THROUGH as PAID_THROUGH_Prior
	--	,priormonth.MEM_SRCKEY as MEM_SRCKEY_Prior
	--	,priormonth.new_score as new_score_Prior
	--into #ModifiedRiskScore_old
	--from ANALYTICS_ADHOC.dbo.MEMBER_INSIGHT mi
	--	join [ANALYTICS_DATA].dbo.[ALLMEM_NODUP] allMem
	--		on mi.memno = allMem.memno
	--	left join HPXR.dbo.MEMBER_DIM mem
	--		on replace(allMem.member_no,' ','-') = mem.MEM_DERIVED_ID
	--	join #activemem actMem	--ensures they are active during that month
	--		on mem.MEM_KEY = actMem.MEM_KEY
	--	left join
	--	(
	--		--Get Current Month Modified\New Risk Score
	--		select * 
	--		from #ModifiedRiskScore_Prior
	--	) priormonth
	--	on mem.MEM_SRCKEY = priormonth.MEM_SRCKEY
	--where 
	--	mi.PAID_THROUGH = @asOfDateOverride
	--	and
	--	allMem.yearmonth = convert(varchar(6),@asOfDateOverride,112)
      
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
	where i.IS_CURRENT_IND = 'Y'   -- Most current run version
		and run.IND_MAX_PRD_QLFR_DT = 'Y'   -- Most current paid period for measure
		and mematt.IS_CURRENT_IND = 'Y'   -- Only pull in current member information
		and id.INSIGHT_DEF_SRCKEY = 160   -- ACA Condition: Serious Mental Illness
		and id.INSIGHT_INSTANCE_SRCKEY = 2
		and endDate.DATE_VALUE = @asOfDate
		and pQualDate.DATE_VALUE = @asOfDate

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
	where i.IS_CURRENT_IND = 'Y'   -- Most current run version
		and run.IND_MAX_PRD_QLFR_DT = 'Y'   -- Most current paid period for measure
		and mematt.IS_CURRENT_IND = 'Y'   -- Only pull in current member information
		and id.INSIGHT_DEF_SRCKEY = '159'  -- ACA Disease Count
		and id.INSIGHT_INSTANCE_SRCKEY = 2
		and endDate.DATE_VALUE = @asOfDate
		and pQualDate.DATE_VALUE = @asOfDate
		and i.RESULT_NBR >= 2

	-- Calculate additional score for members with mental illness and >= 2 ACA disease conditions
	select r.MEM_SRCKEY
		,case
			when round(r.All_Com_HCC_NoLag_PrEx_NR/300,2) > 5.00 then 5.00
			else round(r.All_Com_HCC_NoLag_PrEx_NR/300,2)
		end as mi_score
	into #MIScore
	from #TruvenRisk r
		inner join #MentalIllness mi
			on r.MEM_SRCKEY = mi.MEM_SRCKEY
		inner join #TwoACAConditions dc
			on r.MEM_SRCKEY = dc.MEM_SRCKEY

	-- Calculate final modified score
	select r.MEM_SRCKEY
		,round(r.All_Com_HCC_NoLag_PrEx_NR/100,2) as raw_score
		,round(r.All_Com_HCC_NoLag_PrEx_NR/100,2) + isnull(mis.mi_score,0) as new_score
	into #ModifiedRiskScore
	from #TruvenRisk r
		left join #MIScore mis
			on r.MEM_SRCKEY = mis.MEM_SRCKEY


	/*********************************************************************************************************
	Begin Insight Inserts into stage.INSIGHT_RESULTS
	*********************************************************************************************************/


	/*********************************************************************************************
	Modified Truven Risk Score
	*********************************************************************************************/
	/***********************************************************
	Modified Truven Risk Score - by Member
	***********************************************************/

	select
		14 as INSIGHT_DEF_SYSID
		,3 as INSIGHT_INST_DEF_SYSID
		,7 as INSIGHT_DATA_SRC_SYSID
		,4 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@asOfDate,112) as REPORT_YEARMO
		,'Snapshot' as PERIOD_CODE
		,@asOfDate as [PERIOD_START_DATE]
		,@asOfDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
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
		,convert(decimal(18,4),new_score) as [RESULT_NBR]
	from #ModifiedRiskScore

	/***********************************************************
	End Modified Truven Risk Score - by Member
	***********************************************************/
	/*********************************************************************************************
	End Modified Truven Risk Score
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Truven Verisk Risk Score
	*********************************************************************************************/
	/***********************************************************
	Truven Verisk Risk Score - by Member
	***********************************************************/

	select
		15 as INSIGHT_DEF_SYSID
		,3 as INSIGHT_INST_DEF_SYSID
		,7 as INSIGHT_DATA_SRC_SYSID
		,4 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@asOfDate,112) as REPORT_YEARMO
		,'Snapshot' as PERIOD_CODE
		,@asOfDate as [PERIOD_START_DATE]
		,@asOfDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as [PCP_ASS_PROV_ID]
		,null as [PCP_ASS_GRP_PROV_ID]
		,null as [PCP_ATT_PROV_ID]
		,null as [PCP_ATT_GRP_PROV_ID]
		,null as [PDP_ASS_PROV_ID]
		,null as [PDP_ASS_GRP_PROV_ID]
		,null as [PMHP_ASS_PROV_ID]
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID]
		, null as [CLASS_PLAN_ID]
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
		,convert(decimal(18,4),All_Com_HCC_NoLag_PrEx_NR) as [RESULT_NBR]
	from #TruvenRisk

	/***********************************************************
	End Truven Verisk Risk Score - by Member
	***********************************************************/
	/*********************************************************************************************
	End Truven Verisk Risk Score
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Risk Stratification
	*********************************************************************************************/
	/***********************************************************
	Risk Stratification - by Member
	***********************************************************/

	select
		16 as INSIGHT_DEF_SYSID
		,3 as INSIGHT_INST_DEF_SYSID
		,7 as INSIGHT_DATA_SRC_SYSID
		,4 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@asOfDate,112) as REPORT_YEARMO
		,'Snapshot' as PERIOD_CODE
		,@asOfDate as [PERIOD_START_DATE]
		,@asOfDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(MEM_SRCKEY,-1) as MEM_ID
		,null as [PCP_ASS_PROV_ID]
		,null as [PCP_ASS_GRP_PROV_ID]
		,null as [PCP_ATT_PROV_ID]
		,null as [PCP_ATT_GRP_PROV_ID]
		,null as [PDP_ASS_PROV_ID]
		,null as [PDP_ASS_GRP_PROV_ID]
		,null as [PMHP_ASS_PROV_ID]
		,null as [PMHP_ASS_GRP_PROV_ID]
		,null as [PROD_ID]
		, null as [CLASS_PLAN_ID]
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
		,case 
			when All_Com_HCC_NoLag_PrEx_NR >= 0   and All_Com_HCC_NoLag_PrEx_NR < 35  then 'HEALTHY'
			when All_Com_HCC_NoLag_PrEx_NR >= 35  and All_Com_HCC_NoLag_PrEx_NR < 100 then 'STABLE'
			when All_Com_HCC_NoLag_PrEx_NR >= 100 and All_Com_HCC_NoLag_PrEx_NR < 200 then 'AT RISK'
			when All_Com_HCC_NoLag_PrEx_NR >= 200 and All_Com_HCC_NoLag_PrEx_NR < 700 then 'STRUGGLING'
			when All_Com_HCC_NoLag_PrEx_NR >= 700 and All_Com_HCC_NoLag_PrEx_NR < 900000 then 'IN CRISIS'
			else 'UNKNOWN'
		end as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #TruvenRisk
		
	/***********************************************************
	End Risk Stratification - by Member
	***********************************************************/
	/*********************************************************************************************
	End Risk Stratification
	*********************************************************************************************/

	
	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/

	drop table if exists #activemem
	drop table if exists #TruvenRisk_Prior
	drop table if exists #TruvenRisk
	drop table if exists #MentalIllness
	drop table if exists #TwoACAConditions
	drop table if exists #MIScore
	drop table if exists #ModifiedRiskScore


END
GO
