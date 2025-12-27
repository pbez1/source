

USE [HPXR]
GO


/****** Object:  StoredProcedure [dbo].[spCDC_StageGroupYearMonth]    Script Date: 3/24/2014 3:24:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 
-- Description:	Returns a dataset for Group YearMo model and performs CDC on it
-- Change Log
-- Date			User			Description of Change
-- 2019-11-01	James Hanson	Initial Creation
-- =============================================

--exec spCDC_StageGroupYearMonth

CREATE OR ALTER PROCEDURE [dbo].[spCDC_StageGroupYearMonth] 
	 
as
BEGIN

	set nocount on;
	
	--Create Clustered Index EligibilityCombinationsFlattened_IX01 on HPXR_STAGE.[stage].[EligibilityCombinationsFlattened](GRGR_CK,YEAR_MONTH,YEAR_MONTH_1ST,SGSG_CK)

	DECLARE @REFRESH_TYPE_GYF char(1)	-- Valid values = F (Full) and I (Incremental)
	
	--Determine if MEPE_EXT_EF should be a full refresh (ELIGIBILITY_FACT is empty)
	SELECT 
		@REFRESH_TYPE_GYF = 
			CASE 
				WHEN COUNT(GRP_SUBGRP_KEY) > 0 THEN 'I'
				ELSE 'F'
			END
	FROM
		(
			Select Top 5 *
			From HPXR.dbo.GROUP_YEARMO_FACT
		) AS GYF

	
	Declare @updateDateGYF datetime
			


	--!!!!!!!!!!!!!!!!! remove this next line before incremental testing
	--set @REFRESH_TYPE_EF ='I'	--temp for loading
	--set @REFRESH_TYPE_MMF ='I'	--temp for loading
	
	if @REFRESH_TYPE_GYF = 'F'
	BEGIN
		truncate table HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad_CDC	--truncate table since MMF needs to be fully reloaded
		set @updateDateGYF = getdate()	--initate load (first load will load all records since "full"
	END
	else --incremental
		set @updateDateGYF = getdate()	--use current date to load incremental
	
	/*****************************************************************************/
	--Get Retro Groups, Based on Group, Class, Medical Product and Date Range
	drop table if exists #RetroGroupClassProduct

	SELECT distinct c.GRGR_ID as GRGR_ID, c.GRGR_CK as GRGR_CK, cr.CSCS_ID as CSCS_ID, cr.PDPD_ID as PDPD_ID, c.BeginDate as BeginDate, c.EndDate as EndDate 
	INTO #RetroGroupClassProduct
	from PSE.dbo.ContractTrigger ct
		   join PSE.dbo.DocumentTrigger  dt
				 on ct.DocumentTriggerID = dt.DocumentTriggerID
			join PSE.dbo.Contract c
				on ct.ContractID = c.ContractID
			join PSE.dbo.ContractProduct cr
				on c.ContractID = cr.ContractID
	where
		UPPER(TriggerDescription) like '%RETRO%'
		and
		substring(cr.PDPD_ID,2,1) = 'M'
	
	/*****************************************************************************/

	drop table if exists #ClientGroupAgent

	select distinct
		GRGR_ID
		,EffectiveDate
		--,TermDate
		,case
				when TermDate >= lead(EffectiveDate,1,null) OVER(PARTITION BY GRGR_ID ORDER BY EffectiveDate,TermDate) 
				then lead(dateadd(dd,-1,EffectiveDate),1,null) OVER(PARTITION BY GRGR_ID ORDER BY EffectiveDate,TermDate) 
				else TermDate
		end as TermDate
		,SalesRepIDAsAgency
	INTO #ClientGroupAgent
	from PSE.dbo.ClientGroupAgent ClientGroupAgent
	order by GRGR_ID,EffectiveDate
	/*****************************************************************************/

	drop table if exists #CMC_COAG_AGREEMENT
	select distinct 
		COAR_ID
		,COAG_EFF_DT
		,case
			when COAG_TERM_DT >= lead(COAG_EFF_DT,1,null) OVER(PARTITION BY COAR_ID, case when COAG_MCTR_ETYP in ('PGEN','PNEG') then 'PRIM' when COAG_MCTR_ETYP in ('SGEN','SNEG') then 'SECO' else COAG_MCTR_ETYP end ORDER BY COAG_EFF_DT,COAG_TERM_DT) 
			then lead(dateadd(dd,-1,COAG_EFF_DT),1,null) OVER(PARTITION BY COAR_ID, case when COAG_MCTR_ETYP in ('PGEN','PNEG') then 'PRIM' when COAG_MCTR_ETYP in ('SGEN','SNEG') then 'SECO' else COAG_MCTR_ETYP end ORDER BY COAG_EFF_DT,COAG_TERM_DT) 
			else COAG_TERM_DT
		end as COAG_TERM_DT
		,COAG_MCTR_ETYP
		,COAG_SCHD_FCTR
		,COSC_ID
		,COCE_ID
	INTO #CMC_COAG_AGREEMENT
	from FACETS.dbo.CMC_COAG_AGREEMENT COAG

	drop table if exists #CMC_BLCO_COMM_ITEM
	select distinct
		BLEI_CK
		,CSPI_ID
		,COAR_ID
		,BLCO_EFF_DT
		,case
			when BLCO_TERM_DT >= lead(BLCO_EFF_DT,1,null) OVER(PARTITION BY BLEI_CK,CSPI_ID,COAR_ID ORDER BY BLCO_EFF_DT,BLCO_TERM_DT) 
			then lead(dateadd(dd,-1,BLCO_EFF_DT),1,null) OVER(PARTITION BY BLEI_CK,CSPI_ID,COAR_ID ORDER BY BLCO_EFF_DT,BLCO_TERM_DT) 
			else BLCO_TERM_DT
		end as BLCO_TERM_DT
	INTO #CMC_BLCO_COMM_ITEM
	from FACETS.dbo.CMC_BLCO_COMM_ITEM

	DROP TABLE IF EXISTS #AgentsAgencyPrimaryMedical
	select distinct
		BLEI.GRGR_CK
		,BLEI.SGSG_CK
		,BLEI.GRGR_ID
		,BLEI.BEIN_ORIG_EFF_DT
		,BLEI.BEIN_TERM_DT
		,BLCO.COAR_ID
		,BLCO.BLCO_EFF_DT
		,BLCO.BLCO_TERM_DT
		,BLCO.CSPI_ID
		,COAG.COCE_ID as COCE_ID_Primary
		,COAG.COAG_EFF_DT as COAG_EFF_DT_Primary
		,COAG.COAG_TERM_DT as COAG_TERM_DT_Primary
		--,COER.COCE_ID_RELATION as COCE_ID_RELATION_Primary
		--,COER.COER_EFF_DT as COER_EFF_DT_Primary
		--,COER.COER_TERM_DT as COER_TERM_DT_Primary
	INTO #AgentsAgencyPrimaryMedical
	from FACETS.dbo.CDS_BEIN_BL_INDIC BLEI
		join #CMC_BLCO_COMM_ITEM BLCO
			on BLEI.BLEI_CK = BLCO.BLEI_CK
		join #CMC_COAG_AGREEMENT COAG
			on BLCO.COAR_ID = COAG.COAR_ID
			and COAG.COAG_MCTR_ETYP in ('PGEN','PNEG')	--Primary
		--left join FACETS.dbo.CMC_COER_RELATION COER
		--	on COAG.COCE_ID = COER.COCE_ID
		--	and COER.COTD_ENTY_TYPE = 'AGCY'
	where
		BLEI.GRGR_ID not like 'GA%'	--exclude Medicare
		and
		BLEI.GRGR_ID not like 'NA%'	--exclude Medicare
		and
		BLEI.GRGR_ID not like 'NK%'	--exclude Medicaid
		and
		BLEI.GRGR_ID not like 'N0%'	--Exclude Individual
		and
		BLEI.GRGR_ID not like 'NE%'	--Exclude Individual ACA
		and
		BLEI.GRGR_ID not	in
			(
				'G9999999'	--Dummy Group Claims Sendbacks
				,'GA999999'	--Dummy Government Claims Sendbacks
				,'NK999999'	--Dummy Medicaid Claims Sendbacks
				,'GS999999'	--Send Back Group
				,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			)
		and
		BLEI.SBSB_CK = 0
		and 
		BLCO.BLCO_EFF_DT < BLCO.BLCO_TERM_DT

	create clustered index AgentsAgencyPrimaryMedical_IX1 on #AgentsAgencyPrimaryMedical(GRGR_CK,BLCO_EFF_DT,BLCO_TERM_DT,COAG_EFF_DT_Primary,COAG_TERM_DT_Primary/*,COER_EFF_DT_Primary,COER_TERM_DT_Primary*/)

	--drop table if exists #AgentsAgencyPrimaryMedicalSemiCleansed
	--select distinct
	--	*
	--	,case
	--			when COAG_TERM_DT_Primary >= lead(COAG_EFF_DT_Primary,1,null) OVER(PARTITION BY GRGR_CK,SGSG_CK,GRGR_ID,BEIN_ORIG_EFF_DT,BEIN_TERM_DT,COAR_ID,BLCO_EFF_DT,BLCO_TERM_DT,CSPI_ID ORDER BY COAG_EFF_DT_Primary,COAG_TERM_DT_Primary) 
	--			then lead(dateadd(dd,-1,COAG_EFF_DT_Primary),1,null) OVER(PARTITION BY GRGR_CK,SGSG_CK,GRGR_ID,BEIN_ORIG_EFF_DT,BEIN_TERM_DT,COAR_ID,BLCO_EFF_DT,BLCO_TERM_DT,CSPI_ID ORDER BY COAG_EFF_DT_Primary,COAG_TERM_DT_Primary) 
	--			else COAG_TERM_DT_Primary
	--		end as COAG_TERM_DT_NEW_Primary
	--INTO #AgentsAgencyPrimaryMedicalSemiCleansed
	--from #AgentsAgencyPrimaryMedical


	--create clustered index AgentsAgencyPrimaryMedicalSemiCleanCsed_IX1 on #AgentsAgencyPrimaryMedicalSemiCleansed(GRGR_CK,BLCO_EFF_DT,BLCO_TERM_DT,COAG_EFF_DT_Primary,COAG_TERM_DT_Primary,COER_EFF_DT_Primary,COAG_TERM_DT_NEW_Primary)

	drop table if Exists #AgentsAgencySecondaryMedical
	select distinct
		BLEI.GRGR_CK
		,BLEI.SGSG_CK
		,BLEI.GRGR_ID
		,BLEI.BEIN_ORIG_EFF_DT
		,BLEI.BEIN_TERM_DT
		,BLCO.COAR_ID
		,BLCO.BLCO_EFF_DT
		,BLCO.BLCO_TERM_DT
		,BLCO.CSPI_ID
		,COAGSecondary.COCE_ID as COCE_ID_Secondary
		,COAGSecondary.COAG_EFF_DT as COAG_EFF_DT_Secondary
		,COAGSecondary.COAG_TERM_DT as COAG_TERM_DT_Secondary
		--,COERSecondary.COCE_ID_RELATION as COCE_ID_RELATION_Secondary
		--,COERSecondary.COER_EFF_DT as COER_EFF_DT_Secondary
		--,COERSecondary.COER_TERM_DT as COER_TERM_DT_Secondary
	INTO #AgentsAgencySecondaryMedical
	from FACETS.dbo.CDS_BEIN_BL_INDIC BLEI
		join #CMC_BLCO_COMM_ITEM BLCO
			on BLEI.BLEI_CK = BLCO.BLEI_CK
		join #CMC_COAG_AGREEMENT COAGSecondary
			on BLCO.COAR_ID = COAGSecondary.COAR_ID
			and COAGSecondary.COAG_MCTR_ETYP in ('SGEN','SNEG')	--Secondary
		--left join FACETS.dbo.CMC_COER_RELATION COERSecondary
		--	on COAGSecondary.COCE_ID = COERSecondary.COCE_ID
		--	and COERSecondary.COTD_ENTY_TYPE = 'AGCY'
	where
		BLEI.GRGR_ID not like 'GA%'	--exclude Medicare
		and
		BLEI.GRGR_ID not like 'NA%'	--exclude Medicare
		and
		BLEI.GRGR_ID not like 'NK%'	--exclude Medicaid
		and
		BLEI.GRGR_ID not like 'N0%'	--Exclude Individual
		and
		BLEI.GRGR_ID not like 'NE%'	--Exclude Individual ACA
		and
		BLEI.GRGR_ID not	in
			(
				'G9999999'	--Dummy Group Claims Sendbacks
				,'GA999999'	--Dummy Government Claims Sendbacks
				,'NK999999'	--Dummy Medicaid Claims Sendbacks
				,'GS999999'	--Send Back Group
				,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			)
		and
		BLEI.SBSB_CK = 0
		and 
		BLCO.BLCO_EFF_DT < BLCO.BLCO_TERM_DT

	create clustered index AgentsAgencySecondaryMedical_IX1 on #AgentsAgencySecondaryMedical(GRGR_CK,BLCO_EFF_DT,BLCO_TERM_DT,COAG_EFF_DT_Secondary,COAG_TERM_DT_Secondary/*,COER_EFF_DT_Secondary,COER_TERM_DT_Secondary*/)

	--drop table if exists #AgentsAgencySecondaryMedicalSemiCleansed
	--select distinct
	--	*
	--	,case
	--			when COAG_TERM_DT_Secondary >= lead(COAG_EFF_DT_Secondary,1,null) OVER(PARTITION BY GRGR_CK,SGSG_CK,GRGR_ID,BEIN_ORIG_EFF_DT,BEIN_TERM_DT,COAR_ID,BLCO_EFF_DT,BLCO_TERM_DT,CSPI_ID ORDER BY COAG_EFF_DT_Secondary,COAG_TERM_DT_Secondary) 
	--			then lead(dateadd(dd,-1,COAG_EFF_DT_Secondary),1,null) OVER(PARTITION BY GRGR_CK,SGSG_CK,GRGR_ID,BEIN_ORIG_EFF_DT,BEIN_TERM_DT,COAR_ID,BLCO_EFF_DT,BLCO_TERM_DT,CSPI_ID ORDER BY COAG_EFF_DT_Secondary,COAG_TERM_DT_Secondary) 
	--			else COAG_TERM_DT_Secondary
	--		end as COAG_TERM_DT_NEW_Secondary
	--INTO #AgentsAgencySecondaryMedicalSemiCleansed
	--from #AgentsAgencySecondaryMedical


	--create clustered index AgentsAgencySecondaryMedicalSemiCleansed_IX1 on #AgentsAgencySecondaryMedicalSemiCleansed(GRGR_CK,BLCO_EFF_DT,BLCO_TERM_DT,COAG_EFF_DT_Secondary,COAG_TERM_DT_Secondary,COER_EFF_DT_Secondary,COAG_TERM_DT_NEW_Secondary)

	/*****************************************************************************/
	Drop Table If Exists #CMC_COST_COSC_TIER
		select distinct
			COSC_ID
			,COST_PCT
			,COST_AMT
			,COSC_CALC_METH
			,COSD_EFF_DT
			,lead(dateadd(dd,-1,COSD_EFF_DT),1,'9999-12-31') OVER (PARTITION BY COSC_ID ORDER BY COSD_EFF_DT ASC) as COSD_TERM_DT
	INTO #CMC_COST_COSC_TIER
	from FACETS.dbo.CMC_COST_COSC_TIER




	Drop Table IF Exists #Commissions
	SELECT distinct
		BEIN.SGSG_ID as SGSG_ID
		,COST.COST_PCT as COST_PCT
		,COST.COST_AMT as COST_AMT
		,COST.COSC_CALC_METH as COSC_CALC_METH
		,BEIN.GRGR_ID as GRGR_ID
		,BLCO.CSPI_ID as CSPI_ID
		,BLCO.BLCO_EFF_DT as BLCO_EFF_DT
		,BLCO.BLCO_TERM_DT as BLCO_TERM_DT
		,COAG.COAG_EFF_DT as COAG_EFF_DT
		,COAG.COAG_TERM_DT as COAG_TERM_DT
		,COST.COSD_EFF_DT as COSD_EFF_DT
		,COST.COSD_TERM_DT as COSD_TERM_DT
	INTO #Commissions
	FROM FACETS.dbo.CDS_BEIN_BL_INDIC AS BEIN
		JOIN #CMC_BLCO_COMM_ITEM AS BLCO
			ON BEIN.BLEI_CK = BLCO.BLEI_CK
		JOIN #CMC_COAG_AGREEMENT AS COAG
			ON BLCO.COAR_ID = COAG.COAR_ID
		JOIN #CMC_COST_COSC_TIER AS COST
				ON COAG.COSC_ID = COST.COSC_ID
	WHERE 
		COST.COSD_EFF_DT < COAG.COAG_TERM_DT
		AND COAG.COSC_ID NOT IN ('1010','3000')		-- 'DO NOT USE' & 'ZERO COMMISSION'
		AND BLCO.BLCO_EFF_DT <> BLCO.BLCO_TERM_DT
		AND COAG.COAG_EFF_DT <> COAG.COAG_TERM_DT
		and BEIN.SBSB_CK = 0	--Don't pull Indiviuals
		and COAG.COAG_MCTR_ETYP in ('PGEN','PNEG')
		and COAG.COAR_ID like BEIN.GRGR_ID+'%'	--Make sure they match - if not then likely we have an issue with hwo this record was created in Facets

	CREATE CLUSTERED INDEX Commissions_IX1 on #Commissions(GRGR_ID,CSPI_ID,BLCO_EFF_DT,BLCO_TERM_DT,COAG_EFF_DT,COAG_TERM_DT)

	/*****************************************************************************/
	DROP TABLE IF EXISTS #RatingAreaPSE

	SELECT 
		CR.StateID as StateID
		,CR.RatingAreaID as RatingAreaID
		,CR.CMSRatingArea as CMSRatingArea
		,CR.ACARatingArea as ACARatingArea
		,CR.RatingAreaByCountyID as RatingAreaByCountyID
		,CL.ClientID as ClientID
		,convert(datetime,CR.EffectiveDate) as EffectiveDate
		,convert(datetime,CR.TermDate) as TermDate 
	INTO #RatingAreaPSE
	FROM PSE.dbo.Client AS CL 
	--LEFT JOIN TRUVEN_EDGE.dbo.TR_CountyRatingArea AS CR 
	JOIN PSE.dbo.RatingAreaByCounty AS CR        
		ON CL.PhysicalState = CR.StateID
			AND CL.PhysicalCounty = CR.CountyName 
			AND NOT
			(
				CR.StateID = 'ID'
				AND
				year(CR.TermDate) <= 2017
			)

	WHERE 
		CL.ClientID <> '' 
	UNION ALL
	SELECT 
		CR.StateID as StateID
		,CR.RatingAreaID as RatingAreaID
		,CR.CMSRatingArea as CMSRatingArea
		,CR.ACARatingArea as ACARatingArea
		,CR.RatingAreaByCountyID as RatingAreaByCountyID
		,CL.ClientID as ClientID
		,convert(datetime,CR.EffectiveDate) as EffectiveDate
		,convert(datetime,CR.TermDate) as TermDate 
	FROM PSE.dbo.Client AS CL 
	--LEFT JOIN TRUVEN_EDGE.dbo.TR_CountyRatingArea AS CR 
	JOIN PSE.dbo.RatingAreaByCounty AS CR        
		ON CL.PhysicalState = CR.StateID
			AND LEFT(CL.PhysicalZip,3) = CR.ZipPrefix 
			AND
			(
				CR.StateID = 'ID'
				AND
				year(CR.TermDate) <= 2017
			)
	WHERE 
		CL.ClientID <> ''

	Create clustered index RatingAreaPSE_IX1 on #RatingAreaPSE(ClientID,StateID)

	/*****************************************************************************/
	drop table if exists #ContractRates

	SELECT 
		ContractRate.ContractRateID as ContractRateID, 
		Contract.GRGR_ID as GRGR_ID, 
		ContractRate.PDPD_ID as PDPD_ID, 
		dd.YEAR_MONTH,
		Code.CodeID as CodeID,
		ContractRate.Rate1
	INTO #ContractRates
	from PSE.dbo.ContractRate
		join PSE.dbo.Contract
			on ContractRate.ContractID = Contract.ContractID
		join PSE.dbo.PlanProfile
			on ContractRate.PlanProfileID = PlanProfile.PlanProfileID
		join PSE.dbo.Code
			on PlanProfile.CoverageCodeID = Code.CodeID
			and Code.FormID = 127
		join HPXR.dbo.DATE_DIM dd
				on dd.DATE_VALUE between Contract.BeginDate and Contract.EndDate
				and dd.DAY_OF_MONTH = 1
				and dd.YEAR_VALUE between 2000 and datepart(yyyy,getdate()+1)

	Create Clustered INdex ContractRates_IX1 on #ContractRates(GRGR_ID,PDPD_ID,YEAR_MONTH,CodeID,ContractRateID)

	drop table if exists #ContractRatesMaxRate
	select *
	INTO #ContractRatesMaxRate
	from
	(
		select *
			,ROW_NUMBER() OVER (PARTITION BY GRGR_ID,PDPD_ID,CodeID,YEAR_MONTH ORDER BY Rate1 desc, ContractRateID desc) as Rnk
		from #ContractRates cr
	) foo
	where Rnk = 1

	Create Clustered Index ContractRatesMaxRate_IX1 on #ContractRatesMaxRate(CodeID,GRGR_ID,PDPD_ID,YEAR_MONTH,ContractRateID)

	/*****************************************************************************/

	Truncate Table HPXR_STAGE.[stage].EligibilityCombinationsFlattenedGroupLoad

	INSERT INTO HPXR_STAGE.[stage].EligibilityCombinationsFlattenedGroupLoad
	select distinct
		elig.*
		,AgentsAgencyPrimaryMedical.COCE_ID_Primary as COCE_ID_PrimaryMedical
		,AgencyPrimaryMedical.COCE_ID_RELATION as COCE_ID_RELATION_PrimaryMedical
		,AgentsAgencySecondaryMedical.COCE_ID_Secondary as COCE_ID_SecondaryMedical
		,AgencySecondaryMedical.COCE_ID_RELATION as COCE_ID_RELATION_SecondaryMedical
		,AgentsAgencyPrimaryDental.COCE_ID_Primary as COCE_ID_PrimaryDental
		,AgencyPrimaryDental.COCE_ID_RELATION as COCE_ID_RELATION_PrimaryDental
		,AgentsAgencySecondaryDental.COCE_ID_Secondary as COCE_ID_SecondaryDental
		,AgencySecondaryDental.COCE_ID_RELATION as COCE_ID_RELATION_SecondaryDental
		,medCov.ADTL_ACCID_BEN_IND
		,medCov.ALT_CARE_BEN_IND
		,medCov.CHIRO_BEN_IND
		,medCov.MED_BEN_IND
		,rxCov.RX_BEN_IND
		,rxCov.RX_PART_B_ONLY_BEN_IND
		,visCov.PED_VIS_BEN_IND
		,visCov.VIS_BEN_IND
		,visCov.VIS_EXAM_ONLY_BEN_IND
		,denCov.DEN_BEN_IND
		,denCov.DEN_PREV_ONLY_BEN_IND
		,denCov.PED_DEN_BEN_IND
		,denCov.ORTHOD_BEN_IND
		,ClientGroupAgent.SalesRepIDAsAgency
		,isnull(grphistRetro.DEN_ONLY_IND,grphist.DEN_ONLY_IND) as DEN_ONLY_IND
		,isnull(grphistRetro.DEN_SELF_FUND_IND,grphist.DEN_SELF_FUND_IND) as DEN_SELF_FUND_IND
		,isnull(grphistRetro.GRP_CONTIN_CD,grphist.GRP_CONTIN_CD) as GRP_CONTIN_CD
		,isnull(grphistRetro.GRP_SIZE_CD,grphist.GRP_SIZE_CD) as GRP_SIZE_CD
		,case when grphistRetro.RETRO_MEDICAL_PDPD_ID is null then 'N' else 'Y' end as RETRO_PREMIUM_IND
		,medCommiss.COSC_CALC_METH as MedicalCOSC_CALC_METH
		,medCommiss.COST_AMT as MedicalCOST_AMT
		,medCommiss.COST_PCT as MedicalCOST_PCT
		,denCommiss.COSC_CALC_METH as DentalCOSC_CALC_METH
		,denCommiss.COST_AMT as DentalCOST_AMT
		,denCommiss.COST_PCT as DentalCOST_PCT
		,RatingAreaPS.RA_eff2018 collate SQL_Latin1_General_CP1_CI_AS as PSRatingArea
		,RatingAreaPSE.RatingAreaID as PSERatingArea
		,RatingAreaPSE.CMSRatingArea
		,RatingAreaPSE.ACARatingArea
		,medRate.ContractRateID as MedicalContractRateID
		,rxRate.ContractRateID as RxContractRateID
		,denRate.ContractRateID as DentalContractRateID
		,visRate.ContractRateID as VisionContractRateID
		,isnull(chiroRate.ContractRateID,altCarePlusChiroRate.ContractRateID) as ChiroContractRateID	
		,isnull(altCareRate.ContractRateID,altCarePlusChiroRate.ContractRateID)  as AltCareContractRateID
		,adtlAccRate.ContractRateID as AdtlAccContractRateID
		,orthodRate.ContractRateID as OrthodContractRateID

	from HPXR_STAGE.stage.EligibilityCombinationsFlattened elig
		join FACETS.dbo.CMC_GRGR_GROUP grgr
			on elig.GRGR_CK = grgr.GRGR_CK
		left join #AgentsAgencyPrimaryMedical AgentsAgencyPrimaryMedical
			on elig.GRGR_CK = AgentsAgencyPrimaryMedical.GRGR_CK
			and elig.SGSG_CK = AgentsAgencyPrimaryMedical.SGSG_CK
			and elig.CSPI_ID_Medical = AgentsAgencyPrimaryMedical.CSPI_ID
			and elig.YEAR_MONTH_1ST between AgentsAgencyPrimaryMedical.BEIN_ORIG_EFF_DT and AgentsAgencyPrimaryMedical.BEIN_TERM_DT
			and elig.YEAR_MONTH_1ST between AgentsAgencyPrimaryMedical.BLCO_EFF_DT and AgentsAgencyPrimaryMedical.BLCO_TERM_DT
			and elig.YEAR_MONTH_1ST between AgentsAgencyPrimaryMedical.COAG_EFF_DT_Primary and AgentsAgencyPrimaryMedical.COAG_TERM_DT_Primary
			--and
			--(
			--	elig.YEAR_MONTH_1ST between AgentsAgencyPrimaryMedical.COER_EFF_DT_Primary and AgentsAgencyPrimaryMedical.COER_TERM_DT_Primary
			--	OR
			--	AgentsAgencyPrimaryMedical.COER_EFF_DT_Primary is null
			--)
		left join FACETS.dbo.CMC_COER_RELATION AgencyPrimaryMedical
			on AgentsAgencyPrimaryMedical.COCE_ID_Primary = AgencyPrimaryMedical.COCE_ID
			and elig.YEAR_MONTH_1ST between AgencyPrimaryMedical.COER_EFF_DT and AgencyPrimaryMedical.COER_TERM_DT
			and AgencyPrimaryMedical.COTD_ENTY_TYPE = 'AGCY'
		left join #AgentsAgencySecondaryMedical AgentsAgencySecondaryMedical
			on elig.GRGR_CK = AgentsAgencySecondaryMedical.GRGR_CK
			and elig.SGSG_CK = AgentsAgencySecondaryMedical.SGSG_CK
			and elig.CSPI_ID_Medical = AgentsAgencySecondaryMedical.CSPI_ID
			and elig.YEAR_MONTH_1ST between AgentsAgencySecondaryMedical.BEIN_ORIG_EFF_DT and AgentsAgencySecondaryMedical.BEIN_TERM_DT
			and elig.YEAR_MONTH_1ST between AgentsAgencySecondaryMedical.BLCO_EFF_DT and AgentsAgencySecondaryMedical.BLCO_TERM_DT
			and	elig.YEAR_MONTH_1ST between AgentsAgencySecondaryMedical.COAG_EFF_DT_Secondary and AgentsAgencySecondaryMedical.COAG_TERM_DT_Secondary
			--and
			--(
			--	elig.YEAR_MONTH_1ST between AgentsAgencySecondaryMedical.COER_EFF_DT_Secondary and AgentsAgencySecondaryMedical.COER_TERM_DT_Secondary
			--	OR
			--	AgentsAgencySecondaryMedical.COER_EFF_DT_Secondary is null
			--)
		left join FACETS.dbo.CMC_COER_RELATION AgencySecondaryMedical
			on AgentsAgencySecondaryMedical.COCE_ID_Secondary = AgencySecondaryMedical.COCE_ID
			and elig.YEAR_MONTH_1ST between AgencySecondaryMedical.COER_EFF_DT and AgencySecondaryMedical.COER_TERM_DT
			and AgencySecondaryMedical.COTD_ENTY_TYPE = 'AGCY'

		left join #AgentsAgencyPrimaryMedical AgentsAgencyPrimaryDental
			on elig.GRGR_CK = AgentsAgencyPrimaryDental.GRGR_CK
			and elig.SGSG_CK = AgentsAgencyPrimaryDental.SGSG_CK
			and elig.CSPI_ID_Dental = AgentsAgencyPrimaryDental.CSPI_ID
			and elig.YEAR_MONTH_1ST between AgentsAgencyPrimaryDental.BEIN_ORIG_EFF_DT and AgentsAgencyPrimaryDental.BEIN_TERM_DT
			and elig.YEAR_MONTH_1ST between AgentsAgencyPrimaryDental.BLCO_EFF_DT and AgentsAgencyPrimaryDental.BLCO_TERM_DT
			and elig.YEAR_MONTH_1ST between AgentsAgencyPrimaryDental.COAG_EFF_DT_Primary and AgentsAgencyPrimaryDental.COAG_TERM_DT_Primary
			--and
			--(
			--	elig.YEAR_MONTH_1ST between AgentsAgencyPrimaryDental.COER_EFF_DT_Primary and AgentsAgencyPrimaryDental.COER_TERM_DT_Primary
			--	OR
			--	AgentsAgencyPrimaryDental.COER_EFF_DT_Primary is null
			--)
		left join FACETS.dbo.CMC_COER_RELATION AgencyPrimaryDental
			on AgentsAgencyPrimaryDental.COCE_ID_Primary = AgencyPrimaryDental.COCE_ID
			and elig.YEAR_MONTH_1ST between AgencyPrimaryDental.COER_EFF_DT and AgencyPrimaryDental.COER_TERM_DT
			and AgencyPrimaryDental.COTD_ENTY_TYPE = 'AGCY'

		left join #AgentsAgencySecondaryMedical AgentsAgencySecondaryDental
			on elig.GRGR_CK = AgentsAgencySecondaryDental.GRGR_CK
			and elig.SGSG_CK = AgentsAgencySecondaryDental.SGSG_CK
			and elig.CSPI_ID_Dental = AgentsAgencySecondaryDental.CSPI_ID
			and elig.YEAR_MONTH_1ST between AgentsAgencySecondaryDental.BEIN_ORIG_EFF_DT and AgentsAgencySecondaryDental.BEIN_TERM_DT
			and elig.YEAR_MONTH_1ST between AgentsAgencySecondaryDental.BLCO_EFF_DT and AgentsAgencySecondaryDental.BLCO_TERM_DT
			and	elig.YEAR_MONTH_1ST between AgentsAgencySecondaryDental.COAG_EFF_DT_Secondary and AgentsAgencySecondaryDental.COAG_TERM_DT_Secondary
			--and
			--(
			--	elig.YEAR_MONTH_1ST between AgentsAgencySecondaryDental.COER_EFF_DT_Secondary and AgentsAgencySecondaryDental.COER_TERM_DT_Secondary
			--	OR
			--	AgentsAgencySecondaryDental.COER_EFF_DT_Secondary is null
			--)
			left join FACETS.dbo.CMC_COER_RELATION AgencySecondaryDental
				on AgentsAgencySecondaryDental.COCE_ID_Secondary = AgencySecondaryDental.COCE_ID
				and elig.YEAR_MONTH_1ST between AgencySecondaryDental.COER_EFF_DT and AgencySecondaryDental.COER_TERM_DT
				and AgencySecondaryDental.COTD_ENTY_TYPE = 'AGCY'

		left join HPXR_STAGE.stage.BEN_COV_STAGE medCov
			on elig.GRGR_ID = medCov.GRP_ID
			and elig.YEAR_MONTH = medCov.YEAR_MONTH
			and elig.PDPD_ID_Medical = medCov.PROD_ID
			and elig.CSPI_ID_Medical = medCov.CLASS_PLAN_ID
			and elig.CSPD_CAT_Medical = medCov.PROD_CAT_CD
			and elig.CSCS_ID_Medical = medCov.CLASS_ID
			and medCov.PROD_CAT_CD = 'M'
		left join HPXR_STAGE.stage.BEN_COV_STAGE rxCov
			on elig.GRGR_ID = rxCov.GRP_ID
			and elig.YEAR_MONTH = rxCov.YEAR_MONTH
			and elig.PDPD_ID_Rx = rxCov.PROD_ID
			and elig.CSPI_ID_Rx = rxCov.CLASS_PLAN_ID
			and elig.CSPD_CAT_Rx = rxCov.PROD_CAT_CD
			and elig.CSCS_ID_Rx = rxCov.CLASS_ID
			and rxCov.PROD_CAT_CD = 'K'
		left join HPXR_STAGE.stage.BEN_COV_STAGE denCov
			on elig.GRGR_ID = denCov.GRP_ID
			and elig.YEAR_MONTH = denCov.YEAR_MONTH
			and elig.PDPD_ID_Dental = denCov.PROD_ID
			and elig.CSPI_ID_Dental = denCov.CLASS_PLAN_ID
			and elig.CSPD_CAT_Dental = denCov.PROD_CAT_CD
			and elig.CSCS_ID_Dental = denCov.CLASS_ID
			and denCov.PROD_CAT_CD = 'D'
		left join HPXR_STAGE.stage.BEN_COV_STAGE visCov
			on elig.GRGR_ID = visCov.GRP_ID
			and elig.YEAR_MONTH = visCov.YEAR_MONTH
			and elig.PDPD_ID_Vision = visCov.PROD_ID
			and elig.CSPI_ID_Vision = visCov.CLASS_PLAN_ID
			and elig.CSPD_CAT_Vision = visCov.PROD_CAT_CD
			and elig.CSCS_ID_Vision = visCov.CLASS_ID
			and visCov.PROD_CAT_CD = 'V'
		left join #ClientGroupAgent ClientGroupAgent
			on elig.GRGR_ID = ClientGroupAgent.GRGR_ID
			and elig.YEAR_MONTH_1ST between ClientGroupAgent.EffectiveDate and ClientGroupAgent.TermDate
		left join HPXR_STAGE.stage.GROUP_HIST_STAGE grphist
			on elig.GRGR_ID = grphist.GRP_ID
			and elig.YEAR_MONTH = grphist.YEAR_MONTH
			and grphist.RETRO_CSCS_ID is null
			and grphist.RETRO_MEDICAL_PDPD_ID is null
			and 
			(
				(
					elig.SGSG_ID = grphist.SUBGRP_ID
					and
					grgr.CICI_ID = 'GK'
				)
				or 
				grgr.CICI_ID <> 'GK'
			)
			and
			(
				(
					elig.CSCS_ID = grphist.MCARE_CONT
					and
					grgr.CICI_ID = 'GA'
				)
				or 
				grgr.CICI_ID <> 'GA'
			)
		left join HPXR_STAGE.stage.GROUP_HIST_STAGE grphistRetro
			on elig.GRGR_ID = grphistRetro.GRP_ID
			and elig.YEAR_MONTH = grphistRetro.YEAR_MONTH
			and elig.CSCS_ID = grphistRetro.RETRO_CSCS_ID
			and elig.PDPD_ID_Medical = grphistRetro.RETRO_MEDICAL_PDPD_ID
			and 
			(
				(
					elig.SGSG_ID = grphistRetro.SUBGRP_ID
					and
					grgr.CICI_ID = 'GK'
				)
				or 
				grgr.CICI_ID <> 'GK'
			)
			and
			(
				(
					elig.CSCS_ID = grphistRetro.MCARE_CONT
					and
					grgr.CICI_ID = 'GA'
				)
				or 
				grgr.CICI_ID <> 'GA'
			)
		left join #Commissions medCommiss 
			on elig.GRGR_ID = medCommiss.GRGR_ID
			and elig.SGSG_ID = medCommiss.SGSG_ID
			and elig.CSPI_ID_Medical = medCommiss.CSPI_ID
			and elig.YEAR_MONTH_1ST between medCommiss.BLCO_EFF_DT and medCommiss.BLCO_TERM_DT
			and elig.YEAR_MONTH_1ST between medCommiss.COAG_EFF_DT and medCommiss.COAG_TERM_DT
			and elig.YEAR_MONTH_1ST between medCommiss.COSD_EFF_DT and medCommiss.COSD_TERM_DT
		left join #Commissions denCommiss
			on elig.GRGR_ID = denCommiss.GRGR_ID
			and elig.SGSG_ID = denCommiss.SGSG_ID
			and elig.CSPI_ID_Dental = denCommiss.CSPI_ID
			and elig.YEAR_MONTH_1ST between denCommiss.BLCO_EFF_DT and denCommiss.BLCO_TERM_DT
			and elig.YEAR_MONTH_1ST between denCommiss.COAG_EFF_DT and denCommiss.COAG_TERM_DT
			and elig.YEAR_MONTH_1ST between denCommiss.COSD_EFF_DT and denCommiss.COSD_TERM_DT
		left join #RatingAreaPSE RatingAreaPSE
			on grgr.GRGR_POL_NO = RatingAreaPSE.ClientID
			and elig.YEAR_MONTH_1ST between RatingAreaPSE.EffectiveDate and RatingAreaPSE.TermDate
		left join MDS.mdm.vwAnalyticsMDMCounties RatingAreaPS
			on grgr.GRGR_COUNTY = RatingAreaPS.Name collate SQL_Latin1_General_CP1_CI_AS
			and grgr.MCAR_AREA_ID = RatingAreaPS.State_Code collate SQL_Latin1_General_CP1_CI_AS
		left join #ContractRatesMaxRate medRate
			on elig.GRGR_ID = medRate.GRGR_ID
			and elig.PDPD_ID_Medical = medRate.PDPD_ID
			and elig.YEAR_MONTH  = medRate.YEAR_MONTH
			and medRate.CodeID = 1
		left join #ContractRatesMaxRate rxRate
			on elig.GRGR_ID = rxRate.GRGR_ID
			and elig.PDPD_ID_Rx = rxRate.PDPD_ID
			and elig.YEAR_MONTH = rxRate.YEAR_MONTH
			and rxRate.CodeID = 5
		left join #ContractRatesMaxRate denRate
			on elig.GRGR_ID = denRate.GRGR_ID
			and elig.PDPD_ID_Dental = denRate.PDPD_ID
			and elig.YEAR_MONTH = denRate.YEAR_MONTH
			and denRate.CodeID = 2
		left join #ContractRatesMaxRate visRate
			on elig.GRGR_ID = visRate.GRGR_ID
			and elig.PDPD_ID_Vision = visRate.PDPD_ID
			and elig.YEAR_MONTH = visRate.YEAR_MONTH
			and visRate.CodeID = 4
		left join #ContractRatesMaxRate chiroRate
			on elig.GRGR_ID = chiroRate.GRGR_ID
			and elig.PDPD_ID_Medical = chiroRate.PDPD_ID
			and elig.YEAR_MONTH = chiroRate.YEAR_MONTH
			and chiroRate.CodeID in (6,15)	--6 and 15 are Chiro only, 14 is Alt Care and Chiro
		left join #ContractRatesMaxRate altCarePlusChiroRate
			on elig.GRGR_ID = altCarePlusChiroRate.GRGR_ID
			and elig.PDPD_ID_Medical = altCarePlusChiroRate.PDPD_ID
			and elig.YEAR_MONTH = altCarePlusChiroRate.YEAR_MONTH
			and altCarePlusChiroRate.CodeID in (14)	--6 and 15 are Chiro only, 14 is Alt Care and Chiro
		left join #ContractRatesMaxRate altCareRate
			on elig.GRGR_ID = altCareRate.GRGR_ID
			and elig.PDPD_ID_Medical = altCareRate.PDPD_ID
			and elig.YEAR_MONTH = altCareRate.YEAR_MONTH
			and altCareRate.CodeID in (12)	--12 is Alt Care Only, 14 is Alt Care and CHiro
		left join #ContractRatesMaxRate adtlAccRate
			on elig.GRGR_ID = adtlAccRate.GRGR_ID
			and elig.PDPD_ID_Medical = adtlAccRate.PDPD_ID
			and elig.YEAR_MONTH = adtlAccRate.YEAR_MONTH
			and adtlAccRate.CodeID = 8
		left join #ContractRatesMaxRate orthodRate
			on elig.GRGR_ID = orthodRate.GRGR_ID
			and elig.PDPD_ID_Dental = orthodRate.PDPD_ID
			and elig.YEAR_MONTH = orthodRate.YEAR_MONTH
			and orthodRate.CodeID = 3
	where 
		GroupRepresentativeRecordFlag = 'Y'
		and elig.YEAR_MONTH between 201001 and 202001
		--and
		--elig.GRGR_ID = 'G0020002'
	order by YEAR_MONTH,CSCS_ID

	/************************************************************************************************/
	--manually remove some sticky duplicates
	delete HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad
	where GRGR_CK = 8053
	and SGSG_CK = 8448
	and CSCS_ID = '1001'
	and YEAR_MONTH = 201506
	and COCE_ID_PrimaryDental = 'P00061101'

	delete HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad
	where GRGR_CK = 8053
	and SGSG_CK = 8448
	and CSCS_ID = '1001'
	and YEAR_MONTH = 201506
	and DentalCOST_AMT = '3.00'

	delete HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad
	where GRGR_CK = 17261
	and SGSG_CK = 19169
	and CSCS_ID = '1001'
	and YEAR_MONTH = 201512
	and DentalCOST_AMT = '3.00'

	delete HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad
	where GRGR_CK = 10306
	and SGSG_CK = 11207
	and CSCS_ID = '1001'
	and YEAR_MONTH = 201502
	and COCE_ID_PrimaryDental = 'P00058001'

	/************************************************************************************************/
		declare @updateDate datetime = getdate()
	
		--compare to find orphaned records
		UPDATE CDC
		set ACTION = 'ORPHAN'
			,ACTION_DT = @updateDateGYF
		from HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad_CDC CDC
			left join HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad NON_ORPHAN
				on CDC.[YEAR_MONTH] = NON_ORPHAN.[YEAR_MONTH]
				and CDC.[YEAR_MONTH_1ST] = NON_ORPHAN.[YEAR_MONTH_1ST]
				and CDC.[GRGR_CK] = NON_ORPHAN.[GRGR_CK]
				and CDC.[GRGR_ID] = NON_ORPHAN.[GRGR_ID]
				and CDC.[SGSG_CK] = NON_ORPHAN.[SGSG_CK]
				and CDC.[SGSG_ID] = NON_ORPHAN.[SGSG_ID]
				and CDC.[CSCS_ID] = NON_ORPHAN.[CSCS_ID]
				and isnull(CDC.[CSPD_CAT_Medical],'') = isnull(NON_ORPHAN.[CSPD_CAT_Medical],'')
				and isnull(CDC.[CSCS_ID_Medical],'') = isnull(NON_ORPHAN.[CSCS_ID_Medical],'')
				and isnull(CDC.[CSPI_ID_Medical],'') = isnull(NON_ORPHAN.[CSPI_ID_Medical],'')
				and isnull(CDC.[PDPD_ID_Medical],'') = isnull(NON_ORPHAN.[PDPD_ID_Medical],'')
				and isnull(CDC.[CSPD_CAT_Rx],'') = isnull(NON_ORPHAN.[CSPD_CAT_Rx],'')
				and isnull(CDC.[CSCS_ID_Rx],'') = isnull(NON_ORPHAN.[CSCS_ID_Rx],'')
				and isnull(CDC.[CSPI_ID_Rx],'') = isnull(NON_ORPHAN.[CSPI_ID_Rx],'')
				and isnull(CDC.[PDPD_ID_Rx],'') = isnull(NON_ORPHAN.[PDPD_ID_Rx],'')
				and isnull(CDC.[CSPD_CAT_Dental],'') = isnull(NON_ORPHAN.[CSPD_CAT_Dental],'')
				and isnull(CDC.[CSCS_ID_Dental],'') = isnull(NON_ORPHAN.[CSCS_ID_Dental],'') 
				and isnull(CDC.[CSPI_ID_Dental],'') = isnull(NON_ORPHAN.[CSPI_ID_Dental],'')
				and isnull(CDC.[PDPD_ID_Dental],'') = isnull(NON_ORPHAN.[PDPD_ID_Dental],'')
				and isnull(CDC.[CSPD_CAT_Vision],'') = isnull(NON_ORPHAN.[CSPD_CAT_Vision],'')
				and isnull(CDC.[CSCS_ID_Vision],'') = isnull(NON_ORPHAN.[CSCS_ID_Vision],'')
				and isnull(CDC.[CSPI_ID_Vision],'') = isnull(NON_ORPHAN.[CSPI_ID_Vision],'') 
				and isnull(CDC.[PDPD_ID_Vision],'') = isnull(NON_ORPHAN.[PDPD_ID_Vision],'') 
				and isnull(CDC.[GroupRepresentativeRecordFlag],'') = isnull(NON_ORPHAN.[GroupRepresentativeRecordFlag],'')
				and isnull(CDC.COCE_ID_PrimaryMedical,'') = isnull(NON_ORPHAN.COCE_ID_PrimaryMedical,'')
				and isnull(CDC.COCE_ID_RELATION_PrimaryMedical,'') = isnull(NON_ORPHAN.COCE_ID_RELATION_PrimaryMedical,'')
				and isnull(CDC.COCE_ID_SecondaryMedical,'') = isnull(NON_ORPHAN.COCE_ID_SecondaryMedical,'')
				and isnull(CDC.COCE_ID_RELATION_SecondaryMedical,'') = isnull(NON_ORPHAN.COCE_ID_RELATION_SecondaryMedical,'')

				and isnull(CDC.COCE_ID_PrimaryDental,'') = isnull(NON_ORPHAN.COCE_ID_PrimaryDental,'')
				and isnull(CDC.COCE_ID_RELATION_PrimaryDental,'') = isnull(NON_ORPHAN.COCE_ID_RELATION_PrimaryDental,'')
				and isnull(CDC.COCE_ID_SecondaryDental,'') = isnull(NON_ORPHAN.COCE_ID_SecondaryDental,'')
				and isnull(CDC.COCE_ID_RELATION_SecondaryDental,'') = isnull(NON_ORPHAN.COCE_ID_RELATION_SecondaryDental,'')
			

				and isnull(CDC.ADTL_ACCID_BEN_IND,'') = isnull(NON_ORPHAN.ADTL_ACCID_BEN_IND,'')
				and isnull(CDC.ALT_CARE_BEN_IND,'') = isnull(NON_ORPHAN.ALT_CARE_BEN_IND,'')
				and isnull(CDC.CHIRO_BEN_IND,'') = isnull(NON_ORPHAN.CHIRO_BEN_IND,'')
				and isnull(CDC.MED_BEN_IND,'') = isnull(NON_ORPHAN.MED_BEN_IND,'')
				and isnull(CDC.RX_BEN_IND,'') = isnull(NON_ORPHAN.RX_BEN_IND,'')
				and isnull(CDC.RX_PART_B_ONLY_BEN_IND,'') = isnull(NON_ORPHAN.RX_PART_B_ONLY_BEN_IND,'')
				and isnull(CDC.PED_VIS_BEN_IND,'') = isnull(NON_ORPHAN.PED_VIS_BEN_IND,'')
				and isnull(CDC.VIS_BEN_IND,'') = isnull(NON_ORPHAN.VIS_BEN_IND,'')
				and isnull(CDC.VIS_EXAM_ONLY_BEN_IND,'') = isnull(NON_ORPHAN.VIS_EXAM_ONLY_BEN_IND,'')
				and isnull(CDC.DEN_BEN_IND,'') = isnull(NON_ORPHAN.DEN_BEN_IND,'')
				and isnull(CDC.DEN_PREV_ONLY_BEN_IND,'') = isnull(NON_ORPHAN.DEN_PREV_ONLY_BEN_IND,'')
				and isnull(CDC.PED_DEN_BEN_IND,'') = isnull(NON_ORPHAN.PED_DEN_BEN_IND,'')
				and isnull(CDC.ORTHOD_BEN_IND,'') = isnull(NON_ORPHAN.ORTHOD_BEN_IND,'')
				and isnull(CDC.SalesRepIDAsAgency,'') = isnull(NON_ORPHAN.SalesRepIDAsAgency,'')
				and isnull(CDC.DEN_ONLY_IND,'') = isnull(NON_ORPHAN.DEN_ONLY_IND,'')
				and isnull(CDC.DEN_SELF_FUND_IND,'') = isnull(NON_ORPHAN.DEN_SELF_FUND_IND,'')
				and isnull(CDC.GRP_CONTIN_CD,'') = isnull(NON_ORPHAN.GRP_CONTIN_CD,'')
				and isnull(CDC.GRP_SIZE_CD,'') = isnull(NON_ORPHAN.GRP_SIZE_CD,'')
				and isnull(CDC.RETRO_PREMIUM_IND,'') = isnull(NON_ORPHAN.RETRO_PREMIUM_IND,'')
				and isnull(CDC.MedicalCOSC_CALC_METH,'') = isnull(NON_ORPHAN.MedicalCOSC_CALC_METH,'')
				and isnull(CDC.MedicalCOST_AMT ,'') = isnull(NON_ORPHAN.MedicalCOST_AMT,'')
				and isnull(CDC.MedicalCOST_PCT,'') = isnull(NON_ORPHAN.MedicalCOST_PCT,'')
				and isnull(CDC.DentalCOSC_CALC_METH,'') = isnull(NON_ORPHAN.DentalCOSC_CALC_METH,'')
				and isnull(CDC.DentalCOST_AMT,'') = isnull(NON_ORPHAN.DentalCOST_AMT,'')
				and isnull(CDC.DentalCOST_PCT,'') = isnull(NON_ORPHAN.DentalCOST_PCT,'')
				and isnull(CDC.PSRatingArea,'') = isnull(NON_ORPHAN.PSRatingArea,'') --collate SQL_Latin1_General_CP1_CI_AS
				and isnull(CDC.PSERatingArea,'') = isnull(NON_ORPHAN.PSERatingArea,'')
				and isnull(CDC.CMSRatingArea,'') = isnull(NON_ORPHAN.CMSRatingArea,'')
				and isnull(CDC.ACARatingArea,'') = isnull(NON_ORPHAN.ACARatingArea,'')
				and isnull(CDC.MedicalContractRateID,'') = isnull(NON_ORPHAN.MedicalContractRateID,'')
				and isnull(CDC.RxContractRateID,'') = isnull(NON_ORPHAN.RxContractRateID,'')
				and isnull(CDC.DentalContractRateID,'') = isnull(NON_ORPHAN.DentalContractRateID,'')
				and isnull(CDC.VisionContractRateID,'') = isnull(NON_ORPHAN.VisionContractRateID,'')
				and isnull(CDC.ChiroContractRateID,'') = isnull(NON_ORPHAN.ChiroContractRateID,'')
				and isnull(CDC.AltCareContractRateID,'') = isnull(NON_ORPHAN.AltCareContractRateID,'')
				and isnull(CDC.AdtlAccContractRateID,'') = isnull(NON_ORPHAN.AdtlAccContractRateID,'')
				and isnull(CDC.OrthodContractRateID,'') = isnull(NON_ORPHAN.OrthodContractRateID,'')

		where
			NON_ORPHAN.[GRGR_CK] is null	--record does not exist in new load
			and
			CDC.[ACTION] <> 'ORPHAN'	--don't compare previously orphaned records

	INSERT INTO HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad_CDC
	select 
		NEW.[YEAR_MONTH]
		  ,NEW.[YEAR_MONTH_1ST]
		  ,NEW.[GRGR_CK]
		  ,NEW.[GRGR_ID]
		  ,NEW.[SGSG_CK]
		  ,NEW.[SGSG_ID]
		  ,NEW.[CSCS_ID]
		  ,NEW.[CSPD_CAT_Medical]
		  ,NEW.[CSCS_ID_Medical]
		  ,NEW.[CSPI_ID_Medical]
		  ,NEW.[PDPD_ID_Medical]
		  ,NEW.[CSPD_CAT_Rx]
		  ,NEW.[CSCS_ID_Rx]
		  ,NEW.[CSPI_ID_Rx]
		  ,NEW.[PDPD_ID_Rx]
		  ,NEW.[CSPD_CAT_Dental]
		  ,NEW.[CSCS_ID_Dental]
		  ,NEW.[CSPI_ID_Dental]
		  ,NEW.[PDPD_ID_Dental]
		  ,NEW.[CSPD_CAT_Vision]
		  ,NEW.[CSCS_ID_Vision]
		  ,NEW.[CSPI_ID_Vision]
		  ,NEW.[PDPD_ID_Vision]
		  ,NEW.[GroupRepresentativeRecordFlag]
		  ,NEW.[COCE_ID_PrimaryMedical]
		  ,NEW.[COCE_ID_RELATION_PrimaryMedical]
		  ,NEW.[COCE_ID_SecondaryMedical]
		  ,NEW.[COCE_ID_RELATION_SecondaryMedical]

		  ,NEW.[COCE_ID_PrimaryDental]
		  ,NEW.[COCE_ID_RELATION_PrimaryDental]
		  ,NEW.[COCE_ID_SecondaryDental]
		  ,NEW.[COCE_ID_RELATION_SecondaryDental]

		  ,NEW.[ADTL_ACCID_BEN_IND]
		  ,NEW.[ALT_CARE_BEN_IND]
		  ,NEW.[CHIRO_BEN_IND]
		  ,NEW.[MED_BEN_IND]
		  ,NEW.[RX_BEN_IND]
		  ,NEW.[RX_PART_B_ONLY_BEN_IND]
		  ,NEW.[PED_VIS_BEN_IND]
		  ,NEW.[VIS_BEN_IND]
		  ,NEW.[VIS_EXAM_ONLY_BEN_IND]
		  ,NEW.[DEN_BEN_IND]
		  ,NEW.[DEN_PREV_ONLY_BEN_IND]
		  ,NEW.[PED_DEN_BEN_IND]
		  ,NEW.[ORTHOD_BEN_IND]
		  ,NEW.[SalesRepIDAsAgency]
		  ,NEW.[DEN_ONLY_IND]
		  ,NEW.[DEN_SELF_FUND_IND]
		  ,NEW.[GRP_CONTIN_CD]
		  ,NEW.[GRP_SIZE_CD]
		  ,NEW.RETRO_PREMIUM_IND
		  ,NEW.[MedicalCOSC_CALC_METH]
		  ,NEW.[MedicalCOST_AMT]
		  ,NEW.[MedicalCOST_PCT]
		  ,NEW.[DentalCOSC_CALC_METH]
		  ,NEW.[DentalCOST_AMT]
		  ,NEW.[DentalCOST_PCT]
		  ,NEW.[PSRatingArea]
		  ,NEW.[PSERatingArea]
		  ,NEW.[CMSRatingArea]
		  ,NEW.[ACARatingArea]
		  ,NEW.[MedicalContractRateID]
		  ,NEW.[RxContractRateID]
		  ,NEW.[DentalContractRateID]
		  ,NEW.[VisionContractRateID]
		  ,NEW.[ChiroContractRateID]
		  ,NEW.[AltCareContractRateID]
		  ,NEW.[AdtlAccContractRateID]
		  ,NEW.[OrthodContractRateID]
		  ,'NEW' as [ACTION]
		  ,@updateDateGYF as [ACTION_DT]
	from HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad NEW
			left join HPXR_STAGE.stage.EligibilityCombinationsFlattenedGroupLoad_CDC CDC
				on CDC.[YEAR_MONTH] = NEW.[YEAR_MONTH]
				and CDC.[YEAR_MONTH_1ST] = NEW.[YEAR_MONTH_1ST]
				and CDC.[GRGR_CK] = NEW.[GRGR_CK]
				and CDC.[GRGR_ID] = NEW.[GRGR_ID]
				and CDC.[SGSG_CK] = NEW.[SGSG_CK]
				and CDC.[SGSG_ID] = NEW.[SGSG_ID]
				and CDC.[CSCS_ID] = NEW.[CSCS_ID]
				and isnull(CDC.[CSPD_CAT_Medical],'') = isnull(NEW.[CSPD_CAT_Medical],'')
				and isnull(CDC.[CSCS_ID_Medical],'') = isnull(NEW.[CSCS_ID_Medical],'')
				and isnull(CDC.[CSPI_ID_Medical],'') = isnull(NEW.[CSPI_ID_Medical],'')
				and isnull(CDC.[PDPD_ID_Medical],'') = isnull(NEW.[PDPD_ID_Medical],'')
				and isnull(CDC.[CSPD_CAT_Rx],'') = isnull(NEW.[CSPD_CAT_Rx],'')
				and isnull(CDC.[CSCS_ID_Rx],'') = isnull(NEW.[CSCS_ID_Rx],'')
				and isnull(CDC.[CSPI_ID_Rx],'') = isnull(NEW.[CSPI_ID_Rx],'')
				and isnull(CDC.[PDPD_ID_Rx],'') = isnull(NEW.[PDPD_ID_Rx],'')
				and isnull(CDC.[CSPD_CAT_Dental],'') = isnull(NEW.[CSPD_CAT_Dental],'')
				and isnull(CDC.[CSCS_ID_Dental],'') = isnull(NEW.[CSCS_ID_Dental],'') 
				and isnull(CDC.[CSPI_ID_Dental],'') = isnull(NEW.[CSPI_ID_Dental],'')
				and isnull(CDC.[PDPD_ID_Dental],'') = isnull(NEW.[PDPD_ID_Dental],'')
				and isnull(CDC.[CSPD_CAT_Vision],'') = isnull(NEW.[CSPD_CAT_Vision],'')
				and isnull(CDC.[CSCS_ID_Vision],'') = isnull(NEW.[CSCS_ID_Vision],'')
				and isnull(CDC.[CSPI_ID_Vision],'') = isnull(NEW.[CSPI_ID_Vision],'') 
				and isnull(CDC.[PDPD_ID_Vision],'') = isnull(NEW.[PDPD_ID_Vision],'') 
				and isnull(CDC.[GroupRepresentativeRecordFlag],'') = isnull(NEW.[GroupRepresentativeRecordFlag],'')
					and isnull(CDC.COCE_ID_PrimaryMedical,'') = isnull(NEW.COCE_ID_PrimaryMedical,'')
				and isnull(CDC.COCE_ID_RELATION_PrimaryMedical,'') = isnull(NEW.COCE_ID_RELATION_PrimaryMedical,'')
				and isnull(CDC.COCE_ID_SecondaryMedical,'') = isnull(NEW.COCE_ID_SecondaryMedical,'')
				and isnull(CDC.COCE_ID_RELATION_SecondaryMedical,'') = isnull(NEW.COCE_ID_RELATION_SecondaryMedical,'')

				and isnull(CDC.COCE_ID_PrimaryDental,'') = isnull(NEW.COCE_ID_PrimaryDental,'')
				and isnull(CDC.COCE_ID_RELATION_PrimaryDental,'') = isnull(NEW.COCE_ID_RELATION_PrimaryDental,'')
				and isnull(CDC.COCE_ID_SecondaryDental,'') = isnull(NEW.COCE_ID_SecondaryDental,'')
				and isnull(CDC.COCE_ID_RELATION_SecondaryDental,'') = isnull(NEW.COCE_ID_RELATION_SecondaryDental,'')

				and isnull(CDC.ADTL_ACCID_BEN_IND,'') = isnull(NEW.ADTL_ACCID_BEN_IND,'')
				and isnull(CDC.ALT_CARE_BEN_IND,'') = isnull(NEW.ALT_CARE_BEN_IND,'')
				and isnull(CDC.CHIRO_BEN_IND,'') = isnull(NEW.CHIRO_BEN_IND,'')
				and isnull(CDC.MED_BEN_IND,'') = isnull(NEW.MED_BEN_IND,'')
				and isnull(CDC.RX_BEN_IND,'') = isnull(NEW.RX_BEN_IND,'')
				and isnull(CDC.RX_PART_B_ONLY_BEN_IND,'') = isnull(NEW.RX_PART_B_ONLY_BEN_IND,'')
				and isnull(CDC.PED_VIS_BEN_IND,'') = isnull(NEW.PED_VIS_BEN_IND,'')
				and isnull(CDC.VIS_BEN_IND,'') = isnull(NEW.VIS_BEN_IND,'')
				and isnull(CDC.VIS_EXAM_ONLY_BEN_IND,'') = isnull(NEW.VIS_EXAM_ONLY_BEN_IND,'')
				and isnull(CDC.DEN_BEN_IND,'') = isnull(NEW.DEN_BEN_IND,'')
				and isnull(CDC.DEN_PREV_ONLY_BEN_IND,'') = isnull(NEW.DEN_PREV_ONLY_BEN_IND,'')
				and isnull(CDC.PED_DEN_BEN_IND,'') = isnull(NEW.PED_DEN_BEN_IND,'')
				and isnull(CDC.ORTHOD_BEN_IND,'') = isnull(NEW.ORTHOD_BEN_IND,'')
				and isnull(CDC.SalesRepIDAsAgency,'') = isnull(NEW.SalesRepIDAsAgency,'')
				and isnull(CDC.DEN_ONLY_IND,'') = isnull(NEW.DEN_ONLY_IND,'')
				and isnull(CDC.DEN_SELF_FUND_IND,'') = isnull(NEW.DEN_SELF_FUND_IND,'')
				and isnull(CDC.GRP_CONTIN_CD,'') = isnull(NEW.GRP_CONTIN_CD,'')
				and isnull(CDC.GRP_SIZE_CD,'') = isnull(NEW.GRP_SIZE_CD,'')
				and isnull(CDC.RETRO_PREMIUM_IND,'') = isnull(NEW.RETRO_PREMIUM_IND,'')
				
				and isnull(CDC.MedicalCOSC_CALC_METH,'') = isnull(NEW.MedicalCOSC_CALC_METH,'')
				and isnull(CDC.MedicalCOST_AMT ,'') = isnull(NEW.MedicalCOST_AMT,'')
				and isnull(CDC.MedicalCOST_PCT,'') = isnull(NEW.MedicalCOST_PCT,'')
				and isnull(CDC.DentalCOSC_CALC_METH,'') = isnull(NEW.DentalCOSC_CALC_METH,'')
				and isnull(CDC.DentalCOST_AMT,'') = isnull(NEW.DentalCOST_AMT,'')
				and isnull(CDC.DentalCOST_PCT,'') = isnull(NEW.DentalCOST_PCT,'')
				and isnull(CDC.PSRatingArea,'') = isnull(NEW.PSRatingArea,'') --collate SQL_Latin1_General_CP1_CI_AS
				and isnull(CDC.PSERatingArea,'') = isnull(NEW.PSERatingArea,'')
				and isnull(CDC.CMSRatingArea,'') = isnull(NEW.CMSRatingArea,'')
				and isnull(CDC.ACARatingArea,'') = isnull(NEW.ACARatingArea,'')
				and isnull(CDC.MedicalContractRateID,'') = isnull(NEW.MedicalContractRateID,'')
				and isnull(CDC.RxContractRateID,'') = isnull(NEW.RxContractRateID,'')
				and isnull(CDC.DentalContractRateID,'') = isnull(NEW.DentalContractRateID,'')
				and isnull(CDC.VisionContractRateID,'') = isnull(NEW.VisionContractRateID,'')
				and isnull(CDC.ChiroContractRateID,'') = isnull(NEW.ChiroContractRateID,'')
				and isnull(CDC.AltCareContractRateID,'') = isnull(NEW.AltCareContractRateID,'')
				and isnull(CDC.AdtlAccContractRateID,'') = isnull(NEW.AdtlAccContractRateID,'')
				and isnull(CDC.OrthodContractRateID,'') = isnull(NEW.OrthodContractRateID,'')
				and CDC.[ACTION] <> 'ORPHAN'	--exclude previously orphaned records
		where
			CDC.GRGR_CK is null	--record does not exist in CDC table



