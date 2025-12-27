/*

Script:  
Created Date: 11/19/2018
Created By:  Jody Pilsworth

Modifications:
Date		Developer	Change
---------------------------------------------------------------------------
11/19/2018	JEP			Created
01/11/2019  JEP			Ready for Dev and ETL creation

*/


USE HPXR
GO

-- Creating New Dimensional Model Tables for Claims Pricing:

BEGIN TRAN

	DROP TABLE IF EXISTS dbo.CLAIM_PRICING_DIM;

	CREATE TABLE dbo.CLAIM_PRICING_DIM
	(
		 CLAIM_PRICING_KEY bigint not null			--Surrogate key 
		,PRICING_SECTION varchar(10) not null --Dim?,		--CDNP.CDNP_SECTION	NetworX Pricing Section (values: 0-9)
		--1/12 JEP  ,SECTION_DESC varchar(100) --Dim?,       --CDNP.CDNP_SECTION	NetworX Pricing Section (values: 0-9)
		,PRICING_RULE varchar(10) not null --Dim?,			--CDNP.CDNP_RULE	NetworX Pricing Rule, originally varchar(25) but longest record was 5 chars
		,ACTION_TYPE varchar(10) not null --Dim?,			--CDNP.CDNP_ACTION	NetworX Action Applied (values:  "+" and "=")
		,QUALIFIER_TYPE varchar(50) not null  --Dim?,		--CDNP.CDNP_QUALIFIER_TP	NetworX Qualifier Type (values: "Allowed or ""/null)
		,COMPARISON_TYPE varchar(10) not null--Dim?,			--CDNP.CDNP_COMPARISON	NetworX Comparison  (values: GT/LT/GE/Null or "")
		--1/12 JEP  ,COMPARISON_DESC varchar(100)--Dim?,       --CDNP.CDNP_COMPARISON	NetworX Comparison  (values: GT/LT/GE/Null or "")
		,THRESHOLD_TYPE varchar(50) not null --Dim,			--CDNP.CDNP_THRESHOLD_TP	NetworX Threshold Type
		,THRESHOLD_PCT Decimal(10,4) --Dim,			--CDNP.CDNP_THRESHOLD_PCT	NetworX Threshold Percentage
		,VOLUME_TYPE varchar(50) not null --Dim,				--CDNP.CDNP_VOLUME_TP	NetworX Volume Type
		,RATE_TYPE varchar(50) not null --Dim,				--CDNP.CDNP_RATE_TP	NetworX Rate Type  (most rec counts are in top 50)
		,PRICING_SOURCE varchar(50) not null --Dim,			--CDNP.CDNP_BASED_ON	NetworX Pricing Source
		,PERIOD_USED varchar(4) not null --Dim,				--CDNP.CDNP_PERIOD_USED	Year Data Used
		,USAGE_TYPE varchar(10) not null --Dim,				--CDNP.CDNP_USAGE	NetworX Usage
		,INS_AUDIT_KEY INT NOT NULL
		,UPD_AUDIT_KEY INT NOT NULL
	);

	ALTER TABLE dbo.CLAIM_PRICING_DIM
	ADD CONSTRAINT PK_CLAIM_PRICING_DIM PRIMARY KEY CLUSTERED (CLAIM_PRICING_KEY);

	DROP TABLE IF EXISTS dbo.CLAIM_PRICING_AGREEMENT_DIM;

	CREATE TABLE dbo.CLAIM_PRICING_AGREEMENT_DIM
	(
		CLAIM_PRICING_AGREEMENT_KEY BIGINT NOT NULL		--Surrogate key 
		--NRST: Core table, This table holds the agreement (or rate sheet) terms.
		,TERM_SRCKEY varchar(10) not null					--NRST_RS_TERM_ID (PK)
	--	,AGREEMENT_SRCKEY varchar(10)						--NRST.NSRS_RATE_SHT_ID
		,TERM_SECTION_TYPE_CD varchar(10) not null			--NRST_SECTION_TYPE	Section Type Code (values: 1-6)
		,TERM_SECTION_TYPE_DESC varchar(100) not null		--
		,TERM_SECTION_NUM varchar(10) not null				--NRST_DISP_SECT_NO	Contract Terms section number
		,TERM_SECTION_SEQ_NUM varchar(10) not null			--NRST_SEQ_NO	Sequential number of term within a section (values 1-11)
		,TERM_START_DT date									--NRST_EFF_DT	Contract Term effective date
		,TERM_END_DT date									--NRST_TERM_DT	Contract Term termination date
		,TERM_TYPE_CD varchar(10) not null					--NRST_TERM_TYPE  Heading and Complete checkbox   (values 0-2)
		,TERM_TYPE_DESC varchar(50) not null				--NRST_TERM_TYPE  Heading and Complete checkbox
		,TERM_DESC varchar(100) not null					--NRST_COMMENTS  Contract Term description
		,TERM_SVC_CD varchar(10) not null					--NRST_SVC_TYPE  In-patient/Out-patient indicator (values 0-2)
		,TERM_SVC_DESC varchar(100)	 not null				--NRST_SVC_TYPE  In-patient/Out-patient indicator (values 0-2)
		,TERM_RATE_SELECT_CD varchar(10) not null			--NRST_RATE_SELECT	Lesser of , greater of or last pricing indicator  (values 0-2)
		,TERM_RATE_SELECT_DESC varchar(100) not null		--NRST_RATE_SELECT	Lesser of , greater of or last pricing indicator  (values 0-2)
		,TERM_PRICE_CD varchar(10) not null					--NRST_PRICING_MODE	Calculation pricing selection  (values 0-2)
		,TERM_PRICE_DESC varchar(100) not null				--NRST_PRICING_MODE	Calculation pricing selection  (values 0-2)
		,TERM_QUALIFIER_TYPE_CD varchar(50) not null		--NRST_CODE_TP_BEAN	Qualifier Type code
		--1/12 JEP   ,TERM_QUALIFIER_TYPE_DESC varchar(100)	--NRST_CODE_TP_BEAN	Qualifier Type code
		,TERM_QUALIFIER_TYPE_LOW varchar(50) not null		--NRST_CODE_TP_LOW	Qualifier Type from code
		,TERM_QUALIFIER_TYPE_HIGH varchar(50) not null		--NRST_CODE_TP_HIGH	Qualifier Type to code
		,TERM_CALC_BEAN_NAME varchar(50) not null			--NRST_CALC_BEAN	Calculation Bean name
		,TERM_CALC_DESC varchar(800) not null				--NRST_CALC_DESC	Calculation description including input data
															--NRST_CALC_DESC_2	Qualifier description continued
															--NRST_CALC_DESC_3	Calcualtion description 3
		,TERM_CALC_VALUE1 decimal(10,4)						--NRST_NUMBER_1	Calculation Dollar or Percent, varies by calculation
		,TERM_CALC_COUNT1 integer							--NRST_COUNT_1	Calculation Integer, varies by calculation
		,TERM_CALC_VALUE2 decimal(10,4)						--NRST_NUMBER_2	Calculation Dollar or Percetn, varies by calculation
		,TERM_CALC_COUNT2 integer							--NRST_COUNT_2	Calculation Integer, varies by calculation
		,TERM_CALC_VALUE3 decimal(10,4)						--NRST_NUMBER_3	Calculation Dollar or Percent, varies by calculation
		,TERM_CALC_COUNT3 integer							--NRST_COUNT_3	Calculation Integer, varies by calculation
		,TERM_CALC_VALUE4 decimal(10,4)						--NRST_NUMBER_4	Calculation Dollar or Percent, varies by calculation
		,TERM_CALC_VALUE5 decimal(10,4)						--NRST_NUMBER_5	Calculation Dollar or Percent, varies by calculation
		,TERM_CALC_VALUE6 decimal(10,4)						--NRST_NUMBER_6	Calculation Dollar or Percent, varies by calculation
		,TERM_CALC_VALUE7 decimal(10,4)						--NRST_NUMBER_7	Calculation Dollar or Percent, varies by calculation
		,TERM_CALC_VALUE8 decimal(10,4)						--NRST_NUMBER_8	Calculation Dollar or Percent, varies by calculation
		,TERM_CALC_VALUE9 decimal(10,4)						--NRST_NUMBER_9	Calculation Dollar or Percent, varies by calculation
		,TERM_CALC_VALUE10 decimal(10,4)					--NRST_NUMBER_10	Calculation Dollar or Percent, varies by calculation
		,TERM_QUALIFIER_DESC varchar(100) not null			--NRST_QUAL_DESC	Qualifier description
		--NSRS: This table holds rate sheet specifications.
		,SPEC_AGREEMENT_SRCKEY varchar(20) not null			--NRST.NSRS_RATE_SHT_ID  Agreement ID internal key
		,SPEC_AGREEMENT_CD varchar(30) not null				--NSRS_RATE_SHT_CD	Contract Terms tables Agreement ID
		,SPEC_AGREEMENT_DESC varchar(100) not null			--NSRS_RATE_SHT_DESC	Contract Terms description
		,SPEC_AGREEMENT_QUALIFIER_IND char(1) not null		--NSRS_SUB_RS_IND	Complex qualifier indicator
		,SPEC_AGREEMENT_START_DT date						--NSRS_EFF_DT	Contract Terms effective date
		,SPEC_AGREEMENT_END_DT date							--NSRS_TERM_DT	Contract Terms termination date
		,SPEC_AGREEMENT_VERSION varchar(20) not null		--NSRS_VERSION	 Version NumberNSCT/NCGP
		--NSHC: This table defined the schedule based on schedule type.
		,SCHEDULE_SRCKEY varchar(10) not null				--NSHC_SCHEDULE_ID
		,SCHEDULE_CD varchar(15) not null					--NSHC_SCHEDULE_CODE
		,SCHEDULE_DESC varchar(100) not null				--NSHC_DESC
		,SCHEDULE_BASE_TABLE varchar(100) not null			--NSHC_BASE_TABLE  Base Table Name
		,SCHEDULE_MDR_UTIL_PCT integer						--NSHC_SOURCE_PCT   MDR Source Percentile to Utilize
		,SCHEDULE_PCT decimal(7,6)							--NSHC_PCT_SCHEDULE  Percent of Schedule
		,SCHEDULE_PRICING_TYPE varchar(50) not null			--NSHC_PRICING_TYPE
		,SCHEDULE_VERSION varchar(20) not null				--NSHC_VERSION
		--NSCT:  This table describes Schedule Types.  The record defined in this table control the values that appear in the drop-down selection box for the Schedule Type field.
		,SCHEDULE_TYPE_CD varchar(20) not null				--NSCT_SCHEDULE_TYPE
		,SCHEDULE_TYPE_DESC varchar(100) not null			--NSCT_DESC
		--NCGP:  This table holds the Qualifier Group records.  A Qualifier Group is a collection of qualifiers, 
		-- or conditions that a claim must meet in order for the claim to qualify for the contract term to which the qualifier or qualifier group is linked.
		,QUALIFIER_GROUP_SRCKEY	varchar(10) not null		--NRST.NCGP_CODE_GROUP_ID (PK)
		,QUALIFIER_GROUP_NAME varchar(100) not null			--NCGP_CODE_GRP_NAME
		,HASH_MATCH binary(128) not null					-- Hash match in ETL to support incremental loads better
		,INS_AUDIT_KEY INT NOT NULL
		,UPD_AUDIT_KEY INT NOT NULL
	);

	ALTER TABLE dbo.CLAIM_PRICING_AGREEMENT_DIM
	ADD CONSTRAINT PK_CLAIM_PRICING_AGREEMENT_DIM PRIMARY KEY CLUSTERED (CLAIM_PRICING_AGREEMENT_KEY);

	-- Creating Alt Key
	DROP INDEX IF EXISTS [AK_CLAIM_PRICING_AGREEMENT_DIM] ON [dbo].[CLAIM_PRICING_AGREEMENT_DIM];

	CREATE UNIQUE NONCLUSTERED INDEX [AK_CLAIM_PRICING_AGREEMENT_DIM] ON [dbo].[CLAIM_PRICING_AGREEMENT_DIM] (TERM_SRCKEY ASC);

	DROP TABLE IF EXISTS dbo.CLAIM_PRICING_FACT;

	CREATE TABLE dbo.CLAIM_PRICING_FACT
	(
		 CLAIM_PRICING_FACT_KEY BIGINT NOT NULL			--Surrogate PK (covers FACETS CDNP grain)
		,CLAIM_PRICING_KEY BIGINT NOT NULL				--Surrogate key linking to CLAIM_PRICING_DIM
		,CLAIM_PRICING_AGREEMENT_KEY BIGINT NOT NULL	--Surrogate key linking to CLAIM_PRICING_AGREEMENT_DIM
		,CLAIM_KEY INT NOT NULL							-- link to Claim Dim (Select CLAIM_KEY From HPXR.dbo.CLAIM_DIM Where SOURCE_CD = 'FACETS' And REVERSAL_IND = 'N')
		,MEM_KEY INT NOT NULL							--CDNP.MEME_CK	Member Contrived Key (MEMBER_DIM)
		,GRP_SUBGRP_KEY INT NOT NULL					-- Link to GROUP_SUBGRP_DIM
		,PROD_KEY INT NOT NULL							-- Link to PRODUCT_DIM
		,PLAN_KEY INT NOT NULL							-- Link to PLAN_DIM
		,LOB_KEY INT NOT NULL							-- Link to LINEOFBUS_DIM
		,BUS_SEG_KEY INT NOT NULL						-- Link to BUS_SEG_DIM
		,CLAIM_ID VARCHAR(30) NOT NULL					--CDNP.CLCL_ID	Claim Identifier
		,CLAIM_NUM INT NOT NULL							--CDNP.CDNP_LINE_SEQ_NO	Line Item Sequence Number
		,CLAIM_PRICING_SEQ_NUM INT NOT NULL				--CDNP.CDNP_SEQ_NO	NetworX Line Level Sequence Number
		--Dim?,       --CDNP.CDNP_SECTION	NetworX Pricing Section (values: 0-9)
		--Dim?,       --CDNP.CDNP_RULE	NetworX Pricing Rule
		--,RATESHEET_KEY BIGINT--NetworX_Ratesheet_Dim?,       --CDNP.NRST_RS_TERM_ID	Rate Sheet Term ID
		--Dim?,       --CDNP.CDNP_ACTION	NetworX Action Applied (values:  "+" and "=")
		,QUALIFIER_AMT MONEY							--CDNP.CDNP_QUALIFIER	NetworX Qualifier Amount
		--Dim?,       --CDNP.CDNP_QUALIFIER_TP	NetworX Qualifier Type (values: "Allowed or ""/null)
		--Null,       --CDNP.CDNP_QUALIFIER_PCT	NetworX Qualifier Percentage
		--Dim?,       --CDNP.CDNP_COMPARISON	NetworX Comparison  (values: GT/LT/GE/Null or "")
		,THRESHOLD_AMT MONEY							--CDNP.CDNP_THRESHOLD	NetworX Threshold Amount
		--Dim,       --CDNP.CDNP_THRESHOLD_TP	NetworX Threshold Type
		--Dim,       --CDNP.CDNP_THRESHOLD_PCT	NetworX Threshold Percentage
		,VOLUME_AMT MONEY								--CDNP.CDNP_VOLUME	NetworX Volume Amount
		--Dim,       --CDNP.CDNP_VOLUME_TP	NetworX Volume Type
		,RATE_AMT MONEY									--CDNP.CDNP_RATE	NetworX Rate Amount
		--Dim,       --CDNP.CDNP_RATE_TP	NetworX Rate Type  (most rec counts are in top 50)
		,PRICE_AMT MONEY								--CDNP.CDNP_PRICE	NetworX Price
		--Dim,       --CDNP.CDNP_BASED_ON	NetworX Pricing Source
		--Dim,       --CDNP.CDNP_PERIOD_USED	Year Data Used
		--Dim,       --CDNP.CDNP_USAGE	NetworX Usage
		--No!,       --CDNP.CDNP_IDCD_IND_PROC	NetworX Pricing ICD Version
		--No!,       --CDNP.CDNP_IDCD_IND_EXT	NetworXPricer External Pricing ICD Version
		--No!,       --CDNP.CDNP_PROV_ALLOW	Provider Allow Amount
		--No!,       --CDNP.CDNP_PRICING_BASIS	Pricing Basis
		--No!,       --CDNP.CDNP_VALUE	Value
		--No!,       --CDNP.CDNP_TYPE	Pricing Type
		--No!,       --CDNP.CDNP_SCHEDULE_CD	Schedule
		--No!,       --CDNP.CDNP_CHG_BCK_SCHED	Charge Back Schedule
		--No!,       --CDNP.CDNP_LAB_FEE	Lab Fees
		--No!,       --CDNP.CDNP_LAB_BASIS	Lab Basis
		--No!,       --CDNP.CDNP_LAB_SCHED	Lab Schedule
		--No!,       --CDNP.CDNP_CHG_BACK_AMT_NVL	 Charge Back Amount
		,INS_AUDIT_KEY INT NOT NULL
		,UPD_AUDIT_KEY INT NOT NULL
	);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT PK_CLAIM_PRICING_FACT PRIMARY KEY CLUSTERED (CLAIM_ID DESC, CLAIM_NUM ASC, CLAIM_PRICING_SEQ_NUM ASC)

	-- Creating Alt Key
	DROP INDEX IF EXISTS [AK_CLAIM_PRICING_FACT] ON [dbo].[CLAIM_PRICING_FACT]

	CREATE UNIQUE NONCLUSTERED INDEX [AK_CLAIM_PRICING_FACT] ON [dbo].[CLAIM_PRICING_FACT] (CLAIM_PRICING_FACT_KEY);

	-- foreign keys

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_CLAIM_PRICING_KEY FOREIGN KEY (CLAIM_PRICING_KEY) REFERENCES CLAIM_PRICING_DIM(CLAIM_PRICING_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_CLAIM_PRICING_AGREEMENT_KEY FOREIGN KEY (CLAIM_PRICING_AGREEMENT_KEY) REFERENCES CLAIM_PRICING_AGREEMENT_DIM(CLAIM_PRICING_AGREEMENT_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_CLAIM_KEY FOREIGN KEY (CLAIM_KEY) REFERENCES CLAIM_DIM(CLAIM_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_MEM_KEY FOREIGN KEY (MEM_KEY) REFERENCES MEMBER_DIM(MEM_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_GRP_SUBGRP_KEY FOREIGN KEY (GRP_SUBGRP_KEY) REFERENCES GROUP_SUBGRP_DIM(GRP_SUBGRP_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_PROD_KEY FOREIGN KEY (PROD_KEY) REFERENCES PRODUCT_DIM(PROD_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_PLAN_KEY FOREIGN KEY (PLAN_KEY) REFERENCES PLAN_DIM(PLAN_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_LOB_KEY FOREIGN KEY (LOB_KEY) REFERENCES LINEOFBUS_DIM(LOB_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_BUS_SEG_KEY FOREIGN KEY (BUS_SEG_KEY) REFERENCES BUS_SEG_DIM(BUS_SEG_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_INS_AUDIT_KEY FOREIGN KEY (INS_AUDIT_KEY) REFERENCES AUDIT_DIM(AUDIT_KEY);

	ALTER TABLE dbo.CLAIM_PRICING_FACT
	ADD CONSTRAINT FK_CLAIM_PRICING_FACT_UPD_AUDIT_KEY FOREIGN KEY (UPD_AUDIT_KEY) REFERENCES AUDIT_DIM(AUDIT_KEY);

COMMIT TRAN
GO

CREATE VIEW dbo.vwCLAIM_PRICING_DIM AS 

	SELECT
		 CLAIM_PRICING_KEY
		,PRICING_SECTION
		,PRICING_RULE
		,ACTION_TYPE
		,QUALIFIER_TYPE
		,COMPARISON_TYPE
		,THRESHOLD_TYPE
		,THRESHOLD_PCT
		,VOLUME_TYPE
		,RATE_TYPE
		,PRICING_SOURCE
		,PERIOD_USED
		,USAGE_TYPE
		,INS_AUDIT_KEY
		,UPD_AUDIT_KEY
	FROM dbo.CLAIM_PRICING_DIM

GO

CREATE VIEW dbo.vwCLAIM_PRICING_AGREEMENT_DIM AS

	SELECT
		 CLAIM_PRICING_AGREEMENT_KEY
		,TERM_SRCKEY
		,TERM_SECTION_TYPE_CD
		,TERM_SECTION_TYPE_DESC
		,TERM_SECTION_NUM
		,TERM_SECTION_SEQ_NUM
		,TERM_START_DT
		,TERM_END_DT
		,TERM_TYPE_CD
		,TERM_TYPE_DESC
		,TERM_DESC
		,TERM_SVC_CD
		,TERM_SVC_DESC
		,TERM_RATE_SELECT_CD
		,TERM_RATE_SELECT_DESC
		,TERM_PRICE_CD
		,TERM_PRICE_DESC
		,TERM_QUALIFIER_TYPE_CD
		,TERM_QUALIFIER_TYPE_LOW
		,TERM_QUALIFIER_TYPE_HIGH
		,TERM_CALC_BEAN_NAME
		,TERM_CALC_DESC
		,TERM_CALC_VALUE1
		,TERM_CALC_COUNT1
		,TERM_CALC_VALUE2
		,TERM_CALC_COUNT2
		,TERM_CALC_VALUE3
		,TERM_CALC_COUNT3
		,TERM_CALC_VALUE4
		,TERM_CALC_VALUE5
		,TERM_CALC_VALUE6
		,TERM_CALC_VALUE7
		,TERM_CALC_VALUE8
		,TERM_CALC_VALUE9
		,TERM_CALC_VALUE10
		,TERM_QUALIFIER_DESC
		,SPEC_AGREEMENT_SRCKEY
		,SPEC_AGREEMENT_CD
		,SPEC_AGREEMENT_DESC
		,SPEC_AGREEMENT_QUALIFIER_IND
		,SPEC_AGREEMENT_START_DT
		,SPEC_AGREEMENT_END_DT
		,SPEC_AGREEMENT_VERSION
		,SCHEDULE_SRCKEY
		,SCHEDULE_CD
		,SCHEDULE_DESC
		,SCHEDULE_BASE_TABLE
		,SCHEDULE_MDR_UTIL_PCT
		,SCHEDULE_PCT
		,SCHEDULE_PRICING_TYPE
		,SCHEDULE_VERSION
		,SCHEDULE_TYPE_CD
		,SCHEDULE_TYPE_DESC
		,QUALIFIER_GROUP_SRCKEY
		,QUALIFIER_GROUP_NAME
		,HASH_MATCH
		,INS_AUDIT_KEY
		,UPD_AUDIT_KEY
	FROM dbo.CLAIM_PRICING_AGREEMENT_DIM

GO

CREATE VIEW dbo.vwCLAIM_PRICING_FACT AS

	SELECT
		 CLAIM_PRICING_FACT_KEY
		,CLAIM_PRICING_KEY
		,CLAIM_PRICING_AGREEMENT_KEY
		,CLAIM_KEY
		,MEM_KEY
		,GRP_SUBGRP_KEY
		,PROD_KEY
		,PLAN_KEY
		,LOB_KEY
		,BUS_SEG_KEY
		,CLAIM_ID
		,CLAIM_NUM
		,CLAIM_PRICING_SEQ_NUM
		,QUALIFIER_AMT
		,THRESHOLD_AMT
		,VOLUME_AMT
		,RATE_AMT
		,PRICE_AMT
		,INS_AUDIT_KEY
		,UPD_AUDIT_KEY
	FROM dbo.CLAIM_PRICING_FACT

GO



INSERT INTO dbo.AUDIT_DIM ([AUDIT_KEY],[JOB_NAME],[RUN_DT],[INSERTED],[UPDATED],[DELETED],[ERRORS],[RUN_TIME],[LAST_RUN_IND],[STATUS])
SELECT (SELECT MAX(AUDIT_KEY) + 1 FROM dbo.AUDIT_DIM), 's_m_CLAIM_PRICING_DIM', '17530101', -1, -1, -1, -1, '', '', ''
WHERE NOT EXISTS (SELECT 1 FROM dbo.AUDIT_DIM WHERE JOB_NAME = 's_m_CLAIM_PRICING_DIM');

INSERT INTO dbo.AUDIT_DIM ([AUDIT_KEY],[JOB_NAME],[RUN_DT],[INSERTED],[UPDATED],[DELETED],[ERRORS],[RUN_TIME],[LAST_RUN_IND],[STATUS])
SELECT (SELECT MAX(AUDIT_KEY) + 1 FROM dbo.AUDIT_DIM), 's_m_CLAIM_PRICING_AGREEMENT_DIM', '17530101', -1, -1, -1, -1, '', '', ''
WHERE NOT EXISTS (SELECT 1 FROM dbo.AUDIT_DIM WHERE JOB_NAME = 's_m_CLAIM_PRICING_AGREEMENT_DIM');

INSERT INTO dbo.AUDIT_DIM ([AUDIT_KEY],[JOB_NAME],[RUN_DT],[INSERTED],[UPDATED],[DELETED],[ERRORS],[RUN_TIME],[LAST_RUN_IND],[STATUS])
SELECT (SELECT MAX(AUDIT_KEY) + 1 FROM dbo.AUDIT_DIM), 's_m_CLAIM_PRICING_FACT', '17530101', -1, -1, -1, -1, '', '', ''
WHERE NOT EXISTS (SELECT 1 FROM dbo.AUDIT_DIM WHERE JOB_NAME = 's_m_CLAIM_PRICING_FACT');

--===========================================================

/* Testing:

Select Top 5 * from dbo.CLAIM_PRICING_DIM
Select Top 5 * from dbo.CLAIM_PRICING_AGREEMENT_DIM
Select Top 5000 * from dbo.CLAIM_PRICING_FACT

Truncate Table dbo.CLAIM_PRICING_FACT

Select * 
From FACETS.dbo.CMC_CDNP_NWX_PRCNG AS CDNP
Where 
	CLCL_ID = '182850004300'	--'072750025600'
	AND CDNP_LINE_SEQ_NO = 1
	--AND CDNP_SEQ_NO = 1

Select * 
From HPXR.dbo.CLAIM_FACT AS CF
Where CLAIM_ID = '182850004300'	--'072750025600'



-- Source Qualifier SQL Override
-- Data from FACETS: CDNP, NRST, NSRS



Select Top 1000
	NRST.*
--	NSRS.*
--	NSHC.*
--	,NSCT.*
From 
	(FACETS.dbo.CMC_CLCL_CLAIM AS CLCL
	Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CDML ON CDML.CLCL_ID = CLCL.CLCL_ID) --And CLCL.CLCL_ID = '187023304800')
	Inner Join FACETS.dbo.CMC_CDNP_NWX_PRCNG AS CDNP ON CDML.CLCL_ID = CDNP.CLCL_ID AND CDML.CDML_SEQ_NO = CDNP.CDNP_LINE_SEQ_NO
	Left Join FACETS.dbo.NWX_NRST_RS_TERMS AS NRST ON NRST.NRST_RS_TERM_ID = CDNP.NRST_RS_TERM_ID
	Left Join FACETS.dbo.NWX_NSRS_RATE_SHT AS NSRS ON NSRS.NSRS_RATE_SHT_ID = NRST.NSRS_RATE_SHT_ID
	--Left Join FACETS.dbo.NWX_NSHC_SCHEDULES AS NSHC ON NSHC.NSHC_SCHEDULE_ID = NRST.NSHC_SCHEDULE_ID
	--Left Join FACETS.dbo.NWX_NSCT_SCHD_TYPE AS NSCT ON NSCT.NSCT_SCHEDULE_TYPE = NSHC.NSCT_SCHEDULE_TYPE
Where 
	CLCL.CLCL_LAST_ACT_DTM >= '01/01/2018'
	AND CLCL.CLCL_CUR_STS = '02'
	AND CLCL.CSPD_CAT not in ('D','K')
	--AND CDNP.CLCL_ID is not null
	AND CLCL.CLCL_ID = '187023304800'


Select Top 10000
	CDNP.*
	,CLCL.AGAG_ID
	,CLCL.PRPR_ID
	,CLCL.GRGR_CK
	,CLCL.*
	,CDML.*
From 
	(FACETS.dbo.CMC_CLCL_CLAIM AS CLCL
	Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CDML ON CDML.CLCL_ID = CLCL.CLCL_ID) --And CLCL.CLCL_ID = '187023304800')
	Inner Join FACETS.dbo.CMC_CDNP_NWX_PRCNG AS CDNP ON CDML.CLCL_ID = CDNP.CLCL_ID AND CDML.CDML_SEQ_NO = CDNP.CDNP_LINE_SEQ_NO
Where 
	CLCL.CLCL_LAST_ACT_DTM >= '01/01/2018'
	AND CLCL.CLCL_CUR_STS = '02'
	AND CLCL.CSPD_CAT not in ('D','K')
	--AND CDNP.CLCL_ID is not null
	--And CLCL.CLCL_ID = '187023304800'
Order By CDNP.CLCL_ID, CDNP.CDNP_LINE_SEQ_NO,CDNP.CDNP_SEQ_NO


-- Creating 2017/2018 data table for profiling
Select 
	CDNP.*
Into
	dbo.CMC_CDNP_NWX_PRCNG_20172018
From 
	(FACETS.dbo.CMC_CLCL_CLAIM AS CLCL
	Inner Join FACETS.dbo.CMC_CDML_CL_LINE AS CDML ON CDML.CLCL_ID = CLCL.CLCL_ID) --And CLCL.CLCL_ID = '187023304800')
	Inner Join FACETS.dbo.CMC_CDNP_NWX_PRCNG AS CDNP ON CDML.CLCL_ID = CDNP.CLCL_ID AND CDML.CDML_SEQ_NO = CDNP.CDNP_LINE_SEQ_NO
Where 
	CLCL.CLCL_LAST_ACT_DTM >= '01/01/2017'
	AND CLCL.CLCL_CUR_STS IN ('02')
	AND CLCL.CSPD_CAT not in ('D','K')



*/