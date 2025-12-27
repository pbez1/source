-- ====================================================================================
-- Name: F471_HPXR_Base_TABLES.SQL
-- Auth: (TriZetto)
-- Date: 10/10/2006
-- Desc: Basic DDL to create the HPXR tables.
--      
-- Mods:
-- Auth:        Date:       Desc:
-- Estus        10/10/2006  Added dbo. to creates.
-- Estus        10/10/2006  Removed MED_ELIG_IND from MEMBER_DIM.
-- Estus		10/12/2006  Changed COMMISSION_DIM.COMM_TYPE_DESC to NULL from NOT NULL
-- Estus		10/20/2006  Changes for HPXRv431.5.06s
-- Estus		10/23/2006  Changes for HPXRv431.5.07s
-- Estus    	11/06/2006  Changes for HPXRv431.5.08s
-- Estus    	11/21/2006  Changes for HPXRv431.5.09s
-- Estus    	12/06/2006  Changes for HPXRv431.5.10s
-- Estus    	12/19/2006  Changes for HPXRv431.5.11s
-- Estus    	01/09/2007  Changes for HPXRv431.5.12s
-- Estus		02/17/2007  Changes for HPXRv431.5.13s
-- Estus		03/26/2007  Changes for HPXRv431.5.14s
-- Frueh		03/26/2007  Changes for HPXRv431.5.15s
-- Frueh		04/11/2007  Changes for HPXRv431.5.16s
-- Estus		05/01/2007  Changes for HPXRv431.5.17s
-- Estus		05/09/2007  Changes for HPXRv431.5.18s
-- Estus		05/22/2007  Changes for HPXRv431.5.19s
-- Estus		05/30/2007  Changes for HPXRv431.5.20s
-- Estus		05/31/2007  Changes for HPXRv431.5.21s
-- Estus		06/08/2007  Changes for HPXRv431.5.22s
-- Frueh		08/29/2007  Changes for HPXRv431.5.23s
-- Frueh		10/19/2007  Changes for HPXRv431.5.24s
--							 * Dropped CLAIM_FACT.PAYOR_LOB_KEY
--							 * Dropped CLAIM_FACT.CHK_PAYEE_KEY 
-- Pilsworth	11/19/2007  Added addition AK Index for GROUP_SUBGRP_DIM
-- Pilsworth	01/03/2008  Changes for HPXRv431.5.25s
--							 * Added PROVIDER_ADDRESS and COMMENT_ADDRESS
-- Pilsworth	02/06/2008  Changes for HPXRv431.5.26s
--							 * Added CHK_PYMT_OVRD_IND to CHECK_FACT
--							 * Added CHK_REF_ID to REDUCTION_FACT
-- Pilsworth	02/07/2008  Changes for HPXRv431.5.26s
--							 * Added ACCUM_STOPLOSS_IND to ACCUMULATOR_TYPE_DIM
-- Pilsworth	02/08/2008  Changes for HPXRv431.5.26s
--							 * Added PROD_PREM_IND and PROD_PREM_DESC to PRODUCT_DIM
--							 * Added AGREEMENT_SOURCE_CD and AGREEMENT_SOURCE_DESC
--							   to CLAIM_DIM
--							 * Added CREATED_FROM_CLAIM_ID to CLAIM_FACT
-- Pilsworth	02/12/2008  Changes for HPXRv431.5.26s
--							 * Added new table CLAIM_OVERRIDE
--							 * Dropped column CLAIM_DIM.OVER_RIDE_CD
--							 * Dropped column CLAIM_IND_DIM.CHK_PAYEE_CD
--							 * Dropped column CLAIM_DIM.ADJSTMT_EXPLAN_CD
--							 * Dropped column CLAIM_DIM.ADJSTMT_EXPLAN_DESC
-- Pilsworth	03/06/2008  Changes for HPXRv431.5.27s
--							 * Added column CLAIM_DIM.COB_TYPE_CD
--							 * Added column CLAIM_DIM.COB_TYPE_DESC
--							 * Added column BENEFIT_SUMM.PROD_COMP_PFX
--							 * Added column BENEFIT_SUMM.PROD_COMP_EFF_DT_KEY
--							 * Added column BENEFIT_SUMM.PROD_COMP_TERM_DT_KEY
-- Pilsworth	03/07/2008  Changes for HPXRv431.5.27s
--							 * Added column PROVIDER_NETWORK_FACT.NETWORK_NAME
--							 * Added column MEMBER_DIM.COMP_RELAT_CD
--							 * Added column MEMBER_DIM.COMP_RELAT_DESC
--							 * Added column BENEFIT_SUMM.PROD_COMP_PFX_DESC
--							 * Added column BENEFIT_SUMM.PROD_COMP_TYPE_CD
--							 * Added column BENEFIT_SUMM.PROD_COMP_TYPE_DESC
-- Pilsworth	03/07/2008  Changes for HPXRv431.5.27s
--							 * Added column MEMBER_DIM.MEM_DERIVED_ID
--							 * Added column MEMBER_DIM.MEM_RESTRICTED_IND
-- Pilsworth	03/12/2008  Changes for HPXRv431.5.27s
--							 * Added column MEMBER_DIM.APPLICANT_TYPE_CD
--							 * Added column MEMBER_DIM.APPLICANT_TYPE_DESC
-- Pilsworth	03/13/2008  Changes for HPXRv431.5.27s
--							 * Added column ACCOUNTING_FACT.BILL_COMPNT_CD
-- Pilsworth	03/19/2008  Changes for HPXRv431.5.27s
--							 * Added column ACCUMMULATOR_FACT.PROD_ACCUM_SUFFIX
--							 * Added column ACCUMULATOR_TYPE_DIM.LIMIT_RULE_CD
--							 * Added column ACCUMULATOR_TYPE_DIM.LIMIT_RULE_DESC
--							 * Added column ACCUMULATOR_TYPE_DIM.LIMIT_INCL_EXCL_CD
--							 * Added column ACCUMULATOR_TYPE_DIM.LIMIT_INCL_EXCL_DESC
--							 * Added column ACCUMULATOR_TYPE_DIM.LIMIT_INCL_EXCL_TYPE_CD
--							 * Added column ACCUMULATOR_TYPE_DIM.LIMIT_INCL_EXCL_TYPE_DESC
-- Pilsworth	03/20/2008  Changes for HPXRv431.5.27s
--							 * Added PSE tables: Contract and ContractAFA; Direct ETL, no Transforms
--							 * Added column MEMBER_DIM.MEM_RECORD_NUM
--							 * Dropped column MEMBER_DIM.MEM_UID
-- Pilsworth	03/26/2008  Changes for HPXRv431.5.27s
--							 * Added column ELIGIBILITY_DIM.MEDICAL_NTWK_CD
--							 * Added column ELIGIBILITY_DIM.MEDICAL_NTWK_DESC
-- Pilsworth	04/08/2008  Changed CAPITATION_FACT.FUND_RATE to decimal(19,4) 
--							 * Data from PSE.AdminFeeDetail was being truncated
-- Pilsworth	04/15/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Added column CLAIM_LINE_DIM.PRICING_CD
--							 * Added column CLAIM_LINE_DIM.PRICING_DESC
--							 * Added column BILLING_DIM.FEE_DISC_SRC_CD (Note subsequent drop below!)
--							 * Added column BILLING_DIM.FEE_DISC_SRC_DESC (Note subsequent drop below!)
--							 * Added column BILLING_FACT.BILL_FEE_DISC_SRCKEY
--							 * Added column BILLING_FACT.LOB_KEY
--							 * Added column BILLING_FACT.FEE_DISC_CD
--							 * Added column BILLING_FACT.USER_KEY
--							 * Added column REDUCTION_FACT.CLAIM_KEY
--							 * Added Table AFA_BILLING_DIM
--							 * Added Table AFA_GRPSUBGRP_ENTYPLAN
--							 * Added Table AFA_STOPLOSS_LASER
--							 * Added Table ALT_FUND_DIM
--							 * Added Table ALT_FUND_FACT
--							 * Added Table SUB_EMPLOYMENT
-- Pilsworth	04/17/2008  Changed SERVICE_DIM.SERV_RULE to varchar(10)
-- Pilsworth	04/22/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Added column BILLING_DIM.SOURCE_CD
--							 * Added column BILLING_DIM.SOURCE_DESC
-- Pilsworth	04/23/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Added column BILLING_DIM.DATA_SOURCE_CD
-- Pilsworth	04/24/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Dropped column BILLING_DIM.FEE_DISC_SRC_CD
--							 * Dropped column BILLING_DIM.FEE_DISC_SRC_DESC
-- Pilsworth	04/28/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Modified SUB_EMPLOYMENT 
--								* Renamed SUB_KEY to SUB_SRCKEY 
--								* Dropped NON_DISCRM_TYPE_CD (no reference field exists)
--								* Dropped NON_DISCRM_TYPE_DESC (no reference field exists)
--								* Added GRP_SUBGRP_KEY (lookup from SBEM.GRGR_CK)
--								* Renamed EMPL_EFF_DTM to EMPL_EFF_DT_KEY and changed to integer
--								* Renamed EMPL_TERM_DTM to EMPL_TERM_DT_KEY and changed to integer
-- Pilsworth	04/29/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Added column AFA_BILLING_DIM.DATA_SOURCE_CD
--							 * Added Table RiskPool
--							 * Added Table RiskPoolAgeSexFactor
--							 * Added Table RiskPoolAgeSexFactorSet
--							 * Added Table RiskPoolPlanFactor
--							 * Added Table RiskPoolPlanFactorSet
--							 * Added Table RiskPoolRiskContract
--							 * Added Table RiskPoolRiskContract
--							 * Added Table RiskPoolRiskContractAssignment
--							 * Added Table RiskPoolServiceCategory
--							 * Added Table RiskPoolServiceCategoryAssignment
--							 * Added Table RiskPoolStopLossRiskPoolAssignment
--							 * Added Table RiskPoolStopLossSet
-- Pilsworth	05/01/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Modified CAPITATION_FACT to bring in PSE Claim Admin Fee Data
--								* Resized column CAPITATION_FACT.CRBD_BAT_ID TO VARCHAR(20)
--								* Added column CLAIM_KEY
--								* Added column CLAIM_ID
--								* Added column CLAIM_NUM
--								* Added column FUND_PCT
--								* BAT_ID = 'ELIGADMBATCH' and 'CLMADMBATCH' for Elig and Claims
-- Pilsworth	05/08/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Renamed ALT_FUND_FACT.FUNDG_FROM_DT to FUNDG_FROM_DT_KEY
--							 * Renamed ALT_FUND_FACT.FUNDG_THRU_DT to FUNDG_THRU_DT_KEY
-- Pilsworth	05/09/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Added column ALT_FUND_FACT.BILL_CREAT_DTM datetime
-- Pilsworth	05/13/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Changed table schema for ACCUMULATOR_FACT/DIM
--							 * Added column SUB_EMPLOYMENT.MEM_KEY
-- Pilsworth	05/14/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Added new table CASETRAKKER_INPATIENT
--							 * Added new column CAPITATION_DIM.FUND_DESC
-- Pilsworth	05/20/2008  Changes for HPXR (requested by Actuarial)
--							 * Added new table PROVIDER_REGISTRATION
-- Pilsworth	05/21/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Added new table dbo.CASETRAKKER_CASE_DETAIL
-- Pilsworth	05/29/2008  Changes for HPXRv431.5.28s (AFA/ASO) 
--							 * Renamed table CASETRAKKER_CASE_DETAIL to CASETRAKKER_CONTACT_EVENT
--							 * Added new column: dbo.CASETRAKKER_CONTACT_EVENT.CT_CREATE_DT
--							 * Added new column: dbo.CASETRAKKER_CONTACT_EVENT.CT_MODIFY_DT
--							 * Added new column: dbo.CASETRAKKER_CONTACT_EVENT.CT_OBJECT_NAME
-- Pilsworth	06/06/2008  Changes for HPXRv431.5.29s 
--							 * Added new table MEMBER_STOPLOSS
--							 * Added new field: PROVIDER_DIM.EDI_DEST_ID
-- Pilsworth	06/09/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: CLAIM_DIM.NETWORK_PROV_PFX
-- Pilsworth	06/11/2008  Changes for HPXRv431.5.29s 
--							 * Added new fields to ACCOUNTING_DIM: 
--								* FEE_DISC_CD
--								* FEE_DISC_DESC
--								* FEE_DISC_IND
--								* FEE_DISC_IND_DESC
--							 * Dropped field from ACCOUNTING_FACT: 
--								* FEE_DISC_CD (moved to ACCOUNTING_DIM)
-- Pilsworth	06/16/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: RECEIPT_DIM.RCPT_ATTACHMENT_MEMO
--							 * Added new field: RECEIPT_DIM.RCPT_ATTACHMENT_DESC
-- Pilsworth	06/17/2008  Changes for HPXRv431.5.29s 
--							 * Added new table: dbo.CLAIM_PAYMENT_HOLD (populated from GRCH/MECH)
-- Pilsworth	06/18/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: CLAIM_LINE_DIM.ACCT_CAT_CD
--							 * Added new field: CLAIM_LINE_DIM.ACCT_CAT_DESC (Currently blank)
-- Pilsworth	06/20/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: CLAIM_FACT.ADMIN_FEE_AMT
--							 * Added new field: CLAIM_LINE_DIM.IN_OUT_NTWK_CD
--							 * Added new field: CLAIM_LINE_DIM.IN_OUT_NTWK_DESC (Currently blank)
-- Pilsworth	06/23/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: CLAIM_FACT.ADJ_CLAIM_ALWD_AMT
--							 * Added new field: CLAIM_FACT.ADJ_CLAIM_CHRGD_AMT
--							 * Added new field: CLAIM_FACT.ADJ_CLAIM_COIN_AMT
--							 * Added new field: CLAIM_FACT.ADJ_CLAIM_COPAY_AMT
--							 * Added new field: CLAIM_FACT.ADJ_CLAIM_DSALWD_AMT
--							 * Added new field: CLAIM_FACT.ADJ_CLAIM_PD_AMT
--							 * Added new field: CLAIM_FACT.ADJ_CNSDR_CHRG_AMT
--							 * Added new field: CLAIM_FACT.ADJ_DED_AMT
--							 * Added new field: CLAIM_FACT.ADJ_DISC_AMT
--							 * Added new field: CLAIM_FACT.ADJ_PAT_PD_AMT
--							 * Added new field: CLAIM_FACT.ADJ_PROV_PD_AMT
--							 * Added new field: CLAIM_FACT.ADJ_RSK_WTHD_AMT
--							 * Added new field: CLAIM_FACT.ADJ_UNITS_OF_SERV_NUM
--							 * Added new table: dbo.MEMBER_RATE_DATA (populated from MERD/MERT)
-- Pilsworth	06/26/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: CLAIM_LINE_DIM.LMT_PFX
--							 * Added new field: CLAIM_LINE_DIM.DED_PFX
--							 * Added new field: CLAIM_LINE_DIM.DED_ACCUM_NUM
--							 * Added new table: dbo.LIMIT_RULE (populated from LTLT)
--							 * Added new table: dbo.DEDUCTIBLE_RULE (populated from DEDE)
-- Pilsworth	07/02/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: ALT_FUND_FACT.CLAIM_CHRGD_AMT
--							 * Added new field: ALT_FUND_FACT.CNSDR_CHRG_AMT
--							 * Added new field: ALT_FUND_FACT.CLAIM_ALWD_AMT
--							 * Added new field: ALT_FUND_FACT.RSK_WTHD_AMT
--							 * Added new field: ALT_FUND_FACT.CLAIM_PD_AMT
--							 * Added new field: ALT_FUND_FACT.DISC_AMT
-- Pilsworth	07/08/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: ALT_FUND_FACT.HOSPITAL_KEY
-- Pilsworth	07/25/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: ALT_FUND_FACT.SERV_FROM_DT_KEY (Sourced from BLCL.BLCL_FROM_DT)
--							 * Added new field: ALT_FUND_FACT.SERV_TO_DT_KEY (Sourced from BLCL.BLCL_TO_DT)
--							 * Added new field: RXCLAIMLINE_FACT.DEA_ID (Sourced from PSE.ClaimRx.DoctorNumber)
--							 * Added new field: RXCLAIMLINE_FACT.NCPDP_ID (Sourced from PSE.ClaimRx.PharmacyNumber)
--							 * Added new field: RXCLAIMLINE_FACT.ORIG_QTY Sourced from PSE.ClaimRx.OriginalQuantity)
--							 * Added new field: RXCLAIMLINE_FACT.PD_QTY (Sourced from PSE.ClaimRx.PaidQuantity)
--							 * Added new field: CLAIM_FACT.ADJ_PD_DT_KEY (Needed to reflect HX Claim adjustment issue)
-- Pilsworth	07/28/2008  Changes for HPXRv431.5.29s 
--							 * Added new field: SERVICE_DIM.SERV_DESC_XLOW (Sourced from SESE.SESE_DESC_XLOW)
-- Pilsworth	07/30/2008  Changes for HPXRv431.5.29s 
--							 * Added working table ZZ_WORKING_CLAIM_ADJ to facilitate Claims Adjusting logic
-- Pilsworth	08/19/2008  Changes for HPXRv431.5.29s(a) 
--							 * Modified BAT_DIM unique index due to refreshed source table CER_SYIN_INST which has one PK
-- Pilsworth	08/21/2008  Changes for HPXRv431.5.29s(a) 
--							 * Added new field: ContractAFA.Limit
-- Pilsworth	09/02/2008  Changes for HPXRv431.5.29s(a) 
--							 * Amended Risk Pool tables - 3 tables dropped/numerous schema changes
--								* Dropped: RiskPoolRiskContract, RiskPoolStopLossRiskPoolAssignment, RiskPoolStopLossSet
-- Pilsworth	09/09/2008  Changes for HPXRv431.5.29s(a) 
--							 * Added new field: Contract.GPAI_ID
-- Pilsworth	09/10/2008  Changes for HPXRv431.5.29s(a) 
--							 * Added new field: MEMBER_DIM.HANDICAP_EFF_DT
--							 * Added new field: MEMBER_DIM.HANDICAP_TERM_DT
--							 * Added new field: MEMBER_DIM.HANDICAP_ORIG_CD
--							 * Added new field: MEMBER_DIM.HANDICAP_ORIG_DESC
--							 * Added new field: MEMBER_DIM.HANDICAP_ORIG_TERM_DT
-- Pilsworth	10/04/2008  Added field to INDEX COMMISSION_DIM.AK_COMMISSION_DIM
-- Pilsworth	10/14/2008  Added PSE Table - GroupGPF
-- Pilsworth	11/19/2008  Added CLAIM_FACT.ADJ_ALWD_UNITS_OF_SERV_NUM  integer  NULL 
-- Pilsworth	12/02/2008  Added Report Table: CLAIM_PROV_NOT_FOUND
-- Pilsworth	12/11/2008  Added RiskPool Table: RiskPoolPlanFactorCrosswalk
-- Pilsworth	12/17/2008	Added outrigger table: CLAIM_DISALLOW (sourced from Facets CDMD)
-- Pilsworth	01/14/2009	Changes to DRG_DIM 
--							 * Added new field: DRG_YEAR_APPLIED (sourced from NDRG.NDRG_YEAR_APPLIED)
--							 * Added new field: SRC_TYPE_CD (sourced from NDRG.NCST_SOURCE_TYPE)
--							 * Added new field: SRC_TYPE_DESC (currently set to '', not populated)
-- Pilsworth	02/05/2009	Changes to DISALLOW_ITEM_BRIDGE 
--							 * Added new fields: CLAIM_ID and CLAIM_NUM
-- Pilsworth	02/06/2009	Added PCM related table for Rpting: PCM_PS_PAID_CLAIMS_RPTS
-- Pilsworth	02/18/2009	Added CLAIM_DIM.AUTO_ADJUDICATION_IND char(1) NULL, Sourced/Derived from CLST
-- Pilsworth	02/19/2009	Added PRODUCT_DIM.MKTG_PROD_DESC varchar(100) NULL, Sourced from PSE lookup 
-- Pilsworth	02/20/2009	Added PSE.GroupExtendedInformation table
-- Pilsworth	04/04/2009	Added dbo.HEALTHWEB_TRANSACTIONS (sourced from HWTransaction)
-- Pilsworth	04/06/2009	Added Fields to CLAIM_FACT (PAT_TOT_LIAB_AMT,PAT_LIAB_DSALWD_AMT,ADJ_PAT_TOT_LIAB_AMT,ADJ_PAT_LIAB_DSALWD_AMT)
-- Pilsworth	05/13/2009	Added F45 related changes
--							 * ALTER TABLE dbo.CODE_MGT ALTER COLUMN CODE_DESC varchar(255)
--							 * ALTER TABLE dbo.BENEFIT_SUMM ALTER COLUMN BEN_SUMM_DESC varchar(255)
-- Pilsworth	05/20/2009	Added DocumentNumber to RXCLAIMLINE_FACT Alternate Key
-- Pilsworth	05/22/2009	Altered Commission Fact PCT fields to decimal(10,6)
-- Pilsworth	07/15/2009	Added ZZ_WORKING_CLAIM_ADJ.ADJTO_LINES_FLAG/HX_ADJTO_LINES_FLAG
-- Pilsworth	07/24/2009	Added CLAIM_LINE_DIM - PROC_MOD_CD_1/2/3/4
-- Pilsworth	08/10/2009	Added USER_DIM.USER_DEPT_ID varchar(20) NOT NULL
-- Pilsworth	08/12/2009	Readded RXCLAIMLINE_FACT_PK PRIMARY KEY
-- Pilsworth	08/17/2009	Dropped RXCLAIMLINE_FACT AK and added to PK
-- Pilsworth	08/19/2009	Added BILLING_FACT.BLSB_GRP_SUBGRP_KEY to reflect BLSB SGSG_ID precedence
--							while keeping the original field intact reflecting BEIN SGSG_ID precedence
-- Pilsworth	09/02/2009	Added dbo.CLAIM_DIAGNOSIS_BRIDGE
-- Pilsworth	09/09/2009	Added fields to dbo.CLAIM_STATUS
--							 * CLAIM_ID varchar(20) NULL, USER_ID varchar(20) NULL, USER_KEY integer NULL, MEM_SRCKEY varchar(20) NULL, MEM_KEY integer NULL
-- Pilsworth	09/15/2009	Added new table RXCLAIMLINE_DIM
-- Pilsworth	09/16/2009	Modified DRUG_DIM - Dropped fields DELIVERY_METHOD and COMPOUND_IND
-- Pilsworth	10/19/2009	Modified CLAIM_FACT:
--							 * Dropped (commented out) RXCLAIMPROFILEKEY and RX_CLAIM_IND_KEY
--							 * Added RXCLAIMLINE_KEY
-- Pilsworth	10/19/2009	Modified RXCLAIMLINE_FACT - Add new AWP_AMT money, PROV_NPI_ID varchar(20), PHARM_NPI_ID varchar(20) fields
-- Pilsworth	11/04/2009	Modified LETTER_DIM/FACT:
--							 * Added LETTER_DIM.LETTER_TYPE_DESC  varchar(100)  NOT NULL
--							 * Modified Alternate Key (Unique) for LETTER_DIM to (LETTER_ID  ASC, LETTER_TYPE_CD ASC)
--							 * Added LETTER_FACT.ATTACH_SOURCE_ID Datetime NOT NULL
--							 * Added LETTER_FACT.ATTACH_DEST_ID Datetime NOT NULL
--							 * Added LETTER_FACT.ATTACH_DESC varchar(100) NULL
--							 * Modified LETTER_FACT PRIMARY KEY (LETTER_KEY ASC,MEM_KEY ASC,CREAT_DT_KEY ASC,SEQ_NUM ASC,ATTACH_SOURCE_ID ASC,ATTACH_DEST_ID ASC)
-- Pilsworth	11/05/2009	Modified RXCLAIMLINE_DIM - Added GENERIC_CD varchar(20) NULL,GENERIC_DESC varchar(100) NULL,BRAND_GENERIC varchar(20) NULL
-- Pilsworth	03/09/2010	Commented out dbo.CLAIM_DISALLOW and changed PK on DISALLOW_ITEM_BRIDGE
-- Pilsworth	04/29/2010	Changed the PK for dbo.CLAIM_OVERRIDE; Changed CLAIM_NUM to Not Null and ETL to put in zero for CLOR records 
-- Pilsworth	05/10/2010	Added new field: COMMISSION_FACT.GRP_SUBGRP_KEY
-- Pilsworth	05/12/2010	Commented out db.CLAIM_OVERRIDE.CLAIM_OVERRIDE_KEY
--							Added GRP_SRCKEY and GRP_ID to MEMBER_DIM
-- Pilsworth	05/13/2010	Added new Fields to Commission_Fact:
--							 *  BAT_ID varchar(20) NOT NULL ,	-- Added 5/13/2010 // JEP
--							 *	COMM_FACETS_LOB_ID varchar(20) NOT NULL ,	-- Added 5/13/2010 // JEP
--							 *	PAYEE_COMMENT_ID varchar(20) NOT NULL ,	-- Added 5/13/2010 // JEP
--							 *	COMMENT_ID varchar(20) NOT NULL
--							Added New Field to Commission_Dim:
--							 *  COMM_SRC_CD varchar(10) NOT NULL
--							 *  COMM_SRC_DESC varchar(100) NULL
-- Pilsworth	06/02/2010	Added CLAIM_DIM.PYMT_OVERRIDE_IND char(1) NULL
--							Added CLAIM_FACT.ORIG_CLAIM_PD_AMT  money  NULL
--							Added CLAIM_FACT.ADJ_ORIG_CLAIM_PD_AMT  money  NULL
--							Removing Fields from dbo.CLAIM_FACT: DISALLOW_ITEM_KEY and CURR_LOCN_DT_KEY 
-- Pilsworth	07/07/2010	Adding 4.71 Modification to Diagnosis_Dim
-- Pilsworth	09/17/2010	Added GroupExtendedInformation.ManleyID
--							Added ContractAFA.Rx
-- Pilsworth	09/21/2010	Added Contract.StateFileIDOverride and refreshed table for datatype changes
--							Added GROUP_SUBGRP_DIM.RENEW_MONTH
-- Pilsworth	10/12/2010	Modified table CASETRAKKER_CONTACT_EVENT
--							* Added EVENT_KEY, PTYPE_DESC
--							* Renamed CT_ID to EVENT_ID
-- Pilsworth	10/18/2010	Modified table CASETRAKKER_CONTACT_EVENT for datatypes and
--							added CASETRAKKER_RELATIONS
-- Pilsworth	10/19/2010	Modified table field names for CASETRAKKER_RELATIONS;
--							Added additional field to PK
-- Pilsworth	10/20/2010	Added fields to CASETRAKKER_RELATIONS
-- Pilsworth	11/15/2010	Added DRUG_DIM.[DRUG_CLASS_DESC] [varchar](100) NULL;
--							Note - I neglected to earlier update the DRUG_DIM table with additional fields
--								[BRAND_GENERIC] [char](1) NULL,
--								[AHFS_CD] [varchar](10) NULL,
--								[AHFS_DESC] [varchar](100) NULL,
--								[GENERIC_CLASS_CD] [varchar](10) NULL,
--								[GENERIC_CLASS_DESC] [varchar](100) NULL,
--								[USC_CD] [varchar](10) NULL,
--								[USC_DESC] [varchar](100) NULL,
--								[GENERIC_THERAPY_CD] [varchar](10) NULL,
--								[GENERIC_THERAPY_DESC] [varchar](100) NULL,
--								[SPECIFIC_THERAPY_CD] [varchar](10) NULL,
--								[SPECIFIC_THERAPY_DESC] [varchar](100) NULL,
--								[DRUG_STD_UNIT_DESC] [varchar](100) NULL,
--								[DRUG_CLASS_DESC] [varchar](100) NULL,
-- Pilsworth	12/03/2010	Changed table name from dbo.PROV_CERTIFICATION to dbo.PROVIDER_CERTIFICATION
--							Commented out PROVIDER_NETWORK_FACT/DIM and Created PROVIDER_NETWORK
-- Pilsworth	02/10/2011	Added PROVIDER_DIM.CLAIM_EFT_CD/CLAIM_EFT_DESC
-- Pilsworth	02/16/2011	Added new fields to GroupExtendedInformation - ManleyCobra,ManleyFSA,ManleyHRA
-- Pilsworth	03/04/2011	Widened RXCLAIMLINE_FACT.PRESCRIPTIONID to varchar(20)
-- Pilsworth	04/05/2011	Added New Medicare Related Tables, and Member_Dim changes
-- Pilsworth	04/29/2011	Added GROUP_SUBGRP_DIM and LINEOFBUS_DIM Area Fields
-- Pilsworth	05/06/2011	Added GRP_SUBGRP_KEY to MMR_FACT and RISK_ADJ_FACT
-- Pilsworth	07/07/2011	Added three new fields to RXCLAIMLINE_FACT for Caremark Claims Reversal Issues
-- Pilsworth	07/07/2011	Added BILLING_FACT.NEW_INV_DT_KEY
-- Pilsworth	11/02/2011	Added 3 new fields to dbo.MMR_FACT for Oct 2011 schema changes from CMS
-- Pilsworth	11/04/2011	Added MMR_KEY to MMR_FACT PK to fix ETL from excluding records
-- Pilsworth	11/09/2011	Commented out MMR_FACT PK
-- Pilsworth	11/11/2011	Added COMMENT_DIM.INDIVIDUAL_ONLY_IND char(1) NULL
-- Pilsworth	12/16/2011	Added MEMBER_ADDRESS
-- Pilsworth	01/24/2012	Added MEMBER_DIM.MASTER_MEM_ID
-- Pilsworth	02/16/2012	Added PHARMACY_STORE_DIM (late add to DDL)
-- James Hanson	04/03/2012	Added new field: PROVIDER_DIM.TAXONOMY_CD
-- James Hanson	06/12/2012	Added new field: GROUP_SUBGRP_DIM.EMP_ID_NUM
-- Pilsworth	06/18/2012	Modify DIAGNOSIS_DIM to accomodate Facets 5 Upgrade elements:
							--1. Remove DIAG_CD_TYPE_CD
							--2. Add DIAG_TYPE_CD varchar(10)
							--3. Add DIAG_TYPE_DESC varchar(100)
							--4. Add DIAG_TYPE_IND varchar(10)
