-- ===========================================================================================================
-- Name: HPXR_Stage_TABLES.SQL
-- Auth: Stefan Estus (TriZetto)
-- Date: 10/10/2006
-- Desc: Basic DDL to create the HPXR staging tables.
--       Needs to be run by the user stage.
-- Mods:
-- Auth:        Date:       Desc:
-- Estus        10/10/2006  Creation - claim tables only.
-- Estus        11/20/2006  Added CDS_MDTL_MEMB_DTL.
-- Estus		12/18/2006	Added WRK_DISALLOW_ITEM_XWALK.
-- Frueh		04/17/2007  Added WRK_CLM_HDR_DENY_IND.
-- Pilsworth	04/16/2008	Added CMC_SESE_SERVICE
-- Pilsworth	05/21/2008	Added Facets CLDH
-- Pilsworth	06/11/2008	Added Facets PMFA
-- Pilsworth	03/13/2009	Made changes for Facets 4.5 upgrade
-- Pilsworth	07/30/2009	Added PSE related tables ClaimAdminFeeDetail and AdminFeeParm
-- Pilsworth	08/04/2009	Added stage.CAPITATION_FACT_LKP_ELIG
-- Pilsworth	08/05/2009	Deleted the PK for MDTL (CDSX_MDTL_PRIMARY)
-- Pilsworth	08/07/2009	CREATE INDEX IX_MDTL_LASTRUNDATE ON stage.CDS_MDTL_MEMB_DTL (LAST_RUN_DATE ASC)
-- Pilsworth	08/12/2009	Added stage.ClaimRx
-- Pilsworth	08/20/2009	Added stage.CMC_CLST_STATUS and stage.CMC_CSTK_TASK
-- Pilsworth	10/05/2009	Updated stage.ClaimRx (added new fields per CCS 431)
-- Pilsworth	02/09/2010	Added stage.AdminFee; Commented out stage.AdminFeeParm
-- Pilsworth	02/24/2010	Added stage.VALIDATION_CLAIM
-- Pilsworth	02/25/2010	Added stage.AdminFeeDetail
-- Pilsworth	03/27/2010	Commented out stage.AdminFeeParm
-- Pilsworth	04/14/2010	Added stage.CMC_CDMD_LI_DISALL
-- Pilsworth	06/07/2010	Added stage tables - CDC_COSS_COSM and CDC_CODE_COSM
--							Added stage.CMC_CDOR_LI_OVR
--							Added stage.CMC_CLOR_CL_OVR
-- Pilsworth	07/07/2010	Modified Stage Tables - CDDL/CDML/CLDH/CLHP/CLMD/CLMI
-- Pilsworth	08/02/2010	Added new stage tables CDDO for claim_override
-- Pilsworth	09/10/2010	Added stage table stage.CDS_PYIN_PAYEE_IND
-- Pilsworth	09/21/2010	Added new field stage.ClaimAdminFeeDetail.COBClaimInd
-- Pilsworth	09/23/2010	Added new table: stage.CAREMARK_NDC_AHFS, Added PK
-- Pilsworth	11/15/2010	Added new field DRUG_CLASS_DESC to stage.CAREMARK_NDC_AHFS
-- Pilsworth	03/04/2011	Widened ClaimRx.RxNumber to varchar(15)
-- Pilsworth	03/04/2011	Added new table stage.CMC_BLSB_SB_DETAIL
-- Pilsworth	04/05/2011	Added Medicare stage tables
--								stage.CMS_HCCMODD
--								stage.CMS_HCCMODD_SUMMARY
--								stage.CMS_MMR
-- Pilsworth	05/05/2011	Added new field - stage.CMC_BLSB_SB_DETAIL.BLSB_NEW_INVOICE_DTM datetime
--							 * Defaults to BLSB_INVOICE_DTM at load time and is then updated post ETL
-- Pilsworth	05/05/2011	Added new field - stage.CMC_BLSB_SB_DETAIL.BLSB_HASH_KEY varchar(32)
--							 * Set during record insert via Informatica
-- Pilsworth	07/07/2011	Added new field stage.ClaimRx.ProcessStatus
-- Pilsworth	11/02/2011	Added 4 new fields to stage.CMS_MMR for Oct2011 schema changes from CMS
-- Pilsworth	02/28/2011	Added HUM_EMAIL_DT to stage.ZZ_WORKING_HUM_EMAIL
-- Pilsworth	06/21/2012	Added stage.AA_CMC_SBAD_ADDR_HISTORICAL
-- ===========================================================================================================


--IF OBJECT_ID('stage.CMS_MMR') IS NOT NULL DROP TABLE stage.CMS_MMR
--IF OBJECT_ID('stage.CMS_HCCMODD') IS NOT NULL DROP TABLE stage.CMS_HCCMODD
--IF OBJECT_ID('stage.CMS_HCCMODD_SUMMARY') IS NOT NULL DROP TABLE stage.CMS_HCCMODD_SUMMARY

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


--IF OBJECT_ID('stage.CMC_BLSB_SB_DETAIL') IS NOT NULL
--DROP TABLE stage.CMC_BLSB_SB_DETAIL
--GO
CREATE TABLE stage.CMC_BLSB_SB_DETAIL
(
	BLEI_CK int NOT NULL,
	BLBL_DUE_DT datetime NOT NULL,
	CSPI_ID char(8) NOT NULL,
	PDPD_ID char(8) NOT NULL,
	PDBL_ID char(4) NOT NULL,
	BLSB_COV_DUE_DT datetime NOT NULL,
	BLSB_COV_FROM_DT datetime NOT NULL,
	BLSB_PREM_TYPE char(1) NOT NULL,
	SBSB_CK int NOT NULL,
	MEME_CK int NOT NULL,
	BLSB_CREATE_DTM datetime NOT NULL,
	BLSB_COV_THRU_DT datetime NOT NULL,
	BLEI_BILL_LEVEL char(1) NOT NULL,
	SGSG_CK int NOT NULL,
	BLSB_DISP_CD char(1) NOT NULL,
	BLSB_RESOLVE_IND char(1) NOT NULL,
	BLSB_INVOICE_DTM datetime NOT NULL,
	BLSB_PREM_IND char(1) NOT NULL,
	BLSB_MODE smallint NOT NULL,
	BLSB_LVS_SB smallint NOT NULL,
	BLSB_LVS_DEP smallint NOT NULL,
	BLSB_VOL money NOT NULL,
	BLSB_PREM_SB money NOT NULL,
	BLSB_PREM_DEP money NOT NULL,
	BLSB_LOAD_AMT_SB money NOT NULL,
	BLSB_LOAD_AMT_DEP money NOT NULL,
	BLSB_CONV_PREM_SB money NOT NULL,
	BLSB_CONV_PREM_DEP money NOT NULL,
	BLSB_ANNL_PREM_SB money NOT NULL,
	BLSB_ANNL_PREM_DEP money NOT NULL,
	BLSB_LIAB_LMT_SB money NOT NULL,
	BLSB_LIAB_LMT_DEP money NOT NULL,
	BLSB_COL_STRUCT char(1) NOT NULL,
	BLSB_COUNT_1 smallint NOT NULL,
	BLSB_COUNT_2 smallint NOT NULL,
	BLSB_COUNT_3 smallint NOT NULL,
	BLSB_COUNT_4 smallint NOT NULL,
	BLSB_COUNT_5 smallint NOT NULL,
	BLSB_COUNT_6 smallint NOT NULL,
	BLSB_BONW_ROW_IND char(1) NOT NULL,
	MCRE_CRCR_ID char(9) NOT NULL,
	CSCS_ID char(4) NOT NULL,
	BLSB_FI char(1) NOT NULL,
	BLSB_RT_ST char(2) NOT NULL,
	BLSB_RT_CNTY char(3) NOT NULL,
	BLSB_RT_AREA char(8) NOT NULL,
	BLSB_RT_SIC char(8) NOT NULL,
	PDBL_TYPE char(1) NOT NULL,
	BLSB_MR_ENTL_CD char(1) NOT NULL,
	PDPD_CAP_POP_LVL char(1) NOT NULL,
	PDBC_PFX char(4) NOT NULL,
	BLSB_LOCK_TOKEN smallint NOT NULL,
	HPXR_LOAD_DT datetime NOT NULL,
	FACETS_DELETE_IND char(1) NOT NULL,
	FACETS_DELETE_DT datetime NULL,
	BLSB_NEW_INVOICE_DTM datetime NULL,
	BLSB_HASH_KEY varchar(32) NULL,
	CONSTRAINT CMCX_BLSB_PRIMARY PRIMARY KEY CLUSTERED 
		(
			BLEI_CK ASC,
			BLBL_DUE_DT ASC,
			CSPI_ID ASC,
			PDPD_ID ASC,
			PDBL_ID ASC,
			BLSB_COV_DUE_DT ASC,
			BLSB_COV_FROM_DT ASC,
			BLSB_PREM_TYPE ASC,
			SBSB_CK ASC,
			MEME_CK ASC,
			BLSB_CREATE_DTM ASC
		)
)
GO


-- stage.CAREMARK_NDC_AHFS
--DROP TABLE stage.CAREMARK_NDC_AHFS
CREATE TABLE stage.CAREMARK_NDC_AHFS
(
--NDC	Text	11
	NDC_CODE varchar(20) NOT NULL
--drug_name	Text	50
	,NDC_DESC varchar(100) NULL
--generic_brand	Text	1
	,BRAND_GENERIC char(1) NULL
--AHFS_code	Text	6
	,AHFS_CD varchar(10) NULL
--AHFS_name	Text	50
	,AHFS_DESC varchar(100) NULL
--GC3_code	Text	10
	,GENERIC_CLASS_CD varchar(10) NULL
--GC3_name	Text	50
	,GENERIC_CLASS_DESC varchar(100) NULL
--GCN	Text	5
	,GENERIC_CLASS varchar(10) NULL
--USC_cd	Text	5
	,USC_CD varchar(10) NULL
--USC_desc	Text	50
	,USC_DESC varchar(100) NULL
--G_ther_class_cd	Text	10
	,GENERIC_THERAPY_CD varchar(10) NULL
--G_ther_class_desc	Text	50
	,GENERIC_THERAPY_DESC varchar(100) NULL
--S_ther_class_cd	Text	2
	,SPECIFIC_THERAPY_CD varchar(10) NULL
--S_ther_class_desc	Text	50
	,SPECIFIC_THERAPY_DESC varchar(100) NULL
--drug_st_unit_desc	Text	20
	,DRUG_STD_UNIT_DESC varchar(100) NULL
--j_level Text 50				-- !!New Field added 11/12/2010 by AUA/Patrick
	,DRUG_CLASS_DESC varchar(100) NULL
	,LOAD_DT datetime NULL
	,CONSTRAINT PK_CAREMARK_NDC_AHFS PRIMARY KEY 
		(
			NDC_CODE
		)
)
GO