--select *
--from FACETS.dbo.CMC_BLEI_ENTY_INFO
--where BLEI_CK in
--(
--254340
--,253812
--)

--select *
--from HPXR.dbo.FACETS_DATA_DICTIONARY
--where COLUMN_NAME = 'BLEI_BILL_LEVEL'

/*
select 
	*
	,case
			when COAG_TERM_DT_Secondary >= lead(COAG_EFF_DT_Secondary,1,null) OVER(PARTITION BY BLEI_CK,GRGR_CK,SGSG_CK,GRGR_ID,BEIN_ORIG_EFF_DT,BEIN_TERM_DT,COAR_ID,BLCO_EFF_DT,BLCO_TERM_DT,CSPI_ID ORDER BY COAG_EFF_DT_Secondary,COAG_TERM_DT_Secondary) 
			then lead(dateadd(dd,-1,COAG_EFF_DT_Secondary),1,null) OVER(PARTITION BY BLEI_CK,GRGR_CK,SGSG_CK,GRGR_ID,BEIN_ORIG_EFF_DT,BEIN_TERM_DT,COAR_ID,BLCO_EFF_DT,BLCO_TERM_DT,CSPI_ID ORDER BY COAG_EFF_DT_Secondary,COAG_TERM_DT_Secondary) 
			else COAG_TERM_DT_Secondary
		end 
from #AgentsAgencySecondaryMedical
where GRGR_ID = 'G0035970'
and '2018-01-01' between BLCO_EFF_DT and BLCO_TERM_DT
and '2018-01-01' between COAG_EFF_DT_Secondary and COAG_TERM_DT_Secondary
and '2018-01-01' between COER_EFF_DT_Secondary and COER_TERM_DT_Secondary
order by SGSG_CK,CSPI_ID

select *
from #AgentsAgencySecondaryMedical
where GRGR_ID = 'G0035970'
and '2018-01-01' between BLCO_EFF_DT and BLCO_TERM_DT
and '2018-01-01' between COAG_EFF_DT_Secondary and COAG_TERM_DT_Secondary
and '2018-01-01' between COER_EFF_DT_Secondary and COER_TERM_DT_Secondary
order by SGSG_CK,CSPI_ID

select *
from FACETS.dbo.CMC_COCE_COMM_ENTY
where COCE_ID in
(
	'P00002301   '
	,'P00213101   '
)

select *
from FACETS.dbo.CMC_BLCO_COMM_ITEM
where COAR_ID like 'G0031210%'



select *
from #CMC_BLCO_COMM_ITEM
where COAR_ID like 'G0016357%'

select *
from FACETS.dbo.CMC_COCI_COMN_INFO
where COCI_ID in
(
'P000023     '
,'P002131     '
)


select YEAR_MONTH,GRGR_CK,SGSG_CK,CSCS_ID,CSPI_ID_Medical,CSPI_ID_Dental,CSPI_ID_Rx,CSPI_ID_Vision,count(*)
from (select distinct * from #GroupDets) foo
group by YEAR_MONTH,GRGR_CK,SGSG_CK,CSCS_ID,CSPI_ID_Medical,CSPI_ID_Dental,CSPI_ID_Rx,CSPI_ID_Vision
having count(*) > 1
select *
from #GroupDets

select YEAR_MONTH,GRGR_CK,SGSG_CK,CSCS_ID,count(*)
from #GroupDets
where GroupRepresentativeRecordFlag = 'Y'
	--and YEAR_MONTH between 201001 and 202001
group by YEAR_MONTH,GRGR_CK,SGSG_CK,CSCS_ID
having count(*) > 1



select YEAR_MONTH,GRGR_CK,SGSG_CK,CSCS_ID,count(*)
from HPXR_STAGE.stage.EligibilityCombinationsFlattened
where GroupRepresentativeRecordFlag = 'Y'
	--and YEAR_MONTH between 201001 and 202001
group by YEAR_MONTH,GRGR_CK,SGSG_CK,CSCS_ID
having count(*) > 1

select *
from HPXR_STAGE.stage.EligibilityCombinationsFlattened
select distinct *
from #GroupDets
where 
	YEAR_MONTH = 201508
and GRGR_CK = '13984'
and SGSG_CK = 15330
and CSCS_ID = 1011

select *
from #Commissions

where GRGR_ID = 'G0035685'
and SGSG_ID = 'P001'
and '2015-12-01' between BLCO_EFF_DT and BLCO_TERM_DT
and '2015-12-01' between COAG_EFF_DT and COAG_TERM_DT
order by BLCO_EFF_DT

SELECT distinct
	BEIN.BLEI_CK,
	BEIN.SGSG_ID as SGSG_ID
	,COST.COST_PCT as COST_PCT
	,COST.COST_AMT as COST_AMT
	,COST.COSC_CALC_METH as COSC_CALC_METH
	,BEIN.GRGR_ID as GRGR_ID
	,BLCO.CSPI_ID as CSPI_ID
	,BLCO.BLCO_EFF_DT as BLCO_EFF_DT
	,BLCO.BLCO_TERM_DT as BLCO_TERM_DT
	,COAG.COAG_EFF_DT as COAG_EFF_DT
	,COAG.COAG_TERM_DT as COAG_TERM_DT
	,COAG.COAR_ID
	,COAG.COSC_ID
	,COST.COSD_EFF_DT as COSD_EFF_DT
	,COST.COSD_TERM_DT as COSD_TERM_DT
	,COST.*
	,BLCO.*
FROM FACETS.dbo.CDS_BEIN_BL_INDIC AS BEIN
	JOIN #CMC_BLCO_COMM_ITEM AS BLCO
		ON BEIN.BLEI_CK = BLCO.BLEI_CK
	JOIN #CMC_COAG_AGREEMENT AS COAG
		ON BLCO.COAR_ID = COAG.COAR_ID
	JOIN #CMC_COST_COSC_TIER AS COST
			ON COAG.COSC_ID = COST.COSC_ID
WHERE 
	COST.COSD_EFF_DT < COAG.COAG_TERM_DT
	AND COAG.COSC_ID NOT IN ('1010','3000')		-- 'DO NOT USE' & 'ZERO COMMISSION'
	AND BLCO.BLCO_EFF_DT <> BLCO.BLCO_TERM_DT
	AND COAG.COAG_EFF_DT <> COAG.COAG_TERM_DT
	and BEIN.SBSB_CK = 0	--Don't pull Indiviuals
	and COAG.COAG_MCTR_ETYP in ('PGEN','PNEG')
	and
GRGR_ID = 'G0035685'
and SGSG_ID = 'P001'
and '2015-12-01' between BLCO_EFF_DT and BLCO_TERM_DT
and '2015-12-01' between COAG_EFF_DT and COAG_TERM_DT

select 
	BEIN.SGSG_ID as SGSG_ID
	,COST.COST_PCT as COST_PCT
	,COST.COST_AMT as COST_AMT
	,COST.COSC_CALC_METH as COSC_CALC_METH
	,BEIN.GRGR_ID as GRGR_ID
	,BLCO.CSPI_ID as CSPI_ID
	,BLCO.BLCO_EFF_DT as BLCO_EFF_DT
	,BLCO.BLCO_TERM_DT as BLCO_TERM_DT
	,COAG.COAG_EFF_DT as COAG_EFF_DT
	,COAG.COAG_TERM_DT as COAG_TERM_DT
	,COAG.COAR_ID
	,COAG.COSC_ID
	,COST.COSD_EFF_DT as COSD_EFF_DT
	,COST.COSD_TERM_DT as COSD_TERM_DT
	,COST.*
FROM FACETS.dbo.CDS_BEIN_BL_INDIC AS BEIN
	JOIN #CMC_BLCO_COMM_ITEM AS BLCO
		ON BEIN.BLEI_CK = BLCO.BLEI_CK
	JOIN #CMC_COAG_AGREEMENT AS COAG
		ON BLCO.COAR_ID = COAG.COAR_ID
	JOIN #CMC_COST_COSC_TIER AS COST
			ON COAG.COSC_ID = COST.COSC_ID
where
	COST.COSD_EFF_DT < COAG.COAG_TERM_DT
	AND COAG.COSC_ID NOT IN ('1010','3000')		-- 'DO NOT USE' & 'ZERO COMMISSION'
	AND BLCO.BLCO_EFF_DT <> BLCO.BLCO_TERM_DT
	AND COAG.COAG_EFF_DT <> COAG.COAG_TERM_DT
	and BEIN.SBSB_CK = 0	--Don't pull Indiviuals
	and COAG.COAG_MCTR_ETYP in ('PGEN','PNEG')
	and COAG.COAR_ID like BEIN.GRGR_ID+'%'	--Make sure they match - if not then likely we have an issue with hwo this record was created in Facets

select *
from FACETS.dbo.CMC_COAG_AGREEMENT
where COAR_ID like 'G0031210%'
order by COAG_EFF_DT

select *
from #CMC_COAG_AGREEMENT
where COAR_ID like  'G0031210%'
select *
from #GroupDets
where 
	YEAR_MONTH = 201804
and GRGR_CK = '20509'
and SGSG_CK = 22802
and CSCS_ID = 1001

select *
from #ContractRatesMaxRate
where
GRGR_ID = 'G0037173'
and YEAR_MONTH = 201812


select *
from #Commissions
where GRGR_ID = 'G0035970'
and SGSG_ID = 'P001'
and CSPI_ID = 'PM1Z1137'
select *
from #AgentsAgencyPrimaryMedical
where 

select *
from #AgentsAgencyPrimaryMedical
where
  GRGR_CK = '19021'
and SGSG_CK = 21163
and '2018-01-01' between BLCO_EFF_DT and BLCO_TERM_DT
and '2018-01-01' between COAG_EFF_DT_Primary and COAG_TERM_DT_Primary
and '2018-01-01' between COER_EFF_DT_Primary and COER_TERM_DT_Primary
and CSPI_ID = 'CM3P0065'

select *
from #AgentsAgencyPrimaryMedical
where GRGR_CK = '356'
and SGSG_CK = 358
and '2012-07-01' between BLCO_EFF_DT and BLCO_TERM_DT
and '2012-07-01' between COAG_EFF_DT_Primary and COAG_TERM_DT_Primary
and '2012-07-01' between COER_EFF_DT_Primary and COER_TERM_DT_Primary

select *
from FACETS.dbo.CMC_COER_RELATION
where COCE_ID = 'P00414401   '

select *
from #GroupDets
where GRGR_ID = 'G0036640'



select 
	GRGR_ID
	,PDPD_ID
	,YEAR_MONTH
	,CodeID
	,count(*)
from #ContractRatesMaxRate
group by
	GRGR_ID
	,PDPD_ID
	,YEAR_MONTH
	,CodeID
having count(*) > 1

*/
/*****************************************************************************/
--select POLICY_NUM
--from GROUP_SUBGRP_DIM
--where GRP_ID = 'G0020002'

