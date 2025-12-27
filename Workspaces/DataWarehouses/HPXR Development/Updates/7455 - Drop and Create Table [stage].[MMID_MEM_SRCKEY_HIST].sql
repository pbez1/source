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

/****** Object:  Table [stage].[MMID_MEM_SRCKEY_HIST]    Script Date: 11/6/2017 11:43:04 AM ******/
DROP TABLE IF EXISTS [stage].[MMID_MEM_SRCKEY_HIST]
GO

/****** Object:  Table [stage].[MMID_MEM_SRCKEY_HIST]    Script Date: 11/6/2017 11:43:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[MMID_MEM_SRCKEY_HIST](
	[MEM_SRCKEY] [varchar](20) NOT NULL,
	[MASTER_MEM_ID] [varchar](20) NULL,
	[ACTIVATED_DT] datetime NOT NULL,
	[ACTIVE] [bit] NOT NULL,
	[DEACTIVATED_DT] datetime NOT NULL
) ON [PRIMARY]
GO


