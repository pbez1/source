
/*

Script:  CCS3974_CreateCMS_837_Tables.sql
Developer:  Jody Pilsworth
Date: 12/4/2014

Description: Script to create the CMS Encounter Data Stage Tables in HPXR

Ticket:  CCS#3974 - Encounter Data Mapping and Translation 

Update Log:
Change Date		Developer			Change description
-------------------------------------------------------------------------------
12/4/2014		Jody Pilsworth		Created


*/

USE HPXR;


-- Dropping tables
IF OBJECT_ID('[stage].[CMS_837_SUBMITTER_RECEIVER]') IS NOT NULL
DROP TABLE [stage].[CMS_837_SUBMITTER_RECEIVER]
IF OBJECT_ID('[stage].[CMS_837_SUBSCRIBER]') IS NOT NULL
DROP TABLE [stage].[CMS_837_SUBSCRIBER]
IF OBJECT_ID('[stage].[CMS_837_PROVIDER]') IS NOT NULL
DROP TABLE [stage].[CMS_837_PROVIDER]
IF OBJECT_ID('[stage].[CMS_837_PAYER]') IS NOT NULL
DROP TABLE [stage].[CMS_837_PAYER]
IF OBJECT_ID('[stage].[CMS_837_CLAIM]') IS NOT NULL
DROP TABLE [stage].[CMS_837_CLAIM]
IF OBJECT_ID('[stage].[CMS_837_CLAIM_DETAIL]') IS NOT NULL
DROP TABLE [stage].[CMS_837_CLAIM_DETAIL]
GO

Create Table stage.CMS_837_SUBMITTER_RECEIVER
(
	SubmitterReceiverKey  BIGINT NOT NULL PRIMARY KEY CLUSTERED
	,GroupSenderID	CHAR(15)
	,InterchangeReceiverID	CHAR(15)
	,CreationDate	DATETIME
	,SubmitterName	VARCHAR(60)
	,SubmitterID	VARCHAR(80)
	,SubmitterContactName	VARCHAR(60)
	,CommunicationType	CHAR(2)
	,CommunicationNumber	VARCHAR(256)
	,ReceiverName	VARCHAR(60)
	,ReceiverID	VARCHAR(80)
	,ProcessedDate DATETIME
	,ProcessedFileName VARCHAR(500)
	,SubmitterReceiverMD5  VARCHAR(32) 
);

-- Inserting Zero Key Entry for FK
Insert Into stage.CMS_837_SUBMITTER_RECEIVER
(
	SubmitterReceiverKey
)
Values
(
	0
);


Create Table stage.CMS_837_PROVIDER
(
	ProviderKey		BIGINT  NOT NULL PRIMARY KEY CLUSTERED
	,ProviderOrganization	VARCHAR(60)
	,ProviderNPI	VARCHAR(80)
	,ProviderAddress	VARCHAR(55)
	,ProviderCity	VARCHAR(30)
	,ProviderState	CHAR(2)
	,ProviderZip	VARCHAR(15)
	,ProviderTaxID	VARCHAR(80)
	,ProcessedDate DATETIME
	--,ProcessedFileName VARCHAR(500)
	,ProviderMD5	VARCHAR(32)
	,SubmitterReceiverKey BIGINT  
);

-- Inserting Zero Key Entry for FK
Insert Into stage.CMS_837_PROVIDER
(
	ProviderKey
)
Values
(
	0
);

Create Table stage.CMS_837_SUBSCRIBER
(
	SubscriberKey BIGINT NOT NULL PRIMARY KEY CLUSTERED
	,PayerResponsibilitySeqNum	CHAR(1)
	,IndividualRelationshipCode	CHAR(2)
	,SubscriberGroupOrPolicyNumber	VARCHAR(50)
	,InsuredGroupNumber	VARCHAR(60)
	,InsuranceTypeCode	VARCHAR(3)
	,ClaimFilingIndicatorCode	VARCHAR(2)
	,SubscriberLastName	VARCHAR(60)
	,SubscriberFirstName	VARCHAR(35)
	,SubscriberMiddleName	VARCHAR(25)
	,SubscriberID	VARCHAR(80)
	,SubscriberAddress	VARCHAR(55)
	,SubscriberCity	VARCHAR(30)
	,SubscriberState	CHAR(2)
	,SubscriberZip	VARCHAR(15)
	,SubscriberDOB	DATETIME
	,SubscriberGender	CHAR(1)
	--,PayerID	VARCHAR(80)  -- FK to stage.CMS_837_PAYER; default to 0
	--,PayerKey	BIGINT		-- FK to stage.CMS_837_PAYER; default to 0
	,ProcessedDate DATETIME
	--,ProcessedFileName VARCHAR(500)
	,SubscriberMD5 VARCHAR(32) 
	,SubmitterReceiverKey BIGINT  -- FK to stage.CMS_837_SUBSCRIBER_RECEIVER; default to 0
	,ProviderKey BIGINT		-- FK to stage.CMS_837_PROVIDER; default to 0
	,PayerKey	BIGINT		-- FK to stage.CMS_837_PAYER; default to 0
);

