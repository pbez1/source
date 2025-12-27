USE [HPXR]
GO
/****** Object:  StoredProcedure [dbo].[PR_POPULATE_STAGE_CDC_MEPE_EXT]    Script Date: 12/13/2019 8:46:09 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


--IF OBJECT_ID('dbo.PR_POPULATE_STAGE_CDC_MEPE_EXT') IS NOT NULL
--BEGIN
--    DROP PROCEDURE dbo.PR_POPULATE_STAGE_CDC_MEPE_EXT
--    IF OBJECT_ID('dbo.PR_POPULATE_STAGE_CDC_MEPE_EXT') IS NOT NULL
--        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_STAGE_CDC_MEPE_EXT >>>'
--    ELSE
--        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_STAGE_CDC_MEPE_EXT >>>'
--END
--GO

ALTER   PROCEDURE [dbo].[PR_POPULATE_STAGE_CDC_MEPE_EXT]
WITH RECOMPILE
AS 

/*
-- ************************************************************************
-- Procedure Name: PR_POPULATE_STAGE_CDC_MEPE_EXT						
-- Creation Date: 2015-05-13						
-- Copyright: PacificSource					
-- Written by: James Hanson			
--									
-- Purpose: Populate CDC for MEPE_EXT (MEPE plus other extended tables/fields, e.g. LSTY, MECD). Used as part of nightly ETL process
--		* Used by MEMBER_MONTH_FACT	& MMF Pre Load scripts		
-- 										
--									
-- Change Log:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
-- 2015-05-13	James Hanson	Creation of Sproc as result of new MMF requirements for Medicaid data
-- 2015-05-20	James Hanson	Added remaining MEPE fields and exclude the ELIG_IND = Y logic so this can work for ELGIBLITY_FACT staging too
-- 2015-05-20	James Hanson	Added in SNRG Dates and Value
-- 2015-05-26	James Hanson	Rewrote logic to identify spans as original was not always correct
-- 2015-06-09	James Hanson	Add function to remove 'SNRG ' from SNRG records as this shoudl not be there
-- 2015-06-15	James Hanson	Commented out the "Cleanup" section that is intended to reset records if ETL fails... however the code doesn't work!
-- 2015-07-14	James Hanson	Modified logic for pulling Region Code (using MECD table cfor County Code and EMS and Historical Crosswalks for the CCO Type)
-- 2015-08-03	James Hanson	Removed some of the Date fields to avoid duplication of records when overlapping dates are present
--								This would cause the Orphan and New logic to not always work for these records which could end with duplicate data or lack thereof
-- 2015-08-28	James Hanson	Added logic to exclude attachments with no effective date (= 1/1/1753) as these are invalid records
-- 2015-11-09	James Hanson	Created physical table for the Full MEPE_EXT data - to be used by the MMF load for new months being added to MMF
-- 2016-12-08	James Hanson	Added in Medicare County and State SCC Span code. This will help derive the Service Area
-- 2016-02-11	James Hanson	Adding Medicare County\State SCC Codes
--								Added in Medical PCP & Group, Dental PCP & Group, Attributed PCP & Group, Medical Psych PCP & Group
-- 2016-04-08	James Hanson	Added in Service Area, County Code and State Code (SSA Codes, not FIPS)
--								Added in MEPE_TERM_DT for use in determining records where Eff Date = Term Date which typically indicate no coverage
-- 2016-08-23	James Hanson	Breaking out MEPE_EXT into two tables: one for ELIGIBILITY_FACT to use and one for MEMBER_MONTH_FACT to use
--								Specifically CDC_MEPE_EXT_EF and MEPE_EXT_EF_FULL for ELIGIBILITY_FACT and CDC_MEPE_EXT and MEPE_EXT_FULL for MEMBER_MONTH_FACT
--								Dropping PCP, PDP, PMHP and Service Area fields from EF staging tables as we don't want to load this into ELIGIBILITY_FACT anymore
--								CDC_MEPE_EXT can continue to be used to pull in other member coverage type info into other ETL logic, processes as it respresent the lowest breakout of dates and the most information
-- 2016-12-09	James Hanson	Changed #CCO_TYPE temp table to store either a Y or a null value for PDPD_ID_DEN - multiple Dental PDPD_ID records exist per Medical PDPD_ID which results
--								in duplication of rows when creating the CDC_MEPE_EXT_EF and MEPE_EXT_EF_FULL tables and the downstream tables
-- 2017-12-29	James Hanson	Adding in logic to expand ICCS flag to include Risk Score. New logic states that if ICCS flag in Facets is set to Y OR New\Modified Risk Score (from Insight Model) is >= 7 then flag as ICCS
--								I'm seperating this out from the existing Attachment code. The Date Spans needs to be combined (Risk Score & ICCS Facets Attachment) and then rolled up (to avoid extra eligblity segment breakouts)
--								Also, the Risk Score used in ICCS will be applied to the month the Risk Score was reported (e.g. Risk Score reported on 3/31/2017 in Insight would be applied to 3/1/2017 - 3/31/2017)
-- 2018-02-08	James Hanson	Updated Risk Score pull from the Insight DM (for ICCS flagging) due to changes to the structure of the Insight Model
-- 2018-09-19	James Hanson	EMS is not listing PDPD_ID_DEN as blank values instead of null. Updated logic to handle that and added in checks to 
--								not pull from HPXR_STAGE.[stage].[MedicaidFacetsPlanXwalkProductMedDen_Historical] if the record exists in EMS.[dbo].[MedicaidFacetsPlanXwalk]
-- 2019-08-13	James Hanson	Updated ICCS_ENCC field to use the DxCG Modified Risk Score now that we retired the Modified Verisk\Truven Risk Score
-- 2019-08-19	Jody Pilsworth	Added With Recompile due to QA issue, and changed to Create OR Alter
-- 2019-12-13	James Hanson	Making modification to identifying CCO RegionCode and adding in the identifier by CCO Type (having to move from Product dim to Medicaid diM) - due to changes on the level this info is stored in the EMS crosswalk
-- 2020-01-31	James hanson	Made correction to the population of the #CCO_TYPE table... some really old Product IDs (from the Medicaid Conversion) were not pulling and needed to
--
-- ************************************************************************
*/

