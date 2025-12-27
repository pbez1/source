USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[MEPE_BEN_COV_STAGE]    Script Date: 9/25/2019 12:57:51 PM ******/
DROP TABLE HPXR_STAGE.[stage].[MEPE_BEN_COV_STAGE]
GO

/****** Object:  Table [stage].[MEPE_BEN_COV_STAGE]    Script Date: 9/25/2019 12:57:51 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE HPXR_STAGE.[stage].[MEPE_BEN_COV_STAGE](
	[MEME_CK] [int] NULL,
	[GRGR_ID] [varchar](8) NULL,
	[GRGR_CK] [int] NULL,
	[MEPE_EFF_DT] [datetime] NULL,
	[MEPE_TERM_DT] [datetime] NULL,
	[CSPD_CAT] [varchar](10) NULL,
	[CSCS_ID] [varchar](4) NULL,
	[CSPI_ID] [varchar](8) NULL,
	[PDPD_ID] [varchar](8) NULL,
	[MED_BEN_IND] [varchar](1) NULL,
	[RX_BEN_IND] [varchar](1) NULL,
	[RX_PART_B_ONLY_BEN_IND] [varchar](1) NULL,
	[VIS_BEN_IND] [varchar](1) NULL,
	[VIS_EXAM_ONLY_BEN_IND] [varchar](1) NULL,
	[PED_VIS_BEN_IND] [varchar](1) NULL,
	[DEN_BEN_IND] [varchar](1) NULL,
	[PED_DEN_BEN_IND] [varchar](1) NULL,
	[PREV_ONLY_DEN_BEN] [varchar](1) NULL,
	[ORTHOD_BEN_IND] [varchar](1) NULL,
	[ADTL_ACCID_BEN_IND] [varchar](1) NULL,
	[CHIRO_BEN_IND] [varchar](1) NULL,
	[ALT_CARE_BEN_IND] [varchar](1) NULL
) ON [PRIMARY]
GO


CREATE UNIQUE CLUSTERED INDEX MEPE_BEN_COV_STAGE_PK on HPXR_STAGE.stage.MEPE_BEN_COV_STAGE
(
	MEME_CK
	,GRGR_CK
	,CSPD_CAT
	,MEPE_EFF_DT
	,MEPE_TERM_DT
)
GO