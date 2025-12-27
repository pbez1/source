USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[MEASURE_REF_QIM]    Script Date: 11/29/2016 1:41:28 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [stage].[MEASURE_REF_QIM](
	[MEASUREYEAR] [int] NULL,
	[MEASURECATEGORY] [varchar](255) NULL,
	[MEASURECATEGORYDESC] [nvarchar](255) NULL,
	[MEASURE] [varchar](100) NULL,
	[MEASURETYPE] [varchar](20) NULL,
	[ASCDESCFLAG] [varchar](1) NULL,
	[INTERNALTARGET] [float] NULL,
	[MCAIDTARGET] [float] NULL,
	[MEASURESOURCE] [varchar](50) NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

--Insert Records

--2014
-- AMB
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'AMB'
	,'Ambulatory Care - Emergency Department Utilization'
	,'General Measure Data'
	,'Admin'
	,'D'
	,null
	,.416
	,'QIM - Central Oregon CCO')

-- AMB
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'AMB'
	,'Ambulatory Care - Emergency Department Utilization'
	,'General Measure Data'
	,'Admin'
	,'D'
	,null
	,.417
	,'QIM - Gorge CCO')


-- AWC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'AWC'
	,'Adolescent Well Care Visits'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.306
	,'QIM - Central Oregon CCO')

-- AWC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'AWC'
	,'Adolescent Well Care Visits'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.352
	,'QIM - Gorge CCO')


-- CIS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'CIS'
	,'Childhood Immunization Status'
	,'Combo 2'
	,'Admin'
	,'A'
	,null
	,null
	,'QIM - Central Oregon CCO')

-- CIS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'CIS'
	,'Childhood Immunization Status'
	,'Combo 2'
	,'Admin'
	,'A'
	,null
	,null
	,'QIM - Gorge CCO')


-- COL
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'COL'
	,'Colorectal Cancer Screening'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.470
	,'QIM - Central Oregon CCO')

-- COL
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'COL'
	,'Colorectal Cancer Screening'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.470
	,'QIM - Gorge CCO')


-- DSC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'DSC'
	,'Dental Sealants on Permanent Molars for Children'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.077
	,'QIM - Central Oregon CCO')

-- DSC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'DSC'
	,'Dental Sealants on Permanent Molars for Children'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.086
	,'QIM - Gorge CCO')


-- DVS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'DVS'
	,'Developmental Screening in the First Three Years of Life'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.500
	,'QIM - Central Oregon CCO')

-- DVS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'DVS'
	,'Developmental Screening in the First Three Years of Life'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.426
	,'QIM - Gorge CCO')


-- ECU
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'ECU'
	,'Effective Contraceptive Use'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.380
	,'QIM - Central Oregon CCO')

-- ECU
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'ECU'
	,'Effective Contraceptive Use'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.376
	,'QIM - Gorge CCO')


-- FUH
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'FUH'
	,'Follow-Up after Hospitalization for Mental Illness'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.700
	,'QIM - Central Oregon CCO')

-- FUH
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'FUH'
	,'Follow-Up after Hospitalization for Mental Illness'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.700
	,'QIM - Gorge CCO')


-- PPC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'PPC'
	,'Timeliness of Prenatal Care'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.852
	,'QIM - Central Oregon CCO')

-- PPC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'PPC'
	,'Timeliness of Prenatal Care'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.900
	,'QIM - Gorge CCO')


-- SBT
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'SBT'
	,'Alcohol and Drug Misuse (SBIRT)'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.081
	,'QIM - Central Oregon CCO')

-- SBT
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2014
	,'SBT'
	,'Alcohol and Drug Misuse (SBIRT)'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.120
	,'QIM - Gorge CCO')

--2015

-- AMB
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'AMB'
	,'Ambulatory Care - Emergency Department Utilization'
	,'General Measure Data'
	,'Admin'
	,'D'
	,null
	,.416
	,'QIM - Central Oregon CCO')

-- AMB
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'AMB'
	,'Ambulatory Care - Emergency Department Utilization'
	,'General Measure Data'
	,'Admin'
	,'D'
	,null
	,.417
	,'QIM - Gorge CCO')


-- AWC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'AWC'
	,'Adolescent Well Care Visits'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.306
	,'QIM - Central Oregon CCO')

-- AWC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'AWC'
	,'Adolescent Well Care Visits'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.352
	,'QIM - Gorge CCO')


-- CIS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'CIS'
	,'Childhood Immunization Status'
	,'Combo 2'
	,'Admin'
	,'A'
	,null
	,null
	,'QIM - Central Oregon CCO')

-- CIS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'CIS'
	,'Childhood Immunization Status'
	,'Combo 2'
	,'Admin'
	,'A'
	,null
	,null
	,'QIM - Gorge CCO')


-- COL
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'COL'
	,'Colorectal Cancer Screening'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.470
	,'QIM - Central Oregon CCO')

-- COL
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'COL'
	,'Colorectal Cancer Screening'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.470
	,'QIM - Gorge CCO')