-- Inserting Zero Key Entry for FK
Insert Into stage.CMS_837_SUBSCRIBER
(
	SubscriberKey
)
Values
(
	0
);


Create Table stage.CMS_837_PAYER
(
	PayerKey	BIGINT	NOT NULL PRIMARY KEY CLUSTERED -- IDENTITY(1,1)
	,PayerID	VARCHAR(80)
	,PayerOrganization	VARCHAR(60)
	,PayerAddress	VARCHAR(55)
	,PayerCity	VARCHAR(30)
	,PayerState	CHAR(2)
	,PayerZipCode	VARCHAR(15)
	,PayerIdentificationNumber	VARCHAR(3)
	,PayerAdditionalIdentifier	VARCHAR(50)
	,ProcessedDate DATETIME
	--,ProcessedFileName VARCHAR(500)
	,PayerMD5	VARCHAR(32)	
	,SubmitterReceiverKey BIGINT  -- FK to stage.CMS_837_SUBSCRIBER_RECEIVER; default to 0
	,ProviderKey BIGINT		-- FK to stage.CMS_837_PROVIDER; default to 0
	,SubscriberKey BIGINT	-- FK to stage.CMS_837_SUBSCRIBER; default to 0
);

-- Inserting default record for FK link
Insert Into stage.CMS_837_PAYER
(
	PayerKey
	,PayerID
	,PayerOrganization
	,PayerAddress
	,PayerCity
	,PayerState
	,PayerZipCode
	,PayerIdentificationNumber
	,PayerAdditionalIdentifier
)
Values
(
	0
	,'0'
	,'Unknown'
	,'Unknown'
	,'Unknown'
	,''
	,''
	,''
	,''
);

