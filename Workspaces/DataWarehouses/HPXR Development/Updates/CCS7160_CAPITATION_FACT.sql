/*

Script:  
Created Date: 10/03/2017
Created By:  Jody Pilsworth

Modifications:
Date		Developer	Change
---------------------------------------------------------------------------
10/03/2017	JEP			Created

*/


USE HPXR
GO

/*
-- Saving off old elig admin fee data table
Select *
Into dbo.CAPITATION_FACT_Backup20171024
From dbo.CAPITATION_FACT
Where CRBD_BAT_ID = 'ELIGADMBATCH';
GO
*/

-- Adding new columns for Holdback amounts
ALTER TABLE dbo.CAPITATION_FACT
ADD CAP_HOLDBACK_AMT MONEY; 
GO
ALTER TABLE dbo.CAPITATION_FACT
ADD CAP_MINUS_HOLDBACK_AMT MONEY; 
GO
ALTER TABLE dbo.CAPITATION_FACT
ADD CAP_MINUS_WITHHOLD_HOLDBACK_AMT MONEY; 
GO

-- Setting the new fields
UPDATE HPXR.dbo.CAPITATION_FACT
SET CAP_HOLDBACK_AMT = 0,
	CAP_MINUS_HOLDBACK_AMT = CAP_AMT - CAP_HOLDBACK_AMT,
	CAP_MINUS_WITHHOLD_HOLDBACK_AMT = CAP_AMT - CAP_WITHHOLD_AMT - CAP_HOLDBACK_AMT
GO

UPDATE CF
SET CAP_HOLDBACK_AMT = ((CAST(A.QualifiedValues AS Decimal(12,4))/100)*CF.CAP_AMT)
    ,CAP_MINUS_HOLDBACK_AMT = CF.CAP_AMT - ((CAST(A.QualifiedValues AS Decimal(12,4))/100)*CF.CAP_AMT)
    ,CAP_MINUS_WITHHOLD_HOLDBACK_AMT = CF.CAP_AMT - ((CAST(A.QualifiedValues AS Decimal(12,4))/100)*CF.CAP_AMT) - CF.CAP_WITHHOLD_AMT
FROM HPXR.dbo.CAPITATION_FACT AS CF
	INNER JOIN FACETS.dbo.aaAdminFeeAssignedRule AS A
		ON CF.SCHEDULE_ID = A.AdminFeeScheduleID
			AND CF.FUND_ID = A.AdminFeeFundID
			AND CF.MDTL_EARNED_DT_KEY BETWEEN Cast((Convert(char(8),A.EffectiveDate,112)) AS integer) AND Cast((Convert(char(8),A.TermDate,112)) AS integer)
			AND A.RuleID = 'WITHHOLD 2 PCT'   -- Holdback Pct  
			AND CF.CAP_HOLDBACK_AMT = 0
			AND CF.CRBD_BAT_ID = 'ELIGADMBATCH'
GO

