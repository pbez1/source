use HPXR_STAGE

truncate table HPXR_STAGE.stage.aaRxNCPDPFormatted
GO

ALTER TABLE [stage].[aaRxNCPDPFormatted]
	ADD
		[Contrived] [bit] NULL,
		[ContrivedDate] [datetime] NULL,
		[ContrivedFromTransactionID] [varchar](30) NULL,
		[ContrivedFromTransactionIDBase] [varchar](15) NULL,
		[ContrivedFromRecordStatusCode] [varchar](1) NULL,
		[ContrivedReason] [varchar](255) NULL
GO

UPDATE [stage].[aaRxNCPDPFormatted]
set [Contrived] = 0
GO


ALTER TABLE [stage].[aaRxNCPDPFormatted]
	ALTER COLUMN
		[Contrived] [bit] NOT NULL
GO


ALTER TABLE [stage].[aaRxNCPDPFormatted]
	ALTER COLUMN
		ClaimCategory_RecordStatusCode varchar(1) not null
GO

/****** Object:  Index [PK_aaRxNCPDPFormatted]    Script Date: 3/5/2018 4:33:22 PM ******/
ALTER TABLE [stage].[aaRxNCPDPFormatted] DROP CONSTRAINT [PK_aaRxNCPDPFormatted] WITH ( ONLINE = OFF )
GO

/****** Object:  Index [PK_aaRxNCPDPFormatted]    Script Date: 3/5/2018 4:33:22 PM ******/
ALTER TABLE [stage].[aaRxNCPDPFormatted] ADD  CONSTRAINT [PK_aaRxNCPDPFormatted] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
	,ClaimCategory_RecordStatusCode ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


