USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGInpatient') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGInpatient
    IF OBJECT_ID('dbo.spInsightPGInpatient') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGInpatient >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGInpatient >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	James Hanson
Create Date:  2017-03-15
Description:  Returns Member IP Admits
				Returns a record for all Active Medical Members (if no IP Admits the result is 0)
				AND
				Return records for termed members who have (non zero) IP Admits (Paid Claims only, Denied Excluded)
					This may occur when a member is retro termed. Likely what will happen is that eventually the claim
					will be reprocessed and that IP Admit will end up dropping off. Until that happens we want to see
					the IP Admit though as it does reflect utilization we paid for
Insight Process Group:  Inpatient Admits
Insight Names, Instances, InsightID:
	IP Admits - COB Claims Excluded (8)
	IP Admits - MH/CD - COB Claims Excluded (178)
	IP Admits - Rehab - COB Claims Excluded (179)
	IP Admits - Maternity - COB Claims Excluded (180)
	IP Admits - Neonate - COB Claims Excluded (181)
	IP Admits - Other - COB Claims Excluded (182)
	IP LOS - COB Claims Excluded (13)
	IP LOS - MH/CD - COB Claims Excluded (183)
	IP LOS - Rehab - COB Claims Excluded (184)
	IP LOS - Maternity - COB Claims Excluded (185)
	IP LOS - Neonate - COB Claims Excluded (186)
	IP LOS - Other - COB Claims Excluded (187)

	IP Admits - COB Claims Included (72)
	IP Admits - MH/CD - COB Claims Included (188)
	IP Admits - Rehab - COB Claims Included (189)
	IP Admits - Maternity - COB Claims Included (190)
	IP Admits - Neonate - COB Claims Included (191)
	IP Admits - Other - COB Claims Included (192)
	IP LOS - COB Claims Included (73)
	IP LOS - MH/CD - COB Claims Included (193)
	IP LOS - Rehab - COB Claims Included (194)
	IP LOS - Maternity - COB Claims Included (195)
	IP LOS - Neonate - COB Claims Included (196)
	IP LOS - Other - COB Claims Included (197)

	Completed IP Admits - COB Claims Excluded (24)
	Completed IP Admits - MH/CD - COB Claims Excluded (198)
	Completed IP Admits - Rehab - COB Claims Excluded (199)
	Completed IP Admits - Maternity - COB Claims Excluded (200)
	Completed IP Admits - Neonate - COB Claims Excluded (201)
	Completed IP Admits - Other - COB Claims Excluded (202)
	Completed IP LOS - COB Claims Excluded (49)
	Completed IP LOS - MH/CD - COB Claims Excluded (203)
	Completed IP LOS - Rehab - COB Claims Excluded (204)
	Completed IP LOS - Maternity - COB Claims Excluded (205)
	Completed IP LOS - Neonate - COB Claims Excluded (206)
	Completed IP LOS - Other - COB Claims Excluded (207)

	Completed IP Admits - COB Claims Included (74)
	Completed IP Admits - MH/CD - COB Claims Included (208)
	Completed IP Admits - Rehab - COB Claims Included (209)
	Completed IP Admits - Maternity - COB Claims Included (210)
	Completed IP Admits - Neonate - COB Claims Included (211)
	Completed IP Admits - Other - COB Claims Included (212)
	Completed IP LOS - COB Claims Included (75)
	Completed IP LOS - MH/CD - COB Claims Included (213)
	Completed IP LOS - Rehab - COB Claims Included (214)
	Completed IP LOS - Maternity - COB Claims Included (215)
	Completed IP LOS - Neonate - COB Claims Included (216)
	Completed IP LOS - Other - COB Claims Included (217)

	Last IP Admit - COB Claims Excluded (128)
	Last IP Admit - COB Claims Included (129)

Change Log:
Date		User			Description of Change
2017-03-15	James Hanson	Created sproc
2017-03-16	James Hanson	Removed NETWORK_ID and PROV_ADDRESS_ID - these fields are not being used at this time. We likely will 
							add these in in 2018 or beyond but the way we have to identify them in here may be different.
2017-03-17	James Hanson	Added Period Qualifer Date. Set as @pdEndDate.
2017-03-31	Jeff Stevens	Added completed IP Admits insight
2017-04-04	James Hanson	Adding exlcusion for Dummy Groups Members for "Claims Sendbacks"
2017-05-08	James Hanson	Added exclusion for members of another sendback group: ,'GS999999'	--Send Back Group
2017-05-10	James Hanson	Changing logic to pull from SAS tables as IP data is already rolled up
							Created 8 sets of results - IP Admits and IP Days both broken by COB Included and COB Excluded and broken
							further by Completed vs non Completed versions
