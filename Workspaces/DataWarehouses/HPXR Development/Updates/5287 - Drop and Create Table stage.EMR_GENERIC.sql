USE [HPXR_STAGE]
GO

/****** Object:  Table [stage].[EMR_GENERIC]    Script Date: 12/23/2015 8:53:06 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

DROP TABLE [stage].[EMR_GENERIC]
GO

CREATE TABLE [stage].[EMR_GENERIC](
	RecordID varchar(50)
	,RecordNumber int
	,RecordAction varchar(20) 
	,MemberID  varchar(12)
	,MemberDOB datetime
	,MemberLastName  varchar(40)
	,MemberFirstName  varchar(20)
	,MemberMI  varchar(1)
	,Height  varchar(10)
	,Weight decimal(6,2)
	,BMI decimal(5,2)
	,BMIPercentile decimal(3,2)
	,DiastolicBP decimal(4,1)
	,SystolicBP decimal(4,1)
	,ICN  varchar(50)
	,LabResultValue decimal(10,2)
	,LabResultText  varchar(50)
	,ServiceDate datetime
	,SentDate datetime
	,PacificSourceProviderID varchar(20)
	,ProviderNPI  varchar(50)
	,ProviderTaxID  varchar(50)
	,ProviderLastName  varchar(100)
	,ProviderFirstName  varchar(100)
	,ProviderMiddleInitial  varchar(1)
	,ProcedureCode  varchar(10)
	,CPTIICode  varchar(10)
	,ICDPCSProcedureCode  varchar(20)
	,ICDPCSVersion int
	,LOINCCode  varchar(20)
	,InternalLabCode  varchar(50)
	,InternalLabName  varchar(250)
	,LabType  varchar(50)
	,PlaceOfService  varchar(2)
	,CVXCode  varchar(20)
	,SourceCode  varchar(20)
	,SourceName  varchar(250)
	,SourceGroup  varchar(100)
	,Diagnosis1 varchar(10)
	,Diagnosis2 varchar(10)
	,Diagnosis3 varchar(10)
	,Diagnosis4 varchar(10)
	,Diagnosis5 varchar(10)
	,Diagnosis6 varchar(10)
	,Diagnosis7 varchar(10)
	,Diagnosis8 varchar(10)
	,Diagnosis9 varchar(10)
	,Diagnosis10 varchar(10)
	,Diagnosis11 varchar(10)
	,Diagnosis12 varchar(10)
	,Diagnosis13 varchar(10)
	,Diagnosis14 varchar(10)
	,Diagnosis15 varchar(10)
	,Diagnosis16 varchar(10)
	,Diagnosis17 varchar(10)
	,Diagnosis18 varchar(10)
	,Diagnosis19 varchar(10)
	,Diagnosis20 varchar(10)
	,Diagnosis21 varchar(10)
	,Diagnosis22 varchar(10)
	,Diagnosis23 varchar(10)
	,Diagnosis24 varchar(10)
	,Diagnosis25 varchar(10)
	,Diagnosis26 varchar(10)
	,Diagnosis27 varchar(10)
	,Diagnosis28 varchar(10)
	,Diagnosis29 varchar(10)
	,Diagnosis30 varchar(10)
	,DiagnosisVersion1 integer
	,DiagnosisVersion2 integer
	,DiagnosisVersion3 integer
	,DiagnosisVersion4 integer
	,DiagnosisVersion5 integer
	,DiagnosisVersion6 integer
	,DiagnosisVersion7 integer
	,DiagnosisVersion8 integer
	,DiagnosisVersion9 integer
	,DiagnosisVersion10 integer
	,DiagnosisVersion11 integer
	,DiagnosisVersion12 integer
	,DiagnosisVersion13 integer
	,DiagnosisVersion14 integer
	,DiagnosisVersion15 integer
	,DiagnosisVersion16 integer
	,DiagnosisVersion17 integer
	,DiagnosisVersion18 integer
	,DiagnosisVersion19 integer
	,DiagnosisVersion20 integer
	,DiagnosisVersion21 integer
	,DiagnosisVersion22 integer
	,DiagnosisVersion23 integer
	,DiagnosisVersion24 integer
	,DiagnosisVersion25 integer
	,DiagnosisVersion26 integer
	,DiagnosisVersion27 integer
	,DiagnosisVersion28 integer
	,DiagnosisVersion29 integer
	,DiagnosisVersion30 integer
	,Sex char(1)
	,HICN varchar(11)
	,LabAbnormalFlag char(1)
	
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


