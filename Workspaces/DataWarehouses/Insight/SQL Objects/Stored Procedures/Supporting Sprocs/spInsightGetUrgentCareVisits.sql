USE [HPXR] 
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP PROCEDURE IF EXISTS [dbo].[spInsightGetUrgentCareVisits]
GO

/***********************************************************************************************************************************
Author:	Kevin Stine
Create Date:  2018-09-19
Description:  Returns urgent care visits for supplied incurred through date range
Insight Process Group:  None

Change Log:
Date		User				Description of Change
2018-09-19	Kevin Stine			Created sproc
2018-10-09	James Hanson		Adding logic to exclude Reversal records (Reversal records added as part of CAR deployment in 2018-09). This will make sure the query returns the same result as before

***********************************************************************************************************************************/
--exec [spInsightGetUrgentCareVisits] '8/1/2018','8/31/2018','8/31/2018'
CREATE PROCEDURE [dbo].[spInsightGetUrgentCareVisits]
	@incBeginDate datetime,
	@incEndDate datetime, 
	@pdEndDate datetime 
AS
BEGIN 
	SET NOCOUNT ON;

	create table #dates (
		MEM_DERIVED_ID varchar(25),
		LOB varchar(25),
		service_dt date,
		service_ym int,
		COB bit
	)

	-- Non-COB urgent care visits from OP SAS table (need to add some components to HPXR to duplicate logic)
	insert into #dates ( 
		MEM_DERIVED_ID,
		LOB,
		service_dt,
		service_ym,
		COB
	)
	select replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,service_dt
		,yearmonth as service_ym
		,0
	from ANALYTICS_DATA.dbo.OP
	where service_dt between @incBeginDate and @incEndDate
		and payment_dt <= @pdEndDate
		and (Level_3 = 'Urgent Care'
				or ER = 2
				or pos_code = '20')
		--and STS_CD not in ('81','89')
		and billed >= 0	--exclude reversal claims
		and group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	group by replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,service_dt
		,yearmonth
		
	-- Non-COB urgent care visits from PHYS SAS table
	insert into #dates (
		MEM_DERIVED_ID,
		LOB,
		service_dt,
		service_ym,
		COB
	)
	select replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,service_dt
		,yearmonth as service_ym
		,0
	from ANALYTICS_DATA.dbo.PHYS
	where service_dt between @incBeginDate and @incEndDate
		and payment_dt <= @pdEndDate
		and (Level_3 = 'Urgent Care'
				or ER = 2
				or pos_code = '20')
		--and STS_CD not in ('81','89')
		and billed >= 0	--exclude reversal claims
		and group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	group by replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,service_dt
		,yearmonth

	-- COB urgent care visits from OTHER table
	insert into #dates (
		MEM_DERIVED_ID,
		LOB,
		service_dt,
		service_ym,
		COB
	)
	select replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,service_dt
		,yearmonth as service_ym
		,1
	from ANALYTICS_DATA.dbo.OTHER
	where service_dt between @incBeginDate and @incEndDate
		and payment_dt <= @pdEndDate
		and (Level_3 = 'Urgent Care'
				or ER = 2
				or pos_code = '20')
		and Level_1 in ('COB','Medicare')
		--and STS_CD not in ('81','89')
		and billed >= 0	--exclude reversal claims
		and group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	group by replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,service_dt
		,yearmonth

	select 
		MEM_DERIVED_ID, 
		LOB, 
		service_dt, 
		service_ym, 
		COB 
	from #dates

END 
GO