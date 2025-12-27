
/*

Script:  CCS6556_NetworkTables.sql
Created Date: 3/3/2017
Created By:  Jody Pilsworth

Modifications:
Date		Developer	Change
---------------------------------------------------------------------------
03/03/2017	JEP			Created

*/


/*  Section 1 Start:  Run this section first!

USE HPXR
GO

IF OBJECT_ID('dbo.NETWORK_AGREEMENT_DIM') IS NOT NULL Drop Table dbo.NETWORK_AGREEMENT_DIM;
GO


/****** Object:  Table dbo.NETWORK_DIM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE dbo.NETWORK_AGREEMENT_DIM
(
	NTWK_AGRMNT_KEY BIGINT NOT NULL
	-- Provider Data
	,PROV_SRCKEY varchar(20) NOT NULL			-- CLCL.PRPR_ID
	,NATL_PROV_ID varchar(20) NULL				-- CLCL.PRPR_ID join to PRPR for NATL_PROV_ID (PRPR.PRPR_NPI)
	,TAX_ID varchar(20) NULL					-- CLCL.PRPR_ID join to PRPR for TAX_ID (PRPR.MCTN_ID)
	-- Network Data
	,NETWORK_ID varchar(20) NULL				-- CLCL.NWNW_ID
	,NETWORK_NAME varchar(100) NULL				-- NWNW.NWNW_NAME
	-- Agreement Data
	,PRICING_ID varchar(20) NULL				-- CLCL.AGAG_ID
	,PRICING_DESC varchar(100) NULL				-- AGAG.AGAG_DESC
	-- Group Data (used for linking claims and asssigning Domestic indicator)
	,GRP_ID varchar(20) NULL					-- CLCL.GRGR_ID
	-- Legacy Network Fields
	,LEGACY_PLUS_DOMESTIC_IND char(1) NULL		-- WHEN CLCL.AGAG_ID IN ('LPPROFPRA001','LPLABPLUA001','LPLEGHOSA001','LPLVNAPLA001','LEGACYSMA001') THEN 'Y'
	,LEGACY_PLUS_FOREIGN_IND char(1) NULL		-- WHEN CLCL.NWNW_ID IN ('LGPFAC','LGPU1','LGPLU2') THEN 'Y'
	,LEGACY_HEALTH_PARTNER_IND char(1) NULL		-- Join with FACETS.dbo.aaLegacyHealthPartners via NPI and Tax ID
	,LEGACY_NTWK_RPTCAT1 varchar(50) NULL		-- Derived
	,LEGACY_NTWK_RPTSUBCAT1 varchar(50) NULL	-- Derived
	,LEGACY_NTWK_RPTCAT2 varchar(50) NULL		-- Derived
	,INS_AUDIT_KEY BIGINT NOT NULL
	,UPD_AUDIT_KEY BIGINT NOT NULL
	,CONSTRAINT [PK_NETWORK_DIM] PRIMARY KEY CLUSTERED (NTWK_AGRMNT_KEY ASC)
) ON [PRIMARY]
GO

-- Create Alternate Key
CREATE UNIQUE INDEX AK_NETWORK_AGREEMENT_DIM ON dbo.NETWORK_AGREEMENT_DIM
(
	PROV_SRCKEY 
	,NETWORK_ID
	,PRICING_ID 
	,GRP_ID 
)
go

--Populating Initial Base Record
INSERT INTO dbo.NETWORK_AGREEMENT_DIM
(
	NTWK_AGRMNT_KEY
	-- Provider Data
	,PROV_SRCKEY 
	,NATL_PROV_ID 
	,TAX_ID 
	-- Network Data
	,NETWORK_ID
	,NETWORK_NAME 
	-- Agreement Data
	,PRICING_ID 
	,PRICING_DESC 
	-- Group Data (used for linking claims and asssigning Domestic indicator)
	,GRP_ID 
	-- Legacy Network Fields
	,LEGACY_PLUS_DOMESTIC_IND
	,LEGACY_PLUS_FOREIGN_IND 
	,LEGACY_HEALTH_PARTNER_IND
	,LEGACY_NTWK_RPTCAT1 
	,LEGACY_NTWK_RPTSUBCAT1 
	,LEGACY_NTWK_RPTCAT2 
	,INS_AUDIT_KEY 
	,UPD_AUDIT_KEY 
) 
VALUES
(
	0	--NTWK_AGRMNT_KEY BIGINT NOT NULL
		---- Provider Data
	,''	--,PROV_SRCKEY varchar(20) NOT NULL			-- CLCL.PRPR_ID
	,''	--,NATL_PROV_ID varchar(20) NULL				-- CLCL.PRPR_ID join to PRPR for NATL_PROV_ID (PRPR.PRPR_NPI)
	,''	--,TAX_ID varchar(20) NULL					-- CLCL.PRPR_ID join to PRPR for TAX_ID (PRPR.MCTN_ID)
		---- Network Data
	,''	--,NETWORK_ID varchar(20) NULL				-- CLCL.NWNW_ID
	,''	--,NETWORK_NAME varchar(100) NULL				-- NWNW.NWNW_NAME
		---- Agreement Data
	,''	--,PRICING_ID varchar(20) NULL				-- CLCL.AGAG_ID
	,''	--,PRICING_DESC varchar(100) NULL				-- AGAG.AGAG_DESC
	    ---- Group Data (used for linking claims and asssigning Domestic indicator)
	,'' --GRP_ID
		---- Legacy Network Fields
	,''	--,LEGACY_PLUS_DOMESTIC_IND char(1) NULL		-- WHEN CLCL.AGAG_ID IN ('LPPROFPRA001','LPLABPLUA001','LPLEGHOSA001','LPLVNAPLA001','LEGACYSMA001') THEN 'Y'
	,''	--,LEGACY_PLUS_FOREIGN_IND char(1) NULL		-- WHEN CLCL.NWNW_ID IN ('LGPFAC','LGPU1','LGPLU2') THEN 'Y'
	,''	--,LEGACY_HEALTH_PARTNER_IND char(1) NULL		-- Join with FACETS.dbo.aaLegacyHealthPartners via NPI and Tax ID
	,''	--,LEGACY_NTWK_RPTCAT1 varchar(50) NULL		-- Derived
	,''	--,LEGACY_NTWK_RPTSUBCAT1 varchar(50) NULL	-- Derived
	,''	--,LEGACY_NTWK_RPTCAT2 varchar(50) NULL		-- Derived
	,0	--,INS_AUDIT_KEY BIGINT NOT NULL
	,0	--,UPD_AUDIT_KEY BIGINT NOT NULL
)
GO


-- Add new field to HPXR.dbo.CLAIM_FACT
ALTER TABLE dbo.CLAIM_FACT
ADD NTWK_AGRMNT_KEY BIGINT NULL
GO
UPDATE dbo.CLAIM_FACT
SET NTWK_AGRMNT_KEY = 0
GO
ALTER TABLE dbo.CLAIM_FACT
ALTER COLUMN NTWK_AGRMNT_KEY BIGINT NOT NULL
GO

-- Creating stage table for Legacy Domestic Provider TINs
--DROP TABLE HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN;
--CREATE TABLE HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN
--(
--	LEGACY_TAX_ID varchar(9) NULL					-- Can join to PRPR for TAX_ID (PRPR.MCTN_ID) and to HPXR PROVIDER_DIM ()
--	,LEGACY_ENTITY_NAME varchar(100) NULL
--);
--GO

--INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('931272735','Legacy Clinics LLC'); 
--INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('930386823','Legacy Emanuel Hospital and Health Center'); 
--INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('930386793','Legacy Good Samaritan Hospital and Medical Center'); 
--INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('263597257','Legacy Laboratory Services LLC'); 
--INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('930618975','Legacy Meridian Park Hospital'); 
--INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('930591528','Legacy Mount Hood Medical Center'); 
--INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('331065485','Legacy Salmon Creek Hospital'); 
--INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('930281321','Legacy Silverton Medical Center'); 
--INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('930848530','Legacy Visiting Nurse Association'); 
----INSERT INTO HPXR_STAGE.stage.LEGACY_DOMESTIC_PROVIDER_TIN (LEGACY_TAX_ID,LEGACY_ENTITY_NAME) VALUES ('',''); 

-- Select Top 500 * From FACETS.dbo.aaLegacyHealthPartners


-- Section 1 End: 
*/


