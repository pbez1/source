USE [HPXR]
GO

/****** Object:  View [dbo].[vwMIPI_PROV_SUPER_GRP_DIM]   Script Date: 4/13/2018 11:13:51 AM ******/
DROP VIEW IF EXISTS [dbo].[vwMIPI_PROV_SUPER_GRP_DIM]
GO

/****** Object:  View [dbo].[vwMIPI_PROV_SUPER_GRP_DIM]    Script Date: 4/13/2018 11:13:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[vwMIPI_PROV_SUPER_GRP_DIM] AS 
	select 
		PROV_SUPER_GRP_KEY as PROV_SUPER_GRP_KEY
		,[SUPER_GRP_SRCKEY] as [Super Grp Srckey]
		,[SUPER_GRP_NAME] AS [Super Grp Name]
		,[STATE_CD] AS [State Cd]
	from HPXR.dbo.PROV_SUPER_GRP_DIM
GO


