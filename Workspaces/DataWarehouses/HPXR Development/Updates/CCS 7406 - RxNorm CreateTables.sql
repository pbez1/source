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

/****** Object:  Table [stage].[rxxxvar]    Script Date: 10/16/2017 1:33:04 PM ******/
Drop Table If Exists [stage].[rxxxvar]
GO

/****** Object:  Table [stage].[rxxxvar]    Script Date: 10/16/2017 1:33:04 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxxvar](
	[external_source] [varchar](10) NULL,
	[external_source_code] [varchar](30) NULL,
	[concept_type_id] [int] NULL,
	[concept_value] [varchar](20) NULL,
	[variance_identifier] [int] NULL,
	[transaction_cd] [varchar](1) NULL,
	[reserve] [varchar](25) NULL
) ON [PRIMARY]
GO



/****** Object:  Table [stage].[rxxxref]    Script Date: 10/16/2017 1:33:00 PM ******/
Drop Table If Exists [stage].[rxxxref]
GO

/****** Object:  Table [stage].[rxxxref]    Script Date: 10/16/2017 1:33:00 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxxref](
	[external_source] [varchar](10) NULL,
	[external_source_code] [varchar](30) NULL,
	[concept_type_id] [int] NULL,
	[concept_value] [varchar](20) NULL,
	[transaction_cd] [varchar](1) NULL,
	[match_type] [varchar](2) NULL,
	[umls_concept_identifier] [varchar](12) NULL,
	[rxnorm_code] [varchar](10) NULL,
	[reserve] [varchar](22) NULL
) ON [PRIMARY]
GO



/****** Object:  Table [stage].[rxxxor]    Script Date: 10/16/2017 1:32:55 PM ******/
Drop Table If Exists [stage].[rxxxor]
GO

/****** Object:  Table [stage].[rxxxor]    Script Date: 10/16/2017 1:32:55 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxxor](
	[external_source] [varchar](10) NOT NULL,
	[external_source_code] [varchar](30) NOT NULL,
	[concept_type_id] [int] NOT NULL,
	[concept_value] [varchar](20) NOT NULL,
	[transaction_cd] [varchar](1) NULL,
	[reserve_1] [varchar](2) NULL,
	[umls_concept_identifier] [varchar](12) NULL,
	[rxnorm_code] [varchar](10) NULL,
	[status_code] [varchar](1) NULL,
	[reserve_2] [varchar](37) NULL
) ON [PRIMARY]
GO




/****** Object:  Table [stage].[rxxvrdsc]    Script Date: 10/16/2017 1:32:50 PM ******/
Drop Table If Exists [stage].[rxxvrdsc]
GO

/****** Object:  Table [stage].[rxxvrdsc]    Script Date: 10/16/2017 1:32:50 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxvrdsc](
	[variance_identifier] [int] NOT NULL,
	[transaction_cd] [varchar](1) NULL,
	[variance_short_description] [varchar](15) NULL,
	[variance_description] [varchar](50) NULL,
	[reserve] [varchar](25) NULL
) ON [PRIMARY]
GO


/****** Object:  Table [stage].[rxxret]    Script Date: 10/16/2017 1:32:44 PM ******/
Drop Table If Exists [stage].[rxxret]
GO

/****** Object:  Table [stage].[rxxret]    Script Date: 10/16/2017 1:32:44 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxret](
	[external_source_1] [varchar](10) NOT NULL,
	[external_source_code_1] [varchar](30) NOT NULL,
	[external_source_2] [varchar](10) NOT NULL,
	[external_source_code_2] [varchar](30) NOT NULL,
	[transaction_cd] [varchar](1) NULL,
	[version_release_start] [varchar](40) NULL,
	[version_release_stop] [varchar](40) NULL,
	[cardinality] [varchar](4) NULL,
	[reserve] [varchar](43) NULL
) ON [PRIMARY]
GO


/****** Object:  Table [stage].[rxxexver]    Script Date: 10/16/2017 1:32:39 PM ******/
Drop Table If Exists [stage].[rxxexver]
GO

/****** Object:  Table [stage].[rxxexver]    Script Date: 10/16/2017 1:32:39 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxexver](
	[external_source] [varchar](10) NOT NULL,
	[external_source_set] [varchar](10) NOT NULL,
	[version] [varchar](10) NOT NULL,
	[reserve] [varchar](18) NULL
) ON [PRIMARY]
GO




/****** Object:  Table [stage].[rxxextxt]    Script Date: 10/16/2017 1:32:35 PM ******/
Drop Table If Exists [stage].[rxxextxt]
GO

/****** Object:  Table [stage].[rxxextxt]    Script Date: 10/16/2017 1:32:35 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxextxt](
	[external_source] [varchar](10) NOT NULL,
	[external_source_code] [varchar](30) NOT NULL,
	[text_line_sequence] [int] NOT NULL,
	[transaction_cd] [varchar](1) NULL,
	[representative_text_desc] [varchar](100) NULL,
	[reserve] [varchar](49) NULL
) ON [PRIMARY]
GO



/****** Object:  Table [stage].[rxxexrel]    Script Date: 10/16/2017 1:32:31 PM ******/
Drop Table If Exists [stage].[rxxexrel]
GO

/****** Object:  Table [stage].[rxxexrel]    Script Date: 10/16/2017 1:32:31 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxexrel](
	[external_source] [varchar](10) NOT NULL,
	[external_source_code_1] [varchar](30) NOT NULL,
	[external_source_code_2] [varchar](30) NOT NULL,
	[transaction_cd] [varchar](1) NULL,
	[relationship_type_2_to_1] [varchar](4) NULL,
	[detail_relationship_2_to_1] [varchar](100) NULL,
	[reserve] [varchar](49) NULL
) ON [PRIMARY]
GO



/****** Object:  Table [stage].[rxxexcon]    Script Date: 10/16/2017 1:32:27 PM ******/
Drop Table If Exists [stage].[rxxexcon]
GO

/****** Object:  Table [stage].[rxxexcon]    Script Date: 10/16/2017 1:32:27 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxexcon](
	[external_source] [varchar](10) NOT NULL,
	[external_source_code] [varchar](30) NOT NULL,
	[transaction_cd] [varchar](1) NULL,
	[umls_concept_identifier] [varchar](12) NULL,
	[external_type] [varchar](10) NULL,
	[external_source_set] [varchar](10) NULL,
	[rxnorm_code] [varchar](10) NULL,
	[reserve] [varchar](13) NULL
) ON [PRIMARY]
GO



/****** Object:  Table [stage].[rxxcncpt]    Script Date: 10/16/2017 1:32:21 PM ******/
Drop Table If Exists [stage].[rxxcncpt]
GO

/****** Object:  Table [stage].[rxxcncpt]    Script Date: 10/16/2017 1:32:21 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[rxxcncpt](
	[concept_type_id] [int] NOT NULL,
	[transaction_cd] [varchar](1) NULL,
	[description] [varchar](34) NULL,
	[reserve] [varchar](24) NULL
) ON [PRIMARY]
GO






