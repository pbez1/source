
/*

Script:  CCS4509_CAPITATION_FACT.sql
Developer:  Jody Pilsworth
Date: 5/29/2015

Description: Script for adding new field to HPXR.dbo.CAPITATION_FACT

Ticket:  CCS#4509

Update Log:
Change Date		Developer			Change description
-------------------------------------------------------------------------------
05/29/2015		Jody Pilsworth		Created
07/06/2015		Jody Pilsworth		Added CAP_MINUS_WITHHOLD_AMT column

*/

USE HPXR
GO

-- Adding New CAP withhold Amt field for medicaid
ALTER TABLE HPXR.dbo.CAPITATION_FACT
ADD CAP_WITHHOLD_AMT MONEY NULL
GO

-- Adding New CAP Amt Minus Withhold field for medicaid
ALTER TABLE HPXR.dbo.CAPITATION_FACT
ADD CAP_MINUS_WITHHOLD_AMT MONEY NULL
GO

-- Setting the new fields
UPDATE HPXR.dbo.CAPITATION_FACT
SET CAP_WITHHOLD_AMT = 0
GO
UPDATE HPXR.dbo.CAPITATION_FACT
SET CAP_MINUS_WITHHOLD_AMT = CAP_AMT - CAP_WITHHOLD_AMT
GO

/*  Unnecessary Update
UPDATE CF
SET CAP_WITHHOLD_AMT = ((CAST(aaAdminFeeAssignedRule.QualifiedValues AS Decimal(12,4))/100)*aaAdminFeeDetail.AdminFeeAmount)
FROM HPXR.dbo.CAPITATION_FACT AS CF
	INNER JOIN FACETS.dbo.aaAdminFeeAssignedRule AS A
		ON CF.SCHEDULE_ID = A.AdminFeeScheduleID
			AND CF.FUND_ID = A.AdminFeeFundID
			AND CF.MDTL_EARNED_DT_KEY BETWEEN Cast((Convert(char(8),A.EffectiveDate,112)) AS integer) AND Cast((Convert(char(8),A.TermDate,112)) AS integer)
			AND A.RuleID = 'WITHHOLD PCT' 
			AND CF.CAP_WITHHOLD_AMT = 0
GO
*/

--ALTER TABLE HPXR.dbo.CAPITATION_FACT
--ALTER COLUMN CAP_WITHHOLD_AMT MONEY NOT NULL
--GO

-- Resetting the Nullability on SCHEDULE_ID so it can be added to the Primary Key
ALTER TABLE HPXR.dbo.CAPITATION_FACT
ALTER COLUMN SCHEDULE_ID VARCHAR(20) NOT NULL
GO

-- Dropping PK Constraint
ALTER TABLE [dbo].[CAPITATION_FACT] DROP CONSTRAINT [CAPITATION_FACT_PK]
GO

-- Readding PK Constraint with SCHEDULE_ID
ALTER TABLE [dbo].[CAPITATION_FACT] ADD  CONSTRAINT [CAPITATION_FACT_PK] PRIMARY KEY CLUSTERED 
(
	[MEM_KEY] ASC,
	[FUND_ID] ASC,
	[SCHEDULE_ID] ASC,
	[CAP_PROV_KEY] ASC,
	[COV_FR_DT_KEY] ASC,
	[CAP_PMT_DT_KEY] ASC,
	[MDTL_EARNED_DT_KEY] ASC,
	[RUN_DATE_KEY] ASC,
	[CRPL_POOL_ID] ASC,
	[CRME_SEQ_NO] ASC,
	[CRBD_BAT_ID] ASC,
	[CAP_CHECK_KEY] ASC,
	[CLAIM_KEY] ASC,
	[CLAIM_NUM] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 95) ON [PRIMARY]
GO


--===========================================================

