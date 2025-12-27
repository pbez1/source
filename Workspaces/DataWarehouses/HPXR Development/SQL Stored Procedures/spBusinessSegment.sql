USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spBusinessSegment]    Script Date: 2/5/2016 1:24:02 PM ******/
DROP PROCEDURE [dbo].[spBusinessSegment]
GO

/****** Object:  StoredProcedure [dbo].[spBusinessSegment]    Script Date: 2/5/2016 1:24:02 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2012-05-07
-- Description:	Determines Business Segment to be input into HPXR. 
--				This is specially designed to work with the m_BUS_SEG_DIM mapping in Informatica
--				Assocation file can be found here: \\Gruyere\Public\~Actuary-Shared\Extracts\Association_clients.dat
-- Change Log
-- Date			User			Description of Change
-- 2012-05-07	James Hanson	Created Sproc
-- 2012-05-08	James Hanson	UPdated some names
-- 2012-05-10	James Hanson	Added a special case for Parent Group XEN - force to Large 500 to 999
--								Added  with (nolock)
--								Added index create and drop to speed up update statements
-- 2012-05-11	James Hanson	Fixed issue with Self Funded - PSA not going to Business Segment 1 of Commercial
-- 2012-07-06	James Hanson	Added in logic for new Group Size ID, 104
-- 2013-02-08	James Hanson	Updated logic for Group Size 102 and 103
-- 2013-06-24	James Hanson	Updated Business Segment Logic for Phase II Truven
-- 2013-07-01	James Hanson	Set N0010009 to Invidual - Not Exchange. This is for the group named Montana Individual Conversion
-- 2013-10-15	James Hanson	Added 1073409 (NFIB) Policy as an Association Group
-- 2013-10-15	James Hanson	Added 47537 Policy as an Association Group (OR Wine Advocay Council DBA OR Winegrowers Assoc)
-- 2013-12-03	James Hanson	Added 1053904 as a new Association Group (LeadingAge OR)
-- 2014-01-06	James Hanson	Added in ExchangePlanMarketType field to support Eligiblity Edge extract
-- 2014-01-27	James Hanson	Added in the other "Exchange" individual plans
-- 2014-02-07	James Hanson	Added in Logic for Exchange Non Bonfide Assocation Group Size
--								As of 12/31/2013 or Term Date (if before 12/31/2013) count employees. >50 is large, <= 50 is small
-- 2014-03-24	James Hanson	Converting to be used in Informatica HPXR ETL, removed Exchange Logic as this won't be applied here
--								Modified to use Facets as Source Data
-- 2014-06-10	James Hanson	Adding in the following new requirements:
--									assign the last known business segment on Large Groups that have unknown size
--									add the ‘ST’ code to the crosswalk and have it assigned to ‘Small - Not Exchange’ 
-- 2014-06-24	James Hanson	Adding in PROD_CAT_CD per updated requirements
-- 2014-07-09	James Hanson	Fixed Issue with Future Months to Include date calculation
-- 2014-08-08	James Hanson	Moved Self Funded - PSA logic up to run before assignment of PHSP based on PDDS_PREM_IND
-- 2014-08-11	James Hanson	Updated logic to apply most recently known Size to Update large groups listed as Unknown Size to apply to all BS (not just Large)
-- 2014-12-23	James Hanson	Adding logic for new Individual Exchange Groups, they start with NE so I'm using that instead of hard coded values
-- 2015-04-28	James Hanson	Corrected issue where Medicaid was assigning Medicare as BUS SEG 1
--								Added in Central Oregon and Gorge breakouts for Medicaid to BS 4 and 5
-- 2015-09-04	James Hanson	Added logic to assign groups to BUS Seg 5 of Student Health Plan: 'G0033731','G0033725','G0033730'
-- 2015-11-05	James Hanson	Adding in logic to handle groups that have retoractively changed from a non Large group to a Large Group
-- 2015-11-20	James Hanson	Adding in Exception logic for NFIB associations 
-- 2016-01-08	James Hanson	Added in logic to ensure all business segments are in line based on the PK unless they shouldn't be (e.g. Dental Only, Vision Only)
--								Logic is used to fix mainly product categories of X, W, etc so they are in line with Medical
-- 2016-01-25	James Hanson	Changed #BusinessSegment to a physical table, #tempBusinessSegment, to attempt to increase performance on Prod
-- 2016-01-26	James Hanson	Added exception logic on Unclassified Dental\Vision records when updating from Medical
-- 2016-02-01	James Hanson	Moved table variable @PROD_CAT_CD_LIST outside of the loop as it was not truncing properly and creating duplicate records
-- 2016-02-08	James Hanson	Fixed issue with converting datetime to varchar(6), YYYMM. Missing 112 indicator.
-- 2016-02-09	James Hanson	Updated filter from = 'Large' to like 'Large%' to include Large Groups who's size is pre-determined
-- 2016-07-15	James Hanson	Added logic to set groups with policies '2019231','2019396' as Student Health Plan
-- 2016-08-31	James Hanson	Deployed break fix that is preventing large group from adding prod categories for all Large Groups
-- 2016-09-15	James Hanson	Update Student Health Plan override logic to work for Self Funded plans too, not just Fully Insured
--								Overrode U of O, GRP_ID G0033725, to be Fully Insured in 2016-08 instead of Self Funded (except Dental)
-- 2016-09-16	James Hanson	Added logic to automatically identify Student Health Plans - this is based on Product ID - 3rd digit being '5'
-- 2016-11-21	James Hanson	Adding rtrim functions to CSPD_CAT fields as a value with a space (' ') can be inserted which can cause records to not update properly
-- 2016-12-02	James Hanson	Changing hard coding for Pendelton Grain Growers, Policy Number 36919 to use Group ID instead. They switched to fully insured on 1/1/15
--								and were given a new Group ID under the same Policy Number
-- 2018-02-08	James Hanson	Adding logic to break out "Cover All Kids". These are listed as a subgroup K003 and K004 under the Medicaid Group (even though they aren't actually Medicaid)
-- 2019-09-24	James Hanson	Found an issue with StudentHealthPlan flag. Large Group Size calcs were looking for non StudentHelathPlan groups by checking if 
--								StudentHealthPlan = 0, however it could be null in rare cases. Changing to set StudentHealthPlan as 0 instead of null.
-- 2019-01-15	James Hanson	Added an exclusion from G0037085 being listed as a Student Health Plan - this was improperly geocoded
-- 2019-12-02	James Hanson	Changing Self Funded logic to use MDS table PH maintains now instead of the file that gets imported into stage.ASSOCATION_POLICIES
-- 2019-12-10	James Hanson	Adding in new medicaid and CAK subgroups for lane, marion-polk and legacy
-- 2020-02-18	James Hanson	Added Group Size Code of 105 for Washington Small Group
-- 2020-04-04	James Hanson	Added in use of VIP_TYPE_CD for Student Health Groups (SH)
-- =============================================
/*testing
	exec spBusinessSegment '8/1/2020','8/31/2020',0,0
	--G0031169 --termed 9/30/2012
*/
CREATE PROCEDURE [dbo].[spBusinessSegment]
	@dateBegin datetime
	,@dateEnd datetime
	,@futureMonthsToInclude smallint	--populate the last month in the date range to the next x months
	,@updateLargeGroup tinyint	--set this to flag to 1 if you want to update all Large group records ,set to 0 if you only update groups to large that weren't large before
