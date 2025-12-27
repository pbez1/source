USE [HPXR_STAGE]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

/****************************************************************
Created on: 07/26/2016
Created by: Kelsang Milob
Purpose:	Add service location columns to match the standard format
			for lab and BMI files. Set SentDate to varchar. This
			works with both Matrix and Primary Health files.
			Datetime only worked with Matrix files.
*****************************************************************/
IF OBJECT_ID('stage.EMR_GENERIC', 'U') IS NOT NULL
  DROP TABLE stage.EMR_GENERIC; 

CREATE TABLE [stage].[EMR_GENERIC](
	[RecordID] [varchar](50) NULL,
	[RecordNumber] [int] NULL,
	[RecordAction] [varchar](20) NULL,
	[SentDate] [varchar](20) NULL,
	[SourceCode] [varchar](20) NULL,
	[SourceName] [varchar](250) NULL,
	[SourceGroup] [varchar](100) NULL,
	[PacificSourceClaimID] [varchar](20) NULL,
	[ChartID] [varchar](30) NULL,
	[EncounterID] [varchar](30) NULL,
	[MedicareICN] [varchar](50) NULL,
	[MRN] [varchar](20) NULL,
	[ServiceFromDate] [datetime] NULL,
	[ServiceToDate] [datetime] NULL,
	[AdmitDate] [datetime] NULL,
	[DischargeDate] [datetime] NULL,
	[PlaceOfService] [varchar](2) NULL,
	[PacificSourceMemberID] [varchar](12) NULL,
	[InternalMemberID] [varchar](50) NULL,
	[MedicaidID] [varchar](10) NULL,
	[HICN] [varchar](11) NULL,
	[SSN] [varchar](9) NULL,
	[MemberDOB] [datetime] NULL,
	[MemberLastName] [varchar](40) NULL,
	[MemberFirstName] [varchar](20) NULL,
	[MemberMI] [varchar](1) NULL,
	[Sex] [char](1) NULL,
	[PacificSourceProviderID] [varchar](20) NULL,
	[ProviderNPI] [varchar](50) NULL,
	[ProviderLastName] [varchar](100) NULL,
	[ProviderFirstName] [varchar](100) NULL,
	[ProviderMiddleInitial] [varchar](1) NULL,
	[ProviderTaxID] [varchar](50) NULL,
	[ServiceLocation Address1] [varchar](100) NULL,
	[ServiceLocationAddress2] [varchar](100) NULL,
	[ServiceLocationCity] [varchar](50) NULL,
	[ServiceLocationState] [varchar](2) NULL,
	[ServiceLocation Zip] [varchar](10) NULL,
	[CityOrFacilityName] [varchar](100) NULL,
	[Height] [varchar](10) NULL,
	[Weight] [decimal](6, 2) NULL,
	[BMI] [decimal](5, 2) NULL,
	[BMIPercentile] [decimal](3, 2) NULL,
	[DiastolicBP] [decimal](4, 1) NULL,
	[SystolicBP] [decimal](4, 1) NULL,
	[HeartRate] [int] NULL,
	[Temperature] [decimal](5, 2) NULL,
	[InternalLabCode] [varchar](50) NULL,
	[InternalLabName] [varchar](250) NULL,
	[LabType] [varchar](50) NULL,
	[LOINCCode] [varchar](20) NULL,
	[LabResultValue] [decimal](10, 2) NULL,
	[LabResultText] [varchar](50) NULL,
	[LabAbnormalFlag] [varchar](1) NULL,
	[LabUnitOfMeasurement] [varchar](20) NULL,
	[LabResultDate] [datetime] NULL,
	[CVXCode] [varchar](20) NULL,
	[CPT] [varchar](10) NULL,
	[CPTUnits] [numeric](10, 2) NULL,
	[HCPC] [varchar](10) NULL,
	[HCPCUnits] [numeric](10, 2) NULL,
	[CPTIICode] [varchar](10) NULL,
	[ICDPCSProcedureCode] [varchar](20) NULL,
	[ICDPCSVersion] [int] NULL,
	[AdmittingDiagnosis] [varchar](10) NULL,
	[PrincipalDiagnosis] [varchar](10) NULL,
	[Diagnosis2] [varchar](10) NULL,
	[Diagnosis3] [varchar](10) NULL,
	[Diagnosis4] [varchar](10) NULL,
	[Diagnosis5] [varchar](10) NULL,
	[Diagnosis6] [varchar](10) NULL,
	[Diagnosis7] [varchar](10) NULL,
	[Diagnosis8] [varchar](10) NULL,
	[Diagnosis9] [varchar](10) NULL,
	[Diagnosis10] [varchar](10) NULL,
	[Diagnosis11] [varchar](10) NULL,
	[Diagnosis12] [varchar](10) NULL,
	[Diagnosis13] [varchar](10) NULL,
	[Diagnosis14] [varchar](10) NULL,
	[Diagnosis15] [varchar](10) NULL,
	[Diagnosis16] [varchar](10) NULL,
	[Diagnosis17] [varchar](10) NULL,
	[Diagnosis18] [varchar](10) NULL,
	[Diagnosis19] [varchar](10) NULL,
	[Diagnosis20] [varchar](10) NULL,
	[Diagnosis21] [varchar](10) NULL,
	[Diagnosis22] [varchar](10) NULL,
	[Diagnosis23] [varchar](10) NULL,
	[Diagnosis24] [varchar](10) NULL,
	[Diagnosis25] [varchar](10) NULL,
	[Diagnosis26] [varchar](10) NULL,
	[Diagnosis27] [varchar](10) NULL,
	[Diagnosis28] [varchar](10) NULL,
	[Diagnosis29] [varchar](10) NULL,
	[Diagnosis30] [varchar](10) NULL,
	[DischargeDiagnosis] [varchar](10) NULL,
	[AdmittingDiagnosisVersion] [int] NULL,
	[PrimaryDiagnosisVersion] [int] NULL,
	[DiagnosisVersion2] [int] NULL,
	[DiagnosisVersion3] [int] NULL,
	[DiagnosisVersion4] [int] NULL,
	[DiagnosisVersion5] [int] NULL,
	[DiagnosisVersion6] [int] NULL,
	[DiagnosisVersion7] [int] NULL,
	[DiagnosisVersion8] [int] NULL,
	[DiagnosisVersion9] [int] NULL,
	[DiagnosisVersion10] [int] NULL,
	[DiagnosisVersion11] [int] NULL,
	[DiagnosisVersion12] [int] NULL,
	[DiagnosisVersion13] [int] NULL,
	[DiagnosisVersion14] [int] NULL,
	[DiagnosisVersion15] [int] NULL,
	[DiagnosisVersion16] [int] NULL,
	[DiagnosisVersion17] [int] NULL,
	[DiagnosisVersion18] [int] NULL,
	[DiagnosisVersion19] [int] NULL,
	[DiagnosisVersion20] [int] NULL,
	[DiagnosisVersion21] [int] NULL,
	[DiagnosisVersion22] [int] NULL,
	[DiagnosisVersion23] [int] NULL,
	[DiagnosisVersion24] [int] NULL,
	[DiagnosisVersion25] [int] NULL,
	[DiagnosisVersion26] [int] NULL,
	[DiagnosisVersion27] [int] NULL,
	[DiagnosisVersion28] [int] NULL,
	[DiagnosisVersion29] [int] NULL,
	[DiagnosisVersion30] [int] NULL,
	[DischargeDiagnosisVersion] [int] NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


