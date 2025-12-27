USE HPXR
GO
/****** Object:  UserDefinedFunction [dbo].[fnOrigClaimID_Facets]    Script Date: 3/9/2018 9:31:46 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

DROP FUNCTION IF EXISTS dbo.[fnOrigClaimID_Facets]
go
CREATE FUNCTION [dbo].[fnOrigClaimID_Facets] 
(
	-- Add the parameters for the function here
	@ClaimID varchar(255)
	,@counter int
)
RETURNS varchar(255)

AS

-- =============================================
-- Author:		James Hanson
-- Create date: 2012-10-25
-- Description:	Pulls in the Original Claim ID of a Claim (be careful... this is not the fastest function in the world
-- Change Log:
-- Date			Name			Change Notes
-- 2015-08-12	James Hanson	Added counter and limit of 32 drills (sql limitation)
-- 2017-06-03	Kelsang Milob	Remove subqueries to prevent Error: Subquery returned more than 1 value. This is not permitted when the subquery follows =, !=, <, <= , >, >= 
--								or when the subquery is used as an expression.
--								I determined the error was coming from set @adjClaimID = (select distinct ADJSTD_CLAIM_ID from HPXR.dbo.CLAIM_FACT where CLAIM_ID = @ClaimID)
--								but I'm not clear why since it is returning only one value. Removing the subqueries has
--								the added benefit of reducing run time when passing claims to it from a table
--								as is done in the spTR_MedicalClaim
-- 2018-03-09	James Hanson	Modified logic to call the function if created from claim id i<> ''... this will ensure that if a claim chain is copied more than once we still get to the original
-- 2018-06-13	James Hanson	Ripped off fnOrigClaimID and converted to work with Facets claims only
-- 2019-12-07	Jody Pilsworth	Changed reference to base.CMC_CLCL_CLAIM due to FACETS archiving initiative and performance impact to calling ETL
--
-- =============================================
--select dbo.fnOrigClaimID_Facets('112910072303',0)

BEGIN
	-- Declare the return variable here
	 -- Insert statements for procedure here
	
	declare @Result varchar(255)
		,@adjClaimID varchar(255)
		,@createdFromClammID varchar(255)
	
	select distinct @adjClaimID = isnull(CLCL_ID_ADJ_FROM,'')
	from  FACETS.base.CMC_CLCL_CLAIM where CLCL_ID = @ClaimID
	--from  FACETS.dbo.CMC_CLCL_CLAIM where CLCL_ID = @ClaimID

	select distinct  @createdFromClammID = isnull(CLCL_ID_CRTE_FROM,'') 
	from FACETS.base.CMC_CLCL_CLAIM where CLCL_ID = @ClaimID
	--from FACETS.dbo.CMC_CLCL_CLAIM where CLCL_ID = @ClaimID
		
	--check to see if the orignal was a converted claim, if so return that
	--if @createdFromClammID <> ''
	--BEGIN
	--	return @createdFromClammID
	--END
	--check to see if there is no adjustment assoicated with a claim.. this means that we are at the lowest level
	 if @adjClaimID = ''
	BEGIN
		return @ClaimID
	END
	--if neither if statement hits then call the function again... to drill down another level
	IF @counter >= 31	--tsql limitation is 32
		return @ClaimID
	ELSE IF @createdFromClammID <> ''
	BEGIN
		--increment counter
		set @counter = @counter + 1
		select @Result= dbo.fnOrigClaimID_Facets(@createdFromClammID,@counter)
		return  @Result 
	END
	ELSE
	BEGIN
		--increment counter
		set @counter = @counter + 1
		select @Result= dbo.fnOrigClaimID_Facets(@adjClaimID,@counter)
		return  @Result 
	END

	return ''

END



