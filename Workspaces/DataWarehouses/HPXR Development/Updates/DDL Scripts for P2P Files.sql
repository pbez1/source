USE HPXR
GO

CREATE TABLE [stage].[CMS_DDPS_P2P_PAYABLE_ContractOfRecord](
	[CMS_DDPS_P2P_PAYABLE_ContractOfRecordID] [bigint] NOT NULL,
	[RecordIDHeader] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[ContractNo] [nvarchar](5) NULL,
	[FileID] [nvarchar](16) NULL,
	[ProdTestInd] [nvarchar](4) NULL,
	[AsOfYear] [nvarchar](4) NULL,
	[AsOfMonth] [nvarchar](2) NULL,
	[DDPSSystemDateTime] [datetime] NULL,
	[DDPSReportID] [nvarchar](5) NULL,
	[Filler1Header] [nvarchar](452) NULL,
	[DurgCoverageStatusCode] [nvarchar](1) NULL,
	[BeneficiaryCount] [bigint] NULL,
	[Filler1Trailer] [nvarchar](9) NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCPPAmount] [money] NULL,
	[DetRecordTotal] [nchar](10) NULL,
	[CurrentMonthP2PAmountDueToAllSubmittingContracts] [money] NULL,
	[Filler2Trailer] [nvarchar](384) NULL,
	[LoadDate] [datetime] NULL,
	[CMSFileName] [nvarchar](255) NULL,
	[RecordIDTrailer] [nvarchar](3) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_PAYABLE_ContractOfRecord] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_PAYABLE_ContractOfRecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE TABLE [stage].[CMS_DDPS_P2P_PAYABLE_SubmittingContract](
	[CMS_DDPS_P2P_PAYABLE_SubmittingContractID] [bigint] NOT NULL,
	[CMS_DDPS_P2P_PAYABLE_ContractOfRecordID] [bigint] NULL,
	[RecordIDHeader] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[ContractNo] [nvarchar](5) NULL,
	[Filler1Header] [nvarchar](3) NULL,
	[FileID] [nvarchar](16) NULL,
	[ProdTestInd] [nvarchar](4) NULL,
	[AsOfYear] [nvarchar](4) NULL,
	[AsOfMonth] [nvarchar](2) NULL,
	[DDPSSystemDateTime] [datetime] NULL,
	[DDPSReportID] [nvarchar](5) NULL,
	[Filler2Header] [nvarchar](449) NULL,
	[RecordIDTrailer] [nvarchar](3) NULL,
	[Filler1Trailer] [nvarchar](3) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[BeneficiaryCount] [bigint] NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCPPAmount] [money] NULL,
	[DetRecordTotal] [nchar](10) NULL,
	[CurrentMonthP2PAmountDueToAllSubmittingContracts] [money] NULL,
	[Filler2Trailer] [nvarchar](390) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_PAYABLE_SubmittingContract] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_PAYABLE_SubmittingContractID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_SubmittingContract]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_SubmittingContract_CMS_DDPS_P2P_PAYABLE_ContractOfRecord] FOREIGN KEY([CMS_DDPS_P2P_PAYABLE_ContractOfRecordID])
REFERENCES [stage].[CMS_DDPS_P2P_PAYABLE_ContractOfRecord] ([CMS_DDPS_P2P_PAYABLE_ContractOfRecordID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_SubmittingContract] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_SubmittingContract_CMS_DDPS_P2P_PAYABLE_ContractOfRecord]
GO

CREATE TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail](
	[CMS_DDPS_P2P_PAYABLE_DetailID] [bigint] NOT NULL,
	[CMS_DDPS_P2P_PAYABLE_SubmittingContractID] [bigint] NULL,
	[CMS_DDPS_P2P_PAYABLE_ContractOfRecordID] [bigint] NULL,
	[RecordID] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[CurrentCMSHICN] [nvarchar](20) NULL,
	[LastSubmittedHICN] [nvarchar](20) NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCCPPAmount] [money] NULL,
	[P2PContract] [nvarchar](5) NULL,
	[CurrentMonthP2PAmount] [money] NULL,
	[Filler1] [nvarchar](372) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_PAYABLE_Detail] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_PAYABLE_DetailID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_Detail_CMS_DDPS_P2P_PAYABLE_ContractOfRecord] FOREIGN KEY([CMS_DDPS_P2P_PAYABLE_ContractOfRecordID])
