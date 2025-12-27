USE [HPXR_STAGE]
GO

/****** Object:  Table stage.BEN_COV_STAGE    Script Date: 8/7/2019 1:38:23 PM ******/
DROP TABLE IF EXISTS stage.BEN_COV_STAGE
GO

/****** Object:  Table stage.BEN_COV_STAGE    Script Date: 8/7/2019 1:38:23 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE stage.BEN_COV_STAGE
(
	GRP_ID	varchar(20) null,
	PROD_ID varchar(20) null,
	CLASS_ID	varchar(20) null,
	CLASS_PLAN_ID varchar(20) null,
	PROD_CAT_CD varchar(1) null,
	YEAR_MONTH int,

	[MED_BEN_IND] [char](1) NULL,
	[RX_BEN_IND] [char](1) NULL,
	[VIS_BEN_IND] [char](1) NULL,
	[VIS_EXAM_ONLY_BEN_IND] [char](1) NULL,
	[DEN_BEN_IND] [char](1) NULL,
	[DEN_PREV_ONLY_BEN_IND] [char](1) NULL,
	[ORTHOD_BEN_IND] [char](1) NULL,
	[ADTL_ACCID_BEN_IND] [char](1) NULL,
	[CHIRO_BEN_IND] [char](1) NULL,
	[ALT_CARE_BEN_IND] [char](1) NULL,
	[PED_DEN_BEN_IND] [char](1) NULL,
	[PED_VIS_BEN_IND] [char](1) NULL,
	[RX_PART_B_ONLY_BEN_IND] [char](1) NULL,
	
)

GO



 DROP TABLE IF EXISTS stage.GROUP_HIST_STAGE
 GO

CREATE TABLE stage.GROUP_HIST_STAGE(
    
    GRP_ID	varchar(20) NULL,
	SUBGRP_ID	varchar(20) NULL,
	MCARE_CONT	varchar(20) NULL,
	YEAR_MONTH int,
	GRP_SIZE_CD          varchar(2)      NULL,
	GRP_CONTIN_CD		varchar(1)      NULL,	
    DEN_SELF_FUND_IND    char(1)         NULL,
	DEN_ONLY_IND			  char(1)	NULL,

)
go


select *
from FACETS.dbo.CMC_GRGR_GROUP