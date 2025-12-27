USE [HPXR_STAGE]
GO

/****** Object:  Index [PK_aaCaremarkRxClaimDetailwContrived]    Script Date: 2/21/2018 3:08:49 PM ******/
ALTER TABLE [stage].[aaCaremarkRxClaimDetailwContrived] DROP CONSTRAINT [PK_aaCaremarkRxClaimDetailwContrived]
GO

SET ANSI_PADDING ON
GO

ALTER TABLE [stage].[aaCaremarkRxClaimDetailwContrived]
	ALTER COLUMN RecordStatusCode varchar(1) not null
GO

/****** Object:  Index [PK_aaCaremarkRxClaimDetailwContrived]    Script Date: 2/21/2018 3:08:49 PM ******/
ALTER TABLE [stage].[aaCaremarkRxClaimDetailwContrived] ADD  CONSTRAINT [PK_aaCaremarkRxClaimDetailwContrived] PRIMARY KEY NONCLUSTERED 
(
	[FileClaimID] ASC,
	[FULL_CLCL_ID] ASC,
	RecordStatusCode ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


