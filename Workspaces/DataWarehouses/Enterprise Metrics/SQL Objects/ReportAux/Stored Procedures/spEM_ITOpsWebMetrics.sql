USE [ReportAux]
GO

/****** Object:  StoredProcedure [dbo].[spEM_ITOpsWebMetrics]    Script Date: 7/15/2015 4:33:19 PM ******/
DROP PROCEDURE [dbo].[spEM_ITOpsWebMetrics]
GO

/****** Object:  StoredProcedure [dbo].[spEM_ITOpsWebMetrics]    Script Date: 7/15/2015 4:33:19 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



/***************************************************************************************************
 * Procedure       : spEM_ITOpsWebMetrics
 * Purpose         : Pulls Web metrics to be inserted into the Enterprise Metrics DW
 * Notes           : This sp should be deployed in ReportAux db
 * Created         : James Hanson, 7/18/2013
 *--------------------------------------------------------------------------------------------------
 * Modified     Author			Description
 *--------------------------------------------------------------------------------------------------
 * 2013-07-18	James Hanson	Original creation of sproc
 * 2013-07-22	James Hanson	Made some updates per Martin and Joels request.
 * 2013-07-25	James Hanson	Added an extra filter to the insert into @vMembersECSRaw, added c.ContactTypeKey = 1 to make sure emails weren't pulled (we want member ids)
 * 2013-08-19	James Hanson	Updated code to fix date range checks that could have issues with end-of-month dates (provided by Joel vs Hennessy)
 * 2014-05-28	James Hanson	Deployed updates from Joel Vs Hennessey:
								The ePay count is for all members, but the denominator was only for members with InTouch accounts.  ePay has lots of records for people who pay over the phone, and don�t have InTouch accounts.
								I�ve updated the Commercial and Medicare denominators in the attached file.  We also want to change both labels to from �registered members� to �all membership�.
 * 2015-07-27	James Hanson	Updates from Joel Vs Hennessey to include Medicaid metrics
 * 2018-04-16	James Hanson	Updates from Joel Sturgil to convert all noen % measures to % measures

 ********************************************************************************************************/

 --exec spEM_ITOpsWebMetrics

CREATE PROCEDURE [dbo].[spEM_ITOpsWebMetrics]
AS
BEGIN

	declare @enddate datetime

	set @enddate = getdate()

	set nocount on


	
declare @vMembersAspNet table (CreateDate date, LastLoginDate date, FirstName varchar(50), LastName varchar(50), MEM_DERIVED_ID char(12), Individual bit, LineOfBusiness char(1))
declare @vMembersHPXR table (MEM_DERIVED_ID char(12), Individual bit, LineOfBusiness char(1))
declare @vMembersECSOptEmail  table (MEM_DERIVED_ID char(12), MessageTypeCode varchar(20), Individual bit, LineOfBusiness char(1))
declare @vMembersECSHaveEmail table (MEM_DERIVED_ID char(12), Individual bit, LineOfBusiness char(1))
declare @vMembersAspNetECSHaveEmail table (MEM_DERIVED_ID char(12), Individual bit, LineOfBusiness char(1))
declare @vMembersECSRaw table (MEM_DERIVED_ID char(12))
declare @vMembersEPay table (MEM_DERIVED_ID char(12), IsRecurring bit, IsCard bit, LineOfBusiness char(1))
declare @vMembersEFT table (MEM_DERIVED_ID char(12), LineOfBusiness char(1))

declare @vTotalAspNetMemberCount int
declare @vTotalAspNetPSA int
declare @vTotalAspNetIndividualCommercial int
declare @vTotalAspNetGroupCommercial int
declare @vTotalAspNetMedicareIndividual int
declare @vTotalAspNetMedicareGroup int
declare @vTotalAspNetMedicaid int

declare @vTotalHPXRMemberCount int
declare @vTotalHPXRPSA int
declare @vTotalHPXRIndividualCommercial int
declare @vTotalHPXRGroupCommercial int
declare @vTotalHPXRMedicareIndividual int
declare @vTotalHPXRMedicareGroup int
declare @vTotalHPXRMedicaid int

declare @vTotalAspNetHPXRMemberCount int
declare @vTotalAspNetHPXRPSA int
declare @vTotalAspNetHPXRIndividualCommercial int
declare @vTotalAspNetHPXRGroupCommercial int
declare @vTotalAspNetHPXRMedicareIndividual int
declare @vTotalAspNetHPXRMedicareGroup int
declare @vTotalAspNetHPXRMedicaid int

declare @vTotalECSEOBMemberCount int
declare @vTotalECSEOBPSA int
declare @vTotalECSEOBIndividualCommercial int
declare @vTotalECSEOBGroupCommercial int
declare @vTotalECSEOBMedicareIndividual int
declare @vTotalECSEOBMedicareGroup int
declare @vTotalECSEOBMedicaid int

declare @vTotalECSBILLMemberCount int
declare @vTotalECSBILLIndividualCommercial int
declare @vTotalECSBILLMedicareIndividual int

declare @vTotalECSEmailMemberCount int
declare @vTotalECSEmailPSA int
declare @vTotalECSEmailIndividualCommercial int
declare @vTotalECSEmailGroupCommercial int
declare @vTotalECSEmailMedicareIndividual int
declare @vTotalECSEmailMedicareGroup int
declare @vTotalECSEmailMedicaid int

declare @vTotalAspNetECSEmailMemberCount int
declare @vTotalAspNetECSEmailPSA int
declare @vTotalAspNetECSEmailIndividualCommercial int
declare @vTotalAspNetECSEmailGroupCommercial int
declare @vTotalAspNetECSEmailMedicareIndividual int
declare @vTotalAspNetECSEmailMedicareGroup int
declare @vTotalAspNetECSEmailMedicaid int

declare @vTotalVisitedLastMonth int
declare @vTotalVisitedLastSixMonths int
declare @vTotalVisitedLastYear int
declare @vTotalVisitedLastEighteenMonths int
declare @vTotalVisitedLastTwoYears int
declare @vTotalVisitedLastThreeYears int
declare @vTotalVisitedLastFourYears int
declare @vTotalVisitedLastFiveYears int

declare @vTotalVisitedIndividualCommercialLastMonth int
declare @vTotalVisitedIndividualCommercialLastSixMonths int
declare @vTotalVisitedIndividualCommercialLastYear int
declare @vTotalVisitedIndividualCommercialLastEighteenMonths int
declare @vTotalVisitedIndividualCommercialLastTwoYears int
declare @vTotalVisitedIndividualCommercialLastThreeYears int
declare @vTotalVisitedIndividualCommercialLastFourYears int
declare @vTotalVisitedIndividualCommercialLastFiveYears int

declare @vTotalVisitedGroupCommercialLastMonth int
declare @vTotalVisitedGroupCommercialLastSixMonths int
declare @vTotalVisitedGroupCommercialLastYear int
declare @vTotalVisitedGroupCommercialLastEighteenMonths int
declare @vTotalVisitedGroupCommercialLastTwoYears int
declare @vTotalVisitedGroupCommercialLastThreeYears int
declare @vTotalVisitedGroupCommercialLastFourYears int
declare @vTotalVisitedGroupCommercialLastFiveYears int

declare @vTotalVisitedGroupMedicareLastMonth int
declare @vTotalVisitedGroupMedicareLastSixMonths int
declare @vTotalVisitedGroupMedicareLastYear int
declare @vTotalVisitedGroupMedicareLastEighteenMonths int
declare @vTotalVisitedGroupMedicareLastTwoYears int
declare @vTotalVisitedGroupMedicareLastThreeYears int
declare @vTotalVisitedGroupMedicareLastFourYears int
declare @vTotalVisitedGroupMedicareLastFiveYears int

declare @vTotalVisitedIndividualMedicareLastMonth int
declare @vTotalVisitedIndividualMedicareLastSixMonths int
declare @vTotalVisitedIndividualMedicareLastYear int
declare @vTotalVisitedIndividualMedicareLastEighteenMonths int
declare @vTotalVisitedIndividualMedicareLastTwoYears int
declare @vTotalVisitedIndividualMedicareLastThreeYears int
declare @vTotalVisitedIndividualMedicareLastFourYears int
declare @vTotalVisitedIndividualMedicareLastFiveYears int

declare @vTotalVisitedPSALastMonth int
declare @vTotalVisitedPSALastSixMonths int
declare @vTotalVisitedPSALastYear int
declare @vTotalVisitedPSALastEighteenMonths int
declare @vTotalVisitedPSALastTwoYears int
declare @vTotalVisitedPSALastThreeYears int
declare @vTotalVisitedPSALastFourYears int
declare @vTotalVisitedPSALastFiveYears int

declare @vTotalVisitedMedicaidLastMonth int
declare @vTotalVisitedMedicaidLastSixMonths int
declare @vTotalVisitedMedicaidLastYear int
declare @vTotalVisitedMedicaidLastEighteenMonths int
declare @vTotalVisitedMedicaidLastTwoYears int
declare @vTotalVisitedMedicaidLastThreeYears int
declare @vTotalVisitedMedicaidLastFourYears int
declare @vTotalVisitedMedicaidLastFiveYears int

