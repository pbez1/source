
CREATE TABLE hpxradmin.BILLING_GRP_DIM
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



CREATE  UNIQUE INDEX AK_BILLING_GRP_DIM ON hpxradmin.BILLING_GRP_DIM
(
	BILL_GRP_SRCKEY       ASC
)
go



CREATE  UNIQUE INDEX AK2_2BILLING_GRP_DIM ON hpxradmin.BILLING_GRP_DIM
(
	BILL_GRP_ID           ASC
)
go


CREATE TABLE hpxradmin.MEDICARE_EVENT_DIM
(
	MEDICARE_EVENT_KEY    integer  NOT NULL ,
	MEDICARE_EVENT_CD     varchar(20)  NULL ,
	MEDICARE_EVENT_DESC   varchar(100)  NULL ,
	ELECTION_TYPE_CD      varchar(20)  NULL ,
	ELECTION_TYPE_DESC    varchar(100)  NULL ,
	RSKADJ_FACTOR_TYPE_CD  varchar(20)  NULL ,
	RSKADJ_FACTOR_TYPE_DESC  varchar(100)  NULL ,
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



CREATE  UNIQUE INDEX AK_MEDICARE_EVENT_DIM ON hpxradmin.MEDICARE_EVENT_DIM
(
	MEDICARE_EVENT_CD     ASC,
	ELECTION_TYPE_CD      ASC,
	RSKADJ_FACTOR_TYPE_CD  ASC,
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



CREATE TABLE hpxradmin.MEDICARE_EVENT_FACT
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
	LINCOME_SBSDY_AMT     money  NULL ,
	LATE_ENROL_PENALTY_AMT  money  NULL ,
	LATE_ENROL_PENALTY_WAIV_AMT  money  NULL ,
	LATE_ENROL_PENALTY_LINCOME_AMT  money  NULL ,
	SEGMENT_ID            varchar(20)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  MEDICARE_EVENT_FACT_PK PRIMARY KEY (MEM_KEY  ASC,MEDICARE_EVENT_KEY  ASC,EVENT_EFF_DT_KEY  ASC)
)
go



CREATE TABLE hpxradmin.MEDICARE_REGION_DIM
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



CREATE  UNIQUE INDEX AK_MCARE_REGION_DIM ON hpxradmin.MEDICARE_REGION_DIM
(
	MEDICARE_STATE_CD     ASC,
	MEDICARE_COUNTY_CD    ASC
)
go



CREATE TABLE hpxradmin.MMR_DIM
(
	MMR_KEY               integer  NOT NULL ,
	AGE_GRP_CD            varchar(20)  NULL ,
	AGE_GRP_DESC          varchar(100)  NULL ,
	OUT_AREA_IND          char(1)  NULL ,
	NEW_MCARE_BENFICRY_IND  char(1)  NULL ,
	MEDICAID_IND          char(1)  NULL ,
	PIP_DCG_CD            varchar(20)  NULL ,
	ADJ_RSN_CD            varchar(20)  NULL ,
	ADJ_RSN_DESC          varchar(100)  NULL ,
	CURR_MEDICAID_STS_CD  varchar(20)  NULL ,
	CURR_MEDICAID_STS_DESC  varchar(100)  NULL ,
	RISK_ADJUSTER_AGE_GRP_CD  varchar(20)  NULL ,
	RISK_ADJUSTER_AGE_GRP_DESC  varchar(100)  NULL ,
	RACE_CD               varchar(20)  NULL ,
	RACE_DESC             varchar(100)  NULL ,
	RA_FACTOR_TYPE_CD     varchar(20)  NULL ,
	RA_FACTOR_TYPE_DESC   varchar(100)  NULL ,
	ORIG_RSN_ENTITLEMENT_CD  varchar(20)  NULL ,
	ORIG_RSN_ENTITLEMENT_DESC  varchar(100)  NULL ,
	ENRLMT_SRC_CD         varchar(20)  NULL ,
	ENRLMT_SRC_DESC       varchar(100)  NULL ,
	PART_D_LOW_INC_CD     varchar(20)  NULL ,
	PART_D_LOW_INC_DESC   varchar(100)  NULL ,
	PART_D_LTERM_INST_CD  varchar(20)  NULL ,
	PART_D_LTERM_INST_DESC  varchar(100)  NULL ,
	MEMBERSHIP_STS_CD     varchar(20)  NULL ,
	MEMBERSHIP_STS_DESC   varchar(100)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NULL ,
	CONSTRAINT  MMR_DIM_PK PRIMARY KEY (MMR_KEY  ASC)
)
go



CREATE  UNIQUE INDEX AK_MMR_DIM ON hpxradmin.MMR_DIM
(
	AGE_GRP_CD            ASC,
	OUT_AREA_IND          ASC,
	NEW_MCARE_BENFICRY_IND  ASC,
	MEDICAID_IND          ASC,
	PIP_DCG_CD            ASC,
	ADJ_RSN_CD            ASC,
	CURR_MEDICAID_STS_CD  ASC,
	RISK_ADJUSTER_AGE_GRP_CD  ASC,
	RACE_CD               ASC,
	RA_FACTOR_TYPE_CD     ASC,
	ORIG_RSN_ENTITLEMENT_CD  ASC,
	ENRLMT_SRC_CD         ASC,
	PART_D_LOW_INC_CD     ASC,
	PART_D_LTERM_INST_CD  ASC,
	MEMBERSHIP_STS_CD     ASC
)
go



CREATE TABLE hpxradmin.MMR_FACT
(
	BILLING_GRP_KEY       integer  NOT NULL ,
	FILE_RUN_DT_KEY       integer  NOT NULL ,
	MEM_KEY               integer  NOT NULL ,
	HIC_NUM               varchar(20)  NOT NULL ,
	PAYMENT_DT            varchar(20)  NOT NULL ,
	MMR_SEQ_NUM           integer  NOT NULL ,
	MEDICARE_REGION_KEY   integer  NOT NULL ,
	PLAN_BENEFIT_KEY      integer  NOT NULL ,
	MMR_KEY               integer  NOT NULL ,
	MMR_IND_KEY           integer  NOT NULL ,
	MMR_MEMBER_KEY        integer  NOT NULL ,
	PMTADJ_MSA_START_DT_KEY  integer  NOT NULL ,
	PMTADJ_MSA_END_DT_KEY  integer  NOT NULL ,
	RISK_AD_FACTOR_A      varchar(20)  NULL ,
	RISK_AD_FACTOR_B      varchar(20)  NULL ,
	NUM_PMTADJ_MONTH_PART_A  integer  NULL ,
	NUM_PMTADJ_MONTH_PART_B  integer  NULL ,
	DEMO_PMTADJ_RATE_A_AMT  money  NULL ,
	DEMO_PMTADJ_RATE_B_AMT  money  NULL ,
	RISKADJ_PMTADJ_RATE_A_AMT  money  NULL ,
	RISKADJ_PMTADJ_RATE_B_AMT  money  NULL ,
	LIS_PREM_SBSDY_AMT    money  NULL ,
	MSA_PART_A_DEPREC_AMT  money  NULL ,
	MSA_PART_B_DEPREC_AMT  money  NULL ,
	MSA_DEPREC_MONTH      integer  NULL ,
	PREV_DISABLE_RATIO    varchar(20)  NULL ,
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
	PART_D_RA_FACTOR      varchar(20)  NULL ,
	PART_D_LOWINC_MULTIPLIER  varchar(20)  NULL ,
	PART_D_LT_INST_MULTIPLIER  varchar(20)  NULL ,
	REBATE_PART_D_BASPREM_RED_AMT  money  NULL ,
	PART_D_BASPREM_AMT    money  NULL ,
	PART_D_DIR_SBSDY_PMT_AMT  money  NULL ,
	REINS_SBSDY_AMT       money  NULL ,
	LINC_SBSDY_COSTSHARE_AMT  money  NULL ,
	TOTAL_PART_D_PMT_AMT  money  NULL ,
	NUM_PMTADJ_MONTH_PART_D  integer  NULL ,
	PACE_PREM_ADDON_AMT   money  NULL ,
	PACE_COSTSHAR_ADDON_AMT  money  NULL ,
	MEM_MONTH_PMTADJ_MTHD  integer  NULL ,
	ENROL_STS_CNT         integer  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  MMR_FACT_PK PRIMARY KEY (BILLING_GRP_KEY  ASC,FILE_RUN_DT_KEY  ASC,MEM_KEY  ASC,HIC_NUM  ASC,PAYMENT_DT  ASC,MMR_SEQ_NUM  ASC)
)
go



CREATE TABLE hpxradmin.MMR_IND_DIM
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
	DEFAULT_IND           char(1)  NULL ,
	ESRD_MSP_IND          char(1)  NULL ,
	DE_MINIMIS_IND        char(1)  NULL ,
	FRAILITY_IND          char(1)  NULL ,
	LAG_IND               char(1)  NULL ,
	EMP_GRP_IND           char(1)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  MMR_IND_DIM_PK PRIMARY KEY (MMR_IND_KEY  ASC)
)
go



