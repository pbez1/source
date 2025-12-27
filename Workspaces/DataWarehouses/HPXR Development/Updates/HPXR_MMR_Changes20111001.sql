
-- ==========================================================================================
-- HPXR MMR Medicare CMS Schema Changes Deployment Script:
-- Create By: Jody Pilsworth, PacificSource
-- Create Date: 10/3/2011
--
-- Change Log:
-- User			Date		Action
-- ----------------------------------------------------------------
-- Pilsworth	10/3/2011	Created
-- ==========================================================================================

USE HPXR
GO

-- Saving Old data from stage.CMS_MMR
SELECT 
	MCO_CONTRACT_NUMBER
	,RUN_DATE
	,PAYMENT_DATE
	,HIC
	,SURNAME
	,FIRST_INITIAL
	,SEX
	,DATE_OF_BIRTH
	,AGE_GROUP
	,STATE_COUNTY_CODE
	,OUT_OF_AREA_IND
	,PART_A_ENTITLEMENT
	,PART_B_ENTITLEMENT
	,HOSPICE
	,ESRD
	,AGED_DISABLED_MSP
	,INSTITUTIONAL
	,NHC
	,NEW_MEDICARE_STATUS_FLAG
	,LTI_FLAG
	,MEDICAID_IND
	,PIP_DCG
	,DEFAULT_RISK_FACTOR_CODE
	,RISK_ADJ_FACTOR_A
	,RISK_ADJ_FACTOR_B
	,NUM_PAY_ADJ_MNTHS_A
	,NUM_PAY_ADJ_MNTHS_B
	,ADJ_REASON_CODE
	,PAY_ADJ_MSA_START_DATE
	,PAY_ADJ_MSA_END_DATE
	,DEMO_PAY_ADJ_RATE_A
	,DEMO_PAY_ADJ_RATE_B
	,RISK_ADJUSTER_RATE_A
	,RISK_ADJUSTER_RATE_B
	,LIS_PREM_SUBSIDY
	,ESRD_MSP_FLAG
	,MSA_PART_A_DEP_AMT
	,MSA_PART_B_DEP_AMT
	,MSA_DEP_MONTHS
	,CURR_MEDICAID_STATUS
	,RAAG
	,PRDIB
	,DE_MINIMUS
	,DUAL_PART_D_ENROLL_STS_FLAG
	,PLAN_BENEFIT_PACKAGE_ID
	,RACE_CODE
	,RA_FACTOR_TYPE_CODE
	,FRAILTY_IND
	,OREC
	,LAG_IND
	,SEGMENT_ID
	,ENROLLMENT_SOURCE
	,EGHP_FLAG
	,PART_C_BASIC_PREM_PART_A_AMT
	,PART_C_BASIC_PREM_PART_B_AMT
	,REBATE_PART_A
	,REBATE_PART_B
	,REBATE_OTHER_PART_A
	,REBATE_OTHER_PART_B
	,REBATE_PART_B_PART_A_AMT
	,REBATE_PART_B_PART_B_AMT
	,REBATE_PART_D_PART_A_AMT
	,REBATE_PART_D_PART_B_AMT
	,TOTAL_PART_A_MA_PAYMENT
	,TOTAL_PART_B_MA_PAYMENT
	,TOTAL_MA_PAYMENT_AMT
	,PART_D_RA_FACTOR
	,PART_D_LOW_INCOME_IND
	,PART_D_LOW_INCOME_MULTIPLIER
	,PART_D_LONG_TERM_INST_IND
	,PART_D_LONG_TERM_INST_MULTIPLIER
	,REBATE_PART_D_BASIC_PREM_REDUCT
	,PART_D_BASIC_PREM_AMT
	,PART_D_DIRECT_SUBSIDY_PAY_AMT
	,REINSURANCE_SUBSIDY_AMT
	,LOW_INCOME_COST_SHARE_AMT
	,TOTAL_PART_D_PAYMENT
	,PART_D_PAY_ADJ_MONTHS
	,PACE_PREM_ADD_ON
	,PACE_COST_SHARING_ADD_ON
	,PART_C_FRAILTY_SCORE_FACTOR
	,MSP_FACTOR
	,PART_A_MSP_RED_ADJ_AMT
	,PART_B_MSP_RED_ADJ_AMT
	,MEDICAID_DUAL_STATUS_CODE
	,PART_D_COVERAGE_GAP_DISC_AMT
	,PART_D_RA_FACTOR_TYPE
	,PART_D_DEFAULT_RISK_FACTOR_CODE
	--,FILLER
	,'00000.00' AS PART_A_MONTHLY_PAYMENT_RATE
    ,'00000.00' AS PART_B_MONTHLY_PAYMENT_RATE
    ,'00000.00' AS PART_D_MONTHLY_PAYMENT_RATE
    ,'' AS CLEANUP_ID
	,CMS_FILE_NAME