/*

FROM
	dbo.aaAdminFeeDetail AS aaAdminFeeDetail
	INNER JOIN dbo.aaAdminFee AS aaAdminFee
		ON aaAdminFeeDetail.AdminFeeScheduleID = aaAdminFee.AdminFeeScheduleID 
			AND aaAdminFeeDetail.AdminFeeFundID = aaAdminFee.AdminFeeFundID
			AND aaAdminFeeDetail.ModifiedDate >= '1/1/2017'	--'$$LAST_RUN_DATE' 
	LEFT JOIN dbo.aaAdminFeeAssignedRule AS aaAdminFeeAssignedRuleWithHold
		ON aaAdminFeeDetail.AdminFeeScheduleID = aaAdminFeeAssignedRuleWithHold.AdminFeeScheduleID 
			AND aaAdminFeeDetail.AdminFeeFundID = aaAdminFeeAssignedRuleWithHold.AdminFeeFundID 
			AND aaAdminFeeDetail.ForDate BETWEEN aaAdminFeeAssignedRuleWithHold.EffectiveDate And aaAdminFeeAssignedRuleWithHold.TermDate
			AND aaAdminFeeAssignedRuleWithHold.RuleID = 'WITHHOLD PCT'
	LEFT JOIN dbo.aaAdminFeeAssignedRule AS aaAdminFeeAssignedRuleHoldBack
		ON aaAdminFeeDetail.AdminFeeScheduleID = aaAdminFeeAssignedRuleHoldBack.AdminFeeScheduleID 
			AND aaAdminFeeDetail.AdminFeeFundID = aaAdminFeeAssignedRuleHoldBack.AdminFeeFundID 
			AND aaAdminFeeDetail.ForDate BETWEEN aaAdminFeeAssignedRuleHoldBack.EffectiveDate And aaAdminFeeAssignedRuleHoldBack.TermDate
			AND aaAdminFeeAssignedRuleHoldBack.RuleID = 'WITHHOLD 2 PCT'


Drop Table dbo.ZZ_TEST_CAP_HOLDBACK;

Select --Top 50
	CAST(((CAST(A.QualifiedValues AS Decimal(12,4))/100)*CF.CAP_AMT) AS MONEY) AS CALC_CAP_HOLDBACK_AMT
	--,CF.CAP_HOLDBACK_AMT
	--,CF.CAP_AMT
	--,CF.CAP_MINUS_HOLDBACK_AMT
	--,CF.CAP_MINUS_WITHHOLD_HOLDBACK_AMT
	,A.QualifiedValues
	,CF.*
Into dbo.ZZ_TEST_CAP_HOLDBACK
From HPXR.dbo.CAPITATION_FACT AS CF
	INNER JOIN FACETS.dbo.aaAdminFeeAssignedRule AS A
		ON CF.SCHEDULE_ID = A.AdminFeeScheduleID
			AND CF.FUND_ID = A.AdminFeeFundID
			AND CF.MDTL_EARNED_DT_KEY BETWEEN Cast((Convert(char(8),A.EffectiveDate,112)) AS integer) AND Cast((Convert(char(8),A.TermDate,112)) AS integer)
			AND A.RuleID = 'WITHHOLD 2 PCT'   -- Holdback Pct 
			--AND CF.CAP_HOLDBACK_AMT = 0
			AND CF.CRBD_BAT_ID = 'ELIGADMBATCH'
--Where 
--	CF.CAP_HOLDBACK_AMT <> ((CAST(A.QualifiedValues AS Decimal(12,4))/100)*CF.CAP_AMT)


Select AD.RUN_DT,CAP_HOLDBACK_AMT,*
From dbo.ZZ_TEST_CAP_HOLDBACK As CF Inner Join dbo.AUDIT_DIM As AD ON CF.INS_AUDIT_KEY = AD.AUDIT_KEY 
--Where CAP_HOLDBACK_AMT <> CALC_CAP_HOLDBACK_AMT
Order By AD.RUN_DT DESC

Select max(CAP_PMT_DT_KEY),max(RUN_DATE_KEY)
From dbo.ZZ_TEST_CAP_HOLDBACK

Select RUN_DATE_KEY, Count(*)
From dbo.ZZ_TEST_CAP_HOLDBACK
Group By RUN_DATE_KEY
Order by RUN_DATE_KEY DESc

Select 
	((CAST(A.QualifiedValues AS Decimal(12,4))/100)*CF.CAP_AMT) AS CAP_HOLDBACK_AMT
	,CF.CAP_AMT
	,CF.CAP_MINUS_HOLDBACK_AMT
	,CF.CAP_MINUS_WITHHOLD_HOLDBACK_AMT
	,CF.CAP_WITHHOLD_AMT
	,A.*
	,CF.*
FROM HPXR.dbo.CAPITATION_FACT AS CF
	INNER JOIN FACETS.dbo.aaAdminFeeAssignedRule AS A
		ON CF.SCHEDULE_ID = A.AdminFeeScheduleID
			AND CF.FUND_ID = A.AdminFeeFundID
			AND CF.MDTL_EARNED_DT_KEY BETWEEN Cast((Convert(char(8),A.EffectiveDate,112)) AS integer) AND Cast((Convert(char(8),A.TermDate,112)) AS integer)
			AND A.RuleID = 'WITHHOLD 2 PCT'   -- Holdback Pct 
			AND CF.CAP_HOLDBACK_AMT > 0
			AND CF.CRBD_BAT_ID = 'ELIGADMBATCH'

Select *
From HPXR.dbo.CAPITATION_FACT AS CF
	Inner Join HPXR.dbo.AUDIT_DIM AS ADI ON CF.[INS_AUDIT_KEY] = ADI.AUDIT_KEY
	Inner Join HPXR.dbo.AUDIT_DIM AS ADU ON CF.[UPD_AUDIT_KEY] = ADU.AUDIT_KEY
Where ADI.RUN_DT > '10/28/2017' OR ADU.RUN_DT > '10/28/2017'


*/


