use HPXR
GO

--New Tables

/* 
 * TABLE: EMPLOYER_GROUP_YEARMO_FACT 
 */
 
DROP TABLE IF EXISTS EMPLOYER_GROUP_YEARMO_FACT
GO
CREATE TABLE EMPLOYER_GROUP_YEARMO_FACT(
    EMPLOYER_GROUP_YEARMO_FACT_KEY       bigint     NOT NULL,
    YEAR_MONTH                int	    NOT NULL,
	CLASS_KEY				  int	    NOT NULL,
    GROUP_HIST_KEY            bigint       not NULL,
    MED_BUS_SEG_KEY           int          not NULL,
    GRP_KEY                   int          not NULL,
    GRP_SUBGRP_KEY            int          not NULL,
    MED_PROD_KEY              int          not NULL,
    RX_PROD_KEY               int          not NULL,
    VISION_PROD_KEY           int          not NULL,
    DEN_PROD_KEY              int          not NULL,
    MED_PLAN_KEY              int         not  NULL,
    RX_PLAN_KEY               int          not NULL,
    VISION_PLAN_KEY           int          not NULL,
    DEN_PLAN_KEY              int          not NULL,
    --MED_CLASS_KEY             int         NULL,
    --RX_CLASS_KEY              int         NULL,
    --VISION_CLASS_KEY          int         NULL,
    --DEN_CLASS_KEY             int         NULL,
    MED_HIOS_KEY              bigint       not NULL,
    RX_HIOS_KEY               bigint       not NULL,
    VISION_HIOS_KEY           bigint       not NULL,
    DEN_HIOS_KEY              bigint       not NULL,
    MED_AGENT_COMMENT_KEY     int          not NULL,
    MED_AGENCY_COMMENT_KEY    int         not  NULL,
	
	MED_AGENT2_COMMENT_KEY     int         not  NULL,
    MED_AGENCY2_COMMENT_KEY    int         not  NULL,
    
	DEN_AGENT_COMMENT_KEY     int         not  NULL,
    DEN_AGENCY_COMMENT_KEY    int          not NULL,
	
	DEN_AGENT2_COMMENT_KEY     int         NULL,
    DEN_AGENCY2_COMMENT_KEY    int         NULL,
    
	REP_COMMENT_KEY           int         not  NULL,
    MED_BEN_RATE_KEY          bigint      not  NULL,
    RX_BEN_RATE_KEY           bigint     not   NULL,
    DEN_BEN_RATE_KEY       bigint      not  NULL,
    VIS_BEN_RATE_KEY       bigint      not  NULL,
    CHIRO_BEN_RATE_KEY        bigint     not   NULL,
    ALT_CARE_BEN_RATE_KEY     bigint      not  NULL,
    ADTL_ACC_BEN_RATE_KEY     bigint      not  NULL,
    ORTHOD_BEN_RATE_KEY       bigint     not   NULL,
    RATE_AREA_KEY             bigint     not   NULL,
    MED_BEN_LMT_KEY           bigint      NULL,
    MED_COMMISS_RATE_KEY      bigint     not   NULL,
    DEN_COMMISS_RATE_KEY      bigint     not   NULL,
    BEN_COV_KEY               bigint    not    NULL,
	INS_AUDIT_KEY               bigint    not    NULL,
	UPD_AUDIT_KEY               bigint    not    NULL,
    CONSTRAINT EMPLOYER_GROUP_YEARMO_FACT_PK PRIMARY KEY NONCLUSTERED (EMPLOYER_GROUP_YEARMO_FACT_KEY)
)
go

CREATE UNIQUE CLUSTERED INDEX EMPLOYER_GROUP_YEARMO_FACT_AK on EMPLOYER_GROUP_YEARMO_FACT(YEAR_MONTH,CLASS_KEY,GRP_SUBGRP_KEY)
go


IF OBJECT_ID('EMPLOYER_GROUP_YEARMO_FACT') IS NOT NULL
    PRINT '<<< CREATED TABLE EMPLOYER_GROUP_YEARMO_FACT >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE EMPLOYER_GROUP_YEARMO_FACT >>>'
go


DROP TABLE IF EXISTS BEN_LMT_DIM
GO

CREATE TABLE BEN_LMT_DIM(
    BEN_LMT_KEY      bigint    NOT NULL,
    COPAY_AMT        money     NULL,
    COINS_AMT        money     NULL,
    INDIV_DED_AMT    money     NULL,
    INDIV_OOP_AMT    money     NULL,
    EFF_DATE         date      NULL,
    TERM_DT          date      NULL,
    INS_AUDIT_KEY    int       NOT NULL,
    UPD_AUDIT_KEY    int       NOT NULL,
    CONSTRAINT PK_BEN_LMT_DIM PRIMARY KEY CLUSTERED (BEN_LMT_KEY)
)
go



IF OBJECT_ID('BEN_LMT_KEY') IS NOT NULL
    PRINT '<<< CREATED TABLE BEN_LMT_KEY >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE BEN_LMT_KEY >>>'
go

/* 
 * TABLE: BEN_RATE_DIM 
 */
DROP TABLE IF EXISTS BEN_RATE_DIM
GO

CREATE TABLE BEN_RATE_DIM(
    BEN_RATE_KEY            bigint         NOT NULL,
    CONTRACT_RATE_SRCKEY    int            NOT NULL,
	PLAN_NAME				varchar(80)		NULL,
    EE_RATE                 money          NULL,
    ES_RATE                 money          NULL,
    EF_RATE                 money          NULL,
    EC_RATE                 money          NULL,
    EMP_CONT                varchar(30)    NULL,
    EFF_DATE                date           NOT NULL,
    TERM_DATE               date           NOT NULL,
    INS_AUDIT_KEY           int            NOT NULL,
    UPD_AUDIT_KEY           int            NOT NULL,
    CONSTRAINT PK_BEN_RATE_DIM PRIMARY KEY CLUSTERED (BEN_RATE_KEY)
)
go

INSERT INTO BEN_RATE_DIM
	select 
		0
		,-1
		,''
		,null
		,null
		,null
		,null
		,''
		,'1/1/1900'
		,'1/1/1900'
		,0
		,0
GO

