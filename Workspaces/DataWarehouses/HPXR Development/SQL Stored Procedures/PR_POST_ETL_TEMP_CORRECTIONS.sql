USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[PR_POST_ETL_TEMP_CORRECTIONS]    Script Date: 2/11/2020 3:58:01 PM ******/
DROP PROCEDURE [dbo].[PR_POST_ETL_TEMP_CORRECTIONS]
GO

/****** Object:  StoredProcedure [dbo].[PR_POST_ETL_TEMP_CORRECTIONS]    Script Date: 2/11/2020 3:58:01 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[PR_POST_ETL_TEMP_CORRECTIONS]


--exec PR_POST_ETL_TEMP_CORRECTIONS
AS

--************************************************************************************************
-- Script Name: PR_POST_ETL_TEMP_CORRECTIONS.SQL						
-- Creation Date: 12/19/2007							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: This script simply runs various TSQL statements to effect
--			changes in HPXR that the ETL is not currently accounting for.
--			These statements should ultimately be corrected in the ETL and
--			removed from this script				
-- 									
-- Dependencies: ETL needs to have completed	
--									
-- Input Parameters: <list any input parameters>			
--									
-- Output Parameters: <list any output parameters>			
--									
-- Return Status: <list any return codes>				
--									
-- Usage: EXEC PR_POST_ETL_TEMP_CORRECTIONS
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
-- ====================================================================	
-- 2/15/2008	Jody Pilsworth	Added update for CLAIM_FACT.PROV_ADDR_TYPE_CD									
-- 8/18/2008	Jody Pilsworth	Added Delete Statement to remove records that 
--								no longer exist in the FACETS database
-- 10/23/2008	Jody Pilsworth	Recast as SP
-- 03/02/2012	Jody Pilsworth	Commented out section to remove records that 
--								no longer exist in the FACETS database; Due to
--								upcoming Facets archiving project
-- 03/11/2012	Jody Pilsworth	Uncommented out section to remove records that 
--								no longer exist in the FACETS database; Instead 
--								added in left join to the CLAR table to make 
--								sure and not delete records that have been archived.
-- 07/27/2015	Jody Pilsworth	Modifying references to claims to isolate FACETS (due to medicaid 711/dco) 
-- 2015-09-08	James Hanson	Updating Commercial Rx claims that were not loading until September (for August Paid Dates) with the true Caremark Paid Date
-- 2015-10-07	Jody Pilsworth	Modified Paid Date Update Qry to exclude medicaid converted Rx claims
-- 2016-03-08	Jody Pilsworth	Commented out section - "Delete Statement to remove records that no longer exist in the FACETS database", due to Facets Archiving Project
-- 2016-07-26	Jody Pilsworth	Uncommented out Claim Fact Delete statement and tested against logic for CLAR archived claims
-- 2017-01-05	Jody Pilsworth	Added to code to update Caremark Medicaid Rx claims to reset the paid date on CLAIM_FACT where Batch ID = 'MCAID16';
--								Remediated code that updates non Rx claims where Paid date is not the latest iteration
-- 2017-01-10	Jody Pilsworth	Cleaned updates and made Rx updates faster
-- 2017-06-13	Jody Pilsworth	Added update for Process Date
-- 2017-08-15	James Hanson	Added logic to update MedImpact Rx Claims there were backlogged with the paid date from Medimpact (rather than the Facets Paid Date). These were loaded between 7/17/2017 and 07/19/2017 and represent filled dates from 1/1/2017
-- 2017-11-29	Jody Pilsworth	Update to CLAIM_FACT.EDI_REF_NUM for CLED updates that aren't flagged via the last action date in CLCL
-- 2017-12-14	James Hanson	Addded logic to update MedImpact Rx Claims with actual Paid Date in 2017-09. These claims were not loaded in Facets until October. Need to update with true paid dates. 
-- 2018-05-17	James Hanson	Modifying all logic that updates the paid dates on CLAIM_FACT from RXCLAIMLINE_FACT to work with new Reversal logic being implemented
-- 2018-05-29	James Hanson	Adding queries to update NULL valued COB measures and set to 0 (there are likely more that need this and it really should be done in the mapping but I am going with this shortcut for now)
--								Moving exec PR_POPULATE_ZZ_WORKING_CLAIM_ADJ out of adjustments ETL mappings (they are now disabled with switch to reversal claims) and placing in here
-- 2018-12-18	James Hanson	Added call to spUpdateMemberDimDualEligCurrInd to update the new field, DUAL_ELIGIBLE_CURRENT_IND, on MEMBER_DIM. This is dependent on fact tables in HPXR completed so we are running in Post ETL.
-- 2020-02-11	James Hanson	Added Opum Rx Paid Date udpate logic for history loaded
--
--************************************************************************************************

--USE HPXR

-- ==============================================================================

-- Claim Fact Process Date Update 
-- Added 6/13/2017 // JEP
-- unsure why this is needed and may try to leave out and manually track to see why this would get out of sync

/*
UPDATE CF
SET CF.PROCESSED_DT_KEY = CLCL.FACETS_PROCESSED_DT_KEY
FROM 
	HPXR.dbo.CLAIM_FACT AS CF
      INNER JOIN HPXR.dbo.DATE_DIM AS PDD
            ON CF.PROCESSED_DT_KEY = PDD.DT_KEY
      INNER JOIN (Select CLCL_ID,CLCL_CL_TYPE,CAST(Convert(char(8),CLCL_ACPT_DTM,112) AS INT) AS FACETS_PROCESSED_DT_KEY From FACETS.dbo.CMC_CLCL_CLAIM) AS CLCL 
			ON CF.CLAIM_ID = CLCL.CLCL_ID 
WHERE 
		(
			(CF.PROCESSED_DT_KEY <> CLCL.FACETS_PROCESSED_DT_KEY AND CF.PROCESSED_DT_KEY <> 0)
			OR (CF.PROCESSED_DT_KEY = 0 AND CLCL.FACETS_PROCESSED_DT_KEY > 17530101)
		)
;
*/

