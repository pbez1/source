USE ReportAux
GO

/****** Object:  StoredProcedure [dbo].[spEM_PSEMetrics]    Script Date: 05/08/2014 10:01:16 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spEM_PSEMetrics]') )
DROP PROCEDURE [dbo].[spEM_PSEMetrics]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================
-- Author:       Jeff Stevens
-- Create date:  02/19/2019
-- Description:  Appends PSE quote counts to Enterprise Metrics
-- ======================================== MODIFICATION HISTORY ========================================
-- Date:         Author:         Description:
-- 02/23/2016    Jeff Stevens    Changed denom output from record count to 1.00
-- 06/01/2019	 Jody Pilsworth	 PSE updates on 5/31/2019 depricated PSE objects causing failure; commenting out affected sections
-- ======================================================================================================

CREATE PROCEDURE [dbo].[spEM_PSEMetrics]
	@StartDate datetime,
	@EndDate datetime
AS
BEGIN

	set nocount on


	---- For testing
	--declare @StartDate datetime = '01/01/2019'
	--	,@EndDate datetime = '12/31/2019'


	-- Gather PSE quotes within date range
	select 
		convert(varchar(20),prop.CreatedDate,101) as CreatedDate
		,prop.RatingState as [State]
		,case
			when prop.ProposalTypeID = 1  then 'Standard'
			when prop.ProposalTypeID = 2  then 'Requote'
			when prop.ProposalTypeID = 4  then 'Decline'
			when prop.ProposalTypeID = 5  then 'No Quote'
			when prop.ProposalTypeID = 6  then 'New Group'
			when prop.ProposalTypeID = 12 then 'Renewal'
			else 'Other'
		end as ProposalType
		,case
			when prop.RateProposalAsSize in (1,7,100,102) then 'Small'
			when prop.RateProposalAsSize in (2,8,103)     then 'Medium'
			when prop.RateProposalAsSize in (3,9,101,104) then 'Large'
		end as GroupSize
		,case
			when prop.CreatedBy = 'ITAGENTS' then 'Online'
			else 'Internal'
		end as [System]
		,ProposalID
	into #pse
	from PSE.dbo.Proposal prop
		--inner join PSE.dbo.CountyRatingArea as cora
		--	on cora.[State] = prop.RatingState
		--		and cora.County = prop.RatingCounty
		inner join PSE.dbo.RatingAreaByCounty as cora
			on cora.[StateID] = prop.RatingState
				and cora.[CountyName] = prop.RatingCounty
		left join PSE.dbo.Code code
			on code.CodeID = cora.RatingAreaID       
				and code.FormID = 120   -- State Rating Areas 
	where prop.CreatedDate between @StartDate and @EndDate
		and prop.RatingState in ('OR','ID','MT')


	-- 425 - PSE Quotes by State - Oregon
	-- 426 - PSE Quotes by State - Idaho
	-- 427 - PSE Quotes by State - Montana
	select case
			when [State] = 'OR' then '425'
			when [State] = 'ID' then '426'
			when [State] = 'MT' then '427'
		end as MetricID
		,count(ProposalID) as NumeratorValue
		,1 as DenominatorValue
		,CreatedDate as PeriodDateStart
		,CreatedDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #pse
	group by [State]
		,CreatedDate

	union

	-- 428 - PSE Quotes by Proposal Type - Standard
	-- 429 - PSE Quotes by Proposal Type - Renewal
	-- 430 - PSE Quotes by Proposal Type - Decline
	-- 431 - PSE Quotes by Proposal Type - Requote
	-- 432 - PSE Quotes by Proposal Type - New Group
	-- 433 - PSE Quotes by Proposal Type - No Quote
	-- 434 - PSE Quotes by Proposal Type - Other
	select case
			when ProposalType = 'Standard'  then '428'
			when ProposalType = 'Renewal'   then '429'
			when ProposalType = 'Decline'   then '430'
			when ProposalType = 'Requote'   then '431'
			when ProposalType = 'New Group' then '432'
			when ProposalType = 'No Quote'  then '433'
			when ProposalType = 'Other'     then '434'
		end as MetricID
		,count(ProposalID) as NumeratorValue
		,1 as DenominatorValue
		,CreatedDate as PeriodDateStart
		,CreatedDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #pse
	group by ProposalType
		,CreatedDate

	union

	-- 435 - PSE Quotes by Group Size - Small
	-- 436 - PSE Quotes by Group Size - Medium
	-- 437 - PSE Quotes by Group Size - Large
	select case
			when GroupSize = 'Small'  then '435'
			when GroupSize = 'Medium' then '436'
			when GroupSize = 'Large'  then '437'
		end as MetricID
		,count(ProposalID) as NumeratorValue
		,1 as DenominatorValue
		,CreatedDate as PeriodDateStart
		,CreatedDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #pse
	group by GroupSize
		,CreatedDate

	union
	
	-- 438 - PSE Quotes by System - Internal
	-- 439 - PSE Quotes by System - Online
	select case
			when [System] = 'Internal' then '438'
			when [System] = 'Online'   then '439'
		end as MetricID
		,count(ProposalID) as NumeratorValue
		,1 as DenominatorValue
		,CreatedDate as PeriodDateStart
		,CreatedDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #pse
	group by [System]
		,CreatedDate
	
	union

	-- 440 - Standard PSE Quotes by State - Oregon
	-- 441 - Standard PSE Quotes by State - Idaho
	-- 442 - Standard PSE Quotes by State - Montana
	-- 443 - Renewal PSE Quotes by State - Oregon
	-- 444 - Renewal PSE Quotes by State - Idaho
	-- 445 - Renewal PSE Quotes by State - Montana
	-- 446 - Declined PSE Quotes by State - Oregon
	-- 447 - Declined PSE Quotes by State - Idaho
	-- 448 - Declined PSE Quotes by State - Montana
	-- 449 - Requote PSE Quotes by State - Oregon
	-- 450 - Requote PSE Quotes by State - Idaho
	-- 451 - Requote PSE Quotes by State - Montana
	-- 452 - New Group PSE Quotes by State - Oregon
	-- 453 - New Group PSE Quotes by State - Idaho
	-- 454 - New Group PSE Quotes by State - Montana
	-- 455 - No Quote PSE Quotes by State - Oregon
	-- 456 - No Quote PSE Quotes by State - Idaho
	-- 457 - No Quote PSE Quotes by State - Montana
	-- 458 - Other PSE Quotes by State - Oregon
	-- 459 - Other PSE Quotes by State - Idaho
	-- 460 - Other PSE Quotes by State - Montana
	select case
			when ProposalType = 'Standard'  and [State] = 'OR' then '440'
			when ProposalType = 'Standard'  and [State] = 'ID' then '441'
			when ProposalType = 'Standard'  and [State] = 'MT' then '442'
			when ProposalType = 'Renewal'   and [State] = 'OR' then '443'
			when ProposalType = 'Renewal'   and [State] = 'ID' then '444'
			when ProposalType = 'Renewal'   and [State] = 'MT' then '445'
			when ProposalType = 'Decline'   and [State] = 'OR' then '446'
			when ProposalType = 'Decline'   and [State] = 'ID' then '447'
			when ProposalType = 'Decline'   and [State] = 'MT' then '448'
			when ProposalType = 'Requote'   and [State] = 'OR' then '449'
			when ProposalType = 'Requote'   and [State] = 'ID' then '450'
			when ProposalType = 'Requote'   and [State] = 'MT' then '451'
			when ProposalType = 'New Group' and [State] = 'OR' then '452'
			when ProposalType = 'New Group' and [State] = 'ID' then '453'
			when ProposalType = 'New Group' and [State] = 'MT' then '454'
			when ProposalType = 'No Quote'  and [State] = 'OR' then '455'
			when ProposalType = 'No Quote'  and [State] = 'ID' then '456'
			when ProposalType = 'No Quote'  and [State] = 'MT' then '457'
			when ProposalType = 'Other'     and [State] = 'OR' then '458'
			when ProposalType = 'Other'     and [State] = 'ID' then '459'
			when ProposalType = 'Other'     and [State] = 'MT' then '460'
		end as MetricID
		,count(ProposalID) as NumeratorValue
		,1 as DenominatorValue
		,CreatedDate as PeriodDateStart
		,CreatedDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #pse
	group by ProposalType
		,[State]
		,CreatedDate

	union

	-- 461 - Small Group PSE Quotes by State - Oregon
	-- 462 - Small Group PSE Quotes by State - Idaho
	-- 463 - Small Group PSE Quotes by State - Montana
	-- 464 - Medium Group PSE Quotes by State - Oregon
	-- 465 - Medium Group PSE Quotes by State - Idaho
	-- 466 - Medium Group PSE Quotes by State - Montana
	-- 467 - Large Group PSE Quotes by State - Oregon
	-- 468 - Large Group PSE Quotes by State - Idaho
	-- 469 - Large Group PSE Quotes by State - Montana
	select case
			when GroupSize = 'Small'  and [State] = 'OR' then '461'
			when GroupSize = 'Small'  and [State] = 'ID' then '462'
			when GroupSize = 'Small'  and [State] = 'MT' then '463'
			when GroupSize = 'Medium' and [State] = 'OR' then '464'
			when GroupSize = 'Medium' and [State] = 'ID' then '465'
			when GroupSize = 'Medium' and [State] = 'MT' then '466'
			when GroupSize = 'Large'  and [State] = 'OR' then '467'
			when GroupSize = 'Large'  and [State] = 'ID' then '468'
			when GroupSize = 'Large'  and [State] = 'MT' then '469'
		end as MetricID
		,count(ProposalID) as NumeratorValue
		,1 as DenominatorValue
		,CreatedDate as PeriodDateStart
		,CreatedDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #pse
	group by GroupSize
		,[State]
		,CreatedDate

	union

	-- 470 - Internal PSE Quotes by State - Oregon
	-- 471 - Internal PSE Quotes by State - Idaho
	-- 472 - Internal PSE Quotes by State - Montana
	-- 473 - Online PSE Quotes by State - Oregon
	-- 474 - Online PSE Quotes by State - Idaho
	-- 475 - Online PSE Quotes by State - Montana
	select case
			when [System] = 'Internal' and [State] = 'OR' then '470'
			when [System] = 'Internal' and [State] = 'ID' then '471'
			when [System] = 'Internal' and [State] = 'MT' then '472'
			when [System] = 'Online'   and [State] = 'OR' then '473'
			when [System] = 'Online'   and [State] = 'ID' then '474'
			when [System] = 'Online'   and [State] = 'MT' then '475'
		end as MetricID
		,count(ProposalID) as NumeratorValue
		,1 as DenominatorValue
		,CreatedDate as PeriodDateStart
		,CreatedDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #pse
	group by [System]
		,[State]
		,CreatedDate


	drop table #pse

END
GO