-- Pilsworth	06/27/2012	Added CLAIM_PAYMENT_HOLD.PROV_KEY for PRCH grain
-- Pilsworth	09/07/2012	Added new Paid date fields to RISK_ADJ_FACT
-- James Hanson 2012-09-14	Added ORIG_SRVC_CAT_KEY to CLAIM_FACT
--							Changed AK_SERVICE_CAT_DIM to be a Nonclustered index, not a unique index due to SCAT changes
-- James Hanson 2013-01-24	Updated REFERENCE_ID size from 20 to 30 on RXCLAIMLINE_FACT to support new Caremark PAL format
-- Pilsworth	05/02/2013	Added CLAIM_FACT.ORIG_RSK_WTHD_AMT/ADJ_ORIG_RSK_WTHD_AMT and COB_CHG_AMT/ADJ_COB_CHG_AMT
-- Pilsworth	06/28/2013	Added schema changes for CAPITATION_DIM
-- Pilsworth	08/16/2013	Added dbo.IBNR_COMPLETION_FACTOR (populated from AUA and MDS)
-- Pilsworth	09/19/2013	Added dbo.ELIGIBILITY_FACT.MEM_TERM_DT_KEY (sourced from MEPE_TERM_DT)
-- James Hanson	2013-11-15	Changed the following fields datatype from into to decimal(10,3):
--							RXCLAIMLINE_FACT.ORIG_QTY
--							RXCLAIMLINE_FACT.PD_QTY
--							CLAIM_FACT.UNITS_OF_SERV_NUM
--							CLAIM_FACT.ALWD_UNITS_OF_SERV_NUM
--							CLAIM_FACT.ADJ_UNITS_OF_SERV_NUM
--							CLAIM_FACT.ADJ_ALWD_UNITS_OF_SERV_NUM
-- James Hanson 2013-01-23	Added EXCHANGE_EMS_DIM, EXCHANGE_EMS_SUBSCRIBER_DIM and EXCHANGE_EMS_FACT
-- Pilsworth	01/10/2014	Added dbo.HEALTH_EXCHANGE_DIM,
--							Modified PRODUCT_DIM
-- James Hanson 02/11/2014	Added MEMBER_MONTH_FACT
-- James Hanson 03/13/2014	Added fields to CLAIM_DIM
--								SUBMISSION_TYPE	varchar(25) NULL,			
--								NUM_TOUCHES int	NULL,						
--								TOUCHES_RANGE varchar(25) NULL,				
--								STS_GRP varchar(25) NULL,					
-- James Hanson 03/20/2014	Added tables for Unit Test:
--							UNIT_TEST_DIM
--							UNIT_TEST_FACT
-- James Hanson	07-01-2014	Added GPI to DRUG_DIM
-- James Hanson 08/24/2014	Dropped HEALTH_EXCHANGE_DIM, Added HIOS_DIM as replacement
-- James Hanson 10/29/2014	Added fields to MEMBER_MONTH_FACT table to support HIOS, BUS_SEG and PCPs
-- Pilsworth	05/29/2015	Added SCHEDULE_ID to CAPITATION_FACT PK
-- ====================================================================================


-----------------------------------------------------------------------------------------
-- Medicare Related Tables Start:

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
	--CONSTRAINT  MMR_FACT_PK PRIMARY KEY (BILLING_GRP_KEY ASC,FILE_RUN_DT_KEY ASC,MEM_KEY ASC,HIC_NUM ASC,PAYMENT_DT_KEY ASC,MMR_SEQ_NUM ASC,MMR_KEY ASC)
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
	PAID_DT_KEY			  integer  NOT NULL ,
	PAID_YRMO			  integer  NULL ,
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

-- Medicare Related Tables End:
-----------------------------------------------------------------------------------------


--DROP TABLE dbo.CLAIM_DIAGNOSIS_BRIDGE
CREATE TABLE dbo.CLAIM_DIAGNOSIS_BRIDGE
(
	CLAIM_KEY integer NOT NULL
	,CLAIM_ID varchar(20) NOT NULL
	,CLAIM_DIAG_TYPE_CD varchar(10) NOT NULL
	,CLAIM_DIAG_TYPE_DESC varchar(100) NULL
	,DIAG_CD varchar(10) NULL
	,DIAG_KEY integer NOT NULL
	,DIAG_POA_IND varchar(10) NULL
	,WEIGHT_FACTOR decimal(19,4) NOT NULL
	,INS_AUDIT_KEY integer NOT NULL
	,UPD_AUDIT_KEY integer NOT NULL
	,CONSTRAINT CLAIM_DIAGNOSIS_BRIDGE_PK PRIMARY KEY (CLAIM_ID ASC,CLAIM_DIAG_TYPE_CD ASC)
)
GO


--CREATE TABLE dbo.ZZ_WORKING_CLAIM_ADJ 
--(
--	CLAIM_ID varchar(20) NOT NULL ,
--	SCENARIO_CD char(2) NOT NULL , 
--	LAST_ACTION_DT datetime NOT NULL ,
--	CONSTRAINT PK_ZZ_WORKING_CLAIM_ADJ PRIMARY KEY (CLAIM_ID  ASC)
--)
--go

-- DROP TABLE [dbo].[ZZ_WORKING_CLAIM_ADJ]
CREATE TABLE [dbo].[ZZ_WORKING_CLAIM_ADJ] (
	[ADJFROM_CLCL_ID] [char] (12) NOT NULL ,
	[ADJFROM_CLCL_CUR_STS] [char] (2) NOT NULL ,
	[ADJFROM_CLCL_LAST_ACT_DTM] [datetime] NOT NULL ,
	[ADJFROM_CLCL_PAID_DT] [datetime] NOT NULL ,
	[ADJFROM_CLCL_PA_PAID_AMT] [money] NULL ,
	[ADJFROM_CLCL_TOT_CHG] [money] NULL ,
	[ADJFROM_CLCL_TOT_PAYABLE] [money] NULL ,
	[ADJTO_CLCL_ID] [char] (12) NOT NULL ,
	[ADJTO_CLCL_CUR_STS] [char] (2) NOT NULL ,
	[ADJTO_CLCL_LAST_ACT_DTM] [datetime] NOT NULL ,
	[ADJTO_CLCL_PAID_DT] [datetime] NOT NULL ,
	[ADJTO_CLCL_PA_PAID_AMT] [money] NULL ,
	[ADJTO_CLCL_TOT_CHG] [money] NULL ,
	[ADJTO_CLCL_TOT_PAYABLE] [money] NULL ,
	[HX_CLCL_ID] [char] (12) NOT NULL ,
	[HX_CLCL_CUR_STS] [char] (2) NULL ,
	[HX_CLCL_LAST_ACT_DTM] [datetime] NULL ,
	[HX_CLCL_PAID_DT] [datetime] NULL ,
	[HX_CLCL_PA_PAID_AMT] [money] NULL ,
	[HX_CLCL_TOT_CHG] [money] NULL ,
	[HX_CLCL_TOT_PAYABLE] [money] NULL ,
	[UPDATE_CD] [varchar] (2) NOT NULL ,
	[ADJTO_LINES_FLAG] [char] (1) NULL ,
	[HX_ADJTO_LINES_FLAG] [char] (1) NULL ,
	CONSTRAINT PK_ZZ_WORKING_CLAIM_ADJ PRIMARY KEY (ADJFROM_CLCL_ID,ADJTO_CLCL_ID,HX_CLCL_ID)
) 
go


CREATE TABLE dbo.ACCOUNTING_DIM
(
	ACCT_KEY  integer  NOT NULL ,
	ACTIV_TYPE_CD  varchar(10)  NULL ,
	ACTIV_TYPE_DESC  varchar(100)  NULL ,
	ACCT_TYPE_CD  varchar(10)  NULL ,
	ACCT_TYPE_DESC  varchar(100)  NULL ,
	ACCT_ACTIV_TYPE_CD  varchar(10)  NULL ,
	ACCT_ACTIV_TYPE_DESC  varchar(100)  NULL ,
	ACCT_ACTIV_SRC_CD  varchar(10)  NULL ,
	ACCT_ACTIV_SRC_DESC  varchar(100)  NULL ,
	FEE_DISC_CD  varchar(10) NULL ,				-- Added 20080611 // JEP per ver 29
	FEE_DISC_DESC  varchar(100) NULL ,			-- Added 20080611 // JEP per ver 29
	FEE_DISC_IND char(1) NULL ,					-- Added 20080611 // JEP per ver 29
	FEE_DISC_IND_DESC  varchar(100) NULL ,		-- Added 20080611 // JEP per ver 29
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  ACCOUNTING_DIM_PK PRIMARY KEY (ACCT_KEY  ASC)
)
go


CREATE TABLE dbo.ACCOUNTING_FACT
(
	BILLENT_ID  varchar(20)  NOT NULL ,
	BILL_CONTR_ID  varchar(20)  NOT NULL ,
	DUE_DT_KEY  integer  NOT NULL ,
	CREATE_DTM  datetime  NOT NULL ,
	CREAT_DT_KEY  integer  NOT NULL ,
	JRNL_ENTRY_ID  varchar(20)  NOT NULL ,
	GL_ID  varchar(20)  NOT NULL ,
	RCPT_ID  varchar(20)  NOT NULL ,
	RCPT_SEQ_NUM  integer  NOT NULL ,
	DEBIT_AMT  money  NOT NULL ,
	CREDIT_AMT  money  NOT NULL ,
--	FEE_DISC_CD  varchar(10)  NOT NULL ,	-- Dropped 20080611 // JEP per ver 29
	BILL_COMPNT_CD  varchar(4) NOT NULL ,
	BILLENT_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	ACCT_KEY  integer  NOT NULL ,
	INV_DT_KEY  integer  NOT NULL ,
	POST_DT_KEY  integer  NOT NULL ,
	HOLD_ACCT_KEY  integer  NOT NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  XPKACCOUNTING_FACT PRIMARY KEY (BILLENT_ID  ASC,BILL_CONTR_ID  ASC,DUE_DT_KEY  ASC,CREATE_DTM  ASC)
)
go

-- Old Version // JEP 5/12/2008
--CREATE TABLE dbo.ACCUMULATOR_FACT
--(
--	MEM_KEY  integer  NOT NULL ,
--	PROD_KEY  integer  NOT NULL ,
--	ACCUM_TYPE_KEY  integer  NOT NULL ,
--	ACCUM_YEAR_DT_KEY  integer  NOT NULL ,
--	GRP_SUBGRP_KEY  integer  NOT NULL ,
--	PLAN_KEY  integer  NOT NULL ,
--	CLASS_KEY  integer  NOT NULL ,
--	PROD_ACCUM_SUFFIX char(4)  NULL ,	-- Added 3/19/2008 // JEP 
--	ACCUM_LIFETIME_AMT  money  NULL ,
--	INS_AUDIT_KEY  integer  NOT NULL ,
--	UPD_AUDIT_KEY  integer  NOT NULL ,
----	CONSTRAINT  XPKACCUMULATOR_FACT PRIMARY KEY (MEM_KEY ASC,PROD_KEY ASC,PROD_ACCUM_SUFFIX ASC,ACCUM_TYPE_KEY ASC,ACCUM_YEAR_DT_KEY ASC)
--	CONSTRAINT  XPKACCUMULATOR_FACT PRIMARY KEY (MEM_KEY ASC,PROD_KEY ASC,ACCUM_TYPE_KEY ASC,ACCUM_YEAR_DT_KEY ASC)
--)
--go

--Drop Table dbo.ACCUMULATOR_FACT
-- New Version // JEP 5/12/2008
CREATE TABLE dbo.ACCUMULATOR_FACT
(
	MEM_KEY  integer  NOT NULL ,
	ACCUM_KEY  integer  NOT NULL ,			-- Foreign key to ACCUMULATOR_DIM
	ACCUM_YEAR_DT_KEY  integer  NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	ACCUM_LIFETIME_AMT  money  NULL ,
--	DATA_SOURCE_CD char(4) NOT NULL ,
	DETAIL_LVL_CD char(4) NOT NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  ACCUMULATOR_FACT_PK PRIMARY KEY (MEM_KEY ASC,ACCUM_KEY ASC,DETAIL_LVL_CD ASC)
)
go

-- Old Version // JEP 5/12/2008
--CREATE TABLE dbo.ACCUMULATOR_TYPE_DIM
--(
--	ACCUM_TYPE_KEY  integer  NOT NULL ,
--	ACCUM_TYPE_CD  varchar(20)  NOT NULL ,
--	ACCUM_TYPE_DESC  varchar(100)  NULL ,
--	ACCUM_PFX  varchar(20)  NULL ,
--	ACCUM_NUM  integer  NOT NULL ,
--	ACCUM_DESC  varchar(100)  NULL ,
--	ACCUM_PERIOD_CD  varchar(20)  NULL ,
--	ACCUM_PERIOD_DESC  varchar(100)  NULL ,
--	ACCUM_STOPLOSS_IND char(1) NULL ,
--	-- Start of new fields added 20080319 JEP
--	LIMIT_RULE_CD char(1) NULL ,	--(from LTLT.LTLT_RULE)
--	LIMIT_RULE_DESC varchar(100) NULL ,
--	LIMIT_INCL_EXCL_CD char(1) NULL ,	--(from LTLT.LTLT_IX_IND)
--	LIMIT_INCL_EXCL_DESC varchar(100) NULL ,
--	LIMIT_INCL_EXCL_TYPE_CD char(1) NULL ,	--(from LTLT.LTLT_IX_TYPE)
--	LIMIT_INCL_EXCL_TYPE_DESC varchar(100) NULL ,
--	-- End of new fields added 20080319 JEP
--	LIMIT_AMT  money  NULL ,
--	LIMIT_CARRYOVER_AMT  money  NULL ,
--	LIMIT_LEVEL_CD  varchar(20)  NULL ,
--	LIMIT_LEVEL_DESC  varchar(100)  NULL ,
--	LIMIT_CAT_CD  varchar(20)  NULL ,
--	LIMIT_CAT_DESC  varchar(100)  NULL ,
--	DENTAL_CAT_ID  varchar(20)  NULL ,
--	DENTAL_CAT_RULE  varchar(20)  NULL ,
--	DENTAL_CAT_TIER_NUM  integer  NULL ,
--	DENTAL_TIER_COIN_PCT  money  NULL ,
--	INS_AUDIT_KEY  integer  NOT NULL ,
--	UPD_AUDIT_KEY  integer  NOT NULL ,
--	CONSTRAINT  ACCUMULATOR_TYPE_DIM_PK PRIMARY KEY (ACCUM_TYPE_KEY  ASC)
--)
--go

-- New Version // JEP 5/12/2008
CREATE TABLE dbo.ACCUMULATOR_DIM
(
	ACCUM_KEY  integer  NOT NULL ,
	ACCUM_NUM  integer  NOT NULL ,
	ACCUM_TYPE_CD  varchar(20)  NOT NULL ,
	ACCUM_TYPE_DESC  varchar(100)  NULL ,
	ACCUM_PROD_SFX  varchar(20) NOT NULL ,
	ACCUM_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  ACCUMULATOR_DIM_PK PRIMARY KEY (ACCUM_KEY  ASC)
)
go

CREATE TABLE dbo.AFA_BILLING_DIM
(
	AFA_BILLING_KEY  integer  NOT NULL ,
	PMT_ADJ_SRC_CD  varchar(20)  NULL ,
	PMT_ADJ_SRC_DESC  varchar(100)  NULL ,
	RUN_OUT_IND  char(1)  NULL ,
	COMM_IND  char(1)  NULL ,
	FNAC_PROCESS_IND  char(1)  NULL ,
	CLAIM_ADJ_CD  varchar(20)  NULL ,
	CLAIM_ADJ_DESC  varchar(100)  NULL ,
	EXCLUDE_IND  char(1)  NULL ,
	EXTRA_CONTRACT_IND  char(1)  NULL ,
	OUT_YEAR_IND  char(1)  NULL ,
	SPEC_ADJ_IND  char(1)  NULL ,
	DATA_SOURCE_CD char(4) NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  AFA_BILLING_DIM_PK PRIMARY KEY (AFA_BILLING_KEY  ASC)
)
go


CREATE TABLE dbo.AFA_GRPSUBGRP_ENTYPLAN
(
	ALT_FUND_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	PROD_CAT_CD  varchar(20)  NOT NULL ,
	SPEC_STOPLOSS_IND  char(1)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  AFA_ENTYPLAN_PK PRIMARY KEY (ALT_FUND_KEY  ASC,GRP_SUBGRP_KEY  ASC,PLAN_KEY  ASC,PROD_CAT_CD  ASC)
)
go


CREATE TABLE dbo.AFA_STOPLOSS_LASER
(
	AFA_STOPLOSS_LAS_KEY  integer  NOT NULL ,
	ALT_FUND_KEY  integer  NOT NULL ,
	TIER_NUM  varchar(20)  NULL ,
	TIER_AMT  money  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  ALT_STOPLOSS_LASER_PK PRIMARY KEY (AFA_STOPLOSS_LAS_KEY  ASC)
)
go


CREATE UNIQUE INDEX AK_ALT_STOPLOSS_LASER ON dbo.AFA_STOPLOSS_LASER
(
	ALT_FUND_KEY  ASC,
	TIER_NUM  ASC
)
go


CREATE TABLE dbo.ALT_FUND_DIM
(
	ALT_FUND_KEY  integer  NOT NULL ,
	AFA_SRCKEY  varchar(20)  NULL ,
	AFA_CONT_PER_NUM  varchar(20)  NULL ,
	AFA_ID  varchar(20)  NULL ,
	AFA_NAME  varchar(100)  NULL ,
	AFA_TYPE_CD  varchar(20)  NULL ,
	AFA_TYPE_DESC  varchar(100)  NULL ,
	AFA_EFF_DT  datetime  NULL ,
	AFA_TERM_DT  datetime  NULL ,
	AFA_TERM_REAS_CD  varchar(20)  NULL ,
	AFA_TERM_REAS_DESC  varchar(100)  NULL ,
	AFA_REINSTATE_DT  datetime  NULL ,
	AUTO_UPD_IND  char(1)  NULL ,
	PAID_PER_BEG_DT  datetime  NULL ,
	PAID_PER_END_DT  datetime  NULL ,
	INCUR_PER_BEG_DT  datetime  NULL ,
	INCUR_PER_END_DT  datetime  NULL ,
	INDIV_STOPLOSS_AMT  money  NULL ,
	FAM_STOPLOSS_AMT  money  NULL ,
	CLAIM_FUND_IND  char(1)  NULL ,
	CAP_FUND_IND  char(1)  NULL ,
	CONT_PER_CARRY_FWD_CD  varchar(20)  NULL ,
	CONT_PER_CARRY_FWD_DESC  varchar(100)  NULL ,
	MONTH_CARRY_FWD_CD  varchar(20)  NULL ,
	MONTH_CARRY_FWD_DESC  varchar(100)  NULL ,
	OUTYEAR_EXP_RULE_CD  varchar(20)  NULL ,
	OUTYEAR_EXP_RULE_DESC  varchar(100)  NULL ,
	TERMINAL_STOPLOSS_AGG_CD  varchar(20)  NULL ,
	TERMINAL_STOPLOSS_AGG_DESC  varchar(100)  NULL ,
	TERMINAL_STOPLOSS_SPEC_CD  varchar(20)  NULL ,
	TERMINAL_STOPLOSS_SPEC_DESC  varchar(100)  NULL ,
	HRA_FUND_IND  char(1)  NULL ,
	AFA_ADDR_LN_1  varchar(100)  NULL ,
	AFA_ADDR_LN_2  varchar(100)  NULL ,
	AFA_ADDR_LN_3  varchar(100)  NULL ,
	AFA_CITY_NAME  varchar(100)  NULL ,
	AFA_STATE_CD  varchar(20)  NULL ,
	AFA_ZIP_CD  varchar(20)  NULL ,
	AFA_COUNTY_NAME  varchar(100)  NULL ,
	AFA_COUNTRY_CD  varchar(20)  NULL ,
	AFA_PHONE_NUM  varchar(20)  NULL ,
	AFA_PHONE_EXT  varchar(20)  NULL ,
	AFA_FAX_NUM  varchar(20)  NULL ,
	AFA_FAX_EXT  varchar(20)  NULL ,
	AFA_EMAIL_ADDR  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  ALT_FUND_DIM_PK PRIMARY KEY (ALT_FUND_KEY  ASC)
)
go


CREATE UNIQUE INDEX AK_ALT_FUND_DIM ON dbo.ALT_FUND_DIM
(
	AFA_SRCKEY  ASC,
	AFA_CONT_PER_NUM  ASC
)
go


-- Drop Table dbo.ALT_FUND_FACT
CREATE TABLE dbo.ALT_FUND_FACT
(
	BILLENT_KEY  integer  NOT NULL ,
	COV_DUE_DT_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	ALT_FUND_KEY  integer  NOT NULL ,
	FUNDG_FROM_DT_KEY  integer  NOT NULL ,
	CLAIM_SEQ_NUM  integer  NOT NULL ,
	CAP_SEQ_NUM  integer  NOT NULL ,
	REDCT_SEQ_NUM  integer  NOT NULL ,
	BILL_CAPCLAIM_SRCKEY  varchar(20)  NOT NULL ,
	DETAIL_LVL_CD  varchar(20)  NOT NULL ,
	CAP_CLAIM_SEQ_NUM  integer  NOT NULL ,
	FUNDG_THRU_DT_KEY  integer  NOT NULL ,
	USER_KEY  integer  NOT NULL ,
	AFA_BILLING_KEY  integer  NOT NULL ,
	DENTAL_PROC_KEY  integer  NOT NULL ,
	MEDICAL_PROC_KEY  integer  NOT NULL ,
	RELATED_DIAG_KEY  integer  NOT NULL ,
	DIAG_KEY  integer  NOT NULL ,
	SERV_KEY  integer  NOT NULL ,
	LOB_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	CLASS_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	SUB_KEY  integer  NOT NULL ,
	CAP_PROV_KEY  integer  NOT NULL ,
	PROV_KEY  integer  NOT NULL ,
	CLAIM_KEY  integer  NOT NULL ,
	HOSPITAL_KEY  integer  NOT NULL ,		-- 7/8/2008 JEP // Late add for version 29
	INV_DT_KEY  integer  NOT NULL ,
	PERIOD_EARN_DT_KEY  integer  NOT NULL ,
	PAID_DT_KEY  integer  NOT NULL ,
	BILL_CREAT_DT_KEY  integer  NOT NULL ,
	BILL_CREAT_DTM  datetime  NULL ,
	SERV_FROM_DT_KEY integer NOT NULL ,		-- 7/25/2008 JEP // Late add for version 29 // Sourced from BLCL_FROM_DT
	SERV_TO_DT_KEY integer NOT NULL ,		-- 7/25/2008 JEP // Late add for version 29 // Sourced from BLCL_TO_DT
	MEDICAL_CLAIM_NUM  integer  NULL ,
	DENTAL_CLAIM_NUM  integer  NULL ,
	ACCT_CAT_ID  varchar(20)  NULL ,
	EXPERIENCE_CAT_ID  varchar(20)  NULL ,
	DENTAL_CAT_ID  varchar(20)  NULL ,
	SURCHRG_AMT  money  NULL ,
	HRA_AMT  money  NULL ,
	MEM_STOPLOSS_AMT  money  NULL ,
	STOPLOSS_AMT  money  NULL ,
	EXCESS_STOPLOSS_AMT  money  NULL ,
	NOT_SUBJ_STOPLOSS_AMT  money  NULL ,
	BILLED_AMT  money  NULL ,
	CONTRACT_ID  varchar(20)  NULL ,
	TOT_STOPLOSS_AMT  money  NULL ,
	TOT_NOT_SUBJ_SL_AMT  money  NULL ,
	TOT_EXCESS_STOPLOSS_AMT  money  NULL ,
	EXTRA_CONTRACT_AMT  money  NULL ,
	PMT_CNT  integer  NULL ,
	REDCT_HRA_PMT_AMT  money  NULL ,
	-- Start of New Ver 29 field adds // 7/2
	CLAIM_CHRGD_AMT money NULL ,
	CNSDR_CHRG_AMT money NULL ,
	CLAIM_ALWD_AMT money NULL ,
	RSK_WTHD_AMT money NULL ,
	CLAIM_PD_AMT money NULL ,
	DISC_AMT money NULL ,
	-- End of New Ver 29 field adds // 7/2
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  ALT_FUND_FACT_PK PRIMARY KEY 
		(
		BILLENT_KEY  ASC
		,COV_DUE_DT_KEY  ASC
		,MEM_KEY  ASC
		,ALT_FUND_KEY  ASC
		,FUNDG_FROM_DT_KEY  ASC
		,CLAIM_SEQ_NUM  ASC
		,CAP_SEQ_NUM  ASC
		,REDCT_SEQ_NUM  ASC
		,BILL_CAPCLAIM_SRCKEY  ASC
		,DETAIL_LVL_CD  ASC
		)
)
go


CREATE TABLE dbo.AUDIT_DIM
(
	AUDIT_KEY  integer  NOT NULL ,
	JOB_NAME  varchar(100)  NOT NULL ,
	RUN_DT  datetime  NOT NULL ,
	INSERTED  integer  NOT NULL ,
	UPDATED  integer  NOT NULL ,
	DELETED  integer  NOT NULL ,
	ERRORS  integer  NOT NULL ,
	RUN_TIME  varchar(100)  NOT NULL ,
	LAST_RUN_IND  char(1)  NOT NULL ,
	STATUS  varchar(100)  NULL ,
	CONSTRAINT  AUDIT_DIM_PK PRIMARY KEY (AUDIT_KEY  ASC)
)
go


CREATE TABLE dbo.AUTHORIZATION_DIM
(
	AUTH_KEY  integer  NOT NULL ,
	TREATMENT_SETTING_CD  varchar(10)  NULL ,
	TREATMENT_SETTING_DESC  varchar(100)  NULL ,
	TREATMENT_TYPE_CD  varchar(10)  NULL ,
	TREATMENT_TYPE_DESC  varchar(100)  NULL ,
	TYPE_OF_SVC_CD  varchar(10)  NULL ,
	TYPE_OF_SVC_DESC  varchar(100)  NULL ,
	AUTH_STS_CD  varchar(10)  NULL ,
	AUTH_STS_DESC  varchar(100)  NULL ,
	REFERRAL_IND  char(1)  NULL ,
	AUTH_TYPE_CD  varchar(10)  NULL ,
	AUTH_TYPE_DESC  varchar(50)  NULL ,
	PREAUTH_IND  varchar(1)  NULL ,
	CONFINEMENT_IND  varchar(1)  NULL ,
	DISALLOW_REAS_CD  varchar(10)  NULL ,
	DISALLOW_REAS_DESC  varchar(50)  NULL ,
	DENIAL_REAS_CD  varchar(10)  NULL ,
	DENIAL_REAS_DESC  varchar(50)  NULL ,
	ADMIT_TREATMENT_CD  varchar(10)  NULL ,
	ADMIT_TREATMENT_DESC  varchar(50)  NULL ,
	ACCIDENT_IND  char(1)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  AUTHORIZATION_DIM_PK PRIMARY KEY (AUTH_KEY  ASC)
)
go


CREATE TABLE dbo.AUTHORIZATION_FACT
(
	AUTH_ID  varchar(20)  NOT NULL ,
	AUTH_SEQ_NUM  integer  NOT NULL ,
	REQ_PROV_KEY  integer  NOT NULL ,
	SERV_PROV_KEY  integer  NOT NULL ,
	INPUT_DT_KEY  integer  NOT NULL ,
	STS_DT_KEY  integer  NOT NULL ,
	ADM_RCVD_DT_KEY  integer  NOT NULL ,
	NEXT_RVIEW_DT_KEY  integer  NOT NULL ,
	AUTHZD_BEG_SERV_DT_KEY  integer  NOT NULL ,
	ACTUAL_BEG_SERV_DT_KEY  integer  NOT NULL ,
	EXPCD_END_OF_SERV_DT_KEY  integer  NOT NULL ,
	ACTUAL_END_OF_SERV_DT_KEY  integer  NOT NULL ,
	AUTH_DENIAL_DT_KEY  integer  NOT NULL ,
	AUTH_PROC_DT_KEY  integer  NOT NULL ,
	ACCIDENT_DT_KEY  integer  NOT NULL ,
	REQSTD_BEG_DTKEY  integer  NOT NULL ,
	INPUT_USER_KEY  integer  NOT NULL ,
	PRIM_RVW_USER_KEY  integer  NOT NULL ,
	RVW_ROUTED_USER_KEY  integer  NOT NULL ,
	LST_STS_USER_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	CLASS_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	FACL_PROV_KEY  integer  NOT NULL ,
	ATTNDG_PROV_KEY  integer  NOT NULL ,
	COVG_PROV_KEY  integer  NOT NULL ,
	AUTH_KEY  integer  NOT NULL ,
	PRIM_DIAG_KEY  integer  NOT NULL ,
	AUTHZD_UNIT_CNT  integer  NOT NULL ,
	ACTUAL_UNIT_CNT  integer  NOT NULL ,
	REQSTD_UNIT_CNT  integer  NULL ,
	ALLOW_UNIT_CNT  integer  NULL ,
	NEGOITATED_AMT  money  NULL ,
	NEGOTIATED_PCT  decimal(5,2)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  AUTHORIZATION_FACT_PK PRIMARY KEY (AUTH_ID  ASC,AUTH_SEQ_NUM  ASC)
)
go


