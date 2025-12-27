USE [HPXR]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Kevin Stine
Create Date:  2018-09-19
Description:  Returns primary care wellness visits for supplied incurred and paid through date range
Insight Process Group:  None

Change Log:
Date			User				Description of Change
2018-09-19		Kevin Stine			Created sproc
2018-10-09		James Hanson		Adding logic to exclude Reversal records (Reversal records added as part of CAR deployment in 2018-09). 
									This will make sure the query returns the same result as before
2019-01-09		Jeff Stevens		Removed #visits temp table, which was no longer used
2019-03-05		Kevin Stine			Updated to include proc codes between 99381-99397
2019-01-09		Jeff Stevens		Repointed ANALYTICS_ADHOC.dbo.HEDIS_ValueSetCodes to AUX_DATA.dbo.vwHEDIS_ValueSetCodes
2019-09-30		Jeff Stevens		Updated list of primary care specialties
2019-10-16		Jeff Stevens		Split ANALYTICS_DATA.dbo.OTHER into separate query to avoid primary key violations
***********************************************************************************************************************************/

--exec spInsightGetPrimaryCareWellnessVisits '07/01/2019','07/31/2019','08/31/2019'

CREATE OR ALTER PROCEDURE [dbo].[spInsightGetPrimaryCareWellnessVisits]
	@incBeginDate datetime,
	@incEndDate datetime,
	@pdEndDate datetime
AS
BEGIN
	SET NOCOUNT ON;
	

