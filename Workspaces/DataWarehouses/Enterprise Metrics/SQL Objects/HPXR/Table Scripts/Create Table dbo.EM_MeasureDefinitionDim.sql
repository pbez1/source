USE [HPXR]
GO

/****** Object:  Table [dbo].[EM_MeasureDefinitionDim]   Script Date: 9/4/2012 3:03:05 PM ******/
if object_id('[dbo].[EM_MeasureDefinitionDim]') is not null
	DROP TABLE [dbo].[EM_MeasureDefinitionDim]
GO
--exec PR_EM_DropFKIndex
/****** Object:  Table [dbo].[EM_MeasureDefinitionDim]    Script Date: 9/4/2012 3:03:05 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EM_MeasureDefinitionDim](
	MeasureDefinitionKey [bigint] IDENTITY NOT NULL,
	MeasureDefinitionSourceTable varchar(255) NOT NULL,
	MeasureDefinitionSourceKey bigint not null,
	--[MEASURE_ID] [bigint] NULL,
	MeasureName [varchar](255) NULL,
	MeasureShortName [varchar](255) NULL,
	MeasureDescription [varchar](max) NULL,
	DataSource [varchar](255) NULL,
	ResultType [varchar](255) NULL,
	ContainsMeasureDetailData char(1) NULL,
	CreateDateTime [datetime] NULL,
	UpdateDateTime [datetime] NULL,
	SortPriorityAsc [int] NULL,
	UnitType	[varchar](255) NULL
 CONSTRAINT [PK_EM_MeasureDefinitionDim] PRIMARY KEY CLUSTERED 
(
	MeasureDefinitionKey ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


INSERT INTO [EM_MeasureDefinitionDim]
values
(
	''
	,0
	,'No Measure Defined'
	,'No Measure Defined'
	,'No Measure Defined'
	,''
	,''
	,'N'
	,getdate()
	,getdate()
	,0
	,''
)
	