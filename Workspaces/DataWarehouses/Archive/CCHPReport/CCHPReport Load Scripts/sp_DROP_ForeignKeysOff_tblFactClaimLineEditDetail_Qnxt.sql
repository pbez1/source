USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysOff_tblFactClaimLineEditDetail_Qnxt]    Script Date: 02/03/2011 14:03:48 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_ForeignKeysOff_tblFactClaimLineEditDetail_Qnxt]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_ForeignKeysOff_tblFactClaimLineEditDetail_Qnxt]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysOff_tblFactClaimLineEditDetail_Qnxt]    Script Date: 02/03/2011 14:03:48 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		james hanson
-- Create date: 2011-02-03
-- Description:	drop foregin keys off of tblFactClaimLineEditDetail_Qnxt
-- =============================================
--execute [dbo].[sp_DROP_ForeignKeysOff_tblFactClaimLineEditDetail_Qnxt]
CREATE PROCEDURE [dbo].[sp_DROP_ForeignKeysOff_tblFactClaimLineEditDetail_Qnxt]
	-- Add the parameters for the stored procedure here
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimBenefitPlan]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar1]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar1]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar2]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar2]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar3]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar3]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar4]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar4]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar5]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar5]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar6]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar6]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimClaimStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimClaimStatus]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimEdit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimEdit]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimEditReason]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimEditReason]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimEditStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimEditStatus]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimGroup]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimMember]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimMemberCoverage]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimProvider]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimRevenue]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimRevenue]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimService]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimSource]
	

	IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLineEditDetail_Qnxt_tblDimVendor]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditDetail_Qnxt]'))
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] DROP CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimVendor]
	
	END

GO


