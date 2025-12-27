USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGSpecialistOfficeVisits') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGSpecialistOfficeVisits
    IF OBJECT_ID('dbo.spInsightPGSpecialistOfficeVisits') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGSpecialistOfficeVisits >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGSpecialistOfficeVisits >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date: 2019-05-22
Description: Returns Specialist Office Visits
Insight Process Group: Specialist Visits
Insight Names, Instances:
	Specialist Office Visits - COB Claims Excluded
		by Member
	Specialist Office Visits - COB Claims Included
		by Member
	Completed Specialist Office Visits - COB Claims Excluded
		by Member
	Completed Specialist Office Visits - COB Claims Included
		by Member
	Last Specialist Office Visit - COB Claims Excluded
		by Member
	Last Specialist Office Visit - COB Claims Included
		by Member

Change Log:
Date			User				Description of Change
2019-05-22	Jeff Stevens	Created initial sproc
2019-06-05	Jeff Stevens	Updated tie breaker for last visit provider to be by highest amt allow, then last name alphabetically
2019-06-05	Jeff Stevens	Updated INSIGHT_DEF_SYSID assignments in the output
2019-06-06	Jeff Stevens	Updated to count distinct service dates
2019-07-23	Jeff Stevens	Specifically excluding some primary care specialties when querying for specialist providers
2019-08-19	Jeff Stevens	Repointed ANALYTICS_ADHOC.dbo.HEDIS_ValueSetCodes to AUX_DATA.dbo.vwHEDIS_ValueSetCodes
2019-09-18	Jeff Stevens	Added identity RecordID field to #visits to address last visit date duplicates
***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGSpecialistOfficeVisits '01/01/2019','01/31/2019','03/31/2019','Month'

