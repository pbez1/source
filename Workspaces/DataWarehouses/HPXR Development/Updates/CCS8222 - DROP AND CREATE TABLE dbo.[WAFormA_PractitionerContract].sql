USE HPXR_EXTRACT
GO

/****** Object:  Table [dbo].[WAFormA_PractitionerContract]    Script Date: 9/12/2018 3:55:29 PM ******/
DROP TABLE IF EXISTS dbo.[WAFormA_PractitionerContract]
GO

/****** Object:  Table [dbo].[WAFormA_PractitionerContract]    Script Date: 9/12/2018 3:55:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE dbo.[WAFormA_PractitionerContract](
	InternalID varchar(50),
	Src varchar(50),
	FirstChoiceProv bit,
	[NetworkNumber] int NULL,
	[INPI] int NULL,
	[ONPI] int NULL,
	[IndividualProviderContractNumber] [varchar](200) NULL,
	[ContractStartDate] [date] NULL,
	[ContractEndDate] [date] NULL,
	[IndividualTerminatedFromNetwork] date NULL,
	[Capacity] int NULL,
	[ProviderTier] int NULL,
	[PCPSpecialistBoth] [varchar](1) NULL,
	[Taxonomy] [varchar](200) NULL,
	[Telemedicine] bit NULL,
	[ProvidesObstetricCare] bit NULL,
	[ProvidesPediatricCare] bit NULL,
	[ProvidesBehavioralHealth] bit NULL,
	[ProvidesWomensHealthcareServices] bit NULL,
	[EssentialCommunityProvider] bit NULL,
	[IndianHealthcareProvider] bit NULL,
	[InstitutionalAffiliations] [varchar](400) NULL,
	[PracticeLimitations] [varchar](max) NULL
) ON [PRIMARY]
GO


