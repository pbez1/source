USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[WAFormA_FCHNOrganizationContract]    Script Date: 9/12/2018 3:54:58 PM ******/
DROP TABLE IF EXISTS [stage].[WAFormA_FCHNOrganizationContract]
GO

/****** Object:  Table [stage].[WAFormA_FCHNOrganizationContract]    Script Date: 9/12/2018 3:54:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[WAFormA_FCHNOrganizationContract](
	[FCHNBillID] [int] NULL,
	[NetworkNumber] [varchar](10) NULL,
	[ONPI] [int] NULL,
	[ProviderContractNumber] [varchar](200) NULL,
	[ContractStartDate] datetime NULL,
	[ContractEndDate] datetime NULL,
	[OrganizationTerminatedFromNetworkDate] datetime NULL,
	[Capacity] [varchar](10) NULL,
	[Taxonomy] [varchar](200) NULL,
	[ProviderTier] [varchar](1) NULL,
	[EssentialCommunityProvider] [tinyint] NULL,
	[IndianHealthCareProvider] [tinyint] NULL
) ON [PRIMARY]
GO


