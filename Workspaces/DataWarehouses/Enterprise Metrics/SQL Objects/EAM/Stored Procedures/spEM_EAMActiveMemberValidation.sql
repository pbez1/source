USE [EAM]
GO

/****** Object:  StoredProcedure [dbo].[spEM_EAMActiveMemberValidation]    Script Date: 4/2/2015 9:27:21 AM ******/
DROP PROCEDURE [dbo].[spEM_EAMActiveMemberValidation]
GO

/****** Object:  StoredProcedure [dbo].[spEM_EAMActiveMemberValidation]    Script Date: 4/2/2015 9:27:21 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/***************************************************************************************************
   END MAINTENANCE WRAPPER
 ***************************************************************************************************/

 --exec spEM_EAMActiveMemberValidation

CREATE PROCEDURE [dbo].[spEM_EAMActiveMemberValidation]
AS
/***************************************************************************************************
 * Procedure       : spEM_EAMActiveMemberValidation
 * Purpose         : The Purpose of this sp is to report errors at the field level in
				     EAM and to format them for input into the Enterprise Metrics system
 * Notes           : This sp should be deployed in EAM db
 * Created         : Daniel Bower, 7/1/2013
 *--------------------------------------------------------------------------------------------------
 * Modified     Vrs      Author         Description
 *--------------------------------------------------------------------------------------------------
 * 12/29/2016            Jeff Stevens   Updated for 2017 plan year
 * 12/27/2017			 Daniel Bower	Updated for 2018 plan year
 * 12/29/2018			 Daniel Bower	Updated for 2019 plan year
 * 06/19/2019			 Daniel Bower	Removed RxID, RxGroup, RxBIN, and RxPCN validations from reporting
 * 10/03/2019			 Daniel Bower	Update for 2020 plan year
 *
 ***************************************************************************************************/
 /*
	48	Failure - HIC is blank or incorrect format
	49	Failure - Member with open PBP span is not in Active status
	50	Failure - Group is blank or Incorrect for Area
	51	Failure - Sub-Group is blank
	52	Failure - Class is blank or does not match Plan ID
	53	Failure - First Name is blank or incorrect format
	54	Failure - First Name has more than 15 characters
	55	Failure - Last Name is blank or incorrect format
	56	Failure - Last Name has more than 35 characters
	57	Failure - Date of Birth is not valid
	58	Failure - Gender is blank
	59	Failure - EGHP Flag is incorrect for Group
	60	Failure - OrgEnroll Date is blank or incorrect format
	61	Failure - Plan ID is blank
	62	Failure - PBP is blank
	63	Failure - PBP is not correct for contract type or service area
	64	Failure - Election Type is blank
	65	Failure - SCC is blank or incorrect for zip code
	66	Failure - Medicaid Number missing for dual product or present for non-dual product
	67	Failure - PW Option is blank or is not Direct self-pay or is not No Premium Applicable
	68	Failure - Medical Product ID is blank or is not valid in group structure
	69	Failure - Medical ID does not match PBP
	70	Failure - Pharmacy Product ID is blank or is not valid in group structure
	71	Failure - Pharmacy ID does not match the PBP and Valid & Current LIS
	72	Failure - PCP First Name is blank or incorrect format or not blank for H4754
	73	Failure - PCP Last Name is blank or incorrect format or not blank for H4754
	74	Failure - PCP ID is blank or incorrect format or not blank for H4754
	75	Failure - Address Type is blank or is not Residence
	76	Failure - Address 1 is blank or incorrect format
	77	Failure - Address 2 has incorrect format
	78	Failure - City is blank or incorrect format
	79	Failure - State is blank or incorrect format
	80	Failure - Zip Code is blank or less than 5 digits
	81	Failure - 2nd Address Type not selected or is not Mailing
	82	Failure - 2nd Address 1 is blank or incorrect format
	83	Failure - 2nd Address 2 has incorrect format
	84	Failure - 2nd City is blank or incorrect format
	85	Failure - 2nd State is blank or incorrect format
	86	Failure - 2nd Zip is blank or less than 5 digits
	87	Failure - Billing Profile ID is blank or does not match plan structure
	88	Failure - Plan Part A Effective Date is blank
	89	Failure - Plan Part B Effective Date is blank
	90	Failure - Plan Part D Effective Date is blank for Part D Plan or is not blank for non-Part D Plan
	91	Failure - Rx ID is blank or does not match Member ID for Part D Plan
	92	Failure - Rx Group is blank or is not correct for Plan
	93	Failure - Rx BIN is blank or is not correct for Plan
	94	Failure - Rx PCN is blank or is not correct for Plan
	99	Failure - Dental Effective Date is blank or incorrect format
	100	Failure - Dental Term Date incorrect format
	101	Failure - Dental Product ID is blank when Dental Effective Date is not blank
*/

BEGIN


-- ===================================================================================================
-- = Initialization of tables and creation of global variables                                       =
-- ===================================================================================================

Declare @theDate datetime
Set @theDate = getdate()


CREATE TABLE #Compare
(
	[Measure_Definition_Code] [bigint] NULL,
	[NumeratorValue] [decimal](18, 5) NULL,
	[DenominatorValue] [decimal](18, 5) NULL,
	[AttributeName1] [varchar](255) NULL,
	[AttributeSourceInfo1] [bigint] NULL,
	[AttributeValue1] [varchar](255) NULL,
	[AttributeName2] [varchar](255) NULL,
	[AttributeSourceInfo2] [bigint] NULL,
	[AttributeValue2] [varchar](255) NULL,
	[AttributeName3] [varchar](255) NULL,
	[AttributeSourceInfo3] [bigint] NULL,
	[AttributeValue3] [varchar](255) NULL,
	[AttributeName4] [varchar](255) NULL,
	[AttributeSourceInfo4] [bigint] NULL,
	[AttributeValue4] [varchar](255) NULL,
	[AttributeName5] [varchar](255) NULL,
	[AttributeSourceInfo5] [bigint] NULL,
	[AttributeValue5] [varchar](255) NULL,
	[AttributeName6] [varchar](255) NULL,
	[AttributeSourceInfo6] [bigint] NULL,
	[AttributeValue6] [varchar](255) NULL,
	[PeriodDateStart] [datetime] NULL,
	[PeriodDateEnd] [datetime] NULL,
	[Deleted] [tinyint] NULL,
	[Comments] [varchar](max) NULL
)


-- ===================================================================================================
-- = Get fields that are not completed correctly							                         =
-- ===================================================================================================

-- ===================================================================================================
--	Failure - HIC Field is blank or incorrect format

INSERT INTO #Compare
Select
	48 as Measure_Definition_Code	--Failure - HIC is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,NULL as [AttributeName3]
	,NULL as [AttributeSourceInfo3]
	,NULL as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(en.HIC,'') = ''
	or en.HIC like '%.%'
	or en.HIC like '%,%'
	or en.HIC like '%-%'
	or en.HIC like '%''%'
	or Replace(en.HIC,' ','') like '%DoNotUse%')