-- stage.CDS_PYIN_PAYEE_IND
--DROP stage.CDS_PYIN_PAYEE_IND
CREATE TABLE [stage].[CDS_PYIN_PAYEE_IND]
(
	[CKPY_REF_ID] [char](16) NOT NULL,
	[PYIN_PAY_DT] [datetime] NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[CRME_PAYEE_PR_ID] [char](12) NOT NULL,
	[CRBD_BAT_ID] [char](8) NOT NULL,
	[CRME_CR_PR_TYPE] [char](1) NOT NULL,
	[CRME_PYMT_METH_IND] [char](1) NOT NULL,
	[CRME_CR_PR_ID] [char](12) NOT NULL,
	[PYIN_CR_NAME] [char](50) NOT NULL,
	[PYIN_CR_MCTR_TYPE] [char](4) NOT NULL,
	[PYIN_CR_MCTR_SPEC] [char](4) NOT NULL,
	[PYIN_CR_ADDR1] [char](40) NOT NULL,
	[PYIN_CR_ADDR2] [char](40) NOT NULL,
	[PYIN_CR_ADDR3] [char](40) NOT NULL,
	[PYIN_CR_CITY] [char](19) NOT NULL,
	[PYIN_CR_STATE] [char](2) NOT NULL,
	[PYIN_CR_ZIP] [char](11) NOT NULL,
	[PYIN_CR_COUNTY] [char](20) NOT NULL,
	[PYIN_CR_CTRY_CD] [char](4) NOT NULL,
	[PYIN_CR_PHONE] [char](20) NOT NULL,
	[PYIN_CR_PHON_EXT] [char](4) NOT NULL,
	[PYIN_CR_FAX] [char](20) NOT NULL,
	[PYIN_CR_FAX_EXT] [char](4) NOT NULL,
	[PYIN_CR_EMAIL] [char](40) NOT NULL,
	[PYIN_PY_NAME] [char](50) NOT NULL,
	[PYIN_PY_MCTR_TYPE] [char](4) NOT NULL,
	[PYIN_PY_MCTR_SPEC] [char](4) NOT NULL,
	[PYIN_PY_ADDR1] [char](40) NOT NULL,
	[PYIN_PY_ADDR2] [char](40) NOT NULL,
	[PYIN_PY_ADDR3] [char](40) NOT NULL,
	[PYIN_PY_CITY] [char](19) NOT NULL,
	[PYIN_PY_STATE] [char](2) NOT NULL,
	[PYIN_PY_ZIP] [char](11) NOT NULL,
	[PYIN_PY_COUNTY] [char](20) NOT NULL,
	[PYIN_PY_CTRY_CD] [char](4) NOT NULL,
	[PYIN_PY_PHONE] [char](20) NOT NULL,
	[PYIN_PY_PHON_EXT] [char](4) NOT NULL,
	[PYIN_PY_FAX] [char](20) NOT NULL,
	[PYIN_PY_FAX_EXT] [char](4) NOT NULL,
	[PYIN_PY_EMAIL] [char](40) NOT NULL,
	[CRPR_CURR_AMT] [money] NOT NULL,
	[CRPR_AUTO_ADJ_AMT] [money] NOT NULL,
	[CRPR_MAN_ADJ_AMT] [money] NOT NULL,
	[CRPR_CLM_RED_AMT] [money] NOT NULL,
	[CRPR_NET_AMT] [money] NOT NULL,
	[CRPR_CURR_ME_M] [money] NOT NULL,
	[CRPR_AUTO_ADJ_ME_M] [money] NOT NULL,
	[CRPR_MAN_ADJ_ME_M] [money] NOT NULL,
	[CRPR_MEMBERS] [int] NOT NULL,
	[LOBD_NAME] [char](50) NOT NULL,
	[BPID_TYPE] [char](4) NOT NULL,
	[PYIN_CR_PR_NPI] [char](10) NOT NULL,
	[PYIN_PAYEE_PR_NPI] [char](10) NOT NULL,
	[PYIN_LOCK_TOKEN] [smallint] NOT NULL,
 CONSTRAINT [CDSX_PYIN_PRIMARY] PRIMARY KEY NONCLUSTERED 
	(
		[CKPY_REF_ID] ASC,
		[PYIN_PAY_DT] ASC,
		[LOBD_ID] ASC,
		[CRME_PAYEE_PR_ID] ASC,
		[CRBD_BAT_ID] ASC,
		[CRME_CR_PR_TYPE] ASC,
		[CRME_PYMT_METH_IND] ASC,
		[CRME_CR_PR_ID] ASC
	)
)
GO


-- [stage].[CMC_CDDO_DNLI_OVR]
-- DROP TABLE [stage].[CMC_CDDO_DNLI_OVR]
CREATE TABLE [stage].[CMC_CDDO_DNLI_OVR]
(
	[CLCL_ID] [char](12) NOT NULL,
	[CDDL_SEQ_NO] [smallint] NOT NULL,
	[CDDO_OR_ID] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CDDO_OR_AMT] [money] NOT NULL,
	[CDDO_OR_VALUE] [varchar](30) NOT NULL,
	[CDDO_OR_DT] [datetime] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[CDDO_OR_USID] [char](10) NOT NULL,
	[CDDO_AUTO_GEN] [char](1) NOT NULL,
	[CDDO_LOCK_TOKEN] [smallint] NOT NULL
) 
GO


-- [stage].[CMC_CDOR_LI_OVR]
-- DROP TABLE [stage].[CMC_CDOR_LI_OVR]
CREATE TABLE [stage].[CMC_CDOR_LI_OVR](
	[CLCL_ID] [char](12) NOT NULL,
	[CDML_SEQ_NO] [smallint] NOT NULL,
	[CDOR_OR_ID] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CDOR_OR_AMT] [money] NOT NULL,
	[CDOR_OR_VALUE] [varchar](30) NOT NULL,
	[CDOR_OR_DT] [datetime] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[CDOR_OR_USID] [char](10) NOT NULL,
	[CDOR_AUTO_GEN] [char](1) NOT NULL,
	[CDOR_LOCK_TOKEN] [smallint] NOT NULL
) 
GO


-- [stage].[CMC_CLOR_CL_OVR]
--DROP TABLE [stage].[CMC_CLOR_CL_OVR]
CREATE TABLE [stage].[CMC_CLOR_CL_OVR](
	[CLCL_ID] [char](12) NOT NULL,
	[CLOR_OR_ID] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLOR_OR_AMOUNT] [money] NOT NULL,
	[CLOR_OR_VALUE] [varchar](30) NOT NULL,
	[CLOR_OR_DT] [datetime] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[CLOR_OR_USID] [char](10) NOT NULL,
	[CLOR_AUTO_GEN] [char](1) NOT NULL,
	[CLOR_LOCK_TOKEN] [smallint] NOT NULL
)
GO


-- Creating stage.CDC_COSS_COSM
--DROP TABLE [stage].[CDC_COSS_COSM]
CREATE TABLE [stage].[CDC_COSS_COSM](
	[COSM_NET_AMT] [money] NOT NULL,
	[CKPY_REF_ID] [char](16) NOT NULL,
	[SYIN_INST] [int] NOT NULL,
	[LOBD_ID_COMM] [char](4) NOT NULL,
	[COCE_ID_PAYEE] [char](12) NOT NULL,
	[COSS_SEQ_NO] [int] NOT NULL,
	[COCE_ID] [char](12) NOT NULL,
	[COEC_SOURCE_AMT] [money] NOT NULL,
	[BLEI_CK] [int] NOT NULL,
	[COSS_NET_CHECK_AMT] [money] NOT NULL,
	[COAR_ID] [char](12) NOT NULL,
	[COSS_TYPE] [char](4) NOT NULL,
	[COSS_TYPE_DESC] [char](30) NOT NULL,
	[COCA_MCTR_RSN] [char](4) NOT NULL,
	[BLBL_DUE_DT] [datetime] NOT NULL,
	[COPY_PAY_DT] [datetime] NOT NULL,
	[COSS_LVS] [int] NOT NULL,
	[COSS_ADJ_AMT_PAID] [money] NOT NULL,
	[BLBL_BILLED_AMT] [money] NULL,
	[LOBD_ID] [char](4) NULL,
	[CKPY_PAYEE_TYPE] [char](1) NULL,
	[CKPY_PAYEE_PR_ID] [char](12) NULL,
	[CKPY_PAYEE_CK] [int] NULL,
	[GRGR_ID] [char](8) NOT NULL,
	[SGSG_ID] [char](4) NOT NULL,
	[SBSB_ID] [char](9) NOT NULL,
	[COSS_SOURCE_TABLE] [char](4) NOT NULL,
	 CONSTRAINT [PK_CDC_COSS_COSM] PRIMARY KEY NONCLUSTERED 
		(
			[SYIN_INST],
			[LOBD_ID_COMM],
			[COCE_ID_PAYEE],
			[COSS_SEQ_NO] 
		)
) 
GO