2017-05-15	James Hanson	All numerical results need to be converted to a decimal(18,4) to prevent truncation and force rounding
							Making the necessary changes
2017-07-28	James Hanson	Adding PROD_DIM and CLASS_PLAN_DIM values (null so ETL will look them up)
2017-12-29	James Hanson	Updating code to not load records with a 0 result
2018-01-31	Jeff Stevens	Added Last IP visit date Insights
2018-02-14	Jeff Stevens	Added Level_1 in ('COB','Medicare') restriction to COB claim section
2018-02-14	Jeff Stevens	Modified Last IP admit date to look back 12 months from report end date
2018-03-13	Jeff Stevens	Added all iterations of AdmitType (MH/CD, Rehab, Maternity, Neonate, Other)
2018-05-25	Jeff Stevens	Added another temp table for conversion factors to appropriately handle admits vs days for Medicaid
2018-10-09	James Hanson	Adding logic to exclude Reversal records (Reversal records added as part of CAR deployment in 2018-09). This will make sure the query returns the same result as before
2019-02-13	James Hanson	Added logic to exclude certain measures for being ran for certain ranges (periods) 
***********************************************************************************************************************************/

--Test Script
--exec spInsightPGInpatient '01/01/2018','12/31/2018','12/31/2018','12 Months'

