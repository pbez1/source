
-- ==========================================================================================
-- HPXR Q2F Medicare Deployment Script:
-- Create By: Jody Pilsworth, PacificSource
-- Create Date: 3/11/2011
--
-- Change Log:
-- User			Date		Action
-- ----------------------------------------------------------------
-- Pilsworth	3/11/2011	Created
-- Pilsworth	3/15/2011	Updates for ver 5.3 (new columns, renames)
-- Pilsworth	3/17/2011	Column Updates:
--							 * Moved MMR_IND_DIM.DEFAULT_IND 
--							   to MMR_DIM.DEFAULT_RISK_FACTOR_CD/DESC
--							 * Moved MMR_IND_DIM.ESRD_MSP_IND 
--							   to MMR_DIM.ESRD_MSP_CD/DESC
--							 * Field renames to further standardize
--							 * Moved to MMR_IND_DIM:
--								- OUT_AREA_IND
--								- NEW_BENEFICIARY_MEDICAID_STS_IND
--								- MEDICAID_IND
--							 * Added MMR Field #44 (Previously Filler)
--								- MMR_DIM.BENEFICIARY_DUAL_PART_D_ENROLL_STS_CD/DESC
-- Pilsworth	3/18/2011	Added in MMR_DIM.ATDC_CD/DESC due to missing in DDL 
--							(commented out ATDC_CD/DESC per feedback from Chuck at Trizetto)
--							Dropped fields MMR_DIM.MEMBERSHIP_STS_CD/DESC
-- Pilsworth	3/22/2011	Readded MMR_DIM.MEMBERSHIP_STS_CD/DESC and changed logic
-- Pilsworth	3/23/2011	Changes to MMR_MEMBER_DIM:
--							 * Added HIC_NUM, ORIG_EFF_DT, and LAST_EFF_DT (renamed from EFF_DT)
-- Pilsworth	3/25/2011	Added stage.CMS_MMR and stage.CMS_HCCMODD
-- Pilsworth	3/29/2011	Added stage.CMS_HCCMODD_SUMMARY
-- Pilsworth	3/31/2011	Commented out PAYMENT_DT in MMR_FACT; Changed Factor fields data type;
--							Added section to load default Medicare DIM table values
-- Pilsworth	5/6/2011	Added GRP_SUBGRP_KEY to MMR_FACT and RISK_ADJ_FACT
-- Pilsworth	11/2/2011	Added 4 new fields to stage.CMS_MMR for Oct 2011 schema changes from CMS;
--							Added 3 new fields to dbo.MMR_FACT for Oct 2011 schema changes from CMS
-- Pilsworth	11/4/2011	Added MMR_KEY to MMR_FACT PK to fix ETL from excluding records
-- Pilsworth	11/09/2011	Commented out MMR_FACT PK, will need to come up with a new one
-- ==========================================================================================


-- Dropping Medicare Tables:
IF OBJECT_ID('dbo.RISK_ADJ_FACT') IS NOT NULL DROP TABLE dbo.RISK_ADJ_FACT
IF OBJECT_ID('dbo.RISK_ADJ_DIM') IS NOT NULL DROP TABLE dbo.RISK_ADJ_DIM
IF OBJECT_ID('dbo.MMR_FACT') IS NOT NULL DROP TABLE dbo.MMR_FACT
IF OBJECT_ID('dbo.MMR_MEMBER_DIM') IS NOT NULL DROP TABLE dbo.MMR_MEMBER_DIM
IF OBJECT_ID('dbo.MMR_IND_DIM') IS NOT NULL DROP TABLE dbo.MMR_IND_DIM
IF OBJECT_ID('dbo.MMR_DIM') IS NOT NULL DROP TABLE dbo.MMR_DIM
IF OBJECT_ID('dbo.MEDICARE_EVENT_FACT') IS NOT NULL DROP TABLE dbo.MEDICARE_EVENT_FACT
IF OBJECT_ID('dbo.PLAN_BENEFIT_DIM') IS NOT NULL DROP TABLE dbo.PLAN_BENEFIT_DIM
IF OBJECT_ID('dbo.BILLING_GRP_DIM') IS NOT NULL DROP TABLE dbo.BILLING_GRP_DIM
IF OBJECT_ID('dbo.MEDICARE_REGION_DIM') IS NOT NULL DROP TABLE dbo.MEDICARE_REGION_DIM
IF OBJECT_ID('dbo.MEDICARE_EVENT_DIM') IS NOT NULL DROP TABLE dbo.MEDICARE_EVENT_DIM
IF OBJECT_ID('stage.CMS_MMR') IS NOT NULL DROP TABLE stage.CMS_MMR
IF OBJECT_ID('stage.CMS_HCCMODD') IS NOT NULL DROP TABLE stage.CMS_HCCMODD
IF OBJECT_ID('stage.CMS_HCCMODD_SUMMARY') IS NOT NULL DROP TABLE stage.CMS_HCCMODD_SUMMARY
GO

-- ========================================================


-- Create Staging Tables for CMS file data 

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

