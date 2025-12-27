USE [HPXR]
GO

/****** Object:  Table [dbo].[EM_MetricDefinitionDim]    Script Date: 9/4/2012 3:03:32 PM ******/
if object_id('[dbo].[EM_MetricDefinitionDim]') is not null
	DROP TABLE [dbo].[EM_MetricDefinitionDim]
GO

/****** Object:  Table [dbo].[EM_MetricDefinitionDim]    Script Date: 9/4/2012 3:03:32 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EM_MetricDefinitionDim](
	MetricDefinitionKey [bigint] IDENTITY NOT NULL,
	MetricDefinitionSrcKey [bigint] NOT NULL,
	MetricGoalSrcKey [bigint] NOT NULL,
	MetricName [varchar](255) NULL,
	MetricShortName [varchar](255) NULL,
	MetricDescription [varchar](255) NULL,
	GoalComparisonOperatorValue [varchar](5) NULL,
	GoalComparisonOperatorName [varchar](255),
	GoalExceeded [decimal](18, 5) NULL,
	GoalMet [decimal](18, 5) NULL,
	GoalPartiallyMet [decimal](18, 5) NULL,
	MinValue [decimal](18, 5) NULL,
	MaxValue [decimal](18, 5) NULL,
	ValueType [varchar](255) NULL,
	EffectiveDate [datetime] NULL,
	ExpirationDate [datetime] NULL,
	CreateDateTime [datetime] NULL,
	UpdateDateTime [datetime] NULL,
	--InProduction [bit] NULL,
 CONSTRAINT [PK_EM_MetricDefinitionDim] PRIMARY KEY CLUSTERED 
(
	MetricDefinitionKey ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


insert into [EM_MetricDefinitionDim]
values
(
	0
	,0
	,'No Metric Defined'
	,'No Metric Defined'
	,'No Metric Defined'
	,NULL
	,NULL
	,NULL
	,NULL
	,NULL
	,NULL
	,NULL
	,NULL
	,'1/1/1753'
	,'12/31/9999'
	,getdate()
	,getdate()
	--,1
)