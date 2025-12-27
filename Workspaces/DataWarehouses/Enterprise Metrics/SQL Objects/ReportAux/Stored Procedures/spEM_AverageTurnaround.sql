USE [ReportAux]
GO

/****** Object:  StoredProcedure [dbo].[spEM_AverageTurnaround]    Script Date: 9/7/2016 9:41:51 AM ******/
DROP PROCEDURE IF EXISTS [dbo].[spEM_AverageTurnaround]
GO

/****** Object:  StoredProcedure [dbo].[spEM_AverageTurnaround]    Script Date: 9/7/2016 9:41:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[spEM_AverageTurnaround]
	@startdate datetime
	,@enddate datetime
AS
--execute [dbo].[spEM_AverageTurnaround] '1/1/2016','1/31/2016'
-- ************************************************************************
-- Procedure Name: dbo.spEM_AverageTurnaround		
-- Creation Date: 12/26/2011							
-- Copyright: PacificSource					
-- Written by: James Hanson				
-- Purpose: Pulls Facets Claim Turnaround Times for Medicare and Medicaid. Used in the KPI report.
-- Data Modifications: <any modifications to tables>			
-- Last Development/Refinement Edit: 12/6/2011				
--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	10/28/2011	James Hanson	Intial creation of sproc.
--	2/28/2012	James Hanson	Added in query to pull metric for % of claims paid within 30 days
--	4/2/2012	James Hanson	Added a convert to text for the Comments column
--	2015-07-09	James Hanson	Modifying to include Medicaid and to return formatting in line with Enterprise Metrics
--								Added in new Status Codes to capture Medicaid Claims History
--	2016-09-02	James Hanson	Added in the following new measures:
--								Claims Turnaround - Commercial - PacificSource - Dental
--								Claims Turnaround - Commercial - PacificSource - Medical
--								Claims Turnaround - Commercial - PSA - Dental
--								Claims Turnaround - Commercial - PSA - Medical
--								% of Claims Paid within 30 Days - Commercial - PacificSource
--								% of Claims Paid within 30 Days - Commercial - PSA
--	2017-11-13	Thomas Perkins	Split query into Summary and Detail in order to report out the detail monthly
--	2017-11-30	James hanson	Removed the insert into exec call as this bombs the SSIS package that loads this data into the target tables (the SSIS call uses an insert into exec to get the data in the source transfomration and sql server doesn't allow next insert into exec calls
-- ************************************************************************


BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	set nocount on

	declare 
		@currDateTime datetime
		,@currShortDate datetime
			
		set @currDateTime = getdate()
		set @currShortDate = convert(datetime,convert(varchar,@currDateTime,112))

	create table #tempTurnAround
	(
		CLIENT_ID varchar(2)
		,BUS_CLIENT varchar(100)
		,CLAIM_LINE_TYPE_CD varchar(10)
		,CLAIM_ID varchar(50)
		,ReceivedDate DATETIME
		,PaidDate DATETIME
		,TurnAroundTime int
	)


	--pull raw data
	INSERT INTO #tempTurnAround
	select distinct
			grp.CLIENT_ID
			,grp.BUS_CLIENT
			,cld.CLAIM_LINE_TYPE_CD
			,cf.CLAIM_ID
			--,cf.CLAIM_NUM
			--,pd.PROD_CAT_DESC
			,ddRec.DATE_VALUE as ReceivedDate
			,ddPaid.DATE_VALUE as PaidDate
			--,ddClean.DATE_VALUE as CleanDate
			--,datediff(dd,case ddClean.DATE_VALUE when '1753-01-01' then ddRec.DATE_VALUE else ddClean.DATE_VALUE end,ddPaid.DATE_VALUE) as TurnAroundTime
			,datediff(dd,ddRec.DATE_VALUE,ddPaid.DATE_VALUE) as TurnAroundTime
		from HPXR.dbo.CLAIM_FACT cf with (nolock)
			join HPXR.dbo.CLAIM_DIM cd with (nolock) on cf.CLAIM_KEY = cd.CLAIM_KEY
			join HPXR.dbo.GROUP_SUBGRP_DIM grp with (nolock) on cf.GRP_SUBGRP_KEY = grp.GRP_SUBGRP_KEY
			join HPXR.dbo.DATE_DIM ddPaid with (nolock) on cf.PD_DT_KEY = ddPaid.DT_KEY
			join HPXR.dbo.DATE_DIM ddClean with (nolock) on cf.CLEAN_CLAIM_DT_KEY = ddClean.DT_KEY
			join HPXR.dbo.DATE_DIM ddRec with (nolock) on cf.RCVD_DT_KEY = ddRec.DT_KEY
			join HPXR.dbo.PRODUCT_DIM pd with (nolock) on cf.PROD_KEY = pd.PROD_KEY
			join HPXR.dbo.CLAIM_LINE_DIM cld  with (nolock) on cf.CLAIM_LINE_KEY = cld.CLAIM_LINE_KEY
		where
			cd.STS_CD IN ('02','91','81','89')
			and
			ddPaid.DATE_VALUE between @startdate and @enddate
			and
			ddPaid.DATE_VALUE >= ddRec.DATE_VALUE
			and
			grp.GRP_ID NOT IN ('G9999999','GS999999','G999998','G9999998')
			and
			coalesce(cf.[ADJSTD_CLAIM_ID],'')= ''	--look at adjusted claims, are they excluded?
			and
			coalesce(cf.[CREATED_FROM_CLAIM_ID],'') = ''	--converted adjusted
			and
			pd.PROD_CAT_DESC <> 'Pharmacy'
			and 
			datediff(dd,ddRec.DATE_VALUE,ddPaid.DATE_VALUE) is not null
			and 
			cd.SOURCE_CD not in ('ADV','WD','CD','ODS')	--Exclude DCO Claims

		--final query

		-- GA (Medicare)

		--Average Turnaround Time
		select 
			'341' as MetricID	--Professional 
			,sum(TurnAroundTime) as NumeratorValue
			,count(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE CLIENT_ID = 'GA'

		UNION
				
		--Paid Within 30 days
		select 
			'340' as MetricID	--Professional 
			,sum(case when TurnAroundTime <= 30 then 1 else 0 end) as NumeratorValue
			,COUNT(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE CLIENT_ID = 'GA'
		
		UNION

		--GK (Medicaid)
		--Average Turnaround Time
		select 
			'1' as MetricID	--Professional 
			,sum(TurnAroundTime) as NumeratorValue
			,count(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE CLIENT_ID = 'GK'

		UNION
				
		--Paid Within 30 days
		select 
			'6' as MetricID	--Professional 
			,sum(case when TurnAroundTime <= 30 then 1 else 0 end) as NumeratorValue
			,COUNT(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE CLIENT_ID = 'GK'
	
	UNION

	--Claims Turnaround - Commercial - PacificSource - Dental
		--Average Turnaround Time
		select 
			'477' as MetricID	--Professional 
			,sum(TurnAroundTime) as NumeratorValue
			,count(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE 
			BUS_CLIENT = 'PacificSource'
			and
			CLAIM_LINE_TYPE_CD = 'D'

	UNION

	--Claims Turnaround - Commercial - PacificSource - Medical
		--Average Turnaround Time
		select 
			'500' as MetricID	--Professional 
			,sum(TurnAroundTime) as NumeratorValue
			,count(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE 
			BUS_CLIENT = 'PacificSource'
			and
			CLAIM_LINE_TYPE_CD = 'M'

			UNION

	--% of Claims Paid within 30 Days - Commercial - PacificSource
		--Paid Within 30 days
		select 
			'480' as MetricID	--Professional 
			,sum(case when TurnAroundTime <= 30 then 1 else 0 end) as NumeratorValue
			,COUNT(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE
			BUS_CLIENT = 'PacificSource'

	UNION

	--Claims Turnaround - Commercial - PSA - Dental
		--Average Turnaround Time
		select 
			'479' as MetricID	--Professional 
			,sum(TurnAroundTime) as NumeratorValue
			,count(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE 
			BUS_CLIENT = 'PacificSource Administrators (PSA)'
			and
			CLAIM_LINE_TYPE_CD = 'D'

	UNION
	--Claims Turnaround - Commercial - PSA - Medical
		--Average Turnaround Time
		select 
			'478' as MetricID	--Professional 
			,sum(TurnAroundTime) as NumeratorValue
			,count(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE 
			BUS_CLIENT = 'PacificSource Administrators (PSA)'
			and
			CLAIM_LINE_TYPE_CD = 'M'
	UNION

	--% of Claims Paid within 30 Days - Commercial - PSA
		--Paid Within 30 days
		select 
			'481' as MetricID	--Professional 
			,sum(case when TurnAroundTime <= 30 then 1 else 0 end) as NumeratorValue
			,COUNT(*) as DenominatorValue
			,@startdate as PeriodDateStart
			,@enddate as PeriodDateEnd
			,0 as Deleted
			,NULL as Comments
		from #tempTurnAround
		WHERE
			BUS_CLIENT = 'PacificSource Administrators (PSA)'

	drop table #tempTurnAround
	
END



GO