CREATE TABLE stage.CMS_HCCMODD
(
    RECORD_TYPE   char(1) NOT NULL,
    HICN          varchar(12) NOT NULL,
    LAST_NAME     varchar(12),
    FIRST_NAME    varchar(7),
    INITIAL_FLD   char(1),
    DATE_OF_BIRTH varchar(8),
    SEX           char(1),
    SSN           varchar(9),
    --PLACE_HOLDER  varchar(30),
    AGE_FEMALE_0034 char(1),
    AGE_FEMALE_3544 char(1),
    AGE_FEMALE_4554 char(1),
    AGE_FEMALE_5559 char(1),
    AGE_FEMALE_6064 char(1),
    AGE_FEMALE_6569 char(1),
    AGE_FEMALE_7074 char(1),
    AGE_FEMALE_7579 char(1),
    AGE_FEMALE_8084 char(1),
    AGE_FEMALE_8589 char(1),
    AGE_FEMALE_9094 char(1),
    AGE_FEMALE_GT95 char(1),
    AGE_MALE_0034 char(1),
    AGE_MALE_3544 char(1),
    AGE_MALE_4554 char(1),
    AGE_MALE_5559 char(1),
    AGE_MALE_6064 char(1),
    AGE_MALE_6569 char(1),
    AGE_MALE_7074 char(1),
    AGE_MALE_7579 char(1),
    AGE_MALE_8084 char(1),
    AGE_MALE_8589 char(1),
    AGE_MALE_9094 char(1),
    AGE_MALE_GT95 char(1),
	MEDICAID_FEMALE_DISABLED char(1),
	MEDICAID_FEMALE_AGED char(1),
	MEDICAID_MALE_DISABLED char(1),
	MEDICAID_MALE_AGED char(1),
	ORIGINALLY_DISABLED_FEMALE char(1),
	ORIGINALLY_DISABLED_MALE char(1),
    HCC1          char(1),
    HCC2          char(1),
    HCC5          char(1),
    HCC7          char(1),
    HCC8          char(1),
    HCC9          char(1),
    HCC10         char(1),
    HCC15         char(1),
    HCC16         char(1),
    HCC17         char(1),
    HCC18         char(1),
    HCC19         char(1),
    HCC21         char(1),
    HCC25         char(1),
    HCC26         char(1),
    HCC27         char(1),
    HCC31         char(1),
    HCC32         char(1),
    HCC33         char(1),
    HCC37         char(1),
    HCC38         char(1),
    HCC44         char(1),
    HCC45         char(1),
    HCC51         char(1),
    HCC52         char(1),
    HCC54         char(1),
    HCC55         char(1),
    HCC67         char(1),
    HCC68         char(1),
    HCC69         char(1),
    HCC70         char(1),
    HCC71         char(1),
    HCC72         char(1),
    HCC73         char(1),
    HCC74         char(1),
    HCC75         char(1),
    HCC77         char(1),
    HCC78         char(1),
    HCC79         char(1),
    HCC80         char(1),
    HCC81         char(1),
    HCC82         char(1),
    HCC83         char(1),
    HCC92         char(1),
    HCC95         char(1),
    HCC96         char(1),
    HCC100        char(1),
    HCC101        char(1),
    HCC104        char(1),
    HCC105        char(1),
    HCC107        char(1),
    HCC108        char(1),
    HCC111        char(1),
    HCC112        char(1),
    HCC119        char(1),
    HCC130        char(1),
    HCC131        char(1),
    HCC132        char(1),
    HCC148        char(1),
    HCC149        char(1),
    HCC150        char(1),
    HCC154        char(1),
    HCC155        char(1),
    HCC157        char(1),
    HCC158        char(1),
    HCC161        char(1),
    HCC164        char(1),
    HCC174        char(1),
    HCC176        char(1),
    HCC177        char(1),
    DD_HCC5        char(1),
    DD_HCC44        char(1),
    DD_HCC51        char(1),
    DD_HCC52        char(1),
    DD_HCC107        char(1),
    DI_INT1        char(1),
    DI_INT2        char(1),
    DI_INT3        char(1),
    DI_INT4        char(1),
    DI_INT5        char(1),
    DI_INT6        char(1),
    CMS_FILE_NAME varchar(256) NOT NULL,
    CONSTRAINT CMS_HCCMODD_PK PRIMARY KEY (HICN ASC, CMS_FILE_NAME ASC)
)
GO

CREATE TABLE stage.CMS_HCCMODD_SUMMARY
(
	CONTRACT_NUM	varchar(5)
	,RUN_DT			datetime
	,PAYMENT_YRMO	varchar(6)
	,RECORD_COUNT	integer
    ,CMS_FILE_NAME varchar(256)
    ,CONSTRAINT CMS_HCCMODD_SUMMARY_PK PRIMARY KEY (CMS_FILE_NAME ASC)
)
GO



-- Create Medicare Tables:

