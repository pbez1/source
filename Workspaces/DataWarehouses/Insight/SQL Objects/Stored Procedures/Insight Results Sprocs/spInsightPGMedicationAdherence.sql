USE HPXR
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGMedicationAdherence') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGMedicationAdherence
    IF OBJECT_ID('dbo.spInsightPGMedicationAdherence') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGMedicationAdherence >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGMedicationAdherence >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date:  2017-11-21
Description:  Returns CMS Medication Adherence measure rates
Insight Process Group:  Medication Adherence
Insight Names, Instances:

	Medication Adherence for Diabetes Medications
	Medication Adherence for Hypertension (RAS antagonists)
	Medication Adherence for Cholesterol (Statins)

Change Log:
Date			User				Description of Change
2017-12-13	Jeff Stevens	Created Sproc
***********************************************************************************************************************************/

--Test Script
--exec spInsightPGMedicationAdherence '11/01/2016','10/31/2017'

CREATE PROCEDURE dbo.spInsightPGMedicationAdherence
	@reportingPeriodBeginDate datetime     -- Period start (incurred start)
	,@reportingPeriodEndDate  datetime     -- Period end (incurred end)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @reportingPeriodBeginDate datetime = '11/01/2016'
	--	,@reportingPeriodEndDate datetime = '10/31/2017'


	/***********************************************************
	Temp tables
	***********************************************************/

	if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#measures')  is not null drop table #measures
	if object_id('tempdb..#adherence') is not null drop table #adherence

	create table #activemem
		(MEM_KEY int primary key)

	create table #measures
		(INSIGHT_DEF_SYSID int primary key
		,MEASURE_CAT_DESC varchar(255))

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	-- Members with medical coverage in date range
	insert into #activemem
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers
		@reportingPeriodEndDate,   -- Use last date of period for anchor date 
		@reportingPeriodEndDate,
		'M'	-- Medical Coverage

	-- Measures of interest
	insert into #measures
		(INSIGHT_DEF_SYSID
		,MEASURE_CAT_DESC)
	values
		(123,'Medication Adherence for Diabetes Medications'),
		(124,'Medication Adherence for Hypertension'),
		(125,'Medication Adherence for Cholesterol')

	-- Gather measure detail data
	select
		meas.INSIGHT_DEF_SYSID
		,qmf.MEM_KEY
		,md.MEM_SRCKEY
		,qmrd.MEASURE_CAT
		,qmrd.MEASURE_CAT_DESC
		,qmf.PERIOD_START_DT_KEY
		,qmf.PERIOD_END_DT_KEY
		,qmf.NUMERATOR
		,qmf.DENOMINATOR
	into #adherence
	from HPXR.dbo.vwQLTY_MEAS_FACT qmf
		inner join HPXR.dbo.vwQLTY_MEAS_REF_DIM qmrd
			on qmf.QLTY_MEAS_REF_KEY = qmrd.QLTY_MEAS_REF_KEY
		inner join HPXR.dbo.vwQLTY_MEAS_DIM qmd
			on qmf.QLTY_MEAS_KEY = qmd.QLTY_MEAS_KEY
		inner join HPXR.dbo.vwMEMBER_DIM md
			on qmf.MEM_KEY = md.MEM_KEY
		inner join HPXR.dbo.vwGROUP_SUBGRP_DIM gsd
			on qmf.GRP_SUBGRP_KEY = gsd.GRP_SUBGRP_KEY
		inner join HPXR.dbo.vwDATE_DIM startd
			on qmf.PERIOD_START_DT_KEY = startd.DT_KEY
		inner join HPXR.dbo.vwDATE_DIM endd
			on qmf.PERIOD_END_DT_KEY = endd.DT_KEY
		inner join #measures meas
			on qmrd.MEASURE_CAT_DESC = meas.MEASURE_CAT_DESC
	where startd.DATE_VALUE = @reportingPeriodBeginDate
		and endd.DATE_VALUE = @reportingPeriodEndDate
		--and qmd.RUN_TYPE = 'YTD'				-- Medication adherence data is always rolling year despite being labeled YTD in QLTY_MEAS
		and qmf.DEL_IND = 'N'  -- Record not soft deleted (replaced)
		and gsd.GRP_ID not in
			(
				'G9999999'   -- Dummy Group Claims Sendbacks
				,'GA999999'  -- Dummy Government Claims Sendbacks
				,'NK999999'  -- Dummy Medicaid Claims Sendbacks
				,'GS999999'  -- Send Back Group
				,'G0035890'  -- PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			)


	/*********************************************************************************************************
	Begin Insight Return data for ETL load INTO stage.INSIGHT_RESULTS
	*********************************************************************************************************/
	
	/*********************************************************************************************
	Medication Adherence Measures
	*********************************************************************************************/
	/***********************************************************
	Medication Adherence Measures - by Member
	***********************************************************/

	select
		ad.INSIGHT_DEF_SYSID
		,5 as INSIGHT_INST_DEF_SYSID
		,6 as INSIGHT_DATA_SRC_SYSID
		,14 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@reportingPeriodEndDate,112) as REPORT_YEARMO
		,'Rolling Year' as PERIOD_CODE
		,@reportingPeriodBeginDate as [PERIOD_START_DATE]
		,@reportingPeriodEndDate as [PERIOD_END_DATE]
		,null as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(ad.MEM_SRCKEY,-1) as MEM_ID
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
		,ad.NUMERATOR as [RESULT_NUM]	
		,ad.DENOMINATOR as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #activemem actMem
		inner join #adherence ad
			on actMem.MEM_KEY = ad.MEM_KEY

	/***********************************************************
	End Medication Adherence Measures - by Member
	***********************************************************/
	/*********************************************************************************************
	End Medication Adherence Measures
	*********************************************************************************************/


	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/

	if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#measures')  is not null drop table #measures
	if object_id('tempdb..#adherence') is not null drop table #adherence


END
GO

 IF OBJECT_ID('dbo.spInsightPGMedicationAdherence') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGMedicationAdherence >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGMedicationAdherence >>>'
GO
