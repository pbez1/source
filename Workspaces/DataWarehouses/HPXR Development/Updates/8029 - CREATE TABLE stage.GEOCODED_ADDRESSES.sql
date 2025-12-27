USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[GEOCODED_ADDRESSES]    Script Date: 6/5/2018 2:31:16 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[GEOCODED_ADDRESSES](
	[City] [varchar](256) NULL,
	[State] [varchar](256) NULL,
	[AddressLine1] [varchar](256) NULL,
	[PostalCode] [char](11) NULL,
	[MatchStatus] [char](8) NULL,
	[Score] [decimal](5, 1) NULL,
	[SpatialObj] [geography] NULL,
	[Lat] [float] NULL,
	[Lon] [float] NULL,
	[GeoLevel] [char](15) NULL,
	[CensusId] [varchar](16) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


