USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spEMSExchangeFact]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE [dbo].[spEMSExchangeFact]
GO

/****** Object:  StoredProcedure [dbo].[spEMSExchangeFact]    Script Date: 1/14/2016 12:50:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-10-28
-- Description:	Returns EMS Fact Data
-- Change Log
-- Date			User			Description of Change
-- 2016-10-28	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.spEMSExchangeFact
*/
CREATE PROCEDURE [dbo].[spEMSExchangeFact]
as
BEGIN


DECLARE @vStartDate DATETIME = '9/19/2016'	--date converted to new system
 ,@vEndDate DATETIME = GETDATE()

SELECT
	PRPR.PrimaryTransactionID	--partial PK
	--,TRCN.TransactionID
	,POMS.SBSB_CK
	,PolicyElig.CSPD_CAT
	,GRPS.StringValue AS GroupSenderID
	,CASE GRPS.StringValue
		WHEN 'MT0' THEN 'NE010003'
		WHEN 'OR0' THEN 'NE010004'
		WHEN 'ID0' THEN 'NE010005'
	END AS GRGR_ID
	,PolicyElig.DateEffective
	,PolicyElig.PlanID
	,isnull(exchangeDetail.CSPI_ID_LOW,exchangeDetailDental.CSPI_ID_LOW)	--use this field per Andy
	--,exchangeDetail.CSPI_ID_HIGH
	,case
		when PolicyElig.CSPD_CAT = 'D'
			then exchangeDetailDental.PDPD_ID
		else exchangeDetail.PDPD_ID	
	end as PDPD_ID
	/*
	,'START HELPER FIELDS'
	--HELPER Fields
	,TRCN.EntityEmployeeID
	,PRPR.RelationshipCD
	,PolicyElig.MEME_CK
	,PolicyElig.MEME_SFX
	,POMS.SBSB_ID
	,CASE GRPS.StringValue
		WHEN 'MT0' THEN 'NE010003'
		WHEN 'OR0' THEN 'NE010004'
		WHEN 'ID0' THEN 'NE010005'
	END AS GRGR_ID
	,CASE GRPS.StringValue
		WHEN 'MT0' THEN 15957
		WHEN 'OR0' THEN 16747
		WHEN 'ID0' THEN 16748
	END AS GRGR_CK
	,exchangeDetail.PDPD_ID	
	,exchangeDetailDental.PDPD_ID
	--End Helper Fields
	,'END HELPER FIELDS'
	
	
	
	--,exchangeDetail.CSPI_ID_LOW
	--,exchangeDetail.CSPI_ID_HIGH
	
	
	--EXCHANGE_EMS_DIM fields
	,GRPS.StringValue as ExchangeCode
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
	--END --EXCHANGE_EMS_DIM fields
	*/
	--EMS Subscriber
	,case
		when POMS.SBSB_CK is not null
			then POMS.SBSB_ID + '00'
		else PE.ExternalID
	end as ExchangeSubscriberID

	--EMS Dim
	,GRPS.StringValue as ExchangeCode
	,isnull(exchangeDetail.ExchangeID,exchangeDetailDental.ExchangeID) as ExchangeType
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

