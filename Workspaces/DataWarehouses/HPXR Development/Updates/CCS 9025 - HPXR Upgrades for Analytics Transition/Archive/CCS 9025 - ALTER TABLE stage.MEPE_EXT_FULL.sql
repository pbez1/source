use HPXR_STAGE
GO

ALTER TABLE stage.MEPE_EXT_FULL
	ADD [GRP_SIZE_CD] [varchar](2) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[DEN_ONLY_IND] [char](1) NULL



ALTER TABLE stage.CDC_MEPE_EXT
	ADD [GRP_SIZE_CD] [varchar](2) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[DEN_ONLY_IND] [char](1) NULL

ALTER TABLE stage.[MEMBER_MONTH_FACT_PRELOAD]
	ADD [GRP_SIZE_CD] [varchar](2) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[DEN_ONLY_IND] [char](1) NULL

ALTER TABLE stage.[MEMBER_MONTH_FACT_ORPHAN]
	ADD [GRP_SIZE_CD] [varchar](2) NULL,
	[GRP_CONTIN_CD] [varchar](1) NULL,
	[DEN_SELF_FUND_IND] [char](1) NULL,
	[DEN_ONLY_IND] [char](1) NULL


ALTER TABLE stage.CDC_MEPE_EXT
	ADD [MED_BEN_IND] char(1) NULL
	,[RX_BEN_IND] char(1) NULL
	,[RX_PART_B_ONLY_BEN_IND] char(1) NULL
	,[VIS_BEN_IND] char(1) NULL
	,[VIS_EXAM_ONLY_BEN_IND] char(1) NULL
	,[PED_VIS_BEN_IND] char(1) NULL
	,[DEN_BEN_IND] char(1) NULL
	,[PED_DEN_BEN_IND] char(1) NULL
	,[PREV_ONLY_DEN_BEN] char(1) NULL
	,[ORTHOD_BEN_IND] char(1) NULL
	,[ADTL_ACCID_BEN_IND] char(1) NULL
	,[CHIRO_BEN_IND] char(1) NULL
	,[ALT_CARE_BEN_IND] char(1) NULL


ALTER TABLE stage.MEPE_EXT_FULL
	ADD [MED_BEN_IND] char(1) NULL
	,[RX_BEN_IND] char(1) NULL
	,[RX_PART_B_ONLY_BEN_IND] char(1) NULL
	,[VIS_BEN_IND] char(1) NULL
	,[VIS_EXAM_ONLY_BEN_IND] char(1) NULL
	,[PED_VIS_BEN_IND] char(1) NULL
	,[DEN_BEN_IND] char(1) NULL
	,[PED_DEN_BEN_IND] char(1) NULL
	,[PREV_ONLY_DEN_BEN] char(1) NULL
	,[ORTHOD_BEN_IND] char(1) NULL
	,[ADTL_ACCID_BEN_IND] char(1) NULL
	,[CHIRO_BEN_IND] char(1) NULL
	,[ALT_CARE_BEN_IND] char(1) NULL

ALTER TABLE stage.[MEMBER_MONTH_FACT_PRELOAD]
	ADD [MED_BEN_IND] char(1) NULL
	,[RX_BEN_IND] char(1) NULL
	,[RX_PART_B_ONLY_BEN_IND] char(1) NULL
	,[VIS_BEN_IND] char(1) NULL
	,[VIS_EXAM_ONLY_BEN_IND] char(1) NULL
	,[PED_VIS_BEN_IND] char(1) NULL
	,[DEN_BEN_IND] char(1) NULL
	,[PED_DEN_BEN_IND] char(1) NULL
	,[PREV_ONLY_DEN_BEN] char(1) NULL
	,[ORTHOD_BEN_IND] char(1) NULL
	,[ADTL_ACCID_BEN_IND] char(1) NULL
	,[CHIRO_BEN_IND] char(1) NULL
	,[ALT_CARE_BEN_IND] char(1) NULL

ALTER TABLE stage.[MEMBER_MONTH_FACT_ORPHAN]
	ADD [MED_BEN_IND] char(1) NULL
	,[RX_BEN_IND] char(1) NULL
	,[RX_PART_B_ONLY_BEN_IND] char(1) NULL
	,[VIS_BEN_IND] char(1) NULL
	,[VIS_EXAM_ONLY_BEN_IND] char(1) NULL
	,[PED_VIS_BEN_IND] char(1) NULL
	,[DEN_BEN_IND] char(1) NULL
	,[PED_DEN_BEN_IND] char(1) NULL
	,[PREV_ONLY_DEN_BEN] char(1) NULL
	,[ORTHOD_BEN_IND] char(1) NULL
	,[ADTL_ACCID_BEN_IND] char(1) NULL
	,[CHIRO_BEN_IND] char(1) NULL
	,[ALT_CARE_BEN_IND] char(1) NULL