/*
-- Dropping Table indexes 
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1CAPITATION_FACT') DROP INDEX XIF1CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2CAPITATION_FACT') DROP INDEX XIF2CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3CAPITATION_FACT') DROP INDEX XIF3CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF4CAPITATION_FACT') DROP INDEX XIF4CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF5CAPITATION_FACT') DROP INDEX XIF5CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF6CAPITATION_FACT') DROP INDEX XIF6CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF7CAPITATION_FACT') DROP INDEX XIF7CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF8CAPITATION_FACT') DROP INDEX XIF8CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF9CAPITATION_FACT') DROP INDEX XIF9CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF10CAPITATION_FACT') DROP INDEX XIF10CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF11CAPITATION_FACT') DROP INDEX XIF11CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF12CAPITATION_FACT') DROP INDEX XIF12CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF13CAPITATION_FACT') DROP INDEX XIF13CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF14CAPITATION_FACT') DROP INDEX XIF14CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF15CAPITATION_FACT') DROP INDEX XIF15CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF16CAPITATION_FACT') DROP INDEX XIF16CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF17CAPITATION_FACT') DROP INDEX XIF17CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF18CAPITATION_FACT') DROP INDEX XIF18CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF19CAPITATION_FACT') DROP INDEX XIF19CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF20CAPITATION_FACT') DROP INDEX XIF20CAPITATION_FACT ON dbo.CAPITATION_FACT;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF21CAPITATION_FACT') DROP INDEX XIF21CAPITATION_FACT ON dbo.CAPITATION_FACT;

-- Recreating indexes
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF1CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([MEM_TERM_DT_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF2CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([MEM_EFF_DT_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF3CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([COV_TO_DT_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF4CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF4CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([COV_FR_DT_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF5CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF5CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([CAP_PMT_DT_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF6CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF6CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([MEM_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF7CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF7CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([PROV_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF8CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF8CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([LOB_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF9CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF9CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([PROD_KEY] ASC)
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF10CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF10CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([PLAN_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF11CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF11CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([SUB_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF12CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF12CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([GRP_SUBGRP_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF13CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF13CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([CAP_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF14CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF14CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([CAP_PROV_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF15CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF15CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([PCP_PROV_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF16CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF16CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([MDTL_EARNED_DT_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF17CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF17CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([RUN_DATE_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF18CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF18CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([CAP_CHECK_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF19CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF19CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([CLAIM_ID] ASC,[CLAIM_NUM] ASC,[CRME_SEQ_NO] ASC,[CRBD_BAT_ID] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF20CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF20CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([CLAIM_KEY] ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF21CAPITATION_FACT') CREATE NONCLUSTERED INDEX [XIF21CAPITATION_FACT] ON [dbo].[CAPITATION_FACT] ([MEDICAID_KEY] ASC);

*/

--===========================================================

/* Testing:

Select GetDate(), Cast((Convert(char(8),GetDate(),112)) AS integer)

Select Count(*)
From dbo.CAPITATION_FACT
Where CRBD_BAT_ID = 'ELIGADMBATCH'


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