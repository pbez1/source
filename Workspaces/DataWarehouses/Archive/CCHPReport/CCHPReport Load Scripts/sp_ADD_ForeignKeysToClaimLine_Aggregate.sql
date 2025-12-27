USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysToClaimLine_Aggregate]    Script Date: 11/04/2009 10:49:26 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_ForeignKeysToClaimLine_Aggregate]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_ForeignKeysToClaimLine_Aggregate]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysToClaimLine_Aggregate]    Script Date: 11/04/2009 10:49:26 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[sp_ADD_ForeignKeysToClaimLine_Aggregate]

AS


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimApprovalStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimApprovalStatus] FOREIGN KEY([sysDimApprovalStatusId])
REFERENCES [dbo].[tblDimApprovalStatus] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimApprovalStatus]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimBenefitPlan]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimBenefitPlan] FOREIGN KEY([sysDimBenefitPlanId])
REFERENCES [dbo].[tblDimBenefitPlan] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimBenefitPlan]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimBenefitType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimBenefitType] FOREIGN KEY([sysDimBenefitTypeId])
REFERENCES [dbo].[tblDimBenefitType] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimBenefitType]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimCalendarPaid]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimCalendarPaid] FOREIGN KEY([sysDimCalendarIdPaid])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimCalendarPaid]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimCalendarService]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimCalendarService] FOREIGN KEY([sysDimCalendarIdService])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimCalendarService]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimClaimStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimClaimStatus] FOREIGN KEY([sysDimClaimStatusId])
REFERENCES [dbo].[tblDimClaimStatus] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimClaimStatus]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimDenial]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimDenial] FOREIGN KEY([sysDimDenialId])
REFERENCES [dbo].[tblDimDenial] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimDenial]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimForm]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimForm] FOREIGN KEY([sysDimFormId])
REFERENCES [dbo].[tblDimForm] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimForm]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimGroup]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimMember]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimMemberCoverage] FOREIGN KEY([sysDimMemberCoverageId])
REFERENCES [dbo].[tblDimMemberCoverage] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimMemberCoverage]


IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactClaimLine_Aggregate_tblDimNetwork]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine_Aggregate]'))
ALTER TABLE [dbo].[tblFactClaimLine_Aggregate]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimNetwork] FOREIGN KEY([sysDimNetworkId])
REFERENCES [dbo].[tblDimNetwork] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLine_Aggregate] CHECK CONSTRAINT [FK_tblFactClaimLine_Aggregate_tblDimNetwork]




GO


