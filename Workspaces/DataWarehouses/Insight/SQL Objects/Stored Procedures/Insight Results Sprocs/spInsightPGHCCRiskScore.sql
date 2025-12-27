USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGHCCRiskScore') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGHCCRiskScore
    IF OBJECT_ID('dbo.spInsightPGHCCRiskScore') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGHCCRiskScore >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGHCCRiskScore >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Kevin Stine
Create Date: 2018-04-30
Description: Returns HCC Risk Score, Gap and Recapture Rates
Insight Process Group: <Insight Process Group>
Insight Names, Instances:
	HCC Risk Score
	HCC Risk Score Gap
	HCC Risk Score Recapture Rate 1+
	HCC Risk Score Recapture Rate 2+

Change Log:
Date		User			Description of Change
2018-04-30	Kevin Stine		Created sproc
2018-06-20	James Hanson	Added in the sysids, changed period to 'YTD - Month End' and removed date validation checks (we will be able to run history for prior full years so validations will break that)
2018-10-01	James Hanson	Added HCC Risk Score Recapture Rate 2+, Changed HCC Risk Score Recapture Rate to HCC Risk Score Recapture Rate 1+
2019-01-04	James Hanson	Fixed issue with Recapture Rate logic... it was pulling in 1+ for everything (even 2+) as the base logic was designed or just 1+ usage

***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGHCCRiskScore '1/1/2018', '12/31/2018'

CREATE PROCEDURE dbo.spInsightPGHCCRiskScore
	@incBeginDate datetime,
	@incEndDate datetime