CREATE TABLE dbo.BANK_DIM
(
	BANK_KEY  integer  NOT NULL ,
	BANK_ID  varchar(20)  NOT NULL ,
	BANK_NAME  varchar(100)  NOT NULL ,
	BANK_STATE_CD  varchar(10)  NULL ,
	BANK_STATE_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  BANK_DIM_PK PRIMARY KEY (BANK_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_BANK_DIM ON BANK_DIM
(
	BANK_ID  ASC
)
go


CREATE TABLE dbo.BAT_DIM
(
	BAT_KEY  integer  NOT NULL ,
	BAT_ID  varchar(20)  NOT NULL ,
	BAT_CREAT_DT  datetime  NOT NULL ,
	BAT_STS_CD  varchar(10)  NULL ,
	APPL_ID  varchar(20)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  BAT_DIM_PK PRIMARY KEY (BAT_KEY  ASC)
)
go


--CREATE  UNIQUE INDEX AK_BAT_DIM ON BAT_DIM
--(
--	BAT_ID  ASC,
--	APPL_ID  ASC
--)
--go

-- Added 8/19/2008 // JEP (Refreshed source table CER_SYIN_INST which has one PK)
-- DROP INDEX BAT_DIM.AK_BAT_DIM
CREATE UNIQUE INDEX AK_BAT_DIM ON BAT_DIM
(
	BAT_ID  ASC
)
go


CREATE TABLE dbo.BENEFIT_SUMM
(
	BEN_SUMM_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	BEN_SUMM_CD  varchar(20)  NULL ,
	BEN_SUMM_DESC  varchar(255)  NULL ,
	PROD_COMP_PFX char(4) NULL ,
	PROD_COMP_PFX_DESC varchar(100) NULL ,
	PROD_COMP_TYPE_CD char(4) NULL ,
	PROD_COMP_TYPE_DESC varchar(100) NULL ,
	PROD_COMP_EFF_DT_KEY integer NULL ,
	PROD_COMP_TERM_DT_KEY integer NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  BENEFIT_SUMM_PK PRIMARY KEY (BEN_SUMM_KEY  ASC)
)
go


CREATE TABLE dbo.BILLENT_DIM
(
	BILLENT_KEY  integer  NOT NULL ,
	BILLENT_ID  varchar(20)  NOT NULL ,
	BILLENT_SRCKEY  varchar(50)  NOT NULL ,
	BILL_LVL_CD  varchar(10)  NULL ,
	ACCT_NUM_ID  varchar(20)  NULL ,
	ACCT_NAME  varchar(100)  NULL ,
	SUB_ID  varchar(20)  NULL ,
	BILLENT_ORIGL_EFF_DT  datetime  NULL ,
	BILLENT_NAME  varchar(100)  NULL ,
	BILLENT_ADDR_LN_1  varchar(100)  NULL ,
	BILLENT_ADDR_LN_2  varchar(100)  NULL ,
	BILLENT_ADDR_LN_3  varchar(100)  NULL ,
	BILLENT_ADDR_CITY_NAME  varchar(100)  NULL ,
	BILLENT_ADDR_STATE_CD  varchar(10)  NULL ,
	BILLENT_ADDR_POSTL_CD  varchar(10)  NULL ,
	BILLENT_CNTY_NAME  varchar(100)  NULL ,
	BILLENT_CNTRY_CD  varchar(10)  NULL ,
	BILLENT_PH_NUM  varchar(100)  NULL ,
	BILLENT_PH_EXT  varchar(100)  NULL ,
	BILLENT_FAX_NUM  varchar(100)  NULL ,
	BILLENT_FAX_EXT  varchar(100)  NULL ,
	BILLENT_EMAIL_ADDR  varchar(100)  NULL ,
	BILLENT_REC_CNCL_DT  datetime  NULL ,
	BILL_GRP_ID  varchar(20)  NULL ,
	PRIM_BILL_GRP_ID  varchar(20)  NULL ,
	AFA_ID  varchar(20)  NULL ,
	AFA_PRIM_GRP_ID  varchar(20)  NULL ,
	AFA_GRP_NAME  varchar(100)  NULL ,
	NET_DUE_AMT  money  NULL ,
	NET_ALLCTN_SUSP_AMT  money  NULL ,
	LST_ACTV_BILL_DUE_DT  datetime  NULL ,
	LST_ACTV_BILL_END_DT  datetime  NULL ,
	LST_APRVD_BILL_DUE_DT  datetime  NULL ,
	LST_PMT_RCVD_BILL_DUE_DT  datetime  NULL ,
	LST_BILL_PD_IN_TLRNCE_DUE_DT  datetime  NULL ,
	LST_RECOND_BILL_DUE_DT  datetime  NULL ,
	LST_BILL_CREAT_DT  datetime  NULL ,
	BILL_BAT_STS_CD  varchar(10)  NULL ,
	LST_MANL_ALLCTN_USED_DUE_DT  datetime  NULL ,
	BILL_PROCG_STS_CD  varchar(10)  NULL ,
	SUSPND_BILL_IND  char(1)  NULL ,
	LST_ARCHV_DT  datetime  NULL ,
	PREM_RECONTN_APLS_IND  char(1)  NULL ,
	ELIG_THRU_DT_UPD_FLD_CD  varchar(10)  NULL ,
	TLRNCE_DTRMN_MTHD_CD  varchar(10)  NULL ,
	RMITC_TLRNCE_AMT  money  NULL ,
	RMITC_TLRNCE_PCT  integer  NULL ,
	GRP_SUBGRP_KEY  integer  NULL ,
	CLIENT_ID  char(2)  NULL ,
	CLIENT_NAME  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  BILLENT_DIM_PK PRIMARY KEY (BILLENT_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_BILLENT_DIM ON BILLENT_DIM
(
	BILLENT_SRCKEY  ASC
)
go


CREATE TABLE dbo.BILLING_DIM
(
	BILL_KEY  integer  NOT NULL ,
	INV_PMT_STS_CD  varchar(10)  NOT NULL ,
	SPCL_BILL_IND  char(1)  NOT NULL ,
	INV_PMT_STS_DESC  varchar(100)  NULL ,
	SPCL_BILL_DESC  varchar(100)  NULL ,
	BILL_COMPNT_CD  varchar(10)  NULL ,
	RECOND_BILL_STS_CD  varchar(10)  NULL ,
	RECOND_BILL_STS_DESC  varchar(100)  NULL ,
	BILL_CONTR_SRC_CD  varchar(10)  NULL ,
	BILL_CONTR_SRC_DESC  varchar(100)  NULL ,
	PREM_TYPE_CD  varchar(10)  NULL ,
	PREM_TYPE_DESC  varchar(100)  NULL ,
	DISP_CD  varchar(10)  NULL ,
	DISP_DESC  varchar(100)  NULL ,
	SOURCE_CD  varchar(10)  NULL ,
	SOURCE_DESC  varchar(100)  NULL ,
	SUBSB_DISP_CD  varchar(10)  NULL ,
	SUBSB_DISP_DESC  varchar(100)  NULL ,
	COMM_INCLD_IND  char(1)  NULL ,
--	FEE_DISC_SRC_CD  varchar(10)  NULL ,
--	FEE_DISC_SRC_DESC  varchar(100)  NULL ,
	DATA_SOURCE_CD char(4) NOT NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  BILLING_DIM_PK PRIMARY KEY (BILL_KEY  ASC)
)
go


CREATE TABLE dbo.BILLING_FACT
(
	BILLENT_KEY  integer  NOT NULL ,
	BILL_COMPNT_SRCKEY  varchar(20)  NOT NULL ,
	COV_DUE_DT_KEY  integer  NOT NULL ,
	BILL_CREAT_DTM  varchar(23)  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	BILL_KEY  integer  NOT NULL ,
	SUB_KEY  integer  NOT NULL ,
	BILL_FEE_DISC_SRCKEY  varchar(20)  NOT NULL ,	-- Added for AFA 4/15/2008 JEP
	INV_DT_KEY  integer  NOT NULL ,
	COV_END_DT_KEY  integer  NOT NULL ,
	BILL_CREAT_DT_KEY  integer  NOT NULL ,
	RECOND_DT_KEY  integer  NOT NULL ,
	DLQ_DT_KEY  integer  NOT NULL ,
	SUBSB_COV_DUE_DT_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	INV_CREATE_DT_KEY  integer  NOT NULL ,
	CLASS_KEY  integer  NOT NULL ,
	LOB_KEY  integer  NOT NULL ,		-- Added for AFA 4/15/2008 JEP
	LST_INV_ID  varchar(20)  NOT NULL ,
	BILLD_AMT  money  NOT NULL ,
	RCVD_AMT  money  NOT NULL ,
	BILLENT_ID  varchar(20)  NULL ,
	TOT_PREM_AMT  money  NULL ,
	BILL_COMPNT_BILLD_AMT  money  NULL ,
	SUB_CNT  integer  NULL ,
	DPNDT_CNT  integer  NULL ,
	PREV_NET_DUE_AMT  money  NULL ,
	TOT_DUE_AMT  money  NULL ,
	SUB_PREM_AMT  money  NULL ,
	DPNDT_PREM_AMT  money  NULL ,
	DISC_AMT  money  NULL ,
	FEE_AMT  money  NULL ,
	FUNDG_FROM_DT  datetime  NULL ,
	FUNDG_THRU_DT  datetime  NULL ,
	SUBSB_SUB_PREM_AMT  money  NULL ,
	SUBSB_DPNDT_PREM_AMT  money  NULL ,
	DETAIL_LVL_CD  varchar(20)  NOT NULL ,
	NUM_DAYS_BILLD  integer  NULL ,
	FEE_DISC_CD  varchar(20)  NULL ,	-- Added for AFA 4/15/2008 JEP
	USER_KEY  integer  NOT NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	BLSB_GRP_SUBGRP_KEY  integer  NOT NULL ,
	NEW_INV_DT_KEY integer NOT NULL ,	-- Added 7/7/2011 JEP
	CONSTRAINT  BILLING_FACT_PK PRIMARY KEY 
		(
			BILLENT_KEY ASC
			,BILL_COMPNT_SRCKEY ASC
			,COV_DUE_DT_KEY ASC
			,BILL_CREAT_DTM ASC
			,PLAN_KEY ASC
			,PROD_KEY ASC
			,BILL_KEY ASC
			,SUB_KEY ASC
			,BILL_FEE_DISC_SRCKEY ASC
			--,LOB_KEY ASC
		)
)
go

--DROP TABLE dbo.CAPITATION_DIM
--go
CREATE TABLE dbo.CAPITATION_DIM
(
	CAP_KEY int NOT NULL,
	PMT_METH_CODE varchar(10) NULL,
	PMT_METH_DESC varchar(50) NULL,
	CAP_TYPE_CODE varchar(10) NULL,
	CAP_TYPE_DESC varchar(50) NULL,
	RETRO_CODE varchar(10) NULL,
	RETRO_DESC varchar(50) NULL,
	CAP_MODIFIER_CODE varchar(10) NULL,
	CAP_MODIFIER_DESC varchar(50) NULL,
	CAP_MEM_REL_CODE varchar(10) NULL,
	CAP_MEM_REL_DESC varchar(50) NULL,			-- Moved Location
	FUND_RATE_IND char(1) NULL,					-- Moved Location
	FUND_ID varchar(20) NULL,					-- Added New
	FUND_DESC varchar(100) NULL,				-- Moved from original location
	SCHEDULE_ID varchar(20) NULL,				-- Added New
	SCHEDULE_DESC varchar(100) NULL,			-- Added New
	SCHEDULE_FUND_DESC varchar(100) NULL,		-- Added New
	RPC_INCLUDE_CODE varchar(20) NULL,			-- Added New
	RPC_INCLUDE_DESC varchar(100) NULL,			-- Added New
	RPC_RPT_CATEGORY_CODE varchar(20) NULL,		-- Added New
	RPC_RPT_CATEGORY_DESC varchar(100) NULL,	-- Added New
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,	
 CONSTRAINT CAPITATION_DIM_PK PRIMARY KEY CLUSTERED (CAP_KEY ASC)	-- Renamed!! CCS2361
)
GO

CREATE TABLE dbo.CAPITATION_FACT
(
	MEM_KEY  integer  NOT NULL ,
	CLAIM_KEY  integer  NOT NULL ,		-- Added 5/1/2008 JEP
	CLAIM_ID  varchar(20)  NOT NULL ,	-- Added 5/1/2008 JEP
	CLAIM_NUM integer  NOT NULL ,		-- Added 5/1/2008 JEP
	FUND_ID  varchar(20)  NOT NULL ,
	CAP_PROV_KEY  integer  NOT NULL ,
	COV_FR_DT_KEY  integer  NOT NULL ,
	CAP_PMT_DT_KEY  integer  NOT NULL ,
	MDTL_EARNED_DT_KEY  integer  NOT NULL ,
	RUN_DATE_KEY  integer  NOT NULL ,
	CRPL_POOL_ID  varchar(12)  NOT NULL ,
	CRME_SEQ_NO  integer  NOT NULL ,
	CRBD_BAT_ID  varchar(20)  NOT NULL ,
	CAP_CHECK_KEY  integer  NOT NULL ,
	COV_TO_DT_KEY  integer  NOT NULL ,
	MEM_EFF_DT_KEY  integer  NOT NULL ,
	MEM_TERM_DT_KEY  integer  NOT NULL ,
	CAP_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	SUB_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	LOB_KEY  integer  NOT NULL ,
	PROV_KEY  integer  NOT NULL ,
	PCP_PROV_KEY  integer  NOT NULL ,
	CAP_AMT  money  NULL ,
	SCHEDULE_ID  varchar(20)  NULL ,
	FUND_RATE  decimal(19,4)  NULL ,
	FUND_PCT  integer  NULL ,			-- Added 5/1/2008 JEP
	MEMBER_MONTHS  integer  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT CAPITATION_FACT_PK PRIMARY KEY 
		(
			MEM_KEY  ASC
			,FUND_ID  ASC
			,CAP_PROV_KEY  ASC
			,COV_FR_DT_KEY  ASC
			,CAP_PMT_DT_KEY  ASC
			,MDTL_EARNED_DT_KEY  ASC
			,RUN_DATE_KEY  ASC
			,CRPL_POOL_ID  ASC
			,CRME_SEQ_NO  ASC
			,CRBD_BAT_ID  ASC
			,CAP_CHECK_KEY  ASC
			,CLAIM_KEY ASC
			,CLAIM_NUM ASC
			,SCHEDULE_ID ASC
		)
)
go


CREATE TABLE dbo.CASE_DIM
(
	CASE_KEY  integer  NOT NULL ,
	CUR_STS_CD  varchar(20)  NOT NULL ,
	CUR_STS_DESC  varchar(100)  NULL ,
	CASE_TYPE_CD  varchar(20)  NOT NULL ,
	CASE_TYPE_DESC  varchar(100)  NULL ,
	ORIGINATED_FROM_CD  varchar(20)  NOT NULL ,
	ORIGINATED_FROM_DESC  varchar(100)  NULL ,
	COMPLEXITY_LVL_CD  varchar(20)  NOT NULL ,
	COMPLEXITY_LVL_DESC  varchar(100)  NULL ,
	COST_TYPE_CD  varchar(20)  NOT NULL ,
	COST_TYPE_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  CASE_DIM_PK PRIMARY KEY (CASE_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_CASE_DIM ON CASE_DIM
(
	CUR_STS_CD  ASC,
	CASE_TYPE_CD  ASC,
	ORIGINATED_FROM_CD  ASC,
	COMPLEXITY_LVL_CD  ASC,
	COST_TYPE_CD  ASC
)
go


CREATE TABLE dbo.CASE_FACT
(
	CASE_MGT_ID  varchar(20)  NOT NULL ,
	COST_SEQ_NUM  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	SUB_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	DIAG_KEY  integer  NOT NULL ,
	PROC_KEY  integer  NOT NULL ,
	CASE_BEGIN_DT_KEY  integer  NOT NULL ,
	CASE_END_DT_KEY  integer  NOT NULL ,
	CASE_PRIM_PROV_KEY  integer  NOT NULL ,
	CASE_KEY  integer  NOT NULL ,
	COST_FROM_DT_KEY  integer  NOT NULL ,
	COST_TO_DT_KEY  integer  NOT NULL ,
	PROJ_COST_AMT  money  NULL ,
	ACTUAL_COST_AMT  money  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  CASE_FACT_PK PRIMARY KEY (CASE_MGT_ID  ASC,COST_SEQ_NUM  ASC)
)
go


--IF OBJECT_ID('dbo.CASETRAKKER_CONTACT_EVENT') IS NOT NULL
--	DROP TABLE dbo.CASETRAKKER_CONTACT_EVENT
--go
CREATE TABLE dbo.CASETRAKKER_CONTACT_EVENT
(
--	CT_ID varchar(40) NOT NULL
--	,CT_STATUS_VALUE varchar(20) NULL
--	,CT_MEMBER_ID varchar(20) NOT NULL
--	,CT_MEMBER_NAME varchar(75) NULL
--	,CT_SUBSCRIBER_ID varchar(20) NULL
--	,CT_MEMBER_SFX_CHAR varchar(10) NULL
--	,CT_MEMBER_SFX_INT int NULL
--	,CT_MEMBER_FIRST_NAME char(25) NULL
--	,CT_MEMBER_LAST_NAME char(25) NULL
--	,CT_MEMBER_MIDDLE_INITIAL char(25) NULL
--	,CT_NTYPE_ID varchar(40) NULL
--	,CT_NTYPE_NAME varchar(40) NULL
--	,CT_PTYPE_ID varchar(40) NULL
--	,CT_PTYPE_NAME varchar(40) NULL
--	,CT_PTYPE_VALUE	varchar(20) NULL
--	,CT_CREATE_DT datetime NULL
--	,CT_MODIFY_DT datetime NULL
--	,CT_OBJECT_NAME varchar(40) NULL
--	,MEM_KEY integer NULL
--	,INS_AUDIT_KEY  integer  NOT NULL 
--	,UPD_AUDIT_KEY  integer  NOT NULL 
	EVENT_KEY bigint NOT NULL
	,EVENT_ID varchar(40) NOT NULL
	,CODE_ID varchar(40) NOT NULL
	,STATUS_VALUE varchar(20) NULL
	,MEM_ID varchar(40) NULL
	,MEM_NAME varchar(75) NULL
	,SUB_ID varchar(40) NULL
	,MEM_SFX_CHAR varchar(10) NULL
	,MEM_SFX_INT int NULL
	,MEM_FIRST_NAME varchar(25) NULL
	,MEM_LAST_NAME varchar(25) NULL
	,MEM_MIDDLE_INIT varchar(25) NULL
	,NTYPE_ID varchar(40) NULL
	,NTYPE_NAME varchar(40) NULL
	,PTYPE_ID varchar(40) NULL
	,PTYPE_NAME varchar(40) NULL
	,PTYPE_VALUE varchar(20) NULL
	,PTYPE_DESC varchar(40) NULL
	,CREATE_DT datetime NULL
	,MODIFY_DT datetime NULL
	,MEM_KEY integer NULL
	,CREATE_DT_KEY integer NULL
	,MODIFY_DT_KEY integer NULL
	,INS_AUDIT_KEY  integer  NOT NULL 
	,UPD_AUDIT_KEY  integer  NOT NULL 
	,CONSTRAINT PK_CASETRAKKER_CONTACT_EVENT PRIMARY KEY (EVENT_KEY ASC)
)
go

CREATE UNIQUE INDEX AK_CASETRAKKER_CONTACT_EVENT ON dbo.CASETRAKKER_CONTACT_EVENT
(
	EVENT_ID  ASC,
	CODE_ID  ASC
)
go

--DROP TABLE dbo.CASETRAKKER_INPATIENT
--go
CREATE TABLE dbo.CASETRAKKER_INPATIENT
(
	CT_MEMBER_ID varchar(20) NOT NULL,
	CT_MEMBER_NAME varchar(75) NULL,
	CT_ADMIT_DT datetime NULL,
	CT_DISCHARGE_DT datetime NULL,
	CT_ADMIT_DX varchar(10) NULL,
	CT_ADMIT_DX_DESC varchar(40) NULL,
	CT_SUBSCRIBER_ID varchar(20) NULL,
	CT_MEMBER_SFX_CHAR varchar(10) NULL,
	CT_MEMBER_SFX_INT int NULL,
	CT_MEMBER_FIRST_NAME char(25) NULL,
	CT_MEMBER_LAST_NAME char(25) NULL,
	CT_MEMBER_MIDDLE_INITIAL char(25) NULL,
	CT_DECISION_DESC varchar(20) NULL,
	CT_STATUS_DESC varchar(40) NULL,
	CT_INPATIENT_STAY_ID varchar(20) NULL,
	CT_ADMIT_FACILITY varchar(40) NULL,
	CT_ADMIT_PHYSICIAN varchar(40) NULL,
	MEM_KEY integer NULL,
	ADMIT_DT_KEY integer NULL,
	DISCHARGE_DT_KEY integer NULL,
	DIAG_KEY integer NULL,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL 
)
go


--IF OBJECT_ID('dbo.CASETRAKKER_RELATIONS') IS NOT NULL
--	DROP TABLE dbo.CASETRAKKER_RELATIONS
--go
CREATE TABLE dbo.CASETRAKKER_RELATIONS
(
	EVENT_ID varchar(40) NOT NULL		--ct_note.ct_id
	,REL_ID varchar(40) NOT NULL		--ct_entit.ct_id
	,REL_TYPE_ID varchar(40) NOT NULL	--ct_type.ct_id
	,REL_TYPE varchar(40) NOT NULL		--ct_entit <==> ct_type.name
	,REL_SUBTYPE varchar(40) NOT NULL	--ct_rstor <==> ct_type.name
	,REL_VALUE varchar(20) NULL			--ct_entit.entity_tag
	,REL_NAME VARCHAR(65) NULL			--ct_entit.name
	,REL_FIRST_NAME VARCHAR(25) NULL	--ct_entit.first_name
	,REL_LAST_NAME VARCHAR(25) NULL		--ct_entit.last_name
	,REL_MIDDLE_INIT VARCHAR(25) NULL	--ct_entit.middle_initial
	,REL_COMPANY VARCHAR(40) NULL		--ct_entit.company
	,REL_NPI VARCHAR(40) NULL			--ct_entit.company
	,REL_ROLE VARCHAR(40) NULL			--ct_entit.title
	,REL_STATUS VARCHAR(40) NULL		--ct_entit.country
	,REL_SSN VARCHAR(40) NULL			--ct_entit.salutation
	,REL_PROVIDER_TYPE VARCHAR(40) NULL	--ct_entit.salutation
	,REL_GENDER VARCHAR(10) NULL		--ct_entit.honorific 
	,REL_EFF_DT DATETIME NULL			--ct_entit.honorific 
	,REL_TERM_DT DATETIME NULL			--ct_entit.suffix 
	,REL_ADDR_1 VARCHAR(40) NULL		--ct_entit.address1
	,REL_ADDR_2 VARCHAR(40) NULL		--ct_entit.address2
	,REL_CITY VARCHAR(30) NULL			--ct_entit.city
	,REL_STATE VARCHAR(20) NULL			--ct_entit.state
	,REL_ZIPCODE VARCHAR(20) NULL		--ct_entit.zip
	,REL_COUNTY VARCHAR(40) NULL		--ct_entit.country 
	,REL_PHONE_MAIN VARCHAR(30) NULL	--ct_entit.main_phone
	,REL_FAX_MAIN VARCHAR(20) NULL		--ct_entit.main_fax
	,REL_EMAIL_WEB VARCHAR(255) NULL		--ct_entit.e_mail
	,REL_CREATE_DT DATETIME NULL		--ct_entit.ct_create
	,REL_UPDATE_DT DATETIME NULL		--ct_entit.ct_update
	,REL_ENTITY_ID VARCHAR(40) NULL		--ct_entit.unique_key AS entity_id
	,INS_AUDIT_KEY  integer  NOT NULL 
	,UPD_AUDIT_KEY  integer  NOT NULL 
	,CONSTRAINT PK_CASETRAKKER_RELATIONS PRIMARY KEY (EVENT_ID ASC,REL_ID ASC,REL_TYPE_ID ASC)
)
go


CREATE TABLE dbo.CHECK_DIM
(
	CHECK_KEY  integer  NOT NULL ,
	CHK_NUM  varchar(20)  NULL ,
	CHK_SEQ_NUM  varchar(20)  NOT NULL ,
	CHK_REF_ID  varchar(20)  NOT NULL ,
	CHK_CUR_STS_CD  varchar(20)  NULL ,
	CHK_CUR_STS_DESC  varchar(100)  NULL ,
	CHK_TYPE_CD  varchar(20)  NULL ,
	CHK_TYPE_DESC  varchar(100)  NULL ,
	BAT_PRINT_TYPE_CD  varchar(20)  NULL ,
	BAT_PRINT_TYPE_DESC  varchar(100)  NULL ,
	PAYEE_TYPE_CD  varchar(20)  NULL ,
	PAYEE_TYPE_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  CHECK_DIM_PK PRIMARY KEY (CHECK_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_CHECK_DIM ON CHECK_DIM
(
	CHK_SEQ_NUM  ASC,
	CHK_REF_ID  ASC,
	BAT_PRINT_TYPE_CD  ASC
)
go


CREATE TABLE dbo.CHECK_FACT
(
	CHECK_KEY  integer  NOT NULL ,
	SYS_SEQ_NUM  integer  NOT NULL ,
	CLAIM_KEY  integer  NOT NULL ,
	LOB_KEY  integer  NOT NULL ,
	PAYEE_PROV_KEY  integer  NOT NULL ,
	SVC_PROV_KEY  integer  NOT NULL ,
	PAYEE_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	SUB_KEY  integer  NOT NULL ,
	CHK_CASHED_DT_KEY  integer  NOT NULL ,
	CHK_CUR_STS_DT_KEY  integer  NOT NULL ,
	CHK_PRINTED_DT_KEY  integer  NOT NULL ,
	CHK_REISSUE_DT_KEY  integer  NOT NULL ,
	CLM_CHK_PAY_DT_KEY  integer  NOT NULL ,
	CLM_CHK_PAYEE_CD  varchar(20)  NULL ,
	CHK_PYMT_OVRD_IND  char(1)  NULL ,
	CLM_INTRST_AMT  money  NULL ,
	CLM_PRMPT_PMT_AMT  money  NULL ,
	NET_CLM_CHK_AMT  money  NULL ,
	ORIGL_CLM_CHK_AMT  money  NULL ,
	STMT_CHK_AMT  money  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  CHECK_FACT_PK PRIMARY KEY (CHECK_KEY  ASC,SYS_SEQ_NUM  ASC)
)
go

CREATE TABLE dbo.CLAIM_DIM
(
	CLAIM_KEY  integer  NOT NULL ,
	CLAIM_ID  varchar(20)  NOT NULL ,
	CLAIM_TYPE_CD  varchar(10)  NULL ,
	CLAIM_TYPE_DESC  varchar(100)  NULL ,
	SUBTYPE_CD  varchar(10)  NULL ,
	SUBTYPE_DESC  varchar(100)  NULL ,
	STS_CD  varchar(10)  NULL ,
	STS_DESC  varchar(100)  NULL ,
	STS_RSN_CD  varchar(10)  NULL ,
	STS_RSN_DESC  varchar(100)  NULL ,
	IN_OUT_NTWK_CD  varchar(10)  NULL ,
	INPUT_MTHD_CD  varchar(10)  NULL ,
	INPUT_MTHD_DESC  varchar(100)  NULL ,
	EXPLAN_CD  varchar(10)  NULL ,
	EXPLAN_DESC  varchar(100)  NULL ,
	--ADJSTMT_EXPLAN_CD  varchar(10)  NULL ,	-- Dropped 2/12/2008 JEP for ver 26
	--ADJSTMT_EXPLAN_DESC  varchar(100)  NULL ,	-- Dropped 2/12/2008 JEP for ver 26
	--OVER_RIDE_CD  varchar(10)  NULL ,			-- Dropped 2/12/2008 JEP for ver 26
	INDIVIDUAL_AUDIT_IND  char(1)  NULL ,
	AGREEMENT_SOURCE_CD  char(1)  NULL ,
	AGREEMENT_SOURCE_DESC  varchar(100)  NULL ,
	COB_TYPE_CD char(1) NULL ,
	COB_TYPE_DESC varchar(100) NULL ,
	NETWORK_PROV_PFX varchar(20) NULL ,			-- Added 6/9/2008 JEP for ver 29
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	AUTO_ADJUDICATION_IND char(1) NULL ,		-- Added 2/18/2009 JEP for ver 30
	PYMT_OVERRIDE_IND char(1) NULL ,			-- Added 6/2/2010 JEP for ver 30.1
	SUBMISSION_TYPE	varchar(25) NULL,			-- Added 2014-03-13 JRH
	NUM_TOUCHES int	NULL,						-- Added 2014-03-13 JRH
	TOUCHES_RANGE varchar(25) NULL,				-- Added 2014-03-13 JRH
	STS_GRP varchar(25) NULL,					-- Added 2014-03-13 JRH
	CONSTRAINT  CLAIM_DIM_PK PRIMARY KEY (CLAIM_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_CLAIM_DIM ON CLAIM_DIM
(
	CLAIM_ID  ASC
)
go


-- Added 12/17/2008 // JEP (takes the place of DISALLOW_ITEM_BRIDGE)
-- Commented out 3/9/2010 // JEP (expanded DISALLOW_ITEM_BRIDGE)
--CREATE TABLE dbo.CLAIM_DISALLOW 
--(
--	CLAIM_DISALLOW_KEY int NOT NULL ,
--	CLAIM_ID varchar (20) NOT NULL ,
--	CLAIM_NUM int NOT NULL ,
--	CLAIM_KEY int NOT NULL ,
--	DISALLOW_TYPE_CD varchar (20) NOT NULL ,
--	DISALLOW_TYPE_DESC varchar (100) NULL ,
--	MEM_KEY int NOT NULL ,
--	MEM_SRCKEY varchar (20) NOT NULL ,
--	DISALLOW_AMT money NULL ,
--	EXPLANATION_KEY int NOT NULL ,
--	EXCD_ID char (3) NOT NULL ,
--	INS_AUDIT_KEY int NOT NULL ,
--	UPD_AUDIT_KEY int NOT NULL 
--) 
--GO
--
-- CREATE  UNIQUE  CLUSTERED  INDEX PK_CLAIM_DISALLOW ON dbo.CLAIM_DISALLOW(CLAIM_DISALLOW_KEY) 
--GO
-- CREATE  UNIQUE  INDEX AK_CLAIM_DISALLOW ON dbo.CLAIM_DISALLOW(CLAIM_ID, CLAIM_NUM, DISALLOW_TYPE_CD) 
--GO



CREATE TABLE dbo.CLAIM_FACT
(
	CLAIM_ID  varchar(20)  NOT NULL ,
	CLAIM_NUM  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	SUB_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	DIAG_KEY  integer  NOT NULL ,
	PROC_KEY  integer  NOT NULL ,
	SERV_FROM_DT_KEY  integer  NOT NULL ,
	SERV_TO_DT_KEY  integer  NOT NULL ,
	PD_DT_KEY  integer  NOT NULL ,
	LO_SERV_DT_KEY  integer  NOT NULL ,
	HI_SERV_DT_KEY  integer  NOT NULL ,
	RCVD_DT_KEY  integer  NOT NULL ,
	LST_ACTN_DT_KEY  integer  NOT NULL ,
	INPUT_DT_KEY  integer  NOT NULL ,
	STS_DT_KEY  integer  NOT NULL ,
--	CURR_LOCN_DT_KEY  integer  NOT NULL ,				-- Commenting out 6/2/2010 JEP
	CLEAN_CLAIM_DT_KEY  integer  NOT NULL ,
	ADJST_DT_KEY  integer  NOT NULL ,
	FST_01_STS_DT_KEY  integer  NOT NULL ,
	LATST_WORKFLOW_DT_KEY  integer  NOT NULL ,
	ACCIDENT_DT_KEY  integer  NOT NULL ,
	PROCESSED_DT_KEY  integer  NOT NULL ,
	CLAIM_KEY  integer  NOT NULL ,
	PAYEE_PROV_KEY  integer  NOT NULL ,
	SERV_PROV_KEY  integer  NOT NULL ,
	PCP_PROV_KEY  integer  NOT NULL ,
	REF_PROV_KEY  integer  NOT NULL ,
	SERV_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	HOSPITAL_KEY  integer  NOT NULL ,
	CLASS_KEY  integer  NOT NULL ,
	REV_KEY  integer  NOT NULL ,
	LOB_KEY  integer  NOT NULL ,
	CLAIM_IND_KEY  integer  NOT NULL ,
	CLAIM_LINE_KEY  integer  NOT NULL ,
	DRUG_KEY  integer  NOT NULL ,
	DRG_KEY  integer  NOT NULL ,
	TRADG_PARTNR_KEY  integer  NOT NULL ,
	USER_KEY  integer  NOT NULL ,
--	RXCLAIMPROFILEKEY  integer  NOT NULL ,				-- 10/19/2009 JEP 
--	RX_CLAIM_IND_KEY  integer  NOT NULL ,				-- 10/19/2009 JEP 
--	DISALLOW_ITEM_KEY  integer  NOT NULL ,				-- Commenting out 6/2/2010 JEP
	PRICING_KEY  integer  NOT NULL ,
	SRVC_CAT_KEY  integer  DEFAULT 0  NOT NULL ,
	CLAIM_CNT  integer  NOT NULL ,
	HDR_IND  char(1)  NOT NULL ,
	PAT_PD_AMT  money  NULL ,
	PROV_PD_AMT  money  NULL ,
	CORRECTED_CLAIM_ID  varchar(50)  NULL ,
	ADJSTD_CLAIM_ID  varchar(50)  NULL ,
	CREATED_FROM_CLAIM_ID varchar(50) NULL ,
	DED_AMT  money  NULL ,
	PROV_NTWK_ID  varchar(20)  NULL ,
	MICRFLM_ID  varchar(20)  NULL ,
	CLAIM_PD_AMT  money  NULL ,
	CLAIM_COPAY_AMT  money  NULL ,
	CLAIM_COIN_AMT  money  NULL ,
	CLAIM_CHRGD_AMT  money  NULL ,
	HDR_COB_AMT  money  NULL ,
	HDR_LOS_DAYS_NUM  integer  NULL ,
	HDR_TOT_CHRGD_AMT  money  NULL ,
	HDR_TOT_PAYBL_AMT  money  NULL ,
	CLAIM_BAT_ID  varchar(20)  NULL ,
	COB_AMT  money  NULL ,
	CNSDR_CHRG_AMT  money  NULL ,
	DISC_AMT  money  NULL ,
	RSK_WTHD_AMT  money  NULL ,
	SPLS_DISC_AMT  money  NULL ,
	PROV_ADDR_TYPE_CD  varchar(10)  NULL ,
	PAT_ACCT_NUM  varchar(100)  NULL ,
	OTH_INS_PD_AMT  money  NULL ,
	ALWD_UNITS_OF_SERV_NUM  decimal(10,3)  NULL ,		--2013-11-15, jrh, changed from int to decimal(10,3)
	UNITS_OF_SERV_NUM  decimal(10,3)  NULL ,			--2013-11-15, jrh, changed from int to decimal(10,3)
	CLAIM_DSALWD_AMT  money  NULL ,
	CLAIM_ALWD_AMT  money  NULL ,
	RISK_POOL_ID  varchar(20)  NULL ,
	EDI_REF_NUM  varchar(20)  NULL ,
	EOB_OTH_ADDR_COUNT  integer  NULL ,
	ADMIN_FEE_AMT  money  NULL ,						-- Added 6/20/2008 JEP for ver 29
	ADJ_PD_DT_KEY integer NOT NULL ,					-- Added 7/25/2008 JEP for ver 29
	ADJ_CLAIM_ALWD_AMT money NULL ,						-- Added 6/23/2008 JEP for ver 29
	ADJ_CLAIM_CHRGD_AMT money NULL ,					-- Added 6/23/2008 JEP for ver 29
	ADJ_CLAIM_COIN_AMT money NULL ,						-- Added 6/23/2008 JEP for ver 29
	ADJ_CLAIM_COPAY_AMT money NULL ,					-- Added 6/23/2008 JEP for ver 29
	ADJ_CLAIM_DSALWD_AMT money NULL ,					-- Added 6/23/2008 JEP for ver 29
	ADJ_CLAIM_PD_AMT money NULL ,						-- Added 6/23/2008 JEP for ver 29
	ADJ_CNSDR_CHRG_AMT money NULL ,						-- Added 6/23/2008 JEP for ver 29
	ADJ_DED_AMT money NULL ,							-- Added 6/23/2008 JEP for ver 29
	ADJ_DISC_AMT money NULL ,							-- Added 6/23/2008 JEP for ver 29
	ADJ_PAT_PD_AMT money NULL ,							-- Added 6/23/2008 JEP for ver 29
	ADJ_PROV_PD_AMT money NULL ,						-- Added 6/23/2008 JEP for ver 29
	ADJ_RSK_WTHD_AMT money NULL ,						-- Added 6/23/2008 JEP for ver 29
	ADJ_UNITS_OF_SERV_NUM decimal(10,3)  NULL ,			--2013-11-15, jrh, changed from int to decimal(10,3)				-- Added 6/23/2008 JEP for ver 29
	INS_AUDIT_KEY  integer  NOT NULL ,					
	UPD_AUDIT_KEY  integer  NOT NULL ,					
	ADJ_ALWD_UNITS_OF_SERV_NUM  decimal(10,3)  NULL ,	--2013-11-15, jrh, changed from int to decimal(10,3)
	PAT_TOT_LIAB_AMT money NULL ,						-- Added 4/6/2009 JEP
	PAT_LIAB_DSALWD_AMT money NULL ,					-- Added 4/6/2009 JEP
	ADJ_PAT_TOT_LIAB_AMT money NULL ,					-- Added 4/6/2009 JEP
	ADJ_PAT_LIAB_DSALWD_AMT money NULL ,				-- Added 4/6/2009 JEP
	RXCLAIMLINE_KEY integer NOT NULL ,					-- Added 10/19/2009 JEP
	ORIG_CLAIM_PD_AMT  money  NULL ,					-- Added 6/2/2010 JEP
	ADJ_ORIG_CLAIM_PD_AMT  money  NULL ,				-- Added 6/2/2010 JEP
	ORIG_SRVC_CAT_KEY int DEFAULT 0 not null,			--Added 2012-09-14, jrh
	COB_CHG_AMT  money  NULL ,				-- Added 5/2/2013 JEP
	ADJ_COB_CHG_AMT  money  NULL ,				-- Added 5/2/2013 JEP
	ORIG_RSK_WTHD_AMT  money  NULL ,				-- Added 5/2/2013 JEP
	ADJ_ORIG_RSK_WTHD_AMT  money  NULL ,				-- Added 5/2/2013 JEP
	CONSTRAINT  CLAIM_FACT_PK PRIMARY KEY (CLAIM_ID  ASC,CLAIM_NUM  ASC)
)
go


CREATE TABLE dbo.CLAIM_IND_DIM
(
	CLAIM_IND_KEY  integer  NOT NULL ,
	CLAIM_PAYEE_CD  varchar(10)  NULL ,
	PD_BY_DRG_IND  char(1)  NULL ,
	PREPRC_CD  varchar(10)  NULL ,
	CAP_CD  varchar(10)  NULL ,
	MCARE_PRIM_IND  char(1)  NULL ,
	AFA_IND  char(1)  NULL ,
	OTH_PARTY_LIAB_IND  char(1)  NULL ,
	CLINEDIT_CD  varchar(10)  NULL ,
	CLAIM_ERRS_IND  char(1)  NULL ,
	EVER_IN_WORKFLOW_IND  char(1)  NULL ,
	CARE_MGD  varchar(100)  NULL ,
	--CHK_PAYEE_CD  varchar(10)  NULL ,			-- Dropped 2/12/2008 JEP
	ACCIDENT_IND  char(1)  NULL ,
	CLAIM_HDR_DENY_IND  char(1)  NULL ,
	CLAIM_LINE_DENY_IND  char(1)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  CLAIM_IND_DIM_PK PRIMARY KEY (CLAIM_IND_KEY  ASC)
)
go


CREATE UNIQUE INDEX AK_CLAIM_IND_DIM ON CLAIM_IND_DIM
(
	CLAIM_PAYEE_CD  ASC,
	PD_BY_DRG_IND  ASC,
	PREPRC_CD  ASC,
	CAP_CD  ASC,
	MCARE_PRIM_IND  ASC,
	AFA_IND  ASC,
	OTH_PARTY_LIAB_IND  ASC,
	CLINEDIT_CD  ASC,
	CLAIM_ERRS_IND  ASC,
	EVER_IN_WORKFLOW_IND  ASC,
	CARE_MGD  ASC,
	--CHK_PAYEE_CD  ASC,
	ACCIDENT_IND  ASC,
	CLAIM_HDR_DENY_IND  ASC,
	CLAIM_LINE_DENY_IND  ASC
)
go


--Drop Table dbo.CLAIM_LINE_DIM
CREATE TABLE dbo.CLAIM_LINE_DIM
(
	CLAIM_LINE_KEY  integer  NOT NULL ,
	CLAIM_LINE_TYPE_CD  varchar(10)  NULL ,
	CLAIM_LINE_TYPE_DESC  varchar(50)  NULL ,
	POS_CD  varchar(10)  NULL ,
	POS_DESC  varchar(120)  NULL ,
	ROOM_CD  varchar(10)  NULL ,
	ROOM_DESC  varchar(50)  NULL ,
	EXPLANATION_CD  varchar(10)  NULL ,
	EXPLANATION_DESC  varchar(50)  NULL ,
	DISALLOW_DESC  varchar(50)  NULL ,
	DISALLOW_CD  varchar(10)  NULL ,
	CAP_LINE_ITEM_CD  varchar(20)  NULL ,
	CAP_LINE_ITEM_DESC  varchar(100)  NULL ,
	PRICING_CD  varchar(20)  NULL ,
	PRICING_DESC  varchar(100)  NULL ,
	ACCT_CAT_CD varchar(20) NULL ,				-- Added 6/18/2008 JEP for ver 29
	ACCT_CAT_DESC varchar(100) NULL ,			-- Added 6/18/2008 JEP for ver 29
	IN_OUT_NTWK_CD varchar(20) NULL ,			-- Added 6/20/2008 JEP for ver 29
	IN_OUT_NTWK_DESC varchar(100) NULL ,		-- Added 6/20/2008 JEP for ver 29
	LMT_PFX varchar(20) NULL ,					-- Added 6/26/2008 JEP for ver 29
	DED_PFX varchar(20) NULL ,					-- Added 6/26/2008 JEP for ver 29
	DED_ACCUM_NUM integer NULL ,				-- Added 6/26/2008 JEP for ver 29
	PROC_MOD_CD_1 varchar(10)  NULL ,			-- Added 7/24/2009 JEP for ver 30
	PROC_MOD_CD_2 varchar(10)  NULL ,			-- Added 7/24/2009 JEP for ver 30
	PROC_MOD_CD_3 varchar(10)  NULL ,			-- Added 7/24/2009 JEP for ver 30
	PROC_MOD_CD_4 varchar(10)  NULL ,			-- Added 7/24/2009 JEP for ver 30
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PK_CLAIM_LINE_DIM PRIMARY KEY (CLAIM_LINE_KEY  ASC)
)
go


CREATE UNIQUE INDEX AK_CLAIM_LINE_DIM ON CLAIM_LINE_DIM
(
	CLAIM_LINE_TYPE_CD  ASC,
	POS_CD  ASC,
	ROOM_CD  ASC,
	EXPLANATION_CD  ASC,
	DISALLOW_CD  ASC,
	CAP_LINE_ITEM_CD  ASC,
	PRICING_CD ASC,
	ACCT_CAT_CD ASC,
	IN_OUT_NTWK_CD ASC,
	LMT_PFX ASC,
	DED_PFX ASC,
	DED_ACCUM_NUM ASC,
	PROC_MOD_CD_1 ASC,
	PROC_MOD_CD_2 ASC,
	PROC_MOD_CD_3 ASC,
	PROC_MOD_CD_4 ASC
)
go

-- DROP TABLE dbo.CLAIM_OVERRIDE 
CREATE TABLE dbo.CLAIM_OVERRIDE 
(
--	CLAIM_OVERRIDE_KEY int NOT NULL,
	CLAIM_ID varchar(20) NOT NULL,			-- CLCL_ID
	CLAIM_NUM int NOT NULL,					-- CDML_SEQ_NO (Set to zero for CLOR records)
	CLAIM_KEY int NOT NULL,					-- Derived from CLCL_ID
	OVERRIDE_TYPE char(4) NOT NULL,			-- "CDOR" or "CLOR" based on Facets data source table
	OVERRIDE_CD char(2) NOT NULL,			-- CDOR_OR_ID
	OVERRIDE_DESC varchar(100) NULL,		-- Derived from CDOR_OR_ID
	MEM_KEY int NOT NULL,					-- Derived from MEME_CK
	MEM_SRCKEY varchar(20) NULL,			-- MEME_CK
	OVERRIDE_AMT money NULL,				-- CDOR_OR_AMT
	OVERRIDE_VALUE varchar(30) NULL,		-- CDOR_OR_VALUE
--	OVERRIDE_DT datetime NOT NULL,			-- CDOR_OR_DT
	OVERRIDE_DT_KEY int NULL,				-- Derived from CDOR_OR_DT
	EXPLANATION_KEY int NOT NULL,			-- Derived from EXCD_ID
	EXCD_ID char(3) NULL,					-- EXCD_ID
	OVERRIDE_USER_ID varchar(10) NULL,		-- CDOR_OR_USID
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,
	CONSTRAINT CLAIM_OVERRIDE_PK PRIMARY KEY 
		(
		  CLAIM_ID ASC,
		  CLAIM_NUM ASC,
		  OVERRIDE_CD ASC
		)
) 
GO

--CREATE UNIQUE INDEX AK_CLAIM_OVERRIDE ON CLAIM_OVERRIDE
--(
--	OVERRIDE_TYPE ASC,
--	CLAIM_ID  ASC,
--	CLAIM_NUM  ASC
--)
--GO


--Drop Table dbo.CLAIM_PAYMENT_HOLD
CREATE TABLE dbo.CLAIM_PAYMENT_HOLD
	(
		GRP_SUBGRP_KEY  integer NOT NULL		--	GRCH.GRGR_CK
		,MEM_KEY  integer NOT NULL				--  MECH.MEME_CK
		,HOLD_EFF_DT datetime NOT NULL			--	GRCH.GRCH_EFF_DT and MECH.MECH_EFF_DT
		,HOLD_TERM_DT datetime NOT NULL			--	GRCH.GRCH_TERM_DT and MECH.MECH_TERM_DT
		,HOLD_DATE_TYPE_IND	char(1) NOT NULL	--	GRCH.GRCH_DATE_IND and MECH.MECH_DATE_IND
		,HOLD_DATE_TYPE_DESC varchar(100) NULL	
		,CLAIM_STS_RSN_CD char(4) NOT NULL		--	GRCH/MECH.CLST_MCTR_REAS
		,CLAIM_STS_RSN_DESC varchar(100) NULL
		,HOLD_STS_IND char(1) NOT NULL			--	GRCH.GRCH_STS and MECH.MECH_STS
		,HOLD_STS_DESC varchar(100) NULL
		,DATA_SOURCE_CD char(4) NULL			--  GRCH or MECH
		,INS_AUDIT_KEY  integer  NOT NULL 
		,UPD_AUDIT_KEY  integer  NOT NULL 
		,PROV_KEY  integer  NOT NULL 
		 CONSTRAINT CLAIM_PAYMENT_HOLD_PK PRIMARY KEY CLUSTERED 
			(
				GRP_SUBGRP_KEY ASC,
				MEM_KEY ASC,
				PROV_KEY ASC,
				HOLD_EFF_DT ASC
			)
	)
GO


--DROP TABLE dbo.CLAIM_PROV_NOT_FOUND
CREATE TABLE dbo.CLAIM_PROV_NOT_FOUND
	(
		CLAIM_KEY INT NULL
		,CLAIM_ID VARCHAR (20) NOT NULL
		,INITIAL_DATE DATETIME NULL
		,COMPLETED_DATE DATETIME NULL
		,CONSTRAINT PK_CLAIM_PROV_NOT_FOUND PRIMARY KEY CLUSTERED 
			(
				CLAIM_ID ASC
			)
	)
GO


CREATE TABLE dbo.CLAIM_STATUS
(
	CLAIM_STATUS_KEY  integer  NOT NULL ,
	CLAIM_KEY  integer  NOT NULL ,
	CLAIM_STS_SEQ_NUM  integer  NOT NULL ,
	STS_CD  varchar(20)  NULL ,
	STS_DESC  varchar(100)  NULL ,
	STS_RSN_CD  varchar(20)  NULL ,
	STS_RSN_DESC  varchar(100)  NULL ,
	STS_DTM  datetime  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CLAIM_ID varchar(20) NULL,			-- Added 9/9/2009 JEP
	[USER_ID] varchar(20) NULL, 		-- Added 9/9/2009 JEP
	USER_KEY integer NULL, 				-- Added 9/9/2009 JEP
	MEM_SRCKEY varchar(20) NULL, 		-- Added 9/9/2009 JEP
	MEM_KEY integer NULL,				-- Added 9/9/2009 JEP
	CONSTRAINT  CLAIM_STATUS_PK PRIMARY KEY (CLAIM_STATUS_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_CLAIM_STATUS ON CLAIM_STATUS
(
	CLAIM_ID  ASC,
	CLAIM_STS_SEQ_NUM  ASC
)
go


CREATE TABLE dbo.CLASS_DIM
(
	CLASS_KEY  integer  NOT NULL ,
	GRP_SRCKEY  varchar(20)  NOT NULL ,
	CLASS_ID  varchar(20)  NULL ,
	CLASS_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  CLASS_DIM_PK PRIMARY KEY (CLASS_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_CLASS_DIM ON CLASS_DIM
(
	GRP_SRCKEY  ASC,
	CLASS_ID  ASC
)
go


CREATE TABLE dbo.CODE_MGT
(
	CODE_KEY  integer  NOT NULL ,
	CODE_TYPE  varchar(50)  NOT NULL ,
	CODE_CATEGORY  varchar(50)  NULL ,
	CODE_VALUE  varchar(20)  NOT NULL ,
	CODE_DESC  varchar(255)  NOT NULL ,
	EFF_DATE  datetime  NOT NULL ,
	END_DATE  datetime  NOT NULL ,
	SOURCE  varchar(50)  NOT NULL ,
	CONSTRAINT  XPKCODE_MGT PRIMARY KEY (CODE_KEY  ASC)
)
go


CREATE  UNIQUE INDEX XAK1CODE_MGT ON CODE_MGT
(
	CODE_CATEGORY  ASC,
	CODE_TYPE  ASC,
	CODE_VALUE  ASC
)
go


CREATE TABLE dbo.COMMENT_BILLENT
(
	BILLENT_KEY  integer  NOT NULL ,
	COMMENT_KEY  integer  NOT NULL ,
	COMMENT_BILLENT_EFF_DT  datetime  NOT NULL ,
	CLASS_PLAN_ID  varchar(20)  NOT NULL ,
	ARNGMT_ID  varchar(20)  NOT NULL ,
	COMMENT_BILLENT_END_DT  datetime  NULL ,
	BILL_COMM_PCT  integer  NULL ,
	AGREEMENT_CD  varchar(20)  NULL ,
	AGREEMENT_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  COMMENT_BILLENT_PK PRIMARY KEY (BILLENT_KEY  ASC,COMMENT_KEY  ASC,COMMENT_BILLENT_EFF_DT  ASC,CLASS_PLAN_ID  ASC,ARNGMT_ID  ASC)
)
go


CREATE TABLE dbo.COMMENT_DIM
(
	COMMENT_KEY  integer  NOT NULL ,
	COMMENT_SRCKEY  varchar(20)  NOT NULL ,
	COMMENT_ID  varchar(20)  NOT NULL ,
	COMMENT_NAME  varchar(100)  NOT NULL ,
	ENT_TYPE_CD  varchar(10)  NOT NULL ,
	ENT_TYPE_DESC  varchar(100)  NOT NULL ,
	COMMENT_REC_CNCL_DT  datetime  NULL ,
	CMN_ENT_ID  varchar(20)  NULL ,
	CMN_ENT_NAME  varchar(100)  NULL ,
	CMN_LAST_NAME  varchar(40)  NULL ,
	CMN_FIRST_NAME  varchar(20)  NULL ,
	CMN_MID_INIT  char(1)  NULL ,
	MAILG_ADDR_LN_1  varchar(100)  NULL ,
	MAILG_ADDR_LN_2  varchar(100)  NULL ,
	MAILG_ADDR_LN_3  varchar(100)  NULL ,
	MAILG_ADDR_CITY_NAME  varchar(100)  NULL ,
	MAILG_ADDR_STATE_CD  varchar(10)  NULL ,
	MAILG_ADDR_POSTL_CD  varchar(10)  NULL ,
	MAILG_ADDR_CNTY_NAME  varchar(100)  NULL ,
	MAILG_ADDR_CNTRY_CD  varchar(10)  NULL ,
	PH_NUM  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	INDIVIDUAL_ONLY_IND char(1) NULL ,		-- Added 11/11/2011 JEP HD55214
	CONSTRAINT  COMMENT_DIM_PK PRIMARY KEY (COMMENT_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_COMMENT_DIM ON COMMENT_DIM
(
	COMMENT_ID  ASC,
	CMN_ENT_ID  ASC,
	COMMENT_SRCKEY  ASC
)
go


CREATE TABLE dbo.COMMENT_LICENSE
(
	COMM_LIC_KEY  integer  NOT NULL ,
	COMMENT_KEY  integer  NOT NULL ,
	CMN_LIC_LOC  varchar(20)  NULL ,
	CMN_LIC_EFF_DT  datetime  NULL ,
	CMN_LIC_TERM_DT  datetime  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  COMMENT_LICENSE_PK PRIMARY KEY (COMM_LIC_KEY  ASC)
)
go

CREATE TABLE dbo.COMMENT_ADDRESS
(
	COMMENT_ADDR_KEY int NOT NULL,
	COMMENT_KEY int NOT NULL,
	COMMENT_ID varchar(12) NOT NULL,
	ADDR_TYPE varchar(1) NOT NULL,
	ADDR_LN_1 varchar(40) NULL,
	ADDR_LN_2 varchar(40) NULL,
	ADDR_LN_3 varchar(40) NULL,
	ADDR_CITY varchar(19) NULL,
	ADDR_STATE varchar(2) NULL,
	ADDR_POSTAL_CD varchar(11) NULL,
	ADDR_COUNTY varchar(20) NULL,
	PHONE_NUM varchar(20) NULL,
	PHONE_EXT varchar(4) NULL,
	FAX_NUM varchar(20) NULL,
	FAX_EXT varchar(4) NULL,
	EMAIL varchar(40) NULL,
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,
 CONSTRAINT PK_COMMENT_ADDRESS PRIMARY KEY CLUSTERED 
	(
		COMMENT_ADDR_KEY ASC
	)
)
GO


CREATE TABLE dbo.COMMENT_POLICY
(
	COMMENT_POL_KEY  integer  NOT NULL ,
	COMMENT_KEY  integer  NOT NULL ,
	INS_POL_DESC  varchar(100)  NULL ,
	INS_EFF_DT  datetime  NULL ,
	INS_TERM_DT  datetime  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  COMMENT_POLICY_PK PRIMARY KEY (COMMENT_POL_KEY  ASC)
)
go


CREATE TABLE dbo.COMMENT_RELATIONSHIP
(
	COMMENT_REL_KEY  integer  NOT NULL ,
	COMMENT_KEY  integer  NOT NULL ,
	RELATED_COMMENT_KEY  integer  NOT NULL ,
	COMMENT_REL_EFF_DT  datetime  NULL ,
	COMMENT_REL_TERM_DT  datetime  NULL ,
	COMMENT_REL_TRSN_CD  varchar(20)  NULL ,
	COMMENT_REL_TRSN_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  COMMENT_RELATIONSHIP_PK PRIMARY KEY (COMMENT_REL_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_COMMENT_RELATIONSHIP ON COMMENT_RELATIONSHIP
(
	COMMENT_KEY  ASC,
	RELATED_COMMENT_KEY  ASC,
	COMMENT_REL_EFF_DT  ASC
)
go


CREATE TABLE dbo.COMMISSION_DIM
(
	COMM_KEY  integer  NOT NULL ,
	COMM_TYPE_CD  varchar(10)  NOT NULL ,
	COMM_TYPE_DESC  varchar(100)  NULL ,
	COMM_RSN_CD  varchar(10)  NULL ,
	COMM_RSN_DESC  varchar(100)  NULL ,
	CALC_MTHD_CD  varchar(10)  NULL ,
	CALC_MTHD_DESC  varchar(100)  NULL ,
	BILL_COMPNT_ID  varchar(20)  NULL ,
	ARNGMT_ID  varchar(20)  NULL ,
	SCHED_ID  varchar(20)  NULL ,
	SCHED_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	COMM_SRC_CD varchar(10) NOT NULL , 
	COMM_SRC_DESC varchar(100) NULL ,
	CONSTRAINT  COMMISSION_DIM_PK PRIMARY KEY (COMM_KEY  ASC)
)
go

--DROP INDEX COMMISSION_DIM.AK_COMMISSION_DIM
CREATE  UNIQUE INDEX AK_COMMISSION_DIM ON COMMISSION_DIM
(
	COMM_TYPE_CD  ASC,
	COMM_TYPE_DESC  ASC,		-- Added 10/4/2008 JEP
	COMM_RSN_CD  ASC,
	CALC_MTHD_CD  ASC,
	BILL_COMPNT_ID  ASC,
	ARNGMT_ID  ASC,
	SCHED_ID  ASC ,
	COMM_SRC_CD ASC				-- Added 5/13/2010 JEP
)
go


CREATE TABLE dbo.COMMISSION_FACT
(
	COMM_FACETS_LOB_KEY  integer  NOT NULL ,
	COMM_PAYEE_KEY  integer  NOT NULL ,
	BAT_KEY  integer  NOT NULL ,
	COMMENT_KEY  integer  NOT NULL ,
	COMM_SEQ_NUM  integer  NOT NULL ,
	FACETS_SRC_CD  varchar(10)  NOT NULL ,
	LOB_KEY  integer  NOT NULL ,
	PAYOR_LOB_KEY  integer  NOT NULL ,
	PREM_DUE_DT_KEY  integer  NOT NULL ,
	COMM_PD_DT_KEY  integer  NOT NULL ,
	COMM_DUR_EFF_DT_KEY  integer  NOT NULL ,
	BILLENT_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	COMM_KEY  integer  NOT NULL ,
	CHK_PAYEE_KEY  integer  NOT NULL ,
	CHECK_KEY  integer  NOT NULL ,
	PREM_BILLD_AMT  money  NULL ,
	COMM_PD_AMT  money  NULL ,
	LIVES_CNT  integer  NULL ,
	SUB_CNT  integer  NULL ,
	SUM_NET_AMT  money  NULL ,
	CHK_REFR_ID  varchar(20)  NULL ,
	BILL_COMM_PCT  decimal(10,6)  NULL ,
	NET_COMM_AMT  money  NULL ,
	EARND_COMM_SRC_AMT  money  NULL ,
	ADJ_AMT_PD  money  NULL ,
	COMM_PCT  decimal(10,6)  NULL ,
	COMM_FLAT_AMT  money  NULL ,
	COMM_DUR_START  integer  NULL ,
	COMM_FROM_AMT  money  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,	-- Added 5/10/2010 // JEP
	BAT_ID varchar(20) NOT NULL ,	-- Added 5/13/2010 // JEP
	COMM_FACETS_LOB_ID varchar(20) NOT NULL ,	-- Added 5/13/2010 // JEP
	PAYEE_COMMENT_ID varchar(20) NOT NULL ,	-- Added 5/13/2010 // JEP
	COMMENT_ID varchar(20) NOT NULL ,	-- Added 5/13/2010 // JEP
	CONSTRAINT  COMMISSION_FACT_PK PRIMARY KEY (COMM_FACETS_LOB_KEY  ASC,COMM_PAYEE_KEY  ASC,BAT_KEY  ASC,COMMENT_KEY  ASC,COMM_SEQ_NUM  ASC,FACETS_SRC_CD  ASC)
)
go

-- 3/20/2008 // JEP: Table sourced from PSE 
-- DROP TABLE dbo.Contract
CREATE TABLE dbo.Contract
(
	ContractID int NOT NULL,
	ContractTypeID int NULL,
	BeginDate datetime NOT NULL,
	EndDate datetime NULL,
	PlanYear datetime NULL,
	GRGR_ID varchar(8) NULL,
	GroupName varchar(100) NULL,
	PlanName varchar(100) NULL,
	ContractPlanProfileID int NULL,
	ContractLimitID int NULL,
	MinimumHoursID int NULL ,
	WaitingPeriodID int NULL ,
	MinimumParticipationID int NULL,
	EmployerContribution1ID int NULL,
	EmployerContribution2ID int NULL,
	PersonalOption int NULL,
	DualChoice int NULL,
	Email varchar(100) NULL,
	FaxTo varchar(50) NULL,
	FaxNo varchar(15) NULL,
	FaxToCompany varchar(100) NULL,
	FaxMessage text NULL,
	FaxToSubject varchar(170) NULL,
	FaxAttach text NULL,
	EmaiCc varchar(100) NULL,
	ClientID int NULL,
	GPAI_ID varchar(8) NULL,
	StateFileIDOverride varchar(50) NULL,
	CreatedDate datetime NULL,
	CreatedBy varchar(20) NULL,
	CreatedDomain varchar(50) NULL,
	ModifiedDate datetime NULL,
	ModifiedBy varchar(20) NULL,
	ModifiedDomain varchar(50) NULL,
	ArchivedDate datetime NULL,
	ArchivedBy varchar(20) NULL,
	ArchivedDomain varchar(50) NULL,
 CONSTRAINT PK_Contract PRIMARY KEY CLUSTERED 
	(
		ContractID ASC
	)
)
GO

-- 3/20/2008 // JEP: Table sourced from PSE 
--DROP TABLE dbo.ContractAFA
CREATE TABLE dbo.ContractAFA
(
	GRGR_ID varchar(8) NOT NULL,
	ContractID int NOT NULL,
	CSCS_ID char(4) NOT NULL,
	AFAType char(1) NOT NULL,
	AnyKey varchar(20) NOT NULL,
	ClientID int NULL,
	ActualStopLoss decimal(18, 2) NULL,
	PercentLimit decimal(18, 2) NULL,
	Medical bit NULL ,
	Dental bit NULL ,
	Vision bit NULL ,
	Rx bit NULL ,
	BeginIncurred datetime NULL,
	EndIncurred datetime NULL,
	BeginPaid datetime NULL,
	EndPaid datetime NULL,
	Active bit NULL ,
	CreatedDate datetime NULL,
	CreatedBy varchar(20) NULL,
	CreatedDomain varchar(50) NULL,
	ModifiedDate datetime NULL,
	ModifiedBy varchar(20) NULL,
	ModifiedDomain varchar(50) NULL,
	ArchivedDate datetime NULL,
	ArchivedBy varchar(20) NULL,
	ArchivedDomain varchar(50) NULL,
	Limit money NULL,
 CONSTRAINT PK_ContractAFA PRIMARY KEY CLUSTERED 
	(
		GRGR_ID ASC,
		ContractID ASC,
		CSCS_ID ASC,
		AFAType ASC,
		AnyKey ASC
	)
)
GO

CREATE TABLE dbo.CUSTSERV_DIM
(
	CUSTSERV_KEY  integer  NOT NULL ,
	PAGE_TYPE_CD  varchar(10)  NOT NULL ,
	SRC_CD  varchar(10)  NULL ,
	SRC_DESC  varchar(100)  NULL ,
	CUST_TYPE_CD  varchar(10)  NULL ,
	CUST_TYPE_DESC  varchar(100)  NULL ,
	ABOUT_CD  varchar(10)  NULL ,
	ABOUT_DESC  varchar(100)  NULL ,
	CALL_TYPE_CD  varchar(10)  NULL ,
	CALL_TYPE_DESC  varchar(100)  NULL ,
	PRIORTY_CD  varchar(10)  NULL ,
	PRIORTY_DESC  varchar(100)  NULL ,
	SBJCT_CD  varchar(10)  NULL ,
	SBJCT_DESC  varchar(100)  NULL ,
	CAT_CD  varchar(10)  NULL ,
	CAT_DESC  varchar(100)  NULL ,
	STS_CD  varchar(10)  NULL ,
	STS_DESC  varchar(100)  NULL ,
	STS_RSN_CD  varchar(10)  NULL ,
	STS_RSN_DESC  varchar(100)  NULL ,
	CMPLAINT_IND  char(1)  NULL ,
	SATSFCTN_CD  varchar(10)  NULL ,
	SATSFCTN_DESC  varchar(100)  NULL ,
	EVER_IN_WORKFLOW_IND  char(1)  NULL ,
	ASSIGNED_USER_DEPT  varchar(30)  NULL ,
	LINK_RSN_CD  varchar(20)  NULL ,
	LINK_RSN_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  CUSTSERV_DIM_PK PRIMARY KEY (CUSTSERV_KEY  ASC)
)
go


CREATE TABLE dbo.CUSTSERV_FACT
(
	CUSTSERV_ID  varchar(20)  NOT NULL ,
	TASK_SEQ_NUM  integer  NOT NULL ,
	RCVD_DT_KEY  integer  NOT NULL ,
	INPUT_DT_KEY  integer  NOT NULL ,
	STS_DT_KEY  integer  NOT NULL ,
	INPUT_USER_KEY  integer  NOT NULL ,
	ASGND_USER_KEY  integer  NOT NULL ,
	CLOSED_USER_KEY  integer  NOT NULL ,
	INITATG_USER_KEY  integer  NOT NULL ,
	STS_USER_KEY  integer  NOT NULL ,
	STS_ASGN_USER_KEY  integer  NOT NULL ,
	LAST_UPD_USER_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	PROV_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	CUSTSERV_KEY  integer  NOT NULL ,
	LOB_KEY  integer  NOT NULL ,
	CLOSED_DT_KEY  integer  NOT NULL ,
	CURR_LOCN_DT_KEY  integer  NOT NULL ,
	LATST_WORKFLOW_DT_KEY  integer  NOT NULL ,
	CLASS_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	CALL_CNT  integer  NULL ,
	CUST_ID  varchar(20)  NULL ,
	INPUT_DTM  datetime  NULL ,
	LAST_UPD_DTM  datetime  NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  CUSTSERV_FACT_PK PRIMARY KEY (CUSTSERV_ID  ASC,TASK_SEQ_NUM  ASC)
)
go


CREATE TABLE dbo.DATE_DIM
(
	DT_KEY  integer  NOT NULL ,
	DATE_VALUE  datetime  NOT NULL ,
	DAY_OF_MONTH  varchar(3)  NULL ,
	MONTH_NUMBER  varchar(2)  NULL ,
	YEAR_VALUE  varchar(4)  NULL ,
	DAY_OF_WEEK  varchar(1)  NULL ,
	DAY_NAME  varchar(9)  NULL ,
	MONTH_NAME  varchar(9)  NULL ,
	DAY_OF_YEAR  varchar(3)  NULL ,
	MONTH_OF_YEAR  varchar(2)  NULL ,
	WEEK_OF_YEAR  varchar(2)  NULL ,
	HOLIDAY_INDICATOR  varchar(1)  NULL ,
	WORKDAY_INDICATOR  varchar(1)  NULL ,
	WEEKDAY_INDICATOR  varchar(1)  NULL ,
	WEEKEND_INDICATOR  varchar(1)  NULL ,
	QUARTER_OF_YEAR  varchar(1)  NULL ,
	SEASON  varchar(6)  NULL ,
	LAST_DAY_IN_MONTH  varchar(1)  NULL ,
	LAST_DAY_IN_QUARTER  varchar(1)  NULL ,
	LAST_DAY_IN_YEAR  varchar(1)  NULL ,
	CONSTRAINT  DATE_DIM_PK PRIMARY KEY (DT_KEY  ASC)
)
go


--Drop Table dbo.DEDUCTIBLE_RULE
CREATE TABLE dbo.DEDUCTIBLE_RULE
(
	DED_PFX varchar(20) NOT NULL,			--DEDE_PFX char(4) NOT NULL,
	ACCUM_NUM int NOT NULL,					--ACAC_ACC_NO smallint NOT NULL,
	DED_DESC varchar(100) NOT NULL,			--DEDE_DESC char(70) NOT NULL,
	RULE_CD int NOT NULL,					--DEDE_RULE smallint NOT NULL,
	RULE_DESC varchar(100) NOT NULL,		--DEDE_RULE smallint NOT NULL
	RELATED_ACCUM_NUM int NOT NULL,			--DEDE_REL_ACC_ID smallint NOT NULL,
	COB_MCARE_OOP_IND char(1) NOT NULL,		--DEDE_COB_OOP_IND char(1) NOT NULL,
	STOPLOSS_IND char(1) NOT NULL,			--DEDE_SL_IND char(1) NOT NULL,
	PERIOD_IND char(1) NOT NULL,			--DEDE_PERIOD_IND char(1) NOT NULL,
	PERIOD_DESC varchar(100) NULL,			--DEDE_PERIOD_IND char(1) NOT NULL,
	FAMILY_AMT money NOT NULL,				--DEDE_FAM_AMT money NOT NULL,
	FAMILY_CARRYOVER_AMT money NOT NULL,	--DEDE_FAM_AMT_CO money NOT NULL,
	MEMBER_AMT money NOT NULL,				--DEDE_MEME_AMT money NOT NULL,
	MEMBER_CARRYOVER_AMT money NOT NULL,	--DEDE_MEME_AMT_CO money NOT NULL,
	CARRYOVER_PROVISION_IND char(1) NOT NULL,	--DEDE_CO_BYPASS char(1) NOT NULL,
	INS_AUDIT_KEY  integer  NOT NULL,
	UPD_AUDIT_KEY  integer  NOT NULL,
 CONSTRAINT PK_DEDUCTIBLE_RULE PRIMARY KEY CLUSTERED 
	(
		DED_PFX ASC,
		ACCUM_NUM ASC
	)
) 
go



CREATE TABLE dbo.DIAGNOSIS_DIM
(
	DIAG_KEY  integer  NOT NULL ,
	--DIAG_CD_TYPE_CD  varchar(10)  NULL ,		-- Commented out 6/18/2012 JEP
	DIAG_CD  varchar(10)  NULL ,
	DIAG_CD_DESC  varchar(228)  NULL ,
	MDC_CD  varchar(10)  NULL ,
	MDC_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	DIAG_TYPE_CD varchar(10) NOT NULL,			-- Added 6/18/2012 JEP
	DIAG_TYPE_DESC varchar(100) NOT NULL,		-- Added 6/18/2012 JEP
	DIAG_TYPE_IND varchar(10) NOT NULL,			-- Added 6/18/2012 JEP
	CONSTRAINT  DIAGNOSIS_DIM_PK PRIMARY KEY (DIAG_KEY  ASC)
)
go


CREATE UNIQUE INDEX AK_DIAGNOSIS_DIM ON DIAGNOSIS_DIM
(
	DIAG_CD  ASC,
	DIAG_TYPE_CD ASC
)
go

--Drop Table dbo.DISALLOW_ITEM_BRIDGE
CREATE TABLE dbo.DISALLOW_ITEM_BRIDGE
(
	DISALLOW_ITEM_KEY  integer  NOT NULL ,
	DISALLOW_TYPE_CD  varchar(20)  NOT NULL ,
	EXPLANATION_KEY  integer  NOT NULL ,
	DISALLOW_TYPE_DESC  varchar(100)  NULL ,
	ITEM_DSALWD_AMT  money  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CLAIM_ID varchar(20) NOT NULL,
	CLAIM_NUM int NOT NULL,
	CONSTRAINT  DISALLOW_ITEM_BRIDGE_PK PRIMARY KEY (CLAIM_ID ASC,CLAIM_NUM ASC,DISALLOW_TYPE_CD ASC)
)
go


CREATE TABLE dbo.DRG_DIM
(
	DRG_KEY int NOT NULL ,
	DRG_CODE varchar (10) NOT NULL ,
	DRG_DESC varchar (100) NULL ,
	MDC_CODE varchar (10) NULL ,
	MDC_DESC varchar (100) NULL ,
	NDRG_EFF_DT datetime NOT NULL ,
	NDRG_END_DT datetime NOT NULL ,			
	CURRENT_IND varchar (1) NULL ,
	DRG_YEAR_APPLIED char(4) NOT NULL ,	-- New Field!!
	SRC_TYPE_CD varchar(10) NOT NULL ,	-- New Field!!
	SRC_TYPE_DESC varchar(100) NULL	,	-- New Field!!
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  DRG_DIM_PK PRIMARY KEY (DRG_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_DRG_DIM ON DRG_DIM
(
	DRG_CODE  ASC,
	NDRG_EFF_DT  ASC
)
go


CREATE TABLE dbo.DRUG_DIM
(
	[DRUG_KEY] [int] NOT NULL,
	[NDC_CODE] [varchar](20) NULL,
	[NDC_DESC] [varchar](100) NULL,
	[STRENGTH] [varchar](10) NULL,
	[UNIT_OF_MEASURE] [varchar](10) NULL,
	[DOSAGE_FORM_CODE] [varchar](30) NULL,
	[DOSAGE_FORM_DESC] [varchar](75) NULL,
	[BLOOD_GLUCOSE_REG_IND] [varchar](1) NULL,
	[FDA_LISTING] [varchar](10) NULL,
	[DISEASE_MGMT_CLASS] [varchar](100) NULL,
	[GENERIC_CD] [varchar](20) NULL,
	[GENERIC_DESC] [varchar](100) NULL,
	[GENERIC_CLASS] [varchar](20) NULL,
	[MAINT_DRUG_IND] [char](1) NULL,
	[MULTI_PROD_CD] [varchar](20) NULL,
	[MULTI_PROD_DESC] [varchar](100) NULL,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
	[BRAND_GENERIC] [char](1) NULL,
	[AHFS_CD] [varchar](10) NULL,
	[AHFS_DESC] [varchar](100) NULL,
	[GENERIC_CLASS_CD] [varchar](10) NULL,
	[GENERIC_CLASS_DESC] [varchar](100) NULL,
	[USC_CD] [varchar](10) NULL,
	[USC_DESC] [varchar](100) NULL,
	[GENERIC_THERAPY_CD] [varchar](10) NULL,
	[GENERIC_THERAPY_DESC] [varchar](100) NULL,
	[SPECIFIC_THERAPY_CD] [varchar](10) NULL,
	[SPECIFIC_THERAPY_DESC] [varchar](100) NULL,
	[DRUG_STD_UNIT_DESC] [varchar](100) NULL,
	[DRUG_CLASS_DESC] [varchar](100) NULL,
	GPI varchar(14) null,
	CONSTRAINT  DRUG_DIM_PK PRIMARY KEY (DRUG_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_DRUG_DIM ON DRUG_DIM
(
	NDC_CODE  ASC
)
go


CREATE TABLE dbo.ELIG_MO_FACT
(
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	PROD_KEY  integer  NOT NULL ,
	MO_DT_KEY  integer  NOT NULL ,
	DAY_OF_MO  varchar(100)  NOT NULL ,
	CLASS_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	MEM_CNT  integer  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  ELIG_MO_FACT_PK PRIMARY KEY (GRP_SUBGRP_KEY  ASC,PROD_KEY  ASC,MO_DT_KEY  ASC,DAY_OF_MO  ASC,CLASS_KEY  ASC,PLAN_KEY  ASC)
)
go


CREATE TABLE dbo.ELIGENT_DIM
(
	ELIGENT_KEY  integer  NOT NULL ,
	ELIG_TYPE_CD  varchar(20)  NULL ,
	ELIG_TYPE_DESC  varchar(100)  NULL ,
	ELIG_EFF_DT  datetime  NULL ,
	ELIG_IN_SEQ_DT  datetime  NULL ,
	SUB_FAMILY_CD  varchar(20)  NULL ,
	SUB_FAMILY_DESC  varchar(100)  NULL ,
	ELIG_VOID_IND  char(1)  NULL ,
	ELIG_REASON_CD  varchar(20)  NULL ,
	ELIG_REASON_DESC  varchar(100)  NULL ,
	ELIG_EXPLAN_CD  varchar(20)  NULL ,
	ELIG_EXPLAN_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  ELIGENT_DIM_PK PRIMARY KEY (ELIGENT_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_ELIGENT_DIM ON ELIGENT_DIM
(
	ELIG_TYPE_CD  ASC,
	ELIG_EFF_DT  ASC,
	ELIG_IN_SEQ_DT  ASC,
	SUB_FAMILY_CD  ASC,
	ELIG_VOID_IND  ASC,
	ELIG_REASON_CD  ASC,
	ELIG_EXPLAN_CD  ASC
)
go


CREATE TABLE dbo.ELIGIBILITY_DIM
(
	ELIG_KEY  integer  NOT NULL ,
	ELIG_IND  char(1)  NULL ,
	ELIG_CHG_RSN_CD  varchar(10)  NULL ,
	ELIG_CHG_RSN_DESC  varchar(100)  NULL ,
	OVRRD_IND  char(1)  NULL ,
	ENRLMT_STS_CD  varchar(10)  NULL ,
	ENRLMT_STS_DESC  varchar(100)  NULL ,
	INELIG_CD  varchar(10)  NULL ,
	INELIG_DESC  varchar(100)  NULL ,
	EXPLAN_CD  varchar(10)  NULL ,
	EXPLAN_DESC  varchar(100)  NULL ,
	ELIG_SRC_CD  varchar(10)  NULL ,
	ELIG_SRC_DESC  varchar(100)  NULL ,
	NETWORK_SET_PFX  varchar(20)  NULL ,
	MEDICAL_NTWK_CD char(1) NULL ,
	MEDICAL_NTWK_DESC varchar(50) NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  ELIGIBILITY_DIM_PK PRIMARY KEY (ELIG_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_ELIGIBILITY_DIM ON ELIGIBILITY_DIM
(
	ELIG_IND  ASC,
	ELIG_CHG_RSN_CD  ASC,
	OVRRD_IND  ASC,
	ENRLMT_STS_CD  ASC,
	INELIG_CD  ASC,
	EXPLAN_CD  ASC,
	ELIG_SRC_CD  ASC,
	NETWORK_SET_PFX  ASC,
	MEDICAL_NTWK_CD ASC,
	MEDICAL_NTWK_DESC ASC 
)
go

--Drop Table dbo.ELIGIBILITY_FACT
CREATE TABLE dbo.ELIGIBILITY_FACT
(
	PROD_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	ELIG_DT_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	REC_CNCL_DT_KEY  integer  NOT NULL ,
	SUB_KEY  integer  NOT NULL ,
	ELIG_KEY  integer  NOT NULL ,
	CREATD_DT_KEY  integer  NOT NULL ,
	CLASS_KEY  integer  NOT NULL ,
	PLAN_ENTRY_DT_KEY  integer  NOT NULL ,
	GROUP_ADMIN_KEY  integer  NOT NULL ,
	ELIGENT_MEM_KEY  integer  NOT NULL ,
	ELIGENT_SUB_KEY  integer  NOT NULL ,
	TRNS_CNT  integer  NULL ,
--	SUB_CNT  integer  NULL ,		-- Added 9/3/2008 // JEP Calculated Fields // Commented out 3/11/2009
--	MEM_CNT  integer  NULL ,		-- Added 9/3/2008 // JEP Calculated Fields // Commented out 3/11/2009
--	COBRA_IND char(1) NULL ,		-- Added 9/3/2008 // JEP Calculated Fields // Commented out 3/11/2009
--	COBRA_CNT  integer  NULL ,		-- Added 9/3/2008 // JEP Calculated Fields // Commented out 3/11/2009
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	MEM_TERM_DT_KEY integer NOT NULL ,	-- Added 9/19/2013 // JEP
	HIX_KEY integer NOT NULL ,			-- Added 1/10/2014 // JEP
	CONSTRAINT  ELIGIBILITY_FACT_PK PRIMARY KEY (PROD_KEY  ASC,MEM_KEY  ASC,ELIG_DT_KEY  ASC)
)
go


CREATE TABLE dbo.EXPLANATION_DIM
(
	EXPLANATION_KEY  integer  NOT NULL ,
	EXCD_ID  varchar(20)  NOT NULL ,
	EXPL_TYPE_CD  varchar(20)  NULL ,
	EXPL_TYPE_DESC  varchar(100)  NULL ,
	EXPL_STS_CD  varchar(20)  NULL ,
	EXPL_STS_DESC  varchar(100)  NULL ,
	EXPL_SHORT_TEXT  varchar(40)  NULL ,
	EXPL_LONG_TEXT1  varchar(70)  NULL ,
	EXPL_LONG_TEXT2  varchar(70)  NULL ,
	EXPL_CD_LIAB_CD  varchar(20)  NULL ,
	EXPL_CD_LIAB_DESC  varchar(100)  NULL ,
	EXPL_HC_STS_CAT_CD  varchar(20)  NULL ,
	EXPL_HC_STS_CAT_DESC  varchar(100)  NULL ,
	EXPL_HC_STS_CD  varchar(20)  NULL ,
	EXPL_HC_STS_DESC  varchar(100)  NULL ,
	EXPL_HC_ADJ_CD  varchar(20)  NULL ,
	EXPL_HC_ADJ_DESC  varchar(100)  NULL ,
	EXPL_REMIT_REMK_CD  varchar(20)  NULL ,
	EXPL_REMIT_REMK_DESC  varchar(100)  NULL ,
	EXPL_PROV_ADJ_CD  varchar(20)  NULL ,
	EXPL_PROV_ADJ_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  EXPLANATION_DIM_PK PRIMARY KEY (EXPLANATION_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_EXPLANATION_DIM ON EXPLANATION_DIM
(
	EXCD_ID  ASC
)
go


CREATE TABLE dbo.GROUP_ADMIN_DIM
(
	GROUP_ADMIN_KEY  integer  NOT NULL ,
	GROUP_ADMIN_ID  varchar(20)  NOT NULL ,
	GROUP_ADMIN_DESC  varchar(100)  NULL ,
	SUB_SA_EXPLN_CD  varchar(20)  NULL ,
	SUB_SA_EXPLN_DESC  varchar(100)  NULL ,
	SUB_STOP_AGE  integer  NULL ,
	SUB_STOP_CD  varchar(20)  NULL ,
	SUB_STOP_DESC  varchar(100)  NULL ,
	SP_SA_EXPLN_CD  varchar(20)  NULL ,
	SP_SA_EXPLN_DESC  varchar(100)  NULL ,
	SP_STOP_AGE  integer  NULL ,
	SP_STOP_CD  varchar(20)  NULL ,
	SP_STOP_DESC  varchar(100)  NULL ,
	DEP_SA_EXPLN_CD  varchar(20)  NULL ,
	DEP_SA_EXPLN_DESC  varchar(100)  NULL ,
	DEP_STOP_AGE  integer  NULL ,
	DEP_STOP_CD  varchar(20)  NULL ,
	DEP_STOP_DESC  varchar(100)  NULL ,
	STU_SA_EXPLN_CD  varchar(20)  NULL ,
	STU_SA_EXPLN_DESC  varchar(100)  NULL ,
	STU_STOP_AGE  integer  NULL ,
	STU_STOP_CD  varchar(20)  NULL ,
	STU_STOP_DESC  varchar(100)  NULL ,
	WAITING_PER_IND_CD  varchar(20)  NULL ,
	WAITING_PER_IND_DESC  varchar(100)  NULL ,
	WAITING_PER_TYPE_CD  varchar(20)  NULL ,
	WAITING_PER_TYPE_DESC  varchar(100)  NULL ,
	WAITING_PER_VAL  integer  NULL ,
	COVG_BEG_CD  varchar(20)  NULL ,
	COVG_BEG_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  GROUP_ADMIN_DIM_PK PRIMARY KEY (GROUP_ADMIN_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_GROUP_ADMIN_DIM ON GROUP_ADMIN_DIM
(
	GROUP_ADMIN_ID  ASC
)
go


CREATE TABLE dbo.GROUP_SUBGRP_BILLENT
(
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	BILLENT_KEY  integer  NOT NULL ,
	EFF_DT  datetime  NOT NULL ,
	END_DT  datetime  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  GROUP_SUBGRP_BILLENT_PK PRIMARY KEY (GRP_SUBGRP_KEY  ASC,BILLENT_KEY  ASC,EFF_DT  ASC)
)
go


CREATE TABLE dbo.GROUP_SUBGRP_DIM
(
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	GRP_SRCKEY  varchar(20)  NOT NULL ,
	GRP_ID  varchar(20)  NOT NULL ,
	GRP_NAME  varchar(100)  NOT NULL ,
	GRP_TYPE  varchar(30)  NULL ,
	TOT_EMP_NUM  integer  NULL ,
	EMP_NUM_BND_CD  varchar(10)  NULL ,
	STS_CD  varchar(20)  NULL ,
	STS_DESC  varchar(100)  NULL ,
	ADDR_LINE1  varchar(40)  NOT NULL ,
	ADDR_LINE2  varchar(40)  NULL ,
	ADDR_LINE3  varchar(40)  NULL ,
	CITY_NAME  varchar(30)  NOT NULL ,
	STATE_CD  varchar(2)  NOT NULL ,
	POSTL_CD  varchar(10)  NOT NULL ,
	COUNTY_CD  varchar(10)  NULL ,
	COUNTY_DESC  varchar(100)  NULL ,
	PHONE_NUM  varchar(20)  NULL ,
	SUBGRP_SRCKEY  varchar(20)  NULL ,
	SUBGRP_ID  varchar(20)  NULL ,
	SUBGRP_NAME  varchar(100)  NULL ,
	PARNT_GRP_SRCKEY  varchar(20)  NULL ,
	PARNT_GRP_ID  varchar(20)  NULL ,
	PARNT_GRP_NAME  varchar(100)  NULL ,
	CLIENT_STATE_CD  varchar(10)  NULL ,
	RNWL_MO_DAY_NUM  varchar(100)  NULL ,
	BILL_LVL_CD  varchar(10)  NULL ,
	ORIG_EFF_DT  datetime  NULL ,
	REC_CNCL_DT  datetime  NULL ,
	RNSTMT_DT  datetime  NULL ,
	REC_CNCLN_ENTERD_DT  datetime  NULL ,
	CNCLN_RSN_CD  varchar(10)  NULL ,
	CNCLN_RSN_DESC  varchar(100)  NULL ,
	EXPLAN_CD  varchar(10)  NULL ,
	EXPLAN_DESC  varchar(100)  NULL ,
	TERM_DT  datetime  NULL ,
	POLICY_NUM  varchar(30)  NULL ,
	GRP_POLICY_NAME  varchar(100)  NULL ,
	PHONE_EXT  varchar(4)  NULL ,
	FAX_NUM  varchar(20)  NULL ,
	FAX_EXT  varchar(4)  NULL ,
	EMAIL  varchar(40)  NULL ,
	CLIENT_ID  char(2)  NULL ,
	CLIENT_NAME  varchar(100)  NULL ,
	VIP_TYPE_CD  varchar(20)  NULL ,
	VIP_TYPE_DESC  varchar(100)  NULL ,
	MEMB_REL_ENT_ID  varchar(20)  NULL ,
	MEMB_REL_ENT_NAME  varchar(100)  NULL ,
	MKTG_REL_ENT_ID  varchar(20)  NULL ,
	MKTG_REL_ENT_NAME  varchar(100)  NULL ,
	SRVC_ENT_REL_ID  varchar(20)  NULL ,
	SRVC_ENT_REL_NAME  varchar(100)  NULL ,
	GRP_PRIOR_ANVRSRY_DT  datetime  NULL ,
	GRP_CURR_ANVRSRY_DT  datetime  NULL ,
	GRP_NEXT_ANVRSRY_DT  datetime  NULL ,
	CONTRACT_ANCHOR_DT  datetime  NULL ,
	PLAN_MATERIALS_SENT_DT  datetime  NULL ,
	CONTACT_LAST_NAME  varchar(40)  NULL ,
	CONTACT_FIRST_NAME  varchar(20)  NULL ,
	CONTACT_MID_INIT  char(1)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	RENEW_MONTH  varchar(50)  NULL ,
	AREA_CD varchar(10) NULL ,
	AREA_DESC varchar(100) NULL ,
	BUS_TYPE varchar(100) NULL ,
	BUS_LINE varchar(100) NULL ,
	BUS_CLIENT varchar(100) NULL , 
	GRP_EMP_ID_NUM varchar(9) NULL,
	CONSTRAINT  GROUP_SUBGRP_DIM_PK PRIMARY KEY (GRP_SUBGRP_KEY  ASC)
)
go


CREATE UNIQUE INDEX AK_GROUP_SUBGRP_DIM ON GROUP_SUBGRP_DIM
(
	GRP_SRCKEY  ASC,
	SUBGRP_SRCKEY  ASC
)
go

--CREATE UNIQUE INDEX AK_GROUP_SUBGRP_DIM_1 ON GROUP_SUBGRP_DIM
--(
--	GRP_ID,
--	SUBGRP_ID
--)
--go


CREATE TABLE dbo.GroupGPF 
(
	GRGR_ID varchar(12) NOT NULL ,
	ContractYear int NOT NULL ,
	GPFDate datetime NULL 
)
go

--DROP TABLE dbo.GroupExtendedInformation
CREATE TABLE dbo.GroupExtendedInformation
(
	GroupExtInfoID int NOT NULL,
	GRGR_ID varchar(8) NOT NULL,
	BeginDate datetime NOT NULL,
	EndDate datetime NULL,
	GroupSizeID int NULL,
	GroupSizeDescription varchar(100) NULL,
	ContinuationSizeID int NULL,
	ContinuationSizeDescription varchar(100) NULL,
	DepAgeLimit int NULL,
	FTSAgeLimit int NULL,
	EFT bit NULL,
	HSA bit NULL,
	CoveredSubscribers int NULL,
	ManleyID varchar(20) NULL,
	ManleyCobra bit NULL,
	ManleyFSA bit NULL,
	ManleyHRA bit NULL,
	CreatedDate datetime NULL,
	CreatedBy varchar(20) NULL,
	CreatedDomain varchar(50) NULL,
	ModifiedDate datetime NULL,
	ModifiedBy varchar(20) NULL,
	ModifiedDomain varchar(50) NULL,
	ArchivedDate datetime NULL,
	ArchivedBy varchar(20) NULL,
	ArchivedDomain varchar(50) NULL
)
go

/*
--IF OBJECT_ID('dbo.HEALTH_EXCHANGE_DIM') IS NOT NULL Drop Table dbo.HEALTH_EXCHANGE_DIM;
--GO
CREATE TABLE dbo.HEALTH_EXCHANGE_DIM
(
	HIX_KEY						INTEGER NOT NULL Primary Key,
	HIX_ID						VARCHAR(20) NOT NULL, 
	HIX_NAME					VARCHAR(100) NOT NULL, 
	HIX_CHANNEL_ID				VARCHAR(20) NOT NULL, 
	HIX_CHANNEL_NAME			VARCHAR(100) NOT NULL, 
	HIX_PLAN_ID					VARCHAR(20) NOT NULL, 
	HIX_PLAN_NAME				VARCHAR(100) NOT NULL, 
	HIX_NETWORK_ID				VARCHAR(20) NOT NULL, 
	HIX_NETWORK_NAME			VARCHAR(100) NOT NULL, 
	HIX_METAL_CD				VARCHAR(20) NOT NULL, 
	HIX_METAL_DESC				VARCHAR(100) NOT NULL, 
	HIX_PLAN_TYPE_CD			VARCHAR(20) NOT NULL, 
	HIX_PLAN_TYPE_DESC			VARCHAR(100) NOT NULL, 
	HIX_IN_OUT_CD				VARCHAR(20) NOT NULL, 
	HIX_IN_OUT_DESC				VARCHAR(100) NOT NULL, 
	HIX_SPONSOR_TYPE_CD			VARCHAR(20) NOT NULL, 
	HIX_SPONSOR_TYPE_DESC		VARCHAR(100) NOT NULL, 
	INS_AUDIT_KEY				INTEGER NOT NULL,
	UPD_AUDIT_KEY				INTEGER NOT NULL		
)
GO
*/


CREATE TABLE dbo.HEALTHWEB_TRANSACTIONS
(
	GRP_SUBGRP_KEY INTEGER NOT NULL,
	CLASS_KEY INTEGER NOT NULL,
	HW_GROUP_ID CHAR(8) NULL,
	HW_GROUP_NAME VARCHAR(100)  NULL,
	HW_SUBGROUP_ID CHAR(4) NULL,
	HW_SUBGROUP_NAME VARCHAR(100) NULL,
	HW_CLASS_ID CHAR(4) NULL,
	HW_CLASS_DESC VARCHAR(100) NULL,
	HW_EXTERNAL_ID VARCHAR(50) NULL,
	HW_SUBSCRIBER_ID CHAR(9) NULL,
	HW_TRANSACTION_ID INTEGER NULL,
	HW_STATUS VARCHAR(20) NULL,
	HW_TRANSACTION_TYPE VARCHAR(255) NULL,
	HW_USER_SUBMISSION_DT DATETIME NULL,
	HW_CREATED_DT DATETIME NULL,
	HW_LAST_UPDATE_DT DATETIME NULL,
	HW_COMMENTS VARCHAR(255) NULL,
)
GO


CREATE TABLE dbo.HOLD_ACCT_DIM
(
	HOLD_ACCT_KEY  integer  NOT NULL ,
	HOLD_ACCT_CD  varchar(10)  NOT NULL ,
	HOLD_ACCT_USER  varchar(100)  NULL ,
	HOLD_ACCT_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  HOLD_ACCT_DIM_PK PRIMARY KEY (HOLD_ACCT_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_HOLD_ACCT_DIM ON HOLD_ACCT_DIM
(
	HOLD_ACCT_CD  ASC
)
go


CREATE TABLE dbo.HOSPITAL_DIM
(
	HOSPITAL_KEY  integer  NOT NULL ,
	BILL_CLASS_CD  varchar(10)  NOT NULL ,
	BILL_DESC  varchar(100)  NULL ,
	FACL_TYPE_CD  varchar(10)  NULL ,
	BILL_FREQ_CD  varchar(10)  NULL ,
	BILL_FREQ_DESC  varchar(100)  NULL ,
	ADM_TYPE_CD  varchar(10)  NULL ,
	ADM_TYPE_DESC  varchar(100)  NULL ,
	DISCH_STS_CD  varchar(10)  NULL ,
	DISCH_STS_DESC  varchar(100)  NULL ,
	DRG_APPLIED_IND  char(1)  NOT NULL ,
	ADM_DT  datetime  NULL ,
	DISCH_DT  datetime  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  HOSPITAL_DIM_PK PRIMARY KEY (HOSPITAL_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_HOSPITAL_DIM ON HOSPITAL_DIM
(
	BILL_CLASS_CD  ASC,
	FACL_TYPE_CD  ASC,
	BILL_FREQ_CD  ASC,
	ADM_TYPE_CD  ASC,
	DISCH_STS_CD  ASC,
	DRG_APPLIED_IND  ASC,
	ADM_DT  ASC,
	DISCH_DT  ASC
)
go


--IF OBJECT_ID('dbo.IBNR_COMPLETION_FACTOR') IS NOT NULL Drop Table dbo.IBNR_COMPLETION_FACTOR;
--GO
CREATE TABLE dbo.IBNR_COMPLETION_FACTOR
(
    IBNR_KEY          bigint NOT NULL,
    IBNR_DT_KEY       int NOT NULL,
    IBNR_YEARMONTH    int NOT NULL,
    IBNR_COMM_MED     decimal(18,7),
    IBNR_COMM_DEN     decimal(18,7),
    IBNR_MCARE        decimal(18,7),
    IBNR_OR_MCARE     decimal(18,7),
    IBNR_ID_MCARE     decimal(18,7),
    IBNR_OR_MCAID     decimal(18,7),
    IBNR_OR_MT_INDV    decimal(18,7),
    IBNR_OR_MT_GRP    decimal(18,7),
    IBNR_OR_SMALL_GRP decimal(18,7),
    IBNR_OR_LARGE_GRP decimal(18,7),
    IBNR_OR_INDV       decimal(18,7),
    IBNR_OR_HKC       decimal(18,7),
    IBNR_MT_SMALL_GRP decimal(18,7),
    IBNR_MT_LARGE_GRP decimal(18,7),
    IBNR_MT_INDV       decimal(18,7),
    IBNR_ID_INDV       decimal(18,7),
    IBNR_ID_GRP       decimal(18,7),
    IBNR_ID_SMALL_GRP decimal(18,7),
    IBNR_ID_LARGE_GRP decimal(18,7),
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,	
	CONSTRAINT PK_IBNR_COMPLETION_FACTOR PRIMARY KEY CLUSTERED (IBNR_KEY ASC)
);
GO
-- Creating Alternate Key
CREATE UNIQUE INDEX AK_IBNR_COMPLETION_FACTOR ON IBNR_COMPLETION_FACTOR (IBNR_DT_KEY  ASC)
GO


CREATE TABLE dbo.LETTER_DIM
(
	LETTER_KEY  integer  NOT NULL ,
	LETTER_ID  varchar(20)  NOT NULL ,
	LETTER_DESC  varchar(100)  NOT NULL ,
	LETTER_TYPE_CD  varchar(10)  NULL ,
	GENRN_MTHD_CD  varchar(10)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	LETTER_TYPE_DESC  varchar(100)  NOT NULL ,		-- Added 20091104 // JEP
	CONSTRAINT  LETTER_DIM_PK PRIMARY KEY (LETTER_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_LETTER_DIM ON LETTER_DIM
(
	LETTER_ID  ASC, LETTER_TYPE_CD ASC
)
go


CREATE TABLE dbo.LETTER_FACT
(
	LETTER_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	BILLENT_KEY  integer  NOT NULL ,
	CREAT_DT_KEY  integer  NOT NULL ,
	SEQ_NUM  integer  NOT NULL ,
	PRT_DT_KEY  integer  NOT NULL ,
	COV_DUE_DT_KEY  integer  NOT NULL ,
	LETTER_MAIL_DT_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	REQ_USER_KEY  integer  NOT NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	ATTACH_SOURCE_ID Datetime NOT NULL ,		-- Added 20091104 // JEP
	ATTACH_DEST_ID Datetime NOT NULL ,			-- Added 20091104 // JEP
	ATTACH_DESC varchar(100) NULL ,				-- Added 20091104 // JEP
	CONSTRAINT LETTER_FACT_PK PRIMARY KEY (LETTER_KEY ASC,MEM_KEY ASC,CREAT_DT_KEY ASC,SEQ_NUM ASC,ATTACH_SOURCE_ID ASC,ATTACH_DEST_ID ASC)
)
go


--Drop Table dbo.LIMIT_RULE
CREATE TABLE dbo.LIMIT_RULE
(
	LMT_PFX varchar(20) NOT NULL,				--LTLT_PFX char(4) NOT NULL,
	ACCUM_NUM int NOT NULL,						--ACAC_ACC_NO smallint NOT NULL,
	LMT_DESC varchar(100) NOT NULL,				--LTLT_DESC varchar(70) NOT NULL,
	RULE_CD char(1) NOT NULL,					--LTLT_RULE char(1) NOT NULL,
	RULE_DESC varchar(100) NOT NULL,				--LTLT_RULE char(1) NOT NULL,
	CATEGORY_CD char(1) NOT NULL,					--LTLT_CAT char(1) NOT NULL,
	CATEGORY_DESC varchar(100) NULL,					--LTLT_CAT char(1) NOT NULL,
	LEVEL_CD char(1) NOT NULL,				--LTLT_LEVEL char(1) NOT NULL,
	LEVEL_DESC varchar(100) NULL,				--LTLT_LEVEL char(1) NOT NULL,
	PERIOD_IND char(1) NOT NULL,			--LTLT_PERIOD_IND char(1) NOT NULL,
	PERIOD_DESC varchar(100) NULL,			--LTLT_PERIOD_IND char(1) NOT NULL,
	INCL_EXCL_IND char(1) NOT NULL,				--LTLT_IX_IND char(1) NOT NULL,
	INCL_EXCL_DESC varchar(100) NULL,				--LTLT_IX_IND char(1) NOT NULL,
	INCL_EXCL_TYPE_CD char(1) NOT NULL,				--LTLT_IX_TYPE char(1) NOT NULL,
	INCL_EXCL_TYPE_DESC varchar(100) NULL,				--LTLT_IX_TYPE char(1) NOT NULL,
	EXPLANATION_KEY INT NOT NULL,					--EXCD_ID char(3) NOT NULL,
	EXCD_ID varchar(20) NOT NULL,					--EXCD_ID char(3) NOT NULL,
	LMT_STOPLOSS_AMT_1 money NOT NULL,					--LTLT_AMT1 money NOT NULL,
	LMT_STOPLOSS_AMT_2 money NOT NULL,					--LTLT_AMT2 money NOT NULL,
	LMT_OPTIONS char(4) NOT NULL,					--LTLT_OPTS char(4) NOT NULL,
	SALARY_BASED_IND char(1) NOT NULL,			--LTLT_SAL_IND char(1) NOT NULL,
	LMT_DAYS smallint NOT NULL,						--LTLT_DAYS smallint NOT NULL,
	INS_AUDIT_KEY  int  NOT NULL,
	UPD_AUDIT_KEY  int  NOT NULL,
 CONSTRAINT PK_LIMIT_RULE PRIMARY KEY CLUSTERED 
(
	LMT_PFX ASC,
	ACCUM_NUM ASC
)
)
go



CREATE TABLE dbo.LINEOFBUS_DIM
(
	LOB_KEY  integer  NOT NULL ,
	LOB_ID  varchar(20)  NOT NULL ,
	LOB_DESC  varchar(100)  NOT NULL ,
	LOB_TYPE_CD  varchar(10)  NULL ,
	PAYOR_ID  varchar(20)  NULL ,
	PAYOR_NAME  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	AREA_CD varchar(10) NULL ,
	AREA_DESC varchar(100) NULL ,
	BUS_TYPE varchar(100) NULL ,
	BUS_LINE varchar(100) NULL ,
	BUS_CLIENT varchar(100) NULL , 
	CONSTRAINT  FACETS_LOB_DIM_PK PRIMARY KEY (LOB_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_LINEOFBUS_DIM ON LINEOFBUS_DIM
(
	LOB_ID  ASC
)
go

CREATE TABLE [dbo].[MEMBER_ADDRESS](
	[MEM_KEY] [int] NOT NULL,
	[ADDR_TYPE_CD] [varchar](10) NOT NULL,
	[ADDR_TYPE_DESC] [varchar](100) NULL,
	[ADDR_LN_1] [varchar](100) NULL,
	[ADDR_LN_2] [varchar](100) NULL,
	[ADDR_LN_3] [varchar](100) NULL,
	[CITY_NAME] [varchar](100) NULL,
	[STATE_CD] [varchar](10) NULL,
	[STATE_NAME] [varchar](100) NULL,
	[ZIP_CD] [varchar](10) NULL,
	[CNTY_CD] [varchar](10) NULL,
	[CNTY_NAME] [varchar](100) NULL,
	[EFF_DT] [datetime] NOT NULL,
	[TERM_DT] [datetime] NOT NULL,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
	CONSTRAINT [MEMBER_ADDRESS_PK] PRIMARY KEY 
	(
		[MEM_KEY] ASC,
		[ADDR_TYPE_CD] ASC,
		[EFF_DT] ASC,
		[TERM_DT] ASC
	)
)
go

CREATE TABLE dbo.MEMBER_COB
(
	MEMBER_COB_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	INSUR_TYPE_CD  varchar(20)  NOT NULL ,
	INSUR_TYPE_DESC  varchar(100)  NULL ,
	INSUR_ORDER_CD  varchar(20)  NOT NULL ,
	INSUR_ORDER_DESC  varchar(100)  NULL ,
	INSUR_CARRIER_ID  varchar(20)  NULL ,
	INSUR_CARRIER_NAME  varchar(100)  NULL ,
	COB_EFF_DT  datetime  NULL ,
	COB_TERM_DT  datetime  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  COB_CARRIER_PK PRIMARY KEY (MEMBER_COB_KEY  ASC)
)
go

--Drop Table dbo.MEMBER_DIM
CREATE TABLE dbo.MEMBER_DIM
(
	MEM_KEY  integer  NOT NULL ,
	MEM_SRCKEY  varchar(20)  NOT NULL ,
	--MEM_UID  varchar(40)  NULL ,		-- Commenting Out 3/20/2008 // JEP
	MEM_DERIVED_ID  varchar(25)  NULL ,
	MEM_RECORD_NUM  varchar(11)  NULL ,
	SEX_CD  varchar(1)  NULL ,
	SSN  varchar(9)  NULL ,
	DEATH_DT  datetime  NULL ,
	BIRTH_DT  datetime  NULL ,
	CASE_ID  varchar(20)  NULL ,
	RELAT_CD  varchar(10)  NULL ,
	RELAT_DESC  varchar(100)  NULL ,
	COMP_RELAT_CD  varchar(10)  NULL ,
	COMP_RELAT_DESC  varchar(100)  NULL ,
	SUFFIX  integer  NULL ,
	SUB_SRCKEY  varchar(20)  NOT NULL ,
	SUB_ID  varchar(20)  NOT NULL ,
	--HIC_ID  varchar(20)  NULL ,				-- Dropped 4/5/2011 JEP
	TITLE  varchar(20)  NULL ,
	FIRST_NAME  varchar(20)  NOT NULL ,
	LAST_NAME  varchar(40)  NOT NULL ,
	MID_INIT  varchar(1)  NULL ,
	ADDR_LN_1  varchar(100)  NULL ,
	ADDR_LN_2  varchar(100)  NULL ,
	ADDR_LN_3  varchar(100)  NULL ,
	CITY_NAME  varchar(100)  NULL ,
	STATE_CD  varchar(10)  NULL ,
	STATE_NAME  varchar(100)  NULL ,
	POSTL_CD  varchar(10)  NULL ,
	CNTY_CD  varchar(10)  NULL ,
	CNTY_NAME  varchar(100)  NULL ,
	LANG_CD  varchar(10)  NULL ,
	LANG_DESC  varchar(100)  NULL ,
	STUD_IND  char(1)  NOT NULL ,
	LST_STUD_VRFN_DT  datetime  NULL ,
	SUB_HIRE_DT  datetime  NULL ,
	SUB_ORIG_EFF_DT  datetime  NULL ,
	SUB_APPL_RCVD_DT  datetime  NULL ,
	MEM_ADDED_DT  datetime  NULL ,
	EMP_IND  char(1)  NULL ,
	BILLENT_KEY  integer  NOT NULL ,
	FULL_NAME  varchar(60)  NOT NULL ,
	LAST_FIRST_NAME  varchar(60)  NOT NULL ,
	MEDICAID_NUM  varchar(20)  NULL ,
	--MEDICARE_NUM  varchar(20)  NULL ,			-- Dropped 4/5/2011 JEP
	MEDICARE_ELIG_IND  char(1)  NULL ,
	CASE_MGT_IND  char(1)  NULL ,
	STS_CD  varchar(10)  NULL ,
	STS_DESC  varchar(100)  NULL ,
	FAMILY_LINK_ID  varchar(20)  NULL ,
	WORK_PHONE  varchar(20)  NULL ,
	WORK_PHONE_EXT  varchar(4)  NULL ,
	HANDICAP_CD  varchar(20)  NULL ,
	HANDICAP_DESC  varchar(100)  NULL ,
	HANDICAP_EFF_DT  datetime  NULL ,			-- Added 9/10/2008 JEP
	HANDICAP_TERM_DT  datetime  NULL ,			-- Added 9/10/2008 JEP
	HANDICAP_ORIG_CD  varchar(20)  NULL ,		-- Added 9/10/2008 JEP
	HANDICAP_ORIG_DESC  varchar(100)  NULL ,	-- Added 9/10/2008 JEP
	HANDICAP_ORIG_EFF_DT  datetime  NULL ,
	HANDICAP_ORIG_TERM_DT  datetime  NULL ,		-- Added 9/10/2008 JEP
	ORIG_EFF_DT  datetime  NULL ,
	PREXIST_EFF_DT  datetime  NULL ,
	PREXIST_TERM_DT  datetime  NULL ,
	PREV_PREXIST_EFF_DT  datetime  NULL ,
	PREV_PREXIST_TERM_DT  datetime  NULL ,
	STU_TYPE_CD  varchar(20)  NULL ,
	STU_TYPE_DESC  varchar(100)  NULL ,
	SUB_VIP_CD  varchar(20)  NULL ,
	SUB_VIP_DESC  varchar(100)  NULL ,
	USER_ID  varchar(20)  NULL ,
	LST_ADDR_UPDATE_DT  datetime  NULL ,
	LST_MEM_UPDATE_DT  datetime  NULL ,
	DPNDT_COVG_CD  varchar(20)  NULL ,
	DPNDT_COVG_DESC  varchar(100)  NULL ,
	ID_CARD_REQUEST_DT  datetime  NULL ,
	ORIG_MEM_ID  varchar(20)  NULL ,
	MARITAL_STS_CD  varchar(20)  NULL ,
	MARITAL_STS_DESC  varchar(100)  NULL ,
	MEM_APP_IMAGE  varchar(100)  NULL ,
	MEM_RESTRICTED_IND char(1) NULL ,
	APPLICANT_TYPE_CD char(4) NULL ,
	APPLICANT_TYPE_DESC varchar(100) NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	EMAIL varchar(50) NULL ,
	PRIVACY_IND char(1) NULL ,
	PHONE varchar(20) NULL ,
	PHONE_EXT varchar(4) NULL ,
	GRP_SRCKEY varchar(20) NULL ,
	GRP_ID varchar(20) NULL ,
	MAIL_ADDR_LN_1 varchar(100) NULL , 
	MAIL_ADDR_LN_2 varchar(100) NULL , 
	MAIL_ADDR_LN_3 varchar(100) NULL , 
	MAIL_CITY_NAME varchar(100) NULL , 
	MAIL_STATE_CD varchar(10) NULL , 
	MAIL_STATE_NAME varchar(100) NULL , 
	MAIL_POSTL_CD varchar(10) NULL , 
	MAIL_CNTY_CD varchar(10) NULL , 
	MAIL_CNTY_NAME varchar(100) NULL , 
	HIC_NUM varchar(20) NULL , 
	ORIG_HIC_NUM varchar(20) NULL , 
	MASTER_MEM_ID varchar(20) NULL ,
	CONSTRAINT  MEMBER_DIM_PK PRIMARY KEY (MEM_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_MEMBER_DIM ON MEMBER_DIM
(
	MEM_SRCKEY  ASC
)
go

--Drop Table dbo.MEMBER_RATE_DATA
CREATE TABLE dbo.MEMBER_RATE_DATA
	(
		MEM_RATE_DATA_KEY int NOT NULL,			-- Primary Key
		MEM_KEY int NOT NULL,					-- MEME_CK int NOT NULL,
		RATE_DATA_EFF_DT datetime NOT NULL,		-- MERD_EFF_DT/MERT_EFF_DT datetime NOT NULL,
		RATE_DATA_INSEQ_DT datetime NOT NULL,	-- MERD_INSQ_DT datetime NOT NULL,
		RATE_DATA_TERM_DT datetime NOT NULL,	-- MERT_TERM_DT datetime NOT NULL,
		GRP_SUBGRP_KEY int NOT NULL,			-- GRGR_CK int NOT NULL,
		SMOKER_IND char(1) NOT NULL,			-- MERT_SMOKER_IND char(1) NOT NULL Y/N
		RATE_DATA_TYPE_CD varchar(20) NOT NULL,	-- MERD_TYPE char(2) NOT NULL,
		RATE_DATA_TYPE_DESC varchar(100) NOT NULL,
		PLAN_KEY int NOT NULL,					-- CSPI_ID char(8) NOT NULL,
		ELECTED_UNITS int NOT NULL,				-- MERD_UNITS int NOT NULL,
		RATE_MOD_FACTOR int NOT NULL,				-- MERD_MOD_FCTR int NOT NULL,
		RATE_MOD_AMT money NOT NULL,			-- MERD_MOD_AMT money NOT NULL,
		UW_CLASS_CD_1 varchar(20) NOT NULL,		-- MERT_MCTR_FCT1 char(4) NOT NULL
		UW_CLASS_DESC_1 varchar(100) NOT NULL,
		UW_CLASS_CD_2 varchar(20) NOT NULL,		-- MERT_MCTR_FCT2 char(4) NOT NULL
		UW_CLASS_DESC_2 varchar(100) NOT NULL,
		UW_CLASS_CD_3 varchar(20) NOT NULL,		-- MERT_MCTR_FCT3 char(4) NOT NULL
		UW_CLASS_DESC_3 varchar(100) NOT NULL,
		DATA_SOURCE_CD char(4) NOT NULL,		-- MERD or MERT
		INS_AUDIT_KEY int NOT NULL,
		UPD_AUDIT_KEY int NOT NULL,
	 CONSTRAINT MEMBER_RATE_DATA_PK PRIMARY KEY CLUSTERED (MEM_RATE_DATA_KEY ASC)
	)
go

CREATE UNIQUE INDEX AK_MEMBER_RATE_DATA ON MEMBER_RATE_DATA
(
	MEM_KEY ASC,
	RATE_DATA_EFF_DT ASC,
	RATE_DATA_INSEQ_DT ASC,
	DATA_SOURCE_CD ASC
)
go


CREATE TABLE dbo.MEMBER_STOPLOSS
(
	MEM_STOPLOSS_KEY int NOT NULL,
	MEM_KEY int NOT NULL,
	BILLENT_KEY int NOT NULL,
	ALT_FUND_KEY int NOT NULL,
	MEM_STOPLOSS_AMT money NULL,
	MEM_EXCESS_AMT money NULL,
	TIER_NUM varchar(20) NULL,
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,
	CONSTRAINT MEMBER_STOPLOSS_PK PRIMARY KEY (MEM_STOPLOSS_KEY ASC)
) 
go


CREATE UNIQUE INDEX AK_MEMBER_STOPLOSS ON MEMBER_STOPLOSS
(
	MEM_KEY,
	BILLENT_KEY,
	ALT_FUND_KEY
)
go


CREATE TABLE dbo.PAYEE_DIM
(
	PAYEE_KEY  integer  NOT NULL ,
	PAYEE_SRCKEY  varchar(20)  NOT NULL ,
	FIRST_NAME  varchar(20)  NULL ,
	LAST_NAME  varchar(40)  NULL ,
	MID_INIT  char(1)  NULL ,
	PAYEE_NAME  varchar(100)  NULL ,
	PAYEE_TYPE_CD  varchar(20)  NOT NULL ,
	PAYEE_TYPE_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PAYEE_DIM_PK PRIMARY KEY (PAYEE_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_PAYEE_DIM ON PAYEE_DIM
(
	PAYEE_SRCKEY  ASC,
	PAYEE_TYPE_CD  ASC
)
go


--DROP TABLE dbo.PCM_PS_PAID_CLAIMS_RPTS
CREATE TABLE dbo.PCM_PS_PAID_CLAIMS_RPTS (
	claim_id int NULL ,
	claim_ud varchar (15)  NULL ,
	claim_form_type int NULL ,
	claim_status_id int NULL ,
	claim_status varchar (15)  NULL ,
	invoice_number varchar (15)  NULL ,
	received_date datetime NULL ,
	entry_date datetime NULL ,
	claim_procedure_id int NULL ,
	from_service_date datetime NULL ,
	to_service_date datetime NULL ,
	the_benefit_class varchar (35)  NULL ,
	procedure_status_id int NULL ,
	procedure_status_ud varchar (15)  NULL ,
	status_type varchar (4)  NULL ,
	procedurecode_ud varchar (35)  NULL ,
	procedurecode_desc varchar (255)  NULL ,
	dx_1 varchar (35)  NULL ,
	dx_1_desc varchar (50)  NULL ,
	units numeric(15, 4) NULL ,
	charges money NULL ,
	contract_amount money NULL ,
	repriced_amount money NULL ,
	allowed_amount money NULL ,
	true_allowed_amount money NULL ,
	net_amount money NULL ,
	amount_paid money NULL ,
	patient_balance money NULL ,
	withhold_amount money NULL ,
	amount_withheld money NULL ,
	write_off money NULL ,
	cob_added money NULL ,
	cob_deducted money NULL ,
	copay_amount money NULL ,
	coinsurance_amount money NULL ,
	ffs_equivalent_amount money NULL ,
	deductible money NULL ,
	out_of_pocket money NULL ,
	ded_applied_to_oop tinyint NULL ,
	management_fee money NULL ,
	ineligible_amount money NULL ,
	vendor_id int NULL ,
	vendor_ud varchar (35)  NULL ,
	vendor_nm varchar (50)  NULL ,
	vendor_tax_id varchar (20)  NULL ,
	vendor_address_1 varchar (35)  NULL ,
	vendor_city varchar (35)  NULL ,
	vendor_state varchar (2)  NULL ,
	vendor_zip varchar (10)  NULL ,
	vendor_phone varchar (13)  NULL ,
	provider_id int NULL ,
	provider_full_name varchar (108)  NULL ,
	provider_upin varchar (35)  NULL ,
	referring_provider_full_name varchar (108)  NULL ,
	referring_provider_upin varchar (35)  NULL ,
	prov_contract_ud varchar (35)  NULL ,
	prov_contract_nm varchar (50)  NULL ,
	fee_schedule_id int NULL ,
	fee_schedule_modifier_id int NULL ,
	adjudication_date datetime NULL ,
	adj_run_id int NULL ,
	adj_run_ud varchar (35)  NULL ,
	accounting_cycle_id int NULL ,
	accounting_cycle_ud varchar (35)  NULL ,
	payables_run_date smalldatetime NULL ,
	payables_run_status_ud varchar (15)  NULL ,
	check_number varchar (22)  NULL ,
	check_date smalldatetime NULL ,
	its_paid varchar (3)  NULL ,
	in_accounting_date datetime NULL ,
	voucher_status_id int NULL ,
	voucher_status_date smalldatetime NULL ,
	pay_to varchar (8)  NULL ,
	account_profile_id int NULL ,
	last_update_user varchar (30)  NULL ,
	eligibility_id int NULL ,
	eligibility_ud varchar (35)  NULL ,
	dependent_id varchar (2)  NULL ,
	its_a_subscriber varchar (1)  NULL ,
	member_id int NULL ,
	member_last_name varchar (35)  NULL ,
	member_first_name varchar (35)  NULL ,
	member_last_first varchar (108)  NULL ,
	member_first_last varchar (71)  NULL ,
	member_birthdate datetime NULL ,
	member_gender varchar (1)  NULL ,
	member_ssn varchar (11)  NULL ,
	subscriber_id int NULL ,
	subscriber_last_name varchar (35)  NULL ,
	subscriber_first_name varchar (35)  NULL ,
	subscriber_last_first varchar (108)  NULL ,
	subscriber_first_last varchar (71)  NULL ,
	subscriber_birthdate datetime NULL ,
	subscriber_gender varchar (1)  NULL ,
	subscriber_ssn varchar (11)  NULL ,
	relationship_ud varchar (15)  NULL ,
	benefit_contract_ud varchar (35)  NULL ,
	benefit_contract_nm varchar (50)  NULL ,
	benefit_contract_location varchar (9)  NULL ,
	benefit_contract_location_name varchar (62)  NULL ,
	employergroup_ud varchar (35)  NULL ,
	employergroup_nm varchar (50)  NULL ,
	benefitplan_ud varchar (35)  NULL ,
	benefitplan_nm varchar (50)  NULL ,
	benefitplan_desc varchar (4)  NULL ,
	benefitplan_type_ud varchar (15)  NULL ,
	network_level varchar (35)  NULL ,
	network_set_ud varchar (35)  NULL ,
	was_pended varchar (3)  NULL ,
	all_eobs varchar (255)  NULL ,
	claim_units numeric(38, 4) NULL ,
	claim_charges money NULL ,
	claim_contract_amount money NULL ,
	claim_repriced_amount money NULL ,
	claim_allowed_amount money NULL ,
	claim_true_allowed_amount money NULL ,
	claim_net_amount money NULL ,
	claim_amount_paid money NULL ,
	claim_patient_balance money NULL ,
	claim_withhold_amount money NULL ,
	claim_amount_withheld money NULL ,
	claim_write_off money NULL ,
	claim_copay_amount money NULL ,
	claim_coinsurance_amount money NULL ,
	claim_deductible money NULL ,
	claim_out_of_pocket money NULL 
) 
GO


CREATE TABLE dbo.PCP_DIM
(
	PCP_KEY  integer  NOT NULL ,
	PCP_TYPE_CD  varchar(20)  NULL ,
	PCP_TYPE_DESC  varchar(100)  NULL ,
	TERM_REAS_CD  varchar(20)  NULL ,
	TERM_REAS_DESC  varchar(100)  NULL ,
	OVER_RIDE_REAS_CD  varchar(20)  NULL ,
	OVER_RIDE_REAS_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PCP_DIM_PK PRIMARY KEY (PCP_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_PCP_DIM ON PCP_DIM
(
	PCP_TYPE_CD  ASC,
	TERM_REAS_CD  ASC,
	OVER_RIDE_REAS_CD  ASC
)
go


CREATE TABLE dbo.PCP_FACT
(
	MEM_KEY  integer  NOT NULL ,
	PROV_KEY  integer  NOT NULL ,
	EFF_DT_KEY  integer  NOT NULL ,
	PCP_KEY  integer  NOT NULL ,
	TERM_DT_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	HIST_CREATE_DT_KEY  integer  NOT NULL ,
	TRNS_CNT  integer  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PCP_FACT_PK PRIMARY KEY (MEM_KEY  ASC,PROV_KEY  ASC,EFF_DT_KEY  ASC,PCP_KEY  ASC)
)
go


CREATE TABLE dbo.PHARMACY_STORE_DIM
(
	PHARMACY_STORE_KEY bigint NOT NULL,
	NCPDP_ID varchar(20) NOT NULL,
	PHARMACY_NPI_ID varchar(20) NOT NULL,
	PHARMACY_ID varchar(20) NOT NULL,
	PHARMACY_NAME varchar(100) NOT NULL,
	PHARMACY_ADDR_LINE1 varchar(100) NOT NULL,
	PHARMACY_ADDR_LINE2 varchar(100) NOT NULL,
	PHARMACY_CITY_NAME varchar(100) NOT NULL,
	PHARMACY_STATE_CD varchar(20) NOT NULL,
	PHARMACY_STATE_NAME varchar(100) NOT NULL,
	PHARMACY_POSTAL_CD varchar(20) NOT NULL,
	PHARMACY_PHONE varchar(20) NOT NULL,
	PHARMACY_TAX_ID varchar(20) NOT NULL,
	CORP_ID varchar(20) NOT NULL,
	CORP_NAME varchar(100) NOT NULL,
	CORP_ADDR_LINE1 varchar(100) NOT NULL,
	CORP_ADDR_LINE2 varchar(100) NOT NULL,
	CORP_CITY_NAME varchar(100) NOT NULL,
	CORP_STATE_CD varchar(20) NOT NULL,
	CORP_STATE_NAME varchar(100) NOT NULL,
	CORP_POSTAL_CD varchar(20) NOT NULL,
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,
 CONSTRAINT PK_PHARMACY_STORE_DIM PRIMARY KEY NONCLUSTERED 
(
	PHARMACY_STORE_KEY ASC
)
)
GO



CREATE TABLE dbo.PLAN_DIM
(
	PLAN_KEY  integer  NOT NULL ,
	CLASS_PLAN_ID  varchar(20)  NULL ,
	CLASS_PLAN_DESC  varchar(100)  NULL ,
	MCKENZIE_PLAN_IND  char(1)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PLAN_DIM_PK PRIMARY KEY (PLAN_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_PLAN_DIM ON PLAN_DIM
(
	CLASS_PLAN_ID  ASC
)
go


CREATE TABLE dbo.PRICING_DIM
(
	PRICING_KEY  integer  NOT NULL ,
	PRICING_ID  varchar(30)  NOT NULL ,
	PRICING_MODIFY_USER_ID  varchar(20)  NULL ,
	PRICING_MODIFY_DT  datetime  NULL ,
	PRICING_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PRICING_DIM_PK PRIMARY KEY (PRICING_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_PRICING_DIM ON PRICING_DIM
(
	PRICING_ID  ASC
)
go


CREATE TABLE dbo.PRISM_FACT
(
	CLAIM_KEY  integer  NOT NULL ,
	PERIOD_BEGIN_DT_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	SUB_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	PRISM_TYPE_KEY  integer  NOT NULL ,
	SERV_PROV_KEY  integer  NOT NULL ,
	PCP_PROV_KEY  integer  NOT NULL ,
	CLAIM_IND_KEY  integer  NOT NULL ,
	PERIOD_END_DT_KEY  integer  NOT NULL ,
	DURATION  integer  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PRISM_FACT_PK PRIMARY KEY (CLAIM_KEY  ASC,PERIOD_BEGIN_DT_KEY  ASC)
)
go


CREATE TABLE dbo.PRISM_TYPE_DIM
(
	PRISM_TYPE_KEY  integer  NOT NULL ,
	PRISM_TYPE_DESC  varchar(100)  NULL ,
	DURATION_CD  varchar(20)  NULL ,
	DURATION_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PRISM_TYPE_DIM_PK PRIMARY KEY (PRISM_TYPE_KEY  ASC)
)
go


CREATE TABLE dbo.PROCEDURE_DIM
(
	PROC_KEY  integer  NOT NULL ,
	PROC_CD  varchar(10)  NULL ,
	PROC_DESC  VARCHAR(200)  NULL ,
	PROC_CLAIM_TYPE_CD  varchar(10)  NULL ,
	RLTD_PROC_CD  varchar(10)  NULL ,
	MODR_CD_2  varchar(100)  NULL ,
	MODR_CD_3  varchar(100)  NULL ,
	MODR_CD_4  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PROCEDURE_DIM_PK PRIMARY KEY (PROC_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_PROCEDURE_DIM ON PROCEDURE_DIM
(
	PROC_CD  ASC,
	PROC_CLAIM_TYPE_CD  ASC
)
go


CREATE TABLE dbo.PROD_GRPSUBGRP_RATE
(
	PROD_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	CLASS_KEY  integer  NOT NULL ,
	PLAN_KEY  integer  NOT NULL ,
	EFF_DT  datetime  NOT NULL ,
	AGE_REF_DT  datetime  NOT NULL ,
	AGE_FROM  varchar(20)  NOT NULL ,
	TERM_DT  datetime  NULL ,
	AGE_THRU  varchar(20)  NULL ,
	PREMIUM_1_AMT  money  NULL ,
	PREMIUM_2_AMT  money  NULL ,
	PREMIUM_3_AMT  money  NULL ,
	PREMIUM_4_AMT  money  NULL ,
	RATE_TIER_STRUCT_CD  varchar(20)  NULL ,
	RATE_TIER_STRUCT_DESC  varchar(100)  NULL ,
	PREMIUM_RATE_TABLE_CD  varchar(20)  NULL ,
	PREMIUM_RATE_TABLE_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PROD_GSUBG_RATE_PK PRIMARY KEY (PROD_KEY  ASC,GRP_SUBGRP_KEY  ASC,CLASS_KEY  ASC,PLAN_KEY  ASC,EFF_DT  ASC,AGE_REF_DT  ASC,AGE_FROM  ASC)
)
go


CREATE TABLE [dbo].[PRODUCT_GROUP_RATE](
	[PRODUCT_GROUP_RATE_KEY] [int] NOT NULL,
	[GRP_SUBGRP_KEY] [int] NOT NULL,
	[CLASS_KEY] [int] NOT NULL,
	[PLAN_KEY] [int] NOT NULL,
	[PROD_KEY] [int] NOT NULL,
	[PARENT_GRP_SRCKEY] [varchar](20) NULL,
	[PARENT_GRP_ID] [varchar](20) NULL,
	[PARENT_GRP_NAME] [varchar](100) NULL,
	[GRP_SRCKEY] [varchar](20) NULL,
	[GRP_ID] [varchar](20) NULL,
	[GRP_NAME] [varchar](100) NULL,
	[CLIENT_ID] [varchar](2) NULL,
	[CLIENT_NAME] [varchar](100) NULL,
	[CLASS_PLAN_ID] [varchar](20) NULL,
	[CLASS_PLAN_DESC] [varchar](100) NULL,
	[CLASS_PLAN_EFF_DT_KEY] [int] NULL,
	[CLASS_PLAN_TERM_DT_KEY] [int] NULL,
	[CLASS_ID] [varchar](20) NULL,
	[CLASS_DESC] [varchar](100) NULL,
	[PROD_CAT_CD] [varchar](10) NULL,
	[PROD_CAT_DESC] [varchar](100) NULL,
	[PROD_ID] [varchar](8) NOT NULL,
	[PROD_DESC] [varchar](70) NULL,
	[PROD_COMPNT_TYPE] [char](4) NULL,
	[PROD_COMPNT_TYPE_DESC] [varchar](100) NULL,
	[PROD_COMPNT_EFF_DT_KEY] [int] NULL,
	[PROD_COMPNT_TERM_DT_KEY] [int] NULL,
	[BILL_COMPNT_ID] [varchar](20) NULL,
	[BILL_COMPNT_CD] [varchar](10) NULL,
	[BILL_COMPNT_EFF_DT_KEY] [int] NULL,
	[BILL_COMPNT_TERM_DT_KEY] [int] NULL,
	[RATE_TBL_SRCKEY] [varchar](20) NULL,
	[RATE_TBL_DESC] [varchar](100) NULL,
	[RATE_TBL_TYPE_CD] [char](1) NULL,
	[RATE_TBL_TYPE_DESC] [varchar](100) NULL,
	[RATE_TBL_EFF_DT_KEY] [int] NULL,
	[RATE_TBL_TERM_DT_KEY] [int] NULL,
	[RATE_CAT_GENDER_IND] [char](1) NULL,
	[RATE_CAT_SMOKER_IND] [char](1) NULL,
	[RATE_CAT_EFF_DT_KEY] [int] NULL,
	[RATE_CAT_TERM_DT_KEY] [int] NULL,
	[RATE_AGE_REF_DTM] [datetime] NULL,
	[RATE_AGE_FROM] [smallint] NULL,
	[RATE_AGE_THRU] [smallint] NULL,
	[RATE_AGE_FACTOR_1] [int] NULL,
	[RATE_AGE_FACTOR_2] [int] NULL,
	[RATE_AGE_FACTOR_3] [int] NULL,
	[RATE_AGE_FACTOR_4] [int] NULL,
	[RATE_AGE_FACTOR_5] [int] NULL,
	[RATE_AGE_FACTOR_6] [int] NULL,
	[RATE_AGE_PREM_AMT_1] [money] NULL,
	[RATE_AGE_PREM_AMT_2] [money] NULL,
	[RATE_AGE_PREM_AMT_3] [money] NULL,
	[RATE_AGE_PREM_AMT_4] [money] NULL,
	[RATE_AGE_PREM_AMT_5] [money] NULL,
	[RATE_AGE_PREM_AMT_6] [money] NULL,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
	CONSTRAINT  PRODUCT_GROUP_RATE_PK PRIMARY KEY (PRODUCT_GROUP_RATE_KEY  ASC)
)
GO



CREATE TABLE dbo.PRODUCT_DIM
(
	PROD_KEY  integer  NOT NULL ,
	PROD_ID  varchar(20)  NULL ,
	PROD_DESC  varchar(100)  NULL ,
	PROD_CAT_CD  varchar(10)  NULL ,
	PROD_CAT_DESC  varchar(100)  NULL ,
	PROD_TYPE_CD  varchar(20)  NULL ,
	PROD_TYPE_DESC  varchar(100)  NULL ,
	PROD_PREM_IND  char(1)  NULL ,			-- Added 20080208 JEP
	PROD_PREM_DESC  varchar(100)  NULL ,	-- Added 20080208 JEP
	PLAN_EFF_DT  datetime  NULL ,
	PLAN_TERM_DT  datetime  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	MKTG_PROD_DESC varchar(100) NOT NULL ,		-- Added 20090219 JEP
	HIX_METAL_CD VARCHAR(20) NOT NULL  ,		-- Added 20140110 JEP
	HIX_METAL_DESC VARCHAR(100) NOT NULL  ,		-- Added 20140110 JEP
	HIX_PLAN_ID VARCHAR(20) NOT NULL  ,			-- Added 20140110 JEP
	CONSTRAINT  PRODUCT_DIM_PK PRIMARY KEY (PROD_KEY  ASC)
)
go

--DROP INDEX PRODUCT_DIM.AK_PRODUCT_DIM
--go
CREATE  UNIQUE INDEX AK_PRODUCT_DIM ON PRODUCT_DIM
(
	PROD_ID  ASC,
	PROD_CAT_CD  ASC
--	PLAN_EFF_DT ASC,
--	PLAN_TERM_DT ASC
)
go


CREATE TABLE dbo.PROVIDER_CERTIFICATION
(
	PROV_CERT_KEY  integer  NOT NULL ,
	PROV_KEY  integer  NOT NULL ,
	CERT_ID  varchar(20)  NOT NULL ,
	CERT_SPECIALTY_CD  varchar(20)  NOT NULL ,
	CERT_SPECIALTY_DESC  varchar(100)  NULL ,
	QA_TYPE_CD  varchar(20)  NOT NULL ,
	QA_TYPE_DESC  varchar(100)  NULL ,
	QA_ITEM_CD  varchar(20)  NOT NULL ,
	QA_ITEM_DESC  varchar(100)  NULL ,
	QA_LAST_VERIF_DT  datetime  NOT NULL ,
	QA_VERIF_NAME  varchar(100)  NULL ,
	QA_VERIF_RESULT_CD  varchar(20)  NULL ,
	QA_VERIF_RESULT_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PROVIDER_CERIFICATION_PK PRIMARY KEY (PROV_CERT_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_PROVIDER_CERIFICATION ON PROV_CERTIFICATION
(
	PROV_KEY  ASC,
	CERT_ID  ASC,
	CERT_SPECIALTY_CD  ASC,
	QA_TYPE_CD  ASC,
	QA_ITEM_CD  ASC,
	QA_LAST_VERIF_DT  ASC
)
go


CREATE TABLE dbo.PROVENT_RELATIONSHIP
(
	PROVENT_REL_KEY  integer  NOT NULL ,
	PROV_KEY  integer  NOT NULL ,
	PROVENT_KEY  integer  NOT NULL ,
	PROVENT_REL_EFF_DT  datetime  NULL ,
	PROVENT_REL_TERM_DT  datetime  NULL ,
	PROVENT_REL_TRSN_CD  varchar(20)  NULL ,
	PROVENT_REL_TRSN_DESC  varchar(100)  NULL ,
	PROVENT_REL_TYPE_CD  varchar(20)  NULL ,
	PROVENT_REL_TYPE_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  PROVIDER_RELATIONSHIP_PK PRIMARY KEY (PROVENT_REL_KEY  ASC)
)
go

CREATE  UNIQUE INDEX AK_PROVIDER_RELATIONSHIP ON PROVENT_RELATIONSHIP
(
	PROV_KEY  ASC,
	PROVENT_KEY  ASC,
	PROVENT_REL_EFF_DT  ASC
)
go

CREATE TABLE dbo.PROVIDER_REGISTRATION
(
	PROV_REG_KEY int NOT NULL,				-- Primary Key 
	PROV_KEY int NOT NULL,					-- Foreign Key to PROVIDER_DIM
	CRED_ID varchar(20) NOT NULL,			-- PRRG.PRCR_ID
	REG_TYPE_CD varchar(10) NOT NULL,		-- PRRG.PRRG_MCTR_TYPE
	REG_TYPE_DESC varchar(100) NULL,		-- Lookup to MCTR from PRRG.PRRG_MCTR_TYPE
	REG_SEQ_NO smallint NOT NULL,			-- PRRG.PRRG_SEQ_NO
	REG_ID varchar(20) NULL,				-- PRRG.PRRG_ID
	REG_EFF_DT datetime NULL,				-- PRRG.PRRG_EFF_DT
	REG_TERM_DT datetime NULL,				-- PRRG.PRRG_TERM_DT
	REG_STATE char(2) NULL,					-- PRRG.PRRG_STATE
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT PROVIDER_REGISTRATION_PK PRIMARY KEY (PROV_REG_KEY  ASC)
)
GO

CREATE UNIQUE INDEX AK_PROVIDER_REGISTRATION ON PROVIDER_REGISTRATION
(
	PROV_KEY  ASC,
	CRED_ID  ASC,
	REG_TYPE_CD ASC,
	REG_SEQ_NO ASC
)
GO


CREATE TABLE dbo.PROVIDER_ADDRESS 
(
	PROV_ADDR_KEY int NOT NULL,				-- Primary Key 
	PROV_KEY int NOT NULL,					-- Foreign Key to PROVIDER_DIM
	PROV_ADDR_SRCKEY varchar (12) NOT NULL,	-- PRAD_ID
	ADDR_TYPE_CD varchar (3) ,				-- PRAD_TYPE
	ADDR_TYPE_DESC varchar (100) ,			-- Lookup from PRAD_TYPE
	ADDR_EFF_DT datetime  ,					-- PRAD_EFF_DT
	ADDR_TERM_DT datetime  ,				-- PRAD_TERM_DT
	ADDR_LN_1 varchar (40) ,				-- PRAD_ADDR1
	ADDR_LN_2 varchar (40) ,				-- PRAD_ADDR2
	ADDR_LN_3 varchar (40) ,				-- PRAD_ADDR3
	ADDR_CITY varchar (19) ,				-- PRAD_CITY
	ADDR_STATE varchar (2) ,				-- PRAD_STATE
	ADDR_POSTAL_CD varchar (11) ,			-- PRAD_ZIP
	ADDR_COUNTY varchar (20) ,				-- PRAD_COUNTY
	PHONE_NUM varchar (20) ,				-- PRAD_PHONE
	PHONE_EXT varchar (4) ,					-- PRAD_PHONE_EXT
	FAX_NUM varchar (20) ,					-- PRAD_FAX
	FAX_EXT varchar (4) ,					-- PRAD_FAX_EXT
	EMAIL varchar (40) ,					-- PRAD_EMAIL
	PRACTICE_IND char (1) ,					-- PRAD_PRACTICE_IND: Y/N
	MAIL_TYPE_CD varchar (3) ,				-- PRAD_TYPE_MAIL
	TERM_RSN_CD varchar (4) ,				-- PRAD_MCTR_TRSN
	TERM_RSN_DESC varchar (100) ,			-- Address Term Reason derived from PRAD_MCTR_TRSN
	PROVIDER_DIRECTORY_IND char (1) ,		-- PRAD_DIRECTORY_IND
	PROVIDER_DIRECTORY_DESC varchar (50) ,	-- Derived from PRAD_DIRECTORY_IND
	ADDR_LONGITUDE int ,					-- PRAD_LONG
	ADDR_LATITUDE int ,						-- PRAD_LAT
	GEOACCESS_RTRN_CD varchar (3) ,			-- PRAD_GEO_RTRN_CD
	GEOACCESS_RTRN_DESC varchar (100) ,		-- Derived from PRAD_GEO_RTRN_CD
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT PROVIDER_ADDRESS_PK PRIMARY KEY (PROV_ADDR_KEY  ASC)
) 
GO

--CREATE UNIQUE INDEX AK_PROVIDER_ADDRESS ON PROVIDER_ADDRESS
--(
--	PROV_KEY  ASC,
--	PROV_ADDR_SRCKEY  ASC
--)
--GO


CREATE TABLE dbo.PROVIDER_DIM
(
	PROV_KEY  integer  NOT NULL ,
	PROV_SRCKEY  varchar(20)  NOT NULL ,
	ENTITY_TYPE_DESC  varchar(40)  NULL ,
	PROV_TYPE_CD  varchar(10)  NULL ,
	PROV_TYPE_DESC  varchar(100)  NULL ,
	PROV_NAME  varchar(100)  NULL ,
	PRIM_SPEC_CD  varchar(10)  NULL ,
	PRIM_SPEC_DESC  varchar(100)  NULL ,
	PRIM_SPEC2_CD  varchar(10)  NULL ,
	PRIM_SPEC2_DESC  varchar(100)  NULL ,
	LGCY_PROV_ID  varchar(20)  NULL ,
	NATL_PROV_ID  varchar(20)  NULL ,
	FIRST_NAME  varchar(30)  NULL ,
	LAST_NAME  varchar(40)  NULL ,
	MID_INIT  varchar(1)  NULL ,
	COMM_PRAC_ID  varchar(20)  NULL ,
	TAX_ID  varchar(20)  NULL ,
	SSN  varchar(9)  NULL ,
	STATUS  varchar(2)  NULL ,
	SEX  char(1)  NULL ,
	BIRTH_DT  datetime  NULL ,
	LANGUAGE_CD  varchar(10)  NULL ,
	LANGUAGE_DESC  varchar(100)  NULL ,
	TERM_DT  datetime  NULL ,
	TERM_REAS_CD  varchar(10)  NULL ,
	TERM_REAS_DESC  varchar(100)  NULL ,
	ADDR_SRCKEY  varchar(20)  NULL ,
	PRIM_ADDR_TYPE  varchar(20)  NULL ,
	ENTITY_TYPE_CODE  varchar(10)  NULL ,
	PRIM_ADDR_LINE1  varchar(100)  NULL ,
	PRIM_ADDR_LINE2  varchar(100)  NULL ,
	PRIM_ADDR_LINE3  varchar(100)  NULL ,
	PRIM_CITY_NAME  varchar(30)  NULL ,
	PRIM_COUNTY  varchar(30)  NULL ,
	PRIM_STATE_CD  varchar(2)  NULL ,
	PRIM_POSTAL_CD  varchar(20)  NULL ,
	PRIM_CTRY_CD  varchar(10)  NULL ,
	PRIM_PHONE_NUM  varchar(20)  NULL ,
	PRIM_PHONE_EXT  varchar(10)  NULL ,
	REMIT_ADDR_LINE1  varchar(100)  NULL ,
	REMIT_ADDR_LINE2  varchar(100)  NULL ,
	REMIT_ADDR_LINE3  varchar(100)  NULL ,
	REMIT_CITY_NAME  varchar(30)  NULL ,
	REMIT_COUNTY  varchar(30)  NULL ,
	REMIT_STATE_CD  varchar(2)  NULL ,
	REMIT_POSTAL_CD  varchar(20)  NULL ,
	REMIT_COUNTRY_CD  varchar(10)  NULL ,
	REMIT_PHONE_NUM  varchar(20)  NULL ,
	REMIT_PHONE_EXT  varchar(10)  NULL ,
	SERVICE_REP  varchar(50)  NULL ,
	NON_PAR_EFF_DT  datetime  NULL ,
	NON_PAR_TERM_DT  datetime  NULL ,
	EDI_DEST_ID varchar(20) NULL,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CLAIM_EFT_CD varchar(10) NULL,
	CLAIM_EFT_DESC varchar(100) NULL,
	TAXONOMY_CD varchar(12) NULL,
	CONSTRAINT  PROVIDER_DIM_PK PRIMARY KEY (PROV_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_PROVIDER_DIM ON PROVIDER_DIM
(
	PROV_SRCKEY  ASC
)
go


-- Outrigger table replacing Provider_Network_Fact/Dim...JEP 20101203
CREATE TABLE dbo.PROVIDER_NETWORK
(
	PROV_SRCKEY varchar(20) NOT NULL,
	PROV_KEY int NOT NULL,
	PRICING_ID varchar(30) NOT NULL,
	PRICING_KEY int NOT NULL,
	NETWORK_ID varchar(20) NOT NULL,
	NETWORK_NAME varchar(50) NOT NULL,
	NETWORK_PROV_PFX varchar(20) NOT NULL,
	PCP_IND char(1) NOT NULL,
	EFF_DT_KEY int NOT NULL,
	TERM_DT_KEY int NOT NULL,
--	TRANS_CNT int NULL,					-- Excluding! Users can count any field (i.e. Factless Fact table)
	MAX_PATIENT_NUM int NULL,			-- Renamed from MAX_PATIENTS_NBR to MAX_PATIENT_NUM
	TERM_REAS_CD varchar(20) NOT NULL,	-- Resourced from Facets NWPR/MCTR instead of CODE_MGT
	TERM_REAS_DESC varchar(100) NULL,	-- Resourced from Facets NWPR/MCTR instead of CODE_MGT
	ACCEPT_PATIENT_IND char(1) NOT NULL,					-- Sourced from NWPR.NWPR_ACC_PAT_IND
	DIRECTORY_IND char(1) NOT NULL,						-- Sourced from NWPR.NWPR_DIRECTORY_IND
	DIRECTORY_PROV_GRPIPA_IND char(1) NOT NULL,			-- Sourced from NWPR.NWPR_PROV_DIR_IND
	AUTO_ASSIGN_PCP_IND char(1) NOT NULL,				-- Sourced from NWPR.NWPR_AUTO_PCP_IND
	INS_AUDIT_KEY int NOT NULL,
	UPD_AUDIT_KEY int NOT NULL,
 CONSTRAINT PROVIDER_NETWORK_PK PRIMARY KEY CLUSTERED 
	(
		PROV_SRCKEY ASC,
		NETWORK_ID ASC,
		NETWORK_PROV_PFX ASC,
		PCP_IND ASC,
		EFF_DT_KEY ASC
	) 
) 


--CREATE TABLE dbo.PROVIDER_NETWORK_DIM
--(
--	PROV_NETWORK_KEY  integer  NOT NULL ,
--	TERM_REAS_CD  varchar(20)  NOT NULL ,
--	TERM_REAS_DESC  varchar(100)  NULL ,
--	INS_AUDIT_KEY  integer  NOT NULL ,
--	UPD_AUDIT_KEY  integer  NOT NULL ,
--	CONSTRAINT  PROVIDER_NETWORK_DIM_PK PRIMARY KEY (PROV_NETWORK_KEY  ASC)
--)
--go
--
--
--CREATE  UNIQUE INDEX AK_PROVIDER_NETWORK_DIM ON PROVIDER_NETWORK_DIM
--(
--	TERM_REAS_CD  ASC
--)
--go
--
--
--CREATE TABLE dbo.PROVIDER_NETWORK_FACT
--(
--	PROV_KEY  integer  NOT NULL ,
--	NETWORK_ID  varchar(20)  NOT NULL ,
--	NETWORK_NAME varchar(50)  NOT NULL ,
--	NETWORK_PROV_PFX  varchar(20)  NOT NULL ,
--	PCP_IND  char(1)  NOT NULL ,
--	EFF_DT_KEY  integer  NOT NULL ,
--	TERM_DT_KEY  integer  NOT NULL ,
--	PROV_NETWORK_KEY  integer  NOT NULL ,
--	PRICING_KEY  integer  NOT NULL ,
--	TRNS_CNT  integer  NULL ,
--	MAX_PATIENTS_NBR  integer  NULL ,
--	INS_AUDIT_KEY  integer  NOT NULL ,
--	UPD_AUDIT_KEY  integer  NOT NULL ,
--	CONSTRAINT  PROVIDER_NETWORK_FACT_PK PRIMARY KEY (PROV_KEY  ASC,NETWORK_ID  ASC,NETWORK_PROV_PFX  ASC,PCP_IND  ASC,EFF_DT_KEY  ASC)
--)
--go

--Drop Table RECEIPT_FACT
--Drop Table RECEIPT_DIM

CREATE TABLE dbo.RECEIPT_DIM
(
	RCPT_KEY  integer  NOT NULL ,
	RCPT_TYPE_CD  varchar(10)  NULL ,
	RCPT_TYPE_DESC  varchar(100)  NULL ,
	PMT_MTHD_CD  varchar(10)  NULL ,
	PMT_MTHD_DESC  varchar(100)  NULL ,
	RCPT_RSN_CD  varchar(10)  NULL ,
	RCPT_RSN_DESC  varchar(100)  NULL ,
	RCPT_SUSP_CD  varchar(10)  NULL ,
	RCPT_SUSP_DESC  varchar(100)  NULL ,
	BILL_PMT_STS_CD  varchar(10)  NULL ,
	BILL_PMT_STS_DESC  varchar(100)  NULL ,
	PMT_APPL_CD  varchar(10)  NULL ,
	PMT_APPL_DESC  varchar(100)  NULL ,
	BILL_CONTR_PMT_STS_CD  varchar(10)  NULL ,
	BILL_CONTR_PMT_STS_DESC  varchar(100)  NULL ,
	MANL_ALLCTN_CD  varchar(10)  NULL ,
	MANL_ALLCTN_DESC  varchar(100)  NULL ,
	RCPT_ATTACHMENT_DESC varchar(100) NULL ,			-- Added 6/16/2008 JEP for Ver 29
	RCPT_ATTACHMENT_MEMO varchar(100) NULL ,			-- Added 6/16/2008 JEP for Ver 29
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  RECEIPT_DIM_PK PRIMARY KEY (RCPT_KEY  ASC)
)
go


CREATE TABLE dbo.RECEIPT_FACT
(
	RCPT_ID  varchar(20)  NOT NULL ,
	PMT_SEQ_NUM  integer  NOT NULL ,
	BILL_DUE_DT_KEY  integer  NOT NULL ,
	RCPT_CREAT_DT_KEY  integer  NOT NULL ,
	HOLD_ACCT_KEY  integer  NOT NULL ,
	INPUT_BILLENT_KEY  integer  NOT NULL ,
	BILLENT_KEY  integer  NOT NULL ,
	PMT_BILLENT_KEY  integer  NOT NULL ,
	RCPT_KEY  integer  NOT NULL ,
	RCPT_USER_KEY  integer  NOT NULL ,
	PMT_USER_KEY  integer  NOT NULL ,
	BANK_KEY  integer  NOT NULL ,
	PMT_CREAT_DT_KEY  integer  NOT NULL ,
	RCPT_RCVD_DT_KEY  integer  NOT NULL ,
	RCPT_UPD_DT_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	CHK_NUM  integer  NULL ,
	RCPT_AMT  money  NULL ,
	PMT_AMT  money  NULL ,
	ASSCTD_RCPT_ID  varchar(20)  NULL ,
	PMT_ALLCTN_RCPT_ID  varchar(20)  NULL ,
	RCPT_BAT_ID  varchar(20)  NULL ,
	RCPT_SEQ_NUM  integer  NULL ,
	BILL_CONTR_ID  varchar(20)  NULL ,
	BILL_PROC_ID  varchar(20)  NULL ,
	PMT_CREAT_DTM  datetime  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  RECEIPT_FACT_PK PRIMARY KEY (RCPT_ID  ASC,PMT_SEQ_NUM  ASC,BILL_DUE_DT_KEY  ASC,RCPT_CREAT_DT_KEY  ASC)
)
go


CREATE TABLE dbo.REDUCTION_DIM
(
	REDUCTION_KEY  integer  NOT NULL ,
	REDCT_STS_CD  varchar(20)  NOT NULL ,
	REDCT_STS_DESC  varchar(100)  NULL ,
	REDCT_TYPE_CD  varchar(20)  NOT NULL ,
	REDCT_TYPE_DESC  varchar(100)  NULL ,
	EXPLAN_CD  varchar(20)  NOT NULL ,
	EVENT_TYPE_CD  varchar(20)  NOT NULL ,
	EVENT_TYPE_DESC  varchar(100)  NULL ,
	OFFSET_RSN_CD  varchar(20)  NOT NULL ,
	OFFSET_RSN_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  REDUCTION_DIM_PK PRIMARY KEY (REDUCTION_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_REDUCTION_DIM ON REDUCTION_DIM
(
	REDCT_STS_CD  ASC,
	REDCT_TYPE_CD  ASC,
	EXPLAN_CD  ASC,
	EVENT_TYPE_CD  ASC,
	OFFSET_RSN_CD  ASC
)
go


CREATE TABLE dbo.REDUCTION_FACT
(
	REDCT_REF_ID  varchar(20)  NOT NULL ,
	SUB_TYPE_CD  varchar(20)  NOT NULL ,
	REDCT_SEQ_NUM  integer  NOT NULL ,
	REDUCTION_KEY  integer  NOT NULL ,
	PAYEE_KEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	SUB_KEY  integer  NOT NULL ,
	LOB_KEY  integer  NOT NULL ,
	OFFSET_CREATE_DT_KEY  integer  NOT NULL ,
	USER_KEY  integer  NOT NULL ,
	CLAIM_KEY  integer  NOT NULL ,	-- Added for AFA 4/15/2008 JEP 
	CLAIM_ID  varchar(20)  NULL ,
	HDR_IND  char(1)  NOT NULL ,
	CHK_REF_ID varchar(16) NULL ,	-- New Field 20080206 JEP
	ORIG_REDCT_AMT  money  NULL ,
	WRITTEN_OFF_AMT  money  NULL ,
	OFFSET_AMT  money  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  REDUCTION_FACT_PK PRIMARY KEY (REDCT_REF_ID  ASC,SUB_TYPE_CD  ASC,REDCT_SEQ_NUM  ASC)
)
go


CREATE TABLE dbo.REVENUE_DIM
(
	REV_KEY  integer  NOT NULL ,
	REV_CD  varchar(10)  NOT NULL ,
	REV_DESC  varchar(100)  NOT NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  REVENUE_DIM_PK PRIMARY KEY (REV_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_REVENUE_DIM ON REVENUE_DIM
(
	REV_CD  ASC
)
go


-- RiskPool Tables
-- Added first 4/29/2008 JEP - Sourced from PSE
-- Amended 9/2/2008 JEP 
-- Amended 12/11/2008 JEP // Added RiskPoolPlanFactorCrosswalk
CREATE TABLE [dbo].[RiskPoolPlanFactorCrosswalk](
	[PDPD_ID] [char](8) NOT NULL,
	[Description] [varchar](70) NULL,
	[OfficeVisit] [varchar](20) NULL,
	[HospitalVisit] [varchar](20) NULL,
 CONSTRAINT [PK_PDPD_ID] PRIMARY KEY CLUSTERED 
(
	[PDPD_ID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolServiceCategoryAssignment](
	[RiskPoolServiceCategoryAssignmentsID] [int]  NOT NULL,
	[RiskPoolID] [int] NOT NULL,
	[PCPIndicator] [char](1) NULL,
	[ServiceCategoryCode] [varchar](20) NOT NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL,
 CONSTRAINT [PK_RiskPoolServiceCategoryAssignmentsID] PRIMARY KEY CLUSTERED 
(
	[RiskPoolServiceCategoryAssignmentsID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPool](
	[RiskPoolID] [int]  NOT NULL,
	[RiskPoolCode] [varchar](20) NOT NULL,
	[RiskPoolName] [varchar](50) NULL,
	[RiskPoolType] [char](1) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_RiskPoolCode] PRIMARY KEY CLUSTERED 
(
	[RiskPoolID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolServiceCategory](
	[ServiceCategoryCode] [varchar](20) NOT NULL,
	[MajorCategoryDescription ] [varchar](35) NULL,
	[MinorCategoryDescription] [varchar](35) NULL,
	[SequenceCode] [varchar](20) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_ServiceCategoryCode] PRIMARY KEY CLUSTERED 
(
	[ServiceCategoryCode] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolPlanFactorSet](
	[PlanFactorSetID] [int]  NOT NULL,
	[PlanFactorSetCode] [varchar](20) NOT NULL,
	[PlanFactorSetName] [varchar](50) NOT NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_PlanFactorSetCode] PRIMARY KEY CLUSTERED 
(
	[PlanFactorSetID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolPlanFactor](
	[PlanFactorID] [int]  NOT NULL,
	[PlanFactorSetID] [int] NOT NULL,
	[OfficeVisit] [varchar](20) NULL,
	[HospitalVisit] [varchar](20) NULL,
	[PlanFactor] [numeric](4, 3) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_PlanFactorID ] PRIMARY KEY CLUSTERED 
(
	[PlanFactorID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolRiskContractAssignment](
	[RiskContractRiskPoolsAssignmentID] [int]  NOT NULL,
	[RiskPoolID] [int] NOT NULL,
	[BudgetAmount] [money] NULL,
	[BeginDate] [datetime] NULL,
	[EndDate] [datetime] NULL,
	[AgeSexFactorSetID] [int] NULL,
	[PlanFactorSetID] [int] NULL,
	[PRPR_ID] [int] NOT NULL,
	[SLType] [varchar](20) NULL,
	[StopLossAmount] [money] NULL,
	[PlanName] [varchar](50) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_RiskContractRiskPoolsAssignmentID ] PRIMARY KEY CLUSTERED 
(
	[RiskContractRiskPoolsAssignmentID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolAgeSexFactorSet](
	[AgeSexFactorSetID] [int]  NOT NULL,
	[AgeSexFactorSetCode] [varchar](20) NOT NULL,
	[AgeSexFactorSetName] [varchar](50) NULL,
	[AgeSexFactorType] [char](4) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_AgeSexFactorSetCode] PRIMARY KEY CLUSTERED 
(
	[AgeSexFactorSetID] ASC
)
)
GO

--DROP TABLE [dbo].[RiskPoolAgeSexFactor]
CREATE TABLE [dbo].[RiskPoolAgeSexFactor](
	[AgeSexFactorID] [int]  NOT NULL,
	[AgeSexFactorSetID] [int] NOT NULL,
	[BeginYearAge] [int] NULL,
	[EndYearAge] [int] NULL,
	[AgeSexFactor] [numeric](10, 3) NULL,
	[Gender] [char](1) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_AgeSexFactorID] PRIMARY KEY CLUSTERED 
(
	[AgeSexFactorID] ASC
)
)
GO


CREATE TABLE dbo.RX_CLAIM_IND_DIM
(
	RX_CLAIM_IND_KEY  integer  NOT NULL ,
	DED_EXCL_IND  char(1)  NULL ,
	FRONT_END_DED_CL_IND  char(1)  NULL ,
	HSA_EXCL_IND  char(1)  NULL ,
	LIFE_MAX_BEN_EXCL_IND  char(1)  NULL ,
	MANAGED_INFUSION_IND  char(1)  NULL ,
	MEM_MAX_BEN_EXCL_IND  char(1)  NULL ,
	STOPLOSS_EXCL_IND  char(1)  NULL ,
	OUTDATED_ACTIVITY_IND  char(1)  NULL ,
	CUTBACK_IND  char(1)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  RX_CLAIM_IND_DIM_PK PRIMARY KEY (RX_CLAIM_IND_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_RX_CLAIM_IND_DIM ON RX_CLAIM_IND_DIM
(
	DED_EXCL_IND  ASC,
	FRONT_END_DED_CL_IND  ASC,
	HSA_EXCL_IND  ASC,
	LIFE_MAX_BEN_EXCL_IND  ASC,
	MANAGED_INFUSION_IND  ASC,
	MEM_MAX_BEN_EXCL_IND  ASC,
	OUTDATED_ACTIVITY_IND  ASC,
	STOPLOSS_EXCL_IND  ASC,
	CUTBACK_IND  ASC
)
go


-- Create RXCLAIMLINE_DIM Table
IF OBJECT_ID('dbo.RXCLAIMLINE_DIM') IS NOT NULL
  BEGIN
    DROP TABLE dbo.RXCLAIMLINE_DIM
  END
GO
CREATE TABLE dbo.RXCLAIMLINE_DIM
(
	RXCLAIMLINE_KEY integer NOT NULL,
	COMPOUND_IND char(1) NULL,
	DELIVERY_METHOD varchar(20) NULL,
	COST_BASIS_CD varchar(20) NULL,
	COST_BASIS_DESC varchar(100) NULL,
	SPCL_BEN_PLAN_COVG_CD varchar(20) NULL,
	SPCL_BEN_PLAN_COVG_DESC varchar(100) NULL,
	RX_CLAIM_TYPE_CD varchar(20) NULL,
	RX_CLAIM_TYPE_DESC varchar(100) NULL,
	ADJ_REASON_CD varchar(20) NULL,
	ADJ_REASON_DESC varchar(100) NULL,
	FORMULARY_IND varchar(1) NULL,
	DISPENSE_AS_WRITTEN_CD varchar(20) NULL,
	DISPENSE_AS_WRITTEN_DESC varchar(100) NULL,
	PROC_OPTION_CD varchar(20) NULL,
	PROC_OPTION_DESC varchar(100) NULL,
	MANAGED_ACCESS_CD varchar(20) NULL,
	MANAGED_ACCESS_DESC varchar(100) NULL,
	LOCK_IN_PROC_CD varchar(20) NULL,
	DRUG_UTIL_REVIEW_CD varchar(20) NULL,
	DRUG_UTIL_REVIEW_DESC varchar(100) NULL,
	MEDICAID_WELFARE_CD varchar(20) NULL,
	MEDICAID_WELFARE_DESC varchar(100) NULL,
	COPAY_SOURCE_CD varchar(20) NULL,
	COPAY_SOURCE_DESC varchar(100) NULL,
	SPECIALTY_RX_CLAIM_CD varchar(20) NULL,
	SPECIALTY_RX_CLAIM_DESC varchar(100) NULL,
	PHARM_BENEFIT_IND varchar(1) NULL,
	FRONT_END_DED_CLAIM_IND char(1) NULL,
	MAC_REDUCED_IND char(1) NULL,
	OUTDATED_ACTIVITY_IND char(1) NULL,
	INS_AUDIT_KEY integer NOT NULL,
	UPD_AUDIT_KEY integer NOT NULL,
	GENERIC_CD varchar(20) NULL,
	GENERIC_DESC varchar(100) NULL,
	BRAND_GENERIC varchar(20) NULL,
	CONSTRAINT RXCLAIMLINE_DIM_PK PRIMARY KEY CLUSTERED (RXCLAIMLINE_KEY ASC)
)
GO


CREATE TABLE dbo.RXCLAIMLINE_FACT
(
	CLAIM_ID  varchar(20)  NOT NULL ,
	DRUG_KEY  integer  NOT NULL ,
	CLAIMPAIDDATEKEY  integer  NOT NULL ,
	RXFILLEDDATEKEY  integer  NOT NULL ,
	RXCLAIMPROFILEKEY  integer  NOT NULL ,
	MEM_KEY  integer  NOT NULL ,
	PROV_KEY  integer  NOT NULL ,
	GRP_SUBGRP_KEY  integer  NOT NULL ,
	RX_CLAIM_IND_KEY  integer  NOT NULL ,
	PRESCRIPTIONID  varchar(20)  NOT NULL ,
	DEA_ID varchar(20) NULL ,				-- 7/25/2008 JEP: Added for ver 29; Sourced from PSE.ClaimRx.DoctorNumber
	NCPDP_ID varchar(20) NULL ,				-- 7/25/2008 JEP: Added for ver 29; Sourced from PSE.ClaimRx.PharmacyNumber
	ORIG_QTY decimal(10,3)  NULL ,	--2013-11-15, jrh, changed from int to decimal(10,3)
	PD_QTY decimal(10,3)  NULL ,	--2013-11-15, jrh, changed from int to decimal(10,3)
	SUBMITTEDAMT  money  NULL ,
	ALLOWEDAMT  money  NULL ,
	PAIDAMT  money  NULL ,
	NONCOVEREDAMT  money  NULL ,
	SUPPLYDAYS  integer  NULL ,
	INGREDIENTAMT  money  NULL ,
	ADJUSTMENT_AMT  money  NULL ,
	ADMIN_FEE_AMT  money  NULL ,
	AFTER_MAX_AMT  money  NULL ,
	DEDUCTIBLE_AMT  money  NULL ,
	DISPENSING_FEE_AMT  money  NULL ,
	EXCESS_COPAY_AMT  money  NULL ,
	FILL_REFILL_NUM  integer  NULL ,
	INCENT_FEE_PAID_AMT  money  NULL ,
	INGDT_COST_SUB_AMT  money  NULL ,
	ORIG_DAYS_SUPPLY_NUM  integer  NULL ,
	SPONSOR_PAID_AMT  money  NULL ,
	STOP_LOSS_COPAY_USED_AMT  money  NULL ,
	TOTAL_SALES_TAX_AMT  money  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	AWP_AMT money NULL ,					-- 10/19/2009 JEP
	PROV_NPI_ID varchar(20) NULL ,			-- 10/19/2009 JEP
	PHARM_NPI_ID varchar(20) NULL ,			-- 10/19/2009 JEP
	CARDHOLDER_ID varchar(20) NOT NULL ,	-- 7/7/2011 JEP
	REFERENCE_ID varchar(30) NOT NULL ,		-- 7/7/2011 JEP, --2013-01-24 updated size to 30 JRH
	DATA_SOURCE_ID varchar(50) NOT NULL ,	-- 7/7/2011 JEP
	CONSTRAINT  RXCLAIMLINE_FACT_PK PRIMARY KEY (DATA_SOURCE_ID ASC)	-- 7/7/2011 JEP Changed PK to new hash key field
)
go


-- Drop Index dbo.RXCLAIMLINE_FACT.AK_RXCLAIMLINE_FACT
-- Alter Table dbo.RXCLAIMLINE_FACT Drop Constraint RXCLAIMLINE_FACT_PK
-- Truncate Table dbo.RXCLAIMLINE_FACT
-- Alter Table dbo.RXCLAIMLINE_FACT ADD CONSTRAINT  RXCLAIMLINE_FACT_PK PRIMARY KEY (CLAIM_ID ASC,CLAIMPAIDDATEKEY ASC,RXFILLEDDATEKEY ASC)

-- Commented Out 8/12/2009
-- DROP INDEX dbo.RXCLAIMLINE_FACT.AK_RXCLAIMLINE_FACT
--CREATE UNIQUE INDEX AK_RXCLAIMLINE_FACT ON dbo.RXCLAIMLINE_FACT
--(
--	CLAIM_ID  ASC
--	,DRUG_KEY ASC
--	,CLAIMPAIDDATEKEY ASC
--	,RXFILLEDDATEKEY ASC
--)
--go

CREATE TABLE dbo.RXCLAIMPROFILE_DIM
(
	RXCLAIMPROFILEKEY  integer  NOT NULL ,
	FORMULARYIND  varchar(1)  NULL ,
	PHARMBENEFITIND  varchar(1)  NULL ,
	DISPENSEASWRITTENCODE  varchar(1)  NULL ,
	DISPENSEASWRITTENDESC  varchar(50)  NULL ,
	ADJ_REASON_CD  varchar(20)  NULL ,
	ADJ_REASON_DESC  varchar(100)  NULL ,
	DRU_PROD_REVIEW_CD  varchar(20)  NULL ,
	DRU_PROD_REVIEW_DESC  varchar(100)  NULL ,
	LOCK_IN_PROC_CD  varchar(20)  NULL ,
	MANAGED_ACCESS_CD  varchar(20)  NULL ,
	MANAGED_ACCESS_DESC  varchar(100)  NULL ,
	PROC_OPTION_CD  varchar(20)  NULL ,
	PROC_OPTION_DESC  varchar(100)  NULL ,
	RX_CLAIM_TYPE_CD  varchar(20)  NULL ,
	RX_CLAIM_TYPE_DESC  varchar(100)  NULL ,
	COPAY_SOURCE_CD  varchar(20)  NULL ,
	COPAY_SOURCE_DESC  varchar(100)  NULL ,
	COST_BASIS_CD  varchar(20)  NULL ,
	COST_BASIS_DESC  varchar(100)  NULL ,
	MEDICAID_WELFARE_CD  varchar(20)  NULL ,
	MEDICAID_WELFARE_DESC  varchar(100)  NULL ,
	SPCL_BEN_PLAN_COVG_CD  varchar(20)  NULL ,
	SPCL_BEN_PLAN_COVG_DESC  varchar(100)  NULL ,
	SPECIALTY_RX_CLAIM_CD  varchar(20)  NULL ,
	SPECIALTY_RX_CLAIM_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  RXCLAIMPROFILE_DIM_PK PRIMARY KEY (RXCLAIMPROFILEKEY  ASC)
)
go


CREATE TABLE dbo.SERVICE_CAT_DIM
(
	SRVC_CAT_KEY  integer  NOT NULL ,
	SRVC_CAT_CD  varchar(20)  NOT NULL ,
	MAJOR_SRVC_CAT_DESC  varchar(100)  NULL ,
	MINOR_SRVC_CAT_DESC  varchar(100)  NULL ,
	CAT_SEQ_NUM  varchar(30)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  SERVICE_CAT_DIM_PK PRIMARY KEY (SRVC_CAT_KEY  ASC)
)
go


CREATE  NONCLUSTERED INDEX AK_SERVICE_CAT_DIM ON SERVICE_CAT_DIM
(
	SRVC_CAT_CD  ASC
)
go


CREATE TABLE dbo.SERVICE_DIM
(
	SERV_KEY  integer  NOT NULL ,
	SERV_CD  varchar(10)  NOT NULL ,
	SERV_DESC  varchar(100)  NULL ,
	SERV_CLAIM_TYPE_CD  varchar(10)  NULL ,
	SERV_RULE  varchar(10)  NULL ,
	SERV_DESC_XLOW  varchar(10)  NULL ,			-- Added 7/28/2008 JEP: Sourced from SESE.SESE_DESC_XLOW
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  SERVICE_DIM_PK PRIMARY KEY (SERV_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_SERVICE_DIM ON SERVICE_DIM
(
	SERV_CD  ASC,
	SERV_RULE  ASC
)
go

--Drop Table dbo.SUB_EMPLOYMENT
CREATE TABLE dbo.SUB_EMPLOYMENT
(
	SUB_EMP_KEY  integer  NOT NULL ,
	MEM_KEY  integer NOT NULL ,			-- 5/13/2008 // JEP: Added to aid linking to Member_Dim, etc.
	SUB_SRCKEY  integer  NOT NULL ,		-- 4/28/2008 // JEP: Changed from SUB_KEY
	GRP_SUBGRP_KEY integer NOT NULL ,
	EMPL_EFF_DT_KEY  integer  NULL ,
	EMPL_TERM_DT_KEY integer  NULL ,
	EMPL_TERM_REAS_CD  varchar(20)  NULL ,
	EMPL_TERM_REAS_DESC  varchar(100)  NULL ,
	OCCUPATION_CD  varchar(20)  NULL ,
	OCCUPATION_DESC  varchar(100)  NULL ,
	SUB_DEPT_CD  varchar(20)  NULL ,
	SUB_DEPT_DESC  varchar(100)  NULL ,
	SUB_LOCATION  varchar(20)  NULL ,
	EMPL_TYPE_CD  varchar(20)  NULL ,
--	NON_DISCRM_TYPE_CD  varchar(20)  NULL ,
--	NON_DISCRM_TYPE_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  SUB_EMPLOYMENT_PK PRIMARY KEY (SUB_EMP_KEY  ASC)
)
go


CREATE TABLE dbo.SYSTEM_PARAMETER
(
	PARAMETER_KEY  integer  NOT NULL ,
	PARAMETER_NAME  varchar(40)  NOT NULL ,
	PARAMETER_TYPE  varchar(20)  NOT NULL ,
	PARAMETER_DESC  varchar(120)  NULL ,
	PARAMETER_VALUE  varchar(120)  NULL ,
	CONSTRAINT  SYSTEM_PARAMETER_PK PRIMARY KEY (PARAMETER_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_SYSTEM_PARAMETER ON SYSTEM_PARAMETER
(
	PARAMETER_NAME  ASC
)
go


CREATE TABLE dbo.TRDG_PARTNR_DIM
(
	TRADG_PARTNR_KEY  integer  NOT NULL ,
	TRADG_PARTNR_ID  varchar(20)  NOT NULL ,
	TRADG_PARTNR_DESC  varchar(100)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	CONSTRAINT  TRDG_PARTNR_DIM_PK PRIMARY KEY (TRADG_PARTNR_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_TRDG_PARTNR_DIM ON TRDG_PARTNR_DIM
(
	TRADG_PARTNR_ID  ASC
)
go


CREATE TABLE dbo.USER_DIM
(
	USER_KEY  integer  NOT NULL ,
	USER_ID  varchar(20)  NOT NULL ,
	USER_NAME  varchar(100)  NOT NULL ,
	USER_GRP_ID  varchar(20)  NOT NULL ,
	USER_GRP_NAME  varchar(100)  NOT NULL ,
	USER_SITE_CD  varchar(20)  NULL ,
	INS_AUDIT_KEY  integer  NOT NULL ,
	UPD_AUDIT_KEY  integer  NOT NULL ,
	USER_DEPT_ID varchar(20) NOT NULL ,
	CONSTRAINT  USER_DIM_PK PRIMARY KEY (USER_KEY  ASC)
)
go


CREATE  UNIQUE INDEX AK_USER_DIM ON USER_DIM
(
	USER_ID  ASC,
	USER_GRP_ID  ASC,
	USER_SITE_CD  ASC
)
go


CREATE TABLE dbo.EXCHANGE_EMS_FACT
(

	BATCH_ID int not null,
	RUN_ID int not null,
	FAMILY_ID int not null,
	IMAGE_TYPE char(1) not null,
	EXCHANGE_EMS_KEY int not null,
	EXCHANGE_EMS_SUBSCRIBER_KEY int not null,
	SUB_KEY int not null,
	GRP_KEY  int  NOT NULL,
	GRP_SUBGRP_KEY  int  NOT NULL,
	PROD_KEY  int  NOT NULL,
	PLAN_KEY  int  NOT NULL,
	HIX_KEY int NOT NULL,
	EFF_DT_KEY int NOT NULL,
	PREMIUM_TOTAL money NULL,
	PREMIUM_OWED money NULL,
	MEM_CNT smallint NULL,
	INS_AUDIT_KEY	int NOT NULL,
	UPD_AUDIT_KEY	int NOT NULL,
	CONSTRAINT  EXCHANGE_EMS_FACT_PK PRIMARY KEY (BATCH_ID  ASC,RUN_ID  ASC,FAMILY_ID ASC ,IMAGE_TYPE, PROD_KEY, EFF_DT_KEY)
)
go

CREATE TABLE dbo.EXCHANGE_EMS_SUBSCRIBER_DIM
(
	EXCHANGE_EMS_SUBSCRIBER_KEY int not null,
	SUBSCRIBER_ID varchar(50) NULL,
	FIRST_NAME varchar(15) NULL,
	MID_INIT varchar(1) NULL,
	LAST_NAME varchar(35) NULL,
	TITLE varchar(10) NULL,
	PHYSICAL_ADDRESS_LINE_1 varchar(40) NULL,
	PHYSICAL_ADDRESS_LINE_2 varchar(40) NULL,
	PHYSICAL_ADDRESS_LINE_3 varchar(40) NULL,
	PHYSICAL_CITY varchar(19) NULL,
	PHYSICAL_COUNTY varchar(20) NULL,
	PHYSICAL_STATE varchar(2) NULL,
	PHYSICAL_ZIP varchar(11) NULL,
	MAILING_ADDRESS_LINE_1 varchar(40) NULL,
	MAILING_ADDRESS_LINE_2 varchar(40) NULL,
	MAILING_ADDRESS_LINE_3 varchar(40) NULL,
	MAILING_CITY varchar(19) NULL,
	MAILING_COUNTY varchar(20) NULL,
	MAILING_STATE varchar(2) NULL,
	MAILING_ZIP varchar(11) NULL,
	EMAIL varchar(40) NULL,
	PHONE varchar(20) NULL,
	PHONE_EXT varchar(4) NULL,
	BIRTH_DT DATETIME NULL,
	SSN varchar(9) NULL,
	INS_AUDIT_KEY	int NOT NULL,
	UPD_AUDIT_KEY	int NOT NULL,
	CONSTRAINT  EXCHANGE_EMS_SUBSCRIBER_DIM_PK PRIMARY KEY (EXCHANGE_EMS_SUBSCRIBER_KEY)
)
go

CREATE TABLE dbo.EXCHANGE_EMS_DIM
(
	EXCHANGE_EMS_KEY int not null,
	EXCHANGE_CODE varchar(50) null,
	EXCHANGE_TYPE varchar(4) null,
	TRADING_PARTNER_ID varchar(8) null,
	TRADING_PARTNER_NAME varchar(250) null,
	STATUS_CODE varchar(2) null,
	STATUS_DESC varchar(50) null,
	ELIG_TYPE_CODE varchar(2) null,
	ELIG_TYPE_DESC varchar(250) null,
	RECORD_TYPE_CODE varchar(2) null,
	RECORD_TYPE_DESC varchar(250) null,
	INS_AUDIT_KEY	int NOT NULL,
	UPD_AUDIT_KEY	int NOT NULL,
	CONSTRAINT  EXCHANGE_EMS_DIM_PK PRIMARY KEY (EXCHANGE_EMS_KEY)
)
go


CREATE TABLE [dbo].[MEMBER_MONTH_FACT](
	[MEM_KEY] [int] NOT NULL,
	[SUB_KEY] [int] NOT NULL,
	[GRP_SUBGRP_KEY] [int] NOT NULL,
	[PLAN_KEY] [int] NOT NULL,
	[PROD_KEY] [int] NOT NULL,
	[CLASS_KEY] [int] NOT NULL,
	[YEAR_MONTH] [int] NOT NULL,
	[YEAR_MONTH_DT_KEY] [int] NOT NULL,
	[ELIG_START_DT] [datetime] NOT NULL,
	[ELIG_START_DT_KEY] [int] NOT NULL,
	[MEM_CNT] [int] NOT NULL,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
	[BUS_SEG_KEY] [int] NOT NULL,
	[HIOS_KEY] [bigint] NULL,
	[PCP_PROV_KEY] [int] NULL,
	[PCPGRP_PROV_KEY] [int] NULL,
	[ASSIGNED_ATTRIB_PCP_PROV_KEY] [int] NULL,
	[ASSIGNED_ATTRIB_PCPGRP_PROV_KEY] [int] NULL,
 CONSTRAINT [PK_MEMBER_MONTH_FACT] PRIMARY KEY CLUSTERED 
(
	[MEM_KEY] ASC,
	[SUB_KEY] ASC,
	[GRP_SUBGRP_KEY] ASC,
	[PLAN_KEY] ASC,
	[PROD_KEY] ASC,
	[CLASS_KEY] ASC,
	[YEAR_MONTH] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

CREATE TABLE [dbo].[UNIT_TEST_DIM](
	[UNIT_TEST_KEY] [int] NOT NULL,
	[TEST_NAME] [varchar](255) NULL,
	[TEST_DESC] [varchar](500) NULL,
	[TEST_GROUP] [varchar](255) NULL,
	[RESULT_TYPE] [varchar](255) NULL,
	[WARNING_VALUE] [decimal](14, 4) NULL,
	[FAILURE_VALUE] [decimal](14, 4) NULL,
	[BUSINESS_RULE] [varchar](255) NULL,
	[EFFECTIVE_DATE] [datetime] NULL,
	[EXPIRATION_DATE] [datetime] NULL,
	[SOURCE_DB] [varchar](255) NULL,
	[SOURCE_SCRIPT] [varchar](max) NULL,
	[SOURCE_SCRIPT_TYPE] [varchar](255) NULL,
	[TARGET_DB] [varchar](255) NULL,
	[TARGET_SCRIPT] [varchar](max) NULL,
	[TARGET_SCRIPT_TYPE] [varchar](255) NULL,
	[INS_AUDIT_KEY] int not null,
	[UPD_AUDIT_KEY] int not null,
 CONSTRAINT [PK342] PRIMARY KEY NONCLUSTERED 
(
	[UNIT_TEST_KEY] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

CREATE TABLE [dbo].[UNIT_TEST_FACT](
	[UNIT_TEST_KEY] [int] NOT NULL,
	[TEST_DATE_KEY] [int] NOT NULL,
	[TEST_TIME_KEY] [int] NOT NULL,
	[SOURCE_RESULT] [decimal](24, 4) NOT NULL,
	[TARGET_RESULT] [decimal](24, 4)  NULL,
	[RESULT] [decimal](24, 4) NULL,
	[RESULT_ABS] [decimal](24, 4) NULL,
	[TEST_DATETIME] [datetime] NOT NULL,
	[INS_AUDIT_KEY] int not null,
	[UPD_AUDIT_KEY] int not null,
 CONSTRAINT [UNIT_TEST_FACT_PK] PRIMARY KEY NONCLUSTERED 
(
	[UNIT_TEST_KEY] ASC,
	[TEST_DATE_KEY] ASC,
	[TEST_TIME_KEY] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

CREATE TABLE [dbo].[HIOS_DIM](
	[HIOS_KEY] [bigint] NOT NULL,
	[EXCHANGE_ID] [varchar](20) NOT NULL,
	[EXCHANGE_NAME] [varchar](100) NOT NULL,
	[CHANNEL_ID] [varchar](20) NOT NULL,
	[CHANNEL_NAME] [varchar](100) NOT NULL,
	[HIOS_PLAN_ID] [varchar](20) NOT NULL,
	[HIOS_PLAN_NAME] [varchar](100) NOT NULL,
	[NETWORK_ID] [varchar](20) NOT NULL,
	[NETWORK_NAME] [varchar](100) NOT NULL,
	[METAL_CD] [varchar](20) NOT NULL,
	[METAL_DESC] [varchar](100) NOT NULL,
	[PLAN_TYPE_CD] [varchar](20) NOT NULL,
	[PLAN_TYPE_DESC] [varchar](100) NOT NULL,
	[IN_OUT_EXCH_CD] [varchar](20) NOT NULL,
	[IN_OUT_EXCH_DESC] [varchar](100) NOT NULL,
	[SPONSOR_TYPE_CD] [varchar](20) NOT NULL,
	[SPONSOR_TYPE_DESC] [varchar](100) NOT NULL,
	[PROD_ID] [varchar](20) NOT NULL,
	[EFF_DATE] datetime not null,
	[TERM_DATE] datetime not null,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[HIOS_KEY] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]