-- ==============================================================================
--Update CLAIM_FACT Paid Date

drop table if exists #OptumRxBacklog

select cf.CLAIM_ID
INTO #OptumRxBacklog
from HPXR.dbo.CLAIM_FACT cf
	join HPXR.dbo.PROVIDER_DIM prv
		on cf.SERV_PROV_KEY = prv.PROV_KEY
where
	cf.INPUT_DT_KEY <= 202002029
	and
	prv.PROV_SRCKEY = '3999952'


drop table if exists #MedImpactBackLog

select cf.CLAIM_ID
INTO #MedImpactBackLog
from HPXR.dbo.CLAIM_FACT cf
	join HPXR.dbo.PROVIDER_DIM prv
		on cf.SERV_PROV_KEY = prv.PROV_KEY
where
	cf.INPUT_DT_KEY <= 20170719
	and
	prv.PROV_SRCKEY = '3999955'
;
--Medimpact Part II backlogged claims (2017-09 only)
Insert INTO #MedImpactBackLog
select
	case 
		when rd.REVERSAL_IND = 'N'
			then rf.FULL_CLAIM_ID
		when rd.REVERSAL_IND = 'Y'
			then concat(left(rf.FULL_CLAIM_ID,11), right(rf.FULL_CLAIM_ID,1)+1)
		end as CLAIM_ID
from RXCLAIMLINE_FACT rf
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
where
	rf.CLAIMPAIDDATEKEY between 20170901 and 20170930
	and
	rd.DATA_SOURCE_CD = 'MEDIMPACT'


drop table if exists #UpdateCFFromRX_PD_DT_KEY_prep
drop table if exists #UpdateCFFromRX_PD_DT_KEY

--Convert the old claim id format in rx to the new one (that includes reversals in claim_fact as well)

--Commercial Rx Claims loaded late (loaded in Septemember but Paid in August)
--original
Select 
	MC.FULL_CLAIM_ID as CF_CLAIM_ID	--this tells us the CLAIM_FACT record to update
	,'N' as CF_REVERSAL_IND
	,MC.FULL_CLAIM_ID as RX_CLAIM_ID	--this tells us where to pull the PD_DT_KEY_FORM
	,'N' as RX_REVERSAL_IND
	,'COMMRX' as SRC
Into #UpdateCFFromRX_PD_DT_KEY_prep
From HPXR_STAGE.[stage].[ComRxClaimsPaidDateUpdated_20150904] AS MC 
Where
	MC.FULL_CLAIM_ID like '%00'
