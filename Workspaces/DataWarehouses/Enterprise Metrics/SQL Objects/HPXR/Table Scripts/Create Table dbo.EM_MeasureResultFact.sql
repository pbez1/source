USE [HPXR]
GO




/****** Object:  Table [dbo].[EM_MeasureResultFact]    Script Date: 9/4/2012 3:03:20 PM ******/
if object_id('[dbo].[EM_MeasureResultFact]') is not null
	DROP TABLE [dbo].[EM_MeasureResultFact]
GO

/****** Object:  Table [dbo].[EM_MeasureResultFact]    Script Date: 9/4/2012 3:03:20 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[EM_MeasureResultFact](
	[MeasureResultKey] [bigint] IDENTITY(1,1) NOT NULL,
	[MeasureResultSrcKey] [bigint] NOT NULL,
	[MeasureDefinitionKey] [bigint] NULL,
	[MetricDefinitionKey] [bigint] NULL,
	[IndexDefinitionKey] [bigint] NULL,
	[SpanKey] [int] NULL,
	[NumeratorValue] [decimal](18, 5) NULL,
	[DenominatorValue] [decimal](18, 5) NULL,
	--[ResultValue] [decimal](18, 5) NULL,
	GoalExceeded [decimal](18, 5) NULL,
	GoalMet [decimal](18, 5) NULL,
	GoalPartiallyMet [decimal](18, 5) NULL,
	GoalRangeMin [decimal](18, 5) NULL,
	GoalRangeMax [decimal](18, 5) NULL,
	[ResultGoalStatus] [smallint] NULL,
	[ResultPercentOfGoal] [decimal](18, 5) NULL,
	[Weight] [decimal](18, 2) NULL,
	[PeriodDateStartKey] [int] NOT NULL,
	[PeriodTimeStartKey] [int] NULL,
	[PeriodDateEndKey] [int] NOT NULL,
	[PeriodTimeEndKey] [int] NULL,
	[InsertDateTime] [datetime] NULL,
	[UpdateDateTime] [datetime] NULL,
	Deleted TinyInt NULL
 CONSTRAINT [PK_EM_MeasureResultFact] PRIMARY KEY CLUSTERED 
(
	[MeasureResultKey] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO



