USE [HPXR]
GO

/****** Object:  View [dbo].[vwMIPI_MEMBER_DIM]    Script Date: 4/13/2018 11:33:25 AM ******/
DROP VIEW IF EXISTS [dbo].[vwMIPI_MEMBER_DIM]
GO

/****** Object:  View [dbo].[vwMIPI_MEMBER_DIM]    Script Date: 4/13/2018 11:33:25 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--select top 100 * from [vwMIPI_MEMBER_DIM]

CREATE VIEW [dbo].[vwMIPI_MEMBER_DIM]

AS

-- =================================================
--
-- View: [dbo].[vwMEMBER_DIM_MIPI]
-- Date Created: 06/06/2011
-- Created By: Lori Bond // DBA
--
-- Purpose: View of MEMBER_DIM applying PHI security
--
-- Revisions:
-- -------------------------------------------------
-- Date			Revised By			Revision
-- -------------------------------------------------
-- 01/18/2012	LJB				Changed date fields to display NULL when PHI protected so as to preserve datetime format
-- 01/24/2012	LJB				Added new MASTER_MEM_ID column
-- 03/19/2012	LJB				Took out viewPHI level - everyone can see non-employee PHI
-- 02/21/2013 	LJB				Added new columns
-- 02/22/2016	JEP				Added logic for IS_ROLEMEMBER for additional OnBase PHI access (IS_ROLEMEMBER('restricted_view_user') = 1)
-- 04/19/2016	JEP				Added logic for new PHI account
-- 04/20/2016	JEP				Amended new logic for new PHI account
-- 05/04/2016	JEP				Amended Case statement to accomodate When clause evaluation in the desired order
-- 06/15/2016	JEP				Finished fixing the fixes, ugh!
-- 12/29/2017	JRH				Adding a condensed Race Description for Facets for use in the Insight Modules
-- 01/23/2018	JEP				Added MEDICARE_NUM and MBI_HICN_IND
-- 04/13/2018	JRH				Spinning off a MIPI version for Tableau integration (only includes the fields we are using in there). Part of automating the TDEs and not pulling in more data than we need
-- 08/03/2018	JRH				Added in new PersonicX clusters, Regional Care Team and Geocoding on Physical Addy
-- 2018-11-28	JRH				Adding in ORIG_EFF_DT
-- 2018-12-18	JRH				Adding DUAL_ELIGIBLE_CURRENT_IND as [Dual Eligible Current Indicator]
-- =================================================



SELECT  MEM_KEY as MEM_KEY
		,MEM_DERIVED_ID AS [Mem Derived Id]
		,SEX_CD AS [Sex Cd]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN BIRTH_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE BIRTH_DT 
		END AS [Birth Dt (Member)]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FIRST_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE FIRST_NAME
		END AS [First Name (Member)]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN LAST_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE LAST_NAME
		END AS [Last Name (Member)]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN CITY_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE CITY_NAME
		END as [City Name]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN STATE_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE STATE_CD
		END as [State Cd (Member)]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN STATE_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE STATE_NAME
		END as [State Name]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN CNTY_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE CNTY_CD
		END as [Cnty Cd]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN left(POSTL_CD,5)
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE left(POSTL_CD,5)
		END as [Zip Cd 5 (Member)]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN CNTY_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE CNTY_NAME
		END as CNTY_NAME
		,LANG_CD as [Lang Cd]
		,LANG_DESC as [Lang Desc]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FULL_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE FULL_NAME
		END as [Full Name]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN LAST_FIRST_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE LAST_FIRST_NAME
		END as [Last First Name]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HIC_NUM
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE HIC_NUM
		END as [Hic Num]
		,MASTER_MEM_ID as [Master Mem Id]
		,RACE_FACETS_CD as [Race Facets Cd]
		,RACE_FACETS_DESC as [Race Facets Desc]
		,RACE_CMS_CD as [Race Cms Cd]
		,RACE_CMS_DESC as [Race Cms Desc]
		,RACE_NCQA_CD as [Race Ncqa Cd]
		,RACE_NCQA_DESC as [Race Ncqa Desc]
		,RACE_OR_MCAID_CD as [Race Or Mcaid Cd]
		,RACE_OR_MCAID_DESC as [Race Or Mcaid Desc]
		,RACE_EDI_CD as [Race Edi Cd]
		,RACE_EDI_DESC as [Race Edi Desc]
		,case RACE_FACETS_CD
			when '1' then 'Native American'
			when '2' then 'Asian'
			when '3' then 'Black'
			when '4' then 'Hispanic'
			when '5' then 'Other'
			when '6' then 'White'
			when '7' then 'Not Available'
			when '8' then 'Not Available'
			when '9' then 'Other'
			when '10' then 'Not Available'
			when '11' then 'Other'
			when '12' then 'Not Available'
			when '13' then 'Native American'
			when '14' then 'Other'
			when '15' then 'Not Available'
			when '16' then 'White'
			when '17' then 'Not Available'
			when '18' then 'Asian'
			when '19' then 'Asian'
			when '20' then 'Asian'
			when '21' then 'Other'
			when '22' then 'Asian'
			when '23' then 'Asian'
			when '24' then 'Other'
			when '25' then 'Asian'
			when '26' then 'Not Available'
			when '27' then 'Other'
			else  'Not Available'
		end as [Insight Race Description]
		,MEDICARE_NUM as [Medicare Number]
		,MBI_HICN_IND as [MBI HICN Indicator]
		,[POD] as [Regional Care Team]
		,[PERSNX_LS_CLSTR_CD] as [PersonicX Lifestage Cluster Code]
		,[PERSNX_LS_CLSTR_DESC] as [PersonicX Lifestage Cluster Desc]
		,[PERSNX_LS_GRP_CD] as [PersonicX Lifestage Group Code]
		,[PERSNX_LS_GRP_DESC] as [PersonicX Lifestage Group Desc]
		,[PERSNX_LS_INSUR_GRP_CD] as [PersonicX Lifestage Insurance Group Code]
		,[PERSNX_LS_INSUR_GRP_DESC] as [PersonicX Lifestage Insurance Group Desc]
		,[GEO_MATCH_STS_CD] as [Geo Match Status Code]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN null
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN [LATT]
			WHEN GRP_SRCKEY = 5498 THEN null
			ELSE [LATT]
		END as [Lattitude]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN null
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN [LONG]
			WHEN GRP_SRCKEY = 5498 THEN null
			ELSE [LONG]
		END as [Longitude]
		--,[MAIL_GEO_MATCH_STS_CD] as [Mailing Geo Match Status Code]
		--,CASE 
		--	WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN null
		--	WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN [MAIL_LATT]
		--	WHEN GRP_SRCKEY = 5498 THEN null
		--	ELSE [MAIL_LATT]
		--END as [Mailing Lattitude]
		--,CASE 
		--	WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN null
		--	WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN [MAIL_LONG]
		--	WHEN GRP_SRCKEY = 5498 THEN null
		--	ELSE [MAIL_LONG]
		--END as [Mailing Longitude]
		,[ORIG_EFF_DT] as [Original Effective Date]
		,DUAL_ELIGIBLE_MCARE_MCAID_IND as [Dual Eligible Medicare-Medicaid Indicator]

FROM
	dbo.MEMBER_DIM

GO


