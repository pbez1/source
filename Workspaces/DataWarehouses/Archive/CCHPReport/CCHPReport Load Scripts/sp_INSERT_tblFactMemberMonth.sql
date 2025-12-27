USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactMemberMonth]    Script Date: 03/18/2009 11:34:36 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactMemberMonth]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactMemberMonth]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactMemberMonth]
	
AS

BEGIN


/*  Begin  dbo.tblFactMemberMonth */
/*8 minutes for 2.5 million rows*/
print 'Inserting Member Month Data'

INSERT INTO tblFactMemberMonth
	SELECT DISTINCT
		FactMemberMonths.[txtCoverageNumber]
		,FactMemberMonths.[DatDate]
													,dimDayKey.[sysid]
--		,FactMemberMonths.[txtMemberNumber]
													,DimMember.[sysId]
		,FactMemberMonths.txtMemberCardNumber
		,FactMemberMonths.[txtSubscriberNumber]
		,factmembermonths.txtsubscribercardnumber
													,dimhiredate.[sysId]
--		,FactMemberMonths.[datHireDate]
--		,FactMemberMonths.[txtGroupNumber]
													,DimGroup.[sysId]
--		,FactMemberMonths.[txtBenefitPlanName]
													,DimBenefitPlan.[sysId]
--		,FactMemberMonths.[txtRelationshipName]
													,DimRelationship.[sysId]
--		,FactMemberMonths.[txtTierName]
													,DimTier.[sysId]
		,FactMemberMonths.[flgStudent]
		,FactMemberMonths.[txtRefMaritalStatusName]
													,NULL as [sysId]
		,FactMemberMonths.[txtAlternateMemberNumber]
		,FactMemberMonths.[flgSubscriber]
		,FactMemberMonths.[flgMedical]
		,FactMemberMonths.[flgPharmacy]
		,FactMemberMonths.[flgDental]
		,FactMemberMonths.[flgVision]
		,FactMemberMonths.[flgAlternative]
		,FactMemberMonths.[flgChiropractic]
		,FactMemberMonths.[flgValidated]
													,DimSource.[sysId]
--		,FactMemberMonths.[txtDimSourceCode]
													,DimActualSource.[sysId]
--		,FactMemberMonths.[txtDimSourceCodeActual]
	FROM 
		mephitic.[dbo].[tblFactMemberMonthSTAGING] FactMemberMonths
		LEFT OUTER JOIN tblDimCalendar DimDayKey WITH (NOLOCK)
			ON DimDayKey.[DatDate] = FactMemberMonths.[datDate]
		LEFT OUTER JOIN tblDimGroup DimGroup WITH (NOLOCK)
			ON DimGroup.[txtGroupNumber] = FactMemberMonths.[txtGroupNumber]
		LEFT OUTER JOIN tblDimMember DimMember WITH (NOLOCK)
			ON DimMember.[txtMemberNumber] = FactMemberMonths.[txtMemberNumber]
		LEFT OUTER JOIN tblDimBenefitPlan DimBenefitPlan WITH (NOLOCK)
			ON DimBenefitPlan.[txtBenefitPlanCode] = FactMemberMonths.[txtBenefitPlanName]
		LEFT OUTER JOIN tblDimRelationship DimRelationship WITH (NOLOCK)
			ON DimRelationship.[txtRelationshipCode] = FactMemberMonths.[txtRelationshipName]
		LEFT OUTER JOIN tblDimTier DimTier WITH (NOLOCK)
			ON DimTier.[txtTierCode] = FactMemberMonths.[txtTierName]
		LEFT OUTER JOIN tblDimSource DimSource WITH (NOLOCK)
			ON DimSource.[txtSourceCode] = FactMemberMonths.[txtDimSourceCode]
		LEFT OUTER JOIN tblDimSource DimActualSource WITH (NOLOCK)
			ON DimActualSource.[txtSourceCode] = FactMemberMonths.[txtDimSourceCode]
		LEFT OUTER JOIN tblDimCalendar DimHireDate
			on DimHireDate.datDate = FactMemberMonths.datHireDate





END