-- Creating stage.CDC_CODE_COSM
--DROP TABLE [stage].[CDC_CODE_COSM]
CREATE TABLE [stage].[CDC_CODE_COSM](
	[SYIN_INST] [int] NOT NULL,
	[LOBD_ID_COMM] [char](4) NOT NULL,
	[COCE_ID_PAYEE] [char](12) NOT NULL,
	[CODE_SEQ_NO] [int] NOT NULL,
	[COCE_ID] [char](12) NOT NULL,
	[COSM_NET_AMT] [money] NOT NULL,
	[CKPY_REF_ID] [char](16) NOT NULL,
	[COEC_SOURCE_AMT] [money] NOT NULL,
	[BLEI_CK] [int] NOT NULL,
	[COAR_ID] [char](12) NOT NULL,
	[BLBL_DUE_DT] [datetime] NOT NULL,
	[COPY_PAY_DT] [datetime] NOT NULL,
	[COEC_COMM_AMT_PAID] [money] NOT NULL,
	[COSC_CALC_METH] [char](1) NOT NULL,
	[PDBL_ID] [char](4) NOT NULL,
	[COSC_ID] [char](4) NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[CODE_LVS_SB] [int] NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[COST_PCT] [int] NOT NULL,
	[COST_AMT] [money] NOT NULL,
	[COSD_EFF_DT] [datetime] NOT NULL,
	[COSD_DUR_START] [smallint] NOT NULL,
	[COST_FROM_AMT] [money] NOT NULL,
	[CODE_LVS_DP] [int] NOT NULL,
	[BLCT_BILLED_AMT] [money] NULL,
	[BLCO_PCT] [int] NULL,
	[CKPY_LOBD_ID] [char](4) NULL,
	[CKPY_PAYEE_TYPE] [char](1) NULL,
	[CKPY_PAYEE_PR_ID] [char](12) NULL,
	[CKPY_PAYEE_CK] [int] NULL,
	[CODE_SOURCE] [char](1) NOT NULL,
	CONSTRAINT [PK_CDC_CODE_COSM] PRIMARY KEY NONCLUSTERED 
		(
			[SYIN_INST],
			[LOBD_ID_COMM],
			[COCE_ID_PAYEE],
			[CODE_SEQ_NO],
			[COCE_ID]
		)
)
GO


-- DROP TABLE stage.CMC_CDMD_LI_DISALL
CREATE TABLE [stage].[CMC_CDMD_LI_DISALL](
	[CLCL_ID] [char](12) NOT NULL,
	[CDML_SEQ_NO] [smallint] NOT NULL,
	[CDMD_TYPE] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CDMD_DISALL_AMT] [money] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[CDMD_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CDMD_PRIMARY] PRIMARY KEY NONCLUSTERED 
	(
		[CLCL_ID] ASC,
		[CDML_SEQ_NO] ASC,
		[CDMD_TYPE] ASC
	)
)
GO

-- DROP TABLE [stage].[AdminFeeDetail]
CREATE TABLE [stage].[AdminFeeDetail]
	(
		[MemberKey] [int] NOT NULL,
		[AdminFeeScheduleID] [char](12) NOT NULL,
		[AdminFeeFundID] [char](4) NOT NULL,
		[ProductCategory] [char](1) NOT NULL,
		[ForDate] [datetime] NOT NULL,
		[SequenceNo] [smallint] NOT NULL,
		[AdminFeePoolID] [char](12) NULL,
		[PaymentDate] [datetime] NULL,
		[CoverageEffectiveDate] [datetime] NULL,
		[CoverageTermDate] [datetime] NULL,
		[FundRateIndicator] [char](1) NULL,
		[AdminFeeRate] [money] NULL,
		[AdminFeePct] [int] NULL,
		[AdminFeeAmount] [money] NULL,
		[GroupKey] [int] NULL,
		[SubgroupKey] [int] NULL,
		[LineOfBusinessID] [char](4) NULL,
		[ClassPlanID] [char](8) NULL,
		[ProductID] [char](8) NULL,
		[PayeeProviderID] [char](12) NULL,
		[ProviderID] [char](12) NULL,
		[PaymentMethod] [char](1) NULL,
		[CreatedBy] [char](20) NULL,
		[CreatedDate] [datetime] NULL,
		[ModifiedBy] [char](20) NULL,
		[ModifiedDate] [datetime] NULL
	)
GO

--DROP TABLE [stage].[VALIDATION_CLAIM]
CREATE TABLE [stage].[VALIDATION_CLAIM]
(
	[ClaimType] [varchar](1) NOT NULL,
	[FacetsChargeAmt] [money] NULL,
	[HpxrChargeAmt] [money] NULL,
	[FacetsPaidAmt] [money] NULL,
	[HpxrPaidAmt] [money] NULL,
	[FacetsAllowAmt] [money] NULL,
	[HpxrAllowAmt] [money] NULL,
	[FacetsDisallowAmt] [money] NULL,
	[HpxrDisallowAmt] [money] NULL,
	[FacetsCopayAmt] [money] NULL,
	[HpxrCopayAmt] [money] NULL,
	[FacetsCoinsAmt] [money] NULL,
	[HpxrCoinsAmt] [money] NULL,
	[FacetsRiskWithholdAmt] [money] NULL,
	[HpxrRiskWithholdAmt] [money] NULL,
	[FacetsDiscountAmt] [money] NULL,
	[HpxrDiscountAmt] [money] NULL,
	[FacetsDeductibleAmt] [money] NULL,
	[HpxrDeductibleAmt] [money] NULL,
	[RunDate] [datetime] NOT NULL
) 
GO


--DROP TABLE stage.AdminFee
CREATE TABLE [stage].[AdminFee]
(
	[AdminFeeScheduleID] [char](12) NOT NULL,
	[AdminFeeFundID] [char](4) NOT NULL,
	[EffectiveDate] [datetime] NOT NULL,
	[AdminFeeDesc] [char](40) NULL,
	[AdminFeePoolID] [char](12) NULL,
	[TermDate] [datetime] NULL,
	[PayeeProviderID] [char](12) NULL,
	[ProviderID] [char](12) NULL,
	[PaymentMethod] [char](1) NULL,
	[ProductCategory] [char](1) NULL,
	[CreatedBy] [char](20) NULL,
	[CreatedDate] [datetime] NULL,
	[ModifiedBy] [char](20) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [pkAdminFee_AdminFeeScheduleID_AdminFeeFundID_EffectiveDate] PRIMARY KEY CLUSTERED 
	(
		[AdminFeeScheduleID] ASC,
		[AdminFeeFundID] ASC,
		[EffectiveDate] ASC
	)
)
GO


CREATE TABLE stage.CMC_CSTK_TASK
(
	CSSC_ID char(12) NOT NULL,
	CSTK_SEQ_NO smallint NOT NULL,
	CSTK_CUSTOMER char(12) NOT NULL,
	CSTK_CUST_IND char(1) NOT NULL,
	CSPD_CAT char(1) NOT NULL,
	CSTK_ABOUT_TYPE char(1) NOT NULL,
	CSTK_ASSIGN_USID char(10) NOT NULL,
	CSTK_ASSIGN_UDEPT char(10) NOT NULL,
	CSTK_COMP_IND char(1) NOT NULL,
	CSTK_INPUT_DTM datetime NOT NULL,
	CSTK_INPUT_IND char(1) NOT NULL,
	CSTK_INPUT_UDEPT char(10) NOT NULL,
	CSTK_INPUT_USID char(10) NOT NULL,
	CSTK_FINAL_DTM datetime NOT NULL,
	CSTK_LAST_UPD_DTM datetime NOT NULL,
	CSTK_LAST_UPD_USID char(10) NOT NULL,
	CSTK_MCTR_CATG char(4) NOT NULL,
	CSTK_MCTR_POC char(4) NOT NULL,
	CSTK_MCTR_PRTY char(4) NOT NULL,
	CSTK_MCTR_REAS char(4) NOT NULL,
	CSTK_MCTR_SUBJ char(4) NOT NULL,
	CSTK_NEXT_REV_INT smallint NOT NULL,
	CSTK_NEXT_REV_DT datetime NOT NULL,
	CSTK_PRIM_USID char(10) NOT NULL,
	CSTK_RECD_DT datetime NOT NULL,
	CSTK_STS char(2) NOT NULL,
	CSTK_SUMMARY varchar(255) NOT NULL,
	CSTK_TASKNOTES varchar(255) NOT NULL,
	CSTK_PAGE_TYPE char(4) NOT NULL,
	GRGR_CK int NOT NULL,
	MEME_CK int NOT NULL,
	MEME_FAM_LINK_ID char(12) NOT NULL,
	PRPR_ID char(12) NOT NULL,
	SBSB_CK int NOT NULL,
	SGSG_CK int NOT NULL,
	USUS_SITE_CODE char(2) NOT NULL,
	CSTK_LOCK_TOKEN smallint NOT NULL,
	ATXR_SOURCE_ID datetime NOT NULL,
 CONSTRAINT CMCX_CSTK_PRIMARY PRIMARY KEY CLUSTERED (CSSC_ID ASC, CSTK_SEQ_NO ASC)
)
GO


CREATE TABLE stage.CMC_CSSC_CUSTOMER
(
	CSSC_ID char(12) NOT NULL,
	CSSC_MCTR_CALL char(4) NOT NULL,
	CSSC_CALLIN_METHOD char(1) NOT NULL,
	CSSC_MCTR_SATS char(4) NOT NULL,
	CSSC_DISCLAIM_IND char(1) NOT NULL,
	CSSC_RESPONSE varchar(255) NOT NULL,
	CSSC_LOCK_TOKEN smallint NOT NULL,
	ATXR_SOURCE_ID datetime NOT NULL,
 CONSTRAINT CMCX_CSSC_PRIMARY PRIMARY KEY CLUSTERED (CSSC_ID ASC)
)
GO