UNION 
--adjustment
Select 
	MC.FULL_CLAIM_ID as CF_CLAIM_ID
	,'N' as CF_REVERSAL_IND
	,concat(left(MC.FULL_CLAIM_ID,11),right(MC.FULL_CLAIM_ID,1)-1) as RX_CLAIM_ID	--Rx won't contain the adjustment claim unless it was processed in Facets only so point to the reversal record to get the Paid Date
	,'Y' as RX_REVERSAL_IND
	,'COMMRX' as SRC
From HPXR_STAGE.[stage].[ComRxClaimsPaidDateUpdated_20150904] AS MC 
Where
	MC.FULL_CLAIM_ID not like '%00'
UNION
--reversal
Select 
	concat(left(MC.FULL_CLAIM_ID,11),right(MC.FULL_CLAIM_ID,1)-1) as CF_FULL_CLAIM_ID
	,'Y' as CF_REVERSAL_IND
	,concat(left(MC.FULL_CLAIM_ID,11),right(MC.FULL_CLAIM_ID,1)-1) as RX_FULL_CLAIM_ID
	,'Y' as RX_REVERSAL_IND 
	,'COMMRX' as SRC
From HPXR_STAGE.[stage].[ComRxClaimsPaidDateUpdated_20150904] AS MC 
Where
	MC.FULL_CLAIM_ID not like '%00'
UNION

--Missing Medicaid Caremark Rx claims found in Jan 2017
--original
Select 
	MC.CLCL_ID as CF_CLAIM_ID	--this tells us the CLAIM_FACT record to update
	,'N' as CF_REVERSAL_IND
	,MC.CLCL_ID as RX_CLAIM_ID	--this tells us where to pull the PD_DT_KEY_FORM
	,'N' as RX_REVERSAL_IND
	,'MCAID16' as SRC
From HPXR_STAGE.[stage].MCAID16 AS MC 
Where
	MC.CLCL_ID like '%00'
UNION 
--adjustment
Select 
	MC.CLCL_ID as CF_CLAIM_ID
	,'N' as CF_REVERSAL_IND
	,concat(left(MC.CLCL_ID,11),right(MC.CLCL_ID,1)-1) as RX_CLAIM_ID	--Rx won't contain the adjustment claim unless it was processed in Facets only so point to the reversal record to get the Paid Date
	,'Y' as RX_REVERSAL_IND
	,'MCAID16' as SRC
From HPXR_STAGE.[stage].MCAID16 AS MC 
Where
	MC.CLCL_ID not like '%00'
UNION
--reversal
Select 
	concat(left(MC.CLCL_ID,11),right(MC.CLCL_ID,1)-1) as CF_FULL_CLAIM_ID
	,'Y' as CF_REVERSAL_IND
	,concat(left(MC.CLCL_ID,11),right(MC.CLCL_ID,1)-1) as RX_FULL_CLAIM_ID
	,'Y' as RX_REVERSAL_IND 
	,'MCAID16' as SRC
From HPXR_STAGE.[stage].MCAID16 AS MC 
Where
	MC.CLCL_ID not like '%00'
UNION

--Medicaid Converted Claims (we just exclude these from updating in the generic update statement... we don't update from rxclaimline_fact
--original
Select 
	MC.CLAIM_ID as CF_CLAIM_ID	--this tells us the CLAIM_FACT record to update
	,'N' as CF_REVERSAL_IND
	,MC.CLAIM_ID as RX_CLAIM_ID	--this tells us where to pull the PD_DT_KEY_FORM
	,'N' as RX_REVERSAL_IND
	,'MCAIDCONV' as SRC
From HPXR_STAGE.[stage].MEDICAID_CONV_RX_CLAIMS AS MC 
Where
	MC.CLAIM_ID like '%00'
UNION 
--adjustment
Select 
	MC.CLAIM_ID as CF_CLAIM_ID
	,'N' as CF_REVERSAL_IND
	,concat(left(MC.CLAIM_ID,11),right(MC.CLAIM_ID,1)-1) as RX_CLAIM_ID	--Rx won't contain the adjustment claim unless it was processed in Facets only so point to the reversal record to get the Paid Date
	,'Y' as RX_REVERSAL_IND
	,'MCAIDCONV' as SRC
From HPXR_STAGE.[stage].MEDICAID_CONV_RX_CLAIMS AS MC 
Where
	MC.CLAIM_ID not like '%00'
UNION
--reversal
Select 
	concat(left(MC.CLAIM_ID,11),right(MC.CLAIM_ID,1)-1) as CF_FULL_CLAIM_ID
	,'Y' as CF_REVERSAL_IND
	,concat(left(MC.CLAIM_ID,11),right(MC.CLAIM_ID,1)-1) as RX_FULL_CLAIM_ID
	,'Y' as RX_REVERSAL_IND 
	,'MCAIDCONV' as SRC
From HPXR_STAGE.[stage].MEDICAID_CONV_RX_CLAIMS AS MC 
Where
	MC.CLAIM_ID not like '%00'
UNION

--Medimpact claims loaded after "go live". Medimpact started on 1/1/17 but we didn't load into Facets until 20170720. Then an issue exists where claims weren't loaded into Facets in September 2017
--original
Select 
	MC.CLAIM_ID as CF_CLAIM_ID	--this tells us the CLAIM_FACT record to update
	,'N' as CF_REVERSAL_IND
	,MC.CLAIM_ID as RX_CLAIM_ID	--this tells us where to pull the PD_DT_KEY_FORM
	,'N' as RX_REVERSAL_IND
	,'MEDIMPACTBACKLOG' as SRC
From #MedImpactBackLog AS MC 
Where
	MC.CLAIM_ID like '%00'
UNION 
--adjustment
Select 
	MC.CLAIM_ID as CF_CLAIM_ID
	,'N' as CF_REVERSAL_IND
	,concat(left(MC.CLAIM_ID,11),right(MC.CLAIM_ID,1)-1) as RX_CLAIM_ID	--Rx won't contain the adjustment claim unless it was processed in Facets only so point to the reversal record to get the Paid Date
	,'Y' as RX_REVERSAL_IND
	,'MEDIMPACTBACKLOG' as SRC
From #MedImpactBackLog AS MC 
Where
	MC.CLAIM_ID not like '%00'
UNION
--reversal
Select 
	concat(left(MC.CLAIM_ID,11),right(MC.CLAIM_ID,1)-1) as CF_FULL_CLAIM_ID
	,'Y' as CF_REVERSAL_IND
	,concat(left(MC.CLAIM_ID,11),right(MC.CLAIM_ID,1)-1) as RX_FULL_CLAIM_ID
	,'Y' as RX_REVERSAL_IND 
	,'MEDIMPACTBACKLOG' as SRC
From #MedImpactBackLog AS MC 
Where
	MC.CLAIM_ID not like '%00'
UNION

--OpumRx claims loaded after "go live". Medimpact started on 11/1/19 but we didn't load into Facets until TBD
--original
Select 
	MC.CLAIM_ID as CF_CLAIM_ID	--this tells us the CLAIM_FACT record to update
	,'N' as CF_REVERSAL_IND
	,MC.CLAIM_ID as RX_CLAIM_ID	--this tells us where to pull the PD_DT_KEY_FORM
	,'N' as RX_REVERSAL_IND
	,'OPTUMRXBACKLOG' as SRC

From #OptumRxBacklog AS MC 
Where
	MC.CLAIM_ID like '%00'
UNION 
--adjustment
Select 
	MC.CLAIM_ID as CF_CLAIM_ID
	,'N' as CF_REVERSAL_IND
	,concat(left(MC.CLAIM_ID,11),right(MC.CLAIM_ID,1)-1) as RX_CLAIM_ID	--Rx won't contain the adjustment claim unless it was processed in Facets only so point to the reversal record to get the Paid Date
	,'Y' as RX_REVERSAL_IND
	,'OPTUMRXBACKLOG' as SRC
From #OptumRxBacklog AS MC 
Where
	MC.CLAIM_ID not like '%00'
UNION
--reversal
Select 
	concat(left(MC.CLAIM_ID,11),right(MC.CLAIM_ID,1)-1) as CF_FULL_CLAIM_ID
	,'Y' as CF_REVERSAL_IND
	,concat(left(MC.CLAIM_ID,11),right(MC.CLAIM_ID,1)-1) as RX_FULL_CLAIM_ID
	,'Y' as RX_REVERSAL_IND 
	,'OPTUMRXBACKLOG' as SRC
From #OptumRxBacklog AS MC 
Where
	MC.CLAIM_ID not like '%00'

--join up the necessary records and put in a temp table to later use to update CLAIM_FACT
select 
	p.*
	,cf.CLAIM_FACT_KEY
	,cf.CLAIM_ID
	,cf.CLAIM_NUM
	,cf.PD_DT_KEY
	,cf.ADJ_PD_DT_KEY
	,cd.REVERSAL_IND as CF_J_REVERSAL_IND
	,rf.FULL_CLAIM_ID
	,rf.DATA_SOURCE_ID
	,rd.REVERSAL_IND as RX_J_REVERSAL_IND
	,rf.CLAIMPAIDDATEKEY
INTO #UpdateCFFromRX_PD_DT_KEY
from #UpdateCFFromRX_PD_DT_KEY_prep p
	join CLAIM_FACT cf
			join CLAIM_DIM cd
				on cf.CLAIM_KEY = cd.CLAIM_KEY
		on cf.CLAIM_ID = p.CF_CLAIM_ID
		and cd.REVERSAL_IND = p.CF_REVERSAL_IND
	join RXCLAIMLINE_FACT rf
			join RXCLAIMLINE_DIM rd
				on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
			on rf.FULL_CLAIM_ID = p.RX_CLAIM_ID
		and rd.REVERSAL_IND = p.RX_REVERSAL_IND




-- Update CLAIM_FACT Paid Dates if not the latest version (should be small number)
-- Exclude any claims that we need to update later (based off of RXCLAIMLINE_FACT)
-- This query hits the non reversals only
Update CF
Set PD_DT_KEY = Convert(char(8),FACETS.CLCL_PAID_DT,112)
	,ADJ_PD_DT_KEY = Convert(char(8),FACETS.CLCL_PAID_DT,112)
From
	HPXR.dbo.CLAIM_FACT AS CF
		Inner Join HPXR.dbo.CLAIM_DIM AS CD 
			ON CF.CLAIM_KEY = CD.CLAIM_KEY 
				AND CD.SOURCE_CD = 'FACETS' 
		Inner Join HPXR.dbo.DATE_DIM AS DD
			ON CF.PD_DT_KEY = DD.DT_KEY
		Inner Join FACETS.dbo.CMC_CLCL_CLAIM AS FACETS
			ON CF.CLAIM_ID = FACETS.CLCL_ID
Where 
	DD.DATE_VALUE <> FACETS.CLCL_PAID_DT
	AND CF.CLAIM_FACT_KEY not in (select u.CLAIM_FACT_KEY from #UpdateCFFromRX_PD_DT_KEY u)
	and CD.REVERSAL_IND = 'N'	--exclude the updating of reversal records, we will update these in the next statement

-- Update CLAIM_FACT Paid Dates if not the latest version (should be small number)
-- Exclude any claims that we need to update later (based off of RXCLAIMLINE_FACT)
-- This query hits the reversals only
Update cfRev
Set PD_DT_KEY = cfAdj.PD_DT_KEY
	,ADJ_PD_DT_KEY = cfAdj.PD_DT_KEY
from CLAIM_FACT cfRev
	join CLAIM_DIM cdRev
		on cfRev.CLAIM_KEY = cdRev.CLAIM_KEY
		and cdRev.REVERSAL_IND = 'Y'
		AND cdRev.SOURCE_CD = 'FACETS' 
	join CLAIM_FACT cfAdj
		on cfRev.CORRECTED_CLAIM_ID = cfAdj.CLAIM_ID
		and cfAdj.CLAIM_NUM = 1
	join CLAIM_DIM cdAdj
		on cfAdj.CLAIM_KEY = cdAdj.CLAIM_KEY
		and cdAdj.REVERSAL_IND = 'N'
where
	cfRev.PD_DT_KEY <> cfAdj.PD_DT_KEY
	and cfRev.CLAIM_FACT_KEY not in (select u.CLAIM_FACT_KEY from #UpdateCFFromRX_PD_DT_KEY u)


--update CLAIM_FACT from RXCLAIMLINE_FACT
UPDATE cf
set cf.PD_DT_KEY = u.CLAIMPAIDDATEKEY
	,cf.ADJ_PD_DT_KEY = u.CLAIMPAIDDATEKEY
from #UpdateCFFromRX_PD_DT_KEY u
	join CLAIM_FACT cf
		on cf.CLAIM_FACT_KEY = u.CLAIM_FACT_KEY
where cf.PD_DT_KEY <> CLAIMPAIDDATEKEY


-- ==============================================================================


-- Update Statement to Correct CLAIM_FACT.PROV_ADDR_TYPE_CD Changes not being Captured in ETL:
-- Added 2/15/2008 Jody Pilsworth

Update HPXR.dbo.CLAIM_FACT
Set PROV_ADDR_TYPE_CD = FACETS.PRAD_TYPE
From
	HPXR.dbo.CLAIM_FACT AS HPXR
		Inner Join dbo.CLAIM_DIM AS CD 
			ON HPXR.CLAIM_KEY = CD.CLAIM_KEY AND CD.SOURCE_CD = 'FACETS' 
		Inner Join FACETS.dbo.CMC_CLCL_CLAIM AS FACETS
			ON HPXR.CLAIM_ID = FACETS.CLCL_ID
Where 
	HPXR.PROV_ADDR_TYPE_CD <> FACETS.PRAD_TYPE

-- Testing:
--Select 
--	HPXR.CLAIM_ID
--	,HPXR.PROV_ADDR_TYPE_CD
--	,FACETS.CLCL_ID
--	,FACETS.PRAD_TYPE
--From
--	HPXR.dbo.CLAIM_FACT AS HPXR
--		Inner Join FACETS.dbo.CMC_CLCL_CLAIM AS FACETS
--			ON HPXR.CLAIM_ID = FACETS.CLCL_ID
--Where 
--	HPXR.PROV_ADDR_TYPE_CD <> FACETS.PRAD_TYPE

-- ==============================================================================

-- Delete Statement to remove records that no longer exist in the FACETS database
-- Added 8/18/2008 Jody Pilsworth

Delete CF
From HPXR.dbo.CLAIM_FACT AS CF
		Inner Join HPXR.dbo.CLAIM_DIM AS CD
			ON CF.CLAIM_KEY = CD.CLAIM_KEY 
				AND CD.SOURCE_CD = 'FACETS' 
Where  
		NOT EXISTS (Select 1 From FACETS.dbo.CMC_CLAR_ARCHIVE AS CLAR Where CF.CLAIM_ID = CLAR.CLCL_ID AND CLAR.CLAR_STATUS = 'C')
		AND NOT EXISTS (Select 1 From FACETS.dbo.CMC_CDML_CL_LINE AS CDML Where CF.CLAIM_ID = CDML.CLCL_ID AND CF.CLAIM_NUM = CDML.CDML_SEQ_NO)
		AND NOT EXISTS (Select 1 From FACETS.dbo.CMC_CDDL_CL_LINE AS CDDL Where CF.CLAIM_ID = CDDL.CLCL_ID AND CF.CLAIM_NUM = CDDL.CDDL_SEQ_NO)
		AND NOT EXISTS (Select 1 From FACETS.dbo.CMC_CLDH_DEN_HIST AS CLDH Where CF.CLAIM_ID = CLDH.CLCL_ID AND CF.CLAIM_NUM = CLDH.CLDH_SEQ_NO)
-- ==============================================================================

-- Update to CLAIM_FACT.EDI_REF_NUM for CLED updates that aren't flagged via the last action date in CLCL
-- Added 11/29/2017 // JEP
DROP TABLE IF EXISTS #CF_CLED_UPDATES;

Select --Top 1000000
	CF.CLAIM_FACT_KEY
	,CF.EDI_REF_NUM
	,CLED.CLED_EXT_REF
Into #CF_CLED_UPDATES
From HPXR.dbo.CLAIM_FACT AS CF
	Inner Join FACETS.dbo.CMCV_CLED_BASE AS CLED ON CF.CLAIM_ID = CLED.CLCL_ID
Where
	CF.EDI_REF_NUM <> CLED.CLED_EXT_REF

Update CF
Set EDI_REF_NUM = U.CLED_EXT_REF
From HPXR.dbo.CLAIM_FACT AS CF Inner Join #CF_CLED_UPDATES AS U ON CF.CLAIM_FACT_KEY = U.CLAIM_FACT_KEY

--jrh added 2018-05-16... the prior edi query didn't capture all the possible edi values
--Update the EDI_REF_NUM when it doesn't match Facets. Appears that values on this table can be updated but that doesn't trigger an update the modified date on the claim records. Hence, post mapping update script will capture these:
	UPDATE cf
	SET EDI_REF_NUM = cled.CLED_EXT_REF
	from HPXR.dbo.CLAIM_FACT cf
		join FACETS.dbo.CMC_CLED_EDI_DATA cled
			on cf.CLAIM_ID = cled.CLCL_ID
	where
		isnull(cf.EDI_REF_NUM,'foobar') <> cled.CLED_EXT_REF
		and
		CLED_EXT_REF <> ''

-- ==============================================================================

/* Testing
Select 
	CF.CLAIM_ID
	,CF.PD_DT_KEY
	,RF.CLAIMPAIDDATEKEY
FROM 
	HPXR.dbo.CLAIM_FACT AS CF 
	Inner Join HPXR.dbo.RXCLAIMLINE_FACT AS RF
		ON CF.CLAIM_ID = RF.FULL_CLAIM_ID
WHERE
	(
	  CF.CLAIM_ID IN (Select CLAIM_ID From #COMMRX)
	  --CF.CLAIM_ID IN (Select FULL_CLAIM_ID From HPXR_STAGE.stage.ComRxClaimsPaidDateUpdated_20150904)
	  AND RF.CLAIMPAIDDATEKEY between 20150801 and 20150831	--only include Rx claims paid in August 2015
	  AND CF.PD_DT_KEY <> RF.CLAIMPAIDDATEKEY
	) 
	OR
	(
	  CF.CLAIM_ID IN (Select CLCL_ID From #MCAID16)
	  AND CF.PD_DT_KEY <> RF.CLAIMPAIDDATEKEY
	)

-- COMM RX Update 
Select 
	CF.CLAIM_ID
	,CF.PD_DT_KEY
	,RF.CLAIMPAIDDATEKEY
FROM 
	HPXR.dbo.CLAIM_FACT AS CF 
	Inner Join HPXR.dbo.RXCLAIMLINE_FACT AS RF
		ON CF.CLAIM_ID = RF.FULL_CLAIM_ID
			AND RF.CLAIMPAIDDATEKEY between 20150801 and 20150831	--only include Rx claims paid in August 2015
WHERE
	CF.CLAIM_ID IN (Select CLAIM_ID From #COMMRX)
	AND CF.PD_DT_KEY <> RF.CLAIMPAIDDATEKEY

-- MCAID16 Missed claims Update
Select 
	CF.CLAIM_ID
	,CF.PD_DT_KEY
	,RF.CLAIMPAIDDATEKEY
FROM 
	HPXR.dbo.CLAIM_FACT AS CF 
	Inner Join HPXR.dbo.RXCLAIMLINE_FACT AS RF
		ON CF.CLAIM_ID = RF.FULL_CLAIM_ID
WHERE
	  CF.CLAIM_ID IN (Select CLCL_ID From #MCAID16)
	  AND CF.PD_DT_KEY <> RF.CLAIMPAIDDATEKEY


Select 
	CF.CLAIM_ID
	,CF.PD_DT_KEY
	,RF.FULL_CLAIM_ID
	,RF.CLAIMPAIDDATEKEY
FROM 
	HPXR.dbo.CLAIM_FACT AS CF 
	Inner Join HPXR.dbo.RXCLAIMLINE_FACT AS RF
		ON CF.CLAIM_ID = RF.FULL_CLAIM_ID
			AND CF.CLAIM_ID = '154178631800'

Select CLAIM_ID From #COMMRX Where CLAIM_ID = '154178631800'
Select CLCL_ID From #MCAID16 Where CLCL_ID = '154178631800'

*/
-- ==============================================================================
	
	UPDATE CLAIM_FACT
	set ADJ_COB_AMT = 0
	where
		ADJ_COB_AMT is null

	
	update CLAIM_FACT
	set ADJ_COB_CHG_AMT = 0
	where
		ADJ_COB_CHG_AMT is null

	
	update CLAIM_FACT
	set COB_AMT = 0
	where
		COB_AMT is null

	
	Update CLAIM_FACT
	set COB_CHG_AMT = 0
	where
		COB_CHG_AMT is null

	
	update  CLAIM_FACT
	set HDR_COB_AMT = 0
	where
		HDR_COB_AMT is null 
-- ==============================================================================

	exec PR_POPULATE_ZZ_WORKING_CLAIM_ADJ

-- ==============================================================================
--This was in the POST SQL Target section on the Rx Fact sessions... moving to this sproc

	Update dbo.RXCLAIMLINE_FACT
	Set MEM_KEY = CF.MEM_KEY
		,GRP_SUBGRP_KEY = CF.GRP_SUBGRP_KEY
	From 
		dbo.RXCLAIMLINE_FACT AS RF
		  Inner Join dbo.CLAIM_FACT AS CF
			ON RF.CLAIM_ID = CF.CLAIM_ID
	Where RF.MEM_KEY = 0 AND CF.MEM_KEY <> 0

-- ==============================================================================
	--Call to spUpdateMemberDimDualEligCurrInd to update the new field, DUAL_ELIGIBLE_CURRENT_IND, on MEMBER_DIM. This is dependent on fact tables in HPXR completed so we are running in Post ETL.
	exec spUpdateMemberDimDualEligCurrInd

-- ==============================================================================

--Temp fix due to State Name not being populated correctly (state code is)
--UPDATE MEMBER_DIM
--set STATE_NAME = CODE_MGT.CODE_DESC
--from [dbo].[MEMBER_DIM]
--	join CODE_MGT
--		on MEMBER_DIM.STATE_CD = CODE_MGT.CODE_VALUE
--		and CODE_TYPE = '#ALL'
--		and CODE_CATEGORY = 'ST'
--where
--	isnull(STATE_CD,'') <> ''



--Adhoc fix for this one record coming through alteryx wrong... seems to be getting mixed up with Richland, IL (even though the City listed is ND)
UPDATE MEMBER_DIM
set CNTY_CD = '38077'
where 
	STATE_CD = 'ND'
	and 
	CNTY_NAME = 'Richland'
	and
	CNTY_CD = '30083'


UPDATE MEMBER_DIM
set CNTY_CD = '16081'
where 
	STATE_CD = 'ID'
	and 
	CNTY_NAME = 'Teton'
	and
	CNTY_CD = '16039'


--Remove any County Codes where the length is not five (in some cases we only get the state fips, nto county and these end up as just two digts and not very helpful)
update MEMBER_DIM
set CNTY_CD = ''
where len(CNTY_CD) <> 5

--Update FIPS code based on MDS table maintained by the anals
--State FIPS Codes
	Drop Table If Exists #StateFIPS

	select 'AL' as StateCode ,'01' as StateFIPS 
	INTO #StateFIPS
	UNION
	select 'AK','02' UNION
	select 'AZ','04' UNION
	select 'AR','05' UNION
	select 'CA','06' UNION
	select 'CO','08' UNION
	select 'CT','09' UNION
	select 'DE','10' UNION
	select 'FL','12' UNION
	select 'GA','13' UNION
	select 'HI','15' UNION
	select 'ID','16' UNION
	select 'IL','17' UNION
	select 'IN','18' UNION
	select 'IA','19' UNION
	select 'KS','20' UNION
	select 'KY','21' UNION
	select 'LA','22' UNION
	select 'ME','23' UNION
	select 'MD','24' UNION
	select 'MA','25' UNION
	select 'MI','26' UNION
	select 'MN','27' UNION
	select 'MS','28' UNION
	select 'MO','29' UNION
	select 'MT','30' UNION
	select 'NE','31' UNION
	select 'NV','32' UNION
	select 'NH','33' UNION
	select 'NJ','34' UNION
	select 'NM','35' UNION
	select 'NY','36' UNION
	select 'NC','37' UNION
	select 'ND','38' UNION
	select 'OH','39' UNION
	select 'OK','40' UNION
	select 'OR','41' UNION
	select 'PA','42' UNION
	select 'RI','44' UNION
	select 'SC','45' UNION
	select 'SD','46' UNION
	select 'TN','47' UNION
	select 'TX','48' UNION
	select 'UT','49' UNION
	select 'VT','50' UNION
	select 'VA','51' UNION
	select 'WA','53' UNION
	select 'WV','54' UNION
	select 'WI','55' UNION
	select 'WY','56' UNION
	select 'AS','60' UNION
	select 'GU','66' UNION
	select 'MP','69' UNION
	select 'PR','72' UNION
	select 'VI','78' 


	--Update County Code
	UPDATE cc
	set CNTY_CD = sf.StateFIPS+mds.CountyCode
	from MEMBER_DIM cc
		join MDS.mdm.vwStateCounty mds
			on upper(cc.STATE_CD) = upper(mds.StateCode) Collate SQL_Latin1_General_CP1_CI_AS 
			and lower(cc.CNTY_NAME) = lower(mds.CountyName) Collate SQL_Latin1_General_CP1_CI_AS 
		join #StateFIPS sf
			on cc.STATE_CD = sf.StateCode
	where
		isnull(cc.CNTY_CD,'') = ''


GO


