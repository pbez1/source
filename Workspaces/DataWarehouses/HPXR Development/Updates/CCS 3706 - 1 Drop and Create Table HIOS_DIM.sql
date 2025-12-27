USE [HPXR]
GO

/****** Object:  Table [dbo].[HIOS_DIM]    Script Date: 8/11/2014 2:54:42 PM ******/
IF OBJECT_ID('dbo.HIOS_DIM', 'U') IS NOT NULL
	DROP TABLE [dbo].[HIOS_DIM]
GO

/****** Object:  Table [dbo].[HIOS_DIM]    Script Date: 8/11/2014 2:54:42 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[HIOS_DIM](
	[HIOS_KEY] [bigint] NOT NULL,
	[EXCHANGE_ID] [varchar](20) NOT NULL,
	[EXCHANGE_NAME] [varchar](100) NOT NULL,
	[CHANNEL_ID] [varchar](20) NOT NULL,
	[CHANNEL_NAME] [varchar](100) NOT NULL,
	[HIOS_PLAN_ID] [varchar](20) NOT NULL,
	[HIOS_PLAN_NAME] [varchar](100) NOT NULL,
	[NETWORK_ID] [varchar](20) NOT NULL,
	[NETWORK_NAME] [varchar](100) NOT NULL,
	[METAL_CD] [varchar](20) NOT NULL,
	[METAL_DESC] [varchar](100) NOT NULL,
	[PLAN_TYPE_CD] [varchar](20) NOT NULL,
	[PLAN_TYPE_DESC] [varchar](100) NOT NULL,
	[IN_OUT_EXCH_CD] [varchar](20) NOT NULL,
	[IN_OUT_EXCH_DESC] [varchar](100) NOT NULL,
	[SPONSOR_TYPE_CD] [varchar](20) NOT NULL,
	[SPONSOR_TYPE_DESC] [varchar](100) NOT NULL,
	[PROD_ID] [varchar](20) NOT NULL,
	[EFF_DATE] datetime not null,
	[TERM_DATE] datetime not null,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[HIOS_KEY] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


INSERT INTO [HIOS_DIM]
select 
	0,
	'Unknown',
	'Unknown',
	'Unk',
	'Unknown',
	'Unknown',
	'Unknown',
	'Unk',
	'Unknown',
	'U',
	'Unknown',
	'U',
	'Unknown',
	'U',
	'Unknown',
	'U',
	'Unknown',
	'Unk',
	'1/1/1900',
	'12/31/9999',
	0,
	0
GO

