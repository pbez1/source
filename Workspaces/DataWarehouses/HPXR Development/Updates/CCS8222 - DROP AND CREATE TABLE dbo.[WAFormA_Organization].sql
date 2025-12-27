USE HPXR_EXTRACT
GO

/****** Object:  Table  dbo.[WAFormA_Organization]    Script Date: 9/12/2018 3:54:10 PM ******/
DROP TABLE IF EXISTS dbo.[WAFormA_Organization]
GO

/****** Object:  Table  dbo.[WAFormA_Organization]    Script Date: 9/12/2018 3:54:10 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE  dbo.[WAFormA_Organization](
	InternalID varchar(50),
	Src varchar(50),
	FirstChoiceProv bit,
	[ONPI] [int] NULL,
	[OrganizationName] [varchar](300) NULL,
	[StreetAddress] [varchar](200) NULL,
	[StreetAddress2] [varchar](200) NULL,
	[City] [varchar](50) NULL,
	[State] [varchar](2) NULL,
	[Zip] [int] NULL,
	[County] [varchar](40) NULL,
	[Latitude] [decimal](9, 6) NULL,
	[Longitude] [decimal](9, 6) NULL,
	[DaytimePhoneNumber] [varchar](10) NULL,
	[AccessibilityRestrictions] [varchar](1000) NULL
) ON [PRIMARY]
GO