-- For Testing:
-- EXEC dbo.PR_POPULATE_STAGE_CDC_MEPE_EXT 

	-- Declare and initialize a variable to hold @@ERROR.
	DECLARE @ErrorSave int
	SET @ErrorSave = 0

	DECLARE @REFRESH_TYPE_EF char(1)	-- Valid values = F (Full) and I (Incremental)
			,@REFRESH_TYPE_MMF char(1)	-- Valid values = F (Full) and I (Incremental)
	
	--Determine if MEPE_EXT_EF should be a full refresh (ELIGIBILITY_FACT is empty)
	SELECT 
		@REFRESH_TYPE_EF = 
			CASE 
				WHEN COUNT(SUB_KEY) > 0 THEN 'I'
				ELSE 'F'
			END
	FROM
		(
			Select Top 5 *
			From HPXR.dbo.vwELIGIBILITY_FACT
		) AS MMF

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	--Determine if MEPE_EXT_EF should be a full refresh (MEMBER_MONTH_FACT is empty)
	SELECT 
		@REFRESH_TYPE_MMF = 
			CASE 
				WHEN COUNT(SUB_KEY) > 0 THEN 'I'
				ELSE 'F'
			END
	FROM
		(
			Select Top 5 *
			From HPXR.dbo.MEMBER_MONTH_FACT
		) AS MMF

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	Declare @updateDateEF datetime
			,@updateDateMMF datetime


	--!!!!!!!!!!!!!!!!! remove this next line before incremental testing
	--set @REFRESH_TYPE_EF ='I'	--temp for loading
	--set @REFRESH_TYPE_MMF ='I'	--temp for loading
	
	if @REFRESH_TYPE_EF = 'F'
	BEGIN
		truncate table HPXR_STAGE.stage.CDC_MEPE_EXT_EF	--truncate table since MMF needs to be fully reloaded
		set @updateDateEF = '1/1/1900'	--initate load (first load will load all records since "full"
	END
	else --incremental
		set @updateDateEF = getdate()	--use current date to load incremental
	
	if @REFRESH_TYPE_MMF = 'F'
	BEGIN
		truncate table HPXR_STAGE.stage.CDC_MEPE_EXT	--truncate table since MMF needs to be fully reloaded
		set @updateDateMMF = '1/1/1900'	--initate load (first load will load all records since "full"
	END
	else --incremental
		set @updateDateMMF = getdate()	--use current date to load incremental


	--truncate full MEPE_EXT Tables (reloads each time)
	truncate table HPXR_STAGE.[stage].[MEPE_EXT_EF_FULL]
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	
	truncate table HPXR_STAGE.[stage].[MEPE_EXT_FULL]
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave



	/************************************************************************************************/
	--Cleanup CDC_MEPE_EXT in the case the ETL failed or is re-run before the HPXR ETL has completed with success
	
	--Delete any "NEW" records that show as being inserted after the last run - this ensure that if there is
	--a failure and the sproc is re-run that the records are recaptured as being New

	--Commenting out section as it does not work... it deletes the prior loaed records (not good!)
	--leaving the old text just in case manual cleanup ever needs to occur due to failure... 
	/*

	Delete HPXR_STAGE.stage.CDC_MEPE_EXT
	where ACTION_DT >= (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
	and [ACTION] = 'NEW'

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	
	--Set any "ORPHAN" records to "NEW" records - this is to ensure that if there is a failure and the
	--sproc is re-run that the ones identified as Orphaned in are re-identified as Orphaned
	UPDATE HPXR_STAGE.stage.CDC_MEPE_EXT
	SET [ACTION] = 'NEW'
		,ACTION_DT = '1900-01-01'
	where ACTION_DT >= (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
	and [ACTION] = 'ORPHAN'

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	*/
	/************************************************************************************************/
/***************************************************************************************************************************/
--Populate MEPE_EXT_EF_FULL & CDC_MEPE_EXT_EF - used by ELIGIBLITY_FACT ETL
/***************************************************************************************************************************/
	--CCO Types
	--Pulls in data to determine if a Medical Product is associated with a Dental Product
	--This will determine if the CCO Type is A (dental included) or B (no dental) and help us derive the PHP Code
	--2018-09-19 - jrh - EMS is not listing PDPD_ID_DEN as blank values instead of null. Updated logic to handle that and added in checks to 
	--not pull from HPXR_STAGE.[stage].[MedicaidFacetsPlanXwalkProductMedDen_Historical] if the record exists in EMS.[dbo].[MedicaidFacetsPlanXwalk]
	
	select distinct PDPD_ID_MED as PDPD_ID, case when isnull(PDPD_ID_DEN,'') <> '' then 'Y' else null end as PDPD_ID_DEN
	INTO #CCO_TYPE
	from HPXR_STAGE.[stage].[MedicaidFacetsPlanXwalkProductMedDen_Historical] h
	where not exists (select PDPD_ID_MED from EMS.[dbo].[MedicaidFacetsPlanXwalk] x where isnull(h.PDPD_ID_MED,'') = isnull(x.PDPD_ID_MED,'') and isnull(h.PDPD_ID_RX,'') = isnull(x.PDPD_ID_RX,'') and isnull(h.PDPD_ID_DEN,'') = isnull(x.PDPD_ID_DEN,''))
	UNION
	select distinct PDPD_ID_RX as PDPD_ID, case when isnull(PDPD_ID_DEN,'') <> '' then 'Y' else null end as PDPD_ID_DEN
	from HPXR_STAGE.[stage].[MedicaidFacetsPlanXwalkProductMedDen_Historical] h
	where not exists (select PDPD_ID_MED from EMS.[dbo].[MedicaidFacetsPlanXwalk] x where isnull(h.PDPD_ID_MED,'') = isnull(x.PDPD_ID_MED,'') and isnull(h.PDPD_ID_RX,'') = isnull(x.PDPD_ID_RX,'') and isnull(h.PDPD_ID_DEN,'') = isnull(x.PDPD_ID_DEN,''))
	UNION
	select distinct PDPD_ID_DEN as PDPD_ID, case when isnull(PDPD_ID_DEN,'') <> '' then 'Y' else null end as PDPD_ID_DEN
	from HPXR_STAGE.[stage].[MedicaidFacetsPlanXwalkProductMedDen_Historical] h
	where PDPD_ID_DEN is not null
	and not exists (select PDPD_ID_MED from EMS.[dbo].[MedicaidFacetsPlanXwalk] x where isnull(h.PDPD_ID_MED,'') = isnull(x.PDPD_ID_MED,'') and isnull(h.PDPD_ID_RX,'') = isnull(x.PDPD_ID_RX,'') and isnull(h.PDPD_ID_DEN,'') = isnull(x.PDPD_ID_DEN,''))
	/*
	UNION

	select distinct PDPD_ID_MED, case when isnull(PDPD_ID_DEN,'') <> '' then 'Y' else null end as PDPD_ID_DEN
	from EMS.[dbo].[MedicaidFacetsPlanXwalk]
	UNION
	select distinct PDPD_ID_RX, case when isnull(PDPD_ID_DEN,'') <> '' then 'Y' else null end as PDPD_ID_DEN
	from EMS.[dbo].[MedicaidFacetsPlanXwalk]
	UNION
	select distinct PDPD_ID_DEN, case when isnull(PDPD_ID_DEN,'') <> '' then 'Y' else null end as PDPD_ID_DEN
	from EMS.[dbo].[MedicaidFacetsPlanXwalk]
	where PDPD_ID_DEN is not null
	*/
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	Create Clustered Index CCOType_Index1 on #CCO_TYPE(PDPD_ID)
	
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	
	/************************************************************************************************/
	--Get New\Modified Risk Score for ICCS Flag and combine with ICCS flag from Attachment data

	
--Pull all medicaid Risk Scores from Insight 
select 
	mem.MEM_SRCKEY
	,g.GRP_SRCKEY
	,endDate.DATE_VALUE as AsOfDate
	,case when endDate.DATE_VALUE = '12/31/9999' then endDate.DATE_VALUE when endDate.DATE_VALUE = '01/01/1753' then endDate.DATE_VALUE else dateadd(mm,-1,dateadd(dd,1,endDate.DATE_VALUE)) end as NewStartDate --apply Risk Score to ICCS logic for the month it was record for (e.g. 3/31/2017 = 3/1 - 3/31)
	,i.RESULT_NBR
INTO #RiskTemp
from INSIGHT_FACT i
	join INSIGHT_DIM id
		on i.INSIGHT_KEY = id.INSIGHT_KEY
	join DATE_DIM endDate
		on i.PERIOD_END_DT_KEY = endDate.DT_KEY
	join DATE_DIM startDate
		on i.PERIOD_START_DT_KEY = startDate.DT_KEY
	join INSIGHT_RUN_DIM run
		on i.INSIGHT_RUN_KEY = run.INSIGHT_RUN_KEY
	join PERIOD_DIM prd
		on i.PERIOD_KEY = prd.PERIOD_KEY
	join INSIGHT_MEM_ATT_DIM mematt
		on i.INSIGHT_MEM_ATT_KEY = mematt.INSIGHT_MEM_ATT_KEY
		and mematt.IS_CURRENT_IND = 'Y'

		join MEMBER_DIM mem
			on mematt.MEM_KEY = mem.MEM_KEY
		join BUS_SEG_SHORT_DIM bus
			on mematt.BUS_SEG_SHORT_KEY = bus.BUS_SEG_SHORT_KEY
		join GROUP_SUBGRP_DIM g
			on mematt.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
where
	id.INSIGHT_DEF_SRCKEY = 300	--Modified DxCG Risk Score
	and
	id.INSIGHT_INSTANCE_SRCKEY = 2	--Provider Level = NA, Member Level = Member, Incurred Date Range, Paid Through Qualifier
	and 
	i.IS_CURRENT_IND = 'Y'
	and
	run.IND_MAX_PRD_QLFR_DT = 'Y'
	and
	bus.BUS_SEG_1 = 'Medicaid'	--ICCS only applies to Medicaid
	and
	prd.PERIOD_CD = '12 Months'


	--Create Spans for Records
	select 
		risk.MEME_CK
		,risk.GRGR_CK
		,MEPE.CSPD_CAT as CSPD_CAT
		,SRC
		,ICCS_RISK
		,StartDate
		,EndDate	
		INTO #ICCSRaw
	from
	(
		select 
			MEM_SRCKEY as MEME_CK
			,GRP_SRCKEY as GRGR_CK
			--,MEPE.CSPD_CAT as CSPD_CAT
			,convert(varchar(255),'Risk >= 7') as SRC
			,case when RESULT_NBR >= 7 then 'Y' else 'N' end as ICCS_RISK	--should always be Y (only brinign records in before this that are Risk >= 7)
			,NewStartDate as StartDate
			,case 
				when LEAD(AsOfDate,1) OVER (Partition by MEM_SRCKEY Order By MEM_SRCKEY,AsOfDate) is null
					then '12/31/9999'
				else LEAD(AsOfDate,1) OVER (Partition by MEM_SRCKEY Order By MEM_SRCKEY,AsOfDate)
			end as EndDate	
		from #RiskTemp risk
		where 
			--MEM_SRCKEY = '29364800'
			--and 
			MEM_SRCKEY in  
			(
				select sub.MEM_SRCKEY
				from #RiskTemp sub
				where sub.RESULT_NBR >= 7
			)
	) risk
	--Get CSPD Assignments
	join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
			on risk.MEME_CK = MEPE.MEME_CK
			and risk.GRGR_CK = MEPE.GRGR_CK
			and 
				(
					risk.StartDate between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR
					case EndDate 
						when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
							then '9999-12-31'
						else EndDate
					end between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR 
					MEPE.MEPE_EFF_DT between EndDate and case EndDate 
																		when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
																			then '9999-12-31'
																		else EndDate
																	end
					OR 
					MEPE.MEPE_TERM_DT between EndDate and case EndDate 
																		when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
																			then '9999-12-31'
																		else EndDate
																	end
				)	

	UNION ALL
	--Pull Attachments ICCS records (Facets)
	Select Distinct 
		MEME.MEME_CK
		,MEME.GRGR_CK
		,MEPE.CSPD_CAT
		--,ATXR.ATSY_ID
		,ATSY.ATSY_DESC as SRC
		,'Y' AS ICCS_RISK
		,ATUF.ATUF_DATE1 as StartDate
		,case ATUF_DATE2 
			when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
				then '9999-12-31'
			else ATUF_DATE2
		end as EndDate
	From 
		FACETS.dbo.CMC_MEME_MEMBER AS MEME
		INNER JOIN FACETS.dbo.CMC_GRGR_GROUP GRGR
			on MEME.GRGR_CK = GRGR.GRGR_CK
		INNER Join FACETS.dbo.CER_ATXR_ATTACH_U AS ATXR 
				ON MEME.ATXR_SOURCE_ID = ATXR.ATXR_SOURCE_ID
		INNER Join FACETS.dbo.CER_ATUF_USERFLD_D AS ATUF 
				ON ATXR.ATXR_DEST_ID = ATUF.ATXR_DEST_ID AND ATXR.ATSY_ID = ATUF.ATSY_ID
		INNER Join FACETS.dbo.CER_ATSY_STYLE_D AS ATSY 
				ON ATXR.ATSY_ID = ATSY.ATSY_ID
		--join to get CSPD_CAT from MEPE since this will apply to all MEPE records
		join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
			on MEME.MEME_CK = MEPE.MEME_CK
			and MEME.GRGR_CK = MEPE.GRGR_CK
			and 
			(
				ATUF.ATUF_DATE1 between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
				OR
				case ATUF_DATE2 
					when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
						then '9999-12-31'
					else ATUF_DATE2
				end between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
				OR 
				MEPE.MEPE_EFF_DT between ATUF_DATE2 and case ATUF_DATE2 
																	when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
																		then '9999-12-31'
																	else ATUF_DATE2
																end
				OR 
				MEPE.MEPE_TERM_DT between ATUF_DATE2 and case ATUF_DATE2 
																	when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
																		then '9999-12-31'
																	else ATUF_DATE2
																end
			)	
	Where 
		ATXR.ATTB_ID = 'MEME'
		AND ATXR.ATSY_ID = 'K002'	--ICCS Flag
		AND ATSY.ATSY_DESC = 'ICCS/ENCC'	--ICCS Flag
		AND GRGR.GRGR_ID like 'NK%'	--Medicaid Only
		AND ATUF.ATUF_DATE1 <> '1/1/1753'	--Invalid start date... exclude values
		
		
	--create new eligbilty spans by combining both sources of ICCS info
	;with
	ValidDatesICCS as 
	(	
		select 
		MEME_CK
		,GRGR_CK
		,CSPD_CAT
		,StartDate as SpanDate
		,convert(varchar(255),'1-Eff') as DateComp
	from #ICCSRaw
	where ICCS_RISK = 'Y'
	UNION
	select 
		MEME_CK
		,GRGR_CK
		,CSPD_CAT
		,EndDate as SpanDate
		,convert(varchar(255),'3-Term') as DateComp
	from #ICCSRaw
	where ICCS_RISK = 'Y'
	)
	,ValidDatesWBreaksICCS as
	(
		--existing eff and term dates
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,SpanDate
			,DateComp
		from ValidDatesICCS
	
		UNION
		--add new term dates (to avoid overlapping records) and to ensure eff to term flow works
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			--,dateadd(dd,-1,[Date])
			,case 
				when 
						lag(SpanDate,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) 
							= case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
						--next check to make sure the prior date is a term, if so don't add record
						and lag(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) = '3-Term'
						and DateComp = '1-Eff'	--current record is an effective date
					then null
				when 
						DateComp = '1-Eff'
						--make sure the prior date is not a term (since we are adding a new term)
						--and isnull(lag(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp),'') <> '3-Term'
					then case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
				else null
			end as SpanDate
			--,Source
			,'4-NewTerm' as DateComp
			
		from ValidDatesICCS
	
		UNION
		--add new eff dates (to avoid overlapping records) and to ensure eff to term flow works
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			--,dateadd(dd,1,[Date])
			,case 
				when 
						lead(SpanDate,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) = 
							case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
						--next check to see if next date is an effective date, if so do not add a new record
						and isnull(lead(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp),'') = '1-Eff'
						and DateComp = '3-Term'	--current record is a term
					then null
				when 
						DateComp = '3-Term'
						--check to make sure prior date is not an effective date (since we are adding an effective date)
						--and lead(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) <> '1-Eff'
					then case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
				else null
			end as SpanDate
			--,Source
			,'2-NewEff' as DateComp
			
		from ValidDatesICCS
	)
	
	--order the rows so we can pull in only the correct records (use even rows and pull the next (lead) row for the term date
	,ValidDatesOrderedICCS as
	(
		select  
			ROW_NUMBER() OVER (Partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) as ID
			,MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,SpanDate/*,Source*/
			,DateComp
		from ValidDatesWBreaksICCS
		where SpanDate is not null
	)
	--Pull in the current valid from and the next (lead) date as term
	,ValidDatesFinalICCS as
	(
		Select 
			ID
			,MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,SpanDate as ValidFrom
			,lead(SpanDate,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT Order by SpanDate,DateComp) ValidTo	--use lead Window function to pull in the the next date
			from ValidDatesOrderedICCS
	)
	select *
	INTO #ICCSDates
	from ValidDatesFinalICCS
	where 	
	ID % 2 = 0	--pull in even numbers only and use next record (lead) to obtain the term date
	order by MEME_CK,GRGR_CK,CSPD_CAT,ValidTo,ValidFrom


	--Find all ICCS = Y Spans
	select distinct iccs.*
	INTO #ICCSSpans
	from #ICCSDates iccs
		join #ICCSRaw iccsRaw
			on iccs.MEME_CK = iccsRaw.MEME_CK
			and iccs.GRGR_CK = iccsRaw.GRGR_CK
			and iccs.CSPD_CAT = iccsRaw.CSPD_CAT
			and iccs.ValidFrom between iccsRaw.StartDate and iccsRaw.EndDate
			and iccs.ValidTo between iccsRaw.StartDate and iccsRaw.EndDate
			and iccsRaw.ICCS_RISK = 'Y'
	order by MEME_CK,GRGR_CK,CSPD_CAT,ValidTo,ValidFrom


	--Final ICCS query - rolls up records that are continous
	;with cte as
	(
		select 
			a.MEME_CK
			,a.GRGR_CK
			,a.CSPD_CAT
			,a.ValidFrom
			,a.ValidTo
			--,a.ICCS_RISK
			--,a.SRC
		from #ICCSSpans a
		left join #ICCSSpans b
			on a.MEME_CK = b.MEME_CK
			and a.GRGR_CK = b.GRGR_CK
			and a.CSPD_CAT = b.CSPD_CAT
			--and a.ICCS_RISK = b.ICCS_RISK
			and dateadd(dd,-1,a.ValidFrom) = b.ValidTo
		where b.MEME_CK is null
		UNION ALL
		select 
			a.MEME_CK
			,a.GRGR_CK
			,a.CSPD_CAT
			,a.ValidFrom
			,b.ValidTo
			--,a.ICCS_RISK
			--,a.SRC
		from cte a
		join #ICCSSpans b
			on a.MEME_CK = b.MEME_CK
			and a.GRGR_CK = b.GRGR_CK
			and a.CSPD_CAT = b.CSPD_CAT
			--and a.ICCS_RISK = b.ICCS_RISK
			and dateadd(dd,-1,b.ValidFrom) = a.ValidTo
	)
	select MEME_CK
		,GRGR_CK
		,CSPD_CAT
		,ValidFrom
		,max(isnull(ValidTo,'9999-12-31')) as ValidTo
		--,ICCS_RISK
		--,SRC
	INTO #ICCSFinal
	from cte risk
	--and MEME_CK = '31149000'
	group by MEME_CK
		,GRGR_CK
		,CSPD_CAT
		,ValidFrom
		--,ICCS_RISK
		--,SRC
	order by MEME_CK,GRGR_CK,CSPD_CAT,ValidFrom

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	CREATE CLUSTERED INDEX ICCSFinal_Index1 on #ICCSFinal(MEME_CK,GRGR_CK,CSPD_CAT,ValidFrom,ValidTo)

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


	/************************************************************************************************/
	--Attachment Data: 
	--K001 = Foster/Adoptive
	--K002 = ICSS/ENCC	--moved to ICCS Section (above 1/2018)
	--K004 = APD
	--K005 = SNRG
	
	--Get all Attachments to add
	Select Distinct 
		MEME.MEME_CK
		,MEME.GRGR_CK
		,MEPE.CSPD_CAT
		,ATXR.ATSY_ID
		,ATSY.ATSY_DESC
		,ATUF.ATUF_TEXT1 AS AttachmentCode
		,ATUF.ATUF_DATE1 as AttachmentEffDate
		,case ATUF_DATE2 
			when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
				then '9999-12-31'
			else ATUF_DATE2
		end as AttachmentTermDate
	INTO #Attachments
	From 
		FACETS.dbo.CMC_MEME_MEMBER AS MEME
		INNER JOIN FACETS.dbo.CMC_GRGR_GROUP GRGR
			on MEME.GRGR_CK = GRGR.GRGR_CK
		INNER Join FACETS.dbo.CER_ATXR_ATTACH_U AS ATXR 
				ON MEME.ATXR_SOURCE_ID = ATXR.ATXR_SOURCE_ID
		INNER Join FACETS.dbo.CER_ATUF_USERFLD_D AS ATUF 
				ON ATXR.ATXR_DEST_ID = ATUF.ATXR_DEST_ID AND ATXR.ATSY_ID = ATUF.ATSY_ID
		INNER Join FACETS.dbo.CER_ATSY_STYLE_D AS ATSY 
				ON ATXR.ATSY_ID = ATSY.ATSY_ID
		--join to get CSPD_CAT from MEPE since this will apply to all MEPE records
		join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
			on MEME.MEME_CK = MEPE.MEME_CK
			and MEME.GRGR_CK = MEPE.GRGR_CK
			and 
			(
				ATUF.ATUF_DATE1 between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
				OR
				case ATUF_DATE2 
					when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
						then '9999-12-31'
					else ATUF_DATE2
				end between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
				OR 
				MEPE.MEPE_EFF_DT between ATUF_DATE2 and case ATUF_DATE2 
																	when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
																		then '9999-12-31'
																	else ATUF_DATE2
																end
				OR 
				MEPE.MEPE_TERM_DT between ATUF_DATE2 and case ATUF_DATE2 
																	when '1753-01-01'	--SNRG has some termination dates not entered... extend this to eternity
																		then '9999-12-31'
																	else ATUF_DATE2
																end
			)	
	Where 
		ATXR.ATTB_ID = 'MEME'
		AND ATXR.ATSY_ID in ('K001','K004','K005')
		AND ATSY.ATSY_DESC IN ('Foster/Adoptive','APD','SNRG')
		AND GRGR.GRGR_ID like 'NK%'	--Medicaid Only
		AND ATUF.ATUF_DATE1 <> '1/1/1753'	--Invalid start date... exclude values
		   --AND MEME.GRGR_CK = '16998'	--Medicaid Only
		--AND MEME.MEME_CK = '29481000'
		--and MEPE.MEME_CK = '22021800'


	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	CREATE CLUSTERED INDEX Attachments_Index1 on #Attachments(MEME_CK,GRGR_CK,CSPD_CAT,AttachmentTermDate,AttachmentEffDate,ATSY_ID,ATSY_DESC)

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	
	/************************************************************************************************/
	Drop table if exists #CMC_MEPE_PRCS_ELIG_FOR_CCO
	select 
		MEPE.MEME_CK
		,MEPE.GRGR_CK
		,SGSG.SGSG_ID
		,MEPE.CSCS_ID
		,MEPE.CSPD_CAT
		,MEPE.CSPI_ID
		,MEPE.PDPD_ID
		,MEPE.MEPE_EFF_DT
		,MEPE.MEPE_TERM_DT
	INTO #CMC_MEPE_PRCS_ELIG_FOR_CCO
	from FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
		join FACETS.dbo.CMC_SGSG_SUB_GROUP SGSG
			on MEPE.SGSG_CK = SGSG.SGSG_CK
	where
		MEPE.MEPE_ELIG_IND = 'Y'
		and
		MEPE.CSPD_CAT in 
		(
			'M'
			,'D'
			,'K'
			,'V'
		)
	
	Drop Table If Exists #MEPE_Flattened
	--Create flattened version of plan and products by member so that we can determine what CCO Type they have
	;with ValidDates as
	(
		--Use a CTE to pull in all applicable effective and term dates
		/*************************************************************/
		--MEPE
		select
			MEME_CK
			,GRGR_CK
			--
			,MEPE_EFF_DT as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from #CMC_MEPE_PRCS_ELIG_FOR_CCO AS MEPE
		--where MEME_CK = '22021800'
		--where MEME_CK in ('1508052','29481000')
		UNION
		select
			MEME_CK
			,GRGR_CK
			--
			,MEPE_TERM_DT as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from #CMC_MEPE_PRCS_ELIG_FOR_CCO AS MEPE
		--where MEME_CK = '22021800'
		--where MEME_CK in ('1508052','29481000')

	)

	--Determine eff and term dates to insert (we don't want to overlap dates)
	,ValidDatesWBreaks as
	(
		--existing eff and term dates
		select 
			MEME_CK
			,GRGR_CK
			--
			,SpanDate
			,DateComp
		from ValidDates
	
		UNION
		--add new term dates (to avoid overlapping records) and to ensure eff to term flow works
		select 
			MEME_CK
			,GRGR_CK
			--
			--,dateadd(dd,-1,[Date])
			,case 
				when 
						lag(SpanDate,1) over (partition by MEME_CK,GRGR_CK order by SpanDate,DateComp) 
							= case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
						--next check to make sure the prior date is a term, if so don't add record
						and lag(DateComp,1) over (partition by MEME_CK,GRGR_CK order by SpanDate,DateComp) = '3-Term'
						and DateComp = '1-Eff'	--current record is an effective date
					then null
				when 
						DateComp = '1-Eff'
						--make sure the prior date is not a term (since we are adding a new term)
						--and isnull(lag(DateComp,1) over (partition by MEME_CK,GRGR_CK order by SpanDate,DateComp),'') <> '3-Term'
					then case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
				else null
			end as SpanDate
			--,Source
			,'4-NewTerm' as DateComp
			
		from ValidDates
	
		UNION
		--add new eff dates (to avoid overlapping records) and to ensure eff to term flow works
		select 
			MEME_CK
			,GRGR_CK
			
			--,dateadd(dd,1,[Date])
			,case 
				when 
						lead(SpanDate,1) over (partition by MEME_CK,GRGR_CK order by SpanDate,DateComp) = 
							case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
						--next check to see if next date is an effective date, if so do not add a new record
						and isnull(lead(DateComp,1) over (partition by MEME_CK,GRGR_CK order by SpanDate,DateComp),'') = '1-Eff'
						and DateComp = '3-Term'	--current record is a term
					then null
				when 
						DateComp = '3-Term'
						--check to make sure prior date is not an effective date (since we are adding an effective date)
						--and lead(DateComp,1) over (partition by MEME_CK,GRGR_CK order by SpanDate,DateComp) <> '1-Eff'
					then case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
				else null
			end as SpanDate
			--,Source
			,'2-NewEff' as DateComp
			
		from ValidDates
	)
	
	--order the rows so we can pull in only the correct records (use even rows and pull the next (lead) row for the term date
	,ValidDatesOrdered as
	(
		select  
			ROW_NUMBER() OVER (Partition by MEME_CK,GRGR_CK order by SpanDate,DateComp) as ID
			,MEME_CK
			,GRGR_CK
			
			,SpanDate/*,Source*/
			,DateComp
		from ValidDatesWBreaks
		where SpanDate is not null
	)
	--Pull in the current valid from and the next (lead) date as term
	,ValidDatesFinal as
	(
		Select 
			ID
			,MEME_CK
			,GRGR_CK
			
			,SpanDate as ValidFrom
			,lead(SpanDate,1) over (partition by MEME_CK,GRGR_CK Order by SpanDate,DateComp) ValidTo	--use lead Window function to pull in the the next date
			from ValidDatesOrdered
	)

--	INSERT INTO HPXR_STAGE.stage.MEPE_EXT_EF_FULL
	select
		ValidDatesFinal.MEME_CK
		,ValidDatesFinal.GRGR_CK

		,MEPE_Medical.SGSG_ID as MedicalSGSG_ID
		,MEPE_Medical.CSPI_ID as MedicalCSPI_ID
		,MEPE_Medical.PDPD_ID as MedicalPDPD_ID
		,MEPE_Medical.CSCS_ID as MedicalCSCS_ID

		,MEPE_Rx.SGSG_ID as RxSGSG_ID
		,MEPE_Rx.CSPI_ID as RxCSPI_ID
		,MEPE_Rx.PDPD_ID as RxPDPD_ID
		,MEPE_Rx.CSCS_ID as RxCSCS_ID

		,MEPE_Dental.SGSG_ID as DentalSGSG_ID
		,MEPE_Dental.CSPI_ID as DentalCSPI_ID
		,MEPE_Dental.PDPD_ID as DentalPDPD_ID
		,MEPE_Dental.CSCS_ID as DentalCSCS_ID

		,MEPE_Vision.SGSG_ID as VisionSGSG_ID
		,MEPE_Vision.CSPI_ID as VisionCSPI_ID
		,MEPE_Vision.PDPD_ID as VisionPDPD_ID
		,MEPE_Vision.CSCS_ID as VisionCSCS_ID
		
		,ValidDatesFinal.ValidFrom as New_EFF_DT
		,ValidDatesFinal.ValidTo as New_TERM_DT
	
	INTO #MEPE_Flattened
	from ValidDatesFinal 
		--regular join since we only want to bring in ranges that are in MEPE
		left join #CMC_MEPE_PRCS_ELIG_FOR_CCO MEPE_Medical	
			on ValidDatesFinal.MEME_CK = MEPE_Medical.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPE_Medical.GRGR_CK
			--and ValidDatesFinal.CSPD_CAT = MEPE.CSPD_CAT
			and MEPE_Medical.MEPE_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPE_Medical.MEPE_EFF_DT <= ValidDatesFinal.ValidTo
			and MEPE_Medical.CSPD_CAT = 'M'
		left join #CMC_MEPE_PRCS_ELIG_FOR_CCO MEPE_Rx
			on ValidDatesFinal.MEME_CK = MEPE_Rx.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPE_Rx.GRGR_CK
			--and ValidDatesFinal.CSPD_CAT = MEPE.CSPD_CAT
			and MEPE_Rx.MEPE_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPE_Rx.MEPE_EFF_DT <= ValidDatesFinal.ValidTo
			and MEPE_Rx.CSPD_CAT = 'K'
		left join #CMC_MEPE_PRCS_ELIG_FOR_CCO MEPE_Dental
			on ValidDatesFinal.MEME_CK = MEPE_Dental.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPE_Dental.GRGR_CK
			--and ValidDatesFinal.CSPD_CAT = MEPE.CSPD_CAT
			and MEPE_Dental.MEPE_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPE_Dental.MEPE_EFF_DT <= ValidDatesFinal.ValidTo
			and MEPE_Dental.CSPD_CAT = 'D'
		left join #CMC_MEPE_PRCS_ELIG_FOR_CCO MEPE_Vision
			on ValidDatesFinal.MEME_CK = MEPE_Vision.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPE_Vision.GRGR_CK
			--and ValidDatesFinal.CSPD_CAT = MEPE.CSPD_CAT
			and MEPE_Vision.MEPE_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPE_Vision.MEPE_EFF_DT <= ValidDatesFinal.ValidTo
			and MEPE_Vision.CSPD_CAT = 'V'
	
		
	where 	
		ID % 2 = 0	--pull in even numbers only and use next record (lead) to obtain the term date
		and
		coalesce(MEPE_Medical.SGSG_ID,MEPE_Rx.SGSG_ID,MEPE_Dental.SGSG_ID,MEPE_Rx.SGSG_ID) is not null
	order by MEME_CK,GRGR_CK
	

	drop table if exists #CCO_TypeRegion
	select 
		f.MEME_CK
		,f.GRGR_CK
		,f.New_EFF_DT
		,f.New_TERM_DT
		,x.SGSG_ID
		,x.CSCS_ID
		--,x.RegionCode

		,case 
			when Dental = 'Y' and MH = 'N'
				then 'A'
			when Dental = 'N' and MH = 'N'
				then 'B'
			when Dental = 'N' and MH = 'Y'
				then 'E'
			when Dental = 'Y' and MH = 'Y'
				then 'G'
			else ''
		end as CCO_Type
		,case 
			when Dental = 'Y' and MH = 'N'
				then 'A'
			when Dental = 'N' and MH = 'N'
				then 'E'
			when Dental = 'N' and MH = 'Y'
				then 'J'
			when Dental = 'Y' and MH = 'Y'
				then 'N'
			else ''
		end as RegionCodePrefix
	INTO #CCO_TypeRegion
	from #MEPE_Flattened f
		join 
		(	select distinct /*RegionCode,*/SGSG_ID,CSCS_ID,CSPI_ID_MED,CSPI_ID_DEN,CSPI_ID_RX,PDPD_ID_MED,PDPD_ID_DEN,PDPD_ID_RX,case when isnull(PDPD_ID_DEN,'') <> '' then 'Y' else 'N' end as Dental, case when left(RegionCode,1) in ('J','N') then 'Y' else 'N' end as MH
			from EMS.dbo.MedicaidFacetsPlanXwalk x
		) x
			on isnull(f.MedicalCSPI_ID,'') = x.CSPI_ID_MED
			and isnull(f.MedicalPDPD_ID,'') = x.PDPD_ID_MED
			and isnull(f.RxCSPI_ID,'') = x.CSPI_ID_RX
			and isnull(f.RxPDPD_ID,'') = x.PDPD_ID_RX
			and isnull(f.DentalCSPI_ID,'') = x.CSPI_ID_DEN
			and isnull(f.DentalPDPD_ID,'') = x.PDPD_ID_DEN
			and coalesce(f.MedicalSGSG_ID,f.RxSGSG_ID,f.DentalSGSG_ID,f.VisionSGSG_ID)   = x.SGSG_ID
			and coalesce(f.MedicalCSCS_ID,f.RxCSCS_ID,f.DentalCSCS_ID,f.VisionCSCS_ID) = x.CSCS_ID
		
	/************************************************************************************************/


	/************************************************************************************************/
	--This is the query that will merge all date spans and pull in the appropriate information
	;with ValidDates as
	(
		--Use a CTE to pull in all applicable effective and term dates
		/*************************************************************/
		--MEPE
		select
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,MEPE_EFF_DT as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from FACETS.dbo.CMC_MEPE_PRCS_ELIG AS MEPE
		--where MEME_CK = '22021800'
		--where MEME_CK in ('1508052','29481000')
		UNION
		select
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,MEPE_TERM_DT as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from FACETS.dbo.CMC_MEPE_PRCS_ELIG AS MEPE
		--where MEME_CK = '22021800'
		--where MEME_CK in ('1508052','29481000')

		/*************************************************************/
		
		--FACETS.[dbo].[CMC_MECD_MEDICAID]
		UNION
		select distinct
			MECD.MEME_CK
			,MECD.GRGR_CK
			,MEPE.CSPD_CAT
			,MECD.MECD_EFF_DT
			,convert(varchar(255),'1-Eff') as DateComp
			--,MECD.MECD_TERM_DT
		from FACETS.[dbo].[CMC_MECD_MEDICAID] MECD
			JOIN FACETS.dbo.CMC_GRGR_GROUP GRGR
				on MECD.GRGR_CK = GRGR.GRGR_CK
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
				on MECD.MEME_CK = MEPE.MEME_CK
				and MECD.GRGR_CK = MEPE.GRGR_CK
				and
				(
					MECD.MECD_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR
					MECD.MECD_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR
					MEPE.MEPE_EFF_DT between MECD.MECD_EFF_DT and MECD.MECD_TERM_DT
					OR
					MEPE.MEPE_TERM_DT between MECD.MECD_EFF_DT and MECD.MECD_TERM_DT
				)
		where
			GRGR.GRGR_ID like 'NK%'	--Medicaid Only
			--and MECD.MEME_CK = '22021800'
		UNION
		select distinct
			MECD.MEME_CK
			,MECD.GRGR_CK
			,MEPE.CSPD_CAT
			,MECD.MECD_TERM_DT
			,convert(varchar(255),'3-Term') as DateComp
		from FACETS.[dbo].[CMC_MECD_MEDICAID] MECD
			JOIN FACETS.dbo.CMC_GRGR_GROUP GRGR
				on MECD.GRGR_CK = GRGR.GRGR_CK
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
				on MECD.MEME_CK = MEPE.MEME_CK
				and MECD.GRGR_CK = MEPE.GRGR_CK
				and
				(
					MECD.MECD_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR
					MECD.MECD_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR
					MEPE.MEPE_EFF_DT between MECD.MECD_EFF_DT and MECD.MECD_TERM_DT
					OR
					MEPE.MEPE_TERM_DT between MECD.MECD_EFF_DT and MECD.MECD_TERM_DT
				)
		where
			GRGR.GRGR_ID like 'NK%'	--Medicaid Only
			--and MECD.MEME_CK = '22021800'
		/*************************************************************/
		--FACETS.[dbo].[CMC_MELC_LSTY_CD]
		UNION
		select distinct
			MELC.MEME_CK
			,MEPE.GRGR_CK
			,MEPE.CSPD_CAT
			,MELC.MELC_EFF_DT
			,convert(varchar(255),'1-Eff') as DateComp
		from FACETS.[dbo].[CMC_MELC_LSTY_CD] MELC
		
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
				on MELC.MEME_CK = MEPE.MEME_CK
				--and MELC.GRGR_CK = MEPE.GRGR_CK
				and
				(
					MELC.MELC_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR
					MELC.MELC_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR
					MEPE.MEPE_EFF_DT between MELC.MELC_EFF_DT and MELC.MELC_TERM_DT
					OR
					MEPE.MEPE_TERM_DT between MELC.MELC_EFF_DT and MELC.MELC_TERM_DT
				)
			JOIN FACETS.dbo.CMC_GRGR_GROUP GRGR
				on MEPE.GRGR_CK = GRGR.GRGR_CK
		where
			GRGR.GRGR_ID like 'NK%'	--Medicaid Only
			--and MELC.MEME_CK = '22021800'

		UNION
		select distinct
			MELC.MEME_CK
			,MEPE.GRGR_CK
			,MEPE.CSPD_CAT
			,MELC.MELC_TERM_DT
			,convert(varchar(255),'3-Term') as DateComp
		from FACETS.[dbo].[CMC_MELC_LSTY_CD] MELC
	
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
				on MELC.MEME_CK = MEPE.MEME_CK
				--and MELC.GRGR_CK = MEPE.GRGR_CK
				and
				(
					MELC.MELC_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR
					MELC.MELC_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
					OR
					MEPE.MEPE_EFF_DT between MELC.MELC_EFF_DT and MELC.MELC_TERM_DT
					OR
					MEPE.MEPE_TERM_DT between MELC.MELC_EFF_DT and MELC.MELC_TERM_DT
				)
			JOIN FACETS.dbo.CMC_GRGR_GROUP GRGR
				on MEPE.GRGR_CK = GRGR.GRGR_CK
		where
			GRGR.GRGR_ID like 'NK%'	--Medicaid Only
			--and MELC.MEME_CK = '22021800'
		/*************************************************************/
		--Attachments
		UNION
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,AttachmentEffDate as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from #Attachments Attachments
		--where
		--	MEME_CK = '29481000'
		UNION
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,AttachmentTermDate as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from #Attachments
		--where
		--	MEME_CK = '29481000'
		/*************************************************************/
		--ICCS
		UNION
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,ValidFrom as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from #ICCSFinal iccs
		--where
		--	MEME_CK = '29481000'
		UNION
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,ValidTo as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from #ICCSFinal iccs
		--where
		--	MEME_CK = '29481000'
		/*************************************************************/
	)

	--Determine eff and term dates to insert (we don't want to overlap dates)
	,ValidDatesWBreaks as
	(
		--existing eff and term dates
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,SpanDate
			,DateComp
		from ValidDates
	
		UNION
		--add new term dates (to avoid overlapping records) and to ensure eff to term flow works
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			--,dateadd(dd,-1,[Date])
			,case 
				when 
						lag(SpanDate,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) 
							= case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
						--next check to make sure the prior date is a term, if so don't add record
						and lag(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) = '3-Term'
						and DateComp = '1-Eff'	--current record is an effective date
					then null
				when 
						DateComp = '1-Eff'
						--make sure the prior date is not a term (since we are adding a new term)
						--and isnull(lag(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp),'') <> '3-Term'
					then case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
				else null
			end as SpanDate
			--,Source
			,'4-NewTerm' as DateComp
			
		from ValidDates
	
		UNION
		--add new eff dates (to avoid overlapping records) and to ensure eff to term flow works
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			--,dateadd(dd,1,[Date])
			,case 
				when 
						lead(SpanDate,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) = 
							case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
						--next check to see if next date is an effective date, if so do not add a new record
						and isnull(lead(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp),'') = '1-Eff'
						and DateComp = '3-Term'	--current record is a term
					then null
				when 
						DateComp = '3-Term'
						--check to make sure prior date is not an effective date (since we are adding an effective date)
						--and lead(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) <> '1-Eff'
					then case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
				else null
			end as SpanDate
			--,Source
			,'2-NewEff' as DateComp
			
		from ValidDates
	)
	
	--order the rows so we can pull in only the correct records (use even rows and pull the next (lead) row for the term date
	,ValidDatesOrdered as
	(
		select  
			ROW_NUMBER() OVER (Partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) as ID
			,MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,SpanDate/*,Source*/
			,DateComp
		from ValidDatesWBreaks
		where SpanDate is not null
	)
	--Pull in the current valid from and the next (lead) date as term
	,ValidDatesFinal as
	(
		Select 
			ID
			,MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,SpanDate as ValidFrom
			,lead(SpanDate,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT Order by SpanDate,DateComp) ValidTo	--use lead Window function to pull in the the next date
			from ValidDatesOrdered
	)

	INSERT INTO HPXR_STAGE.stage.MEPE_EXT_EF_FULL
	select
		ValidDatesFinal.MEME_CK
		,MEME.SBSB_CK
		,ValidDatesFinal.CSPD_CAT
		,ValidDatesFinal.GRGR_CK
		,MEPE.SGSG_CK
		,MEPE.CSPI_ID
		,MEPE.PDPD_ID
		,MEPE.CSCS_ID
		,MEPE.MEPE_ELIG_IND
		,MEPE.[MEPE_CREATE_DTM]
		,MEPE.[EXCD_ID]
		,MEPE.[MEPE_MCTR_RSN]
		,MEPE.[MEPE_SYS_INEL_CD]
		,MEPE.[MEPE_FI]
		,MEPE.[MEPE_ELIG_OVR_IND]
		,MEPE.[MEPE_HAS_MEDX_IND]
		,MEPE.[MEPE_HAS_WARN_CD]
		,MEPE.[MEPE_PRCS_STS]
		,MEPE.[MEPE_SOURCE]
		,MEPE.[MEPE_PLAN_ENTRY_DT]
	
		,ValidDatesFinal.ValidFrom as New_EFF_DT
		,ValidDatesFinal.ValidTo as New_TERM_DT
	
		,MEPE.MEPE_EFF_DT
		,MEPE.MEPE_TERM_DT
	
		--,isnull(MELC.MELC_EFF_DT,'1/1/1900') as MELC_EFF_DT
		--,isnull(MELC.MELC_TERM_DT,'1/1/1900') as MELC_TERM_DT
		,rtrim(isnull(MELC.CRFT_MCTR_LSTY,'')) as CRFT_MCTR_LSTY

		--,isnull(MECD.MECD_EFF_DT,'1/1/1900') as MECD_EFF_DT
		--,isnull(MECD.MECD_TERM_DT,'1/1/1900') as MECD_TERM_DT
		,rtrim(isnull(MECD.MECD_MCTR_AIDC,'')) as MECD_MCTR_AIDC
		--,case 
		--	when GRGR.GRGR_ID like 'NK%' AND rtrim(isnull(MECD.MECD_PAY_MCTR_MDCT,'')) <> ''
		--		then
		--			case --prefix to County Code to get PHP Code (aka RegionCode)
		--				when CCO_TYPE.PDPD_ID_DEN is null
		--					then 'E'
		--				else 'A'
		--			end
		--			+
		--			rtrim(isnull(MECD.MECD_PAY_MCTR_MDCT,''))
						 
		--	else ''
		--end  as RegionCode
		,isnull(
			case
				--Only pull in Medicaid members and ones that have a PHP Postix (all should have) 
				when GRGR.GRGR_ID like 'NK%' AND rtrim(isnull(MECD.MECD_PAY_MCTR_MDCT,'')) <> ''
					then
						case --prefix to County Code to get PHP Code (aka RegionCode)
							--First use the Temp Table created off of the EMS xwalk to determine
							when CCO_TypeRegion.RegionCodePrefix is not null
								then CCO_TypeRegion.RegionCodePrefix + rtrim(isnull(MECD.MECD_PAY_MCTR_MDCT,''))
							--if not in there then look at the historical xwalk created for when members converted from PHTech CIM to Facets
							when CCO_TYPE.PDPD_ID is not null and CCO_TYPE.PDPD_ID_DEN is null
								then 'E' + rtrim(isnull(MECD.MECD_PAY_MCTR_MDCT,''))
							when CCO_TYPE.PDPD_ID is not null and CCO_TYPE.PDPD_ID_DEN is not null
								then 'A' + rtrim(isnull(MECD.MECD_PAY_MCTR_MDCT,''))
							else rtrim(isnull(MECD.MECD_PAY_MCTR_MDCT,''))
						end 
				else null
			end
			
			,'') as RegionCode
	
		--,isnull(SNRG.AttachmentEffDate,'1/1/1900') as SNRG_EFF_DT
		--,isnull(SNRG.AttachmentTermDate,'1/1/1900') as SNRG_TERM_DT
		,replace(rtrim(isnull(SNRG.AttachmentCode,'')),'SNRG ','') as SNRG_CODE
	
		--,isnull(FOSTER.AttachmentEffDate,'1/1/1900') as FOSTER_EFF_DT
		--,isnull(FOSTER.AttachmentTermDate,'1/1/1900') as FOSTER_TERM_DT
		,case
			when GRGR.GRGR_ID not like 'NK%' --if not medicaid then leave blank
				then ''
			when FOSTER.ATSY_ID is null 
				then 'N'
			else 'Y'
		end as FOSTER_FLAG

		--,isnull(ICSS.AttachmentEffDate,'1/1/1900') as ICSS_EFF_DT
		--,isnull(ICSS.AttachmentTermDate,'1/1/1900') as ICSS_TERM_DT
		,case
			when GRGR.GRGR_ID not like 'NK%' --if not medicaid then leave blank
				then ''
			when ICCS.MEME_CK is null	--only ICCS = Y records are in the temp table
				then 'N'
			else 'Y'
		end as ICSS_FLAG

		--,isnull(APD.AttachmentEffDate,'1/1/1900') as APD_EFF_DT
		--,isnull(APD.AttachmentTermDate,'1/1/1900') as APD_TERM_DT
		,case
			when GRGR.GRGR_ID not like 'NK%' --if not medicaid then leave blank
				then ''
			when APD.ATSY_ID is null 
				then 'N'
			else 'Y'
		end as APD_FLAG

	from ValidDatesFinal 
		--regular join since we only want to bring in ranges that are in MEPE
		join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE	
			on ValidDatesFinal.MEME_CK = MEPE.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPE.GRGR_CK
			and ValidDatesFinal.CSPD_CAT = MEPE.CSPD_CAT
			and MEPE.MEPE_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPE.MEPE_EFF_DT <= ValidDatesFinal.ValidTo
	
		--Inner Join dbo.MEMBER_DIM AS MD 
		--	ON MEPE.MEME_CK = MD.MEM_SRCKEY
		INNER JOIN FACETS.dbo.CMC_MEME_MEMBER MEME
			on MEPE.MEME_CK = MEME.MEME_CK
		--get GRGR_ID
		INNER JOIN FACETS.dbo.CMC_GRGR_GROUP GRGR
			on MEPE.GRGR_CK = GRGR.GRGR_CK
		--get SGSG_ID (left join as not all members will have an SGSG assigned yet)
		LEFT JOIN FACETS.[dbo].[CMC_SGSG_SUB_GROUP] SGSG
			on MEPE.SGSG_CK = SGSG.SGSG_CK	--subgroup
			and GRGR.GRGR_CK = SGSG.GRGR_CK	--group
		--get Region Code (PHP Code)
		--LEFT JOIN #REGION_CODE RC
		--	on GRGR.GRGR_ID = RC.GRGR_ID
		--	and SGSG.SGSG_ID = RC.SGSG_ID
		--	and MEPE.CSPI_ID = RC.CSPI_ID
		--	and MEPE.CSCS_ID = RC.CSCS_ID
		--get CCO Type For PHP Code
		
		LEFT JOIN #CCO_TYPE CCO_TYPE
			on MEPE.PDPD_ID = CCO_TYPE.PDPD_ID

		LEFT JOIN #CCO_TypeRegion CCO_TypeRegion
			on MEPE.MEME_CK = CCO_TypeRegion.MEME_CK
			and MEPE.GRGR_CK = CCO_TypeRegion.GRGR_CK
			and CCO_TypeRegion.New_TERM_DT >= ValidDatesFinal.ValidFrom
			and CCO_TypeRegion.New_EFF_DT <= ValidDatesFinal.ValidTo

		--MECD data
		left join FACETS.[dbo].[CMC_MECD_MEDICAID] MECD
			on ValidDatesFinal.MEME_CK = MECD.MEME_CK
			and ValidDatesFinal.GRGR_CK = MECD.GRGR_CK
			--and ValidDatesFinal.CSPD_CAT = MECD.CSPD_CAT
			and MECD.MECD_TERM_DT >= ValidDatesFinal.ValidFrom
			and MECD.MECD_EFF_DT <= ValidDatesFinal.ValidTo
	
		--MELC data (GRGR_CK not in table, need to got to MEME to get)
		left join FACETS.[dbo].[CMC_MELC_LSTY_CD] MELC
			on ValidDatesFinal.MEME_CK = MELC.MEME_CK
			and GRGR.GRGR_ID like 'NK%'
			--and ValidDatesFinal.CSPD_CAT = MECD.CSPD_CAT
			and MELC.MELC_TERM_DT >= ValidDatesFinal.ValidFrom
			and MELC.MELC_EFF_DT <= ValidDatesFinal.ValidTo
	
		--Get Foster data (from attachments)
		left join #Attachments FOSTER
			on ValidDatesFinal.MEME_CK = FOSTER.MEME_CK
			and ValidDatesFinal.GRGR_CK = FOSTER.GRGR_CK
			and ValidDatesFinal.CSPD_CAT = FOSTER.CSPD_CAT
			and FOSTER.AttachmentTermDate >= ValidDatesFinal.ValidFrom
			and FOSTER.AttachmentEffDate <= ValidDatesFinal.ValidTo
			and FOSTER.ATSY_ID = 'K001'	--Foster/Adoptive
			and FOSTER.ATSY_DESC = 'Foster/Adoptive'
		
		--Get ICCS data (from attachments)
		left join #ICCSFinal ICCS
			on ValidDatesFinal.MEME_CK = ICCS.MEME_CK
			and ValidDatesFinal.GRGR_CK = ICCS.GRGR_CK
			and ValidDatesFinal.CSPD_CAT = ICCS.CSPD_CAT
			and ICCS.ValidTo >= ValidDatesFinal.ValidFrom
			and ICCS.ValidFrom <= ValidDatesFinal.ValidTo

		--Get APD data (from attachments)
		left join #Attachments APD
			on ValidDatesFinal.MEME_CK = APD.MEME_CK
			and ValidDatesFinal.GRGR_CK = APD.GRGR_CK
			and ValidDatesFinal.CSPD_CAT = APD.CSPD_CAT
			and APD.AttachmentTermDate >= ValidDatesFinal.ValidFrom
			and APD.AttachmentEffDate <= ValidDatesFinal.ValidTo
			and APD.ATSY_ID = 'K004'	--APD
			and APD.ATSY_DESC = 'APD'

		--Get SNRG data (from attachments)
		left join #Attachments SNRG
			on ValidDatesFinal.MEME_CK = SNRG.MEME_CK
			and ValidDatesFinal.GRGR_CK = SNRG.GRGR_CK
			and ValidDatesFinal.CSPD_CAT = SNRG.CSPD_CAT
			and SNRG.AttachmentTermDate >= ValidDatesFinal.ValidFrom
			and SNRG.AttachmentEffDate <= ValidDatesFinal.ValidTo
			and SNRG.ATSY_ID = 'K005'	--SNRG
			and SNRG.ATSY_DESC = 'SNRG'
	where 	
		ID % 2 = 0	--pull in even numbers only and use next record (lead) to obtain the term date
	order by MEME_CK,GRGR_CK,CSPD_CAT

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	
	/************************************************************************************************/
	--compare to find orphaned records
	UPDATE CDC
	set ACTION = 'ORPHAN'
		,ACTION_DT = @updateDateEF
	from HPXR_STAGE.stage.CDC_MEPE_EXT_EF CDC
		left join HPXR_STAGE.stage.MEPE_EXT_EF_FULL NON_ORPHAN
			on CDC.MEME_CK = NON_ORPHAN.MEME_CK
			and CDC.[SBSB_CK] = NON_ORPHAN.[SBSB_CK]
			and CDC.[CSPD_CAT] = NON_ORPHAN.[CSPD_CAT]
			and CDC.[GRGR_CK] = NON_ORPHAN.[GRGR_CK]
			and CDC.[SGSG_CK] = NON_ORPHAN.[SGSG_CK]
			and CDC.[CSPI_ID] = NON_ORPHAN.[CSPI_ID]
			and CDC.[PDPD_ID] = NON_ORPHAN.[PDPD_ID]
			and CDC.[CSCS_ID] = NON_ORPHAN.[CSCS_ID]
			
			and CDC.[MEPE_ELIG_IND] = NON_ORPHAN.[MEPE_ELIG_IND]
			and CDC.[MEPE_CREATE_DTM] = NON_ORPHAN.[MEPE_CREATE_DTM]
			and CDC.[EXCD_ID] = NON_ORPHAN.[EXCD_ID]
			and CDC.[MEPE_MCTR_RSN] = NON_ORPHAN.[MEPE_MCTR_RSN]
			and CDC.[MEPE_SYS_INEL_CD] = NON_ORPHAN.[MEPE_SYS_INEL_CD]
			and CDC.[MEPE_FI] = NON_ORPHAN.[MEPE_FI]
			and CDC.[MEPE_ELIG_OVR_IND] = NON_ORPHAN.[MEPE_ELIG_OVR_IND]
			and CDC.[MEPE_HAS_MEDX_IND] = NON_ORPHAN.[MEPE_HAS_MEDX_IND]
			and CDC.[MEPE_HAS_WARN_CD] = NON_ORPHAN.[MEPE_HAS_WARN_CD]
			and CDC.[MEPE_PRCS_STS] = NON_ORPHAN.[MEPE_PRCS_STS]
			and CDC.[MEPE_SOURCE] = NON_ORPHAN.[MEPE_SOURCE]
			and CDC.[MEPE_PLAN_ENTRY_DT] = NON_ORPHAN.[MEPE_PLAN_ENTRY_DT]

			and CDC.RegionCode = NON_ORPHAN.RegionCode
			
			and CDC.[New_EFF_DT] = NON_ORPHAN.[New_EFF_DT]
			and CDC.[New_TERM_DT] = NON_ORPHAN.[New_TERM_DT]
			
			and CDC.[MEPE_EFF_DT] = NON_ORPHAN.[MEPE_EFF_DT]
			and CDC.[MEPE_TERM_DT] = NON_ORPHAN.[MEPE_TERM_DT]
			
			and CDC.CRFT_MCTR_LSTY = NON_ORPHAN.CRFT_MCTR_LSTY

			and CDC.MECD_MCTR_AIDC = NON_ORPHAN.MECD_MCTR_AIDC

			and CDC.SNRG_CODE = NON_ORPHAN.SNRG_CODE

			and CDC.FOSTER_FLAG = NON_ORPHAN.FOSTER_FLAG

			and CDC.ICSS_FLAG = NON_ORPHAN.ICSS_FLAG

			and CDC.APD_FLAG = NON_ORPHAN.APD_FLAG
			
	where
		NON_ORPHAN.MEME_CK is null	--record does not exist in new load
		and
		CDC.[ACTION] <> 'ORPHAN'	--don't compare previously orphaned records
	
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	/************************************************************************************************/
	--insert new records
	INSERT INTO HPXR_STAGE.stage.CDC_MEPE_EXT_EF
	select 
		NEW.[MEME_CK]
		,NEW.[SBSB_CK]
		,NEW.[CSPD_CAT]
		,NEW.[GRGR_CK]
		,NEW.[SGSG_CK]
		,NEW.[CSPI_ID]
		,NEW.[PDPD_ID]
		,NEW.[CSCS_ID]
		,NEW.[MEPE_ELIG_IND]
		,NEW.[MEPE_CREATE_DTM]
		,NEW.[EXCD_ID]
		,NEW.[MEPE_MCTR_RSN]
		,NEW.[MEPE_SYS_INEL_CD]
		,NEW.[MEPE_FI]
		,NEW.[MEPE_ELIG_OVR_IND]
		,NEW.[MEPE_HAS_MEDX_IND]
		,NEW.[MEPE_HAS_WARN_CD]
		,NEW.[MEPE_PRCS_STS]
		,NEW.[MEPE_SOURCE]
		,NEW.[MEPE_PLAN_ENTRY_DT]
		,NEW.RegionCode
		,NEW.[New_EFF_DT]
		,NEW.[New_TERM_DT]
		,NEW.[MEPE_EFF_DT]
		,NEW.[MEPE_TERM_DT]
		,NEW.[CRFT_MCTR_LSTY]
		,NEW.[MECD_MCTR_AIDC]
		,NEW.SNRG_CODE
		,NEW.FOSTER_FLAG
		,NEW.ICSS_FLAG
		,NEW.APD_FLAG
		,'NEW' as [ACTION]
		,@updateDateEF as [ACTION_DT]
	from HPXR_STAGE.stage.MEPE_EXT_EF_FULL NEW
		left join HPXR_STAGE.stage.CDC_MEPE_EXT_EF CDC
			on CDC.MEME_CK = NEW.MEME_CK
			and CDC.[SBSB_CK] = NEW.[SBSB_CK]
			and CDC.[CSPD_CAT] = NEW.[CSPD_CAT]
			and CDC.[GRGR_CK] = NEW.[GRGR_CK]
			and CDC.[SGSG_CK] = NEW.[SGSG_CK]
			and CDC.[CSPI_ID] = NEW.[CSPI_ID]
			and CDC.[PDPD_ID] = NEW.[PDPD_ID]
			and CDC.[CSCS_ID] = NEW.[CSCS_ID]
			
			and CDC.[MEPE_ELIG_IND] = NEW.[MEPE_ELIG_IND]
			and CDC.[MEPE_CREATE_DTM] = NEW.[MEPE_CREATE_DTM]
			and CDC.[EXCD_ID] = NEW.[EXCD_ID]
			and CDC.[MEPE_MCTR_RSN] = NEW.[MEPE_MCTR_RSN]
			and CDC.[MEPE_SYS_INEL_CD] = NEW.[MEPE_SYS_INEL_CD]
			and CDC.[MEPE_FI] = NEW.[MEPE_FI]
			and CDC.[MEPE_ELIG_OVR_IND] = NEW.[MEPE_ELIG_OVR_IND]
			and CDC.[MEPE_HAS_MEDX_IND] = NEW.[MEPE_HAS_MEDX_IND]
			and CDC.[MEPE_HAS_WARN_CD] = NEW.[MEPE_HAS_WARN_CD]
			and CDC.[MEPE_PRCS_STS] = NEW.[MEPE_PRCS_STS]
			and CDC.[MEPE_SOURCE] = NEW.[MEPE_SOURCE]
			and CDC.[MEPE_PLAN_ENTRY_DT] = NEW.[MEPE_PLAN_ENTRY_DT]
			
			and CDC.RegionCode = NEW.RegionCode
			
			and CDC.[New_EFF_DT] = NEW.[New_EFF_DT]
			and CDC.[New_TERM_DT] = NEW.[New_TERM_DT]
			
			and CDC.[MEPE_EFF_DT] = NEW.[MEPE_EFF_DT]
			and CDC.[MEPE_TERM_DT] = NEW.[MEPE_TERM_DT]
			
			and CDC.CRFT_MCTR_LSTY = NEW.CRFT_MCTR_LSTY
			
			AND CDC.MECD_MCTR_AIDC = NEW.MECD_MCTR_AIDC
						
			and CDC.SNRG_CODE = NEW.SNRG_CODE

			and CDC.FOSTER_FLAG = NEW.FOSTER_FLAG

			and CDC.ICSS_FLAG = NEW.ICSS_FLAG

			and CDC.APD_FLAG = NEW.APD_FLAG
			and CDC.[ACTION] <> 'ORPHAN'	--exclude previously orphaned records

	where
		CDC.MEME_CK is null	--record does not exist in CDC table

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	
	/***************************************************************************************************************************/
--END : Populate MEPE_EXT_EF_FULL & CDC_MEPE_EXT_EF
/***************************************************************************************************************************/


/***************************************************************************************************************************/
-- Populate MEPE_EXT_FULL & CDC_MEPE_EXT - this is used by MEMBER_MONTH_FACT and other ETL processes to identify when a member has 
--		   								   certain attributes
/***************************************************************************************************************************/

/************************************************************************************************/

	/************************************************************************************************/
	--Medicare Service Area, State and County SSA Codes
	select distinct
			MECR.MEME_CK
			,MECR.GRGR_CK
			,MEPE.CSPD_CAT
			,MECR.MEMD_HCFA_EFF_DT
			,MECR.MEMD_HCFA_TERM_DT
			,MECR.MEMD_MCTR_MCST
			,MECR.MEMD_MCTR_MCCT
			,sa.[Effective Date] as SA_EffDate
			,sa.[Expiration Date] as SA_TermDate
			,sa.[Service Area_Name]
		INTO #MedicareServiceArea


		from FACETS.dbo.CMC_MEMD_MECR_DETL MECR
			JOIN HPXR_STAGE.stage.MedicareServiceAreaMapping sa
				on rtrim(MECR.MEMD_MCTR_MCST) = sa.[State Code]
				and rtrim(MECR.MEMD_MCTR_MCCT) = sa.[County Code]
				and
				(
					sa.[Effective Date] between MECR.MEMD_HCFA_EFF_DT and MECR.MEMD_HCFA_TERM_DT
					OR
					sa.[Expiration Date] between MECR.MEMD_HCFA_EFF_DT and MECR.MEMD_HCFA_TERM_DT
					OR
					MECR.MEMD_HCFA_EFF_DT between sa.[Effective Date] and sa.[Expiration Date]
					OR
					MECR.MEMD_HCFA_TERM_DT between sa.[Effective Date] and sa.[Expiration Date]
				)
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
					on MECR.MEME_CK = MEPE.MEME_CK
					and MECR.GRGR_CK = MEPE.GRGR_CK
					and
					(
						MECR.MEMD_HCFA_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MECR.MEMD_HCFA_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPE.MEPE_EFF_DT between MECR.MEMD_HCFA_EFF_DT and MECR.MEMD_HCFA_TERM_DT
						OR
						MEPE.MEPE_TERM_DT between MECR.MEMD_HCFA_EFF_DT and MECR.MEMD_HCFA_TERM_DT
					)
		where MEMD_EVENT_CD = 'SCCC'
		--and MECR.MEME_CK = '22021800'
	
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	CREATE CLUSTERED INDEX MedicareServiceArea_Index1 on #MedicareServiceArea(MEME_CK,GRGR_CK,CSPD_CAT,MEMD_HCFA_EFF_DT,MEMD_HCFA_TERM_DT,SA_EffDate,SA_TermDate)

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	
	
	/************************************************************************************************/
	--This is the query that will merge all date spans and pull in the appropriate information
	;with ValidDates as
	(
		--Use a CTE to pull in all applicable effective and term dates
		/*************************************************************/
		--MEPE
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,New_EFF_DT as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from HPXR_STAGE.stage.MEPE_EXT_EF_FULL
		--where MEME_CK = '22021800'
		--where MEME_CK in ('1508052','29481000')
		UNION
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,New_TERM_DT as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from HPXR_STAGE.stage.MEPE_EXT_EF_FULL
		--where MEME_CK = '22021800'
		--where MEME_CK in ('1508052','29481000')

		/*************************************************************/
		--Medicare County and State Code
		UNION
		select distinct
			sa.MEME_CK
			,sa.GRGR_CK
			,sa.CSPD_CAT as CSPD_CAT
			,sa.MEMD_HCFA_EFF_DT as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from #MedicareServiceArea sa

		UNION

		select distinct
			sa.MEME_CK
			,sa.GRGR_CK
			,sa.CSPD_CAT as CSPD_CAT
			,sa.MEMD_HCFA_TERM_DT as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from #MedicareServiceArea sa

		/*************************************************************/
		--Medicare Service Area
		UNION
		select distinct
			sa.MEME_CK
			,sa.GRGR_CK
			,sa.CSPD_CAT as CSPD_CAT
			,sa.SA_EffDate as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from #MedicareServiceArea sa

		UNION

		select distinct
			sa.MEME_CK
			,sa.GRGR_CK
			,sa.CSPD_CAT as CSPD_CAT
			,sa.SA_TermDate as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from #MedicareServiceArea sa

		/*************************************************************/
		--Medical, Dental and Medical Psych PCP Assignment
		UNION
		select distinct
			MEPR.MEME_CK
			,MEPR.GRGR_CK
			,MEPE.CSPD_CAT
			,MEPR.MEPR_EFF_DT
			,convert(varchar(255),'1-Eff') as DateComp
		from FACETS.dbo.CMC_MEPR_PRIM_PROV MEPR
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
					on MEPR.MEME_CK = MEPE.MEME_CK
					and MEPR.GRGR_CK = MEPE.GRGR_CK
					and
					(
						MEPR.MEPR_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPR.MEPR_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPE.MEPE_EFF_DT between MEPR.MEPR_EFF_DT and MEPR.MEPR_TERM_DT
						OR
						MEPE.MEPE_TERM_DT between MEPR.MEPR_EFF_DT and MEPR.MEPR_TERM_DT
					)
		where
			MEPR.MEPR_PCP_TYPE in ('MP','DP','MN')
			--and MEPR.MEME_CK = '22021800'
		UNION
		select distinct
			MEPRMedical.MEME_CK
			,MEPRMedical.GRGR_CK
			,MEPE.CSPD_CAT
			,MEPRMedical.MEPR_TERM_DT
			,convert(varchar(255),'3-Term') as DateComp
		from FACETS.dbo.CMC_MEPR_PRIM_PROV MEPRMedical
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
					on MEPRMedical.MEME_CK = MEPE.MEME_CK
					and MEPRMedical.GRGR_CK = MEPE.GRGR_CK
					and
					(
						MEPRMedical.MEPR_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPRMedical.MEPR_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPE.MEPE_EFF_DT between MEPRMedical.MEPR_EFF_DT and MEPRMedical.MEPR_TERM_DT
						OR
						MEPE.MEPE_TERM_DT between MEPRMedical.MEPR_EFF_DT and MEPRMedical.MEPR_TERM_DT
					)
		where
			MEPRMedical.MEPR_PCP_TYPE in ('MP','DP','MN')
			--and MEPRMedical.MEME_CK = '22021800'
		/*************************************************************/
		--Medical, Dental and Medical Psych PCP Group Assignment
		UNION
		select distinct
				MEPR.MEME_CK
				,MEPR.GRGR_CK
				,MEPE.CSPD_CAT
				,PRER.PRER_EFF_DT
				--,PRER.PRER_TERM_DT
				--,PRER.PRER_PRPR_ID
				,convert(varchar(255),'1-Eff') as DateComp
			from FACETS.dbo.CMC_MEPR_PRIM_PROV MEPR
				left join FACETS.dbo.CMC_PRER_RELATION PRER
					on MEPR.PRPR_ID = PRER.PRPR_ID
					and PRER.PRER_PRPR_ENTITY = 'G'	--Group
					join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
							on MEPR.MEME_CK = MEPE.MEME_CK
							and MEPR.GRGR_CK = MEPE.GRGR_CK
							and
							(
								MEPR.MEPR_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
								OR
								MEPR.MEPR_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
								OR
								MEPE.MEPE_EFF_DT between MEPR.MEPR_EFF_DT and MEPR.MEPR_TERM_DT
								OR
								MEPE.MEPE_TERM_DT between MEPR.MEPR_EFF_DT and MEPR.MEPR_TERM_DT
							)
							and
							(
								PRER.PRER_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
								OR
								PRER.PRER_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
								OR
								MEPE.MEPE_EFF_DT between PRER.PRER_EFF_DT and PRER.PRER_TERM_DT
								OR
								MEPE.MEPE_TERM_DT between PRER.PRER_EFF_DT and PRER.PRER_TERM_DT
							)
					join FACETS.dbo.CMC_GRGR_GROUP g
						on MEPE.GRGR_CK = g.GRGR_CK
			where
				MEPR.MEPR_PCP_TYPE in ('MP','DP','MN')
				--and MEPR.MEME_CK = '22021800'
		UNION
		select distinct
				MEPR.MEME_CK
				,MEPR.GRGR_CK
				,MEPE.CSPD_CAT
				--,PRER.PRER_EFF_DT
				,PRER.PRER_TERM_DT
				--,PRER.PRER_PRPR_ID
				,convert(varchar(255),'3-Term') as DateComp
			from FACETS.dbo.CMC_MEPR_PRIM_PROV MEPR
				left join FACETS.dbo.CMC_PRER_RELATION PRER
					on MEPR.PRPR_ID = PRER.PRPR_ID
					and PRER.PRER_PRPR_ENTITY = 'G'	--Group
					join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
							on MEPR.MEME_CK = MEPE.MEME_CK
							and MEPR.GRGR_CK = MEPE.GRGR_CK
							and
							(
								MEPR.MEPR_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
								OR
								MEPR.MEPR_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
								OR
								MEPE.MEPE_EFF_DT between MEPR.MEPR_EFF_DT and MEPR.MEPR_TERM_DT
								OR
								MEPE.MEPE_TERM_DT between MEPR.MEPR_EFF_DT and MEPR.MEPR_TERM_DT
							)
							and
							(
								PRER.PRER_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
								OR
								PRER.PRER_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
								OR
								MEPE.MEPE_EFF_DT between PRER.PRER_EFF_DT and PRER.PRER_TERM_DT
								OR
								MEPE.MEPE_TERM_DT between PRER.PRER_EFF_DT and PRER.PRER_TERM_DT
							)
					join FACETS.dbo.CMC_GRGR_GROUP g
						on MEPE.GRGR_CK = g.GRGR_CK
			where
				MEPR.MEPR_PCP_TYPE in ('MP','DP','MN')
				--and MEPR.MEME_CK = '22021800'
		/*************************************************************/
		--Attributed Medical PCP Assignment
		UNION
		select  distinct
			MEPV.MEME_CK
			,MEPV.GRGR_CK
			,MEPE.CSPD_CAT
			,MEPV.MEPV_EFF_DT
			--,MEPV.MEPV_TERM_DT
			--,MEPV.PRPR_ID
			,convert(varchar(255),'1-Eff') as DateComp
		from FACETS.dbo.CMC_MEPV_PROV MEPV
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
					on MEPV.MEME_CK = MEPE.MEME_CK
					and MEPV.GRGR_CK = MEPE.GRGR_CK
					and
					(
						MEPV.MEPV_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPV.MEPV_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPE.MEPE_EFF_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
						OR
						MEPE.MEPE_TERM_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
					)
		where
			MEPV.MEPV_MCTR_PTYP = 'PCPA'
			--and MEPV.MEME_CK = '22021800'
		UNION
		select distinct
			MEPV.MEME_CK
			,MEPV.GRGR_CK
			,MEPE.CSPD_CAT
			--,MEPV.MEPV_EFF_DT
			,MEPV.MEPV_TERM_DT
			--,MEPV.PRPR_ID
			,convert(varchar(255),'3-Term') as DateComp
		from FACETS.dbo.CMC_MEPV_PROV MEPV
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
					on MEPV.MEME_CK = MEPE.MEME_CK
					and MEPV.GRGR_CK = MEPE.GRGR_CK
					and
					(
						MEPV.MEPV_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPV.MEPV_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPE.MEPE_EFF_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
						OR
						MEPE.MEPE_TERM_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
					)
		where
			MEPV.MEPV_MCTR_PTYP = 'PCPA'
			--and MEPV.MEME_CK = '22021800'
		/*************************************************************/
		----Attributed Medical PCP Group Assignment
		UNION
		select distinct
			MEPV.MEME_CK
			,MEPV.GRGR_CK
			,MEPE.CSPD_CAT
			,PRER.PRER_EFF_DT
			--,PRER.PRER_TERM_DT
			--,PRER.PRER_PRPR_ID
			,convert(varchar(255),'1-Eff') as DateComp
		from FACETS.dbo.CMC_MEPV_PROV MEPV
			left join FACETS.dbo.CMC_PRER_RELATION PRER
				on MEPV.PRPR_ID = PRER.PRPR_ID
				and PRER.PRER_PRPR_ENTITY = 'G'	--Group
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
					on MEPV.MEME_CK = MEPE.MEME_CK
					and MEPV.GRGR_CK = MEPE.GRGR_CK
					and
					(
						MEPV.MEPV_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPV.MEPV_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPE.MEPE_EFF_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
						OR
						MEPE.MEPE_TERM_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
					)
					and
					(
						MEPV.MEPV_EFF_DT between PRER.PRER_EFF_DT and PRER.PRER_TERM_DT
						OR
						MEPV.MEPV_TERM_DT between PRER.PRER_EFF_DT and PRER.PRER_TERM_DT
						OR
						PRER.PRER_EFF_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
						OR
						PRER.PRER_TERM_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
					)
		where
			MEPV.MEPV_MCTR_PTYP = 'PCPA'
			--and MEPV.MEME_CK = '22021800'
		UNION
		select distinct
			MEPV.MEME_CK
			,MEPV.GRGR_CK
			,MEPE.CSPD_CAT
			--,PRER.PRER_EFF_DT
			,PRER.PRER_TERM_DT
			--,PRER.PRER_PRPR_ID
			,convert(varchar(255),'3-Term') as DateComp
		from FACETS.dbo.CMC_MEPV_PROV MEPV
			left join FACETS.dbo.CMC_PRER_RELATION PRER
				on MEPV.PRPR_ID = PRER.PRPR_ID
				and PRER.PRER_PRPR_ENTITY = 'G'	--Group
			join FACETS.dbo.CMC_MEPE_PRCS_ELIG MEPE
					on MEPV.MEME_CK = MEPE.MEME_CK
					and MEPV.GRGR_CK = MEPE.GRGR_CK
					and
					(
						MEPV.MEPV_EFF_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPV.MEPV_TERM_DT between MEPE.MEPE_EFF_DT and MEPE.MEPE_TERM_DT
						OR
						MEPE.MEPE_EFF_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
						OR
						MEPE.MEPE_TERM_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
					)
					and
					(
						MEPV.MEPV_EFF_DT between PRER.PRER_EFF_DT and PRER.PRER_TERM_DT
						OR
						MEPV.MEPV_TERM_DT between PRER.PRER_EFF_DT and PRER.PRER_TERM_DT
						OR
						PRER.PRER_EFF_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
						OR
						PRER.PRER_TERM_DT between MEPV.MEPV_EFF_DT and MEPV.MEPV_TERM_DT
					)
		where
			MEPV.MEPV_MCTR_PTYP = 'PCPA'
			--and MEPV.MEME_CK = '22021800'
		
		/*************************************************************/
	)

	--Determine eff and term dates to insert (we don't want to overlap dates)
	,ValidDatesWBreaks as
	(
		--existing eff and term dates
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,SpanDate
			,DateComp
		from ValidDates
	
		UNION
		--add new term dates (to avoid overlapping records) and to ensure eff to term flow works
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			--,dateadd(dd,-1,[Date])
			,case 
				when 
						lag(SpanDate,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) 
							= case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
						--next check to make sure the prior date is a term, if so don't add record
						and lag(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) = '3-Term'
						and DateComp = '1-Eff'	--current record is an effective date
					then null
				when 
						DateComp = '1-Eff'
						--make sure the prior date is not a term (since we are adding a new term)
						--and isnull(lag(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp),'') <> '3-Term'
					then case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
				else null
			end as SpanDate
			--,Source
			,'4-NewTerm' as DateComp
			
		from ValidDates
	
		UNION
		--add new eff dates (to avoid overlapping records) and to ensure eff to term flow works
		select 
			MEME_CK
			,GRGR_CK
			,CSPD_CAT
			--,dateadd(dd,1,[Date])
			,case 
				when 
						lead(SpanDate,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) = 
							case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
						--next check to see if next date is an effective date, if so do not add a new record
						and isnull(lead(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp),'') = '1-Eff'
						and DateComp = '3-Term'	--current record is a term
					then null
				when 
						DateComp = '3-Term'
						--check to make sure prior date is not an effective date (since we are adding an effective date)
						--and lead(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) <> '1-Eff'
					then case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
				else null
			end as SpanDate
			--,Source
			,'2-NewEff' as DateComp
			
		from ValidDates
	)
	
	--order the rows so we can pull in only the correct records (use even rows and pull the next (lead) row for the term date
	,ValidDatesOrdered as
	(
		select  
			ROW_NUMBER() OVER (Partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) as ID
			,MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,SpanDate/*,Source*/
			,DateComp
		from ValidDatesWBreaks
		where SpanDate is not null
	)
	--Pull in the current valid from and the next (lead) date as term
	,ValidDatesFinal as
	(
		Select 
			ID
			,MEME_CK
			,GRGR_CK
			,CSPD_CAT
			,SpanDate as ValidFrom
			,lead(SpanDate,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT Order by SpanDate,DateComp) ValidTo	--use lead Window function to pull in the the next date
			from ValidDatesOrdered
	)

	INSERT INTO HPXR_STAGE.stage.MEPE_EXT_FULL
	select
		ValidDatesFinal.MEME_CK
		,MEPE_EXT_EF_FULL.SBSB_CK
		,ValidDatesFinal.CSPD_CAT
		,ValidDatesFinal.GRGR_CK
		,MEPE_EXT_EF_FULL.SGSG_CK
		,MEPE_EXT_EF_FULL.CSPI_ID
		,MEPE_EXT_EF_FULL.PDPD_ID
		,MEPE_EXT_EF_FULL.CSCS_ID
		,MEPE_EXT_EF_FULL.MEPE_ELIG_IND
		,MEPE_EXT_EF_FULL.[MEPE_CREATE_DTM]
		,MEPE_EXT_EF_FULL.[EXCD_ID]
		,MEPE_EXT_EF_FULL.[MEPE_MCTR_RSN]
		,MEPE_EXT_EF_FULL.[MEPE_SYS_INEL_CD]
		,MEPE_EXT_EF_FULL.[MEPE_FI]
		,MEPE_EXT_EF_FULL.[MEPE_ELIG_OVR_IND]
		,MEPE_EXT_EF_FULL.[MEPE_HAS_MEDX_IND]
		,MEPE_EXT_EF_FULL.[MEPE_HAS_WARN_CD]
		,MEPE_EXT_EF_FULL.[MEPE_PRCS_STS]
		,MEPE_EXT_EF_FULL.[MEPE_SOURCE]
		,MEPE_EXT_EF_FULL.[MEPE_PLAN_ENTRY_DT]
	
		,ValidDatesFinal.ValidFrom as New_EFF_DT
		,ValidDatesFinal.ValidTo as New_TERM_DT
	
		,MEPE_EXT_EF_FULL.MEPE_EFF_DT
		,MEPE_EXT_EF_FULL.MEPE_TERM_DT
	
		,MEPE_EXT_EF_FULL.CRFT_MCTR_LSTY

		,MEPE_EXT_EF_FULL.MECD_MCTR_AIDC
		,MEPE_EXT_EF_FULL.RegionCode
	
		,MEPE_EXT_EF_FULL.SNRG_CODE
		,MEPE_EXT_EF_FULL.FOSTER_FLAG

		,MEPE_EXT_EF_FULL.ICSS_FLAG

		,MEPE_EXT_EF_FULL.APD_FLAG

		--Fields only in CDC_MEPE_EXT and not CDC_MEPE_EXT_EF, used in MEMBER_MONTH_FACT but not ELIGIBLITY_FACT
		,rtrim(isnull(MEPRMedical.PRPR_ID,'')) as PRPR_ID_MedicalPCP
		,rtrim(isnull(PRERMedical.PRER_PRPR_ID,'')) as PRPR_ID_MedicalPCPGroup

		,rtrim(isnull(MEPRDental.PRPR_ID,'')) as PRPR_ID_DentalPCP
		,rtrim(isnull(PRERDental.PRER_PRPR_ID,'')) as PRPR_ID_DentalPCPGroup

		,rtrim(isnull(MEPRMH.PRPR_ID,'')) as PRPR_ID_MedicalPsychPCP
		,rtrim(isnull(PRERMH.PRER_PRPR_ID,'')) as PRPR_ID_MedicalPsychPCPGroup

		,rtrim(isnull(MEPVAttributed.PRPR_ID,'')) as PRPR_ID_AttributedMedicalPCP
		,rtrim(isnull(PRERAttributed.PRER_PRPR_ID,'')) as PRPR_ID_AttributedMedicalPCPGroup

		,rtrim(isnull(sa.[MEMD_MCTR_MCST],'')) as [MEMD_MCTR_MCST] 
		,rtrim(isnull(sa.[MEMD_MCTR_MCCT],'')) as [MEMD_MCTR_MCCT] 
		,rtrim(isnull(sa.[Service Area_Name],'')) as [SERVICE_AREA]

	from ValidDatesFinal 
		--regular join since we only want to bring in ranges that are in stage.MEPE_EXT_EF_FULL (based off of MEPE in Facets)
		join HPXR_STAGE.stage.MEPE_EXT_EF_FULL
			on ValidDatesFinal.MEME_CK = MEPE_EXT_EF_FULL.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPE_EXT_EF_FULL.GRGR_CK
			and ValidDatesFinal.CSPD_CAT = MEPE_EXT_EF_FULL.CSPD_CAT
			and MEPE_EXT_EF_FULL.New_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPE_EXT_EF_FULL.New_EFF_DT <= ValidDatesFinal.ValidTo
	
		--Medicare Service Area, County and State
		left join #MedicareServiceArea sa
			on ValidDatesFinal.MEME_CK = sa.MEME_CK
			and ValidDatesFinal.GRGR_CK = sa.GRGR_CK
			and ValidDatesFinal.CSPD_CAT = sa.CSPD_CAT
			and sa.MEMD_HCFA_TERM_DT >= ValidDatesFinal.ValidFrom
			and sa.MEMD_HCFA_EFF_DT <= ValidDatesFinal.ValidTo
			and sa.SA_TermDate >= ValidDatesFinal.ValidFrom
			and sa.SA_EffDate <= ValidDatesFinal.ValidTo
			
		--Medical PCP Assignment
		left join FACETS.dbo.CMC_MEPR_PRIM_PROV MEPRMedical
			on ValidDatesFinal.MEME_CK = MEPRMedical.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPRMedical.GRGR_CK
			--and ValidDatesFinal.CSPD_CAT = MECR.CSPD_CAT
			and MEPRMedical.MEPR_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPRMedical.MEPR_EFF_DT <= ValidDatesFinal.ValidTo
			and MEPRMedical.MEPR_PCP_TYPE = 'MP' 
		
		--Medical PCP Group Assignment
		left join FACETS.dbo.CMC_PRER_RELATION PRERMedical
			on MEPRMedical.PRPR_ID = PRERMedical.PRPR_ID
			and PRERMedical.PRER_TERM_DT >= ValidDatesFinal.ValidFrom
			and PRERMedical.PRER_EFF_DT <= ValidDatesFinal.ValidTo
			and PRERMedical.PRER_PRPR_ENTITY = 'G' 
			--and PRERMedical.PRER_PRPR_ID

		--Dental PCP Assignment
		left join FACETS.dbo.CMC_MEPR_PRIM_PROV MEPRDental
			on ValidDatesFinal.MEME_CK = MEPRDental.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPRDental.GRGR_CK
			--and ValidDatesFinal.CSPD_CAT = MECR.CSPD_CAT
			and MEPRDental.MEPR_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPRDental.MEPR_EFF_DT <= ValidDatesFinal.ValidTo
			and MEPRDental.MEPR_PCP_TYPE = 'DP' 
		
		--Dental PCP Group Assignment
		left join FACETS.dbo.CMC_PRER_RELATION PRERDental
			on MEPRDental.PRPR_ID = PRERDental.PRPR_ID
			and PRERDental.PRER_TERM_DT >= ValidDatesFinal.ValidFrom
			and PRERDental.PRER_EFF_DT <= ValidDatesFinal.ValidTo
			and PRERDental.PRER_PRPR_ENTITY = 'G' 

		--Medical Phych PCP Assignment
		left join FACETS.dbo.CMC_MEPR_PRIM_PROV MEPRMH
			on ValidDatesFinal.MEME_CK = MEPRMH.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPRMH.GRGR_CK
			--and ValidDatesFinal.CSPD_CAT = MECR.CSPD_CAT
			and MEPRMH.MEPR_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPRMH.MEPR_EFF_DT <= ValidDatesFinal.ValidTo
			and MEPRMH.MEPR_PCP_TYPE = 'MN' 
		
		--Medical Phych PCP Group Assignment
		left join FACETS.dbo.CMC_PRER_RELATION PRERMH
			on MEPRMH.PRPR_ID = PRERMH.PRPR_ID
			and PRERMH.PRER_TERM_DT >= ValidDatesFinal.ValidFrom
			and PRERMH.PRER_EFF_DT <= ValidDatesFinal.ValidTo
			and PRERMH.PRER_PRPR_ENTITY = 'G' 

		--Attributed Medical PCP Assignment
		left join FACETS.dbo.CMC_MEPV_PROV MEPVAttributed
			on ValidDatesFinal.MEME_CK = MEPVAttributed.MEME_CK
			and ValidDatesFinal.GRGR_CK = MEPVAttributed.GRGR_CK
			--and ValidDatesFinal.CSPD_CAT = MECR.CSPD_CAT
			and MEPVAttributed.MEPV_TERM_DT >= ValidDatesFinal.ValidFrom
			and MEPVAttributed.MEPV_EFF_DT <= ValidDatesFinal.ValidTo
			and MEPVAttributed.MEPV_MCTR_PTYP = 'PCPA' 
		
		--Attributed Medical PCP Group Assignment
		left join FACETS.dbo.CMC_PRER_RELATION PRERAttributed
			on MEPVAttributed.PRPR_ID = PRERAttributed.PRPR_ID
			and PRERAttributed.PRER_TERM_DT >= ValidDatesFinal.ValidFrom
			and PRERAttributed.PRER_EFF_DT <= ValidDatesFinal.ValidTo
			and PRERAttributed.PRER_PRPR_ENTITY = 'G' 
			--and PRERMedical.PRER_PRPR_ID
	where 	
		ID % 2 = 0	--pull in even numbers only and use next record (lead) to obtain the term date
	order by MEME_CK,GRGR_CK,CSPD_CAT

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	
	/************************************************************************************************/

	/************************************************************************************************/
	--compare to find orphaned records
	UPDATE CDC
	set ACTION = 'ORPHAN'
		,ACTION_DT = @updateDateMMF
	from HPXR_STAGE.stage.CDC_MEPE_EXT CDC
		left join HPXR_STAGE.stage.MEPE_EXT_FULL NON_ORPHAN
			on CDC.MEME_CK = NON_ORPHAN.MEME_CK
			and CDC.[SBSB_CK] = NON_ORPHAN.[SBSB_CK]
			and CDC.[CSPD_CAT] = NON_ORPHAN.[CSPD_CAT]
			and CDC.[GRGR_CK] = NON_ORPHAN.[GRGR_CK]
			and CDC.[SGSG_CK] = NON_ORPHAN.[SGSG_CK]
			and CDC.[CSPI_ID] = NON_ORPHAN.[CSPI_ID]
			and CDC.[PDPD_ID] = NON_ORPHAN.[PDPD_ID]
			and CDC.[CSCS_ID] = NON_ORPHAN.[CSCS_ID]
			
			and CDC.[MEPE_ELIG_IND] = NON_ORPHAN.[MEPE_ELIG_IND]
			and CDC.[MEPE_CREATE_DTM] = NON_ORPHAN.[MEPE_CREATE_DTM]
			and CDC.[EXCD_ID] = NON_ORPHAN.[EXCD_ID]
			and CDC.[MEPE_MCTR_RSN] = NON_ORPHAN.[MEPE_MCTR_RSN]
			and CDC.[MEPE_SYS_INEL_CD] = NON_ORPHAN.[MEPE_SYS_INEL_CD]
			and CDC.[MEPE_FI] = NON_ORPHAN.[MEPE_FI]
			and CDC.[MEPE_ELIG_OVR_IND] = NON_ORPHAN.[MEPE_ELIG_OVR_IND]
			and CDC.[MEPE_HAS_MEDX_IND] = NON_ORPHAN.[MEPE_HAS_MEDX_IND]
			and CDC.[MEPE_HAS_WARN_CD] = NON_ORPHAN.[MEPE_HAS_WARN_CD]
			and CDC.[MEPE_PRCS_STS] = NON_ORPHAN.[MEPE_PRCS_STS]
			and CDC.[MEPE_SOURCE] = NON_ORPHAN.[MEPE_SOURCE]
			and CDC.[MEPE_PLAN_ENTRY_DT] = NON_ORPHAN.[MEPE_PLAN_ENTRY_DT]

			and CDC.RegionCode = NON_ORPHAN.RegionCode
			
			and CDC.[New_EFF_DT] = NON_ORPHAN.[New_EFF_DT]
			and CDC.[New_TERM_DT] = NON_ORPHAN.[New_TERM_DT]
			
			and CDC.[MEPE_EFF_DT] = NON_ORPHAN.[MEPE_EFF_DT]
			and CDC.[MEPE_TERM_DT] = NON_ORPHAN.[MEPE_TERM_DT]
			
			and CDC.CRFT_MCTR_LSTY = NON_ORPHAN.CRFT_MCTR_LSTY
			
			and CDC.MECD_MCTR_AIDC = NON_ORPHAN.MECD_MCTR_AIDC

			and CDC.SNRG_CODE = NON_ORPHAN.SNRG_CODE

			and CDC.FOSTER_FLAG = NON_ORPHAN.FOSTER_FLAG

			and CDC.ICSS_FLAG = NON_ORPHAN.ICSS_FLAG

			and CDC.APD_FLAG = NON_ORPHAN.APD_FLAG

			--Fields only in CDC_MEPE_EXT and not CDC_MEPE_EXT_EF, used in MEMBER_MONTH_FACT but not ELIGIBLITY_FACT
			and CDC.[PRPR_ID_MedicalPCP] = NON_ORPHAN.[PRPR_ID_MedicalPCP]
			and CDC.[PRPR_ID_MedicalPCPGroup] = NON_ORPHAN.[PRPR_ID_MedicalPCPGroup]
			and CDC.[PRPR_ID_DentalPCP] = NON_ORPHAN.[PRPR_ID_DentalPCP]
			and CDC.[PRPR_ID_DentalPCPGroup] = NON_ORPHAN.[PRPR_ID_DentalPCPGroup]
			and CDC.[PRPR_ID_MedicalPsychPCP] = NON_ORPHAN.[PRPR_ID_MedicalPsychPCP]
			and CDC.[PRPR_ID_MedicalPsychPCPGroup] = NON_ORPHAN.[PRPR_ID_MedicalPsychPCPGroup]
			and CDC.[PRPR_ID_AttributedMedicalPCP] = NON_ORPHAN.[PRPR_ID_AttributedMedicalPCP]
			and CDC.[PRPR_ID_AttributedMedicalPCPGroup] = NON_ORPHAN.[PRPR_ID_AttributedMedicalPCPGroup]

			and CDC.[MEMD_MCTR_MCST] = NON_ORPHAN.[MEMD_MCTR_MCST]
			and CDC.[MEMD_MCTR_MCCT] = NON_ORPHAN.[MEMD_MCTR_MCCT]
			and CDC.SERVICE_AREA = NON_ORPHAN.SERVICE_AREA
			
	where
		NON_ORPHAN.MEME_CK is null	--record does not exist in new load
		and
		CDC.[ACTION] <> 'ORPHAN'	--don't compare previously orphaned records
	
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	
	/************************************************************************************************/
	--insert new records
	INSERT INTO HPXR_STAGE.stage.CDC_MEPE_EXT
	select 
		NEW.[MEME_CK]
		,NEW.[SBSB_CK]
		,NEW.[CSPD_CAT]
		,NEW.[GRGR_CK]
		,NEW.[SGSG_CK]
		,NEW.[CSPI_ID]
		,NEW.[PDPD_ID]
		,NEW.[CSCS_ID]
		,NEW.[MEPE_ELIG_IND]
		,NEW.[MEPE_CREATE_DTM]
		,NEW.[EXCD_ID]
		,NEW.[MEPE_MCTR_RSN]
		,NEW.[MEPE_SYS_INEL_CD]
		,NEW.[MEPE_FI]
		,NEW.[MEPE_ELIG_OVR_IND]
		,NEW.[MEPE_HAS_MEDX_IND]
		,NEW.[MEPE_HAS_WARN_CD]
		,NEW.[MEPE_PRCS_STS]
		,NEW.[MEPE_SOURCE]
		,NEW.[MEPE_PLAN_ENTRY_DT]
		,NEW.RegionCode
		,NEW.[New_EFF_DT]
		,NEW.[New_TERM_DT]
		,NEW.[MEPE_EFF_DT]
		,NEW.[MEPE_TERM_DT]
		,NEW.[CRFT_MCTR_LSTY]
		,NEW.[MECD_MCTR_AIDC]
		,NEW.SNRG_CODE
		,NEW.FOSTER_FLAG
		,NEW.ICSS_FLAG
		,NEW.APD_FLAG
		,NEW.[PRPR_ID_MedicalPCP] 
		,NEW.[PRPR_ID_MedicalPCPGroup]
		,NEW.[PRPR_ID_DentalPCP] 
		,NEW.[PRPR_ID_DentalPCPGroup]
		,NEW.[PRPR_ID_MedicalPsychPCP]
		,NEW.[PRPR_ID_MedicalPsychPCPGroup]
		,NEW.[PRPR_ID_AttributedMedicalPCP]
		,NEW.[PRPR_ID_AttributedMedicalPCPGroup] 

		,NEW.[MEMD_MCTR_MCST]
		,NEW.[MEMD_MCTR_MCCT]
		,NEW.[SERVICE_AREA]
		,'NEW' as [ACTION]
		,@updateDateMMF as [ACTION_DT]
	from HPXR_STAGE.stage.MEPE_EXT_FULL NEW
		left join HPXR_STAGE.stage.CDC_MEPE_EXT CDC
			on CDC.MEME_CK = NEW.MEME_CK
			and CDC.[SBSB_CK] = NEW.[SBSB_CK]
			and CDC.[CSPD_CAT] = NEW.[CSPD_CAT]
			and CDC.[GRGR_CK] = NEW.[GRGR_CK]
			and CDC.[SGSG_CK] = NEW.[SGSG_CK]
			and CDC.[CSPI_ID] = NEW.[CSPI_ID]
			and CDC.[PDPD_ID] = NEW.[PDPD_ID]
			and CDC.[CSCS_ID] = NEW.[CSCS_ID]
			
			and CDC.[MEPE_ELIG_IND] = NEW.[MEPE_ELIG_IND]
			and CDC.[MEPE_CREATE_DTM] = NEW.[MEPE_CREATE_DTM]
			and CDC.[EXCD_ID] = NEW.[EXCD_ID]
			and CDC.[MEPE_MCTR_RSN] = NEW.[MEPE_MCTR_RSN]
			and CDC.[MEPE_SYS_INEL_CD] = NEW.[MEPE_SYS_INEL_CD]
			and CDC.[MEPE_FI] = NEW.[MEPE_FI]
			and CDC.[MEPE_ELIG_OVR_IND] = NEW.[MEPE_ELIG_OVR_IND]
			and CDC.[MEPE_HAS_MEDX_IND] = NEW.[MEPE_HAS_MEDX_IND]
			and CDC.[MEPE_HAS_WARN_CD] = NEW.[MEPE_HAS_WARN_CD]
			and CDC.[MEPE_PRCS_STS] = NEW.[MEPE_PRCS_STS]
			and CDC.[MEPE_SOURCE] = NEW.[MEPE_SOURCE]
			and CDC.[MEPE_PLAN_ENTRY_DT] = NEW.[MEPE_PLAN_ENTRY_DT]
			
			and CDC.RegionCode = NEW.RegionCode
			
			and CDC.[New_EFF_DT] = NEW.[New_EFF_DT]
			and CDC.[New_TERM_DT] = NEW.[New_TERM_DT]
			
			and CDC.[MEPE_EFF_DT] = NEW.[MEPE_EFF_DT]
			and CDC.[MEPE_TERM_DT] = NEW.[MEPE_TERM_DT]
			
			and CDC.CRFT_MCTR_LSTY = NEW.CRFT_MCTR_LSTY
			
			AND CDC.MECD_MCTR_AIDC = NEW.MECD_MCTR_AIDC
						
			and CDC.SNRG_CODE = NEW.SNRG_CODE

			and CDC.FOSTER_FLAG = NEW.FOSTER_FLAG

			and CDC.ICSS_FLAG = NEW.ICSS_FLAG

			and CDC.APD_FLAG = NEW.APD_FLAG

			--Fields only in CDC_MEPE_EXT and not CDC_MEPE_EXT_EF, used in MEMBER_MONTH_FACT but not ELIGIBLITY_FACT
			and CDC.[PRPR_ID_MedicalPCP] = NEW.[PRPR_ID_MedicalPCP]
			and CDC.[PRPR_ID_MedicalPCPGroup] = NEW.[PRPR_ID_MedicalPCPGroup]
			and CDC.[PRPR_ID_DentalPCP] = NEW.[PRPR_ID_DentalPCP]
			and CDC.[PRPR_ID_DentalPCPGroup] = NEW.[PRPR_ID_DentalPCPGroup]
			and CDC.[PRPR_ID_MedicalPsychPCP] = NEW.[PRPR_ID_MedicalPsychPCP]
			and CDC.[PRPR_ID_MedicalPsychPCPGroup] = NEW.[PRPR_ID_MedicalPsychPCPGroup]
			and CDC.[PRPR_ID_AttributedMedicalPCP] = NEW.[PRPR_ID_AttributedMedicalPCP]
			and CDC.[PRPR_ID_AttributedMedicalPCPGroup] = NEW.[PRPR_ID_AttributedMedicalPCPGroup]

			and CDC.[MEMD_MCTR_MCST] = NEW.[MEMD_MCTR_MCST]
			and CDC.[MEMD_MCTR_MCCT] = NEW.[MEMD_MCTR_MCCT]
			and CDC.SERVICE_AREA = NEW.SERVICE_AREA
			


			and CDC.[ACTION] <> 'ORPHAN'	--exclude previously orphaned records

	where
		CDC.MEME_CK is null	--record does not exist in CDC table

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	
/***************************************************************************************************************************/
-- END : Populate MEPE_EXT_FULL & CDC_MEPE_EXT
/***************************************************************************************************************************/


--drop table #CCO_TYPE
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

drop table #Attachments
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

drop table #MedicareServiceArea
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

drop table #RiskTemp
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

drop table #ICCSRaw
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

drop table #ICCSDates
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

drop table #ICCSSpans
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

drop table #ICCSFinal
IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave


	
/************************************************************************************************/
	--return value (success or failure)
	IF @ErrorSave > 0
		BEGIN 
			RETURN 1		-- Error detected in procedure
		END
	ELSE
		BEGIN
			RETURN 0		-- No Error detected in procedure
		END
/************************************************************************************************/