CREATE  UNIQUE INDEX AK_MMR_IND_DIM ON hpxradmin.MMR_IND_DIM
(
	PART_A_ENTITLEMENT_IND  ASC,
	PART_B_ENTITLEMENT_IND  ASC,
	HOSPICE_IND           ASC,
	ESRD_IND              ASC,
	AGED_DISABLED_MSP_IND  ASC,
	INSTITUTIONAL_IND     ASC,
	NURSING_HOME_CERT_IND  ASC,
	LONG_TERM_INST_IND    ASC,
	DEFAULT_IND           ASC,
	ESRD_MSP_IND          ASC,
	DE_MINIMIS_IND        ASC,
	FRAILITY_IND          ASC,
	LAG_IND               ASC,
	EMP_GRP_IND           ASC
)
go



CREATE TABLE hpxradmin.MMR_MEMBER_DIM
(
	MMR_MEMBER_KEY        integer  NOT NULL ,
	SURNAME               varchar(50)  NULL ,
	FIRST_INIT            char(1)  NULL ,
	SEX_CD                varchar(20)  NULL ,
	BIRTH_DT              datetime  NULL ,
	EFF_DT                datetime  NULL ,
	TERM_DT               datetime  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  MMR_MEMBER_DIM_PK PRIMARY KEY (MMR_MEMBER_KEY  ASC)
)
go



