
-- Edits:
-- Pilsworth 02/16/2011	Added new fields to GroupExtendedInformation - ManleyCobra,ManleyFSA,ManleyHRA
-- Pilsworth 07/14/2011 Added PK

USE HPXR
GO

IF OBJECT_ID('dbo.GroupExtendedInformation') IS NOT NULL
	DROP TABLE dbo.GroupExtendedInformation
GO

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
		ManleyID varchar(20) NULL,
		ManleyCobra bit NULL,
		ManleyFSA bit NULL,
		ManleyHRA bit NULL,
		CreatedDate datetime NULL,
		CreatedBy varchar(20) NULL,
		CreatedDomain varchar(50) NULL,
		ModifiedDate datetime NULL,
		ModifiedBy varchar(20) NULL,
		ModifiedDomain varchar(50) NULL,
		ArchivedDate datetime NULL,
		ArchivedBy varchar(20) NULL,
		ArchivedDomain varchar(50) NULL,
		CONSTRAINT [PK_GroupExtendedInformation] PRIMARY KEY CLUSTERED (GroupExtInfoID ASC)
	) 
GO
