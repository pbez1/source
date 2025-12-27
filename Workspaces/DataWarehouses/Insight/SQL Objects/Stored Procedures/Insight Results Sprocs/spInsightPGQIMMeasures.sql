use HPXR
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGQIMMeasures') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGQIMMeasures
    IF OBJECT_ID('dbo.spInsightPGQIMMeasures') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGQIMMeasures >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGQIMMeasures >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	James Hanson
Create Date:  2017-0719
Description:  Returns QIM Quality Gaps Percentage (Medicaid Only)
Insight Process Group:  ??????????????????????
Insight Names, Instances:
	QIM Quality Measures Gaps
		QIM Quality Gaps Percentage - by Member
Change Log:
Date		User			Description of Change
2017-07-19	James Hanson	Created Sproc
2017-07-27	James Hanson	Adding code to pull in the total QUality Measures a member is eligible for too and placing results in Result Numerator and Denominator instead of result number
2017-07-28	James Hanson	Adding PROD_DIM and CLASS_PLAN_DIM values (null so ETL will look them up)
2017-08-02	James Hanson	Adding the following QIM Measures to the QIM Quality Measures Gaps Insight Measure
							CIS - Childhood Immunization Status
							COL - Colorectal Cancer Screening (Combo 2)
							PPC - Timeliness of Prenatal Care
2017-08-08	James Hanson	Updated logic to include all members active at end of reporting period regardless of whether they are in the eligible population of a QIM or not
2017-08-18	James Hanson	Fixed isue with numerator assignment
							Fixed COL and CIS measures... CIS is Combo 2 while COL is General Measure Data
2017-12-29	James Hanson	Updating code to not load records with no result or a 0 denominator

***********************************************************************************************************************************/

--Test Script
--exec spInsightPGQIMMeasures '1/1/2017','4/30/2017','YTD - Month End'

CREATE PROCEDURE dbo.spInsightPGQIMMeasures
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

	-- Members with Medical coverage in date range
	--insert into #activemem
	--	(MEM_KEY)
	--exec HPXR.dbo.spInsightGetActiveMembers
	--	@reportingPeriodEndDate,	--use last date of period for anchor date 
	--	@reportingPeriodEndDate,
	--	'M'	-- Medical Coverage	

	-- QIM Quality Measures (all records - gap and no gap)
	--General Measure Data
	select 
		qmf.MEM_KEY
		,mem.MEM_SRCKEY
		,mem.GRP_ID
		,qmr.MEASURE_CAT
		,qmf.PERIOD_START_DT_KEY
		,qmf.PERIOD_END_DT_KEY
		,qmf.NUMERATOR
		,qmf.DENOMINATOR
	INTO #QIM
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
		and qmr.PROGRAM_SRC like 'QIM%'	--QIMS only
		and 
		(
			--AWC - Adolescent Well Care Visits
			--DSC - Dental Sealants on Permanent Molars for Children
			--DVS - Developmental Screening in the First Three Years of Life
			--ECU - Effective Contraceptive Use
			--FUH - Follow-Up after Hospitalization for Mental Illness
			--SBT - Alcohol and Drug Misuse (SBIRT)
			--COL - Colorectal Cancer Screening
			--PPC - Timeliness of Prenatal Care
			(
				qmr.MEASURE_CAT in ('AWC',	'DSC', 'DVS',	'ECU', 'FUH', 'SBT', 'COL', 'PPC')
				and 
				qmr.MEASURE_NAME = 'General Measure Data'
			)
			
		)
		and qmf.DEL_IND = 'N'	--Record not soft deleted (replaced)
		--and qmf.DENOMINATOR = 1	--In Denominator
		--and qmf.NUMERATOR = 0 -- In Numerator (indicates gap if Denom = 1)
		and g.CLIENT_ID = 'GK'	--Medicaid (for good measure... QIMS only apply to Medicaid right now but if this changes in the future we want to be ready for it)
		and g.GRP_ID not in	--just for good measure
			(
				'G9999999'	--Dummy Group Claims Sendbacks
				,'GA999999'	--Dummy Government Claims Sendbacks
				,'NK999999'	--Dummy Medicaid Claims Sendbacks
				,'GS999999'	--Send Back Group
				,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			)
	UNION ALL
	--CIS - Childhood Immunization Status (Combo 2)
	select 
		qmf.MEM_KEY
		,mem.MEM_SRCKEY
		,mem.GRP_ID
		,qmr.MEASURE_CAT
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
		and qmr.PROGRAM_SRC like 'QIM%'	--QIMS only
		and 
		(
			--CIS - Childhood Immunization Status (Combo 2)
			(
				qmr.MEASURE_CAT = 'CIS'
				and 
				qmr.MEASURE_NAME = 'Combo 2'
			)
		)
		and qmf.DEL_IND = 'N'	--Record not soft deleted (replaced)
		--and qmf.DENOMINATOR = 1	--In Denominator
		--and qmf.NUMERATOR = 0 -- In Numerator (indicates gap if Denom = 1)
		and g.CLIENT_ID = 'GK'	--Medicaid (for good measure... QIMS only apply to Medicaid right now but if this changes in the future we want to be ready for it)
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
	QIM Quality Gaps Percentage
	*********************************************************************************************/
	/***********************************************************
	QIM Quality Gaps Percentage - by Member
	***********************************************************/

	select
		79 as INSIGHT_DEF_SYSID
		,5 as INSIGHT_INST_DEF_SYSID	
		,8 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@reportingPeriodEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@reportingPeriodBeginDate as [PERIOD_START_DATE]
		,@reportingPeriodEndDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(qim.MEM_SRCKEY,-1) as MEM_ID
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
				when qim.DENOMINATOR = 1 and qim.NUMERATOR = 1
					then 1
				else 0
			end
		) as [RESULT_NUM]	
		,sum(
			case 
				when qim.DENOMINATOR = 1
					then 1
				else 0
			end
		) as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #QIM qim
	where
		qim.GRP_ID like 'NK%'	--Medicaid Only
		and 
		qim.DENOMINATOR <> 0	--exclude zero denom results
	group by 
		qim.MEM_SRCKEY
	--UNION ALL
	--select
	--	79 as INSIGHT_DEF_SYSID
	--	,5 as INSIGHT_INST_DEF_SYSID	
	--	,8 as INSIGHT_DATA_SRC_SYSID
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
	--	left join #QIM qim
	--		on actmem.MEM_KEY = qim.MEM_KEY
	--where
	--	mem.GRP_ID like 'NK%'	--Medicaid Only
	--	and 
	--	qim.MEM_SRCKEY is null	--bring in active members that aren't eligiblity in the populations
	--group by 
	--	mem.MEM_SRCKEY
	/***********************************************************
	End QIM Quality Gaps Percentage - by Member
	***********************************************************/
	/*********************************************************************************************
	End QIM Quality Gaps Percentage
	*********************************************************************************************/


	-- Drop temp tables
	--if object_id('tempdb..#activemem') is not null drop table #activemem
	


END
GO

 IF OBJECT_ID('dbo.spInsightPGQIMMeasures') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGQIMMeasures >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGQIMMeasures >>>'
GO
