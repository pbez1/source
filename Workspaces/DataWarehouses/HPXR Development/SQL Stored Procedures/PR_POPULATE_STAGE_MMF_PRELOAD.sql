USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[PR_POPULATE_STAGE_MMF_PRELOAD]    Script Date: 3/6/2020 4:25:21 PM ******/
DROP PROCEDURE [dbo].[PR_POPULATE_STAGE_MMF_PRELOAD]
GO

/****** Object:  StoredProcedure [dbo].[PR_POPULATE_STAGE_MMF_PRELOAD]    Script Date: 3/6/2020 4:25:21 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE OR ALTER PROCEDURE [dbo].[PR_POPULATE_STAGE_MMF_PRELOAD]

AS 

-- ************************************************************************
-- Procedure Name: PR_POPULATE_STAGE_MMF_PRELOAD						
-- Creation Date: 11/4/2013							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: Populate stage and preload tables for MEPE member eligibility data by year/month
--			* Used by MEMBER_MONTH_FACT			
-- 									
-- Dependencies: <list any programming dependencies - tables, etc.>	
--									
-- Input Parameters: <list any input parameters>			
--									
-- Output Parameters: <list any output parameters>			
--									
-- Return Status: <list any return codes>				
--									
-- Usage: <a sample usage statement>
--		* EXEC dbo.PR_POPULATE_STAGE_MMF_PRELOAD			
--									
-- Local Variables/Tables: <list all local variables/tables used>	
--									
-- Called By: <what this is called by>					
--									
-- Calls: <anything this script calls>					
--									
-- Data Modifications: <any modifications to tables>			
--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
-- 11/04/2013	Jody Pilsworth	Created
-- 11/05/2013	Jody Pilsworth	Added Target Presql Delete code
-- 05/13/2015	James Hanson	Modified to include new logic based on additional data being brought into MMF
-- 05/29/2015	James Hanson	Modified tables to trun and insert intstead of drop and re-recreate (if no records mapping will error out becuase table does not exist)
-- 07/01/2015	James Hanson	Modifying logic to pull in only changes most recently identified
-- 11/09/2015	James Hanson	Adding in logic to look out 2 months (currentl logic only looks out 1 month due to looking at last day of month in DATE_DIM)
--								Adding in logic to drop and reload the 2 month on the 1st of the month. This ensures that data is not missed since we only do incremental updates
-- 11/17/2015	James Hanson	Changed the 2 month future logic to not just check on the 1st of the month but every day (adhoc ProdQA refreshes, etc will be handled by this code)
-- 01/29/2016	James Hanson	Adding in logic to exclude members (except Medicaid) where eff date = exp date. Further resarch needs to be done to flesh out specific business rules but this is a good start on closing the gap on this data
-- 02/26/2016	James Hanson	Tweaked eff = exp logic to include one day records created as a result of breaking down to month level
-- 04/11/2016	James Hanson	Updated logic to exclude non Medicaid records were the ORIGINAL eff date = term date (instead of comparing after the enrollment parsing has occured)
--								Adding in Medicare Service Area, County and State SSA Codes
-- 12/09/2016	James Hanson	Updated code to delete all records for members that have some sort of eligibility change since the past run. Once they are deleted (the deletion will occur within this sproc now) we reload all history into the staging table for that member (which will be loaded by the Informatica Mapping)
-- 12/13/2016	James Hanson	Fixed issue where only records for members with new active recrods in the past day were being deleted. Any change (new or orphan, active or not) should trigger the delete and reload
-- 10/10/2019	James Hanson	Changing load months to current + 3 due to request from Actuarial related to their processes
-- 03/24/2020   Jody Pilsworth  Added MEPE_EXT_FULL.SGSG_CK > 0 to final filter to stop dups that are occassionally coming thru and getting assigned Business Segment keys of zero 
-- ************************************************************************
-- For Testing:
-- Truncate Table HPXR.dbo.MEMBER_MONTH_FACT
-- EXEC dbo.PR_POPULATE_STAGE_MMF_PRELOAD 

	-- Declare and initialize a variable to hold @@ERROR.
	DECLARE @ErrorSave int
	SET @ErrorSave = 0

	-- Declare and initialize variable for incremental records check
	DECLARE @HPXR_MODIFY_DT datetime 
	--SELECT @HPXR_MODIFY_DT = (Select PARAMETER_VALUE From dbo.SYSTEM_PARAMETER Where PARAMETER_NAME = 'LAST_RUN_DATE')
	SELECT @HPXR_MODIFY_DT = (select max(ACTION_DT) from HPXR_STAGE.[stage].[CDC_MEPE_EXT])
	
	declare @futureMonthsToLoad int = 3	--Current + Future (e.g. current + 3 = 3)

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	declare @threeMonthsFutureLoaded bit --looking at three months now
	set @threeMonthsFutureLoaded = 
		(
			select top 1 1 as MMFPresent
			from HPXR.dbo.MEMBER_MONTH_FACT
			where YEAR_MONTH = convert(varchar(6),dateadd(mm,@futureMonthsToLoad,getdate()),112)	--looks for yearmos two months into future 2019-10-10 - changed to three months
		)

		set @threeMonthsFutureLoaded = isnull(@threeMonthsFutureLoaded,0)

	--set @threeMonthsFutureLoaded = 1	--test

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	/************************************************************************************************/
	--populate Date Table (Year Months)
	Select 
		DATE_VALUE
		,Cast(Convert(char(6),DATE_VALUE,112) AS Integer) AS YEAR_MONTH
		,Cast(Convert(char(8),DATE_VALUE,112) AS Integer) AS YEAR_MONTH_DT_KEY
	INTO #DateTemp
	From dbo.DATE_DIM 
	Where LAST_DAY_IN_MONTH = 1 
		AND DATE_VALUE <= DATEADD(dd,-1,DATEADD(MONTH,@futureMonthsToLoad+1,(RTRIM(CAST(MONTH(GETDATE()) AS VARCHAR(2)))+'/1/'+RTRIM(CAST(YEAR(GETDATE()) AS VARCHAR(4))))))	--2019/10/10 - changed from current plus 2 months to current plus 3 months
		AND DATE_VALUE >= '1/1/2007'
	
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	/************************************************************************************************/
	--trunc MEMBER_MONTH_FACT_PRELOAD table
	truncate table HPXR_STAGE.stage.MEMBER_MONTH_FACT_PRELOAD

	--trunc MEMBER_MONTH_FACT_ORPHAN table
	truncate table HPXR_STAGE.stage.MEMBER_MONTH_FACT_ORPHAN

	/************************************************************************************************/
	-- Section to set whether the process should be a full refresh or Incremental

	DECLARE @REFRESH_TYPE char(1)	-- Valid values = F (Full) and I (Incremental)
	SELECT 
		@REFRESH_TYPE = 
			CASE 
				WHEN COUNT(SUB_KEY) > 0 THEN 'I'
				ELSE 'F'
			END
	FROM
		(
			Select Top 5 *
			From HPXR.dbo.MEMBER_MONTH_FACT
		) AS MMF

	--set @REFRESH_TYPE = 'F'	--for testing

	-- Save any nonzero @@ERROR value
	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave
	/************************************************************************************************/
	--main statement to load data (full or incremental)
	/****************************************************************/
	IF @REFRESH_TYPE = 'F'	-- Full Refresh
	BEGIN

		--Full Load
		INSERT INTO HPXR_STAGE.[stage].[MEMBER_MONTH_FACT_PRELOAD]
		Select distinct	--removes duplicates due to overlapping records (where code or flag  still matches)
			CDC_MEPE_EXT.MEME_CK
			,CDC_MEPE_EXT.SBSB_CK
			,CDC_MEPE_EXT.CSPD_CAT
			,CDC_MEPE_EXT.GRGR_CK
			,CDC_MEPE_EXT.SGSG_CK
			,CDC_MEPE_EXT.CSPI_ID
			,CDC_MEPE_EXT.PDPD_ID
			,CDC_MEPE_EXT.CSCS_ID
			,d.YEAR_MONTH
			,d.YEAR_MONTH_DT_KEY
			,CDC_MEPE_EXT.[MEPE_EFF_DT] as [MEPE_EFF_DT]
			,1 as MEMBER_COUNT
			,case
				when convert(varchar(6),CDC_MEPE_EXT.New_EFF_DT,112) <> d.YEAR_MONTH
					then DATEADD(month, DATEDIFF(month, 0, d.DATE_VALUE), 0) --Use first of DD month since they had coverage during that whole month
				else CDC_MEPE_EXT.New_EFF_DT	--otherwise use the effective date in the month since they were not effective prior
			end AS MONTH_EFF_DT
			,case
				when convert(varchar(6),CDC_MEPE_EXT.New_TERM_DT,112) <> d.YEAR_MONTH
					then d.DATE_VALUE --Use the last day of the month since they were covered after
				else CDC_MEPE_EXT.New_TERM_DT	--otherwise use the term date since the termination is in the given month
			end AS MONTH_TERM_DT 
			,CDC_MEPE_EXT.[RegionCode] as PHP_CD
			,CDC_MEPE_EXT.[CRFT_MCTR_LSTY] as RATE_CATEGORY_CD
			,CDC_MEPE_EXT.[MECD_MCTR_AIDC] as PERC_CD
			,CDC_MEPE_EXT.[SNRG_CODE] as SNRG_CD
			,CDC_MEPE_EXT.[FOSTER_FLAG] as FOSTER_ADOPT_IND
			,CDC_MEPE_EXT.[ICSS_FLAG] as ICSS_ENCC_IND
			,CDC_MEPE_EXT.[APD_FLAG] as APD_IND
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPCP] 
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPCPGroup]
			,CDC_MEPE_EXT.[PRPR_ID_DentalPCP] 
			,CDC_MEPE_EXT.[PRPR_ID_DentalPCPGroup]
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPsychPCP]
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPsychPCPGroup]
			,CDC_MEPE_EXT.[PRPR_ID_AttributedMedicalPCP]
			,CDC_MEPE_EXT.[PRPR_ID_AttributedMedicalPCPGroup] 
			,CDC_MEPE_EXT.[MEMD_MCTR_MCST]
			,CDC_MEPE_EXT.[MEMD_MCTR_MCCT]
			,CDC_MEPE_EXT.[SERVICE_AREA]

		
		from HPXR_STAGE.[stage].[CDC_MEPE_EXT] CDC_MEPE_EXT
			join #DateTemp d
				ON d.DATE_VALUE Between CDC_MEPE_EXT.New_EFF_DT AND CDC_MEPE_EXT.New_TERM_DT
				OR d.YEAR_MONTH = Cast(Convert(char(6),CDC_MEPE_EXT.New_TERM_DT,112) AS Integer)
				OR d.YEAR_MONTH = Cast(Convert(char(6),CDC_MEPE_EXT.New_EFF_DT,112) AS Integer)
		
		where
			CDC_MEPE_EXT.MEPE_ELIG_IND = 'Y'	--Eligible
			and
			CDC_MEPE_EXT.[ACTION] <> 'ORPHAN'	--full refresh... load all but orphans
			--exclude all LOBs but Medicaid where the original expiration = effective date, this will be refined a t afuture date as some Commercial records can have valid coverage where eff = exp
			AND
			(
				CDC_MEPE_EXT.MEPE_EFF_DT <> CDC_MEPE_EXT.MEPE_TERM_DT
				OR 
				CDC_MEPE_EXT.GRGR_CK = '17094'	--Except for Medicaid
			)

	IF (@@ERROR <> 0) SET @ErrorSave = @@ERROR + @ErrorSave

	END
	/****************************************************************/
	/****************************************************************/
	ELSE	-- Incremental Refresh

	BEGIN

	/* -2016-12-09 - commenting out the delete population... we will be deleting all records for changed members and then reloading all
					 as part of a way to ensure that CDC doesn't get out of sync due to overlapping date spans in various areas (pcp, medicaid, etc)
		--Stage delete records
		INSERT INTO HPXR_STAGE.[stage].[MEMBER_MONTH_FACT_ORPHAN]
		Select distinct
			CDC_MEPE_EXT.MEME_CK
			,CDC_MEPE_EXT.SBSB_CK
			,CDC_MEPE_EXT.CSPD_CAT
			,CDC_MEPE_EXT.GRGR_CK
			,CDC_MEPE_EXT.SGSG_CK
			,CDC_MEPE_EXT.CSPI_ID
			,CDC_MEPE_EXT.PDPD_ID
			,CDC_MEPE_EXT.CSCS_ID
			,d.YEAR_MONTH
			,d.YEAR_MONTH_DT_KEY
			,CDC_MEPE_EXT.[MEPE_EFF_DT] as [MEPE_EFF_DT]
			,1 as MEMBER_COUNT
			,case
				when convert(varchar(6),CDC_MEPE_EXT.New_EFF_DT,112) <> d.YEAR_MONTH
					then DATEADD(month, DATEDIFF(month, 0, d.DATE_VALUE), 0) --Use first of DD month since they had coverage during that whole month
				else CDC_MEPE_EXT.New_EFF_DT	--otherwise use the effective date in the month since they were not effective prior
			end AS MONTH_EFF_DT
			,case
				when convert(varchar(6),CDC_MEPE_EXT.New_TERM_DT,112) <> d.YEAR_MONTH
					then d.DATE_VALUE --Use the last day of the month since they were covered after
				else CDC_MEPE_EXT.New_TERM_DT	--otherwise use the term date since the termination is in the given month
			end AS MONTH_TERM_DT 
			,CDC_MEPE_EXT.[RegionCode] as PHP_CD
			,CDC_MEPE_EXT.[CRFT_MCTR_LSTY] as RATE_CATEGORY_CD
			,CDC_MEPE_EXT.[MECD_MCTR_AIDC] as PERC_CD
			,CDC_MEPE_EXT.[SNRG_CODE] as SNRG_CD
			,CDC_MEPE_EXT.[FOSTER_FLAG] as FOSTER_ADOPT_IND
			,CDC_MEPE_EXT.[ICSS_FLAG] as ICSS_ENCC_IND
			,CDC_MEPE_EXT.[APD_FLAG] as APD_IND
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPCP] 
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPCPGroup]
			,CDC_MEPE_EXT.[PRPR_ID_DentalPCP] 
			,CDC_MEPE_EXT.[PRPR_ID_DentalPCPGroup]
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPsychPCP]
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPsychPCPGroup]
			,CDC_MEPE_EXT.[PRPR_ID_AttributedMedicalPCP]
			,CDC_MEPE_EXT.[PRPR_ID_AttributedMedicalPCPGroup] 
			,CDC_MEPE_EXT.[MEMD_MCTR_MCST]
			,CDC_MEPE_EXT.[MEMD_MCTR_MCCT]
			,CDC_MEPE_EXT.[SERVICE_AREA]

		from HPXR_STAGE.[stage].[CDC_MEPE_EXT] CDC_MEPE_EXT
			join #DateTemp d
				ON d.DATE_VALUE Between CDC_MEPE_EXT.New_EFF_DT AND CDC_MEPE_EXT.New_TERM_DT
				OR d.YEAR_MONTH = Cast(Convert(char(6),CDC_MEPE_EXT.New_TERM_DT,112) AS Integer)
				OR d.YEAR_MONTH = Cast(Convert(char(6),CDC_MEPE_EXT.New_EFF_DT,112) AS Integer)
		
		where
			CDC_MEPE_EXT.MEPE_ELIG_IND = 'Y'	--Eligible
			and
			CDC_MEPE_EXT.[ACTION] = 'ORPHAN'	--full refresh... load all but orphans
			and
			CDC_MEPE_EXT.ACTION_DT >= @HPXR_MODIFY_DT	--temp date to test with
			--exclude all LOBs but Medicaid where the original expiration = effective date, this will be refined a t afuture date as some Commercial records can have valid coverage where eff = exp
			AND
			(
				CDC_MEPE_EXT.MEPE_EFF_DT <> CDC_MEPE_EXT.MEPE_TERM_DT	--exclude when eff = exp
				OR 
				CDC_MEPE_EXT.GRGR_CK = '17094'	--Except for Medicaid
			)
	*/	--end of commented section

		/****************************************************************/
		--New as of 2016-12-09 - we are going to reload all history for a member that has a changed record
		--Create a temp table to store all changed members
		select distinct CDC_MEPE_EXT.MEME_CK
		INTO #MEPEChangedRecords
		from HPXR_STAGE.[stage].[CDC_MEPE_EXT] CDC_MEPE_EXT
		where
			CDC_MEPE_EXT.ACTION_DT >= @HPXR_MODIFY_DT	--only populate if a change has happened since the last load date
		
		create clustered index MEPEChangedRecords_Index1 on #MEPEChangedRecords(MEME_CK)

		/****************************************************************/
		--delete all changed records from MMF before reloading
		delete MEMBER_MONTH_FACT
		from MEMBER_MONTH_FACT mmf
			join MEMBER_DIM mem
				on mmf.MEM_KEY = mem.MEM_KEY
			join #MEPEChangedRecords mepeCDC	--joins to temp table that contains all the changes
				on mepeCDC.MEME_CK = mem.MEM_SRCKEY
		
	
		/****************************************************************/
		--Stage New Records for Insert
		INSERT INTO HPXR_STAGE.[stage].[MEMBER_MONTH_FACT_PRELOAD]
		Select distinct
			CDC_MEPE_EXT.MEME_CK
			,CDC_MEPE_EXT.SBSB_CK
			,CDC_MEPE_EXT.CSPD_CAT
			,CDC_MEPE_EXT.GRGR_CK
			,CDC_MEPE_EXT.SGSG_CK
			,CDC_MEPE_EXT.CSPI_ID
			,CDC_MEPE_EXT.PDPD_ID
			,CDC_MEPE_EXT.CSCS_ID
			,d.YEAR_MONTH
			,d.YEAR_MONTH_DT_KEY
			,CDC_MEPE_EXT.[MEPE_EFF_DT] as [MEPE_EFF_DT]
			,1 as MEMBER_COUNT
			,case
				when convert(varchar(6),CDC_MEPE_EXT.New_EFF_DT,112) <> d.YEAR_MONTH
					then DATEADD(month, DATEDIFF(month, 0, d.DATE_VALUE), 0) --Use first of DD month since they had coverage during that whole month
				else CDC_MEPE_EXT.New_EFF_DT	--otherwise use the effective date in the month since they were not effective prior
			end AS MONTH_EFF_DT
			,case
				when convert(varchar(6),CDC_MEPE_EXT.New_TERM_DT,112) <> d.YEAR_MONTH
					then d.DATE_VALUE --Use the last day of the month since they were covered after
				else CDC_MEPE_EXT.New_TERM_DT	--otherwise use the term date since the termination is in the given month
			end AS MONTH_TERM_DT 
			,CDC_MEPE_EXT.[RegionCode] as PHP_CD
			,CDC_MEPE_EXT.[CRFT_MCTR_LSTY] as RATE_CATEGORY_CD
			,CDC_MEPE_EXT.[MECD_MCTR_AIDC] as PERC_CD
			,CDC_MEPE_EXT.[SNRG_CODE] as SNRG_CD
			,CDC_MEPE_EXT.[FOSTER_FLAG] as FOSTER_ADOPT_IND
			,CDC_MEPE_EXT.[ICSS_FLAG] as ICSS_ENCC_IND
			,CDC_MEPE_EXT.[APD_FLAG] as APD_IND	 
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPCP] 
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPCPGroup]
			,CDC_MEPE_EXT.[PRPR_ID_DentalPCP] 
			,CDC_MEPE_EXT.[PRPR_ID_DentalPCPGroup]
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPsychPCP]
			,CDC_MEPE_EXT.[PRPR_ID_MedicalPsychPCPGroup]
			,CDC_MEPE_EXT.[PRPR_ID_AttributedMedicalPCP]
			,CDC_MEPE_EXT.[PRPR_ID_AttributedMedicalPCPGroup] 
			,CDC_MEPE_EXT.[MEMD_MCTR_MCST]
			,CDC_MEPE_EXT.[MEMD_MCTR_MCCT]
			,CDC_MEPE_EXT.[SERVICE_AREA]

		from HPXR_STAGE.[stage].[CDC_MEPE_EXT] CDC_MEPE_EXT
			join #DateTemp d
				ON d.DATE_VALUE Between CDC_MEPE_EXT.New_EFF_DT AND CDC_MEPE_EXT.New_TERM_DT
				OR d.YEAR_MONTH = Cast(Convert(char(6),CDC_MEPE_EXT.New_TERM_DT,112) AS Integer)
				OR d.YEAR_MONTH = Cast(Convert(char(6),CDC_MEPE_EXT.New_EFF_DT,112) AS Integer)
		
		where
			CDC_MEPE_EXT.MEPE_ELIG_IND = 'Y'	--Eligible
			and
			
			CDC_MEPE_EXT.[ACTION] = 'NEW'	--full refresh... load all but orphans
			and
			CDC_MEPE_EXT.MEME_CK in (select MEPECR.MEME_CK from #MEPEChangedRecords MEPECR)	--reload all history for a member
			
			--removed this next section - old way where we only loaded new record
			--and
			--CDC_MEPE_EXT.ACTION_DT >= @HPXR_MODIFY_DT	--temp date to test with
			
			--exclude all LOBs but Medicaid where the original expiration = effective date, this will be refined a t afuture date as some Commercial records can have valid coverage where eff = exp
			AND
			(
				CDC_MEPE_EXT.MEPE_EFF_DT <> CDC_MEPE_EXT.MEPE_TERM_DT
				OR 
				CDC_MEPE_EXT.GRGR_CK = '17094'	--Except for Medicaid
			)
			
		/****************************************************************/
		--check to see if it is the first of the month... if so we need to load in all member month info for the new month being added (two months out). e.g. January 1... load March MMF
		IF @threeMonthsFutureLoaded = 0	--need to load two months into the future
		BEGIN
			--remove any records two months in future from MMF Preload
			delete from HPXR_STAGE.[stage].[MEMBER_MONTH_FACT_PRELOAD]
			where YEAR_MONTH = convert(varchar(6),dateadd(mm,@futureMonthsToLoad,getdate()),112)

			--remove any records two months in future from MMF (HPXR)
			delete from HPXR.[dbo].[MEMBER_MONTH_FACT]
			where YEAR_MONTH = convert(varchar(6),dateadd(mm,@futureMonthsToLoad,getdate()),112)

			--load all records for two months in future
			INSERT INTO HPXR_STAGE.[stage].[MEMBER_MONTH_FACT_PRELOAD]
			Select distinct
				MEPE_EXT_FULL.MEME_CK
				,MEPE_EXT_FULL.SBSB_CK
				,MEPE_EXT_FULL.CSPD_CAT
				,MEPE_EXT_FULL.GRGR_CK
				,MEPE_EXT_FULL.SGSG_CK
				,MEPE_EXT_FULL.CSPI_ID
				,MEPE_EXT_FULL.PDPD_ID
				,MEPE_EXT_FULL.CSCS_ID
				,d.YEAR_MONTH
				,d.YEAR_MONTH_DT_KEY
				,MEPE_EXT_FULL.[MEPE_EFF_DT] as [MEPE_EFF_DT]
				,1 as MEMBER_COUNT
				,case
					when convert(varchar(6),MEPE_EXT_FULL.New_EFF_DT,112) <> d.YEAR_MONTH
						then DATEADD(month, DATEDIFF(month, 0, d.DATE_VALUE), 0) --Use first of DD month since they had coverage during that whole month
					else MEPE_EXT_FULL.New_EFF_DT	--otherwise use the effective date in the month since they were not effective prior
				end AS MONTH_EFF_DT
				,case
					when convert(varchar(6),MEPE_EXT_FULL.New_TERM_DT,112) <> d.YEAR_MONTH
						then d.DATE_VALUE --Use the last day of the month since they were covered after
					else MEPE_EXT_FULL.New_TERM_DT	--otherwise use the term date since the termination is in the given month
				end AS MONTH_TERM_DT 
				,MEPE_EXT_FULL.[RegionCode] as PHP_CD
				,MEPE_EXT_FULL.[CRFT_MCTR_LSTY] as RATE_CATEGORY_CD
				,MEPE_EXT_FULL.[MECD_MCTR_AIDC] as PERC_CD
				,MEPE_EXT_FULL.[SNRG_CODE] as SNRG_CD
				,MEPE_EXT_FULL.[FOSTER_FLAG] as FOSTER_ADOPT_IND
				,MEPE_EXT_FULL.[ICSS_FLAG] as ICSS_ENCC_IND
				,MEPE_EXT_FULL.[APD_FLAG] as APD_IND	
				,MEPE_EXT_FULL.[PRPR_ID_MedicalPCP] 
				,MEPE_EXT_FULL.[PRPR_ID_MedicalPCPGroup]
				,MEPE_EXT_FULL.[PRPR_ID_DentalPCP] 
				,MEPE_EXT_FULL.[PRPR_ID_DentalPCPGroup]
				,MEPE_EXT_FULL.[PRPR_ID_MedicalPsychPCP]
				,MEPE_EXT_FULL.[PRPR_ID_MedicalPsychPCPGroup]
				,MEPE_EXT_FULL.[PRPR_ID_AttributedMedicalPCP]
				,MEPE_EXT_FULL.[PRPR_ID_AttributedMedicalPCPGroup] 
				,MEPE_EXT_FULL.[MEMD_MCTR_MCST]
				,MEPE_EXT_FULL.[MEMD_MCTR_MCCT]
				,MEPE_EXT_FULL.[SERVICE_AREA]

			from HPXR_STAGE.[stage].[MEPE_EXT_FULL] MEPE_EXT_FULL
				join #DateTemp d
					ON 
					--match MEPE_EXT to Date Dim
					(	d.DATE_VALUE Between MEPE_EXT_FULL.New_EFF_DT AND MEPE_EXT_FULL.New_TERM_DT
						OR d.YEAR_MONTH = Cast(Convert(char(6),MEPE_EXT_FULL.New_TERM_DT,112) AS Integer)
						OR d.YEAR_MONTH = Cast(Convert(char(6),MEPE_EXT_FULL.New_EFF_DT,112) AS Integer)
					)
					and d.YEAR_MONTH = convert(varchar(6),dateadd(mm,@futureMonthsToLoad,getdate()),112)	--New month to add (2 month into future) e.g. on the 1st of January add in March data, 2019-10-10 (jrh) - changed to 3 months
				
		
			where
				MEPE_EXT_FULL.MEPE_ELIG_IND = 'Y'	--Eligible
				--exclude all LOBs but Medicaid where expiration = effective date
			AND
			(
				MEPE_EXT_FULL.New_EFF_DT <> MEPE_EXT_FULL.New_TERM_DT
				OR 
				MEPE_EXT_FULL.GRGR_CK = '17094'	--Except for Medicaid
			)
			AND MEPE_EXT_FULL.SGSG_CK > 0
			-- Testing: AND MEPE_EXT_FULL.MEME_CK = 67905301
		END --IF @threeMonthsFutureLoaded = 1
	END
	/****************************************************************/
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
