
-- ================================================================
-- Name: HPXR_Base_DROPS.SQL
-- Auth: (TriZetto)
-- Date: 10/10/2006
-- Desc: Basic DDL to drop the HPXR tables.
--      
-- Mods:
-- Auth:        Date:       Desc:
-- Estus        10/10/2006  Added dbo. to drops.
-- Estus		10/23/2006  Changed for HPXRv431.5.07s.
-- Estus		11/06/2006  Changed for HPXRv431.5.08s.
-- Estus		11/21/2006  Changed for HPXRv431.5.09s.
-- Estus		12/06/2006  Changed for HPXRv431.5.10s.
-- Estus		12/19/2006  Changed for HPXRv431.5.11s.
-- Estus		01/09/2007  Changed for HPXRv431.5.12s.
-- Estus		01/09/2007  Changed for HPXRv431.5.14s.
-- Frueh		04/11/2007  Changed for HPXRv431.5.16s.
-- Estus		05/02/2007  Changed for HPXRv431.5.17s.
-- Estus		05/09/2007  Changed for HPXRv431.5.18s.
-- Frueh		08/29/2007  Changed for HPXRv431.5.23s.
-- Frueh		10/09/2007  Changed for HPXRv431.5.24s.
-- Pilsworth	01/03/2008  Changed for HPXRv431.5.25s.
--							* PROVIDER_ADDRESS AND COMMENT_ADDRESS
-- Pilsworth	02/12/2008  Changed for HPXRv431.5.26s.
--							* Added drop for CLAIM_OVERRIDE
-- Pilsworth	03/20/2008  Changed for HPXRv431.5.27s.
--							* Added drops for Contract and ContractAFA
-- Pilsworth	04/15/2008  Changed for HPXRv431.5.28s.
--							* Added drops for new AFA tables:
--								* AFA_BILLING_DIM
--								* AFA_GRPSUBGRP_ENTYPLAN
--								* AFA_STOPLOSS_LASER
--								* ALT_FUND_DIM
--								* ALT_FUND_FACT
--								* SUB_EMPLOYMENT
-- Pilsworth	04/29/2008  Changed for HPXRv431.5.28s.
--							* Added drops for Risk Pool tables
-- Pilsworth	05/14/2008  Changed for HPXRv431.5.28s.
--							* Added drops for dbo.CASETRAKKER_INPATIENT
-- Pilsworth	05/14/2008  Changed for HPXRv431.5.28s.
--							* Added drops for dbo.PROVIDER_REGISTRATION
-- Pilsworth	05/28/2008  Changed for HPXRv431.5.28s.
--							* Added drops for dbo.CASETRAKKER_CONTACT_EVENT
-- Pilsworth	06/06/2008  Changed for HPXRv431.5.29s.
--							* Added drop for dbo.MEMBER_STOPLOSS
-- Pilsworth	06/17/2008  Changed for HPXRv431.5.29s.
--							* Added drop for dbo.CLAIM_PAYMENT_HOLD
-- Pilsworth	06/23/2008  Changed for HPXRv431.5.29s.
--							* Added drop for dbo.MEMBER_RATE_DATA
-- Pilsworth	06/26/2008  Changed for HPXRv431.5.29s.
--							* Added drop for dbo.LIMIT_RULE
--							* Added drop for dbo.DEDUCTIBLE_RULE
-- Pilsworth	07/30/2008  Changed for HPXRv431.5.29s.
--							* Added drop for dbo.ZZ_WORKING_CLAIM_ADJ
-- Pilsworth	09/02/2008  Changed for HPXRv431.5.29(a)s.
--							* Amended drops for Risk Pool tables (3 tables dropped from PSE 8/29)
-- Pilsworth	10/14/2008  Added drop of dbo.GroupGPF
-- Pilsworth	12/11/2008  Added drop of dbo.RiskPoolPlanFactorCrosswalk
-- Pilsworth	02/04/2009	Added drop of dbo.CLAIM_DISALLOW and dbo.CLAIM_PROV_NOT_FOUND (note that neither are being used yet)
-- Pilsworth	02/06/2009	Added drop of PCM related table for Rpting: PCM_PS_PAID_CLAIMS_RPTS
-- Pilsworth	02/20/2009  Added drop of dbo.GroupExtendedInformation
-- Pilsworth	02/27/2009	Added drop of dbo.PCM_PS_PAID_CLAIMS_RPTS
-- Pilsworth	04/04/2009	Added drop of dbo.HEALTHWEB_TRANSACTIONS
-- Pilsworth	04/04/2009	Added drop of dbo.PRODUCT_GROUP_RATE
-- Pilsworth	09/10/2010	Catch up Drops:
--							 * dbo.RXCLAIMLINE_DIM
--							 * Commented out Drop of dbo.RXCLAIMPROFILE_DIM and dbo.RX_CLAIM_IND_DIM
--							 * dbo.CLAIM_DIAGNOSIS_BRIDGE
-- Pilsworth	09/10/2010	Added drop of New tables:
--							 * CHECK_STATUS
--							 * CHECK_BATCH_PRINT
--							 * PAYOR_DIM
-- Pilsworth	11/03/2010	Added drop of CASETRAKKER_RELATIONS
-- Pilsworth	12/03/2010	Changed reference from dbo.PROV_CERTIFICATION to dbo.PROVIDER_CERTIFICATION
-- Pilsworth	04/05/2011	Add drops for Medicare Related Tables
-- Pilsworth	12/15/2011	Added drop of MEMBER_ADDRESS
-- Pilsworth	02/16/2012	Added drop of PHARMACY_STORE_DIM (late to DDL)
-- Pilsworth	08/16/2013	Added drop of IBNR_COMPLETION_FACTOR
-- Pilsworth	01/10/2014	Added drop of HEALTH_EXCHANGE_DIM
-- JHanson		02/10/2014	Added EXCHANGE_EMS Drops
-- JHanson		02/11/2014	Added MEMBER_MONTH_FACT
--
-- ================================================================