/* Section 2 Start:  

--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

-- Need to load New dbo.NETWORK_AGREEMENT_DIM table BEFORE running the below update!! 

--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!


-- Creating Claims Update Table
-- Drop Table #ClaimUpdate;
Select Distinct CLCL_ID AS CLAIM_ID, NA.NTWK_AGRMNT_KEY 
Into #ClaimUpdate
FROM
	FACETS.dbo.CMC_CLCL_CLAIM AS CLCL
	Inner Join FACETS.dbo.CMC_GRGR_GROUP AS GRGR
		ON CLCL.GRGR_CK = GRGR.GRGR_CK
	Inner Join HPXR.dbo.NETWORK_AGREEMENT_DIM AS NA
	  ON CLCL.PRPR_ID = NA.PROV_SRCKEY 
		AND CLCL.NWNW_ID = NA.NETWORK_ID
		AND CLCL.AGAG_ID = NA.PRICING_ID
		AND GRGR.GRGR_ID = NA.GRP_ID; 
GO		

-- Testing Update
Select CF.CLAIM_ID,CF.NTWK_AGRMNT_KEY,CU.NTWK_AGRMNT_KEY,NAD.*
FROM dbo.CLAIM_FACT AS CF
	Inner Join #ClaimUpdate AS CU ON CF.CLAIM_ID = CU.CLAIM_ID
	Inner Join HPXR.dbo.NETWORK_AGREEMENT_DIM AS NAD ON CU.NTWK_AGRMNT_KEY = NAD.NTWK_AGRMNT_KEY
WHERE CF.NTWK_AGRMNT_KEY <> CU.NTWK_AGRMNT_KEY And CF.CLAIM_ID IN ('176001230100','170740009800','177013268700','177048619300','177046306200') ;

-- Updating CLAIM_FACT
UPDATE CF
SET NTWK_AGRMNT_KEY = CU.NTWK_AGRMNT_KEY
FROM dbo.CLAIM_FACT AS CF
	Inner Join #ClaimUpdate AS CU ON CF.CLAIM_ID = CU.CLAIM_ID
WHERE CF.NTWK_AGRMNT_KEY <> CU.NTWK_AGRMNT_KEY;
GO	


-- Added 6/9/2017 JEP
CREATE INDEX XIF59CLAIM_FACT ON dbo.CLAIM_FACT
(
	NTWK_AGRMNT_KEY ASC
)
go

-- Added 6/13/2017 JEP
--DROP INDEX [dbo].[RXCLAIMLINE_FACT].IXF10_RXCLAIMLINE_FACT;
CREATE NONCLUSTERED INDEX IXF10_RXCLAIMLINE_FACT
ON [dbo].[RXCLAIMLINE_FACT] ([CLAIM_ID])
INCLUDE ([DRUG_KEY],[PRESCRIPTIONID],[RXCLAIMLINE_KEY],[CARDHOLDER_ID],[REFERENCE_ID])
GO

-- Section 2 End:

*/