declare @vTotalEPayMemberCount int
declare @vTotalEPayMemberCommercial int
declare @vTotalEPayMemberMedicare int
declare @vTotalEPayMemberCreditCard int
declare @vTotalEPayMemberECheck int
declare @vTotalEPayMemberRecurring int

declare @vTotalEFTMemberCount int
declare @vTotalEFTMemberCommercial int
declare @vTotalEFTMemberMedicare int


-- LOB, M = Medicare, C = Commercial, P = PSA, K = Medicaid

--get full aspnet members list for ITM
insert
	@vMembersAspNet
	(
	CreateDate,
	LastLoginDate,
	FirstName,
	LastName,
	MEM_DERIVED_ID,
	Individual,
	LineOfBusiness
	)
select
      CreateDate,
      LastLoginDate,
      FirstName,
      LastName,
      SUBSTRING(m.AdditionalField2, 1, 9) + '-' + SUBSTRING(m.AdditionalField2, 10, 2) as MEM_DERIVED_ID,
	  case
		when Healthplan like 'G%' then 0
		else 1 end,
	  case
		when Healthplan like '_A%' then 'M'
		when Healthplan like '_S%' then 'P'
		when Healthplan like 'NK%' then 'K'
		else 'C' end
  from ASPNet4.dbo.aspnet_Membership m with ( nolock )
  inner join ASPNet4.dbo.aspnet_Applications a with ( nolock )
  on
  m.ApplicationId = a.ApplicationId
    where
  ExternalId is not null
  and
  a.ApplicationName = 'intouch for members (itm)'

select @vTotalAspNetMemberCount = count(*) from	@vMembersAspNet
select @vTotalAspNetPSA = count(*) from	@vMembersAspNet where LineOfBusiness = 'P'
select @vTotalAspNetGroupCommercial = count(*) from	@vMembersAspNet where LineOfBusiness = 'C' and Individual = 0
select @vTotalAspNetIndividualCommercial = count(*) from @vMembersAspNet where LineOfBusiness = 'C' and Individual = 1
select @vTotalAspNetMedicareGroup = count(*) from @vMembersAspNet where LineOfBusiness = 'M' and Individual = 0
select @vTotalAspNetMedicareIndividual = count(*) from @vMembersAspNet where LineOfBusiness = 'M' and Individual = 1
select @vTotalAspNetMedicaid = count(*) from @vMembersAspNet where LineOfBusiness = 'K' and Individual = 1


--get of-age active member list from HPXR
/* Jody P.
ah, do you need to see if a member is active or not?  
you'd match up first to MEMBER_DIM via the sub ID and suffix and then join to ELIGIBILITY_FACT (EF) and ELIGIBILITY_DIM (ED) 
to see if they have an active current eligibility span (getdate() between EF.ELIG_DT_KEY and EF.REC_CNCL_DT_KEY (term date)).  
You have to either link to date dim to get the actual dates or convert getdate().  Also use ED.ELIG_IND = 'Y'.
*/
insert
	@vMembersHPXR
	(
	MEM_DERIVED_ID,
	Individual,
	LineOfBusiness
	)
select distinct
	md.MEM_DERIVED_ID,
	case
		when md.GRP_ID like 'G%' then 0
		else 1 end,
	case
		when md.GRP_ID like '_A%' then 'M'
		when md.GRP_ID like '_S%' then 'P'
		when md.GRP_ID like 'NK%' then 'K'
		else 'C' end
from
	HPXR.dbo.MEMBER_DIM md with ( nolock )
	inner join
	HPXR.dbo.ELIGIBILITY_FACT ef with ( nolock )
	on
	md.MEM_KEY = ef.MEM_KEY
	inner join
	HPXR.dbo.DATE_DIM dd with ( nolock )
	on
	ef.ELIG_DT_KEY = dd.DT_KEY
	inner join
	HPXR.dbo.DATE_DIM dd2 with ( nolock )
	on
	ef.REC_CNCL_DT_KEY = dd2.DT_KEY
	inner join
	HPXR.dbo.ELIGIBILITY_DIM ed with ( nolock )
	on
	ef.ELIG_KEY = ed.ELIG_KEY
where
	ed.ELIG_IND = 'Y'
	and
	(
		cast(getdate() as date) between dd.DATE_VALUE and dd2.DATE_VALUE
		or
		cast(getdate() as date) = dd.DATE_VALUE
		or
		cast(getdate() as date) = dd2.DATE_VALUE
	)
	and
	md.BIRTH_DT < DATEADD(YYYY, -15, getdate())


--get ECS email opt-in data for active members
insert
	@vMembersECSOptEmail
	(
	MEM_DERIVED_ID,
	MessageTypeCode,
	Individual,
	LineOfBusiness
	)
select distinct
	 cm.MemberID2,
	 v.MessageTypeCode,
	 hpxr.Individual,
	 hpxr.LineOfBusiness
from
	CustomerContact.dbo.ContactMember cm with ( nolock )
	inner join
		CustomerContact.dbo.vwOperationalMessageContactPaperPreference v with ( nolock )
		on cm.MemberID1 = v.EntityId
	inner join
		@vMembersHPXR hpxr
		on cm.MemberID2 COLLATE SQL_Latin1_General_CP1_CI_AS = hpxr.MEM_DERIVED_ID
where
	v.ReceivePaper = 0

--get all ECS emails
insert
	@vMembersECSRaw
	(
	MEM_DERIVED_ID
	)
select
	c.SourceSystemID
from
	CustomerContact.dbo.Contact c with ( nolock )
where
	c.ContactTypeKey = 1
	and
	c.Email is not null
	and
	c.Email <> ''
	and
	c.ContactKey not in (
		select
			cp.ContactKey
		from
			CustomerContact.dbo.ContactPreference cp with ( nolock )
		where
			cp.PreferenceTypeKey = 11
			and
			cp.UserValueBool = 1
		)
	and
	c.SourceSystemTypeKey = (select ss.SourceSystemTypeKey from CustomerContact.dbo.SourceSystemType ss where ss.SourceSystemTypeID = 'FACETS')
union
select
	c.SourceSystemID
from
	CustomerContact.dbo.Contact c with ( nolock )
	inner join
	CustomerContact.dbo.ContactPreference cp with ( nolock )
		on
		c.ContactKey = cp.ContactKey
where
	cp.UserValueText is not null
	and
	cp.PreferenceTypeKey = 2
	and
	c.ContactKey not in (
		select
			cp.ContactKey
		from
			CustomerContact.dbo.ContactPreference cp with ( nolock )
		where
			cp.PreferenceTypeKey = 11
			and
			cp.UserValueBool = 1
		)
	and
	c.SourceSystemTypeKey = (select ss.SourceSystemTypeKey from CustomerContact.dbo.SourceSystemType ss where ss.SourceSystemTypeID = 'FACETS')

--get ECS email density for active members
insert
	@vMembersECSHaveEmail
	(
	MEM_DERIVED_ID,
	Individual,
	LineOfBusiness
	)
select
	r.MEM_DERIVED_ID,
	hpxr.Individual,
	hpxr.LineOfBusiness
from 
	@vMembersECSRaw r
	inner join
	@vMembersHPXR hpxr
		on
		r.MEM_DERIVED_ID = hpxr.MEM_DERIVED_ID

--get ePay members
insert
	@vMembersEPay
	(
	MEM_DERIVED_ID,
	LineOfBusiness,
	IsCard,
	IsRecurring
	)
select distinct
	hpxr.MEM_DERIVED_ID,
	hpxr.LineOfBusiness,
	case t.PayTypeID
		when 1 then 1
		else 0
		end,
	t.SubscriptionInd		
from
	ePay.dbo.Token t with ( nolock )
	inner join
	ePay.dbo.WebUser w with ( nolock )
		on
		t.WebUserID = w.ID
	inner join
	@vMembersHPXR hpxr
		on
		w.ConsumerID + '-00' COLLATE SQL_Latin1_General_CP1_CI_AS = hpxr.MEM_DERIVED_ID
where
	t.ActiveInd = 1
	and
	(
		t.PayTypeID = 2
		or
		t.Expires > getdate()
	)
	and
	w.ConsumerType = 'Subscriber'

--get EFT
insert
	@vMembersEFT
	(
	MEM_DERIVED_ID,
	LineOfBusiness
	)
select
	hpxr.MEM_DERIVED_ID,
	hpxr.LineOfBusiness
from 
	FACETS.dbo.CMC_BLEP_ELEC_PYMT p with ( nolock )
	inner join
	FACETS.dbo.CMC_BLEI_ENTY_INFO i with ( nolock )
		on
		p.BLEI_CK = i.BLEI_CK
	inner join
	FACETS.dbo.CMC_SBSB_SUBSC s with ( nolock )
		on
		i.BLEI_BILL_LEVEL_CK = s.SBSB_CK
	inner join
	@vMembersHPXR hpxr
		on
		s.SBSB_ID + '-00' = hpxr.MEM_DERIVED_ID
