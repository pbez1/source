
--====================================================================
-- Script: CCS1858_Risk_Adjustment_Table_Modifications.sql
-- Develop Date: 12/9/2012
-- Developer: Jody Pilsworth
-- 
-- Change Log:
-- Date			Developer	Description
-------------------------------------------------------------
-- 12/09/2012	JEP			Created
-- 12/10/2012	JEP			Added Risk Factor table and changes to Fact table
-- 12/11/2012	JEP			Added default Dim records (Note that these need to be added to PR_LOAD_DEFAULTS_ROWS)
-- 02/08/2013	JEP			Considering making the Risk Factor Coefficient table an outrigger
-- 
--====================================================================


USE HPXR
GO

-- Truncating RISK_ADJ_FACT
TRUNCATE TABLE dbo.RISK_ADJ_FACT
GO

--Dropping FK
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[RSKADJFACT_RFCTR_FK]') AND parent_object_id = OBJECT_ID(N'[dbo].[RISK_ADJ_FACT]'))
ALTER TABLE [dbo].[RISK_ADJ_FACT] DROP CONSTRAINT [RSKADJFACT_RFCTR_FK]
GO

/****** Object:  Table dbo.RISK_FACTOR_DIM ******/
IF OBJECT_ID('dbo.RISK_FACTOR_DIM') IS NOT NULL
DROP TABLE dbo.RISK_FACTOR_DIM
GO
CREATE TABLE dbo.RISK_FACTOR_DIM
(
	RISK_FACTOR_KEY int NOT NULL,
	--RISK_ADJ_KEY int NOT NULL,
	YEAR_APPLIED_LOW int NOT NULL,
	YEAR_APPLIED_HIGH int NOT NULL,
	HCC_CD varchar(50) NULL,
	HCC_NAME varchar(250) NULL,
	HCC_MODEL_CD varchar(50) NULL,
	HCC_MODEL_NAME varchar(250) NULL,
	COMM_FACTOR decimal(18,6) NULL,
	COMM_NONLOWINC_AGEGE65_FACTOR decimal(18,6) NULL,
	COMM_NONLOWINC_AGELT65_FACTOR decimal(18,6) NULL,
	COMM_LOWINC_AGEGE65_FACTOR decimal(18,6) NULL,
	COMM_LOWINC_AGELT65_FACTOR decimal(18,6) NULL,
	INST_FACTOR decimal(18,6) NULL,
	CONT_ENRL_ESRD_FACTOR decimal(18,6) NULL,
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,
	CONSTRAINT RISK_FACTOR_DIM_PK PRIMARY KEY CLUSTERED (RISK_FACTOR_KEY ASC) 
) 
GO

-- Seeding default RISK_FACTOR_DIM record
INSERT INTO [HPXR].[dbo].[RISK_FACTOR_DIM]
           ([RISK_FACTOR_KEY]
           ,[YEAR_APPLIED_LOW]
           ,[YEAR_APPLIED_HIGH]
           ,[HCC_CD]
           ,[HCC_NAME]
           ,[HCC_MODEL_CD]
           ,[HCC_MODEL_NAME]
           ,[COMM_FACTOR]
           ,[COMM_NONLOWINC_AGEGE65_FACTOR]
           ,[COMM_NONLOWINC_AGELT65_FACTOR]
           ,[COMM_LOWINC_AGEGE65_FACTOR]
           ,[COMM_LOWINC_AGELT65_FACTOR]
           ,[INST_FACTOR]
           ,[CONT_ENRL_ESRD_FACTOR]
           ,[INS_AUDIT_KEY]
           ,[UPD_AUDIT_KEY])
     VALUES
           (
           0
           ,1900
           ,1900
           ,''
           ,''
           ,''
           ,''
           ,0.0
           ,0.0
           ,0.0
           ,0.0
           ,0.0
           ,0.0
           ,0.0
           ,0
           ,0
           )
GO

--Dropping FK
IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[RSKADJFACT_RADJ_FK]') AND parent_object_id = OBJECT_ID(N'[dbo].[RISK_ADJ_FACT]'))
ALTER TABLE [dbo].[RISK_ADJ_FACT] DROP CONSTRAINT [RSKADJFACT_RADJ_FK]
GO

