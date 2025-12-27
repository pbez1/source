USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spEMSExchangeDim]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE [dbo].[spEMSExchangeDim]
GO

/****** Object:  StoredProcedure [dbo].[spEMSExchangeDim]    Script Date: 1/14/2016 12:50:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-10-28
-- Description:	Returns EMS Exchange Details
-- Change Log
-- Date			User			Description of Change
-- 2016-10-28	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.spEMSExchangeDim
*/
CREATE PROCEDURE [dbo].[spEMSExchangeDim]
as
BEGIN

DECLARE @vStartDate DATETIME = '9/19/2016'	--date converted to new system
 ,@vEndDate  DATETIME = GETDATE()

--INSERT INTO HPXR_STAGE.stage.EMS_STG_EXCHANGE_EMS_DIM
SELECT distinct
	GRPS.StringValue as ExchangeCode
	,exchangeDetail.ExchangeID as ExchangeType
	,case
		when GRPS.StringValue = 'ID0' then 'YHXI'
		when GRPS.StringValue = 'MT0' then 'MTHX'
		when GRPS.StringValue = 'OR0' then 'FOHX'
		else 'UK'
	end as TradingPartnerID
	,case
		when GRPS.StringValue = 'ID0' then 'Your Health Idaho'
		when GRPS.StringValue = 'MT0' then 'Montana Exchange - Individual Enrollment'
		when GRPS.StringValue = 'OR0' then 'Federal Oregon'
		else 'Unknown'
	end as TradingPartnerName
	,CASE 
		WHEN sTRCN.StatusCD IN ('FM','FC')  THEN 'EC'	--	Enrollment Complete
		WHEN sTRCN.StatusCD = 'PE' AND ISNULL(WPAY.StatusCD, '30') = '30' THEN 'PE'	--	Pending
		WHEN sTRCN.StatusCD = 'PE' AND WPAY.StatusCD < '30'  THEN 'HP'	--	Waiting for Payment
		WHEN sTRCN.StatusCD = 'DR' AND NPAY.TransactionID IS NOT NULL  THEN 'CA'	--	Cancelled due to Non-payment
		WHEN sTRCN.StatusCD = 'DR' AND ECAN.TransactionID IS NOT NULL  THEN 'CN'	--	Cancelled by Exchange
		WHEN sTRCN.StatusCD = 'DR' THEN 'DR'	--	Dropped
		ELSE 'UK'	--'Unknown'
	END as StatusCode
	,CASE 
		WHEN sTRCN.StatusCD IN ('FM','FC')  THEN 'Enrollment Complete'	--EC
		WHEN sTRCN.StatusCD = 'PE' AND ISNULL(WPAY.StatusCD, '30') = '30' THEN 'Pending'	--PE
		WHEN sTRCN.StatusCD = 'PE' AND WPAY.StatusCD < '30'  THEN 'Waiting for Payment'	--HP	
		WHEN sTRCN.StatusCD = 'DR' AND NPAY.TransactionID IS NOT NULL  THEN 'Cancelled due to Non-payment'	--CA
		WHEN sTRCN.StatusCD = 'DR' AND ECAN.TransactionID IS NOT NULL  THEN 'Cancelled by Exchange'	--CN
		WHEN sTRCN.StatusCD = 'DR' THEN 'Dropped'	--DR
		ELSE 'Unknown'	--'UK'
	END as StatusDesc
	--,RNEW.StringValue
	,'SL' as EligTypeCode	--Default to SL
	,'Selection of a Plan' as EligTypeDesc --ELIG_TYPE_DESC	--default to Selection of Plan
	,'IN' as RecordTypeCode	--default to IN
	,'INSERT' as RecordTypeDesc	--default to INSERT
	,case 
		when RNEW.Code IS NULL
			then 0
		else 1
	end as RenewalFlag
	,RNEW.StringValue as RenewalDesc
	
	,case
		when NOT exchangeDetail.SponsorType IS NULL
			then 
				case
					when exchangeDetail.SponsorType = 'I' then 'I'
					when exchangeDetail.SponsorType = 'G' then 'S'
				else ''
				end
		when BTCH.EntityID = 5 --Individual Exchange
			then 'I'
		else ''
	end as MembershipTypeCode
	,case
		when NOT exchangeDetail.SponsorType IS NULL
			then 
				case
					when exchangeDetail.SponsorType = 'I' then 'Individual'
					when exchangeDetail.SponsorType = 'G' then 'Shop'
				else ''
				end
		when BTCH.EntityID = 5 --Individual Exchange
			then 'Individual'
		else ''
	end as MembershipTypeDesc

