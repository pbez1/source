USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part1]    Script Date: 03/18/2009 10:54:03 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part1]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part1]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- Change Log:
-- 2014-01-07	James Hanson	Changed non Saturday global date to 1/1/2009
--
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part1]

AS

BEGIN

--Determine if we are going to load all claims or not using this
DECLARE @globaldate DATETIME
SELECT @globaldate =	CASE WHEN DATENAME(dw,getdate()) = 'Saturday'
							THEN '1/1/1995'
							ELSE '1/1/2009'
						END


exec dbo.sp_INSERT_tblSysGlobalDateVariable @globaldate

--This will pull over membership and load into staging table for later

exec dbo.sp_INSERT_UpdateCoverageCrosswalks

exec dbo.sp_INSERT_tblSource_MembershipTables 'COI'

exec dbo.sp_INSERT_tblSource_MembershipTables 'QVI'

exec dbo.sp_INSERT_tblSource_MembershipTables 'QNX'

exec dbo.sp_INSERT_tblSource_MembershipTables 'PHT'

exec dbo.sp_INSERT_UpdatetblCrossGroupnumbers

exec dbo.sp_INSERT_tblDimMemberCoverageSTAGING

END























