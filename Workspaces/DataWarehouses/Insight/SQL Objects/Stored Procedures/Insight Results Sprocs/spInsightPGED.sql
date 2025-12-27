USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGED') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGED
    IF OBJECT_ID('dbo.spInsightPGED') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGED >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGED >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	James Hanson
Create Date: 2017-03-17
Description: Return ED Visits for Active Members (includes a result of 0 when no ED vists) and Termed Members with > 0 visits
Insight Process Group: ED
Insight Names, Instances:
	ED Visits - COB Claims Excluded
		by Member
	ED Visits - Accident - COB Claims Excluded
		by Member
	ED Visits - Non-Accident - COB Claims Excluded
		by Member
	ED Visits - COB Claims Included
		by Member
	ED Visits - Accident - COB Claims Included
		by Member
	ED Visits - Non-Accident - COB Claims Included
		by Member
	Completed ED Visits - COB Claims Excluded
		by Member
	Completed ED Visits - Accident - COB Claims Excluded
		by Member
	Completed ED Visits - Non-Accident - COB Claims Excluded
		by Member
	Completed ED Visits - COB Claims Included
		by Member
	Completed ED Visits - Accident - COB Claims Included
		by Member
	Completed ED Visits - Non-Accident - COB Claims Included
		by Member
	Last ED Visit - COB Claims Excluded
		by Member
	Last ED Visit - COB Claims Included
		by Member

Change Log:
Date		User			Description of Change
2017-03-17	James Hanson	Created initial sproc
2017-03-17	James Hanson	Added Period Qualifer Date. Set as @pdEndDate.
2017-03-30	Jeff Stevens	Added completed ED visits insight
2017-04-04	James Hanson	Adding exlcusion for Dummy Groups Members for "Claims Sendbacks"
2017-04-11	James Hanson	Adding in new Insight measures for ED - Accident and ED - Non Accident
2017-05-05	Jeff Stevens	Added all combinations of accident/non-accident and including/excluding COB claims
2017-05-09	Jeff Stevens	Added exclusion for members of another sendback group:  GS999999
2017-05-10	Jeff Stevens	Adding remaining INSIGHT_DEF_SYSID assignments
2017-05-15	James Hanson	All numerical results need to be converted to a decimal(18,4) to prevent truncation and force rounding
							Making the necessary changes
2017-07-28	James Hanson	Adding PROD_DIM and CLASS_PLAN_DIM values (null so ETL will look them up)
2017-08-02	James Hanson	Adding logic to do the following:
							If multiple service dates exist on a single claim take the minimum service date
							If a Member - Service Date combination is found on both the OP and Other table priortize OP table in terms of COB and Accident
							If a member - Service Date combination with differnt Accident flags are found on a single table prioritize Accident = 1
2017-08-02	James Hanson	Added PROD_CAT_CD to results. Set as NULL as this is a 
2017-08-07	James Hanson	Added logic to Other table to find only COB records: Level_1 in ('COB','Medicare')
2017-11-27	James Hanson	Adding in Medical Avoidable ED measures. Will be applied to the following ED measures:
							ED Visits - COB Claims Excluded
							ED Visits - COB Claims Included
							Completed ED Visits - COB Claims Excluded
							Completed ED Visits - COB Claims Included