-- Medicare Tables Start:
DROP TABLE dbo.RISK_ADJ_FACT
DROP TABLE dbo.RISK_ADJ_DIM
DROP TABLE dbo.MMR_FACT
DROP TABLE dbo.MMR_MEMBER_DIM
DROP TABLE dbo.MMR_IND_DIM
DROP TABLE dbo.MMR_DIM
DROP TABLE dbo.MEDICARE_EVENT_FACT
DROP TABLE dbo.PLAN_BENEFIT_DIM
DROP TABLE dbo.BILLING_GRP_DIM
DROP TABLE dbo.MEDICARE_REGION_DIM
DROP TABLE dbo.MEDICARE_EVENT_DIM
GO
-- Medicare Tables End:


DROP TABLE dbo.HEALTH_EXCHANGE_DIM
go


DROP TABLE dbo.IBNR_COMPLETION_FACTOR
go


DROP TABLE dbo.PHARMACY_STORE_DIM
go


DROP TABLE dbo.MEMBER_ADDRESS
go


DROP TABLE dbo.CHECK_STATUS
go


DROP TABLE dbo.CHECK_BATCH_PRINT
go


DROP TABLE dbo.PAYOR_DIM
go


DROP TABLE dbo.CLAIM_DIAGNOSIS_BRIDGE
go


DROP TABLE dbo.RXCLAIMLINE_DIM
go


DROP TABLE dbo.PRODUCT_GROUP_RATE
go


DROP TABLE dbo.HEALTHWEB_TRANSACTIONS
go


DROP TABLE dbo.PCM_PS_PAID_CLAIMS_RPTS
go


DROP TABLE dbo.GroupExtendedInformation
go


DROP TABLE dbo.CLAIM_PROV_NOT_FOUND
go


