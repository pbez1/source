USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_DROP_ForeignKeysOffPharmacyFactTable]    Script Date: 03/18/2009 09:56:36 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_DROP_ForeignKeysOffPharmacyFactTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_DROP_ForeignKeysOffPharmacyFactTable]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO


create PROCEDURE [dbo].[sp_DROP_ForeignKeysOffPharmacyFactTable]
	
AS

BEGIN


PRINT 'DROPPING FOREIGN KEYS OF Pharmacy FACT TABLE'




IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimBooleanMedicareBClaim]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimBooleanMedicareBClaim]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimBooleanMedicareBDrug]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimBooleanMedicareBDrug]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimBooleanMedicareDCoveredDrug]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimBooleanMedicareDCoveredDrug]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimCalendarBilling]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimCalendarBilling]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimCalendarFilled]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimCalendarFilled]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimGroup]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimGroup]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimMember]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimMember]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimMemberCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimMemberCoverage]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimProvider]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimProvider]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxBasisOfCostDetermination]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxBasisOfCostDetermination]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxBilledBasis]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxBilledBasis]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxClaimType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxClaimType]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxCompound]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxCompound]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxDAWProductSelection]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxDAWProductSelection]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxDrugType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxDrugType]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxFederalDrugClass]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxFederalDrugClass]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxFormularyFlag]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxFormularyFlag]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxNDCNumber]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxNDCNumber]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxOtherCoverage]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxOtherCoverage]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxPharmacy]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxPharmacy]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxPharmacyType]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxPharmacyType]

IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimSource]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimSource]


IF  EXISTS (SELECT * FROM sys.foreign_keys WHERE object_id = OBJECT_ID(N'[dbo].[FK_tblFactPharmacyClaim_tblDimRxFormularyStatus]') AND parent_object_id = OBJECT_ID(N'[dbo].[tblFactPharmacyClaim]'))
ALTER TABLE [dbo].[tblFactPharmacyClaim] DROP CONSTRAINT [FK_tblFactPharmacyClaim_tblDimRxFormularyStatus]






END










