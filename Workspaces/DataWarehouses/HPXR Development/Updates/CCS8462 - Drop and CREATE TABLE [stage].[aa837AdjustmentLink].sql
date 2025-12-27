USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[aa837DCODataAdjustmentLink]    Script Date: 1/24/2019 11:13:54 AM ******/
DROP TABLE [stage].[aa837DCODataAdjustmentLink]
GO

/****** Object:  Table [stage].[aa837DCODataAdjustmentLink]    Script Date: 1/24/2019 11:13:54 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[aa837DCODataAdjustmentLink](
	[aa837DCODataAdjustmentLinkSysId] [bigint] IDENTITY(1,1) NOT NULL,
	[DCOSrc] [varchar](3) NULL,
	[ClaimId] [varchar](38) NULL,
	[PayorSequenceNum] [bigint] NULL,
	[AdjustmentNum] [varchar](2) NULL,
	[SrcClaimId] [varchar](38) NOT NULL,
	[AdjustedClaimId] [varchar](38) NULL,
	[HPXR_STAGE_ClaimId] [varchar](38) NULL,
	[HPXR_STAGE_PayorSequenceNum] [bigint] NULL,
	[HPXR_STAGE_AdjustmentNum] [varchar](2) NULL,
	[ADJ_837_MATCH_DIRECT_IND] [varchar](1) NULL,
	[ADJ_837_MATCH_CALC_IND] [varchar](1) NULL,
	[ADJ_HPXR_MATCH_CALC_IND] [varchar](1) NULL,
	[ADJ_HPXR_MATCH_MANUAL_IND] [varchar](1) NULL,
	[FrequencyCode] [varchar](1) NULL,
	[CREATE_DATE] [datetime] NULL,
	[MATCH_DATE] [datetime] NULL,
 CONSTRAINT [PK_aa837DCODataAdjustmentLink] PRIMARY KEY CLUSTERED 
(
	[aa837DCODataAdjustmentLinkSysId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

