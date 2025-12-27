USE HPXR
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGQualityMeasures') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGQualityMeasures
    IF OBJECT_ID('dbo.spInsightPGQualityMeasures') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGQualityMeasures >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGQualityMeasures >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date:  2017-11-21
Description:  Returns HEDIS/QIM Quality Measure numer/denom status
Insight Process Group:  Quality Measures
Insight Names, Instances:

	HEDIS AAB - Avoidance of Antibiotic Treatment in Adults With Acute Bronchitis
	HEDIS ABA - Adult BMI Assessment
	HEDIS ADD - Follow-Up Care for Children Prescribed Attention-Deficit/Hyperactivity Disorder (ADHD) Medication - Continuation and Maintenance Phase
	HEDIS ADD - Follow-Up Care for Children Prescribed Attention-Deficit/Hyperactivity Disorder (ADHD) Medication - Initial Phase
	HEDIS AMM - Antidepressant Medication Management - Effective Acute Phase Treatment
	HEDIS AMM - Antidepressant Medication Management - Effective Continuation Phase Treatment
	HEDIS ART - Disease Modifying Anti-Rheumatic Drug Therapy in Rheumatoid Arthritis
	HEDIS AWC - Adolescent Well-Care Visits
	HEDIS BCS - Breast Cancer Screening
	HEDIS CBP - Controlling High Blood Pressure
	HEDIS CCS - Cervical Cancer Screening
	HEDIS CDC - Comprehensive Diabetes Care - Blood Pressure Controlled <140/80mm Hg
	HEDIS CDC - Comprehensive Diabetes Care - Blood Pressure Controlled <140/90mm Hg
	HEDIS CDC - Comprehensive Diabetes Care - Eye Exam
	HEDIS CDC - Comprehensive Diabetes Care - HbA1c Control (<7.0%) for a Selected Population
	HEDIS CDC - Comprehensive Diabetes Care - HbA1c Control (<8.0%)
	HEDIS CDC - Comprehensive Diabetes Care - HbA1c Control (<9.0%)
	HEDIS CDC - Comprehensive Diabetes Care - HbA1c Testing
	HEDIS CDC - Comprehensive Diabetes Care - LDL-C Level <100mg/dL
	HEDIS CDC - Comprehensive Diabetes Care - LDL-C Screening
	HEDIS CDC - Comprehensive Diabetes Care - Medical Attention for Nephropathy
	HEDIS CHL - Chlamydia Screening in Women
	HEDIS COL - Colorectal Cancer Screening
	HEDIS CWP - Appropriate Testing for Children With Pharyngitis
	HEDIS D11 - Medication Adherence for Diabetes Medications (Beware, MEASURE_CAT designation can change year to year.  Also, it's a homegrown measure, not HEDIS.)
	HEDIS D12 - Medication Adherence for Hypertension (Beware, MEASURE_CAT designation can change year to year.  Also, it's a homegrown measure, not HEDIS.)
	HEDIS D13 - Medication Adherence for Cholesterol (Beware, MEASURE_CAT designation can change year to year.  Also, it's a homegrown measure, not HEDIS.)
	HEDIS HPC - Hospitalization for Potentially Preventable Complications
	HEDIS IMA - Immunizations for Adolescents
	HEDIS MMA - Medication Management for People With Asthma - Medication Compliance 50%
	HEDIS MMA - Medication Management for People With Asthma - Medication Compliance 75%
	HEDIS MRP - Medication Reconciliation Post-Discharge
	HEDIS OMW - Osteoporosis Management in Women Who Had a Fracture
	HEDIS PCR - Plan All-Cause Readmissions
	HEDIS SPC - Statin Therapy for Patients With Cardiovascular Disease
	HEDIS SPD - Statin Therapy for Patients With Diabetes
	HEDIS WCC - Weight Assessment and Counseling for Nutrition and Physical Activity for Children/Adolescents - BMI Percentile
	HEDIS WCC - Weight Assessment and Counseling for Nutrition and Physical Activity for Children/Adolescents - Counseling for Nutrition
	HEDIS WCC - Weight Assessment and Counseling for Nutrition and Physical Activity for Children/Adolescents - Counseling for Physical Activity
	QIM AWC - Adolescent Well Care Visits
	QIM CIS - Childhood Immunization Status
	QIM COL - Colorectal Cancer Screening
	QIM DSC - Dental Sealants on Permanent Molars for Children
	QIM DVS - Developmental Screening in the First Three Years of Life
	QIM ECU - Effective Contraceptive Use
	QIM FUH - Follow-Up after Hospitalization for Mental Illness
	QIM PPC - Timeliness of Prenatal Care
	QIM SBT - Alcohol and Drug Misuse:  Screening, Brief Intervention and Referral to Treatment (SBIRT)


Change Log:
Date			User				Description of Change
2017-11-21		Jeff Stevens		Created Sproc
2018-11-28		James Hanson		Identified an issue where multiple records for a single member and time period were being returned. Details are as follows:
									PCR and MRP Measures - multiple results can occur due to multiple admissions. We should sum these up.
									Other Measures (e.g. AMM, CDC, and MMA) can have multiple records at the source if they were identified via multiple means (more than one FILE_ID).
										For these, a select distinct should resolve.
2018-12-19		James Hanson		The distinct wasn't enough... there are a handful of records with more than one result. I am taking the max of the Num and Den to resolve (defaulting to higher num value).
2019-02-11     Jeff Stevens      Added exclusion to favor COL Medicaid records to source from the QIM data over Verscend/Cotiviti software
2019-02-18     Jeff Stevens      Adding the following measures:
												HEDIS
												-	AAB - Avoidance of Antibiotic Treatment in Adults With Acute Bronchitis
												-	CBP - Controlling High Blood Pressure
												-	CHL - Chlamydia Screening in Women
												-	SPC - Statin Therapy for Patients With Cardiovascular Disease

												QIM
												-	AWC - Adolescent Well Care Visits
												-	CIS - Childhood Immunization Status
												-	DSC - Dental Sealants on Permanent Molars for Children
												-	DVS - Developmental Screening in the First Three Years of Life
												-	ECU - Effective Contraceptive Use
												-	FUH - Follow-Up after Hospitalization for Mental Illness
												-	PPC - Timeliness of Prenatal Care
												-	SBT - Alcohol and Drug Misuse:  Screening, Brief Intervention and Referral to Treatment (SBIRT)
2019-03-01     Jeff Stevens      Removing active member requirement
2019-04-16     Jeff Stevens      Adding the following measures:
												HEDIS
												-	ABA - Adult BMI Assessment
												-	AWC - Adolescent Well-Care Visits
												-	CWP - Appropriate Testing for Children With Pharyngitis
												-	IMA - Immunizations for Adolescents
												-	SPD - Statin Therapy for Patients With Diabetes
												-  WCC - Weight Assessment and Counseling for Nutrition and Physical Activity for Children/Adolescents - BMI Percentile
												-  WCC - Weight Assessment and Counseling for Nutrition and Physical Activity for Children/Adolescents - Counseling for Nutrition
												-  WCC - Weight Assessment and Counseling for Nutrition and Physical Activity for Children/Adolescents - Counseling for Physical Activity
2019-04-19     Jeff Stevens      Removing the medication adherence measures that I accidentally added

***********************************************************************************************************************************/

--Test Script
--exec spInsightPGQualityMeasures '01/01/2018','12/31/2018','YTD - Month End'

CREATE PROCEDURE dbo.spInsightPGQualityMeasures
	@reportingPeriodBeginDate datetime     -- Period start (incurred start)
	,@reportingPeriodEndDate  datetime     -- Period end (incurred end)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @reportingPeriodBeginDate datetime = '01/01/2018'
	--	,@reportingPeriodEndDate datetime = '12/31/2018'
	--	,@periodCode varchar(25) = 'YTD - Month End'


	/***********************************************************
	Temp tables
	***********************************************************/

	--drop table if exists #activemem
	drop table if exists #measures
	drop table if exists #HEDIS

	--create table #activemem
	--	(MEM_KEY int primary key)

	create table #measures
		(INSIGHT_DEF_SYSID int
		,INSIGHT_DATA_SRC_SYSID int
		,MEASURE_CAT varchar(255)
		,MEASURE_CAT_DESC varchar(255)
		,MEASURE_NAME varchar(100)
		,PROGRAM_SRC varchar(50)
		,SUM_FLG bit)

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/

	---- Members with medical coverage in date range
	--insert into #activemem
	--	(MEM_KEY)
	--exec HPXR.dbo.spInsightGetActiveMembers
	--	@reportingPeriodEndDate,   -- Use last date of period for anchor date 
	--	@reportingPeriodEndDate,
	--	'M'	-- Medical Coverage

	-- Measures of interest
	insert into #measures
		(INSIGHT_DEF_SYSID
		,INSIGHT_DATA_SRC_SYSID
		,MEASURE_CAT
		,MEASURE_CAT_DESC
		,MEASURE_NAME
		,PROGRAM_SRC
		,SUM_FLG)
	values
	-- HEDIS
		(242,9,'AAB',null,'General Measure Data','HEDIS',0),
		(243,9,'ADD',null,'Continuation and Maintenance Phase','HEDIS',0),
		(244,9,'ADD',null,'Initial Phase','HEDIS',0),
		(245,9,'AMM',null,'Effective Acute Phase Treatment','HEDIS',0),
		(246,9,'AMM',null,'Effective Continuation Phase Treatment','HEDIS',0),
		(247,9,'ART',null,'General Measure Data','HEDIS',0),
		(248,9,'BCS',null,'General Measure Data','HEDIS',0),
		(249,9,'CBP',null,'General Measure Data','HEDIS',0),
		(250,9,'CCS',null,'General Measure Data','HEDIS',0),
		(251,9,'CDC',null,'Blood Pressure Controlled <140/80mm Hg','HEDIS',0),
		(252,9,'CDC',null,'Blood Pressure Controlled <140/90mm Hg','HEDIS',0),
		(253,9,'CDC',null,'Eye Exam','HEDIS',0),
		(254,9,'CDC',null,'HbA1c Control (<7.0%) for a Selected Population','HEDIS',0),
		(255,9,'CDC',null,'HbA1c Control (<8.0%)','HEDIS',0),
		(256,9,'CDC',null,'HbA1c Control (<9.0%)','HEDIS',0),
		(257,9,'CDC',null,'HbA1c Testing','HEDIS',0),
		(258,9,'CDC',null,'LDL-C Level <100mg/dL','HEDIS',0),
		(259,9,'CDC',null,'LDL-C Screening','HEDIS',0),
		(260,9,'CDC',null,'Medical Attention for Nephropathy','HEDIS',0),
		(261,9,'CHL',null,'General Measure Data','HEDIS',0),
		(262,9,'COL',null,'General Measure Data','HEDIS',0),
		(263,9,'HPC',null,'General Measure Data','HEDIS',0),  -- LOWER SCORE IS BETTER!
		(264,9,'MMA',null,'Medication Compliance 50%','HEDIS',0),
		(265,9,'MMA',null,'Medication Compliance 75%','HEDIS',0),
		(266,9,'MRP',null,'General Measure Data','HEDIS',1),  -- Can be in denominator more than once, sum
		(267,9,'OMW',null,'General Measure Data','HEDIS',0),
		(268,9,'PCR',null,'General Measure Data','HEDIS',1),  -- Can be in denominator more than once, sum.  LOWER SCORE IS BETTER!
		(269,9,'SPC',null,'General Measure Data','HEDIS',0),
		(279,9,'ABA',null,'General Measure Data','HEDIS',0),
		(280,9,'AWC',null,'General Measure Data','HEDIS',0),
		(281,9,'CWP',null,'General Measure Data','HEDIS',0),
		(282,9,'IMA',null,'Combo 1 Meningococcal, Tdap/Td','HEDIS',0),
		(283,9,'SPD',null,'General Measure Data','HEDIS',0),
		(284,9,'WCC',null,'BMI Percentile','HEDIS',0),
		(285,9,'WCC',null,'Counseling for Nutrition','HEDIS',0),
		(286,9,'WCC',null,'Counseling for Physical Activity','HEDIS',0),
	-- QIM
		(270,8,'AWC',null,'General Measure Data','QIM - Central Oregon CCO',0),
		(270,8,'AWC',null,'General Measure Data','QIM - Gorge CCO',0),
		(271,8,'CIS',null,'Combo 2','QIM - Central Oregon CCO',0),
		(271,8,'CIS',null,'Combo 2','QIM - Gorge CCO',0),
		(272,8,'COL',null,'General Measure Data','QIM - Central Oregon CCO',0),
		(272,8,'COL',null,'General Measure Data','QIM - Gorge CCO',0),
		(273,8,'DSC',null,'General Measure Data','QIM - Central Oregon CCO',0),
		(273,8,'DSC',null,'General Measure Data','QIM - Gorge CCO',0),
		(274,8,'DVS',null,'General Measure Data','QIM - Central Oregon CCO',0),
		(274,8,'DVS',null,'General Measure Data','QIM - Gorge CCO',0),
		(275,8,'ECU',null,'General Measure Data','QIM - Central Oregon CCO',0),
		(275,8,'ECU',null,'General Measure Data','QIM - Gorge CCO',0),
		(276,8,'FUH',null,'General Measure Data','QIM - Central Oregon CCO',1),  -- Can be in denominator more than once, sum
		(276,8,'FUH',null,'General Measure Data','QIM - Gorge CCO',1),  -- Can be in denominator more than once, sum
		(277,8,'PPC',null,'General Measure Data','QIM - Central Oregon CCO',1),  -- Can be in denominator more than once, sum
		(277,8,'PPC',null,'General Measure Data','QIM - Gorge CCO',1),  -- Can be in denominator more than once, sum
		(278,8,'SBT',null,'General Measure Data','QIM - Central Oregon CCO',0),
		(278,8,'SBT',null,'General Measure Data','QIM - Gorge CCO',0)

	-- Gather measure detail data
	-- Measures that should be distinct and grouped by to filter out possible duplicates
		select meas.INSIGHT_DEF_SYSID
			,meas.INSIGHT_DATA_SRC_SYSID
			,qmf.MEM_KEY
			,md.MEM_SRCKEY
			,qmrd.MEASURE_CAT
			,qmrd.MEASURE_NAME
			,qmf.PERIOD_START_DT_KEY
			,qmf.PERIOD_END_DT_KEY
			,max(isnull(qmf.NUMERATOR,0)) as NUMERATOR
			,max(qmf.DENOMINATOR) as DENOMINATOR
		into #HEDIS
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
				on qmrd.MEASURE_CAT = meas.MEASURE_CAT
					and qmrd.MEASURE_NAME = meas.MEASURE_NAME
					and qmrd.PROGRAM_SRC = meas.PROGRAM_SRC
		where startd.DATE_VALUE = @reportingPeriodBeginDate
			and endd.DATE_VALUE = @reportingPeriodEndDate
			and qmd.RUN_TYPE = 'YTD'
			and qmf.DEL_IND = 'N'  -- Record not soft deleted (replaced)
			and meas.SUM_FLG = 0
			and gsd.GRP_ID not in
				(
					'G9999999'   -- Dummy Group Claims Sendbacks
					,'GA999999'  -- Dummy Government Claims Sendbacks
					,'NK999999'  -- Dummy Medicaid Claims Sendbacks
					,'GS999999'  -- Send Back Group
					,'G0035890'  -- PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
				)
			and rtrim(qmrd.PROGRAM_SRC) + rtrim(qmd.PRODUCT_TYPE) <> 'HEDISMedicaid'  -- Excluding COL Medicaid from the Verscend/Cotiviti software source, use QIM instead
	group by
			meas.INSIGHT_DEF_SYSID
			,meas.INSIGHT_DATA_SRC_SYSID
			,qmf.MEM_KEY
			,md.MEM_SRCKEY
			,qmrd.MEASURE_CAT
			,qmrd.MEASURE_NAME
			,qmf.PERIOD_START_DT_KEY
			,qmf.PERIOD_END_DT_KEY
	UNION ALL
	-- Measures that should be summed
	select meas.INSIGHT_DEF_SYSID
		,meas.INSIGHT_DATA_SRC_SYSID
		,qmf.MEM_KEY
		,md.MEM_SRCKEY
		,qmrd.MEASURE_CAT
		,qmrd.MEASURE_NAME
		,qmf.PERIOD_START_DT_KEY
		,qmf.PERIOD_END_DT_KEY
		,sum(qmf.NUMERATOR) as NUMERATOR
		,sum(qmf.DENOMINATOR) as DENOMINATOR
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
			on qmrd.MEASURE_CAT = meas.MEASURE_CAT
				and qmrd.MEASURE_NAME = meas.MEASURE_NAME
				and qmrd.PROGRAM_SRC = meas.PROGRAM_SRC
	where startd.DATE_VALUE = @reportingPeriodBeginDate
		and endd.DATE_VALUE = @reportingPeriodEndDate
		and qmd.RUN_TYPE = 'YTD'
		and qmf.DEL_IND = 'N'  -- Record not soft deleted (replaced)
		and meas.SUM_FLG = 1
		and gsd.GRP_ID not in
			(
				'G9999999'   -- Dummy Group Claims Sendbacks
				,'GA999999'  -- Dummy Government Claims Sendbacks
				,'NK999999'  -- Dummy Medicaid Claims Sendbacks
				,'GS999999'  -- Send Back Group
				,'G0035890'  -- PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			)
	group by
		meas.INSIGHT_DEF_SYSID
		,meas.INSIGHT_DATA_SRC_SYSID
		,qmf.MEM_KEY
		,md.MEM_SRCKEY
		,qmrd.MEASURE_CAT
		,qmrd.MEASURE_NAME
		,qmf.PERIOD_START_DT_KEY
		,qmf.PERIOD_END_DT_KEY


	/*********************************************************************************************************
	Begin Insight Return data for ETL load INTO stage.INSIGHT_RESULTS
	*********************************************************************************************************/
	
	/*********************************************************************************************
	HEDIS/QIM Quality Measures
	*********************************************************************************************/
	/***********************************************************
	HEDIS/QIM Quality Measures - by Member
	***********************************************************/

	select
		hades.INSIGHT_DEF_SYSID
		,5 as INSIGHT_INST_DEF_SYSID
		,hades.INSIGHT_DATA_SRC_SYSID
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
		,hades.NUMERATOR as [RESULT_NUM]	
		,hades.DENOMINATOR as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #HEDIS hades

	/***********************************************************
	End HEDIS/QIM Quality Measures - by Member
	***********************************************************/
	/*********************************************************************************************
	End HEDIS/QIM Quality Measures
	*********************************************************************************************/


	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/

	--drop table if exists #activemem
	drop table if exists #measures
	drop table if exists #HEDIS


END
GO

 IF OBJECT_ID('dbo.spInsightPGQualityMeasures') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGQualityMeasures >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGQualityMeasures >>>'
GO
