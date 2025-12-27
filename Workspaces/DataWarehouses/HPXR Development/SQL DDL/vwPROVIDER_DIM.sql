USE [HPXR]
GO

/****** Object:  View [dbo].[vwPROVIDER_DIM]    Script Date: 9/26/2019 10:22:17 AM ******/
DROP VIEW IF EXISTS [dbo].[vwPROVIDER_DIM]
GO

/****** Object:  View [dbo].[vwPROVIDER_DIM]    Script Date: 9/26/2019 10:22:17 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[vwPROVIDER_DIM] AS 
	select 
		[PROV_KEY]
		,[PROV_SRCKEY]
		,[ENTITY_TYPE_DESC]
		,[PROV_TYPE_CD]
		,[PROV_TYPE_DESC]
		,[PROV_NAME]
		,[PRIM_SPEC_CD]
		,[PRIM_SPEC_DESC]
		,[PRIM_SPEC2_CD]
		,[PRIM_SPEC2_DESC]
		,[LGCY_PROV_ID]
		,[NATL_PROV_ID]
		,[FIRST_NAME]
		,[LAST_NAME]
		,[MID_INIT]
		,[COMM_PRAC_ID]
		,[TAX_ID]
		,[SSN]
		,[STATUS]
		,[SEX]
		,[BIRTH_DT]
		,[LANGUAGE_CD]
		,[LANGUAGE_DESC]
		,[TERM_DT]
		,[TERM_REAS_CD]
		,[TERM_REAS_DESC]
		,[ADDR_SRCKEY]
		,[PRIM_ADDR_TYPE]
		,[ENTITY_TYPE_CODE]
		,[PRIM_ADDR_LINE1]
		,[PRIM_ADDR_LINE2]
		,[PRIM_ADDR_LINE3]
		,[PRIM_CITY_NAME]
		,[PRIM_COUNTY]
		,[PRIM_STATE_CD]
		,[PRIM_POSTAL_CD]
		,[PRIM_CTRY_CD]
		,[PRIM_PHONE_NUM]
		,[PRIM_PHONE_EXT]
		,[REMIT_ADDR_LINE1]
		,[REMIT_ADDR_LINE2]
		,[REMIT_ADDR_LINE3]
		,[REMIT_CITY_NAME]
		,[REMIT_COUNTY]
		,[REMIT_STATE_CD]
		,[REMIT_POSTAL_CD]
		,[REMIT_COUNTRY_CD]
		,[REMIT_PHONE_NUM]
		,[REMIT_PHONE_EXT]
		,[SERVICE_REP]
		,[NON_PAR_EFF_DT]
		,[NON_PAR_TERM_DT]
		,[EDI_DEST_ID]
		,[INS_AUDIT_KEY]
		,[UPD_AUDIT_KEY]
		,[CLAIM_EFT_CD]
		,[CLAIM_EFT_DESC]
		,[TAXONOMY_CD]
		,[GEO_MATCH_STS_CD]
		,[LATT]
		,[LONG]
		,[REMIT_GEO_MATCH_STS_CD]
		,[REMIT_LATT]
		,[REMIT_LONG]
		,case 
			when [PROV_SRCKEY] in 
			(
				'3999954'	--NW Pharmacy
				,'3999955'	--MedImpact 
				,'3999952'	--Optum Rx.
				,'3999992'	--Caremark Pharmacy
				,'3999996'	--Caremark Pharmacy Integrated
				,'3309961'	--OSU Student Health
				,'3434470'	--OSU Student Health
				,'3999981'	--Walgreens Health Initiatives
				,'3999999'	--Prescription Drugs
				,'3999980'	--Express Scripts Inc
				,'3999964'	--Express Scripts Inc


			)
				then 'Y'
			else 'N'
		end as PBM_IND
		,case 
			when [PROV_SRCKEY] in 
			(
				'3999992'    --Caremark Pharmacy
				,'3999996'    --Caremark Pharmacy Integrated
				,'3999999'	--Prescription Drugs
				,'3999980'	--Express Scripts Inc
				,'3999964'	--Express Scripts Inc
				,'3309961'	--OSU Student Health
				,'3434470'	--OSU Student Health
				,'3999981'	--Walgreens Health Initiatives
			)
				then 'Y'
			else 'N'
		end as PS_FUND_RX_IND

	
	from HPXR.dbo.PROVIDER_DIM
GO


