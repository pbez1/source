USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysToPharmacyClaim_Aggregate]    Script Date: 11/04/2009 10:54:28 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_ForeignKeysToPharmacyClaim_Aggregate]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_ForeignKeysToPharmacyClaim_Aggregate]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysToPharmacyClaim_Aggregate]    Script Date: 11/04/2009 10:54:28 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE procedure [dbo].[sp_ADD_ForeignKeysToPharmacyClaim_Aggregate]

as



IF  NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarBilling]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarBilling] FOREIGN KEY([sysDimCalendarIdBilling])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] CHECK CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarBilling]


IF  NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarFilled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarFilled] FOREIGN KEY([sysDimCalendarIdFilled])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] CHECK CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimCalendarFilled]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])


ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] CHECK CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimGroup]

IF  NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])


ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] CHECK CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimMember]


IF  NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimMemberCoverage] FOREIGN KEY([sysDimMemberCoverageId])
REFERENCES [dbo].[tblDimMemberCoverage] ([sysId])


ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] CHECK CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimMemberCoverage]


IF  NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_Aggregate_tblDimRxClaimType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim_Aggregate]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimRxClaimType] FOREIGN KEY([sysDimRxClaimTypeId])
REFERENCES [dbo].[tblDimRxClaimType] ([sysId])


ALTER TABLE [dbo].[tblFactPharmacyClaim_Aggregate] CHECK CONSTRAINT [FK_tblFactPharmacyClaim_Aggregate_tblDimRxClaimType]




GO