DROP TABLE dbo.CLAIM_DISALLOW
go


DROP TABLE dbo.GroupGPF
go


DROP TABLE dbo.ZZ_WORKING_CLAIM_ADJ
go


DROP TABLE dbo.LIMIT_RULE
go


DROP TABLE dbo.DEDUCTIBLE_RULE
go


DROP TABLE dbo.MEMBER_RATE_DATA
go


DROP TABLE dbo.CLAIM_PAYMENT_HOLD
go


DROP TABLE dbo.MEMBER_STOPLOSS
go


DROP TABLE dbo.PROVIDER_REGISTRATION
go


DROP TABLE dbo.CASETRAKKER_CONTACT_EVENT
go


DROP TABLE dbo.CASETRAKKER_INPATIENT
go


DROP TABLE dbo.CASETRAKKER_RELATIONS
go


DROP TABLE dbo.AFA_GRPSUBGRP_ENTYPLAN
go


DROP TABLE dbo.AFA_STOPLOSS_LASER
go


DROP TABLE dbo.ALT_FUND_FACT
go


DROP TABLE dbo.ALT_FUND_DIM
go


DROP TABLE dbo.AFA_BILLING_DIM
go


DROP TABLE dbo.SUB_EMPLOYMENT
go


DROP TABLE dbo.Contract
go


DROP TABLE dbo.ContractAFA
go


DROP TABLE dbo.PROVIDER_ADDRESS
go


DROP TABLE dbo.COMMENT_ADDRESS
go


DROP TABLE dbo.RXCLAIMLINE_FACT
go


DROP TABLE dbo.PROD_GRPSUBGRP_RATE
go


DROP TABLE dbo.COMMENT_RELATIONSHIP
go


DROP TABLE dbo.REDUCTION_FACT
go


DROP TABLE dbo.REDUCTION_DIM
go


DROP TABLE dbo.COMMENT_LICENSE
go


DROP TABLE dbo.CHECK_FACT
go


DROP TABLE dbo.PROVIDER_NETWORK_FACT
go


DROP TABLE dbo.PROVIDER_NETWORK_DIM
go


DROP TABLE dbo.COMMENT_POLICY
go


DROP TABLE dbo.ACCUMULATOR_FACT
go


DROP TABLE dbo.ACCUMULATOR_DIM
go


--DROP TABLE dbo.ACCUMULATOR_TYPE_DIM
--go


DROP TABLE dbo.PROVENT_RELATIONSHIP
go


DROP TABLE dbo.PRISM_FACT
go


DROP TABLE dbo.PRISM_TYPE_DIM
go


DROP TABLE dbo.CLAIM_STATUS
go


DROP TABLE dbo.CLAIM_OVERRIDE
go


DROP TABLE dbo.MEMBER_COB
go


DROP TABLE dbo.CASE_FACT
go


DROP TABLE dbo.CASE_DIM
go


DROP TABLE dbo.RECEIPT_FACT
go


DROP TABLE dbo.RECEIPT_DIM
go


DROP TABLE dbo.BANK_DIM
go


DROP TABLE dbo.PCP_FACT
go


DROP TABLE dbo.PCP_DIM
go


DROP TABLE dbo.LETTER_FACT
go


DROP TABLE dbo.LETTER_DIM
go


DROP TABLE dbo.GROUP_SUBGRP_BILLENT
go


DROP TABLE dbo.ELIG_MO_FACT
go


DROP TABLE dbo.COMMENT_BILLENT
go


DROP TABLE dbo.ELIGIBILITY_FACT
go


DROP TABLE dbo.ELIGENT_DIM
go


DROP TABLE dbo.GROUP_ADMIN_DIM
go


DROP TABLE dbo.ELIGIBILITY_DIM
go


DROP TABLE dbo.ACCOUNTING_FACT
go


DROP TABLE dbo.HOLD_ACCT_DIM
go


