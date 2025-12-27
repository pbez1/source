--Testing: EXEC dbo.PR_POPULATE_LIFEMAX_AGG

IF OBJECT_ID('dbo.PR_POPULATE_LIFEMAX_AGG') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_LIFEMAX_AGG
    IF OBJECT_ID('dbo.PR_POPULATE_LIFEMAX_AGG') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_LIFEMAX_AGG >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_LIFEMAX_AGG >>>'
END
GO

CREATE PROCEDURE dbo.PR_POPULATE_LIFEMAX_AGG    

AS

-- =====================================================================
-- Name:	PR_POPULATE_LIFEMAX_AGG.SQL
-- Auth:    Jody Pilsworth
-- Date:    07/21/2010
-- Desc:    Populate Lifetime Max (LIFEMAX_AGG) reporting table
--          
-- Version: 1.0
--
-- Dependencies: HPXR.dbo.LIFEMAX_AGG
--
-- Modifications:
-- Date			Name			Description
-- ---------------------------------------------------------------------
-- 07/21/2010	Jody Pilsworth	Initial creation
--
-- =====================================================================


BEGIN

    SET NOCOUNT ON
 
	-- LIFEMAX_AGG Table Schema
	--Create Table dbo.LIFEMAX_AGG
	--	(
	--		MEM_KEY int not null
	--		,GRP_SUBGRP_KEY int not null
	--		,REFRESH_DT datetime not null
	--		,REFRESH_DT_KEY int not null
	--		,LIFEMAX_PLAN varchar(20) null
	--		,LIFEMAX_AMT money null
	--		,CLAIM_PD_AMT money null
	--		,LIFEMAX_PCT decimal(18,6) null
	--		,PS_SECONDARY_FLAG char(1) null
	--		,RX_COVERAGE_FLAG char(1) null
	--		,NURSE_CASE_MGR varchar(20) null
	--		,USER_NOTES text
	--		,MEM_ACTIVE_FLAG char(1) null
	--	)

















	--Testing: Select * From dbo.LIFEMAX_AGG

    SET NOCOUNT OFF

END
GO

IF OBJECT_ID('dbo.PR_POPULATE_LIFEMAX_AGG') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_LIFEMAX_AGG >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_LIFEMAX_AGG >>>'
go

