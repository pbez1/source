
/*

Created By: Jody Pilsworth, PacificSource
Created Date: 9/21/2011
Description: Script to update RXCLAIMLINE_FACT.PHARMACY_STORE_KEY and PRESCRIBER_PROV_KEY

Updates:
---------------------------------------------------------------------------------
9/21/2011	Jody Pilsworth	Created
9/21/2011	Jody Pilsworth	Added post ETL change update to Caremark records for 
							PHARMACY_STORE_KEY and PRESCRIBER_PROV_KEY
---------------------------------------------------------------------------------

*/

USE HPXR
GO

-- Updating Caremark records for PHARMACY_STORE_KEY and PRESCRIBER_PROV_KEY
UPDATE dbo.RXCLAIMLINE_FACT
SET PHARMACY_STORE_KEY = PSD.PHARMACY_STORE_KEY
FROM dbo.RXCLAIMLINE_FACT AS RF
	Inner Join dbo.PHARMACY_STORE_DIM AS PSD ON RF.NCPDP_ID = PSD.NCPDP_ID
GO
UPDATE dbo.RXCLAIMLINE_FACT
SET PRESCRIBER_PROV_KEY = PD.PROV_KEY
FROM dbo.RXCLAIMLINE_FACT AS RF
	Inner Join dbo.PROVIDER_DIM AS PD ON RF.PROV_NPI_ID = PD.NATL_PROV_ID
GO