Create Table stage.CMS_837_CLAIM
(
	ClaimKey BIGINT NOT NULL PRIMARY KEY CLUSTERED
	,SubmitterReceiverKey BIGINT  -- FK to stage.CMS_837_SUBSCRIBER_RECEIVER; default to 0
	,ProviderKey BIGINT		-- FK to stage.CMS_837_PROVIDER; default to 0
	,SubscriberKey BIGINT	-- FK to stage.CMS_837_SUBSCRIBER; default to 0
	,PayerKey	BIGINT		-- FK to stage.CMS_837_PAYER; default to 0
	,ClaimSubType	VARCHAR(5)
	,PatientControlNumber	VARCHAR(38)
	,ClaimMonetaryAmount	MONEY
	,FacilityTypeCode	VARCHAR(2)
	,FacilityCodeQualifier	VARCHAR(2)
	,ClaimFrequency	CHAR(1)
	,SignatureIndicator	CHAR(1)
	,PlanParticipationCode	CHAR(1)
	,BenefitsAssignmentIndicator	CHAR(1)
	,ReleaseInformationCode	CHAR(1)
	,AccidentDate	DATETIME
	,DischargeHour	CHAR(4)
	,StatementDate	DATETIME
	,AdmitDate	DATETIME
	,ReportTypeCode	CHAR(2)
	,AttachmentTransmissionCode	VARCHAR(2)
	,AdmissionTypeCode	CHAR(1)
	,AdmissionSourceCode	CHAR(1)
	,PatientStatusCode	VARCHAR(2)
	,ExternalReferenceID	VARCHAR(50)
	,PrincipalDiagnosisQualifier	VARCHAR(3)
	,PrincipalDiagnosisCode	VARCHAR(30)
	,HealthCareDiagnosisQualifier	VARCHAR(3)
	,HealthCareDiagnosisCode	VARCHAR(30)
	,OccurrenceSpanQualifier	VARCHAR(3)
	,OccurrenceSpanCode	VARCHAR(30)
	,OccurrenceSpanCodeDate	DATETIME
	,OccurrenceQualifier	VARCHAR(3)
	,OccurrenceCode	VARCHAR(30)
	,ValueQualifier	VARCHAR(3)
	,ValueCode	VARCHAR(30)
	,ConditionQualifier	VARCHAR(3)
	,ConditionCode	VARCHAR(30)
	,AmbulancePickUpAddress	VARCHAR(55)
	,AmbulancePickUpCity	VARCHAR(30)
	,AmbulancePickUpState	CHAR(2)
	,AmbulancePickUpZip	VARCHAR(15)
	,AmbulanceDropOffAddress	VARCHAR(55)
	,AmbulanceDropOffCity	VARCHAR(30)
	,AmbulanceDropOffState	CHAR(2)
	,AmbulanceDropOffZip	VARCHAR(15)
	,PayerResponsibilitySeqNum	CHAR(1)
	,IndividualRelationshipCode	CHAR(2)
	,ClaimFilingIndicatorCode	VARCHAR(2)
	,ClaimAdjustmentGroupCode	VARCHAR(2)
	,ClaimAdjustmentReasonCode	VARCHAR(5)
	,ClaimAdjustmentAmount	MONEY
	,COBAmount	MONEY
	,BenefitsAssignmentCertificationIndicator	CHAR(1)
	,ReleaseOfInformationCode	CHAR(1)
	,OtherSubscriberLastName	VARCHAR(60)
	,OtherSubscriberFirstName	VARCHAR(35)
	,OtherSubscriberMiddleName	VARCHAR(25)
	,OtherSubscriberID	VARCHAR(80)
	,OtherSubscriberAddress	VARCHAR(55)
	,OtherSubscriberCity	VARCHAR(30)
	,OtherSubscriberState	CHAR(2)
	,OtherSubscriberZip	VARCHAR(15)
	,OtherPayerOrganization	VARCHAR(60)
	,OtherPayerID	VARCHAR(15)
	,OtherPayerAddress	VARCHAR(55)
	,OtherPayerCity	VARCHAR(30)
	,OtherPayerState	CHAR(2)
	,OtherPayerZip	VARCHAR(15)
	,OtherPayerReferenceID	VARCHAR(60)
	,ProcessedDate DATETIME
	,ProcessedFileName VARCHAR(500)
	,ClaimMD5 VARCHAR(32) 
);

-- Inserting Zero Key Entry for FK
Insert Into stage.CMS_837_CLAIM
(
	ClaimKey
)
Values
(
	0
);


Create Table stage.CMS_837_CLAIM_DETAIL
(
	ClaimKey	BIGINT NOT NULL	-- FK to stage.CMS_837_CLAIM; default to 0
	,ClaimDetailKey	BIGINT NOT NULL PRIMARY KEY CLUSTERED
	--,ClaimDetailKey	VARCHAR(32) NOT NULL --PRIMARY KEY CLUSTERED -- MD5 of ClaimKey || ServiceLineNumber
	,ServiceLineNumber	VARCHAR(4)
	,DateOfService	DATETIME
	,RevenueCode	VARCHAR(10)
	,ServiceIDQualifier	CHAR(2)
	,ProcedureCode	VARCHAR(48)
	,ProcedureModifier	CHAR(2)
	,ServiceLinePaidAmount	MONEY
	,BasisOfMeasurement	CHAR(2)
	,Quantity	INTEGER
	,NonCoveredChargeAmount	MONEY
	,DiagnosisCodePointer	VARCHAR(2)
	,OtherPayerPrimaryIdentifier	VARCHAR(80)
	,AdjServiceLinePaidAmount	MONEY
	,AdjServiceIDQualifier	CHAR(2)
	,AdjProcedureCode	VARCHAR(48)
	,AdjProcedureModifier	CHAR(2)
	,AdjQuantity	INTEGER
	,AdjudicationDate	DATETIME
	,ProcessedDate DATETIME
	,ProcessedFileName VARCHAR(500)
);

/*
CREATE UNIQUE INDEX AK_CMS_837_CLAIM_DETAIL ON stage.CMS_837_CLAIM_DETAIL
(
	ClaimKey
	,ServiceLineNumber
);
*/

