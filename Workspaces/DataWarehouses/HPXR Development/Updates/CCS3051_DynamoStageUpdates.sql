USE [HPXR_STAGE]
GO

IF OBJECT_ID('ct.ct_dstor', 'U') IS NOT NULL
DROP TABLE [ct].[ct_dstor]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [ct].[ct_dstor] (
	[case_id] VARCHAR(40) NOT NULL,
	[from_id] VARCHAR(40) NOT NULL,
	[to_id] VARCHAR(40) NOT NULL,
	[dtype_id] VARCHAR(40) NOT NULL,
	[documentdef_id] VARCHAR(40) NULL,
	[status_value] [varchar](500) NULL,
	[status_description] [varchar](500) NULL,
	[status_id] VARCHAR(40) NULL,
	[item_when] [datetime] NOT NULL,
	[title] [varchar](255) NOT NULL,
	[item_attach] [varchar](255) NULL,
	[is_hiveitem] [bit] NOT NULL,
	[internal_doc] [bit] NOT NULL,
	[signed] [bit] NOT NULL,
	[signed_by] VARCHAR(40) NOT NULL,
	[signed_by_display] [varchar](65) NULL,
	[signed_when] [datetime] NOT NULL,
	[signature_captured] [bit] NULL,
	[external_id] VARCHAR(40) NULL,
	[external_id2] [varchar](50) NULL,
	[external_id3] [varchar](50) NULL,
	[record_parent_id] VARCHAR(40) NULL,
	[record_parent_type] VARCHAR(40) NULL,
	[parent_link_id] VARCHAR(40) NULL,
	[grandparent_link_id] VARCHAR(40) NULL,
	[provisional_save] [bit] NULL,
	[ct_id] VARCHAR(40) NOT NULL,
	[ct_user] VARCHAR(64) NOT NULL,
	[ct_user_id] VARCHAR(40) NULL,
	[ct_create] DATETIME NOT NULL,
	[ct_update] DATETIME NOT NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO
