USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spRemoveDeletedHIOSRecords]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE [dbo].[spRemoveDeletedHIOSRecords]
GO

/****** Object:  StoredProcedure [dbo].[spRemoveDeletedHIOSRecords]    Script Date: 1/14/2016 12:50:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-07-20
-- Description:	Removes records from HIOS_DIM deleted not longer in source system and reassign Facts to HIOS_KEY = 0
--				Another sproc, spUpdateHIOSFactAssignments, will update the assignments
-- Change Log
-- Date			User			Description of Change
-- 2016-08-26	James Hanson	Created Sproc
-- 2016-09-11	James Hanson	Added EXCHANGE_EMS_FACT... originally missed but does conain a HIOS_KEY
--
-- =============================================
/*testing
	exec HPXR.dbo.[spRemoveDeletedHIOSRecords]
	
*/
CREATE PROCEDURE [dbo].[spRemoveDeletedHIOSRecords]
as
BEGIN
--find records in HPXR but not in CaseTrakker and delete them from the system


/********************************************************************************************************************/
--Find HIOS DIM records to remove
select DISTINCT HIOS_KEY
INTO #HIOS_DELETES
from HPXR.dbo.HIOS_DIM
	left join 
	(
		select distinct aaExchangePlanXwalk.ExchangePlanID, aaExchangePlanXwalk.PDPD_ID, aaExchangePlanXwalk.EffectiveDt, aaExchangePlanXwalk.TermDt
		from FACETS.dbo.aaExchangePlanXwalk aaExchangePlanXwalk
		join FACETS.dbo.CMC_PDDS_PROD_DESC AS PDDS
			 on aaExchangePlanXwalk.PDPD_ID = PDDS.PDPD_ID
		Join FACETS.dbo.CMC_MCTR_CD_TRANS AS MCTR 
			ON PDDS.PDDS_MCTR_VAL2 = MCTR.MCTR_VALUE
			and RTRIM(LTRIM(aaExchangePlanXwalk.ExchangePlanID)) = RTRIM(LTRIM(MCTR.MCTR_DESC))
		Where 
			MCTR.MCTR_ENTITY='PDDS' 
			and MCTR.MCTR_TYPE='VAL' 
			and PDDS.PDDS_MCTR_VAL2 <> ''
			and len(MCTR_DESC) = 17
	) aaExchangePlanXwalk
		on HIOS_DIM.HIOS_PLAN_ID = aaExchangePlanXwalk.ExchangePlanID
		and HIOS_DIM.PROD_ID = aaExchangePlanXwalk.PDPD_ID
		and HIOS_DIM.EFF_DATE = aaExchangePlanXwalk.EffectiveDt
		and HIOS_DIM.TERM_DATE = aaExchangePlanXwalk.TermDt
where
	aaExchangePlanXwalk.ExchangePlanID is null
	and HIOS_DIM.HIOS_KEY <> 0

--UPDATE ELIGIBILITY_FACT
UPDATE ELIGIBILITY_FACT
set HIOS_KEY = 0
FROM #HIOS_DELETES del
where ELIGIBILITY_FACT.HIOS_KEY = del.HIOS_KEY


--UPDATE MEMBER_MONTH_FACT
UPDATE MEMBER_MONTH_FACT
set HIOS_KEY = 0
FROM #HIOS_DELETES del
where MEMBER_MONTH_FACT.HIOS_KEY = del.HIOS_KEY

--UPDATE EXCHANGE_EMS_FACT
UPDATE EXCHANGE_EMS_FACT
set HIOS_KEY = 0
FROM #HIOS_DELETES del
where EXCHANGE_EMS_FACT.HIOS_KEY = del.HIOS_KEY

--Remove bad records from HIOS_DIM
delete from HIOS_DIM
where HIOS_KEY in 
(
	select HIOS_KEY
	from #HIOS_DELETES
)

drop table #HIOS_DELETES


/********************************************************************************************************************/

END

GO


