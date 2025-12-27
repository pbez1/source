USE ReportAux
GO

/****** Object:  StoredProcedure [dbo].[spEM_PendedClaims]    Script Date: 12/06/2011 10:47:45 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spEM_PendedClaims]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[spEM_PendedClaims]
GO

USE ReportAux
GO

/****** Object:  StoredProcedure [dbo].[spEM_PendedClaims]    Script Date: 12/06/2011 10:47:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[spEM_PendedClaims]

AS
--execute [dbo].[spEM_PendedClaims] 
-- ************************************************************************
-- Procedure Name: dbo.spEM_PendedClaims		
-- Creation Date: 2013-08-14					
-- Copyright: PacificSource					
-- Written by: James Hanson				

--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	2013-08-19	James Hanson	Intial creation of sproc.
--	2013-08-30	James Hanson	During Reivew with Cindy Cutsforth she asked that we combine EI and BI on the pended claims
--	2015-07-09	James Hanson	Added in GK for Medicaid
--	2015-07-16	James Hanson	Excluding Dental DCO Claims
--
-- ************************************************************************


BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	set nocount on

		declare @theDate datetime
	set @theDate = getdate()


	select 
		grp.BUS_LINE
		,CLIENT_ID
		,count(distinct cf.CLAIM_ID) as ClaimCount
		
			,count(distinct
				case 
					when datediff(dd, recDate.DATE_VALUE,getdate()) between 0 and 10 
						then cf.CLAIM_ID
				end
			) as [0-10]
			,count(distinct
				case 
					when datediff(dd, recDate.DATE_VALUE,getdate()) between 11 and 20 
						then cf.CLAIM_ID
				end
			) as [11-20]
			,count(distinct
				case 
					when datediff(dd, recDate.DATE_VALUE,getdate()) between 21 and 30 
						then cf.CLAIM_ID
				end
			) as [21-30]
			,count(distinct
				case 
					when datediff(dd, recDate.DATE_VALUE,getdate()) between 31 and 45 
						then cf.CLAIM_ID
				end
			) as [31-45]
			,count(distinct
				case 
					when datediff(dd, recDate.DATE_VALUE,getdate()) between 46 and 60 
						then cf.CLAIM_ID
				end
			) as [46-60]
			,count(distinct
				case 
					when datediff(dd, recDate.DATE_VALUE,getdate()) between 61 and 90 
						then cf.CLAIM_ID
				end
			) as [61-90]
			,count(distinct
				case 
					when datediff(dd, recDate.DATE_VALUE,getdate()) > 90
						then cf.CLAIM_ID
				end
			) as [91+]
	INTO #FacetsPended
	from HPXR.dbo.CLAIM_FACT cf
		join HPXR.dbo.CLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
		join HPXR.dbo.GROUP_SUBGRP_DIM grp
			on cf.GRP_SUBGRP_KEY = grp.GRP_SUBGRP_KEY
		join HPXR.dbo.DATE_DIM recDate
			on cf.RCVD_DT_KEY = recDate.DT_KEY
	where
		cd.STS_CD in
		(
			'10'
			,'11'
			,'15'
		)
		and 
		cd.SOURCE_CD not in ('ADV','WD','CD','ODS')	--Exclude DCO Claims
		--and
		--ADJ_CLAIM_CHRGD_AMT <> ADJ_CLAIM_DSALWD_AMT		--excludes denied claims
	group by 
		grp.BUS_LINE
		,CLIENT_ID
	--order by
	--	grp.BUS_LINE


	--EI/BI
	select 
		'152' as MetricID	--Professional 
		,sum(ClaimCount) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('EI','BI')
	UNION
	select 
		'153' as MetricID	--Professional 
		,sum([0-10]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('EI','BI')
	UNION
	select 
		'154' as MetricID	--Professional 
		,sum([11-20]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('EI','BI')
	UNION
	select 
		'155' as MetricID	--Professional 
		,sum([21-30]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('EI','BI')
	UNION
	select 
		'156' as MetricID	--Professional 
		,sum([31-45]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('EI','BI')
	UNION
	select 
		'157' as MetricID	--Professional 
		,sum([46-60]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('EI','BI')
	UNION
	select 
		'158' as MetricID	--Professional 
		,sum([61-90]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('EI','BI')
	UNION
	select 
		'159' as MetricID	--Professional 
		,sum([91+]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('EI','BI')
	/*
	UNION
	
	--BI
	select 
		'160' as MetricID	--Professional 
		,sum(ClaimCount) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('BI')
	UNION
	select 
		'161' as MetricID	--Professional 
		,sum([0-10]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('BI')
	UNION
	select 
		'162' as MetricID	--Professional 
		,sum([11-20]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('BI')
	UNION
	select 
		'163' as MetricID	--Professional 
		,sum([21-30]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('BI')
	UNION
	select 
		'164' as MetricID	--Professional 
		,sum([31-45]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('BI')
	UNION
	select 
		'165' as MetricID	--Professional 
		,sum([46-60]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('BI')
	UNION
	select 
		'166' as MetricID	--Professional 
		,sum([61-90]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('BI')
	UNION
	select 
		'167' as MetricID	--Professional 
		,sum([91+]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('BI')
	*/
	UNION
	--SB
	select 
		'168' as MetricID	--Professional 
		,sum(ClaimCount) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('SB')
	
	UNION
	select 
		'169' as MetricID	--Professional 
		,sum([0-10]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('SB')
	UNION
	select 
		'170' as MetricID	--Professional 
		,sum([11-20]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('SB')
	UNION
	select 
		'171' as MetricID	--Professional 
		,sum([21-30]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('SB')
	UNION
	select 
		'172' as MetricID	--Professional 
		,sum([31-45]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('SB')
	UNION
	select 
		'173' as MetricID	--Professional 
		,sum([46-60]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('SB')
	UNION
	select 
		'174' as MetricID	--Professional 
		,sum([61-90]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('SB')
	UNION
	select 
		'175' as MetricID	--Professional 
		,sum([91+]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('SB')
	UNION

	--GA
	select 
		'176' as MetricID	--Professional 
		,sum(ClaimCount) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GA')
	UNION
	select 
		'177' as MetricID	--Professional 
		,sum([0-10]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GA')
	UNION
	select 
		'178' as MetricID	--Professional 
		,sum([11-20]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GA')
	UNION
	select 
		'179' as MetricID	--Professional 
		,sum([21-30]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GA')
	UNION
	select 
		'180' as MetricID	--Professional 
		,sum([31-45]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GA')
	UNION
	select 
		'181' as MetricID	--Professional 
		,sum([46-60]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GA')
	UNION
	select 
		'182' as MetricID	--Professional 
		,sum([61-90]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GA')
	UNION
	select 
		'183' as MetricID	--Professional 
		,sum([91+]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GA')

	UNION

	--GK
	select 
		'326' as MetricID	--Professional 
		,sum(ClaimCount) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GK')
	UNION
	select 
		'327' as MetricID	--Professional 
		,sum([0-10]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GK')
	UNION
	select 
		'328' as MetricID	--Professional 
		,sum([11-20]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GK')
	UNION
	select 
		'329' as MetricID	--Professional 
		,sum([21-30]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GK')
	UNION
	select 
		'330' as MetricID	--Professional 
		,sum([31-45]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GK')
	UNION
	select 
		'331' as MetricID	--Professional 
		,sum([46-60]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GK')
	UNION
	select 
		'332' as MetricID	--Professional 
		,sum([61-90]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GK')
	UNION
	select 
		'333' as MetricID	--Professional 
		,sum([91+]) as NumeratorValue
		,1 as DenominatorValue
		,@theDate as PeriodDateStart
		,@theDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #FacetsPended
	where	
		CLIENT_ID in ('GK')
drop table #FacetsPended
	

	
END


GO





