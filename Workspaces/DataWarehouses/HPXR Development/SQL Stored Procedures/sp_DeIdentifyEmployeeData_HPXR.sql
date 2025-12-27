USE [admin]
GO

DROP PROCEDURE IF EXISTS [dbo].[sp_DeIdentifyEmployeeData_HPXR]
GO

/****** Object:  StoredProcedure [dbo].[sp_DeIdentifyEmployeeData_HPXR]    Script Date: 2019-07-10 1:53:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================================================
-- Author:		Jody Pilsworth
-- Create date: 07/10/2015
-- Description:	De-identify script to remove employee information from databases
--		Currently configured db = HPXR
--	Ex:  EXEC admin.dbo.sp_DeIdentifyEmployeeData_HPXR
-- =============================================================================
CREATE PROCEDURE [dbo].[sp_DeIdentifyEmployeeData_HPXR]
AS
BEGIN
	
	SET NOCOUNT ON;
    
	IF @@SERVERNAME = 'DW'
		BEGIN
			PRINT 'script cannot be run against Production DW server'
			RETURN 99
		END

	/** BASE TABLE CLEAN-UP **/

	UPDATE HPXR.dbo.MEMBER_DIM
		SET	
			--[MEM_SRCKEY]					 = ''
			--,[MEM_DERIVED_ID]				 = ''
			[MEM_RECORD_NUM]				 = '99999999999'
			--,[SEX_CD]						 = ''
			,[SSN]							 = ''
			,[DEATH_DT]						 = Null
			,[BIRTH_DT]						 = '2000-01-01 00:00:00.000'
			--,[CASE_ID]						 = ''
			--,[RELAT_CD]						 = ''
			--,[RELAT_DESC]					 = ''
			--,[COMP_RELAT_CD]				 = ''
			--,[COMP_RELAT_DESC]				 = ''
			--,[SUFFIX]						 = ''
			--,[SUB_SRCKEY]					 = ''
			--,[SUB_ID]						 = ''
			,[TITLE]						 = ''
			,[FIRST_NAME]					 = 'Restricted'
			,[LAST_NAME]					 = 'Restricted'
			,[MID_INIT]						 = 'R'
			,[ADDR_LN_1]					 = 'Restricted'
			,[ADDR_LN_2]					 = ''
			,[ADDR_LN_3]					 = ''
			,[CITY_NAME]					 = 'Restricted'
			,[STATE_CD]						 = 'OR'
			,[STATE_NAME]					 = 'Oregon'
			,[POSTL_CD]						 = '99999'
			,[CNTY_CD]						 = '9999999999'
			,[CNTY_NAME]					 = 'Restricted'
			,[LANG_CD]						 = 'ENGL'
			,[LANG_DESC]					 = 'English'
			--,[STUD_IND]						 = ''
			--,[LST_STUD_VRFN_DT]				 = ''
			,[SUB_HIRE_DT]					 = '2000-01-01 00:00:00.000'
			,[SUB_ORIG_EFF_DT]				 = '2000-01-01 00:00:00.000'
			,[SUB_APPL_RCVD_DT]				 = '2000-01-01 00:00:00.000'
			,[MEM_ADDED_DT]					 = '2000-01-01 00:00:00.000'
			--,[EMP_IND]						 = ''
			--,[BILLENT_KEY]					 = ''
			,[FULL_NAME]					 = 'Restricted'
			,[LAST_FIRST_NAME]				 = 'Restricted'
			--,[MEDICAID_NUM]					 = ''
			--,[MEDICARE_ELIG_IND]			 = ''
			--,[CASE_MGT_IND]					 = ''
			--,[STS_CD]						 = ''
			--,[STS_DESC]						 = ''
			,[FAMILY_LINK_ID]				 = ''
			,[WORK_PHONE]					 = '5555555555'
			,[WORK_PHONE_EXT]				 = '5555'
			--,[HANDICAP_CD]					 = ''
			--,[HANDICAP_DESC]				 = ''
			--,[HANDICAP_EFF_DT]				 = ''
			--,[HANDICAP_TERM_DT]				 = ''
			--,[HANDICAP_ORIG_CD]				 = ''
			--,[HANDICAP_ORIG_DESC]			 = ''
			--,[HANDICAP_ORIG_EFF_DT]			 = ''
			--,[HANDICAP_ORIG_TERM_DT]		 = ''
			,[ORIG_EFF_DT]					 = '2000-01-01 00:00:00.000'
			,[PREXIST_EFF_DT]				 = '1999-12-01 00:00:00.000'
			,[PREXIST_TERM_DT]				 = '9999-12-31 00:00:00.000'
			,[PREV_PREXIST_EFF_DT]			 = '1999-12-01 00:00:00.000'
			,[PREV_PREXIST_TERM_DT]			 = '9999-12-31 00:00:00.000'
			--,[STU_TYPE_CD]					 = ''
			--,[STU_TYPE_DESC]				 = ''
			--,[SUB_VIP_CD]					 = ''
			--,[SUB_VIP_DESC]					 = ''
			--,[USER_ID]						 = ''
			--,[LST_ADDR_UPDATE_DT]			 = ''
			--,[LST_MEM_UPDATE_DT]			 = ''
			--,[DPNDT_COVG_CD]				 = ''
			--,[DPNDT_COVG_DESC]				 = ''
			--,[ID_CARD_REQUEST_DT]			 = ''
			--,[ORIG_MEM_ID]					 = ''
			,[MARITAL_STS_CD]				 = 'S'
			,[MARITAL_STS_DESC]				 = 'Single'
			--,[MEM_APP_IMAGE]				 = ''
			--,[MEM_RESTRICTED_IND]			 = ''
			--,[APPLICANT_TYPE_CD]			 = ''
			--,[APPLICANT_TYPE_DESC]			 = ''
			--,[INS_AUDIT_KEY]				 = ''
			--,[UPD_AUDIT_KEY]				 = ''
			,[EMAIL]						 = 'DoNotUse@Restricted.com'
			--,[PRIVACY_IND]					 = ''
			,[PHONE]						 = '5555555555'
			,[PHONE_EXT]					 = '5555'
			--,[GRP_SRCKEY]					 = ''
			--,[GRP_ID]						 = ''
			,[MAIL_ADDR_LN_1]				 = 'Restricted'
			,[MAIL_ADDR_LN_2]				 = ''
			,[MAIL_ADDR_LN_3]				 = ''
			,[MAIL_CITY_NAME]				 = 'Restricted'
			,[MAIL_STATE_CD]				 = 'OR'
			,[MAIL_STATE_NAME]				 = 'Oregon'
			,[MAIL_POSTL_CD]				 = '99999'
			,[MAIL_CNTY_CD]					 = '9999999999'
			,[MAIL_CNTY_NAME]				 = 'Restricted'
			,[HIC_NUM]						 = ''
			,[ORIG_HIC_NUM]					 = ''
			,[MASTER_MEM_ID]				 = ''
			,[RACE_FACETS_CD]				 = ''
			,[RACE_FACETS_DESC]				 = ''
			,[RACE_CMS_CD]					 = ''
			,[RACE_CMS_DESC]				 = ''
			,[RACE_NCQA_CD]					 = ''
			,[RACE_NCQA_DESC]				 = ''
			,[RACE_OR_MCAID_CD]				 = ''
			,[RACE_OR_MCAID_DESC]			 = ''
			,[RACE_EDI_CD]					 = ''
			,[RACE_EDI_DESC]				 = ''
			,[PREG_DUE_DT]					 = Null
			--,[MEDICARE_NUM]					 = ''
			--,[MBI_HICN_IND]					 = ''
			--,[POD]							 = ''
			--,[PERSNX_LS_CLSTR_CD]			 = ''
			--,[PERSNX_LS_CLSTR_DESC]			 = ''
			--,[PERSNX_LS_GRP_CD]				 = ''
			--,[PERSNX_LS_GRP_DESC]			 = ''
			--,[PERSNX_LS_INSUR_GRP_CD]		 = ''
			--,[PERSNX_LS_INSUR_GRP_DESC]		 = ''
			,[GEO_MATCH_STS_CD]				 = ''
			,[LATT]							 = Null
			,[LONG]							 = Null
			,[MAIL_GEO_MATCH_STS_CD]		 = ''
			,[MAIL_LATT]					 = Null
			,[MAIL_LONG]					 = Null
			--,[DUAL_ELIGIBLE_MCARE_MCAID_IND] = ''

			-- Facets data that gets masked
			--MEME_ID_NAME = (CASE WHEN MEME_REL = 'M' THEN ' ' ELSE 'XX' + RIGHT(CONVERT(VARCHAR, MEME_CK), 4) END),
			--MEME_LAST_NAME = 'Restricted', 
			--MEME_FIRST_NAME = 'Restricted',
			--MEME_MID_INIT = 'R',
			--MEME_RECORD_NO = '99999999999',
			--MEME_FAM_LINK_ID = '',
			--MEME_ORIG_EFF_DT = '2000-01-01 00:00:00.000',
			--MEME_SSN = '999999999',
			--MEME_SEX = 'M',
			--MEME_BIRTH_DT = '2000-01-01 00:00:00.000',
			--MEME_WRK_PHONE = '5555555555',
			--MEME_WRK_PHONE_EXT = '5555',
			--MEME_MCTR_LANG = 'ENGL',
			--MEME_MARITAL_STATUS = 'S',
			--MEME_LAST_NAME_XLOW = 'restrict',
			--MEME_PREX_EFF_DT = '1999-12-01 00:00:00.000'
	WHERE GRP_SRCKEY = '5498';

	UPDATE MA
		SET	
			[ADDR_LN_1] = 'Restricted'
			,[ADDR_LN_2] = ''
			,[ADDR_LN_3] = ''
			,[CITY_NAME] = 'Restricted'
			,[STATE_CD] = 'OR'
			,[STATE_NAME] = 'Oregon'
			,[ZIP_CD] = '99999'
			,[CNTY_CD] = '9999999999'
			,[CNTY_NAME] = 'Restricted'
			--,[EFF_DT] = ??
			--,[TERM_DT] = ??
			--SBAD_ADDR1 = 'Restricted',
			--SBAD_ADDR2 = '',
			--SBAD_ADDR3 = '',
			--SBAD_CITY = 'Restricted',
			--SBAD_STATE = 'OR',
			--SBAD_ZIP = '99999',
			--SBAD_COUNTY = 'Restricted',
			--SBAD_PHONE = '5555555555',
			--SBAD_CTRY_CD = 'US',
			--SBAD_EMAIL = '',
			--SBAD_CITY_XLOW = 'restrict'
	FROM HPXR.dbo.MEMBER_ADDRESS AS MA Inner Join HPXR.dbo.MEMBER_DIM AS MD ON MA.MEM_KEY = MD.MEM_KEY
	WHERE MD.GRP_SRCKEY = '5498';

	-- Return 0 for success Masking run
	RETURN 0

	/* Testing:

	Select * 
	FROM HPXR.dbo.MEMBER_DIM AS MD
	WHERE MD.GRP_SRCKEY = '5498';

	Select * 
	FROM HPXR.dbo.MEMBER_ADDRESS AS MA Inner Join HPXR.dbo.MEMBER_DIM AS MD ON MA.MEM_KEY = MD.MEM_KEY
	WHERE MD.GRP_SRCKEY = '5498';

	*/


END

GO


