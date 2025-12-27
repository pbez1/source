

USE [HPXR]
GO


/****** Object:  StoredProcedure [dbo].[spEligibilityCombinations]    Script Date: 3/24/2014 3:24:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 
-- Description:	Returns a distinct set of Member eligibility across products\plans\etc for use in the Group YearMo fact table
-- Change Log
-- Date			User			Description of Change
-- 2019-07-01	James Hanson	Initial Creation
-- =============================================

--exec spEligibilityCombinations

CREATE OR ALTER PROCEDURE [dbo].[spEligibilityCombinations] 
	 
as
BEGIN

	set nocount on;
	
	declare @yearMonthStart int = 201001	
	/*****************************************************************************************************************************************************************************/
	--Get Eligiblity by Member
	drop table if exists #EligByMember

	select 	
		CMC_MEPE_PRCS_ELIG.MEME_CK
		,CMC_MEPE_PRCS_ELIG.GRGR_CK
		,g.GRGR_ID
		,CMC_MEPE_PRCS_ELIG.CSCS_ID
		,CMC_MEPE_PRCS_ELIG.CSPD_CAT
		,CMC_MEPE_PRCS_ELIG.SGSG_CK
		,sgsg.SGSG_ID
		,CMC_MEPE_PRCS_ELIG.CSPI_ID
		,CMC_MEPE_PRCS_ELIG.PDPD_ID
		,DATE_DIM.YEAR_MONTH
		
	INTO #EligByMember
	from FACETS.dbo.CMC_MEPE_PRCS_ELIG 
		join HPXR.dbo.DATE_DIM
			on DAY_OF_MONTH = 1
			and DATE_VALUE <= dateadd(mm,4,getdate())
			--and DATE_DIM.DATE_VALUE >= '2018-01-01'	--Testing
			and DATE_DIM.YEAR_MONTH between convert(int,convert(varchar(6),CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT,112)) and convert(int,convert(varchar(6),CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT,112))
		join FACETS.dbo.CMC_GRGR_GROUP g
			on CMC_MEPE_PRCS_ELIG.GRGR_CK = g.GRGR_CK
		join FACETS.dbo.CMC_SGSG_SUB_GROUP sgsg
			on CMC_MEPE_PRCS_ELIG.SGSG_CK = sgsg.SGSG_CK
	where
		--CMC_MEPE_PRCS_ELIG.GRGR_CK = 21063	--For Testing
		--and
		convert(int,convert(varchar(6),CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT,112)) >= @yearMonthStart	--Temp Date For Testing (using all dates drains tempdb in dwetldv)
		and
		CMC_MEPE_PRCS_ELIG.MEPE_ELIG_IND = 'Y'
		and
		CMC_MEPE_PRCS_ELIG.CSPD_CAT in ('M','K','D','V')	--Only return Medical, Rx, Dental and Vision Coverage (no waivers, etc)
		and 
		CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT < CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT
		and 
		--g.GRGR_ID not like 'GA%'	--exclude Medicare
		--and
		--g.GRGR_ID not like 'NA%'	--exclude Medicare
		--and
		--g.GRGR_ID not like 'NK%'	--exclude Medicaid
		--and
		--g.GRGR_ID not like 'N0%'	--Exclude Individual
		--and
		--g.GRGR_ID not like 'NE%'	--Exclude Individual ACA
		--and
		g.GRGR_ID not	in
		(
			'G9999999'	--Dummy Group Claims Sendbacks
			,'GA999999'	--Dummy Government Claims Sendbacks
			,'NK999999'	--Dummy Medicaid Claims Sendbacks
			,'GS999999'	--Send Back Group
			,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
		)
		and
		CMC_MEPE_PRCS_ELIG.GRGR_CK <> ''
		and
		CMC_MEPE_PRCS_ELIG.CSPI_ID <> ''
		and
		CMC_MEPE_PRCS_ELIG.PDPD_ID <> ''
		and
		CMC_MEPE_PRCS_ELIG.CSPD_CAT <> ''
		and
		CMC_MEPE_PRCS_ELIG.CSCS_ID <> ''
		
	group by
		CMC_MEPE_PRCS_ELIG.MEME_CK
		,CMC_MEPE_PRCS_ELIG.GRGR_CK
		,g.GRGR_ID
		,CMC_MEPE_PRCS_ELIG.CSCS_ID
		,CMC_MEPE_PRCS_ELIG.CSPD_CAT
		,CMC_MEPE_PRCS_ELIG.SGSG_CK
		,sgsg.SGSG_ID
		,CMC_MEPE_PRCS_ELIG.CSPI_ID
		,CMC_MEPE_PRCS_ELIG.PDPD_ID
		,DATE_DIM.YEAR_MONTH
	
	create clustered index EligByMember_Index1 on #EligByMember(MEME_CK,GRGR_CK,SGSG_CK,CSCS_ID,YEAR_MONTH)

	
	
	/*****************************************************************************************************************************************************************************/
	--Distinct Member Group,Class,Plan,SubGroup,Product,YearMo combos from Member Eligiblity
	drop table if exists #distinctSetElig
	
	select distinct
		cp.MEME_CK
		,cp.GRGR_CK
		,cp.GRGR_ID
		,cp.SGSG_CK
		,cp.SGSG_ID
		,cp.CSCS_ID
		,cp.YEAR_MONTH
	INTO #distinctSetElig
	from #EligByMember cp

	/*****************************************************************************************************************************************************************************/
	--Eligiblity by Group w PSE Contract
	
	drop table if exists #EligByGroup

	select 	
		em.GRGR_CK
		,em.GRGR_ID
		,em.CSCS_ID
		,CSPD_CAT
		,SGSG_CK
		,em.SGSG_ID
		,CSPI_ID
		,PDPD_ID
		,YEAR_MONTH
		,count(MEME_CK) as MemberCount
		
	INTO #EligByGroup
	from #EligByMember em
		join FACETS.dbo.CMC_GRGR_GROUP g
			on em.GRGR_CK = g.GRGR_CK
	where
		g.GRGR_ID not like 'GA%'	--exclude Medicare
		and
		g.GRGR_ID not like 'NA%'	--exclude Medicare
		and
		g.GRGR_ID not like 'NK%'	--exclude Medicaid
		and
		g.GRGR_ID not like 'N0%'	--Exclude Individual
		and
		g.GRGR_ID not like 'NE%'	--Exclude Individual ACA
		and
		g.GRGR_ID not	in
		(
			'G9999999'	--Dummy Group Claims Sendbacks
			,'GA999999'	--Dummy Government Claims Sendbacks
			,'NK999999'	--Dummy Medicaid Claims Sendbacks
			,'GS999999'	--Send Back Group
			,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
		)
		--make sure they are setup in PSE otherwise we will get erroneous record
		and exists
		(
			select top 1 1
			from PSE.dbo.Contract as c
				left join PSE.dbo.ContractProduct as p
					on c.ContractID = p.ContractID
			where
				c.ClientID = convert(int,g.GRGR_POL_NO)
				and
				p.PDPD_ID = em.PDPD_ID
				and
				p.CSCS_ID = em.CSCS_ID
				and
				p.CSPI_ID = em.CSPI_ID
				and
				YEAR_MONTH between convert(int,convert(varchar(6),c.BeginDate,112)) and convert(int,convert(varchar(6),c.EndDate,112))
		)
	group by
		em.GRGR_CK
		,em.GRGR_ID
		,em.CSCS_ID
		,CSPD_CAT
		,SGSG_CK
		,em.SGSG_ID
		,CSPI_ID
		,PDPD_ID
		,YEAR_MONTH
	
	create clustered index EligByGroup_Index1 on #EligByGroup(GRGR_CK,SGSG_CK,CSCS_ID,YEAR_MONTH)

	/*****************************************************************************************************************************************************************************/
	--Eligibility based on PSE with Rank
	drop table if exists #EligByPSE_Ranked

	select distinct
		con.GRGR_CK
		,con.GRGR_ID
		,elig.SGSG_CK
		,elig.SGSG_ID
		,DATE_DIM.YEAR_MONTH
		--,cp.ContractProductID
		,cp.CSCS_ID
		,cp.PDPD_ID
		,cp.CSPI_ID
		,cp.CSPD_CAT
		,isnull(elig.MemberCount,0) as MemberCount
		,ROW_NUMBER() OVER(PARTITION BY con.GRGR_CK,con.GRGR_ID,elig.SGSG_CK,DATE_DIM.YEAR_MONTH,cp.CSCS_ID,cp.CSPD_CAT ORDER BY elig.MemberCount desc) as PriorityRank
	INTO #EligByPSE_Ranked
	from PSE.dbo.Contract con
			join PSE.dbo.ContractProduct cp
				on con.ContractID = cp.ContractID
			join HPXR.dbo.DATE_DIM
				on DAY_OF_MONTH = 1
				and DATE_VALUE <= dateadd(mm,4,getdate())
				--and DATE_DIM.DATE_VALUE >= '2018-01-01'	--Testing
				and DATE_DIM.YEAR_MONTH between convert(int,convert(varchar(6),con.BeginDate,112)) and convert(int,convert(varchar(6),con.EndDate,112)) 
			join #EligByGroup elig
				on con.GRGR_CK = elig.GRGR_CK
				and cp.CSCS_ID = elig.CSCS_ID
				and cp.CSPI_ID = elig.CSPI_ID
				and cp.PDPD_ID = elig.PDPD_ID
				and DATE_DIM.YEAR_MONTH = elig.YEAR_MONTH
	where 
		con.GRGR_ID not like 'GA%'	--exclude Medicare
		and
		con.GRGR_ID not like 'NA%'	--exclude Medicare
		and
		con.GRGR_ID not like 'NK%'	--exclude Medicaid
		and
		con.GRGR_ID not like 'N0%'	--Exclude Individual
		and
		con.GRGR_ID not like 'NE%'	--Exclude Individual ACA
		and
		con.GRGR_ID not	in
		(
			'G9999999'	--Dummy Group Claims Sendbacks
			,'GA999999'	--Dummy Government Claims Sendbacks
			,'NK999999'	--Dummy Medicaid Claims Sendbacks
			,'GS999999'	--Send Back Group
			,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
		)
		and
		con.ContractTypeID in
		(
			1	-- Medical
			,2	--Dental
			,4	--Vision
			,5	--Rx
			,104	--Pediatric Dental
		)

	/*****************************************************************************************************************************************************************************/
	--Distinct Set of Group, Subgroup, CSCS and YearMo from PSE Groups
	drop table if exists #distinctSet

	select distinct
		cp.GRGR_CK
		,cp.GRGR_ID
		,cp.SGSG_CK
		,cp.SGSG_ID
		,cp.CSCS_ID
		,cp.YEAR_MONTH
	
	INTO #distinctSetGroupPSE_Ranked
	from #EligByPSE_Ranked cp
	/*****************************************************************************************************************************************************************************/
	--Load Group,Class,Plan,SubGroup,Product,YearMo combos from PSE Groups
	--drop table if exists HPXR_STAGE.stage.EligibilityCombinations
	truncate table HPXR_STAGE.stage.EligibilityCombinations

	INSERT INTO HPXR_STAGE.stage.EligibilityCombinations
	select distinct
		GRGR_CK
		,GRGR_ID
		,CSCS_ID
		,CSPD_CAT
		,SGSG_CK
		,SGSG_ID
		,CSPI_ID
		,PDPD_ID
		,YEAR_MONTH
		,convert(date,convert(varchar(6),YEAR_MONTH)+'01') as YEAR_MONTH_1ST
		,'Y' as GroupRepresentativeRecordFlag
	
	from #EligByGroup


	/*****************************************************************************************************************************************************************************/
	--Load Group,Class,Plan,SubGroup,Product,YearMo combos from Member Eligiblity
	
	
	INSERT INTO HPXR_STAGE.stage.EligibilityCombinations
	select distinct
		GRGR_CK
		,GRGR_ID
		,CSCS_ID
		,CSPD_CAT
		,SGSG_CK
		,SGSG_ID
		,CSPI_ID
		,PDPD_ID
		,YEAR_MONTH
		,convert(date,convert(varchar(6),YEAR_MONTH)+'01') as YEAR_MONTH_1ST
		,'N' as GroupRepresentativeRecordFlag
	from #EligByMember em
	where 
		not exists
		(
			select top 1 1
			from  HPXR_STAGE.stage.EligibilityCombinations sub
			where 
				sub.GRGR_CK = em.GRGR_CK
				and
				sub.SGSG_CK = em.SGSG_CK
				and
				sub.CSCS_ID = em.CSCS_ID
				and
				sub.CSPI_ID = em.CSPI_ID
				and
				sub.CSPD_CAT = em.CSPD_CAT
				and
				sub.PDPD_ID = em.PDPD_ID
				and
				sub.YEAR_MONTH = em.YEAR_MONTH
		)
	/*****************************************************************************************************************************************************************************/

	Truncate Table HPXR_STAGE.stage.EligibilityCombinationsFlattened

	--Load in PSE Representative Group Flattened Record
	INSERT INTO HPXR_STAGE.stage.EligibilityCombinationsFlattened
	select distinct
		con.YEAR_MONTH
		,convert(date,convert(varchar(6),con.YEAR_MONTH)+'01') as YEAR_MONTH_1ST
		,con.GRGR_CK
		,con.GRGR_ID
		,con.SGSG_CK
		,con.SGSG_ID
		,con.CSCS_ID
		
		,medical.CSPD_CAT as CSPD_CAT_Medical
		,medical.CSCS_ID as CSCS_ID_Medical
		,medical.CSPI_ID as CSPI_ID_Medical
		,medical.PDPD_ID as PDPD_ID_Medical

		,rx.CSPD_CAT as CSPD_CAT_Rx
		,rx.CSCS_ID as CSCS_ID_Rx
		,rx.CSPI_ID as CSPI_ID_Rx
		,rx.PDPD_ID as PDPD_ID_Rx
		,den.CSPD_CAT as CSPD_CAT_Dental
		,den.CSCS_ID as CSCS_ID_Dental
		,den.CSPI_ID as CSPI_ID_Dental
		,den.PDPD_ID as PDPD_ID_Dental
		,vis.CSPD_CAT as CSPD_CAT_Vision
		,vis.CSCS_ID as CSCS_ID_Vision
		,vis.CSPI_ID as CSPI_ID_Vision
		,vis.PDPD_ID as PDPD_ID_Vision
		,'Y' as GroupRepresentativeRecordFlag
	
	from  #distinctSetGroupPSE_Ranked con
		left join #EligByPSE_Ranked medical
			on medical.GRGR_CK = con.GRGR_CK
			and medical.SGSG_CK = con.SGSG_CK
			and medical.CSCS_ID = con.CSCS_ID
			and medical.CSPD_CAT = 'M'
			and medical.YEAR_MONTH = con.YEAR_MONTH
			and medical.PriorityRank = 1
		left join #EligByPSE_Ranked rx
			on rx.GRGR_CK = con.GRGR_CK
			and rx.SGSG_CK = con.SGSG_CK
			and rx.CSCS_ID = con.CSCS_ID
			and rx.CSPD_CAT = 'K'
			and rx.YEAR_MONTH = con.YEAR_MONTH
			and rx.PriorityRank = 1
		left join #EligByPSE_Ranked den
			on den.GRGR_CK = con.GRGR_CK
			and den.SGSG_CK = con.SGSG_CK
			and den.CSCS_ID = con.CSCS_ID
			and den.CSPD_CAT = 'D'
			and den.YEAR_MONTH = con.YEAR_MONTH
			and den.PriorityRank = 1
		left join #EligByPSE_Ranked vis
			--on con.ContractID = vis.ContractID
			on vis.GRGR_CK = con.GRGR_CK
			and vis.SGSG_CK = con.SGSG_CK
			and vis.CSCS_ID = con.CSCS_ID
			and vis.CSPD_CAT = 'V'
			and vis.YEAR_MONTH = con.YEAR_MONTH
			and vis.PriorityRank = 1
	where
		con.YEAR_MONTH >= @yearMonthStart
	order by
		con.GRGR_CK
		,con.YEAR_MONTH
		,medical.CSCS_ID
		,medical.PDPD_ID
		,rx.PDPD_ID
		,den.PDPD_ID
		,vis.PDPD_ID


	--Insert remaining Group Product Combos from Eligiblity
	INSERT INTO HPXR_STAGE.stage.EligibilityCombinationsFlattened
	select distinct
		con.YEAR_MONTH
		,convert(date,convert(varchar(6),con.YEAR_MONTH)+'01') as YEAR_MONTH_1ST
		,con.GRGR_CK
		,con.GRGR_ID
		,con.SGSG_CK
		,con.SGSG_ID
		,con.CSCS_ID
		
		,medical.CSPD_CAT as CSPD_CAT_Medical
		,medical.CSCS_ID as CSCS_ID_Medical
		,medical.CSPI_ID as CSPI_ID_Medical
		,medical.PDPD_ID as PDPD_ID_Medical

		,rx.CSPD_CAT as CSPD_CAT_Rx
		,rx.CSCS_ID as CSCS_ID_Rx
		,rx.CSPI_ID as CSPI_ID_Rx
		,rx.PDPD_ID as PDPD_ID_Rx
		,den.CSPD_CAT as CSPD_CAT_Dental
		,den.CSCS_ID as CSCS_ID_Dental
		,den.CSPI_ID as CSPI_ID_Dental
		,den.PDPD_ID as PDPD_ID_Dental
		,vis.CSPD_CAT as CSPD_CAT_Vision
		,vis.CSCS_ID as CSCS_ID_Vision
		,vis.CSPI_ID as CSPI_ID_Vision
		,vis.PDPD_ID as PDPD_ID_Vision
		,'N' as GroupRepresentativeRecordFlag
	from  #distinctSetElig con
		left join #EligByMember medical
			on medical.MEME_CK = con.MEME_CK
			and medical.GRGR_CK = con.GRGR_CK
			and medical.SGSG_CK = con.SGSG_CK
			and medical.CSCS_ID = con.CSCS_ID
			and medical.CSPD_CAT = 'M'
			and medical.YEAR_MONTH = con.YEAR_MONTH
		left join #EligByMember rx
			on rx.MEME_CK = con.MEME_CK
			and rx.GRGR_CK = con.GRGR_CK
			and rx.SGSG_CK = con.SGSG_CK
			and rx.CSCS_ID = con.CSCS_ID
			and rx.CSPD_CAT = 'K'
			and rx.YEAR_MONTH = con.YEAR_MONTH
		left join #EligByMember den
			on den.MEME_CK = con.MEME_CK
			and den.GRGR_CK = con.GRGR_CK
			and den.SGSG_CK = con.SGSG_CK
			and den.CSCS_ID = con.CSCS_ID
			and den.CSPD_CAT = 'D'
			and den.YEAR_MONTH = con.YEAR_MONTH
		left join #EligByMember vis
			--on con.ContractID = vis.ContractID
			on vis.MEME_CK = con.MEME_CK
			and vis.GRGR_CK = con.GRGR_CK
			and vis.SGSG_CK = con.SGSG_CK
			and vis.CSCS_ID = con.CSCS_ID
			and vis.CSPD_CAT = 'V'
			and vis.YEAR_MONTH = con.YEAR_MONTH

	where
		con.YEAR_MONTH >= @yearMonthStart
		and
		not exists
		(
			select top 1 1
			from HPXR_STAGE.stage.EligibilityCombinationsFlattened sub
			where
				sub.GRGR_CK = con.GRGR_CK
				and
				sub.SGSG_CK = con.SGSG_CK
				and
				sub.CSCS_ID = con.CSCS_ID
				and
				sub.YEAR_MONTH = con.YEAR_MONTH
				and
				
				isnull(sub.CSPD_CAT_Dental,'') = isnull(den.CSPD_CAT,'')	
				and
				isnull(sub.CSPD_CAT_Medical,'') = isnull(medical.CSPD_CAT,'')
				and
				isnull(sub.CSPD_CAT_Vision,'') = isnull(vis.CSPD_CAT,'')
				and
				isnull(sub.CSPD_CAT_Rx,'') = isnull(rx.CSPD_CAT,'')
				
				and
				isnull(sub.PDPD_ID_Dental,'') = isnull(den.PDPD_ID,'')	
				and
				isnull(sub.PDPD_ID_Medical,'') = isnull(medical.PDPD_ID,'')
				and
				isnull(sub.PDPD_ID_Vision,'') = isnull(vis.PDPD_ID,'')
				and
				isnull(sub.PDPD_ID_Rx,'') = isnull(rx.PDPD_ID,'')

				and
				isnull(sub.CSPI_ID_Dental,'') = isnull(den.CSPI_ID,'')	
				and
				isnull(sub.CSPI_ID_Medical,'') = isnull(medical.CSPI_ID,'')
				and
				isnull(sub.CSPI_ID_Vision,'') = isnull(vis.CSPI_ID,'')
				and
				isnull(sub.CSPI_ID_Rx,'') = isnull(rx.CSPI_ID,'')

		
		)
END
GO


