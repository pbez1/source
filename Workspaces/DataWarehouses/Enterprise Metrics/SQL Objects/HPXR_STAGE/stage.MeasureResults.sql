USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[MeasureResults]    Script Date: 11/12/2012 4:37:49 PM ******/
if object_id('stage.MeasureResults') is not null
	DROP TABLE [stage].[MeasureResults]
GO

/****** Object:  Table [stage].[MeasureResults]    Script Date: 11/12/2012 4:37:49 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[MeasureResults](
	[Result_Code] [nvarchar](250) NULL,
	[Result_Numerator_Value] [decimal](33, 5) NULL,
	[Result_Denominator_Value] [decimal](33, 5) NULL,
	[Result_Period_Date_Start] [datetime] NULL,
	[Result_Period_Date_End] [datetime] NULL,
	[Result_Comments] [nvarchar](25) NULL,
	[Result_EnterDateTime] [datetime] NULL,
	[Result_LastChgDateTime] [datetime] NULL,
	[Measure_Code] [nvarchar](250) NULL,
	[Metric_Code] [nvarchar](250) NULL,
	[Goal_Code] [nvarchar](250) NULL,
	[Index_Code] [nvarchar](250) NULL,
	[Metric_Weight] [decimal](36, 2) NULL,
	[Goal_Range_Min] [decimal](33, 5) NULL,
	[Goal_Range_Max] [decimal](33, 5) NULL,
	[Goal_Exceeded] [decimal](33, 5) NULL,
	[Goal_Partially_Met] [decimal](33, 5) NULL,
	[Goal_Met] [decimal](33, 5) NULL,
	[ComparisonOperatorSymbol] [nvarchar](250) NULL,
	[Snapshot_Of_Moment_In_Time_Name] [nvarchar](250) NULL,
	Deleted TinyInt NULL
) ON [PRIMARY]

GO


