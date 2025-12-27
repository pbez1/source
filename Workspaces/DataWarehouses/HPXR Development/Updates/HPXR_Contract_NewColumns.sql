
USE [HPXR]
GO

ALTER TABLE dbo.[Contract]
ADD
	[ManualRates] [int] NULL,
	[Tobacco] [int] NULL,
	[GRGR_CK] [int] NULL,
	[CICI_ID] [varchar](20) NULL,
	[CSPI_PDPD_BEG_MMDD] [int] NULL,
	[GRGR_CURR_ANNV_DT] [datetime] NULL,
	[PreviousPlanProfileID] [int] NULL,
	[PDDS_PREM_IND] [char](1) NULL
GO
