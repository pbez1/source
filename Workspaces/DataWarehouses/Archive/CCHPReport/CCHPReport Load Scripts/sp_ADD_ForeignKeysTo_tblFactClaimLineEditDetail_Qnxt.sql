USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysTo_tblFactClaimLineEditDetail_Qnxt]    Script Date: 02/03/2011 14:03:33 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_ForeignKeysTo_tblFactClaimLineEditDetail_Qnxt]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_ForeignKeysTo_tblFactClaimLineEditDetail_Qnxt]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysTo_tblFactClaimLineEditDetail_Qnxt]    Script Date: 02/03/2011 14:03:33 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		james hanson
-- Create date: 2011-02-03
-- Description:	drop foregin keys off of tblFactClaimLineEditDetail_Qnxt
-- =============================================
--execute [dbo].[sp_ADD_ForeignKeysTo_tblFactClaimLineEditDetail_Qnxt]
CREATE PROCEDURE [dbo].[sp_ADD_ForeignKeysTo_tblFactClaimLineEditDetail_Qnxt]
	-- Add the parameters for the stored procedure here
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimBenefitPlan] FOREIGN KEY([sysDimBenefitPlanId])
REFERENCES [dbo].[tblDimBenefitPlan] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimBenefitPlan]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar] FOREIGN KEY([sysDimCalendarIDClaimCreate])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar1] FOREIGN KEY([sysDimCalendarIDClaimFirstManualTouch])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar1]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar2] FOREIGN KEY([sysDimCalendarIDClaimLastManualTouch])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar2]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar3] FOREIGN KEY([sysDimCalendarIDClaimLastUpdate])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar3]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar4] FOREIGN KEY([sysDimCalendarIDClaimReceive])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar4]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar5] FOREIGN KEY([sysDimCalendarIDClaimService])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar5]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar6] FOREIGN KEY([sysDimCalendarIDEditLastUpdate])
REFERENCES [dbo].[tblDimCalendar] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimCalendar6]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimClaimStatus] FOREIGN KEY([sysDimClaimStatusID])
REFERENCES [dbo].[tblDimClaimStatus] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimClaimStatus]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimEdit] FOREIGN KEY([sysDimEditId])
REFERENCES [dbo].[tblDimEdit] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimEdit]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimEditReason] FOREIGN KEY([sysDimReasonId])
REFERENCES [dbo].[tblDimEditReason] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimEditReason]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimEditStatus] FOREIGN KEY([sysDimEditStatusId])
REFERENCES [dbo].[tblDimEditStatus] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimEditStatus]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimGroup]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimMember]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimMemberCoverage] FOREIGN KEY([sysDimMemberCoverageId])
REFERENCES [dbo].[tblDimMemberCoverage] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimMemberCoverage]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimProvider] FOREIGN KEY([sysDimProviderId])
REFERENCES [dbo].[tblDimProvider] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimProvider]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimRevenue] FOREIGN KEY([sysDimRevenueID])
REFERENCES [dbo].[tblDimRevenue] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimRevenue]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimService] FOREIGN KEY([sysDimServiceID])
REFERENCES [dbo].[tblDimService] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimService]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimSource] FOREIGN KEY([sysDimSourceId])
REFERENCES [dbo].[tblDimSource] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimSource]


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt]  WITH CHECK ADD  CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimVendor] FOREIGN KEY([sysDimVendorId])
REFERENCES [dbo].[tblDimVendor] ([sysId])


ALTER TABLE [dbo].[tblFactClaimLineEditDetail_Qnxt] CHECK CONSTRAINT [FK_tblFactClaimLineEditDetail_Qnxt_tblDimVendor]

	
	END

GO


