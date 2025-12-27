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

/****** Object:  Table [dbo].[cphval]    Script Date: 10/13/2017 3:35:14 PM ******/
DROP TABLE IF EXISTS stage.[cphval]
GO

/****** Object:  Table [dbo].[cphval]    Script Date: 10/13/2017 3:35:14 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE stage.[cphval](
	[ID] [float] NOT NULL,
	[Field_Identifier] [nvarchar](4) NULL,
	[Field_Value] [nvarchar](15) NULL,
	[Language_Code] [int] NULL,
	[Value_Description] [nvarchar](40) NULL,
	[Value_Abbreviation] [nvarchar](15) NULL,
	[Reserve] [nvarchar](20) NULL,
PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



/****** Object:  Table [stage].[cphdb]    Script Date: 10/16/2017 12:49:03 PM ******/
DROP TABLE IF EXISTS [stage].[cphdb]
GO

/****** Object:  Table [stage].[cphdb]    Script Date: 10/16/2017 12:49:03 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[cphdb](
	[External_Drug_ID] [nvarchar](20) NOT NULL,
	[ID_Number_Format_Code] [nvarchar](1) NOT NULL,
	[Price_Code] [nvarchar](1) NOT NULL,
	[Price_Effective_Date] [bigint] NOT NULL,
	[RESERVE_1] [nvarchar](1) NULL,
	[Unit_Price] [decimal](13, 5) NULL,
	[Package_Price] [decimal](10, 2) NULL,
	[RESERVE_2] [nvarchar](26) NULL,
 CONSTRAINT [PK_cphdb] PRIMARY KEY CLUSTERED 
(
	[External_Drug_ID] ASC,
	[ID_Number_Format_Code] ASC,
	[Price_Code] ASC,
	[Price_Effective_Date] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