as
BEGIN
	--exec [spBusinessSegment]
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

  
    declare 
		@startdate datetime
		,@enddate datetime
		,@middate datetime
		,@finaldate datetime
		,@originalStartDate datetime
		,@originalEndDate datetime
	
	set @originalStartDate = @dateBegin
	set @originalEndDate = @dateEnd

	set @startdate = @originalStartDate	
	set @enddate = DATEADD(dd,-1,DATEADD(mm,1,@startdate))	--last day of this month

	set @middate = convert(datetime,convert(varchar(4),year(@startdate)) + '/'+ convert(varchar(4),month(@startdate)) + '/15')
	set @finaldate = dateadd(dd,-1,dateadd(mm,@futureMonthsToInclude,dateadd(dd,1,@enddate)))	--add @futureMonthsToInclude months to current month

	--create table to hold valid product category values (this will be used to add additional records later in script)
		declare @PROD_CAT_CD_LIST table 
			(
				PROD_CAT_CD varchar(3)
			)

			--create a list of valid product category codes to add
			insert into @PROD_CAT_CD_LIST
			select 'M'
			UNION
			select 'D'
			UNION
			select 'V'
			UNION
			select 'K'
			UNION
			select ''
			UNION
			select 'UNK'

	/*CREATE TABLE #tempBusinessSegment
	(
		[GRP_ID] [varchar](20) NOT NULL,
		[MEDICARE_CONTRACT] varchar(4) NULL,
		[PROD_CAT_CD] varchar(100) NULL,
		[BusinessSegment1] [varchar](75) NULL,
		[BusinessSegment2] [varchar](75) NULL,
		[BusinessSegment3] [varchar](75) NULL,
		[BusinessSegment4] [varchar](75) NULL,
		[BusinessSegment5] [varchar](75) NULL,
		[effDate] [datetime] NOT NULL,
		[termdate] [datetime] NOT NULL,
		[middate] [datetime] not null,
		SUBGRP_ID varchar(20) not null
	)
	*/



	truncate table HPXR_STAGE.stage.BusinessSegment
	
	/***************************************************************************************************/
	/***************************************************************************************************/
	--loop for all year months included in passed in parameters
	WHILE @enddate <= @originalEndDate	
	BEGIN
		/***************************************************************************************************/
		--ASO and MNPR, based off of PRODUCT_DIM.PROD_PREM_IND
		SELECT DISTINCT 
			@middate as YearMoDate
			,CMC_GRGR_GROUP.GRGR_ID as GRP_ID
			,isnull(rtrim(CMC_MEPE_PRCS_ELIG.[CSPD_CAT]),'') as [CSPD_CAT]
			,Case
				when CMC_PDDS_PROD_DESC.PDDS_PREM_IND in ('P','A')
					then 'Self Funded - PSHP'
				when CMC_PDDS_PROD_DESC.PDDS_PREM_IND = 'M'
					then 'Minimum Premium'
				end as Size
		INTO #Size_Prod
		FROM 
			FACETS.dbo.CMC_MEME_MEMBER AS CMC_MEME_MEMBER
				INNER JOIN FACETS.dbo.CMC_MEPE_PRCS_ELIG AS CMC_MEPE_PRCS_ELIG
					ON CMC_MEME_MEMBER.MEME_CK = CMC_MEPE_PRCS_ELIG.MEME_CK
				INNER JOIN FACETS.dbo.CMC_SBSB_SUBSC AS CMC_SBSB_SUBSC
					ON CMC_MEME_MEMBER.SBSB_CK = CMC_SBSB_SUBSC.SBSB_CK
				INNER JOIN FACETS.dbo.CMC_GRGR_GROUP
					on CMC_MEME_MEMBER.GRGR_CK = CMC_GRGR_GROUP.GRGR_CK
				INNER JOIN FACETS.dbo.CMC_PDDS_PROD_DESC
					on CMC_MEPE_PRCS_ELIG.PDPD_ID = CMC_PDDS_PROD_DESC.PDPD_ID
					
		where
	
			--CMC_MEPE_PRCS_ELIG.CSPD_CAT = 'M'	--Medical Only
			--and
			MEPE_ELIG_IND = 'Y'
			and 
			@middate between MEPE_EFF_DT and MEPE_TERM_DT
			and 
			MEME_SFX = 0
			and
			CMC_PDDS_PROD_DESC.PDDS_PREM_IND in ('P','A','M')	--ASO is P or A, MNPR is M

		group by
			CMC_GRGR_GROUP.GRGR_ID
			,isnull(rtrim(CMC_MEPE_PRCS_ELIG.[CSPD_CAT]),'') 
			,Case
				when CMC_PDDS_PROD_DESC.PDDS_PREM_IND in ('P','A')
					then 'Self Funded - PSHP'
				when CMC_PDDS_PROD_DESC.PDDS_PREM_IND = 'M'
					then 'Minimum Premium'
				end
		order by CMC_GRGR_GROUP.GRGR_ID,isnull(rtrim(CMC_MEPE_PRCS_ELIG.[CSPD_CAT]),'') 

		create nonclustered index index_Size_Prod on #Size_Prod(YearMoDate,GRP_ID)

	/***************************************************************************************************/
		--Identify Student Health Plans
		select  
			CMC_MEPE_PRCS_ELIG.GRGR_CK
			,max(
				case
					when substring(PDPD_ID,3,1) = '5'
						then 1
					else 0
				end
			) as StudentHealthPlan
		INTO #StudentHealthPlan
		FROM FACETS.dbo.CMC_MEPE_PRCS_ELIG
			join FACETS.dbo.CMC_GRGR_GROUP gr
				on CMC_MEPE_PRCS_ELIG.GRGR_CK = gr.GRGR_CK
		where 
			CMC_MEPE_PRCS_ELIG.MEPE_ELIG_IND = 'Y'
			and CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT <> CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT
			and @middate between CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT and CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT
			and gr.GRGR_ID <> 'G0037085'	--incorrect smarted coded as Student Health Plan
		group by 
			CMC_MEPE_PRCS_ELIG.GRGR_CK
		order by CMC_MEPE_PRCS_ELIG.GRGR_CK


		/***************************************************************************************************/
		create table #TR_GroupSize_BusinessSegment
		(
			CovDate datetime
			,GRP_ID varchar(255)
			,GRP_SRCKEY int
			,GRGR_POL_NO varchar(255)
			,GRP_NAME varchar(255)
			,MEDICARE_CONTRACT varchar(4)
			,PROD_CAT_CD varchar(100)
			,AREA_CD varchar(255)
			,BusinessSegment5 varchar(255)
			,SUBGRP_ID varchar(20)
			,StudentHealthPlan bit
		)

		create table #TR_GroupSize_BusinessSegment_LargeGroups
		(
			CovDate datetime
			,GRP_ID varchar(255)
			,GRP_SRCKEY int
			,GRGR_POL_NO varchar(255)
			,GRP_NAME varchar(255)
			,MEDICARE_CONTRACT varchar(4)
			,PROD_CAT_CD varchar(100)
			,AREA_CD varchar(255)
			,BusinessSegment5 varchar(255)
			,SUBGRP_ID varchar(20)
			,StudentHealthPlan bit
		)
		

		CREATE TABLE #tempBusinessSegment
		(
			[GRP_ID] [varchar](20) NOT NULL,
			[MEDICARE_CONTRACT] varchar(4) NULL,
			[PROD_CAT_CD] varchar(100) NULL,
			[BusinessSegment1] [varchar](75) NULL,
			[BusinessSegment2] [varchar](75) NULL,
			[BusinessSegment3] [varchar](75) NULL,
			[BusinessSegment4] [varchar](75) NULL,
			[BusinessSegment5] [varchar](75) NULL,
			[effDate] [datetime] NOT NULL,
			[termdate] [datetime] NOT NULL,
			[middate] [datetime] not null,
			SUBGRP_ID varchar(20) not null
		)
	

	/***************************************************************************************************/
		INSERT INTO #TR_GroupSize_BusinessSegment
		select *
		from 
		(
			---from group table
			select distinct
				@middate as CovDate
				,g.GRGR_ID as GRP_ID
				,g.GRGR_CK as GRP_SRCKEY
				,g.[GRGR_POL_NO] as [GRGR_POL_NO]
				,g.[GRGR_NAME] as GRP_NAME
				,'' as MEDICARE_CONTRACT
				,isnull(rtrim(GRGR_PROD_CAT_CD.CSPD_CAT),'') as PROD_CAT_CD
				,g.MCAR_AREA_ID as AREA_CD
				--Size for BusinessSegment breakout
				,CASE
				
					--U of O, GRP_ID G0033725, Dental: override to Fully Insured for 2016-08 (list as Large but flag as StudentHealthPlan, "Large" indicates Fully Insured)
					--#Size_Prod will list as Self Funded but we don't want to start that until 2016-09
					when g.GRGR_ID = 'G0033725' and @middate = '2016-08-15' and GRGR_PROD_CAT_CD.CSPD_CAT <> 'D'
						then 'Large'
						
					--push Pacific Source Health Plans into it's own BusinessSegment5 value
					when g.[GRGR_POL_NO] = '976'
						then 'Self Funded - PS Employee Plan'
				
					--special case for XEN, force to Large Group
					when pg.[PAGR_ID] = 'XEN'
						then 'Large - 500 to 999 emp'

					when SUBSTRING(g.GRGR_ID,2,1) = 'S'
						then 'Self Funded - PSA'

					--size based off PRODUCT_DIM
					when Size_Prod.Size IS not null
						then Size_Prod.Size
				
					--Size based off ID, etc
					--Association groups
					--This data is provided by Patrick in a file updated monthly that it located here:
						--\\Gruyere\Public\~Actuary-Shared\Extracts\Association_clients.dat
					when g.[GRGR_POL_NO] IN (select Code collate SQL_Latin1_General_CP1_CI_AS from MDS.mdm.vwAnalyticsMDMAssociationClients)
					--(
					--	'1014157'
					--	,'1039498'
					--	,'1053904'	--LeadingAge	OR
					--	,'1073409'	--NFIB
					--	,'14102'
					--	,'30658'
					--	,'31482'
					--	,'32820'
					--	,'33879'
					--	,'43110'
					--	,'47537'	--OR Wine Advocay Council DBA OR Winegrowers Assoc
					--	,'5011'
					--	,'52169'
					--	,'61616'
					--	,'65855'
					--	,'69062'
					--	,'7252'
					--)
						then 'Association'
					--Other Groups
					when g.GRGR_ID = 'N0010001'	--Oregon Individual
						then 'Individual - Not Exchange'
				
					when g.GRGR_ID like 'NE%' 
						then 'Individual - Exchange'
					--when g.GRGR_ID = 'NE010001'	--Oregon Individual Exchange
					--	then 'Individual - Exchange'

					when g.GRGR_ID = 'N0010005'	--Idaho Individual 
						then 'Individual - Not Exchange'
				
					--when g.GRGR_ID = 'NE010002'	--Idaho Individual Exchange
					--	then 'Individual - Exchange'
				
					when g.GRGR_ID  = 'N0010007' --Montana Individual
						then 'Individual - Not Exchange'

					--when g.GRGR_ID  = 'NE010003' --Montana Individual Exchange
					--	then 'Individual - Exchange'
				
					when g.GRGR_ID = 'N0010009'	--Montana Individual Conversion
						then 'Individual - Not Exchange'
												
				
					when g.GRGR_ID = 'G0017282'
						then 'Healthy Kids'
					when g.GRGR_ID = 'N0010003'
						then 'Medicare Supplement'
					when g.GRGR_ID like 'NA%'
						then 'Medicare Advantage - Individual'
					when g.GRGR_ID like 'GA%'
						then 'Medicare Advantage - Group'
					when g.GRGR_ID like 'NK%'
						then 'Medicaid'
					when g.GRGR_ID = 'N0010004'
						then 'Short Term'
					when g.GRGR_ID = 'N0010006'
						then 'Short Term'
					when g.GRGR_ID = 'G0022308'
						then 'Unclassified'	--'NW Nazarene Student Health Plan'
					when g.[GRGR_POL_NO] = '4228'	--Umpqua Bank
						then 'Minimum Premium'
					
					when g.[GRGR_POL_NO] = '1059901'
						then 'Individual - Not Exchange'
					when g.[GRGR_POL_NO] IN (/*'36919',*/'40493')	--2016-12-02: Removing 36919, Pend Grain Growers as they switched to Fully Insured on 1/1/2015. They were given a new group id under the same Policy Number at this time.
						then 'Self Funded - PSHP'

					when g.GRGR_ID = 'G0020782'	--2016-12-02: Adding this hard code - previously hard coded by policy number, however this group swithced to fully insured on 1/1/15 and was given an new group id under the same policy number.
						then 'Self Funded - PSHP'

					when g.[GRGR_POL_NO] = '47707'
						then 'Portability'
					when g.[GRGR_POL_NO] = '1053992' 
						then 'Self Funded - PSA'
				
					when g.GRGR_ID = 'N0010008' 
						then 'Clear One Portability'

					--when g.GRGR_ID in ('G0033731','G0033725','G0033730')
					--	then 'Student Health Plan'
					
					--when g.GRGR_POL_NO in ('2019231','2019396')
					--	then 'Student Health Plan'

					else 
					--First determine if Group is Exchange or Non Exchange
					case
						when g.GRGR_ID like 'GE%'	--Exchange
							THEN
								--Size based off GroupSizeID
								CASE gExt.GroupSizeID
									when 1 then 'SEHI - Exchange'	--OR SEHI
									when 2 then 'HIPAA - Exchange'	--OR HIPAA
									when 3 then 'Large'	--OR Large
									when 7 then 'SEHI - Exchange'	--Idaho Small (1-15)
									when 8 then 'HIPAA - Exchange'	--Idaho Small (16-50)
									when 9 then 'Large'	--ID Large
									when 10 then 'Individual - Exchange'	--ID Indiv
									when 11 then 'Individual - Exchange'	--OR Indiv
									when 100 then 'Small - Exchange'	--WA Small
									when 101 then 'Large'	--WA Large
									when 102 then 'SEHI - Exchange'	--MT Small (1-15)
									when 103 then 'HIPAA - Exchange'	--MT Small (16-50)
									when 104 then 'Large'	--MT Large Group 51+

									else	--final lookup, use VIP_TYPE_CD
										case g.[GRGR_MCTR_VIP]
											when 'SA' then 'SEHI - Exchange'
											when 'HA'	then 'HIPAA - Exchange'
											when 'S' then 'SEHI - Exchange'
											when 'H' then 'HIPAA - Exchange'
											when 'L' then 'Large'
											else 'Unclassified'	--Unclassified
										end
								END
						else	--Not Exchange
							CASE gExt.GroupSizeID
									when 1 then 'SEHI - Not Exchange'	--OR SEHI
									when 2 then 'HIPAA - Not Exchange'	--OR HIPAA
									when 3 then 'Large'	--OR Large
									when 7 then 'SEHI - Not Exchange'	--Idaho Small (1-15)
									when 8 then 'HIPAA - Not Exchange'	--Idaho Small (16-50)
									when 9 then 'Large'	--ID Large
									when 10 then 'Individual - Not Exchange'	--ID Indiv
									when 11 then 'Individual - Not Exchange'	--OR Indiv
									when 100 then 'Small - Not Exchange'	--WA Small
									when 101 then 'Large'	--WA Large
									when 102 then 'SEHI - Not Exchange'	--MT Small (1-15)
									when 103 then 'HIPAA - Not Exchange'	--MT Small (16-50)
									when 104 then 'Large'	--MT Large Group 51+
									when 105 then 'Small - Not Exchange'	--WA SMALL COMPOSITE

									else	--final lookup, use VIP_TYPE_CD
										case g.[GRGR_MCTR_VIP]
											when 'SA' then 'SEHI - Not Exchange'
											when 'HA'	then 'HIPAA - Not Exchange'
											when 'S' then 'SEHI - Not Exchange'
											when 'H' then 'HIPAA - Not Exchange'
											when 'L' then 'Large'
											when 'ST' then 'Small - Not Exchange'
											else 'Unclassified'	--Unclassified
										end
								END
					END
				
			end as BusinessSegment5
			,'' as SUBGRP_ID
			,coalesce(case when g.[GRGR_MCTR_VIP] = 'SH' then 1 else null end,StudentHealthPlan.StudentHealthPlan,0) as StudentHealthPlan
			--Identify Student Health Plans
			--,case
			--	when g.GRGR_ID in ('G0033731','G0033725','G0033730')
			--			then 1
			--	when g.GRGR_POL_NO in ('2019231','2019396')
			--		then 1
			--	else 0
			--end as StudentHealthPlan
			
			
			from FACETS.dbo.CMC_GRGR_GROUP g with (nolock)
				left join FACETS.dbo.CMC_PAGR_PARENT_GR pg
					on g.PAGR_CK = pg.PAGR_CK
					 
				left join HPXR.dbo.GroupExtendedInformation gExt with (nolock)
					on g.GRGR_ID = gExt.GRGR_ID
					and
					@middate between gExt.BeginDate and gExt.EndDate
				--pull from eligiblity get get associated Group to Product Category combinations
				left join 
				(
					select distinct 
						CMC_MEPE_PRCS_ELIG.GRGR_CK
						,isnull(rtrim(CMC_MEPE_PRCS_ELIG.[CSPD_CAT]),'') as [CSPD_CAT]
					FROM FACETS.dbo.CMC_MEPE_PRCS_ELIG
					where CMC_MEPE_PRCS_ELIG.MEPE_ELIG_IND = 'Y'
					and CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT <> CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT
				) GRGR_PROD_CAT_CD
					on g.GRGR_CK = GRGR_PROD_CAT_CD.GRGR_CK
					
				left join #Size_Prod Size_Prod
					on g.GRGR_ID = Size_Prod.GRP_ID
					and GRGR_PROD_CAT_CD.[CSPD_CAT] = Size_Prod.[CSPD_CAT]
					and @middate = Size_Prod.YearMoDate

				left join #StudentHealthPlan StudentHealthPlan
					on g.GRGR_CK = StudentHealthPlan.GRGR_CK

			where
				g.GRGR_ID not like 'NA%' -- Medicare Advantage - Individual'
				and
				g.GRGR_ID not like 'GA%' -- 'Medicare Advantage - Group'
				and
				g.GRGR_ID not like 'NK%' -- 'Medicaid
				and
				convert(varchar(6),g.GRGR_ORIG_EFF_DT,112) <= convert(varchar(6),@startdate,112)	--no need to load Busines Segment for groups before they were eligible (look at year month for some groups that started mid month
				--and g.GRGR_ID = 'G0035355'	--temp for testing
		) foo
		--where 
			--BusinessSegment5 = 'XX'
			--BusinessSegment5 = 'Association'
			--	--GroupSize_Final = 'B-PSA'
			--and	
			--GRP_ID = 'G0020429'

		order by GRP_ID

		--Medicare H3864
		INSERT INTO #TR_GroupSize_BusinessSegment
		select 
			@middate as CovDate
			,g.GRGR_ID as GRP_ID
			,g.GRGR_CK as GRP_SRCKEY
			,g.[GRGR_POL_NO] as [GRGR_POL_NO]
			,g.[GRGR_NAME] as GRP_NAME
			,'3864' as MEDICARE_CONTRACT
			,isnull(rtrim(GRGR_PROD_CAT_CD.CSPD_CAT),'') as PROD_CAT_CD
			,g.MCAR_AREA_ID as AREA_CD
			,case 
				when g.GRGR_ID like 'NA%'
					then 'Medicare Advantage - Individual - H3864 (HMO)'
				when g.GRGR_ID like 'GA%'
					then 'Medicare Advantage - Group - H3864 (HMO)'
				else 'Unclassified'
			end as BusinessSegment5
			,'' as SUBGRP_ID
			,0 as StudentHealthPlan
		from FACETS.dbo.CMC_GRGR_GROUP g with (nolock)
			left join FACETS.dbo.CMC_PAGR_PARENT_GR pg
				on g.PAGR_CK = pg.PAGR_CK
					 
			left join HPXR.dbo.GroupExtendedInformation gExt with (nolock)
				on g.GRGR_ID = gExt.GRGR_ID
				and
				@middate between gExt.BeginDate and gExt.EndDate
			left join 
				(
					select distinct 
						CMC_MEPE_PRCS_ELIG.GRGR_CK
						,isnull(rtrim(CMC_MEPE_PRCS_ELIG.[CSPD_CAT]),'') as [CSPD_CAT] 
					FROM FACETS.dbo.CMC_MEPE_PRCS_ELIG
					where CMC_MEPE_PRCS_ELIG.MEPE_ELIG_IND = 'Y'
					and CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT <> CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT
				) GRGR_PROD_CAT_CD
					on g.GRGR_CK = GRGR_PROD_CAT_CD.GRGR_CK
		where
			g.GRGR_ID like 'NA%' -- Medicare Advantage - Individual'
			OR
			g.GRGR_ID like 'GA%' -- 'Medicare Advantage - Group'
		
		--Medicare H4754
		INSERT INTO #TR_GroupSize_BusinessSegment
		select 
			@middate as CovDate
			,g.GRGR_ID as GRP_ID
			,g.GRGR_CK as GRP_SRCKEY
			,g.[GRGR_POL_NO] as [GRGR_POL_NO]
			,g.[GRGR_NAME] as GRP_NAME
			,'4754' as MEDICARE_CONTRACT
			,isnull(rtrim(GRGR_PROD_CAT_CD.CSPD_CAT),'') as PROD_CAT_CD
			,g.MCAR_AREA_ID as AREA_CD
			,case 
				when g.GRGR_ID like 'NA%'
					then 'Medicare Advantage - Individual - H4754 (PPO)'
				when g.GRGR_ID like 'GA%'
					then 'Medicare Advantage - Group - H4754 (PPO)'
				else 'Unclassified'
			end as BusinessSegment5
			,'' as SUBGRP_ID
			,0 as StudentHealthPlan
		from FACETS.dbo.CMC_GRGR_GROUP g with (nolock)
			left join FACETS.dbo.CMC_PAGR_PARENT_GR pg
				on g.PAGR_CK = pg.PAGR_CK
					 
			left join HPXR.dbo.GroupExtendedInformation gExt with (nolock)
				on g.GRGR_ID = gExt.GRGR_ID
				and
				@middate between gExt.BeginDate and gExt.EndDate
			left join 
				(
					select distinct 
						CMC_MEPE_PRCS_ELIG.GRGR_CK
						,isnull(rtrim(CMC_MEPE_PRCS_ELIG.[CSPD_CAT]),'') as [CSPD_CAT] 
					FROM FACETS.dbo.CMC_MEPE_PRCS_ELIG
					where CMC_MEPE_PRCS_ELIG.MEPE_ELIG_IND = 'Y'
					and CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT <> CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT
				) GRGR_PROD_CAT_CD
					on g.GRGR_CK = GRGR_PROD_CAT_CD.GRGR_CK
		where
			g.GRGR_ID like 'NA%' -- Medicare Advantage - Individual'
			OR
			g.GRGR_ID like 'GA%' -- 'Medicare Advantage - Group'


		--Medicaid Assignment
		INSERT INTO #TR_GroupSize_BusinessSegment
		select *
		from 
		(
			---from group table
			select distinct
				@middate as CovDate
				,g.GRGR_ID as GRP_ID
				,g.GRGR_CK as GRP_SRCKEY
				,g.[GRGR_POL_NO] as [GRGR_POL_NO]
				,g.[GRGR_NAME] as GRP_NAME
				,'' as MEDICARE_CONTRACT
				,isnull(rtrim(GRGR_PROD_CAT_CD.CSPD_CAT),'') as PROD_CAT_CD
				,g.MCAR_AREA_ID as AREA_CD
				--Size for BusinessSegment breakout
				,case 
					when sg.SGSG_ID = 'K001' then 'Medicaid - Central Oregon'
					when sg.SGSG_ID = 'K002' then 'Medicaid - Gorge'
					when sg.SGSG_ID = 'K003' then 'Cover All Kids - Central Oregon'
					when sg.SGSG_ID = 'K004' then 'Cover All Kids - Gorge'
					when sg.SGSG_ID = 'K005' then 'Medicaid - Lane County'
					when sg.SGSG_ID = 'K006' then 'Medicaid - Marion/Polk County'
					when sg.SGSG_ID = 'K007' then 'Medicaid - Legacy Health Share'
					when sg.SGSG_ID = 'K008' then 'Cover All Kids - Lane County'
					when sg.SGSG_ID = 'K009' then 'Cover All Kids - Marion/Polk County'
					when sg.SGSG_ID = 'K010' then 'Cover All Kids - Legacy Health Share'
				end as BusinessSegment5
				,sg.SGSG_ID as SUBGRP_ID
				,0 as StudentHealthPlan
			from FACETS.[dbo].[CMC_SGSG_SUB_GROUP] sg with (nolock)
				join FACETS.dbo.CMC_GRGR_GROUP g with (nolock)
					on sg.GRGR_CK = g.GRGR_CK
				left join FACETS.dbo.CMC_PAGR_PARENT_GR pg
					on g.PAGR_CK = pg.PAGR_CK
					 
				left join HPXR.dbo.GroupExtendedInformation gExt with (nolock)
					on g.GRGR_ID = gExt.GRGR_ID
					and
					@middate between gExt.BeginDate and gExt.EndDate
				--pull from eligiblity get get associated Group to Product Category combinations
				left join 
				(
					select distinct 
						CMC_MEPE_PRCS_ELIG.GRGR_CK
						,isnull(rtrim(CMC_MEPE_PRCS_ELIG.[CSPD_CAT]),'') as [CSPD_CAT]
					FROM FACETS.dbo.CMC_MEPE_PRCS_ELIG
					where CMC_MEPE_PRCS_ELIG.MEPE_ELIG_IND = 'Y'
					and CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT <> CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT
				) GRGR_PROD_CAT_CD
					on g.GRGR_CK = GRGR_PROD_CAT_CD.GRGR_CK
					
				
			where
				g.GRGR_ID like 'NK%' -- Medicare Advantage - Individual'
				and
				g.GRGR_ID not like 'GA%' -- 'Medicare Advantage - Group'
				and
				convert(varchar(6),g.GRGR_ORIG_EFF_DT,112) <= convert(varchar(6),@startdate,112)	--no need to load Busines Segment for groups before they were eligible (look at year month for some groups that started mid month

		) foo
		--where 
			--BusinessSegment5 = 'XX'
			--BusinessSegment5 = 'Association'
			--	--GroupSize_Final = 'B-PSA'
			--and	
			--GRP_ID = 'G0020429'

		order by GRP_ID
		
		create index TR_GroupSize_BusinessSegment_index1 on #TR_GroupSize_BusinessSegment(GRP_ID,SUBGRP_ID,PROD_CAT_CD,MEDICARE_CONTRACT,CovDate,StudentHealthPlan)

			/***************************************************************************************************/
			/***************************************************************************************************/
			/***************************************************************************************************/
			--Large Group Assignment
			--select * from #TR_GroupSize_BusinessSegment
			
			--loop through 12 months and get member counts for each month... final query will average them out
			--only use months that have active coverage to determine size
			--calcs based on the eligbilty on the 15th of the month
			
			create table #groupSize
			(
				GRP_ID varchar(255)
				,CSPD_CAT varchar(100)
				,MemberMonths int
				,CovDate datetime
			)	
			
			
			--Update all large groups
			IF @updateLargeGroup = 1
			BEGIN

				--update ALL large Groups
				INSERT INTO #TR_GroupSize_BusinessSegment_LargeGroups
				select *
				from #TR_GroupSize_BusinessSegment busSeg
				where busSeg.BusinessSegment5 like 'Large%'	--all large groups
				and StudentHealthPlan = 0	--Don't determine size for Student Health Plans, they will be listed as such
	
			END
			ELSE
			BEGIN
				--Update only Large Groups that were not large groups before
				--Find groups that are showing as Large Group but didn't before. These need to be updated to reflect that they are now a Large Group
				INSERT INTO #TR_GroupSize_BusinessSegment_LargeGroups
				select bs.*
					from #TR_GroupSize_BusinessSegment bs
					left join HPXR.dbo.BUS_SEG_DIM hpxrBS
						--standard matching
						on bs.GRP_ID = hpxrBS.GRP_ID
						and bs.SUBGRP_ID = hpxrBS.SUBGRP_ID
						and bs.PROD_CAT_CD = hpxrBS.PROD_CAT_CD
						and bs.MEDICARE_CONTRACT = hpxrBS.MCARE_CONT
						and bs.CovDate between hpxrBS.EFF_DT and hpxrBS.TERM_DT
						--don't re update Large Groups or Associations
						and (
								hpxrBS.BUS_SEG_3 = 'Large Group'	--check to see if the record is already a large group, if not then update (since it has changed retroactvely to a large group)
								--OR
								--hpxrBS.BUS_SEG_3 = 'Association'	--don't update Associations
								OR
								--don't update NFIB Groups previously listed as an NFIB Association
								--in January of 2015 they became their own groups and the policy number was changed
								--but they kept the same group number and the policy number was overwritten
								hpxrBS.GRP_ID in
								(	
									select distinct
										GRGR_ID	
									from FACETS.[audit].[CMC_GRGR_GROUP]
									where GRGR_POL_NO = '1073409'	--NFIB association
									
								)
							)
				where
					hpxrBS.GRP_ID is null --no match found (either not present or retro change from non large group to Large Group)
					and
					bs.BusinessSegment5 like 'Large%'	--Only check on Large Groups
					and
					bs.StudentHealthPlan = 0 --Don't determine size for Student Health Plans, they will be listed as such
			END


			
			--testing
			--select * from #TR_GroupSize_BusinessSegment_LargeGroups
		
		--This part is only important to Large Groups... if no large groups exist to update then skip it
		IF (select count(*) from #TR_GroupSize_BusinessSegment_LargeGroups) >= 1
		BEGIN
			declare @cnt as int
				,@covDateLarge as datetime
				
			set @covDateLarge = @middate
			set @cnt = 1
			
			--Large Group Size Calculation
			WHILE @cnt <= 12
			BEGIN
				INSERT into #groupSize
				select
					CMC_GRGR_GROUP.GRGR_ID as GRP_ID
					,isnull(rtrim(CMC_MEPE_PRCS_ELIG.CSPD_CAT),'') as CSPD_CAT
					,COUNT(*) as Cnt
					,@covDateLarge
				FROM 
					FACETS.dbo.CMC_MEME_MEMBER AS CMC_MEME_MEMBER
						INNER JOIN FACETS.dbo.CMC_MEPE_PRCS_ELIG AS CMC_MEPE_PRCS_ELIG
							ON CMC_MEME_MEMBER.MEME_CK = CMC_MEPE_PRCS_ELIG.MEME_CK
						INNER JOIN FACETS.dbo.CMC_SBSB_SUBSC AS CMC_SBSB_SUBSC
							ON CMC_MEME_MEMBER.SBSB_CK = CMC_SBSB_SUBSC.SBSB_CK
						INNER JOIN FACETS.dbo.CMC_GRGR_GROUP
							on CMC_MEME_MEMBER.GRGR_CK = CMC_GRGR_GROUP.GRGR_CK
						INNER JOIN FACETS.dbo.CMC_PDDS_PROD_DESC
							on CMC_MEPE_PRCS_ELIG.PDPD_ID = CMC_PDDS_PROD_DESC.PDPD_ID
					
					--pull in only large groups (either all or just ones that were not large groups before but are now, logic above)
					join #TR_GroupSize_BusinessSegment_LargeGroups busSeg
						on CMC_GRGR_GROUP.GRGR_ID = busSeg.GRP_ID
						and isnull(rtrim(CMC_MEPE_PRCS_ELIG.CSPD_CAT),'')  = busSeg.PROD_CAT_CD
						and busSeg.BusinessSegment5 like 'Large%'
						
				where
	
					--CMC_MEPE_PRCS_ELIG.CSPD_CAT = 'M'	--Medical Only
					--and
					MEPE_ELIG_IND = 'Y'
					and 
					@covDateLarge between  MEPE_EFF_DT and MEPE_TERM_DT
					and 
					MEME_SFX = 0	--subscriber only
					and 
					CMC_MEPE_PRCS_ELIG.MEPE_EFF_DT <> CMC_MEPE_PRCS_ELIG.MEPE_TERM_DT
					
				group by
					CMC_GRGR_GROUP.GRGR_ID
					,isnull(rtrim(CMC_MEPE_PRCS_ELIG.CSPD_CAT),'')
				--having count(*) > 0	--make sure they have more than 0 subs covered (since they might not have 12 months of history)
				order by
					CMC_GRGR_GROUP.GRGR_ID
					
				--subtract date by one month
				set @covDateLarge = DATEADD(mm,-1,@covDateLarge)
				
				--increase count
				set @cnt = @cnt+1
			END
			/***************************************************************************************************/
			/***************************************************************************************************/
			/***************************************************************************************************/

		--final determination of group size
		select
			GRP_ID
			,CSPD_CAT
			,AvgMonthsLast12
			,case
				when AvgMonthsLast12 between 0 and 50
					then 'Large - 001 to 050 emp'
				when AvgMonthsLast12 between 51 and 100
					then 'Large - 051 to 100 emp'
				when AvgMonthsLast12 between 101 and 249
					then 'Large - 101 to 249 emp'
				when AvgMonthsLast12 between 250 and 499
					then 'Large - 250 to 499 emp'
				when AvgMonthsLast12 between 500 and 999
					then 'Large - 500 to 999 emp'
				when AvgMonthsLast12>= 1000
					then 'Large - 1000+ emp'
			end as LargeGroupSize
		INTO #LargeGroupSize_Final
		from
		(
			select 
				GRP_ID
				,CSPD_CAT
				,COUNT(*) as Months
				,SUM(MemberMonths) as MemberMonths
				,round(CONVERT(float,sum(MemberMonths))/CONVERT(float,COUNT(*)),0) as AvgMonthsLast12
			from #groupSize
			where MemberMonths > 0	--Must have member months (don't want to include months before coverage began or after coverage ended for calc
			group by 
				GRP_ID
				,CSPD_CAT
		) foo
		where
			exists	--Make sure current month being calc'd has values (otherwise the group has been termed)
				(
					select 1
					from #groupSize sub
					where
					sub.GRP_ID = foo.GRP_ID
					and sub.CSPD_CAT = foo.CSPD_CAT
					and sub.CovDate = @middate	--current month being calculated
				)
		
		order by 
			GRP_ID
	
		/***************************************************************************************************/
		
		/*
		--remove Large groups that weren't updated
		delete #TR_GroupSize_BusinessSegment
		where not exists
		(
			select 1 
			from  #LargeGroupSize_Final
			where  #TR_GroupSize_BusinessSegment.GRP_ID = #LargeGroupSize_Final.GRP_ID
			and #TR_GroupSize_BusinessSegment.PROD_CAT_CD = #LargeGroupSize_Final.CSPD_CAT
			and #TR_GroupSize_BusinessSegment.CovDate = @middate	--delete only the current month

		)
		and
		#TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Large%'	--only remove Large Groups	
		*/
		/***************************************************************************************************/
	
		--update groupsize with proper Large Group Sizes
		
		update #TR_GroupSize_BusinessSegment
		set BusinessSegment5 = #LargeGroupSize_Final.LargeGroupSize
		from #LargeGroupSize_Final
		where  #TR_GroupSize_BusinessSegment.GRP_ID = #LargeGroupSize_Final.GRP_ID
			and #TR_GroupSize_BusinessSegment.PROD_CAT_CD = #LargeGroupSize_Final.CSPD_CAT
			and #TR_GroupSize_BusinessSegment.CovDate = @middate
		

		--drop table #LargeGroupSize_Final

	END
	/*ELSE
	BEGIN
		--if no large groups exist to update then just delete them
		delete #TR_GroupSize_BusinessSegment
		where BusinessSegment5  = 'Large'

		
	END	*/
	/***************************************************************************************************/
		--insert month of data
		INSERT INTO #tempBusinessSegment
		select
			GRP_ID
			,MEDICARE_CONTRACT
			,PROD_CAT_CD
			,CASE
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('SEHI - Not Exchange','HIPAA - Not Exchange','Small - Not Exchange')
					then 'Commercial'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('SEHI - Exchange','HIPAA - Exchange','Small - Exchange')
					then 'Commercial'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Large%'
					then 'Commercial'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Association')
					then 'Commercial'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Healthy Kids','Medicare Supplement','Short Term','Individual - Not Exchange','Portability','Clear One Portability')
					then 'Commercial'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Individual - Exchange')
					then 'Commercial'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Self Funded - PSHP','Self Funded - PS Employee Plan')
					then 'Commercial'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Medicaid%'
					then 'Medicaid'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Cover All Kids%'
					then 'Cover All Kids'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Medicare Advantage - Group - H3864 (HMO)','Medicare Advantage - Individual - H3864 (HMO)','Medicare Advantage - Group - H4754 (PPO)','Medicare Advantage - Individual - H4754 (PPO)')
					then 'Medicare'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Self Funded - PSA')
					then 'Commercial'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 = 'Minimum Premium'
					then 'Commercial'	
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Student Health Plan')
					then  'Commercial'
				else #TR_GroupSize_BusinessSegment.BusinessSegment5
			end as BusinessSegment1
			,CASE
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('SEHI - Not Exchange','HIPAA - Not Exchange','Small - Not Exchange')
					then 'Fully Insured'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('SEHI - Exchange','HIPAA - Exchange','Small - Exchange')
					then 'Fully Insured'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Large%'
					then 'Fully Insured'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Association')
					then 'Fully Insured'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Healthy Kids','Medicare Supplement','Short Term','Individual - Not Exchange','Portability','Clear One Portability')
					then 'Fully Insured'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Individual - Exchange')
					then 'Fully Insured'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Self Funded - PSHP','Self Funded - PS Employee Plan')
					then 'Self Funded'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Medicaid%'
					then 'Medicaid'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Cover All Kids%'
					then 'Cover All Kids'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Medicare Advantage - Group - H3864 (HMO)','Medicare Advantage - Individual - H3864 (HMO)','Medicare Advantage - Group - H4754 (PPO)','Medicare Advantage - Individual - H4754 (PPO)')
					then 'Medicare'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Self Funded - PSA')
					then 'Self Funded'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 = 'Minimum Premium'
					then 'Fully Insured'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Student Health Plan')
					then 'Fully Insured'
				else #TR_GroupSize_BusinessSegment.BusinessSegment5
			end as BusinessSegment2
			,CASE
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('SEHI - Not Exchange','HIPAA - Not Exchange','Small - Not Exchange')
					then 'Small Group'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('SEHI - Exchange','HIPAA - Exchange','Small - Exchange')
					then 'Small Group'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Large%'
					then 'Large Group'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Association')
					then 'Association'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Healthy Kids','Medicare Supplement','Short Term','Individual - Not Exchange','Portability','Clear One Portability')
					then 'Individual'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Individual - Exchange')
					then 'Individual'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Self Funded - PSHP','Self Funded - PS Employee Plan')
					then 'Self Funded'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Medicaid%'
					then 'Medicaid'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Cover All Kids%'
					then 'Cover All Kids'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Medicare Advantage - Group - H3864 (HMO)','Medicare Advantage - Group - H4754 (PPO)')
					then 'Medicare - Group'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Medicare Advantage - Individual - H3864 (HMO)','Medicare Advantage - Individual - H4754 (PPO)')
					then 'Medicare - Individual'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Self Funded - PSA')
					then 'Self Funded'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 = 'Minimum Premium'
					then 'Large Group'
				else #TR_GroupSize_BusinessSegment.BusinessSegment5
			end as BusinessSegment3
			,case
				when #TR_GroupSize_BusinessSegment.StudentHealthPlan = 1
					then  'Student Health Plan'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 like 'Large%'
					then 'Large'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Self Funded - PS Employee Plan','Self Funded - PSHP')
					then 'Self Funded - PSHP'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 = 'Clear One Portability'
					then 'Portability'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('SEHI - Not Exchange','HIPAA - Not Exchange','Small - Not Exchange')
					then 'Small Group - Not Exchange'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('SEHI - Exchange','HIPAA - Exchange','Small - Exchange')
					then 'Small Group - Exchange'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Individual - Not Exchange')
					then 'Individual - Not Exchange'
				when #TR_GroupSize_BusinessSegment.BusinessSegment5 IN ('Individual - Exchange')
					then 'Individual - Exchange'
				
				else #TR_GroupSize_BusinessSegment.BusinessSegment5
			end as BusinessSegment4
			,case 
				when #TR_GroupSize_BusinessSegment.StudentHealthPlan = 1
					then  'Student Health Plan'
				else BusinessSegment5 
			end as BusinessSegment5
			,@startdate
			,@enddate	
			,@middate
			,SUBGRP_ID
		from #TR_GroupSize_BusinessSegment #TR_GroupSize_BusinessSegment
		where @middate = CovDate
		
		--testing
		--select * from #tempBusinessSegment
		/***************************************************************************************************/
		--removed logic now that we always update Large Groups if they changed from Non Large Group to Large Group
		/*IF @updateLargeGroup = 1
		BEGIN
			UPDATE #tempBusinessSegment
			set BusinessSegment5 = 'Large - Size Unknown'
			where BusinessSegment5  = 'Large'

			drop table #LargeGroupSize_Final

		END
		ELSE IF @updateLargeGroup = 0
		BEGIN
			--We are not updating Large Groups so don't bother!
			delete #tempBusinessSegment
			where BusinessSegment5  = 'Large'
		END 
		*/
		/***************************************************************************************************/
			--Create Index
		create clustered index index_tempBusinessSegment on #tempBusinessSegment
		(
			[GRP_ID]
			,[MEDICARE_CONTRACT]
			,[PROD_CAT_CD]
			,[SUBGRP_ID]
			,[effDate]
			,[termdate]
			,[middate]
		)

		
		/***************************************************************************************************/
		--For Dental Only records update all other Bus Seg records (by Product Cat) for given month with
		--the value in Dental Only
		UPDATE pri
		set BusinessSegment1 = lkp.BusinessSegment1
			,BusinessSegment2 = lkp.BusinessSegment2
			,BusinessSegment3 = lkp.BusinessSegment3
			,BusinessSegment4 = lkp.BusinessSegment4
			,BusinessSegment5 = lkp.BusinessSegment5
		from #tempBusinessSegment pri
			join #tempBusinessSegment lkp
				on pri.GRP_ID = lkp.GRP_ID
				and 
				pri.SUBGRP_ID = lkp.SUBGRP_ID
				and
				pri.MEDICARE_CONTRACT = lkp.MEDICARE_CONTRACT
				and
				pri.middate = lkp.middate
				and
				pri.effDate = lkp.effDate
				and
				pri.termdate = lkp.termdate
				and
				lkp.PROD_CAT_CD = 'D'	--Dental
				
		where
			pri.middate = @middate
			and
			pri.effDate = @startdate
			and
			pri.termdate = @enddate	
			and
			pri.PROD_CAT_CD not in ('D')	--update records that aren't dental
			and
			--make sure that they have Dental Coverage!
			exists
			(
				select top 1 1
				from FACETS.dbo.CMC_MEPE_PRCS_ELIG eligF
					join FACETS.dbo.CMC_GRGR_GROUP gF
						on eligF.GRGR_CK = gF.GRGR_CK
				where
					eligF.MEPE_ELIG_IND = 'Y'
					and
					eligF.CSPD_CAT = 'D'
					and
					gF.GRGR_ID = pri.GRP_ID
					and
					--pull eligiblity based on month
					convert(varchar(6),pri.middate,112) between convert(varchar(6),eligF.MEPE_EFF_DT,112) and convert(varchar(6),eligF.MEPE_TERM_DT,112)
					and
					--exclude these records... typically indicates cancellation... if it really respresents 1 day of coverage other coverage should exist for other members
					eligF.MEPE_EFF_DT <> eligF.MEPE_TERM_DT
			)
			and
		
			--make sure that no Medical enrollment exists... if they have enrollment they aren't Dental only
			not exists
			(
				select top 1 1
				from FACETS.dbo.CMC_MEPE_PRCS_ELIG eligF
					join FACETS.dbo.CMC_GRGR_GROUP gF
						on eligF.GRGR_CK = gF.GRGR_CK
				where
					eligF.MEPE_ELIG_IND = 'Y'
					and
					eligF.CSPD_CAT = 'M'
					and
					gF.GRGR_ID = pri.GRP_ID
					and
					--pull eligiblity based on month
					convert(varchar(6),pri.middate,112) between convert(varchar(6),eligF.MEPE_EFF_DT,112) and convert(varchar(6),eligF.MEPE_TERM_DT,112)
					and
					--exclude these records... typically indicates cancellation... if it really respresents 1 day of coverage other coverage should exist for other members
					eligF.MEPE_EFF_DT <> eligF.MEPE_TERM_DT
			)
			and
			(
				--check to see if business segments don't match
				pri.BusinessSegment1 <> lkp.BusinessSegment1
				OR 
				pri.BusinessSegment2 <> lkp.BusinessSegment2
				OR 
				pri.BusinessSegment3 <> lkp.BusinessSegment3
				OR 
				pri.BusinessSegment4 <> lkp.BusinessSegment4
				OR 
				pri.BusinessSegment5 <> lkp.BusinessSegment5
			)
			
		/***************************************************************************************************/
		--For Vision Only records update all other Bus Seg records (by Product Cat) for given month with
		--the value in Vision Only
		UPDATE pri
		set BusinessSegment1 = lkp.BusinessSegment1
			,BusinessSegment2 = lkp.BusinessSegment2
			,BusinessSegment3 = lkp.BusinessSegment3
			,BusinessSegment4 = lkp.BusinessSegment4
			,BusinessSegment5 = lkp.BusinessSegment5
		from #tempBusinessSegment pri
			join #tempBusinessSegment lkp
				on pri.GRP_ID = lkp.GRP_ID
				and 
				pri.SUBGRP_ID = lkp.SUBGRP_ID
				and
				pri.MEDICARE_CONTRACT = lkp.MEDICARE_CONTRACT
				and
				pri.middate = lkp.middate
				and
				pri.effDate = lkp.effDate
				and
				pri.termdate = lkp.termdate
				and
				lkp.PROD_CAT_CD = 'V'	--Vision
				
		where
			pri.middate = @middate
			and
			pri.effDate = @startdate
			and
			pri.termdate = @enddate	
			and
			pri.PROD_CAT_CD not in ('V')	--update records that aren't Vision
			and
			--make sure that they have Vision Coverage!
			exists
			(
				select top 1 1
				from FACETS.dbo.CMC_MEPE_PRCS_ELIG eligF
					join FACETS.dbo.CMC_GRGR_GROUP gF
						on eligF.GRGR_CK = gF.GRGR_CK
				where
					eligF.MEPE_ELIG_IND = 'Y'
					and
					eligF.CSPD_CAT = 'V'
					and
					gF.GRGR_ID = pri.GRP_ID
					and
					--pull eligiblity based on month
					convert(varchar(6),pri.middate,112) between convert(varchar(6),eligF.MEPE_EFF_DT,112) and convert(varchar(6),eligF.MEPE_TERM_DT,112)
					and
					--exclude these records... typically indicates cancellation... if it really respresents 1 day of coverage other coverage should exist for other members
					eligF.MEPE_EFF_DT <> eligF.MEPE_TERM_DT
			)
			and
		
			--make sure that no Medical enrollment exists... if they have enrollment they aren't Vision only
			not exists
			(
				select top 1 1
				from FACETS.dbo.CMC_MEPE_PRCS_ELIG eligF
					join FACETS.dbo.CMC_GRGR_GROUP gF
						on eligF.GRGR_CK = gF.GRGR_CK
				where
					eligF.MEPE_ELIG_IND = 'Y'
					and
					eligF.CSPD_CAT = 'M'
					and
					gF.GRGR_ID = pri.GRP_ID
					and
					--pull eligiblity based on month
					convert(varchar(6),pri.middate,112) between convert(varchar(6),eligF.MEPE_EFF_DT,112) and convert(varchar(6),eligF.MEPE_TERM_DT,112)
					and
					--exclude these records... typically indicates cancellation... if it really respresents 1 day of coverage other coverage should exist for other members
					eligF.MEPE_EFF_DT <> eligF.MEPE_TERM_DT
			)
			and
			(
				--check to see if business segments don't match
				pri.BusinessSegment1 <> lkp.BusinessSegment1
				OR 
				pri.BusinessSegment2 <> lkp.BusinessSegment2
				OR 
				pri.BusinessSegment3 <> lkp.BusinessSegment3
				OR 
				pri.BusinessSegment4 <> lkp.BusinessSegment4
				OR 
				pri.BusinessSegment5 <> lkp.BusinessSegment5
			)

		
		/***************************************************************************************************/
		--Update all Bus Seg by Product Cat with the Medical Bus Seg assignment (except when Dental or Vision
		--are a different BUS SEG 2 then the Medical - except for Unclassified. This indicates they should be seperate.
		UPDATE pri
		set BusinessSegment1 = lkp.BusinessSegment1
			,BusinessSegment2 = lkp.BusinessSegment2
			,BusinessSegment3 = lkp.BusinessSegment3
			,BusinessSegment4 = lkp.BusinessSegment4
			,BusinessSegment5 = lkp.BusinessSegment5
		from #tempBusinessSegment pri
			join #tempBusinessSegment lkp
				on pri.GRP_ID = lkp.GRP_ID
				and 
				pri.SUBGRP_ID = lkp.SUBGRP_ID
				and
				pri.MEDICARE_CONTRACT = lkp.MEDICARE_CONTRACT
				and
				pri.middate = lkp.middate
				and
				pri.effDate = lkp.effDate
				and
				pri.termdate = lkp.termdate
				and
				lkp.PROD_CAT_CD = 'M'	--Medical
				
		where
			pri.middate = @middate
			and
			pri.effDate = @startdate
			and
			pri.termdate = @enddate
			and
			pri.PROD_CAT_CD not in ('M')	--update records that aren't Medical
			and
			--If the product is Vision or Dental make sure it's not a diff bus seg 2
			not exists
			(
				select top 1 1
				from #tempBusinessSegment med
				where
					pri.GRP_ID = med.GRP_ID
					and 
					pri.SUBGRP_ID = med.SUBGRP_ID
					and
					pri.MEDICARE_CONTRACT = med.MEDICARE_CONTRACT
					and
					pri.middate = med.middate
					and
					pri.effDate = med.effDate
					and
					pri.termdate = med.termdate
					and
					med.PROD_CAT_CD = 'M'	--Medical
					and 
					pri.PROD_CAT_CD in ('D','V')	--primary is a dental or vision record
					and
					case 
						when pri.BusinessSegment2 = 'Unclassified'
							then med.BusinessSegment2	--if Unclassified then we want to update so set the same as the compare
						else pri.BusinessSegment2	--if it isn't unclassified then make sure and compare the business segments to see if we want to update
					end
						<> med.BusinessSegment2	--Business Segments are different

			)
			and
			(
				--check to see if business segments don't match, no need to update if they already do
				pri.BusinessSegment1 <> lkp.BusinessSegment1
				OR 
				pri.BusinessSegment2 <> lkp.BusinessSegment2
				OR 
				pri.BusinessSegment3 <> lkp.BusinessSegment3
				OR 
				pri.BusinessSegment4 <> lkp.BusinessSegment4
				OR 
				pri.BusinessSegment5 <> lkp.BusinessSegment5
			)
		
		/***************************************************************************************************/
		--Add in business segments for Products the Group has no members assigned to
		--This will ensure all claims that come through are assigned to an appropriate business segment
		--Sometimes a claim will come in and is processed even if the group doesn't have that particular
		--	category of coverage
		
		
		/****************************************************************************/
		--Add records based on Dental Product Category Code if Medical doesn't exist!
			INSERT INTO #tempBusinessSegment
			select 
				bs.[GRP_ID]
				,bs.[MEDICARE_CONTRACT] 
				,prd.[PROD_CAT_CD] 
				,bs.[BusinessSegment1] 
				,bs.[BusinessSegment2]
				,bs.[BusinessSegment3] 
				,bs.[BusinessSegment4] 
				,bs.[BusinessSegment5] 
				,bs.[effDate]
				,bs.[termdate] 
				,bs.[middate] 
				,bs.SUBGRP_ID 
			from #tempBusinessSegment bs
				join @PROD_CAT_CD_LIST prd
					on prd.PROD_CAT_CD <> 'D'	--exclude Dental
			where
				bs.PROD_CAT_CD = 'D' --pull in dental record
				and
				--exclude product category codes that already exist
				not exists
				(
					select *
					from #tempBusinessSegment subBS
					where 
						subBS.GRP_ID = bs.GRP_ID
						and
						subBS.SUBGRP_ID = bs.SUBGRP_ID
						and
						subBS.MEDICARE_CONTRACT = bs.MEDICARE_CONTRACT
						and
						subBS.effDate = bs.effDate
						and
						subBS.termdate = bs.termdate
						and
						subBS.middate = bs.middate
						and 
						subBS.PROD_CAT_CD = prd.PROD_CAT_CD	--product matches
				)
				and
				--make sure medical record doesn't exist, otherwise we want to use the medical record as the base
				not exists
				(
					select *
					from #tempBusinessSegment subBS
					where 
						subBS.GRP_ID = bs.GRP_ID
						and
						subBS.SUBGRP_ID = bs.SUBGRP_ID
						and
						subBS.MEDICARE_CONTRACT = bs.MEDICARE_CONTRACT
						and
						subBS.effDate = bs.effDate
						and
						subBS.termdate = bs.termdate
						and
						subBS.middate = bs.middate
						and 
						subBS.PROD_CAT_CD = 'M'	--look for medical
				)

				
		/****************************************************************************/
	
		--Add records based on Vision Product Category Code if Medical doesn't exist!
			INSERT INTO #tempBusinessSegment
			select 
				bs.[GRP_ID]
				,bs.[MEDICARE_CONTRACT] 
				,prd.[PROD_CAT_CD] 
				,bs.[BusinessSegment1] 
				,bs.[BusinessSegment2]
				,bs.[BusinessSegment3] 
				,bs.[BusinessSegment4] 
				,bs.[BusinessSegment5] 
				,bs.[effDate]
				,bs.[termdate] 
				,bs.[middate] 
				,bs.SUBGRP_ID 
			from #tempBusinessSegment bs
				join @PROD_CAT_CD_LIST prd
					on prd.PROD_CAT_CD <> 'V'	--exclude Vision
			where
				bs.PROD_CAT_CD = 'V' --pull in Vision record
				and
				--exclude product category codes that already exist
				not exists
				(
					select *
					from #tempBusinessSegment subBS
					where 
						subBS.GRP_ID = bs.GRP_ID
						and
						subBS.SUBGRP_ID = bs.SUBGRP_ID
						and
						subBS.MEDICARE_CONTRACT = bs.MEDICARE_CONTRACT
						and
						subBS.effDate = bs.effDate
						and
						subBS.termdate = bs.termdate
						and
						subBS.middate = bs.middate
						and 
						subBS.PROD_CAT_CD = prd.PROD_CAT_CD	--product matches
				)
				and
				--make sure medical record doesn't exist, otherwise we want to use the medical record as the base
				not exists
				(
					select *
					from #tempBusinessSegment subBS
					where 
						subBS.GRP_ID = bs.GRP_ID
						and
						subBS.SUBGRP_ID = bs.SUBGRP_ID
						and
						subBS.MEDICARE_CONTRACT = bs.MEDICARE_CONTRACT
						and
						subBS.effDate = bs.effDate
						and
						subBS.termdate = bs.termdate
						and
						subBS.middate = bs.middate
						and 
						subBS.PROD_CAT_CD = 'M'	--look for medical
				)
	
				
		/****************************************************************************/
		
			--Add records based on Medical Product Category Code
			INSERT INTO #tempBusinessSegment
			select 
				bs.[GRP_ID]
				,bs.[MEDICARE_CONTRACT] 
				,prd.[PROD_CAT_CD] 
				,bs.[BusinessSegment1] 
				,bs.[BusinessSegment2]
				,bs.[BusinessSegment3] 
				,bs.[BusinessSegment4] 
				,bs.[BusinessSegment5] 
				,bs.[effDate]
				,bs.[termdate] 
				,bs.[middate] 
				,bs.SUBGRP_ID 
			from #tempBusinessSegment bs
				join @PROD_CAT_CD_LIST prd
					on prd.PROD_CAT_CD <> 'M'	--exclude medical
			where
				bs.PROD_CAT_CD = 'M'
				and
				--exclude product category codes that already exist
				not exists
				(
					select *
					from #tempBusinessSegment subBS
					where 
						subBS.GRP_ID = bs.GRP_ID
						and
						subBS.SUBGRP_ID = bs.SUBGRP_ID
						and
						subBS.MEDICARE_CONTRACT = bs.MEDICARE_CONTRACT
						and
						subBS.effDate = bs.effDate
						and
						subBS.termdate = bs.termdate
						and
						subBS.middate = bs.middate
						and 
						subBS.PROD_CAT_CD = prd.PROD_CAT_CD	--product matches
				)
				
				
		
		/***************************************************************************************************/
		--select count(*) from #TR_GroupSize_BusinessSegment_LargeGroups	--testing

		IF (select count(*) from #TR_GroupSize_BusinessSegment_LargeGroups) >= 1
		--update groupsize with proper Large Group Sizes
		BEGIN
			--remove Large groups that aren't being updated (if @updateLargeGroup it's all large groups, if @updateLargeGroup = 0 it's only groups that weren't large before) 
			delete #tempBusinessSegment
			where not exists
			(
				select 1 
				from  #LargeGroupSize_Final
				where  #tempBusinessSegment.GRP_ID = #LargeGroupSize_Final.GRP_ID
				--and #tempBusinessSegment.PROD_CAT_CD = #LargeGroupSize_Final.CSPD_CAT	--removed 8/31/2016 as this removed the additional product categories being added (where no membership for those prod categories exist)
				and #tempBusinessSegment.[middate] = @middate	--delete only the current month

			)
			and
			#tempBusinessSegment.BusinessSegment5 like 'Large%'	--only remove Large Groups	
		
		
			drop table #LargeGroupSize_Final
		
		END
		ELSE
		BEGIN
			--if no large groups exist to update then just delete them
			delete #tempBusinessSegment
			where BusinessSegment5  = 'Large'


		
		END	


		/***************************************************************************************************/
		--Set unknown Large Groups to Large - Size Unknown (updated with most recent info later in sproc
		UPDATE #tempBusinessSegment
			set BusinessSegment5 = 'Large - Size Unknown'
			where 
				BusinessSegment5  = 'Large'
				and
				middate = @middate
				and
				effDate = @startdate
				and
				termdate = @enddate

		/***************************************************************************************************/

		INSERT INTO HPXR_STAGE.stage.BusinessSegment
		select *
		from #tempBusinessSegment

		/***************************************************************************************************/

		drop table #Size_Prod
		drop table #groupSize
		
		drop table #TR_GroupSize_BusinessSegment
		drop table #TR_GroupSize_BusinessSegment_LargeGroups
		
		drop table #tempBusinessSegment
		drop table #StudentHealthPlan
		
		
		--testing
		--select * from #tempBusinessSegment	where GRP_ID = 'G0035355'
		/***************************************************************************************************/

		set	@enddate = DATEADD(dd,-1,DATEADD(mm,2,@startdate))	--last day of next month
		set	@startdate = DATEADD(mm,1,@startdate)	--start of next month
		set	@middate = DATEADD(mm,1,@middate) --15th of next month

		/***************************************************************************************************/
	END
	/***************************************************************************************************/
	/***************************************************************************************************/

	/***************************************************************************************************/
	/***************************************************************************************************/
	----Apply Future Months using the last date populated

	WHILE @enddate <= @finaldate	
	BEGIN
		INSERT INTO HPXR_STAGE.stage.BusinessSegment
		select	
			[GRP_ID],
			MEDICARE_CONTRACT,
			PROD_CAT_CD,
			[BusinessSegment1],
			[BusinessSegment2],
			[BusinessSegment3],
			[BusinessSegment4],
			[BusinessSegment5],
			@startdate as [effDate],
			@enddate as [termdate] ,
			@middate as midDate,
			SUBGRP_ID
		from HPXR_STAGE.stage.BusinessSegment
		where 
			@originalEndDate = [termdate]

	/***************************************************************************************************/
	--add month to each date
	set	@enddate = DATEADD(dd,-1,DATEADD(mm,2,@startdate))	--last day of next month
	set	@startdate = DATEADD(mm,1,@startdate)	--start of next month
	set	@middate = DATEADD(mm,1,@middate) --15th of next month

	/***************************************************************************************************/

	END	--END WHILE

	
	--Update large groups listed as Unknown Size
	--IF @updateLargeGroup = 1
		--BEGIN

			--Update Unknown Large Groups with last known size
			--first look in HPXR_STAGE.stage.BusinessSegment, if not present in there then look in HPXR.dbo.BUS_SEG_DIM
			UPDATE HPXR_STAGE.stage.BusinessSegment
			set BusinessSegment5 = lkp.BusinessSegment5
				,BusinessSegment4 = lkp.BusinessSegment4
				,BusinessSegment3 = lkp.BusinessSegment3
				,BusinessSegment2 = lkp.BusinessSegment2
				,BusinessSegment1 = lkp.BusinessSegment1
			from HPXR_STAGE.stage.BusinessSegment
				INNER JOIN HPXR_STAGE.stage.BusinessSegment lkp
					on lkp.GRP_ID = BusinessSegment.GRP_ID
					and isnull(lkp.MEDICARE_CONTRACT,'') = isnull(BusinessSegment.MEDICARE_CONTRACT,'')
					and lkp.PROD_CAT_CD = BusinessSegment.PROD_CAT_CD
					and BusinessSegment.BusinessSegment5 = 'Large - Size Unknown'
					and	lkp.middate =
					(
						select max(middate) as middate
						from HPXR_STAGE.stage.BusinessSegment sub
						where
							sub.GRP_ID = BusinessSegment.GRP_ID
							and isnull(sub.MEDICARE_CONTRACT,'') = isnull(BusinessSegment.MEDICARE_CONTRACT,'')
							and sub.PROD_CAT_CD = BusinessSegment.PROD_CAT_CD
							and sub.[middate] <= BusinessSegment.[middate]
							and sub.BusinessSegment5 <> 'Large - Size Unknown'	--large group is not known
							--and sub.BusinessSegment4 = 'Large'	--is a large group
					)

			--look in HPXR.dbo.BUS_SEG_DIM
			UPDATE HPXR_STAGE.stage.BusinessSegment
			set BusinessSegment5 = lkp.BUS_SEG_5
				,BusinessSegment4 = lkp.BUS_SEG_4
				,BusinessSegment3 = lkp.BUS_SEG_3
				,BusinessSegment2 = lkp.BUS_SEG_2
				,BusinessSegment1 = lkp.BUS_SEG_1
			from HPXR_STAGE.stage.BusinessSegment
				INNER JOIN BUS_SEG_DIM lkp
					on lkp.GRP_ID = BusinessSegment.GRP_ID
					and isnull(lkp.MCARE_CONT,'') = isnull(BusinessSegment.MEDICARE_CONTRACT,'')
					and lkp.PROD_CAT_CD = BusinessSegment.PROD_CAT_CD
					and BusinessSegment.BusinessSegment5 = 'Large - Size Unknown'
					and lkp.YEAR_MONTH =
					(
						select max(sub.YEAR_MONTH) as YEAR_MONTH
						from BUS_SEG_DIM sub
						where
							sub.GRP_ID =  BusinessSegment.GRP_ID
							and isnull(sub.MCARE_CONT,'') = isnull(BusinessSegment.MEDICARE_CONTRACT,'')
							and sub.PROD_CAT_CD = BusinessSegment.PROD_CAT_CD
							and sub.YEAR_MONTH <= convert(varchar(6),BusinessSegment.[middate],112)
							and sub.BUS_SEG_5 <> 'Large - Size Unknown'	--large group is not known
							--and sub.BUS_SEG_4 = 'Large'	--is a large group
					)

		--END

	

	/***************************************************************************************************/
	/***************************************************************************************************/

	/***************************************************************************************************/
	
	/***************************************************************************************************/
	
	--return resultant table
	select *
	from HPXR_STAGE.stage.BusinessSegment
	--where BusinessSegment1 = 'Cover All Kids'	--test
	--where GRP_ID = 'G0035947'
	
	--drop table #tempBusinessSegment
	
	
END





GO


