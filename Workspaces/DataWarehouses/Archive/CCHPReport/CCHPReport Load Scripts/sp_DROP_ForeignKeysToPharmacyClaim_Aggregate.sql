USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysToPharmacyClaim_Aggregate]    Script Date: 11/04/2009 10:54:48 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_ForeignKeysToPharmacyClaim_Aggregate]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_ForeignKeysToPharmacyClaim_Aggregate]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysToPharmacyClaim_Aggregate]    Script Date: 11/04/2009 10:54:48 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


create procedure [dbo].[sp_DROP_ForeignKeysToPharmacyClaim_Aggregate]

as


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarBilling]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] DROP CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarBilling]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarFilled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] DROP CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarFilled]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] DROP CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimGroup]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] DROP CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimMember]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] DROP CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimMemberCoverage]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimRxClaimType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] DROP CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimRxClaimType]



GO