AS
BEGIN
	SET NOCOUNT ON;

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	declare @periodCode varchar(25) = 'YTD - Month End'

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/

	if object_id('tempdb..#activeMembers') is not null drop table #activeMembers

	create table #activeMembers
		(MEM_KEY int primary key)

	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	
		-- Members with medical coverage in date range
		insert into #activeMembers
			(MEM_KEY)
		exec HPXR.dbo.spInsightGetActiveMembers
			@incBeginDate,
			@incEndDate,
			'M'	-- Medical Only

	/**
	 * Pre-processing of the dates to use
	 */
		-- Checks the period start date for first day of year - 1/1/xxxx
		--if @incBeginDate != DATEFROMPARTS(YEAR(@incBeginDate), 1, 1)
		--	--return 0
		--	select 'RETURN 0'
		---- Checks the period end date for last day of previous month
		--if @incEndDate != EOMONTH(GETDATE(), -1)
		--	--return 0
		--	select 'RETURN 0'

	/**
	 * Pre-processing section for MI_RISK table 
	 */
		-- Get the member results joining on MBI
		select distinct
			mir.*,
			md.*
		into #members
		from RA_ADHOC.dbo.MI_RISK_MA  mir
			inner join HPXR.dbo.vwMEMBER_DIM md 
				on mir.MBI = md.MEDICARE_NUM
			inner join HPXR.dbo.vwGROUP_SUBGRP_DIM gsd 
				on md.GRP_ID = gsd.GRP_ID
				and gsd.SUBGRP_ID is null
		where 
			PAYMENT_YEAR between year(@incBeginDate) + 1 and year(@incEndDate) + 1
			and gsd.CLIENT_ID = 'GA'
	
		union all

		-- Get the member results joining on HICNO for cases where an MBI is not present
		select distinct
			mir.*,
			mdh.*
		from RA_ADHOC.dbo.MI_RISK_MA mir
			inner join HPXR.dbo.vwMEMBER_DIM mdh 
				on (mir.HICNO = mdh.HIC_NUM) and mir.MBI is null
			inner join HPXR.dbo.vwGROUP_SUBGRP_DIM gsd 
				on mdh.GRP_ID = gsd.GRP_ID 
				and gsd.SUBGRP_ID is null
		where 
			PAYMENT_YEAR between year(@incBeginDate) + 1 and year(@incEndDate) + 1
			and gsd.CLIENT_ID = 'GA'

    /**
	 * Pre-processing section for recapture rate
	 */
		select distinct
			convert(decimal(18,4),
			case 
				when RECAPTURE = 'Y' 
					then 1 
				else 0 
			end) as numerator,
			convert(decimal(18,4),1) as denominator,
			hcc.*, 
			md.MEM_SRCKEY, 
			gsd.CLIENT_ID
		into #recapture_data
		from RA_ADHOC.dbo.MI_HCC_MA hcc
			inner join HPXR.dbo.vwMEMBER_DIM md 
				on hcc.MBI = md.MEDICARE_NUM
			inner join HPXR.dbo.vwGROUP_SUBGRP_DIM gsd 
				on md.GRP_ID = gsd.GRP_ID
				and gsd.SUBGRP_ID is null
		where 
			PAYMENT_YEAR between year(@incBeginDate)  and year(@incEndDate) 
			and gsd.CLIENT_ID = 'GA'

		union all

		select distinct 
			convert(decimal(18,4),
			case 
				when RECAPTURE = 'Y' 
					then 1 
				else 0 
			end) as numerator,
			convert(decimal(18,4),1) as denominator,
			hcc.*, 
			md.MEM_SRCKEY, 
			gsd.CLIENT_ID
		from RA_ADHOC.dbo.MI_HCC_MA hcc 
			inner join HPXR.dbo.vwMEMBER_DIM md 
				on (hcc.HICNO = md.HIC_NUM) and hcc.MBI is null
			inner join HPXR.dbo.vwGROUP_SUBGRP_DIM gsd 
				on md.GRP_ID = gsd.GRP_ID
				and gsd.SUBGRP_ID is null
		where 
			PAYMENT_YEAR between year(@incBeginDate)  and year(@incEndDate) 
			and gsd.CLIENT_ID = 'GA'

		select 
			numerator, 
			denominator, 
			MEM_SRCKEY
		into #recapture_rate_1
		from #recapture_data
		where DOS_COUNT >= 1

		select 
			numerator, 
			denominator, 
			MEM_SRCKEY
		into #recapture_rate_2
		from #recapture_data
		where DOS_COUNT >= 2

	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/
	
	/*********************************************************************************************
	HCC Risk Scores
	*********************************************************************************************/

	/***********************************************************
	HCC Risk Score
	***********************************************************/
		select 
			218 as INSIGHT_DEF_SYSID,
			6 as INSIGHT_INST_DEF_SYSID,	
			13 as INSIGHT_DATA_SRC_SYSID,
			13 as INSIGHT_INTERMED_DATA_SRC_SYSID,
			convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
			@periodCode as PERIOD_CODE,
			@incBeginDate as PERIOD_START_DATE, 
			@incEndDate as PERIOD_END_DATE,
			null as PERIOD_QLFR_DATE, 
			null as PROV_ID, 
			null as PROV_GRP_ID, 
			isnull(mem.MEM_SRCKEY, -1) as MEM_ID, 
			null as PCP_ASS_PROV_ID,
			null as PCP_ASS_GRP_PROV_ID,
			null as [PCP_ATT_PROV_ID],	
			null as [PCP_ATT_GRP_PROV_ID],	
			null as [PDP_ASS_PROV_ID],	
			null as [PDP_ASS_GRP_PROV_ID],	
			null as [PMHP_ASS_PROV_ID],	
			null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID],	
			null as [GRP_ID],
			null as [SUBGRP_ID],
			null as BUS_SEG_1,
			null as BUS_SEG_2,
			null as BUS_SEG_3,
			null as BUS_SEG_4,
			null as BUS_SEG_5,
			null as SUB_CAT_1,
			null as SUB_CAT_2,
			null as SUB_CAT_3,
			null as SUB_CAT_4,
			null as SUB_CAT_5,
			null as [RESULT_NUM],	
			null as [RESULT_DEN],	
			null as [RESULT_TEXT],
			null as [RESULT_DATE],
			mem.RAF_BU as [RESULT_NBR] 
		from #members mem

	/***********************************************************
	END HCC Risk Score
	***********************************************************/

		UNION ALL

	/***********************************************************
	HCC Risk Score Gap
	***********************************************************/
		select 
			219 as INSIGHT_DEF_SYSID,
			6 as INSIGHT_INST_DEF_SYSID,	
			13 as INSIGHT_DATA_SRC_SYSID,
			13 as INSIGHT_INTERMED_DATA_SRC_SYSID,
			convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
			@periodCode as PERIOD_CODE,
			@incBeginDate as PERIOD_START_DATE, 
			@incEndDate as PERIOD_END_DATE,
			null as PERIOD_QLFR_DATE, 
			null as PROV_ID, 
			null as PROV_GRP_ID, 
			isnull(mem.MEM_SRCKEY, -1) as MEM_ID, 
			null as PCP_ASS_PROV_ID,
			null as PCP_ASS_GRP_PROV_ID,
			null as [PCP_ATT_PROV_ID],	
			null as [PCP_ATT_GRP_PROV_ID],	
			null as [PDP_ASS_PROV_ID],	
			null as [PDP_ASS_GRP_PROV_ID],	
			null as [PMHP_ASS_PROV_ID],	
			null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID],	
			null as [GRP_ID],
			null as [SUBGRP_ID],
			null as BUS_SEG_1,
			null as BUS_SEG_2,
			null as BUS_SEG_3,
			null as BUS_SEG_4,
			null as BUS_SEG_5,
			null as SUB_CAT_1,
			null as SUB_CAT_2,
			null as SUB_CAT_3,
			null as SUB_CAT_4,
			null as SUB_CAT_5,
			null as [RESULT_NUM],	
			null as [RESULT_DEN],	
			null as [RESULT_TEXT],
			null as [RESULT_DATE],
			mem.RAF_BU_GAP as [RESULT_NBR]
		from #members mem

	/***********************************************************
	END HCC Risk Score Gap
	***********************************************************/

		UNION ALL

	/***********************************************************
	Recapture Rate 1+
	***********************************************************/
		select 
			220 as INSIGHT_DEF_SYSID,
			6 as INSIGHT_INST_DEF_SYSID,	
			13 as INSIGHT_DATA_SRC_SYSID,
			13 as INSIGHT_INTERMED_DATA_SRC_SYSID,
			convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
			@periodCode as PERIOD_CODE,
			@incBeginDate as PERIOD_START_DATE, 
			@incEndDate as PERIOD_END_DATE,
			null as PERIOD_QLFR_DATE, 
			null as PROV_ID, 
			null as PROV_GRP_ID, 
			isnull(rr.MEM_SRCKEY, -1) as MEM_ID, 
			null as PCP_ASS_PROV_ID,
			null as PCP_ASS_GRP_PROV_ID,
			null as [PCP_ATT_PROV_ID],	
			null as [PCP_ATT_GRP_PROV_ID],	
			null as [PDP_ASS_PROV_ID],	
			null as [PDP_ASS_GRP_PROV_ID],	
			null as [PMHP_ASS_PROV_ID],	
			null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID],	
			null as [GRP_ID],
			null as [SUBGRP_ID],
			null as BUS_SEG_1,
			null as BUS_SEG_2,
			null as BUS_SEG_3,
			null as BUS_SEG_4,
			null as BUS_SEG_5,
			null as SUB_CAT_1,
			null as SUB_CAT_2,
			null as SUB_CAT_3,
			null as SUB_CAT_4,
			null as SUB_CAT_5,
			sum(rr.numerator) as [RESULT_NUM],	
			sum(rr.denominator) as [RESULT_DEN],	
			null as [RESULT_TEXT],
			null as [RESULT_DATE],
			sum(rr.numerator)/sum(rr.denominator) as [RESULT_NBR]
		from #recapture_rate_1 rr
		group by
			rr.MEM_SRCKEY

	/***********************************************************
	END Recapture Rate
	***********************************************************/
		UNION ALL
	/***********************************************************
	Recapture Rate 2+
	***********************************************************/
		select 
			239 as INSIGHT_DEF_SYSID,
			6 as INSIGHT_INST_DEF_SYSID,	
			13 as INSIGHT_DATA_SRC_SYSID,
			13 as INSIGHT_INTERMED_DATA_SRC_SYSID,
			convert(varchar(6),@incEndDate,112) as REPORT_YEARMO,
			@periodCode as PERIOD_CODE,
			@incBeginDate as PERIOD_START_DATE, 
			@incEndDate as PERIOD_END_DATE,
			null as PERIOD_QLFR_DATE, 
			null as PROV_ID, 
			null as PROV_GRP_ID, 
			isnull(rr.MEM_SRCKEY, -1) as MEM_ID, 
			null as PCP_ASS_PROV_ID,
			null as PCP_ASS_GRP_PROV_ID,
			null as [PCP_ATT_PROV_ID],	
			null as [PCP_ATT_GRP_PROV_ID],	
			null as [PDP_ASS_PROV_ID],	
			null as [PDP_ASS_GRP_PROV_ID],	
			null as [PMHP_ASS_PROV_ID],	
			null as [PMHP_ASS_GRP_PROV_ID] ,null as [PROD_ID] , null as [CLASS_PLAN_ID],	
			null as [GRP_ID],
			null as [SUBGRP_ID],
			null as BUS_SEG_1,
			null as BUS_SEG_2,
			null as BUS_SEG_3,
			null as BUS_SEG_4,
			null as BUS_SEG_5,
			null as SUB_CAT_1,
			null as SUB_CAT_2,
			null as SUB_CAT_3,
			null as SUB_CAT_4,
			null as SUB_CAT_5,
			sum(rr.numerator) as [RESULT_NUM],	
			sum(rr.denominator) as [RESULT_DEN],	
			null as [RESULT_TEXT],
			null as [RESULT_DATE],
			sum(rr.numerator)/sum(rr.denominator) as [RESULT_NBR]
		from #recapture_rate_2 rr
		group by
			rr.MEM_SRCKEY

	/***********************************************************
	END Recapture Rate
	***********************************************************/

	/*********************************************************************************************
	END HCC Risk Scores
	*********************************************************************************************/
	/************************************************************************************************************************/

	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/

		drop table #members
		drop table #activeMembers
		drop table #recapture_data
		drop table #recapture_rate_1
		drop table #recapture_rate_2

END
GO

 IF OBJECT_ID('dbo.spInsightPGHCCRiskScore') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGHCCRiskScore >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGHCCRiskScore >>>'
GO