CREATE PROCEDURE dbo.spInsightPGInpatient
	@admitBeginDate datetime	-- Period Start
	,@admitEndDate datetime		-- Period End
	,@paidThroughDate datetime	-- Paid Through
	,@periodCode varchar(25)	-- Period Qualifier
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @admitBeginDate datetime = '09/01/2017'
	--	,@admitEndDate datetime = '09/30/2017'
	--	,@paidThroughDate datetime = '12/31/2017'
	--	,@periodCode varchar(25) = 'Month'


	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	-- Additional date parameter to represent 12 months prior to report end date for last admit date Insights
	declare @admitBeginDate12 datetime = dateadd(yy,-1,dateadd(dd,1,@admitEndDate))

	/*********************************************************************************************************
	Temp tables
	*********************************************************************************************************/

	--if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#CfAdmits')            is not null drop table #CfAdmits
	if object_id('tempdb..#CfDays')              is not null drop table #CfDays
	if object_id('tempdb..#IPDatesWithCOB')      is not null drop table #IPDatesWithCOB
	if object_id('tempdb..#IPDatesWithoutCOB')   is not null drop table #IPDatesWithoutCOB
	if object_id('tempdb..#IPSummaryWithCOB')    is not null drop table #IPSummaryWithCOB
	if object_id('tempdb..#IPSummaryWithoutCOB') is not null drop table #IPSummaryWithoutCOB
	if object_id('tempdb..#LastAdmitDate')       is not null drop table #LastAdmitDate

	--create table #activemem
	--	(MEM_KEY int primary key)

	create table #IPDatesWithoutCOB
	(
		MemAdmitRank int
		,MEM_DERIVED_ID varchar(25)
		,LOB varchar(25)
		,admit_dt date
		,admit_ym int
		,LOS int
		,AdmitType varchar(10)
	)

	create table #IPSummaryWithoutCOB
	(
		MEM_DERIVED_ID varchar(25)
		,LOB varchar(25)
		,admit_ym int
		,AdmitType varchar(10)
		,TotalAdmits int
		,TotalLOS int
	)

	create table #IPDatesWithCOB
	(
		MemAdmitRank int
		,MEM_DERIVED_ID varchar(25)
		,LOB varchar(25)
		,admit_dt date
		,admit_ym int
		,LOS int
		,COBFlag bit
		,AdmitType varchar(10)
	)

	create table #IPSummaryWithCOB
	(
		MEM_DERIVED_ID varchar(25)
		,LOB varchar(25)
		,admit_ym int
		,AdmitType varchar(10)
		,TotalAdmits int
		,TotalLOS int
	)

	create table #LastAdmitDate
		(MEM_DERIVED_ID varchar(25)
		,COBFlag bit
		,last_admit_dt date)

	create table #CfAdmits
		(LOB varchar(50)
		,SERVICE_YRMO int
		,ACTUAL_AMT money
		,ESTIMATED_AMT money
		,COMP_FACT float)

	create table #CfDays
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
	--	@admitBeginDate,
	--	@admitEndDate,
	--	'M'	-- Medical Only

	--Populate temp table with IP Admit Date Info - Without COB
	INSERT INTO #IPDatesWithoutCOB
	select 
		--row numbers for each Member and Admit Date.. used to exclude duplicates and rank the order of these dups the way we want (in a later query we take the RowNumber = 1)
		ROW_NUMBER() OVER (PARTITION BY replace(member_no,' ','-'), admission_dt ORDER BY replace(member_no,' ','-'), admission_dt, units desc)
		,replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,admission_dt
		,convert(varchar(6),admission_dt,112)
		,units as LOS
		,case
			when Level_1 = 'MH/CD' then 'MH/CD'
			when Level_1 = 'Rehab' then 'Rehab'
			when Level_1 = 'Maternity' then 'Maternity'
			when Level_2 = 'Neonate' then 'Neonate'
			else 'Other'
		end
	from ANALYTICS_DATA.dbo.IP
	where 
		admission_dt between @admitBeginDate and @admitEndDate
		and payment_dt <= @paidThroughDate
		and billed >= 0	--Exclude reversals

	--Summarize Admits by Member and YearMo - Without COB
	INSERT INTO #IPSummaryWithoutCOB
	select 
		MEM_DERIVED_ID
		,LOB
		,admit_ym
		,AdmitType
		,count(distinct admit_dt) as TotalAdmits
		,sum(LOS) as TotalLOS
	from #IPDatesWithoutCOB
	where MemAdmitRank = 1	--excludes any duplicate admit dates... ranked so that the admit date with the higher LOS is first, on COB stuff it will rank non COB first, then COB
	group by 
		MEM_DERIVED_ID
		,LOB
		,admit_ym
		,AdmitType

	--Populate temp table with IP Admit Date Info - With COB
	INSERT INTO #IPDatesWithCOB
	select 
		--row numbers for each Member and Admit Date.. used to exclude duplicates and rank the order of these dups the way we want (in a later query we take the RowNumber = 1)
		ROW_NUMBER() OVER (PARTITION BY replace(member_no,' ','-'), admission_dt ORDER BY replace(member_no,' ','-'), admission_dt, units desc, COBFlag asc)
		,replace(member_no,' ','-')
		,case
			when left(size,1) = 'M' then 'Medicare'
			when left(size,1) = 'O' then 'Medicaid'
			else 'Commercial'
		end
		,admission_dt
		,convert(varchar(6),admission_dt,112)
		,units as LOS
		,COBFlag
		,case
			when Level_1 = 'MH/CD' then 'MH/CD'
			when Level_1 = 'Rehab' then 'Rehab'
			when Level_1 = 'Maternity' then 'Maternity'
			when Level_2 = 'Neonate' then 'Neonate'
			else 'Other'
		end
	from 
	(
		select	
			member_no
			,size
			,admission_dt
			,units
			,0 as COBFlag
			,Level_1
			,Level_2
		from ANALYTICS_DATA.dbo.IP
		where 
			admission_dt between @admitBeginDate and @admitEndDate
			and payment_dt <= @paidThroughDate
			and billed >= 0	--Exclude reversals
		UNION ALL
		--this is where we can find COB IP claims... per Patrick only include where Level_1 is COB or Medicare
		--Definition of Level_1 and Level_2 AdmitType by DRG provided by Patrick
		select	
			IPOther.member_no
			,mem.size
			,IPOther.admission_dt
			,IPOther.units
			,1 as COBFlag
			,case
				when DRG between '001' and '761' then 'Med/Surg'
				when DRG between '765' and '782' then 'Maternity'
				when DRG between '789' and '794' then 'Med/Surg'
				when DRG       = '795'           then 'Maternity'
				when DRG between '799' and '872' then 'Med/Surg'
				when DRG between '876' and '897' then 'MH/CD'
				when DRG between '901' and '941' then 'Med/Surg'
				when DRG between '945' and '946' then 'Rehab'
				when DRG between '947' and '989' then 'Med/Surg'
				when DRG between '998' and '999' then 'Unclassified'
				else 'Unclassified'
			end as Level_1
			,case
				when DRG between '789' and '794' then 'Neonate'
				else 'NA'
			end as Level_2
		from ANALYTICS_ADHOC.dbo.IP_TO_OTHER IPOther
			left join ANALYTICS_DATA.dbo.ALLMEM_NODUP mem
				on IPOther.member_no = mem.member_no
				and convert(varchar(6),IPOther.admission_dt,112) = mem.yearmonth
				and billed >= 0	--Exclude reversals
		where 
			IPOther.admission_dt between @admitBeginDate and @admitEndDate
			and IPOther.payment_dt <= @paidThroughDate
			and IPOther.Level_1 in ('COB','Medicare')	--Identifies COB - either Medicare Primary COB or Commercial Primary COB
			and billed >= 0	--Exclude reversals
	) IP

	--Summarize Admits by Member and YearMo - With COB
	INSERT INTO #IPSummaryWithCOB
	select 
		MEM_DERIVED_ID
		,LOB
		,admit_ym
		,AdmitType
		,count(distinct admit_dt) as TotalAdmits
		,sum(LOS) as TotalLOS
	from #IPDatesWithCOB
	where MemAdmitRank = 1	--excludes any duplicate admit dates... ranked so that the admit date with the higher LOS is first, on COB stuff it will rank non COB first, then COB
	group by 
		MEM_DERIVED_ID
		,LOB
		,admit_ym
		,AdmitType

	-- Populate temp table with last admit date in the previous 12 months
	insert into #LastAdmitDate
	select replace(IP.member_no,' ','-')
		,IP.COBFlag
		,max(IP.admission_dt)
	from 
	(
		select member_no
			,0 as COBFlag
			,admission_dt
		from ANALYTICS_DATA.dbo.IP
		where admission_dt between @admitBeginDate12 and @admitEndDate
			and payment_dt <= @paidThroughDate
			and billed >= 0	--Exclude reversals
		UNION ALL
		select member_no
			,1 as COBFlag
			,admission_dt
		from ANALYTICS_ADHOC.dbo.IP_TO_OTHER
		where admission_dt between @admitBeginDate12 and @admitEndDate
			and payment_dt <= @paidThroughDate
			and Level_1 in ('COB','Medicare')	--Identifies COB - either Medicare Primary COB or Commercial Primary COB
			and billed >= 0	--Exclude reversals
	) IP
	group by replace(IP.member_no,' ','-')
		,IP.COBFlag

	-- IP admits completion factors by service month
	insert into #CfAdmits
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
	where SERVICE_YRMO between convert(int,convert(char(6),@admitBeginDate,112)) and convert(int,convert(char(6),@admitEndDate,112))
		and PAID_THROUGH_YRMO = convert(int,convert(char(6),@paidThroughDate,112))
		and rtrim(LOB)+rtrim(FACTOR_TYPE) in ('CommercialInpatient','MedicareInpatient','Medicaidip admits')

	-- IP days completion factors by service month
	insert into #CfDays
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
	where SERVICE_YRMO between convert(int,convert(char(6),@admitBeginDate,112)) and convert(int,convert(char(6),@admitEndDate,112))
		and PAID_THROUGH_YRMO = convert(int,convert(char(6),@paidThroughDate,112))
		and rtrim(LOB)+rtrim(FACTOR_TYPE) in ('CommercialInpatient','MedicareInpatient','Medicaidip days')


	/*********************************************************************************************************
	Begin Insight Results (to load through ETL into Staging Table)
	*********************************************************************************************************/

	/*********************************************************************************************
	IP Admits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP Admits - COB Claims Excluded - by Member
	***********************************************************/
	
	select
		8 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL
	
	/*********************************************************************************************
	IP Admits - MH/CD - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP Admits - MH/CD - COB Claims Excluded - by Member
	***********************************************************/

	select
		178 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'MH/CD'
		and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - MH/CD - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - MH/CD - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP Admits - Rehab - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP Admits - Rehab - COB Claims Excluded - by Member
	***********************************************************/

	select
		179 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Rehab'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - Rehab - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - Rehab - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP Admits - Maternity - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP Admits - Maternity - COB Claims Excluded - by Member
	***********************************************************/

	select
		180 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Maternity'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - Maternity - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - Maternity - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP Admits - Neonate - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP Admits - Neonate - COB Claims Excluded - by Member
	***********************************************************/

	select
		181 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Neonate'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - Neonate - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - Neonate - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP Admits - Other - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP Admits - Other - COB Claims Excluded - by Member
	***********************************************************/

	select
		182 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Other'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - Other - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - Other - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP LOS - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP LOS - COB Claims Excluded - by Member
	***********************************************************/

	select
		13 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	IP LOS - MH/CD - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP LOS - MH/CD - COB Claims Excluded - by Member
	***********************************************************/

	select
		183 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'MH/CD'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - MH/CD - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - MH/CD - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	IP LOS - Rehab - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP LOS - Rehab - COB Claims Excluded - by Member
	***********************************************************/

	select
		184 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Rehab'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - Rehab - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - Rehab - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	IP LOS - Maternity - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP LOS - Maternity - COB Claims Excluded - by Member
	***********************************************************/

	select
		185 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Maternity'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - Maternity - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - Maternity - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	IP LOS - Neonate - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP LOS - Neonate - COB Claims Excluded - by Member
	***********************************************************/

	select
		186 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Neonate'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - Neonate - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - Neonate - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	IP LOS - Other - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	IP LOS - Other - COB Claims Excluded - by Member
	***********************************************************/

	select
		187 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Other'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - Other - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - Other - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	IP Admits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP Admits - COB Claims Included - by Member
	***********************************************************/

	select
		72 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP Admits - MH/CD - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP Admits - MH/CD - COB Claims Included - by Member
	***********************************************************/

	select
		188 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'MH/CD'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - MH/CD - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - MH/CD - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP Admits - Rehab - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP Admits - Rehab - COB Claims Included - by Member
	***********************************************************/

	select
		189 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Rehab'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - Rehab - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - Rehab - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP Admits - Maternity - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP Admits - Maternity - COB Claims Included - by Member
	***********************************************************/

	select
		190 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Maternity'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - Maternity - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - Maternity - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP Admits - Neonate - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP Admits - Neonate - COB Claims Included - by Member
	***********************************************************/

	select
		191 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Neonate'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - Neonate - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - Neonate - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP Admits - Other - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP Admits - Other - COB Claims Included - by Member
	***********************************************************/

	select
		192 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Other'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP Admits - Other - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP Admits - Other - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP LOS - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP LOS - COB Claims Included - by Member
	***********************************************************/

	select
		73 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP LOS - MH/CD - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP LOS - MH/CD - COB Claims Included - by Member
	***********************************************************/

	select
		193 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'MH/CD'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - MH/CD - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - MH/CD - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP LOS - Rehab - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP LOS - Rehab - COB Claims Included - by Member
	***********************************************************/

	select
		194 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Rehab'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - Rehab - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - Rehab - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP LOS - Maternity - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP LOS - Maternity - COB Claims Included - by Member
	***********************************************************/

	select
		195 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Maternity'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - Maternity - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - Maternity - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP LOS - Neonate - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP LOS - Neonate - COB Claims Included - by Member
	***********************************************************/

	select
		196 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Neonate'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - Neonate - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - Neonate - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	IP LOS - Other - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	IP LOS - Other - COB Claims Included - by Member
	***********************************************************/

	select
		197 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.AdmitType = 'Other'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End IP LOS - Other - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End IP LOS - Other - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - COB Claims Excluded - by Member
	***********************************************************/
	
	select
		24 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - MH/CD - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - MH/CD - COB Claims Excluded - by Member
	***********************************************************/
	
	select
		198 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'MH/CD'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - MH/CD - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - MH/CD - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - Rehab - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - Rehab - COB Claims Excluded - by Member
	***********************************************************/
	
	select
		199 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Rehab'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - Rehab - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - Rehab - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - Maternity - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - Maternity - COB Claims Excluded - by Member
	***********************************************************/
	
	select
		200 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Maternity'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - Maternity - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - Maternity - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - Neonate - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - Neonate - COB Claims Excluded - by Member
	***********************************************************/
	
	select
		201 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Neonate'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - Neonate - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - Neonate - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - Other - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - Other - COB Claims Excluded - by Member
	***********************************************************/
	
	select
		202 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Other'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - Other - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - Other - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - COB Claims Excluded - by Member
	***********************************************************/

	select
		49 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - MH/CD - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - MH/CD - COB Claims Excluded - by Member
	***********************************************************/

	select
		203 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'MH/CD'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - MH/CD - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - MH/CD - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - Rehab - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - Rehab - COB Claims Excluded - by Member
	***********************************************************/

	select
		204 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Rehab'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - Rehab - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - Rehab - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - Maternity - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - Maternity - COB Claims Excluded - by Member
	***********************************************************/

	select
		205 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Maternity'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - Maternity - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - Maternity - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - Neonate - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - Neonate - COB Claims Excluded - by Member
	***********************************************************/

	select
		206 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Neonate'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - Neonate - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - Neonate - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - Other - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - Other - COB Claims Excluded - by Member
	***********************************************************/

	select
		207 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithoutCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Other'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - Other - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - Other - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - COB Claims Included - by Member
	***********************************************************/

	select
		74 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where
	
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - MH/CD - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - MH/CD - COB Claims Included - by Member
	***********************************************************/

	select
		208 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'MH/CD'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - MH/CD - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - MH/CD - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - Rehab - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - Rehab - COB Claims Included - by Member
	***********************************************************/

	select
		209 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Rehab'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - Rehab - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - Rehab - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - Maternity - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - Maternity - COB Claims Included - by Member
	***********************************************************/

	select
		210 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Maternity'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - Maternity - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - Maternity - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - Neonate - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - Neonate - COB Claims Included - by Member
	***********************************************************/

	select
		211 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Neonate'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - Neonate - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - Neonate - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP Admits - Other - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP Admits - Other - COB Claims Included - by Member
	***********************************************************/

	select
		212 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalAdmits,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfAdmits cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Other'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP Admits - Other - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP Admits - Other - COB Claims Included
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - COB Claims Included - by Member
	***********************************************************/

	select
		75 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - MH/CD - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - MH/CD - COB Claims Included - by Member
	***********************************************************/

	select
		213 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'MH/CD'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - MH/CD - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - MH/CD - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - Rehab - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - Rehab - COB Claims Included - by Member
	***********************************************************/

	select
		214 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Rehab'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - Rehab - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - Rehab - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - Maternity - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - Maternity - COB Claims Included - by Member
	***********************************************************/

	select
		215 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Maternity'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - Maternity - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - Maternity - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - Neonate - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - Neonate - COB Claims Included - by Member
	***********************************************************/

	select
		216 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Neonate'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - Neonate - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - Neonate - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed IP LOS - Other - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed IP LOS - Other - COB Claims Included - by Member
	***********************************************************/

	select
		217 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,convert(decimal(18,4),sum(isnull(ip.TotalLOS,0)/isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #IPSummaryWithCOB ip	--will only have non zero IP Admits
		join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
		left join #CfDays cf
			on ip.admit_ym = cf.SERVICE_YRMO
				and ip.LOB = cf.LOB
	where ip.AdmitType = 'Other'
	and 
		@periodCode not in ('3 Months', '6 Months', '12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	End Completed IP LOS - Other - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	End Completed IP LOS - Other - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last IP Admit - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Last IP Admit - COB Claims Excluded - by Member
	***********************************************************/

	select
		128 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate12 as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,max(ip.last_admit_dt) as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #LastAdmitDate ip
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where ip.COBFlag = 0
	and 
		@periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	Last IP Admit - COB Claims Excluded - by Member
	***********************************************************/
	/*********************************************************************************************
	Last IP Admit - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last IP Admit - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Last IP Admit - COB Claims Included - by Member
	***********************************************************/

	select
		129 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,1 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@admitEndDate,112) as REPORT_YEARMO
		,@periodCode as PERIOD_CODE
		,@admitBeginDate12 as [PERIOD_START_DATE]
		,@admitEndDate as [PERIOD_END_DATE]
		,@paidThroughDate as PERIOD_QLFR_DATE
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
		,max(ip.last_admit_dt) as [RESULT_DATE]
		,null as [RESULT_NBR]
	from #LastAdmitDate ip
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on ip.MEM_DERIVED_ID = mem.MEM_DERIVED_ID
	where
		@periodCode in ('12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)
		
	/***********************************************************
	Last IP Admit - COB Claims Included - by Member
	***********************************************************/
	/*********************************************************************************************
	Last IP Admit - COB Claims Included
	*********************************************************************************************/

	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/
	
	-- Drop temp tables
	--if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#CfAdmits')                  is not null drop table #CfAdmits
	if object_id('tempdb..#IPDatesWithCOB')      is not null drop table #IPDatesWithCOB
	if object_id('tempdb..#IPDatesWithoutCOB')   is not null drop table #IPDatesWithoutCOB
	if object_id('tempdb..#IPSummaryWithCOB')    is not null drop table #IPSummaryWithCOB
	if object_id('tempdb..#IPSummaryWithoutCOB') is not null drop table #IPSummaryWithoutCOB
	if object_id('tempdb..#LastAdmitDate')       is not null drop table #LastAdmitDate


END
GO

 IF OBJECT_ID('dbo.spInsightPGInpatient') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGInpatient >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGInpatient >>>'
GO
