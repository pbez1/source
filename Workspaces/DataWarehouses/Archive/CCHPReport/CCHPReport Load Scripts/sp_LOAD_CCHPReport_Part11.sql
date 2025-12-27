USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part11]    Script Date: 11/02/2010 16:33:49 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_LOAD_CCHPReport_Part11]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_LOAD_CCHPReport_Part11]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_LOAD_CCHPReport_Part11]    Script Date: 11/02/2010 16:33:49 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2010-11-02
-- Description:	tblFactPremiumMember fact table
-- =============================================

--execute sp_LOAD_CCHPReport_Part11
CREATE PROCEDURE [dbo].sp_LOAD_CCHPReport_Part11
	-- Add the parameters for the stored procedure here
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
   
	
	--fill staging table
	execute dbo.[sp_INSERT_tblFactBilledPremiumMemberSTAGING]
	
	--fill fact table
	execute [dbo].[sp_INSERT_tblFactBilledPremiumMember]

END

GO