--DROP TABLE [stage].[ClaimRx]
CREATE TABLE [stage].[ClaimRx]
(
	[CLCL_ID] [varchar](50) NULL,
	[CarrierNumber] [varchar](4) NULL,
	[GroupNumber] [varchar](4) NULL,
	[PharmacyNumber] [varchar](6) NULL,
	[RecapPharmacy] [varchar](1) NULL,
	[CardholderID] [varchar](12) NULL,
	[LastName] [varchar](19) NULL,
	[FirstName] [varchar](12) NULL,
	[MiddleInitial] [varchar](1) NULL,
	[FrontEndDeductibleClaim] [varchar](1) NULL,
	[PriceSource] [varchar](1) NULL,
	[CoordinationOfBenefits] [varchar](1) NULL,
	[GeneralPurpose1] [varchar](9) NULL,
	[GeneralPurpose2] [varchar](4) NULL,
	[GeneralPurpose3] [varchar](5) NULL,
	[GeneralPurpose4] [varchar](2) NULL,
	[FrontEndDeductibleCoverage] [varchar](1) NULL,
	[DependentCoverage] [varchar](3) NULL,
	[PatientAge] [int] NULL,
	[PatientBirthDate] [datetime] NULL,
	[PatientSex] [varchar](1) NULL,
	[PatientRelationship] [varchar](1) NULL,
	[RxNumber] [varchar](15) NULL,
	[DateFilled] [datetime] NULL,
	[NDC] [varchar](12) NULL,
	[CompoundDrug] [varchar](1) NULL,
	[MaintenanceDrug] [varchar](1) NULL,
	[MACReduced] [varchar](1) NULL,
	[OriginalQuantity] [int] NULL,
	[PaidQuantity] [int] NULL,
	[IngredientCost] [money] NULL,
	[DispensingFee] [money] NULL,
	[SalesTax] [money] NULL,
	[Copay] [money] NULL,
	[StopLossCopay] [money] NULL,
	[FrontEndDeductible] [money] NULL,
	[AfterMaxAmount] [money] NULL,
	[AmountPaid] [money] NULL,
	[DocumentNumber] [varchar](15) NULL,
	[PaidDenialCode] [varchar](2) NULL,
	[ClaimType] [varchar](2) NULL,
	[PolicyNumber] [varchar](12) NULL,
	[AdjustmentDate] [datetime] NULL,
	[AdjustmentType] [varchar](1) NULL,
	[AdjustmentAmount] [money] NULL,
	[AdjustmentReason] [varchar](2) NULL,
	[DrugName] [varchar](27) NULL,
	[UniversalSystemClassification] [varchar](5) NULL,
	[DrugDosageForm] [varchar](2) NULL,
	[DrugStrength] [varchar](5) NULL,
	[LegalStatus] [varchar](3) NULL,
	[DoctorNumber] [varchar](9) NULL,
	[NewRefill] [varchar](2) NULL,
	[BillingAccountNumber] [varchar](5) NULL,
	[AdministrativeFee] [money] NULL,
	[PerformanceFee] [money] NULL,
	[OutdatedCard] [varchar](1) NULL,
	[OrigninalDaysSupply] [int] NULL,
	[PaidDaysSupply] [int] NULL,
	[GenericClass] [varchar](5) NULL,
	[GenericBrandTherapy] [varchar](1) NULL,
	[MutiSingleSource] [varchar](1) NULL,
	[FormularyCompliance] [varchar](1) NULL,
	[DispensedAsWritten] [varchar](1) NULL,
	[RecapProcessDate] [datetime] NULL,
	[IngredientCostClaimed] [money] NULL,
	[SponsorPaid] [money] NULL,
	[ExcludeHAS] [varchar](1) NULL,
	[ExcludeDED] [varchar](1) NULL,
	[ExcudeStoploss] [varchar](1) NULL,
	[ExcludeMaxBenefit] [varchar](1) NULL,
	[ExcludeLifetimeMax] [varchar](1) NULL,
	[CopayDifferential] [money] NULL,
	[CopayCalcAmt] [money] NULL,
	[ProcessingOption] [varchar](1) NULL,
	[ManagedAccess] [varchar](1) NULL,
	[ManagedAccessLockin] [varchar](1) NULL,
	[RetailPrice] [money] NULL,
	[DrugUtilizationReview] [varchar](1) NULL,
	[MailOrderClaim] [varchar](1) NULL,
	[ManagedInfusionCare] [varchar](1) NULL,
	[ICD9] [varchar](6) NULL,
	[NetworkID] [varchar](5) NULL,
	[MedicaidWelfare] [varchar](2) NULL,
	[CopaySource] [varchar](1) NULL,
	[SpecialtyRx] [varchar](1) NULL,
	[PharmacyMedical] [varchar](1) NULL,
	[RunDate] [datetime] NULL,
	[AverageWholesalePrice] [money] NULL,
	[PharmacyIDCode] [varchar](2) NULL,
	[PharmacyID] [varchar](15) NULL,
	[PrescriberQualifier] [varchar](2) NULL,
	[PrescriberNumber] [varchar](15) NULL,
	[ProcessStatus] [char](2) NULL
) 
GO


--DROP TABLE [stage].[CAPITATION_FACT_LKP_ELIG]
CREATE TABLE [stage].[CAPITATION_FACT_LKP_ELIG]
(
	[MEM_SRCKEY] [varchar](20) NOT NULL,
	[SCHEDULE_ID] [varchar](20) NOT NULL,
	[FUND_ID] [varchar](20) NOT NULL,
	[PROD_CAT_CD] [varchar](10) NOT NULL,
	[PROD_ID] [varchar](20) NOT NULL,
	[MDTL_EARNED_DT_KEY] [int] NOT NULL,
	[MDTL_EARNED_DT] [datetime] NOT NULL,
	[CRME_SEQ_NO] [int] NOT NULL,
 CONSTRAINT [PK_CAPITATION_FACT_LKP_ELIG] PRIMARY KEY CLUSTERED 
	(
		[MEM_SRCKEY],
		[SCHEDULE_ID],
		[FUND_ID],
		[PROD_ID],
		[MDTL_EARNED_DT],
		[CRME_SEQ_NO]
	)
)
GO


--DROP TABLE stage.AdminFeeParm
--CREATE TABLE [stage].[AdminFeeParm](
--	[AdminFeeScheduleID] [char](12) NOT NULL,
--	[AdminFeeFundID] [char](4) NOT NULL,
--	[EffectiveDate] [datetime] NOT NULL,
--	[AdminFeeDesc] [char](40) NULL,
--	[AdminFeePoolID] [char](12) NULL,
--	[TermDate] [datetime] NULL,
--	[AdminFeeRate] [money] NULL,
--	[AdminFeePct] [int] NULL,
--	[RetroMonths] [int] NULL,
--	[PayeeProviderID] [char](12) NULL,
--	[ProviderID] [char](12) NULL,
--	[PaymentMethod] [char](1) NULL,
--	[ProductCategory] [char](1) NULL,
--	[CreatedBy] [char](20) NULL,
--	[CreatedDate] [datetime] NULL,
--	[ModifiedBy] [char](20) NULL,
--	[ModifiedDate] [datetime] NULL,
-- CONSTRAINT [pkAdminFeeParm_AdminFeeScheduleID_AdminFeeFundID_EffectiveDate] PRIMARY KEY NONCLUSTERED 
--(
--	[AdminFeeScheduleID] ASC,
--	[AdminFeeFundID] ASC,
--	[EffectiveDate] ASC
--)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 90) 
--)
--GO


-- DROP [stage].[ClaimAdminFeeDetail]
CREATE TABLE [stage].[ClaimAdminFeeDetail]
(
	[ClaimID] [char](12) NOT NULL,
	[ClaimLineNo] [int] NOT NULL,
	[SequenceNo] [smallint] NOT NULL,
	[AdminFeeScheduleID] [char](12) NULL,
	[AdminFeeFundID] [char](4) NULL,
	[AdminFeePoolID] [char](12) NULL,
	[PaymentDate] [datetime] NULL,
	[ChargeAmt] [money] NULL,
	[ConsiderChargeAmt] [money] NULL,
	[Allowed] [money] NULL,
	[PaidAmt] [money] NULL,
	[ProviderWriteOff] [money] NULL,
	[PatientResponsibility] [money] NULL,
	[PayeeProviderID] [char](12) NULL,
	[ProviderID] [char](12) NULL,
	[AdminFeeRate] [money] NULL,
	[AdminFeePct] [int] NULL,
	[CreatedBy] [char](20) NULL,
	[CreatedDate] [datetime] NULL,
	[ModifiedBy] [char](20) NULL,
	[ModifiedDate] [datetime] NULL,
	[COBClaimInd] [char](1) NULL,
 CONSTRAINT [pkClaimAdminFeeDetail_ClaimID_ClaimLineNo_SequenceNo] PRIMARY KEY NONCLUSTERED 
	(
		[ClaimID] ASC,
		[ClaimLineNo] ASC,
		[SequenceNo] ASC
	)
)
GO


--DROP TABLE stage.CMC_PMFA_FD_ACCTS
CREATE TABLE stage.CMC_PMFA_FD_ACCTS
(
	[PMFA_ID] [char](2) NOT NULL,
	[PMFA_FEE_DISC_IND] [char](1) NOT NULL,
	[PMFA_DESC] [char](70) NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[PMFA_ACCT_CAT] [char](4) NOT NULL,
	[PMFA_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
	[SYS_LAST_UPD_DTM] [datetime] NULL,
	[SYS_USUS_ID] [varchar](48) NULL,
	[SYS_DBUSER_ID] [varchar](48) NULL,
 CONSTRAINT CMCX_PMFA_PRIMARY PRIMARY KEY CLUSTERED (PMFA_ID ASC)
)
GO


CREATE TABLE [stage].[CMC_CLDH_DEN_HIST](
	[CLCL_ID] [char](12) NOT NULL,
	[CLDH_SEQ_NO] [smallint] NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLDH_INPUT_DT] [datetime] NOT NULL,
	[CLDH_FROM_DT] [datetime] NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[CGCG_ID] [char](2) NOT NULL,
	[PSDC_ID] [char](2) NOT NULL,
	[DPTC_CD] [char](1) NOT NULL,
	[UTUT_CD] [char](3) NOT NULL,
	[CLDH_SURF] [char](6) NOT NULL,
	[CLDH_CL_NTWK_IND] [char](1) NOT NULL,
	[CLDH_REF_IND] [char](1) NOT NULL,
	[CLDH_INPUT_METH] [char](1) NOT NULL,
	[DPDP_ID] [char](5) NOT NULL,
	[DPCG_DP_ID_ALT] [char](5) NOT NULL,
	[CLDH_TOOTH_BEG] [char](2) NOT NULL,
	[CLDH_TOOTH_END] [char](2) NOT NULL,
	[CLDH_CHG_AMT] [money] NOT NULL,
	[CLDH_ALLOW] [money] NOT NULL,
	[CLDH_UNITS_ALLOW] [smallint] NOT NULL,
	[CLDH_DED_AMT] [money] NOT NULL,
	[CLDH_DED_AC_NO] [smallint] NOT NULL,
	[CLDH_COPAY_AMT] [money] NOT NULL,
	[CLDH_COINS_AMT] [money] NOT NULL,
	[CLDH_PAID_AMT] [money] NOT NULL,
	[CLDH_ELIG_EXCD] [char](3) NOT NULL,
	[CLDH_ERR_IND] [char](1) NOT NULL,
	[DEDE_PFX] [char](4) NOT NULL,
	[LTLT_PFX] [char](4) NOT NULL,
	[CLDH_PAID_DT] [datetime] NOT NULL,
	[CLDH_STS] [char](2) NOT NULL,
	[CLCL_ID_ADJ_TO] [char](12) NOT NULL,
	[IDCD_ID] [varchar](10) NOT NULL,
	[CLDH_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CLDH_PRIMARY] PRIMARY KEY NONCLUSTERED 
		(
			[CLCL_ID] ASC,
			[CLDH_SEQ_NO] ASC
		)
) ON [PRIMARY]
GO


