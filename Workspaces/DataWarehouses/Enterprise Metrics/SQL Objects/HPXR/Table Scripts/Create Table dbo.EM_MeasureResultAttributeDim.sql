USE [HPXR]
GO

/****** Object:  Table [dbo].EM_MeasureResultAttributeDim    Script Date: 9/4/2012 3:02:08 PM ******/
if object_id('[dbo].[EM_MeasureResultAttributeDim]') is not null
	DROP TABLE [dbo].EM_MeasureResultAttributeDim
GO

/****** Object:  Table [dbo].[EM_MeasureResultAttributeDim]    Script Date: 9/4/2012 3:02:08 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EM_MeasureResultAttributeDim](
	[MeasureResultAttributesKey] [bigint] IDENTITY(1,1) NOT NULL,
	
	[AttributeName] varchar(255) NULL,	
	[AttributeValue1] varchar(255) NULL,
	[AttributeSourceInfoSourceKey] bigint NULL,	
	[AttributeDataSource] varchar(255) NULL,
	[AttributeSourceTable] varchar(255) NULL,
	[AttributeSourceColumn] varchar(255) NULL,
	

	
 CONSTRAINT [PK_EM_MeasureResultAttributeDim] PRIMARY KEY CLUSTERED 
(
	[MeasureResultAttributesKey] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

INSERT INTO dbo.[EM_MeasureResultAttributeDim]
select 
	'Unknown'
	,'Unknown'
	,NULL
	,'Unknown'
	,'Unknown'
	,'Unknown'
GO
	
	