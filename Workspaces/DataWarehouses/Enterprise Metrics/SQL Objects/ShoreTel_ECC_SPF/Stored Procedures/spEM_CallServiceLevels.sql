USE [ShoreTel_ECC_SPF]
GO

/****** Object:  StoredProcedure [dbo].[spEM_CallServiceLevels]    Script Date: 12/06/2011 10:47:45 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spEM_CallServiceLevels]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[spEM_CallServiceLevels]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[spEM_CallServiceLevels]
	 @startdate DATE
	,@enddate DATE
	,@groupname nvarchar(255
	--@pBeginTime INT
	--,@pEndTime INT
	
	)
	
AS
/*
execute [dbo].[spEM_CallServiceLevels] '1/1/2019','1/31/2019','3,4,6,14,15,161,169,170'

--3		--CS-GOV
--,4	--CS-GOV-Provider
--,6	--Pharmacy SVC's
--,14	--CS-GOV-VIP
--,15	--Pharmacy-VIP
--,161	--CS-GOV-Medicaid
--,169	--MedicaidProvider
--,170	--Medicaid Spanish

*/
/*
=======================================================================================================================
-- Procedure Name: dbo.spEM_CallServiceLevels		
-- Creation Date: 2013-08-14					
-- Copyright: PacificSource					
-- Written by: James Hanson	
=======================================================================================================================			
 Data Source Tables:
	ShoreTel_ECC_SPF.dbo.grp_dmno -->No longer used as of 02/25/2019
	ShoreTel_ECC_SPF.dbo.grp/
	ShoreTel_ECC_SPF.dbo.grps
=======================================================================================================================									
-- Major Updates:							
-- Date: 		Developer: 		Description:			
=======================================================================================================================
--	2015-07-17	James Hanson	Intial creation of sproc.
--  2019-02-18  Brenda Ackerson Request HD#234800 - Enterprise Metrics - Shortel - spEM_CallServiceLevels - Call Service Levels not match
								Added Time parameters as this was hardcoded for specific times. --Between 7 and 20
								Defaulted to 5AM and 6PM to capture any additional calls outside the original time constraints.	
--  2019-02-25  Brenda Ackerson Replaced the original code that used the ShoreTel_ECC_SPF.dbo.grp_dmno code with
								code that uses the ShoreTel_ECC_SPF.dbo.grps table and same logic as used in the
								Call Distribution Report By Group procedures. Request HD#234800.
--  2019-02-26  Brenda Ackerson Modified code in lines 284-606 to use acd_calls_total vs acd_calls_accepted in the select
								statements. Added or sum(AnsweredLessThanThirtySec) = 0 into the logic.	
--  2019-03-07  Brenda Ackerson Fixed Metric ID 22 and 23 as they were changed in error.									
=======================================================================================================================
Note: More changes are needed to get results similar to Call Distribution By Group reports.
This data had calls after 6PM, until 8:30PM in some cases, set EndTime to 1410.
=======================================================================================================================
*/

