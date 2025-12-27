USE [ReportAux]
GO

/****** Object:  Table [dbo].[OnBaseEOBInfo]    Script Date: 04/27/2012 14:21:35 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[OnBaseEOBInfo]') AND type in (N'U'))
DROP TABLE [dbo].[OnBaseEOBInfo]
GO

USE [ReportAux]
GO

/****** Object:  Table [dbo].[OnBaseEOBInfo]    Script Date: 04/27/2012 14:21:35 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[OnBaseEOBInfo](
	[OBDocID] [int] NOT NULL,
	[DocumentType] [varchar](66) NULL,
	[MemberID] [char](9) NULL,
	[ClaimNumber] [char](12) NULL,
	[PaymentDate] [datetime] NULL,
	[GroupNumber] [varchar](40) NULL,
	[DateStored] [datetime] NULL,
	[CheckNumber] [varchar](10) NULL,
	[MemberIDSfx] [char](2) NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


