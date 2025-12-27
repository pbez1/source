USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part2]    Script Date: 03/18/2009 10:57:43 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part2]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part2]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part2]

AS

BEGIN

--This will pull over claim data into source tables

	/*	Only need to run this one if something changes in code
		as the source is no longer active */

EXEC dbo.sp_INSERT_tblSource_ClaimLine 'COI'

EXEC dbo.sp_INSERT_tblSource_ClaimLine 'QVI'

EXEC dbo.sp_INSERT_tblSource_ClaimLine 'PHT'

EXEC dbo.sp_INSERT_tblSource_ClaimLine 'QNX'



END





























