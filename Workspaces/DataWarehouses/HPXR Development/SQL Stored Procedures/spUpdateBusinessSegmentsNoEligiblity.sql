USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spUpdateBusinessSegmentsNoEligiblity]    Script Date: 3/24/2014 3:24:29 PM ******/
IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'spUpdateBusinessSegmentsNoEligiblity')
	DROP PROCEDURE [dbo].[spUpdateBusinessSegmentsNoEligiblity]
GO

/****** Object:  StoredProcedure [dbo].[spUpdateBusinessSegmentsNoEligiblity]    Script Date: 3/24/2014 3:24:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 2016-01-08
-- Description:	Cleans up Business Segments by updating ummatching segment based between product category codes.
--				The main Business Segment ETL handles this but this will catch any historical records that no longer have eligiblity
--				and ensure that record is updated appropriately
-- Change Log
-- Date			User			Description of Change
-- 2016-01-08	James Hanson	Created Sproc
-- 2016-01-26	James Hanson	Added exception logic on Unclassified Dental\Vision records when updating from Medical
--
-- =============================================
/*testing
	exec dbo.spUpdateBusinessSegmentsNoEligiblity
	
*/
CREATE PROCEDURE [dbo].[spUpdateBusinessSegmentsNoEligiblity]
	
as
BEGIN
	--exec [spUpdateBusinessSegmentsNoEligiblity]
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

/***************************************************************************************************/
	--For Dental Only records update all other Bus Seg records (by Product Cat) for given month with
	--the value in Dental Only
	UPDATE pri
	set BUS_SEG_1 = lkp.BUS_SEG_1
		,BUS_SEG_2 = lkp.BUS_SEG_2
		,BUS_SEG_3 = lkp.BUS_SEG_3
		,BUS_SEG_4 = lkp.BUS_SEG_4
		,BUS_SEG_5 = lkp.BUS_SEG_5
	from dbo.BUS_SEG_DIM pri
		join dbo.BUS_SEG_DIM lkp
			on pri.GRP_ID = lkp.GRP_ID
			and 
			pri.SUBGRP_ID = lkp.SUBGRP_ID
			and
			pri.MCARE_CONT = lkp.MCARE_CONT
			and
			pri.YEAR_MONTH = lkp.YEAR_MONTH
			and
			pri.EFF_DT = lkp.EFF_DT
			and
			pri.TERM_DT = lkp.TERM_DT
			and
			lkp.PROD_CAT_CD = 'D'	--Dental
				
	where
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
				pri.YEAR_MONTH between convert(varchar(6),eligF.MEPE_EFF_DT,112) and convert(varchar(6),eligF.MEPE_TERM_DT,112)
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
				pri.YEAR_MONTH between convert(varchar(6),eligF.MEPE_EFF_DT,112) and convert(varchar(6),eligF.MEPE_TERM_DT,112)
				and
				--exclude these records... typically indicates cancellation... if it really respresents 1 day of coverage other coverage should exist for other members
				eligF.MEPE_EFF_DT <> eligF.MEPE_TERM_DT
		)
		and
		(
			--check to see if business segments don't match
			pri.BUS_SEG_1 <> lkp.BUS_SEG_1
			OR 
			pri.BUS_SEG_2 <> lkp.BUS_SEG_2
			OR 
			pri.BUS_SEG_3 <> lkp.BUS_SEG_3
			OR 
			pri.BUS_SEG_4 <> lkp.BUS_SEG_4
			OR 
			pri.BUS_SEG_5 <> lkp.BUS_SEG_5
		)
		--order by pri.GRP_ID,pri.YEAR_MONTH,pri.PROD_CAT_CD
