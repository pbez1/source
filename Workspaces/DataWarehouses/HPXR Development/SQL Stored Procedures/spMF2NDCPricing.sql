USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spMF2NDCPricing]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE IF EXISTS [dbo].[spMF2NDCPricing]
GO

/****** Object:  StoredProcedure [dbo].[spMF2NDCPricing]    Script Date: 1/14/2016 12:50:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2017-12-07
-- Description:	Returns Medispan MF2 NDC Pricing info with Term Dates
-- Change Log
-- Date			User			Description of Change
-- 2017-12-07	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.spMF2NDCPricing
*/
CREATE PROCEDURE [dbo].[spMF2NDCPricing]
as
BEGIN


select 
	ndc_upc_hri
	,price_code
	,convert(varchar(8),price_effective_date,112) as price_effective_date
	,unit_price
	,extended_unit_price
	,package_price
	,awp_indicator_code
	,transaction_code
	,last_change_date
	,convert(varchar(8),case 
		when NextEffDate = '1900-01-01'
			then '9999-12-31'
		else dateadd(dd,-1,NextEffDate) 
	end,112)  as price_term_date
from
(
	select 
		*
		,LEAD(price_effective_date,1,0) OVER (Partition by ndc_upc_hri,price_code order by price_effective_date) as NextEffDate
	from 
	(
		select
			ndc_upc_hri
			,price_code
			,convert(datetime,convert(varchar(8),price_effective_date)) as price_effective_date
			,unit_price
			,extended_unit_price
			,package_price
			,awp_indicator_code
			,transaction_code
			,last_change_date
		from HPXR_STAGE.stage.mf2prc
		UNION
		select External_Drug_ID
			,Price_Code
			,convert(datetime,convert(varchar(8),Price_Effective_Date))
			,Unit_Price
			,Unit_Price as extended_unit_price
			,Package_Price
			,'' as awp_indicator_code
			,'H'
			,0
		from HPXR_STAGE.stage.cphdb
		where
		not exists	--some records in the incremental files are included in the history, pull from history and exclude the incremental files
		(
			select 1
			from HPXR_STAGE.stage.mf2prc prcExists
			where
				prcExists.ndc_upc_hri = cphdb.External_Drug_ID
				and
				prcExists.price_effective_date = cphdb.Price_Effective_Date
				and
				prcExists.price_code = cphdb.Price_Code
		)
	) foo
	--where ndc_upc_hri = '00003232822'
) fooyou
where 
	price_effective_date <= 
		case 
		when NextEffDate = '1900-01-01'
			then '9999-12-31'
		else dateadd(dd,-1,NextEffDate) 
	end
order by ndc_upc_hri,price_code,price_effective_date


END

GO


