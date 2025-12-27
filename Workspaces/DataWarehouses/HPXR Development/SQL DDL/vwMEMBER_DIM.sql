USE [HPXR]
GO

/****** Object:  View [dbo].[vwMEMBER_DIM]    Script Date: 11/18/2011 13:32:23 ******/
IF  EXISTS (SELECT * FROM sys.views WHERE object_id = OBJECT_ID(N'[dbo].[vwMEMBER_DIM]'))
DROP VIEW [dbo].[vwMEMBER_DIM]
GO

-- Select * From [dbo].[vwMEMBER_DIM] Where MEM_RECORD_NUM like '%phi%'
-- Select MBI_HICN_IND, Count(*) From [dbo].[vwMEMBER_DIM] Group By MBI_HICN_IND
-- Select * From [dbo].[vwMEMBER_DIM] Where MBI_HICN_IND = 'HICN'

USE [HPXR]
GO

/****** Object:  View [dbo].[vwMEMBER_DIM]    Script Date: 11/18/2011 13:32:23 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[vwMEMBER_DIM]

AS

-- =================================================
--
-- View: [dbo].[vwMEMBER_DIM]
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
-- 07/18/2018	JRH				Added new Axciom, PODs and GeoCoding fields
-- 07/27/2018	JRH				Changed POD field to REGIONAL_CARE_TEAM. This was just put in Prod two days ago and they changed the name to Regional Care Team (RTC) so we shouldn't have any impacts by doing that at this point in time
-- 12/18/2018	JRH				Added DUAL_ELIGIBLE_CURRENT_IND
-- 12/1/2019	JRH				Adding new Geocoding fields
--
-- =================================================



SELECT  MEM_KEY,
		MEM_SRCKEY,
		MEM_DERIVED_ID,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MEM_RECORD_NUM
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MEM_RECORD_NUM
		END as MEM_RECORD_NUM,
		SEX_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN SSN
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE SSN
		END as SSN,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN DEATH_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE DEATH_DT 
		END as DEATH_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN BIRTH_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE BIRTH_DT 
		END as BIRTH_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN CASE_ID
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE CASE_ID
		END as CASE_ID,	
		RELAT_CD,
		RELAT_DESC,
		COMP_RELAT_CD,
		COMP_RELAT_DESC,
		SUFFIX,
		SUB_SRCKEY,
		SUB_ID,
		TITLE,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FIRST_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE FIRST_NAME
		END as FIRST_NAME,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN LAST_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE LAST_NAME
		END as LAST_NAME,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MID_INIT
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MID_INIT
		END as MID_INIT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN ADDR_LN_1
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE ADDR_LN_1
		END as ADDR_LN_1,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN ADDR_LN_2
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE ADDR_LN_2
		END as ADDR_LN_2,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN ADDR_LN_3
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE ADDR_LN_3
		END as ADDR_LN_3,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN CITY_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE CITY_NAME
		END as CITY_NAME,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN STATE_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE STATE_CD
		END as STATE_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN STATE_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE STATE_NAME
		END as STATE_NAME,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN POSTL_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE POSTL_CD
		END as POSTL_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN CNTY_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE CNTY_CD
		END as CNTY_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN CNTY_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE CNTY_NAME
		END as CNTY_NAME,
		LANG_CD,
		LANG_DESC,
		STUD_IND,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN LST_STUD_VRFN_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE LST_STUD_VRFN_DT 
		END as LST_STUD_VRFN_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN SUB_HIRE_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE SUB_HIRE_DT 
		END as SUB_HIRE_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN SUB_ORIG_EFF_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE SUB_ORIG_EFF_DT 
		END as SUB_ORIG_EFF_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN SUB_APPL_RCVD_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE SUB_APPL_RCVD_DT 
		END as SUB_APPL_RCVD_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MEM_ADDED_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE MEM_ADDED_DT 
		END as MEM_ADDED_DT,
		EMP_IND,
		BILLENT_KEY,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FULL_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE FULL_NAME
		END as FULL_NAME,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN LAST_FIRST_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE LAST_FIRST_NAME
		END as LAST_FIRST_NAME,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MEDICAID_NUM
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MEDICAID_NUM
		END as MEDICAID_NUM,
		MEDICARE_ELIG_IND,
		CASE_MGT_IND,
		STS_CD,
		STS_DESC,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN FAMILY_LINK_ID		
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE FAMILY_LINK_ID
		END as FAMILY_LINK_ID,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN WORK_PHONE
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE WORK_PHONE
		END as WORK_PHONE,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN WORK_PHONE_EXT
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE WORK_PHONE_EXT
		END as WORK_PHONE_EXT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HANDICAP_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE HANDICAP_CD
		END as HANDICAP_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HANDICAP_DESC
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE HANDICAP_DESC
		END as HANDICAP_DESC,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HANDICAP_EFF_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE HANDICAP_EFF_DT 
		END as HANDICAP_EFF_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HANDICAP_TERM_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE HANDICAP_TERM_DT 
		END as HANDICAP_TERM_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HANDICAP_ORIG_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE HANDICAP_ORIG_CD
		END as HANDICAP_ORIG_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HANDICAP_ORIG_DESC
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE HANDICAP_ORIG_DESC
		END as HANDICAP_ORIG_DESC,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HANDICAP_ORIG_EFF_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE HANDICAP_ORIG_EFF_DT 
		END as HANDICAP_ORIG_EFF_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HANDICAP_ORIG_TERM_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE HANDICAP_ORIG_TERM_DT 
		END as HANDICAP_ORIG_TERM_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN ORIG_EFF_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE ORIG_EFF_DT 
		END as ORIG_EFF_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN PREXIST_EFF_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE PREXIST_EFF_DT 
		END as PREXIST_EFF_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN PREXIST_TERM_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE PREXIST_TERM_DT 
		END as PREXIST_TERM_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN PREV_PREXIST_EFF_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE PREV_PREXIST_EFF_DT 
		END as PREV_PREXIST_EFF_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN PREV_PREXIST_TERM_DT 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE PREV_PREXIST_TERM_DT 
		END as PREV_PREXIST_TERM_DT,
		STU_TYPE_CD,
		STU_TYPE_DESC,
		SUB_VIP_CD,
		SUB_VIP_DESC,
		[USER_ID],
		LST_ADDR_UPDATE_DT,
		LST_MEM_UPDATE_DT,
		DPNDT_COVG_CD,
		DPNDT_COVG_DESC,
		ID_CARD_REQUEST_DT,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN ORIG_MEM_ID
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE ORIG_MEM_ID
		END as ORIG_MEM_ID,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MARITAL_STS_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MARITAL_STS_CD
		END as MARITAL_STS_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MARITAL_STS_DESC
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MARITAL_STS_DESC
		END as MARITAL_STS_DESC,
		MEM_APP_IMAGE,
		MEM_RESTRICTED_IND,
		APPLICANT_TYPE_CD,
		APPLICANT_TYPE_DESC,
		INS_AUDIT_KEY,
		UPD_AUDIT_KEY,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN EMAIL
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE EMAIL
		END as EMAIL,
		PRIVACY_IND,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN PHONE
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE PHONE
		END as PHONE,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN PHONE_EXT
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE PHONE_EXT
		END as PHONE_EXT,
		GRP_SRCKEY,
		GRP_ID,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MAIL_ADDR_LN_1
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MAIL_ADDR_LN_1
		END as MAIL_ADDR_LN_1,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MAIL_ADDR_LN_2
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MAIL_ADDR_LN_2
		END as MAIL_ADDR_LN_2,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MAIL_ADDR_LN_3
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MAIL_ADDR_LN_3
		END as MAIL_ADDR_LN_3,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MAIL_CITY_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MAIL_CITY_NAME
		END as MAIL_CITY_NAME,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MAIL_STATE_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MAIL_STATE_CD
		END as MAIL_STATE_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MAIL_STATE_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MAIL_STATE_NAME
		END as MAIL_STATE_NAME,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MAIL_POSTL_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MAIL_POSTL_CD
		END as MAIL_POSTL_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MAIL_CNTY_CD
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MAIL_CNTY_CD
		END as MAIL_CNTY_CD,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MAIL_CNTY_NAME
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE MAIL_CNTY_NAME
		END as MAIL_CNTY_NAME,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN HIC_NUM
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE HIC_NUM
		END as HIC_NUM,
		CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN '***phi***'
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN ORIG_HIC_NUM
			WHEN GRP_SRCKEY = 5498 THEN '***phi***'
			ELSE ORIG_HIC_NUM
		END as ORIG_HIC_NUM,
		MASTER_MEM_ID,
		RACE_FACETS_CD,
		RACE_FACETS_DESC,
		RACE_CMS_CD, 
		RACE_CMS_DESC, 
		RACE_NCQA_CD, 
		RACE_NCQA_DESC, 
		RACE_OR_MCAID_CD, 
		RACE_OR_MCAID_DESC, 
		RACE_EDI_CD, 
		RACE_EDI_DESC,
		case RACE_FACETS_CD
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
		end as INSIGHT_RACE_DESC,
		MEDICARE_NUM,
		MBI_HICN_IND,
		[POD] as [REGIONAL_CARE_TEAM]
		,[PERSNX_LS_CLSTR_CD]
		,[PERSNX_LS_CLSTR_DESC]
		,[PERSNX_LS_GRP_CD]
		,[PERSNX_LS_GRP_DESC]
		,[PERSNX_LS_INSUR_GRP_CD]
		,[PERSNX_LS_INSUR_GRP_DESC]
		,[GEO_MATCH_STS_CD]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN null
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN [LATT]
			WHEN GRP_SRCKEY = 5498 THEN null
			ELSE [LATT]
		END as [LATT]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN null
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN [LONG]
			WHEN GRP_SRCKEY = 5498 THEN null
			ELSE [LONG]
		END as [LONG]
		,[MAIL_GEO_MATCH_STS_CD]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN null
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN [MAIL_LATT]
			WHEN GRP_SRCKEY = 5498 THEN null
			ELSE [MAIL_LATT]
		END as [MAIL_LATT]
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN null
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN [MAIL_LONG]
			WHEN GRP_SRCKEY = 5498 THEN null
			ELSE [MAIL_LONG]
		END as [MAIL_LONG]
		,DUAL_ELIGIBLE_MCARE_MCAID_IND
		,SIMPLE_RELAT_CD
		,SIMPLE_RELAT_DESC
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN MEM_AGE 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE MEM_AGE 
		END AS MEM_AGE
		,GEO_MATCH_SCORE as GEO_MATCH_SCORE
		,GEO_LEVEL 
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN CENSUS_ID 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE CENSUS_ID 
		END as CENSUS_ID 
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN CENSUS_BLOCK 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE CENSUS_BLOCK 
		END AS CENSUS_BLOCK 
		,CASE 
			WHEN CURRENT_USER = 'PACIFICSOURCE\reportsnophi' THEN NULL
			WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee')= 1 OR IS_ROLEMEMBER('restricted_view_user') = 1 THEN left(CENSUS_BLOCK,1) 
			WHEN GRP_SRCKEY = 5498 THEN NULL
			ELSE left(CENSUS_BLOCK,1)
		END AS BLOCK_GROUP 
		

FROM
	dbo.MEMBER_DIM

GO
