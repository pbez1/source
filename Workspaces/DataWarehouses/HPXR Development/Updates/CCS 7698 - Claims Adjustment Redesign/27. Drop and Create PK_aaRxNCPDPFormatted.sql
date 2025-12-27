USE [HPXR_STAGE]
GO

ALTER TABLE [stage].[aaRxNCPDPFormatted] 
	ALTER COLUMN FULL_CLAIM_ID varchar(50) not null
GO

/****** Object:  Index [PK_aaRxNCPDPFormatted]    Script Date: 3/13/2018 2:00:11 PM ******/
ALTER TABLE [stage].[aaRxNCPDPFormatted] DROP CONSTRAINT [PK_aaRxNCPDPFormatted] WITH ( ONLINE = OFF )
GO

SET ANSI_PADDING ON
GO

/****** Object:  Index [PK_aaRxNCPDPFormatted]    Script Date: 3/13/2018 2:00:11 PM ******/
ALTER TABLE [stage].[aaRxNCPDPFormatted] ADD  CONSTRAINT [PK_aaRxNCPDPFormatted] PRIMARY KEY CLUSTERED 
(
	[ID] ASC,
	[FULL_CLAIM_ID] ASC,
	[ClaimCategory_RecordStatusCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