REFERENCES [stage].[CMS_DDPS_P2P_PAYABLE_ContractOfRecord] ([CMS_DDPS_P2P_PAYABLE_ContractOfRecordID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_Detail_CMS_DDPS_P2P_PAYABLE_ContractOfRecord]
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_Detail_CMS_DDPS_P2P_PAYABLE_SubmittingContract] FOREIGN KEY([CMS_DDPS_P2P_PAYABLE_SubmittingContractID])
REFERENCES [stage].[CMS_DDPS_P2P_PAYABLE_SubmittingContract] ([CMS_DDPS_P2P_PAYABLE_SubmittingContractID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_Detail_CMS_DDPS_P2P_PAYABLE_SubmittingContract]
GO




CREATE TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_SubmittingContract](
	[CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID] [bigint] NOT NULL,
	[RecordIDHeader] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[ContractNo] [nvarchar](5) NULL,
	[FileID] [nvarchar](16) NULL,
	[ProdTestInd] [nvarchar](4) NULL,
	[AsOfYear] [nvarchar](4) NULL,
	[AsOfMonth] [nvarchar](2) NULL,
	[DDPSSystemDateTime] [datetime] NULL,
	[DDPSReportID] [nvarchar](5) NULL,
	[Filler1Header] [nvarchar](452) NULL,
	[RecordIDTrailer] [nvarchar](3) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[BeneficiaryCount] [bigint] NULL,
	[Filler1Trailer] [nvarchar](3) NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCPPAmount] [money] NULL,
	[DetRecordTotal] [nchar](10) NULL,
	[CurrentMonthP2PAmountDueToAllSubmittingContracts] [money] NULL,
	[Filler2Trailer] [nvarchar](390) NULL,
	[LoadDate] [datetime] NULL,
	[CMSFileName] [nvarchar](255) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO



CREATE TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord](
	[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID] [bigint] NOT NULL,
	[CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID] [bigint] NOT NULL,
	[RecordIDHeader] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[ContractNo] [nvarchar](5) NULL,
	[Filler1Header] [nvarchar](3) NULL,
	[FileID] [nvarchar](16) NULL,
	[ProdTestInd] [nvarchar](4) NULL,
	[AsOfYear] [nvarchar](4) NULL,
	[AsOfMonth] [nvarchar](2) NULL,
	[DDPSSystemDateTime] [datetime] NULL,
	[DDPSReportID] [nvarchar](5) NULL,
	[Filler2Header] [nvarchar](452) NULL,
	[RecordIDTrailer] [nvarchar](3) NULL,
	[Filler1Trailer] [nvarchar](9) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[BeneficiaryCount] [bigint] NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCPPAmount] [money] NULL,
	[DetRecordTotal] [nchar](10) NULL,
	[CurrentMonthP2PAmountDueFromAllSubmittingPlansOfRecord] [money] NULL,
	[Filler2Trailer] [nvarchar](384) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] FOREIGN KEY([CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID])
REFERENCES [stage].[CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] ([CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract]
GO


CREATE TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail](
	[CMS_DDPS_P2P_RECEIVABLE_DetailID] [bigint] NOT NULL,
	[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID] [bigint] NULL,
	[CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID] [bigint] NULL,
	[RecordID] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[CurrentCMSHICN] [nvarchar](20) NULL,
	[LastSubmittedHICN] [nvarchar](20) NULL,
	[LastSubmittedCardholderID] [nvarchar](20) NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCCPPAmount] [money] NULL,
	[CurrentMonthP2PAmount] [money] NULL,
	[Filler1] [nvarchar](372) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_RECEIVABLE_Detail] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_RECEIVABLE_DetailID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_Detail_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord] FOREIGN KEY([CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID])
REFERENCES [stage].[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord] ([CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_Detail_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord]
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_Detail_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] FOREIGN KEY([CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID])
REFERENCES [stage].[CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] ([CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_Detail_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract]
GO