/****** Object:  Table dbo.RISK_ADJ_DIM ******/
IF OBJECT_ID('dbo.RISK_ADJ_DIM') IS NOT NULL
DROP TABLE dbo.RISK_ADJ_DIM
GO
CREATE TABLE dbo.RISK_ADJ_DIM
(
	RISK_ADJ_KEY int NOT NULL,
	--HCC_CD varchar(20) NULL,
	--HCC_DESC varchar(100) NULL,
	--COEFF_RISK_FACTOR decimal(4, 3) NULL,
	HCC_CD varchar(50) NULL,
	HCC_NAME varchar(250) NULL,
	HCC_VERSION_CD varchar(50) NULL,
	HCC_VERSION_NAME varchar(250) NULL,
	HCC_CATEGORY_CD varchar(50) NULL,
	HCC_CATEGORY_NAME varchar(250) NULL,
	HCC_MODEL_CD varchar(50) NULL,
	HCC_MODEL_NAME varchar(250) NULL,
	HCC_DESCRIPTION_CD varchar(50) NULL,
	HCC_DESCRIPTION_NAME varchar(250) NULL,
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,
	CONSTRAINT RISK_ADJ_DIM_PK PRIMARY KEY CLUSTERED (RISK_ADJ_KEY ASC) 
) 
GO

-- Seeding initial RISK_ADJ_DIM entry
INSERT INTO [HPXR].[dbo].[RISK_ADJ_DIM]
           ([RISK_ADJ_KEY]
           ,[HCC_CD]
           ,[HCC_NAME]
           ,[HCC_VERSION_CD]
           ,[HCC_VERSION_NAME]
           ,[HCC_CATEGORY_CD]
           ,[HCC_CATEGORY_NAME]
           ,[HCC_MODEL_CD]
           ,[HCC_MODEL_NAME]
           ,[HCC_DESCRIPTION_CD]
           ,[HCC_DESCRIPTION_NAME]
           ,[INS_AUDIT_KEY]
           ,[UPD_AUDIT_KEY])
     VALUES
           (
           0
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,''
           ,0
           ,0
           )
GO


/****** Object:  Table dbo.RISK_ADJ_FACT ******/

-- Adding New Fields
--ALTER TABLE dbo.RISK_ADJ_FACT DROP COLUMN RISK_FACTOR_KEY
ALTER TABLE dbo.RISK_ADJ_FACT
ADD RISK_FACTOR_KEY int NULL
GO
UPDATE dbo.RISK_ADJ_FACT
SET RISK_FACTOR_KEY = 0
GO
ALTER TABLE dbo.RISK_ADJ_FACT
ALTER COLUMN RISK_FACTOR_KEY int NOT NULL
GO

-- Dropping fields (12/13 Confirmed with Mike)
ALTER TABLE dbo.RISK_ADJ_FACT 
DROP COLUMN PRIMARY_COEFF_IND
GO

-- Altering Existing Fields
--ALTER TABLE dbo.RISK_ADJ_FACT
--ALTER COLUMN RISK_ADJ_KEY bigint NOT NULL
--GO

-- Recreating FKs
UPDATE dbo.RISK_ADJ_FACT SET RISK_ADJ_KEY = 0
GO
ALTER TABLE [dbo].[RISK_ADJ_FACT] ADD CONSTRAINT [RSKADJFACT_RADJ_FK] FOREIGN KEY([RISK_ADJ_KEY])
REFERENCES [dbo].[RISK_ADJ_DIM] ([RISK_ADJ_KEY])
GO
ALTER TABLE [dbo].[RISK_ADJ_FACT] WITH CHECK ADD  CONSTRAINT [RSKADJFACT_RFCTR_FK] FOREIGN KEY([RISK_ADJ_KEY])
REFERENCES [dbo].[RISK_FACTOR_DIM] ([RISK_FACTOR_KEY])
GO


-- Creating AUDIT_DIM Seed records so the audit key can initially be set

-- Select Top 5 * From dbo.AUDIT_DIM
-- Select LAST_RUN_IND,Count(*) From dbo.AUDIT_DIM Group By LAST_RUN_IND
-- Select STATUS,Count(*) From dbo.AUDIT_DIM Group By STATUS
-- Select MIN(AUDIT_KEY) From dbo.AUDIT_DIM Where AUDIT_KEY <> 0

INSERT INTO [HPXR].[dbo].[AUDIT_DIM]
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
           (Select MIN(AUDIT_KEY)-1 From dbo.AUDIT_DIM Where AUDIT_KEY <> 0)
           ,'s_m_RISK_ADJ_FACT_HCCMODD_A'
           ,GetDate()
           ,0
           ,0
           ,0
           ,0
           ,''
           ,'1'
           ,'UNPROCESSED'
           )
GO

