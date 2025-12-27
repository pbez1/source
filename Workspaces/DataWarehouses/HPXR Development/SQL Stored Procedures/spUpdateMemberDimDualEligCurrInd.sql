USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spUpdateMemberDimDualEligCurrInd]    Script Date: 3/28/2019 1:52:38 PM ******/
DROP PROCEDURE [dbo].[spUpdateMemberDimDualEligCurrInd]
GO

/****** Object:  StoredProcedure [dbo].[spUpdateMemberDimDualEligCurrInd]    Script Date: 3/28/2019 1:52:38 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 2018-12-18
-- Description:	Identifies Gov't Members and sets the DUAL_ELIGIBLE_IND field if they are Dual Eligible (currently) or not
-- Change Log
-- Date			User			Description of Change
-- 2019-03-28	James Hanson	Update statement was setting Dual Eligbles to N instead of Y. Fixed!
-- =============================================

CREATE PROCEDURE [dbo].[spUpdateMemberDimDualEligCurrInd]
--exec spUpdateMemberDimDualEligCurrInd
as
BEGIN
	SET NOCOUNT ON;
	declare @covDate datetime

	set @covDate = getdate()

	drop table if exists #DualElig
	create table #DualElig
	(
		MEM_DERIVED_ID varchar(25)
		,MASTER_MEM_ID varchar(20)

	)

	--Dual Eligible with PS Medicare
	insert into #DualElig
	select distinct
		mmr.MEM_DERIVED_ID
		,mmr.MASTER_MEM_ID
	from RA_ADHOC.dbo.MMR mmr
	where 
		mmr.MEDICAID_IND = 'Y'
		and 
		mmr.MEM_DERIVED_ID is not null
		and
		mmr.YEARMONTH = 
		(
			--If current month isn't run pull in most recent month (in case data for a month is not loaded before the start of the month)
			select max(YEARMONTH)
			from RA_ADHOC.dbo.MMR mmrSub
			where mmrSub.YEARMONTH <= convert(varchar(6),@covDate,112)
		)

	UNION

	--Dual Eligible with PS Medicaid
	select 
		mem.MEM_DERIVED_ID
		,mem.MASTER_MEM_ID
	from MEMBER_MONTH_FACT mmf
		join MEMBER_DIM mem
			on mmf.MEM_KEY = mem.MEM_KEY
		join DATE_DIM effDate
			on mmf.MONTH_EFF_DT_KEY = effDate.DT_KEY
		join DATE_DIM termDate
			on mmf.MONTH_TERM_DT_KEY = termDate.DT_KEY
		join PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join MEDICAID_DIM mcd
			on mmf.MEDICAID_KEY = mcd.MEDICAID_KEY
	where
		convert(date,@covDate) between effDate.DATE_VALUE and termDate.DATE_VALUE
		and
		prd.PROD_CAT_CD  = 'M'
		and
		mcd.RATE_CATEGORY_CD in ('A','F','M')

	drop table if exists #DualPSCovered
	--Has both Medicare and Medicaid coverage with us
	select 
		mem.MASTER_MEM_ID
		,sum(case 
			when bsd.BUS_SEG_1 = 'Medicare' 
				then 1
			else 0
		end) as Medicare
		,sum(case 
			when bsd.BUS_SEG_1 = 'Medicaid' 
				then 1
			else 0
		end) as Medicaid
	INTO #DualPSCovered
	from MEMBER_MONTH_FACT mmf
		join MEMBER_DIM mem
			on mmf.MEM_KEY = mem.MEM_KEY
		join DATE_DIM effDate
			on mmf.MONTH_EFF_DT_KEY = effDate.DT_KEY
		join DATE_DIM termDate
			on mmf.MONTH_TERM_DT_KEY = termDate.DT_KEY
		join PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join MEDICAID_DIM mcd
			on mmf.MEDICAID_KEY = mcd.MEDICAID_KEY
		join BUS_SEG_DIM bsd
			on mmf.BUS_SEG_KEY = bsd.BUS_SEG_KEY
	where
		convert(date,@covDate) between effDate.DATE_VALUE and termDate.DATE_VALUE
		and
		prd.PROD_CAT_CD  = 'M'
		and
		bsd.BUS_SEG_1 in ('Medicare','Medicaid')
	group by
		mem.MASTER_MEM_ID
	having 
		sum(case 
			when bsd.BUS_SEG_1 = 'Medicare' 
				then 1
			else 0
		end) >= 1
		and
		sum(case 
			when bsd.BUS_SEG_1 = 'Medicaid' 
				then 1
			else 0
		end)  >= 1
	
	INSERT INTO #DualElig
	select mem.MEM_DERIVED_ID
		,mem.MASTER_MEM_ID
	from MEMBER_MONTH_FACT mmf
		join MEMBER_DIM mem
			on mmf.MEM_KEY = mem.MEM_KEY
		join DATE_DIM effDate
			on mmf.MONTH_EFF_DT_KEY = effDate.DT_KEY
		join DATE_DIM termDate
			on mmf.MONTH_TERM_DT_KEY = termDate.DT_KEY
		join PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join MEDICAID_DIM mcd
			on mmf.MEDICAID_KEY = mcd.MEDICAID_KEY
		join BUS_SEG_DIM bsd
			on mmf.BUS_SEG_KEY = bsd.BUS_SEG_KEY
		join #DualPSCovered dual
			on mem.MASTER_MEM_ID = dual.MASTER_MEM_ID
	where
		convert(date,@covDate) between effDate.DATE_VALUE and termDate.DATE_VALUE
		and
		prd.PROD_CAT_CD  = 'M'
		and
		--bsd.BUS_SEG_1 in ('Medicare','Medicaid')
		--and
		mem.MEM_DERIVED_ID not in (select MEM_DERIVED_ID from #DualElig)


	--Reset all Elig Inds to U
	UPDATE MEMBER_DIM
	set DUAL_ELIGIBLE_MCARE_MCAID_IND = 'U'

	--Update MEMBER_DIM, set Dual Elig = N for currently active members that aren't dual
	UPDATE mem
	SET DUAL_ELIGIBLE_MCARE_MCAID_IND = 'N'
	FROM MEMBER_MONTH_FACT mmf
		join MEMBER_DIM mem
			on mmf.MEM_KEY = mem.MEM_KEY
		join PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join DATE_DIM effDate
			on mmf.MONTH_EFF_DT_KEY = effDate.DT_KEY
		join DATE_DIM termDate
			on mmf.MONTH_TERM_DT_KEY = termDate.DT_KEY
		join GROUP_SUBGRP_DIM g
			on mmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where
		mem.DUAL_ELIGIBLE_MCARE_MCAID_IND <> 'Y'
		and convert(date,@covDate) between effDate.DATE_VALUE and termDate.DATE_VALUE
		--and g.BUS_TYPE = 'Government'
		and mem.MASTER_MEM_ID not in
		(
			select dual.MASTER_MEM_ID
			from #DualElig dual
		)

	--Update MEMBER_DIM, set Dual Elig = Y for currently active members who are dual
	UPDATE mem
	SET DUAL_ELIGIBLE_MCARE_MCAID_IND = 'Y'
	FROM MEMBER_MONTH_FACT mmf
		join MEMBER_DIM mem
			on mmf.MEM_KEY = mem.MEM_KEY
		join PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join DATE_DIM effDate
			on mmf.MONTH_EFF_DT_KEY = effDate.DT_KEY
		join DATE_DIM termDate
			on mmf.MONTH_TERM_DT_KEY = termDate.DT_KEY
		join GROUP_SUBGRP_DIM g
			on mmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where
		mem.DUAL_ELIGIBLE_MCARE_MCAID_IND <> 'Y'
		and convert(date,getdate()) between effDate.DATE_VALUE and termDate.DATE_VALUE
		--and g.BUS_TYPE = 'Government'
		and mem.MASTER_MEM_ID in
		(
			select dual.MASTER_MEM_ID
			from #DualElig dual
		)

	----Update MEMBER_DIM, set Dual Elig = N for non Medicaid\Medicare Members for all coverage dates
	--UPDATE MEMBER_DIM
	--set DUAL_ELIGIBLE_MCARE_MCAID_IND = 'N'
	--where
	--	--Not Medicaid\Medicare
	--	GRP_ID not like 'GA%'
	--	and
	--	GRP_ID not like 'NA%'
	--	and
	--	GRP_ID not like 'NK%'	

	--Remainder of members with be listed as U, these would be Gov't only with no current coverage
END
GO

