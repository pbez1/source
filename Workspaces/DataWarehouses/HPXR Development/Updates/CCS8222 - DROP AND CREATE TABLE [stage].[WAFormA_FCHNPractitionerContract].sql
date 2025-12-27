USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[WAFormA_FCHNPractitionerContract]    Script Date: 9/12/2018 3:55:29 PM ******/
DROP TABLE IF EXISTS [stage].[WAFormA_FCHNPractitionerContract]
GO

/****** Object:  Table [stage].[WAFormA_FCHNPractitionerContract]    Script Date: 9/12/2018 3:55:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[WAFormA_FCHNPractitionerContract](
	[FCHNPractitionerID] [int] NULL,
	[FCHNBillID] [int] NULL,
	[NetworkNumber] [varchar](10) NULL,
	[INPI] [varchar](10) NULL,
	[ONPI] [varchar](10) NULL,
	[IndividualProviderContractNumber] [varchar](200) NULL,
	[ContractStartDate] datetime NULL,
	[ContractEndDate] datetime NULL,
	[IndividualTerminatedFromNetwork] datetime NULL,
	[Capacity] [varchar](1) NULL,
	[ProviderTier] [varchar](1) NULL,
	[PCPSpecialistBoth] [varchar](1) NULL,
	[Taxonomy] [varchar](200) NULL,
	[Telemedicine] [tinyint] NULL,
	[ProvidesObstetricCare] [tinyint] NULL,
	[ProvidesPediatricCare] [tinyint] NULL,
	[ProvidesBehavioralHealth] [tinyint] NULL,
	[ProvidesWomensHealthcareServices] [tinyint] NULL,
	[EssentialCommunityProvider] [tinyint] NULL,
	[IndianHealthcareProvider] [tinyint] NULL,
	[InstitutionalAffiliations] [varchar](400) NULL,
	[PracticeLimitations] [varchar](500) NULL
) ON [PRIMARY]
GO


