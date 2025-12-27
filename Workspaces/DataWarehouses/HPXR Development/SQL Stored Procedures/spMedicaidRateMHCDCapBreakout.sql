USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spMedicaidRateMHCDCapBreakout]    Script Date: 1/17/2020 4:31:31 PM ******/
DROP PROCEDURE [dbo].[spMedicaidRateMHCDCapBreakout]
GO

/****** Object:  StoredProcedure [dbo].[spMedicaidRateMHCDCapBreakout]    Script Date: 1/17/2020 4:31:31 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




	--THIS QUERY WAS BUILT WITH THE GOAL OF CREATING AN EXTRACT THAT COMBINES ALL MEDICAID EXPOSURE AND PREMIUM,
	--INCLUDING THE FCHP, CCO, AND MHO PLANS AND APPENDING THE APPROPRIATE CONTRACTED RATE BREAKOUTS.
	--IN ADDITION, THE MH/CD CAPITATION AMOUNTS BY MEMBER ARE CALCULATED TO BUILD A MEMBER LEVEL TABLE.
	--
	--**********************************************************************************************************
	--Date			Modified By		Version		Description
	------------------------------------------------------------------------------------------------------------
	--12-13-2012	Tim Hughes		1.0			Starting Version  
	--01-21-2013	Tim Hughes		1.1			Adjusted the code to account for PCPCH Passthrough payments
	--02-27-2013	Tim Hughes		2.0			Added a YEARMONTH_PD column for paid month.
	--											Added a premium tax column for 1% Premium Tax MH/CD Holdback
	--											Added fields for admin, high intesity, low intesity Holdbacks
	--											on both an incurred and paid basis. The incurred basis values
	--											will change depending on run date.
	--03-05-2013	James Hanson	NA			Turned into Stored Proc to be ran nightly on or1sql03. Added MDS tables.
	--09-30-2013	Tim Hughes		2.1			Updated the rate table to include the Alcohol and Drug 
	--											Residential (AOD) dollar amounts from the contracts.
	--											I also added this field to the resultant tables.
	--10/24/2013	James Hanson	NA			Added in Tim's logic for Version 2.1
	--02/12/2014	Tim Hughes		3.0			Added new fields to differentiate between contracted rates
	--											and paid rates for MH and CD.
	--04/18/2014	Tim Hughes		3.1			Added new fields from the holdbacks table. One for the Alcohol
	--											and Drug prepayment fixed amount. One for the Central Oregon
	--											performance withhold which is based off of a fixed amount
	--											rather than a pmpm.
	--07/14/2014	Tim Hughes		4.0			Adjusted logic to differentiate between CCOA and CCOB for each
	--											contract using the SRC field.
	--											Created a new fields to capture the contracted Dental rates for
	--											the CCOA's.
	--											Broke out the AOD Prepay dollars by paid and incurred range.
	--08/19/2014	Tim Hughes		4.1			Added a field for the CCO HAA amounts.
	--11/06/2014	Tim Hughes		4.2			Added a field for the Health Insurers Fee (HIF).
	--											Adjusted the Alcohol and Drug Residential field to pull in the
	--											new PMPM amounts for the appropriate time period from the 
	--											Holdbacks table.
	--01/21/2015	Tim Hughes		5.0			Adjusted the logic to use a different rate set for Central
	--											Oregon CCO in Klamath County.
	--07/07/2015	Tim Hughes		6.0			Modified sproc to source from Facets as part of the Medicaid Conversion
	--07/07/2015	James Hanson	6.1			Replaced table variables with temp tables to improve performance
	--											Changed sproc so that it returns data rather than inserts into table 
	--											The ETL will insert data into the table								
	--											Changed location of the sproc (to HPXR)
	--08/03/2015	Tim Hughes		7.0			Significantly simplified the code by removing the fix for negative
	--											exposure. The result is effectively equal to the received 820 files.
	--											Also made adjustments to to the logic to address historical data.
	--											For example, identifying contracts (FCHP, CCO, MHO).
	--											Finally, added fields (CHECK_NUMBER, PERC, FIPS, PCPCH, SNRG_RATE_CAT, SNRG_RATE_CAT_DESC)
	--09/11/2015	Tim Hughes		7.1			Changed the SNRG_RATE_GRP_DESC to the correct descriptions. These
	--											are actually the program qualifying descriptions.
	--12/08/2015	Tim Hughes		8.0			Removed the logic from 5.0 (removed Klamath exception).
	--											Added the NEMT field to the output.
	--											Included historical records from CCHPInputRepository since we are unable to 
	--											get the old 820 files from the State.
	--12/16/2015	Tim Hughes		8.1			Ajusted the final logic that calcuates the AOD_PREPAY_INC and
	--											AOD_PREPAY_PD fields. It was incorrectly applying the wrong sign to
	--											the months prior to September 2014.
	--
	--4/5/2018		James Hanson	9.0			Added ABA Base Rate, ABA Admin and MCT fees (new for 2018 contract year)
	--
	--1/11/2020		Jody Pilsworth	9.1			Added not null filter on SourceCode to stop bogus records from coming through
	--1/13/2020		James Hanson	10.0		Added new cco region (Marion Polk, Lane) and New CCO Types - E and G
	--											Changed Rate Group to length of 2 from 1 to work with the new 2 character codes from OHA
	--3/12/2020		James Hanson	10.1		Added in logic to join on the Medicaid ID between Facets 820 tables due to dup PKs in 
	--											Legacy hs files... note that this is only being applied going foward so we either match 
	--											on the id or check the value is null
	--5/8/2020		James Hanson	10.2		Added in a gaggle of indexes, and other perf tuning stuff to get this back down to a good run time (40 min on QA vs 2 hrs prior)
	--
	------------------------------------------------------------------------------------------------------------
	--**********************************************************************************************************
--exec [spMedicaidRateMHCDCapBreakout]
CREATE   PROCEDURE [dbo].[spMedicaidRateMHCDCapBreakout]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

 


	--##################################################################
	--#SET PARAMETERS:												   #
	--#	  SET THE DATE RANGE OF INTEREST...START AND END DATE		   #
	--##################################################################

	DECLARE		@START_DT AS DATETIME
	DECLARE		@FACETS_START_DT AS DATETIME
	DECLARE		@END_DT   AS DATETIME

	SET			@START_DT = '2010-01-01'
	SET			@FACETS_START_DT = '2014-01-01'
	SET			@END_DT   = GETDATE()
	--SET		@END_DT   = '2012-12-01'


	--##################################################################
	--#CONSTRUCT THE RATE CATEGORY CROSSWALK:						   #
	--#	  THIS TABLE CONTAINS THE RATE CATEGORY DESCRIPTIONS		   #
	--##################################################################

	CREATE TABLE #X_TABLE
				(
				row_id INT NOT NULL IDENTITY(1, 1),
				rate_grp VARCHAR(2) NOT NULL,
				rate_grp_desc VARCHAR(54) NOT NULL
				)

	INSERT INTO #X_TABLE
	select 
		Code
		,Name
	from HPXR_STAGE.stage.MedicaidRateCategory


	--##################################################################
	--#CONSTRUCT THE PHP CROSSWALK:									   #
	--#	  THIS TABLE CONTAINS THE PHP (COUNTY) DESCRIPTIONS			   #
	--##################################################################

	CREATE TABLE #PHP_TABLE
				(
				ROW_ID INT NOT NULL IDENTITY(1, 1),
				PHP VARCHAR(4) NOT NULL,
				COUNTY VARCHAR(32) NOT NULL
				)

	INSERT INTO #PHP_TABLE
	select 
		Code
		,Name
	from HPXR_STAGE.stage.MedicaidPHP


	--##################################################################
	--#CONSTRUCT THE CONTRACTED RATE TABLE:							   #
	--#	  THIS TABLE CONTAINS THE CONTRACTED RATES WITH THE NECESSARY  #
	--#	  BREAKOUTS. THE LAST 2 COLUMNS, CCO_MH_ADMIN & CCO_CD_ADMIN   #
	--#	  ARE CALCULATED FIELDS BASED ON BASE RATE PLUS PERCENTAGE     #
	--#   OF ADMIN.													   #
	--##################################################################

	CREATE TABLE #RATE_TABLE
				(
				ROW_ID INT NOT NULL IDENTITY(1, 1),
				SRC VARCHAR(20) NOT NULL,
				SRC_DESC VARCHAR(100) NOT NULL,
				PLAN_NAME VARCHAR(60) NOT NULL,
				REGION VARCHAR(30) NOT NULL,
				START_DT DATETIME NOT NULL,
				END_DT DATETIME NOT NULL,
				RATE_GRP VARCHAR(2) NOT NULL,
				RATE_GRP_DESC VARCHAR(60) NOT NULL,
				BASE_RATE REAL NULL,
				GME REAL NULL,
				HRA REAL NULL,
				HAA REAL  NULL,
				CCO_HAA REAL NULL,
				HIF REAL NULL,
				TOTAL_ADMIN REAL NULL,
				TOTAL_SRVCS REAL NULL,
				DENTAL REAL NULL,
				DENTAL_ADMIN REAL NULL,
				CHEM_DEP_CT REAL NULL,
				AOD REAL NULL,
				NEMT REAL NULL,
				TOTAL_HRA REAL NULL,
				BASE_MH_CT REAL NULL,
				MH_HRA REAL NULL,
				MH_ADMIN REAL NULL,
				TOTAL_MH REAL NULL,
				CCO_MH_ADMIN_CT REAL NULL,
				CCO_CD_ADMIN_CT REAL NULL,
				CHEM_DEP_PD REAL NULL,
				BASE_MH_PD REAL NULL,
				CCO_CD_ADMIN_PD REAL NULL,
				CCO_MH_ADMIN_PD REAL NULL,
				PERFORM_WTHLD REAL NULL,
				ABA_BASE_RATE MONEY NULL,
				ABA_ADMIN MONEY NULL,
				MCT MONEY NULL,
				QIM_WithholdPercentage decimal(38,4)
				)

	INSERT INTO #RATE_TABLE
	select
		SourceCode
		,SourceName
		,PlanName
		,RegionName
		,StartDate
		,EndDate
		,RateGroupCode
		,RateGroupName
		,BaseRate
		,GME
		,HRA
		,HAA
		,CCOHAA
		,HIF
		,TotalAdmin
		,TotalServices
		,Dental
		,DentalAdmin
		,ChemicalDependency
		,isnull(AlcoholandDrugResidential,0) as AOD	
		,NEMT
		,TotalHRA
		,BaseMH
		,MHHRA
		,MHAdmin
		,TotalMH
		,CCOMHAdmin
		,CCOCDAdmin
		,CDPaid
		,BaseMHPaid
		,CCOCDAdminPaid
		,CCOMHAdminPaid
		,PerformanceWithhold
		,isnull(ABABaseRate,0)
		,isnull(ABAAdmin,0)
		,isnull(MCT,0)
		,isnull(QIM_WithholdPercentage,0)
	from HPXR_STAGE.stage.MedicaidContractedRate
	where SourceCode is not null
	create clustered index IX01_RATE_TABLE on #RATE_TABLE
	(
		ROW_ID
	)


	create nonclustered index IX02_RATE_TABLE on #RATE_TABLE
	(	
		SRC 
		,RATE_GRP
		,START_DT
		,END_DT 
	 )
	 INCLUDE
	(
		SRC_DESC
		,PLAN_NAME
		,REGION 
		,RATE_GRP_DESC
		,BASE_RATE
		,GME 
		,HRA 
		,HAA 
		,CCO_HAA 
		,HIF 
		,TOTAL_ADMIN
		,TOTAL_SRVCS
		,DENTAL
		,DENTAL_ADMIN 
		,CHEM_DEP_CT
		,AOD
		,NEMT
		,TOTAL_HRA 
		,BASE_MH_CT
		,MH_HRA
		,MH_ADMIN 
		,TOTAL_MH 
		,CCO_MH_ADMIN_CT 
		,CCO_CD_ADMIN_CT 
		,CHEM_DEP_PD
		,BASE_MH_PD
		,CCO_CD_ADMIN_PD 
		,CCO_MH_ADMIN_PD 
		,PERFORM_WTHLD
		,ABA_BASE_RATE
		,ABA_ADMIN 
		,MCT 
		,QIM_WithholdPercentage 
	)
	--##################################################################
	--#CONSTRUCT THE HOLDBACK TABLE:								   #
	--#	  THIS TABLE CONTAINS THE FIXED DOLLAR AMOUNTS ASSOCIATED      #
	--#	  WITH A GIVEN CONTRACT. THESE INCLUDE:						   #
	--#			> BUDGETED ADMIN/PERSONNEL COSTS					   #
	--#			> HIGH-INTENSITY BUDGET								   #
	--#			> PANEL PROVIDER/LOW-INTENSITY BUDGET				   #
	--#			> 1% PREMIUM TAX									   #
	--##################################################################

	CREATE TABLE #HOLDBACKS
				(
				ROW_ID INT,
				SRC VARCHAR(20) NOT NULL,
				SRC_DESC VARCHAR(100) NOT NULL,
				REGION VARCHAR(30) NOT NULL,
				START_DT DATETIME NOT NULL,
				END_DT DATETIME NOT NULL,
				ADMIN_BUDGET REAL NOT NULL,
				HIGH_BUDGET REAL NOT NULL,
				LOW_BUDGET REAL NOT NULL,
				PREM_TAX_RATE REAL NOT NULL,
				AOD_PREPAY REAL NOT NULL,
				CO_PERF_WTHLD REAL NOT NULL,
				AOD_PMPM REAL NOT NULL
				)

	INSERT INTO #HOLDBACKS
	select 
		ID
		,SourceCode
		,SourceName
		,RegionName
		,StartDate
		,EndDate
		,AdminBudget
		,HighBudget
		,LowBudget
		,PremTaxRate
		,AODPrepayment
		,COPerformanceWthld
		,AODPMPM
	from HPXR_STAGE.stage.MedicaidContractedHoldBacks


	--**********************************************************************************************************
	--**********************************************************************************************************
	--##################################################################
	--#820 TABLE:													   #
	--#		PULLING DATA FROM THE FACETS STAGING TABLES IN A SIMILAR   #
	--#		STRUCTURE AS WHAT WAS PROVIDED BY PHTECH TO MINIMIZE	   #
	--#		REWRITING THE CODE.										   #
	--##################################################################
	SELECT DISTINCT
		TransactionControlNumber
		,IndividualSeqNum
		,EntityIdentifier
		,LastName
		,FirstName
		,MiddleName
		,IdentificationCodeQual
		,IdentificationCode
	INTO #aaRaw820IndividualPerson
	From FACETS.dbo.aaRaw820IndividualPerson


	create clustered index IX01_aaRaw820IndividualPerson on #aaRaw820IndividualPerson
	(
		TransactionControlNumber
		,IndividualSeqNum
		,EntityIdentifier
		,LastName
		,FirstName
		,MiddleName
		,IdentificationCodeQual
		,IdentificationCode
	)

	drop table if exists #aaRaw820IndividualPersonRemittance
	select IP.*
		,IR.IndividualIDCode
	INTO #aaRaw820IndividualPersonRemittance
	from #aaRaw820IndividualPerson AS IP 
		INNER JOIN FACETS.dbo.aaRaw820IndividualRemittance AS IR 
			ON IP.TransactionControlNumber = IR.TransactionControlNumber
			AND IP.IndividualSeqNum = IR.IndividualSeqNum 
			and IP.IdentificationCode = left(IR.IndividualIDCode,8)

	create clustered index IX01_aaRaw820IndividualPersonRemittance on #aaRaw820IndividualPersonRemittance
		(
			TransactionControlNumber
			,IndividualSeqNum
			,IndividualIDCode
			--,EntityIdentifier
			--,LastName
			--,FirstName
			--,MiddleName
			--,IdentificationCodeQual
			--,IdentificationCode
		)

	CREATE TABLE #CCO_820A
				(
				total_check_amount VARCHAR(18),
				check_date DATETIME NOT NULL,
				check_number VARCHAR(50),
				receiver_nm VARCHAR(120),
				payer_nm VARCHAR(120),
				premium_paid MONEY,
				premium MONEY,
				omap_rate_group VARCHAR(2),
				snrg_rate_group VARCHAR(1),
				omap_perc VARCHAR(2),
				omap_php VARCHAR(4),
				omap_fips VARCHAR(3),
				omap_id VARCHAR(80),
				cvg_begin_date DATETIME NOT NULL,
				cvg_end_date DATETIME NOT NULL,
				pcpch VARCHAR(50)
				)

	INSERT INTO #CCO_820A
	SELECT		HD.TotalPaymentAmount AS total_check_amount
				,HD.CheckIssueEffectiveDate AS check_date
				,HD.CheckTraceNumber AS check_number
				,HD.PayeeLastOrOrganizationName AS receiver_nm
				,HD.PayerName AS payer_nm
				,CAST(CASE WHEN IRD.PremiumPaymentAmount = '0'
						THEN PA.AdjustmentAmount 
						ELSE IRD.PremiumPaymentAmount
				END AS MONEY) AS premium_paid
				,CAST(CASE WHEN IRD.PremiumPaymentAmount = '0'
						THEN PA.AdjustmentAmount 
						ELSE IRD.PremiumPaymentAmount
				END AS MONEY) AS premium
				,case
					WHEN LEN(IP.IndividualIDCode) = 21	--new two digit rate groups/php codes
						then right(IP.IndividualIDCode,2)
					else SUBSTRING(IP.IndividualIDCode,11,1) 
				end AS omap_rate_group
				,CASE WHEN LEN(IP.IndividualIDCode) = 19 AND SUBSTRING(IP.IndividualIDCode,11,1) = 'X' AND SUBSTRING(IP.IndividualIDCode,19,1) LIKE '%[a-zA-Z]%'
						THEN SUBSTRING(IP.IndividualIDCode,19,1)
						WHEN LEN(IP.IndividualIDCode) = 19 AND SUBSTRING(IP.IndividualIDCode,11,1) = 'X' AND SUBSTRING(IP.IndividualIDCode,19,1) NOT LIKE '%[a-zA-Z]%'
						THEN SUBSTRING(IP.IndividualIDCode,12,1)
						ELSE ''
				END AS snrg_rate_group
				,LTRIM(SUBSTRING(IP.IndividualIDCode,9,2)) AS omap_perc
				,CASE WHEN LEN(IP.IndividualIDCode) = 18
						THEN SUBSTRING(IP.IndividualIDCode,12,4)
						WHEN LEN(IP.IndividualIDCode) = 19 AND SUBSTRING(IP.IndividualIDCode,11,1) = 'X' AND SUBSTRING(IP.IndividualIDCode,19,1) LIKE '%[a-zA-Z]%'
						THEN SUBSTRING(IP.IndividualIDCode,12,4)
						WHEN LEN(IP.IndividualIDCode) = 19
						THEN SUBSTRING(IP.IndividualIDCode,13,4)
						WHEN LEN(IP.IndividualIDCode) = 21	--New Length for 2020
						THEN SUBSTRING(IP.IndividualIDCode,12,4)
						ELSE ''
				END AS omap_php
				,CASE WHEN LEN(IP.IndividualIDCode) = 18
						THEN SUBSTRING(IP.IndividualIDCode,16,3)
						WHEN LEN(IP.IndividualIDCode) = 19 AND SUBSTRING(IP.IndividualIDCode,11,1) = 'X' AND SUBSTRING(IP.IndividualIDCode,19,1) LIKE '%[a-zA-Z]%'
						THEN SUBSTRING(IP.IndividualIDCode,16,3)
						WHEN LEN(IP.IndividualIDCode) = 19
						THEN SUBSTRING(IP.IndividualIDCode,17,3)
						WHEN LEN(IP.IndividualIDCode) = 21	--New Length for 2020
						THEN SUBSTRING(IP.IndividualIDCode,16,3)
						ELSE ''
				END AS omap_fips
				,IP.IdentificationCode AS omap_id
				,IRD.ReportPeriodStart AS cvg_begin_date
				,IRD.ReportPeriodEnd AS cvg_end_date
				,RS.ReferenceIdentification AS pcpch
	FROM		#aaRaw820IndividualPersonRemittance AS IP 
				INNER JOIN FACETS.dbo.aaRaw820HeaderData AS HD 
					ON IP.TransactionControlNumber = HD.TransactionControlNumber 
			
														
				INNER JOIN FACETS.dbo.aaRaw820IndividualRemitDetail AS IRD 
					ON IP.TransactionControlNumber = IRD.TransactionControlNumber
					AND IP.IndividualSeqNum = IRD.IndividualSeqNum 
					and (
						IP.IndividualIDCode = IRD.IndividualIDCode 
						OR
						IRD.IndividualIDCode is null
						)
					

				LEFT JOIN
				(
				SELECT		DISTINCT
							TransactionControlNumber
							,OrganizationSeqNum
							,OrganizationRemitSeqNum
							,IndividualSeqNum
							,IndividualRemitSeqNum
							,OrganizationOrIndividual
							,PreviousOrCurrent
							,AdjustmentAmount
							,AdjustmentReasonCode
							,IndividualIDCode
				FROM		FACETS.dbo.aaRaw820PaymentAdjustments
				) AS PA ON IP.TransactionControlNumber = PA.TransactionControlNumber
							AND IP.IndividualSeqNum = PA.IndividualSeqNum 
							and (
							IP.IndividualIDCode = PA.IndividualIDCode 
							OR
							PA.IndividualIDCode is null
							)
				LEFT JOIN FACETS.dbo.aaRaw820RefSegments AS RS 
					ON IRD.TransactionControlNumber = RS.TransactionControlNumber
					AND IRD.IndividualSeqNum = RS.IndividualSeqNum
					and (
							IP.IndividualIDCode = RS.IndividualIDCode 
							OR
							RS.IndividualIDCode is null
							)
	--where
	WHERE		HD.CheckIssueEffectiveDate BETWEEN @FACETS_START_DT AND @END_DT


	create clustered index IX01_CCO_820A on #CCO_820A
	(
		omap_php 
		,receiver_nm
		,total_check_amount
		,check_date 
		,check_number		
		,payer_nm 
		,premium_paid 
		,premium 
		,omap_rate_group 
		,snrg_rate_group 
		,omap_perc
		,omap_fips
		,omap_id
		,cvg_begin_date 
		,cvg_end_date 
		,pcpch 
	)

	CREATE TABLE #CCO_820_FACETS
				(
				omap_contract VARCHAR(5) NOT NULL,
				total_check_amount VARCHAR(18),
				check_date DATETIME NOT NULL,
				check_number VARCHAR(50),
				receiver_nm VARCHAR(120),
				payer_nm VARCHAR(120),
				premium_paid MONEY,
				premium MONEY,
				omap_rate_group VARCHAR(2),
				snrg_rate_group VARCHAR(1),
				omap_perc VARCHAR(2),
				omap_php VARCHAR(4),
				omap_fips VARCHAR(3),
				omap_id VARCHAR(80),
				cvg_begin_date DATETIME NOT NULL,
				cvg_end_date DATETIME NOT NULL,
				pcpch VARCHAR(50)
				)

	INSERT INTO #CCO_820_FACETS
	SELECT		CASE WHEN SUBSTRING(omap_php,1,1) = 'H' OR (omap_php = 'PC2H' AND receiver_nm = 'PACIFICSOURCE COMMUNITY SOLUTIONS, INC')
					 THEN 'FCHP'
					 WHEN (SUBSTRING(omap_php,1,1) IN ('J') AND omap_php in ('J100','J105','J110','J115')) or (SUBSTRING(omap_php,1,1) IN ('M'))
					 THEN 'MHO'
					 WHEN (SUBSTRING(omap_php,1,1) IN ('E','A','J','N') and omap_php not in ('J100','J105','J110','J115')) OR (omap_php = 'PC2H' AND receiver_nm = 'PACIFICSOURCE COMM. SOLUTIONS')	
					 THEN 'CCO'
					 ELSE 'OTHER'
				END AS omap_contract
				,*
	FROM		#CCO_820A


	CREATE TABLE #CCO_820_OLD
				(
				omap_contract VARCHAR(5) NOT NULL,
				total_check_amount VARCHAR(18),
				check_date DATETIME NOT NULL,
				check_number VARCHAR(50),
				receiver_nm VARCHAR(120),
				payer_nm VARCHAR(120),
				premium_paid MONEY,
				premium MONEY,
				omap_rate_group VARCHAR(2),
				snrg_rate_group VARCHAR(1),
				omap_perc VARCHAR(2),
				omap_php VARCHAR(4),
				omap_fips VARCHAR(3),
				omap_id VARCHAR(80),
				cvg_begin_date DATETIME NOT NULL,
				cvg_end_date DATETIME NOT NULL,
				pcpch VARCHAR(50)
				)

	INSERT INTO #CCO_820_OLD
	SELECT		CASE WHEN SUBSTRING(T.omap_php,1,1) = 'H' OR (T.omap_php = 'PC2H' AND T.receiver_nm = 'PACIFICSOURCE COMMUNITY SOLUTIONS, INC')
					 THEN 'FCHP'
					 WHEN SUBSTRING(T.omap_php,1,1) IN ('J','M')
					 THEN 'MHO'
					 WHEN SUBSTRING(T.omap_php,1,1) IN ('E','A') OR (T.omap_php = 'PC2H' AND T.receiver_nm = 'PACIFICSOURCE COMM. SOLUTIONS')
					 THEN 'CCO'
					 ELSE 'OTHER'
				END AS omap_contract
				,total_check_amount
				,check_date
				,check_number
				,receiver_nm
				,payer_nm
				,premium_paid
				,premium
				,omap_rate_group
				,'' AS snrg_rate_group
				,omap_perc
				,omap_php
				,omap_fips
				,omap_id
				,cvg_begin_date
				,cvg_end_date
				,pcpch
	FROM		(
				SELECT		*
				FROM		CCHPInputRepository.dbo.tblPHT_PremiumExtract
				WHERE		check_date BETWEEN @START_DT AND DATEADD(DAY,-1,@FACETS_START_DT)
				 
				UNION

				SELECT		*
				FROM		CCHPInputRepository.dbo.tblPHT_PremiumExtract_MHO
				WHERE		check_date BETWEEN @START_DT AND DATEADD(DAY,-1,@FACETS_START_DT)

				UNION

				SELECT		*
				FROM		CCHPInputRepository.dbo.tblPHT_PremiumExtract_CCO
				WHERE		check_date BETWEEN @START_DT AND DATEADD(DAY,-1,@FACETS_START_DT)
				) AS T

	create clustered index IX01_CCO_820_OLD on #CCO_820_OLD
	(
		omap_php 
		,receiver_nm
		,total_check_amount
		,check_date 
		,check_number		
		,payer_nm 
		,premium_paid 
		,premium 
		,omap_rate_group 
		,snrg_rate_group 
		,omap_perc
		,omap_fips
		,omap_id
		,cvg_begin_date 
		,cvg_end_date 
		,pcpch 
	)

	CREATE TABLE #CCO_820
				(
				omap_contract VARCHAR(5) NOT NULL,
				total_check_amount VARCHAR(18),
				check_date DATETIME NOT NULL,
				check_number VARCHAR(50),
				receiver_nm VARCHAR(120),
				payer_nm VARCHAR(120),
				premium_paid MONEY,
				premium MONEY,
				omap_rate_group VARCHAR(2),
				snrg_rate_group VARCHAR(1),
				omap_perc VARCHAR(2),
				omap_php VARCHAR(4),
				omap_fips VARCHAR(3),
				omap_id VARCHAR(80),
				cvg_begin_date DATETIME NOT NULL,
				cvg_end_date DATETIME NOT NULL,
				pcpch VARCHAR(50)
				)

	INSERT INTO #CCO_820
	SELECT		T.*
	FROM		(
				SELECT		*
				FROM		#CCO_820_FACETS

				UNION ALL --jrh, 20200331, changed to UNION ALL as this was removing records that kind of looked like dups but weren't	
				
				SELECT		*
				FROM		#CCO_820_OLD
				) AS T

	
	create clustered index IX01_CCO_820 on #CCO_820
	(
		omap_php 
		,receiver_nm
		,total_check_amount
		,check_date 
		,check_number		
		,payer_nm 
		,premium_paid 
		,premium 
		,omap_rate_group 
		,snrg_rate_group 
		,omap_perc
		,omap_fips
		,omap_id
		,cvg_begin_date 
		,cvg_end_date 
		,pcpch 
	)
	--**********************************************************************************************************
	--**********************************************************************************************************
	--##################################################################
	--#CLEAN UP 820 DATA AND ADD DESCRIPTOR FIELDS					   #
	--##################################################################

	CREATE TABLE #COMBINED
	(
		[SRC] [varchar](8) NOT NULL,
		[OMAP_ID] [nvarchar](50) NULL,
		[YEARMONTH_PD] [varchar](6) NULL,
		[YEARMONTH] [varchar](6) NULL,
		[CHECK_DATE] [smalldatetime] NULL,
		[CHECK_NUMBER] [varchar](50) NULL,
		[BEGIN_DATE] [smalldatetime] NULL,
		[END_DATE] [smalldatetime] NULL,
		[RECEIVER_NAME] [nvarchar](50) NULL,
		[RATE_CAT] [nvarchar](50) NULL,
		[RATE_CAT_DESC] [varchar](54) NULL,
		[SNRG_RATE_CAT] [nvarchar](50) NULL,
		[SNRG_RATE_CAT_DESC] [varchar](54) NULL,
		[PERC] [varchar](2) NULL,
		[PHP] [nvarchar](50) NULL,
		[COUNTY] [varchar](32) NULL,
		[FIPS] [varchar](3) NULL,
		[PCPCH] [varchar](50) NULL,
		[PREMIUM] [money] NULL,
		[EXPOSURE] [real] NULL
	)
	INSERT INTO #COMBINED
	SELECT		CASE WHEN T.omap_contract = 'FCHP' AND T.omap_rate_group NOT IN ('Y','Z')
					 THEN 'FCHP_PHY'
					 WHEN T.omap_contract = 'FCHP' AND T.omap_rate_group = 'Y'
					 THEN 'FCHP_MAT'
					 WHEN T.omap_contract = 'FCHP' AND T.omap_rate_group = 'Z'
					 THEN 'FCHP_BAR'
					 WHEN T.omap_contract = 'CCO' AND T.omap_rate_group NOT IN ('Y','Z')
					 THEN 'CCO_PHY'
					 WHEN T.omap_contract = 'CCO' AND T.omap_rate_group = 'Y'
					 THEN 'CCO_MAT'
					 WHEN T.omap_contract = 'CCO' AND T.omap_rate_group = 'Z'
					 THEN 'CCO_BAR'
					 WHEN T.omap_contract = 'MHO' AND T.receiver_nm IN ('PACIFICSOURCE COMMUNITY SOLUTIONS INC','CENTRAL OREGON INDIVIDUAL HEALTH SOLUTIONS')
					 THEN 'MHO'
					 WHEN T.omap_contract = 'MHO' AND T.receiver_nm = 'PACIFICSOURCE COMM. SOLUTIONS'
					 THEN 'MHO_ASO'
					 ELSE 'Other'
				END AS SRC
				,T.omap_id AS OMAP_ID
				,LEFT(CONVERT(VARCHAR(8),DATEADD(DAY,1-DAY(T.check_date),T.check_date),112),6) AS YEARMONTH_PD
				,LEFT(CONVERT(VARCHAR(8),DATEADD(DAY,1-DAY(T.cvg_begin_date),T.cvg_begin_date),112),6) AS YEARMONTH
				,T.check_date AS CHECK_DATE
				,T.check_number AS CHECK_NUMBER
				,T.cvg_begin_date AS BEGIN_DATE
				,T.cvg_end_date AS END_DATE
				,T.receiver_nm AS RECEIVER_NAME
				,T.omap_rate_group AS RATE_CAT
				,CASE WHEN T.omap_php = 'PC2H'
				      THEN 'PCPCH Passthrough'
					  ELSE COALESCE(X.rate_grp_desc,'Other') 
				END AS RATE_CAT_DESC
				,T.snrg_rate_group AS SNRG_RATE_CAT
				,CASE WHEN T.snrg_rate_group = '' 
					  THEN ''
					  WHEN T.snrg_rate_group = 'A'
					  THEN 'AIDS/HIV'
					  WHEN T.snrg_rate_group = 'B'
					  THEN 'Breast/Cervical Cancer'
					  WHEN T.snrg_rate_group = 'E'
					  THEN 'ESRD'
					  WHEN T.snrg_rate_group = 'M'
					  THEN 'Medically Fragile Children'
					  WHEN T.snrg_rate_group = 'O'
					  THEN 'OMIP'
					  ELSE 'Other'
				END AS SNRG_RATE_CAT_DESC
				,T.omap_perc AS PERC
				,T.omap_php AS PHP
				,PHP1.COUNTY AS COUNTY
				,T.omap_fips AS FIPS
				,T.pcpch AS PCPCH
				,T.premium AS PREMIUM
				,(CASE WHEN T.premium < 0
					   THEN -1
					   WHEN T.premium = 0
					   THEN 0
					   ELSE 1 END) * 
					(CAST(DATEDIFF(DAY,T.cvg_begin_date,T.cvg_end_date)+1 AS REAL)/
					(DATEDIFF(DAY,DATEADD(DAY,1-DAY(T.cvg_begin_date),T.cvg_begin_date),DATEADD(MONTH,1,DATEADD(DAY,1-DAY(T.cvg_begin_date),T.cvg_begin_date))))) 
				AS EXPOSURE
	FROM		#CCO_820 AS T
					LEFT JOIN #X_TABLE AS X ON T.omap_rate_group = X.rate_grp
					LEFT JOIN #PHP_TABLE AS PHP1 ON T.omap_php = PHP1.PHP
	--where
		--CASE WHEN T.omap_contract = 'FCHP' AND T.omap_rate_group NOT IN ('Y','Z')
		--			 THEN 'FCHP_PHY'
		--			 WHEN T.omap_contract = 'FCHP' AND T.omap_rate_group = 'Y'
		--			 THEN 'FCHP_MAT'
		--			 WHEN T.omap_contract = 'FCHP' AND T.omap_rate_group = 'Z'
		--			 THEN 'FCHP_BAR'
		--			 WHEN T.omap_contract = 'CCO' AND T.omap_rate_group NOT IN ('Y','Z')
		--			 THEN 'CCO_PHY'
		--			 WHEN T.omap_contract = 'CCO' AND T.omap_rate_group = 'Y'
		--			 THEN 'CCO_MAT'
		--			 WHEN T.omap_contract = 'CCO' AND T.omap_rate_group = 'Z'
		--			 THEN 'CCO_BAR'
		--			 WHEN T.omap_contract = 'MHO' AND T.receiver_nm IN ('PACIFICSOURCE COMMUNITY SOLUTIONS INC','CENTRAL OREGON INDIVIDUAL HEALTH SOLUTIONS')
		--			 THEN 'MHO'
		--			 WHEN T.omap_contract = 'MHO' AND T.receiver_nm = 'PACIFICSOURCE COMM. SOLUTIONS'
		--			 THEN 'MHO_ASO'
		--			 ELSE 'Other'
		--		END = 'Other'
	Create Clustered Index IX01_COMBINED on #COMBINED
	(
		[SRC]
		,[OMAP_ID]
		,[YEARMONTH_PD]
		,[YEARMONTH] 
		,[CHECK_DATE]
		,[CHECK_NUMBER]
		,[BEGIN_DATE]
		,[END_DATE]
		,[RECEIVER_NAME]
		,[RATE_CAT] 
		,[RATE_CAT_DESC]
		,[SNRG_RATE_CAT]
		,[SNRG_RATE_CAT_DESC] 
		,[PERC] 
		,[PHP] 
		,[COUNTY]
		,[FIPS] 
		,[PCPCH] 
		,[PREMIUM] 
		,[EXPOSURE]
	)
	--**********************************************************************************************************
	--**********************************************************************************************************
	--##################################################################
	--#BUILD THE FINAL SUMMARY TABLE:								   #
	--#    THE RESULTING TABLE HAS THE RECEIVED PREMIUM BY PAID DATE   #
	--#    ALONG WITH THE CONTRACTED RATES WHICH INDICATES THE TOTAL   #
	--#    PREMIUM WE SHOULD HAVE RECEIVED.                            #
	--##################################################################
	
	CREATE TABLE #SUMMARY1
	(
		[SRC] [varchar](8) NOT NULL,
		[OMAP_ID] [nvarchar](50) NULL,
		[YEARMONTH_PD] [varchar](6) NULL,
		[YEARMONTH] [varchar](6) NULL,
		[CHECK_DATE] [smalldatetime] NULL,
		[CHECK_NUMBER] [varchar](50) NULL,
		[BEGIN_DATE] [smalldatetime] NULL,
		[END_DATE] [smalldatetime] NULL,
		[RECEIVER_NAME] [nvarchar](50) NULL,
		[RATE_CAT] [nvarchar](50) NULL,
		[RATE_CAT_DESC] [varchar](54) NULL,
		[SNRG_RATE_CAT] [varchar](50) NULL,
		[SNRG_RATE_CAT_DESC] [varchar](54) NULL,
		[PERC] [varchar](2) NULL,
		[PHP] [nvarchar](50) NULL,
		[COUNTY] [varchar](32) NULL,
		[FIPS] [varchar](3) NULL,
		[PCPCH] [varchar](50) NULL,
		[PREMIUM] [money] NULL,
		[EXPOSURE] [real] NULL,
		[BASE_RATE] [real] NULL,
		[GME] [real] NULL,
		[HRA] [real] NULL,
		[HAA] [real] NULL,
		[CCO_HAA] [real] NULL,
		[HIF] [real] NULL,
		[TOTAL_ADMIN] [real] NULL,
		[TOTAL_SRVCS] [real] NULL,
		[DENTAL] [real] NULL,
		[DENTAL_ADMIN] [real] NULL,
		[NEMT] [real] NULL,
		[CHEM_DEP_CT] [real] NULL,
		[AOD] [real] NULL,
		[TOTAL_HRA] [real] NULL,
		[BASE_MH_CT] [real] NULL,
		[MH_HRA] [real] NULL,
		[MH_ADMIN] [real] NULL,
		[TOTAL_MH] [real] NULL,
		[CCO_MH_ADMIN_CT] [real] NULL,
		[CCO_CD_ADMIN_CT] [real] NULL,
		[MH_CAP_CT] [real] NULL,
		[CD_CAP_CT] [real] NULL,
		[MH_CD_CAP_CT] [real] NULL,
		[MH_CD_PREM_TAX] [real] NULL,
		[CHEM_DEP_PD] [real] NULL,
		[BASE_MH_PD] [real] NULL,
		[CCO_CD_ADMIN_PD] [real] NULL,
		[CCO_MH_ADMIN_PD] [real] NULL,
		[PERFORM_WTHLD] [real] NULL,
		[MH_CAP_PD] [real] NULL,
		[CD_CAP_PD] [real] NULL,
		[MH_CD_CAP_PD] [real] NULL,
		[AOD_PMPM] [real] NULL,
		ABA_BASE_RATE money null,
		ABA_ADMIN money null,
		MCT money null,
		QIM_WithholdPercentage decimal(38,4)
	)

	INSERT INTO #SUMMARY1
	SELECT		C.SRC
				,C.OMAP_ID
				,C.YEARMONTH_PD
				,C.YEARMONTH
				,CONVERT(VARCHAR(10),C.CHECK_DATE,101) AS CHECK_DATE
				,C.CHECK_NUMBER
				,CONVERT(VARCHAR(10),C.BEGIN_DATE,101) AS BEGIN_DATE
				,CONVERT(VARCHAR(10),C.END_DATE,101) AS END_DATE
				,C.RECEIVER_NAME
				,C.RATE_CAT
				,C.RATE_CAT_DESC
				,C.SNRG_RATE_CAT
				,C.SNRG_RATE_CAT_DESC
				,C.PERC
				,C.PHP
				,C.COUNTY
				,C.FIPS
				,C.PCPCH
				,C.PREMIUM
				,C.EXPOSURE
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.BASE_RATE,R2.BASE_RATE,R3.BASE_RATE,R4.BASE_RATE,R5.BASE_RATE,R6.BASE_RATE,R7.BASE_RATE,R8.BASE_RATE,R9.BASE_RATE,R10.BASE_RATE,R11.BASE_RATE,R12.BASE_RATE,R13.BASE_RATE,R14.BASE_RATE,R15.BASE_RATE,R16.BASE_RATE,R17.BASE_RATE,R18.BASE_RATE,R19.BASE_RATE,R20.BASE_RATE,R21.BASE_RATE,R22.BASE_RATE,R23.BASE_RATE,R24.BASE_RATE,R25.BASE_RATE) AS BASE_RATE
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.GME,R2.GME,R3.GME,R4.GME,R5.GME,R6.GME,R7.GME,R8.GME,R9.GME,R10.GME,R11.GME,R12.GME,R13.GME,R14.GME,R15.GME,R16.GME,R17.GME,R18.GME,R19.GME,R20.GME,R21.GME,R22.GME,R23.GME,R24.GME,R25.GME) AS GME
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.HRA,R2.HRA,R3.HRA,R4.HRA,R5.HRA,R6.HRA,R7.HRA,R8.HRA,R9.HRA,R10.HRA,R11.HRA,R12.HRA,R13.HRA,R14.HRA,R15.HRA,R16.HRA,R17.HRA,R18.HRA,R19.HRA,R20.HRA,R21.HRA,R22.HRA,R23.HRA,R24.HRA,R25.HRA) AS HRA
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.HAA,R2.HAA,R3.HAA,R4.HAA,R5.HAA,R6.HAA,R7.HAA,R8.HAA,R9.HAA,R10.HAA,R11.HAA,R12.HAA,R13.HAA,R14.HAA,R15.HAA,R16.HAA,R17.HAA,R18.HAA,R19.HAA,R20.HAA,R21.HAA,R22.HAA,R23.HAA,R24.HAA,R25.HAA) AS HAA
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.CCO_HAA,R2.CCO_HAA,R3.CCO_HAA,R4.CCO_HAA,R5.CCO_HAA,R6.CCO_HAA,R7.CCO_HAA,R8.CCO_HAA,R9.CCO_HAA,R10.CCO_HAA,R11.CCO_HAA,R12.CCO_HAA,R13.CCO_HAA,R14.CCO_HAA,R15.CCO_HAA,R16.CCO_HAA,R17.CCO_HAA,R18.CCO_HAA,R19.CCO_HAA,R20.CCO_HAA,R21.CCO_HAA,R22.CCO_HAA,R23.CCO_HAA,R24.CCO_HAA,R25.CCO_HAA) AS CCO_HAA
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.HIF,R2.HIF,R3.HIF,R4.HIF,R5.HIF,R6.HIF,R7.HIF,R8.HIF,R9.HIF,R10.HIF,R11.HIF,R12.HIF,R13.HIF,R14.HIF,R15.HIF,R16.HIF,R17.HIF,R18.HIF,R19.HIF,R20.HIF,R21.HIF,R22.HIF,R23.HIF,R24.HIF,R25.HIF) AS HIF
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.TOTAL_ADMIN,R2.TOTAL_ADMIN,R3.TOTAL_ADMIN,R4.TOTAL_ADMIN,R5.TOTAL_ADMIN,R6.TOTAL_ADMIN,R7.TOTAL_ADMIN,R8.TOTAL_ADMIN,R9.TOTAL_ADMIN,R10.TOTAL_ADMIN,R11.TOTAL_ADMIN,R12.TOTAL_ADMIN,R13.TOTAL_ADMIN,R14.TOTAL_ADMIN,R15.TOTAL_ADMIN,R16.TOTAL_ADMIN,R17.TOTAL_ADMIN,R18.TOTAL_ADMIN,R19.TOTAL_ADMIN,R20.TOTAL_ADMIN,R21.TOTAL_ADMIN,R22.TOTAL_ADMIN,R23.TOTAL_ADMIN,R24.TOTAL_ADMIN,R25.TOTAL_ADMIN) AS TOTAL_ADMIN
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.TOTAL_SRVCS,R2.TOTAL_SRVCS,R3.TOTAL_SRVCS,R4.TOTAL_SRVCS,R5.TOTAL_SRVCS,R6.TOTAL_SRVCS,R7.TOTAL_SRVCS,R8.TOTAL_SRVCS,R9.TOTAL_SRVCS,R10.TOTAL_SRVCS,R11.TOTAL_SRVCS,R12.TOTAL_SRVCS,R13.TOTAL_SRVCS,R14.TOTAL_SRVCS,R15.TOTAL_SRVCS,R16.TOTAL_SRVCS,R17.TOTAL_SRVCS,R18.TOTAL_SRVCS,R19.TOTAL_SRVCS,R20.TOTAL_SRVCS,R21.TOTAL_SRVCS,R22.TOTAL_SRVCS,R23.TOTAL_SRVCS,R24.TOTAL_SRVCS,R25.TOTAL_SRVCS) AS TOTAL_SRVCS
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.DENTAL,R2.DENTAL,R3.DENTAL,R4.DENTAL,R5.DENTAL,R6.DENTAL,R7.DENTAL,R8.DENTAL,R9.DENTAL,R10.DENTAL,R11.DENTAL,R12.DENTAL,R13.DENTAL,R14.DENTAL,R15.DENTAL,R16.DENTAL,R17.DENTAL,R18.DENTAL,R19.DENTAL,R20.DENTAL,R21.DENTAL,R22.DENTAL,R23.DENTAL,R24.DENTAL,R25.DENTAL) AS DENTAL
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.DENTAL_ADMIN,R2.DENTAL_ADMIN,R3.DENTAL_ADMIN,R4.DENTAL_ADMIN,R5.DENTAL_ADMIN,R6.DENTAL_ADMIN,R7.DENTAL_ADMIN,R8.DENTAL_ADMIN,R9.DENTAL_ADMIN,R10.DENTAL_ADMIN,R11.DENTAL_ADMIN,R12.DENTAL_ADMIN,R13.DENTAL_ADMIN,R14.DENTAL_ADMIN,R15.DENTAL_ADMIN,R16.DENTAL_ADMIN,R17.DENTAL_ADMIN,R18.DENTAL_ADMIN,R19.DENTAL_ADMIN,R20.DENTAL_ADMIN,R21.DENTAL_ADMIN,R22.DENTAL_ADMIN,R23.DENTAL_ADMIN,R24.DENTAL_ADMIN,R25.DENTAL_ADMIN) AS DENTAL_ADMIN
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.NEMT,R2.NEMT,R3.NEMT,R4.NEMT,R5.NEMT,R6.NEMT,R7.NEMT,R8.NEMT,R9.NEMT,R10.NEMT,R11.NEMT,R12.NEMT,R13.NEMT,R14.NEMT,R15.NEMT,R16.NEMT,R17.NEMT,R18.NEMT,R19.NEMT,R20.NEMT,R21.NEMT,R22.NEMT,R23.NEMT,R24.NEMT,R25.NEMT) AS NEMT
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.CHEM_DEP_CT,R2.CHEM_DEP_CT,R3.CHEM_DEP_CT,R4.CHEM_DEP_CT,R5.CHEM_DEP_CT,R6.CHEM_DEP_CT,R7.CHEM_DEP_CT,R8.CHEM_DEP_CT,R9.CHEM_DEP_CT,R10.CHEM_DEP_CT,R11.CHEM_DEP_CT,R12.CHEM_DEP_CT,R13.CHEM_DEP_CT,R14.CHEM_DEP_CT,R15.CHEM_DEP_CT,R16.CHEM_DEP_CT,R17.CHEM_DEP_CT,R18.CHEM_DEP_CT,R19.CHEM_DEP_CT,R20.CHEM_DEP_CT,R21.CHEM_DEP_CT,R22.CHEM_DEP_CT,R23.CHEM_DEP_CT,R24.CHEM_DEP_CT,R25.CHEM_DEP_CT) AS CHEM_DEP_CT
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.AOD,R2.AOD,R3.AOD,R4.AOD,R5.AOD,R6.AOD,R7.AOD,R8.AOD,R9.AOD,R10.AOD,R11.AOD,R12.AOD,R13.AOD,R14.AOD,R15.AOD,R16.AOD,R17.AOD,R18.AOD,R19.AOD,R20.AOD,R21.AOD,R22.AOD,R23.AOD,R24.AOD,R25.AOD) AS AOD
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.TOTAL_HRA,R2.TOTAL_HRA,R3.TOTAL_HRA,R4.TOTAL_HRA,R5.TOTAL_HRA,R6.TOTAL_HRA,R7.TOTAL_HRA,R8.TOTAL_HRA,R9.TOTAL_HRA,R10.TOTAL_HRA,R11.TOTAL_HRA,R12.TOTAL_HRA,R13.TOTAL_HRA,R14.TOTAL_HRA,R15.TOTAL_HRA,R16.TOTAL_HRA,R17.TOTAL_HRA,R18.TOTAL_HRA,R19.TOTAL_HRA,R20.TOTAL_HRA,R21.TOTAL_HRA,R22.TOTAL_HRA,R23.TOTAL_HRA,R24.TOTAL_HRA,R25.TOTAL_HRA) AS TOTAL_HRA
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.BASE_MH_CT,R2.BASE_MH_CT,R3.BASE_MH_CT,R4.BASE_MH_CT,R5.BASE_MH_CT,R6.BASE_MH_CT,R7.BASE_MH_CT,R8.BASE_MH_CT,R9.BASE_MH_CT,R10.BASE_MH_CT,R11.BASE_MH_CT,R12.BASE_MH_CT,R13.BASE_MH_CT,R14.BASE_MH_CT,R15.BASE_MH_CT,R16.BASE_MH_CT,R17.BASE_MH_CT,R18.BASE_MH_CT,R19.BASE_MH_CT,R20.BASE_MH_CT,R21.BASE_MH_CT,R22.BASE_MH_CT,R23.BASE_MH_CT,R24.BASE_MH_CT,R25.BASE_MH_CT) AS BASE_MH_CT
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.MH_HRA,R2.MH_HRA,R3.MH_HRA,R4.MH_HRA,R5.MH_HRA,R6.MH_HRA,R7.MH_HRA,R8.MH_HRA,R9.MH_HRA,R10.MH_HRA,R11.MH_HRA,R12.MH_HRA,R13.MH_HRA,R14.MH_HRA,R15.MH_HRA,R16.MH_HRA,R17.MH_HRA,R18.MH_HRA,R19.MH_HRA,R20.MH_HRA,R21.MH_HRA,R22.MH_HRA,R23.MH_HRA,R24.MH_HRA,R25.MH_HRA) AS MH_HRA
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.MH_ADMIN,R2.MH_ADMIN,R3.MH_ADMIN,R4.MH_ADMIN,R5.MH_ADMIN,R6.MH_ADMIN,R7.MH_ADMIN,R8.MH_ADMIN,R9.MH_ADMIN,R10.MH_ADMIN,R11.MH_ADMIN,R12.MH_ADMIN,R13.MH_ADMIN,R14.MH_ADMIN,R15.MH_ADMIN,R16.MH_ADMIN,R17.MH_ADMIN,R18.MH_ADMIN,R19.MH_ADMIN,R20.MH_ADMIN,R21.MH_ADMIN,R22.MH_ADMIN,R23.MH_ADMIN,R24.MH_ADMIN,R25.MH_ADMIN) AS MH_ADMIN
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.TOTAL_MH,R2.TOTAL_MH,R3.TOTAL_MH,R4.TOTAL_MH,R5.TOTAL_MH,R6.TOTAL_MH,R7.TOTAL_MH,R8.TOTAL_MH,R9.TOTAL_MH,R10.TOTAL_MH,R11.TOTAL_MH,R12.TOTAL_MH,R13.TOTAL_MH,R14.TOTAL_MH,R15.TOTAL_MH,R16.TOTAL_MH,R17.TOTAL_MH,R18.TOTAL_MH,R19.TOTAL_MH,R20.TOTAL_MH,R21.TOTAL_MH,R22.TOTAL_MH,R23.TOTAL_MH,R24.TOTAL_MH,R25.TOTAL_MH) AS TOTAL_MH
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.CCO_MH_ADMIN_CT,R2.CCO_MH_ADMIN_CT,R3.CCO_MH_ADMIN_CT,R4.CCO_MH_ADMIN_CT,R5.CCO_MH_ADMIN_CT,R6.CCO_MH_ADMIN_CT,R7.CCO_MH_ADMIN_CT,R8.CCO_MH_ADMIN_CT,R9.CCO_MH_ADMIN_CT,R10.CCO_MH_ADMIN_CT,R11.CCO_MH_ADMIN_CT,R12.CCO_MH_ADMIN_CT,R13.CCO_MH_ADMIN_CT,R14.CCO_MH_ADMIN_CT,R15.CCO_MH_ADMIN_CT,R16.CCO_MH_ADMIN_CT,R17.CCO_MH_ADMIN_CT,R18.CCO_MH_ADMIN_CT,R19.CCO_MH_ADMIN_CT,R20.CCO_MH_ADMIN_CT,R21.CCO_MH_ADMIN_CT,R22.CCO_MH_ADMIN_CT,R23.CCO_MH_ADMIN_CT,R24.CCO_MH_ADMIN_CT,R25.CCO_MH_ADMIN_CT) AS CCO_MH_ADMIN_CT
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.CCO_CD_ADMIN_CT,R2.CCO_CD_ADMIN_CT,R3.CCO_CD_ADMIN_CT,R4.CCO_CD_ADMIN_CT,R5.CCO_CD_ADMIN_CT,R6.CCO_CD_ADMIN_CT,R7.CCO_CD_ADMIN_CT,R8.CCO_CD_ADMIN_CT,R9.CCO_CD_ADMIN_CT,R10.CCO_CD_ADMIN_CT,R11.CCO_CD_ADMIN_CT,R12.CCO_CD_ADMIN_CT,R13.CCO_CD_ADMIN_CT,R14.CCO_CD_ADMIN_CT,R15.CCO_CD_ADMIN_CT,R16.CCO_CD_ADMIN_CT,R17.CCO_CD_ADMIN_CT,R18.CCO_CD_ADMIN_CT,R19.CCO_CD_ADMIN_CT,R20.CCO_CD_ADMIN_CT,R21.CCO_CD_ADMIN_CT,R22.CCO_CD_ADMIN_CT,R23.CCO_CD_ADMIN_CT,R24.CCO_CD_ADMIN_CT,R25.CCO_CD_ADMIN_CT) AS CCO_CD_ADMIN_CT
				
				,C.EXPOSURE *(COALESCE(R6.BASE_MH_CT,R7.BASE_MH_CT,R8.BASE_MH_CT,R9.BASE_MH_CT,R10.BASE_MH_CT,R11.BASE_MH_CT,R12.BASE_MH_CT,R13.BASE_MH_CT,R14.BASE_MH_CT,R15.BASE_MH_CT,R16.BASE_MH_CT,R17.BASE_MH_CT,R18.BASE_MH_CT,R19.BASE_MH_CT,R20.BASE_MH_CT,R21.BASE_MH_CT,R22.BASE_MH_CT,R23.BASE_MH_CT,R24.BASE_MH_CT,R25.BASE_MH_CT,0) + 
					COALESCE(R6.CCO_MH_ADMIN_CT,R7.CCO_MH_ADMIN_CT,R8.CCO_MH_ADMIN_CT,R9.CCO_MH_ADMIN_CT,R10.CCO_MH_ADMIN_CT,R11.CCO_MH_ADMIN_CT,R12.CCO_MH_ADMIN_CT,R13.CCO_MH_ADMIN_CT,R14.CCO_MH_ADMIN_CT,R15.CCO_MH_ADMIN_CT,R16.CCO_MH_ADMIN_CT,R17.CCO_MH_ADMIN_CT,R18.CCO_MH_ADMIN_CT,R19.CCO_MH_ADMIN_CT,R20.CCO_MH_ADMIN_CT,R21.CCO_MH_ADMIN_CT,R22.CCO_MH_ADMIN_CT,R23.CCO_MH_ADMIN_CT,R24.CCO_MH_ADMIN_CT,R25.CCO_MH_ADMIN_CT,0)) AS MH_CAP_CT
				
				,C.EXPOSURE *(COALESCE(R6.CHEM_DEP_CT,R7.CHEM_DEP_CT,R8.CHEM_DEP_CT,R9.CHEM_DEP_CT,R10.CHEM_DEP_CT,R11.CHEM_DEP_CT,R12.CHEM_DEP_CT,R13.CHEM_DEP_CT,R14.CHEM_DEP_CT,R15.CHEM_DEP_CT,R16.CHEM_DEP_CT,R17.CHEM_DEP_CT,R18.CHEM_DEP_CT,R19.CHEM_DEP_CT,R20.CHEM_DEP_CT,R21.CHEM_DEP_CT,R22.CHEM_DEP_CT,R23.CHEM_DEP_CT,R24.CHEM_DEP_CT,R25.CHEM_DEP_CT,0) + 
					COALESCE(R6.CCO_MH_ADMIN_CT,R7.CCO_MH_ADMIN_CT,R8.CCO_MH_ADMIN_CT,R9.CCO_MH_ADMIN_CT,R10.CCO_MH_ADMIN_CT,R11.CCO_MH_ADMIN_CT,R12.CCO_MH_ADMIN_CT,R13.CCO_MH_ADMIN_CT,R14.CCO_MH_ADMIN_CT,R15.CCO_MH_ADMIN_CT,R16.CCO_MH_ADMIN_CT,R17.CCO_MH_ADMIN_CT,R18.CCO_MH_ADMIN_CT,R19.CCO_MH_ADMIN_CT,R20.CCO_MH_ADMIN_CT,R21.CCO_MH_ADMIN_CT,R22.CCO_MH_ADMIN_CT,R23.CCO_MH_ADMIN_CT,R24.CCO_MH_ADMIN_CT,R25.CCO_MH_ADMIN_CT,0)) AS CD_CAP_CT
				
				,C.EXPOSURE *(COALESCE(R6.BASE_MH_CT,R7.BASE_MH_CT,R8.BASE_MH_CT,R9.BASE_MH_CT,R10.BASE_MH_CT,R11.BASE_MH_CT,R12.BASE_MH_CT,R13.BASE_MH_CT,R14.BASE_MH_CT,R15.BASE_MH_CT,R16.BASE_MH_CT,R17.BASE_MH_CT,R18.BASE_MH_CT,R19.BASE_MH_CT,R20.BASE_MH_CT,R21.BASE_MH_CT,R22.BASE_MH_CT,R23.BASE_MH_CT,R24.BASE_MH_CT,R25.BASE_MH_CT,0) + 
					COALESCE(R6.CCO_MH_ADMIN_CT,R7.CCO_MH_ADMIN_CT,R8.CCO_MH_ADMIN_CT,R9.CCO_MH_ADMIN_CT,R10.CCO_MH_ADMIN_CT,R11.CCO_MH_ADMIN_CT,R12.CCO_MH_ADMIN_CT,R13.CCO_MH_ADMIN_CT,R14.CCO_MH_ADMIN_CT,R15.CCO_MH_ADMIN_CT,R16.CCO_MH_ADMIN_CT,R17.CCO_MH_ADMIN_CT,R18.CCO_MH_ADMIN_CT,R19.CCO_MH_ADMIN_CT,R20.CCO_MH_ADMIN_CT,R21.CCO_MH_ADMIN_CT,R22.CCO_MH_ADMIN_CT,R23.CCO_MH_ADMIN_CT,R24.CCO_MH_ADMIN_CT,R25.CCO_MH_ADMIN_CT,0)) +
					C.EXPOSURE *(COALESCE(R6.CHEM_DEP_CT,R7.CHEM_DEP_CT,R8.CHEM_DEP_CT,R9.CHEM_DEP_CT,R10.CHEM_DEP_CT,R11.CHEM_DEP_CT,R12.CHEM_DEP_CT,R13.CHEM_DEP_CT,R14.CHEM_DEP_CT,R15.CHEM_DEP_CT,R16.CHEM_DEP_CT,R17.CHEM_DEP_CT,R18.CHEM_DEP_CT,R19.CHEM_DEP_CT,R20.CHEM_DEP_CT,R21.CHEM_DEP_CT,R22.CHEM_DEP_CT,R23.CHEM_DEP_CT,R24.CHEM_DEP_CT,R25.CHEM_DEP_CT,0) + 
					COALESCE(R6.CCO_CD_ADMIN_CT,R7.CCO_CD_ADMIN_CT,R8.CCO_CD_ADMIN_CT,R9.CCO_CD_ADMIN_CT,R10.CCO_CD_ADMIN_CT,R11.CCO_CD_ADMIN_CT,R12.CCO_CD_ADMIN_CT,R13.CCO_CD_ADMIN_CT,R14.CCO_CD_ADMIN_CT,R15.CCO_CD_ADMIN_CT,R16.CCO_CD_ADMIN_CT,R17.CCO_CD_ADMIN_CT,R18.CCO_CD_ADMIN_CT,R19.CCO_CD_ADMIN_CT,R20.CCO_CD_ADMIN_CT,R21.CCO_CD_ADMIN_CT,R22.CCO_CD_ADMIN_CT,R23.CCO_CD_ADMIN_CT,R24.CCO_CD_ADMIN_CT,R25.CCO_CD_ADMIN_CT,0)) AS MH_CD_CAP_CT
				
				,(C.EXPOSURE *(COALESCE(R6.BASE_MH_CT,R7.BASE_MH_CT,R8.BASE_MH_CT,R9.BASE_MH_CT,R10.BASE_MH_CT,R11.BASE_MH_CT,R12.BASE_MH_CT,R13.BASE_MH_CT,R14.BASE_MH_CT,R15.BASE_MH_CT,R16.BASE_MH_CT,R17.BASE_MH_CT,R18.BASE_MH_CT,R19.BASE_MH_CT,R20.BASE_MH_CT,R21.BASE_MH_CT,R22.BASE_MH_CT,R23.BASE_MH_CT,R24.BASE_MH_CT,R25.BASE_MH_CT,0) + 
					COALESCE(R6.CCO_MH_ADMIN_CT,R7.CCO_MH_ADMIN_CT,R8.CCO_MH_ADMIN_CT,R9.CCO_MH_ADMIN_CT,R10.CCO_MH_ADMIN_CT,R11.CCO_MH_ADMIN_CT,R12.CCO_MH_ADMIN_CT,R13.CCO_MH_ADMIN_CT,R14.CCO_MH_ADMIN_CT,R15.CCO_MH_ADMIN_CT,R16.CCO_MH_ADMIN_CT,R17.CCO_MH_ADMIN_CT,R18.CCO_MH_ADMIN_CT,R19.CCO_MH_ADMIN_CT,R20.CCO_MH_ADMIN_CT,R21.CCO_MH_ADMIN_CT,R22.CCO_MH_ADMIN_CT,R23.CCO_MH_ADMIN_CT,R24.CCO_MH_ADMIN_CT,R25.CCO_MH_ADMIN_CT,0)) +
					C.EXPOSURE *(COALESCE(R6.CHEM_DEP_CT,R7.CHEM_DEP_CT,R8.CHEM_DEP_CT,R9.CHEM_DEP_CT,R10.CHEM_DEP_CT,R11.CHEM_DEP_CT,R12.CHEM_DEP_CT,R13.CHEM_DEP_CT,R14.CHEM_DEP_CT,R15.CHEM_DEP_CT,R16.CHEM_DEP_CT,R17.CHEM_DEP_CT,R18.CHEM_DEP_CT,R19.CHEM_DEP_CT,R20.CHEM_DEP_CT,R21.CHEM_DEP_CT,R22.CHEM_DEP_CT,R23.CHEM_DEP_CT,R24.CHEM_DEP_CT,R25.CHEM_DEP_CT,0) +
					COALESCE(R6.CCO_CD_ADMIN_CT,R7.CCO_CD_ADMIN_CT,R8.CCO_CD_ADMIN_CT,R9.CCO_CD_ADMIN_CT,R10.CCO_CD_ADMIN_CT,R11.CCO_CD_ADMIN_CT,R12.CCO_CD_ADMIN_CT,R13.CCO_CD_ADMIN_CT,R14.CCO_CD_ADMIN_CT,R15.CCO_CD_ADMIN_CT,R16.CCO_CD_ADMIN_CT,R17.CCO_CD_ADMIN_CT,R18.CCO_CD_ADMIN_CT,R19.CCO_CD_ADMIN_CT,R20.CCO_CD_ADMIN_CT,R21.CCO_CD_ADMIN_CT,R22.CCO_CD_ADMIN_CT,R23.CCO_CD_ADMIN_CT,R24.CCO_CD_ADMIN_CT,R25.CCO_CD_ADMIN_CT,0))) * 
					COALESCE(H1.PREM_TAX_RATE,H2.PREM_TAX_RATE,0) AS MH_CD_PREM_TAX
				
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.CHEM_DEP_PD,R2.CHEM_DEP_PD,R3.CHEM_DEP_PD,R4.CHEM_DEP_PD,R5.CHEM_DEP_PD,R6.CHEM_DEP_PD,R7.CHEM_DEP_PD,R8.CHEM_DEP_PD,R9.CHEM_DEP_PD,R10.CHEM_DEP_PD,R11.CHEM_DEP_PD,R12.CHEM_DEP_PD,R13.CHEM_DEP_PD,R14.CHEM_DEP_PD,R15.CHEM_DEP_PD,R16.CHEM_DEP_PD,R17.CHEM_DEP_PD,R18.CHEM_DEP_PD,R19.CHEM_DEP_PD,R20.CHEM_DEP_PD,R21.CHEM_DEP_PD,R22.CHEM_DEP_PD,R23.CHEM_DEP_PD,R24.CHEM_DEP_PD,R25.CHEM_DEP_PD) AS CHEM_DEP_PD
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.BASE_MH_PD,R2.BASE_MH_PD,R3.BASE_MH_PD,R4.BASE_MH_PD,R5.BASE_MH_PD,R6.BASE_MH_PD,R7.BASE_MH_PD,R8.BASE_MH_PD,R9.BASE_MH_PD,R10.BASE_MH_PD,R11.BASE_MH_PD,R12.BASE_MH_PD,R13.BASE_MH_PD,R14.BASE_MH_PD,R15.BASE_MH_PD,R16.BASE_MH_PD,R17.BASE_MH_PD,R18.BASE_MH_PD,R19.BASE_MH_PD,R20.BASE_MH_PD,R21.BASE_MH_PD,R22.BASE_MH_PD,R23.BASE_MH_PD,R24.BASE_MH_PD,R25.BASE_MH_PD) AS BASE_MH_PD
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.CCO_CD_ADMIN_PD,R2.CCO_CD_ADMIN_PD,R3.CCO_CD_ADMIN_PD,R4.CCO_CD_ADMIN_PD,R5.CCO_CD_ADMIN_PD,R6.CCO_CD_ADMIN_PD,R7.CCO_CD_ADMIN_PD,R8.CCO_CD_ADMIN_PD,R9.CCO_CD_ADMIN_PD,R10.CCO_CD_ADMIN_PD,R11.CCO_CD_ADMIN_PD,R12.CCO_CD_ADMIN_PD,R13.CCO_CD_ADMIN_PD,R14.CCO_CD_ADMIN_PD,R15.CCO_CD_ADMIN_PD,R16.CCO_CD_ADMIN_PD,R17.CCO_CD_ADMIN_PD,R18.CCO_CD_ADMIN_PD,R19.CCO_CD_ADMIN_PD,R20.CCO_CD_ADMIN_PD,R21.CCO_CD_ADMIN_PD,R22.CCO_CD_ADMIN_PD,R23.CCO_CD_ADMIN_PD,R24.CCO_CD_ADMIN_PD,R25.CCO_CD_ADMIN_PD) AS CCO_CD_ADMIN_PD
				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.CCO_MH_ADMIN_PD,R2.CCO_MH_ADMIN_PD,R3.CCO_MH_ADMIN_PD,R4.CCO_MH_ADMIN_PD,R5.CCO_MH_ADMIN_PD,R6.CCO_MH_ADMIN_PD,R7.CCO_MH_ADMIN_PD,R8.CCO_MH_ADMIN_PD,R9.CCO_MH_ADMIN_PD,R10.CCO_MH_ADMIN_PD,R11.CCO_MH_ADMIN_PD,R12.CCO_MH_ADMIN_PD,R13.CCO_MH_ADMIN_PD,R14.CCO_MH_ADMIN_PD,R15.CCO_MH_ADMIN_PD,R16.CCO_MH_ADMIN_PD,R17.CCO_MH_ADMIN_PD,R18.CCO_MH_ADMIN_PD,R19.CCO_MH_ADMIN_PD,R20.CCO_MH_ADMIN_PD,R21.CCO_MH_ADMIN_PD,R22.CCO_MH_ADMIN_PD,R23.CCO_MH_ADMIN_PD,R24.CCO_MH_ADMIN_PD,R25.CCO_MH_ADMIN_PD) AS CCO_MH_ADMIN_PD
				,ROUND((CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.PERFORM_WTHLD,R2.PERFORM_WTHLD,R3.PERFORM_WTHLD,R4.PERFORM_WTHLD,R5.PERFORM_WTHLD,R6.PERFORM_WTHLD,R7.PERFORM_WTHLD,R8.PERFORM_WTHLD,R9.PERFORM_WTHLD,R10.PERFORM_WTHLD,R11.PERFORM_WTHLD,R12.PERFORM_WTHLD,R13.PERFORM_WTHLD,R14.PERFORM_WTHLD,R15.PERFORM_WTHLD,R16.PERFORM_WTHLD,R17.PERFORM_WTHLD,R18.PERFORM_WTHLD,R19.PERFORM_WTHLD,R20.PERFORM_WTHLD,R21.PERFORM_WTHLD,R22.PERFORM_WTHLD,R23.PERFORM_WTHLD,R24.PERFORM_WTHLD,R25.PERFORM_WTHLD),2) AS PERFORM_WTHLD

				,C.EXPOSURE *(COALESCE(R6.BASE_MH_PD,R7.BASE_MH_PD,R8.BASE_MH_PD,R9.BASE_MH_PD,R10.BASE_MH_PD,R11.BASE_MH_PD,R12.BASE_MH_PD,R13.BASE_MH_PD,R14.BASE_MH_PD,R15.BASE_MH_PD,R16.BASE_MH_PD,R17.BASE_MH_PD,R18.BASE_MH_PD,R19.BASE_MH_PD,R20.BASE_MH_PD,R21.BASE_MH_PD,R22.BASE_MH_PD,R23.BASE_MH_PD,R24.BASE_MH_PD,R25.BASE_MH_PD,0) + 
					COALESCE(R6.CCO_MH_ADMIN_PD,R7.CCO_MH_ADMIN_PD,R8.CCO_MH_ADMIN_PD,R9.CCO_MH_ADMIN_PD,R10.CCO_MH_ADMIN_PD,R11.CCO_MH_ADMIN_PD,R12.CCO_MH_ADMIN_PD,R13.CCO_MH_ADMIN_PD,R14.CCO_MH_ADMIN_PD,R15.CCO_MH_ADMIN_PD,R16.CCO_MH_ADMIN_PD,R17.CCO_MH_ADMIN_PD,R18.CCO_MH_ADMIN_PD,R19.CCO_MH_ADMIN_PD,R20.CCO_MH_ADMIN_PD,R21.CCO_MH_ADMIN_PD,R22.CCO_MH_ADMIN_PD,R23.CCO_MH_ADMIN_PD,R24.CCO_MH_ADMIN_PD,R25.CCO_MH_ADMIN_PD,0)) AS MH_CAP_PD

				,C.EXPOSURE *(COALESCE(R6.CHEM_DEP_PD,R7.CHEM_DEP_PD,R8.CHEM_DEP_PD,R9.CHEM_DEP_PD,R10.CHEM_DEP_PD,R11.CHEM_DEP_PD,R12.CHEM_DEP_PD,R13.CHEM_DEP_PD,R14.CHEM_DEP_PD,R15.CHEM_DEP_PD,R16.CHEM_DEP_PD,R17.CHEM_DEP_PD,R18.CHEM_DEP_PD,R19.CHEM_DEP_PD,R20.CHEM_DEP_PD,R21.CHEM_DEP_PD,R22.CHEM_DEP_PD,R23.CHEM_DEP_PD,R24.CHEM_DEP_PD,R25.CHEM_DEP_PD,0) + 
					COALESCE(R6.CCO_CD_ADMIN_PD,R7.CCO_CD_ADMIN_PD,R8.CCO_CD_ADMIN_PD,R9.CCO_CD_ADMIN_PD,R10.CCO_CD_ADMIN_PD,R11.CCO_CD_ADMIN_PD,R12.CCO_CD_ADMIN_PD,R13.CCO_CD_ADMIN_PD,R14.CCO_CD_ADMIN_PD,R15.CCO_CD_ADMIN_PD,R16.CCO_CD_ADMIN_PD,R17.CCO_CD_ADMIN_PD,R18.CCO_CD_ADMIN_PD,R19.CCO_CD_ADMIN_PD,R20.CCO_CD_ADMIN_PD,R21.CCO_CD_ADMIN_PD,R22.CCO_CD_ADMIN_PD,R23.CCO_CD_ADMIN_PD,R24.CCO_CD_ADMIN_PD,R25.CCO_CD_ADMIN_PD,0)) AS CD_CAP_PD

				,C.EXPOSURE *(COALESCE(R6.BASE_MH_PD,R7.BASE_MH_PD,R8.BASE_MH_PD,R9.BASE_MH_PD,R10.BASE_MH_PD,R11.BASE_MH_PD,R12.BASE_MH_PD,R13.BASE_MH_PD,R14.BASE_MH_PD,R15.BASE_MH_PD,R16.BASE_MH_PD,R17.BASE_MH_PD,R18.BASE_MH_PD,R19.BASE_MH_PD,R20.BASE_MH_PD,R21.BASE_MH_PD,R22.BASE_MH_PD,R23.BASE_MH_PD,R24.BASE_MH_PD,R25.BASE_MH_PD,0) + 
					COALESCE(R6.CCO_MH_ADMIN_PD,R7.CCO_MH_ADMIN_PD,R8.CCO_MH_ADMIN_PD,R9.CCO_MH_ADMIN_PD,R10.CCO_MH_ADMIN_PD,R11.CCO_MH_ADMIN_PD,R12.CCO_MH_ADMIN_PD,R13.CCO_MH_ADMIN_PD,R14.CCO_MH_ADMIN_PD,R15.CCO_MH_ADMIN_PD,R16.CCO_MH_ADMIN_PD,R17.CCO_MH_ADMIN_PD,R18.CCO_MH_ADMIN_PD,R19.CCO_MH_ADMIN_PD,R20.CCO_MH_ADMIN_PD,R21.CCO_MH_ADMIN_PD,R22.CCO_MH_ADMIN_PD,R23.CCO_MH_ADMIN_PD,R24.CCO_MH_ADMIN_PD,R25.CCO_MH_ADMIN_PD,0)) +
					C.EXPOSURE *(COALESCE(R6.CHEM_DEP_PD,R7.CHEM_DEP_PD,R8.CHEM_DEP_PD,R9.CHEM_DEP_PD,R10.CHEM_DEP_PD,R11.CHEM_DEP_PD,R12.CHEM_DEP_PD,R13.CHEM_DEP_PD,R14.CHEM_DEP_PD,R15.CHEM_DEP_PD,R16.CHEM_DEP_PD,R17.CHEM_DEP_PD,R18.CHEM_DEP_PD,R19.CHEM_DEP_PD,R20.CHEM_DEP_PD,R21.CHEM_DEP_PD,R22.CHEM_DEP_PD,R23.CHEM_DEP_PD,R24.CHEM_DEP_PD,R25.CHEM_DEP_PD,0) + 
					COALESCE(R6.CCO_CD_ADMIN_PD,R7.CCO_CD_ADMIN_PD,R8.CCO_CD_ADMIN_PD,R9.CCO_CD_ADMIN_PD,R10.CCO_CD_ADMIN_PD,R11.CCO_CD_ADMIN_PD,R12.CCO_CD_ADMIN_PD,R13.CCO_CD_ADMIN_PD,R14.CCO_CD_ADMIN_PD,R15.CCO_CD_ADMIN_PD,R16.CCO_CD_ADMIN_PD,R17.CCO_CD_ADMIN_PD,R18.CCO_CD_ADMIN_PD,R19.CCO_CD_ADMIN_PD,R20.CCO_CD_ADMIN_PD,R21.CCO_CD_ADMIN_PD,R22.CCO_CD_ADMIN_PD,R23.CCO_CD_ADMIN_PD,R24.CCO_CD_ADMIN_PD,R25.CCO_CD_ADMIN_PD,0)) AS MH_CD_CAP_PD

				,ROUND(C.EXPOSURE * (COALESCE(H1.AOD_PMPM,H2.AOD_PMPM,0)),2) AS AOD_PMPM

				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
					COALESCE(R1.ABA_BASE_RATE,R2.ABA_BASE_RATE,R3.ABA_BASE_RATE,R4.ABA_BASE_RATE,R5.ABA_BASE_RATE,R6.ABA_BASE_RATE,R7.ABA_BASE_RATE,R8.ABA_BASE_RATE,R9.ABA_BASE_RATE,R10.ABA_BASE_RATE,R11.ABA_BASE_RATE,R12.ABA_BASE_RATE,R13.ABA_BASE_RATE,R14.ABA_BASE_RATE,R15.ABA_BASE_RATE,R16.ABA_BASE_RATE,R17.ABA_BASE_RATE,R18.ABA_BASE_RATE,R19.ABA_BASE_RATE,R20.ABA_BASE_RATE,R21.ABA_BASE_RATE,R22.ABA_BASE_RATE,R23.ABA_BASE_RATE,R24.ABA_BASE_RATE,R25.ABA_BASE_RATE) AS ABA_BASE_RATE

				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
				COALESCE(R1.ABA_ADMIN,R2.ABA_ADMIN,R3.ABA_ADMIN,R4.ABA_ADMIN,R5.ABA_ADMIN,R6.ABA_ADMIN,R7.ABA_ADMIN,R8.ABA_ADMIN,R9.ABA_ADMIN,R10.ABA_ADMIN,R11.ABA_ADMIN,R12.ABA_ADMIN,R13.ABA_ADMIN,R14.ABA_ADMIN,R15.ABA_ADMIN,R16.ABA_ADMIN,R17.ABA_ADMIN,R18.ABA_ADMIN,R19.ABA_ADMIN,R20.ABA_ADMIN,R21.ABA_ADMIN,R22.ABA_ADMIN,R23.ABA_ADMIN,R24.ABA_ADMIN,R25.ABA_ADMIN) AS ABA_ADMIN

				,(CASE WHEN C.EXPOSURE < 0 THEN -1 ELSE 1 END)*
				COALESCE(R1.MCT,R2.MCT,R3.MCT,R4.MCT,R5.MCT,R6.MCT,R7.MCT,R8.MCT,R9.MCT,R10.MCT,R11.MCT,R12.MCT,R13.MCT,R14.MCT,R15.MCT,R16.MCT,R17.MCT,R18.MCT,R19.MCT,R20.MCT,R21.MCT,R22.MCT,R23.MCT,R24.MCT,R25.MCT) AS MCT
				--QIM_WithholdPercentage
				,COALESCE(R1.QIM_WithholdPercentage,R2.QIM_WithholdPercentage,R3.QIM_WithholdPercentage,R4.QIM_WithholdPercentage,R5.QIM_WithholdPercentage,R6.QIM_WithholdPercentage,R7.QIM_WithholdPercentage,R8.QIM_WithholdPercentage,R9.QIM_WithholdPercentage,R10.QIM_WithholdPercentage,R11.QIM_WithholdPercentage,R12.QIM_WithholdPercentage,R13.QIM_WithholdPercentage,R14.QIM_WithholdPercentage,R15.QIM_WithholdPercentage,R16.QIM_WithholdPercentage,R17.QIM_WithholdPercentage,R18.QIM_WithholdPercentage,R19.QIM_WithholdPercentage,R20.QIM_WithholdPercentage,R21.QIM_WithholdPercentage,R22.QIM_WithholdPercentage,R23.QIM_WithholdPercentage,R24.QIM_WithholdPercentage,R25.QIM_WithholdPercentage) as QIM_WithholdPercentage
				--QIM WIthhold Amount
			
				--Premium - Minus QIM Withhold Amount



	FROM		#COMBINED AS C LEFT JOIN
					(													
					SELECT		*										--FCHP PHYSICAL FOR DESCHUTES COUNTY - 2009 & 2010
					FROM		#RATE_TABLE
					WHERE		SRC IN ('FCHP_PHY_DES','FCHP_MAT_DES','FCHP_GP_NDE_DES')
					) AS R1 ON C.RATE_CAT = R1.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R1.START_DT AND R1.END_DT
						   AND C.SRC LIKE 'FCHP%'
						   AND C.COUNTY = 'Deschutes' LEFT JOIN
					(
					SELECT		*										--FCHP PHYSICAL FOR COUNTIES OTHER THAN DESCHUTES - 2009 & 2010
					FROM		#RATE_TABLE
					WHERE		SRC IN ('FCHP_PHY_OTH','FCHP_MAT_OTH','FCHP_GP_NDE_OTH')
					) AS R2 ON C.RATE_CAT = R2.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R2.START_DT AND R2.END_DT
						   AND C.SRC LIKE 'FCHP%'
						   AND C.COUNTY <> 'Deschutes' LEFT JOIN
					(
					SELECT		*										--FCHP PHYSICAL FOR ALL COUNTIES - 2011 THROUGH OCT 2012
					FROM		#RATE_TABLE
					WHERE		SRC IN ('FCHP_PHY','FCHP_MAT','FCHP_GP_NDE')
					) AS R3 ON C.RATE_CAT = R3.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R3.START_DT AND R3.END_DT
						   AND C.SRC LIKE 'FCHP%' LEFT JOIN
					(
					SELECT		*										--FCHP MENTAL HEALTH - 2011 THROUGH JULY 2012
					FROM		#RATE_TABLE
					WHERE		SRC IN ('FCHP_MHO')
					) AS R4 ON C.RATE_CAT = R4.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R4.START_DT AND R4.END_DT
						   AND C.SRC = 'MHO' LEFT JOIN
					(
					SELECT		*										--MHO ASO - AUGUST 2012 THROUGH OCTOBER 2012
					FROM		#RATE_TABLE
					WHERE		SRC IN ('MHO_ASO')
					) AS R5 ON C.RATE_CAT = R5.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R5.START_DT AND R5.END_DT
						   AND C.SRC = 'MHO_ASO' LEFT JOIN
					(
					SELECT		*										--CCO CENTRAL OREGON - EFFECTIVE AUGUST 2012
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_CENT','CCO_MAT_CENT','CCO_GP_CENT_NDE','CCO_SNRG_CENT')
					) AS R6 ON C.RATE_CAT = R6.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R6.START_DT AND R6.END_DT
						   AND C.SRC LIKE 'CCO%'
						   AND C.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath') LEFT JOIN
					(
					SELECT		*										--CCO GORGE - EFFECTIVE NOVEMBER 2012
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_GORG','CCO_MAT_GORG','CCO_GP_GORG_NDE','CCO_SNRG_GORG')
					) AS R7 ON C.RATE_CAT = R7.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R7.START_DT AND R7.END_DT
						   AND C.SRC LIKE 'CCO%'
						   AND C.COUNTY IN ('Hood River','Wasco') LEFT JOIN
					(
					SELECT		*										--CCOA CENTRAL OREGON - EFFECTIVE JULY 2014
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_CENTA','CCO_SNRG_CENTA')
					) AS R8 ON C.RATE_CAT = R8.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R8.START_DT AND R8.END_DT
						   AND C.SRC LIKE 'CCO%'
						   AND C.PHP LIKE 'A%'
						   AND C.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath') LEFT JOIN
					(
					SELECT		*										--CCOA GORGE - EFFECTIVE JULY 2014
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_GORGA','CCO_SNRG_GORGA')
					) AS R9 ON C.RATE_CAT = R9.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R9.START_DT AND R9.END_DT
						   AND C.SRC LIKE 'CCO%'
						   AND C.PHP LIKE 'A%'
						   AND C.COUNTY IN ('Hood River','Wasco') LEFT JOIN
					(
					SELECT		*										--CCOB CENTRAL OREGON - EFFECTIVE JULY 2014
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_CENTB','CCO_SNRG_CENTB')
					) AS R10 ON C.RATE_CAT = R10.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R10.START_DT AND R10.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'E%'
							AND C.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath') 
					LEFT JOIN
					(
					SELECT		*										--CCOB GORGE - EFFECTIVE JULY 2014
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_GORGB','CCO_SNRG_GORGB')
					) AS R11 ON C.RATE_CAT = R11.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R11.START_DT AND R11.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'E%'
							AND C.COUNTY IN ('Hood River','Wasco')
							
					LEFT JOIN
					(
					SELECT		*										--CCOA LANE - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_LANEA','CCO_SNRG_LANEA')
					) AS R12 ON C.RATE_CAT = R12.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R12.START_DT AND R12.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'A%'
							AND C.COUNTY IN ('Lane')

					LEFT JOIN
					(
					SELECT		*										--CCOB LANE - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_LANEB','CCO_SNRG_LANEB')
					) AS R13 ON C.RATE_CAT = R13.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R13.START_DT AND R13.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'E%'
							AND C.COUNTY IN ('Lane')


					LEFT JOIN
					(
					SELECT		*										--CCOA MARION-POLK - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_MARIA','CCO_SNRG_MARIA')
					) AS R14 ON C.RATE_CAT = R14.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R14.START_DT AND R14.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'A%'
							AND C.COUNTY IN ('Marion','Polk')
					
					LEFT JOIN
					(
					SELECT		*										--CCOB MARION-POLK - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_MARIB','CCO_SNRG_MARIB')
					) AS R15 ON C.RATE_CAT = R15.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R15.START_DT AND R15.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'E%'
							AND C.COUNTY IN ('Marion','Polk')


					LEFT JOIN
					(
					SELECT		*										--CCO LANE - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_MAT_LANE','CCO_GP_LANE_NDE')
					) AS R16 ON C.RATE_CAT = R16.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R16.START_DT AND R16.END_DT
						   AND C.SRC LIKE 'CCO%'
						   AND C.COUNTY IN ('Lane')

					LEFT JOIN
					(
					SELECT		*										--CCO MARION-POLK - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_MAT_MARI','CCO_GP_MARI_NDE')
					) AS R17 ON C.RATE_CAT = R17.RATE_GRP
						   AND C.BEGIN_DATE BETWEEN R17.START_DT AND R17.END_DT
						   AND C.SRC LIKE 'CCO%'
						   AND C.COUNTY IN ('Marion','Polk')

					LEFT JOIN
					(
					SELECT		*										--CCOE LANE - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_LANEE')
					) AS R18 ON C.RATE_CAT = R18.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R18.START_DT AND R18.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'J%'
							AND C.COUNTY IN ('Lane')


					LEFT JOIN
					(
					SELECT		*										--CCOE MARION-POLK - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_MARIE')
					) AS R19 ON C.RATE_CAT = R19.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R19.START_DT AND R19.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'J%'
							AND C.COUNTY IN ('Marion','Polk')
					
					LEFT JOIN
					(
					SELECT		*										--CCOE Central Oregon - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_CENTE','CCO_SNRG_CENTE')
					) AS R24 ON C.RATE_CAT = R24.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R24.START_DT AND R24.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'J%'
							AND C.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath') 

					LEFT JOIN
					(
					SELECT		*										--CCOE Gorge - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_GORGE','CCO_SNRG_GORGE')
					) AS R25 ON C.RATE_CAT = R25.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R25.START_DT AND R25.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'J%'
							AND C.COUNTY IN ('Hood River','Wasco')


					LEFT JOIN
					(
					SELECT		*										--CCOG LANE - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_LANEG')
					) AS R20 ON C.RATE_CAT = R20.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R20.START_DT AND R20.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'N%'
							AND C.COUNTY IN ('Lane')


					LEFT JOIN
					(
					SELECT		*										--CCOG MARION-POLK - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_MARIG')
					) AS R21 ON C.RATE_CAT = R21.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R21.START_DT AND R21.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'N%'
							AND C.COUNTY IN ('Marion','Polk')

					LEFT JOIN
					(
					SELECT		*										--CCOG Central Oregon - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_CENTG','CCO_SNRG_CENTG')
					) AS R22 ON C.RATE_CAT = R22.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R22.START_DT AND R22.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'N%'
							AND C.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath') 

					LEFT JOIN
					(
					SELECT		*										--CCOG Gorge - EFFECTIVE 1/1/2020
					FROM		#RATE_TABLE
					WHERE		SRC IN ('CCO_GORGG','CCO_SNRG_GORGG')
					) AS R23 ON C.RATE_CAT = R23.RATE_GRP
							AND C.BEGIN_DATE BETWEEN R23.START_DT AND R23.END_DT
							AND C.SRC LIKE 'CCO%'
							AND C.PHP LIKE 'N%'
							AND C.COUNTY IN ('Hood River','Wasco')


					LEFT JOIN
					(
					SELECT		*
					FROM		#HOLDBACKS
					WHERE		SRC = 'CCO_CENT'
					) AS H1 ON C.BEGIN_DATE BETWEEN H1.START_DT AND H1.END_DT
						   AND C.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath') LEFT JOIN
					(
					SELECT		*
					FROM		#HOLDBACKS
					WHERE		SRC = 'CCO_GORG'
					) AS H2 ON C.BEGIN_DATE BETWEEN H2.START_DT AND H2.END_DT
						   AND C.COUNTY IN ('Hood River','Wasco')

	create clustered index IX01_SUMMARY1 on #SUMMARY1
	(
		[SRC] 
		,[YEARMONTH]
		,[COUNTY] 
		,[EXPOSURE]
		
	)
	--##################################################################
	--#CALCULATE HOLDBACKS ON A PAID PMPM BASIS                        #
	--##################################################################	

	CREATE TABLE #PAID_BASIS_HOLDBACKS
	(
		YEARMONTH_PD varchar(6)
		,CENT_ADMIN_HLDBCK_PAID_PMPM float
		,CENT_HIGH_HLDBCK_PAID_PMPM float
		,CENT_LOW_HLDBCK_PAID_PMPM float
		,CENT_AOD_PPAY_PAID_PMPM float
		,CENT_PERF_WTHLD_PAID_PMPM float
		,GORG_ADMIN_HLDBCK_PAID_PMPM float
		,GORG_HIGH_HLDBCK_PAID_PMPM float
		,GORG_LOW_HLDBCK_PAID_PMPM float
		,GORG_AOD_PPAY_PAID_PMPM float
	)

	INSERT INTO #PAID_BASIS_HOLDBACKS
	SELECT		T.YEARMONTH_PD
				,COALESCE(C.ADMIN_BUDGET / NULLIF(T.PD_CENT_EXP,0),0) AS CENT_ADMIN_HLDBCK_PAID_PMPM
				,COALESCE(C.HIGH_BUDGET / NULLIF(T.PD_CENT_EXP,0),0) AS CENT_HIGH_HLDBCK_PAID_PMPM
				,COALESCE(C.LOW_BUDGET / NULLIF(T.PD_CENT_EXP,0),0) AS CENT_LOW_HLDBCK_PAID_PMPM
				,COALESCE(C.AOD_PREPAY / NULLIF(T.PD_CENT_EXP,0),0) AS CENT_AOD_PPAY_PAID_PMPM
				,COALESCE(C.CO_PERF_WTHLD / NULLIF(T.PD_CENT_EXP,0),0) AS CENT_PERF_WTHLD_PAID_PMPM
				,COALESCE(G.ADMIN_BUDGET / NULLIF(T.PD_GORG_EXP,0),0) AS GORG_ADMIN_HLDBCK_PAID_PMPM
				,COALESCE(G.HIGH_BUDGET / NULLIF(T.PD_GORG_EXP,0),0) AS GORG_HIGH_HLDBCK_PAID_PMPM
				,COALESCE(G.LOW_BUDGET / NULLIF(T.PD_GORG_EXP,0),0) AS GORG_LOW_HLDBCK_PAID_PMPM
				,COALESCE(G.AOD_PREPAY / NULLIF(T.PD_GORG_EXP,0),0) AS GORG_AOD_PPAY_PAID_PMPM
	FROM		(
				SELECT		YEARMONTH_PD
							,SUM(CASE WHEN COUNTY IN ('Crook','Deschutes','Jefferson','Klamath') THEN EXPOSURE ELSE 0 END) AS PD_CENT_EXP
							,SUM(CASE WHEN COUNTY IN ('Hood River','Wasco') THEN EXPOSURE ELSE 0 END) AS PD_GORG_EXP
				FROM		#SUMMARY1
				WHERE		SRC IN ('CCO_PHY')
				GROUP BY	YEARMONTH_PD
				) AS T LEFT JOIN
				(
				SELECT		*
				FROM		#HOLDBACKS
				WHERE		SRC = 'CCO_CENT'
				) AS C ON CONVERT(DATETIME,T.YEARMONTH_PD + '01') BETWEEN C.START_DT AND C.END_DT LEFT JOIN
				(
				SELECT		*
				FROM		#HOLDBACKS
				WHERE		SRC = 'CCO_GORG'
				) AS G ON CONVERT(DATETIME,T.YEARMONTH_PD + '01') BETWEEN G.START_DT AND G.END_DT
			

	--##################################################################
	--#CALCULATE HOLDBACKS ON AN INCURRED PMPM BASIS                   #
	--##################################################################	

	CREATE TABLE #INCURRED_BASIS_HOLDBACKS
	(
		YEARMONTH varchar(6)
		,CENT_ADMIN_HLDBCK_INC_PMPM float
		,CENT_HIGH_HLDBCK_INC_PMPM float
		,CENT_LOW_HLDBCK_INC_PMPM float
		,CENT_AOD_PPAY_INC_PMPM float
		,CENT_PERF_WTHLD_INC_PMPM float
		,GORG_ADMIN_HLDBCK_INC_PMPM float
		,GORG_HIGH_HLDBCK_INC_PMPM float
		,GORG_LOW_HLDBCK_INC_PMPM float
		,GORG_AOD_PPAY_INC_PMPM float
	)

	INSERT INTO #INCURRED_BASIS_HOLDBACKS
	SELECT		T.YEARMONTH
				,COALESCE(C.ADMIN_BUDGET / NULLIF(T.INC_CENT_EXP,0),0) AS CENT_ADMIN_HLDBCK_INC_PMPM
				,COALESCE(C.HIGH_BUDGET / NULLIF(T.INC_CENT_EXP,0),0) AS CENT_HIGH_HLDBCK_INC_PMPM
				,COALESCE(C.LOW_BUDGET / NULLIF(T.INC_CENT_EXP,0),0) AS CENT_LOW_HLDBCK_INC_PMPM
				,COALESCE(C.AOD_PREPAY / NULLIF(T.INC_CENT_EXP,0),0) AS CENT_AOD_PPAY_INC_PMPM
				,COALESCE(C.CO_PERF_WTHLD / NULLIF(T.INC_CENT_EXP,0),0) AS CENT_PERF_WTHLD_INC_PMPM
				,COALESCE(G.ADMIN_BUDGET / NULLIF(T.INC_GORG_EXP,0),0) AS GORG_ADMIN_HLDBCK_INC_PMPM
				,COALESCE(G.HIGH_BUDGET / NULLIF(T.INC_GORG_EXP,0),0) AS GORG_HIGH_HLDBCK_INC_PMPM
				,COALESCE(G.LOW_BUDGET / NULLIF(T.INC_GORG_EXP,0),0) AS GORG_LOW_HLDBCK_INC_PMPM
				,COALESCE(G.AOD_PREPAY / NULLIF(T.INC_GORG_EXP,0),0) AS GORG_AOD_PPAY_INC_PMPM
	FROM		(
				SELECT		YEARMONTH
							,SUM(CASE WHEN COUNTY IN ('Crook','Deschutes','Jefferson','Klamath') THEN EXPOSURE ELSE 0 END) AS INC_CENT_EXP
							,SUM(CASE WHEN COUNTY IN ('Hood River','Wasco') THEN EXPOSURE ELSE 0 END) AS INC_GORG_EXP
				FROM		#SUMMARY1
				WHERE		SRC IN ('CCO_PHY')
				GROUP BY	YEARMONTH
				) AS T LEFT JOIN
				(
				SELECT		*
				FROM		#HOLDBACKS
				WHERE		SRC = 'CCO_CENT'
				) AS C ON CONVERT(DATETIME,T.YEARMONTH + '01') BETWEEN C.START_DT AND C.END_DT LEFT JOIN
				(
				SELECT		*
				FROM		#HOLDBACKS
				WHERE		SRC = 'CCO_GORG'
				) AS G ON CONVERT(DATETIME,T.YEARMONTH + '01') BETWEEN G.START_DT AND G.END_DT
			



	--**********************************************************************************************************
	--**********************************************************************************************************
	--##################################################################
	--#CONSTRUCT THE FINAL 820 PROCESSED TABLE TO BE IMPORTED TO HPXR  #
	--#BY COMBINING ALL 820 DATA, INCLUDING HOLDBACKS, AND APPLYING    #
	--#NECESSARY FINAL LOGIC.										   #
	--##################################################################

	SELECT		S.SRC
				,S.OMAP_ID
				,S.YEARMONTH_PD
				,S.YEARMONTH
				,S.CHECK_DATE
				,S.CHECK_NUMBER
				,S.BEGIN_DATE
				,S.END_DATE
				,S.RECEIVER_NAME
				,S.RATE_CAT
				,S.RATE_CAT_DESC
				,S.SNRG_RATE_CAT
				,S.SNRG_RATE_CAT_DESC
				,S.PERC
				,S.PHP
				,S.COUNTY
				,S.FIPS
				,S.PCPCH
				,S.PREMIUM
				,S.EXPOSURE
				,S.BASE_RATE
				,S.GME
				,S.HRA
				,S.HAA
				,S.CCO_HAA
				,S.HIF
				,S.TOTAL_ADMIN
				,S.TOTAL_SRVCS
				,S.DENTAL
				,S.DENTAL_ADMIN
				,S.NEMT
				,S.CHEM_DEP_CT
				,S.AOD
				,COALESCE(CASE WHEN S.AOD_PMPM <> 0
					  THEN S.AOD_PMPM
					  WHEN S.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath')
					  THEN SIGN(S.EXPOSURE)*P.CENT_AOD_PPAY_PAID_PMPM
					  WHEN S.COUNTY IN ('Hood River','Wasco')
					  THEN SIGN(S.EXPOSURE)*P.GORG_AOD_PPAY_PAID_PMPM
					  ELSE 0
				END,0) AS AOD_PREPAY_PD
				,COALESCE(CASE WHEN S.AOD_PMPM <> 0
					  THEN S.AOD_PMPM
					  WHEN S.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath')
					  THEN SIGN(S.EXPOSURE)*I.CENT_AOD_PPAY_INC_PMPM
					  WHEN S.COUNTY IN ('Hood River','Wasco')
					  THEN SIGN(S.EXPOSURE)*I.GORG_AOD_PPAY_INC_PMPM
					  ELSE 0
				END,0) AS AOD_PREPAY_INC
				,S.TOTAL_HRA
				,S.BASE_MH_CT
				,S.MH_HRA
				,S.MH_ADMIN
				,S.TOTAL_MH
				,S.CCO_MH_ADMIN_CT
				,S.CCO_CD_ADMIN_CT
				,S.MH_CAP_CT
				,S.CD_CAP_CT
				,S.MH_CD_CAP_CT
				,S.MH_CD_PREM_TAX
				,S.CHEM_DEP_PD
				,S.BASE_MH_PD
				,S.CCO_CD_ADMIN_PD
				,S.CCO_MH_ADMIN_PD
				,COALESCE(CASE WHEN S.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath')
					  THEN S.EXPOSURE * P.CENT_PERF_WTHLD_PAID_PMPM
					  ELSE ABS(S.EXPOSURE) * S.PERFORM_WTHLD
				END,0) AS PERFORM_WTHLD
				,S.MH_CAP_PD
				,S.CD_CAP_PD
				,S.MH_CD_CAP_PD
				,S.EXPOSURE *
				COALESCE(CASE WHEN S.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath')
					  THEN P.CENT_ADMIN_HLDBCK_PAID_PMPM
					  WHEN S.COUNTY IN ('Hood River','Wasco')
					  THEN P.GORG_ADMIN_HLDBCK_PAID_PMPM
					  ELSE 0
				END,0) AS ADMIN_HLDBCK_PAID_BASIS
				,S.EXPOSURE *
				COALESCE(CASE WHEN S.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath')
					  THEN P.CENT_HIGH_HLDBCK_PAID_PMPM
					  WHEN S.COUNTY IN ('Hood River','Wasco')
					  THEN P.GORG_HIGH_HLDBCK_PAID_PMPM
					  ELSE 0
				END,0) AS HIGH_HLDBCK_PAID_BASIS
				,S.EXPOSURE *
				COALESCE(CASE WHEN S.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath')
					  THEN P.CENT_LOW_HLDBCK_PAID_PMPM
					  WHEN S.COUNTY IN ('Hood River','Wasco')
					  THEN P.GORG_LOW_HLDBCK_PAID_PMPM
					  ELSE 0
				END,0) AS LOW_HLDBCK_PAID_BASIS
				,S.EXPOSURE *
				COALESCE(CASE WHEN S.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath')
					  THEN I.CENT_ADMIN_HLDBCK_INC_PMPM
					  WHEN S.COUNTY IN ('Hood River','Wasco')
					  THEN I.GORG_ADMIN_HLDBCK_INC_PMPM
					  ELSE 0
				END,0) AS ADMIN_HLDBCK_INC_BASIS
				,S.EXPOSURE *
				COALESCE(CASE WHEN S.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath')
					  THEN I.CENT_HIGH_HLDBCK_INC_PMPM
					  WHEN S.COUNTY IN ('Hood River','Wasco')
					  THEN I.GORG_HIGH_HLDBCK_INC_PMPM
					  ELSE 0
				END,0) AS HIGH_HLDBCK_INC_BASIS
				,S.EXPOSURE *
				COALESCE(CASE WHEN S.COUNTY IN ('Crook','Deschutes','Jefferson','Klamath')
					  THEN I.CENT_LOW_HLDBCK_INC_PMPM
					  WHEN S.COUNTY IN ('Hood River','Wasco')
					  THEN I.GORG_LOW_HLDBCK_INC_PMPM
					  ELSE 0
				END,0) AS LOW_HLDBCK_INC_BASIS
				,S.ABA_BASE_RATE
				,S.ABA_ADMIN
				,S.MCT
				--QIM WIthhold Amount
				,round(S.QIM_WithholdPercentage * S.PREMIUM,6) as QIM_WH
				--Premium - Minus QIM Withhold Amount
				,S.PREMIUM-round((S.QIM_WithholdPercentage * S.PREMIUM),6) as PREMIUM_MINUS_QIM_WH
			
	FROM		#SUMMARY1 AS S LEFT JOIN
					#PAID_BASIS_HOLDBACKS AS P ON S.YEARMONTH_PD = P.YEARMONTH_PD
											  AND S.SRC = 'CCO_PHY' LEFT JOIN
					#INCURRED_BASIS_HOLDBACKS AS I ON S.YEARMONTH = I.YEARMONTH
											  AND S.SRC = 'CCO_PHY'
	ORDER BY	S.OMAP_ID
				,S.BEGIN_DATE
				,S.CHECK_DATE
		

			
END
GO


