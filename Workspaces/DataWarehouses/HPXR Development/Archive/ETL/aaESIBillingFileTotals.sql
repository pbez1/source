USE FACETS
GO

/****** Object:  Table [dbo].[aaESIBillingFileTotals]    Script Date: 04/14/2011 10:19:49 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF EXISTS (SELECT * 
           FROM   dbo.sysobjects 
           WHERE  id = object_id(N'dbo.aaESIBillingFileTotals') AND
                  OBJECTPROPERTY(id, N'IsTable') = 1)
   DROP TABLE   dbo.aaESIBillingFileTotals


CREATE TABLE [dbo].[aaESIBillingFileTotals]
             ([BillingFileTotalsID]       [int] IDENTITY(1,1) NOT NULL,
              [BillingFileHeaderID]       [int]         NOT NULL,
              [RecordType]                [varchar](1)  NULL,
              [ProcessorNumber]           [varchar](10) NULL,
              [BatchNumber]               [varchar](5)  NULL,
              [PharmacyCount]             [int]         NULL,
              [ClaimCount]                [int]         NULL,
              [BilledTotal]               [money]       NULL,
              [FeeTotal]                  [money]       NULL,
              [InputFileSeqID]            [varchar](18) NULL,
              [CreatedBy]                 [varchar](50) NOT NULL,
              [CreatedDate]               [datetime]    NOT NULL,
              [ModifiedBy]                [varchar](50) NOT NULL,
              [ModifiedDate]              [datetime]    NOT NULL, 
 CONSTRAINT   [pk_aaESIBillingFileTotals] PRIMARY KEY NONCLUSTERED 
              ([BillingFileTotalsID] ASC) WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
             ) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[aaESIBillingFileTotals]  WITH CHECK ADD  CONSTRAINT [aaESIBillingFileTotals_aaESIBillingFileHeader_fk] FOREIGN KEY([BillingFileHeaderID])
REFERENCES  [dbo].[aaESIBillingFileHeader] ([BillingFileHeaderID])
GO

ALTER TABLE [dbo].[aaESIBillingFileTotals] ADD  CONSTRAINT [df_aaESIBillingFileTotals_CreatedBy]    DEFAULT (suser_sname()) FOR [CreatedBy]
GO

ALTER TABLE [dbo].[aaESIBillingFileTotals] ADD  CONSTRAINT [df_aaESIBillingFileTotals_CreatedDate]  DEFAULT (getdate())     FOR [CreatedDate]
GO

ALTER TABLE [dbo].[aaESIBillingFileTotals] ADD  CONSTRAINT [df_aaESIBillingFileTotals_ModifiedBy]   DEFAULT (suser_sname()) FOR [ModifiedBy]
GO

ALTER TABLE [dbo].[aaESIBillingFileTotals] ADD  CONSTRAINT [df_aaESIBillingFileTotals_ModifiedDate] DEFAULT (getdate())     FOR [ModifiedDate]
GO

