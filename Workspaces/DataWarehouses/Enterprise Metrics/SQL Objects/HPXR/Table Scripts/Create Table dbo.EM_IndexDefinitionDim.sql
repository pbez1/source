USE [HPXR]
GO

/****** Object:  Table [dbo].[EM_IndexDefinitionDim]    Script Date: 9/4/2012 3:02:51 PM ******/
if object_id('[dbo].[EM_IndexDefinitionDim]') is not null
	DROP TABLE [dbo].EM_IndexDefinitionDim
GO

/****** Object:  Table [dbo].[EM_IndexDefinitionDim]    Script Date: 9/4/2012 3:02:51 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EM_IndexDefinitionDim](
	[IndexDefinitionKey] [bigint] IDENTITY NOT NULL,
	[IndexSrcKey] [bigint] NULL,
	[IndexName] [varchar](255) NULL,
	[IndexShortName] [varchar](255) NULL,
	[IndexDescription] [varchar](max) NULL,
	CreateDateTime [datetime] NULL,
	UpdateDateTime [datetime] NULL,
	SortPriorityAsc [int] NULL,
--	InProduction [bit] NULL,
 CONSTRAINT [PK_EM_IndexDefinitionDim] PRIMARY KEY CLUSTERED 
(
	[IndexDefinitionKey] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

INSERT INTO [EM_IndexDefinitionDim]
Values
(
	0
	,'Index Not Defined'
	,'Index Not Defined'
	,'Index Not Defined for Specific Metrics'

	,getdate()
	,getdate()
	,0
--	,1
)


