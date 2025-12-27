
--====================================================================
-- Script: CCS1989_MemberDim_Table_Modifications.sql
-- Develop Date: 2/20/2013
-- Developer: Jody Pilsworth
-- 
-- Change Log:
-- Date			Developer	Description
-------------------------------------------------------------
-- 02/20/2013	JEP			Created
-- 
--====================================================================


USE HPXR
GO

-- Adding New Fields
ALTER TABLE dbo.MEMBER_DIM
ADD 
	RACE_FACETS_CD varchar(20) NULL
	,RACE_FACETS_DESC varchar(100) NULL
	,RACE_CMS_CD varchar(20) NULL
	,RACE_CMS_DESC varchar(100) NULL
	,RACE_NCQA_CD varchar(20) NULL
	,RACE_NCQA_DESC varchar(100) NULL
	,RACE_OR_MCAID_CD varchar(20) NULL
	,RACE_OR_MCAID_DESC varchar(100) NULL
	,RACE_EDI_CD varchar(20) NULL
	,RACE_EDI_DESC varchar(100) NULL
GO

UPDATE dbo.MEMBER_DIM
SET 
	RACE_FACETS_CD = ''
	,RACE_FACETS_DESC = ''
	,RACE_CMS_CD = ''
	,RACE_CMS_DESC = ''
	,RACE_NCQA_CD = ''
	,RACE_NCQA_DESC = ''
	,RACE_OR_MCAID_CD = ''
	,RACE_OR_MCAID_DESC = ''
	,RACE_EDI_CD = ''
	,RACE_EDI_DESC = ''
GO