/***************************************************************************************************/


	--For Vision Only records update all other Bus Seg records (by Product Cat) for given month with
	--the value in Vision Only
	UPDATE pri
	set BUS_SEG_1 = lkp.BUS_SEG_1
		,BUS_SEG_2 = lkp.BUS_SEG_2
		,BUS_SEG_3 = lkp.BUS_SEG_3
		,BUS_SEG_4 = lkp.BUS_SEG_4
		,BUS_SEG_5 = lkp.BUS_SEG_5
	from dbo.BUS_SEG_DIM pri
		join dbo.BUS_SEG_DIM lkp
			on pri.GRP_ID = lkp.GRP_ID
			and 
			pri.SUBGRP_ID = lkp.SUBGRP_ID
			and
			pri.MCARE_CONT = lkp.MCARE_CONT
			and
			pri.YEAR_MONTH = lkp.YEAR_MONTH
			and
			pri.EFF_DT = lkp.EFF_DT
			and
			pri.TERM_DT = lkp.TERM_DT
			and
			lkp.PROD_CAT_CD = 'V'	--Vision
				
	where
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
				pri.YEAR_MONTH between convert(varchar(6),eligF.MEPE_EFF_DT,112) and convert(varchar(6),eligF.MEPE_TERM_DT,112)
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
				pri.YEAR_MONTH between convert(varchar(6),eligF.MEPE_EFF_DT,112) and convert(varchar(6),eligF.MEPE_TERM_DT,112)
				and
				--exclude these records... typically indicates cancellation... if it really respresents 1 day of coverage other coverage should exist for other members
				eligF.MEPE_EFF_DT <> eligF.MEPE_TERM_DT
		)
		and
		(
			--check to see if business segments don't match
			pri.BUS_SEG_1 <> lkp.BUS_SEG_1
			OR 
			pri.BUS_SEG_2 <> lkp.BUS_SEG_2
			OR 
			pri.BUS_SEG_3 <> lkp.BUS_SEG_3
			OR 
			pri.BUS_SEG_4 <> lkp.BUS_SEG_4
			OR 
			pri.BUS_SEG_5 <> lkp.BUS_SEG_5
		)



/***************************************************************************************************/


	--Update all Bus Seg by Product Cat with the Medical Bus Seg assignment (except when Dental or Vision
	--are a different BUS SEG 2 then the Medical. This indicates they should be seperate.
	UPDATE pri
	set BUS_SEG_1 = lkp.BUS_SEG_1
		,BUS_SEG_2 = lkp.BUS_SEG_2
		,BUS_SEG_3 = lkp.BUS_SEG_3
		,BUS_SEG_4 = lkp.BUS_SEG_4
		,BUS_SEG_5 = lkp.BUS_SEG_5
	from dbo.BUS_SEG_DIM pri
		join dbo.BUS_SEG_DIM lkp
			on pri.GRP_ID = lkp.GRP_ID
			and 
			pri.SUBGRP_ID = lkp.SUBGRP_ID
			and
			pri.MCARE_CONT = lkp.MCARE_CONT
			and
			pri.YEAR_MONTH = lkp.YEAR_MONTH
			and
			pri.EFF_DT = lkp.EFF_DT
			and
			pri.TERM_DT = lkp.TERM_DT
			and
			lkp.PROD_CAT_CD = 'M'	--Medical
				
	where
		pri.PROD_CAT_CD not in ('M')	--update records that aren't Medical
		and
		--If the product is Vision or Dental make sure it's not a diff bus seg 2... this indicates it should be seperate (e.g. self funded dental, fully insured medical)
		not exists
		(
			select top 1 1
			from dbo.BUS_SEG_DIM med
			where
				pri.GRP_ID = med.GRP_ID
				and 
				pri.SUBGRP_ID = med.SUBGRP_ID
				and
				pri.MCARE_CONT = med.MCARE_CONT
				and
				pri.YEAR_MONTH = med.YEAR_MONTH
				and
				pri.EFF_DT = med.EFF_DT
				and
				pri.TERM_DT = med.TERM_DT
				and
				med.PROD_CAT_CD = 'M'	--Medical
				and 
				pri.PROD_CAT_CD in ('D','V')	--primary is a dental or vision record
				and
				--pri.BUS_SEG_2 <> med.BUS_SEG_2	--Business Segments are different
				case 
						when pri.BUS_SEG_2 = 'Unclassified'
							then med.BUS_SEG_2	--if Unclassified then we want to update so set the same as the compare
						else pri.BUS_SEG_2	--if it isn't unclassified then make sure and compare the business segments to see if we want to update
					end
						<> med.BUS_SEG_2	--Business Segments are different
		)
		and
		(
			pri.BUS_SEG_1 <> lkp.BUS_SEG_1
			OR 
			pri.BUS_SEG_2 <> lkp.BUS_SEG_2
			OR 
			pri.BUS_SEG_3 <> lkp.BUS_SEG_3
			OR 
			pri.BUS_SEG_4 <> lkp.BUS_SEG_4
			OR 
			pri.BUS_SEG_5 <> lkp.BUS_SEG_5
		)
		
END


GO


IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spUpdateBusinessSegmentsNoEligiblity]'))
GRANT EXECUTE ON [HPXR].[dbo].[spUpdateBusinessSegmentsNoEligiblity] to stage
GO
