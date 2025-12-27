USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_ForeignKeysToPharmacyFactTable]    Script Date: 03/18/2009 09:48:10 ******/
IF  EXISTS (
SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_ForeignKeysToPharmacyFactTable]') AND type in (N'P', N'PC')
)
DROP PROCEDURE [dbo].[sp_ADD_ForeignKeysToPharmacyFactTable]
GO

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================

CREATE PROCEDURE [dbo].[sp_ADD_ForeignKeysToPharmacyFactTable]
	
AS

BEGIN


PRINT 'DROPPING FOREIGN KEYS OF Pharmacy FACT TABLE'



ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimBooleanMedicareBClaim] FOREIGN KEY([sysdimBooleanIdMedicareBClaim])
REFERENCES [dbo].[tblDimBoolean] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimBooleanMedicareBDrug] FOREIGN KEY([sysDimBooleanIdMedicareBDrug])
REFERENCES [dbo].[tblDimBoolean] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimBooleanMedicareDCoveredDrug] FOREIGN KEY([sysDimBooleanIdMedicareDCoveredDrug])
REFERENCES [dbo].[tblDimBoolean] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimCalendarBilling] FOREIGN KEY([sysDimCalendarIdBilling])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimCalendarFilled] FOREIGN KEY([sysDimCalendarIdFilled])
REFERENCES [dbo].[tblDimCalendar] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimGroup] FOREIGN KEY([sysDimGroupId])
REFERENCES [dbo].[tblDimGroup] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimMember] FOREIGN KEY([sysDimMemberId])
REFERENCES [dbo].[tblDimMember] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimMemberCoverage] FOREIGN KEY([sysDimMemberCoverageId])
REFERENCES [dbo].[tblDimMemberCoverage] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimProvider] FOREIGN KEY([sysDimProviderId])
REFERENCES [dbo].[tblDimProvider] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxBasisOfCostDetermination] FOREIGN KEY([sysDimRxBasisOfCostDeterminationId])
REFERENCES [dbo].[tblDimRxBasisOfCostDetermination] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxBilledBasis] FOREIGN KEY([sysDimRxBilledBasisId])
REFERENCES [dbo].[tblDimRxBilledBasis] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxClaimType] FOREIGN KEY([sysDimRxClaimTypeId])
REFERENCES [dbo].[tblDimRxClaimType] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxCompound] FOREIGN KEY([sysDimRxCompoundId])
REFERENCES [dbo].[tblDimRxCompound] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxDAWProductSelection] FOREIGN KEY([sysDimRxDAWProductSelectionId])
REFERENCES [dbo].[tblDimRxDAWProductSelection] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxDrugType] FOREIGN KEY([sysDimRxDrugTypeId])
REFERENCES [dbo].[tblDimRxDrugType] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxFederalDrugClass] FOREIGN KEY([sysDimRxFederalDrugClassId])
REFERENCES [dbo].[tblDimRxFederalDrugClass] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxFormularyFlag] FOREIGN KEY([sysDimRxFormularyFlagId])
REFERENCES [dbo].[tblDimRXFormularyFlag] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxNDCNumber] FOREIGN KEY([sysDimRxNDCNumberId])
REFERENCES [dbo].[tblDimRxNDCNumber] ([sysID])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxOtherCoverage] FOREIGN KEY([sysDimRxOtherCoverageId])
REFERENCES [dbo].[tblDimRxOtherCoverage] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxPharmacy] FOREIGN KEY([sysDimRxPharmacyId])
REFERENCES [dbo].[tblDimRxPharmacy] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxPharmacyType] FOREIGN KEY([sysDimRxPharmacyTypeId])
REFERENCES [dbo].[tblDimRxPharmacyType] ([sysId])

ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimSource] FOREIGN KEY([sysDimSourceId])
REFERENCES [dbo].[tblDimSource] ([sysId])


ALTER TABLE [dbo].[tblFactPharmacyClaim]  WITH CHECK ADD  CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxFormularyStatus] FOREIGN KEY([sysDimRxFormularyStatusId])
REFERENCES [dbo].[tblDimRxFormularyStatus] ([sysId])


END