where
	p.BLEP_TYPE_IND = 'B'
	and
	(
		cast(getdate() as date) between p.BLEP_EFF_DT and p.BLEP_TERM_DT
		or
		cast(getdate() as date) = p.BLEP_EFF_DT
		or
		cast(getdate() as date) = p.BLEP_TERM_DT
	)


--get ECS email density for active InTouch members
insert
	@vMembersAspNetECSHaveEmail
	(
	MEM_DERIVED_ID,
	Individual,
	LineOfBusiness
	)
select
	r.MEM_DERIVED_ID,
	hpxr.Individual,
	hpxr.LineOfBusiness
from 
	@vMembersECSRaw r
	inner join
	@vMembersHPXR hpxr
		on
		r.MEM_DERIVED_ID = hpxr.MEM_DERIVED_ID
	inner join
	@vMembersAspNet asp
		on
		r.MEM_DERIVED_ID = asp.MEM_DERIVED_ID



--totals
select @vTotalHPXRMemberCount = count(*) from @vMembersHPXR
--print 'Total HPXR active of-age members (all lines) = ' + cast(@vTotalHPXRMemberCount as varchar(50))

select @vTotalHPXRGroupCommercial = count(*) from @vMembersHPXR where LineOfBusiness = 'C' and Individual = 0
--print 'Total HPXR Commercial Group active of-age members = ' + cast(@vTotalHPXRGroupCommercial as varchar(50))

select @vTotalHPXRIndividualCommercial = count(*) from @vMembersHPXR where LineOfBusiness = 'C' and Individual = 1
--print 'Total HPXR Commercial Individual active of-age members = ' + cast(@vTotalHPXRIndividualCommercial as varchar(50))

select @vTotalHPXRMedicareGroup = count(*) from @vMembersHPXR where LineOfBusiness = 'M' and Individual = 0
--print 'Total HPXR Medicare Group active of-age members = ' + cast(@vTotalHPXRMedicareGroup as varchar(50))

select @vTotalHPXRMedicareIndividual = count(*) from @vMembersHPXR where LineOfBusiness = 'M' and Individual = 1
--print 'Total HPXR Medicare Individual active of-age members = ' + cast(@vTotalHPXRMedicareIndividual as varchar(50))

select @vTotalHPXRPSA = count(*) from @vMembersHPXR where LineOfBusiness = 'P'
--print 'Total HPXR PSA active of-age members = ' + cast(@vTotalHPXRPSA as varchar(50))

select @vTotalHPXRMedicaid = count(*) from @vMembersHPXR where LineOfBusiness = 'K'
--print 'Total HPXR Medicaid active of-age members = ' + cast(@vTotalHPXRMedicaid as varchar(50))

--resolve active ITM accounts
select @vTotalAspNetHPXRMemberCount = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID and hpxrM.Individual = aspM.Individual and hpxrM.LineOfBusiness = aspM.LineOfBusiness
--print 'Total active of-age ITM members (all lines) = ' + cast(@vTotalAspNetHPXRMemberCount as varchar(50))

select @vTotalAspNetHPXRGroupCommercial = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID and hpxrM.Individual = aspM.Individual and hpxrM.LineOfBusiness = aspM.LineOfBusiness
where aspM.Individual = 0 and aspM.LineOfBusiness = 'C'
--print 'Total Commercial Group active of-age ITM members = ' + cast(@vTotalAspNetHPXRGroupCommercial as varchar(50))

select @vTotalAspNetHPXRIndividualCommercial = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID and hpxrM.Individual = aspM.Individual and hpxrM.LineOfBusiness = aspM.LineOfBusiness
where aspM.Individual = 1 and aspM.LineOfBusiness = 'C'
--print 'Total Commercial Individual active of-age ITM members = ' + cast(@vTotalAspNetHPXRIndividualCommercial as varchar(50))

select @vTotalAspNetHPXRMedicareGroup = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID and hpxrM.Individual = aspM.Individual and hpxrM.LineOfBusiness = aspM.LineOfBusiness
where aspM.Individual = 0 and aspM.LineOfBusiness = 'M'
--print 'Total Medicare Group active of-age ITM members = ' + cast(@vTotalAspNetHPXRMedicareGroup as varchar(50))

select @vTotalAspNetHPXRMedicareIndividual = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID and hpxrM.Individual = aspM.Individual and hpxrM.LineOfBusiness = aspM.LineOfBusiness
where aspM.Individual = 1 and aspM.LineOfBusiness = 'M'
--print 'Total Medicare Individual active of-age ITM members = ' + cast(@vTotalAspNetHPXRMedicareIndividual as varchar(50))

select @vTotalAspNetHPXRPSA = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID and hpxrM.Individual = aspM.Individual and hpxrM.LineOfBusiness = aspM.LineOfBusiness
where aspM.LineOfBusiness = 'P'
--print 'Total PSA active of-age ITM members = ' + cast(@vTotalAspNetHPXRPSA as varchar(50))

select @vTotalAspNetHPXRMedicaid = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID and hpxrM.Individual = aspM.Individual and hpxrM.LineOfBusiness = aspM.LineOfBusiness
where aspM.LineOfBusiness = 'K'
--print 'Total Medicaid active of-age ITM members = ' + cast(@vTotalAspNetHPXRMedicaid as varchar(50))


--ECS EOB
select @vTotalECSEOBMemberCount = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'EOB'
--print 'Total ECS EOB active of-age members (all lines) = ' + cast(@vTotalECSEOBMemberCount as varchar(50))

select @vTotalECSEOBGroupCommercial = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'EOB' and LineOfBusiness = 'C' and Individual = 0
--print 'Total ECS EOB Commercial Group active of-age members = ' + cast(@vTotalECSEOBGroupCommercial as varchar(50))

select @vTotalECSEOBIndividualCommercial = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'EOB' and LineOfBusiness = 'C' and Individual = 1
--print 'Total ECS EOB Commercial Individual active of-age members = ' + cast(@vTotalECSEOBIndividualCommercial as varchar(50))

select @vTotalECSEOBMedicareGroup = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'EOB' and LineOfBusiness = 'M' and Individual = 0
--print 'Total ECS EOB Medicare Group active of-age members = ' + cast(@vTotalECSEOBMedicareGroup as varchar(50))

select @vTotalECSEOBMedicareIndividual = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'EOB' and LineOfBusiness = 'M' and Individual = 1
--print 'Total ECS EOB Medicare Individual active of-age members = ' + cast(@vTotalECSEOBMedicareIndividual as varchar(50))

select @vTotalECSEOBPSA = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'EOB' and LineOfBusiness = 'P'
--print 'Total ECS EOB PSA active of-age members = ' + cast(@vTotalECSEOBPSA as varchar(50))

select @vTotalECSEOBMedicaid = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'EOB' and LineOfBusiness = 'K'
--print 'Total ECS EOB Medicaid active of-age members = ' + cast(@vTotalECSEOBMedicaid as varchar(50))


--ECS Billing Statements
select @vTotalECSBILLMemberCount = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'BILL_STMT' and Individual = 1 and LineOfBusiness in ('C', 'M')
--print 'Total ECS BILL active of-age members (Individuals) = ' + cast(@vTotalECSBILLMemberCount as varchar(50))

select @vTotalECSBILLIndividualCommercial = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'BILL_STMT' and LineOfBusiness = 'C' and Individual = 1
--print 'Total ECS BILL Commercial Individual active of-age members = ' + cast(@vTotalECSBILLIndividualCommercial as varchar(50))

select @vTotalECSBILLMedicareIndividual = count(*) from @vMembersECSOptEmail  where MessageTypeCode = 'BILL_STMT' and LineOfBusiness = 'M' and Individual = 1
--print 'Total ECS BILL Medicare Individual active of-age members = ' + cast(@vTotalECSBILLMedicareIndividual as varchar(50))


--ECS has an email for active member
select @vTotalECSEmailMemberCount = count(*) from @vMembersECSHaveEmail
--print 'Total ECS Email present for active of-age members (all lines) = ' + cast(@vTotalECSEmailMemberCount as varchar(50))

select @vTotalECSEmailGroupCommercial = count(*) from @vMembersECSHaveEmail where LineOfBusiness = 'C' and Individual = 0
--print 'Total ECS Email present for Commercial Group active of-age members = ' + cast(@vTotalECSEmailGroupCommercial as varchar(50))

select @vTotalECSEmailIndividualCommercial = count(*) from @vMembersECSHaveEmail where LineOfBusiness = 'C' and Individual = 1
--print 'Total ECS Email present for Commercial Individual active of-age members = ' + cast(@vTotalECSEmailIndividualCommercial as varchar(50))

