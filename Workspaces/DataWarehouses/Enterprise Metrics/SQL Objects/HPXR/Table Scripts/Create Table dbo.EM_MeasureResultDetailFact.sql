USE [HPXR]
GO

/****** Object:  Table [dbo].[EM_MeasureResultDetailFact]    Script Date: 9/4/2012 3:02:08 PM ******/
if object_id('[dbo].[EM_MeasureResultDetailFact]') is not null
	DROP TABLE [dbo].[EM_MeasureResultDetailFact]
GO

/****** Object:  Table [dbo].[EM_MeasureResultDetailFactFact]    Script Date: 9/4/2012 3:02:08 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EM_MeasureResultDetailFact](
	[MeasureResultDetailKey] [bigint] IDENTITY(1,1) NOT NULL,
	[MeasureResultKey] bigint NOT NULL,
	[MeasureResultDetailSrcKey] [bigint]NOT NULL,
	[MeasureDefinitionKey] [bigint] NULL,
	[MetricDefinitionKey] [bigint] NULL,
	[IndexDefinitionKey] [bigint] NULL,
	[SpanKey] [int] NULL,
	
	[NumeratorValue] [decimal](18, 5) NULL,
	[DenominatorValue] [decimal](18, 5) NULL,

	[MeasureResultAttributesKey1] bigint NULL,
	[MeasureResultAttributesKey2] bigint NULL,
	[MeasureResultAttributesKey3] bigint NULL,
	[MeasureResultAttributesKey4] bigint NULL,
	[MeasureResultAttributesKey5] bigint NULL,
	[MeasureResultAttributesKey6] bigint NULL,
	[MeasureResultAttributesKey7] bigint NULL,
	[MeasureResultAttributesKey8] bigint NULL,
	[MeasureResultAttributesKey9] bigint NULL,
	[MeasureResultAttributesKey10] bigint NULL,
	[MeasureResultAttributesKey11] bigint NULL,
	[MeasureResultAttributesKey12] bigint NULL,
	[MeasureResultAttributesKey13] bigint NULL,
	[MeasureResultAttributesKey14] bigint NULL,
	[MeasureResultAttributesKey15] bigint NULL,
	[MeasureResultAttributesKey16] bigint NULL,
	[MeasureResultAttributesKey17] bigint NULL,
	[MeasureResultAttributesKey18] bigint NULL,
	[MeasureResultAttributesKey19] bigint NULL,
	[MeasureResultAttributesKey20] bigint NULL,

	

	[PeriodDateStartKey] [int] NOT NULL,
	[PeriodTimeStartKey] [int] NULL,
	[PeriodDateEndKey] [int] NOT NULL,
	[PeriodTimeEndKey] [int] NULL,
	[InsertDateTime] [datetime] NULL,
	[UpdateDateTime] [datetime] NULL,
	[Comments] [varchar](max) NULL,
	[Deleted] [tinyint] NULL
	
 CONSTRAINT [PK_EM_MeasureResultDetailFact] PRIMARY KEY CLUSTERED 
(
	[MeasureResultDetailKey] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

