
/*

Script: CCS3226_ICD10_Updates.SQL
Developer:  Jody Pilsworth
Date:  3/26/2014

Purpose:  Script to add ICD-10 Elements to DIAGNOSIS_DIM


** Time permitting:  Will add ETL for line level DX Detail table


Modification Log:
Date		Developer	Change
--------------------------------------------------------------------------------
03/26/2014	JEP			Created
04/17/2014	JEP			Ready for Dev/QA testing
--------------------------------------------------------------------------------

*/

Use HPXR
GO

-- Add New Fields to HPXR.dbo.DIAGNOSIS_DIM
-- ========================================

Alter Table dbo.DIAGNOSIS_DIM
Add 
	CCS_CATEGORY_CD VARCHAR(20) Null
	,CCS_CATEGORY_DESC VARCHAR(100) Null
	,CCS_SUBCATEGORY_CD VARCHAR(20) Null
	,CCS_SUBCATEGORY_DESC VARCHAR(100) Null
	,STOPLOSS_IND CHAR(1) Null
	,DIAG_9_MAP_TO_KEY INTEGER Null
	,DIAG_9_MAP_TO_CD1 VARCHAR(10) Null
	,DIAG_9_MAP_TO_CD2 VARCHAR(10) Null
	,DIAG_9_MAP_TO_CD3 VARCHAR(10) Null
	,DIAG_10_MAP_TO_KEY INTEGER Null
	,DIAG_10_MAP_TO_CD VARCHAR(10) Null
GO

--Alter Table dbo.DIAGNOSIS_DIM
--Add 
--	DIAG_9_MAP_TO_KEY INTEGER Null
--	,DIAG_9_MAP_TO_CD1 VARCHAR(10) Null
--	,DIAG_9_MAP_TO_CD2 VARCHAR(10) Null
--	,DIAG_9_MAP_TO_CD3 VARCHAR(10) Null
--	,DIAG_10_MAP_TO_KEY INTEGER Null
--	,DIAG_10_MAP_TO_CD VARCHAR(10) Null
--GO

--Alter Table dbo.DIAGNOSIS_DIM
--Add 
--	DIAG_9_CD1 VARCHAR(10) Null
--	,DIAG_9_CD2 VARCHAR(10) Null
--	,DIAG_9_CD3 VARCHAR(10) Null
--	,DIAG_10_CD VARCHAR(10) Null
--GO

--Alter Table dbo.DIAGNOSIS_DIM Drop Column DIAG_VER9_KEY
--Alter Table dbo.DIAGNOSIS_DIM Drop Column DIAG_VER10_KEY
--Alter Table dbo.DIAGNOSIS_DIM Drop Column DIAG_9_CD1
--Alter Table dbo.DIAGNOSIS_DIM Drop Column DIAG_9_CD2
--Alter Table dbo.DIAGNOSIS_DIM Drop Column DIAG_9_CD3
--Alter Table dbo.DIAGNOSIS_DIM Drop Column DIAG_10_CD
--GO

UPDATE dbo.DIAGNOSIS_DIM
SET 
	CCS_CATEGORY_CD = ''
	,CCS_CATEGORY_DESC = ''
	,CCS_SUBCATEGORY_CD = ''
	,CCS_SUBCATEGORY_DESC = ''
	,STOPLOSS_IND = 'N'
	,DIAG_9_MAP_TO_KEY = 0
	,DIAG_9_MAP_TO_CD1 = ''
	,DIAG_9_MAP_TO_CD2 = ''
	,DIAG_9_MAP_TO_CD3 = ''
	,DIAG_10_MAP_TO_KEY = 0
	,DIAG_10_MAP_TO_CD = ''
GO

ALTER TABLE dbo.DIAGNOSIS_DIM
ALTER COLUMN DIAG_9_MAP_TO_KEY integer not null
GO

ALTER TABLE dbo.DIAGNOSIS_DIM
ALTER COLUMN DIAG_10_MAP_TO_KEY integer not null
GO

