USE [HPXR]
GO

/****** Object:  View [dbo].[vwMIPI_DATE_DIM]    Script Date: 4/13/2018 11:13:51 AM ******/
DROP VIEW IF EXISTS [dbo].vwMIPI_DATE_DIM
GO

/****** Object:  View [dbo].[vwMIPI_DATE_DIM]    Script Date: 4/13/2018 11:13:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].vwMIPI_DATE_DIM AS 
	select 
		DT_KEY as DT_KEY
		,[DATE_VALUE] AS [Date Value]
		,[YEAR_MONTH] AS [Year Month]
		,[YEAR_VALUE] AS [Year Value]
	from HPXR.dbo.DATE_DIM
GO