select @vTotalECSEmailMedicareGroup = count(*) from @vMembersECSHaveEmail where LineOfBusiness = 'M' and Individual = 0
--print 'Total ECS Email present for Medicare Group active of-age members = ' + cast(@vTotalECSEmailMedicareGroup as varchar(50))

select @vTotalECSEmailMedicareIndividual = count(*) from @vMembersECSHaveEmail where LineOfBusiness = 'M' and Individual = 1
--print 'Total ECS Email present for Medicare Individual active of-age members = ' + cast(@vTotalECSEmailMedicareIndividual as varchar(50))

select @vTotalECSEmailPSA = count(*) from @vMembersECSHaveEmail where LineOfBusiness = 'P'
--print 'Total ECS Email present for PSA active of-age members = ' + cast(@vTotalECSEmailPSA as varchar(50))

select @vTotalECSEmailMedicaid = count(*) from @vMembersECSHaveEmail where LineOfBusiness = 'K'
--print 'Total ECS Email present for Medicaid active of-age members = ' + cast(@vTotalECSEmailMedicaid as varchar(50))

--Last visited period, all lines
select @vTotalVisitedLastMonth = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate > DATEADD(MM, -1, GETDATE())
--print 'Total active of-age ITM members last visiting at least once in last month = ' + cast(@vTotalVisitedLastMonth as varchar(50))

select @vTotalVisitedLastSixMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -6, GETDATE()) and DATEADD(MM, -1, GETDATE())
--print 'Total active of-age ITM members last visiting at least once one-to-six months ago = ' + cast(@vTotalVisitedLastSixMonths as varchar(50))

select @vTotalVisitedLastYear = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -12, GETDATE()) and DATEADD(MM, -6, GETDATE())
--print 'Total active of-age ITM members last visiting at least once six-to-twelve months ago = ' + cast(@vTotalVisitedLastYear as varchar(50))

select @vTotalVisitedLastEighteenMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate  between DATEADD(MM, -18, GETDATE()) and DATEADD(MM, -12, GETDATE())
--print 'Total active of-age ITM members last visiting at least once twelve-to-eighteen months ago = ' + cast(@vTotalVisitedLastEighteenMonths as varchar(50))

select @vTotalVisitedLastTwoYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -2, GETDATE()) and DATEADD(MM, -18, GETDATE())
--print 'Total active of-age ITM members last visiting at least once 18-to-24 months ago = ' + cast(@vTotalVisitedLastTwoYears as varchar(50))

select @vTotalVisitedLastThreeYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -3, GETDATE()) and DATEADD(YYYY, -2, GETDATE())
--print 'Total active of-age ITM members last visiting at least once two-to-three years ago = ' + cast(@vTotalVisitedLastThreeYears as varchar(50))

select @vTotalVisitedLastFourYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -4, GETDATE()) and DATEADD(YYYY, -3, GETDATE())
--print 'Total active of-age ITM members last visiting at least once three-to-four years ago = ' + cast(@vTotalVisitedLastFourYears as varchar(50))

select @vTotalVisitedLastFiveYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -5, GETDATE()) and DATEADD(YYYY, -4, GETDATE())
--print 'Total active of-age ITM members last visiting at least once four-to-five years ago = ' + cast(@vTotalVisitedLastFiveYears as varchar(50))

--Last visited period, individual commercial
select @vTotalVisitedIndividualCommercialLastMonth = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate > DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 1
--print 'Total active individual commercial of-age ITM members last visiting at least once in last month = ' + cast(@vTotalVisitedIndividualCommercialLastMonth as varchar(50))

select @vTotalVisitedIndividualCommercialLastSixMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -6, GETDATE()) and DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 1
--print 'Total active individual commercial of-age ITM members last visiting at least once one-to-six months ago = ' + cast(@vTotalVisitedIndividualCommercialLastSixMonths as varchar(50))

select @vTotalVisitedIndividualCommercialLastYear = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -12, GETDATE()) and DATEADD(MM, -6, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 1
--print 'Total active individual commercial of-age ITM members last visiting at least once six-to-twelve months ago = ' + cast(@vTotalVisitedIndividualCommercialLastYear as varchar(50))

select @vTotalVisitedIndividualCommercialLastEighteenMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate  between DATEADD(MM, -18, GETDATE()) and DATEADD(MM, -12, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 1
--print 'Total active individual commercial of-age ITM members last visiting at least once twelve-to-eighteen months ago = ' + cast(@vTotalVisitedIndividualCommercialLastEighteenMonths as varchar(50))

select @vTotalVisitedIndividualCommercialLastTwoYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -2, GETDATE()) and DATEADD(MM, -18, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 1
--print 'Total active individual commercial of-age ITM members last visiting at least once 18-to-24 months ago = ' + cast(@vTotalVisitedIndividualCommercialLastTwoYears as varchar(50))

select @vTotalVisitedIndividualCommercialLastThreeYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -3, GETDATE()) and DATEADD(YYYY, -2, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 1
--print 'Total active individual commercial of-age ITM members last visiting at least once two-to-three years ago = ' + cast(@vTotalVisitedIndividualCommercialLastThreeYears as varchar(50))

select @vTotalVisitedIndividualCommercialLastFourYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -4, GETDATE()) and DATEADD(YYYY, -3, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 1
--print 'Total active individual commercial of-age ITM members last visiting at least once three-to-four years ago = ' + cast(@vTotalVisitedIndividualCommercialLastFourYears as varchar(50))

select @vTotalVisitedIndividualCommercialLastFiveYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -5, GETDATE()) and DATEADD(YYYY, -4, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 1
--print 'Total active individual commercial of-age ITM members last visiting at least once four-to-five years ago = ' + cast(@vTotalVisitedIndividualCommercialLastFiveYears as varchar(50))

--Last visited period, Group Commercial
select @vTotalVisitedGroupCommercialLastMonth = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate > DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 0
--print 'Total active Group Commercial of-age ITM members last visiting at least once in last month = ' + cast(@vTotalVisitedGroupCommercialLastMonth as varchar(50))

select @vTotalVisitedGroupCommercialLastSixMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -6, GETDATE()) and DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 0
--print 'Total active Group Commercial of-age ITM members last visiting at least once one-to-six months ago = ' + cast(@vTotalVisitedGroupCommercialLastSixMonths as varchar(50))

select @vTotalVisitedGroupCommercialLastYear = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -12, GETDATE()) and DATEADD(MM, -6, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 0
--print 'Total active Group Commercial of-age ITM members last visiting at least once six-to-twelve months ago = ' + cast(@vTotalVisitedGroupCommercialLastYear as varchar(50))

select @vTotalVisitedGroupCommercialLastEighteenMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate  between DATEADD(MM, -18, GETDATE()) and DATEADD(MM, -12, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 0
--print 'Total active Group Commercial of-age ITM members last visiting at least once twelve-to-eighteen months ago = ' + cast(@vTotalVisitedGroupCommercialLastEighteenMonths as varchar(50))

select @vTotalVisitedGroupCommercialLastTwoYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -2, GETDATE()) and DATEADD(MM, -18, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 0
--print 'Total active Group Commercial of-age ITM members last visiting at least once 18-to-24 months ago = ' + cast(@vTotalVisitedGroupCommercialLastTwoYears as varchar(50))

select @vTotalVisitedGroupCommercialLastThreeYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -3, GETDATE()) and DATEADD(YYYY, -2, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 0
--print 'Total active Group Commercial of-age ITM members last visiting at least once two-to-three years ago = ' + cast(@vTotalVisitedGroupCommercialLastThreeYears as varchar(50))

select @vTotalVisitedGroupCommercialLastFourYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -4, GETDATE()) and DATEADD(YYYY, -3, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 0
--print 'Total active Group Commercial of-age ITM members last visiting at least once three-to-four years ago = ' + cast(@vTotalVisitedGroupCommercialLastFourYears as varchar(50))

select @vTotalVisitedGroupCommercialLastFiveYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -5, GETDATE()) and DATEADD(YYYY, -4, GETDATE()) and aspM.LineOfBusiness = 'C' and aspM.Individual = 0
--print 'Total active Group Commercial of-age ITM members last visiting at least once four-to-five years ago = ' + cast(@vTotalVisitedGroupCommercialLastFiveYears as varchar(50))

--Last visited period, Group Medicare
select @vTotalVisitedGroupMedicareLastMonth = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate > DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 0
--print 'Total active Group Medicare of-age ITM members last visiting at least once in last month = ' + cast(@vTotalVisitedGroupMedicareLastMonth as varchar(50))

select @vTotalVisitedGroupMedicareLastSixMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -6, GETDATE()) and DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 0
--print 'Total active Group Medicare of-age ITM members last visiting at least once one-to-six months ago = ' + cast(@vTotalVisitedGroupMedicareLastSixMonths as varchar(50))

