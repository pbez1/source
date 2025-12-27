USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[WAFormA_CaremarkOrganizationContract]    Script Date: 9/10/2018 10:31:39 AM ******/
DROP TABLE IF EXISTS [stage].[WAFormA_CaremarkOrganizationContract]
GO

/****** Object:  Table [stage].[WAFormA_CaremarkOrganizationContract]    Script Date: 9/10/2018 10:31:39 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[WAFormA_CaremarkOrganizationContract](
	[NetworkNumber] [varchar](50) NULL,
	[ONPI] [varchar](20) NULL,
	[ProviderContractNumber] [varchar](255) NULL,
	[ContractStartDate] datetime NULL,
	[ContractEndDate] datetime NULL,
	[OrganizationTerminatedFromNetworkDate] datetime NULL,
	[Capacity] int NULL,
	[Taxonomy] [varchar](255) NULL,
	[ProviderTier] [varchar](255) NULL,
	[EssentialCommunityProvider] [varchar](50) NULL,
	[IndianHealthCareProvider] [varchar](1) NULL,
	[FileName] [varchar](255) NULL,
	[FileLoadDate] [datetime] NULL
) ON [PRIMARY]
GO


