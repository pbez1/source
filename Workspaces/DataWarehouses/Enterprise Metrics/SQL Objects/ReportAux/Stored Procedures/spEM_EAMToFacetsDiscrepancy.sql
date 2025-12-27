USE [ReportAux]
GO

/****** Object:  StoredProcedure [dbo].[spEM_EAMToFacetsDiscrepancy]    Script Date: 9/11/2014 11:35:47 AM ******/
DROP PROCEDURE [dbo].[spEM_EAMToFacetsDiscrepancy]
GO

/****** Object:  StoredProcedure [dbo].[spEM_EAMToFacetsDiscrepancy]    Script Date: 9/11/2014 11:35:47 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/***************************************************************************************************
 * Procedure       : spEM_EAMToFacetsDiscrepancy
 * Purpose         : The Purpose of this sp is to report discrepencies at the field level between
				     EAM and FACETS and to format them for input into the Enterprise Metrics system
 * Notes           : This sp should be deployed in ReportAux db
 * Created         : James Hanson, 4/23/2013
 *--------------------------------------------------------------------------------------------------
 * Modified     Vrs      Author     Description
 *--------------------------------------------------------------------------------------------------
 * 7/8/2013		2		Daniel Bower	Add 4 new measures for Mailing Address
 * 12/19/2013	3		Daniel Bower	Add new measures for Dental
 * 6/9/2015		4		Daniel Bower	Add filter to look for active Dental eligiblity in Facets
 * 08/04/2016        Jeff Stevens   HD#169356 - Updated to compare only first 5 digits of zip code
 * 12/29/2016        Jeff Stevens   Added 2017 plans
 * 07/03/2017        Jeff Stevens   HD#170230 - Downgraded 26 and 95 to warning, added 501 and 502
 * 12/27/2017	5		Daniel Bower	Update for 2018 Plan Year
 * 5/20/2019	6		Daniel Bower	Updates for HD 190394 to suspend several tests and update the Part D plans
 * 10/03/2019	7		Daniel Bower	Update for 2020 Plan Year
 *
 ***************************************************************************************************/
 /*
	24	Critical - Active Member ID in EAM does not exist in Facets
	25	Critical - Active Member in Facets is not Active in EAM
	26	Warning - Address 1 & 2 in EAM does not match Address 1 & 2 in Facets
	27	Failure - City in EAM does not match City in Facets
	29	Failure - Hospice Effective Date in EAM does not match Hospice Event in Facets
	30	Failure - Hospice Term Date in EAM does not match Hospice Event in Facets
	31	Failure - Plan ID in EAM does not match SCCC Event Contract in Facets
	32	Failure - Rx BIN in EAM does not match Rx BIN in Facets
	33	Failure - Rx Group in EAM does not match Rx Group in Facets
	34	Failure - Rx PCN in EAM does not match Rx PCN in Facets
	35	Failure - State in EAM does not match State in Facets
	36	Failure - Zip Code in EAM does not match Zip Code in Facets
	37	Warning - PCP ID in EAM does not match PCP ID in Facets
	39	Warning - Rx ID in EAM does not match Rx ID in Facets
	40	Failure - Effective Date in EAM does not match Effective Date in Facets
	41	Critical - Member ID in EAM does not match Subscriber ID in Facets
	42	Critical - HICN in EAM does not match HICN in Facets
	43	Failure - Group in EAM does not match Group in Facets
	44	Failure - SubGroup in EAM does not match SubGroup in Facets
	45	Failure - Class in EAM does not match Class in Facets
	46	Failure - Medical ID in EAM does not match Plan in Facets
	47	Failure - Pharmacy ID in EAM does not match Plan in Facets
	95	Warning - Mailing Address 1 & 2 in EAM does not match Mailing Address 1 & 2 in Facets
	96	Failure - Mailing City in EAM does not match Mailing City in Facets
	97	Failure - Mailing State in EAM does not match Mailing State in Facets
	98	Failure - Mailing Zip Code in EAM does not match Mailing Zip Code in Facets
	102	Failure - Dental ID in EAM does not match Plan in Facets
	501	Failure - First 7 characters of Address 1 does not match between EAM and Facets
	502	Failure - First 7 characters of Mailing Address 1 does not match between EAM and Facets
*/

CREATE PROCEDURE [dbo].[spEM_EAMToFacetsDiscrepancy]
AS
BEGIN

	declare @theDate datetime
	set @theDate = getdate()

-- ===================================================================================================
-- = Initialization of tables and creation of global variables                                       =
-- ===================================================================================================



-- ===================================================================================================
-- = Insert active Medicare members	from EAM						                                 =
-- ===================================================================================================

