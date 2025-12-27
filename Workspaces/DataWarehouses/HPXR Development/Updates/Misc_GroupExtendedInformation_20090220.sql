DROP TABLE dbo.GroupExtendedInformation
go
CREATE TABLE dbo.GroupExtendedInformation
(
	GroupExtInfoID int NOT NULL,
	GRGR_ID varchar(8) NOT NULL,
	BeginDate datetime NOT NULL,
	EndDate datetime NULL,
	GroupSizeID int NULL,
	GroupSizeDescription varchar(100) NULL,
	ContinuationSizeID int NULL,
	ContinuationSizeDescription varchar(100) NULL,
	DepAgeLimit int NULL,
	FTSAgeLimit int NULL,
	EFT bit NULL,
	HSA bit NULL,
	CoveredSubscribers int NULL,
	CreatedDate datetime NULL,
	CreatedBy varchar(20) NULL,
	CreatedDomain varchar(50) NULL,
	ModifiedDate datetime NULL,
	ModifiedBy varchar(20) NULL,
	ModifiedDomain varchar(50) NULL,
	ArchivedDate datetime NULL,
	ArchivedBy varchar(20) NULL,
	ArchivedDomain varchar(50) NULL
)
go

-- Testing:
--Select * From HPXR.dbo.GroupExtendedInformation
