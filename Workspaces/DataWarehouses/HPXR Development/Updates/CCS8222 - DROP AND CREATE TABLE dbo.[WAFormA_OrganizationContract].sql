USE HPXR_EXTRACT
GO

/****** Object:  Tabledbo.[WAFormA_OrganizationContract]    Script Date: 9/12/2018 3:54:58 PM ******/
DROP TABLE IF EXISTS dbo.[WAFormA_OrganizationContract]
GO

/****** Object:  Table dbo.[WAFormA_OrganizationContract]    Script Date: 9/12/2018 3:54:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE dbo.[WAFormA_OrganizationContract](
	InternalID varchar(50),
	Src varchar(50),
	FirstChoiceProv bit,
	[NetworkNumber] int NULL,
	[ONPI] [int] NULL,
	[ProviderContractNumber] [varchar](200) NULL,
	[ContractStartDate] [date] NULL,
	[ContractEndDate] [date] NULL,
	[OrganizationTerminatedFromNetworkDate] [date] NULL,
	[Capacity] int NULL,
	[Taxonomy] [varchar](200) NULL,
	[ProviderTier] int NULL,
	[EssentialCommunityProvider] bit NULL,
	[IndianHealthCareProvider] bit NULL
) ON [PRIMARY]
GO