IF OBJECT_ID('BEN_RATE_DIM') IS NOT NULL
    PRINT '<<< CREATED TABLE BEN_RATE_DIM >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE BEN_RATE_DIM >>>'
go


/* 
 * TABLE: GROUP_HIST_DIM 
 */
 DROP TABLE IF EXISTS GROUP_HIST_DIM
 GO

CREATE TABLE GROUP_HIST_DIM(
    GROUP_HIST_KEY         bigint          NOT NULL,
    --GRP_SRCKEY           varchar(20)     NULL,
    GRP_SIZE_CD          varchar(2)      NULL,
    GRP_SIZE_NAME          varchar(100)    NULL,
	GRP_CONTIN_CD		varchar(1)      NULL,
	GRP_CONTIN_NAME          varchar(100)    NULL,
    DEN_SELF_FUND_IND    char(1)         NULL,
    DEN_ONLY_IND         char(1)         NULL,
	RETRO_PREM_IND char(1)	NULL,
--    LOB_CD               varchar(3)      NULL,
--    PCP_REQ_IND          char(1)         NULL,
--    REF_REQ_IND          char(1)         NULL,
--    NO_OON_BEN_IND       char(1)         NULL,
    --EFF_DT               date            NULL,
    --TERM_DT              date            NULL,
    INS_AUDIT_KEY        int             NOT NULL,
    UPD_AUDIT_KEY        int             NOT NULL,
    CONSTRAINT PK_GROUP_HIST_DIM PRIMARY KEY CLUSTERED (GROUP_HIST_KEY)
)
go



IF OBJECT_ID('GROUP_HIST_DIM') IS NOT NULL
    PRINT '<<< CREATED TABLE GROUP_HIST_DIM >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE GROUP_HIST_DIM >>>'
go




/* 
 * TABLE: RATE_AREA_DIM 
 */

 drop table if exists RATE_AREA_DIM
 GO

CREATE TABLE RATE_AREA_DIM(
    RATE_AREA_KEY           bigint          NOT NULL,
    PS_RATING_AREA_CD       varchar(4)      NULL,
    PSE_RATING_AREA_CD     varchar(4)    NULL,
    CMS_RATING_AREA_CD      varchar(4)      NULL,
    --CMS_RATING_AREA_NAME    varchar(100)    NULL,
    ACA_RATING_AREA_CD      varchar(10)     NULL,
    --ACA_RATING_AREA_NAME    varchar(100)    NULL,
    INS_AUDIT_KEY           int             NOT NULL,
    UPD_AUDIT_KEY           int             NOT NULL,
    CONSTRAINT PK_RATE_AREA_DIM PRIMARY KEY CLUSTERED (RATE_AREA_KEY)
)
go



IF OBJECT_ID('RATE_AREA_DIM') IS NOT NULL
    PRINT '<<< CREATED TABLE RATE_AREA_DIM >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE RATE_AREA_DIM >>>'
go

INSERT INTO RATE_AREA_DIM
select
	0
	,''
	,''
	,''
	,''
	,0
	,0


/* 
 * TABLE: COMMISS_RATE_DIM 
 */
DROP TABLE IF EXISTS COMMISS_RATE_DIM
GO
CREATE TABLE COMMISS_RATE_DIM(
    COMMISS_RATE_KEY    bigint         NOT NULL,
	COMMISS_TYPE	varchar(10) not null,
    COMMISS_CALC_METHOD_CD           varchar(1)    not NULL,
	COMMISS_CALC_METHOD_DESC           varchar(250)   not NULL,
    COMMISS_FLAT_AMT    money          NULL,
    COMMISS_PCT         decimal(12,6)          NULL,
	INS_AUDIT_KEY int not null,
	UPD_AUDIT_KEY int not null,
    CONSTRAINT PK_COMMISS_RATE_DIM PRIMARY KEY NONCLUSTERED (COMMISS_RATE_KEY)
)
go

INSERT INTO COMMISS_RATE_DIM
select
	0
	,''
	,''
	,''
	,null
	,null
	,0
	,0
GO



IF OBJECT_ID('COMMISS_RATE_DIM') IS NOT NULL
    PRINT '<<< CREATED TABLE COMMISS_RATE_DIM >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE COMMISS_RATE_DIM >>>'
go



DROP TABLE IF EXISTS BEN_COV_DIM
GO
CREATE TABLE BEN_COV_DIM(
    BEN_COV_KEY               bigint     NOT NULL,
    MED_BEN_IND               char(1)    NULL,
    RX_BEN_IND                char(1)    NULL,
    VIS_BEN_IND               char(1)    NULL,
    VIS_EXAM_ONLY_BEN_IND     char(1)    NULL,
    DEN_BEN_IND               char(1)    NULL,
    DEN_PREV_ONLY_BEN_IND     char(1)    NULL,
    ORTHOD_BEN_IND            char(1)    NULL,
    --PREV_CARE_ONLY_BEN_IND    char(1)    NULL,
    ADTL_ACCID_BEN_IND        char(1)    NULL,
    CHIRO_BEN_IND             char(1)    NULL,
    ALT_CARE_BEN_IND          char(1)    NULL,
    PED_DEN_BEN_IND           char(1)    NULL,
    PED_VIS_BEN_IND           char(1)    NULL,
    RX_PART_B_ONLY_BEN_IND    char(1)    NULL,
	INS_AUDIT_KEY				int NULL,
	UPD_AUDIT_KEY				int NULL,
    CONSTRAINT PK_BEN_COV_DIM PRIMARY KEY NONCLUSTERED (BEN_COV_KEY)
)
go

 DROP TABLE IF EXISTS HPXR_STAGE.stage.BEN_COV_STAGE
 GO


CREATE TABLE HPXR_STAGE.stage.BEN_COV_STAGE
(
	GRP_ID	varchar(20) null,
	PROD_ID varchar(20) null,
	CLASS_ID	varchar(20) null,
	CLASS_PLAN_ID varchar(20) null,
	PROD_CAT_CD varchar(1) null,
	YEAR_MONTH int,

	[MED_BEN_IND] [char](1) NULL,
	[RX_BEN_IND] [char](1) NULL,
	[VIS_BEN_IND] [char](1) NULL,
	[VIS_EXAM_ONLY_BEN_IND] [char](1) NULL,
	[DEN_BEN_IND] [char](1) NULL,
	[DEN_PREV_ONLY_BEN_IND] [char](1) NULL,
	[ORTHOD_BEN_IND] [char](1) NULL,
	[ADTL_ACCID_BEN_IND] [char](1) NULL,
	[CHIRO_BEN_IND] [char](1) NULL,
	[ALT_CARE_BEN_IND] [char](1) NULL,
	[PED_DEN_BEN_IND] [char](1) NULL,
	[PED_VIS_BEN_IND] [char](1) NULL,
	[RX_PART_B_ONLY_BEN_IND] [char](1) NULL,
	
)

