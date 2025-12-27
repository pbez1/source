
-- ===================================================================================
-- Updates to MEMBER_DIM:
--		Add new Medicare HICN fields:   
--			HIC_NUM varchar(20) NULL
--			ORIG_HIC_NUM varchar(20) NULL	
--		Drop old and duplicative (HICN) columns:
--			HIC_ID
--			MEDICARE_NUM 
--		Add new Mailing Address fields:
--			MAIL_ADDR_LN_1 varchar(100) NULL
--			MAIL_ADDR_LN_2 varchar(100) NULL
--			MAIL_ADDR_LN_3 varchar(100) NULL
--			MAIL_CITY_NAME varchar(100) NULL
--			MAIL_STATE_CD varchar(10) NULL
--			MAIL_STATE_NAME varchar(100) NULL
--			MAIL_POSTL_CD varchar(10) NULL
--			MAIL_CNTY_CD varchar(10) NULL
--			MAIL_CNTY_NAME varchar(100) NULL
-- ===================================================================================

--Alter Table dbo.MEMBER_DIM Drop Column ORIG_HIC_ID
--Alter Table dbo.MEMBER_DIM Drop Column HIC_ID
--Alter Table dbo.MEMBER_DIM Drop Column MAIL_ADDR_LN_1
--Alter Table dbo.MEMBER_DIM Drop Column MAIL_ADDR_LN_2
--Alter Table dbo.MEMBER_DIM Drop Column MAIL_ADDR_LN_3
--Alter Table dbo.MEMBER_DIM Drop Column MAIL_CITY_NAME
--Alter Table dbo.MEMBER_DIM Drop Column MAIL_STATE_CD
--Alter Table dbo.MEMBER_DIM Drop Column MAIL_STATE_NAME
--Alter Table dbo.MEMBER_DIM Drop Column MAIL_POSTL_CD
--Alter Table dbo.MEMBER_DIM Drop Column MAIL_CNTY_CD
--Alter Table dbo.MEMBER_DIM Drop Column MAIL_CNTY_NAME
--GO

-- Adding New mailing address fields
ALTER TABLE dbo.MEMBER_DIM
ADD MAIL_ADDR_LN_1 varchar(100) NULL
	,MAIL_ADDR_LN_2 varchar(100) NULL
	,MAIL_ADDR_LN_3 varchar(100) NULL
	,MAIL_CITY_NAME varchar(100) NULL
	,MAIL_STATE_CD varchar(10) NULL
	,MAIL_STATE_NAME varchar(100) NULL
	,MAIL_POSTL_CD varchar(10) NULL
	,MAIL_CNTY_CD varchar(10) NULL
	,MAIL_CNTY_NAME varchar(100) NULL
GO

-- Adding New HICN fields
ALTER TABLE dbo.MEMBER_DIM ADD HIC_NUM varchar(20) NULL
ALTER TABLE dbo.MEMBER_DIM ADD ORIG_HIC_NUM varchar(20) NULL

-- Dropping old HICN fields
ALTER TABLE dbo.MEMBER_DIM DROP COLUMN MEDICARE_NUM
ALTER TABLE dbo.MEMBER_DIM DROP COLUMN HIC_ID

-- Lookup Override SQL for ORIG_HIC_NUM
--SELECT 
--	MEMDFA.MEME_CK as MEME_CK
--	, MEMDFA.MEME_HICN as MEME_HICN
--FROM 
--(
--SELECT 
--	MEMD.MEME_CK
--	, MEMD.MEME_HICN
--	, a.MEMD_HCFA_EFF_DT
--	, MEMD.MEMD_INPUT_DT
--FROM
--	(
--		SELECT 
--			MEME_CK
--			,MIN(MEMD_HCFA_EFF_DT) MEMD_HCFA_EFF_DT
--		FROM 
--			CMC_MEMD_MECR_DETL
--		WHERE 
--			MEMD_EVENT_CD ='HICN'
--		GROUP BY 
--			MEME_CK
--	) a,
--	(
--		SELECT 
--			MEME_CK
--			, MIN(MEMD_INPUT_DT) MEMD_INPUT_DT
--		FROM 
--			CMC_MEMD_MECR_DETL
--		WHERE 
--			MEMD_EVENT_CD = 'HICN'
--		GROUP BY 
--			MEME_CK
--	) b,
--	CMC_MEMD_MECR_DETL MEMD
--WHERE 
--	a.MEME_CK=MEMD.MEME_CK
--	AND a.MEMD_HCFA_EFF_DT=MEMD.MEMD_HCFA_EFF_DT
--	AND b.MEME_CK=MEMD.MEME_CK
--	AND b.MEMD_INPUT_DT=MEMD.MEMD_INPUT_DT
--	AND MEMD.MEMD_EVENT_CD='HICN') MEMDFA
	
-- Testing:
--Select * From HPXR.dbo.MEMBER_DIM
--Select * From HPXR.dbo.MEMBER_DIM Where HIC_NUM <> ''
--Select * From FACETS.dbo.CMCV_MEME_BASE Where MEME_HICN <> ''