ALTER TABLE stage.CDC_MEPE_EXT
	ADD	
	--[SBAD_TYPE] [char](1) NULL,
	--[PHYSICAL_ADDRESS1] [varchar](64) NULL,
	--[PHYSICAL_ADDRESS2] [varchar](64) NULL,
	--[PHYSICAL_CITY] [varchar](64) NULL,
	--[PHYSICAL_STATE] [char](2) NULL,
	--[PHYSICAL_COUNTY_FIPS] [char](5) NULL,
	--[PHYSICAL_COUNTY_NAME] [varchar](25) NULL,
	--[PHYSICAL_ZIP5] [char](7) NULL,
	--[PHYSICAL_PLUS4] [char](4) NULL,
	--[PHYSICAL_ADDY_EFF_DT] [datetime] NULL,
	--[PHYSICAL_ADDY_TERM_DT] [datetime] NULL,
	--GEO_MATCH_LEVEL [char](15) NULL,
	--LATITUDE [float] NULL,
	--LONGITUDE [float] NULL,
	--GEO_MATCH_STATUS [char](8) NULL,
	--[GEO_MATCH_SCORE][decimal](5, 1) NULL
	[UniqueAddressGeoratingAreaId] binary(64)

ALTER TABLE stage.MEPE_EXT_FULL
	ADD	
	--[SBAD_TYPE] [char](1) NULL,
	--[PHYSICAL_ADDRESS1] [varchar](64) NULL,
	--[PHYSICAL_ADDRESS2] [varchar](64) NULL,
	--[PHYSICAL_CITY] [varchar](64) NULL,
	--[PHYSICAL_STATE] [char](2) NULL,
	--[PHYSICAL_COUNTY_FIPS] [char](5) NULL,
	--[PHYSICAL_COUNTY_NAME] [varchar](25) NULL,
	--[PHYSICAL_ZIP5] [char](7) NULL,
	--[PHYSICAL_PLUS4] [char](4) NULL,
	--[PHYSICAL_ADDY_EFF_DT] [datetime] NULL,
	--[PHYSICAL_ADDY_TERM_DT] [datetime] NULL,
	--GEO_MATCH_LEVEL [char](15) NULL,
	--LATITUDE [float] NULL,
	--LONGITUDE [float] NULL,
	--GEO_MATCH_STATUS [char](8) NULL,
	--[GEO_MATCH_SCORE][decimal](5, 1) NULL
	[UniqueAddressGeoratingAreaId] binary(64)

ALTER TABLE stage.[MEMBER_MONTH_FACT_PRELOAD]
	ADD
		[UniqueAddressGeoratingAreaId] binary(64)

		
ALTER TABLE stage.[MEMBER_MONTH_FACT_ORPHAN]
	ADD
		[UniqueAddressGeoratingAreaId] binary(64)


ALTER TABLE stage.CDC_MEPE_EXT
	ADD	
	ActuarialRisk decimal(6,3)
	,ProspectiveRisk decimal(6,3)
	,DemographicRisk decimal(6,3)

ALTER TABLE stage.MEPE_EXT_FULL
	ADD	
	ActuarialRisk decimal(6,3)
	,ProspectiveRisk decimal(6,3)
	,DemographicRisk decimal(6,3)


ALTER TABLE stage.[MEMBER_MONTH_FACT_PRELOAD]
ADD	
	ActuarialRisk decimal(6,3)
	,ProspectiveRisk decimal(6,3)
	,DemographicRisk decimal(6,3)


ALTER TABLE stage.[MEMBER_MONTH_FACT_ORPHAN]
ADD	
	ActuarialRisk decimal(6,3)
	,ProspectiveRisk decimal(6,3)
	,DemographicRisk decimal(6,3)


ALTER TABLE stage.CDC_MEPE_EXT
	ADD	
	SMOKER_IND char(1)


ALTER TABLE stage.MEPE_EXT_FULL
	ADD	
	SMOKER_IND char(1)
	


ALTER TABLE stage.[MEMBER_MONTH_FACT_PRELOAD]
ADD	
	SMOKER_IND char(1)


ALTER TABLE stage.[MEMBER_MONTH_FACT_ORPHAN]
ADD	
	SMOKER_IND char(1)

ALTER TABLE stage.CDC_MEPE_EXT
	ADD	
	CMS_Rating_Area varchar(4)


ALTER TABLE stage.MEPE_EXT_FULL
	ADD	
	CMS_Rating_Area varchar(4)
	


ALTER TABLE stage.[MEMBER_MONTH_FACT_PRELOAD]
ADD	
	CMS_Rating_Area varchar(4)

ALTER TABLE stage.[MEMBER_MONTH_FACT_ORPHAN]
ADD	
	CMS_Rating_Area varchar(4)


/***********************************************************************************/

ALTER TABLE HPXR.dbo.MEMBER_MONTH_FACT
ADD
	GROUP_HIST_KEY bigint
	,BEN_COV_KEY bigint
	,MEMBER_ADDRESS_KEY bigint
	--Smoker Indicator? Maybe on RATE_AREA_DIM? Maybe a Junk dim?
	,ACTUARIAL_RISK_SCORE decimal(6,3)
	,PROSPECTIVE_RISK_SCORE decimal(6,3)
	,DEMO_RISK_SCORE decimal(6,3)