-- ===================================================================================================
--	Failure - Member with active PBP span is in Pending or Not-Enrolled status

INSERT INTO #Compare
Select
	49 as Measure_Definition_Code	--Failure - Member with open PBP span is not in Active status' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Span Start Date' as [AttributeName3]
	,5 as [AttributeSourceInfo3]
	,Convert(varchar(10),sp.StartDate,101) as [AttributeValue3]
	,'Span End Date' as [AttributeName4]
	,42 as [AttributeSourceInfo4]
	,Convert(varchar(10),sp.EndDate,101) as [AttributeValue4]
	,'Member Status' as [AttributeName5]
	,43 as [AttributeSourceInfo5]
	,Case
		When isnull(en.MemberStatus,0) = 1 Then 'Pending'
		When isnull(en.MemberStatus,0) = 2 Then 'Active'
		When isnull(en.MemberStatus,0) = 3 Then 'Not Enrolled'
		Else ''
	End as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbENRLSpans sp with (nolock)
		on en.MemCodNum = sp.MemCodNum
Where
	sp.SpanType = 'PBP'
	and
	Getdate() between sp.StartDate and sp.EndDate
	and
	(isnull(en.MemberStatus,0) <> 2
	or
	sp.EndDate <> en.TermDate)


-- ===================================================================================================
--	Failure - Group Field is blank or Incorrect for Area

INSERT INTO #Compare
Select
	50 as Measure_Definition_Code	--Failure - Group is blank or Incorrect for Area' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Group' as [AttributeName3]
	,15 as [AttributeSourceInfo3]
	,isnull(gp.GRGR_ID,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join Groups gp with (nolock)
		on mem.GroupID = gp.GroupID
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(gp.GRGR_ID,'') = ''
	or
	(isnull(gp.GRGR_ID,'') = 'NA000001' and mem.[State] <> 'OR')
	or
	(isnull(gp.GRGR_ID,'') = 'NA000002' and mem.[State] <> 'ID')
	or
	(isnull(gp.GRGR_ID,'') = 'NA000003' and mem.[State] <> 'WA')
	or
	(isnull(gp.GRGR_ID,'') = 'NA000004' and mem.[State] <> 'MT'))


-- ===================================================================================================
--	Failure - Sub-Group Field is blank

INSERT INTO #Compare
Select
	51 as Measure_Definition_Code	--Failure - Sub-Group is blank' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Sub-Group' as [AttributeName3]
	,17 as [AttributeSourceInfo3]
	,isnull(sgp.SGSG_ID,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.SubGroups sgp with (nolock)
		on mem.SubGroupID = sgp.SubGroupID
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(sgp.SGSG_ID,'') = ''


-- ===================================================================================================
--	Failure - Class Field is blank or does not match application Plan ID

INSERT INTO #Compare
Select
	52 as Measure_Definition_Code	--Failure - Class is blank or does not match Plan ID' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Class' as [AttributeName3]
	,20 as [AttributeSourceInfo3]
	,isnull(cl.CSCS_ID,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.Classes cl with (nolock)
		on mem.ClassID = cl.ClassID
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(cl.CSCS_ID,'') = ''
	or cl.CSCS_ID <> Substring(en.PlanID,2,4))


-- ===================================================================================================
--	Failure - FirstName Field is blank or incorrect format

INSERT INTO #Compare
Select
	53 as Measure_Definition_Code	--Failure - First Name is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'First Name' as [AttributeName3]
	,44 as [AttributeSourceInfo3]
	,isnull(mem.FirstName,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.FirstName,'') = ''
	or mem.FirstName like '%.%'
	or mem.FirstName like '%,%'
	or mem.FirstName like '%-%'
	or mem.FirstName like '%''%'
	or Replace(mem.FirstName,' ','') like '%DoNotUse%')


-- ===================================================================================================
--	Failure - FirstName Field has more than 15 characters

INSERT INTO #Compare
Select
	54 as Measure_Definition_Code	--Failure - First Name has more than 15 characters' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'First Name' as [AttributeName3]
	,44 as [AttributeSourceInfo3]
	,isnull(mem.FirstName,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	Len(mem.FirstName) > 15


-- ===================================================================================================
--	Failure - LastName Field is blank or incorrect format

INSERT INTO #Compare
Select
	55 as Measure_Definition_Code	--Failure - Last Name is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Last Name' as [AttributeName3]
	,45 as [AttributeSourceInfo3]
	,isnull(mem.LastName,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.LastName,'') = ''
	or Len(mem.LastName) < 2
	or mem.LastName like '%.%'
	or mem.LastName like '%,%'
	or mem.LastName like '%-%'
	or mem.LastName like '%''%'
	or Replace(mem.LastName,' ','') like '%DoNotUse%')


-- ===================================================================================================
--	Failure - LastName Field has more than 35 characters