--declare @incBeginDate datetime = '12/01/2017',
--	@incEndDate datetime = '11/30/2018',
--	@pdEndDate datetime = '09/30/2019'


	-- Temp tables
	drop table if exists #proccodes
	drop table if exists #prockeys
	drop table if exists #claimids
		
	create table #proccodes	(
		cpt_hcpcs varchar(5) primary key
	)

	create table #prockeys (
		PROC_KEY int primary key,
		AWV tinyint
	)

	create table #claimids (
		claim_no varchar(20) primary key,
		COB bit
	)


	-- Primary care and wellness visit codes for querying SAS tables
	insert into #proccodes
		(cpt_hcpcs)
	select distinct Code
	from AUX_DATA.dbo.vwHEDIS_ValueSetCodes
	where ((MeasureID = 'AAP' and ValueSetName = 'Ambulatory Visits')
		or (MeasureID = 'AWC' and ValueSetName = 'Well-Care'))
		and CodeSystem in ('CPT','HCPCS')

	-- Primary care and wellness visit proc keys for querying HPXR
	insert into #prockeys (
		PROC_KEY,
		AWV
	)
	select distinct 
		pd.PROC_KEY,
		case
			when pd.RLTD_PROC_CD in ('G0438','G0439') then 1
			when pd.RLTD_PROC_CD between '99381' and '99397' then 1
			else 0
		end
	from HPXR.dbo.PROCEDURE_DIM pd
		inner join AUX_DATA.dbo.vwHEDIS_ValueSetCodes vsc
			on pd.RLTD_PROC_CD = vsc.Code
	where ((vsc.MeasureID = 'AAP' and vsc.ValueSetName = 'Ambulatory Visits')
		or (vsc.MeasureID = 'AWC' and vsc.ValueSetName = 'Well-Care'))
		and vsc.CodeSystem in ('CPT','HCPCS')
	
	-- Primary care and wellness visit ClaimIDs from PHYS SAS table
	insert into #claimids
		(claim_no
		,COB)
	select phys.claim_no
		,0
	from ANALYTICS_DATA.dbo.PHYS phys
		inner join #proccodes cpt
			on phys.cpt_hcpcs = cpt.cpt_hcpcs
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
		--and (specialty in ('FM01','FM02','FM04','FNP1','IM01','I','FPDC','FPLA','FNP1','PDNP')
		--	or (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','DP'))
		--	or (specialty = 'GP01' and prov_cd in ('FNP','DDS','DO','MD'))
		--	or (specialty in ('PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11') and prov_cd = 'MD')
		--	or (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','MD'))
		--	or (specialty = 'PD08' and prov_cd in ('NP','PA')))
		--and specialty in ('AHNP','FM01','FM02','FM03','FM04','FNP1','FPDC','FPLA','GP01','GP02','GP04','GP05',
		--	'IM01','IM02','IM04','IM05','IM06','IM07','IM08','IM09','IM10','IM11','IM12','IM14','IM15','IM16',
		--	'OBGY','OBST','PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11','PDNP','TRBH','WHNP','GER1',
		--	'GNP1','GYN1','GYN3','OB01','OB02','OBNP','CNM1','ND01','ND02','ND03','ND04','ND05')
		and specialty in ('MD','PA','AHNP','FM01','FPLA','FPDC','FM02','FM03','FM04','FNP1','GP02','GP01','GP04',
			'GP05','GER1','GNP1','GYN1','GYN3','IM08','IM15','IM04','IM05','IM10','IM12','IM14','IM07','IM01',
			'IM02','IM16','IM06','IM09','IM11','OBNP','OB01','OBST','OBGY','OB02','PDNP','PD01','PD03','PD02',
			'PD06','PD07','PD08','PD10','PD11','TRBH','WHNP')
		and prov_cd in ('AHNP','DO','FNP','GNP','MD','NMNP','NP','PA','WHNP')
	union
	-- Primary care and wellness visit ClaimIDs from OP SAS table
	select op.claim_no
		,0
	from ANALYTICS_DATA.dbo.OP op
		inner join #proccodes cpt
			on op.cpt_hcpcs = cpt.cpt_hcpcs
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
		--and (specialty in ('FM01','FM02','FM04','FNP1','IM01','I','FPDC','FPLA','FNP1','PDNP')
		--	or (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','DP'))
		--	or (specialty = 'GP01' and prov_cd in ('FNP','DDS','DO','MD'))
		--	or (specialty in ('PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11') and prov_cd = 'MD')
		--	or (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','MD'))
		--	or (specialty = 'PD08' and prov_cd in ('NP','PA')))
		--and specialty in ('AHNP','FM01','FM02','FM03','FM04','FNP1','FPDC','FPLA','GP01','GP02','GP04','GP05',
		--	'IM01','IM02','IM04','IM05','IM06','IM07','IM08','IM09','IM10','IM11','IM12','IM14','IM15','IM16',
		--	'OBGY','OBST','PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11','PDNP','TRBH','WHNP','GER1',
		--	'GNP1','GYN1','GYN3','OB01','OB02','OBNP','CNM1','ND01','ND02','ND03','ND04','ND05')
		and specialty in ('MD','PA','AHNP','FM01','FPLA','FPDC','FM02','FM03','FM04','FNP1','GP02','GP01','GP04',
			'GP05','GER1','GNP1','GYN1','GYN3','IM08','IM15','IM04','IM05','IM10','IM12','IM14','IM07','IM01',
			'IM02','IM16','IM06','IM09','IM11','OBNP','OB01','OBST','OBGY','OB02','PDNP','PD01','PD03','PD02',
			'PD06','PD07','PD08','PD10','PD11','TRBH','WHNP')
		and prov_cd in ('AHNP','DO','FNP','GNP','MD','NMNP','NP','PA','WHNP')
	
	-- COB Primary care and wellness visit ClaimIDs from OTHER SAS table (if not already in #claimids)
	insert into #claimids
		(claim_no
		,COB)
	select distinct oth.claim_no
		,1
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
		and billed >= 0		--exclude reversal records
		and oth.group_bcd not in
			('G9999999'		--Dummy Group Claims Sendbacks
			,'GA999999'		--Dummy Government Claims Sendbacks
			,'NK999999'		--Dummy Medicaid Claims Sendbacks
			,'GS999999'		--Send Back Group
			,'G0035890')	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
		--and (specialty in ('FM01','FM02','FM04','FNP1','IM01','I','FPDC','FPLA','FNP1','PDNP')
		--	or (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','DP'))
		--	or (specialty = 'GP01' and prov_cd in ('FNP','DDS','DO','MD'))
		--	or (specialty in ('PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11') and prov_cd = 'MD')
		--	or (specialty = 'PD01' and prov_cd in ('FNP','NP','PA','DO','MD'))
		--	or (specialty = 'PD08' and prov_cd in ('NP','PA')))
		--and specialty in ('AHNP','FM01','FM02','FM03','FM04','FNP1','FPDC','FPLA','GP01','GP02','GP04','GP05',
		--	'IM01','IM02','IM04','IM05','IM06','IM07','IM08','IM09','IM10','IM11','IM12','IM14','IM15','IM16',
		--	'OBGY','OBST','PD01','PD02','PD03','PD06','PD07','PD08','PD10','PD11','PDNP','TRBH','WHNP','GER1',
		--	'GNP1','GYN1','GYN3','OB01','OB02','OBNP','CNM1','ND01','ND02','ND03','ND04','ND05')
		and specialty in ('MD','PA','AHNP','FM01','FPLA','FPDC','FM02','FM03','FM04','FNP1','GP02','GP01','GP04',
			'GP05','GER1','GNP1','GYN1','GYN3','IM08','IM15','IM04','IM05','IM10','IM12','IM14','IM07','IM01',
			'IM02','IM16','IM06','IM09','IM11','OBNP','OB01','OBST','OBGY','OB02','PDNP','PD01','PD03','PD02',
			'PD06','PD07','PD08','PD10','PD11','TRBH','WHNP')
		and prov_cd in ('AHNP','DO','FNP','GNP','MD','NMNP','NP','PA','WHNP')
		and id.claim_no is null
			
	-- Primary care and wellness visits from HPXR using ClaimIDs from SAS
	select distinct cf.MEM_KEY
		,bsd.BUS_SEG_1
		,dt.YEAR_MONTH
		,dt.DATE_VALUE as SERV_DATE_VALUE
		,1 as PrimCareVis
		,max(cpt.AWV) as WellnessVis
		,cl.COB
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
		inner join #claimids cl							-- Claim IDs from SAS PCP visit claims
			on cf.CLAIM_ID = cl.claim_no
		left join HPXR.dbo.PROVENT_RELATIONSHIP pr
			on cf.SERV_PROV_KEY = pr.PROV_KEY
				and dt.DATE_VALUE between pr.PROVENT_REL_EFF_DT and pr.PROVENT_REL_TERM_DT
				and pr.PROVENT_REL_TYPE_CD = 'G'
		left join HPXR.dbo.PROVIDER_DIM grp
			on pr.PROVENT_KEY = grp.PROV_KEY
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
		,cl.COB


	-- Drop temp tables
	drop table if exists #proccodes
	drop table if exists #prockeys
	drop table if exists #claimids


END
GO

 IF OBJECT_ID('dbo.spInsightGetPrimaryCareWellnessVisits') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightGetPrimaryCareWellnessVisits >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightGetPrimaryCareWellnessVisits >>>'
GO