/* Testing:

Select GetDate(), Cast((Convert(char(8),GetDate(),112)) AS integer)

-- Facets Query:
SELECT 
	aaAdminFeeDetail.MemberKey
	, aaAdminFeeDetail.AdminFeeScheduleID
	, aaAdminFeeDetail.AdminFeeFundID
	, aaAdminFeeDetail.ProductCategory
	, aaAdminFeeDetail.ForDate
	, aaAdminFeeDetail.SequenceNo
	, aaAdminFeeDetail.AdminFeePoolID
	, aaAdminFeeDetail.PaymentDate
	, aaAdminFeeDetail.CoverageEffectiveDate
	, aaAdminFeeDetail.CoverageTermDate
	, aaAdminFeeDetail.FundRateIndicator
	, aaAdminFeeDetail.AdminFeeRate
	, aaAdminFeeDetail.AdminFeePct
	, aaAdminFeeDetail.AdminFeeAmount
	, aaAdminFeeDetail.GroupKey
	, aaAdminFeeDetail.SubgroupKey
	, aaAdminFeeDetail.LineOfBusinessID
	, aaAdminFeeDetail.ClassPlanID
	, aaAdminFeeDetail.ProductID
	, aaAdminFeeDetail.PayeeProviderID
	, aaAdminFeeDetail.ProviderID
	, aaAdminFeeDetail.PaymentMethod
	, aaAdminFeeDetail.CreatedDate
	, aaAdminFeeDetail.ModifiedDate
	, aaAdminFee.AdminFeeDesc
	, aaAdminFeeAssignedRule.QualifiedValues
	, (CAST(aaAdminFeeAssignedRule.QualifiedValues AS Decimal(12,4))/100) AS CAP_WITHHOLD_PCT  
	, ((CAST(aaAdminFeeAssignedRule.QualifiedValues AS Decimal(12,4))/100)*aaAdminFeeDetail.AdminFeeAmount) AS CAP_WITHHOLD_AMT
	, CAST(((CAST(aaAdminFeeAssignedRule.QualifiedValues AS Decimal(12,4))/100)*aaAdminFeeDetail.AdminFeeAmount) As MONEY) AS CAP_WITHHOLD_AMT_MONEY
FROM
	FACETS.dbo.aaAdminFeeDetail AS aaAdminFeeDetail
	INNER JOIN FACETS.dbo.aaAdminFee AS aaAdminFee
		ON aaAdminFeeDetail.AdminFeeScheduleID = aaAdminFee.AdminFeeScheduleID 
			AND aaAdminFeeDetail.AdminFeeFundID = aaAdminFee.AdminFeeFundID
			AND aaAdminFeeDetail.ModifiedDate >= '5/1/2015'	--'$$LAST_RUN_DATE' 
	LEFT JOIN FACETS.dbo.aaAdminFeeAssignedRule As aaAdminFeeAssignedRule
		ON aaAdminFeeDetail.AdminFeeScheduleID = aaAdminFeeAssignedRule.AdminFeeScheduleID 
			AND aaAdminFeeDetail.AdminFeeFundID = aaAdminFeeAssignedRule.AdminFeeFundID 
			AND aaAdminFeeDetail.ForDate BETWEEN aaAdminFeeAssignedRule.EffectiveDate And aaAdminFeeAssignedRule.TermDate
			AND aaAdminFeeAssignedRule.RuleID = 'WITHHOLD PCT'
WHERE
	aaAdminFeeAssignedRule.QualifiedValues IS NOT NULL AND aaAdminFeeAssignedRule.QualifiedValues <> ''


-- HPXR/Facets Qry:
SELECT
	CF.SCHEDULE_ID
	,CF.FUND_ID
	,CF.MDTL_EARNED_DT_KEY
	,CF.CAP_AMT
	,CF.CAP_WITHHOLD_AMT
	,A.RuleID
	,A.EffectiveDate
	,A.TermDate
	,A.QualifiedValues
	,((CAST(A.QualifiedValues AS Decimal(12,4))/100)*CF.CAP_AMT) AS CAP_WITHHOLD_AMT_CALC
FROM HPXR.dbo.CAPITATION_FACT AS CF
	INNER JOIN FACETS.dbo.aaAdminFeeAssignedRule AS A
		ON CF.SCHEDULE_ID = A.AdminFeeScheduleID
			AND CF.FUND_ID = A.AdminFeeFundID
			AND CF.MDTL_EARNED_DT_KEY BETWEEN Cast((Convert(char(8),A.EffectiveDate,112)) AS integer) AND Cast((Convert(char(8),A.TermDate,112)) AS integer)
			AND A.RuleID = 'WITHHOLD PCT' 

-- Duplicate failure for CF:
Message: : Rowdata: ( RowType=1(update) Src Rowid=2 Targ Rowid=2
  MEM_KEY (MEM_KEY:Int:): "19822700"
  CLAIM_KEY (CLAIM_KEY:Int:): "0"
  CLAIM_ID (CLAIM_ID:Char.20:): " "
  CLAIM_NUM (CLAIM_NUM:Int:): "0"
  FUND_ID (FUND_ID:Char.20:): "ADM1"
  CAP_PROV_KEY (CAP_PROV_KEY:Int:): "11110879"
  COV_FR_DT_KEY (COV_FR_DT_KEY:Int:): "20150501"
  CAP_PMT_DT_KEY (CAP_PMT_DT_KEY:Int:): "20150501"
  MDTL_EARNED_DT_KEY (MDTL_EARNED_DT_KEY:Int:): "20150501"
  RUN_DATE_KEY (RUN_DATE_KEY:Int:): "20150526"
  CRPL_POOL_ID (CRPL_POOL_ID:Char.12:): "KDAY"
  CRME_SEQ_NO (CRME_SEQ_NO:Int:): "0"
  CRBD_BAT_ID (CRBD_BAT_ID:Char.20:): "ELIGADMBATCH"
  CAP_CHECK_KEY (CAP_CHECK_KEY:Int:): "0"
  COV_TO_DT_KEY (COV_TO_DT_KEY:Int:): "20150531"
  MEM_EFF_DT_KEY (MEM_EFF_DT_KEY:Int:): "20150501"
  MEM_TERM_DT_KEY (MEM_TERM_DT_KEY:Int:): "20150531"
  CAP_KEY (CAP_KEY:Int:): "1653"
  GRP_SUBGRP_KEY (GRP_SUBGRP_KEY:Int:): "1333873"
  SUB_KEY (SUB_KEY:Int:): "19822700"
  PLAN_KEY (PLAN_KEY:Int:): "53170"
  PROD_KEY (PROD_KEY:Int:): "667484"
  LOB_KEY (LOB_KEY:Int:): "1560"
  PROV_KEY (PROV_KEY:Int:): "11110879"
  PCP_PROV_KEY (PCP_PROV_KEY:Int:): "11110879"
  CAP_AMT (CAP_AMT:Double:): "2.510000000000000"
  SCHEDULE_ID (SCHEDULE_ID:Char.20:): "BESTCAREK001"
  FUND_RATE (FUND_RATE:Double:): "2.510000000000000"
  FUND_PCT (FUND_PCT:Int:): "0"
  MEMBER_MONTHS (MEMBER_MONTHS:Int:): "0"
  UPD_AUDIT_KEY (UPD_AUDIT_KEY:Int:): "1540753"
  CAP_WITHHOLD_AMT (CAP_WITHHOLD_AMT:Double:): "0.251000000000000"
)


SELECT 
	aaAdminFeeDetail.MemberKey
	, aaAdminFeeDetail.AdminFeeScheduleID
	, aaAdminFeeDetail.AdminFeeFundID
	, aaAdminFeeDetail.ProductCategory
	, aaAdminFeeDetail.ForDate
	, aaAdminFeeDetail.SequenceNo
	, aaAdminFeeDetail.AdminFeePoolID
	, aaAdminFeeDetail.PaymentDate
	, aaAdminFeeDetail.CoverageEffectiveDate
	, aaAdminFeeDetail.CoverageTermDate
	, aaAdminFeeDetail.FundRateIndicator
	, aaAdminFeeDetail.AdminFeeRate
	, aaAdminFeeDetail.AdminFeePct
	, aaAdminFeeDetail.AdminFeeAmount
	, aaAdminFeeDetail.GroupKey
	, aaAdminFeeDetail.SubgroupKey
	, aaAdminFeeDetail.LineOfBusinessID
	, aaAdminFeeDetail.ClassPlanID
	, aaAdminFeeDetail.ProductID
	, aaAdminFeeDetail.PayeeProviderID
	, aaAdminFeeDetail.ProviderID
	, aaAdminFeeDetail.PaymentMethod
	, aaAdminFeeDetail.CreatedDate
	, aaAdminFeeDetail.ModifiedDate
	, aaAdminFee.AdminFeeDesc
	, aaAdminFeeAssignedRule.QualifiedValues 
FROM
	FACETS.dbo.aaAdminFeeDetail AS aaAdminFeeDetail
	INNER JOIN FACETS.dbo.aaAdminFee AS aaAdminFee
		ON aaAdminFeeDetail.AdminFeeScheduleID = aaAdminFee.AdminFeeScheduleID 
			AND aaAdminFeeDetail.AdminFeeFundID = aaAdminFee.AdminFeeFundID
			AND aaAdminFeeDetail.ModifiedDate >= '04/15/2015' 
	LEFT JOIN FACETS.dbo.aaAdminFeeAssignedRule As aaAdminFeeAssignedRule
		ON aaAdminFeeDetail.AdminFeeScheduleID = aaAdminFeeAssignedRule.AdminFeeScheduleID 
			AND aaAdminFeeDetail.AdminFeeFundID = aaAdminFeeAssignedRule.AdminFeeFundID 
			AND aaAdminFeeDetail.ForDate BETWEEN aaAdminFeeAssignedRule.EffectiveDate And aaAdminFeeAssignedRule.TermDate
			AND aaAdminFeeAssignedRule.RuleID = 'WITHHOLD PCT'
WHERE
  aaAdminFeeDetail.MemberKey = 32760350
  AND aaAdminFeeDetail.AdminFeeScheduleID = 'RIMROCKXK001'
  AND aaAdminFeeDetail.AdminFeeFundID = 'ADM1'
  AND aaAdminFeeDetail.ProductID = 'KM100020'
  AND aaAdminFeeDetail.ForDate = '4/1/2015'
  AND aaAdminFeeDetail.SequenceNo = 0

WHERE
  aaAdminFeeDetail.MemberKey = 32760350


Select * 
From HPXR.dbo.CAPITATION_FACT
Where
  MEM_KEY = 19822700
  AND SCHEDULE_ID = 'RIMROCKXK001'
  AND FUND_ID = 'ADM1'
  AND PROD_KEY = 667484
  AND MDTL_EARNED_DT_KEY = 20150401
  AND CRME_SEQ_NO = 0

Select * From HPXR.dbo.MEMBER_DIM Where MEM_KEY = 19822700
Select * From HPXR.dbo.PRODUCT_DIM Where PROD_KEY = '667484'

*/