DROP TABLE dbo.ACCOUNTING_DIM
go


DROP TABLE dbo.AUDIT_DIM
go


DROP TABLE dbo.CUSTSERV_FACT
go


DROP TABLE dbo.CUSTSERV_DIM
go


DROP TABLE dbo.AUTHORIZATION_FACT
go


DROP TABLE dbo.AUTHORIZATION_DIM
go


DROP TABLE dbo.COMMISSION_FACT
go


DROP TABLE dbo.BAT_DIM
go


DROP TABLE dbo.COMMISSION_DIM
go


DROP TABLE dbo.COMMENT_DIM
go


DROP TABLE dbo.SYSTEM_PARAMETER
go


DROP TABLE dbo.PROVIDER_CERTIFICATION
go


DROP TABLE dbo.CODE_MGT
go


DROP TABLE dbo.BILLING_FACT
go


DROP TABLE dbo.BILLING_DIM
go


DROP TABLE dbo.DISALLOW_ITEM_BRIDGE
go


DROP TABLE dbo.EXPLANATION_DIM
go


DROP TABLE dbo.CAPITATION_FACT
go


DROP TABLE dbo.CHECK_DIM
go


DROP TABLE dbo.CAPITATION_DIM
go


DROP TABLE dbo.BENEFIT_SUMM
go


DROP TABLE dbo.CLAIM_FACT
go


DROP TABLE dbo.SERVICE_CAT_DIM
go


DROP TABLE dbo.PRICING_DIM
go


--DROP TABLE dbo.RX_CLAIM_IND_DIM
--go


--DROP TABLE dbo.RXCLAIMPROFILE_DIM
--go


DROP TABLE dbo.PAYEE_DIM
go


DROP TABLE dbo.DRG_DIM
go


DROP TABLE dbo.CLASS_DIM
go


DROP TABLE dbo.DIAGNOSIS_DIM
go


DROP TABLE dbo.LINEOFBUS_DIM
go


DROP TABLE dbo.HOSPITAL_DIM
go


DROP TABLE dbo.PLAN_DIM
go


DROP TABLE dbo.PROCEDURE_DIM
go


DROP TABLE dbo.PRODUCT_DIM
go


DROP TABLE dbo.REVENUE_DIM
go


DROP TABLE dbo.DATE_DIM
go


DROP TABLE dbo.MEMBER_DIM
go


DROP TABLE dbo.BILLENT_DIM
go


DROP TABLE dbo.GROUP_SUBGRP_DIM
go


DROP TABLE dbo.PROVIDER_DIM
go


DROP TABLE dbo.SERVICE_DIM
go


DROP TABLE dbo.TRDG_PARTNR_DIM
go


DROP TABLE dbo.USER_DIM
go


DROP TABLE dbo.CLAIM_IND_DIM
go


DROP TABLE dbo.CLAIM_DIM
go


DROP TABLE dbo.CLAIM_LINE_DIM
go


DROP TABLE dbo.DRUG_DIM
go


DROP TABLE dbo.RiskPool
go


DROP TABLE dbo.RiskPoolServiceCategory
go


DROP TABLE dbo.RiskPoolPlanFactorSet
go


DROP TABLE dbo.RiskPoolPlanFactor
go


DROP TABLE dbo.RiskPoolRiskContractAssignment
go


DROP TABLE dbo.RiskPoolAgeSexFactor
go


DROP TABLE dbo.RiskPoolAgeSexFactorSet
go


DROP TABLE dbo.RiskPoolServiceCategoryAssignment
go


DROP TABLE dbo.RiskPoolPlanFactorCrosswalk
go


DROP TABLE dbo.EXCHANGE_EMS_FACT
go


DROP TABLE dbo.EXCHANGE_EMS_DIM
go

DROP TABLE dbo.EXCHANGE_EMS_SUBSCRIBER_DIM
go

DROP TABLE dbo.MEMBER_MONTH_FACT
go