--  Insert active EAM members into #eam table

    Select
		Ltrim(Rtrim(en.HIC)) as EAMHICN
		,Ltrim(Rtrim(en.MemberID)) as EAMMemberID
		,en.PlanID as EAMPlanID
		,en.PBP as EAMPBP
		,es.StartDate as EAMEffectiveDate
		,Ltrim(Rtrim(mem.Address1)) as EAMAddress1
		,Ltrim(Rtrim(mem.Address2)) as EAMAddress2
		,Ltrim(Rtrim(mem.City)) as EAMCity
		,Ltrim(Rtrim(mem.[State])) as EAMState
		,Ltrim(Rtrim(mem.Zip)) as EAMZip
		,Case
			When isnull(Ltrim(Rtrim(mem.[2ndAddress1])),'') = ''
				Then Ltrim(Rtrim(mem.Address1))
				Else Ltrim(Rtrim(mem.[2ndAddress1]))
		End as EAMMailingAddress1
		,Case
			When isnull(Ltrim(Rtrim(mem.[2ndAddress1])),'') = ''
				Then isnull(Ltrim(Rtrim(mem.Address2)),'')
				Else isnull(Ltrim(Rtrim(mem.[2ndAddress2])),'')
		End as EAMMailingAddress2
		,Case
			When isnull(Ltrim(Rtrim(mem.[2ndAddress1])),'') = ''
				Then Ltrim(Rtrim(mem.City))
				Else Ltrim(Rtrim(mem.[2ndCity]))
		End as EAMMailingCity
		,Case
			When isnull(Ltrim(Rtrim(mem.[2ndAddress1])),'') = ''
				Then Ltrim(Rtrim(mem.[State]))
				Else Ltrim(Rtrim(mem.[2ndState]))
		End as EAMMailingState
		,Case
			When isnull(Ltrim(Rtrim(mem.[2ndAddress1])),'') = ''
				Then Ltrim(Rtrim(mem.Zip))
				Else Ltrim(Rtrim(mem.[2ndZip]))
		End as EAMMailingZip
		,gp.GRGR_ID as EAMGroup
		,sgp.SGSG_ID as EAMSubGroup
		,cl.CSCS_ID as EAMClass
		,mem.MedicalProductID as EAMMedicalID
		,mem.PharmacyProductID as EAMPharmacyID
		,mem.DentalProductID as EAMDentalID
		,en.MemberStatus as EAMMemberStatus
		,tr.TransStatus as EAMTransStatus
		,mem.RxID as EAMRxID
		,Case
			When isnull(mem.RxGroupID,'') = 'RX6157' Then '6157'
			When isnull(mem.RxGroupID,'') = 'RX8630' Then '8630'
			When isnull(mem.RxGroupID,'') = 'RX8631' Then '8631'
			When isnull(mem.RxGroupID,'') = 'RX8632' Then '8632'
			Else isnull(mem.RxGroupID,'')
		End  as EAMRxGroupID
		,Case
			When isnull(mem.RxBIN,'') = '003858' Then '3858'
			When isnull(mem.RxBIN,'') = '004336' Then '4436'
			Else isnull(mem.RxBIN,'')
		End as EAMRxBIN
		,Case
			When isnull(mem.RxBIN,'') = '003858' Then '3858'
			When isnull(mem.RxBIN,'') = '004336' Then '4336'
			Else isnull(mem.RxBIN,'')
		End as EAMRxBIN2
		,Case
			When isnull(mem.RxPCN,'') = 'MEDDADV'
				Then 'MEDD'
				Else ISNULL(mem.RxPCN,'')
		End as EAMRxPCN
		,Case
			When isnull(Replace(en.Plan7,' ',''),'') = ''
				Then Null
				Else Ltrim(Rtrim(en.Plan7))
		End as HospiceStart
		,Case
			When isnull(Replace(en.Plan9,' ',''),'') = ''
				Then Null
				Else Ltrim(Rtrim(en.Plan9))
		End as HospiceEnd
		,isnull(pcp.Value,'') as PCPID
		,isnull(pcp.EndDate,'1/1/1900') as PCPTerm
		,Case
			When isdate(isnull(en.Plan3,'12/31/9999')) = 1
				Then isnull(en.Plan3,'12/31/9999')
				Else '1/1/1900'
		End as EAMDentalTerm
	Into #EAMActiveMember
	From EAM.dbo.tbEENRLMembers en with (nolock)
		Join EAM.dbo.tbMemberInfo mem with (nolock)
			on en.MemCodNum = mem.MemCodNum
		Left Join EAM.dbo.Groups gp with (nolock)
			on mem.GroupID = gp.GroupID
		Left Join EAM.dbo.SubGroups sgp with (nolock)
			on mem.SubGroupID = sgp.SubGroupID
		Left Join EAM.dbo.Classes cl with (nolock)
			on mem.ClassID = cl.ClassID
		Left Join EAM.dbo.tbENRLSpans es with (nolock)
			on en.MemCodNum = es.MemCodNum
			and es.SpanType = 'PBP'
			and es.EndDate = (Select Max(es1.EndDate)
								From EAM.dbo.tbENRLSpans es1 with (nolock)
								Where es1.SpanType = 'PBP'
									and es.MemCodNum = es1.MemCodNum)
		Left Join EAM.dbo.tbENRLSpans pcp with (nolock)
			on en.MemCodNum = pcp.MemCodNum
			and pcp.SpanType = 'PCP1'
			and pcp.EndDate = (Select Max(pcp1.EndDate)
								From EAM.dbo.tbENRLSpans pcp1 with (nolock)
								Where pcp1.SpanType = 'PCP1'
									and pcp.MemCodNum = pcp1.MemCodNum)
		Left Join EAM.dbo.tbTransactions tr with (nolock)
			on en.MemCodNum = tr.MemCodNum
			and tr.TransCode = 61
			and tr.TransStatus = 4
	Where
		Getdate() <= en.TermDate


-- ===================================================================================================
-- = Insert active Medicare members	from Facets						                                 =
-- ===================================================================================================

--  Insert active Facets members into #FacetsActiveMember table

	Select
		fmem.MEME_HICN
		,fsb.SBSB_ID
	Into #FacetsActiveMember
	From FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
		Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
			on fmem.SBSB_CK = fsb.SBSB_CK
		Join FACETS.dbo.CMC_MEPE_PRCS_ELIG fel with (nolock)
			on fmem.MEME_CK = fel.MEME_CK
		Join FACETS.dbo.CMC_GRGR_GROUP fgp with (nolock)
			on fel.GRGR_CK = fgp.GRGR_CK
	Where
		fel.MEPE_ELIG_IND = 'Y'
		and
		fel.CSPD_CAT = 'M'
		and
		fel.MEPE_EFF_DT <> fel.MEPE_TERM_DT
		and
		Getdate() <= fel.MEPE_TERM_DT
		and
		Substring(fgp.GRGR_ID,1,2) in ('NA','GA')


-- ===================================================================================================
-- = Compare EAM fields to Facets fields									                         =
-- ===================================================================================================

