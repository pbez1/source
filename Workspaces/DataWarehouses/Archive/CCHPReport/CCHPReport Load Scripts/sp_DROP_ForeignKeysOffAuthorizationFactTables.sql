USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysOffAuthorizationLineFactTable]    Script Date: 09/16/2009 13:17:21 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_ForeignKeysOffAuthorizationLineFactTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_ForeignKeysOffAuthorizationLineFactTable]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysOffAuthorizationLineFactTable]    Script Date: 09/16/2009 13:17:21 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[sp_DROP_ForeignKeysOffAuthorizationLineFactTable]


as
/*  AuthorizationLine table  */

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimAppealOutcome]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimAppealOutcome]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimAuthorizationPriority]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimAuthorizationPriority]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimAuthorizationStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimAuthorizationStatus]



IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarAdmit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarAdmit]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarAppeal]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarAppeal]




IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarCreate]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarDisabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarDisabled]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarDischarge]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarDischarge]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarEffective]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarEffective]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarEnabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarEnabled]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarExpiration]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarExpiration]



IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarLastUpdate]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarNextReview]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarNextReview]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarReceive]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarReceive]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarReferral]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarReferral]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarService]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimGroup]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimMember]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimMemberCoverage]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimProviderReferring]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimProviderReferring]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimProviderReferTo]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimProviderReferTo]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimService]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimSource]





IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimUserCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimUserCreate]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimUserLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimUserLastUpdate]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimAuthorizationType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine] DROP CONSTRAINT [FK_tblFactAuthorizationLine_tblDimAuthorizationType]




/*  Authorization table  */



IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAppealOutcome]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimAppealOutcome]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAuthorizationPriority]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimAuthorizationPriority]



IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAuthorizationStatusAuthorization]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimAuthorizationStatusAuthorization]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAuthorizationStatusReferral]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimAuthorizationStatusReferral]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarAdmit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarAdmit]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarAppeal]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarAppeal]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarCreate]





IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarDisabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarDisabled]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarDischarge]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarDischarge]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarEffective]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarEffective]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarEnabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarEnabled]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarExpiration]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarExpiration]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarLastUpdate]



IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarNextReview]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarNextReview]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarReceive]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarReceive]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarReferral]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarReferral]



IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimGroup]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimMember]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimMemberCoverage]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimProviderReferring]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimProviderReferring]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimProviderReferTo]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimProviderReferTo]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimSource]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimUserCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimUserCreate]




IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimUserLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimUserLastUpdate]




IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAuthorizationType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization] DROP CONSTRAINT [FK_tblFactAuthorization_tblDimAuthorizationType]








