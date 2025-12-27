use HPXR
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGHEDISMeasures') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGHEDISMeasures
    IF OBJECT_ID('dbo.spInsightPGHEDISMeasures') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGHEDISMeasures >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGHEDISMeasures >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	James Hanson
Create Date:  2017-08-07
Description:  Returns Hedis Quality Gaps Percentage (Medicare Only)
Insight Process Group:  ??????????????????????
Insight Names, Instances:
	QIM Quality Measures Gaps
		HEDIS Quality Gaps Percentage - by Member
Change Log:
Date		User			Description of Change
2017-08-07	James Hanson	Created Sproc
2017-08-07	James Hanson	Added two new measures that weren't in prior Insight reporting: MRP (Medication Reconciliation Post Discharge) and SPC (Statin Therapy for people with cardiovascular disease) 
2017-08-08	James Hanson	Updated logic to include all members active at end of reporting period regardless of whether they are in the eligible population of a HEDIS measure or not
2017-08-18	James Hanson	Updated numerator logic as it was not correct.
							Fixed issue with filter on Program src
2017-12-29	James Hanson	Updating code to not load records with no result or a 0 denominator

***********************************************************************************************************************************/

--Test Script
--exec spInsightPGHEDISMeasures '1/1/2017','4/30/2017','YTD - Month End'

