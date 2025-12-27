USE FACETS
GO

/****** Object:  Table [dbo].[aaESIBillingPharmacyTotals]    Script Date: 04/14/2011 10:19:49 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO


IF EXISTS (SELECT * 
           FROM   dbo.sysobjects 
           WHERE  id = object_id(N'dbo.aaESIBillingPharmacyTotals') AND
                  OBJECTPROPERTY(id, N'IsTable') = 1)
   DROP TABLE   dbo.aaESIBillingPharmacyTotals


CREATE TABLE [dbo].[aaESIBillingPharmacyTotals]
             ([BillingPharmacyTotalsID]   [int] IDENTITY(1,1) NOT NULL,
              [BillingPharmacyID]         [int]         NOT NULL,
              [RecordType]                [varchar](1)  NULL,
              [ProcessorNumber]           [varchar](10) NULL,
              [BatchNumber]               [varchar](5)  NULL,
              [ClaimCount]                [int]         NULL,
              [BilledTotal]               [money]       NULL,
              [FeeTotal]                  [money]       NULL,
              [InputFileSeqID]            [varchar](18) NULL,
              [CreatedBy]                 [varchar](50) NOT NULL,
              [CreatedDate]               [datetime]    NOT NULL,
              [ModifiedBy]                [varchar](50) NOT NULL,
              [ModifiedDate]              [datetime]    NOT NULL, 
 CONSTRAINT   [pk_aaESIBillingPharmacyTotals] PRIMARY KEY NONCLUSTERED 
              ([BillingPharmacyTotalsID] ASC) WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
             ) ON [PRIMARY]
GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyTotals]  WITH CHECK ADD  CONSTRAINT [aaESIBillingPharmacyTotals_aaESIBillingPharmacy_fk] FOREIGN KEY([BillingPharmacyID])
REFERENCES  [dbo].[aaESIBillingPharmacy] ([BillingPharmacyID])
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyTotals] ADD  CONSTRAINT [df_aaESIBillingPharmacyTotals_CreatedBy]    DEFAULT (suser_sname()) FOR [CreatedBy]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyTotals] ADD  CONSTRAINT [df_aaESIBillingPharmacyTotals_CreatedDate]  DEFAULT (getdate())     FOR [CreatedDate]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyTotals] ADD  CONSTRAINT [df_aaESIBillingPharmacyTotals_ModifiedBy]   DEFAULT (suser_sname()) FOR [ModifiedBy]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacyTotals] ADD  CONSTRAINT [df_aaESIBillingPharmacyTotals_ModifiedDate] DEFAULT (getdate())     FOR [ModifiedDate]
GO

