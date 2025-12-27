USE HPXR
GO

-- Adding New Fields to DRUG_DIM
ALTER TABLE dbo.DRUG_DIM
ADD 
	[BRAND_GENERIC] [char](1) NULL,
	[AHFS_CD] [varchar](10) NULL,
	[AHFS_DESC] [varchar](100) NULL,
	[GENERIC_CLASS_CD] [varchar](10) NULL,
	[GENERIC_CLASS_DESC] [varchar](100) NULL,
	[USC_CD] [varchar](10) NULL,
	[USC_DESC] [varchar](100) NULL,
	[GENERIC_THERAPY_CD] [varchar](10) NULL,
	[GENERIC_THERAPY_DESC] [varchar](100) NULL,
	[SPECIFIC_THERAPY_CD] [varchar](10) NULL,
	[SPECIFIC_THERAPY_DESC] [varchar](100) NULL,
	[DRUG_STD_UNIT_DESC] [varchar](100) NULL
GO

-- Dropping existing DRUG_DIM Fields
ALTER TABLE dbo.DRUG_DIM
DROP COLUMN DRUG_CLASS
GO


-- Caremark NDC Data Table Schema
-- ==============================
--Column Name	Type	Length
--NDC	Text	11
--drug_name	Text	50
--generic_brand	Text	1
--AHFS_code	Text	6
--AHFS_name	Text	50
--GC3_code	Text	10
--GC3_name	Text	50
--GCN	Text	5
--USC_cd	Text	5
--USC_desc	Text	50
--G_ther_class_cd	Text	10
--G_ther_class_desc	Text	50
--S_ther_class_cd	Text	2
--S_ther_class_desc	Text	50
--drug_st_unit_desc	Text	20

IF OBJECT_ID('stage.CAREMARK_NDC_AHFS') IS NOT NULL
	DROP TABLE stage.CAREMARK_NDC_AHFS
GO
CREATE TABLE stage.CAREMARK_NDC_AHFS
(
--NDC	Text	11
	NDC_CODE varchar(20) NOT NULL
--drug_name	Text	50
	,NDC_DESC varchar(100) NULL
--generic_brand	Text	1
	,BRAND_GENERIC char(1) NULL
--AHFS_code	Text	6
	,AHFS_CD varchar(10) NULL
--AHFS_name	Text	50
	,AHFS_DESC varchar(100) NULL
--GC3_code	Text	10
	,GENERIC_CLASS_CD varchar(10) NULL
--GC3_name	Text	50
	,GENERIC_CLASS_DESC varchar(100) NULL
--GCN	Text	5
	,GENERIC_CLASS varchar(10) NULL
--USC_cd	Text	5
	,USC_CD varchar(10) NULL
--USC_desc	Text	50
	,USC_DESC varchar(100) NULL
--G_ther_class_cd	Text	10
	,GENERIC_THERAPY_CD varchar(10) NULL
--G_ther_class_desc	Text	50
	,GENERIC_THERAPY_DESC varchar(100) NULL
--S_ther_class_cd	Text	2
	,SPECIFIC_THERAPY_CD varchar(10) NULL
--S_ther_class_desc	Text	50
	,SPECIFIC_THERAPY_DESC varchar(100) NULL
--drug_st_unit_desc	Text	20
	,DRUG_STD_UNIT_DESC varchar(100) NULL
	,LOAD_DT datetime NULL
	,CONSTRAINT PK_CAREMARK_NDC_AHFS PRIMARY KEY 
		(
			NDC_CODE
		)
)
GO



-- =============================================

-- Testing: 

--Select * From stage.CAREMARK_NDC_AHFS Where NDC_CODE = '00002064303'
--Select NDC_CODE, Count(*) From stage.CAREMARK_NDC_AHFS Group By NDC_CODE Having Count(*) > 1

--Select * From DRUG_DIM Order By NDC_CODE