--create clustered index BEN_COV_STAGE_IX01 on HPXR_STAGE.stage.BEN_COV_STAGE(GRP_ID,YEAR_MONTH,PROD_ID,CLASS_ID,CLASS_PLAN_ID,PROD_CAT_CD)

--create nonclustered  index BEN_COV_STAGE_IX02 on 
--	HPXR_STAGE.stage.BEN_COV_STAGE(PROD_CAT_CD,GRP_ID,YEAR_MONTH,PROD_ID,CLASS_ID,CLASS_PLAN_ID)
--	INCLUDE (
--		[MED_BEN_IND]
--		,[RX_BEN_IND]
--		,[VIS_BEN_IND]
--		,[VIS_EXAM_ONLY_BEN_IND]
--		,[DEN_BEN_IND]
--		,[DEN_PREV_ONLY_BEN_IND]
--		,[ORTHOD_BEN_IND]
--		,[ADTL_ACCID_BEN_IND]
--		,[CHIRO_BEN_IND]
--		,[ALT_CARE_BEN_IND]
--		,[PED_DEN_BEN_IND]
--		,[PED_VIS_BEN_IND]
--		,[RX_PART_B_ONLY_BEN_IND]
--	)

--create clustered index GROUP_HIS_STAGE_IX01	 on HPXR_STAGE.stage.GROUP_HIST_STAGE(GRP_ID,SUBGRP_ID,YEAR_MONTH)

--select *
--from PSE.dbo.ClientGroupAgent
--where ClientID = '241'
--order by EffectiveDate
		

END
GO


