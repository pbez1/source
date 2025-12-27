USE [HPXR]
GO

/****** Object:  Table [dbo].[BUS_SEG_DIM]    Script Date: 3/24/2014 1:44:59 PM ******/
IF OBJECT_ID (N'BUS_SEG_DIM', N'U') IS NOT NULL 
	DROP TABLE [dbo].[BUS_SEG_DIM]
GO

/****** Object:  Table [dbo].[BUS_SEG_DIM]    Script Date: 3/24/2014 1:44:59 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[BUS_SEG_DIM](
	[BUS_SEG_KEY] [int] NOT NULL,
	[GRP_ID] [varchar](20) NOT NULL,
	[MCARE_CONT] [varchar](4) NULL,
	[PROD_CAT_CD] varchar(100) NOT NULL,
	[YEAR_MONTH] int NOT NULL,
	[EFF_DT] [datetime] NOT NULL,
	[TERM_DT] [datetime] NOT NULL,
	[BUS_SEG_1] [varchar](255) NOT NULL,
	[BUS_SEG_2] [varchar](255) NOT NULL,
	[BUS_SEG_3] [varchar](255) NOT NULL,
	[BUS_SEG_4] [varchar](255) NOT NULL,
	[BUS_SEG_5] [varchar](255) NOT NULL,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
 CONSTRAINT [BUS_SEG_DIM_PK] PRIMARY KEY NONCLUSTERED 
(
	[BUS_SEG_KEY] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


INSERT INTO BUS_SEG_DIM
Values
(
	0
	,''
	,''
	,''
	,'175301'
	,'17530101'
	,'17530101'
	,'Unclassified'
	,'Unclassified'
	,'Unclassified'
	,'Unclassified'
	,'Unclassified'
	,0
	,0
)
GO