SET ANSI_PADDING OFF
GO


/*

Testing:

Delete From dbo.NETWORK_AGREEMENT_DIM Where NTWK_AGRMNT_KEY <> 0

Select Count(*) From dbo.NETWORK_AGREEMENT_DIM

Select Top 10 * From dbo.NETWORK_AGREEMENT_DIM

Select 
	[PROV_SRCKEY]
	,[NETWORK_ID]
	,[PRICING_ID]
	,[GRP_ID]
	,Count(*) AS RecordCount
From dbo.NETWORK_AGREEMENT_DIM
Group By 
	[PROV_SRCKEY]
	,[NETWORK_ID]
	,[PRICING_ID]
	,[GRP_ID]
Having Count(*) > 1

Select
	LEGACY_PLUS_DOMESTIC_IND
	,LEGACY_PLUS_FOREIGN_IND 
	,LEGACY_HEALTH_PARTNER_IND
	,LEGACY_NTWK_RPTCAT1 
	,LEGACY_NTWK_RPTSUBCAT1 
	,LEGACY_NTWK_RPTCAT2 
	,Count(*) as RecordCount
From dbo.NETWORK_AGREEMENT_DIM
Group By
	LEGACY_PLUS_DOMESTIC_IND
	,LEGACY_PLUS_FOREIGN_IND 
	,LEGACY_HEALTH_PARTNER_IND
	,LEGACY_NTWK_RPTCAT1 
	,LEGACY_NTWK_RPTSUBCAT1 
	,LEGACY_NTWK_RPTCAT2 
Order by
	LEGACY_PLUS_DOMESTIC_IND
	,LEGACY_PLUS_FOREIGN_IND 
	,LEGACY_HEALTH_PARTNER_IND
	,LEGACY_NTWK_RPTCAT1 
	,LEGACY_NTWK_RPTSUBCAT1 
	,LEGACY_NTWK_RPTCAT2 


INSERT INTO HPXR.dbo.AUDIT_DIM
           ([AUDIT_KEY]
           ,[JOB_NAME]
           ,[RUN_DT]
           ,[INSERTED]
           ,[UPDATED]
           ,[DELETED]
           ,[ERRORS]
           ,[RUN_TIME]
           ,[LAST_RUN_IND]
           ,[STATUS])
     VALUES
           (
		   999 --<AUDIT_KEY, int,>
           ,'s_m_NETWORK_AGREEMENT_DIM'  --<JOB_NAME, varchar(100),>
           ,getDate() --<RUN_DT, datetime,>
           ,0  --<INSERTED, int,>
           ,0  --<UPDATED, int,>
           ,0  --<DELETED, int,>
           ,0  --<ERRORS, int,>
           ,0  --<RUN_TIME, varchar(100),>
           ,'1'  --<LAST_RUN_IND, char(1),>
           ,'PROCESSED'  --<STATUS, varchar(100),>
		   )
GO

-- Getting latest claim in dwdv to test with
Select Top 1 *
From FACETS.dbo.CMCV_CDML_BASE
Where [CDML_CUR_STS] = '02' and [CDML_FROM_DT] >= '5/1/2017'
Order By [CDML_FROM_DT] DESC

-- 174174235900

Select Top 1 *
From FACETS.dbo.CMCV_CDDL_BASE
Where [CDDL_CUR_STS] = '02' and [CDDL_FROM_DT] >= '5/1/2017'
Order By [CDDL_FROM_DT] DESC

-- 171460021700

[stage].[CMC_CDDL_CL_LINE]
[CLCL_ID]
[CDDL_SEQ_NO]

[stage].[CMC_CDML_CL_LINE]
[CLCL_ID]
[CDML_SEQ_NO]

[stage].[CMC_CLCL_CLAIM]
[CLCL_ID]

-- Checking Claim_Fact assignment
Select CLAIM_ID, NTWK_AGRMNT_KEY
From HPXR.dbo.CLAIM_FACT AS CF
Where CLAIM_ID IN ('174174235900','171460021700')

CLAIM_ID	NTWK_AGRMNT_KEY
171460021700	0
171460021700	0
174174235900	6202124

-- Resetting to test update
Update CF
Set NTWK_AGRMNT_KEY = 0
From HPXR.dbo.CLAIM_FACT AS CF
Where CLAIM_ID IN ('174174235900','171460021700')


*/