--  Compare EAM fields to Facets fields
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
	[PeriodDateStart] [datetime] NULL,
	[PeriodDateEnd] [datetime] NULL,
	[Deleted] [tinyint] NULL,
	[Comments] [varchar](max) NULL
)


	INSERT INTO #Compare
    Select
			Measure_Definition_Code
			,Numerator
			,Denominator
			
			,[AttributeName1]
			,[AttributeSourceInfo1]
			,[AttributeValue1]
			
			,[AttributeName2]
			,[AttributeSourceInfo2]
			,[AttributeValue2]
			
			,[AttributeName3]
			,[AttributeSourceInfo3]
			,[AttributeValue3]
			
			,[AttributeName4]
			,[AttributeSourceInfo4]
			,[AttributeValue4]

			,PeriodDateStart
			,PeriodDateEnd
			,Deleted
			,Comments
	
	From (

-- ===================================================================================================
--	Critical - Active Member ID in EAM does not exist in Facets
		Select
			24 as Measure_Definition_Code	--Critical - Active Member ID in EAM does not exist in Facets' as ErrorDescription
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			,'Facets MemberID' as [AttributeName3]
			,3 as [AttributeSourceInfo3]
			,fsb.SBSB_ID as [AttributeValue3]
			,NULL as [AttributeName4]
			,NULL as [AttributeSourceInfo4]
			,NULL as [AttributeValue4]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
			
		From #EAMActiveMember em
			Left Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
		Where
			isnull(em.EAMMemberID,'') <> isnull(fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS,'')
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null
	
	Union All
-- ===================================================================================================
--	Critical - Member ID in EAM does not match Subscriber ID in Facets
		Select
			41 as Measure_Definition_Code	--Critical - Member ID in EAM does not match Subscriber ID in Facets' 
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,isnull(em.EAMMemberID,'') as [AttributeValue2]
			,'Facets MemberID' as [AttributeName3]
			,3 as [AttributeSourceInfo3]
			,isnull(fsb.SBSB_ID,'') as [AttributeValue3]
			,NULL as [AttributeName4]
			,NULL as [AttributeSourceInfo4]
			,NULL as [AttributeValue4]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Left Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on em.EAMHICN = fmem.MEME_HICN Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on fmem.SBSB_CK = fsb.SBSB_CK
			Join FACETS.dbo.CMC_MEPE_PRCS_ELIG fel with (nolock)
				on fmem.MEME_CK = fel.MEME_CK
				and fel.MEPE_ELIG_IND = 'Y'
				and fel.CSPD_CAT = 'M'
				and fel.MEPE_EFF_DT <> fel.MEPE_TERM_DT
				and Getdate() <= fel.MEPE_TERM_DT
			Join FACETS.dbo.CMC_GRGR_GROUP fgp with (nolock)
				on fel.GRGR_CK = fgp.GRGR_CK
				and Substring(fgp.GRGR_ID,1,2) in ('NA','GA')
		Where
			isnull(em.EAMMemberID,'') <> isnull(fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS,'')

			
		Union All
-- ===================================================================================================
--Critical - Active Member in Facets is not Active in EAM
		select
			25 as Measure_Definition_Code	--Critical - Active Member in Facets is not Active in EAM
			,1 as Numerator
			,NULL as Denominator
			,'HICN' as [AttributeName1]
			,4 as [AttributeSourceInfo1]
			,fm.MEME_HICN Collate SQL_Latin1_General_CP1_CI_AS as [AttributeValue1]
			,'Facets MemberID' as [AttributeName2]
			,3 as [AttributeSourceInfo2]
			,isnull(fm.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS,'') as [AttributeValue2]
			,'EAM MemberID' as [AttributeName3]
			,2 as [AttributeSourceInfo3]
			,isnull(em.EAMMemberID Collate SQL_Latin1_General_CP1_CI_AS,'') as [AttributeValue3]
			,NULL as [AttributeName4]
			,NULL as [AttributeSourceInfo4]
			,NULL as [AttributeValue4]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #FacetsActiveMember fm
			Left Join #EAMActiveMember em
				on em.EAMMemberID = fm.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
		Where
			isnull(em.EAMMemberID,'') <> isnull(fm.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS,'')
	
		Union All
-- ===================================================================================================
--Critical - HICN in EAM does not match HICN in Facets

		Select
			42 as Measure_Definition_Code	--Critical - Member ID in EAM does not match Subscriber ID in Facets' 
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN Collate SQL_Latin1_General_CP1_CI_AS as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,isnull(em.EAMMemberID Collate SQL_Latin1_General_CP1_CI_AS,'') as [AttributeValue2]
			,'Facets HICN' as [AttributeName3]
			,4 as [AttributeSourceInfo3]
			,isnull(fmem.MEME_HICN Collate SQL_Latin1_General_CP1_CI_AS,'') as [AttributeValue3]
			,NULL as [AttributeName4]
			,NULL as [AttributeSourceInfo4]
			,NULL as [AttributeValue4]
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
		Where
			isnull(em.EAMHICN,'') <> isnull(fmem.MEME_HICN Collate SQL_Latin1_General_CP1_CI_AS,'')

	
		Union All
-- ===================================================================================================	
--Failure - Effective Date in EAM does not match Effective Date in Facets

		Select
			40 as Measure_Definition_Code	--Critical - Member ID in EAM does not match Subscriber ID in Facets' 
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Effective Date' as [AttributeName3]
			,5 as [AttributeSourceInfo3]
			,isnull(Convert(varchar(10),em.EAMEffectiveDate,101),'') as [AttributeValue3]
			
			,'Facets Effective Date' as [AttributeName4]
			,6 as [AttributeSourceInfo4]
			,Case
				When em.EAMEffectiveDate <> fmd.MEMD_HCFA_EFF_DT
					Then isnull(Convert(varchar(10),fmd.MEMD_HCFA_EFF_DT,101),'')
					Else 'No Active Eligibility Span'
			End as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEMD_MECR_DETL fmd with (nolock)
				on fmem.MEME_CK = fmd.MEME_CK
				and fmd.MEMD_EVENT_CD = 'PBP'
				and getdate() <= fmd.MEMD_HCFA_TERM_DT
			Left Join FACETS.dbo.CMC_MEPE_PRCS_ELIG el with (nolock)
				on fmem.MEME_CK = el.MEME_CK
				and el.CSPD_CAT = 'M'
				and el.MEPE_ELIG_IND = 'Y'
				and Getdate() <= el.MEPE_TERM_DT
		Where
			(em.EAMEffectiveDate <> fmd.MEMD_HCFA_EFF_DT
			and
			Abs(Datediff(mm,em.EAMEffectiveDate,fmd.MEMD_HCFA_EFF_DT)) <= 6)
			or
			isnull(el.CSPI_ID,'') = ''
	
		Union All
-- ===================================================================================================	
--	Warning - Address 1 & 2 in EAM does not match Address 1 & 2 in Facets
		Select
			26 as Measure_Definition_Code	--Warning - Address 1 & 2 in EAM does not match Address 1 & 2 in Facets 
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]

			,'EAM Address 1 & 2' as [AttributeName3]
			,7 as [AttributeSourceInfo3]
			,Case
				When (isnull(em.EAMAddress1,'') <> '' and isnull(em.EAMAddress2,'') = '') 
					Then isnull(em.EAMAddress1,'')
					Else isnull(em.EAMAddress1,'')+' '+isnull(em.EAMAddress2,'')
			End as [AttributeValue3]
			
			,'Facets Address 1 & 2' as [AttributeName4]
			,8 as [AttributeSourceInfo4]
			,Case
				When (isnull(fad.SBAD_ADDR1,'') <> '' and isnull(fad.SBAD_ADDR2,'') = '')
					Then isnull(Ltrim(Rtrim(fad.SBAD_ADDR1)),'')
					Else isnull(Ltrim(Rtrim(fad.SBAD_ADDR1)),'')+' '+isnull(Ltrim(Rtrim(fad.SBAD_ADDR2)),'')
			End as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_HOME = fad.SBAD_TYPE
		Where
			Replace(isnull(em.EAMAddress1,'')+isnull(em.EAMAddress2,''),' ','') <> Replace(isnull(fad.SBAD_ADDR1 Collate SQL_Latin1_General_CP1_CI_AS,'')+isnull(fad.SBAD_ADDR2 Collate SQL_Latin1_General_CP1_CI_AS,''),' ','')
	
		Union All
