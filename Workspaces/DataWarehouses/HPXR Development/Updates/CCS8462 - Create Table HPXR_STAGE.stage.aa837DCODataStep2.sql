USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[aa837DCODataStep2]    Script Date: 1/24/2019 11:12:44 AM ******/
DROP TABLE [stage].[aa837DCODataStep2]
GO

/****** Object:  Table [stage].[aa837DCODataStep2]    Script Date: 1/24/2019 11:12:44 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[aa837DCODataStep2](
	[aa837DCODataStep2SysId] [bigint] IDENTITY(1,1) NOT NULL,
	[ClaimId] [varchar](38) NOT NULL,
	[ClaimLineNo] [varchar](6) NOT NULL,
	[InputFileName] [varchar](max) NOT NULL,
	[PayorSequenceNum] [bigint] NOT NULL,
	[AdjustmentNum] [varchar](2) NOT NULL,
	[SrcClaimId] [varchar](38) NOT NULL,
	[LoadDate] [datetime] NOT NULL,
	[TradingPartner] [varchar](15) NOT NULL,
	[AdjustedClaimId] [varchar](38) NULL,
	[MedicaidMemberId] [varchar](80) NULL,
	[FrequencyCode] [varchar](20) NULL,
	[SubscriberLastName] [varchar](60) NULL,
	[SubscriberFirstName] [varchar](50) NULL,
	[SubscriberMiddleName] [varchar](25) NULL,
	[SubscriberDateOfBirth] [datetime] NULL,
	[SubscriberGender] [char](1) NULL,
	[SubscriberSSN] [varchar](50) NULL,
	[SubscriberAddress1] [varchar](55) NULL,
	[SubscriberAddress2] [varchar](55) NULL,
	[SubscriberCity] [varchar](50) NULL,
	[SubscriberState] [char](2) NULL,
	[SubscriberCounty] [varchar](3) NULL,
	[SubscriberZip] [varchar](15) NULL,
	[ServicingProvNPI] [varchar](80) NULL,
	[ServicingProvTaxId] [varchar](50) NULL,
	[ServicingProvLastName] [varchar](60) NULL,
	[ServicingProvFirstName] [varchar](35) NULL,
	[ServicingProvMiddleName] [varchar](25) NULL,
	[ServicingProvTitle] [varchar](10) NULL,
	[ServicingProvAddress1] [varchar](55) NULL,
	[ServicingProvAddress2] [varchar](55) NULL,
	[ServicingProvCity] [varchar](50) NULL,
	[ServicingProvState] [char](2) NULL,
	[ServicingProvCounty] [varchar](3) NULL,
	[ServicingProvZip] [varchar](15) NULL,
	[PayToProvNPI] [varchar](80) NULL,
	[PayToProvTaxId] [varchar](50) NULL,
	[PayToProvLastName] [varchar](60) NULL,
	[PayToProvFirstName] [varchar](35) NULL,
	[PayToProvMiddleName] [varchar](25) NULL,
	[PayToProvTitle] [varchar](10) NULL,
	[PayToProvAddress1] [varchar](55) NULL,
	[PayToProvAddress2] [varchar](55) NULL,
	[PayToProvCity] [varchar](50) NULL,
	[PayToProvState] [char](2) NULL,
	[PayToProvCounty] [varchar](3) NULL,
	[PayToProvZip] [varchar](15) NULL,
	[CapitationFlag] [varchar](5) NULL,
	[PaidDate] [datetime] NULL,
	[ReceiveDate] [datetime] NULL,
	[InputDate] [datetime] NULL,
	[ServiceFromDate] [datetime] NULL,
	[ServiceToDate] [datetime] NULL,
	[ServiceCode] [varchar](48) NULL,
	[ServiceCodeModifier1] [char](2) NULL,
	[ServiceCodeModifier2] [char](2) NULL,
	[ServiceCodeModifier3] [char](2) NULL,
	[ServiceCodeModifier4] [char](2) NULL,
	[SubmittedUnits] [varchar](15) NULL,
	[PlaceOfServiceCode] [varchar](2) NULL,
	[ToothCode] [varchar](30) NULL,
	[SurfaceCode1] [varchar](2) NULL,
	[SurfaceCode2] [varchar](2) NULL,
	[SurfaceCode3] [varchar](2) NULL,
	[SurfaceCode4] [varchar](2) NULL,
	[SurfaceCode5] [varchar](2) NULL,
	[DiagnosisCode1] [varchar](30) NULL,
	[DiagnosisCode2] [varchar](30) NULL,
	[DiagnosisCode3] [varchar](30) NULL,
	[DiagnosisCode4] [varchar](30) NULL,
	[InNetworkFlag] [varchar](5) NULL,
	[BilledAmount] [money] NULL,
	[Payor] [varchar](15) NULL,
	[PaidAmount] [money] NULL,
	[WithholdAmount] [money] NULL,
	[DeductibleAmount] [money] NULL,
	[CopayAmount] [money] NULL,
	[CoinsuranceAmount] [money] NULL,
	[NonCoveredAmount] [money] NULL,
	[PatientResponsibility] [money] NULL,
	[COBAmount] [money] NULL,
	[CapitatedAmount] [money] NULL,
	[ICN] [varchar](50) NULL,
	[DCOSrc] [varchar](3) NULL,
	[DuplicateFlag] [bit] NOT NULL,
 CONSTRAINT [PK_aa837DCODataStep2] PRIMARY KEY CLUSTERED 
(
	[aa837DCODataStep2SysId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