GO




 DROP TABLE IF EXISTS HPXR_STAGE.stage.GROUP_HIST_STAGE
 GO

CREATE TABLE HPXR_STAGE.stage.GROUP_HIST_STAGE(
    
    GRP_ID	varchar(20) NULL,
	SUBGRP_ID	varchar(20) NULL,
	MCARE_CONT	varchar(20) NULL,
	RETRO_CSCS_ID	varchar(4) null,
	RETRO_MEDICAL_PDPD_ID	varchar(12) null,
	YEAR_MONTH int,
	GRP_SIZE_CD          varchar(2)      NULL,
	GRP_CONTIN_CD		varchar(1)      NULL,	
    DEN_SELF_FUND_IND    char(1)         NULL,
	DEN_ONLY_IND			  char(1)	NULL,

)
go



CREATE CLUSTERED INDEX IX01_GROUP_HIST_STAGE on HPXR_STAGE.stage.GROUP_HIST_STAGE(
	YEAR_MONTH
	,GRP_ID
	,SUBGRP_ID
	,MCARE_CONT
	,RETRO_CSCS_ID
	,RETRO_MEDICAL_PDPD_ID
	,GRP_SIZE_CD
	,GRP_CONTIN_CD
	,DEN_SELF_FUND_IND
	,DEN_ONLY_IND
	)
GO
/* 
 * VIEW: vwDimBenefitLimit 
 */

 --DROP TABLE IF EXISTS HPXR_STAGE.stage.DistinctEligForGroupYearMoFact
 --GO
 --CREATE TABLE HPXR_STAGE.stage.DistinctEligForGroupYearMoFact
 --(
	-- YEAR_MONTH int not null
	-- ,GRGR_CK int not null
	-- ,SGSG_CK int not null
	-- ,CSCS_ID varchar(4) not null
	-- ,CSPD_CAT_Medical varchar (1) null
	-- ,CSCS_ID_Medical varchar (4) null
	-- ,CSPI_ID_Medical varchar(8) null
	-- ,PDPD_ID_Medical varchar(8) null
	-- ,CSPD_CAT_Rx varchar (1) null
	-- ,CSCS_ID_Rx varchar (4) null
	-- ,CSPI_ID_Rx varchar(8) null
	-- ,PDPD_ID_Rx varchar(8) null
	-- ,CSPD_CAT_Dental varchar (1) null
	-- ,CSCS_ID_Dental varchar (4) null
	-- ,CSPI_ID_Dental varchar(8) null
	-- ,PDPD_ID_Dental varchar(8) null

	-- ,CSPD_CAT_Vision varchar (1) null
	-- ,CSCS_ID_Vision varchar (4) null
	-- ,CSPI_ID_Vision varchar(8) null
	-- ,PDPD_ID_Vision varchar(8) null
	-- --CONSTRAINT PK_DistinctEligForGroupYearMoFact PRIMARY KEY CLUSTERED (YEAR_MONTH,GRGR_CK,SGSG_CK,CSCS_ID)
 --)
 --GO

