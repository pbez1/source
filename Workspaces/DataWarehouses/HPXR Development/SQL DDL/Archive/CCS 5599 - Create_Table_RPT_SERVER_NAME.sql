USE HPXR
GO

/*************************************************************
Created by: Kelsang Milob
Created on: 08/11/2016
Purpose:	Holds server names that need to be referenced in
			code against @@SERVERNAME. The initual use
			is to stop reports from running if they are
			running against standby. This is used in THE
			RPT ASO STOP LOSS SINGLE SOURCE report. The
			Stored Procedure is in ReportAux and is called
			dbo.spPopulate_RPT_ASO_STOP_LOSS_SINGLE_SOURCE
**************************************************************/
IF OBJECT_ID('dbo.RPT_SERVER_NAME', 'U') IS NOT NULL
  DROP TABLE  dbo.RPT_SERVER_NAME; 

GO

CREATE TABLE [dbo].[RPT_SERVER_NAME](
	[RPT_SERVER_NAME_KEY] [int] NOT NULL,
	[SERVER_NAME] [varchar](1000) NOT NULL,
	[SERVER_TYPE] [varchar](50) NOT NULL,
 CONSTRAINT [PK_RPT_SERVER_NAME] PRIMARY KEY CLUSTERED 
(
	[RPT_SERVER_NAME_KEY] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