-- DSC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'DSC'
	,'Dental Sealants on Permanent Molars for Children'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.077
	,'QIM - Central Oregon CCO')

-- DSC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'DSC'
	,'Dental Sealants on Permanent Molars for Children'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.086
	,'QIM - Gorge CCO')


-- DVS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'DVS'
	,'Developmental Screening in the First Three Years of Life'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.500
	,'QIM - Central Oregon CCO')

-- DVS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'DVS'
	,'Developmental Screening in the First Three Years of Life'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.426
	,'QIM - Gorge CCO')


-- ECU
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'ECU'
	,'Effective Contraceptive Use'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.380
	,'QIM - Central Oregon CCO')

-- ECU
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'ECU'
	,'Effective Contraceptive Use'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.376
	,'QIM - Gorge CCO')


-- FUH
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'FUH'
	,'Follow-Up after Hospitalization for Mental Illness'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.700
	,'QIM - Central Oregon CCO')

-- FUH
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'FUH'
	,'Follow-Up after Hospitalization for Mental Illness'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.700
	,'QIM - Gorge CCO')


-- PPC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'PPC'
	,'Timeliness of Prenatal Care'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.852
	,'QIM - Central Oregon CCO')

-- PPC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'PPC'
	,'Timeliness of Prenatal Care'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.900
	,'QIM - Gorge CCO')


-- SBT
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'SBT'
	,'Alcohol and Drug Misuse (SBIRT)'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.081
	,'QIM - Central Oregon CCO')

-- SBT
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2015
	,'SBT'
	,'Alcohol and Drug Misuse (SBIRT)'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.120
	,'QIM - Gorge CCO')


--2016
-- AMB
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'AMB'
	,'Ambulatory Care - Emergency Department Utilization'
	,'General Measure Data'
	,'Admin'
	,'D'
	,null
	,.398
	,'QIM - Central Oregon CCO')

-- AMB
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'AMB'
	,'Ambulatory Care - Emergency Department Utilization'
	,'General Measure Data'
	,'Admin'
	,'D'
	,null
	,.398
	,'QIM - Gorge CCO')


-- AWC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'AWC'
	,'Adolescent Well Care Visits'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.346
	,'QIM - Central Oregon CCO')

-- AWC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'AWC'
	,'Adolescent Well Care Visits'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.399
	,'QIM - Gorge CCO')


-- CIS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'CIS'
	,'Childhood Immunization Status'
	,'Combo 2'
	,'Admin'
	,'A'
	,null
	,.665
	,'QIM - Central Oregon CCO')

-- CIS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'CIS'
	,'Childhood Immunization Status'
	,'Combo 2'
	,'Admin'
	,'A'
	,null
	,.810
	,'QIM - Gorge CCO')


-- COL
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'COL'
	,'Colorectal Cancer Screening'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.470
	,'QIM - Central Oregon CCO')

-- COL
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'COL'
	,'Colorectal Cancer Screening'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.470
	,'QIM - Gorge CCO')


-- DSC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'DSC'
	,'Dental Sealants on Permanent Molars for Children'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.143
	,'QIM - Central Oregon CCO')

-- DSC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'DSC'
	,'Dental Sealants on Permanent Molars for Children'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.156
	,'QIM - Gorge CCO')


-- DVS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'DVS'
	,'Developmental Screening in the First Three Years of Life'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.500
	,'QIM - Central Oregon CCO')

-- DVS
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'DVS'
	,'Developmental Screening in the First Three Years of Life'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.500
	,'QIM - Gorge CCO')


-- ECU
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'ECU'
	,'Effective Contraceptive Use'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.447
	,'QIM - Central Oregon CCO')

-- ECU
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'ECU'
	,'Effective Contraceptive Use'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.433
	,'QIM - Gorge CCO')


-- FUH
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'FUH'
	,'Follow-Up after Hospitalization for Mental Illness'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.799
	,'QIM - Central Oregon CCO')

-- FUH
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'FUH'
	,'Follow-Up after Hospitalization for Mental Illness'
	,'General Measure Data'
	,'Admin'
	,'A'
	,null
	,.799
	,'QIM - Gorge CCO')


-- PPC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'PPC'
	,'Timeliness of Prenatal Care'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.926
	,'QIM - Central Oregon CCO')

-- PPC
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'PPC'
	,'Timeliness of Prenatal Care'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.930
	,'QIM - Gorge CCO')


-- SBT
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'SBT'
	,'Alcohol and Drug Misuse (SBIRT)'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.111
	,'QIM - Central Oregon CCO')

-- SBT
insert into [stage].[MEASURE_REF_QIM]
	(MEASUREYEAR
	,MEASURECATEGORY
	,MEASURECATEGORYDESC
	,MEASURE
	,MEASURETYPE
	,ASCDESCFLAG
	,INTERNALTARGET
	,MCAIDTARGET
	,MEASURESOURCE)
values
	(2016
	,'SBT'
	,'Alcohol and Drug Misuse (SBIRT)'
	,'General Measure Data'
	,'Admin'  -- Hybrid
	,'A'
	,null
	,.120
	,'QIM - Gorge CCO')
