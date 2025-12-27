USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_UpdateCoverageCrosswalks]    Script Date: 03/18/2009 10:50:36 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_UpdateCoverageCrosswalks]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_UpdateCoverageCrosswalks]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_UpdateCoverageCrosswalks]
	
AS

BEGIN


/*Begin Update of Group Coverage Table*/

truncate table mephitic.dbo.tblCrossGroupCoverage

insert into mephitic.dbo.tblCrossGroupCoverage

		SELECT DISTINCT
			eo.eligibleorgid
			, MAX(CASE when altcare.attribute_value_txt is null then ''
				ELSE altcare.attribute_value_txt
				END) AS altcare
			, MAX(CASE when chiro.attribute_value_txt is null then ''
				ELSE chiro.attribute_value_txt
				END) AS chiro
			, MAX(CASE when rx.attribute_value_txt is null then ''
				ELSE rx.attribute_value_txt
				END) AS rx
			, 1 as Validated
		FROM PLANDATA_CLR.DBO.ELIGIBILITYORG eo
			left join plandata_bolt_clr.dbo.[aux_subject] a
				on a.aux_subject_id_txt = eo.eligibleorgid
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] altcare
				on altcare.aux_subject_id = a.aux_subject_id
				and altcare.ATTRIBUTE_NM = 'altcare'
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] chiro
				on chiro.aux_subject_id = a.aux_subject_id
				and chiro.ATTRIBUTE_NM = 'Chiro'
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] rx
				on rx.aux_subject_id = a.aux_subject_id
				and rx.ATTRIBUTE_NM = 'rx'

		GROUP BY 
			eo.eligibleorgid




/*End Update of Group Coverage Table*/


/*Begin Update of Benefit Plan Coverage Table*/


truncate table mephitic.dbo.tblCrossBenefitPlanCoverage

insert into mephitic.dbo.tblCrossBenefitPlanCoverage


		SELECT DISTINCT
			bp.planid
			, MAX(CASE when altcare.attribute_value_txt is null then ''
				ELSE altcare.attribute_value_txt
				END) AS altcare
			, MAX(CASE when chiro.attribute_value_txt is null then ''
				ELSE chiro.attribute_value_txt
				END) AS chiro
			, MAX(CASE when rx.attribute_value_txt is null then ''
				ELSE rx.attribute_value_txt
				END) AS rx
			, MAX(CASE when Deductible.attribute_value_txt is null then ''
				ELSE Deductible.attribute_value_txt
				END) AS Deductible
			, MAX(CASE when ERCopay.attribute_value_txt is null then ''
				ELSE ERCopay.attribute_value_txt
				END) AS ERCopay
			, MAX(CASE when OfficeCopay.attribute_value_txt is null then ''
				ELSE OfficeCopay.attribute_value_txt
				END) AS OfficeCopay
			, MAX(CASE when SpecialistCopay.attribute_value_txt is null then ''
				ELSE SpecialistCopay.attribute_value_txt
				END) AS SpecialistCopay
			, MAX(CASE when AffiliatedNetworks.attribute_value_txt is null then ''
				ELSE AffiliatedNetworks.attribute_value_txt
				END) AS AffiliatedNetworks
			, 1 as validated 


		FROM PLANDATA_CLR.DBO.benefitplan bp
			left join plandata_bolt_clr.dbo.[aux_subject] a
				on a.aux_subject_id_txt = bp.planid
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] altcare
				on altcare.aux_subject_id = a.aux_subject_id
				and altcare.ATTRIBUTE_NM = 'altcare'
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] chiro
				on chiro.aux_subject_id = a.aux_subject_id
				and chiro.ATTRIBUTE_NM = 'Chiro'
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] rx
				on rx.aux_subject_id = a.aux_subject_id
				and rx.ATTRIBUTE_NM = 'rx'
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] Deductible
				on Deductible.aux_subject_id = a.aux_subject_id
				and Deductible.ATTRIBUTE_NM = 'Deductible'
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] ERCopay
				on ERCopay.aux_subject_id = a.aux_subject_id
				and ERCopay.ATTRIBUTE_NM = 'ERCopay'
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] OfficeCopay
				on OfficeCopay.aux_subject_id = a.aux_subject_id
				and OfficeCopay.ATTRIBUTE_NM = 'OfficeCopay'
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] SpecialistCopay
				on SpecialistCopay.aux_subject_id = a.aux_subject_id
				and SpecialistCopay.ATTRIBUTE_NM = 'SpecialistCopay'
			LEFT JOIN PLANDATA_BOLT_CLR.DBO.[aux_subject_attribute] AffiliatedNetworks
				on AffiliatedNetworks.aux_subject_id = a.aux_subject_id
				and AffiliatedNetworks.ATTRIBUTE_NM = 'AffiliatedNetworks'


			GROUP BY 
				bp.planid

/*End Update of Benefit Plan Coverage Table*/




END










