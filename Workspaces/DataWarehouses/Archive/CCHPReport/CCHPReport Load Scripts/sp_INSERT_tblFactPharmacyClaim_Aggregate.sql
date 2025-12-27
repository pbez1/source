USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaim_Aggregate]    Script Date: 11/04/2009 11:11:59 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactPharmacyClaim_Aggregate]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaim_Aggregate]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactPharmacyClaim_Aggregate]    Script Date: 11/04/2009 11:11:59 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[sp_INSERT_tblFactPharmacyClaim_Aggregate]

as


/********************************************
Title: 
Description: 
Report Request: 
Server: 
Database: 
Created by: James R Hanson 
Date Created: 
Modified By: 
Date Modified:  
********************************************/
/*****************************************************************/


TRUNCATE TABLE tblFactPharmacyClaim_Aggregate

insert into [tblFactPharmacyClaim_Aggregate]
select
	[sysDimMemberId]
	,[sysDimMemberCoverageId]
	,[sysDimGroupId] 
	,[sysDimCalendarIdBilling]
	,[sysDimCalendarIdFilled] 
	,[sysDimRxClaimTypeId]
	,sum([numMetricQuantity]) as [numMetricQuantity]
	,sum([numDaysSupply]) as [numDaysSupply]
	,sum([numIngredientCost]) as [numIngredientCost]
	,sum([numDispensingFee])  as [numDispensingFee]
	,sum([numPatientPayAmount]) as [numPatientPayAmount]
	,sum([numBilledAmount]) as [numBilledAmount]
	,sum([numAdminFee]) as [numAdminFee]
	,sum([numSalesTax]) as [numSalesTax]
	,sum([numFullAWP]) as [numFullAWP] 
	,sum([numUsualandCustomaryCharge]) as [numUsualandCustomaryCharge]
	,sum([numESIAncillaryAmount]) as [numESIAncillaryAmount]
	,sum([numAmountClaimed]) as [numAmountClaimed]
	,sum([numAmountDissalowed]) as [numAmountDissalowed]
	,sum([numRetroLICSAmount])  as [numRetroLICSAmount]
	,sum([numLICSSubsidyAmount]) as [numLICSSubsidyAmount]
from [tblFactPharmacyClaim]
group by
	[sysDimMemberId]
	,[sysDimMemberCoverageId]
	,[sysDimGroupId] 
	,[sysDimCalendarIdBilling]
	,[sysDimCalendarIdFilled] 
	,[sysDimRxClaimTypeId]
	







/*****************************************************************/

GO