2018-01-15	James Hanson	Updating code to not load records with 0 value result
2018-01-30	Jeff Stevens	Added Last ED visit date Insights
2018-02-14	Jeff Stevens	Modified Last ED visit date to look back 12 months from report end date
2018-04-10	James Hanson	Removed STS_CD exclusions of 81 and 89 as we have determined that we want to bring in converted claims to get back to early 2015 data
2018-10-09	James Hanson	Adding logic to exclude Reversal records (Reversal records added as part of CAR deployment in 2018-09). This will make sure the query returns the same result as before
2019-01-28	James Hanson	Removed @incBeginDate12 filter - we will be running the 12 month Last visit by passing 12 month date spans now (change becuase we want to stored 12 month ED Visit counts, etc as well)
2019-02-12	James Hanson	Added logic to exclude certain measures for being ran for certain ranges (periods) (e.g. only ED Visits - COB Claims Included NBR needs to be ran for more than one month ranges but otheres shouldn't)

***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGED '12/1/2018','12/31/2018','12/31/2018','Month'

CREATE PROCEDURE dbo.spInsightPGED
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @incBeginDate datetime = '09/01/2017'
	--	,@incEndDate datetime = '09/30/2017'
	--	,@pdEndDate datetime = '12/31/2017'
	--	,@periodCode varchar(25) = 'Month'


	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	-- Additional date parameter to represent 12 months prior to report end date for last ED visit date Insights
	--declare @incBeginDate datetime = dateadd(yy,-1,dateadd(dd,1,@incEndDate))

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	--if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#EDdates')                       is not null drop table #EDdates
	if object_id('tempdb..#EDVisit_MinSvcDt')              is not null drop table #EDVisit_MinSvcDt
	if object_id('tempdb..#EDVisit_MinSvcDt_ClaimRemoved') is not null drop table #EDVisit_MinSvcDt_ClaimRemoved
	if object_id('tempdb..#EDVisit_Final')                 is not null drop table #EDVisit_Final
	if object_id('tempdb..#EDcounts')                      is not null drop table #EDcounts
	if object_id('tempdb..#LastEDVisitDt')                 is not null drop table #LastEDVisitDt
	if object_id('tempdb..#cf')                            is not null drop table #cf
		
	--create table #activemem
	--	(MEM_KEY int primary key)

	create table #EDdates
		(MEM_DERIVED_ID varchar(25)
		,LOB varchar(25)
		,ClaimID varchar(20)
		,service_dt date
		,service_ym int
		,COB bit
		,Accident bit
		,Src varchar(20)
		,AvoidableED_MediCal tinyint
		)

	create table #EDcounts
		(MEM_DERIVED_ID varchar(25)
		,LOB varchar(25)
		,service_ym int

		,ED_Cob tinyint
		,ED_Cob_Acc tinyint
		,ED_Cob_NoAcc tinyint
		
		,ED_NoCob tinyint
		,ED_NoCob_Acc tinyint
		,ED_NoCob_NoAcc tinyint

		,ED_Cob_Avoidable_MediCal tinyint
		--,ED_Cob_Acc_Avoidable_MediCal tinyint
		--,ED_Cob_NoAcc_Avoidable_MediCal tinyint
		
		,ED_NoCob_Avoidable_MediCal tinyint
		--,ED_NoCob_Acc_Avoidable_MediCal tinyint
		--,ED_NoCob_NoAcc_Avoidable_MediCal tinyint
		)

	create table #LastEDVisitDt
		(MEM_DERIVED_ID varchar(25)
		,COBFlag bit
		,last_service_dt date)

	create table #cf
		(LOB varchar(50)
		,SERVICE_YRMO int
		,ACTUAL_AMT money
		,ESTIMATED_AMT money
		,COMP_FACT float)


	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	
	-- Members with medical coverage in date range
	--insert into #activemem
	--	(MEM_KEY)
	--exec HPXR.dbo.spInsightGetActiveMembers
	--	@incBeginDate,
	--	@incEndDate,
	--	'M'	-- Medical Only

	-- Non-COB ED visits from SAS (need to add some components to HPXR to duplicate logic)
	-- Accident diagnosis codes provided by Patrick Hansen
	insert into #EDdates
		(MEM_DERIVED_ID
		,LOB
		,ClaimID
		,service_dt
		,service_ym
		,COB
		,Accident
		,Src
		,AvoidableED_MediCal)
	select replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,claim_no
		,service_dt
		,yearmonth as service_ym
		,0
		,max(case
			when Dx_type = 0 and Primary_Dx between 'K0841' and 'K08419' then 1
			when Dx_type = 0 and Primary_Dx between 'M125'  and 'M1259'  then 1
			when Dx_type = 0 and Primary_Dx like 'S%' then 1
			when Dx_type = 0 and Primary_Dx like 'T%' then 1
			when Dx_type = 0 and Primary_Dx like 'V%' then 1
			when Dx_type = 0 and Primary_Dx like 'W%' then 1
			when Dx_type = 0 and Primary_Dx like 'X%' then 1
			when Dx_type = 0 and Primary_Dx like 'Y%' then 1
			when Dx_type = 9 and Primary_Dx between '506'   and '5089'  then 1
			when Dx_type = 9 and Primary_Dx between '52511' and '52511' then 1
			when Dx_type = 9 and Primary_Dx between '7161'  and '71619' then 1
			when Dx_type = 9 and Primary_Dx between '7231'  and '7231'  then 1
			when Dx_type = 9 and Primary_Dx between '72882' and '7296'  then 1
			when Dx_type = 9 and Primary_Dx between '800'   and '836'   then 1
			when Dx_type = 9 and Primary_Dx between '83650' and '8399'  then 1
			when Dx_type = 9 and Primary_Dx between '850'   and '9114'  then 1
			when Dx_type = 9 and Primary_Dx between '9116'  and '9124'  then 1
			when Dx_type = 9 and Primary_Dx between '9126'  and '9134'  then 1
			when Dx_type = 9 and Primary_Dx between '9136'  and '9154'  then 1
			when Dx_type = 9 and Primary_Dx between '9156'  and '9162'  then 1
			when Dx_type = 9 and Primary_Dx between '9164'  and '9164'  then 1
			when Dx_type = 9 and Primary_Dx between '9166'  and '9599'  then 1
			when Dx_type = 9 and Primary_Dx between '9803'  and '9879'  then 1
			when Dx_type = 9 and Primary_Dx between '9888'  and '990'   then 1
			when Dx_type = 9 and Primary_Dx between '9920'  and '9932'  then 1
			when Dx_type = 9 and Primary_Dx between '9934'  and '9941'  then 1
			when Dx_type = 9 and Primary_Dx between '9947'  and '9953'  then 1
			when Dx_type = 9 and Primary_Dx between '99560' and '99589' then 1
			when Dx_type = 9 and Primary_Dx between '99593' and '99594' then 1
			when Dx_type = 9 and Primary_Dx between 'E0979' and 'E9021' then 1
			when Dx_type = 9 and Primary_Dx between 'E9028' and 'E903'  then 1
			when Dx_type = 9 and Primary_Dx between 'E906'  and 'E9060' then 1
			when Dx_type = 9 and Primary_Dx between 'E9065' and 'E9499' then 1
			when Dx_type = 9 and Primary_Dx between 'E9790' and 'V718'  then 1
			else 0
		end)
	,'OP' as Src
	,case when mediCal.ICD_Code is not null then 1 else 0 end as AvoidableED_MediCal
	from ANALYTICS_DATA.dbo.OP
		left join ANALYTICS_ADHOC.dbo.ED_MediCal_Avoidable_ICD mediCal
			on OP.Primary_Dx = mediCal.ICD_Code
			and 
			case OP.Dx_type
				when '9' then '9'
				when '0' then '10'
				else '999'
			end = mediCal.ICD_Version
	where service_dt between @incBeginDate and @incEndDate
		and payment_dt <= @pdEndDate
		and ((Level_2 = 'ER'
			and Level_3 <> 'Urgent Care')
				or ER = 1
				or pos_code = '23')
		--and STS_CD not in ('81','89')
		and billed >= 0	--exclue reversals
		and group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999')	--Send Back Group
	group by replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,claim_no
		,service_dt
		,yearmonth
		,case when mediCal.ICD_Code is not null then 1 else 0 end

-- COB ED visits from OTHER table
-- Accident diagnosis codes provided by Patrick Hansen
	insert into #EDdates
		(MEM_DERIVED_ID
		,LOB
		,ClaimID
		,service_dt
		,service_ym
		,COB
		,Accident
		,Src
		,AvoidableED_MediCal
		)
	select replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,claim_no
		,service_dt
		,yearmonth as service_ym
		,1
		,max(case
			when Dx_type = 0 and Primary_Dx between 'K0841' and 'K08419' then 1
			when Dx_type = 0 and Primary_Dx between 'M125'  and 'M1259'  then 1
			when Dx_type = 0 and Primary_Dx like 'S%' then 1
			when Dx_type = 0 and Primary_Dx like 'T%' then 1
			when Dx_type = 0 and Primary_Dx like 'V%' then 1
			when Dx_type = 0 and Primary_Dx like 'W%' then 1
			when Dx_type = 0 and Primary_Dx like 'X%' then 1
			when Dx_type = 0 and Primary_Dx like 'Y%' then 1
			when Dx_type = 9 and Primary_Dx between '506'   and '5089'  then 1
			when Dx_type = 9 and Primary_Dx between '52511' and '52511' then 1
			when Dx_type = 9 and Primary_Dx between '7161'  and '71619' then 1
			when Dx_type = 9 and Primary_Dx between '7231'  and '7231'  then 1
			when Dx_type = 9 and Primary_Dx between '72882' and '7296'  then 1
			when Dx_type = 9 and Primary_Dx between '800'   and '836'   then 1
			when Dx_type = 9 and Primary_Dx between '83650' and '8399'  then 1
			when Dx_type = 9 and Primary_Dx between '850'   and '9114'  then 1
			when Dx_type = 9 and Primary_Dx between '9116'  and '9124'  then 1
			when Dx_type = 9 and Primary_Dx between '9126'  and '9134'  then 1
			when Dx_type = 9 and Primary_Dx between '9136'  and '9154'  then 1
			when Dx_type = 9 and Primary_Dx between '9156'  and '9162'  then 1
			when Dx_type = 9 and Primary_Dx between '9164'  and '9164'  then 1
			when Dx_type = 9 and Primary_Dx between '9166'  and '9599'  then 1
			when Dx_type = 9 and Primary_Dx between '9803'  and '9879'  then 1
			when Dx_type = 9 and Primary_Dx between '9888'  and '990'   then 1
			when Dx_type = 9 and Primary_Dx between '9920'  and '9932'  then 1
			when Dx_type = 9 and Primary_Dx between '9934'  and '9941'  then 1
			when Dx_type = 9 and Primary_Dx between '9947'  and '9953'  then 1
			when Dx_type = 9 and Primary_Dx between '99560' and '99589' then 1
			when Dx_type = 9 and Primary_Dx between '99593' and '99594' then 1
			when Dx_type = 9 and Primary_Dx between 'E0979' and 'E9021' then 1
			when Dx_type = 9 and Primary_Dx between 'E9028' and 'E903'  then 1
			when Dx_type = 9 and Primary_Dx between 'E906'  and 'E9060' then 1
			when Dx_type = 9 and Primary_Dx between 'E9065' and 'E9499' then 1
			when Dx_type = 9 and Primary_Dx between 'E9790' and 'V718'  then 1
			else 0
		end)
	,'OTHER' as Src
	,case when mediCal.ICD_Code is not null then 1 else 0 end as AvoidableED_MediCal
	from ANALYTICS_DATA.dbo.OTHER
		left join ANALYTICS_ADHOC.dbo.ED_MediCal_Avoidable_ICD mediCal
			on OTHER.Primary_Dx = mediCal.ICD_Code
			and 
			case OTHER.Dx_type
				when '9' then '9'
				when '0' then '10'
				else '999'
			end = mediCal.ICD_Version
	where service_dt between @incBeginDate and @incEndDate
		and payment_dt <= @pdEndDate
		and ((Level_2 = 'ER'
			and Level_3 <> 'Urgent Care')
				or ER = 1
				or pos_code = '23')
		--and STS_CD not in ('81','89')
		and billed >= 0	--exclue reversals
		and Level_1 in ('COB','Medicare')	--Identifies COB - either Medicare Primary COB or Commercial Primary COB
		and group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999')	--Send Back Group
	group by replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,claim_no
		,service_dt
		,yearmonth
		,yearmonth
		,case when mediCal.ICD_Code is not null then 1 else 0 end

	--Identify the Minimum Service Date for a claim
	select 
		MEM_DERIVED_ID
		,LOB
		,ClaimID
		,min(service_dt) as service_dt
		,min(service_ym) as service_ym
		,COB	
		,Accident
		,Src
		,AvoidableED_MediCal
	INTO #EDVisit_MinSvcDt
	from #EDdates
	--where MEM_DERIVED_ID = '800056979-00'
	group by 
		MEM_DERIVED_ID
		,LOB
		,ClaimID
		,COB
		,Accident
		,Src
		,AvoidableED_MediCal

	--remove claim info and pull distinct to get a distinct set by member, service dt, cob, accident and src
	select 
		MEM_DERIVED_ID
		,LOB
		,service_dt
		,service_ym
		,COB	
		,Accident
		,Src
		,max(AvoidableED_MediCal) as AvoidableED_MediCal	--If Avoidable Exists for svc date, member, combo then default to Avoidable
	INTO #EDVisit_MinSvcDt_ClaimRemoved
	from #EDVisit_MinSvcDt
	group by
		MEM_DERIVED_ID
		,LOB
		,service_dt
		,service_ym
		,COB	
		,Accident
		,Src
	--where MEM_DERIVED_ID = '800056979-00'
	
	--Prioritize OP over OTHER table when considering COB and Accident flags and Avoidable vs Non Avoidable
	--Also, if accident flags vary for a member and service date on the same table then prioritize accident (COB won't be different since OP does nto have COB and Other is just COB)
	--Step 1
	select 
		MEM_DERIVED_ID
		,LOB
		,service_dt
		,service_ym
		,COB	--take max COB (if either are COB then COB otherwise not)
		,convert(bit,max(convert(int,Accident))) as Accident	--take max Accident flag (if either are accident then accident else not)
		,max(AvoidableED_MediCal) as AvoidableED_MediCal	--take max Avoidable Flag
	INTO #EDVisit_Final
	from #EDVisit_MinSvcDt_ClaimRemoved op
	where Src = 'OP'
	group by
		MEM_DERIVED_ID
		,LOB
		,service_dt
		,service_ym
		,COB

	--Step 2
	--Add records from OTHER table if not already present (based on MEM_DERIVED_ID and service_dt)
	INSERT INTO #EDVisit_Final
	select 
		MEM_DERIVED_ID
		,LOB
		,service_dt
		,service_ym
		,COB	--take max COB (if either are COB then COB otherwise not)
		,convert(bit,max(convert(int,Accident))) as Accident	--take max Accident flag (if either are accident then accidene else not)
		,max(AvoidableED_MediCal) as AvoidableED_MediCal	--take max Avoidable Flag
	from #EDVisit_MinSvcDt_ClaimRemoved other
	where Src = 'OTHER'
	--if already present no need to add again (this ensures that op accident and cob flags take presedence)
	and not exists
	(
		select 1 
		from #EDVisit_Final op
		where
			op.MEM_DERIVED_ID = other.MEM_DERIVED_ID
			and op.service_dt = other.service_dt
	)
	group by
		MEM_DERIVED_ID
		,LOB
		,service_dt
		,service_ym
		,COB

	-- Summarize all iterations of ED visit counts by member by month
	insert into #EDcounts
		(MEM_DERIVED_ID
		,LOB
		,service_ym
		,ED_Cob
		,ED_Cob_Acc
		,ED_Cob_NoAcc
		,ED_NoCob
		,ED_NoCob_Acc
		,ED_NoCob_NoAcc
		,ED_Cob_Avoidable_MediCal
		--,ED_Cob_Acc_Avoidable_MediCal
		--,ED_Cob_NoAcc_Avoidable_MediCal
		
		,ED_NoCob_Avoidable_MediCal
		--,ED_NoCob_Acc_Avoidable_MediCal
		--,ED_NoCob_NoAcc_Avoidable_MediCal
		)
	select ED_Cob.MEM_DERIVED_ID
		,ED_Cob.LOB
		,ED_Cob.service_ym
		,ED_Cob.ED_Cob							-- ED visits with COB
		,ED_Cob_Acc.ED_Cob_Acc				-- ED visits with COB - accident
		,ED_Cob_NoAcc.ED_Cob_NoAcc			-- ED visits with COB - non-accident
		,ED_NoCob.ED_NoCob					-- ED visits without COB
		,ED_NoCob_Acc.ED_NoCob_Acc			-- ED visits without COB - accident
		,ED_NoCob_NoAcc.ED_NoCob_NoAcc	-- ED visits without COB - non-accident

		,ED_Cob_Avoidable_MediCal.ED_Cob_Avoidable_MediCal
		--,ED_Cob_Acc_Avoidable_MediCal.ED_Cob_Acc_Avoidable_MediCal
		--,ED_Cob_NoAcc_Avoidable_MediCal.ED_Cob_NoAcc_Avoidable_MediCal
		
		,ED_NoCob_Avoidable_MediCal.ED_NoCob_Avoidable_MediCal
		--,ED_NoCob_Acc_Avoidable_MediCal.ED_NoCob_Acc_Avoidable_MediCal
		--,ED_NoCob_NoAcc_Avoidable_MediCal.ED_NoCob_NoAcc_Avoidable_MediCal
	from (
				select MEM_DERIVED_ID, LOB, service_ym, count(distinct service_dt) as ED_Cob		-- ED visits with COB
				from #EDVisit_Final
				group by MEM_DERIVED_ID, LOB, service_ym) ED_Cob
		left join (
				select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_Cob_Acc		-- ED visits with COB - accident
				from #EDVisit_Final
				where Accident = 1
				group by MEM_DERIVED_ID, service_ym) ED_Cob_Acc
			on ED_Cob.MEM_DERIVED_ID = ED_Cob_Acc.MEM_DERIVED_ID and ED_Cob.service_ym = ED_Cob_Acc.service_ym
		left join (
				select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_Cob_NoAcc		-- ED visits with COB - non-accident
				from #EDVisit_Final
				where Accident = 0
				group by MEM_DERIVED_ID, service_ym) ED_Cob_NoAcc
			on ED_Cob.MEM_DERIVED_ID = ED_Cob_NoAcc.MEM_DERIVED_ID and ED_Cob.service_ym = ED_Cob_NoAcc.service_ym
		left join (
				select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_NoCob		-- ED visits without COB
				from #EDVisit_Final
				where COB = 0
				group by MEM_DERIVED_ID, service_ym) ED_NoCob
			on ED_Cob.MEM_DERIVED_ID = ED_NoCob.MEM_DERIVED_ID and ED_Cob.service_ym = ED_NoCob.service_ym
		left join (
				select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_NoCob_Acc		-- ED visits without COB - accident
				from #EDVisit_Final
				where COB = 0 and Accident = 1
				group by MEM_DERIVED_ID, service_ym) ED_NoCob_Acc
			on ED_Cob.MEM_DERIVED_ID = ED_NoCob_Acc.MEM_DERIVED_ID and ED_Cob.service_ym = ED_NoCob_Acc.service_ym
		left join (
				select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_NoCob_NoAcc		-- ED visits without COB - non-accident
				from #EDVisit_Final
				where COB = 0 and Accident = 0
				group by MEM_DERIVED_ID, service_ym) ED_NoCob_NoAcc
			on ED_Cob.MEM_DERIVED_ID = ED_NoCob_NoAcc.MEM_DERIVED_ID and ED_Cob.service_ym = ED_NoCob_NoAcc.service_ym
		
		left join (
				select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_Cob_Avoidable_MediCal		--ED Includes Cob Avoidable MediCal
				from #EDVisit_Final
				where AvoidableED_MediCal = 1
				group by MEM_DERIVED_ID, service_ym) ED_Cob_Avoidable_MediCal
			on ED_Cob.MEM_DERIVED_ID = ED_Cob_Avoidable_MediCal.MEM_DERIVED_ID and ED_Cob.service_ym = ED_Cob_Avoidable_MediCal.service_ym

		--left join (
		--		select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_Cob_Acc_Avoidable_MediCal		--ED Includes Cob Accident Avoidable MediCal
		--		from #EDVisit_Final
		--		where Accident = 1 and AvoidableED_MediCal = 1
		--		group by MEM_DERIVED_ID, service_ym) ED_Cob_Acc_Avoidable_MediCal
		--	on ED_Cob.MEM_DERIVED_ID = ED_Cob_Acc_Avoidable_MediCal.MEM_DERIVED_ID and ED_Cob.service_ym = ED_Cob_Acc_Avoidable_MediCal.service_ym

		--left join (
		--		select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_Cob_NoAcc_Avoidable_MediCal		--ED Includes Cob NonAccident Avoidable MediCal
		--		from #EDVisit_Final
		--		where Accident = 0 and AvoidableED_MediCal = 1
		--		group by MEM_DERIVED_ID, service_ym) ED_Cob_NoAcc_Avoidable_MediCal
		--	on ED_Cob.MEM_DERIVED_ID = ED_Cob_NoAcc_Avoidable_MediCal.MEM_DERIVED_ID and ED_Cob.service_ym = ED_Cob_NoAcc_Avoidable_MediCal.service_ym

		left join (
				select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_NoCob_Avoidable_MediCal		--ED NoCob Avoidable MediCal
				from #EDVisit_Final
				where COB = 0 and AvoidableED_MediCal = 1
				group by MEM_DERIVED_ID, service_ym) ED_NoCob_Avoidable_MediCal
			on ED_Cob.MEM_DERIVED_ID = ED_NoCob_Avoidable_MediCal.MEM_DERIVED_ID and ED_Cob.service_ym = ED_NoCob_Avoidable_MediCal.service_ym

		--left join (
		--		select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_NoCob_Acc_Avoidable_MediCal		--ED No Cob Accident Avoidable MediCal 
		--		from #EDVisit_Final
		--		where COB = 0 and Accident = 1 and AvoidableED_MediCal = 1
		--		group by MEM_DERIVED_ID, service_ym) ED_NoCob_Acc_Avoidable_MediCal
		--	on ED_Cob.MEM_DERIVED_ID = ED_NoCob_Acc_Avoidable_MediCal.MEM_DERIVED_ID and ED_Cob.service_ym = ED_NoCob_Acc_Avoidable_MediCal.service_ym

		--left join (
		--		select MEM_DERIVED_ID, service_ym, count(distinct service_dt) as ED_NoCob_NoAcc_Avoidable_MediCal		--ED No Cob NonAccident Avoidable MediCal
		--		from #EDVisit_Final
		--		where COB = 0 and Accident = 0 and AvoidableED_MediCal = 1
		--		group by MEM_DERIVED_ID, service_ym) ED_NoCob_NoAcc_Avoidable_MediCal
		--	on ED_Cob.MEM_DERIVED_ID = ED_NoCob_NoAcc_Avoidable_MediCal.MEM_DERIVED_ID and ED_Cob.service_ym = ED_NoCob_NoAcc_Avoidable_MediCal.service_ym

	-- Populate temp table with last ED visit date in the previous 12 months
	insert into #LastEDVisitDt
		(MEM_DERIVED_ID
		,COBFlag
		,last_service_dt)
	select replace(ED.member_no,' ','-')
		,ED.COBFlag
		,max(ED.service_dt)
	from 
	(
		select member_no
			,0 as COBFlag
			,service_dt
		from ANALYTICS_DATA.dbo.OP
		where service_dt between @incBeginDate and @incEndDate
			and payment_dt <= @pdEndDate
			and ((Level_2 = 'ER'
				and Level_3 <> 'Urgent Care')
					or ER = 1
					or pos_code = '23')
			--and STS_CD not in ('81','89')
			and billed >= 0	--exclude reversals
			and group_bcd not in
				('G9999999'		--Dummy Group Claims Sendbacks
				,'GA999999'		--Dummy Government Claims Sendbacks
				,'NK999999'		--Dummy Medicaid Claims Sendbacks
				,'GS999999')	--Send Back Group
		UNION ALL
		select member_no
			,1 as COBFlag
			,service_dt
		from ANALYTICS_DATA.dbo.OTHER
		where service_dt between @incBeginDate and @incEndDate
			and payment_dt <= @pdEndDate
			and ((Level_2 = 'ER'
				and Level_3 <> 'Urgent Care')
					or ER = 1
					or pos_code = '23')
			--and STS_CD not in ('81','89')
			and billed >= 0	--exclude reversals
			and Level_1 in ('COB','Medicare')	--Identifies COB - either Medicare Primary COB or Commercial Primary COB
			and group_bcd not in
				('G9999999'		--Dummy Group Claims Sendbacks
				,'GA999999'		--Dummy Government Claims Sendbacks
				,'NK999999'		--Dummy Medicaid Claims Sendbacks
				,'GS999999')	--Send Back Group
	) ED
	group by replace(ED.member_no,' ','-')
		,ED.COBFlag

	-- ED completion factors by service month
	insert into #cf
		(LOB
		,SERVICE_YRMO
		,ACTUAL_AMT
		,ESTIMATED_AMT
		,COMP_FACT)
	select LOB
		,SERVICE_YRMO
		,ACTUAL_AMT
		,ESTIMATED_AMT
		,ACTUAL_AMT/ESTIMATED_AMT
	from HPXR.dbo.RPT_COMPLETION_FACTORS
	where SERVICE_YRMO between convert(int,convert(char(6),@incBeginDate,112)) and convert(int,convert(char(6),@incEndDate,112))
		and PAID_THROUGH_YRMO = convert(int,convert(char(6),@pdEndDate,112))
		and rtrim(LOB)+rtrim(FACTOR_TYPE) in ('CommercialNon-Inpatient','MedicareNon-Inpatient','MedicaidAll')


	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/

	/*********************************************************************************************
	ED Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	ED Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- ED Visits for all active members, set to 0 if no visits
	--select
	--	64 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_NoCob,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- ED Visits for non-active members
	select
		64 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_NoCob,0))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where 
		isnull(ed.ED_NoCob,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END ED Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END ED Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL
	
	/*********************************************************************************************
	ED Visits - Accident - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	ED Visits - Accident - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- ED Visits for all active members, set to 0 if no visits
	--select
	--	66 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_Acc,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- ED Visits for non-active members
	select
		66 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_Acc,0))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where 
		isnull(ed.ED_NoCob_Acc,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END ED Visits - Accident - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END ED Visits - Accident - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	ED Visits - Non-Accident - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	ED Visits - Non-Accident - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- ED Visits for all active members, set to 0 if no visits
	--select
	--	67 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_NoAcc,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- ED Visits for non-active members
	select
		67 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_NoAcc,0))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where 
		isnull(ed.ED_NoCob_NoAcc,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END ED Visits - Non-Accident - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END ED Visits - Non-Accident - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	ED Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	ED Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- ED Visits for all active members, set to 0 if no visits
	--select
	--	12 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_Cob,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- ED Visits for non-active members
	select
		12 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_Cob,0))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where isnull(ed.ED_Cob,0) <> 0
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END ED Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END ED Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL
	
	/*********************************************************************************************
	ED Visits - Accident - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	ED Visits - Accident - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- ED Visits for all active members, set to 0 if no visits
	--select
	--	41 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_Cob_Acc,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- ED Visits for non-active members
	select
		41 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_Cob_Acc,0))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where 
		isnull(ed.ED_Cob_Acc,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END ED Visits - Accident - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END ED Visits - Accident - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	ED Visits - Non-Accident - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	ED Visits - Non-Accident - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- ED Visits for all active members, set to 0 if no visits
	--select
	--	42 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_Cob_NoAcc,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- ED Visits for non-active members
	select
		42 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_Cob_NoAcc,0))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where
		isnull(ed.ED_Cob_NoAcc,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END ED Visits - Non-Accident - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END ED Visits - Non-Accident - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed ED Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed ED Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Completed ED Visits for all active members, set to 0 if no visits
	--select
	--	65 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_NoCob,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--	left join #cf cf
	--		on ed.service_ym = cf.SERVICE_YRMO
	--			and ed.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed ED Visits for non-active members
	select
		65 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_NoCob,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #cf cf
			on ed.service_ym = cf.SERVICE_YRMO
				and ed.LOB = cf.LOB
	where 
		isnull(ed.ED_NoCob,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed ED Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed ED Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed ED Visits - Accident - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed ED Visits - Accident - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Completed ED Visits for all active members, set to 0 if no visits
	--select
	--	68 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_Acc,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--	left join #cf cf
	--		on ed.service_ym = cf.SERVICE_YRMO
	--			and ed.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed ED Visits for non-active members
	select
		68 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_Acc,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #cf cf
			on ed.service_ym = cf.SERVICE_YRMO
				and ed.LOB = cf.LOB
	where 
		isnull(ed.ED_NoCob_Acc,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed ED Visits - Accident - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed ED Visits - Accident - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed ED Visits - Non-Accident - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed ED Visits - Non-Accident - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Completed ED Visits for all active members, set to 0 if no visits
	--select
	--	69 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_NoAcc,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--	left join #cf cf
	--		on ed.service_ym = cf.SERVICE_YRMO
	--			and ed.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed ED Visits for non-active members
	select
		69 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_NoAcc,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #cf cf
			on ed.service_ym = cf.SERVICE_YRMO
				and ed.LOB = cf.LOB
	where 
		isnull(ed.ED_NoCob_NoAcc,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed ED Visits - Non-Accident - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed ED Visits - Non-Accident - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed ED Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed ED Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Completed ED Visits for all active members, set to 0 if no visits
	--select
	--	23 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_Cob,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--	left join #cf cf
	--		on ed.service_ym = cf.SERVICE_YRMO
	--			and ed.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed ED Visits for non-active members
	select
		23 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_Cob,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #cf cf
			on ed.service_ym = cf.SERVICE_YRMO
				and ed.LOB = cf.LOB
	where 
		isnull(ed.ED_Cob,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed ED Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed ED Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed ED Visits - Accident - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed ED Visits - Accident - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Completed ED Visits for all active members, set to 0 if no visits
	--select
	--	62 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_Cob_Acc,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--	left join #cf cf
	--		on ed.service_ym = cf.SERVICE_YRMO
	--			and ed.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed ED Visits for non-active members
	select
		62 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_Cob_Acc,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #cf cf
			on ed.service_ym = cf.SERVICE_YRMO
				and ed.LOB = cf.LOB
	where 
		isnull(ed.ED_Cob_Acc,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed ED Visits - Accident - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed ED Visits - Accident - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed ED Visits - Non-Accident - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed ED Visits - Non-Accident - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Completed ED Visits for all active members, set to 0 if no visits
	--select
	--	63 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_Cob_NoAcc,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--	left join #cf cf
	--		on ed.service_ym = cf.SERVICE_YRMO
	--			and ed.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed ED Visits for non-active members
	select
		63 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_Cob_NoAcc,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #cf cf
			on ed.service_ym = cf.SERVICE_YRMO
				and ed.LOB = cf.LOB
	where 
		isnull(ed.ED_Cob_NoAcc,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed ED Visits - Non-Accident - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed ED Visits - Non-Accident - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL
	
	/*********************************************************************************************
	ED Visits - COB Claims Excluded - Avoidable (MediCal Algorithm)
	*********************************************************************************************/
	/***********************************************************
	ED Visits - COB Claims Excluded - Avoidable (MediCal Algorithm) - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- ED Visits for all active members, set to 0 if no visits
	--select
	--	96 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] ,null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_Avoidable_MediCal,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- ED Visits for non-active members
	select
		96 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_Avoidable_MediCal,0))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where isnull(ed.ED_NoCob_Avoidable_MediCal,0) <> 0	--ensures that active member records are not returned
	and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END ED Visits - COB Claims Excluded  - Avoidable (MediCal Algorithm) - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END ED Visits - COB Claims Excluded - Avoidable (MediCal Algorithm)
	*********************************************************************************************/

	UNION ALL
	
	/*********************************************************************************************
	ED Visits - COB Claims Included - Avoidable (MediCal Algorithm)
	********************************************************************************************/
	/***********************************************************
	ED Visits - COB Claims Included - Avoidable (MediCal Algorithm) - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- ED Visits for all active members, set to 0 if no visits
	--select
	--	94 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_Cob_Avoidable_MediCal,0))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- ED Visits for non-active members
	select
		94 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_Cob_Avoidable_MediCal,0))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where 
		isnull(ed.ED_Cob_Avoidable_MediCal,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END ED Visits - COB Claims Included - Avoidable (MediCal Algorithm) - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END ED Visits - COB Claims Included - Avoidable (MediCal Algorithm)
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed ED Visits - COB Claims Excluded - Avoidable (MediCal Algorithm)
	*********************************************************************************************/
	/***********************************************************
	Completed ED Visits - COB Claims Excluded - Avoidable (MediCal Algorithm) - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	---- Completed ED Visits for all active members, set to 0 if no visits
	--select
	--	97 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_Avoidable_MediCal,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--	left join #cf cf
	--		on ed.service_ym = cf.SERVICE_YRMO
	--			and ed.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed ED Visits for non-active members
	select
		97 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_NoCob_Avoidable_MediCal,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #cf cf
			on ed.service_ym = cf.SERVICE_YRMO
				and ed.LOB = cf.LOB
	where 
		isnull(ed.ED_NoCob_Avoidable_MediCal,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed ED Visits - COB Claims Excluded - Avoidable (MediCal Algorithm) - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed ED Visits - COB Claims Excluded - Avoidable (MediCal Algorithm)
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed ED Visits - COB Claims Included - Avoidable (MediCal Algorithm)
	*********************************************************************************************/
	/***********************************************************
	Completed ED Visits - COB Claims Included - Avoidable (MediCal Algorithm) - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	-- Completed ED Visits for all active members, set to 0 if no visits
	--select
	--	95 as INSIGHT_DEF_SYSID
	--	,2 as INSIGHT_INST_DEF_SYSID	
	--	,1 as INSIGHT_DATA_SRC_SYSID
	--	,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
	--	,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
	--	,@periodCode as PERIOD_CODE
	--	,@incBeginDate as [PERIOD_START_DATE]
	--	,@incEndDate as [PERIOD_END_DATE]
	--	,@pdEndDate as PERIOD_QLFR_DATE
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
	--	,null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID]	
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
	--	,null as [RESULT_NUM]	
	--	,null as [RESULT_DEN]	
	--	,null as [RESULT_TEXT]
	--	,null as [RESULT_DATE]
	--	,convert(decimal(18,4),sum(isnull(ed.ED_Cob_Avoidable_MediCal,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	--from #activemem actMem
	--	inner join HPXR.dbo.vwMEMBER_DIM mem
	--		on actMem.MEM_KEY = mem.MEM_KEY
	--	left join #EDcounts ed
	--		on mem.MEM_DERIVED_ID = ed.MEM_DERIVED_ID
	--	left join #cf cf
	--		on ed.service_ym = cf.SERVICE_YRMO
	--			and ed.LOB = cf.LOB
	--group by isnull(mem.MEM_SRCKEY,-1)
	--union all
	-- Completed ED Visits for non-active members
	select
		95 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,convert(decimal(18,4),sum(isnull(ed.ED_Cob_Avoidable_MediCal,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #EDcounts ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #cf cf
			on ed.service_ym = cf.SERVICE_YRMO
				and ed.LOB = cf.LOB
	where 
		isnull(ed.ED_Cob_Avoidable_MediCal,0) <> 0
		and
		@periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed ED Visits - COB Claims Included - Avoidable (MediCal Algorithm) - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed ED Visits - COB Claims Included - Avoidable (MediCal Algorithm)
	*********************************************************************************************/

	UNION ALL
	
	/*********************************************************************************************
	Last ED Visit - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Last ED Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Last ED Visit, COB claims excluded
	select
		126 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,max(ed.last_service_dt) as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #LastEDVisitDt ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ed.COBFlag = 0
	and
		@periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last ED Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last ED Visit - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL
	
	/*********************************************************************************************
	Last ED Visit - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Last ED Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	
	-- Last ED Visit, COB claims included
	select
		127 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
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
		,null as [RESULT_NUM]	
		,null as [RESULT_DEN]	
		,null as [RESULT_TEXT]
		,max(ed.last_service_dt) as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #LastEDVisitDt ed
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ed.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where
		@periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Last ED Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last ED Visit - COB Claims Included
	*********************************************************************************************/

	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/
	
	--if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#EDdates')                       is not null drop table #EDdates
	if object_id('tempdb..#EDVisit_MinSvcDt')              is not null drop table #EDVisit_MinSvcDt
	if object_id('tempdb..#EDVisit_MinSvcDt_ClaimRemoved') is not null drop table #EDVisit_MinSvcDt_ClaimRemoved
	if object_id('tempdb..#EDVisit_Final')                 is not null drop table #EDVisit_Final
	if object_id('tempdb..#EDcounts')                      is not null drop table #EDcounts
	if object_id('tempdb..#LastEDVisitDt')                 is not null drop table #LastEDVisitDt
	if object_id('tempdb..#cf')                            is not null drop table #cf


END
GO

 IF OBJECT_ID('dbo.spInsightPGED') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGED >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGED >>>'
GO