INSERT INTO #Compare
Select
	56 as Measure_Definition_Code	--Failure - Last Name has more than 35 characters' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Last Name' as [AttributeName3]
	,45 as [AttributeSourceInfo3]
	,isnull(mem.LastName,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	Len(mem.LastName) > 35


-- ===================================================================================================
--	Failure - DOB Field is not valid

INSERT INTO #Compare
Select
	57 as Measure_Definition_Code	--Failure - Date of Birth is not valid' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'DOB' as [AttributeName3]
	,46 as [AttributeSourceInfo3]
	,isnull(Convert(Varchar(10),mem.DOB,101),'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(mem.DOB,'1/1/1900') = '1/1/1900'


-- ===================================================================================================
--	Failure - Sex Field is blank

INSERT INTO #Compare
Select
	58 as Measure_Definition_Code	--Failure - Gender is blank' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Sex' as [AttributeName3]
	,47 as [AttributeSourceInfo3]
	,isnull(mem.Sex,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(mem.Sex,'') = ''


-- ===================================================================================================
--	Failure - EGHP is not selected for "GA" Group or is selected for non-"GA" Group

INSERT INTO #Compare
Select
	59 as Measure_Definition_Code	--Failure - EGHP Flag is incorrect for Group' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'EGHP' as [AttributeName3]
	,48 as [AttributeSourceInfo3]
	,Case
		When isnull(mem.EGHP,0) = 0
			Then 'No'
			Else 'Yes'
	End as [AttributeValue3]
	,'Group' as [AttributeName4]
	,15 as [AttributeSourceInfo4]
	,isnull(gp.GRGR_ID,'') as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Join dbo.Groups gp with (nolock)
		on mem.GroupID = gp.GroupID
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	((Substring(gp.GRGR_ID,1,2) = 'GA' and isnull(mem.EGHP,0) = 0)
	or
	(Substring(gp.GRGR_ID,1,2) <> 'GA' and isnull(mem.EGHP,0) <> 0))


-- ===================================================================================================
--	Failure - OrgEnrollDate Field is blank or incorrect format

INSERT INTO #Compare
Select
	60 as Measure_Definition_Code	--Failure - OrgEnroll Date is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'OrgEnroll Date' as [AttributeName3]
	,49 as [AttributeSourceInfo3]
	,isnull(en.Plan1,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(en.Plan1,'') = ''
	or Substring(en.Plan1,3,1) <> '/'
	or Substring(en.Plan1,6,1) <> '/'
	or Len(en.Plan1) < 10
	or isdate(isnull(en.Plan2,'1/1/1900')) <> 1)


-- ===================================================================================================
--	Failure - PlanID Field is blank

INSERT INTO #Compare
Select
	61 as Measure_Definition_Code	--Failure - Plan ID is blank' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Plan ID' as [AttributeName3]
	,32 as [AttributeSourceInfo3]
	,isnull(en.PlanID,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(en.PlanID,'') = ''


-- ===================================================================================================
--	Failure - PBP Field is blank

INSERT INTO #Compare
Select
	62 as Measure_Definition_Code	--Failure - PBP is blank' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'PBP' as [AttributeName3]
	,50 as [AttributeSourceInfo3]
	,isnull(en.PBP,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(en.PBP,'') = ''


-- ===================================================================================================
--	Failure - PBP Field is not correct for contract type or service area

INSERT INTO #Compare
Select
	63 as Measure_Definition_Code	--Failure - PBP is not correct for contract type or service area' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'PBP' as [AttributeName3]
	,50 as [AttributeSourceInfo3]
	,isnull(en.PBP,'') as [AttributeValue3]
	,'Plan ID' as [AttributeName4]
	,32 as [AttributeSourceInfo4]
	,isnull(en.PlanID,'') as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.tbENRLSpans scc with (nolock)
		on en.MemCodNum = scc.MemCodNum
		and scc.SpanType = 'SCC'
		and scc.EndDate = (Select Max(scc1.EndDate)
							From dbo.tbENRLSpans scc1 with (nolock)
							Where scc1.SpanType = 'SCC'
								and scc.MemCodNum = scc1.MemCodNum)
	Left Join EAM_AUX.dbo.tbl_MedicareServiceArea sa with (nolock)
		on Ltrim(Rtrim(scc.Value)) = sa.SCC
		and Substring(mem.Zip,1,5) = sa.ZipCode
		and scc.EndDate <= sa.TermDate
		and scc.EndDate >= sa.EffectiveDate
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	((en.PlanID = 'H3864' and en.PBP not in ('002','006','014','021','024','026','027','029','030','032','033','034','035','036','037','038','039','040','041','803'))
	or (en.PlanID = 'H4754' and en.PBP not in ('004','006','007','008','009','011','012'))
	or
	((isnull(sa.ServiceArea,'') = 'Central, Eastern, and Mid-Columbia Gorge Oregon'
	and
	(en.PlanID+en.PBP not in ('H3864002','H3864006','H3864014','H3864027','H3864803')))
	or
	(isnull(sa.ServiceArea,'') = 'Lane County Oregon'
	and
	(en.PlanID+en.PBP not in ('H3864002','H3864026','H3864036','H3864041','H4754004','H4754008','H3864803')))
	or
	(isnull(sa.ServiceArea,'') = 'Coos and Curry Counties Oregon'
	and
	(en.PlanID+en.PBP not in ('H3864026','H3864041','H4754007','H4754008','H3864803')))
	or
	(isnull(sa.ServiceArea,'') = 'Portland Area Oregon'
	and
	(en.PlanID+en.PBP not in ('H3864039','H3864040')))
	or
	(isnull(sa.ServiceArea,'') = 'Southwest Idaho'
	and
	isnull(sa.PlanAvailable,'') = '1'
	and
	(en.PlanID+en.PBP not in ('H3864024','H4754006')))
	or
	(isnull(sa.ServiceArea,'') = 'Southwest Idaho'
	and
	isnull(sa.PlanAvailable,'') not in ('1','2','3')
	and
	(en.PlanID + en.PBP not in ('H3864024','H3864032','H4754006')))
	or
	(isnull(sa.ServiceArea,'') = 'Southern Idaho'
	and
	(en.PlanID + en.PBP not in ('H3864024','H4754006')))
	or
	(isnull(sa.ServiceArea,'') = 'North Idaho'
	and
	(en.PlanID + en.PBP not in ('H4754011','H4754012')))
	or
	(isnull(sa.ServiceArea,'') = 'Eastern Idaho'
	and
	(en.PlanID + en.PBP not in ('H3864021','H4754009','H4754012')))
	or
	(isnull(sa.ServiceArea,'') = 'Clark County Washington'
	and
	(en.PlanID + en.PBP not in ('H3864037','H3864038')))
	or
	(isnull(sa.ServiceArea,'') = 'Spokane County Washington'
	and
	(en.PlanID + en.PBP not in ('H3864033','H3864035')))
	or
	(isnull(sa.ServiceArea,'') = 'Yellowstone County Montana'
	and
	(en.PlanID + en.PBP not in ('H3864029','H3864030')))))


-- ===================================================================================================
--	Failure - ElectionType Field is blank

INSERT INTO #Compare
Select
	64 as Measure_Definition_Code	--Failure - Election Type is blank' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Election Type' as [AttributeName3]
	,51 as [AttributeSourceInfo3]
	,isnull(et.ElectionType,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.tbElectionTypes et with (nolock)
		on mem.ElectionType = et.ElectTypeID
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(et.ElectionType,'') = ''


-- ===================================================================================================
--	Failure - SCC Field is incorrect for zip code

INSERT INTO #Compare
Select
	65 as Measure_Definition_Code	--Failure - SCC is blank or incorrect for zip code' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'SCC' as [AttributeName3]
	,38 as [AttributeSourceInfo3]
	,isnull(Substring(es.Value,1,5),'') as [AttributeValue3]
	,'Zip Code' as [AttributeName4]
	,14 as [AttributeSourceInfo4]
	,isnull(mem.Zip,'') as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.tbENRLSpans es with (nolock)
		on en.MemCodNum = es.MemCodNum
		and es.SpanType = 'SCC'
		and es.EndDate = (Select Max(es1.EndDate)
							From dbo.tbENRLSpans es1 with (nolock)
							Where es1.SpanType = 'SCC'
								and es.MemCodNum = es1.MemCodNum)
	Left Join EAM_AUX.dbo.tbl_MedicareServiceArea sa with (nolock)
		on isnull(Substring(mem.Zip,1,5),'') = sa.ZipCode
		and isnull(Substring(es.Value,1,5),'') = sa.SCC
		and es.EndDate <= sa.TermDate
		and es.EndDate >= sa.EffectiveDate
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(sa.SCC,'') = ''


-- ===================================================================================================
--	Failure - MedicaidNumber Field missing for dual product or present for non-dual product

INSERT INTO #Compare
Select
	66 as Measure_Definition_Code	--Failure - Medicaid Number missing for dual product or present for non-dual product' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Medicaid Number' as [AttributeName3]
	,52 as [AttributeSourceInfo3]
	,isnull(mem.MedicaidNumber,'') as [AttributeValue3]
	,'Medical ID' as [AttributeName4]
	,21 as [AttributeSourceInfo4]
	,isnull(mem.MedicalProductID,'') as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	((isnull(mem.MedicalProductID,'') in ('AM110271','AM110273','AM110361','AM110401')
	and isnull(mem.MedicaidNumber,'') = '')
	or
	(isnull(mem.MedicalProductID,'') not in ('AM110271','AM110273','AM110361','AM110401')
	and isnull(mem.MedicaidNumber,'') <> ''))


-- ===================================================================================================
--	Failure - PW Option Field is blank or is not Direct self-pay or is not No Premium Applicable

INSERT INTO #Compare
Select
	67 as Measure_Definition_Code	--Failure - PW Option is blank or is not Direct self-pay or is not No Premium Applicable' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'PW Option' as [AttributeName3]
	,53 as [AttributeSourceInfo3]
	,Case
		When mem.PWOption = 1 Then 'Direct self-pay'
		When mem.PWOption = 2 Then 'Deduct from OPM benefits'
		When mem.PWOption = 3 Then 'Deduct from RRB benefits'
		When mem.PWOption = 4 Then 'Deduct from SSA benefits'
		When mem.PWOption = 5 Then 'No Premium Applicable'
		Else isnull(mem.PWOption,'')
	End as [AttributeValue3]
	,'Billing Profile ID' as [AttributeName4]
	,54 as [AttributeSourceInfo4]
	,isnull(mem.BillingEntity,'') as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.Groups gp with (nolock)
		on mem.GroupID = gp.GroupID
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.PWOption,'') = '')
	or (isnull(mem.BillingEntity,'') = '' and gp.GRGR_ID in ('GA000002','GA000003','GA000004') and mem.PWOption <> 1)
	or (mem.BillingEntity in ('X001','X003','X005','X007','X008','X009') and mem.PWOption <> 1)
	or (mem.BillingEntity in ('X002','X006') and mem.PWOption not in (3,4))
	or (mem.BillingEntity = 'X010' and mem.PWOption <> 5)


-- ===================================================================================================
--	Failure - MedicalProductID Field is blank or is not valid in group structure

INSERT INTO #Compare
Select
	68 as Measure_Definition_Code	--Failure - Medical Product ID is blank or is not valid in group structure' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Medical ID' as [AttributeName3]
	,21 as [AttributeSourceInfo3]
	,isnull(mem.MedicalProductID,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.Groups gp with (nolock)
		on mem.GroupID = gp.GroupID
	Left Join dbo.SubGroups sgp with (nolock)
		on mem.SubGroupID = sgp.SubGroupID
	Left Join dbo.Classes cl with (nolock)
		on mem.ClassID = cl.ClassID
	Left Join EAM_AUX.dbo.tbl_Medicare2013Plans cw with (nolock)
		on gp.GRGR_ID = cw.GroupID
		and sgp.SGSG_ID = cw.SubGroupID
		and cl.CSCS_ID = cw.ClassID
		and en.PlanID = cw.[Contract]
		and en.PBP = cw.PBP
		and mem.MedicalProductID = cw.MedicalPlanID
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.MedicalProductID,'') = ''
	or
	isnull(cw.MedicalPlanID,'') = '')


-- ===================================================================================================
--	Failure - MedicalProductID Field does not match PBP

INSERT INTO #Compare
Select
	69 as Measure_Definition_Code	--Failure - Medical ID does not match PBP' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Medical ID' as [AttributeName3]
	,21 as [AttributeSourceInfo3]
	,isnull(mem.MedicalProductID,'') as [AttributeValue3]
	,'PBP' as [AttributeName4]
	,50 as [AttributeSourceInfo4]
	,isnull(en.PBP,'000') as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	en.PBP <> Substring(mem.MedicalProductID,5,3)


-- ===================================================================================================
--	Failure - PharmacyProductID Field is blank or is not valid in group structure

INSERT INTO #Compare
Select
	70 as Measure_Definition_Code	--Failure - Pharmacy Product ID is blank or is not valid in group structure' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Pharmacy ID' as [AttributeName3]
	,23 as [AttributeSourceInfo3]
	,isnull(mem.PharmacyProductID,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.Groups gp with (nolock)
		on mem.GroupID = gp.GroupID
	Left Join dbo.SubGroups sgp with (nolock)
		on mem.SubGroupID = sgp.SubGroupID
	Left Join dbo.Classes cl with (nolock)
		on mem.ClassID = cl.ClassID
	Left Join EAM_AUX.dbo.tbl_Medicare2013Plans cw with (nolock)
		on gp.GRGR_ID = cw.GroupID
		and sgp.SGSG_ID = cw.SubGroupID
		and cl.CSCS_ID = cw.ClassID
		and en.PlanID = cw.[Contract]
		and en.PBP = cw.PBP
		and mem.MedicalProductID = cw.MedicalPlanID
		and mem.PharmacyProductID = cw.RxPlanID
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.PharmacyProductID,'') = ''
	or
	isnull(cw.RxPlanID,'') = '')


-- ===================================================================================================
--	Failure - PharmacyProductID Field does not match the PBP and Valid LIS

INSERT INTO #Compare
Select
	71 as Measure_Definition_Code	--Failure - Pharmacy ID does not match the PBP and Valid & Current LIS' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Pharmacy ID' as [AttributeName3]
	,23 as [AttributeSourceInfo3]
	,isnull(mem.PharmacyProductID,'') as [AttributeValue3]
	,'PBP' as [AttributeName4]
	,50 as [AttributeSourceInfo4]
	,Case
		When en.PBP <> Substring(mem.PharmacyProductID,3,3)
			Then 'PBP: '+isnull(en.PBP,'000')
			Else ''
	End as [AttributeValue4]
	,'LIS' as [AttributeName5]
	,70 as [AttributeSourceInfo5]
	,Case
		When Case
				When (en.PBP in ('027','036','040') and mem.MedicalProductID in ('AM110271','AM110273','AM110361','AM110401') and isnull(lis.PartDSubsLevel,'000') = '100')	Then '9'
				When isnull(lis.PartDSubsLevel,'000') = '100' Then Substring(lis.PartDSubsLevel,1,1)
				Else isnull(Substring(lis.PartDSubsLevel,2,1),'0')
			End <> Substring(mem.PharmacyProductID,6,1)
			Then 'LIS: '+isnull(lis.PartDSubsLevel,'000')
			Else ''
	End as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.tbMemberInfoLISLog lis with (nolock)
		on en.MemCodNum = lis.MemCodNum
		and lis.Valid = 1
		and lis.[Current] = 1
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	((Rtrim(en.PlanID)+en.PBP not in ('H3864002','H3864030','H4754006','H4754008','H4754012'))
	and
	(en.PBP <> Substring(mem.PharmacyProductID,3,3)
	or
	Case
		When (en.PBP in ('027','036','040') and mem.MedicalProductID in ('AM110271','AM110273','AM110361','AM110401') and isnull(lis.PartDSubsLevel,'000') = '100')	Then '9'
		When isnull(lis.PartDSubsLevel,'0') = '100' Then Substring(lis.PartDSubsLevel,1,1)
		Else isnull(Substring(lis.PartDSubsLevel,2,1),'0')
	End <> Substring(mem.PharmacyProductID,6,1)))


---- ===================================================================================================
----	Failure - PCPFirstName Field is blank or incorrect format or not blank for H4754

--INSERT INTO #Compare
--Select
--	72 as Measure_Definition_Code	--Failure - PCP First Name is blank or incorrect format or not blank for H4754' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'PCP First Name' as [AttributeName3]
--	,55 as [AttributeSourceInfo3]
--	,isnull(mem.PCPFirstName,'') as [AttributeValue3]
--	,NULL as [AttributeName4]
--	,NULL as [AttributeSourceInfo4]
--	,NULL as [AttributeValue4]
--	,NULL as [AttributeName5]
--	,NULL as [AttributeSourceInfo5]
--	,NULL as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en with (nolock)
--	Join dbo.tbMemberInfo mem with (nolock)
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	((en.PlanID = 'H3864' 
--	and ((mem.PCPID not in ('3999988','3999997') and isnull(mem.PCPFirstName,'') = '')
--	or mem.PCPFirstName like '%.%'
--	or mem.PCPFirstName like '%,%'
--	or mem.PCPFirstName like '%-%'
--	or mem.PCPFirstName like '%''%'))
--	or
--	(en.PlanID = 'H4754'
--	and isnull(mem.PCPFirstName,'') <> ''))


---- ===================================================================================================
----	Failure - PCPLastName Field is blank or incorrect format or not blank for H4754

--INSERT INTO #Compare
--Select
--	73 as Measure_Definition_Code	--Failure - PCP Last Name is blank or incorrect format or not blank for H4754' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'PCP Last Name' as [AttributeName3]
--	,56 as [AttributeSourceInfo3]
--	,isnull(mem.PCPLastName,'') as [AttributeValue3]
--	,NULL as [AttributeName4]
--	,NULL as [AttributeSourceInfo4]
--	,NULL as [AttributeValue4]
--	,NULL as [AttributeName5]
--	,NULL as [AttributeSourceInfo5]
--	,NULL as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en with (nolock)
--	Join dbo.tbMemberInfo mem with (nolock)
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	((en.PlanID = 'H3864' 
--	and (isnull(mem.PCPLastName,'') = ''
--	or mem.PCPLastName like '%.%'
--	or mem.PCPLastName like '%,%'
--	or mem.PCPLastName like '%''%'))
--	or
--	(en.PlanID = 'H4754'
--	and isnull(mem.PCPLastName,'') <> ''))


---- ===================================================================================================
----	Failure - PCPID Field is blank or incorrect format or not blank for H4754

--INSERT INTO #Compare
--Select
--	74 as Measure_Definition_Code	--Failure - PCP ID is blank or incorrect format or not blank for H4754' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'PCP ID' as [AttributeName3]
--	,57 as [AttributeSourceInfo3]
--	,isnull(mem.PCPID,'') as [AttributeValue3]
--	,NULL as [AttributeName4]
--	,NULL as [AttributeSourceInfo4]
--	,NULL as [AttributeValue4]
--	,NULL as [AttributeName5]
--	,NULL as [AttributeSourceInfo5]
--	,NULL as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en with (nolock)
--	Join dbo.tbMemberInfo mem with (nolock)
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	((en.PlanID = 'H3864' 
--	and isnull(mem.PCPID,'') = '')
--	or
--	(en.PlanID = 'H4754'
--	and isnull(mem.PCPID,'') <> ''))


-- ===================================================================================================
--	Failure - AddressType Field is blank or is not Residence

INSERT INTO #Compare
Select
	75 as Measure_Definition_Code	--Failure - Address Type is blank or is not Residence' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Address Type' as [AttributeName3]
	,58 as [AttributeSourceInfo3]
	,Case
		When mem.AddressType = 1 Then 'Residence'
		When mem.AddressType = 2 Then 'Mailing'
		When mem.AddressType = 3 Then 'Other'
		Else isnull(mem.AddressType,'')
	End as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(mem.AddressType,2) <> 1


-- ===================================================================================================
--	Failure - Address1 Field is blank or incorrect format

INSERT INTO #Compare
Select
	76 as Measure_Definition_Code	--Failure - Address 1 is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Address 1' as [AttributeName3]
	,59 as [AttributeSourceInfo3]
	,isnull(mem.Address1,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.Address1,'') = ''
	or mem.Address1 like '%.%'
	or mem.Address1 like '%,%'
	or mem.Address1 like '%-%'
	or mem.Address1 like '%''%')


-- ===================================================================================================
--	Failure - Address2 Field has incorrect format

INSERT INTO #Compare
Select
	77 as Measure_Definition_Code	--Failure - Address 2 has incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Address 2' as [AttributeName3]
	,60 as [AttributeSourceInfo3]
	,isnull(mem.Address2,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(mem.Address2 like '%.%'
	or mem.Address2 like '%,%'
	or mem.Address2 like '%-%'
	or mem.Address2 like '%''%')


-- ===================================================================================================
--	Failure - City Field is blank or incorrect format

INSERT INTO #Compare
Select
	78 as Measure_Definition_Code	--Failure - City is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'City' as [AttributeName3]
	,10 as [AttributeSourceInfo3]
	,isnull(mem.City,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.City,'') = ''
	or mem.City like '%.%'
	or mem.City like '%,%'
	or mem.City like '%-%'
	or mem.City like '%''%'
	or mem.City like '%/%')


-- ===================================================================================================
--	Failure - State Field is blank or incorrect format

INSERT INTO #Compare
Select
	79 as Measure_Definition_Code	--Failure - State is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'State' as [AttributeName3]
	,12 as [AttributeSourceInfo3]
	,isnull(mem.[State],'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.[State],'') = ''
	or mem.[State] like '%.%'
	or mem.[State] like '%,%'
	or mem.[State] like '%-%'
	or mem.[State] like '%''%'
	or mem.[State] like '%/%')


-- ===================================================================================================
--	Failure - Zip Field is blank or less than 5 digits

INSERT INTO #Compare
Select
	80 as Measure_Definition_Code	--Failure - Zip Code is blank or less than 5 digits' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Zip' as [AttributeName3]
	,14 as [AttributeSourceInfo3]
	,isnull(mem.Zip,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.Zip,'') = ''
	or Len(mem.Zip) < 5)