BEGIN

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	set nocount on;

	/* For testing		
	declare @groupname VARCHAR(MAX)			set @groupname ='3,4,6,14,15,161,169,170' 
	declare @startdate DATE					set @startdate = '01-01-2019'
	declare @enddate DATE					set @enddate = '01-31-2019'
	declare @pBeginTime INT					set @pBeginTime = 300 -->5AM
	declare @pEndTime INT					set @pEndTime = 1410 -->8:30PM  1260  -->6PM	
	*/

	declare @pGroupIDLocal VARCHAR(MAX)		set @pGroupIDLocal	= @groupname --The values are Group ID and not names.
	declare @pStartDateLocal DATE			set @pStartDateLocal = @startdate
	declare @pEndDateLocal DATE				set @pEndDateLocal	 = @enddate
	declare @pBeginTimeLocal INT			set @pBeginTimeLocal = 300	--@pBeginTime
	declare @pEndTimeLocal INT				set @pEndTimeLocal	 = 1410 -->8:30PM  --@pEndTime 


	/* Get groups */
	if object_id('tempdb..#groups') is not null drop table #groups;
	select group_id, g_name, g_target_asa
	into #groups
	from ShoreTel_ECC_SPF.dbo.grp
	where group_id in (select data from ShoreTel_ECC_SPF.dbo.split(@pGroupIDLocal,','));
	--select * from #groups;


	/* Get Call Data */
	if object_id('tempdb..#CallData') is not null drop table #CallData;	
	select  
		 gd.group_id
		,gd.g_name
		,isnull(acd_calls_total,0) as acd_calls_total
		,isnull(acd_calls_accepted,0) as acd_calls_accepted
		,isnull(acd_calls_answered,0) as acd_calls_answered
		,isnull(acd_calls_answered_by_another_group,0) as acd_calls_answered_by_another_group

		,isnull(acd_calls_abandoned,0) as acd_calls_abandoned
		,isnull(acd_calls_interflowed_out,0) as acd_calls_interflowed_out

		--,isnull(total_dmn_talk_time,0) as total_dmn_talk_time
		--,isnull(total_dmn_wait_time_bef_abndn,0) as total_dmn_wait_time_bef_abndn
		,isnull(total_dmn_wait_time_til_answered,0) as total_dmn_wait_time_til_answered
	
		--results in seconds
		--,isnull(avg_dmn_talk_time,0) as avg_dmn_talk_time
		--,isnull(avg_dmn_wait_time_bef_abndn,0) as avg_dmn_wait_time_bef_abndn
		,isnull(avg_dmn_wait_time_til_answered,0) as avg_dmn_wait_time_til_answered
		--,isnull(acd_longest_wait_til_answered,0) as acd_longest_wait_til_answered
		--,isnull(acd_shortest_wait_time_bef_abndn,0) as acd_shortest_wait_time_bef_abndn
		--,isnull(acd_longest_wait_time_bef_abndn,0) as acd_longest_wait_time_bef_abndn
	
		--results in time format
		--,isnull(dbo.SecondsToHHMMSS(avg_dmn_talk_time),'00:00:00') as avg_dmn_talk_time_HHMMSS
		--,isnull(dbo.SecondsToHHMMSS(avg_dmn_wait_time_bef_abndn),'00:00:00') as avg_dmn_wait_time_bef_abndn_HHMMSS
		--,isnull(dbo.fn_return_SecondsToHHMMSS(avg_dmn_wait_time_til_answered),'00:00:00') as avg_dmn_wait_time_til_answered_HHMMSS
		--,isnull(dbo.SecondsToHHMMSS(acd_longest_wait_til_answered),'00:00:00') as acd_longest_wait_til_answered_HHMMSS
		--,isnull(dbo.SecondsToHHMMSS(acd_shortest_wait_time_bef_abndn),'00:00:00') as acd_shortest_wait_time_bef_abndn_HHMMSS
		--,isnull(dbo.SecondsToHHMMSS(acd_longest_wait_time_bef_abndn),'00:00:00') as acd_longest_wait_time_bef_abndn_HHMMSS
	
		,isnull(AnsweredLessThanThirtySec,0) as AnsweredLessThanThirtySec

		--,convert(float,ag.agents_acd_login_time)/3600.00 as agents_logged_in
	INTO #CallData
	from
	
		(
			select 
				 gd.group_id
				,gd.g_name
				,sum(acd_calls_total) as acd_calls_total
				,sum(acd_calls_accepted) as acd_calls_accepted
				,sum(acd_calls_answered) as acd_calls_answered
				,sum(acd_calls_answered_by_another_group) as acd_calls_answered_by_another_group
				,sum(acd_calls_abandoned) as acd_calls_abandoned
				,sum(acd_calls_interflowed_out) as acd_calls_interflowed_out
			
				,sum(dmn_talk_time)	as total_dmn_talk_time
				,sum(dmn_wait_time_bef_abndn) as total_dmn_wait_time_bef_abndn
				,sum(dmn_wait_time_til_answered) as total_dmn_wait_time_til_answered
				
				--avg_dmn_talk_time
				,case 
					when sum(acd_calls_answered) <> 0
					then sum(dmn_talk_time)/sum(acd_calls_answered)
					else 0
				end	as avg_dmn_talk_time
				
				--avg_dmn_wait_time_bef_abndn
				,case 
					when sum(acd_calls_abandoned) <> 0
					then sum(dmn_wait_time_bef_abndn)/sum(acd_calls_abandoned)
					else 0
				end	as avg_dmn_wait_time_bef_abndn
				
				--avg_dmn_wait_time_til_answered
				,case 
					when sum(acd_calls_answered) <> 0
					then sum(dmn_wait_time_til_answered)/sum(acd_calls_answered)
					else 0
				end	as avg_dmn_wait_time_til_answered
					
				,max(dmn_longest_wait_til_answered) as 	acd_longest_wait_til_answered
				,min(dmn_shortest_wait_time_bef_abndn) as acd_shortest_wait_time_bef_abndn
				,max(dmn_longest_wait_time_bef_abndn) as acd_longest_wait_time_bef_abndn
					
				,sum(AnsweredLessThanThirtySec) as AnsweredLessThanThirtySec
	
			from
			(
				select 
					 gd.group_id
					,g.g_name
					,g.g_target_asa
					,'' AS domain_id --> Column not available
					,gd.g_date As dmn_date
					,gd.g_time AS dmn_time
					,gd.g_time_string As dmn_time_string
					,gd.g_acd_accepted
 						 + gd.g_outb_acd_accepted 
						--Abandoned --Call Distribution Reports did not include abandoned calls 
						 --+ dmn_grp_abndn
						 --+ dmn_ovrfl_in_abndn 
						 --Include Transferred Out - g_acd_calls_interflowed_out
						 + gd.g_acd_ovfin_intfl_out 
						 + g_acd_direct_intfl_out
						 + g_acd_requested_cb
						 --Include Interflowed In and Callbacks
						 + gd.g_acd_interflow_in 
						 + gd.g_acd_callback_activated
					 as acd_calls_total
					,gd.g_acd_accepted
					 ---+ dmn_grp_abndn+dmn_ovrfl_in_abndn --abandoned exclude?
 						 + gd.g_outb_acd_accepted 
						 --Include Transferred Out g_acd_calls_interflowed_out
						 + gd.g_acd_ovfin_intfl_out 
						 + g_acd_direct_intfl_out
						 + g_acd_requested_cb
						--Include Interflowed In and Callbacks
						 + gd.g_acd_interflow_in 
						 + gd.g_acd_callback_activated
						 --Exclude all transfered Calls
						 - isnull(gd.g_acd_trnsfrd_in_out,0)			
						 as acd_calls_accepted	

					,'' AS dmn_grp_answered	--> Column not available
					,	gd.g_acd_ovfin_answd_sti1 + gd.g_acd_ovfin_answd_sti2 + gd.g_acd_ovfin_answd_sti3
						+ gd.g_acd_ovfin_answd_sti4 + gd.g_acd_ovfin_answd_sti5 + gd.g_acd_ovfin_answd_sti6  AS dmn_ovrfl_in_answered --VERIFY correct column(s)

					,	  gd.g_acd_direct_answd_sti1 + gd.g_acd_direct_answd_sti2 + gd.g_acd_direct_answd_sti3 
						+ gd.g_acd_direct_answd_sti4 + gd.g_acd_direct_answd_sti5 + gd.g_acd_direct_answd_sti6 
						+ gd.g_acd_ovfin_answd_sti1 + gd.g_acd_ovfin_answd_sti2 + gd.g_acd_ovfin_answd_sti3
						+ gd.g_acd_ovfin_answd_sti4 + gd.g_acd_ovfin_answd_sti5 + gd.g_acd_ovfin_answd_sti6 
						--Include Answered by another group
						+ gd.g_acd_ovfin_answd_another + gd.g_acd_direct_answd_another 
						--Include Outbound Answered
						+ gd.g_outb_acd_answered
						 --Include Transferred Out - g_acd_calls_interflowed_out --Except Requested Callbacks.
						+ gd.g_acd_ovfin_intfl_out 
						+ gd.g_acd_direct_intfl_out
						as acd_calls_answered	
						--,dmn_grp_answered + dmn_ovrfl_in_answered as acd_calls_answered	--! CORRECT ***OLD CODE

					,'' AS dmn_grp_abndn		--> Column not available
					,'' AS dmn_ovrfl_in_abndn	--> Column not available
					,gd.g_acd_ovfin_aband_sti1 + gd.g_acd_ovfin_aband_sti2 + gd.g_acd_ovfin_aband_sti3 
						+ gd.g_acd_ovfin_aband_sti4 + gd.g_acd_ovfin_aband_sti5 + gd.g_acd_ovfin_aband_sti6 
						+ gd.g_acd_direct_aband_sti1 + gd.g_acd_direct_aband_sti2 + gd.g_acd_direct_aband_sti3 
						+ gd.g_acd_direct_aband_sti4 + gd.g_acd_direct_aband_sti5 + gd.g_acd_direct_aband_sti6 
						--+ gd.g_outb_abndn_within_tasa
						as acd_calls_abandoned	--! CORRECT
					--,dmn_grp_abndn + dmn_ovrfl_in_abndn as acd_calls_abandoned	--! CORRECT ***OLD CODE

					,'' AS dmn_grp_answered_by_another_grp --> Column not available
					,gd.g_acd_ovfin_answd_another AS dmn_overfl_in_answered_by_another_grp
					,gd.g_acd_ovfin_answd_another + gd.g_acd_direct_answd_another as acd_calls_answered_by_another_group	--! CORRECT

					,g_acd_direct_intfl_out as dmn_interfl_out --VERIFY correct column(s)
					,gd.g_acd_ovfin_intfl_out as dmn_overfl_in_interfl_out	
					,gd.g_acd_ovfin_intfl_out + g_acd_direct_intfl_out +  gd.g_acd_requested_cb as acd_calls_interflowed_out	--! CORRECT

					,gd.g_acd_talk AS dmn_talk_time	--! CORRECT 
					,gd.g_acd_accumulated_abndn As dmn_wait_time_bef_abndn	--! CORRECT
					,gd.g_acd_from_enter_pbx_to_agent As dmn_wait_time_til_answered	--!	CORRECT
					,gd.g_acd_longst_until_answered As dmn_longest_wait_til_answered	--!	CORRECT
					,gd.g_acd_shortest_abndn As  dmn_shortest_wait_time_bef_abndn	--!	CORRECT
					,gd.g_acd_longest_abndn   As dmn_longest_wait_time_bef_abndn	--!	CORRECT

					--Answered under 30 Seconds
					,gd.g_acd_direct_answd_sti1 + gd.g_acd_ovfin_answd_sti1 as dmn_answered1	
					,gd.g_acd_direct_answd_sti2 + gd.g_acd_ovfin_answd_sti2 as dmn_answered2	
					,gd.g_acd_direct_answd_sti3 + gd.g_acd_ovfin_answd_sti3 as dmn_answered3	
					,	  --Only sti1, sti2, sti3 are 30 seconds and under
						  gd.g_acd_direct_answd_sti1 + gd.g_acd_direct_answd_sti2 + gd.g_acd_direct_answd_sti3 
						+ gd.g_acd_ovfin_answd_sti1 + gd.g_acd_ovfin_answd_sti2 + gd.g_acd_ovfin_answd_sti3
						+ gd.g_outb_acd_answered_before_target_asa 
						--There are no columns that indicate that these were answered less than 30 seconds
						+ gd.g_acd_ovfin_answd_another + gd.g_acd_direct_answd_another
						as AnsweredLessThanThirtySec
 				from ShoreTel_ECC_SPF.dbo.grps as gd
				join #groups as g
					on gd.group_id = g.group_id
				where 
					gd.g_date between @pStartDateLocal and @pEndDateLocal
					AND gd.g_time >= @pBeginTimeLocal AND gd.g_time < @pEndTimeLocal

			) as gd
			group by 	
				 gd.group_id
				,gd.g_name
		) as gd
		
		--select * from #CallData order by g_name;	

	/* Final Select Statements */
	select *
	from 
	(
	/*********************************************************************************************************************/
	--Abandoned
	/*********************************************************************************************************************/
	--Medicare Member
	select 
		'351' as MetricID	--Professional 
		--,case when sum(acd_calls_total) = 0 then 0 else sum(acd_calls_abandoned+acd_calls_interflowed_out) end as NumeratorValue
		,case when sum(acd_calls_total) = 0 then 0 else sum(acd_calls_abandoned) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (3,14)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicare Provider
	select 
		'352' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 then 0 else sum(acd_calls_abandoned) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (4)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicare & Medicaid Pharmacy
	select 
		'353' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 then 0 else sum(acd_calls_abandoned) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (6,15)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Spanish Member
	select 
		'354' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 then 0 else sum(acd_calls_abandoned+acd_calls_interflowed_out) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (170)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Member
	select 
		'355' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 then 0 else sum(acd_calls_abandoned) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (161)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Member & Spanish Member
	select 
		'4' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 then 0 else sum(acd_calls_abandoned) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (170,161)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Provider
	select 
		'5' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 then 0 else sum(acd_calls_abandoned) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (169)
		and 
		acd_calls_total is not null
	UNION ALL
	/*********************************************************************************************************************/
	--Calls Answered Less Than 30 Seconds
	/*********************************************************************************************************************/
	--Medicare Member
	select 
		'346' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 or sum(AnsweredLessThanThirtySec) = 0 then 0 else sum(AnsweredLessThanThirtySec) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (3,14)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicare Provider
	select 
		'347' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 or sum(AnsweredLessThanThirtySec) = 0 then 0 else sum(AnsweredLessThanThirtySec) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (4)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicare & Medicaid Pharmacy
	select 
		'348' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 or sum(AnsweredLessThanThirtySec) = 0 then 0 else sum(AnsweredLessThanThirtySec) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (6,15)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Spanish Member
	select 
		'349' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 or sum(AnsweredLessThanThirtySec) = 0 then 0 else sum(AnsweredLessThanThirtySec) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (170)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Member
	select 
		'350' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 or sum(AnsweredLessThanThirtySec) = 0 then 0 else sum(AnsweredLessThanThirtySec) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (161)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Provider
	select 
		'2' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 or sum(AnsweredLessThanThirtySec) = 0 then 0 else sum(AnsweredLessThanThirtySec) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (169)
		and 
		acd_calls_total is not null	
	UNION ALL
	--Medicaid Member & Spanish Member
	select 
		'3' as MetricID	--Professional 
		,case when sum(acd_calls_total) = 0 or sum(AnsweredLessThanThirtySec) = 0 then 0 else sum(AnsweredLessThanThirtySec) end as NumeratorValue
		,isnull(sum(acd_calls_total),0) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (170,161)
		and 
		acd_calls_total is not null
	UNION ALL
	/*********************************************************************************************************************/
	--Calls Volume
	/*********************************************************************************************************************/
	--Medicare Member
	select 
		'356' as MetricID	--Professional 
		,sum(acd_calls_total) as NumeratorValue
		,sum(1) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (3,14)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicare Provider
	select 
		'357' as MetricID	--Professional 
		,sum(acd_calls_total) as NumeratorValue
		,sum(1) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (4)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicare & Medicaid Pharmacy
	select 
		'358' as MetricID	--Professional 
		,sum(acd_calls_total) as NumeratorValue
		,sum(1) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (6,15)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Spanish Member
	select 
		'359' as MetricID	--Professional 
		,sum(acd_calls_total) as NumeratorValue
		,sum(1) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (170)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Member
	select 
		'360' as MetricID	--Professional 
		,sum(acd_calls_total) as NumeratorValue
		,sum(1) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (161)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Member & Spanish Member
	select 
		'23' as MetricID	--Professional 
		,sum(acd_calls_total) as NumeratorValue
		,sum(1) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (170,161)
		and 
		acd_calls_total is not null
	UNION ALL
	--Medicaid Provider
	select 
		'22' as MetricID	--Professional 
		,sum(acd_calls_total) as NumeratorValue
		,sum(1) as DenominatorValue
		,@pStartDateLocal as PeriodDateStart
		,@pEndDateLocal as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #CallData
	where
		group_id in (169)
		and 
		acd_calls_total is not null
	) as u
--order by cast(MetricID as int);


END
GO