FROM EMS.stage.TransactionControl TRCN WITH (NOLOCK)
	INNER JOIN EMS.stage.BatchControl BTCH WITH (NOLOCK) 
		ON BTCH.BatchID = TRCN.BatchID
		AND BTCH.EntityID = 5 --Individual Exchange
	INNER JOIN EMS.stage.PersonPerson PRPR WITH (NOLOCK) 
		ON PRPR.TransactionID = TRCN.TransactionID
	INNER JOIN EMS.stage.TransactionControl  sTRCN WITH (NOLOCK) 
		ON sTRCN.TransactionID  = PRPR.PrimaryTransactionID
	INNER JOIN EMS.stage.PersonMaster PRMS WITH (NOLOCK) 
		ON PRMS.TransactionID = PRPR.PrimaryTransactionID
	INNER JOIN EMS.stage.PersonAddress  PRAD WITH (NOLOCK) 
		ON PRAD.TransactionID = PRPR.PrimaryTransactionID
		AND PRAD.AddressType  = 'Physical'
	INNER JOIN EMS.stage.PolicyMaster POMS WITH (NOLOCK) 
		ON POMS.TransactionID = PRPR.PrimaryTransactionID
	LEFT JOIN EMS.stage.PolicyEligibility PolicyElig WITH (NOLOCK) 
		ON PolicyElig.TransactionID = PRPR.PrimaryTransactionID
		--AND mPOEL.CSPD_CAT = 'M'
	LEFT JOIN FACETS.dbo.aaExchangePlanXwalk exchangeDetail WITH (NOLOCK) 
		ON PolicyElig.PlanID = REPLACE(exchangeDetail.ExchangePlanID, '-', '')
		AND PolicyElig.DateEffective BETWEEN exchangeDetail.EffectiveDt AND exchangeDetail.TermDt
		AND exchangeDetail.SponsorType = 'I'
		AND SUBSTRING(exchangeDetail.CSPI_ID_LOW,2,1) = PolicyElig.CSPD_CAT
		--AND SUBSTRING(mXWLK.CSPI_ID_LOW,2,1) = 'M'
	INNER JOIN EMS.stage.TransactionCustom GRPS WITH (NOLOCK) 
		ON GRPS.TransactionID = PRPR.PrimaryTransactionID
		AND GRPS.Code = 'GroupSenderID'
	LEFT JOIN EMS.stage.TransactionMessage WPAY WITH (NOLOCK) 
		ON WPAY.TransactionID = PRPR.PrimaryTransactionID
		AND WPAY.MsgCodeID = 200 --Waiting for payment message code, means they are a new enrollment
	LEFT JOIN EMS.stage.TransactionCustom RNEW WITH (NOLOCK) 
		ON RNEW.TransactionID = PRPR.PrimaryTransactionID
		AND RNEW.Code = 'Renewal flag'
	LEFT JOIN EMS.stage.TransactionMessage NPAY WITH (NOLOCK) 
		ON NPAY.TransactionID = PRPR.PrimaryTransactionID
		AND NPAY.MsgCodeID = 219 --Cancelled for non-payment
	LEFT JOIN EMS.stage.TransactionMessage ECAN WITH (NOLOCK) 
		ON ECAN.TransactionID = PRPR.PrimaryTransactionID
		AND ECAN.MsgCodeID = 214 --Cancelled by Exchange
	LEFT JOIN EMS.stage.TransactionCustom ExchangeSource WITH (NOLOCK) 
		ON ExchangeSource.TransactionID = PRPR.PrimaryTransactionID
		AND ExchangeSource.Code = 'SOURCE EXCHANGE ID'

WHERE
	ISNULL(WPAY.TransactionID, RNEW.TransactionID) IS NOT NULL --Need either a waiting for payment or a renewal transaction
	AND BTCH.EntityFileDate BETWEEN @vStartDate AND @vEndDate

	/*
	and GRPS.StringValue = 'OR0'
	and
	CASE 
		WHEN sTRCN.StatusCD IN ('FM','FC')  THEN 'EC'	--	Enrollment Complete
		WHEN sTRCN.StatusCD = 'PE' AND ISNULL(WPAY.StatusCD, '30') = '30' THEN 'PE'	--	Pending
		WHEN sTRCN.StatusCD = 'PE' AND WPAY.StatusCD < '30'  THEN 'HP'	--	Waiting for Payment
		WHEN sTRCN.StatusCD = 'DR' AND NPAY.TransactionID IS NOT NULL  THEN 'CA'	--	Cancelled due to Non-payment
		WHEN sTRCN.StatusCD = 'DR' AND ECAN.TransactionID IS NOT NULL  THEN 'CN'	--	Cancelled by Exchange
		WHEN sTRCN.StatusCD = 'DR' THEN 'DR'	--	Dropped
		ELSE 'UK'	--'Unknown'
	END = 'EC'
	and
	case 
		when RNEW.Code IS NULL
			then 0
		else 1
	end = 0
	and
	RNEW.StringValue is null
	and 
	case
		when NOT exchangeDetail.SponsorType IS NULL
			then 
				case
					when exchangeDetail.SponsorType = 'I' then 'I'
					when exchangeDetail.SponsorType = 'G' then 'S'
				else ''
				end
		when BTCH.EntityID = 5 --Individual Exchange
			then 'I'
		else ''
	end = 'I'
	*/
END

GO


