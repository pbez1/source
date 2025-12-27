USE FACETS
GO

/****** Object:  Table [dbo].[aaESIBillingPharmacy]    Script Date: 04/14/2011 10:20:26 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO

IF EXISTS (SELECT * 
           FROM   dbo.sysobjects 
           WHERE  id = object_id(N'dbo.aaESIBillingPharmacy') AND
                  OBJECTPROPERTY(id, N'IsTable') = 1)
   DROP TABLE   dbo.aaESIBillingPharmacy


CREATE TABLE  [dbo].[aaESIBillingPharmacy](
              [BillingPharmacyID]         [int]         IDENTITY(1,1) NOT NULL,
              [BillingFileHeaderID]       [int]         NOT NULL,
              [RecordType]                [varchar](1)  NULL,
              [ProcessorNumber]           [varchar](10) NULL,
              [BatchNumber]               [varchar](5)  NULL,
              [PharmacyNumber]            [varchar](15) NULL,
              [PharmacyName]              [varchar](20) NULL,
              [PharmacyAddr1]             [varchar](20) NULL,
              [PharmacyCity]              [varchar](18) NULL,
              [PharmacyState]             [varchar](2)  NULL,
              [PharmacyZip]               [varchar](9)  NULL,
              [PharmacyPhone]             [varchar](10) NULL,
              [PharmacyShortName]         [varchar](5)  NULL,
              [PharmacyShortAddr]         [varchar](2)  NULL,
              [PharmacyAddr2]             [varchar](22) NULL,
              [PharmacyCorpNbr]           [varchar](12) NULL,
              [PharmacyCorpName]          [varchar](25) NULL,
              [PharmacyCorpAddr1]         [varchar](22) NULL,
              [PharmacyCorpAddr2]         [varchar](22) NULL,
              [PharmacyCorpCity]          [varchar](18) NULL,
              [PharmacyCorpState]         [varchar](2)  NULL,
              [PharmacyCorpZip]           [varchar](9)  NULL,
              [FederalTaxNumber]          [varchar](9)  NULL,
              [InputFileSeqID]            [varchar](18) NULL,
              [CreatedBy]                 [varchar](50) NOT NULL,
              [CreatedDate]               [datetime]    NOT NULL,
              [ModifiedBy]                [varchar](50) NOT NULL,
              [ModifiedDate]              [datetime]    NOT NULL,
 CONSTRAINT   [pk_aaESIBillingPharmacy] PRIMARY KEY NONCLUSTERED 
              ([BillingPharmacyID] ASC) WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
              ) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[aaESIBillingPharmacy]  WITH CHECK ADD  CONSTRAINT [aaESIBillingPharmacy_aaESIBillingFileHeader_fk] FOREIGN KEY([BillingFileHeaderID])
REFERENCES  [dbo].[aaESIBillingFileHeader] ([BillingFileHeaderID])
GO

ALTER TABLE [dbo].[aaESIBillingPharmacy] CHECK CONSTRAINT [aaESIBillingPharmacy_aaESIBillingFileHeader_fk]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacy] ADD  CONSTRAINT [df_aaESIBillingPharmacyCreatedBy]  DEFAULT (suser_sname()) FOR [CreatedBy]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacy] ADD  CONSTRAINT [df_aaESIBillingPharmacyCreatedDate]  DEFAULT (getdate()) FOR [CreatedDate]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacy] ADD  CONSTRAINT [df_aaESIBillingPharmacyModifiedBy]  DEFAULT (suser_sname()) FOR [ModifiedBy]
GO

ALTER TABLE [dbo].[aaESIBillingPharmacy] ADD  CONSTRAINT [df_aaESIBillingPharmacyModifiedDate]  DEFAULT (getdate()) FOR [ModifiedDate]
GO

