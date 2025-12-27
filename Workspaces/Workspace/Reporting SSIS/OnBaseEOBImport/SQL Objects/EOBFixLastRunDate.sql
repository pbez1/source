USE [OnBasePreLoad]
GO

/****** Object:  Table [dbo].[EOBFixLastRunDate]    Script Date: 04/27/2012 14:23:36 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[EOBFixLastRunDate]') AND type in (N'U'))
DROP TABLE [dbo].[EOBFixLastRunDate]
GO

USE [OnBasePreLoad]
GO

/****** Object:  Table [dbo].[EOBFixLastRunDate]    Script Date: 04/27/2012 14:23:36 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EOBFixLastRunDate](
	[LastRunDate] [datetime] NOT NULL,
	[JobName] [varchar](50) NOT NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