--ALTER TABLE dbo.DIAGNOSIS_DIM DROP CONSTRAINT  DIAGDIM_DIAG_VER9_FK
--ALTER TABLE dbo.DIAGNOSIS_DIM DROP CONSTRAINT  DIAGDIM_DIAG_VER10_FK

ALTER TABLE dbo.DIAGNOSIS_DIM
	ADD CONSTRAINT  DIAGDIM_DIAG_VER9_FK FOREIGN KEY (DIAG_9_MAP_TO_KEY) REFERENCES dbo.DIAGNOSIS_DIM(DIAG_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE dbo.DIAGNOSIS_DIM
	ADD CONSTRAINT  DIAGDIM_DIAG_VER10_FK FOREIGN KEY (DIAG_10_MAP_TO_KEY) REFERENCES dbo.DIAGNOSIS_DIM(DIAG_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

UPDATE dbo.DIAGNOSIS_DIM
SET DIAG_9_MAP_TO_KEY = DIAG_KEY
WHERE DIAG_TYPE_IND = '9'
GO

UPDATE dbo.DIAGNOSIS_DIM
SET DIAG_10_MAP_TO_KEY = DIAG_KEY
WHERE DIAG_TYPE_IND = '0'
GO

UPDATE dbo.DIAGNOSIS_DIM
SET STOPLOSS_IND = 'Y'
WHERE 
	DIAG_TYPE_IND = '9'
	AND SUBSTRING(DIAG_CD,1,3) IN ('038', '042', '070', '140', '141', '142', '143', '144', 
            '145', '146', '147', '148', '149', '150', '151', '152', '153', '154', '155', '156', '157', '158', 
            '159', '160', '161', '162', '163', '164', '165', '170', '171', '172', '173', '174', '175', '176', 
            '179', '180', '181', '182', '183', '184', '185', '186', '187', '188', '189', '190', '191', '192', 
            '193', '194', '195', '196', '197', '198', '199', '200', '201', '202', '203', '204', '205', '206', 
            '207', '208', '230', '231', '232', '233', '234', '235', '239', '282', '284', '286', '270', '271', 
            '272', '273', '274', '275', '276', '277', '278', '279', '290', '291', '292', '293', '294', '295', 
            '296', '297', '298', '299', '300', '316', '330', '340', '341', '342', '343', '344', '345', '348', 
            '349', '357', '358', '359', '401', '402', '403', '404', '405', '410', '411', '412', '413', '414', 
            '415', '416', '417', '421', '424', '425', '427', '428', '430', '431', '432', '433', '434', '435', 
            '436', '437', '438', '440', '441', '442', '443', '444', '446', '447', '448', '490', '491', '492', 
            '493', '494', '495', '496', '515', '518', '570', '571', '572', '584', '585', '586', '641', '642', 
            '643', '644', '645', '646', '647', '648', '651', '652', '653', '654', '655', '656', '657', '658', 
            '659', '660', '661', '662', '663', '664', '665', '666', '667', '668', '669', '670', '711', '721', 
            '730', '740', '741', '742', '743', '744', '745', '746', '747', '748', '749', '750', '751', '752', 
            '753', '754', '755', '756', '757', '758', '759', '764', '765', '766', '767', '768', '769', '770', 
            '800', '801', '802', '803', '804', '806', '819', '828', '850', '851', '852', '853', '854', '869', 
            '885', '886', '887', '895', '896', '897', '940', '941', '942', '943', '944', '945', '946', '947', 
            '948', '949', '952', '996', 'V23', 'V42', 'V56','93B','93C')
GO

-- Adding New Diagnosis Line Detail level Dim table
-- ================================================

--IF OBJECT_ID('dbo.DIAGNOSIS_DETAIL_DIM', 'U') IS NOT NULL
--DROP TABLE dbo.DIAGNOSIS_DETAIL_DIM
--GO

--CREATE TABLE dbo.DIAGNOSIS_DETAIL_DIM
--(
--    DIAG_DET_KEY      bigint          NOT NULL,
--    DIAG_TYPE_CD      varchar(10)     NOT NULL,
--    DIAG_TYPE_DESC    varchar(100)    NOT NULL,
--    DIAG1_CD          varchar(20)     NOT NULL,
--    DIAG1_DESC        varchar(100)    NULL,
--    DIAG2_CD          varchar(20)     NULL,
--    DIAG2_DESC        varchar(100)    NULL,
--    DIAG3_CD          varchar(20)     NULL,
--    DIAG3_DESC        varchar(100)    NULL,
--    DIAG4_CD          varchar(20)     NULL,
--    DIAG4_DESC        varchar(100)    NULL,
--    DIAG5_CD          varchar(20)     NULL,
--    DIAG5_DESC        varchar(100)    NULL,
--    DIAG6_CD          varchar(20)     NULL,
--    DIAG6_DESC        varchar(100)    NULL,
--    DIAG7_CD          varchar(20)     NULL,
--    DIAG7_DESC        varchar(100)    NULL,
--    DIAG8_CD          varchar(20)     NULL,
--    DIAG8_DESC        varchar(100)    NULL,
--    DIAG_CONCAT_CD    varchar(500)    NOT NULL,
--    INS_AUDIT_KEY     int             NOT NULL,
--    UPD_AUDIT_KEY     int             NOT NULL,
--    CONSTRAINT PK_DIAGNOSIS_DETAIL_DIM PRIMARY KEY NONCLUSTERED (DIAG_DET_KEY)
--)
--GO


---- Add new key to CLAIM_FACT
--ALTER TABLE dbo.CLAIM_FACT
--ADD DIAG_DET_KEY bigint Null
--GO

--UPDATE dbo.CLAIM_FACT
--SET DIAG_DET_KEY = 0
--GO



/*
Testing:

Select *
From HPXR.dbo.DIAGNOSIS_DIM AS DD

-- Testing stoploss indicator
Select *
From HPXR.dbo.DIAGNOSIS_DIM AS DD
Where STOPLOSS_IND = 'Y'

-- SQL override for LKP
Select 
	CCSM.ICD_CODE AS ICD_CODE
	,CCSM.MAP_TYPE_CODE AS MAP_TYPE_CODE
	,CCSM.MAP_TYPE_NAME AS MAP_TYPE_NAME
	,CCSM.CCS_CATEGORY_Code AS CCS_CATEGORY_CODE
	,CCSM.CCS_CATEGORY_Name AS CCS_CATEGORY_NAME
	,CCSC.CCS_SUMMARY_CATEGORY_Code AS CCS_SUMMARY_CATEGORY_CODE
	,CCSC.CCS_SUMMARY_CATEGORY_Name AS CCS_SUMMARY_CATEGORY_NAME
From 
	mdm.vwCCS_MAP AS CCSM
	Inner Join mdm.vwCCS_CATEGORY AS CCSC
		ON CCSM.CCS_CATEGORY_Code = CCSC.Code

-- SQL override for LKP_MDS_AUA_MAP
SELECT 
	RTRIM(vwAUA_MAP.[Name]) as ICD_NAME
	, RTRIM(vwAUA_MAP.[Code]) as ICD_CODE
	, RTRIM(vwAUA_MAP.MAP_TYPE_Name) as MAP_TYPE_Name
	, RTRIM(vwAUA_MAP.MAP_TYPE_ID) as MAP_TYPE_ID
	, vwAUA_MAP.MAP_TO_COUNT as MAP_TO_COUNT
	, RTRIM(vwAUA_MAP.AUA_MAP_TO_CODE_1) as AUA_MAP_TO_CODE_1
	, vwAUA_MAP.AUA_MAP_TO_CODE_2 as AUA_MAP_TO_CODE_2
	, vwAUA_MAP.AUA_MAP_TO_CODE_3 as AUA_MAP_TO_CODE_3
	, RTRIM(vwAUA_MAP.MAP_TYPE_Code) as MAP_TYPE_Code 
FROM mdm.vwAUA_MAP AS vwAUA_MAP


-- SQL Override for LKP_DIAGNOSIS_DIM_ICD9_STOPLOSS
Select 
	DD.DIAG_KEY AS DIAG_KEY
	,DD.DIAG_CD AS DIAG_CD
	,DD.DIAG_TYPE_IND AS DIAG_TYPE_IND
	,'Y' AS STOPLOSS_IND
From 
	HPXR.dbo.DIAGNOSIS_DIM AS DD
Where 
	DD.DIAG_TYPE_IND = '9'
	AND SUBSTRING(DD.DIAG_CD,1,3) IN ('038', '042', '070', '140', '141', '142', '143', '144', 
            '145', '146', '147', '148', '149', '150', '151', '152', '153', '154', '155', '156', '157', '158', 
            '159', '160', '161', '162', '163', '164', '165', '170', '171', '172', '173', '174', '175', '176', 
            '179', '180', '181', '182', '183', '184', '185', '186', '187', '188', '189', '190', '191', '192', 
            '193', '194', '195', '196', '197', '198', '199', '200', '201', '202', '203', '204', '205', '206', 
            '207', '208', '230', '231', '232', '233', '234', '235', '239', '282', '284', '286', '270', '271', 
            '272', '273', '274', '275', '276', '277', '278', '279', '290', '291', '292', '293', '294', '295', 
            '296', '297', '298', '299', '300', '316', '330', '340', '341', '342', '343', '344', '345', '348', 
            '349', '357', '358', '359', '401', '402', '403', '404', '405', '410', '411', '412', '413', '414', 
            '415', '416', '417', '421', '424', '425', '427', '428', '430', '431', '432', '433', '434', '435', 
            '436', '437', '438', '440', '441', '442', '443', '444', '446', '447', '448', '490', '491', '492', 
            '493', '494', '495', '496', '515', '518', '570', '571', '572', '584', '585', '586', '641', '642', 
            '643', '644', '645', '646', '647', '648', '651', '652', '653', '654', '655', '656', '657', '658', 
            '659', '660', '661', '662', '663', '664', '665', '666', '667', '668', '669', '670', '711', '721', 
            '730', '740', '741', '742', '743', '744', '745', '746', '747', '748', '749', '750', '751', '752', 
            '753', '754', '755', '756', '757', '758', '759', '764', '765', '766', '767', '768', '769', '770', 
            '800', '801', '802', '803', '804', '806', '819', '828', '850', '851', '852', '853', '854', '869', 
            '885', '886', '887', '895', '896', '897', '940', '941', '942', '943', '944', '945', '946', '947', 
            '948', '949', '952', '996', 'V23', 'V42', 'V56','93B','93C')


-- Setting DIAG_9_MAP_TO_KEY For ICD10 Codes
UPDATE ICD10
SET DIAG_9_MAP_TO_KEY = ICD9.DIAG_KEY
FROM dbo.DIAGNOSIS_DIM AS ICD10 INNER JOIN dbo.DIAGNOSIS_DIM AS ICD9 ON ICD10.DIAG_9_MAP_TO_CD1 = ICD9.DIAG_CD 
WHERE ICD10.DIAG_TYPE_IND = '0' AND ICD9.DIAG_TYPE_IND = '9'
GO

-- Setting DIAG_10_MAP_TO_KEY For ICD9 Codes
UPDATE ICD9
SET DIAG_10_MAP_TO_KEY = ICD10.DIAG_KEY
FROM dbo.DIAGNOSIS_DIM AS ICD9 INNER JOIN dbo.DIAGNOSIS_DIM AS ICD10 ON ICD9.DIAG_10_MAP_TO_CD = ICD10.DIAG_CD 
WHERE ICD9.DIAG_TYPE_IND = '9' AND ICD10.DIAG_TYPE_IND = '0'
GO

 

*/