INTO stage.CMS_MMR_PRE_20111001
FROM stage.CMS_MMR
GO

-- Dropping old schema for stage.CMS_MMR
IF OBJECT_ID('stage.CMS_MMR') IS NOT NULL DROP TABLE stage.CMS_MMR
GO

-- Recreating new 10/1/2011 schema for stage.CMS_MMR
CREATE TABLE stage.CMS_MMR
(
    MCO_CONTRACT_NUMBER              varchar(5),
    RUN_DATE                         varchar(8),
    PAYMENT_DATE                     varchar(6),
    HIC                              varchar(12),
    SURNAME                          varchar(7),
    FIRST_INITIAL                    char(1),
    SEX                              char(1),
    DATE_OF_BIRTH                    varchar(8),
    AGE_GROUP                        varchar(4),
    STATE_COUNTY_CODE                varchar(5),
    OUT_OF_AREA_IND                  char(1),
    PART_A_ENTITLEMENT               char(1),
    PART_B_ENTITLEMENT               char(1),
    HOSPICE                          char(1),
    ESRD                             char(1),
    AGED_DISABLED_MSP                char(1),
    INSTITUTIONAL                    char(1),
    NHC                              char(1),
    NEW_MEDICARE_STATUS_FLAG         char(1),
    LTI_FLAG                         char(1),
    MEDICAID_IND                     char(1),
    PIP_DCG                          varchar(2),
    DEFAULT_RISK_FACTOR_CODE         char(1),
    RISK_ADJ_FACTOR_A                varchar(7),
    RISK_ADJ_FACTOR_B                varchar(7),
    NUM_PAY_ADJ_MNTHS_A              varchar(2),
    NUM_PAY_ADJ_MNTHS_B              varchar(2),
    ADJ_REASON_CODE                  varchar(2),
    PAY_ADJ_MSA_START_DATE           varchar(8),
    PAY_ADJ_MSA_END_DATE             varchar(8),
    DEMO_PAY_ADJ_RATE_A              varchar(9),
    DEMO_PAY_ADJ_RATE_B              varchar(9),
    RISK_ADJUSTER_RATE_A             varchar(9),
    RISK_ADJUSTER_RATE_B             varchar(9),
    LIS_PREM_SUBSIDY                 varchar(8),
    ESRD_MSP_FLAG                    char(1),
    MSA_PART_A_DEP_AMT               varchar(8),
    MSA_PART_B_DEP_AMT               varchar(8),
    MSA_DEP_MONTHS                   varchar(2),
    CURR_MEDICAID_STATUS             char(1),
    RAAG                             varchar(4),
    PRDIB                            varchar(7),
    DE_MINIMUS                       char(1),
    DUAL_PART_D_ENROLL_STS_FLAG      char(1),
    PLAN_BENEFIT_PACKAGE_ID          varchar(3),
    RACE_CODE                        char(1),
    RA_FACTOR_TYPE_CODE              varchar(2),
    FRAILTY_IND                      char(1),
    OREC                             char(1),
    LAG_IND                          char(1),
    SEGMENT_ID                       varchar(3),
    ENROLLMENT_SOURCE                char(1),
    EGHP_FLAG                        char(1),
    PART_C_BASIC_PREM_PART_A_AMT     varchar(8),
    PART_C_BASIC_PREM_PART_B_AMT     varchar(8),
    REBATE_PART_A                    varchar(8),
    REBATE_PART_B                    varchar(8),
    REBATE_OTHER_PART_A              varchar(8),
    REBATE_OTHER_PART_B              varchar(8),
    REBATE_PART_B_PART_A_AMT         varchar(8),
    REBATE_PART_B_PART_B_AMT         varchar(8),
    REBATE_PART_D_PART_A_AMT         varchar(8),
    REBATE_PART_D_PART_B_AMT         varchar(8),
    TOTAL_PART_A_MA_PAYMENT          varchar(10),
    TOTAL_PART_B_MA_PAYMENT          varchar(10),
    TOTAL_MA_PAYMENT_AMT             varchar(11),
    PART_D_RA_FACTOR                 varchar(7),
    PART_D_LOW_INCOME_IND            char(1),
    PART_D_LOW_INCOME_MULTIPLIER     varchar(7),
    PART_D_LONG_TERM_INST_IND        char(1),
    PART_D_LONG_TERM_INST_MULTIPLIER varchar(7),
    REBATE_PART_D_BASIC_PREM_REDUCT  varchar(8),
    PART_D_BASIC_PREM_AMT            varchar(8),
    PART_D_DIRECT_SUBSIDY_PAY_AMT    varchar(10),
    REINSURANCE_SUBSIDY_AMT          varchar(10),
    LOW_INCOME_COST_SHARE_AMT        varchar(10),
    TOTAL_PART_D_PAYMENT             varchar(11),
    PART_D_PAY_ADJ_MONTHS            varchar(2),
    PACE_PREM_ADD_ON                 varchar(10),
    PACE_COST_SHARING_ADD_ON         varchar(10),
    PART_C_FRAILTY_SCORE_FACTOR      varchar(7),
    MSP_FACTOR                       varchar(7),
    PART_A_MSP_RED_ADJ_AMT           varchar(10),
    PART_B_MSP_RED_ADJ_AMT           varchar(10),
    MEDICAID_DUAL_STATUS_CODE        varchar(2),
    PART_D_COVERAGE_GAP_DISC_AMT     varchar(8),
    PART_D_RA_FACTOR_TYPE            varchar(2),
    PART_D_DEFAULT_RISK_FACTOR_CODE  char(1),
    PART_A_MONTHLY_PAYMENT_RATE		 varchar(9),
    PART_B_MONTHLY_PAYMENT_RATE		 varchar(9),
    PART_D_MONTHLY_PAYMENT_RATE		 varchar(9),
    CLEANUP_ID						 varchar(10),
    CMS_FILE_NAME					 varchar(256)
)
GO

-- Inserting Old stage.CMS_MMR Data back into New Schema
INSERT INTO stage.CMS_MMR
SELECT * FROM stage.CMS_MMR_PRE_20111001
GO

-- Adding New Fields to MMR_FACT
ALTER TABLE dbo.MMR_FACT ADD PART_A_MONTHLY_PMT_RATE_AMT	money NULL
ALTER TABLE dbo.MMR_FACT ADD PART_B_MONTHLY_PMT_RATE_AMT	money NULL
ALTER TABLE dbo.MMR_FACT ADD PART_D_MONTHLY_PMT_RATE_AMT	money NULL
GO

--ALTER TABLE dbo.MMR_FACT ADD CLEANUP_ID varchar(10) NULL
--ALTER TABLE dbo.MMR_FACT DROP COLUMN CLEANUP_ID
