-- =============================================
-- Author:		Matt Adams
-- Create date: 4/7/2020
-- Description:	Stores surrogate key values of HPXR for unit testing
-- Change Log
-- Date			User			Description of Change
-- 2020-04-07	Matt Adams		Initial Creation
-- =============================================
use AUX_DATA

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
drop TABLE if exists [bi].[UT_SurrogateLengths]
go 


CREATE TABLE [bi].[UT_SurrogateLengths](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[Db] [varchar](255) NULL,
	[TabSchema] [varchar](255) NULL,
	[TabName] [varchar](255) NULL,
	[ColName] [varchar](255) NULL,
	[MaximumValue] [bigint] NULL,
	[MinimumValue] [bigint] NULL,
	[PercentUsed] [decimal](5, 2) NULL,
	[DatetimeAdded] [datetime] NOT NULL,
	[Active] [varchar](1) NULL
) ON [PRIMARY]
GO