--INTO HPXR_STAGE.stage.EMS_STG_EXCHANGE_FACT
FROM EMS.stage.TransactionControl TRCN WITH (NOLOCK) --subs + deps
	INNER JOIN EMS.stage.BatchControl BTCH WITH (NOLOCK) 
		ON BTCH.BatchID = TRCN.BatchID
		AND BTCH.EntityID = 5 --Individual Exchange
	INNER JOIN EMS.stage.PersonPerson PRPR WITH (NOLOCK)  --subs + deps
		ON PRPR.TransactionID = TRCN.TransactionID
	INNER JOIN EMS.stage.TransactionControl sTRCN WITH (NOLOCK) --subs only
		ON sTRCN.TransactionID = PRPR.PrimaryTransactionID
	
	INNER JOIN EMS.stage.PersonMaster PRMS WITH (NOLOCK)  --subs only
		ON PRMS.TransactionID = PRPR.PrimaryTransactionID
		  
	INNER JOIN EMS.stage.PolicyMaster POMS WITH (NOLOCK) 
		ON POMS.TransactionID = PRPR.PrimaryTransactionID
	
	LEFT JOIN EMS.[stage].[PersonEntity] PE --subs only
		on PRPR.PrimaryTransactionID = PE.TransactionID
		and PE.EntityID = '5'

	LEFT JOIN EMS.stage.PolicyEligibility PolicyElig WITH (NOLOCK) 
		ON PolicyElig.TransactionID = PRPR.PrimaryTransactionID
 
	--pull in all non dental exchange info
	LEFT JOIN FACETS.dbo.aaExchangePlanXwalk exchangeDetail WITH (NOLOCK) 
	 	ON PolicyElig.PlanID = REPLACE(exchangeDetail.ExchangePlanID, '-', '')
		AND PolicyElig.DateEffective BETWEEN exchangeDetail.EffectiveDt AND exchangeDetail.TermDt
		AND PolicyElig.CSPD_CAT = SUBSTRING(exchangeDetail.CSPI_ID_LOW,2,1)
		AND exchangeDetail.SponsorType = 'I'
		AND PolicyElig.CSPD_CAT <> 'D'

	--seperate logic to pull in Dental
	LEFT JOIN FACETS.dbo.aaExchangePlanXwalk exchangeDetailDental WITH (NOLOCK) 
	 	ON PolicyElig.PlanID = REPLACE(exchangeDetailDental.ExchangePlanID, '-', '')
		AND PolicyElig.DateEffective BETWEEN exchangeDetailDental.EffectiveDt AND exchangeDetailDental.TermDt
		AND PolicyElig.CSPD_CAT = SUBSTRING(exchangeDetailDental.CSPI_ID_LOW,2,1)
		AND exchangeDetailDental.SponsorType = 'I'
		AND PolicyElig.CSPD_CAT = 'D'
		AND (
			SUBSTRING(exchangeDetail.CSPI_ID_LOW,2,1) = 'M'
			and
			exchangeDetail.CSCS_ID = exchangeDetailDental.CSCS_ID	--CSCS_ID are same between Medical and Dental
			OR 
			(
				exchangeDetail.CSCS_ID IS NULL --no medical coverage
				AND 
				SUBSTRING(exchangeDetailDental.CSPI_ID_LOW,4,1) = 'T'
			)
		)
 
	LEFT JOIN EMS.stage.TransactionCustom GRPS WITH (NOLOCK) 
		ON GRPS.TransactionID = PRPR.PrimaryTransactionID
		AND GRPS.Code = 'GroupSenderID'

	LEFT JOIN EMS.stage.TransactionMessage WPAY WITH (NOLOCK) 
		ON WPAY.TransactionID = PRPR.PrimaryTransactionID
		AND WPAY.MsgCodeID = 200 --Waiting for payment message code, means they are a new enrollment
	LEFT JOIN EMS.stage.TransactionCustom RNEW WITH (NOLOCK) 
		ON RNEW.TransactionID = PRPR.PrimaryTransactionID
		AND RNEW.Code = 'Renewal flag'
	--duplicate 219 records per trans exist, do funky sub query (make better later)
	--LEFT JOIN stage.TransactionMessage NPAY WITH (NOLOCK) 
	left join
	(
		select 
			TransactionMessage.TransactionID
		from EMS.stage.TransactionMessage
		where
			TransactionMessage.MsgCodeID = 219	--Cancelled for non-payment
		group by --ensure only one record per transactionid is returned
			TransactionMessage.TransactionID
	) NPAY
		ON NPAY.TransactionID = PRPR.PrimaryTransactionID
		--AND NPAY.MsgCodeID = 219 --Cancelled for non-payment

		
	LEFT JOIN EMS.stage.TransactionMessage ECAN WITH (NOLOCK) 
		ON ECAN.TransactionID = PRPR.PrimaryTransactionID
		AND ECAN.MsgCodeID = 214 --Cancelled by Exchange

WHERE 
	ISNULL(WPAY.TransactionID, RNEW.TransactionID) IS NOT NULL --Need either a waiting for payment or a renewal transaction
	AND BTCH.EntityFileDate BETWEEN @vStartDate AND @vEndDate
	and TRCN.TransactionID = PRPR.PrimaryTransactionID
	--and PRPR.PrimaryTransactionID = '1935294'


END

GO


