USE [admin]
GO

IF  EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N'[dbo].[DF__RefreshLo__StepS__4F9CCB9E]') AND type = 'D')
BEGIN
ALTER TABLE [dbo].[RefreshLog] DROP CONSTRAINT [DF__RefreshLo__StepS__4F9CCB9E]
END

GO

IF  EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N'[dbo].[DF__RefreshJo__Compl__4DB4832C]') AND type = 'D')
BEGIN
ALTER TABLE [dbo].[RefreshJob] DROP CONSTRAINT [DF__RefreshJo__Compl__4DB4832C]
END

GO

IF  EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N'[dbo].[DF__RefreshEn__Group__60C757A0]') AND type = 'D')
BEGIN
ALTER TABLE [dbo].[RefreshEnvironmentParameters] DROP CONSTRAINT [DF__RefreshEn__Group__60C757A0]
END

GO

/****** Object:  Table [dbo].[RefreshRestoreScripts]    Script Date: 2/27/2015 11:38:04 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshRestoreScripts]') AND type in (N'U'))
DROP TABLE [dbo].[RefreshRestoreScripts]
GO

/****** Object:  Table [dbo].[RefreshPermissionScripts]    Script Date: 2/27/2015 11:38:04 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshPermissionScripts]') AND type in (N'U'))
DROP TABLE [dbo].[RefreshPermissionScripts]
GO

/****** Object:  Table [dbo].[RefreshLog]    Script Date: 2/27/2015 11:38:04 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshLog]') AND type in (N'U'))
DROP TABLE [dbo].[RefreshLog]
GO

/****** Object:  Table [dbo].[RefreshJob]    Script Date: 2/27/2015 11:38:04 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshJob]') AND type in (N'U'))
DROP TABLE [dbo].[RefreshJob]
GO

/****** Object:  Table [dbo].[RefreshEnvironmentParameters]    Script Date: 2/27/2015 11:38:04 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshEnvironmentParameters]') AND type in (N'U'))
DROP TABLE [dbo].[RefreshEnvironmentParameters]
GO

/****** Object:  Table [dbo].[RefreshAdditionalTasks]    Script Date: 2/27/2015 11:38:04 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshAdditionalTasks]') AND type in (N'U'))
DROP TABLE [dbo].[RefreshAdditionalTasks]
GO

/****** Object:  Table [dbo].[RefreshAdditionalTasks]    Script Date: 2/27/2015 11:38:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshAdditionalTasks]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[RefreshAdditionalTasks](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[CreateDate] [datetime] NOT NULL,
	[DatabaseName] [varchar](100) NOT NULL,
	[TaskScript] [varchar](max) NULL,
	[Sort] [int] NOT NULL,
	[Active] [bit] NOT NULL,
	[LastModDate] [datetime] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO

SET ANSI_PADDING OFF
GO

/****** Object:  Table [dbo].[RefreshEnvironmentParameters]    Script Date: 2/27/2015 11:38:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshEnvironmentParameters]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[RefreshEnvironmentParameters](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[CreateDate] [datetime] NOT NULL,
	[DatabaseName] [varchar](100) NOT NULL,
	[NetworkBackupFilePath] [varchar](260) NULL,
	[RestoreFromServer] [varchar](100) NULL,
	[RecoveryMode] [varchar](25) NOT NULL,
	[LastModDate] [datetime] NOT NULL,
	[Active] [bit] NOT NULL,
	[SourceDbName] [varchar](100) NULL,
	[GroupId] [int] NOT NULL,
	[WithEncryption] [bit] NOT NULL
) ON [PRIMARY]
END
GO
SET ANSI_PADDING OFF
GO

SET ANSI_PADDING OFF
GO

/****** Object:  Table [dbo].[RefreshJob]    Script Date: 2/27/2015 11:38:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshJob]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[RefreshJob](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[JobStartTime] [datetime] NOT NULL,
	[JobEndTime] [datetime] NULL,
	[CompletedWithErrors] [bit] NOT NULL,
	[GroupId] [int] NULL
) ON [PRIMARY]
END
GO

/****** Object:  Table [dbo].[RefreshLog]    Script Date: 2/27/2015 11:38:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshLog]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[RefreshLog](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[RefreshJobId] [int] NOT NULL,
	[StepStartTime] [datetime] NOT NULL,
	[DatabaseName] [varchar](100) NOT NULL,
	[StepName] [varchar](100) NULL,
	[StepEndTime] [datetime] NULL
) ON [PRIMARY]
END
GO

SET ANSI_PADDING OFF
GO

/****** Object:  Table [dbo].[RefreshPermissionScripts]    Script Date: 2/27/2015 11:38:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshPermissionScripts]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[RefreshPermissionScripts](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[CreateDate] [datetime] NOT NULL,
	[DatabaseName] [varchar](100) NOT NULL,
	[GeneratedScript] [varchar](max) NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO

SET ANSI_PADDING OFF
GO

/****** Object:  Table [dbo].[RefreshRestoreScripts]    Script Date: 2/27/2015 11:38:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[RefreshRestoreScripts]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[RefreshRestoreScripts](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[JobId] [int] NOT NULL,
	[CreateDate] [datetime] NOT NULL,
	[DatabaseName] [varchar](100) NOT NULL,
	[GeneratedScript] [varchar](max) NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO

SET ANSI_PADDING OFF
GO

IF NOT EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N'[dbo].[DF__RefreshEn__Group__60C757A0]') AND type = 'D')
BEGIN
ALTER TABLE [dbo].[RefreshEnvironmentParameters] ADD  DEFAULT ((1)) FOR [GroupId]
END

GO

IF NOT EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N'[dbo].[DF__RefreshJo__Compl__4DB4832C]') AND type = 'D')
BEGIN
ALTER TABLE [dbo].[RefreshJob] ADD  DEFAULT ((0)) FOR [CompletedWithErrors]
END

GO

IF NOT EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N'[dbo].[DF__RefreshLo__StepS__4F9CCB9E]') AND type = 'D')
BEGIN
ALTER TABLE [dbo].[RefreshLog] ADD  DEFAULT (getdate()) FOR [StepStartTime]
END

GO

