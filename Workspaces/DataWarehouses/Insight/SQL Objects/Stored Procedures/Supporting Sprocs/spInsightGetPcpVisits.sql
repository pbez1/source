USE [HPXR]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date:  2018-02-15
Description:  Returns PCP visits for supplied incurred and paid through date range
Insight Process Group:  None

Change Log:
Date		User				Description of Change
2018-02-15	Jeff Stevens		Created sproc
2018-05-18	James Hanson		Removed restriction on 81 and 89 status claims
2018-10-09	James Hanson		Adding logic to exclude Reversal records (Reversal records added as part of CAR deployment in 2018-09). This will make sure the query returns the same result as before
2019-09-12	Jeff Stevens		Limit PCP group visits to primary care specialties (same list as spInsightGetPrimaryCareWellnessVisits)
2019-09-30	Jeff Stevens		Updated list of primary care specialties
2019-10-16	Jeff Stevens		Split ANALYTICS_DATA.dbo.OTHER into separate query to avoid primary key violations
***********************************************************************************************************************************/

--exec spInsightGetPcpVisits '07/01/2019','07/31/2019','08/31/2019'

CREATE OR ALTER PROCEDURE dbo.spInsightGetPcpVisits
	@incBeginDate datetime
	,@incEndDate datetime
	,@pdEndDate datetime
AS
BEGIN
	SET NOCOUNT ON;