CREATE PROCEDURE dbo.spInsightPGSpecialistOfficeVisits
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;


	---- For testing
	--declare @incBeginDate datetime = '03/01/2015'
	--	,@incEndDate datetime = '02/29/2016'
	--	,@pdEndDate datetime = '08/31/2019'
	--	,@periodCode varchar(25) = '12 Months'


	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/


	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	drop table if exists #proccodes
	drop table if exists #prockeys
	drop table if exists #prov
	drop table if exists #claimids
	drop table if exists #visits
	drop table if exists #cf
		
	create table #proccodes
		(cpt_hcpcs varchar(5) primary key)

	create table #prockeys
		(PROC_KEY int primary key)

	create table #prov
		(PROV_SRCKEY varchar(26) primary key)

	create table #claimids
		(claim_no varchar(20) primary key
		,COB bit)

	create table #visits
		(RecordID int identity (1,1) primary key
		,MEM_KEY int
		,BUS_SEG_1 varchar(255)
		,YEAR_MONTH int
		,SERV_DATE_VALUE datetime
		,SERV_PROV_KEY int
		,CLAIM_ALWD_AMT money
		,COB_flag bit
		,LastVisitFlag bit
		,COB_LastVisitFlag bit)

	create table #cf
		(LOB varchar(50)
		,SERVICE_YRMO int
		,ACTUAL_AMT money
		,ESTIMATED_AMT money
		,COMP_FACT float)


	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	
	-- Office visit codes for querying SAS tables
	insert into #proccodes
		(cpt_hcpcs)
	select distinct Code
	from AUX_DATA.dbo.vwHEDIS_ValueSetCodes
	where ((MeasureID = 'AAP' and ValueSetName = 'Ambulatory Visits')
		or (MeasureID = 'AWC' and ValueSetName = 'Well-Care'))
		and CodeSystem in ('CPT','HCPCS')

	-- Office visit proc keys for querying HPXR
	insert into #prockeys
		(PROC_KEY)
	select distinct 
		pd.PROC_KEY
	from HPXR.dbo.PROCEDURE_DIM pd
		inner join AUX_DATA.dbo.vwHEDIS_ValueSetCodes vsc
			on pd.RLTD_PROC_CD = vsc.Code
	where ((vsc.MeasureID = 'AAP' and vsc.ValueSetName = 'Ambulatory Visits')
		or (vsc.MeasureID = 'AWC' and vsc.ValueSetName = 'Well-Care'))
		and vsc.CodeSystem in ('CPT','HCPCS')
	
	-- Specialist providers using Milliman crosswalk
	insert into #prov
		(PROV_SRCKEY)
	select distinct pd.PROV_SRCKEY
	from HPXR.dbo.PROVIDER_DIM pd
		inner join AUX_DATA.dbo.vwMilliman_HCG_Ref_MR_TaxSpecXwalk mxwalk
			on pd.TAXONOMY_CD = mxwalk.Taxonomy_Code
		inner join AUX_DATA.dbo.vwMilliman_HCG_Ref_MR_SPEC mspec
			on mxwalk.Milliman_Specialty = mspec.SPECIALTY
	where pd.ENTITY_TYPE_CODE = 'P'
		and mspec.[Type] = 'SPEC'
		and pd.PRIM_SPEC_CD not in
			(
				'FM01'  -- Family Medicine
				,'FNP1'  -- Family Nurse Practitioner
				,'GP01'  -- General Practice
				,'GER1'  -- Geriatrics
				,'IM01'  -- Internal Medicine
				,'ND01'  -- Naturopathic Physician
				,'PD01'  -- Pediatrics
			)

	-- Specialist office visit ClaimIDs from PHYS SAS table
	insert into #claimids
		(claim_no
		,COB)
	select phys.claim_no
		,0
	from ANALYTICS_DATA.dbo.PHYS phys
		inner join #proccodes cpt
			on phys.cpt_hcpcs = cpt.cpt_hcpcs
		inner join #prov prov
			on phys.prov_doc = prov.PROV_SRCKEY
	where phys.service_dt between @incBeginDate and @incEndDate
		and phys.payment_dt <= @pdEndDate
		and phys.pos_code not in ('20','23','24')
		--and phys.STS_CD not in ('81','89')
		and billed >= 0		--exclude reversal records
		and phys.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	union
	-- Specialist office visit ClaimIDs from OP SAS table
	select op.claim_no
		,0
	from ANALYTICS_DATA.dbo.OP op
		inner join #proccodes cpt
			on op.cpt_hcpcs = cpt.cpt_hcpcs
		inner join #prov prov
			on op.prov_doc = prov.PROV_SRCKEY
	where op.service_dt between @incBeginDate and @incEndDate
		and op.payment_dt <= @pdEndDate
		and op.pos_code not in ('20','23','24')
		--and op.STS_CD not in ('81','89')
		and billed >= 0		--exclude reversal records
		and op.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	union
	-- COB specialist office visit ClaimIDs from OTHER SAS table
	select oth.claim_no
		,1
	from ANALYTICS_DATA.dbo.OTHER oth
		inner join #proccodes cpt
			on oth.cpt_hcpcs = cpt.cpt_hcpcs
		inner join #prov prov
			on oth.prov_doc = prov.PROV_SRCKEY
	where oth.service_dt between @incBeginDate and @incEndDate
		and oth.payment_dt <= @pdEndDate
		and oth.pos_code not in ('20','23','24')
		and oth.Level_1 in ('COB','Medicare')
		--and oth.STS_CD not in ('81','89')
		and billed >= 0		--exclude reversal records
		and oth.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
			
	-- Specialist office visits from HPXR using ClaimIDs from SAS
	insert into #visits
		(MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,SERV_DATE_VALUE
		,SERV_PROV_KEY
		,CLAIM_ALWD_AMT
		,COB_flag
		,LastVisitFlag
		,COB_LastVisitFlag)
	select cf.MEM_KEY
		,bsd.BUS_SEG_1
		,dt.YEAR_MONTH
		,dt.DATE_VALUE
		,cf.SERV_PROV_KEY
		,sum(cf.CLAIM_ALWD_AMT)
		,cl.COB
		,0
		,0
	from HPXR.dbo.CLAIM_FACT cf
		inner join HPXR.dbo.CLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
		inner join HPXR.dbo.CLAIM_IND_DIM cid
			on cf.CLAIM_IND_KEY = cid.CLAIM_IND_KEY
		inner join HPXR.dbo.PRODUCT_DIM pd
			on cf.PROD_KEY = pd.PROD_KEY
		inner join HPXR.dbo.BUS_SEG_DIM bsd
			on cf.BUS_SEG_KEY = bsd.BUS_SEG_KEY
		inner join HPXR.dbo.GROUP_SUBGRP_DIM g
			on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
		inner join HPXR.dbo.DATE_DIM dt
			on cf.SERV_FROM_DT_KEY = dt.DT_KEY
		inner join HPXR.dbo.DATE_DIM pdt
			on cf.PD_DT_KEY = pdt.DT_KEY
		inner join #prockeys cpt
			on cf.PROC_KEY = cpt.PROC_KEY
		inner join #claimids cl							-- Claim IDs from SAS specialist office visit claims
			on cf.CLAIM_ID = cl.claim_no
	where dt.DATE_VALUE between @incBeginDate and @incEndDate
		and pdt.DATE_VALUE <= @pdEndDate
		and pd.PROD_CAT_CD = 'M'						-- Medical Only
		--and cd.STS_CD in ('02','81','89','91')		-- Processed and adjusted claims
		and cid.CLAIM_LINE_DENY_IND = 'N'			-- Exclude denied claims
		and cd.REVERSAL_IND = 'N'	--Exclude Reversal Records
		and g.GRP_ID not in
				('G9999999'		--Dummy Group Claims Sendbacks
				,'GA999999'		--Dummy Government Claims Sendbacks
				,'NK999999'		--Dummy Medicaid Claims Sendbacks
				,'GS999999'		--Send Back Group
				,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	group by cf.MEM_KEY
		,bsd.BUS_SEG_1
		,dt.YEAR_MONTH
		,dt.DATE_VALUE
		,cf.SERV_PROV_KEY
		,cl.COB
		
	-- For 12 month runs, flag the most recent specialist office visit
	if @periodCode = '12 Months'
		begin

			-- COB claims excluded
			;with cte as
			(
					select v.RecordID
						,row_number() over(partition by v.MEM_KEY order by v.SERV_DATE_VALUE desc, v.CLAIM_ALWD_AMT desc, prov.PROV_NAME, v.RecordID) as ROW_NUM
					from #visits v
						inner join HPXR.dbo.PROVIDER_DIM prov
							on v.SERV_PROV_KEY = prov.PROV_KEY
					where v.COB_flag = 0
			)
			update v
			set v.LastVisitFlag = 1
			from #visits v
				inner join cte cte
					on v.RecordID = cte.RecordID
			where cte.ROW_NUM = 1
				and v.COB_flag = 0

			--  COB claim included
			;with cte as
			(
					select v.RecordID
						,row_number() over(partition by v.MEM_KEY order by v.SERV_DATE_VALUE desc, v.CLAIM_ALWD_AMT desc, prov.PROV_NAME, v.RecordID) as ROW_NUM
					from #visits v
						inner join HPXR.dbo.PROVIDER_DIM prov
							on v.SERV_PROV_KEY = prov.PROV_KEY
			)
			update v
			set v.COB_LastVisitFlag = 1
			from #visits v
				inner join cte cte
					on v.RecordID = cte.RecordID
			where cte.ROW_NUM = 1

		end
	
	-- Completion factors by service month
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
		and LOB in ('Commercial','Medicare','Medicaid')
		and FACTOR_TYPE = 'All'


	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/

	/*********************************************************************************************
	Specialist Office Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Specialist Office Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		293 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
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
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),count(distinct vis.SERV_DATE_VALUE)) as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
	where vis.COB_flag = 0   -- COB claims excluded
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Specialist Office Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Specialist Office Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Specialist Office Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Specialist Office Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		294 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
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
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),count(distinct vis.SERV_DATE_VALUE)) as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
	where @periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Specialist Office Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Specialist Office Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed Specialist Office Visits - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Completed Specialist Office Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		295 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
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
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),count(distinct vis.SERV_DATE_VALUE)/max(isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where vis.COB_flag = 0   -- COB claims excluded
		and @periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Specialist Office Visits - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Specialist Office Visits - COB Claims Excluded
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Completed Specialist Office Visits - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Completed Specialist Office Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		296 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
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
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,null as RESULT_TEXT
		,null as RESULT_DATE
		,convert(decimal(18,4),count(distinct vis.SERV_DATE_VALUE)/max(isnull(cf.COMP_FACT,1))) as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join #cf cf
			on vis.YEAR_MONTH = cf.SERVICE_YRMO
				and vis.BUS_SEG_1 = cf.LOB
	where @periodCode not in ('3 Months','6 Months','12 Months')
	group by isnull(mem.MEM_SRCKEY,-1)

	/***********************************************************
	END Completed Specialist Office Visits - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Completed Specialist Office Visits - COB Claims Included
	*********************************************************************************************/

	UNION ALL

	/*********************************************************************************************
	Last Specialist Office Visit - COB Claims Excluded
	*********************************************************************************************/
	/***********************************************************
	Last Specialist Office Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		297 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,prov.PROV_NAME + ' - ' + prov.PRIM_SPEC_DESC as RESULT_TEXT
		,vis.SERV_DATE_VALUE as RESULT_DATE
		,null as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join HPXR.dbo.PROVIDER_DIM prov
			on vis.SERV_PROV_KEY = prov.PROV_KEY
	where vis.COB_flag = 0   -- COB claims excluded
		and @periodCode = '12 Months'
		and vis.LastVisitFlag = 1

	/***********************************************************
	END Last Specialist Office Visit - COB Claims Excluded - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Specialist Office Visit - COB Claims Excluded
	*********************************************************************************************/
	
	UNION ALL

	/*********************************************************************************************
	Last Specialist Office Visit - COB Claims Included
	*********************************************************************************************/
	/***********************************************************
	Last Specialist Office Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	select
		298 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID	
		,14 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'12 Months' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as PCP_ASS_PROV_ID
		,null as PCP_GRP_ASS_PROV_ID
		,null as PCP_ATT_PROV_ID
		,null as PCP_GRP_ATT_PROV_ID
		,null as PDP_ASS_PROV_ID
		,null as PDP_GRP_ASS_PROV_ID
		,null as PMHP_ASS_PROV_ID
		,null as PMHP_GRP_ASS_PROV_ID
		,null as PROD_ID
		,null as CLASS_PLAN_ID
		,null as GRP_ID
		,null as SUBGRP_ID
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as INSIGHT_SUB_CAT_1_VAL
		,null as INSIGHT_SUB_CAT_2_VAL
		,null as INSIGHT_SUB_CAT_3_VAL
		,null as INSIGHT_SUB_CAT_4_VAL
		,null as INSIGHT_SUB_CAT_5_VAL
		,null as RESULT_NUM
		,null as RESULT_DEN
		,prov.PROV_NAME + ' - ' + prov.PRIM_SPEC_DESC as RESULT_TEXT
		,vis.SERV_DATE_VALUE as RESULT_DATE
		,null as [RESULT_NBR]
	from #visits vis
		inner join HPXR.dbo.vwMEMBER_DIM mem
			on vis.MEM_KEY = mem.MEM_KEY
		left join HPXR.dbo.PROVIDER_DIM prov
			on vis.SERV_PROV_KEY = prov.PROV_KEY
	where @periodCode = '12 Months'
		and vis.COB_LastVisitFlag = 1

	/***********************************************************
	END Last Specialist Office Visit - COB Claims Included - Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/
	/*********************************************************************************************
	END Last Specialist Office Visit - COB Claims Included
	*********************************************************************************************/


	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/
	
	drop table if exists #proccodes
	drop table if exists #prockeys
	drop table if exists #prov
	drop table if exists #claimids
	drop table if exists #visits
	drop table if exists #cf


END
GO

 IF OBJECT_ID('dbo.spInsightPGSpecialistOfficeVisits') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGSpecialistOfficeVisits >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGSpecialistOfficeVisits >>>'
GO