--Foregin Keys
/* 
 * TABLE: EMPLOYER_GROUP_YEARMO_FACT 
 */

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_PROD_KEY
    FOREIGN KEY (MED_PROD_KEY)
    REFERENCES PRODUCT_DIM(PROD_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_RX_PROD_KEY
    FOREIGN KEY (RX_PROD_KEY)
    REFERENCES PRODUCT_DIM(PROD_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_DEN_PROD_KEY 
    FOREIGN KEY (DEN_PROD_KEY)
    REFERENCES PRODUCT_DIM(PROD_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_VISION_PROD_KEY
    FOREIGN KEY (VISION_PROD_KEY)
    REFERENCES PRODUCT_DIM(PROD_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_GRP_KEY 
    FOREIGN KEY (GRP_KEY)
    REFERENCES GROUP_SUBGRP_DIM(GRP_SUBGRP_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_PLAN_KEY 
    FOREIGN KEY (MED_PLAN_KEY)
    REFERENCES PLAN_DIM(PLAN_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_RX_PLAN_KEY 
    FOREIGN KEY (RX_PLAN_KEY)
    REFERENCES PLAN_DIM(PLAN_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_DEN_PLAN_KEY 
    FOREIGN KEY (DEN_PLAN_KEY)
    REFERENCES PLAN_DIM(PLAN_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_VISION_PLAN_KEY 
    FOREIGN KEY (VISION_PLAN_KEY)
    REFERENCES PLAN_DIM(PLAN_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_CLASS_KEY 
    FOREIGN KEY (CLASS_KEY)
    REFERENCES CLASS_DIM(CLASS_KEY)
go


ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_BUS_SEG_KEY 
    FOREIGN KEY (MED_BUS_SEG_KEY)
    REFERENCES BUS_SEG_DIM(BUS_SEG_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_HIOS_KEY 
    FOREIGN KEY (MED_HIOS_KEY)
    REFERENCES HIOS_DIM(HIOS_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_DEN_AGENT_COMMENT_KEY 
    FOREIGN KEY (DEN_AGENT_COMMENT_KEY)
    REFERENCES COMMENT_DIM(COMMENT_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_AGENT_COMMENT_KEY 
    FOREIGN KEY (MED_AGENT_COMMENT_KEY)
    REFERENCES COMMENT_DIM(COMMENT_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_AGENCY_COMMENT_KEY 
    FOREIGN KEY (MED_AGENCY_COMMENT_KEY)
    REFERENCES COMMENT_DIM(COMMENT_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_DEN_AGENCY_COMMENT_KEY 
    FOREIGN KEY (DEN_AGENCY_COMMENT_KEY)
    REFERENCES COMMENT_DIM(COMMENT_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_DEN_AGENT2_COMMENT_KEY 
    FOREIGN KEY (DEN_AGENT2_COMMENT_KEY)
    REFERENCES COMMENT_DIM(COMMENT_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_AGENT2_COMMENT_KEY 
    FOREIGN KEY (MED_AGENT2_COMMENT_KEY)
    REFERENCES COMMENT_DIM(COMMENT_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_AGENCY2_COMMENT_KEY 
    FOREIGN KEY (MED_AGENCY2_COMMENT_KEY)
    REFERENCES COMMENT_DIM(COMMENT_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_DEN_AGENCY2_COMMENT_KEY 
    FOREIGN KEY (DEN_AGENCY2_COMMENT_KEY)
    REFERENCES COMMENT_DIM(COMMENT_KEY)
go



ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_BEN_RATE_KEY 
    FOREIGN KEY (MED_BEN_RATE_KEY)
    REFERENCES BEN_RATE_DIM(BEN_RATE_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_RX_BEN_RATE_KEY 
    FOREIGN KEY (RX_BEN_RATE_KEY)
    REFERENCES BEN_RATE_DIM(BEN_RATE_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_VISION_BEN_RATE_KEY 
    FOREIGN KEY (VIS_BEN_RATE_KEY)
    REFERENCES BEN_RATE_DIM(BEN_RATE_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_DENTAL_BEN_RATE_KEY 
    FOREIGN KEY (DEN_BEN_RATE_KEY)
    REFERENCES BEN_RATE_DIM(BEN_RATE_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_RATE_AREA_KEY 
    FOREIGN KEY (RATE_AREA_KEY)
    REFERENCES RATE_AREA_DIM(RATE_AREA_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_CHIRO_BEN_RATE_KEY 
    FOREIGN KEY (CHIRO_BEN_RATE_KEY)
    REFERENCES BEN_RATE_DIM(BEN_RATE_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_ALT_CARE_BEN_RATE_KEY 
    FOREIGN KEY (ALT_CARE_BEN_RATE_KEY)
    REFERENCES BEN_RATE_DIM(BEN_RATE_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_ADTL_ACC_BEN_RATE_KEY 
    FOREIGN KEY (ADTL_ACC_BEN_RATE_KEY)
    REFERENCES BEN_RATE_DIM(BEN_RATE_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_ORTHOD_BEN_RATE_KEY 
    FOREIGN KEY (ORTHOD_BEN_RATE_KEY)
    REFERENCES BEN_RATE_DIM(BEN_RATE_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_RX_HIOS_KEY 
    FOREIGN KEY (RX_HIOS_KEY)
    REFERENCES HIOS_DIM(HIOS_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_VISION_HIOS_KEY 
    FOREIGN KEY (VISION_HIOS_KEY)
    REFERENCES HIOS_DIM(HIOS_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_DEN_HIOS_KEY 
    FOREIGN KEY (DEN_HIOS_KEY)
    REFERENCES HIOS_DIM(HIOS_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_GROUP_HIST_KEY 
    FOREIGN KEY (GROUP_HIST_KEY)
    REFERENCES GROUP_HIST_DIM(GROUP_HIST_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_GRP_SUBGRP_KEY 
    FOREIGN KEY (GRP_SUBGRP_KEY)
    REFERENCES GROUP_SUBGRP_DIM(GRP_SUBGRP_KEY)
go


ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_BEN_LMT_KEY 
    FOREIGN KEY (MED_BEN_LMT_KEY)
    REFERENCES BEN_LMT_DIM(BEN_LMT_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_REP_COMMENT_KEY 
    FOREIGN KEY (REP_COMMENT_KEY)
    REFERENCES COMMENT_DIM(COMMENT_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_MED_COMMISS_RATE_KEY 
    FOREIGN KEY (MED_COMMISS_RATE_KEY)
    REFERENCES COMMISS_RATE_DIM(COMMISS_RATE_KEY)
go

ALTER TABLE EMPLOYER_GROUP_YEARMO_FACT ADD CONSTRAINT FK_EMPLOYER_GROUP_YEARMO_FACT_DEN_COMMISS_RATE_KEY 
    FOREIGN KEY (DEN_COMMISS_RATE_KEY)
    REFERENCES COMMISS_RATE_DIM(COMMISS_RATE_KEY)
go

ALTER TABLE [dbo].[EMPLOYER_GROUP_YEARMO_FACT] ADD  CONSTRAINT [FK_EMPLOYER_GROUP_YEARMO_FACT_BEN_COV_KEY] FOREIGN KEY(BEN_COV_KEY)
REFERENCES [dbo].BEN_COV_DIM (BEN_COV_KEY)
GO


--Alter Existing Tables
/* 
 * TABLE: GROUP_SUBGRP_DIM 
 */

ALTER TABLE GROUP_SUBGRP_DIM ADD 
  
    INDUST_CD                  int             NULL,
    INDUST_NAME               varchar(250)    NULL,
    SIC_CD                    int             NULL,
    SIC_NAME                  varchar(250)    NULL,
	POLICY_ORIG_EFF_DT			datetime	null
    --ACQ_IND                   char(1)         NULL,
    --ACQ_FROM                  varchar(100)    NULL

go


IF OBJECT_ID('GROUP_SUBGRP_DIM') IS NOT NULL
    PRINT '<<< ALTER TABLE GROUP_SUBGRP_DIM >>>'
ELSE
    PRINT '<<< FAILED ALTERING TABLE GROUP_SUBGRP_DIM >>>'
go

/* 
 * TABLE: PRODUCT_DIM 
 */

ALTER TABLE PRODUCT_DIM
	ADD
		PCP_REQ_IND char(1) NULL,
		REF_REQ_IND char(1) NULL,
		NO_OON_BEN_IND char(1) NULL,
		LOB_CD varchar(3) NULL,
		AUA_PROD_DESC varchar(100) NULL



IF OBJECT_ID('PRODUCT_DIM') IS NOT NULL
    PRINT '<<< ALTER TABLE PRODUCT_DIM >>>'
ELSE
    PRINT '<<< FAILED ALTERING TABLE PRODUCT_DIM >>>'
go



ALTER TABLE HIOS_DIM
	ADD 
		EXCHANGE_CERTIFIED_IND char(1) NULL
GO

UPDATE HIOS_DIM
set EXCHANGE_CERTIFIED_IND = 'U'
GO

UPDATE HIOS_DIM
set EXCHANGE_CERTIFIED_IND = 'N'
where HIOS_KEY = 0


ALTER TABLE CLASS_DIM
	ADD COBRA_RETIREE_CD varchar(1)
		,COBRA_RETIREE_DESC varchar(10)
GO

UPDATE CLASS_DIM
SET COBRA_RETIREE_CD = ''
	,COBRA_RETIREE_DESC = ''
where CLASS_KEY = 0
GO

--Views (note that existing views are updated in the "User Friendly Viws" script in TFS
DROP VIEW IF EXISTS dw.vwDimBenefitLimit
GO
CREATE VIEW dw.vwDimBenefitLimit AS
	SELECT
		BEN_LMT_KEY as DimBenefitLimitKey
		,COPAY_AMT as CopayAmount
		,COINS_AMT as CoinsuranceAmount
		,INDIV_DED_AMT as IndividualDeductibleAmount
		,INDIV_OOP_AMT as IndividualOOP_Amount
		,EFF_DATE as EffectiveDate
		,TERM_DT as TermDate
		,INS_AUDIT_KEY as InsertDimAuditKey
		,UPD_AUDIT_KEY as UpdateDimAuditKey
	FROM BEN_LMT_DIM
go

IF OBJECT_ID('dw.vwDimBenefitLimit') IS NOT NULL
    PRINT '<<< CREATED VIEW vwDimBenefitLimit >>>'
ELSE
    PRINT '<<< FAILED CREATING VIEW vwDimBenefitLimit >>>'
go

/* 
 * VIEW: vwDimBenefitRate 
 */
DROP VIEW IF EXISTS dw.vwDimBenefitRate
GO
CREATE VIEW dw.vwDimBenefitRate AS
SELECT
	BEN_RATE_KEY as DimBenefitRateKey
	,CONTRACT_RATE_SRCKEY as ContractRateSourceKey
	,PLAN_NAME as BenefitPlanName
	,EE_RATE as EE_Rate
	,ES_RATE as ES_Rate
	,EF_RATE as EF_Rate
	,EC_RATE as EC_Rate
	,EMP_CONT as EmployerContribution
	,EFF_DATE as RateEffectiveDate
	,TERM_DATE as RateTermDate
	,INS_AUDIT_KEY as InsertDimAuditKey
	,UPD_AUDIT_KEY as UpdateDimAuditKey
FROM BEN_RATE_DIM
go

IF OBJECT_ID('dw.vwDimBenefitRate') IS NOT NULL
    PRINT '<<< CREATED VIEW vwDimBenefitRate >>>'
ELSE
    PRINT '<<< FAILED CREATING VIEW vwDimBenefitRate >>>'
go

/* 
 * VIEW: vwDimCommissionRate 
 */

DROP VIEW IF EXISTS dw.vwDimCommissionRate
GO
CREATE VIEW dw.vwDimCommissionRate AS
SELECT
	COMMISS_RATE_KEY as DimCommisionRateKey
	,COMMISS_TYPE as CommissionType
	,COMMISS_CALC_METHOD_CD as CommissionCalculationMethodCode
	,COMMISS_CALC_METHOD_DESC as CommissionCalculationMethodDescription
	,COMMISS_FLAT_AMT as CommissionFlatAmount
	,COMMISS_PCT as CommissionPercentage
	,INS_AUDIT_KEY as InsertDimAuditKey
	,UPD_AUDIT_KEY as UpdateDimAuditKey
FROM COMMISS_RATE_DIM
go

IF OBJECT_ID('dw.vwDimCommissionRate') IS NOT NULL
    PRINT '<<< CREATED VIEW vwDimCommissionRate >>>'
ELSE
    PRINT '<<< FAILED CREATING VIEW vwDimCommissionRate >>>'
go

/* 
 * VIEW: vwDimGroupHistoryKey 
 */

DROP VIEW IF EXISTS dw.vwDimGroupHistory
GO

CREATE VIEW dw.vwDimGroupHistory AS
SELECT
	GROUP_HIST_KEY as DimGroupHistoryKey
	,GRP_SIZE_CD as GroupSizeCode
	,GRP_SIZE_NAME as GroupSizeName
	,GRP_CONTIN_CD as GroupContinuationCode
	,GRP_CONTIN_NAME as GroupContinuationName
	,DEN_SELF_FUND_IND as DentalSelfFundedFlag
	,DEN_ONLY_IND as DentalOnlyFlag
	,RETRO_PREM_IND as RetroPremiumiumFlag
	,INS_AUDIT_KEY as InsertDimAuditKey
	,UPD_AUDIT_KEY as UpdateDimAuditKey
FROM GROUP_HIST_DIM
go

IF OBJECT_ID('dw.vwDimGroupHistory') IS NOT NULL
    PRINT '<<< CREATED VIEW vwDimGroupHistory >>>'
ELSE
    PRINT '<<< FAILED CREATING VIEW vwDimGroupHistory >>>'
go

/* 
 * VIEW: vwDimRateArea 
 */
DROP VIEW IF EXISTS dw.vwDimRateArea
GO
CREATE VIEW dw.vwDimRateArea AS
SELECT
	RATE_AREA_KEY as DimRateAreaKey
	,PS_RATING_AREA_CD as PS_RatingAreaCode
	,PSE_RATING_AREA_CD as PSE_RatingAreaCode
	,CMS_RATING_AREA_CD as CMS_RatingAreaCode		
	,ACA_RATING_AREA_CD as ACA_RatingAreaCode
	,INS_AUDIT_KEY as InsertDimAuditKey
	,UPD_AUDIT_KEY as UpdateDimAuditKey
FROM RATE_AREA_DIM
go

IF OBJECT_ID('dw.vwDimRateArea') IS NOT NULL
    PRINT '<<< CREATED VIEW vwDimRateArea >>>'
ELSE
    PRINT '<<< FAILED CREATING VIEW vwDimRateArea >>>'
go

/* 
 * VIEW: vwFactEmployerGroupYearMonth 
 */

DROP VIEW IF EXISTS dw.vwFactEmployerGroupYearMonth
GO
CREATE VIEW dw.vwFactEmployerGroupYearMonth AS
SELECT 
	EMPLOYER_GROUP_YEARMO_FACT_KEY as FactGroupYearMonthKey
	,YEAR_MONTH as YearMonth
	,CLASS_KEY as DimClassKey
	,GROUP_HIST_KEY as DimGroupHistoryKey
	,MED_BUS_SEG_KEY as MedicalDimBusinessSegmentDetailKey
	,GRP_KEY as GroupDimGroupSubgroupKey
	,GRP_SUBGRP_KEY as SubgroupDimGroupSubgroupKey
	,MED_PROD_KEY as MedicalDimProductKey
	,RX_PROD_KEY as PharmacyDimProductKey
	,VISION_PROD_KEY as VisionDimProductKey
	,DEN_PROD_KEY as DentalDimProductKey
	,MED_PLAN_KEY as MedicalDimPlanKey
	,RX_PLAN_KEY as PharmacyDimPlanKey
	,VISION_PLAN_KEY as VisionDimPlanKey
	,DEN_PLAN_KEY as DentalDimPlanKey
	,MED_HIOS_KEY as MedicalDimHIOS_Key
	,RX_HIOS_KEY as PharmacyDimHIOS_Key
	,VISION_HIOS_KEY as VisionDimHIOS_Key
	,DEN_HIOS_KEY as DentalDimHIOS_Key
	,MED_AGENT_COMMENT_KEY as MedicalAgentDimCommissionEntityKey
	,MED_AGENCY_COMMENT_KEY as MedicalAgencyDimCommissionEntityKey
	,MED_AGENT2_COMMENT_KEY as MedicalAgent2DimCommissionEntityKey
	,MED_AGENCY2_COMMENT_KEY as MedicalAgency2DimCommissionEntityKey
	,DEN_AGENT_COMMENT_KEY as DentalAgentDimCommissionEntityKey
	,DEN_AGENCY_COMMENT_KEY as DentalAgencyDimCommissionEntityKey
	,DEN_AGENT2_COMMENT_KEY as DentalAgent2DimCommissionEntityKey
	,DEN_AGENCY2_COMMENT_KEY as DentalAgency2DimCommissionEntityKey
	,REP_COMMENT_KEY as RepresentativeDimCommissionEntityKey
	,MED_BEN_RATE_KEY as MedicalDimBenefitRateKey
	,RX_BEN_RATE_KEY as PharmacyDimBenefitRateKey
	,DEN_BEN_RATE_KEY as DentalDimBenefitRateKey
	,VIS_BEN_RATE_KEY as VisionDimBenefitRateKey
	,CHIRO_BEN_RATE_KEY as ChiropracticDimBenefitRateKey
	,ALT_CARE_BEN_RATE_KEY as AlternativeCareDimBenefitRateKey
	,ADTL_ACC_BEN_RATE_KEY as AdditionalAccidentDimBenefitRateKey
	,ORTHOD_BEN_RATE_KEY as OrthodonticDimBenefitRateKey
	,RATE_AREA_KEY as DimRateAreaKey
	,MED_BEN_LMT_KEY as MedicalDimBenefitKey
	,MED_COMMISS_RATE_KEY as MedicalDimCommissionRateKey
	,DEN_COMMISS_RATE_KEY as DentalDimCommissionRateKey
	,BEN_COV_KEY as DimBenefitCoverageKey
	,INS_AUDIT_KEY as InsertDimAuditKey
	,UPD_AUDIT_KEY as UpdateDimAuditKey
FROM EMPLOYER_GROUP_YEARMO_FACT
go

IF OBJECT_ID('dw.vwFactEmployerGroupYearMonth') IS NOT NULL
    PRINT '<<< CREATED VIEW vwFactEmployerGroupYearMonth >>>'
ELSE
    PRINT '<<< FAILED CREATING VIEW vwFactEmployerGroupYearMonth >>>'
go

/* 
 * VIEW: vwDimBenefitCoverage 
 */
DROP VIEW IF EXISTS dw.vwDimBenefitCoverage
GO
CREATE VIEW dw.vwDimBenefitCoverage AS
SELECT
	[BEN_COV_KEY] as DimBenefitCoverageKey
	,[MED_BEN_IND] as MedicalBenefitFlag
	,[RX_BEN_IND] as RxBenefitFlag
	,[RX_PART_B_ONLY_BEN_IND] as RxPartBOnlyBenefitFlag
	,[VIS_BEN_IND] as VisionBenefitFlag
	,[PED_VIS_BEN_IND] as PediatricVisionBenefitFlag
	,[VIS_EXAM_ONLY_BEN_IND] as VisionExamOnlyBenefitFlag
	,[DEN_BEN_IND] as DentalBenefitFlag
	,[PED_DEN_BEN_IND] as PediatricDentalBenefitFlag
	,[DEN_PREV_ONLY_BEN_IND] as DentalPreventiveOnlyBenefitFlag
	--,[DEN_ONLY_IND] as DentalBenefitOnlyFlag
	,[ORTHOD_BEN_IND] as OrthodontiaBenefitFlag
	,[ADTL_ACCID_BEN_IND] as AdditionalAccidentBenefitFlag
	,[CHIRO_BEN_IND] as ChiropracticBenefitFlag
	,[ALT_CARE_BEN_IND] as AlternativeCareBenefitFlag
	,INS_AUDIT_KEY as InsertDimAuditKey
	,UPD_AUDIT_KEY as UpdateDimAuditKey
FROM BEN_COV_DIM
go

IF OBJECT_ID('dw.vwDimBenefitCoverage') IS NOT NULL
    PRINT '<<< CREATED VIEW vwDimBenefitCoverage >>>'
ELSE
    PRINT '<<< FAILED CREATING VIEW vwDimBenefitCoverage >>>'
go


DROP VIEW IF EXISTS dw.vwDimClass 
GO 
CREATE VIEW dw.vwDimClass AS

	SELECT 
		 CLASS_KEY    	 AS DimClassKey
		,GRP_SRCKEY   	 AS GroupSourceKey
		,CLASS_ID     	 AS ClassID
		,CLASS_DESC   	 AS ClassDescription
		,COBRA_RETIREE_CD as CobraRetireeCode
		,COBRA_RETIREE_DESC as CobraRetireeDescription
		,INS_AUDIT_KEY	 AS InsertDimAuditKey
		,UPD_AUDIT_KEY	 AS UpdateDimAuditKey
		
	FROM dbo.CLASS_DIM

GO


/****** Object:  Table [stage].[EligibilityCombintationsFlattened]    Script Date: 10/24/2019 2:27:58 PM ******/
DROP TABLE IF EXISTS HPXR_STAGE.[stage].[EligibilityCombinationsFlattened]
GO

/****** Object:  Table [stage].[EligibilityCombintationsFlattened]    Script Date: 10/24/2019 2:27:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE HPXR_STAGE.[stage].[EligibilityCombinationsFlattened](
	[YEAR_MONTH] [int] NULL,
		[YEAR_MONTH_1ST] date NULL,
	[GRGR_CK] [int] NULL,
	GRGR_ID	varchar(20) NULL,
	[SGSG_CK] [int] NOT NULL,
	SGSG_ID	varchar(20) NULL,
	[CSCS_ID] [varchar](10) NOT NULL,
	[CSPD_CAT_Medical] [char](1) NULL,
	[CSCS_ID_Medical] [varchar](10) NULL,
	[CSPI_ID_Medical] [varchar](10) NULL,
	[PDPD_ID_Medical] [varchar](12) NULL,
	[CSPD_CAT_Rx] [char](1) NULL,
	[CSCS_ID_Rx] [varchar](10) NULL,
	[CSPI_ID_Rx] [varchar](10) NULL,
	[PDPD_ID_Rx] [varchar](12) NULL,
	[CSPD_CAT_Dental] [char](1) NULL,
	[CSCS_ID_Dental] [varchar](10) NULL,
	[CSPI_ID_Dental] [varchar](10) NULL,
	[PDPD_ID_Dental] [varchar](12) NULL,
	[CSPD_CAT_Vision] [char](1) NULL,
	[CSCS_ID_Vision] [varchar](10) NULL,
	[CSPI_ID_Vision] [varchar](10) NULL,
	[PDPD_ID_Vision] [varchar](12) NULL,
	[GroupRepresentativeRecordFlag] [varchar](1) NOT NULL
) ON [PRIMARY]
GO


/****** Object:  Table [stage].[EligibilityCombinations]    Script Date: 10/24/2019 2:29:54 PM ******/
DROP TABLE IF EXISTS HPXR_STAGE.[stage].[EligibilityCombinations]
GO

/****** Object:  Table [stage].[EligibilityCombinations]    Script Date: 10/24/2019 2:29:54 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE HPXR_STAGE.[stage].[EligibilityCombinations](
	[GRGR_CK] [int] NOT NULL,
	GRGR_ID	varchar(20) NULL,
	[CSCS_ID] [char](4) NOT NULL,
	[CSPD_CAT] [char](1) NOT NULL,
	[SGSG_CK] [int] NOT NULL,
	SGSG_ID	varchar(20) NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[YEAR_MONTH] [int] NULL,
	[YEAR_MONTH_1ST] date NULL,
	[GroupRepresentativeRecordFlag] [varchar](1) NOT NULL
) ON [PRIMARY]
GO

/****** Object:  Table [stage].[EligibilityCombintationsFlattened]    Script Date: 10/28/2019 3:58:23 PM ******/
DROP TABLE IF EXISTS HPXR_STAGE.[stage].EligibilityCombinationsFlattenedGroupLoad
GO

/****** Object:  Table [stage].[EligibilityCombintationsFlattened]    Script Date: 10/28/2019 3:58:23 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE HPXR_STAGE.[stage].EligibilityCombinationsFlattenedGroupLoad(
	[YEAR_MONTH] [int] NULL,
	[YEAR_MONTH_1ST] [date] NULL,
	[GRGR_CK] [int] NULL,
	[GRGR_ID] [varchar](20) NULL,
	[SGSG_CK] [int] NOT NULL,
	[SGSG_ID] [varchar](20) NULL,
	[CSCS_ID] [varchar](10) NOT NULL,
	[CSPD_CAT_Medical] [char](1) NULL,
	[CSCS_ID_Medical] [varchar](10) NULL,
	[CSPI_ID_Medical] [varchar](10) NULL,
	[PDPD_ID_Medical] [varchar](12) NULL,
	[CSPD_CAT_Rx] [char](1) NULL,
	[CSCS_ID_Rx] [varchar](10) NULL,
	[CSPI_ID_Rx] [varchar](10) NULL,
	[PDPD_ID_Rx] [varchar](12) NULL,
	[CSPD_CAT_Dental] [char](1) NULL,
	[CSCS_ID_Dental] [varchar](10) NULL,
	[CSPI_ID_Dental] [varchar](10) NULL,
	[PDPD_ID_Dental] [varchar](12) NULL,
	[CSPD_CAT_Vision] [char](1) NULL,
	[CSCS_ID_Vision] [varchar](10) NULL,
	[CSPI_ID_Vision] [varchar](10) NULL,
	[PDPD_ID_Vision] [varchar](12) NULL,
	[GroupRepresentativeRecordFlag] [varchar](1) NOT NULL,
	
	[COCE_ID_PrimaryMedical] [char](12) NULL,
	[COCE_ID_RELATION_PrimaryMedical] [char](12) NULL,
	[COCE_ID_SecondaryMedical] [char](12) NULL,
	[COCE_ID_RELATION_SecondaryMedical] [char](12) NULL,

	[COCE_ID_PrimaryDental] [char](12) NULL,
	[COCE_ID_RELATION_PrimaryDental] [char](12) NULL,
	[COCE_ID_SecondaryDental] [char](12) NULL,
	[COCE_ID_RELATION_SecondaryDental] [char](12) NULL,

	[ADTL_ACCID_BEN_IND] [char](1) NULL,
	[ALT_CARE_BEN_IND] [char](1) NULL,
	[CHIRO_BEN_IND] [char](1) NULL,
	[MED_BEN_IND] [char](1) NULL,
	[RX_BEN_IND] [char](1) NULL,
	[RX_PART_B_ONLY_BEN_IND] [char](1) NULL,
	[PED_VIS_BEN_IND] [char](1) NULL,
	[VIS_BEN_IND] [char](1) NULL,
	[VIS_EXAM_ONLY_BEN_IND] [char](1) NULL,
	[DEN_BEN_IND] [char](1) NULL,
	[DEN_PREV_ONLY_BEN_IND] [char](1) NULL,
	[PED_DEN_BEN_IND] [char](1) NULL,
	[ORTHOD_BEN_IND] [char](1) NULL,
	[SalesRepIDAsAgency] [varchar](12) NULL,
	[DEN_ONLY_IND] [char](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[GRP_SIZE_CD] [varchar](2) NULL,
	RETRO_PREMIUM_IND [char](1) NULL,
	[MedicalCOSC_CALC_METH] [char](1) NULL,
	[MedicalCOST_AMT] [money] NULL,
	[MedicalCOST_PCT] [int] NULL,
	[DentalCOSC_CALC_METH] [char](1) NULL,
	[DentalCOST_AMT] [money] NULL,
	[DentalCOST_PCT] [int] NULL,
	[PSRatingArea] [nvarchar](100) NULL,
	[PSERatingArea] [int] NULL,
	[CMSRatingArea] [varchar](3) NULL,
	[ACARatingArea] [varchar](4) NULL,
	[MedicalContractRateID] [int] NULL,
	[RxContractRateID] [int] NULL,
	[DentalContractRateID] [int] NULL,
	[VisionContractRateID] [int] NULL,
	[ChiroContractRateID] [int] NULL,
	[AltCareContractRateID] [int] NULL,
	[AdtlAccContractRateID] [int] NULL,
	[OrthodContractRateID] [int] NULL
	
) ON [PRIMARY]
GO

/****** Object:  Table [stage].[EligibilityCombinationsFlattenedGroupLoad_CDC]    Script Date: 10/28/2019 3:58:23 PM ******/
DROP TABLE IF EXISTS HPXR_STAGE.[stage].EligibilityCombinationsFlattenedGroupLoad_CDC
GO

/****** Object:  Table [stage].[EligibilityCombinationsFlattenedGroupLoad_CDC]    Script Date: 10/28/2019 3:58:23 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE HPXR_STAGE.[stage].EligibilityCombinationsFlattenedGroupLoad_CDC(
	[YEAR_MONTH] [int] NULL,
	[YEAR_MONTH_1ST] [date] NULL,
	[GRGR_CK] [int] NULL,
	[GRGR_ID] [varchar](20) NULL,
	[SGSG_CK] [int] NOT NULL,
	[SGSG_ID] [varchar](20) NULL,
	[CSCS_ID] [varchar](10) NOT NULL,
	[CSPD_CAT_Medical] [char](1) NULL,
	[CSCS_ID_Medical] [varchar](10) NULL,
	[CSPI_ID_Medical] [varchar](10) NULL,
	[PDPD_ID_Medical] [varchar](12) NULL,
	[CSPD_CAT_Rx] [char](1) NULL,
	[CSCS_ID_Rx] [varchar](10) NULL,
	[CSPI_ID_Rx] [varchar](10) NULL,
	[PDPD_ID_Rx] [varchar](12) NULL,
	[CSPD_CAT_Dental] [char](1) NULL,
	[CSCS_ID_Dental] [varchar](10) NULL,
	[CSPI_ID_Dental] [varchar](10) NULL,
	[PDPD_ID_Dental] [varchar](12) NULL,
	[CSPD_CAT_Vision] [char](1) NULL,
	[CSCS_ID_Vision] [varchar](10) NULL,
	[CSPI_ID_Vision] [varchar](10) NULL,
	[PDPD_ID_Vision] [varchar](12) NULL,
	[GroupRepresentativeRecordFlag] [varchar](1) NOT NULL,
	
	[COCE_ID_PrimaryMedical] [char](12) NULL,
	[COCE_ID_RELATION_PrimaryMedical] [char](12) NULL,
	[COCE_ID_SecondaryMedical] [char](12) NULL,
	[COCE_ID_RELATION_SecondaryMedical] [char](12) NULL,

	[COCE_ID_PrimaryDental] [char](12) NULL,
	[COCE_ID_RELATION_PrimaryDental] [char](12) NULL,
	[COCE_ID_SecondaryDental] [char](12) NULL,
	[COCE_ID_RELATION_SecondaryDental] [char](12) NULL,

	[ADTL_ACCID_BEN_IND] [char](1) NULL,
	[ALT_CARE_BEN_IND] [char](1) NULL,
	[CHIRO_BEN_IND] [char](1) NULL,
	[MED_BEN_IND] [char](1) NULL,
	[RX_BEN_IND] [char](1) NULL,
	[RX_PART_B_ONLY_BEN_IND] [char](1) NULL,
	[PED_VIS_BEN_IND] [char](1) NULL,
	[VIS_BEN_IND] [char](1) NULL,
	[VIS_EXAM_ONLY_BEN_IND] [char](1) NULL,
	[DEN_BEN_IND] [char](1) NULL,
	[DEN_PREV_ONLY_BEN_IND] [char](1) NULL,
	[PED_DEN_BEN_IND] [char](1) NULL,
	[ORTHOD_BEN_IND] [char](1) NULL,
	[SalesRepIDAsAgency] [varchar](12) NULL,
	[DEN_ONLY_IND] [char](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[GRP_SIZE_CD] [varchar](2) NULL,
	RETRO_PREMIUM_IND [char](1) NULL,
	[MedicalCOSC_CALC_METH] [char](1) NULL,
	[MedicalCOST_AMT] [money] NULL,
	[MedicalCOST_PCT] [int] NULL,
	[DentalCOSC_CALC_METH] [char](1) NULL,
	[DentalCOST_AMT] [money] NULL,
	[DentalCOST_PCT] [int] NULL,
	[PSRatingArea] [nvarchar](100) NULL,
	[PSERatingArea] [int] NULL,
	[CMSRatingArea] [varchar](3) NULL,
	[ACARatingArea] [varchar](4) NULL,
	[MedicalContractRateID] [int] NULL,
	[RxContractRateID] [int] NULL,
	[DentalContractRateID] [int] NULL,
	[VisionContractRateID] [int] NULL,
	[ChiroContractRateID] [int] NULL,
	[AltCareContractRateID] [int] NULL,
	[AdtlAccContractRateID] [int] NULL,
	[OrthodContractRateID] [int] NULL
	,ACTION varchar(255)
	,ACTION_DT datetime
) ON [PRIMARY]
GO