--declare @incBeginDate datetime = '12/01/2017',
--	@incEndDate datetime = '11/30/2018',
--	@pdEndDate datetime = '09/30/2019'


	-- Temp tables
	drop table if exists #actmem
	drop table if exists #proccodes
	drop table if exists #prockeys
	drop table if exists #claimids
	drop table if exists #visits
	drop table if exists #visits2

	create table #actmem
		(MEM_KEY int
		,BUS_SEG_1 varchar(255)
		,YEAR_MONTH int
		,PCP_PROV_KEY int
		,PCPGRP_PROV_KEY int)

	create table #proccodes
		(cpt_hcpcs varchar(5) primary key)

	create table #prockeys
		(PROC_KEY int primary key)

	create table #claimids
		(claim_no varchar(20) primary key
		,COBFlag bit
		,PcpSpecFlag bit)

	create table #visits
		(MEM_KEY int
		,BUS_SEG_1 varchar(255)
		,YEAR_MONTH int
		,SERV_DATE_VALUE datetime
		,SERV_PROV_KEY int
		,SERVGRP_PROV_KEY int
		,COBFlag bit
		,PcpSpecFlag bit)

	create table #visits2
		(MEM_KEY int
		,BUS_SEG_1 varchar(255)
		,YEAR_MONTH int
		,SERV_DATE_VALUE datetime
		,SERV_PROV_KEY int
		,SERVGRP_PROV_KEY int
		,COBFlag bit
		,PcpSpecFlag bit
		,PcpVis tinyint
		,PcpGrpVis tinyint)


	-- Members with medical coverage in date range, with assigned and attributed PCPs by month
	insert into #actmem
		(MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,PCP_PROV_KEY
		,PCPGRP_PROV_KEY)
	select distinct mmf.MEM_KEY
		,bsd.BUS_SEG_1
		,mmf.YEAR_MONTH
		,case
			when mmf.ASSIGNED_PCP_PROV_KEY = 0 then mmf.ATTRIB_PCP_PROV_KEY
			else mmf.ASSIGNED_PCP_PROV_KEY
		end
		,case
			when mmf.ASSIGNED_PCPGRP_PROV_KEY = 0 then mmf.ATTRIB_PCPGRP_PROV_KEY
			else mmf.ASSIGNED_PCPGRP_PROV_KEY
		end
	from HPXR.dbo.vwMEMBER_MONTH_FACT mmf
		inner join HPXR.dbo.vwBUS_SEG_DIM bsd
			on mmf.BUS_SEG_KEY = bsd.BUS_SEG_KEY
		inner join HPXR.dbo.vwPRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		inner join HPXR.dbo.DATE_DIM monthEffDt
			on mmf.MONTH_EFF_DT_KEY = monthEffDt.DT_KEY
		inner join HPXR.dbo.DATE_DIM monthEndDt
			on mmf.MONTH_TERM_DT_KEY = monthEndDt.DT_KEY
		inner join HPXR.dbo.vwGROUP_SUBGRP_DIM g
			on mmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where monthEffDt.DATE_VALUE <= @incEndDate
		and monthEndDt.DATE_VALUE >= @incBeginDate
		and prd.PROD_CAT_CD = 'M'
		and prd.PROD_ID not like 'AR000%'  -- Exclude Medicare plans that don't have rx
		and g.GRP_ID not in
				('G9999999'		--Dummy Group Claims Sendbacks
				,'GA999999'		--Dummy Government Claims Sendbacks
				,'NK999999'		--Dummy Medicaid Claims Sendbacks
				,'GS999999'		--Send Back Group
				,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)

	-- PCP visit codes for querying SAS tables
	insert into #proccodes
		(cpt_hcpcs)
	select distinct RLTD_PROC_CD
	from HPXR.dbo.vwPROCEDURE_DIM
	where RLTD_PROC_CD between '99202' and '99205'
		or RLTD_PROC_CD between '99212' and '99215'
		or RLTD_PROC_CD between '99341' and '99350'
		or RLTD_PROC_CD between '99381' and '99397'
		or RLTD_PROC_CD between '99401' and '99429'
		or RLTD_PROC_CD between '99241' and '99245'
		or RLTD_PROC_CD in ('G0438','G0439')

	-- PCP visit proc keys for querying HPXR
	insert into #prockeys
		(PROC_KEY)
	select PROC_KEY
	from HPXR.dbo.vwPROCEDURE_DIM
	where RLTD_PROC_CD between '99202' and '99205'
		or RLTD_PROC_CD between '99212' and '99215'
		or RLTD_PROC_CD between '99341' and '99350'
		or RLTD_PROC_CD between '99381' and '99397'
		or RLTD_PROC_CD between '99401' and '99429'
		or RLTD_PROC_CD between '99241' and '99245'
		or RLTD_PROC_CD in ('G0438','G0439')

	-- PCP visit ClaimIDs from PHYS SAS table
	insert into #claimids
		(claim_no
		,COBFlag
		,PcpSpecFlag)
	select phys.claim_no
		,0
		--,case
		--	when specialty in ('FM01','FM02','FM04','FNP1','IM01','I','FPDC','FPLA','FNP1','PDNP') then 1
		--	when (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','DP')) then 1
		--	when (specialty = 'GP01' and prov_cd in ('FNP','DDS','DO','MD')) then 1
		--	when (specialty in ('PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11') and prov_cd = 'MD') then 1
		--	when (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','MD')) then 1
		--	when (specialty = 'PD08' and prov_cd in ('NP','PA')) then 1
		--	else 0
		--end
		--,case
		--	when specialty in ('AHNP','FM01','FM02','FM03','FM04','FNP1','FPDC','FPLA','GP01','GP02','GP04','GP05',
		--	'IM01','IM02','IM04','IM05','IM06','IM07','IM08','IM09','IM10','IM11','IM12','IM14','IM15','IM16',
		--	'OBGY','OBST','PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11','PDNP','TRBH','WHNP','GER1',
		--	'GNP1','GYN1','GYN3','OB01','OB02','OBNP','CNM1','ND01','ND02','ND03','ND04','ND05') then 1
		--	else 0
		--end
		,case
			when specialty in ('MD','PA','AHNP','FM01','FPLA','FPDC','FM02','FM03','FM04','FNP1','GP02','GP01','GP04',
				'GP05','GER1','GNP1','GYN1','GYN3','IM08','IM15','IM04','IM05','IM10','IM12','IM14','IM07','IM01',
				'IM02','IM16','IM06','IM09','IM11','OBNP','OB01','OBST','OBGY','OB02','PDNP','PD01','PD03','PD02',
				'PD06','PD07','PD08','PD10','PD11','TRBH','WHNP')
				and prov_cd in ('AHNP','DO','FNP','GNP','MD','NMNP','NP','PA','WHNP') then 1
			else 0
		end
	from ANALYTICS_DATA.dbo.PHYS phys
		inner join #proccodes cpt
			on phys.cpt_hcpcs = cpt.cpt_hcpcs
	where phys.service_dt between @incBeginDate and @incEndDate
		and phys.payment_dt <= @pdEndDate
		and phys.pos_code not in ('20','23','24')
		--and phys.STS_CD not in ('81','89')
		and billed >= 0	--Exclude reversal records
		and phys.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
	union
	-- PCP visit ClaimIDs from OP SAS table
	select op.claim_no
		,0
		--,case
		--	when specialty in ('FM01','FM02','FM04','FNP1','IM01','I','FPDC','FPLA','FNP1','PDNP') then 1
		--	when (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','DP')) then 1
		--	when (specialty = 'GP01' and prov_cd in ('FNP','DDS','DO','MD')) then 1
		--	when (specialty in ('PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11') and prov_cd = 'MD') then 1
		--	when (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','MD')) then 1
		--	when (specialty = 'PD08' and prov_cd in ('NP','PA')) then 1
		--	else 0
		--end
		--,case
		--	when specialty in ('AHNP','FM01','FM02','FM03','FM04','FNP1','FPDC','FPLA','GP01','GP02','GP04','GP05',
		--	'IM01','IM02','IM04','IM05','IM06','IM07','IM08','IM09','IM10','IM11','IM12','IM14','IM15','IM16',
		--	'OBGY','OBST','PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11','PDNP','TRBH','WHNP','GER1',
		--	'GNP1','GYN1','GYN3','OB01','OB02','OBNP','CNM1','ND01','ND02','ND03','ND04','ND05') then 1
		--	else 0
		--end
		,case
			when specialty in ('MD','PA','AHNP','FM01','FPLA','FPDC','FM02','FM03','FM04','FNP1','GP02','GP01','GP04',
				'GP05','GER1','GNP1','GYN1','GYN3','IM08','IM15','IM04','IM05','IM10','IM12','IM14','IM07','IM01',
				'IM02','IM16','IM06','IM09','IM11','OBNP','OB01','OBST','OBGY','OB02','PDNP','PD01','PD03','PD02',
				'PD06','PD07','PD08','PD10','PD11','TRBH','WHNP')
				and prov_cd in ('AHNP','DO','FNP','GNP','MD','NMNP','NP','PA','WHNP') then 1
			else 0
		end
	from ANALYTICS_DATA.dbo.OP op
		inner join #proccodes cpt
			on op.cpt_hcpcs = cpt.cpt_hcpcs
	where op.service_dt between @incBeginDate and @incEndDate
		and op.payment_dt <= @pdEndDate
		and op.pos_code not in ('20','23','24')
		--and op.STS_CD not in ('81','89')
		and billed >= 0	--Exclude reversal records
		and op.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)

	-- COBFlag PCP visit ClaimIDs from OTHER SAS table (if not already in #claimids)
	insert into #claimids
		(claim_no
		,COBFlag
		,PcpSpecFlag)
	select distinct oth.claim_no
		,1
		--,case
		--	when specialty in ('FM01','FM02','FM04','FNP1','IM01','I','FPDC','FPLA','FNP1','PDNP') then 1
		--	when (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','DP')) then 1
		--	when (specialty = 'GP01' and prov_cd in ('FNP','DDS','DO','MD')) then 1
		--	when (specialty in ('PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11') and prov_cd = 'MD') then 1
		--	when (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','MD')) then 1
		--	when (specialty = 'PD08' and prov_cd in ('NP','PA')) then 1
		--	else 0
		--end
		--,case
		--	when specialty in ('AHNP','FM01','FM02','FM03','FM04','FNP1','FPDC','FPLA','GP01','GP02','GP04','GP05',
		--	'IM01','IM02','IM04','IM05','IM06','IM07','IM08','IM09','IM10','IM11','IM12','IM14','IM15','IM16',
		--	'OBGY','OBST','PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11','PDNP','TRBH','WHNP','GER1',
		--	'GNP1','GYN1','GYN3','OB01','OB02','OBNP','CNM1','ND01','ND02','ND03','ND04','ND05') then 1
		--	else 0
		--end
		,case
			when specialty in ('MD','PA','AHNP','FM01','FPLA','FPDC','FM02','FM03','FM04','FNP1','GP02','GP01','GP04',
				'GP05','GER1','GNP1','GYN1','GYN3','IM08','IM15','IM04','IM05','IM10','IM12','IM14','IM07','IM01',
				'IM02','IM16','IM06','IM09','IM11','OBNP','OB01','OBST','OBGY','OB02','PDNP','PD01','PD03','PD02',
				'PD06','PD07','PD08','PD10','PD11','TRBH','WHNP')
				and prov_cd in ('AHNP','DO','FNP','GNP','MD','NMNP','NP','PA','WHNP') then 1
			else 0
		end
	from ANALYTICS_DATA.dbo.OTHER oth
		inner join #proccodes cpt
			on oth.cpt_hcpcs = cpt.cpt_hcpcs
		left join #claimids id
			on oth.claim_no = id.claim_no
	where oth.service_dt between @incBeginDate and @incEndDate
		and oth.payment_dt <= @pdEndDate
		and oth.pos_code not in ('20','23','24')
		and oth.Level_1 in ('COB','Medicare')
		--and oth.STS_CD not in ('81','89')
		and billed >= 0	--Exclude reversal records
		and oth.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
		and id.claim_no is null

	-- PCP visits from HPXR using ClaimIDs from SAS
	insert into #visits
		(MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,SERV_DATE_VALUE
		,SERV_PROV_KEY
		,SERVGRP_PROV_KEY
		,COBFlag
		,PcpSpecFlag)
	select distinct cf.MEM_KEY
		,bsd.BUS_SEG_1
		,dt.YEAR_MONTH
		,dt.DATE_VALUE as SERV_DATE_VALUE
		,cf.SERV_PROV_KEY
		,grp.PROV_KEY as SERVGRP_PROV_KEY
		,cl.COBFlag
		,cl.PcpSpecFlag
	from HPXR.dbo.vwCLAIM_FACT cf
		inner join HPXR.dbo.vwCLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
		inner join HPXR.dbo.vwCLAIM_IND_DIM cid
			on cf.CLAIM_IND_KEY = cid.CLAIM_IND_KEY
		inner join HPXR.dbo.vwPRODUCT_DIM pd
			on cf.PROD_KEY = pd.PROD_KEY
		inner join HPXR.dbo.vwBUS_SEG_DIM bsd
			on cf.BUS_SEG_KEY = bsd.BUS_SEG_KEY
		inner join HPXR.dbo.vwGROUP_SUBGRP_DIM g
			on cf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
		inner join HPXR.dbo.DATE_DIM dt
			on cf.SERV_FROM_DT_KEY = dt.DT_KEY
		inner join HPXR.dbo.DATE_DIM pdt
			on cf.PD_DT_KEY = pdt.DT_KEY
		inner join #prockeys cpt
			on cf.PROC_KEY = cpt.PROC_KEY
		inner join #claimids cl							-- Claim IDs from SAS PCP visit claims
			on cf.CLAIM_ID = cl.claim_no
		left join HPXR.dbo.vwPROVENT_RELATIONSHIP pr
			on cf.SERV_PROV_KEY = pr.PROV_KEY
				and dt.DATE_VALUE between pr.PROVENT_REL_EFF_DT and pr.PROVENT_REL_TERM_DT
				and pr.PROVENT_REL_TYPE_CD = 'G'
		left join HPXR.dbo.vwPROVIDER_DIM grp
			on pr.PROVENT_KEY = grp.PROV_KEY
	where dt.DATE_VALUE between @incBeginDate and @incEndDate
		and pdt.DATE_VALUE <= @pdEndDate
		and pd.PROD_CAT_CD = 'M'						-- Medical Only
		and cd.STS_CD in ('02','81','89','91')		-- Processed and adjusted claims
		and cid.CLAIM_LINE_DENY_IND = 'N'			-- Exclude denied claims
		and cd.REVERSAL_IND = 'N'	--Exclude reversal records
		and g.GRP_ID not in
				('G9999999'		--Dummy Group Claims Sendbacks
				,'GA999999'		--Dummy Government Claims Sendbacks
				,'NK999999'		--Dummy Medicaid Claims Sendbacks
				,'GS999999'		--Send Back Group
				,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)

	-- Set PCP and PCPGrp visit flags
	-- Many to many join introduces duplicate member/year_month records if they change PCPs in that month
	insert into #visits2
		(MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,SERV_DATE_VALUE
		,SERV_PROV_KEY
		,SERVGRP_PROV_KEY
		,COBFlag
		,PcpSpecFlag
		,PcpVis
		,PcpGrpVis)
	select distinct v.MEM_KEY
		,v.BUS_SEG_1
		,v.YEAR_MONTH
		,v.SERV_DATE_VALUE
		,v.SERV_PROV_KEY
		,v.SERVGRP_PROV_KEY
		,v.COBFlag
		,v.PcpSpecFlag
		,case
			when v.SERV_PROV_KEY = m.PCP_PROV_KEY then 1
			else 0
		end
		,case
			when v.SERV_PROV_KEY = m.PCP_PROV_KEY then 1
			when v.SERVGRP_PROV_KEY = m.PCPGRP_PROV_KEY and v.PcpSpecFlag = 1 then 1  -- Limit PCP group visits to primary care specialties
			else 0
		end
	from #visits v
		left join #actmem m
			on v.MEM_KEY = m.MEM_KEY
				and v.YEAR_MONTH = m.YEAR_MONTH

	-- Deduplicate back to service date level for output
	select MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,SERV_DATE_VALUE
		,COBFlag
		,case
			when sum(PcpVis) > 0 then 1
			else 0
		end as PcpVisFlag
		,case
			when sum(PcpGrpVis) > 0 then 1
			else 0
		end as PcpGrpVisFlag
	from #visits2
	group by MEM_KEY
		,BUS_SEG_1
		,YEAR_MONTH
		,SERV_DATE_VALUE
		,COBFlag


	-- Drop temp tables
	drop table if exists #actmem
	drop table if exists #proccodes
	drop table if exists #prockeys
	drop table if exists #claimids
	drop table if exists #visits
	drop table if exists #visits2


END
GO

 IF OBJECT_ID('dbo.spInsightGetPcpVisits') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightGetPcpVisits >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightGetPcpVisits >>>'
GO
