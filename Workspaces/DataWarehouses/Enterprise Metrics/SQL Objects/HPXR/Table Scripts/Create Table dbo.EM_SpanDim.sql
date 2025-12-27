USE [HPXR]
GO

/****** Object:  Table [dbo].[EM_SpanDim]    Script Date: 9/4/2012 3:04:00 PM ******/
if object_id('[dbo].[EM_SpanDim]') is not null
	DROP TABLE [dbo].[EM_SpanDim]
GO

/****** Object:  Table [dbo].[EM_SpanDim]    Script Date: 9/4/2012 3:04:00 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EM_SpanDim](
	[SpanKey] [int] IDENTITY(1,1) NOT NULL,
	[SpanType] [varchar](255) NULL,
	[SpanDescription] [varchar](max) NULL,
 CONSTRAINT [PK_EM_SpanDim] PRIMARY KEY CLUSTERED 
(
	[SpanKey] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


INSERT INTO [dbo].[EM_SpanDim]
select
	'Snapshot'
	,'Snapshot of a moment in time'
UNION
select
	'Day'
	,'One day'
UNION
select
	'Month'
	,'One month from beginning of month to end of month'
UNION
select	
	'Quarter'
	,'One quarter from the beginning of a quarter to the end of the quarter'
UNION
select
	'Year'
	,'On year from the beginning of the year to the end of the year'
UNION
select
	'Other'
	,'A date range that does not match to a day, week, month, quarter or year'
UNION
select
	'Week: Sun-Sat'
	,'A week beginning on Sunday and ending on Saturday'
UNION
select
	'Week: Mon-Sun'
	,'A week beginning on Monday and ending on Sunday'
UNION
select
	'Week: Tues-Mon'
	,'A week beginning on Tuesday and ending on Monday'
UNION
select
	'Week: Wed-Tues'
	,'A week beginning on Wednesday and ending on Tuesday'
UNION
select
	'Week: Thurs-Wed'
	,'A week beginning on Thursday and ending on Wednesday'
UNION
select
	'Week: Fri-Thurs'
	,'A week beginning on Friday and ending on Thursday'
UNION
select
	'Week: Sat-Sun'
	,'A week beginning on Saturday and ending on Sunday'
