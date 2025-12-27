USE FACETS
GO

/****** Object:  Table [dbo].[aaESIBillingFileHeader]    Script Date: 04/14/2011 10:19:49 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
IF EXISTS (SELECT * 
           FROM   dbo.sysobjects 
           WHERE  id = object_id(N'dbo.aaESIBillingFileHeader') AND
                  OBJECTPROPERTY(id, N'IsTable') = 1)
   DROP TABLE   dbo.aaESIBillingFileHeader

CREATE TABLE [dbo].[aaESIBillingFileHeader]
             ([BillingFileHeaderID] [int] IDENTITY(1,1) NOT NULL,
              [RecordType]          [varchar](1)  NULL,
              [ProcessorNumber]     [varchar](10) NULL,
              [BatchNumber]         [varchar](5)  NULL,
              [ProcessorName]       [varchar](20) NULL,
              [ProcessorAddress]    [varchar](20) NULL,
              [ProcessorCity]       [varchar](18) NULL,
              [ProcessorState]      [varchar](2)  NULL,
              [ProcessorZipCode]    [varchar](9)  NULL,
              [ProcessorPhone]      [varchar](10) NULL,
              [FileCreateDt]        [varchar](8)  NULL,
              [ThirdPartyClaimType] [varchar](1)  NULL,
              [Version]             [varchar](2)  NULL,
              [MasterCarrier]       [varchar](4)  NULL,
              [SubCarrier]          [varchar](4)  NULL,
              [InputFileSeqID]      [varchar](18) NULL,
              [CreatedBy]           [varchar](50) NOT NULL,
              [CreatedDate]         [datetime]    NOT NULL,
              [ModifiedBy]          [varchar](50) NOT NULL,
              [ModifiedDate]        [datetime]    NOT NULL,
 
 CONSTRAINT   [pk_aaESIBillingFileHeader] PRIMARY KEY NONCLUSTERED 
              ([BillingFileHeaderID] ASC) WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
             ) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[aaESIBillingFileHeader] ADD  CONSTRAINT [df_aaESIBillingFileHeader_CreatedBy]    DEFAULT (suser_sname()) FOR [CreatedBy]
GO

ALTER TABLE [dbo].[aaESIBillingFileHeader] ADD  CONSTRAINT [df_aaESIBillingFileHeader_CreatedDate]  DEFAULT (getdate())     FOR [CreatedDate]
GO

ALTER TABLE [dbo].[aaESIBillingFileHeader] ADD  CONSTRAINT [df_aaESIBillingFileHeader_ModifiedBy]   DEFAULT (suser_sname()) FOR [ModifiedBy]
GO

ALTER TABLE [dbo].[aaESIBillingFileHeader] ADD  CONSTRAINT [df_aaESIBillingFileHeader_ModifiedDate] DEFAULT (getdate())     FOR [ModifiedDate]
GO