--DROP TABLE stage.CMC_SESE_SERVICE 
CREATE TABLE stage.CMC_SESE_SERVICE 
(
	[SESE_ID] [char](4) NOT NULL,
	[SESE_RULE] [char](3) NOT NULL,
	[SESE_DESC] [char](70) NOT NULL,
	[SESE_CM_IND] [char](1) NOT NULL,
	[SESE_PA_AMT_REQ] [char](1) NOT NULL,
	[SESE_PA_UNIT_REQ] [char](1) NOT NULL,
	[SESE_PA_PROC_REQ] [char](1) NOT NULL,
	[SESE_VALID_SEX] [char](1) NOT NULL,
	[SESE_SEX_EXCD_ID] [char](3) NOT NULL,
	[SESE_MIN_AGE] [smallint] NOT NULL,
	[SESE_MAX_AGE] [smallint] NOT NULL,
	[SESE_AGE_EXCD_ID] [char](3) NOT NULL,
	[SESE_COV_TYPE] [char](1) NOT NULL,
	[SESE_COV_EXCD_ID] [char](3) NOT NULL,
	[SESE_RULE_TYPE] [char](1) NOT NULL,
	[SESE_CALC_IND] [char](1) NOT NULL,
	[SERL_REL_ID] [char](4) NOT NULL,
	[SESE_OPTS] [char](8) NOT NULL,
	[WMDS_SEQ_NO] [smallint] NOT NULL,
	[SESE_ID_XLOW] [char](4) NOT NULL,
	[SESE_DESC_XLOW] [char](8) NOT NULL,
	[SESE_DIS_EXCD_ID] [char](3) NOT NULL,
	[SESE_MAX_CPAY_PCT] [money] NOT NULL,
	[SESE_FSA_REIMB_IND] [char](1) NOT NULL,
	[SESE_HSA_REIMB_IND] [char](1) NOT NULL,
	[SESE_HRA_DED_IND] [char](1) NOT NULL,
	[SESE_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
	[SYS_LAST_UPD_DTM] [datetime] NULL,
	[SYS_USUS_ID] [varchar](48) NULL,
	[SYS_DBUSER_ID] [varchar](48) NULL,
	CONSTRAINT CMC_SESE_SERVICE_PK PRIMARY KEY (SESE_ID,SESE_RULE)
) 
GO

CREATE TABLE stage.WRK_CLM_HDR_DENY_IND (
 CLCL_ID char (12)  NOT NULL ,
 CLM_HDR_DENY_IND char (1) NOT NULL ,
 CONSTRAINT WRK_CLM_HDR_DENY_IND_PK PRIMARY KEY (CLCL_ID)  
)
GO

CREATE TABLE stage.WRK_DISALLOW_ITEM_XWALK
(
	CLCL_ID char(12) NOT NULL,
        CDML_SEQ_NO smallint NOT NULL,
        DISALLOW_ITEM_KEY  integer  NOT NULL,
	CONSTRAINT  WRK_DISALLOW_ITEM_XWALK_PK PRIMARY KEY (CLCL_ID,CDML_SEQ_NO  ASC)
)
GO

CREATE TABLE stage.CLAIM_ID_CDC ( 
    CLAIM_ID   	char(12) NULL,
    LAST_ACT_DT	datetime NULL 
    )
GO

CREATE TABLE [stage].[CMC_CDDL_CL_LINE](
	[CLCL_ID] [char](12) NOT NULL,
	[CDDL_SEQ_NO] [smallint] NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[PDVC_LOBD_PTR] [char](1) NOT NULL,
	[CRPL_POOL_ID] [char](12) NOT NULL,
	[CRFD_FUND_ID] [char](4) NOT NULL,
	[CDDL_CUR_STS] [char](2) NOT NULL,
	[DPPY_PFX] [char](4) NOT NULL,
	[CGPY_PFX] [char](4) NOT NULL,
	[LTLT_PFX] [char](4) NOT NULL,
	[DEDE_PFX] [char](4) NOT NULL,
	[DPPC_PRICE_ID] [char](4) NOT NULL,
	[DPDP_ID] [char](5) NOT NULL,
	[DPCG_DP_ID_ALT] [char](5) NOT NULL,
	[CDDL_ALTDP_EXCD_ID] [char](3) NOT NULL,
	[PSDC_ID] [char](2) NOT NULL,
	[CGCG_ID] [char](2) NOT NULL,
	[CGCG_RULE] [char](3) NOT NULL,
	[CDDL_FROM_DT] [datetime] NOT NULL,
	[CDDL_CHG_AMT] [money] NOT NULL,
	[CDDL_CONSIDER_CHG] [money] NOT NULL,
	[CDDL_ALLOW] [money] NOT NULL,
	[CDDL_TOOTH_NO] [char](2) NOT NULL,
	[CDDL_TOOTH_BEG] [char](2) NOT NULL,
	[CDDL_TOOTH_END] [char](2) NOT NULL,
	[CDDL_SURF] [char](6) NOT NULL,
	[CDDL_UNITS] [smallint] NOT NULL,
	[CDDL_UNITS_ALLOW] [smallint] NOT NULL,
	[CDDL_DED_AMT] [money] NOT NULL,
	[CDDL_DED_AC_NO] [smallint] NOT NULL,
	[CDDL_COPAY_AMT] [money] NOT NULL,
	[CDDL_COINS_AMT] [money] NOT NULL,
	[CDDL_RISK_WH_AMT] [money] NOT NULL,
	[CDDL_PAID_AMT] [money] NOT NULL,
	[CDDL_DISALL_AMT] [money] NOT NULL,
	[CDDL_DISALL_EXCD] [char](3) NOT NULL,
	[CDDL_AG_PRICE] [money] NOT NULL,
	[CDDL_PF_PRICE] [money] NOT NULL,
	[CDDL_DP_PRICE] [money] NOT NULL,
	[CDDL_IP_PRICE] [money] NOT NULL,
	[CDDL_DISC_AMT] [money] NOT NULL,
	[CDDL_PRICE_IND] [char](1) NOT NULL,
	[CDDL_CL_NTWK_IND] [char](1) NOT NULL,
	[CDDL_REF_IND] [char](1) NOT NULL,
	[CDDL_CAP_IND] [char](1) NOT NULL,
	[CDDL_SB_PYMT_AMT] [money] NOT NULL,
	[CDDL_PR_PYMT_AMT] [money] NOT NULL,
	[CDDL_EOB_EXCD] [char](3) NOT NULL,
	[DPTC_CD] [char](1) NOT NULL,
	[UTUT_CD] [char](3) NOT NULL,
	[RPTC_RPT_CAT] [char](4) NOT NULL,
	[CDDL_CGPY_EXP_CAT] [char](4) NOT NULL,
	[CDDL_CGPY_ACCT_CAT] [char](4) NOT NULL,
	[CDDL_UMREF_ID] [char](9) NOT NULL,
	[CDDL_REFSV_SEQ_NO] [smallint] NOT NULL,
	[CDDL_EXT_LINE_NO] [smallint] NOT NULL,
	[CDDL_OOP_CALC_BASE] [money] NOT NULL,
	[CDDL_GWID] [varchar](32) NOT NULL,
	[CDDL_TOT_PA_LIAB] [money] NOT NULL,
	[CDDL_DIS_PA_LIAB] [money] NOT NULL,
	[CDDL_PRED_CLCL_ID] [char](12) NOT NULL,
	[VBBD_RULE] [char](4) NOT NULL,
	[CDDL_VBB_EXCD_ID] [char](3) NOT NULL,
	[IDCD_ID] [varchar](10) NOT NULL,
	[IDCD_ID_REL] [varchar](10) NOT NULL,
	[IDCD_ID_SUB] [varchar](10) NOT NULL,
	[IDCD_ID_SUB_REL] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS_REL] [varchar](10) NOT NULL,
	[CDDL_CLMD_TYPE2] [char](2) NOT NULL,
	[CDDL_CLMD_TYPE3] [char](2) NOT NULL,
	[CDDL_CLMD_TYPE4] [char](2) NOT NULL,
	[CDDL_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CDDL_PRIMARY] PRIMARY KEY NONCLUSTERED 
		(
			[CLCL_ID] ASC,
			[CDDL_SEQ_NO] ASC
		)
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMC_CDML_CL_LINE](
	[CLCL_ID] [char](12) NOT NULL,
	[CDML_SEQ_NO] [smallint] NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[PDVC_LOBD_PTR] [char](1) NOT NULL,
	[CRPL_POOL_ID] [char](12) NOT NULL,
	[CRFD_FUND_ID] [char](4) NOT NULL,
	[CDML_CUR_STS] [char](2) NOT NULL,
	[SEPY_PFX] [char](4) NOT NULL,
	[LTLT_PFX] [char](4) NOT NULL,
	[DEDE_PFX] [char](4) NOT NULL,
	[SEPC_PRICE_ID] [char](4) NOT NULL,
	[RCRC_ID] [char](4) NOT NULL,
	[SESE_ID] [char](4) NOT NULL,
	[SESE_RULE] [char](3) NOT NULL,
	[PSCD_ID] [char](2) NOT NULL,
	[IPCD_ID] [char](7) NOT NULL,
	[IDCD_ID] [varchar](10) NOT NULL,
	[IDCD_ID_REL] [varchar](10) NOT NULL,
	[CDML_FROM_DT] [datetime] NOT NULL,
	[CDML_TO_DT] [datetime] NOT NULL,
	[CDML_ROOM_TYPE] [char](2) NOT NULL,
	[CDML_CHG_AMT] [money] NOT NULL,
	[CDML_ANES_PHY_STAT] [char](1) NOT NULL,
	[CDML_HCPCS_AMT] [money] NOT NULL,
	[CDML_CONSIDER_CHG] [money] NOT NULL,
	[CDML_ALLOW] [money] NOT NULL,
	[CDML_UNITS] [smallint] NOT NULL,
	[CDML_UNITS_ALLOW] [smallint] NOT NULL,
	[CDML_DED_AMT] [money] NOT NULL,
	[CDML_DED_ACC_NO] [smallint] NOT NULL,
	[CDML_COPAY_AMT] [money] NOT NULL,
	[CDML_COINS_AMT] [money] NOT NULL,
	[CDML_RISK_WH_AMT] [money] NOT NULL,
	[CDML_PAID_AMT] [money] NOT NULL,
	[CDML_DISALL_AMT] [money] NOT NULL,
	[CDML_DISALL_EXCD] [char](3) NOT NULL,
	[CDML_AG_PRICE] [money] NOT NULL,
	[CDML_PF_PRICE] [money] NOT NULL,
	[CDML_IP_PRICE] [money] NOT NULL,
	[CDML_SE_PRICE] [money] NOT NULL,
	[CDML_DISC_AMT] [money] NOT NULL,
	[CDML_SUP_DISC_AMT] [money] NOT NULL,
	[CDML_ITS_DISC_AMT] [money] NOT NULL,
	[CDML_PRICE_IND] [char](1) NOT NULL,
	[CDML_CL_NTWK_IND] [char](1) NOT NULL,
	[CDML_REF_IND] [char](1) NOT NULL,
	[CDML_PC_IND] [char](1) NOT NULL,
	[CDML_CAP_IND] [char](1) NOT NULL,
	[CDML_SB_PYMT_AMT] [money] NOT NULL,
	[CDML_PR_PYMT_AMT] [money] NOT NULL,
	[CDML_PRE_PAID_AMT] [money] NOT NULL,
	[RPTC_RPT_CAT] [char](4) NOT NULL,
	[CDML_SEPY_EXP_CAT] [char](4) NOT NULL,
	[CDML_SEPY_ACCT_CAT] [char](4) NOT NULL,
	[CDML_UMREF_ID] [char](9) NOT NULL,
	[CDML_REFSV_SEQ_NO] [smallint] NOT NULL,
	[CDML_UMAUTH_ID] [char](9) NOT NULL,
	[CDML_AUTHSV_SEQ_NO] [smallint] NOT NULL,
	[CDML_PRE_AUTH_IND] [char](1) NOT NULL,
	[CDML_POS_IND] [char](1) NOT NULL,
	[CDML_EOB_EXCD] [char](3) NOT NULL,
	[CDML_OOP_CALC_BASE] [money] NOT NULL,
	[CDML_IPCD_MOD2] [char](2) NOT NULL,
	[CDML_IPCD_MOD3] [char](2) NOT NULL,
	[CDML_IPCD_MOD4] [char](2) NOT NULL,
	[CDML_CLMD_TYPE2] [char](2) NOT NULL,
	[CDML_CLMD_TYPE3] [char](2) NOT NULL,
	[CDML_CLMD_TYPE4] [char](2) NOT NULL,
	[CDML_CLMD_TYPE5] [char](2) NOT NULL,
	[CDML_CLMD_TYPE6] [char](2) NOT NULL,
	[CDML_CLMD_TYPE7] [char](2) NOT NULL,
	[CDML_CLMD_TYPE8] [char](2) NOT NULL,
	[APCD_ID] [char](4) NOT NULL,
	[APSI_STS_IND] [char](2) NOT NULL,
	[CDML_EXT_LINE_NO] [smallint] NOT NULL,
	[CDML_MU_EDIT_IND] [char](1) NOT NULL,
	[CDML_GWID] [varchar](32) NOT NULL,
	[CDML_TOT_PA_LIAB] [money] NOT NULL,
	[CDML_DIS_PA_LIAB] [money] NOT NULL,
	[IDCD_ID_SUB] [varchar](10) NOT NULL,
	[IDCD_ID_SUB_REL] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS_REL] [varchar](10) NOT NULL,
	[PRCF_MCTR_SPEC] [char](4) NOT NULL,
	[CDML_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CDML_PRIMARY] PRIMARY KEY NONCLUSTERED 
		(
			[CLCL_ID] ASC,
			[CDML_SEQ_NO] ASC
		)
) ON [PRIMARY]
GO

