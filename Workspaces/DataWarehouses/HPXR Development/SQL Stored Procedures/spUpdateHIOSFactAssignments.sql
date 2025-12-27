USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spUpdateHIOSFactAssignments]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE [dbo].[spUpdateHIOSFactAssignments]
GO

/****** Object:  StoredProcedure [dbo].[spUpdateHIOSFactAssignments]    Script Date: 1/14/2016 12:50:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-07-20
-- Description:	Updates assignments to HIOS_DIM that aren't assigned approprtialey. For the most past this it to update records that have been
--				set to 0 because the record was deemed invalid and removed from HPXR.
--				Another sproc, spRemoveDeletedHIOSRecords, will delete the invalid HIOS_DIM records
-- Change Log
-- Date			User			Description of Change
-- 2016-08-26	James Hanson	Created Sproc
-- 2016-09-11	James Hanson	Adding in EMS_EXCHANGE_FACT
--
-- =============================================
/*testing
	exec HPXR.dbo.[spUpdateHIOSFactAssignments]
	
*/
CREATE PROCEDURE [dbo].[spUpdateHIOSFactAssignments]
as
BEGIN
--find records in HPXR but not in CaseTrakker and delete them from the system


/********************************************************************************************************************/

--update records in MMF not assigned appropriately
UPDATE MEMBER_MONTH_FACT
	SET HIOS_KEY = hios.HIOS_KEY
from MEMBER_MONTH_FACT mmf
	join PRODUCT_DIM prd
		on mmf.PROD_KEY = prd.PROD_KEY
	join HIOS_DIM hios
		on prd.PROD_ID = hios.PROD_ID
		and mmf.YEAR_MONTH_DT_KEY between convert(varchar(8),hios.EFF_DATE,112) and convert(varchar(8),hios.TERM_DATE,112)
where
	hios.HIOS_KEY <> mmf.HIOS_KEY


--find records in EF not assigned appropriately
UPDATE ELIGIBILITY_FACT
	SET HIOS_KEY = hios.HIOS_KEY
from ELIGIBILITY_FACT ef
	join PRODUCT_DIM prd
		on ef.PROD_KEY = prd.PROD_KEY
	join HIOS_DIM hios
		on prd.PROD_ID = hios.PROD_ID
		and ef.ELIG_DT_KEY <= convert(varchar(8),hios.TERM_DATE,112)
		and ef.REC_CNCL_DT_KEY >= convert(varchar(8),hios.EFF_DATE,112)
where
	hios.HIOS_KEY <> ef.HIOS_KEY

--update records in EMS_EXCHANGE_FACT
UPDATE EXCHANGE_EMS_FACT
	SET HIOS_KEY = hios.HIOS_KEY
from EXCHANGE_EMS_FACT ef
	join PRODUCT_DIM prd
		on ef.PROD_KEY = prd.PROD_KEY
	join HIOS_DIM hios
		on prd.PROD_ID = hios.PROD_ID
		and ef.EFF_DT_KEY between convert(varchar(8),hios.EFF_DATE,112) and convert(varchar(8),hios.TERM_DATE,112)
where
	hios.HIOS_KEY <> ef.HIOS_KEY


/********************************************************************************************************************/

END

GO