-- ===================================================================================================
--	Failure - 2ndAddressType Field not selected or is not Mailing

INSERT INTO #Compare
Select
	81 as Measure_Definition_Code	--Failure - 2nd Address Type not selected or is not Mailing' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'2nd Address Type' as [AttributeName3]
	,61 as [AttributeSourceInfo3]
	,Case
		When mem.[2ndAddressType] = 1 Then 'Residence'
		When mem.[2ndAddressType] = 2 Then 'Mailing'
		When mem.[2ndAddressType] = 3 Then 'Other'
		Else isnull(mem.[2ndAddressType],'')
	End as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.[2ndAddressType],2) not in (2,3)
	or
	(isnull(mem.[2ndAddress1],'') <> '' and isnull(mem.[2ndAddressType],'') = ''))


-- ===================================================================================================
--	Failure - 2ndAddress1 Field is blank or incorrect format

INSERT INTO #Compare
Select
	82 as Measure_Definition_Code	--Failure - 2nd Address 1 is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'2nd Address 1' as [AttributeName3]
	,62 as [AttributeSourceInfo3]
	,isnull(mem.[2ndAddress1],'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(mem.[2ndAddressType],1) = 2
	and
	(isnull(mem.[2ndAddress1],'') = ''
	or mem.[2ndAddress1] like '%.%'
	or mem.[2ndAddress1] like '%,%'
	or mem.[2ndAddress1] like '%-%'
	or mem.[2ndAddress1] like '%''%')


-- ===================================================================================================
--	Failure - 2ndAddress2 Field has incorrect format

INSERT INTO #Compare
Select
	83 as Measure_Definition_Code	--Failure - 2nd Address 2 has incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'2nd Address 2' as [AttributeName3]
	,63 as [AttributeSourceInfo3]
	,isnull(mem.[2ndAddress2],'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(mem.[2ndAddressType],1) = 2
	and
	(mem.[2ndAddress2] like '%.%'
	or mem.[2ndAddress2] like '%,%'
	or mem.[2ndAddress2] like '%-%'
	or mem.[2ndAddress2] like '%''%')


-- ===================================================================================================
--	Failure - 2ndCity Field is blank or incorrect format

INSERT INTO #Compare
Select
	84 as Measure_Definition_Code	--Failure - 2nd City is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'2nd City' as [AttributeName3]
	,64 as [AttributeSourceInfo3]
	,isnull(mem.[2ndCity],'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(mem.[2ndAddressType],1) = 2
	and
	(isnull(mem.[2ndCity],'') = ''
	or mem.[2ndCity] like '%.%'
	or mem.[2ndCity] like '%,%'
	or mem.[2ndCity] like '%-%'
	or mem.[2ndCity] like '%''%'
	or mem.[2ndCity] like '%/%')


-- ===================================================================================================
--	Failure - 2ndState Field is blank or incorrect format

INSERT INTO #Compare
Select
	85 as Measure_Definition_Code	--Failure - 2nd State is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'2nd State' as [AttributeName3]
	,65 as [AttributeSourceInfo3]
	,isnull(mem.[2ndState],'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(mem.[2ndAddressType],1) = 2
	and
	(isnull(mem.[2ndState],'') = ''
	or mem.[2ndState] like '%.%'
	or mem.[2ndState] like '%,%'
	or mem.[2ndState] like '%-%'
	or mem.[2ndState] like '%''%'
	or mem.[2ndState] like '%/%')


-- ===================================================================================================
--	Failure - 2ndZip Field is blank or less than 5 digits

INSERT INTO #Compare
Select
	86 as Measure_Definition_Code	--Failure - 2nd Zip is blank or less than 5 digits' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'2nd Zip' as [AttributeName3]
	,66 as [AttributeSourceInfo3]
	,isnull(mem.[2ndZip],'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	isnull(mem.[2ndAddressType],1) = 2
	and
	(isnull(mem.[2ndZip],'') = ''
	or Len(mem.[2ndZip]) < 5)


-- ===================================================================================================
--	Failure - BillingEntity Field is blank or does not match plan structure

INSERT INTO #Compare
Select
	87 as Measure_Definition_Code	--Failure - Billing Profile ID is blank or does not match plan structure' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Billing Profile ID' as [AttributeName3]
	,54 as [AttributeSourceInfo3]
	,isnull(mem.BillingEntity,'') as [AttributeValue3]
	,'Group' as [AttributeName4]
	,15 as [AttributeSourceInfo4]
	,isnull(gp.GRGR_ID,'') as [AttributeValue4]
	,'Plan ID' as [AttributeName5]
	,32 as [AttributeSourceInfo5]
	,isnull(en.PlanID,'') as [AttributeValue5]
	,'PBP' as [AttributeName6]
	,50 as [AttributeSourceInfo6]
	,isnull(en.PBP,'') as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
	Left Join dbo.Groups gp with (nolock)
		on mem.GroupID = gp.GroupID
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	((isnull(mem.BillingEntity,'') = '' and gp.GRGR_ID not in ('GA000002','GA000003','GA000004'))
	or (en.PBP = '803' and mem.BillingEntity <> 'X008')
	or (en.PlanID+en.PBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864038','H3864039','H4754004','H4754007','H4754009','H4754011') and gp.GRGR_ID not in ('GA000002','GA000003','GA000004','GA000005','GA000006') and mem.MedicalProductID <> 'AM110271' and mem.BillingEntity not in ('X005','X006','X007'))
	or (en.PlanID+en.PBP = 'H3864027' and isnull(mem.DentalProductID,'') = '' and gp.GRGR_ID not in ('GA000002','GA000003','GA000004','GA000005','GA000006') and mem.MedicalProductID = 'AM110271' and mem.BillingEntity <> 'X009')
	or (en.PlanID+en.PBP = 'H3864027' and isnull(mem.DentalProductID,'') <> '' and gp.GRGR_ID not in ('GA000002','GA000003','GA000004','GA000005','GA000006') and mem.MedicalProductID = 'AM110271' and mem.BillingEntity not in ('X005','X006','X007'))
	or (en.PlanID+en.PBP in ('H3864002','H3864030','H3864035','H3864037','H3864040','H4754006','H4754012') and isnull(mem.DentalProductID,'') = '' and gp.GRGR_ID not in ('GA000002','GA000003','GA000004','GA000005','GA000006') and mem.BillingEntity <> 'X010')
	or (en.PlanID+en.PBP in ('H3864037','H3864040') and isnull(mem.DentalProductID,'') <> '' and gp.GRGR_ID not in ('GA000002','GA000003','GA000004','GA000005','GA000006') and mem.BillingEntity not in ('X005','X006','X007'))
	or (en.PlanID+en.PBP in ('H3864002','H3864030','H3864035','H4754006','H4754012') and isnull(mem.DentalProductID,'') <> '' and gp.GRGR_ID not in ('GA000002','GA000003','GA000004','GA000005','GA000006') and mem.BillingEntity not in ('X001','X002','X003'))
	or (en.PlanID+en.PBP in ('H4754008') and gp.GRGR_ID not in ('GA000002','GA000003','GA000004','GA000005','GA000006') and mem.BillingEntity not in ('X001','X002','X003'))
	or (gp.GRGR_ID in ('GA000002','GA000003','GA000004') and isnull(mem.BillingEntity,'') <> '')
	or (gp.GRGR_ID in ('GA000005','GA000006') and isnull(mem.BillingEntity,'') <> 'X011'))


---- ===================================================================================================
----	Failure - PartAEff Field is blank

--INSERT INTO #Compare
--Select
--	88 as Measure_Definition_Code	--Failure - Plan Part A Effective Date is blank' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'Plan Part A Effective Date' as [AttributeName3]
--	,67 as [AttributeSourceInfo3]
--	,isnull(Convert(varchar(10),mem.PartAEff,101),'') as [AttributeValue3]
--	,NULL as [AttributeName4]
--	,NULL as [AttributeSourceInfo4]
--	,NULL as [AttributeValue4]
--	,NULL as [AttributeName5]
--	,NULL as [AttributeSourceInfo5]
--	,NULL as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en
--	Join dbo.tbMemberInfo mem
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	isnull(mem.PartAEff,'') = ''


---- ===================================================================================================
----	Failure - PartBEff Field is blank

--INSERT INTO #Compare
--Select
--	89 as Measure_Definition_Code	--Failure - Plan Part B Effective Date is blank' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'Plan Part B Effective Date' as [AttributeName3]
--	,68 as [AttributeSourceInfo3]
--	,isnull(Convert(varchar(10),mem.PartBEff,101),'') as [AttributeValue3]
--	,NULL as [AttributeName4]
--	,NULL as [AttributeSourceInfo4]
--	,NULL as [AttributeValue4]
--	,NULL as [AttributeName5]
--	,NULL as [AttributeSourceInfo5]
--	,NULL as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en
--	Join dbo.tbMemberInfo mem
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	isnull(mem.PartBEff,'') = ''


---- ===================================================================================================
----	Failure - PartDEff Field is blank for Part D Plan or is not blank for non-Part D Plan

--INSERT INTO #Compare
--Select
--	90 as Measure_Definition_Code	--Failure - Plan Part D Effective Date is blank for Part D Plan or is not blank for non-Part D Plan' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'Plan Part D Effective Date' as [AttributeName3]
--	,69 as [AttributeSourceInfo3]
--	,isnull(Convert(varchar(10),mem.PartDEff,101),'') as [AttributeValue3]
--	,'Plan ID' as [AttributeName4]
--	,32 as [AttributeSourceInfo4]
--	,isnull(en.PlanID,'') as [AttributeValue4]
--	,'PBP' as [AttributeName5]
--	,50 as [AttributeSourceInfo5]
--	,isnull(en.PBP,'') as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en
--	Join dbo.tbMemberInfo mem
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	((en.PlanID+en.PBP in ('H3864006','H3864007','H3864014','H3864015','H3864016','H4754001','H4754002','H4754004')
--	and	isnull(mem.PartDEff,'') = '')
--	or
--	(en.PlanID+en.PBP not in ('H3864006','H3864007','H3864014','H3864015','H3864016','H4754001','H4754002','H4754004')
--	and	isnull(mem.PartDEff,'') <> ''))



---- ===================================================================================================
----	Failure - RxID Field is blank or does not match Member ID for Part D Plan (check PBPs with Rx)

--INSERT INTO #Compare
--Select
--	91 as Measure_Definition_Code	--Failure - Rx ID is blank or does not match Member ID for Part D Plan' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'Rx ID' as [AttributeName3]
--	,24 as [AttributeSourceInfo3]
--	,isnull(mem.RxID,'') as [AttributeValue3]
--	,NULL as [AttributeName4]
--	,NULL as [AttributeSourceInfo4]
--	,NULL as [AttributeValue4]
--	,NULL as [AttributeName5]
--	,NULL as [AttributeSourceInfo5]
--	,NULL as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en with (nolock)
--	Join dbo.tbMemberInfo mem with (nolock)
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	(en.PlanID+en.PBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864803','H4754004','H4754007','H4754009','H4754011')
--	and
--	(isnull(mem.RxID,'') = ''
--	or
--	en.MemberID <> isnull(mem.RxID,'')))


---- ===================================================================================================
----	Failure - RxGroup Field is blank or incorrect for Plan (check all PBPs)

--INSERT INTO #Compare
--Select
--	92 as Measure_Definition_Code	--Failure - Rx Group is blank or is not correct for Plan' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'Rx Group' as [AttributeName3]
--	,27 as [AttributeSourceInfo3]
--	,isnull(mem.RxGroupID,'') as [AttributeValue3]
--	,'Plan ID' as [AttributeName4]
--	,32 as [AttributeSourceInfo4]
--	,isnull(en.PlanID,'') as [AttributeValue4]
--	,'PBP' as [AttributeName5]
--	,50 as [AttributeSourceInfo5]
--	,isnull(en.PBP,'') as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en with (nolock)
--	Join dbo.tbMemberInfo mem with (nolock)
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	en.PlanID+en.PBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864803','H4754004','H4754007','H4754009','H4754011')
--	and
--	Case
--		When en.PlanID+en.PBP in ('H3864803') Then 'RX8630'
--		When en.PlanID+en.PBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040') Then 'RX8631'
--		When en.PlanID+en.PBP in ('H4754004','H4754007','H4754009','H4754011') Then 'RX8632'
--		Else ''
--	End <> isnull(mem.RxGroupID,'')


---- ===================================================================================================
----	Failure - RxBIN Field is blank or incorrect for Plan (check all PBPs)

--INSERT INTO #Compare
--Select
--	93 as Measure_Definition_Code	--Failure - Rx BIN is blank or is not correct for Plan' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'Rx BIN' as [AttributeName3]
--	,29 as [AttributeSourceInfo3]
--	,isnull(mem.RxBIN,'') as [AttributeValue3]
--	,'Plan ID' as [AttributeName4]
--	,32 as [AttributeSourceInfo4]
--	,isnull(en.PlanID,'') as [AttributeValue4]
--	,'PBP' as [AttributeName5]
--	,50 as [AttributeSourceInfo5]
--	,isnull(en.PBP,'') as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en with (nolock)
--	Join dbo.tbMemberInfo mem with (nolock)
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	en.PlanID+en.PBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864803','H4754004','H4754007','H4754009','H4754011')
--	and
--	isnull(mem.RxBIN,'') <> '004336'


---- ===================================================================================================
----	Failure - RxPCN Field is blank or incorrect for Plan (check all PBPs)

--INSERT INTO #Compare
--Select
--	94 as Measure_Definition_Code	--Failure - Rx PCN is blank or is not correct for Plan' as ErrorDescription
--	,1 as Numerator
--	,NULL as Denominator
--	,'HICN' as [AttributeName1]
--	,40 as [AttributeSourceInfo1]
--	,en.HIC as [AttributeValue1]
--	,'MemberID' as [AttributeName2]
--	,41 as [AttributeSourceInfo2]
--	,en.MemberID as [AttributeValue2]
--	,'Rx PCN' as [AttributeName3]
--	,31 as [AttributeSourceInfo3]
--	,isnull(mem.RxPCN,'') as [AttributeValue3]
--	,'Plan ID' as [AttributeName4]
--	,32 as [AttributeSourceInfo4]
--	,isnull(en.PlanID,'') as [AttributeValue4]
--	,'PBP' as [AttributeName5]
--	,50 as [AttributeSourceInfo5]
--	,isnull(en.PBP,'') as [AttributeValue5]
--	,NULL as [AttributeName6]
--	,NULL as [AttributeSourceInfo6]
--	,NULL as [AttributeValue6]
--	,@theDate as PeriodDateStart
--	,@theDate as PeriodDateEnd
--	,0 as Deleted
--	,null as Comments	
--From dbo.tbEENRLMembers en with (nolock)
--	Join dbo.tbMemberInfo mem with (nolock)
--		on en.MemCodNum = mem.MemCodNum
--Where
--	Getdate() between en.CurrentEffDate and en.TermDate
--	and
--	en.PlanID+en.PBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864803','H4754004','H4754007','H4754009','H4754011')
--	and
--	Case
--		When en.PlanID+en.PBP in ('H3864002','H3864030','H4754006','H4754008','H4754012') Then 'ADV'
--		When en.PlanID+en.PBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864803','H4754004','H4754007','H4754009','H4754011') Then 'MEDDADV'
--		Else ''
--	End <> isnull(mem.RxPCN,'')



-- ===================================================================================================
--	Failure - Dental Effective Date is blank or incorrect format

INSERT INTO #Compare
Select
	99 as Measure_Definition_Code	--Failure - 'Dental Effective Date is blank or incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Dental Effective Date' as [AttributeName3]
	,75 as [AttributeSourceInfo3]
	,isnull(en.Plan2,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	((isnull(mem.DentalProductID,'') <> ''
	and
	isnull(en.Plan2,'') = '')
	or
	(Substring(en.Plan2,3,1) <> '/'
	or Substring(en.Plan2,6,1) <> '/'
	or Len(en.Plan2) < 10
	or isdate(isnull(en.Plan2,'1/1/1900')) <> 1))



-- ===================================================================================================
--	Failure - Dental Term Date incorrect format

INSERT INTO #Compare
Select
	100 as Measure_Definition_Code	--Failure - 'Dental Term Date incorrect format' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Dental Term Date' as [AttributeName3]
	,76 as [AttributeSourceInfo3]
	,isnull(en.Plan3,'') as [AttributeValue3]
	,NULL as [AttributeName4]
	,NULL as [AttributeSourceInfo4]
	,NULL as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(Substring(en.Plan3,3,1) <> '/'
	or Substring(en.Plan3,6,1) <> '/'
	or Len(en.Plan3) < 10
	or isdate(isnull(en.Plan3,'1/1/1900')) <> 1)


-- ===================================================================================================
--	Failure - Dental Product ID is blank when Dental Effective Date is not blank

INSERT INTO #Compare
Select
	101 as Measure_Definition_Code	--Failure - 'Dental Product ID is blank when Dental Effective Date is not blank' as ErrorDescription
	,1 as Numerator
	,NULL as Denominator
	,'HICN' as [AttributeName1]
	,40 as [AttributeSourceInfo1]
	,en.HIC as [AttributeValue1]
	,'MemberID' as [AttributeName2]
	,41 as [AttributeSourceInfo2]
	,en.MemberID as [AttributeValue2]
	,'Dental Product ID' as [AttributeName3]
	,77 as [AttributeSourceInfo3]
	,isnull(mem.DentalProductID,'') as [AttributeValue3]
	,'Dental Effective Date' as [AttributeName4]
	,75 as [AttributeSourceInfo4]
	,isnull(en.Plan2,'') as [AttributeValue4]
	,NULL as [AttributeName5]
	,NULL as [AttributeSourceInfo5]
	,NULL as [AttributeValue5]
	,NULL as [AttributeName6]
	,NULL as [AttributeSourceInfo6]
	,NULL as [AttributeValue6]
	,@theDate as PeriodDateStart
	,@theDate as PeriodDateEnd
	,0 as Deleted
	,null as Comments	
From dbo.tbEENRLMembers en with (nolock)
	Join dbo.tbMemberInfo mem with (nolock)
		on en.MemCodNum = mem.MemCodNum
Where
	Getdate() between en.CurrentEffDate and en.TermDate
	and
	(isnull(mem.DentalProductID,'') = ''
	and isnull(en.Plan2,'') <> ''
	and isnull(en.Plan3,'') = '')



-- ===================================================================================================
-- = Insert dummy record where record does not exist												 =
-- ===================================================================================================

	declare @measureDefCode bigint
	
	set @measureDefCode = 48
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 49
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 50
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 51
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 52
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 53
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 54
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 55
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 56
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 57
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 58
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 59
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 60
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 61
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 62
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 63
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 64
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 65
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 66
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 67
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 68
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 69
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 70
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 71
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 72
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 73
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 74
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 75
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 76
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 77
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 78
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 79
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 80
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 81
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 82
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 83
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 84
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 85
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 86
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 87
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 88
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 89
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 90
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 91
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 92
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	--set @measureDefCode = 93
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	--set @measureDefCode = 94
	--INSERT INTO #Compare
	--	Select
	--		@measureDefCode as Measure_Definition_Code	
	--		,0 as Numerator
	--		,NULL as Denominator
	--		,'No Results' as [AttributeName1]
	--		,0 as [AttributeSourceInfo1]
	--		,'No Results' as [AttributeValue1]
	--		,null as [AttributeName2]
	--		,null as [AttributeSourceInfo2]
	--		,null as [AttributeValue2]
	--		,null as [AttributeName3]
	--		,null as [AttributeSourceInfo3]
	--		,null as [AttributeValue3]
	--		,null as [AttributeName4]
	--		,null as [AttributeSourceInfo4]
	--		,null as [AttributeValue4]
	--		,null as [AttributeName5]
	--		,null as [AttributeSourceInfo5]
	--		,null as [AttributeValue5]
	--		,NULL as [AttributeName6]
	--		,NULL as [AttributeSourceInfo6]
	--		,NULL as [AttributeValue6]
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	set @measureDefCode = 99
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	set @measureDefCode = 100
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	set @measureDefCode = 101
	INSERT INTO #Compare
		Select
			@measureDefCode as Measure_Definition_Code	
			,0 as Numerator
			,NULL as Denominator
			,'No Results' as [AttributeName1]
			,0 as [AttributeSourceInfo1]
			,'No Results' as [AttributeValue1]
			,null as [AttributeName2]
			,null as [AttributeSourceInfo2]
			,null as [AttributeValue2]
			,null as [AttributeName3]
			,null as [AttributeSourceInfo3]
			,null as [AttributeValue3]
			,null as [AttributeName4]
			,null as [AttributeSourceInfo4]
			,null as [AttributeValue4]
			,null as [AttributeName5]
			,null as [AttributeSourceInfo5]
			,null as [AttributeValue5]
			,NULL as [AttributeName6]
			,NULL as [AttributeSourceInfo6]
			,NULL as [AttributeValue6]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)


Select *
From #Compare

	
-- ===================================================================================================
-- = Clean up						                                                                 =
-- ===================================================================================================

Drop Table #Compare


END



GO