CREATE TABLE stage.CMC_CLCB_CL_COB ( 
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLCB_COB_TYPE] [char](1) NOT NULL,
	[CLCB_COB_AMT] [money] NOT NULL,
	[CLCB_COB_DISALLOW] [money] NOT NULL,
	[CLCB_COB_ALLOW] [money] NOT NULL,
	[CLCB_COB_SANCTION] [money] NOT NULL,
	[CLCB_COB_DED_AMT] [money] NOT NULL,
	[CLCB_COB_COPAY_AMT] [money] NOT NULL,
	[CLCB_COB_COINS_AMT] [money] NOT NULL,
	[CLCB_COB_REAS_CD] [char](4) NOT NULL,
	[CLCB_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
    CONSTRAINT CMCX_CLCB_PRIMARY PRIMARY KEY(CLCL_ID)
)
GO


CREATE TABLE stage.CMC_CLCL_CLAIM ( 
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[GRGR_CK] [int] NOT NULL,
	[SBSB_CK] [int] NOT NULL,
	[SGSG_CK] [int] NOT NULL,
	[CLCL_CL_TYPE] [char](1) NOT NULL,
	[CLCL_CL_SUB_TYPE] [char](1) NOT NULL,
	[CLCL_PRE_PRICE_IND] [char](1) NOT NULL,
	[CLCL_CUR_STS] [char](2) NOT NULL,
	[CLST_MCTR_REAS] [char](4) NOT NULL,
	[CLST_SEQ_NO] [smallint] NOT NULL,
	[CLCL_SITE] [char](2) NOT NULL,
	[CLCL_LAST_ACT_DTM] [datetime] NOT NULL,
	[CLCL_INPUT_DT] [datetime] NOT NULL,
	[CLCL_RECD_DT] [datetime] NOT NULL,
	[CLCL_ACPT_DTM] [datetime] NOT NULL,
	[CLCL_PAID_DT] [datetime] NOT NULL,
	[CLCL_NEXT_REV_DT] [datetime] NOT NULL,
	[CLCL_LOW_SVC_DT] [datetime] NOT NULL,
	[CLCL_HIGH_SVC_DT] [datetime] NOT NULL,
	[CLCL_ID_ADJ_TO] [char](12) NOT NULL,
	[CLCL_ID_ADJ_FROM] [char](12) NOT NULL,
	[CLCL_ID_CRTE_FROM] [char](12) NOT NULL,
	[CSPD_CAT] [char](1) NOT NULL,
	[PZAP_ID] [char](4) NOT NULL,
	[CSCS_ID] [char](4) NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[MEPE_FI] [char](1) NOT NULL,
	[MEPE_PLAN_ENTRY_DT] [datetime] NOT NULL,
	[CLCL_COBRA_IND] [char](1) NOT NULL,
	[CLCL_ME_AGE] [smallint] NOT NULL,
	[MEME_REL] [char](1) NOT NULL,
	[MEME_SEX] [char](1) NOT NULL,
	[MEME_RECORD_NO] [char](11) NOT NULL,
	[MEME_HICN] [char](12) NOT NULL,
	[NWPE_PFX] [char](4) NOT NULL,
	[NWPR_PFX] [char](4) NOT NULL,
	[NWCR_PFX] [char](4) NOT NULL,
	[PDBC_PFX_NPPR] [char](4) NOT NULL,
	[PDBC_PFX_SEDF] [char](4) NOT NULL,
	[PRAC_PFX] [char](4) NOT NULL,
	[PCAG_PFX] [char](4) NOT NULL,
	[MDPC_PFX] [char](4) NOT NULL,
	[NWNW_ID] [char](12) NOT NULL,
	[AGAG_ID] [char](12) NOT NULL,
	[CLCL_MED_ASSGN_IND] [char](1) NOT NULL,
	[CLCL_PAY_PR_IND] [char](1) NOT NULL,
	[CLCL_PAYEE_PR_ID] [char](12) NOT NULL,
	[CLCL_REL_INFO_IND] [char](1) NOT NULL,
	[CLCL_OTHER_BN_IND] [char](1) NOT NULL,
	[CLCL_ACD_IND] [char](1) NOT NULL,
	[CLCL_ACD_STATE] [char](2) NOT NULL,
	[CLCL_ACD_DT] [datetime] NOT NULL,
	[CLCL_ACD_AMT] [money] NOT NULL,
	[CLCL_CURR_ILL_DT] [datetime] NOT NULL,
	[CLCL_SIMI_ILL_DT] [datetime] NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[CLCL_PR_SS_EIN_IND] [char](1) NOT NULL,
	[CLCL_NTWK_IND] [char](1) NOT NULL,
	[CLCL_PCP_IND] [char](1) NOT NULL,
	[CLCL_PRPR_ID_PCP] [char](12) NOT NULL,
	[CLCL_PRPR_ID_REF] [char](12) NOT NULL,
	[CLCL_PA_ACCT_NO] [varchar](35) NOT NULL,
	[CLCL_EXT_AUTH_NO] [char](18) NOT NULL,
	[CLCL_PA_PAID_AMT] [money] NOT NULL,
	[CLCL_TOT_CHG] [money] NOT NULL,
	[CLCL_TOT_PAYABLE] [money] NOT NULL,
	[CLCL_DRAG_OR_IND] [char](1) NOT NULL,
	[CLCL_DRAG_DT] [datetime] NOT NULL,
	[CLCL_INPUT_METH] [char](1) NOT NULL,
	[CLCL_AIAI_EOB_IND] [char](1) NOT NULL,
	[CLCL_EOB_EXCD_ID] [char](3) NOT NULL,
	[CLCL_BATCH_ID] [char](8) NOT NULL,
	[CLCL_BATCH_ACTION] [char](1) NOT NULL,
	[CLCL_CE_IND] [char](1) NOT NULL,
	[CLCL_CAP_IND] [char](1) NOT NULL,
	[CLCL_AG_SOURCE] [char](1) NOT NULL,
	[PDDS_PROD_TYPE] [char](1) NOT NULL,
	[PDDS_MCTR_BCAT] [char](4) NOT NULL,
	[CLCL_MICRO_ID] [char](18) NOT NULL,
	[CLCL_UNABL_FROM_DT] [datetime] NOT NULL,
	[CLCL_UNABL_TO_DT] [datetime] NOT NULL,
	[CLCL_RELHP_FROM_DT] [datetime] NOT NULL,
	[CLCL_RELHP_TO_DT] [datetime] NOT NULL,
	[CLCL_OUT_LAB_IND] [char](1) NOT NULL,
	[CLCL_MECD_RESUB_NO] [char](15) NOT NULL,
	[PRAD_TYPE] [char](3) NOT NULL,
	[CLCL_PCA_IND] [char](1) NOT NULL,
	[CLCL_OOA_IND] [char](1) NOT NULL,
	[CLCL_EXT_REF_IND] [char](1) NOT NULL,
	[CLCL_RAD_ENC_IND] [char](1) NOT NULL,
	[CLCL_REC_ENC_IND] [char](1) NOT NULL,
	[CLCL_COB_EOB_IND] [char](1) NOT NULL,
	[CLCL_PAP_EOB_IND] [char](1) NOT NULL,
	[CLCL_HSA_IND] [char](1) NOT NULL,
	[CLCL_REL_CLCL_ID] [varchar](12) NOT NULL,
	[USUS_ID] [char](10) NOT NULL,
	[CLCL_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
    CONSTRAINT CMCX_CLCL_PRIMARY PRIMARY KEY(CLCL_ID)
)
GO


CREATE TABLE stage.CMC_CLDN_CLM_DEN ( 
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[DPDF_PFX] [char](4) NOT NULL,
	[DPCG_PFX] [char](4) NOT NULL,
	[UTED_PFX] [char](4) NOT NULL,
	[CLDN_FVD_CUR_SER] [datetime] NOT NULL,
	[CLDN_MODEL_ENC_IND] [char](1) NOT NULL,
	[CLDN_PHOTO_ENC_IND] [char](1) NOT NULL,
	[CLDN_ENC_NO] [smallint] NOT NULL,
	[CLDN_OCC_ILL_IND] [char](1) NOT NULL,
	[CLDN_OCC_ILL_DT] [datetime] NOT NULL,
	[CLDN_ACD_DESC] [char](70) NOT NULL,
	[CLDN_INI_PROS_IND] [char](1) NOT NULL,
	[CLDN_PRI_PROS_IND] [char](1) NOT NULL,
	[CLDN_INI_PROS_DESC] [char](70) NOT NULL,
	[CLDN_PRI_PROS_DT] [datetime] NOT NULL,
	[CLDN_ORTHO_TX_IND] [char](1) NOT NULL,
	[CLDN_ORTHO_APP_DT] [datetime] NOT NULL,
	[CLDN_ORTHO_REM_APP] [smallint] NOT NULL,
	[CLDN_ORTHO_REM_CHG] [money] NOT NULL,
	[CLDN_PERIO_CHT_IND] [char](1) NOT NULL,
	[CLDN_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL
    )
GO


CREATE TABLE stage.CMC_CLEB_EOB_AMTS ( 
	[CLCL_ID] [char](12) NOT NULL,
	[EBCL_TYPE] [char](1) NOT NULL,
	[EBCL_YEAR_IND] [char](1) NOT NULL,
	[ACAC_ACC_NO] [smallint] NOT NULL,
	[EBCL_PFX_MAX] [char](4) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLEB_CUR_YEAR] [datetime] NOT NULL,
	[CLEB_MEAC_AMT1] [money] NOT NULL,
	[CLEB_MEAC_AMT2] [money] NOT NULL,
	[CLEB_FAAC_AMT1] [money] NOT NULL,
	[CLEB_FAAC_AMT2] [money] NOT NULL,
	[CLEB_FAAC_CTR1] [smallint] NOT NULL,
	[CLEB_LOCK_TOKEN] [smallint] NOT NULL,
 CONSTRAINT [CMCX_CLEB_PRIMARY] PRIMARY KEY CLUSTERED 
	(
		[CLCL_ID] ASC,
		[EBCL_TYPE] ASC,
		[EBCL_YEAR_IND] ASC,
		[ACAC_ACC_NO] ASC,
		[EBCL_PFX_MAX] ASC
	)
)
GO


CREATE TABLE [stage].[CMC_CLHP_HOSP](
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLHP_FAC_TYPE] [char](2) NOT NULL,
	[CLHP_BILL_CLASS] [char](1) NOT NULL,
	[CLHP_FREQUENCY] [char](1) NOT NULL,
	[CLHP_PRPR_ID_ADM] [char](12) NOT NULL,
	[CLHP_PRPR_ID_OTH1] [char](12) NOT NULL,
	[CLHP_PRPR_ID_OTH2] [char](12) NOT NULL,
	[CLHP_PRPR_ID_OPER] [char](12) NOT NULL,
	[CLHP_ADM_TYP] [char](2) NOT NULL,
	[CLHP_ADM_DT] [datetime] NOT NULL,
	[CLHP_DC_STAT] [char](2) NOT NULL,
	[CLHP_DC_DT] [datetime] NOT NULL,
	[CLHP_STAMENT_FR_DT] [datetime] NOT NULL,
	[CLHP_STAMENT_TO_DT] [datetime] NOT NULL,
	[CLHP_MED_REC_NO] [char](17) NOT NULL,
	[CLHP_IPCD_METH] [char](1) NOT NULL,
	[AGRG_ID] [char](4) NOT NULL,
	[CLHP_INPUT_AGRG_ID] [char](4) NOT NULL,
	[CLHP_ADM_HOUR_CD] [char](2) NOT NULL,
	[CLHP_ADM_SOURCE] [char](1) NOT NULL,
	[CLHP_DC_HOUR_CD] [char](2) NOT NULL,
	[CLHP_BIRTH_WGT] [smallint] NOT NULL,
	[CLHP_COVD_DAYS] [smallint] NOT NULL,
	[CLHP_ICD_QUAL_IND] [char](1) NOT NULL,
	[CLHP_PRPR_AD_NPI] [varchar](10) NOT NULL,
	[CLHP_PRPR_AD_TAX] [varchar](9) NOT NULL,
	[CLHP_PRPR_OP_NPI] [varchar](10) NOT NULL,
	[CLHP_PRPR_OP_TAX] [varchar](9) NOT NULL,
	[CLHP_PRPR_O1_NPI] [varchar](10) NOT NULL,
	[CLHP_PRPR_O1_TAX] [varchar](9) NOT NULL,
	[CLHP_PRPR_O2_NPI] [varchar](10) NOT NULL,
	[CLHP_PRPR_O2_TAX] [varchar](9) NOT NULL,
	[CLHP_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
	[SYS_LAST_UPD_DTM] [datetime] NULL,
	[SYS_USUS_ID] [varchar](48) NULL,
	[SYS_DBUSER_ID] [varchar](48) NULL,
 CONSTRAINT [CMCX_CLHP_PRIMARY] PRIMARY KEY NONCLUSTERED 
		(
			[CLCL_ID] ASC
		)
) ON [PRIMARY]
GO


CREATE TABLE [stage].[CMC_CLMD_DIAG](
	[CLCL_ID] [char](12) NOT NULL,
	[CLMD_TYPE] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[IDCD_ID] [varchar](10) NOT NULL,
	[CLMD_POA_IND] [char](1) NOT NULL,
	[IDCD_ID_SUB] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS] [varchar](10) NOT NULL,
	[CLMD_LOCK_TOKEN] [smallint] NOT NULL,
 CONSTRAINT [CMCX_CLMD_PRIMARY] PRIMARY KEY NONCLUSTERED 
		(
			[CLCL_ID] ASC,
			[CLMD_TYPE] ASC
		)
) ON [PRIMARY]
GO