INSERT INTO [HPXR].[dbo].[AUDIT_DIM]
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
           (Select MIN(AUDIT_KEY)-1 From dbo.AUDIT_DIM Where AUDIT_KEY <> 0)
           ,'s_m_RISK_ADJ_FACT_HCCMODD_B'
           ,GetDate()
           ,0
           ,0
           ,0
           ,0
           ,''
           ,'1'
           ,'UNPROCESSED'
           )
GO

INSERT INTO [HPXR].[dbo].[AUDIT_DIM]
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
           (Select MIN(AUDIT_KEY)-1 From dbo.AUDIT_DIM Where AUDIT_KEY <> 0)
           ,'s_m_RISK_ADJ_FACT_PTDMODD'
           ,GetDate()
           ,0
           ,0
           ,0
           ,0
           ,''
           ,'1'
           ,'UNPROCESSED'
           )
GO




-- =====================================================================

-- Old Table Schema:

--CREATE TABLE dbo.RISK_ADJ_DIM(
--	RISK_ADJ_KEY int NOT NULL,
--	HCC_CD varchar(20) NULL,
--	HCC_DESC varchar(100) NULL,
--	COEFF_RISK_FACTOR decimal(4, 3) NULL,
--	INS_AUDIT_KEY int NOT NULL,
--	UPD_AUDIT_KEY int NOT NULL,
-- CONSTRAINT RISK_ADJ_DIM_PK PRIMARY KEY CLUSTERED 
--(
--	RISK_ADJ_KEY ASC
--)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON PRIMARY
--) ON PRIMARY

--CREATE TABLE dbo.RISK_ADJ_FACT(
--	BILLING_GRP_KEY int NOT NULL,
--	FILE_RUN_DT_KEY int NOT NULL,
--	MEM_KEY int NOT NULL,
--	GRP_SUBGRP_KEY int NOT NULL,
--	RISK_ADJ_KEY int NOT NULL,
--	HIC_NUM varchar(20) NOT NULL,
--	PRIMARY_COEFF_IND char(1) NOT NULL,
--	TRNS_CNT int NULL,
--	INS_AUDIT_KEY int NOT NULL,
--	UPD_AUDIT_KEY int NOT NULL,
--	PAID_DT_KEY int NOT NULL,
--	PAID_YRMO int NULL,
-- CONSTRAINT RISK_ADJ_FACT_PK PRIMARY KEY CLUSTERED 
--(
--	BILLING_GRP_KEY ASC,
--	FILE_RUN_DT_KEY ASC,
--	MEM_KEY ASC,
--	RISK_ADJ_KEY ASC,
--	HIC_NUM ASC
--)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON PRIMARY
--) ON PRIMARY

--GO

--ALTER TABLE dbo.RISK_ADJ_FACT  WITH CHECK ADD  CONSTRAINT RSKADJFACT_BGRP_FK FOREIGN KEY(BILLING_GRP_KEY)
--REFERENCES dbo.BILLING_GRP_DIM (BILLING_GRP_KEY)
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT CHECK CONSTRAINT RSKADJFACT_BGRP_FK
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT  WITH CHECK ADD  CONSTRAINT RSKADJFACT_GRP_FK FOREIGN KEY(GRP_SUBGRP_KEY)
--REFERENCES dbo.GROUP_SUBGRP_DIM (GRP_SUBGRP_KEY)
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT CHECK CONSTRAINT RSKADJFACT_GRP_FK
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT  WITH CHECK ADD  CONSTRAINT RSKADJFACT_MEM_FK FOREIGN KEY(MEM_KEY)
--REFERENCES dbo.MEMBER_DIM (MEM_KEY)
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT CHECK CONSTRAINT RSKADJFACT_MEM_FK
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT  WITH CHECK ADD  CONSTRAINT RSKADJFACT_PDDT_FK FOREIGN KEY(PAID_DT_KEY)
--REFERENCES dbo.DATE_DIM (DT_KEY)
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT CHECK CONSTRAINT RSKADJFACT_PDDT_FK
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT  WITH CHECK ADD  CONSTRAINT RSKADJFACT_RADJ_FK FOREIGN KEY(RISK_ADJ_KEY)
--REFERENCES dbo.RISK_ADJ_DIM (RISK_ADJ_KEY)
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT CHECK CONSTRAINT RSKADJFACT_RADJ_FK
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT  WITH CHECK ADD  CONSTRAINT RSKADJFACT_RUNDT_FK FOREIGN KEY(FILE_RUN_DT_KEY)
--REFERENCES dbo.DATE_DIM (DT_KEY)
--GO

--ALTER TABLE dbo.RISK_ADJ_FACT CHECK CONSTRAINT RSKADJFACT_RUNDT_FK
--GO

