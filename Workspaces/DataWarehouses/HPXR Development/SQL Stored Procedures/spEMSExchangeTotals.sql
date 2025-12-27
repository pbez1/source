USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spEMSExchangeTotals]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE [dbo].[spEMSExchangeTotals]
GO

/****** Object:  StoredProcedure [dbo].[spEMSExchangeTotals]    Script Date: 1/14/2016 12:50:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-10-28
-- Description:	Returns EMS Premiums and Dependent Counts by Transaction ID
-- Change Log
-- Date			User			Description of Change
-- 2016-10-28	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.spEMSExchangeTotals
*/
CREATE PROCEDURE [dbo].[spEMSExchangeTotals]
as
BEGIN


DECLARE     @vStartDate DATETIME = '9/19/2016'	--date converted to new system
           ,@vEndDate   DATETIME = GETDATE()

SELECT
	 PRPR.PrimaryTransactionID
    ,case 
		when RNEW.Code IS NULL
			then 0
		else 1
	end as RenewalFlag
		   
	,POMS.MonthlyMemberRespAmt AS PremiumOwed
    ,POMS.MonthlyMemberRespAmt+POMS.MonthlyEmployerRespAmt AS TotalPremium
    ,POMS.MonthlyEmployerRespAmt AS APTCAmt
	,COUNT(*)-1 AS DependentCount
FROM EMS.stage.TransactionControl TRCN WITH (NOLOCK) --subs + deps
	INNER JOIN EMS.stage.BatchControl BTCH WITH (NOLOCK) 
		ON BTCH.BatchID = TRCN.BatchID
		AND BTCH.EntityID = 5 --Individual Exchange
	INNER JOIN EMS.stage.PersonPerson PRPR WITH (NOLOCK)  --subs + deps
		ON PRPR.TransactionID = TRCN.TransactionID
	INNER JOIN EMS.stage.TransactionControl sTRCN WITH (NOLOCK) --subs only
		ON sTRCN.TransactionID = PRPR.PrimaryTransactionID
	
	INNER JOIN EMS.stage.PersonMaster PRMS_All WITH (NOLOCK)  --subs + deps
		ON PRMS_All.TransactionID = PRPR.TransactionID
	  

	INNER JOIN EMS.stage.PolicyMaster POMS WITH (NOLOCK) 
		ON POMS.TransactionID = PRPR.PrimaryTransactionID
	
	LEFT JOIN EMS.stage.TransactionMessage WPAY WITH (NOLOCK) 
		ON WPAY.TransactionID = PRPR.PrimaryTransactionID
		AND WPAY.MsgCodeID = 200 --Waiting for payment message code, means they are a new enrollment
	LEFT JOIN EMS.stage.TransactionCustom RNEW WITH (NOLOCK) 
		ON RNEW.TransactionID = PRPR.PrimaryTransactionID
		AND RNEW.Code = 'Renewal flag'
	

WHERE 
	ISNULL(WPAY.TransactionID, RNEW.TransactionID) IS NOT NULL --Need either a waiting for payment or a renewal transaction
	AND BTCH.EntityFileDate BETWEEN @vStartDate AND @vEndDate
	--and TRCN.TransactionID = PRPR.PrimaryTransactionID
GROUP BY   
	PRPR.PrimaryTransactionID
    ,case 
		when RNEW.Code IS NULL
			then 0
		else 1
	end
    ,POMS.MonthlyMemberRespAmt
    ,POMS.MonthlyEmployerRespAmt



END

GO