CREATE TABLE [stage].[CMC_CLMI_MISC](
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLMI_ITS_SCCF_NO] [char](17) NOT NULL,
	[CLMI_ITS_FEE] [money] NOT NULL,
	[CLMI_ITS_AMT] [money] NOT NULL,
	[CLMI_ITS_CLM_ID] [char](2) NOT NULL,
	[CLMI_ITS_ADM_AMT] [money] NOT NULL,
	[CLMI_ITS_SUB_TYPE] [char](1) NOT NULL,
	[CLMI_ITS_CUR_STS] [char](2) NOT NULL,
	[CLMI_ITS_SB_ID_ACT] [char](17) NOT NULL,
	[CLMI_ITS_NPOS_IND] [char](1) NOT NULL,
	[CLMI_OUTLAB_AMT] [money] NOT NULL,
	[CLMI_ITS_FUNC_CD] [char](2) NOT NULL,
	[CLMI_XREF_SCCF_NO] [char](17) NOT NULL,
	[CLMI_ADJ_RECD_DT] [datetime] NOT NULL,
	[CLMI_ADJ_RSN_CD] [char](3) NOT NULL,
	[CLMI_ITS_SBSB_ID] [char](17) NOT NULL,
	[CLMI_HOST_PLAN_CD] [char](3) NOT NULL,
	[CLMI_LOCAL_PLAN_CD] [char](3) NOT NULL,
	[CLMI_PRCS_SITE_CD] [char](3) NOT NULL,
	[CLMI_PLAN_PAYER_CD] [char](1) NOT NULL,
	[CLMI_PRCE_METH] [char](2) NOT NULL,
	[CLMI_PRCE_PRI_RULE] [char](6) NOT NULL,
	[CLMI_PRCE_SEC_RULE] [char](6) NOT NULL,
	[CLMI_DELIVERY_METH] [char](1) NOT NULL,
	[CLMI_PROGRAM_CODE] [char](1) NOT NULL,
	[CLMI_SUPP_DISC_AMT] [money] NOT NULL,
	[ITPC_ID] [char](8) NOT NULL,
	[CLMI_HOME_PLAN_CD] [char](3) NOT NULL,
	[CLMI_INVEST_IND] [char](1) NOT NULL,
	[CLMI_INVEST_DAYS] [smallint] NOT NULL,
	[CLMI_CARVEOUT_IND] [char](1) NOT NULL,
	[CLMI_CARVEOUT_DAYS] [smallint] NOT NULL,
	[CLMI_INTL_CD] [char](1) NOT NULL,
	[CLMI_SURCHG_AMT] [money] NOT NULL,
	[CLMI_NAT_OOA_CD] [char](1) NOT NULL,
	[CLMI_PMT_RSTRC_IND] [char](1) NOT NULL,
	[CLMI_ADJ_SF_IND] [char](1) NOT NULL,
	[CLMI_SP_ROOM_RATE] [money] NOT NULL,
	[CLMI_PVT_ROOM_RATE] [money] NOT NULL,
	[CLMI_PER_DIEM_RATE] [money] NOT NULL,
	[CLMI_CASE_ALLW_AMT] [money] NOT NULL,
	[CLMI_ASSIGN_BN_IND] [char](1) NOT NULL,
	[CLMI_CFA_DISP_DT] [datetime] NOT NULL,
	[CLMI_PCT_FCTR] [money] NOT NULL,
	[CLMI_ITS_CL_TYPE] [char](2) NOT NULL,
	[CLMI_ATTACH_IND] [char](1) NOT NULL,
	[CLMI_INVEST_BEG_DT] [datetime] NOT NULL,
	[CLMI_INVEST_END_DT] [datetime] NOT NULL,
	[CLMI_CARVE_BEG_DT] [datetime] NOT NULL,
	[CLMI_CARVE_END_DT] [datetime] NOT NULL,
	[CLMI_SPPQ_IND] [char](1) NOT NULL,
	[CLMI_PERF_POS_IND] [char](1) NOT NULL,
	[CLMI_ICALC_DIS_AMT] [money] NOT NULL,
	[CLMI_POS_PRC_IND] [char](3) NOT NULL,
	[CLMI_LINE_BUS_CD] [char](1) NOT NULL,
	[CLMI_ECR_CD] [char](1) NOT NULL,
	[CLMI_835_IND] [char](1) NOT NULL,
	[CLMI_MPPQ_ASGN] [char](1) NOT NULL,
	[CLMI_MPPQ_UNASGN] [char](1) NOT NULL,
	[CLMI_ASO_IND] [char](1) NOT NULL,
	[CLMI_WORK_COMP_IND] [char](1) NOT NULL,
	[CLMI_OPL_PR_ARG_CD] [char](1) NOT NULL,
	[CLMI_STRLN_ADJ_IND] [char](1) NOT NULL,
	[CLMI_DF_CHK_DT] [datetime] NOT NULL,
	[CLMI_DF_CHK_NUM] [char](10) NOT NULL,
	[CLMI_ESTIMATE_IND] [char](1) NOT NULL,
	[CLMI_BOID] [char](4) NOT NULL,
	[CLMI_ADDL_DATA] [varchar](255) NOT NULL,
	[CLMI_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CLMI_PRIMARY] PRIMARY KEY NONCLUSTERED 
		(
			[CLCL_ID] ASC
		)
) ON [PRIMARY]
GO