-- ===================================================================================================	
--	Failure - City in EAM does not match City in Facets
		Select
			27 as Measure_Definition_Code	--Failure - City in EAM does not match City in Facets
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM City' as [AttributeName3]
			,10 as [AttributeSourceInfo3]
			,isnull(em.EAMCity,'') as [AttributeValue3]
			
			,'Facets City' as [AttributeName4]
			,9 as [AttributeSourceInfo4]
			,isnull(fad.SBAD_CITY,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_HOME = fad.SBAD_TYPE
		Where
			isnull(em.EAMCity,'') <> isnull(fad.SBAD_CITY Collate SQL_Latin1_General_CP1_CI_AS,'')

		Union All
-- ===================================================================================================	
--	Failure - State in EAM does not match State in Facets
	Select
			35 as Measure_Definition_Code	--Failure - City in EAM does not match City in Facets
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM City' as [AttributeName3]
			,12 as [AttributeSourceInfo3]
			,isnull(em.EAMState,'') as [AttributeValue3]
			
			,'Facets City' as [AttributeName4]
			,11 as [AttributeSourceInfo4]
			,isnull(fad.SBAD_STATE,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_HOME = fad.SBAD_TYPE
		Where
			isnull(em.EAMState,'') <> isnull(fad.SBAD_STATE Collate SQL_Latin1_General_CP1_CI_AS,'')
	
		Union All
-- ===================================================================================================	
--	Failure - Zip Code in EAM does not match Zip Code in Facets
		Select
			36 as Measure_Definition_Code	--Failure - Zip Code in EAM does not match Zip Code in Facets
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Zip' as [AttributeName3]
			,14 as [AttributeSourceInfo3]
			,isnull(em.EAMZip,'') as [AttributeValue3]
			
			,'Facets Zip' as [AttributeName4]
			,13 as [AttributeSourceInfo4]
			,isnull(fad.SBAD_ZIP,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_HOME = fad.SBAD_TYPE
		Where
			--isnull(Replace(em.EAMZip,'-',''),'') <> isnull(fad.SBAD_ZIP Collate SQL_Latin1_General_CP1_CI_AS,'')
			isnull(left(em.EAMZip,5),'') <> isnull(left(fad.SBAD_ZIP Collate SQL_Latin1_General_CP1_CI_AS,5),'')


		Union All
-- ===================================================================================================	
--	Failure - Group in EAM does not match Group in Facets
		Select
			43 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Group ID' as [AttributeName3]
			,15 as [AttributeSourceInfo3]
			,isnull(em.EAMGroup,'') as [AttributeValue3]
			
			,'Facets Group ID' as [AttributeName4]
			,16 as [AttributeSourceInfo4]
			,isnull(fgp.GRGR_ID,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEPE_PRCS_ELIG fel with (nolock)
				on fmem.MEME_CK = fel.MEME_CK
				and fel.MEPE_ELIG_IND = 'Y'
				and fel.CSPD_CAT = 'M'
				and fel.MEPE_TERM_DT = (Select Max(fel1.MEPE_TERM_DT)
										From FACETS.dbo.CMC_MEPE_PRCS_ELIG fel1 with (nolock)
										Where fel1.MEPE_ELIG_IND = 'Y'
											and fel1.CSPD_CAT = 'M'
											and fel.MEME_CK = fel1.MEME_CK)
			Left Join FACETS.dbo.CMC_GRGR_GROUP fgp with (nolock)
				on fel.GRGR_CK = fgp.GRGR_CK
		Where
			isnull(em.EAMGroup,'') <> isnull(fgp.GRGR_ID Collate SQL_Latin1_General_CP1_CI_AS,'')
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null

			
		Union All
-- ===================================================================================================	
--	Failure - SubGroup in EAM does not match SubGroup in Facets
		Select
			44 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Subgroup ID' as [AttributeName3]
			,17 as [AttributeSourceInfo3]
			,isnull(em.EAMSubGroup,'') as [AttributeValue3]
			
			,'Facets Subgroup ID' as [AttributeName4]
			,18 as [AttributeSourceInfo4]
			,isnull(fsgp.SGSG_ID,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEPE_PRCS_ELIG fel with (nolock)
				on fmem.MEME_CK = fel.MEME_CK
				and fel.MEPE_ELIG_IND = 'Y'
				and fel.CSPD_CAT = 'M'
				and fel.MEPE_TERM_DT = (Select Max(fel1.MEPE_TERM_DT)
										From FACETS.dbo.CMC_MEPE_PRCS_ELIG fel1 with (nolock)
										Where fel1.MEPE_ELIG_IND = 'Y'
											and fel1.CSPD_CAT = 'M'
											and fel.MEME_CK = fel1.MEME_CK)
			Left Join FACETS.dbo.CMC_SGSG_SUB_GROUP fsgp with (nolock)
				on fel.SGSG_CK = fsgp.SGSG_CK
		Where
			isnull(em.EAMSubGroup,'') <> isnull(fsgp.SGSG_ID Collate SQL_Latin1_General_CP1_CI_AS,'')
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null
			
		Union All
-- ===================================================================================================		
--	Failure - Class in EAM does not match Class in Facets
		Select
			45 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Class' as [AttributeName3]
			,19 as [AttributeSourceInfo3]
			,isnull(em.EAMClass,'') as [AttributeValue3]
			
			,'Facets Class' as [AttributeName4]
			,20 as [AttributeSourceInfo4]
			,isnull(fel.CSCS_ID,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEPE_PRCS_ELIG fel with (nolock)
				on fmem.MEME_CK = fel.MEME_CK
				and fel.MEPE_ELIG_IND = 'Y'
				and fel.CSPD_CAT = 'M'
				and fel.MEPE_TERM_DT = (Select Max(fel1.MEPE_TERM_DT)
										From FACETS.dbo.CMC_MEPE_PRCS_ELIG fel1 with (nolock)
										Where fel1.MEPE_ELIG_IND = 'Y'
											and fel1.CSPD_CAT = 'M'
											and fel.MEME_CK = fel1.MEME_CK)
		Where
			isnull(em.EAMClass,'') <> isnull(fel.CSCS_ID Collate SQL_Latin1_General_CP1_CI_AS,'')
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null


	
		Union All
-- ===================================================================================================
--	Failure - Medical ID in EAM does not match Plan in Facets
		Select
			46 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Medical ID' as [AttributeName3]
			,21 as [AttributeSourceInfo3]
			,isnull(em.EAMMedicalID,'') as [AttributeValue3]
			
			,'Facets Medical ID' as [AttributeName4]
			,22 as [AttributeSourceInfo4]
			,isnull(fel.CSPI_ID,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		
	
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEPE_PRCS_ELIG fel with (nolock)
				on fmem.MEME_CK = fel.MEME_CK
				and fel.MEPE_ELIG_IND = 'Y'
				and fel.CSPD_CAT = 'M'
				and fel.MEPE_TERM_DT = (Select Max(fel1.MEPE_TERM_DT)
										From FACETS.dbo.CMC_MEPE_PRCS_ELIG fel1 with (nolock)
										Where fel1.MEPE_ELIG_IND = 'Y'
											and fel1.CSPD_CAT = 'M'
											and fel.MEME_CK = fel1.MEME_CK)
		Where
			isnull(em.EAMMedicalID,'') <> isnull(fel.CSPI_ID Collate SQL_Latin1_General_CP1_CI_AS,'')
			and	em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null

		Union All
-- ===================================================================================================	
--	Failure - Pharmacy ID in EAM does not match Plan in Facets
		Select
			47 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Pharmacy ID' as [AttributeName3]
			,23 as [AttributeSourceInfo3]
			,isnull(em.EAMPharmacyID,'') as [AttributeValue3]
			
			,'Facets Pharmacy ID' as [AttributeName4]
			,22 as [AttributeSourceInfo4]
			,isnull(fel.CSPI_ID,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEPE_PRCS_ELIG fel with (nolock)
				on fmem.MEME_CK = fel.MEME_CK
				and fel.MEPE_ELIG_IND = 'Y'
				and fel.CSPD_CAT = 'K'
				and fel.MEPE_TERM_DT = (Select Max(fel1.MEPE_TERM_DT)
										From FACETS.dbo.CMC_MEPE_PRCS_ELIG fel1 with (nolock)
										Where fel1.MEPE_ELIG_IND = 'Y'
											and fel1.CSPD_CAT = 'K'
											and fel.MEME_CK = fel1.MEME_CK)
		Where
			isnull(em.EAMPharmacyID,'') <> isnull(fel.CSPI_ID Collate SQL_Latin1_General_CP1_CI_AS,'')
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null

		Union All
-- ===================================================================================================		
--	Warning - Rx ID in EAM does not match Rx ID in Facets (check PBPs with Rx)
		Select
			39 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Rx ID' as [AttributeName3]
			,24 as [AttributeSourceInfo3]
			,isnull(em.EAMRxID,'') as [AttributeValue3]
			
			,'Facets Rx ID' as [AttributeName4]
			,25 as [AttributeSourceInfo4]
			,isnull(ev.MEMD_RX_ID,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEMD_MECR_DETL ev (nolock)
				on fmem.MEME_CK = ev.MEME_CK
				and ev.MEMD_EVENT_CD = 'PRTD'
				and getdate() <= ev.MEMD_HCFA_TERM_DT
		Where
			((em.EAMPlanID+em.EAMPBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864041','H3864803','H4754004','H4754007','H4754009','H4754011')
			and	isnull(em.EAMRxID,'') <> isnull(ev.MEMD_RX_ID Collate SQL_Latin1_General_CP1_CI_AS,'1'))
			or
			(em.EAMPlanID+em.EAMPBP not in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864041','H3864803','H4754004','H4754007','H4754009','H4754011')
			and	isnull(ev.MEMD_RX_ID Collate SQL_Latin1_General_CP1_CI_AS,'')<>''))
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null


		Union All
-- ===================================================================================================			
--	Failure - Rx Group in EAM does not match Rx Group in Facets (check PBPs with Rx)
		Select
			33 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Rx Group ID' as [AttributeName3]
			,27 as [AttributeSourceInfo3]
			,isnull(em.EAMRxGroupID,'') as [AttributeValue3]
			
			,'Facets Rx Group ID' as [AttributeName4]
			,26 as [AttributeSourceInfo4]
			,isnull(ev.MEMD_MCTR_RX_GROUP,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEMD_MECR_DETL ev (nolock)
				on fmem.MEME_CK = ev.MEME_CK
				and ev.MEMD_EVENT_CD = 'PRTD'
				and getdate() <= ev.MEMD_HCFA_TERM_DT
		Where
			((em.EAMPlanID+em.EAMPBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864041','H3864803','H4754004','H4754007','H4754009','H4754011')
			and	isnull(em.EAMRxGroupID,'') <> isnull(ev.MEMD_MCTR_RX_GROUP Collate SQL_Latin1_General_CP1_CI_AS,'1'))
			or
			(em.EAMPlanID+em.EAMPBP not in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864041','H3864803','H4754004','H4754007','H4754009','H4754011')
			and	isnull(ev.MEMD_MCTR_RX_GROUP Collate SQL_Latin1_General_CP1_CI_AS,'')<>''))
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null

		Union All
-- ===================================================================================================			
--	Failure - Rx BIN in EAM does not match Rx BIN in Facets (check PBPs with Rx)
		Select
			32 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Rx Bin' as [AttributeName3]
			,29 as [AttributeSourceInfo3]
			,isnull(em.EAMRxBIN2,'') as [AttributeValue3]
			
			,'Facets Rx Bin' as [AttributeName4]
			,28 as [AttributeSourceInfo4]
			,isnull(ev.MEMD_MCTR_RXBIN,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEMD_MECR_DETL ev (nolock)
				on fmem.MEME_CK = ev.MEME_CK
				and ev.MEMD_EVENT_CD = 'PRTD'
				and getdate() <= ev.MEMD_HCFA_TERM_DT
		Where
			((em.EAMPlanID+em.EAMPBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864041','H3864803','H4754004','H4754007','H4754009','H4754011')
			and	isnull(em.EAMRxBIN,'') <> isnull(ev.MEMD_MCTR_RXBIN Collate SQL_Latin1_General_CP1_CI_AS,'1'))
			or
			(em.EAMPlanID+em.EAMPBP not in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864041','H3864803','H4754004','H4754007','H4754009','H4754011')
			and	isnull(ev.MEMD_MCTR_RXBIN Collate SQL_Latin1_General_CP1_CI_AS,'')<>''))
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null

		Union All
-- ===================================================================================================	
--	Failure - Rx PCN in EAM does not match Rx PCN in Facets (check PBPs with Rx)
		Select
			34 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Rx PCN' as [AttributeName3]
			,31 as [AttributeSourceInfo3]
			,isnull(em.EAMRxPCN,'') as [AttributeValue3]
			
			,'Facets Rx PCN' as [AttributeName4]
			,30 as [AttributeSourceInfo4]
			,isnull(ev.MEMD_MCTR_RXPCN,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments

		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEMD_MECR_DETL ev (nolock)
				on fmem.MEME_CK = ev.MEME_CK
				and ev.MEMD_EVENT_CD = 'PRTD'
				and getdate() <= ev.MEMD_HCFA_TERM_DT
		Where
			((em.EAMPlanID+em.EAMPBP in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864041','H3864803','H4754004','H4754007','H4754009','H4754011')
			and	isnull(em.EAMRxPCN,'') <> isnull(ev.MEMD_MCTR_RXPCN Collate SQL_Latin1_General_CP1_CI_AS,'1'))
			or
			(em.EAMPlanID+em.EAMPBP not in ('H3864006','H3864014','H3864021','H3864024','H3864026','H3864027','H3864029','H3864032','H3864033','H3864034','H3864036','H3864037','H3864038','H3864039','H3864040','H3864041','H3864803','H4754004','H4754007','H4754009','H4754011')
			and	isnull(ev.MEMD_MCTR_RXPCN Collate SQL_Latin1_General_CP1_CI_AS,'')<>''))
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null


		Union All
-- ===================================================================================================	
--	Failure - Plan ID in EAM does not match SCCC Event Contract in Facets
		Select
			31 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Plan ID' as [AttributeName3]
			,32 as [AttributeSourceInfo3]
			,isnull(em.EAMPlanID,'') as [AttributeValue3]
			
			,'Facets SCCC Event Contract' as [AttributeName4]
			,33 as [AttributeSourceInfo4]
			,isnull(bg.BGBG_ID,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEMD_MECR_DETL ev (nolock)
				on fmem.MEME_CK = ev.MEME_CK
				and ev.MEMD_EVENT_CD = 'SCCC'
				and ev.MEMD_HCFA_TERM_DT >= Getdate()
			Left Join FACETS.dbo.CMC_BGBG_BIL_GROUP bg
				on ev.BGBG_CK = bg.BGBG_CK
		Where
			isnull(em.EAMPlanID,'') <> isnull(bg.BGBG_ID Collate SQL_Latin1_General_CP1_CI_AS,'')
			and em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null


--		Union All
---- ===================================================================================================	
----	Failure - Hospice Effective Date in EAM does not match Hospice Event in Facets
--		Select
--			29 as Measure_Definition_Code	
--			,1 as Numerator
--			,NULL as Denominator
--			,'HIC' as [AttributeName1]
--			,40 as [AttributeSourceInfo1]
--			,em.EAMHICN as [AttributeValue1]
--			,'EAM MemberID' as [AttributeName2]
--			,41 as [AttributeSourceInfo2]
--			,em.EAMMemberID as [AttributeValue2]
			
--			,'EAM Hospice Effective Date' as [AttributeName3]
--			,35 as [AttributeSourceInfo3]
--			,isnull(em.HospiceStart,'') as [AttributeValue3]
			
--			,'Facets Hospice Effective Date' as [AttributeName4]
--			,34 as [AttributeSourceInfo4]
--			,isnull(Convert(varchar(10),ev.MEMD_HCFA_EFF_DT,101),'') as [AttributeValue4]

--			,@theDate as PeriodDateStart
--			,@theDate as PeriodDateEnd
--			,0 as Deleted
--			,null as Comments
--		From #EAMActiveMember em
--			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
--				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
--			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
--				on fsb.SBSB_CK = fmem.SBSB_CK
--			Left Join FACETS.dbo.CMC_MEMD_MECR_DETL ev with (nolock)
--				on fmem.MEME_CK = ev.MEME_CK
--				and ev.MEMD_EVENT_CD = 'HSPC'
--				and ev.MEMD_HCFA_EFF_DT = (Select Max(ev1.MEMD_HCFA_EFF_DT)
--											From FACETS.dbo.CMC_MEMD_MECR_DETL ev1 with (nolock)
--											Where ev1.MEMD_EVENT_CD = 'HSPC'
--												and	ev.MEME_CK = ev1.MEME_CK)
--		Where
--			isnull(em.HospiceStart,'') <> isnull(Convert(varchar(10),ev.MEMD_HCFA_EFF_DT,101),'')
--			and em.EAMMemberStatus <> 1
--			and	em.EAMTransStatus is null


--		Union All
---- ===================================================================================================	
----	Failure - Hospice Term Date in EAM does not match Hospice Event in Facets
--		Select
--			30 as Measure_Definition_Code	
--			,1 as Numerator
--			,NULL as Denominator
--			,'HIC' as [AttributeName1]
--			,40 as [AttributeSourceInfo1]
--			,em.EAMHICN as [AttributeValue1]
--			,'EAM MemberID' as [AttributeName2]
--			,41 as [AttributeSourceInfo2]
--			,em.EAMMemberID as [AttributeValue2]
			
--			,'EAM Hospice Term Date' as [AttributeName3]
--			,37 as [AttributeSourceInfo3]
--			,isnull(em.HospiceEnd,'') as [AttributeValue3]
			
--			,'Facets Hospice Term Date' as [AttributeName4]
--			,36 as [AttributeSourceInfo4]
--			,isnull(Convert(varchar(10),ev.MEMD_HCFA_TERM_DT,101),'') as [AttributeValue4]

--			,@theDate as PeriodDateStart
--			,@theDate as PeriodDateEnd
--			,0 as Deleted
--			,null as Comments
--		From #EAMActiveMember em
--			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
--				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
--			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
--				on fsb.SBSB_CK = fmem.SBSB_CK
--			Left Join FACETS.dbo.CMC_MEMD_MECR_DETL ev (nolock)
--				on fmem.MEME_CK = ev.MEME_CK
--				and ev.MEMD_EVENT_CD = 'HSPC'
--				and ev.MEMD_HCFA_EFF_DT = (Select Max(ev1.MEMD_HCFA_EFF_DT)
--											From FACETS.dbo.CMC_MEMD_MECR_DETL ev1 with (nolock)
--											Where ev1.MEMD_EVENT_CD = 'HSPC'
--												and ev.MEME_CK = ev1.MEME_CK)
--		Where
--			isnull(em.HospiceEnd,'') <> isnull(Convert(varchar(10),ev.MEMD_HCFA_TERM_DT,101),'')
--			and em.EAMMemberStatus <> 1
--			and	em.EAMTransStatus is null


--		Union All
---- ===================================================================================================	
----	Warning - PCP ID in EAM does not match PCP ID in Facets
--		Select
--			37 as Measure_Definition_Code	
--			,1 as Numerator
--			,NULL as Denominator
--			,'HIC' as [AttributeName1]
--			,40 as [AttributeSourceInfo1]
--			,em.EAMHICN as [AttributeValue1]
--			,'EAM MemberID' as [AttributeName2]
--			,41 as [AttributeSourceInfo2]
--			,em.EAMMemberID as [AttributeValue2]
			
--			,'EAM PCP ID' as [AttributeName3]
--			,38 as [AttributeSourceInfo3]
--			,isnull(em.PCPID,'') as [AttributeValue3]
			
--			,'Facets PCP ID' as [AttributeName4]
--			,39 as [AttributeSourceInfo4]
--			,isnull(pcp.PRPR_ID,'') as [AttributeValue4]

--			,@theDate as PeriodDateStart
--			,@theDate as PeriodDateEnd
--			,0 as Deleted
--			,null as Comments
--		From #EAMActiveMember em
--			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
--				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
--			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
--				on fsb.SBSB_CK = fmem.SBSB_CK
--			Left Join FACETS.dbo.CMC_MEPR_PRIM_PROV pcp with (nolock)
--				on fmem.MEME_CK = pcp.MEME_CK
--				and pcp.MEPR_TERM_DT = (Select Max(pcp1.MEPR_TERM_DT)
--										From FACETS.dbo.CMC_MEPR_PRIM_PROV pcp1 with (nolock)
--										Where pcp.MEME_CK = pcp1.MEME_CK)
--		Where
--			em.PCPTerm >= Getdate()
--			and isnull(em.PCPID,'') <> isnull(pcp.PRPR_ID Collate SQL_Latin1_General_CP1_CI_AS,'')


		Union All
-- ===================================================================================================	
--	Warning - Mailing Address 1 & 2 in EAM does not match Mailing Address 1 & 2 in Facets
		Select
			95 as Measure_Definition_Code	--Warning - Mailing Address 1 & 2 in EAM does not match Mailing Address 1 & 2 in Facets 
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]

			,'EAM Mailing Address 1 & 2' as [AttributeName3]
			,71 as [AttributeSourceInfo3]
			,Case
				When (isnull(em.EAMMailingAddress1,'') <> '' and isnull(em.EAMMailingAddress2,'') = '') 
					Then isnull(em.EAMMailingAddress1,'')
					Else isnull(em.EAMMailingAddress1,'')+' '+isnull(em.EAMMailingAddress2,'')
			End as [AttributeValue3]

			,'Facets Mailing Address 1 & 2' as [AttributeName4]
			,8 as [AttributeSourceInfo4]
			,Case
				When (isnull(fad.SBAD_ADDR1,'') <> '' and isnull(fad.SBAD_ADDR2,'') = '')
					Then isnull(Ltrim(Rtrim(fad.SBAD_ADDR1)),'')
					Else isnull(Ltrim(Rtrim(fad.SBAD_ADDR1)),'')+' '+isnull(Ltrim(Rtrim(fad.SBAD_ADDR2)),'')
			End as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_MAIL = fad.SBAD_TYPE
		Where
			isnull(em.EAMMailingAddress1,'') <> ''
			and
			Replace(isnull(em.EAMMailingAddress1,'')+isnull(em.EAMMailingAddress2,''),' ','') <> Replace(isnull(fad.SBAD_ADDR1 Collate SQL_Latin1_General_CP1_CI_AS,'')+isnull(fad.SBAD_ADDR2 Collate SQL_Latin1_General_CP1_CI_AS,''),' ','')
	
		Union All
-- ===================================================================================================	
--	Failure - Mailing City in EAM does not match Mailing City in Facets
		Select
			96 as Measure_Definition_Code	--Failure - Mailing City in EAM does not match Mailing City in Facets
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]

			,'EAM Mailing City' as [AttributeName3]
			,64 as [AttributeSourceInfo3]
			,isnull(em.EAMMailingCity,'') as [AttributeValue3]

			,'Facets Mailing City' as [AttributeName4]
			,9 as [AttributeSourceInfo4]
			,isnull(fad.SBAD_CITY,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_MAIL = fad.SBAD_TYPE
		Where
			isnull(em.EAMMailingAddress1,'') <> ''
			and
			isnull(em.EAMMailingCity,'') <> isnull(fad.SBAD_CITY Collate SQL_Latin1_General_CP1_CI_AS,'')

		Union All
-- ===================================================================================================	
--	Failure - Mailing State in EAM does not match Mailing State in Facets
	Select
			97 as Measure_Definition_Code	--Failure - Mailing State in EAM does not match Mailing State in Facets
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]

			,'EAM Mailing State' as [AttributeName3]
			,65 as [AttributeSourceInfo3]
			,isnull(em.EAMMailingState,'') as [AttributeValue3]

			,'Facets Mailing State' as [AttributeName4]
			,11 as [AttributeSourceInfo4]
			,isnull(fad.SBAD_STATE,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_MAIL = fad.SBAD_TYPE
		Where
			isnull(em.EAMMailingAddress1,'') <> ''
			and
			isnull(em.EAMMailingState,'') <> isnull(fad.SBAD_STATE Collate SQL_Latin1_General_CP1_CI_AS,'')
	
		Union All
-- ===================================================================================================	
--	Failure - Mailing Zip Code in EAM does not match Mailing Zip Code in Facets
		Select
			98 as Measure_Definition_Code	--Failure - Mailing Zip Code in EAM does not match Mailing Zip Code in Facets
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]

			,'EAM Mailing Zip' as [AttributeName3]
			,66 as [AttributeSourceInfo3]
			,isnull(em.EAMMailingZip,'') as [AttributeValue3]
			
			,'Facets Mailing Zip' as [AttributeName4]
			,13 as [AttributeSourceInfo4]
			,isnull(fad.SBAD_ZIP,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_MAIL = fad.SBAD_TYPE
		Where
			isnull(em.EAMMailingAddress1,'') <> ''
			and
			--isnull(Replace(Ltrim(Rtrim(em.EAMMailingZip)),'-',''),'') <> isnull(Ltrim(Rtrim(fad.SBAD_ZIP Collate SQL_Latin1_General_CP1_CI_AS)),'')
			isnull(left(em.EAMMailingZip,5),'') <> isnull(left(fad.SBAD_ZIP Collate SQL_Latin1_General_CP1_CI_AS,5),'')

		Union All
-- ===================================================================================================	
--	Failure - Dental ID in EAM does not match Plan in Facets
		Select
			102 as Measure_Definition_Code	
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Dental ID' as [AttributeName3]
			,77 as [AttributeSourceInfo3]
			,isnull(em.EAMDentalID,'') as [AttributeValue3]
			
			,'Facets Dental ID' as [AttributeName4]
			,22 as [AttributeSourceInfo4]
			,isnull(fel.CSPI_ID,'') as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Join FACETS.dbo.CMC_MEME_MEMBER fmem with (nolock)
				on fsb.SBSB_CK = fmem.SBSB_CK
			Left Join FACETS.dbo.CMC_MEPE_PRCS_ELIG fel with (nolock)
				on fmem.MEME_CK = fel.MEME_CK
				and fel.MEPE_ELIG_IND = 'Y'
				and fel.CSPD_CAT = 'D'
				and fel.MEPE_TERM_DT > Getdate()
				and fel.MEPE_TERM_DT = (Select Max(fel1.MEPE_TERM_DT)
										From FACETS.dbo.CMC_MEPE_PRCS_ELIG fel1 with (nolock)
										Where fel1.MEPE_ELIG_IND = 'Y'
											and fel1.CSPD_CAT = 'D'
											and fel.MEME_CK = fel1.MEME_CK)
		Where
			em.EAMMemberStatus <> 1
			and	em.EAMTransStatus is null
			and	(isnull(em.EAMDentalID,'') <> '' and isnull(em.EAMDentalID,'') <> isnull(fel.CSPI_ID Collate SQL_Latin1_General_CP1_CI_AS,''))
			or (isnull(em.EAMDentalTerm,'12/31/9999') < fel.MEPE_TERM_DT)

		Union All
-- ===================================================================================================	
--	Failure - First 7 characters of Address 1 does not match between EAM and Facets
		Select
			501 as Measure_Definition_Code	--Failure - First 7 characters of Address 1 does not match between EAM and Facets
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]
			
			,'EAM Address 1 & 2' as [AttributeName3]
			,7 as [AttributeSourceInfo3]
			,Case
				When (isnull(em.EAMAddress1,'') <> '' and isnull(em.EAMAddress2,'') = '') 
					Then isnull(em.EAMAddress1,'')
					Else isnull(em.EAMAddress1,'')+' '+isnull(em.EAMAddress2,'')
			End as [AttributeValue3]
			
			,'Facets Address 1 & 2' as [AttributeName4]
			,8 as [AttributeSourceInfo4]
			,Case
				When (isnull(fad.SBAD_ADDR1,'') <> '' and isnull(fad.SBAD_ADDR2,'') = '')
					Then isnull(Ltrim(Rtrim(fad.SBAD_ADDR1)),'')
					Else isnull(Ltrim(Rtrim(fad.SBAD_ADDR1)),'')+' '+isnull(Ltrim(Rtrim(fad.SBAD_ADDR2)),'')
			End as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_HOME = fad.SBAD_TYPE
		Where
			--Replace(isnull(em.EAMAddress1,'')+isnull(em.EAMAddress2,''),' ','') <> Replace(isnull(fad.SBAD_ADDR1 Collate SQL_Latin1_General_CP1_CI_AS,'')+isnull(fad.SBAD_ADDR2 Collate SQL_Latin1_General_CP1_CI_AS,''),' ','')
			left(isnull(em.EAMAddress1,''),7) <> left(isnull(fad.SBAD_ADDR1 Collate SQL_Latin1_General_CP1_CI_AS,''),7)

		Union All
-- ===================================================================================================	
--	Failure - First 7 characters of Mailing Address 1 does not match between EAM and Facets
		Select
			502 as Measure_Definition_Code	--Failure - First 7 characters of Mailing Address 1 does not match between EAM and Facets
			,1 as Numerator
			,NULL as Denominator
			,'HIC' as [AttributeName1]
			,40 as [AttributeSourceInfo1]
			,em.EAMHICN as [AttributeValue1]
			,'EAM MemberID' as [AttributeName2]
			,41 as [AttributeSourceInfo2]
			,em.EAMMemberID as [AttributeValue2]

			,'EAM Mailing Address 1 & 2' as [AttributeName3]
			,71 as [AttributeSourceInfo3]
			,Case
				When (isnull(em.EAMMailingAddress1,'') <> '' and isnull(em.EAMMailingAddress2,'') = '') 
					Then isnull(em.EAMMailingAddress1,'')
					Else isnull(em.EAMMailingAddress1,'')+' '+isnull(em.EAMMailingAddress2,'')
			End as [AttributeValue3]

			,'Facets Mailing Address 1 & 2' as [AttributeName4]
			,8 as [AttributeSourceInfo4]
			,Case
				When (isnull(fad.SBAD_ADDR1,'') <> '' and isnull(fad.SBAD_ADDR2,'') = '')
					Then isnull(Ltrim(Rtrim(fad.SBAD_ADDR1)),'')
					Else isnull(Ltrim(Rtrim(fad.SBAD_ADDR1)),'')+' '+isnull(Ltrim(Rtrim(fad.SBAD_ADDR2)),'')
			End as [AttributeValue4]

			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
		From #EAMActiveMember em
			Join FACETS.dbo.CMC_SBSB_SUBSC fsb with (nolock)
				on em.EAMMemberID = fsb.SBSB_ID Collate SQL_Latin1_General_CP1_CI_AS
			Left Join FACETS.dbo.CMC_SBAD_ADDR fad with (nolock)
				on fsb.SBSB_CK = fad.SBSB_CK
				and fsb.SBAD_TYPE_MAIL = fad.SBAD_TYPE
		Where
			isnull(em.EAMMailingAddress1,'') <> ''
			and
			--Replace(isnull(em.EAMMailingAddress1,'')+isnull(em.EAMMailingAddress2,''),' ','') <> Replace(isnull(fad.SBAD_ADDR1 Collate SQL_Latin1_General_CP1_CI_AS,'')+isnull(fad.SBAD_ADDR2 Collate SQL_Latin1_General_CP1_CI_AS,''),' ','')
			left(isnull(em.EAMMailingAddress1,''),7) <> left(isnull(fad.SBAD_ADDR1 Collate SQL_Latin1_General_CP1_CI_AS,''),7)

		) va
	
	
	--Insert dummy record where record does not exist
	declare @measureDefCode bigint
	
	set @measureDefCode = 24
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 25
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 26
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 27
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 29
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
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 30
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
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 31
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 32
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 33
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 34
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 35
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 36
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	--set @measureDefCode = 37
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
	--		,@theDate as PeriodDateStart
	--		,@theDate as PeriodDateEnd
	--		,0 as Deleted
	--		,null as Comments
	--where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 39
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 40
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 41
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 42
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 43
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 44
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 45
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 46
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 47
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	set @measureDefCode = 95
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	set @measureDefCode = 96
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	set @measureDefCode = 97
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	set @measureDefCode = 98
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	set @measureDefCode = 102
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)
	
	set @measureDefCode = 501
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	set @measureDefCode = 502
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
			,@theDate as PeriodDateStart
			,@theDate as PeriodDateEnd
			,0 as Deleted
			,null as Comments
	where @measureDefCode not in (select distinct Measure_Definition_Code from #Compare)

	select *
	from #Compare

	
-- ===================================================================================================
-- = Clean up						                                                                 =
-- ===================================================================================================

    Drop Table #EAMActiveMember
    Drop Table #FacetsActiveMember
    Drop table #Compare

END
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spEM_EAMToFacetsDiscrepancy]') AND type in (N'P', N'PC'))
GRANT EXECUTE ON [ReportAux].[dbo].[spEM_EAMToFacetsDiscrepancy] to exec_user
GO
