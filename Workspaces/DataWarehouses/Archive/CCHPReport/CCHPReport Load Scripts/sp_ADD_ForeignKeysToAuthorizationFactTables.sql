USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysToAuthorizationFactTables]    Script Date: 09/16/2009 13:16:49 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_ForeignKeysToAuthorizationFactTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_ForeignKeysToAuthorizationFactTables]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysToAuthorizationFactTables]    Script Date: 09/16/2009 13:16:49 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[sp_ADD_ForeignKeysToAuthorizationFactTables]

as


/*  AuthorizationLine Table */

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimMemberCoverage] FOREIGN KEY([sysDimMemberCoverageId])
REFERENCES [dbo].[tblDimMemberCoverage] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimProviderReferTo]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimProviderReferTo] FOREIGN KEY([sysDimProviderIdReferTo])
REFERENCES [dbo].[tblDimProvider] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimProviderReferring]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimProviderReferring] FOREIGN KEY([sysDimProviderIdReferring])
REFERENCES [dbo].[tblDimProvider] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarEffective]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarEffective] FOREIGN KEY([sysDimCalendarIdEffective])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarExpiration]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarExpiration] FOREIGN KEY([sysDimCalendarIdExpiration])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarReceive]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarReceive] FOREIGN KEY([sysDimCalendarIdReceive])
REFERENCES [dbo].[tblDimCalendar] ([sysId])




IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarNextReview]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarNextReview] FOREIGN KEY([sysDimCalendarIdNextReview])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarReferral]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarReferral] FOREIGN KEY([sysDimCalendarIdReferral])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarAdmit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarAdmit] FOREIGN KEY([sysDimCalendarIdAdmit])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarDischarge]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarDischarge] FOREIGN KEY([sysDimCalendarIdDischarge])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarAppeal]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarAppeal] FOREIGN KEY([sysDimCalendarIdAppeal])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarService] FOREIGN KEY([sysDimCalendarIdService])
REFERENCES [dbo].[tblDimCalendar] ([sysId])




IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarLastUpdate] FOREIGN KEY([sysDimCalendarIdLastUpdate])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarCreate] FOREIGN KEY([sysDimCalendarIdCreate])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarDisabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarDisabled] FOREIGN KEY([sysDimCalendarIdDisabled])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimCalendarEnabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimCalendarEnabled] FOREIGN KEY([sysDimCalendarIdEnabled])
REFERENCES [dbo].[tblDimCalendar] ([sysId])




IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimUserCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimUserCreate] FOREIGN KEY([sysDimUserIdCreate])
REFERENCES [dbo].[tblDimUser] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimUserLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimUserLastUpdate] FOREIGN KEY([sysDimUserIdLastUpdate])
REFERENCES [dbo].[tblDimUser] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimAppealOutcome]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimAppealOutcome] FOREIGN KEY([sysDimAppealOutcomeId])
REFERENCES [dbo].[tblDimAppealOutcome] ([sysId])




IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimAuthorizationStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimAuthorizationStatus] FOREIGN KEY([sysDimAuthorizationStatusId])
REFERENCES [dbo].[tblDimAuthorizationStatus] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimService] FOREIGN KEY([sysDimServiceIdSpecific])
REFERENCES [dbo].[tblDimService] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimAuthorizationPriority]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimAuthorizationPriority] FOREIGN KEY([sysDimAuthorizationPriorityId])
REFERENCES [dbo].[tblDimAuthorizationPriority] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimSource] FOREIGN KEY([sysDimSourceId])
REFERENCES [dbo].[tblDimSource] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorizationLine_tblDimAuthorizationType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorizationLine]'))
ALTER TABLE [dbo].[tblFactAuthorizationLine]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorizationLine_tblDimAuthorizationType] FOREIGN KEY([sysDimAuthorizationTypeId])
REFERENCES [dbo].[tblDimAuthorizationType] ([sysId])






/*  Authorization Table */

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimMemberCoverage] FOREIGN KEY([sysDimMemberCoverageId])
REFERENCES [dbo].[tblDimMemberCoverage] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimProviderReferTo]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimProviderReferTo] FOREIGN KEY([sysDimProviderIdReferTo])
REFERENCES [dbo].[tblDimProvider] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimProviderReferring]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimProviderReferring] FOREIGN KEY([sysDimProviderIdReferring])
REFERENCES [dbo].[tblDimProvider] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarEffective]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarEffective] FOREIGN KEY([sysDimCalendarIdEffective])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarExpiration]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarExpiration] FOREIGN KEY([sysDimCalendarIdExpiration])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarReceive]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarReceive] FOREIGN KEY([sysDimCalendarIdReceive])
REFERENCES [dbo].[tblDimCalendar] ([sysId])




IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarNextReview]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarNextReview] FOREIGN KEY([sysDimCalendarIdNextReview])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarReferral]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarReferral] FOREIGN KEY([sysDimCalendarIdReferral])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarAdmit]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarAdmit] FOREIGN KEY([sysDimCalendarIdAdmit])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarDischarge]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarDischarge] FOREIGN KEY([sysDimCalendarIdDischarge])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarAppeal]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarAppeal] FOREIGN KEY([sysDimCalendarIdAppeal])
REFERENCES [dbo].[tblDimCalendar] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarLastUpdate] FOREIGN KEY([sysDimCalendarIdLastUpdate])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarCreate] FOREIGN KEY([sysDimCalendarIdCreate])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarDisabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarDisabled] FOREIGN KEY([sysDimCalendarIdDisabled])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimCalendarEnabled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimCalendarEnabled] FOREIGN KEY([sysDimCalendarIdEnabled])
REFERENCES [dbo].[tblDimCalendar] ([sysId])




IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimUserCreate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimUserCreate] FOREIGN KEY([sysDimUserIdCreate])
REFERENCES [dbo].[tblDimUser] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimUserLastUpdate]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimUserLastUpdate] FOREIGN KEY([sysDimUserIdLastUpdate])
REFERENCES [dbo].[tblDimUser] ([sysId])



IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAppealOutcome]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimAppealOutcome] FOREIGN KEY([sysDimAppealOutcomeId])
REFERENCES [dbo].[tblDimAppealOutcome] ([sysId])




IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAuthorizationStatusReferral]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimAuthorizationStatusReferral] FOREIGN KEY([sysDimAuthorizationStatusIdReferral])
REFERENCES [dbo].[tblDimAuthorizationStatus] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAuthorizationStatusAuthorization]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimAuthorizationStatusAuthorization] FOREIGN KEY([sysDimAuthorizationStatusIdAuthorization])
REFERENCES [dbo].[tblDimAuthorizationStatus] ([sysId])





IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAuthorizationPriority]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimAuthorizationPriority] FOREIGN KEY([sysDimAuthorizationPriorityId])
REFERENCES [dbo].[tblDimAuthorizationPriority] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimSource] FOREIGN KEY([sysDimSourceId])
REFERENCES [dbo].[tblDimSource] ([sysId])


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactAuthorization_tblDimAuthorizationType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactAuthorization]'))
ALTER TABLE [dbo].[tblFactAuthorization]  WITH CHECK ADD  CONSTRAINT [FK_tblFactAuthorization_tblDimAuthorizationType] FOREIGN KEY([sysDimAuthorizationTypeId])
REFERENCES [dbo].[tblDimAuthorizationType] ([sysId])

