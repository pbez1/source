USE [HPXR]
GO

--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightGetActiveMembers') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightGetActiveMembers
    IF OBJECT_ID('dbo.spInsightGetActiveMembers') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightGetActiveMembers >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightGetActiveMembers >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/***********************************************************************************************************************************
Author:	Jeff Stevens
Create Date:  2017-03-09
Description:  Returns members active between begin and end dates for given prod_cat_cd
Insight Process Group:  None??????????????

Change Log:
Date		User			Description of Change
2017-03-09	Jeff Stevens	Created sproc
2017-03-14	Jeff Stevens	Added exclusion for Medicare plans that don't have rx
2017-04-04	James Hanson	Adding exlcusion for Dummy Groups Members for "Claims Sendbacks"
2017-05-08	James Hanson	Added exclusion for members of another sendback group: ,'GS999999'	--Send Back Group
2017-07-25	James Hanson	Added exclusion for GRP_ID G0035890. This is the-PacificSource Contraceptive Benefit group which is not a real group and shoudl be excluded from results.

***********************************************************************************************************************************/
--exec spInsightPGMemberCount '1/1/2016','1/31/2016','M'

CREATE PROCEDURE dbo.spInsightGetActiveMembers
	@covBeginDate datetime
	,@covEndDate datetime
	,@prodCatCd varchar(10)
AS
BEGIN
	SET NOCOUNT ON;

	select distinct mmf.MEM_KEY
	from HPXR.dbo.MEMBER_MONTH_FACT mmf
		join HPXR.dbo.PRODUCT_DIM prd
			on mmf.PROD_KEY = prd.PROD_KEY
		join HPXR.dbo.DATE_DIM monthEffDt
			on mmf.MONTH_EFF_DT_KEY = monthEffDt.DT_KEY
		join HPXR.dbo.DATE_DIM monthEndDt
			on mmf.MONTH_TERM_DT_KEY = monthEndDt.DT_KEY
		join HPXR.dbo.GROUP_SUBGRP_DIM g
			on mmf.GRP_SUBGRP_KEY = g.GRP_SUBGRP_KEY
	where	monthEffDt.DATE_VALUE <= @covEndDate
		and monthEndDt.DATE_VALUE >= @covBeginDate
		and prd.PROD_CAT_CD = @prodCatCd
		and prd.PROD_ID not like 'AR000%'  -- Exclude Medicare plans that don't have rx
		and
		--exclude Claims Sendback members - not actual members
		g.GRP_ID not	in
		(
			'G9999999'	--Dummy Group Claims Sendbacks
			,'GA999999'	--Dummy Government Claims Sendbacks
			,'NK999999'	--Dummy Medicaid Claims Sendbacks
			,'GS999999'	--Send Back Group
			,'G0035890'	--PacificSource Contraceptive Benefit (not a real group... used for special ACA stuff... exclude)
		)

END
GO

 IF OBJECT_ID('dbo.spInsightGetActiveMembers') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightGetActiveMembers >>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightGetActiveMembers >>>'
GO