select @vTotalVisitedGroupMedicareLastYear = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -12, GETDATE()) and DATEADD(MM, -6, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 0
--print 'Total active Group Medicare of-age ITM members last visiting at least once six-to-twelve months ago = ' + cast(@vTotalVisitedGroupMedicareLastYear as varchar(50))

select @vTotalVisitedGroupMedicareLastEighteenMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate  between DATEADD(MM, -18, GETDATE()) and DATEADD(MM, -12, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 0
--print 'Total active Group Medicare of-age ITM members last visiting at least once twelve-to-eighteen months ago = ' + cast(@vTotalVisitedGroupMedicareLastEighteenMonths as varchar(50))

select @vTotalVisitedGroupMedicareLastTwoYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -2, GETDATE()) and DATEADD(MM, -18, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 0
--print 'Total active Group Medicare of-age ITM members last visiting at least once 18-to-24 months ago = ' + cast(@vTotalVisitedGroupMedicareLastTwoYears as varchar(50))

select @vTotalVisitedGroupMedicareLastThreeYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -3, GETDATE()) and DATEADD(YYYY, -2, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 0
--print 'Total active Group Medicare of-age ITM members last visiting at least once two-to-three years ago = ' + cast(@vTotalVisitedGroupMedicareLastThreeYears as varchar(50))

select @vTotalVisitedGroupMedicareLastFourYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -4, GETDATE()) and DATEADD(YYYY, -3, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 0
--print 'Total active Group Medicare of-age ITM members last visiting at least once three-to-four years ago = ' + cast(@vTotalVisitedGroupMedicareLastFourYears as varchar(50))

select @vTotalVisitedGroupMedicareLastFiveYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -5, GETDATE()) and DATEADD(YYYY, -4, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 0
--print 'Total active Group Medicare of-age ITM members last visiting at least once four-to-five years ago = ' + cast(@vTotalVisitedGroupMedicareLastFiveYears as varchar(50))

--Last visited period, Individual Medicare
select @vTotalVisitedIndividualMedicareLastMonth = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate > DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 1
--print 'Total active Individual Medicare of-age ITM members last visiting at least once in last month = ' + cast(@vTotalVisitedIndividualMedicareLastMonth as varchar(50))

select @vTotalVisitedIndividualMedicareLastSixMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -6, GETDATE()) and DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 1
--print 'Total active Individual Medicare of-age ITM members last visiting at least once one-to-six months ago = ' + cast(@vTotalVisitedIndividualMedicareLastSixMonths as varchar(50))

select @vTotalVisitedIndividualMedicareLastYear = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -12, GETDATE()) and DATEADD(MM, -6, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 1
--print 'Total active Individual Medicare of-age ITM members last visiting at least once six-to-twelve months ago = ' + cast(@vTotalVisitedIndividualMedicareLastYear as varchar(50))

select @vTotalVisitedIndividualMedicareLastEighteenMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate  between DATEADD(MM, -18, GETDATE()) and DATEADD(MM, -12, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 1
--print 'Total active Individual Medicare of-age ITM members last visiting at least once twelve-to-eighteen months ago = ' + cast(@vTotalVisitedIndividualMedicareLastEighteenMonths as varchar(50))

select @vTotalVisitedIndividualMedicareLastTwoYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -2, GETDATE()) and DATEADD(MM, -18, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 1
--print 'Total active Individual Medicare of-age ITM members last visiting at least once 18-to-24 months ago = ' + cast(@vTotalVisitedIndividualMedicareLastTwoYears as varchar(50))

select @vTotalVisitedIndividualMedicareLastThreeYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -3, GETDATE()) and DATEADD(YYYY, -2, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 1
--print 'Total active Individual Medicare of-age ITM members last visiting at least once two-to-three years ago = ' + cast(@vTotalVisitedIndividualMedicareLastThreeYears as varchar(50))

select @vTotalVisitedIndividualMedicareLastFourYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -4, GETDATE()) and DATEADD(YYYY, -3, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 1
--print 'Total active Individual Medicare of-age ITM members last visiting at least once three-to-four years ago = ' + cast(@vTotalVisitedIndividualMedicareLastFourYears as varchar(50))

select @vTotalVisitedIndividualMedicareLastFiveYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -5, GETDATE()) and DATEADD(YYYY, -4, GETDATE()) and aspM.LineOfBusiness = 'M' and aspM.Individual = 1
--print 'Total active Individual Medicare of-age ITM members last visiting at least once four-to-five years ago = ' + cast(@vTotalVisitedIndividualMedicareLastFiveYears as varchar(50))

--Last visited period, PSA
select @vTotalVisitedPSALastMonth = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate > DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'P' 
--print 'Total active PSA of-age ITM members last visiting at least once in last month = ' + cast(@vTotalVisitedPSALastMonth as varchar(50))

select @vTotalVisitedPSALastSixMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -6, GETDATE()) and DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'P' 
--print 'Total active PSA of-age ITM members last visiting at least once one-to-six months ago = ' + cast(@vTotalVisitedPSALastSixMonths as varchar(50))

select @vTotalVisitedPSALastYear = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -12, GETDATE()) and DATEADD(MM, -6, GETDATE()) and aspM.LineOfBusiness = 'P' 
--print 'Total active PSA of-age ITM members last visiting at least once six-to-twelve months ago = ' + cast(@vTotalVisitedPSALastYear as varchar(50))

select @vTotalVisitedPSALastEighteenMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate  between DATEADD(MM, -18, GETDATE()) and DATEADD(MM, -12, GETDATE()) and aspM.LineOfBusiness = 'P' 
--print 'Total active PSA of-age ITM members last visiting at least once twelve-to-eighteen months ago = ' + cast(@vTotalVisitedPSALastEighteenMonths as varchar(50))

select @vTotalVisitedPSALastTwoYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -2, GETDATE()) and DATEADD(MM, -18, GETDATE()) and aspM.LineOfBusiness = 'P' 
--print 'Total active PSA of-age ITM members last visiting at least once 18-to-24 months ago = ' + cast(@vTotalVisitedPSALastTwoYears as varchar(50))

select @vTotalVisitedPSALastThreeYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -3, GETDATE()) and DATEADD(YYYY, -2, GETDATE()) and aspM.LineOfBusiness = 'P' 
--print 'Total active PSA of-age ITM members last visiting at least once two-to-three years ago = ' + cast(@vTotalVisitedPSALastThreeYears as varchar(50))

select @vTotalVisitedPSALastFourYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -4, GETDATE()) and DATEADD(YYYY, -3, GETDATE()) and aspM.LineOfBusiness = 'P' 
--print 'Total active PSA of-age ITM members last visiting at least once three-to-four years ago = ' + cast(@vTotalVisitedPSALastFourYears as varchar(50))

select @vTotalVisitedPSALastFiveYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -5, GETDATE()) and DATEADD(YYYY, -4, GETDATE()) and aspM.LineOfBusiness = 'P' 
--print 'Total active PSA of-age ITM members last visiting at least once four-to-five years ago = ' + cast(@vTotalVisitedPSALastFiveYears as varchar(50))

--Last visited period, Medicaid
select @vTotalVisitedMedicaidLastMonth = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate > DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'K' 
--print 'Total active Medicaid of-age ITM members last visiting at least once in last month = ' + cast(@vTotalVisitedMedicaidLastMonth as varchar(50))

select @vTotalVisitedMedicaidLastSixMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -6, GETDATE()) and DATEADD(MM, -1, GETDATE()) and aspM.LineOfBusiness = 'K' 
--print 'Total active Medicaid of-age ITM members last visiting at least once one-to-six months ago = ' + cast(@vTotalVisitedMedicaidLastSixMonths as varchar(50))

select @vTotalVisitedMedicaidLastYear = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(MM, -12, GETDATE()) and DATEADD(MM, -6, GETDATE()) and aspM.LineOfBusiness = 'K' 
--print 'Total active Medicaid of-age ITM members last visiting at least once six-to-twelve months ago = ' + cast(@vTotalVisitedMedicaidLastYear as varchar(50))

select @vTotalVisitedMedicaidLastEighteenMonths = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate  between DATEADD(MM, -18, GETDATE()) and DATEADD(MM, -12, GETDATE()) and aspM.LineOfBusiness = 'K' 
--print 'Total active Medicaid of-age ITM members last visiting at least once twelve-to-eighteen months ago = ' + cast(@vTotalVisitedMedicaidLastEighteenMonths as varchar(50))

select @vTotalVisitedMedicaidLastTwoYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -2, GETDATE()) and DATEADD(MM, -18, GETDATE()) and aspM.LineOfBusiness = 'K' 
--print 'Total active Medicaid of-age ITM members last visiting at least once 18-to-24 months ago = ' + cast(@vTotalVisitedMedicaidLastTwoYears as varchar(50))

select @vTotalVisitedMedicaidLastThreeYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -3, GETDATE()) and DATEADD(YYYY, -2, GETDATE()) and aspM.LineOfBusiness = 'K' 
--print 'Total active Medicaid of-age ITM members last visiting at least once two-to-three years ago = ' + cast(@vTotalVisitedMedicaidLastThreeYears as varchar(50))

select @vTotalVisitedMedicaidLastFourYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -4, GETDATE()) and DATEADD(YYYY, -3, GETDATE()) and aspM.LineOfBusiness = 'K' 
--print 'Total active Medicaid of-age ITM members last visiting at least once three-to-four years ago = ' + cast(@vTotalVisitedMedicaidLastFourYears as varchar(50))

select @vTotalVisitedMedicaidLastFiveYears = count(*)
from @vMembersAspNet aspM inner join @vMembersHPXR hpxrM on aspM.MEM_DERIVED_ID = hpxrM.MEM_DERIVED_ID
where aspM.LastLoginDate between DATEADD(YYYY, -5, GETDATE()) and DATEADD(YYYY, -4, GETDATE()) and aspM.LineOfBusiness = 'K' 
--print 'Total active Medicaid of-age ITM members last visiting at least once four-to-five years ago = ' + cast(@vTotalVisitedMedicaidLastFiveYears as varchar(50))

--ePay
select @vTotalEPayMemberCount = count(*) from @vMembersEPay
--print 'Total active ePay accounts ' + cast(@vTotalEPayMemberCount as varchar(50))

select @vTotalEPayMemberCreditCard = count(*) from @vMembersEPay where IsCard = 1
--print 'Total active ePay credit cards ' + cast(@vTotalEPayMemberCreditCard as varchar(50))

select @vTotalEPayMemberECheck = count(*) from @vMembersEPay where IsCard = 0
--print 'Total active ePay eCheck ' + cast(@vTotalEPayMemberECheck as varchar(50))

select @vTotalEPayMemberCommercial = count(*) from @vMembersEPay where LineOfBusiness = 'C'
--print 'Total active Commercial members ' + cast(@vTotalEPayMemberCommercial as varchar(50))

select @vTotalEPayMemberMedicare = count(*) from @vMembersEPay where LineOfBusiness = 'M'
--print 'Total active Medicare members ' + cast(@vTotalEPayMemberMedicare as varchar(50))

select @vTotalEPayMemberRecurring = count(*) from @vMembersEPay where IsRecurring = 1
--print 'Total active Auto-Pay members ' + cast(@vTotalEPayMemberRecurring as varchar(50))

--EFT
select @vTotalEFTMemberCount = count(*) from @vMembersEFT
--print 'Total active EFT member accounts ' + cast(@vTotalEFTMemberCount as varchar(50))

select @vTotalEFTMemberCommercial = count(*) from @vMembersEFT where LineOfBusiness = 'C'
--print 'Total active EFT commercial member accounts ' + cast(@vTotalEFTMemberCommercial as varchar(50))

select @vTotalEFTMemberMedicare = count(*) from @vMembersEFT where LineOfBusiness = 'M'
--print 'Total active EFT Medicare member accounts ' + cast(@vTotalEFTMemberMedicare as varchar(50))


--ECS has an email for active InTouch member
select @vTotalAspNetECSEmailMemberCount = count(*) from @vMembersAspNetECSHaveEmail
--print 'Total AspNet ECS Email present for active of-age members (all lines) = ' + cast(@vTotalAspNetECSEmailMemberCount as varchar(50))

select @vTotalAspNetECSEmailGroupCommercial = count(*) from @vMembersAspNetECSHaveEmail where LineOfBusiness = 'C' and Individual = 0
--print 'Total AspNet ECS Email present for Commercial Group active of-age members = ' + cast(@vTotalAspNetECSEmailGroupCommercial as varchar(50))

select @vTotalAspNetECSEmailIndividualCommercial = count(*) from @vMembersAspNetECSHaveEmail where LineOfBusiness = 'C' and Individual = 1
--print 'Total AspNet ECS Email present for Commercial Individual active of-age members = ' + cast(@vTotalAspNetECSEmailIndividualCommercial as varchar(50))

select @vTotalAspNetECSEmailMedicareGroup = count(*) from @vMembersAspNetECSHaveEmail where LineOfBusiness = 'M' and Individual = 0
--print 'Total AspNet ECS Email present for Medicare Group active of-age members = ' + cast(@vTotalAspNetECSEmailMedicareGroup as varchar(50))

select @vTotalAspNetECSEmailMedicareIndividual = count(*) from @vMembersAspNetECSHaveEmail where LineOfBusiness = 'M' and Individual = 1
--print 'Total AspNet ECS Email present for Medicare Individual active of-age members = ' + cast(@vTotalAspNetECSEmailMedicareIndividual as varchar(50))

select @vTotalAspNetECSEmailPSA = count(*) from @vMembersAspNetECSHaveEmail where LineOfBusiness = 'P'
--print 'Total AspNet ECS Email present for PSA active of-age members = ' + cast(@vTotalAspNetECSEmailPSA as varchar(50))

select @vTotalAspNetECSEmailMedicaid = count(*) from @vMembersAspNetECSHaveEmail where LineOfBusiness = 'K'
--print 'Total AspNet ECS Email present for Medicaid active of-age members = ' + cast(@vTotalAspNetECSEmailMedicaid as varchar(50))