CREATE PROCEDURE dbo.spInsightPGHEDISMeasures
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

	if object_id('tempdb..#activemem') is not null drop table #activemem


	--create table #activemem
	--	(MEM_KEY int primary key)

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	-- Members with Medical coverage in date range
	--insert into #activemem
	--	(MEM_KEY)
	--exec HPXR.dbo.spInsightGetActiveMembers
	--	@reportingPeriodEndDate,	--use last date of period for anchor date 
	--	@reportingPeriodEndDate,
	--	'M'	-- Medical Coverage	

	-- Hedis Quality Measures (all records - gap and no gap)
	--General Measure Data
	select 
		qmf.MEM_KEY
		,mem.MEM_SRCKEY
		,mem.GRP_ID
		,qmr.MEASURE_CAT
		,qmr.MEASURE_NAME
		,qmf.PERIOD_START_DT_KEY
		,qmf.PERIOD_END_DT_KEY
		,qmf.NUMERATOR
		,qmf.DENOMINATOR
	INTO #HEDIS
	from [dbo].[QLTY_MEAS_FACT] qmf
		join [dbo].[QLTY_MEAS_REF_DIM] qmr
			on qmf.QLTY_MEAS_REF_KEY = qmr.QLTY_MEAS_REF_KEY
		join dbo.QLTY_MEAS_DIM qm
			on qmf.QLTY_MEAS_KEY = qm.QLTY_MEAS_KEY
		join dbo.MEMBER_DIM mem
			on qmf.MEM_KEY = mem.MEM_KEY
		join dbo.GROUP_SUBGRP_DIM g
			on qmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
		join dbo.DATE_DIM sDate
			on qmf.PERIOD_START_DT_KEY = sDate.DT_KEY
		join dbo.DATE_DIM eDate
			on qmf.PERIOD_END_DT_KEY = eDate.DT_KEY
	where 
		sDate.DATE_VALUE = @reportingPeriodBeginDate
		and eDate.DATE_VALUE = @reportingPeriodEndDate
		and qm.RUN_TYPE = 
			case 
				when left(@periodCode,3) = 'YTD'
					then left(@periodCode,3)
				else 'UNKNOWN'
			end
		and qmr.PROGRAM_SRC like 'HEDIS%'	--QIMS only
		and 
		(
			--AAB        Avoidance of Antibiotic Treatment in Adults With Acute Bronchitis
			--ART        Disease Modifying Anti-Rheumatic Drug Therapy in Rheumatoid Arthritis
			--BCS        Breast Cancer Screening
			--CBP        Controlling High Blood Pressure
			--CCS        Cervical Cancer Screening
			--CHL        Chlamydia Screening in Women
			--COL        Colorectal Cancer Screening
			--PCR        Plan All-Cause Readmissions
			--MRP		 Medication Reconciliation Post-Discharge
			--SPC		Statin Therapy for Patients With Cardiovascular Disease
			(
				qmr.MEASURE_CAT in ('AAB','ART','BCS','CBP','CCS','CHL','COL','PCR','MRP','SPC')
				and 
				qmr.MEASURE_NAME = 'General Measure Data'
			)
			
		)
		and qmf.DEL_IND = 'N'	--Record not soft deleted (replaced)
		--and qmf.DENOMINATOR = 1	--In Denominator
		--and qmf.NUMERATOR = 0 -- In Numerator (indicates gap if Denom = 1)
		and g.CLIENT_ID <> 'GK'	--Not Medicaid (for good measure... HEDIS does not apply to Medicaid)
		and g.GRP_ID not in	--just for good measure
			(
				'G9999999'	--Dummy Group Claims Sendbacks
				,'GA999999'	--Dummy Government Claims Sendbacks
				,'NK999999'	--Dummy Medicaid Claims Sendbacks
				,'GS999999'	--Send Back Group
				,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			)
	
	
	
	UNION ALL
	--AMM     Antidepressant Medication Management - Effective Acute Phase Treatment
	--AMM     Antidepressant Medication Management - Effective Continuation Phase Treatment
	select 
		qmf.MEM_KEY
		,mem.MEM_SRCKEY
		,mem.GRP_ID
		,qmr.MEASURE_CAT
		,qmr.MEASURE_NAME
		,qmf.PERIOD_START_DT_KEY
		,qmf.PERIOD_END_DT_KEY
		,qmf.NUMERATOR
		,qmf.DENOMINATOR
	from [dbo].[QLTY_MEAS_FACT] qmf
		join [dbo].[QLTY_MEAS_REF_DIM] qmr
			on qmf.QLTY_MEAS_REF_KEY = qmr.QLTY_MEAS_REF_KEY
		join dbo.QLTY_MEAS_DIM qm
			on qmf.QLTY_MEAS_KEY = qm.QLTY_MEAS_KEY
		join dbo.MEMBER_DIM mem
			on qmf.MEM_KEY = mem.MEM_KEY
		join dbo.GROUP_SUBGRP_DIM g
			on qmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
		join dbo.DATE_DIM sDate
			on qmf.PERIOD_START_DT_KEY = sDate.DT_KEY
		join dbo.DATE_DIM eDate
			on qmf.PERIOD_END_DT_KEY = eDate.DT_KEY
	where 
		sDate.DATE_VALUE = @reportingPeriodBeginDate
		and eDate.DATE_VALUE = @reportingPeriodEndDate
		and qm.RUN_TYPE = 
			case 
				when left(@periodCode,3) = 'YTD'
					then left(@periodCode,3)
				else 'UNKNOWN'
			end
		and qmr.PROGRAM_SRC like 'HEDIS%'	--Hedis only
		and 
		(
			--AMM     Antidepressant Medication Management - Effective Acute Phase Treatment            
			--AMM     Antidepressant Medication Management - Effective Continuation Phase Treatment
			(
				qmr.MEASURE_CAT = 'AMM'
				and 
				qmr.MEASURE_NAME IN ('Effective Acute Phase Treatment','Effective Continuation Phase Treatment')
			)
		)
		and qmf.DEL_IND = 'N'	--Record not soft deleted (replaced)
		--and qmf.DENOMINATOR = 1	--In Denominator
		--and qmf.NUMERATOR = 0 -- In Numerator (indicates gap if Denom = 1)
		and g.CLIENT_ID <> 'GK' --Not Medicaid (for good measure... HEDIS does not apply to Medicaid)
		and g.GRP_ID not in	--just for good measure
			(
				'G9999999'	--Dummy Group Claims Sendbacks
				,'GA999999'	--Dummy Government Claims Sendbacks
				,'NK999999'	--Dummy Medicaid Claims Sendbacks
				,'GS999999'	--Send Back Group
				,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			)

	UNION ALL
	--MMA     Medication Management for People With Asthma - Medication Compliance 75%    
	select 
		qmf.MEM_KEY
		,mem.MEM_SRCKEY
		,mem.GRP_ID
		,qmr.MEASURE_CAT
		,qmr.MEASURE_NAME
		,qmf.PERIOD_START_DT_KEY
		,qmf.PERIOD_END_DT_KEY
		,qmf.NUMERATOR
		,qmf.DENOMINATOR
	from [dbo].[QLTY_MEAS_FACT] qmf
		join [dbo].[QLTY_MEAS_REF_DIM] qmr
			on qmf.QLTY_MEAS_REF_KEY = qmr.QLTY_MEAS_REF_KEY
		join dbo.QLTY_MEAS_DIM qm
			on qmf.QLTY_MEAS_KEY = qm.QLTY_MEAS_KEY
		join dbo.MEMBER_DIM mem
			on qmf.MEM_KEY = mem.MEM_KEY
		join dbo.GROUP_SUBGRP_DIM g
			on qmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
		join dbo.DATE_DIM sDate
			on qmf.PERIOD_START_DT_KEY = sDate.DT_KEY
		join dbo.DATE_DIM eDate
			on qmf.PERIOD_END_DT_KEY = eDate.DT_KEY
	where 
		sDate.DATE_VALUE = @reportingPeriodBeginDate
		and eDate.DATE_VALUE = @reportingPeriodEndDate
		and qm.RUN_TYPE = 
			case 
				when left(@periodCode,3) = 'YTD'
					then left(@periodCode,3)
				else 'UNKNOWN'
			end
		and qmr.PROGRAM_SRC like 'HEDIS%'	--HEDIS only
		and 
		(
			--MMA     Medication Management for People With Asthma - Medication Compliance 75%    
			(
				qmr.MEASURE_CAT = 'MMA'
				and 
				qmr.MEASURE_NAME IN ('Medication Compliance 75%')
			)
		)
		and qmf.DEL_IND = 'N'	--Record not soft deleted (replaced)
		--and qmf.DENOMINATOR = 1	--In Denominator
		--and qmf.NUMERATOR = 0 -- In Numerator (indicates gap if Denom = 1)
		and g.CLIENT_ID <> 'GK' --Not Medicaid (for good measure... HEDIS does not apply to Medicaid)
		and g.GRP_ID not in	--just for good measure
			(
				'G9999999'	--Dummy Group Claims Sendbacks
				,'GA999999'	--Dummy Government Claims Sendbacks
				,'NK999999'	--Dummy Medicaid Claims Sendbacks
				,'GS999999'	--Send Back Group
				,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			)
	UNION ALL
	--CDC       Comprehensive Diabetes Care - Eye Exam              
	--CDC       Comprehensive Diabetes Care - HbA1c Testing      
	--CDC       Comprehensive Diabetes Care - Medical Attention for Nephropathy   
	select 
		qmf.MEM_KEY
		,mem.MEM_SRCKEY
		,mem.GRP_ID
		,qmr.MEASURE_CAT
		,qmr.MEASURE_NAME
		,qmf.PERIOD_START_DT_KEY
		,qmf.PERIOD_END_DT_KEY
		,qmf.NUMERATOR
		,qmf.DENOMINATOR
	from [dbo].[QLTY_MEAS_FACT] qmf
		join [dbo].[QLTY_MEAS_REF_DIM] qmr
			on qmf.QLTY_MEAS_REF_KEY = qmr.QLTY_MEAS_REF_KEY
		join dbo.QLTY_MEAS_DIM qm
			on qmf.QLTY_MEAS_KEY = qm.QLTY_MEAS_KEY
		join dbo.MEMBER_DIM mem
			on qmf.MEM_KEY = mem.MEM_KEY
		join dbo.GROUP_SUBGRP_DIM g
			on qmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
		join dbo.DATE_DIM sDate
			on qmf.PERIOD_START_DT_KEY = sDate.DT_KEY
		join dbo.DATE_DIM eDate
			on qmf.PERIOD_END_DT_KEY = eDate.DT_KEY
	where 
		sDate.DATE_VALUE = @reportingPeriodBeginDate
		and eDate.DATE_VALUE = @reportingPeriodEndDate
		and qm.RUN_TYPE = 
			case 
				when left(@periodCode,3) = 'YTD'
					then left(@periodCode,3)
				else 'UNKNOWN'
			end
		and qmr.PROGRAM_SRC like 'HEDIS%'	--HEDIS only
		and 
		(
			--CDC       Comprehensive Diabetes Care - Eye Exam              
			--CDC       Comprehensive Diabetes Care - HbA1c Testing      
			--CDC       Comprehensive Diabetes Care - Medical Attention for Nephropathy   
			(
				qmr.MEASURE_CAT = 'CDC'
				and 
				qmr.MEASURE_NAME IN ('Eye Exam','HbA1c Testing','Medical Attention for Nephropathy')
			)
		)
		and qmf.DEL_IND = 'N'	--Record not soft deleted (replaced)
		--and qmf.DENOMINATOR = 1	--In Denominator
		--and qmf.NUMERATOR = 0 -- In Numerator (indicates gap if Denom = 1)
		and g.CLIENT_ID <> 'GK' --Not Medicaid (for good measure... HEDIS does not apply to Medicaid)
		and g.GRP_ID not in	--just for good measure
			(
				'G9999999'	--Dummy Group Claims Sendbacks
				,'GA999999'	--Dummy Government Claims Sendbacks
				,'NK999999'	--Dummy Medicaid Claims Sendbacks
				,'GS999999'	--Send Back Group
				,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			)


	order by mem.MEM_SRCKEY

	/*********************************************************************************************************
	Begin Insight Return data for ETL load INTO stage.INSIGHT_RESULTS
	*********************************************************************************************************/
	
	/*********************************************************************************************
	HEDIS Quality Gaps Percentage
	*********************************************************************************************/
	/***********************************************************
	HEDIS Quality Gaps Percentage - by Member
	***********************************************************/

	select
		78 as INSIGHT_DEF_SYSID
		,5 as INSIGHT_INST_DEF_SYSID	
		,9 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@reportingPeriodEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@reportingPeriodBeginDate as [PERIOD_START_DATE]
		,@reportingPeriodEndDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(hades.MEM_SRCKEY,-1) as MEM_ID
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
		,sum(
			case 
				when hades.DENOMINATOR = 1 and hades.NUMERATOR = 1
					then 1
				else 0
			end
		) as [RESULT_NUM]	
		,sum(
			case 
				when hades.DENOMINATOR = 1
					then 1
				else 0
			end
		) as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #HEDIS hades
	where
		hades.GRP_ID not like 'NK%'	--No Medicaid
		and
		hades.DENOMINATOR <> 0
	group by 
		hades.MEM_SRCKEY
	--UNION ALL
	--select
	--	78 as INSIGHT_DEF_SYSID
	--	,5 as INSIGHT_INST_DEF_SYSID	
	--	,9 as INSIGHT_DATA_SRC_SYSID
	--	,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@reportingPeriodEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@reportingPeriodBeginDate as [PERIOD_START_DATE]
	--	,@reportingPeriodEndDate as [PERIOD_END_DATE]
	--	,null as PERIOD_QLFR_DATE
	--	,null as PROV_ID
	--	,null as PROV_GRP_ID
	--	,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
	--	,null as PCP_ASS_PROV_ID
	--	,null as PCP_ASS_GRP_PROV_ID
	--	,null as [PCP_ATT_PROV_ID]	
	--	,null as [PCP_ATT_GRP_PROV_ID]	
	--	,null as [PDP_ASS_PROV_ID]	
	--	,null as [PDP_ASS_GRP_PROV_ID]	
	--	,null as [PMHP_ASS_PROV_ID]	
	--	,null as [PMHP_ASS_GRP_PROV_ID]
	--	,null as [PROD_ID] 
		
	--	,null as [CLASS_PLAN_ID]		
	--	,null as [GRP_ID]
	--	,null as [SUBGRP_ID]
	--	,null as BUS_SEG_1
	--	,null as BUS_SEG_2
	--	,null as BUS_SEG_3
	--	,null as BUS_SEG_4
	--	,null as BUS_SEG_5
	--	,null as SUB_CAT_1
	--	,null as SUB_CAT_2
	--	,null as SUB_CAT_3
	--	,null as SUB_CAT_4
	--	,null as SUB_CAT_5
	--	,0 as [RESULT_NUM]	
	--	,0 as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,null as [RESULT_NBR]
	--from #activemem actmem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actmem.MEM_KEY = mem.MEM_KEY
	--	left join #HEDIS hades
	--		on actmem.MEM_KEY = hades.MEM_KEY
	--where
	--	mem.GRP_ID not like 'NK%'	--No Medicaid
	--	and
	--	hades.MEM_SRCKEY is null	--brings back members active at end of reporitng period that aren't eligible for any measures
	--group by 
	--	mem.MEM_SRCKEY
	/***********************************************************
	End HEDIS Quality Gaps Percentage - by Member
	***********************************************************/
	/*********************************************************************************************
	End HEDIS Quality Gaps Percentage
	*********************************************************************************************/


	-- Drop temp tables
	if object_id('tempdb..#activemem') is not null drop table #activemem
	


END
GO

 IF OBJECT_ID('dbo.spInsightPGHEDISMeasures') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGHEDISMeasures >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGHEDISMeasures >>>'
GO