CREATE TABLE hpxradmin.PLAN_BENEFIT_DIM
(
	PLAN_BENEFIT_KEY      integer  NOT NULL ,
	PLAN_BEN_PKG_CD       varchar(20)  NULL ,
	PLAN_BEN_PKG_DESC     varchar(100)  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  PLAN_BENEFIT_DIM_PK PRIMARY KEY (PLAN_BENEFIT_KEY  ASC)
)
go



CREATE  UNIQUE INDEX AK_PLAN_BENEFIT_DIM ON hpxradmin.PLAN_BENEFIT_DIM
(
	PLAN_BEN_PKG_CD       ASC
)
go



CREATE TABLE hpxradmin.RISK_ADJ_DIM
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



CREATE  UNIQUE INDEX AK_RISK_ADJ_DIM ON hpxradmin.RISK_ADJ_DIM
(
	HCC_CD                ASC
)
go



CREATE TABLE hpxradmin.RISK_ADJ_FACT
(
	BILLING_GRP_KEY       integer  NOT NULL ,
	FILE_RUN_DT_KEY       integer  NOT NULL ,
	MEM_KEY               integer  NOT NULL ,
	RISK_ADJ_KEY          integer  NOT NULL ,
	HIC_NUM               varchar(20)  NOT NULL ,
	PRIMARY_COEFF_IND     char(1)  NOT NULL ,
	TRNS_CNT              integer  NULL ,
	INS_AUDIT_KEY         integer  NOT NULL ,
	UPD_AUDIT_KEY         integer  NOT NULL ,
	CONSTRAINT  RISK_ADJ_FACT_PK PRIMARY KEY (BILLING_GRP_KEY  ASC,FILE_RUN_DT_KEY  ASC,MEM_KEY  ASC,RISK_ADJ_KEY  ASC,HIC_NUM  ASC,PRIMARY_COEFF_IND  ASC)
)
go