--summary
--print '------------------------------------'
--print ''
--print ''
--print 'Percent of qualifying members (all lines) enrolled w/InTouch = ' + 
		--cast(cast((cast(@vTotalAspNetHPXRMemberCount as decimal) / cast(@vTotalHPXRMemberCount as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying members (all lines) using paperless EOB = ' + 
		--cast(cast((cast(@vTotalECSEOBMemberCount as decimal) / cast(@vTotalHPXRMemberCount as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying members (all lines) with email address = ' + 
		--cast(cast((cast(@vTotalECSEmailMemberCount as decimal) / cast(@vTotalHPXRMemberCount as decimal)) * 100 as int) as varchar(50)) + '%'

--print ''
--print 'Percent of qualifying Commercial Group members enrolled w/InTouch = ' + 
		--cast(cast((cast(@vTotalAspNetHPXRGroupCommercial as decimal) / cast(@vTotalHPXRGroupCommercial as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Commercial Group members using paperless EOB = ' + 
		--cast(cast((cast(@vTotalECSEOBGroupCommercial as decimal) / cast(@vTotalHPXRGroupCommercial as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Commercial Group members with email address = ' + 
		--cast(cast((cast(@vTotalECSEmailGroupCommercial as decimal) / cast(@vTotalHPXRGroupCommercial as decimal)) * 100 as int) as varchar(50)) + '%'

--print ''
--print 'Percent of qualifying Commercial Individual members enrolled w/InTouch = ' + 
		--cast(cast((cast(@vTotalAspNetHPXRIndividualCommercial as decimal) / cast(@vTotalHPXRIndividualCommercial as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Commercial Individual members using paperless EOB = ' + 
		--cast(cast((cast(@vTotalECSEOBIndividualCommercial as decimal) / cast(@vTotalHPXRIndividualCommercial as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Commercial Individual members using paperless Billing Statement = ' + 
		--cast(cast((cast(@vTotalECSBILLIndividualCommercial as decimal) / cast(@vTotalHPXRIndividualCommercial as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Commercial Individual members with email address = ' + 
		--cast(cast((cast(@vTotalECSEmailIndividualCommercial as decimal) / cast(@vTotalHPXRIndividualCommercial as decimal)) * 100 as int) as varchar(50)) + '%'

--print ''
--print 'Percent of qualifying Medicare Group members enrolled w/InTouch = ' + 
		--cast(cast((cast(@vTotalAspNetHPXRMedicareGroup as decimal) / cast(@vTotalHPXRMedicareGroup as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Medicare Group members using paperless EOB = ' + 
		--cast(cast((cast(@vTotalECSEOBMedicareGroup as decimal) / cast(@vTotalHPXRMedicareGroup as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Medicare Group members with email address = ' + 
		--cast(cast((cast(@vTotalECSEmailMedicareGroup as decimal) / cast(@vTotalHPXRMedicareGroup as decimal)) * 100 as int) as varchar(50)) + '%'

--print ''
--print 'Percent of qualifying Medicare Individual members enrolled w/InTouch = ' + 
		--cast(cast((cast(@vTotalAspNetHPXRMedicareIndividual as decimal) / cast(@vTotalHPXRMedicareIndividual as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Medicare Individual members using paperless EOB = ' + 
		--cast(cast((cast(@vTotalECSEOBMedicareIndividual as decimal) / cast(@vTotalHPXRMedicareIndividual as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Medicare Individual members using paperless Billing Statement = ' + 
		--cast(cast((cast(@vTotalECSBILLMedicareIndividual as decimal) / cast(@vTotalHPXRMedicareIndividual as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Medicare Individual members with email address = ' + 
		--cast(cast((cast(@vTotalECSEmailMedicareIndividual as decimal) / cast(@vTotalHPXRMedicareIndividual as decimal)) * 100 as int) as varchar(50)) + '%'
		
--print ''
--print 'Percent of qualifying PSA members enrolled w/InTouch = ' + 
		--cast(cast((cast(@vTotalAspNetHPXRPSA as decimal) / cast(@vTotalHPXRPSA as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying PSA members using paperless EOB = ' + 
		--cast(cast((cast(@vTotalECSEOBPSA as decimal) / cast(@vTotalHPXRPSA as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying PSA members with email address = ' + 
		--cast(cast((cast(@vTotalECSEmailPSA as decimal) / cast(@vTotalHPXRPSA as decimal)) * 100 as int) as varchar(50)) + '%'
		
--print ''
--print 'Percent of qualifying Medicaid members enrolled w/InTouch = ' + 
		--cast(cast((cast(@vTotalAspNetHPXRMedicaid as decimal) / cast(@vTotalHPXRMedicaid as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Medicaid members using paperless EOB = ' + 
		--cast(cast((cast(@vTotalECSEOBMedicaid as decimal) / cast(@vTotalHPXRMedicaid as decimal)) * 100 as int) as varchar(50)) + '%'
--print 'Percent of qualifying Medicaid members with email address = ' + 
		--cast(cast((cast(@vTotalECSEmailMedicaid as decimal) / cast(@vTotalHPXRMedicaid as decimal)) * 100 as int) as varchar(50)) + '%'

/*
--return the results
select
	@vTotalAspNetHPXRMemberCount as TotalAspNetAllLines,
	@vTotalHPXRMemberCount as TotalHPXRAllLines,
	@vTotalAspNetHPXRGroupCommercial as TotalAspNetGroupCommercial,
	@vTotalHPXRGroupCommercial as TotalHPXRGroupCommercial,
	@vTotalAspNetHPXRIndividualCommercial as TotalAspNetIndividualCommercial,
	@vTotalHPXRIndividualCommercial as TotalHPXRIndividualCommercial,
	@vTotalAspNetHPXRMedicareGroup as TotalAspNetMedicareGroup,
	@vTotalHPXRMedicareGroup as TotalHPXRMedicareGroup,
	@vTotalAspNetHPXRMedicareIndividual as TotalAspNetMedicareIndividual,
	@vTotalHPXRMedicareIndividual as TotalHPXRMedicareIndividual,
	@vTotalAspNetHPXRPSA as TotalAspNetPSA,
	@vTotalHPXRPSA as TotalHPXRPSA,
	@vTotalECSEOBMemberCount as TotalECSEOBMember,
	@vTotalECSEOBGroupCommercial as TotalECSEOBGroupCommercial,
	@vTotalECSEOBIndividualCommercial as TotalECSEOBIndividualCommercial,
	@vTotalECSBILLIndividualCommercial as TotalECSBILLIndividualCommercial,
	@vTotalECSEOBMedicareGroup as TotalECSEOBMedicareGroup,
	@vTotalECSEOBMedicareIndividual as TotalECSEOBMedicareIndividual,
	@vTotalECSBILLMedicareIndividual as TotalECSBILLMedicareIndividual,
	@vTotalECSEmailMemberCount as TotalECSEmailMember,
	@vTotalECSEmailGroupCommercial as TotalECSEmailGroupCommercial,
	@vTotalECSEmailIndividualCommercial as TotalECSEmailIndividualCommercial,
	@vTotalECSEmailMedicareGroup as TotalECSEmailMedicareGroup,
	@vTotalECSEmailMedicareIndividual as TotalECSEmailMedicareIndividual,
	@vTotalECSEmailPSA as TotalECSEmailPSA,
	@vTotalVisitedIndividualCommercialLastMonth as TotalVisitedIndividualCommercialLastMonth,
	@vTotalVisitedIndividualCommercialLastSixMonths as TotalVisitedIndividualCommercialLastSixMonths,
	@vTotalVisitedIndividualCommercialLastYear as TotalVisitedIndividualCommercialLastYear,
	@vTotalVisitedIndividualCommercialLastEighteenMonths as TotalVisitedIndividualCommercialLastEighteenMonths,
	@vTotalVisitedIndividualCommercialLastTwoYears as TotalVisitedIndividualCommercialLastTwoYears,
	@vTotalVisitedIndividualCommercialLastThreeYears as TotalVisitedIndividualCommercialLastThreeYears,
	@vTotalVisitedIndividualCommercialLastFourYears as TotalVisitedIndividualCommercialLastFourYears,
	@vTotalVisitedIndividualCommercialLastFiveYears as TotalVisitedIndividualCommercialLastFiveYears,
	@vTotalVisitedGroupCommercialLastMonth as TotalVisitedGroupCommercialLastMonth,
	@vTotalVisitedGroupCommercialLastSixMonths as TotalVisitedGroupCommercialLastSixMonths,
	@vTotalVisitedGroupCommercialLastYear as TotalVisitedGroupCommercialLastYear,
	@vTotalVisitedGroupCommercialLastEighteenMonths as TotalVisitedGroupCommercialLastEighteenMonths,
	@vTotalVisitedGroupCommercialLastTwoYears as TotalVisitedGroupCommercialLastTwoYears,
	@vTotalVisitedGroupCommercialLastThreeYears as TotalVisitedGroupCommercialLastThreeYears,
	@vTotalVisitedGroupCommercialLastFourYears as TotalVisitedGroupCommercialLastFourYears,
	@vTotalVisitedGroupCommercialLastFiveYears as TotalVisitedGroupCommercialLastFiveYears,
	@vTotalVisitedGroupMedicareLastMonth as TotalVisitedGroupMedicareLastMonth,
	@vTotalVisitedGroupMedicareLastSixMonths as TotalVisitedGroupMedicareLastSixMonths,
	@vTotalVisitedGroupMedicareLastYear as TotalVisitedGroupMedicareLastYear,
	@vTotalVisitedGroupMedicareLastEighteenMonths as TotalVisitedGroupMedicareLastEighteenMonths,
	@vTotalVisitedGroupMedicareLastTwoYears as TotalVisitedGroupMedicareLastTwoYears,
	@vTotalVisitedGroupMedicareLastThreeYears as TotalVisitedGroupMedicareLastThreeYears,
	@vTotalVisitedGroupMedicareLastFourYears as TotalVisitedGroupMedicareLastFourYears,
	@vTotalVisitedGroupMedicareLastFiveYears as TotalVisitedGroupMedicareLastFiveYears,
	@vTotalVisitedIndividualMedicareLastMonth as TotalVisitedIndividualMedicareLastMonth,
	@vTotalVisitedIndividualMedicareLastSixMonths as TotalVisitedIndividualMedicareLastSixMonths,
	@vTotalVisitedIndividualMedicareLastYear as TotalVisitedIndividualMedicareLastYear,
	@vTotalVisitedIndividualMedicareLastEighteenMonths as TotalVisitedIndividualMedicareLastEighteenMonths,
	@vTotalVisitedIndividualMedicareLastTwoYears as TotalVisitedIndividualMedicareLastTwoYears,
	@vTotalVisitedIndividualMedicareLastThreeYears as TotalVisitedIndividualMedicareLastThreeYears,
	@vTotalVisitedIndividualMedicareLastFourYears as TotalVisitedIndividualMedicareLastFourYears,
	@vTotalVisitedIndividualMedicareLastFiveYears as TotalVisitedIndividualMedicareLastFiveYears,
	@vTotalVisitedPSALastMonth as TotalVisitedPSALastMonth,
	@vTotalVisitedPSALastSixMonths as TotalVisitedPSALastSixMonths,
	@vTotalVisitedPSALastYear as TotalVisitedPSALastYear,
	@vTotalVisitedPSALastEighteenMonths as TotalVisitedPSALastEighteenMonths,
	@vTotalVisitedPSALastTwoYears as TotalVisitedPSALastTwoYears,
	@vTotalVisitedPSALastThreeYears as TotalVisitedPSALastThreeYears,
	@vTotalVisitedPSALastFourYears as TotalVisitedPSALastFourYears,
	@vTotalVisitedPSALastFiveYears as TotalVisitedPSALastFiveYears,
	@vTotalEPayMemberCount as TotalEPayMemberCount,
	@vTotalEPayMemberCommercial as TotalEPayMemberCommercial,
	@vTotalEPayMemberMedicare as TotalEPayMemberMedicare,
	@vTotalEPayMemberCreditCard as TotalEPayMemberCreditCard,
	@vTotalEPayMemberECheck as TotalEPayMemberECheck,
	@vTotalEPayMemberRecurring as TotalEPayMemberRecurring,
	@vTotalEFTMemberCount as TotalEFTMemberCount,
	@vTotalEFTMemberCommercial as TotalEFTMemberCommercial,
	@vTotalEFTMemberMedicare as TotalEFTMemberMedicare,
	@vTotalAspNetECSEmailMemberCount as TotalAspNetECSEmailMemberCount,
	@vTotalAspNetECSEmailPSA as TotalAspNetECSEmailPSA,
	@vTotalAspNetECSEmailIndividualCommercial as TotalAspNetECSEmailIndividualCommercial,
	@vTotalAspNetECSEmailGroupCommercial as TotalAspNetECSEmailGroupCommercial,
	@vTotalAspNetECSEmailMedicareIndividual as TotalAspNetECSEmailMedicareIndividual,
	@vTotalAspNetECSEmailMedicareGroup as TotalAspNetECSEmailMedicareGroup
	,
	@vTotalECSEOBPSA
	,
	@vTotalAspNetHPXRMedicaid as TotalAspNetMedicaid,
	@vTotalHPXRMedicaid as TotalHPXRMedicaid,
	@vTotalECSEmailMedicaid as TotalECSEmailMedicaid,
	@vTotalVisitedMedicaidLastMonth as TotalVisitedMedicaidLastMonth,
	@vTotalVisitedMedicaidLastSixMonths as TotalVisitedMedicaidLastSixMonths,
	@vTotalVisitedMedicaidLastYear as TotalVisitedMedicaidLastYear,
	@vTotalVisitedMedicaidLastEighteenMonths as TotalVisitedMedicaidLastEighteenMonths,
	@vTotalVisitedMedicaidLastTwoYears as TotalVisitedMedicaidLastTwoYears,
	@vTotalVisitedMedicaidLastThreeYears as TotalVisitedMedicaidLastThreeYears,
	@vTotalVisitedMedicaidLastFourYears as TotalVisitedMedicaidLastFourYears,
	@vTotalVisitedMedicaidLastFiveYears as TotalVisitedMedicaidLastFiveYears,
	@vTotalAspNetECSEmailMedicaid as TotalAspNetECSEmailMedicaid,

*/
	--return the results

	select 
		--'Commercial' as Category
		--,'ePay % Usage / registered Individual Commercial' as Metric,
		136 as MetricID
		,@vTotalEPayMemberCommercial as Numerator
		, @vTotalHPXRIndividualCommercial as Denominator --,@vTotalAspNetHPXRIndividualCommercial as Denominator
		,@enddate  as StartDate
		,@enddate as EndDate
		,0 as Deleted
		,NULL  as Comments

	UNION
	select 
		--'Commercial' as Category
		--,'% opted out of paper EOB / registered members' as Metric,
		120 as MetricID
		,@vTotalECSEOBGroupCommercial+ @vTotalECSEOBIndividualCommercial+@vTotalECSEOBPSA as Numerator
		,@vTotalAspNetHPXRGroupCommercial+@vTotalAspNetHPXRIndividualCommercial+@vTotalAspNetHPXRPSA as Denominator
		,@enddate as StartDate
		,@enddate as EndDate
		,0 as Deleted
		,NULL as Comments
	UNION
	select 
		--'Commercial' as Category
		--,'% opted out of paper bill ? registered Individual Commercial members' as Metric,
		121 as MetricID
		,@vTotalECSBILLIndividualCommercial as Numerator
		,@vTotalAspNetHPXRIndividualCommercial as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Commercial' as Category
		--,'% email available / registered commercial members' as Metric,
		122 as MetricID
		,@vTotalAspNetECSEmailGroupCommercial+@vTotalAspNetECSEmailIndividualCommercial +@vTotalAspNetECSEmailPSA  as Numerator
		,@vTotalAspNetHPXRGroupCommercial+@vTotalAspNetHPXRIndividualCommercial+@vTotalAspNetHPXRPSA as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Commercial' as Category
		--,'% email available / all membership' as Metric,
		123 as MetricID
		,@vTotalECSEmailGroupCommercial+@vTotalECSEmailIndividualCommercial+@vTotalECSEmailPSA as Numerator
		,@vTotalHPXRGroupCommercial+ @vTotalHPXRIndividualCommercial + @vTotalHPXRPSA as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Commercial' as Category
		--,'# registered on InTouch / total commercial registered users' as Metric,
		727 as MetricID	--changed from 124 to 727
		,@vTotalAspNetHPXRGroupCommercial+@vTotalAspNetHPXRIndividualCommercial+@vTotalAspNetHPXRPSA as Numerator
		,@vTotalHPXRGroupCommercial+ @vTotalHPXRIndividualCommercial + @vTotalHPXRPSA as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Commercial' as Category
		--,'# recurring payment (eCheck, credit card) (includes Government)' as Metric,
		--denominator is total epay member count
		728 as MetricID	--changed from 125 to 728
		,@vTotalEPayMemberRecurring as Numerator
		,@vTotalEPayMemberCount as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Commercial' as Category
		--,'# EFT for individual   ' as Metric,
		729 as MetricID	--changed from 126 to 729
		,@vTotalEFTMemberCommercial as Numerator
		,@vTotalHPXRIndividualCommercial as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Commercial' as Category
		--,'InTouch Active last 30 days ? registered members' as Metric,
		730 as MetricID	--changed from 127 to 730
		,@vTotalVisitedIndividualCommercialLastMonth+@vTotalVisitedGroupCommercialLastMonth+@vTotalVisitedPSALastMonth as Numerator
		,@vTotalAspNetHPXRGroupCommercial+@vTotalAspNetHPXRIndividualCommercial+@vTotalAspNetHPXRPSA as Denominator
		,DATEADD(MM, -1, @enddate)
		,@enddate
		,0
		,NULL
	UNION


	select 
		--'Government' as Category
		--,'ePay % Usage ? registered member' as Metric,
		128 as MetricID
		,@vTotalEPayMemberMedicare as Numerator
		,@vTotalHPXRMedicareIndividual as Denominator --,@vTotalAspNetHPXRMedicareIndividual as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Government' as Category
		--,'% opted out of paper EOB ? registered members' as Metric,
		129 as MetricID
		,@vTotalECSEOBMedicareGroup+@vTotalECSEOBMedicareIndividual as Numerator
		,@vTotalAspNetHPXRMedicareGroup+@vTotalAspNetHPXRMedicareIndividual  as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Government' as Category
		--,'% opted out of paper bill ? registered members' as Metric,
		130 as MetricID
		,@vTotalECSBILLMedicareIndividual as Numerator
		,@vTotalAspNetHPXRMedicareIndividual as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Government' as Category
		--,'% email available ? registered members' as Metric,
		131 as MetricID
		,@vTotalAspNetECSEmailMedicareGroup +@vTotalAspNetECSEmailMedicareIndividual  as Numerator
		,@vTotalAspNetHPXRMedicareGroup+@vTotalAspNetHPXRMedicareIndividual  as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Government' as Category
		--,'% email available ? all membership' as Metric,
		132 as MetricID
		,@vTotalECSEmailMedicareGroup+@vTotalECSEmailMedicareIndividual as Numerator
		,@vTotalHPXRMedicareGroup+@vTotalHPXRMedicareIndividual as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Government' as Category
		--,'# registered on InTouch' as Metric,
		731 as MetricID	--changed from 133 to 731
		,@vTotalAspNetHPXRMedicareGroup+@vTotalAspNetHPXRMedicareIndividual  as Numerator
		,@vTotalHPXRMedicareIndividual+@vTotalHPXRMedicareGroup as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Government' as Category
		--,'# EFT' as Metric,
		732 as MetricID	--changed from 134 to 732
		,@vTotalEFTMemberMedicare as Numerator
		,@vTotalHPXRMedicareIndividual as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Government' as Category
		--,'InTouch Active last 30 days ? registered members' as Metric,
		733 as MetricID	--changed from 135 to 733
		,@vTotalVisitedGroupMedicareLastMonth+@vTotalVisitedIndividualMedicareLastMonth as Numerator
		,@vTotalAspNetHPXRMedicareGroup+@vTotalAspNetHPXRMedicareIndividual as Denominator
		,DATEADD(MM, -1, @enddate)
		,@enddate
		,0
		,NULL

	UNION

	select 
		--'Medicaid' as Category
		--,'% email available ? registered members' as Metric,
		364 as MetricID
		,@vTotalAspNetECSEmailMedicaid   as Numerator
		,@vTotalAspNetHPXRMedicaid as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Medicaid' as Category
		--,'% email available ? all membership' as Metric,
		363 as MetricID
		,@vTotalECSEmailMedicaid as Numerator
		,@vTotalHPXRMedicaid as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	select 
		--'Medicaid' as Category
		--,'# registered on InTouch' as Metric,
		734 as MetricID	--changed from 362 to 734
		,@vTotalAspNetHPXRMedicaid  as Numerator
		,@vTotalHPXRMedicaid as Denominator
		,@enddate
		,@enddate
		,0
		,NULL
	UNION
	--select 
	--	--'Medicaid' as Category
	--	--,'# EFT' as Metric,
	--	361 as MetricID
	--	,@vTotalEFTMemberMedicaid as Numerator
	--	,1 as Denominator
	--	,@enddate
	--	,@enddate
	--	,0
	--	,NULL
	--UNION
	select 
		--'Medicaid' as Category
		--,'InTouch Active last 30 days ? registered members' as Metric,
		368 as MetricID
		,@vTotalVisitedMedicaidLastMonth as Numerator
		,@vTotalAspNetHPXRMedicaid as Denominator
		,DATEADD(MM, -1, @enddate)
		,@enddate
		,0
		,NULL


END




;
GO


