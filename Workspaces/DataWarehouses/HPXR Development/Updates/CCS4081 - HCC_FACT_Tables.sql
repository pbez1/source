USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[HCC_Diagnosis_Code_Mapping]    Script Date: 8/25/2014 10:29:59 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[HCC_Diagnosis_Code_Mapping]') AND type in (N'U'))
DROP TABLE [stage].[HCC_Diagnosis_Code_Mapping]
GO

/****** Object:  Table [stage].[HCC_Codes]    Script Date: 8/25/2014 10:29:59 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[HCC_Codes]') AND type in (N'U'))
DROP TABLE [stage].[HCC_Codes]
GO

/****** Object:  Table [stage].[HCC_Code_Rules]    Script Date: 8/25/2014 10:29:59 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[HCC_Code_Rules]') AND type in (N'U'))
DROP TABLE [stage].[HCC_Code_Rules]
GO

/****** Object:  Table [stage].[HCC_Code_Rules]    Script Date: 8/25/2014 10:29:59 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[HCC_Code_Rules]') AND type in (N'U'))
BEGIN
CREATE TABLE [stage].[HCC_Code_Rules](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[HCC_TYPE] [varchar](50) NULL,
	[HCC_CODE] [int] NULL,
	[RULE_ACTION] [varchar](10) NULL,
	[RULE_APPLIED_TO] [int] NULL
) ON [PRIMARY]
END
GO

SET ANSI_PADDING OFF
GO

/****** Object:  Table [stage].[HCC_Codes]    Script Date: 8/25/2014 10:29:59 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[HCC_Codes]') AND type in (N'U'))
BEGIN
CREATE TABLE [stage].[HCC_Codes](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[HCC_CODE] [int] NULL,
	[HCC_DESCRIPTION] [varchar](100) NULL,
	[CATEGORY_SHORT_NAME] [varchar](100) NULL,
	[HCC_MODEL] [varchar](50) NULL
) ON [PRIMARY]
END
GO

SET ANSI_PADDING OFF
GO

/****** Object:  Table [stage].[HCC_Diagnosis_Code_Mapping]    Script Date: 8/25/2014 10:29:59 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[HCC_Diagnosis_Code_Mapping]') AND type in (N'U'))
BEGIN
CREATE TABLE [stage].[HCC_Diagnosis_Code_Mapping](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[DIAG_CODE] [varchar](10) NULL,
	[DIAG_SHORT_DESCR] [varchar](100) NULL,
	[HCC_KEY] INT,
	[HCC_MODEL] VARCHAR(10)
) ON [PRIMARY]
END
GO

SET ANSI_PADDING OFF
GO






USE [HPXR]
GO


/****** Object:  Table [dbo].[SOURCE_DIM]    Script Date: 12/22/2014 10:42:48 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[SOURCE_DIM]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[SOURCE_DIM](
	[SRC_KEY] [int] IDENTITY(1,1) NOT NULL PRIMARY KEY,
	[SOURCE] [varchar](50) NULL,
	[RECORD_TYPE] [varchar](50) NULL
) ON [PRIMARY]
END
GO

SET ANSI_PADDING OFF
GO




IF  EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N'[dbo].[DF__HCC_FACT__UPDATE__24655944]') AND type = 'D')
BEGIN
ALTER TABLE [dbo].[HCC_FACT] DROP CONSTRAINT [DF__HCC_FACT__UPDATE__24655944]
END

GO

/****** Object:  Table [dbo].[HCC_FACT]    Script Date: 12/9/2014 8:54:57 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[HCC_FACT]') AND type in (N'U'))
DROP TABLE [dbo].[HCC_FACT]
GO

/****** Object:  Table [dbo].[RAPS_DX_FACT]    Script Date: 12/9/2014 8:54:57 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING OFF
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RAPS_DX_FACT]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[RAPS_DX_FACT](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[CLAIM_ID] [varchar](20) NULL,
	[DIAG_KEY] [int] NULL,
	[MEM_KEY] [int] NULL,
	[GRP_SUBGRP_KEY] [int] NULL,
	[SERVICE_DT_KEY] [int] NULL,
	[DELETED_FLAG] [bit] NULL,
	[HCC_SRC_KEY] [int] NULL,
	[INSERT_AUDIT_KEY] [int] NULL,
	[UPDATE_AUDIT_KEY] [int] NULL,
PRIMARY KEY NONCLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
END
GO

SET ANSI_PADDING OFF
GO

IF NOT EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N'[dbo].[DF__RAPS_DX_FACT__UPDATE__24655944]') AND type = 'D')
BEGIN
ALTER TABLE [dbo].[RAPS_DX_FACT] ADD  DEFAULT ((0)) FOR [UPDATE_AUDIT_KEY]
END

GO


ALTER TABLE dbo.RAPS_DX_FACT ADD FOREIGN KEY (DIAG_KEY) REFERENCES dbo.DIAGNOSIS_DIM (DIAG_KEY)

ALTER TABLE dbo.RAPS_DX_FACT ADD FOREIGN KEY (MEM_KEY) REFERENCES dbo.MEMBER_DIM (MEM_KEY)

ALTER TABLE dbo.RAPS_DX_FACT ADD FOREIGN KEY (GRP_SUBGRP_KEY) REFERENCES GROUP_SUBGRP_DIM (GRP_SUBGRP_KEY)

ALTER TABLE dbo.RAPS_DX_FACT ADD FOREIGN KEY (SERVICE_DT_KEY) REFERENCES DATE_DIM (DT_KEY)

ALTER TABLE dbo.RAPS_DX_FACT ADD FOREIGN KEY (HCC_SRC_KEY) REFERENCES SOURCE_DIM (SRC_KEY)