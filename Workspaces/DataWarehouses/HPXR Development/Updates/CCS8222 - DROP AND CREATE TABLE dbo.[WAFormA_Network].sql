USE HPXR_EXTRACT
GO

/****** Object:  Tabledbo.[WAFormA_Network]    Script Date: 9/12/2018 3:54:58 PM ******/
DROP TABLE IF EXISTS dbo.[WAFormA_Network]
GO

/****** Object:  Table dbo.[WAFormA_Network]    Script Date: 9/12/2018 3:54:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE dbo.[WAFormA_Network](
	[NetworkNumber] int NULL,
	NetworkName varchar(200) NULL,
	WAOIC int null
) ON [PRIMARY]
GO