CREATE TABLE dbo.BILLING_GRP_DIM
(
	BILLING_GRP_KEY       integer  NOT NULL ,
	BILL_GRP_SRCKEY       varchar(20)  NULL ,
	BILL_GRP_ID           varchar(20)  NULL ,
	BILL_GRP_NAME         varchar(100)  NULL ,
	CLIENT_ID             varchar(20)  NULL ,
	CLIENT_NAME           varchar(100)  NULL ,
	ADDR_LN_1             varchar(100)  NULL ,
	ADDR_LN_2             varchar(100)  NULL ,
	ADDR_LN_3             varchar(100)  NULL ,
	CITY_NAME             varchar(100)  NULL ,
	STATE_CD              varchar(20)  NULL ,
	POSTAL_CD             varchar(20)  NULL ,
	COUNTY_NAME           varchar(100)  NULL ,
	COUNTRY_CD            varchar(20)  NULL ,
	PHONE_NUM             varchar(20)  NULL ,
	PHONE_EXT             varchar(20)  NULL ,
	FAX_NUM               varchar(20)  NULL ,
	FAX_EXT               varchar(20)  NULL ,
	EMAIL_ADDR            varchar(100)  NULL ,
	BILL_GRP_TYPE_CD      varchar(20)  NULL ,
	BILL_GRP_TYPE_DESC    varchar(100)  NULL ,
	BILL_GRP_STS_CD       varchar(20)  NULL ,
	BILL_GRP_STS_DESC     varchar(100)  NULL ,
	BILL_GRP_EFF_DT       datetime  NULL ,
	BILL_GRP_TERM_DT      datetime  NULL ,
	TERM_REAS_CD          varchar(20)  NULL ,
	TERM_REAS_DESC        varchar(100)  NULL ,
	BILL_GRP_RNSTMT_DT    datetime  NULL ,
	BILL_GRP_CONV_DT      datetime  NULL ,
	LIMIT_ADJ_MONTH       integer  NULL ,
	BILL_GRP_LANG_CD      varchar(20)  NULL ,
	BILL_GRP_LANG_DESC    varchar(100)  NULL ,
	EXT_ADDR_IND          char(1)  NULL ,
	MEDICARE_CONTRACT_IND char(1)  NULL ,
	BILL_GRP_EIN          varchar(20)  NULL ,
	ERISA_PLAN_YR         integer  NULL ,
	SPLIT_BILL_IND        char(1)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  BILLING_GRP_DIM_PK PRIMARY KEY (BILLING_GRP_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_BILLING_GRP_DIM ON dbo.BILLING_GRP_DIM
(
	BILL_GRP_SRCKEY       ASC
)
go

CREATE  UNIQUE INDEX AK2_2BILLING_GRP_DIM ON dbo.BILLING_GRP_DIM
(
	BILL_GRP_ID           ASC
)
go

CREATE TABLE dbo.MEDICARE_EVENT_DIM
(
	MEDICARE_EVENT_KEY    integer  NOT NULL ,
	MEDICARE_EVENT_CD     varchar(20)  NULL ,
	MEDICARE_EVENT_DESC   varchar(100)  NULL ,
	ELECTION_TYPE_CD      varchar(20)  NULL ,
	ELECTION_TYPE_DESC    varchar(100)  NULL ,
	RISK_ADJ_FACTOR_TYPE_CD  varchar(20)  NULL ,		-- 3/16/2011: Changed RSKADJ_FACTOR_TYPE_CD  varchar(20)  NULL
	RISK_ADJ_FACTOR_TYPE_DESC  varchar(100)  NULL ,		-- 3/16/2011: Changed RSKADJ_FACTOR_TYPE_DESC  varchar(20)  NULL
	PREM_WITHHOLD_OPT_CD  varchar(20)  NULL ,
	PREM_WITHHOLD_OPT_DESC  varchar(100)  NULL ,
	PRIOR_COMRCL_OVER_RIDE_CD  varchar(20)  NULL ,
	PRIOR_COMRCL_OVER_RIDE_DESC  varchar(100)  NULL ,
	ENROLLMENT_SRC_CD     varchar(20)  NULL ,
	ENROLLMENT_SRC_DESC   varchar(100)  NULL ,
	RX_GROUP_CD           varchar(20)  NULL ,
	RX_GROUP_DESC         varchar(100)  NULL ,
	RX_BIN_CD             varchar(20)  NULL ,
	RX_BIN_DESC           varchar(100)  NULL ,
	RX_PCN_CD             varchar(20)  NULL ,
	RX_PCN_DESC           varchar(100)  NULL ,
	RX_COB_IND            char(1)  NULL ,
	RX_COB_BIN_CD         varchar(20)  NULL ,
	RX_COB_BIN_DESC       varchar(100)  NULL ,
	RX_COB_PCN_CD         varchar(20)  NULL ,
	RX_COB_PCN_DESC       varchar(100)  NULL ,
	SUBSIDY_LVL_CD        varchar(20)  NULL ,
	SUBSIDY_LVL_DESC      varchar(100)  NULL ,
	COPAY_CAT_CD          varchar(20)  NULL ,
	COPAY_CAT_DESC        varchar(100)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  MEDICARE_EVENT_DIM_PK PRIMARY KEY (MEDICARE_EVENT_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_MEDICARE_EVENT_DIM ON dbo.MEDICARE_EVENT_DIM
(
	MEDICARE_EVENT_CD     ASC,
	ELECTION_TYPE_CD      ASC,
	RISK_ADJ_FACTOR_TYPE_CD  ASC,
	PREM_WITHHOLD_OPT_CD  ASC,
	PRIOR_COMRCL_OVER_RIDE_CD  ASC,
	ENROLLMENT_SRC_CD     ASC,
	RX_GROUP_CD           ASC,
	RX_BIN_CD             ASC,
	RX_PCN_CD             ASC,
	RX_COB_IND            ASC,
	RX_COB_BIN_CD         ASC,
	RX_COB_PCN_CD         ASC,
	SUBSIDY_LVL_CD        ASC,
	COPAY_CAT_CD          ASC
)
go

CREATE TABLE dbo.MEDICARE_EVENT_FACT
(
	MEM_KEY               integer  NOT NULL ,
	MEDICARE_EVENT_KEY    integer  NOT NULL ,
	EVENT_EFF_DT_KEY      integer  NOT NULL ,
	EVENT_TERM_DT_KEY     integer  NOT NULL ,
	GRP_SUBGRP_KEY        integer  NOT NULL ,
	MEDICARE_REGION_KEY   integer  NOT NULL ,
	INPUT_DT_KEY          integer  NOT NULL ,
	SIGNATURE_DT_KEY      integer  NOT NULL ,
	BILLING_GRP_KEY       integer  NOT NULL ,
	PLAN_BENEFIT_KEY      integer  NOT NULL ,
	HIC_NUM               varchar(20)  NULL ,
	PART_C_PREM_AMT       money  NULL ,
	PART_D_PREM_AMT       money  NULL ,
	NUM_OF_UNCOVER_MONTH  integer  NULL ,
	PART_D_RX_ID          varchar(20)  NULL ,
	RX_COB_ID             varchar(20)  NULL ,
	RX_COB_GROUP          varchar(20)  NULL ,
	LOW_INC_SBSDY_AMT     money  NULL ,				-- 3/16/2011: Renamed from LINCOME_SBSDY_AMT
	LATE_ENROLL_PENALTY_AMT  money  NULL ,			-- 3/15/2011: Changed from LATE_ENROL_PENALTY_AMT  money  NULL ,
	LATE_ENROLL_PENALTY_WAIV_AMT  money  NULL ,		-- 3/15/2011: Changed from LATE_ENROL_PENALTY_WAIV_AMT  money  NULL
	LATE_ENROLL_PENALTY_LOW_INC_AMT  money  NULL ,	-- 3/15/2011: Changed from LATE_ENROL_PENALTY_LINCOME_AMT  money  NULL
	SEGMENT_ID            varchar(20)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  MEDICARE_EVENT_FACT_PK PRIMARY KEY (MEM_KEY  ASC,MEDICARE_EVENT_KEY  ASC,EVENT_EFF_DT_KEY  ASC)
)
go

CREATE TABLE dbo.MEDICARE_REGION_DIM
(
	MEDICARE_REGION_KEY   integer  NOT NULL ,
	MEDICARE_STATE_CD     varchar(20)  NULL ,
	MEDICARE_STATE_DESC   varchar(100)  NULL ,
	MEDICARE_STATE_POSTAL_CD  varchar(20)  NULL ,
	MEDICARE_COUNTY_CD    varchar(20)  NULL ,
	MEDICARE_COUNTY_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  MCARE_REGION_DIM_PK PRIMARY KEY (MEDICARE_REGION_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_MCARE_REGION_DIM ON dbo.MEDICARE_REGION_DIM
(
	MEDICARE_STATE_CD     ASC,
	MEDICARE_COUNTY_CD    ASC
)
go

CREATE TABLE dbo.MMR_DIM
(
	MMR_KEY               integer  NOT NULL ,
	AGE_GRP_CD            varchar(20)  NULL ,
	AGE_GRP_DESC          varchar(100)  NULL ,
	--OUT_AREA_IND          char(1)  NULL ,				-- 3/17/2011: Moved to MMR_IND_DIM
	--NEW_BENEFICIARY_MEDICAID_STS_IND  char(1)  NULL ,	-- 3/16/2011: Changed from NEW_MCARE_BENFICRY_IND  char(1)  NULL ; 3/17: Moved to MMR_IND_DIM
	--MEDICAID_IND          char(1)  NULL ,				-- 3/17/2011: Moved to MMR_IND_DIM
	PIP_DCG_CD            varchar(20)  NULL ,
	ADJ_RSN_CD            varchar(20)  NULL ,
	ADJ_RSN_DESC          varchar(100)  NULL ,
	CURR_MEDICAID_STS_CD  varchar(20)  NULL ,
	CURR_MEDICAID_STS_DESC  varchar(100)  NULL ,
	RISK_ADJUSTER_AGE_GRP_CD  varchar(20)  NULL ,
	RISK_ADJUSTER_AGE_GRP_DESC  varchar(100)  NULL ,
	RACE_CD               varchar(20)  NULL ,
	RACE_DESC             varchar(100)  NULL ,
	RISK_ADJ_FACTOR_TYPE_CD     varchar(20)  NULL ,		-- 3/16/2011: Changed from RISK_ADJ_FACTOR_TYPE_CD     varchar(20)  NULL
	RISK_ADJ_FACTOR_TYPE_DESC   varchar(100)  NULL ,
	ORIG_RSN_ENTITLEMENT_CD  varchar(20)  NULL ,
	ORIG_RSN_ENTITLEMENT_DESC  varchar(100)  NULL ,
	ENROLLMENT_SRC_CD         varchar(20)  NULL ,		-- 3/16/2011: Renamed from ENRLMT_SRC_CD
	ENROLLMENT_SRC_DESC       varchar(100)  NULL ,		-- 3/16/2011: Renamed from ENRLMT_SRC_DESC
	PART_D_LOW_INC_CD     varchar(20)  NULL ,
	PART_D_LOW_INC_DESC   varchar(100)  NULL ,
	PART_D_LTERM_INST_CD  varchar(20)  NULL ,
	PART_D_LTERM_INST_DESC  varchar(100)  NULL ,
	MEMBERSHIP_STS_CD     varchar(20)  NULL ,			-- 3/18/2011: Dropping as set to null in ETL; Readded 3/22 with new logic
	MEMBERSHIP_STS_DESC   varchar(100)  NULL ,			-- 3/18/2011: Dropping as set to null in ETL; Readded 3/22 with new logic
	--ATDC_CD					varchar(20) NULL ,		-- 3/18/2011: Added in because it wasn't in DDL
	--ATDC_DESC				varchar(100) NULL ,			-- 3/18/2011: Added in because it wasn't in DDL
	-- 3/15/2011 Start of New fields for ver 5.3
	MEDICAID_DUAL_STS_CD    varchar(20)  NULL ,
	MEDICAID_DUAL_STS_DESC  varchar(100)  NULL ,
	PART_D_RISK_ADJ_FACTOR_TYPE_CD varchar(20)  NULL ,
	PART_D_RISK_ADJ_FACTOR_TYPE_DESC varchar(100)  NULL ,
	PART_D_RISK_FACTOR_TYPE_CD varchar(20)  NULL ,
	PART_D_RISK_FACTOR_TYPE_DESC varchar(100)  NULL ,
	DEFAULT_RISK_FACTOR_CD	varchar(20)  NULL ,			-- 3/17/2011: Moved from MMR_IND_DIM from DEFAULT_IND char(1)  NULL (MMR Field #23)
	DEFAULT_RISK_FACTOR_DESC	varchar(100)  NULL ,	-- 3/17/2011: Added
	ESRD_MSP_CD				varchar(20) NULL ,			-- 3/17/2011: Moved from MMR_IND_DIM from ESRD_MSP_IND char(1)  NULL (MMR Field #36)
	ESRD_MSP_DESC			varchar(100) NULL ,			-- 3/17/2011: Added
	BENEFICIARY_DUAL_PART_D_ENROLL_STS_CD	varchar(20) NULL ,  -- 3/17/2011: Added From MMR Field #44 (previously Filler)
	BENEFICIARY_DUAL_PART_D_ENROLL_STS_DESC	varchar(100) NULL ,	-- 3/17/2011: Added
	-- 3/15/2011 End of New fields for ver 5.3
	-- 3/15/2011: Adding AK_MMR_DIM to utilize alternative method to assess change data capture;
	--			  Issue with AK below in that SQL only allows 16 columns;
	--            Assigning the Informatica MD5 hash value over the junk dim code fields set
	AK_MMR_DIM			  varchar(50) NOT NULL ,		
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NULL ,
	CONSTRAINT  MMR_DIM_PK PRIMARY KEY (MMR_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_MMR_DIM ON dbo.MMR_DIM (AK_MMR_DIM)
--(
--	AGE_GRP_CD            ASC,
--	OUT_AREA_IND          ASC,
--	NEW_MCARE_BENFICRY_IND  ASC,
--	MEDICAID_IND          ASC,
--	PIP_DCG_CD            ASC,
--	ADJ_RSN_CD            ASC,
--	CURR_MEDICAID_STS_CD  ASC,
--	RISK_ADJUSTER_AGE_GRP_CD  ASC,
--	RACE_CD               ASC,
--	RA_FACTOR_TYPE_CD     ASC,
--	ORIG_RSN_ENTITLEMENT_CD  ASC,
--	ENRLMT_SRC_CD         ASC,
--	PART_D_LOW_INC_CD     ASC,
--	PART_D_LTERM_INST_CD  ASC,
--	MEMBERSHIP_STS_CD     ASC,
--	-- 3/15/2011: Adding below new fields for ver 5.3
--	MEDICAID_DUAL_STS_CD  ASC,
--	PART_D_RA_FACTOR_TYPE_CD ASC,
--	PART_D_RISK_FACTOR_TYPE_CD ASC
--)
go

CREATE TABLE dbo.MMR_FACT
(
	BILLING_GRP_KEY       integer  NOT NULL ,
	FILE_RUN_DT_KEY       integer  NOT NULL ,
	MEM_KEY               integer  NOT NULL ,
	GRP_SUBGRP_KEY        integer  NOT NULL ,		-- 5/6/2011: Added via link to Member_Dim and Group_Subgrp_Dim
	HIC_NUM               varchar(20)  NOT NULL ,
	--PAYMENT_DT            datetime  NOT NULL ,	-- 3/31/2011: Removing as duplicative with key
	PAYMENT_DT_KEY        integer  NOT NULL ,
	MMR_SEQ_NUM           integer  NOT NULL ,
	MEDICARE_REGION_KEY   integer  NOT NULL ,
	PLAN_BENEFIT_KEY      integer  NOT NULL ,
	MMR_KEY               integer  NOT NULL ,
	MMR_IND_KEY           integer  NOT NULL ,
	MMR_MEMBER_KEY        integer  NOT NULL ,
	PMTADJ_MSA_START_DT_KEY  integer  NOT NULL ,
	PMTADJ_MSA_END_DT_KEY  integer  NOT NULL ,
	RISK_ADJ_FACTOR_A      decimal(19,4)  NULL ,		-- 3/15/2011: Changed from RISK_AD_FACTOR_A varchar(20)  NULL
	RISK_ADJ_FACTOR_B      decimal(19,4)  NULL ,		-- 3/15/2011: changed from RISK_AD_FACTOR_B varchar(20)  NULL
	NUM_PMTADJ_MONTH_PART_A  integer  NULL ,
	NUM_PMTADJ_MONTH_PART_B  integer  NULL ,
	DEMO_PMTADJ_RATE_A_AMT  money  NULL ,
	DEMO_PMTADJ_RATE_B_AMT  money  NULL ,
	RISK_ADJ_PMTADJ_RATE_A_AMT  money  NULL ,		-- 3/16/2011: Changed from RISKADJ_PMTADJ_RATE_A_AMT  money  NULL
	RISK_ADJ_PMTADJ_RATE_B_AMT  money  NULL ,		-- 3/16/2011: Changed from RISKADJ_PMTADJ_RATE_B_AMT  money  NULL
	LIS_PREM_SBSDY_AMT    money  NULL ,
	MSA_PART_A_DEPREC_AMT  money  NULL ,
	MSA_PART_B_DEPREC_AMT  money  NULL ,
	MSA_DEPREC_MONTH      integer  NULL ,
	PREV_DISABLE_RATIO    decimal(19,4)  NULL ,		-- 3/15/2011: Changed from PREV_DISABLE_RATIO    varchar(20)  NULL
	SEGMENT_ID            varchar(20)  NULL ,
	PART_C_BASICPREM_PART_A_AMT  money  NULL ,
	PART_C_BASICPREM_PART_B_AMT  money  NULL ,
	REBATE_PART_A_COSTSHAR_AMT  money  NULL ,
	REBATE_PART_B_COSTSHAR_AMT  money  NULL ,
	REBATE_PART_A_SUPLMENT_BEN_AMT  money  NULL ,
	REBATE_PART_B_SUPLMENT_BEN_AMT  money  NULL ,
	REBATE_PART_B_PREMRED_PART_A_AMT  money  NULL ,
	REBATE_PART_B_PREMRED_PART_B_AMT  money  NULL ,
	REBATE_PART_D_SUPLMENT_PART_A_AMT  money  NULL ,
	REBATE_PART_D_SUPLMENT_PART_B_AMT  money  NULL ,
	TOTAL_PART_A_MA_PMT_AMT  money  NULL ,
	TOTAL_PART_B_MA_PMT_AMT  money  NULL ,
	TOTAL_MA_PMT_AMT      money  NULL ,
	PART_D_RISK_ADJ_FACTOR      decimal(19,4)  NULL ,		-- 3/16/2011: Changed datatype and renamed from PART_D_RA_FACTOR      varchar(20)  NULL
	PART_D_LOW_INC_MULTIPLIER  varchar(20)  NULL ,			-- 3/16/2011: Renamed from PART_D_LOWINC_MULTIPLIER
	PART_D_LTERM_INST_MULTIPLIER  varchar(20)  NULL ,		-- 3/16/2011: Renamed from PART_D_LT_INST_MULTIPLIER
	REBATE_PART_D_BASICPREM_RED_AMT  money  NULL ,		-- 3/16/2011: Renamed from REBATE_PART_D_BASPREM_RED_AMT
	PART_D_BASICPREM_AMT    money  NULL ,				-- 3/16/2011: Renamed from PART_D_BASPREM_AMT
	PART_D_DIR_SBSDY_PMT_AMT  money  NULL ,
	REINS_SBSDY_AMT       money  NULL ,
	LINC_SBSDY_COSTSHARE_AMT  money  NULL ,
	TOTAL_PART_D_PMT_AMT  money  NULL ,
	NUM_PMTADJ_MONTH_PART_D  integer  NULL ,
	PACE_PREM_ADDON_AMT   money  NULL ,
	PACE_COSTSHAR_ADDON_AMT  money  NULL ,
	MEM_MONTH_PMTADJ_MTHD  integer  NULL ,
	ENROLLMENT_STS_CNT         integer  NULL ,		-- 3/16/2011: Changed from ENROL_STS_CNT
	-- 3/15/2011 Start of New fields for ver 5.3
	PART_C_FRAILTY_SCORE_FACTOR decimal(19,4) NULL,	-- NN.DDDD format
	MSP_FACTOR decimal(19,4) NULL,	-- NN.DDDD format
	MSP_PART_A_RED_ADJ_AMT money NULL,
	MSP_PART_B_RED_ADJ_AMT money NULL,
	PART_D_COV_GAP_DISC_AMT money NULL,
	-- 3/15/2011 End of New fields for ver 5.3
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	-- 11/2/2011 Start of New Fields for CMS Oct 2011 Update
	PART_A_MONTHLY_PMT_RATE_AMT	money NULL ,
	PART_B_MONTHLY_PMT_RATE_AMT	money NULL ,
	PART_D_MONTHLY_PMT_RATE_AMT	money NULL 
	-- 11/2/2011 End of New Fields for CMS Oct 2011 Update
	--,CONSTRAINT  MMR_FACT_PK PRIMARY KEY (BILLING_GRP_KEY ASC,FILE_RUN_DT_KEY ASC,MEM_KEY ASC,HIC_NUM ASC,PAYMENT_DT_KEY ASC,MMR_SEQ_NUM ASC,MMR_KEY ASC)
)
go

CREATE TABLE dbo.MMR_IND_DIM
(
	MMR_IND_KEY           integer  NOT NULL ,
	PART_A_ENTITLEMENT_IND  char(1)  NULL ,
	PART_B_ENTITLEMENT_IND  char(1)  NULL ,
	HOSPICE_IND           char(1)  NULL ,
	ESRD_IND              char(1)  NULL ,
	AGED_DISABLED_MSP_IND  char(1)  NULL ,
	INSTITUTIONAL_IND     char(1)  NULL ,
	NURSING_HOME_CERT_IND  char(1)  NULL ,
	LONG_TERM_INST_IND    char(1)  NULL ,
--	DEFAULT_IND			char(1)  NULL ,			-- 3/17/2011: Moved to MMR_DIM as DEFAULT_RISK_FACTOR_CD varchar(20) NULL
--	ESRD_MSP_IND          char(1)  NULL ,		-- 3/17/2011: Moved to MMR_DIM as ESRD_MSP_CD varchar(20) NULL
	DE_MINIMIS_IND        char(1)  NULL ,
	FRAILTY_IND          char(1)  NULL ,		-- 3/15/2011: Change from FRAILITY_IND char(1)  NULL
	LAG_IND               char(1)  NULL ,
	EMP_GRP_IND           char(1)  NULL ,
	OUT_AREA_IND          char(1)  NULL ,				-- 3/17/2011: Moved from MMR_DIM
	NEW_BENEFICIARY_MEDICAID_STS_IND  char(1)  NULL ,	-- 3/16/2011: Changed from NEW_MCARE_BENFICRY_IND  char(1)  NULL ; 3/17: Moved from MMR_DIM
	MEDICAID_IND          char(1)  NULL ,				-- 3/17/2011: Moved from MMR_DIM
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  MMR_IND_DIM_PK PRIMARY KEY (MMR_IND_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_MMR_IND_DIM ON dbo.MMR_IND_DIM
(
	PART_A_ENTITLEMENT_IND  ASC,
	PART_B_ENTITLEMENT_IND  ASC,
	HOSPICE_IND           ASC,
	ESRD_IND              ASC,
	AGED_DISABLED_MSP_IND  ASC,
	INSTITUTIONAL_IND     ASC,
	NURSING_HOME_CERT_IND  ASC,
	LONG_TERM_INST_IND    ASC,
	--DEFAULT_IND           ASC,
	--ESRD_MSP_IND          ASC,
	DE_MINIMIS_IND        ASC,
	FRAILTY_IND          ASC,
	LAG_IND               ASC,
	EMP_GRP_IND           ASC,
	OUT_AREA_IND			ASC,
	NEW_BENEFICIARY_MEDICAID_STS_IND	ASC,
	MEDICAID_IND			ASC
)
go

CREATE TABLE dbo.MMR_MEMBER_DIM
(
	MMR_MEMBER_KEY        integer  NOT NULL ,
	HIC_NUM               varchar(20)  NOT NULL ,	-- 3/23/2011: Added to make table more useful and aid lookup
	SURNAME               varchar(20)  NULL ,		-- 2/23/2011: Resized to varchar(20) // only 7 bytes in current MMR file
	FIRST_INIT            char(1)  NULL ,
	SEX_CD                varchar(20)  NULL ,
	BIRTH_DT              datetime  NULL ,
	ORIG_EFF_DT           datetime  NULL ,			-- 3/23/2011: Added (based off earliest Run Date)
	LAST_EFF_DT           datetime  NULL ,			-- 3/23/2011: Renamed from EFF_DT (based off most current or last known Run Date)
	TERM_DT               datetime  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  MMR_MEMBER_DIM_PK PRIMARY KEY (MMR_MEMBER_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_MMR_MEMBER_DIM ON dbo.MMR_MEMBER_DIM
(
	HIC_NUM     ASC
)
go


CREATE TABLE dbo.PLAN_BENEFIT_DIM
(
	PLAN_BENEFIT_KEY      integer  NOT NULL ,
	PLAN_BEN_PKG_CD       varchar(20)  NULL ,
	PLAN_BEN_PKG_DESC     varchar(100)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  PLAN_BENEFIT_DIM_PK PRIMARY KEY (PLAN_BENEFIT_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_PLAN_BENEFIT_DIM ON dbo.PLAN_BENEFIT_DIM
(
	PLAN_BEN_PKG_CD       ASC
)
go

CREATE TABLE dbo.RISK_ADJ_DIM
(
	RISK_ADJ_KEY          integer  NOT NULL ,
	HCC_CD                varchar(20)  NULL ,
	HCC_DESC              varchar(100)  NULL ,
	COEFF_RISK_FACTOR     decimal(4,3)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  RISK_ADJ_DIM_PK PRIMARY KEY (RISK_ADJ_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_RISK_ADJ_DIM ON dbo.RISK_ADJ_DIM
(
	HCC_CD                ASC
)
go

CREATE TABLE dbo.RISK_ADJ_FACT
(
	BILLING_GRP_KEY       integer  NOT NULL ,
	FILE_RUN_DT_KEY       integer  NOT NULL ,
	MEM_KEY               integer  NOT NULL ,
	GRP_SUBGRP_KEY        integer  NOT NULL ,		-- 5/6/2011: Added via link to Member_Dim and Group_Subgrp_Dim
	RISK_ADJ_KEY          integer  NOT NULL ,
	HIC_NUM               varchar(20)  NOT NULL ,
	PRIMARY_COEFF_IND     char(1)  NOT NULL ,
	TRNS_CNT              integer  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  RISK_ADJ_FACT_PK PRIMARY KEY 
	(
		BILLING_GRP_KEY  ASC
		,FILE_RUN_DT_KEY  ASC
		,MEM_KEY  ASC
		,RISK_ADJ_KEY  ASC
		,HIC_NUM  ASC
		--,PRIMARY_COEFF_IND  ASC		--3/30/2011: Dropped from PK
	)
)
go

-- ========================================================

-- Create Indexes:

CREATE INDEX XIF1MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (MEM_KEY ASC)
CREATE INDEX XIF10MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (PLAN_BENEFIT_KEY ASC)
CREATE INDEX XIF2MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (MEDICARE_EVENT_KEY ASC)
CREATE INDEX XIF3MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (EVENT_EFF_DT_KEY ASC)
CREATE INDEX XIF4MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (EVENT_TERM_DT_KEY ASC)
CREATE INDEX XIF5MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (GRP_SUBGRP_KEY ASC)
CREATE INDEX XIF6MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (INPUT_DT_KEY ASC)
CREATE INDEX XIF7MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (SIGNATURE_DT_KEY ASC)
CREATE INDEX XIF8MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (MEDICARE_REGION_KEY ASC)
CREATE INDEX XIF9MEDICARE_EVENT_FACT ON dbo.MEDICARE_EVENT_FACT (BILLING_GRP_KEY ASC)
CREATE INDEX XIF1MMR_FACT ON dbo.MMR_FACT (BILLING_GRP_KEY ASC)
CREATE INDEX XIF10MMR_FACT ON dbo.MMR_FACT (PMTADJ_MSA_END_DT_KEY ASC)
CREATE INDEX XIF11MMR_FACT ON dbo.MMR_FACT (PAYMENT_DT_KEY ASC)		-- Added 3/15/2011
CREATE INDEX XIF12MMR_FACT ON dbo.MMR_FACT (GRP_SUBGRP_KEY ASC)		-- Added 5/6/2011
CREATE INDEX XIF2MMR_FACT ON dbo.MMR_FACT (FILE_RUN_DT_KEY ASC)
CREATE INDEX XIF3MMR_FACT ON dbo.MMR_FACT (MEM_KEY ASC)
CREATE INDEX XIF4MMR_FACT ON dbo.MMR_FACT (MEDICARE_REGION_KEY ASC)
CREATE INDEX XIF5MMR_FACT ON dbo.MMR_FACT (PLAN_BENEFIT_KEY ASC)
CREATE INDEX XIF6MMR_FACT ON dbo.MMR_FACT (MMR_KEY ASC)
CREATE INDEX XIF7MMR_FACT ON dbo.MMR_FACT (MMR_IND_KEY ASC)
CREATE INDEX XIF8MMR_FACT ON dbo.MMR_FACT (MMR_MEMBER_KEY ASC)
CREATE INDEX XIF9MMR_FACT ON dbo.MMR_FACT (PMTADJ_MSA_START_DT_KEY ASC)
CREATE INDEX XIF1RISK_ADJ_FACT ON dbo.RISK_ADJ_FACT (BILLING_GRP_KEY ASC)
CREATE INDEX XIF2RISK_ADJ_FACT ON dbo.RISK_ADJ_FACT (FILE_RUN_DT_KEY ASC)
CREATE INDEX XIF4RISK_ADJ_FACT ON dbo.RISK_ADJ_FACT(RISK_ADJ_KEY ASC)
CREATE INDEX XIF5RISK_ADJ_FACT ON dbo.RISK_ADJ_FACT(MEM_KEY ASC)
CREATE INDEX XIF6RISK_ADJ_FACT ON dbo.RISK_ADJ_FACT(GRP_SUBGRP_KEY ASC)
GO

-- ========================================================

-- Create Foreign Keys:

ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_PBENDIM_FK FOREIGN KEY (PLAN_BENEFIT_KEY) REFERENCES dbo.PLAN_BENEFIT_DIM(PLAN_BENEFIT_KEY)
ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_MEM_FK FOREIGN KEY (MEM_KEY) REFERENCES dbo.MEMBER_DIM(MEM_KEY)
ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_MCAREEVT_FK FOREIGN KEY (MEDICARE_EVENT_KEY) REFERENCES dbo.MEDICARE_EVENT_DIM(MEDICARE_EVENT_KEY)
ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_EVTEFFDT_FK FOREIGN KEY (EVENT_EFF_DT_KEY) REFERENCES dbo.DATE_DIM(DT_KEY)
ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_EVTTRMDT_FK FOREIGN KEY (EVENT_TERM_DT_KEY) REFERENCES dbo.DATE_DIM(DT_KEY)
ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_GRP_FK FOREIGN KEY (GRP_SUBGRP_KEY) REFERENCES dbo.GROUP_SUBGRP_DIM(GRP_SUBGRP_KEY)
ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_INPUTDT_FK FOREIGN KEY (INPUT_DT_KEY) REFERENCES dbo.DATE_DIM(DT_KEY)
ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_SIGDT_FK FOREIGN KEY (SIGNATURE_DT_KEY) REFERENCES dbo.DATE_DIM(DT_KEY)
ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_MCAREREG_FK FOREIGN KEY (MEDICARE_REGION_KEY) REFERENCES dbo.MEDICARE_REGION_DIM(MEDICARE_REGION_KEY)
ALTER TABLE dbo.MEDICARE_EVENT_FACT	ADD CONSTRAINT  MCAREFACT_BILLGRP_FK FOREIGN KEY (BILLING_GRP_KEY) REFERENCES dbo.BILLING_GRP_DIM(BILLING_GRP_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_PAENDDT_FK FOREIGN KEY (PMTADJ_MSA_END_DT_KEY) REFERENCES dbo.DATE_DIM(DT_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_BGRP_FK FOREIGN KEY (BILLING_GRP_KEY) REFERENCES dbo.BILLING_GRP_DIM(BILLING_GRP_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_RUNDT_FK FOREIGN KEY (FILE_RUN_DT_KEY) REFERENCES dbo.DATE_DIM(DT_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_MEM_FK FOREIGN KEY (MEM_KEY) REFERENCES dbo.MEMBER_DIM(MEM_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_REGION_FK FOREIGN KEY (MEDICARE_REGION_KEY) REFERENCES dbo.MEDICARE_REGION_DIM(MEDICARE_REGION_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_PBP_FK FOREIGN KEY (PLAN_BENEFIT_KEY) REFERENCES dbo.PLAN_BENEFIT_DIM(PLAN_BENEFIT_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_MMR_FK FOREIGN KEY (MMR_KEY) REFERENCES dbo.MMR_DIM(MMR_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_MMRIND_FK FOREIGN KEY (MMR_IND_KEY) REFERENCES dbo.MMR_IND_DIM(MMR_IND_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_MMRMEM_FK FOREIGN KEY (MMR_MEMBER_KEY) REFERENCES dbo.MMR_MEMBER_DIM(MMR_MEMBER_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_PASTDT_FK FOREIGN KEY (PMTADJ_MSA_START_DT_KEY) REFERENCES dbo.DATE_DIM(DT_KEY)
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_PYMTDT_FK FOREIGN KEY (PAYMENT_DT_KEY) REFERENCES dbo.DATE_DIM(DT_KEY)		-- Added 3/15/2011
ALTER TABLE dbo.MMR_FACT ADD CONSTRAINT  MMRFACT_GRP_FK FOREIGN KEY (GRP_SUBGRP_KEY) REFERENCES dbo.GROUP_SUBGRP_DIM(GRP_SUBGRP_KEY)		-- Added 5/6/2011
ALTER TABLE dbo.RISK_ADJ_FACT ADD CONSTRAINT  RSKADJFACT_BGRP_FK FOREIGN KEY (BILLING_GRP_KEY) REFERENCES dbo.BILLING_GRP_DIM(BILLING_GRP_KEY)
ALTER TABLE dbo.RISK_ADJ_FACT ADD CONSTRAINT  RSKADJFACT_RUNDT_FK FOREIGN KEY (FILE_RUN_DT_KEY) REFERENCES dbo.DATE_DIM(DT_KEY)
ALTER TABLE dbo.RISK_ADJ_FACT ADD CONSTRAINT  RSKADJFACT_RADJ_FK FOREIGN KEY (RISK_ADJ_KEY) REFERENCES dbo.RISK_ADJ_DIM(RISK_ADJ_KEY)
ALTER TABLE dbo.RISK_ADJ_FACT ADD CONSTRAINT  RSKADJFACT_MEM_FK FOREIGN KEY (MEM_KEY) REFERENCES dbo.MEMBER_DIM(MEM_KEY)
ALTER TABLE dbo.RISK_ADJ_FACT ADD CONSTRAINT  RSKADJFACT_GRP_FK FOREIGN KEY (GRP_SUBGRP_KEY) REFERENCES dbo.GROUP_SUBGRP_DIM(GRP_SUBGRP_KEY)		-- Added 5/6/2011
GO


-- ========================================================

-- Section to enter in default entries in Medicare Dim Tables:

DECLARE
    @v_default_code 		VARCHAR(100),
    @v_default_code_short 	VARCHAR(100),
    @v_default_code_tiny 	VARCHAR(100),
    @v_default_date 		VARCHAR(100),
    @v_default_desc 		VARCHAR(100),
    @v_default_date_key 		VARCHAR(100),
    @v_default_eff_date 	VARCHAR(100),
    @v_default_eff_dt_key 	VARCHAR(100),
    @v_default_int 			VARCHAR(100),
    @v_default_name 		VARCHAR(100),
    @v_default_srckey 		VARCHAR(100),
    @v_default_term_date 	VARCHAR(100),
    @v_default_term_dt_key 	VARCHAR(100)

SELECT @v_default_code = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE'
SELECT @v_default_code_short = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE_SHORT'
SELECT @v_default_code_tiny = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_CODE_TINY'
SELECT @v_default_date = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DATE'
SELECT @v_default_desc = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DESC'
SELECT @v_default_date_key = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_DT_KEY'
SELECT @v_default_eff_date = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_EFF_DATE'
SELECT @v_default_eff_dt_key = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_EFF_DT_KEY'
SELECT @v_default_int = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_INT'
SELECT @v_default_name = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_NAME'
SELECT @v_default_srckey = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_SRCKEY'
SELECT @v_default_term_date = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_TERM_DATE'
SELECT @v_default_term_dt_key = PARAMETER_VALUE FROM SYSTEM_PARAMETER WHERE PARAMETER_NAME = 'DEFAULT_TERM_DT_KEY'

-- BILLING_GRP_DIM:
   IF (SELECT COUNT(*) FROM dbo.BILLING_GRP_DIM WHERE BILLING_GRP_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.BILLING_GRP_DIM
            (BILLING_GRP_KEY,
             BILL_GRP_SRCKEY,
             BILL_GRP_ID,
             BILL_GRP_NAME,
             CLIENT_ID,
             CLIENT_NAME,
             ADDR_LN_1,
             ADDR_LN_2,
             ADDR_LN_3,
             CITY_NAME,
             STATE_CD,
             POSTAL_CD,
             COUNTY_NAME,
             COUNTRY_CD,
             PHONE_NUM,
             PHONE_EXT,
             FAX_NUM,
             FAX_EXT,
             EMAIL_ADDR,
             BILL_GRP_TYPE_CD,
             BILL_GRP_TYPE_DESC,
             BILL_GRP_STS_CD,
             BILL_GRP_STS_DESC,
             BILL_GRP_EFF_DT,
             BILL_GRP_TERM_DT,
             TERM_REAS_CD,
             TERM_REAS_DESC,
             BILL_GRP_RNSTMT_DT,
             BILL_GRP_CONV_DT,
             LIMIT_ADJ_MONTH,
             BILL_GRP_LANG_CD,
             BILL_GRP_LANG_DESC,
             EXT_ADDR_IND,
             MEDICARE_CONTRACT_IND,
             BILL_GRP_EIN,
             ERISA_PLAN_YR,
             SPLIT_BILL_IND,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              @v_default_srckey,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              @v_default_date,
              @v_default_date,
              '',
              '',
              @v_default_date,
              @v_default_date,
              0,
              '',
              '',
              '',
              '',
              '',
              0,
              '',
              0,
              0)
	END

-- 3/24/2011 // JEP - Not using:  Set and Check Load Error Code
      --SELECT @lnError = @@ERROR
      --IF @lnError > 0 
      --BEGIN
      --   RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for BILLING_GRP_DIM.', 16, 1, @lnError)
      --   RETURN -1
      --END


-- MEDICARE_EVENT_KEY:
   IF (SELECT COUNT(*) FROM dbo.MEDICARE_EVENT_DIM WHERE MEDICARE_EVENT_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MEDICARE_EVENT_DIM
            (MEDICARE_EVENT_KEY,
             MEDICARE_EVENT_CD,
             MEDICARE_EVENT_DESC,
             ELECTION_TYPE_CD,
             ELECTION_TYPE_DESC,
             RISK_ADJ_FACTOR_TYPE_CD,
             RISK_ADJ_FACTOR_TYPE_DESC,
             PREM_WITHHOLD_OPT_CD,
             PREM_WITHHOLD_OPT_DESC,
             PRIOR_COMRCL_OVER_RIDE_CD,
             PRIOR_COMRCL_OVER_RIDE_DESC,
             ENROLLMENT_SRC_CD,
             ENROLLMENT_SRC_DESC,
             RX_GROUP_CD,
             RX_GROUP_DESC,
             RX_BIN_CD,
             RX_BIN_DESC,
             RX_PCN_CD,
             RX_PCN_DESC,
             RX_COB_IND,
             RX_COB_BIN_CD,
             RX_COB_BIN_DESC,
             RX_COB_PCN_CD,
             RX_COB_PCN_DESC,
             SUBSIDY_LVL_CD,
             SUBSIDY_LVL_DESC,
             COPAY_CAT_CD,
             COPAY_CAT_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              0,
              0)
	END


-- MEDICARE_REGION_DIM:
   IF (SELECT COUNT(*) FROM dbo.MEDICARE_REGION_DIM WHERE MEDICARE_REGION_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MEDICARE_REGION_DIM
            (MEDICARE_REGION_KEY,
             MEDICARE_STATE_CD,
             MEDICARE_STATE_DESC,
             MEDICARE_STATE_POSTAL_CD,
             MEDICARE_COUNTY_CD,
             MEDICARE_COUNTY_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              0,
              0)
	END


-- MMR_DIM:
   IF (SELECT COUNT(*) FROM dbo.MMR_DIM WHERE MMR_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MMR_DIM
            (MMR_KEY,
             AGE_GRP_CD,
             AGE_GRP_DESC,
             PIP_DCG_CD,
             ADJ_RSN_CD,
             ADJ_RSN_DESC,
             CURR_MEDICAID_STS_CD,
             CURR_MEDICAID_STS_DESC,
             RISK_ADJUSTER_AGE_GRP_CD,
             RISK_ADJUSTER_AGE_GRP_DESC,
             RACE_CD,
             RACE_DESC,
             RISK_ADJ_FACTOR_TYPE_CD,
             RISK_ADJ_FACTOR_TYPE_DESC,
             ORIG_RSN_ENTITLEMENT_CD,
             ORIG_RSN_ENTITLEMENT_DESC,
             ENROLLMENT_SRC_CD,
             ENROLLMENT_SRC_DESC,
             PART_D_LOW_INC_CD,
             PART_D_LOW_INC_DESC,
             PART_D_LTERM_INST_CD,
             PART_D_LTERM_INST_DESC,
             MEMBERSHIP_STS_CD,
             MEMBERSHIP_STS_DESC,
             MEDICAID_DUAL_STS_CD,
             MEDICAID_DUAL_STS_DESC,
             PART_D_RISK_ADJ_FACTOR_TYPE_CD,
             PART_D_RISK_ADJ_FACTOR_TYPE_DESC,
             PART_D_RISK_FACTOR_TYPE_CD,
             PART_D_RISK_FACTOR_TYPE_DESC,
             DEFAULT_RISK_FACTOR_CD,
             DEFAULT_RISK_FACTOR_DESC,
             ESRD_MSP_CD,
             ESRD_MSP_DESC,
             BENEFICIARY_DUAL_PART_D_ENROLL_STS_CD,
             BENEFICIARY_DUAL_PART_D_ENROLL_STS_DESC,
             AK_MMR_DIM,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              0,
              0,
              0)
	END


-- MMR_IND_DIM:
   IF (SELECT COUNT(*) FROM dbo.MMR_IND_DIM WHERE MMR_IND_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MMR_IND_DIM
            (MMR_IND_KEY,
             PART_A_ENTITLEMENT_IND,
             PART_B_ENTITLEMENT_IND,
             HOSPICE_IND,
             ESRD_IND,
             AGED_DISABLED_MSP_IND,
             INSTITUTIONAL_IND,
             NURSING_HOME_CERT_IND,
             LONG_TERM_INST_IND,
             DE_MINIMIS_IND,
             FRAILTY_IND,
             LAG_IND,
             EMP_GRP_IND,
             OUT_AREA_IND,
             NEW_BENEFICIARY_MEDICAID_STS_IND,
             MEDICAID_IND,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              0,
              0)
	END


-- MMR_MEMBER_DIM:
   IF (SELECT COUNT(*) FROM dbo.MMR_MEMBER_DIM WHERE MMR_MEMBER_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.MMR_MEMBER_DIM
            (MMR_MEMBER_KEY,
             HIC_NUM,
             SURNAME,
             FIRST_INIT,
             SEX_CD,
             BIRTH_DT,
             ORIG_EFF_DT,
             LAST_EFF_DT,
             TERM_DT,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              @v_default_date,
              @v_default_date,
              @v_default_date,
              @v_default_date,
              0,
              0)
	END


-- PLAN_BENEFIT_DIM:
   IF (SELECT COUNT(*) FROM dbo.PLAN_BENEFIT_DIM WHERE PLAN_BENEFIT_KEY = 0) = 0
   BEGIN
      INSERT INTO dbo.PLAN_BENEFIT_DIM
            (PLAN_BENEFIT_KEY,
             PLAN_BEN_PKG_CD,
             PLAN_BEN_PKG_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              0,
              0)
	END

-- RISK_ADJ_DIM:
   IF (SELECT COUNT(*) FROM dbo.RISK_ADJ_DIM WHERE RISK_ADJ_KEY = 0) = 0 --Print 'yes' Else Print 'no'
   BEGIN
      INSERT INTO dbo.RISK_ADJ_DIM
            (RISK_ADJ_KEY,
             HCC_CD,
             HCC_DESC,
             COEFF_RISK_FACTOR,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,'','',0.0,0,0)
	END


-- ========================================================
