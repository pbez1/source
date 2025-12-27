USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spInsightScheduleContraintMet]    Script Date: 10/10/2018 1:37:55 PM ******/
DROP PROCEDURE [dbo].[spInsightScheduleContraintMet]
GO

/****** Object:  StoredProcedure [dbo].[spInsightScheduleContraintMet]    Script Date: 10/10/2018 1:37:55 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[spInsightScheduleContraintMet]  
(
	@overrideYearMonth int = null
)
AS
/* test

exec spInsightScheduleContraintMet 201808
select * from  HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET

*/
-- ============================================================================
-- Name:    spInsightScheduleContraintMet.SQL
-- Auth:    James Hanson
-- Date:    201-10-10
-- Desc:    Populates a table that tells us if certain sets of data are current through the prior month (or an override month)
--          
-- Modifications:
-- Date			Name			Description
-- 2018-10-10	James Hanson	Creation of Sproc 
-- 2018-11-07	James Hanson	Adding Contstraint for NYU ED and Charlson Commorbidity
-- 2019-01-07	James Hanson	Adding constraint for ACA Condition Codes to be in INSIGHT_FACT (Modified Truven Risk Score depends on that)
--
-- ============================================================================


BEGIN

    SET NOCOUNT ON

	if @overrideYearMonth is null
		set @overrideYearMonth = convert(varchar(6),dateadd(mm,-1,getdate()),112)

	Truncate Table HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET


	INSERT INTO HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET
	select 
		'MI\CC' as CONSTRAINT_NAME
		,'Member Insight & Complex Case table in ANALYTICS_ADHOC' as CONSTRAINT_DESC
		,case 
			when convert(varchar(6),max(PAID_THROUGH),112) >= @overrideYearMonth
				then 1 
			else 0 
		end as DATA_LOADED_THROUGH_PRIOR_MONTH
	from ANALYTICS_ADHOC.dbo.MEMBER_INSIGHT with (nolock)

	INSERT INTO HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET
	select 
		'HEDIS YTD' as CONSTRAINT_NAME
		,'HEDIS YTD in QLTY_MEAS Model'  as CONSTRAINT_DESC
		,case 
			when convert(varchar(6),max(endDate.DATE_VALUE),112) >= @overrideYearMonth
				then 1 
			else 0 
		end as DATA_LOADED_THROUGH_PRIOR_MONTH
	from HPXR.dbo.QLTY_MEAS_FACT qmf with (nolock)
		join HPXR.dbo.QLTY_MEAS_DIM qmd with (nolock)
			on qmf.QLTY_MEAS_KEY = qmd.QLTY_MEAS_KEY
		join HPXR.dbo.QLTY_MEAS_REF_DIM qmr with (nolock)
			on qmf.QLTY_MEAS_REF_KEY = qmr.QLTY_MEAS_REF_KEY
		join HPXR.dbo.DATE_DIM endDate with (nolock)
			on qmf.PERIOD_END_DT_KEY = endDate.DT_KEY
	where
		qmr.PROGRAM_SRC like 'HEDIS%'
		and
		qmd.RUN_TYPE = 'YTD'

	INSERT INTO HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET
	select 
		'QIM' as CONSTRAINT_NAME 
		,'QIM YTD in QLTY_MEAS Model'  as CONSTRAINT_DESC
		,case 
			when convert(varchar(6),max(endDate.DATE_VALUE),112) >= @overrideYearMonth
				then 1 
			else 0 
		end as DATA_LOADED_THROUGH_PRIOR_MONTH
	from HPXR.dbo.QLTY_MEAS_FACT qmf with (nolock)
		join HPXR.dbo.QLTY_MEAS_DIM qmd with (nolock)
			on qmf.QLTY_MEAS_KEY = qmd.QLTY_MEAS_KEY
		join HPXR.dbo.QLTY_MEAS_REF_DIM qmr with (nolock)
			on qmf.QLTY_MEAS_REF_KEY = qmr.QLTY_MEAS_REF_KEY
		join HPXR.dbo.DATE_DIM endDate with (nolock)
			on qmf.PERIOD_END_DT_KEY = endDate.DT_KEY
	where
		qmr.PROGRAM_SRC like 'QIM%'
		and
		qmd.RUN_TYPE = 'YTD'

	INSERT INTO HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET
	select
		'IBNR Completion Factors' as CONSTRAINT_NAME
		,'IBNR Completion Factor in HPXR'  as CONSTRAINT_DESC
		 ,case 
			when convert(varchar(6),max(PAID_THROUGH_YRMO),112) >= @overrideYearMonth
				then 1 
			else 0 
		end as DATA_LOADED_THROUGH_PRIOR_MONTH
	from HPXR.dbo.RPT_COMPLETION_FACTORS

	INSERT INTO HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET
	select
		'ANALYTICS Tables' as CONSTRAINT_NAME
		,'ANALYTICS Tables Processed'  as CONSTRAINT_DESC
		,case 
			when convert(varchar(6),max(payment_dt),112) >= @overrideYearMonth
				then 1 
			else 0 
		end as DATA_LOADED_THROUGH_PRIOR_MONTH
		
	from [ANALYTICS_DATA].dbo.[PHYS]

	INSERT INTO HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET
	select
		'NYU ED' as CONSTRAINT_NAME
		,'NYU ED Table Populated'  as CONSTRAINT_DESC
		,case 
			when convert(varchar(6),max(payment_dt),112) >= @overrideYearMonth
				then 1 
			else 0 
		end as DATA_LOADED_THROUGH_PRIOR_MONTH
		
	from AUX_DATA.dbo.vwNYU_EDclaims

	INSERT INTO HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET
	select
		'Charlson Comorbidity' as CONSTRAINT_NAME
		,'Charlson Comorbidity Table Populated'  as CONSTRAINT_DESC
		,case 
			when convert(varchar(6),max(PaidEndDate),112) >= @overrideYearMonth
				then 1 
			else 0 
		end as DATA_LOADED_THROUGH_PRIOR_MONTH
		
	from AUX_DATA.dbo.vwCCI_CharlsonComorbidityIndex

	INSERT INTO HPXR_STAGE.stage.INSIGHT_SCHEDULE_CONTRAINT_MET
	select 
		'ACA Conditions - INSIGHT_FACT' as CONSTRAINT_NAME
		,'ACA Conditions are in INSIGHT_FACT'  as CONSTRAINT_DESC
		,case 
			when left(max(PERIOD_QLFR_DT_KEY),6) >= @overrideYearMonth
				then 1 
			else 0 
		end as DATA_LOADED_THROUGH_PRIOR_MONTH
	from INSIGHT_FACT i
		join INSIGHT_DIM id
			on i.INSIGHT_KEY = id.INSIGHT_KEY
		join PERIOD_DIM per
			on i.PERIOD_KEY = per.PERIOD_KEY
	where
		id.INSIGHT_PROCESS_GRP = 'ACA Conditions'
		and
		left(i.PERIOD_END_DT_KEY,6) >= @overrideYearMonth
		and
		left(i.PERIOD_QLFR_DT_KEY,6) >= @overrideYearMonth
		and 
		PERIOD_CD = 'Rolling Year'

END
GO