CREATE TABLE stage.CMC_CLST_STATUS ( 
	[CLCL_ID] [char](12) NOT NULL,
	[CLST_SEQ_NO] [smallint] NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLST_STS] [char](2) NOT NULL,
	[CLMI_ITS_CUR_STS] [char](2) NOT NULL,
	[USUS_ID] [char](10) NOT NULL,
	[CLST_STS_DTM] [datetime] NOT NULL,
	[CLST_MCTR_REAS] [char](4) NOT NULL,
	[CLST_USID_ROUTE] [char](10) NOT NULL,
	[CLST_LOCK_TOKEN] [smallint] NOT NULL
    )
GO

--DROP TABLE stage.CDS_MDTL_MEMB_DTL
CREATE TABLE stage.CDS_MDTL_MEMB_DTL ( 
	[MEME_CK] [int] NOT NULL,
	[MDTL_EARN_DT] [datetime] NOT NULL,
	[CRBD_BAT_ID] [char](8) NOT NULL,
	[CRME_CR_PR_ID] [char](12) NOT NULL,
	[CRPL_POOL_ID] [char](12) NOT NULL,
	[CRFD_FUND_ID] [char](4) NOT NULL,
	[CRME_SEQ_NO] [smallint] NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[CRME_CR_PR_TYPE] [char](1) NOT NULL,
	[CRME_FUND_AMT] [money] NOT NULL,
	[CRME_COV_FROM_DT] [datetime] NOT NULL,
	[CRME_ADJ_PER] [smallint] NOT NULL,
	[CRME_FUND_RATE] [money] NOT NULL,
	[CRME_FUND_PCT] [int] NOT NULL,
	[CRME_CELL_RATE] [money] NOT NULL,
	[CRME_ME_MONTHS] [money] NOT NULL,
	[CRFS_SCHD_ID] [char](12) NOT NULL,
	[CRFD_DESC] [char](70) NOT NULL,
	[MDTL_PERIOD_IND] [char](1) NOT NULL,
	[MDTL_PAY_DT] [datetime] NOT NULL,
	[CRME_PYMT_METH_IND] [char](1) NOT NULL,
	[CRME_PRORATE_RULE] [char](1) NOT NULL,
	[CRME_PAYEE_PR_ID] [char](12) NOT NULL,
	[CRME_PRPR_ID] [char](12) NOT NULL,
	[MDTL_PRPR_NAME] [varchar](55) NOT NULL,
	[MDTL_PRPR_ADDR1] [varchar](40) NOT NULL,
	[MDTL_PRPR_ADDR2] [varchar](40) NOT NULL,
	[MDTL_PRPR_ADDR3] [varchar](40) NOT NULL,
	[MDTL_PRPR_CITY] [varchar](19) NOT NULL,
	[MDTL_PRPR_STATE] [char](2) NOT NULL,
	[MDTL_PRPR_ZIP] [char](11) NOT NULL,
	[MDTL_PRPR_CTRY_CD] [char](4) NOT NULL,
	[MDTL_PRPR_PHONE] [char](20) NOT NULL,
	[MDTL_PRPR_PHON_EXT] [char](4) NOT NULL,
	[NWNW_ID] [char](12) NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[PDDS_MCTR_BCAT] [char](4) NOT NULL,
	[MEME_FIRST_NAME] [varchar](15) NOT NULL,
	[MEME_LAST_NAME] [varchar](35) NOT NULL,
	[MEME_MID_INIT] [char](1) NOT NULL,
	[MDTL_MEME_ADDR1] [varchar](40) NOT NULL,
	[MDTL_MEME_ADDR2] [varchar](40) NOT NULL,
	[MDTL_MEME_ADDR3] [varchar](40) NOT NULL,
	[MDTL_MEME_CITY] [varchar](19) NOT NULL,
	[MDTL_MEME_STATE] [char](2) NOT NULL,
	[MDTL_MEME_ZIP] [char](11) NOT NULL,
	[MDTL_MEME_CTRY_CD] [char](4) NOT NULL,
	[MDTL_MEME_PHONE] [char](20) NOT NULL,
	[MDTL_MEME_PHON_EXT] [char](4) NOT NULL,
	[MEME_ORIG_EFF_DT] [datetime] NOT NULL,
	[MEME_BIRTH_DT] [datetime] NOT NULL,
	[MEME_REL] [char](1) NOT NULL,
	[MEME_SFX] [smallint] NOT NULL,
	[MEME_SEX] [char](1) NOT NULL,
	[MEME_SSN] [char](9) NOT NULL,
	[MEME_HICN] [char](12) NOT NULL,
	[SBSB_ID] [char](9) NOT NULL,
	[SBSB_FIRST_NAME] [varchar](15) NOT NULL,
	[SBSB_LAST_NAME] [varchar](35) NOT NULL,
	[SBSB_MID_INIT] [char](1) NOT NULL,
	[MEPR_PRPR_ID] [char](12) NOT NULL,
	[PRPR_NAME] [varchar](55) NOT NULL,
	[MEPR_EFF_DT] [datetime] NOT NULL,
	[GRGR_CK] [int] NOT NULL,
	[GRGR_ID] [char](8) NOT NULL,
	[GRGR_NAME] [varchar](50) NOT NULL,
	[SGSG_ID] [char](4) NOT NULL,
	[SGSG_NAME] [varchar](50) NOT NULL,
	[CKPY_REF_ID] [char](16) NOT NULL,
	[SBIH_SBSB_ID_ORIG] [char](9) NOT NULL,
	[MDTL_CR_PR_NPI] [char](10) NOT NULL,
	[MDTL_PAYEE_PR_NPI] [char](10) NOT NULL,
	[MDTL_PRPR_NPI] [char](10) NOT NULL,
	[MCRL_MEME_CREL_CD] [char](2) NOT NULL,
	[MCRL_CREL_DESC] [varchar](30) NOT NULL,
	[MDTL_LOCK_TOKEN] [smallint] NOT NULL,
	[LAST_RUN_DATE] [datetime] NOT NULL
--, 
-- CONSTRAINT [CDSX_MDTL_PRIMARY] PRIMARY KEY CLUSTERED 
--	(
--		[MEME_CK] ASC,
--		[MDTL_EARN_DT] ASC,
--		[CRBD_BAT_ID] ASC,
--		[CRME_CR_PR_ID] ASC,
--		[CRPL_POOL_ID] ASC,
--		[CRFD_FUND_ID] ASC,
--		[CRME_SEQ_NO] ASC,
--		[LAST_RUN_DATE] ASC
--	)
)
GO

CREATE INDEX IX_MDTL_LASTRUNDATE ON stage.CDS_MDTL_MEMB_DTL (LAST_RUN_DATE ASC)
GO


--DROP TABLE stage.ZZ_WORKING_HUM_EMAIL
CREATE TABLE stage.ZZ_WORKING_HUM_EMAIL
(
	MEME_CK int NOT NULL,
	EXTU_ID char(15) NOT NULL,
	SYSUSERID int NOT NULL,
	EMAIL varchar(50) NULL,
	FacetsHumMatch varchar(13) NOT NULL,
	HUM_EMAIL_DT datetime NULL
)
GO

CREATE INDEX IX_ZZ_WORKING_HUM_EMAIL_MEME_CK ON stage.ZZ_WORKING_HUM_EMAIL (MEME_CK ASC)
GO

--DROP TABLE stage.AA_CMC_SBAD_ADDR_HISTORICAL
CREATE TABLE stage.AA_CMC_SBAD_ADDR_HISTORICAL
(
	SBSB_CK int NULL,
	SBAD_TYPE char(1) NULL,
	GRGR_CK int NULL,
	SBAD_ADDR1 char(40) NULL,
	SBAD_ADDR2 char(40) NULL,
	SBAD_ADDR3 char(40) NULL,
	SBAD_CITY char(19) NULL,
	SBAD_STATE char(2) NULL,
	SBAD_ZIP char(11) NULL,
	SBAD_COUNTY char(20) NULL,
	SBAD_CTRY_CD char(4) NULL,
	SBAD_PHONE char(20) NULL,
	SBAD_PHONE_EXT char(4) NULL,
	SBAD_FAX char(20) NULL,
	SBAD_FAX_EXT char(4) NULL,
	SBAD_EMAIL char(40) NULL,
	SBAD_CITY_XLOW char(8) NULL,
	SBAD_LOCK_TOKEN smallint NULL,
	ATXR_SOURCE_ID datetime NULL,
	SYS_LAST_UPD_DTM datetime NULL,
	SYS_USUS_ID varchar(48) NULL,
	SYS_DBUSER_ID varchar(48) NULL,
	SBAD_EFF_DT datetime NULL,
	SBAD_TERM_DT datetime NULL,
	LAST_UPDATE_DTM datetime NULL
) 
GO

