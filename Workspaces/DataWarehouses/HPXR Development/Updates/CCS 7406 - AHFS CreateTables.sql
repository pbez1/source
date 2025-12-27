/*    ==Scripting Parameters==

    Source Server Version : SQL Server 2016 (13.0.4001)
    Source Database Engine Edition : Microsoft SQL Server Enterprise Edition
    Source Database Engine Type : Standalone SQL Server

    Target Server Version : SQL Server 2016
    Target Database Engine Edition : Microsoft SQL Server Enterprise Edition
    Target Database Engine Type : Standalone SQL Server
*/

USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[ahfdesc]    Script Date: 10/16/2017 1:30:11 PM ******/
DROP TABLE IF EXISTS [stage].[ahfdesc]
GO

/****** Object:  Table [stage].[ahfdesc]    Script Date: 10/16/2017 1:30:11 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[ahfdesc](
	[AHFS_Code] [nvarchar](10) NOT NULL,
	[Transaction_Code] [nvarchar](1) NULL,
	[AHFS_Level_Code] [nvarchar](2) NULL,
	[AHFS_DEscription] [nvarchar](80) NULL,
	[Reserve] [nvarchar](51) NULL,
PRIMARY KEY CLUSTERED 
(
	[AHFS_Code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

DROP TABLE IF EXISTS [stage].[ahfdrug]
GO

/****** Object:  Table [stage].[ahfdrug]    Script Date: 10/16/2017 1:31:10 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[ahfdrug](
	
	[Drug_Id] [nvarchar](20) NOT NULL,
	[Concept_Type] [int] NOT NULL,
	[Country_Code] [nvarchar](2) NOT NULL,
	[AHFS_Code] [nvarchar](10) NOT NULL,
	[Transaction_Code] [nvarchar](1) NULL,
	[AHFS_Limiter_Code] [nvarchar](1) NULL,
	[Reserve] [nvarchar](25) NULL,
PRIMARY KEY CLUSTERED 
(
	[Drug_Id] ASC
	,[Concept_Type]
	,[Country_Code]
	,[AHFS_Code]
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


