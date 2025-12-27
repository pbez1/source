USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysToClaimLine_Aggregate]    Script Date: 11/04/2009 10:49:06 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_ForeignKeysToClaimLine_Aggregate]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_ForeignKeysToClaimLine_Aggregate]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysToClaimLine_Aggregate]    Script Date: 11/04/2009 10:49:06 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[sp_DROP_ForeignKeysToClaimLine_Aggregate]


as


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimApprovalStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimApprovalStatus]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimBenefitPlan]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimBenefitType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimBenefitType]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimCalendarPaid]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimCalendarPaid]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimCalendarService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimCalendarService]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimClaimStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimClaimStatus]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimDenial]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimDenial]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimForm]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimForm]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimGroup]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimMember]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimMemberCoverage]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimNetwork]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] DROP CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimNetwork]


GO


