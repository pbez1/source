USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLine_Aggregate]    Script Date: 11/04/2009 11:12:20 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimLine_Aggregate]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimLine_Aggregate]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLine_Aggregate]    Script Date: 11/04/2009 11:12:20 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimLine_Aggregate]

as

truncate table [tblFactClaimLine_Aggregate]

INSERT INTO [tblFactClaimLine_Aggregate]
select
	[sysDimClaimStatusId]
  ,[sysDimMemberId]
  ,[sysDimMemberCoverageId]
  ,[sysDimGroupId]
  ,[sysDimCalendarIdPaid]	 --set to the 15 of the month
  ,[sysDimCalendarIdService] --set to the 15 of the month
  ,[sysDimFormId]
  ,[sysDimBenefitPlanid]
  ,[sysDimBenefitTypeId]
  ,[sysDimNetworkId]
  ,[sysDimApprovalStatusId]
  ,[sysDimDenialId]
  ,sum([numBilledAmount]) as [numBilledAmount]
  ,sum([numAllowedAmount]) as [numAllowedAmount]
  ,sum([numPaidAmount]) as [numPaidAmount]
  ,sum([numWithholdAmount]) as [numWithholdAmount]
  ,sum([numDeductibleAmount]) as [numDeductibleAmount]
  ,sum([numCopayAmount]) as [numCopayAmount]
  ,sum([numCoinsuranceAmount]) as [numCoinsuranceAmount]
  ,sum([numCOBAmount]) as [numCOBAmount]
  ,sum([numNonCoveredAmount]) as [numNonCoveredAmount]
  ,sum([numCheckAmount]) as [numCheckAmount]
  ,sum([numAdjudicatedAmount]) as [numAdjudicatedAmount]
  ,sum([numRefundAmount]) as [numRefundAmount]
  ,sum([numInterestAmount]) as [numInterestAmount]
from
(
	SELECT 
	  [sysDimClaimStatusId]
	  ,[sysDimMemberId]
	  ,[sysDimMemberCoverageId]
	  ,[sysDimGroupId]
	  ,(
		select distinct pCalT.sysid
		from tblDimCalendar pCalT
		where convert(varchar(8),pCalT.sysCalDateId) = left(convert(varchar(8),pCal.sysCalDateId),6)+convert(char(2),'15')
	  ) as [sysDimCalendarIdPaid]	--set to the 15 of the month
	  ,(
		select distinct sCalT.sysid
		from tblDimCalendar sCalT
		where convert(varchar(8),sCalT.sysCalDateId) = left(convert(varchar(8),sCal.sysCalDateId),6)+convert(char(2),'15')
	  ) as [sysDimCalendarIdService] --set to the 15 of the month
	  ,[sysDimFormId]
	  ,[sysDimBenefitPlanid]
	  ,[sysDimBenefitTypeId]
	  ,[sysDimNetworkId]
	  ,[sysDimApprovalStatusId]
	  ,[sysDimDenialId]
	  ,[numBilledAmount]
	  ,[numAllowedAmount]
	  ,[numPaidAmount]
	  ,[numWithholdAmount]
	  ,[numDeductibleAmount]
	  ,[numCopayAmount]
	  ,[numCoinsuranceAmount]
	  ,[numCOBAmount]
	  ,[numNonCoveredAmount]
	  ,[numCheckAmount]
	  ,[numAdjudicatedAmount]
	  ,[numRefundAmount]
	  ,[numInterestAmount]

	  FROM [CCHPReport].[dbo].[tblFactClaimLine] cl
		join tblDimCalendar pCal
			on cl.sysDimCalendarIDPaid = pCal.sysid
		join tblDimCalendar sCal
			on cl.sysDimCalendarIDService = sCal.sysid
) foo
group by
	[sysDimClaimStatusId]
  ,[sysDimMemberId]
  ,[sysDimMemberCoverageId]
  ,[sysDimGroupId]
  ,[sysDimCalendarIdPaid]	--set to the 15 of the month
  ,[sysDimCalendarIdService] --set to the 15 of the month
  ,[sysDimFormId]
  ,[sysDimBenefitPlanid]
  ,[sysDimBenefitTypeId]
  ,[sysDimNetworkId]
  ,[sysDimApprovalStatusId]
  ,[sysDimDenialId]




GO


