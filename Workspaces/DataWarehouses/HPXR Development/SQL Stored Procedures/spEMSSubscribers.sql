USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spEMSSubscribers]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE [dbo].[spEMSSubscribers]
GO

/****** Object:  StoredProcedure [dbo].[spEMSSubscribers]    Script Date: 1/14/2016 12:50:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-10-28
-- Description:	Returns EMS Subscriber Data
-- Change Log
-- Date			User			Description of Change
-- 2016-10-28	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.spEMSSubscribers
*/
CREATE PROCEDURE [dbo].[spEMSSubscribers]
as
BEGIN

--INSERT INTO [HPXR_STAGE].stage.[EMS_STG_EXCHANGE_SUBSCRIBER_DIM]
SELECT
	case
		when POMS.SBSB_CK is not null
			then POMS.SBSB_ID + '00'
		else PE.ExternalID
	end as PersonID
    ,PRMS.NameFirst
    ,PRMS.NameMidInt
	,PRMS.NameLast
	,PRMS.NameTitle
	,PRAD_Physical.Address1 as PhysicalAddress1
	,PRAD_Physical.Address2 as PhysicalAddress2
	,PRAD_Physical.Address3 as PhysicalAddress3
	,PRAD_Physical.City as PhysicalCity
	,PRAD_Physical.County as PhysicalCounty
	,PRAD_Physical.StateCD as PhysicalState
	,PRAD_Physical.ZipCode as PhysicalZip
	,PRAD_Mailing.Address1 as MailingAddress1
	,PRAD_Mailing.Address2 as MailingAddress2
	,PRAD_Mailing.Address3 as MailingAddress3
	,PRAD_Mailing.City as MailingCity
	,PRAD_Mailing.County as MailingCounty
	,PRAD_Mailing.StateCD as MailingState
	,PRAD_Mailing.ZipCode as MailingZip
	,Email.ContactPortal as Email
	,PhoneHome.ContactPortal as Phone
	,PRMS.DateBirth as DateOfBirth
	,SSN.ExternalID as SSN
	
FROM EMS.stage.PersonPerson PRPR  --subs + deps
	
	INNER JOIN EMS.stage.PersonMaster PRMS  --subs only
		ON PRMS.TransactionID = PRPR.PrimaryTransactionID
	
	INNER JOIN EMS.[stage].[PersonEntity] PE --subs only
		on PRPR.PrimaryTransactionID = PE.TransactionID
		and PE.EntityID = '5'
	
	INNER JOIN EMS.stage.TransactionControl trans --subs only
		on PRPR.PrimaryTransactionID = trans.TransactionID

	INNER JOIN EMS.stage.PolicyMaster POMS WITH (NOLOCK) 
		ON POMS.TransactionID = PRPR.PrimaryTransactionID

	LEFT JOIN EMS.stage.PersonAddress PRAD_Physical  
		ON PRAD_Physical.TransactionID = PRPR.PrimaryTransactionID
        AND PRAD_Physical.AddressType = 'Physical'
	
	LEFT JOIN EMS.stage.PersonAddress PRAD_Mailing  
		ON PRAD_Mailing.TransactionID = PRPR.PrimaryTransactionID
        AND PRAD_Mailing.AddressType  = 'Mail'
	
	LEFT  JOIN  EMS.stage.PolicyEligibility    mPOEL  ON mPOEL.TransactionID   = PRPR.PrimaryTransactionID
		AND mPOEL.CSPD_CAT        = 'M'

	LEFT JOIN EMS.stage.TransactionMessage WPAY  
		ON WPAY.TransactionID    = PRPR.PrimaryTransactionID
        AND WPAY.MsgCodeID        = 200 --Waiting for payment message code, means they are a new enrollment
	
	LEFT JOIN EMS.stage.TransactionCustom RNEW  
		ON RNEW.TransactionID    = PRPR.PrimaryTransactionID
        AND RNEW.Code = 'Renewal flag'

	left JOIN EMS.stage.PersonEntity SSN 
		ON PRPR.PrimaryTransactionID = SSN.TransactionID
		AND SSN.EntityID = (SELECT EntityID FROM EMS.dbo.EntityMaster WHERE EntityAcronym = 'SSA')
	
	left join EMS.stage.PersonContact PhoneHome
		ON PRPR.PrimaryTransactionID  = PhoneHome.TransactionID
		and PhoneHome.ContactType = 'Home'
	
	left join EMS.stage.PersonContact PhoneMobile
		ON PRPR.PrimaryTransactionID = PhoneMobile.TransactionID
		and PhoneMobile.ContactType = 'Mobile'

	left join EMS.stage.PersonContact Email
		ON PRPR.PrimaryTransactionID  = Email.TransactionID
		and Email.ContactType = 'Email'

	
WHERE
	PRPR.TransactionID = PRPR.PrimaryTransactionID
	and
	ISNULL(WPAY.TransactionID, RNEW.TransactionID) IS NOT NULL --Need either a waiting for payment or a renewal transaction

order by
	PE.ExternalID


END

GO


