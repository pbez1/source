USE [HPXR]
GO

/****** Object:  View [dbo].[vwMIPI_PLAN_DIM]    Script PLAN: 4/13/2018 11:13:51 AM ******/
DROP VIEW IF EXISTS [dbo].vwMIPI_PLAN_DIM
GO

/****** Object:  View [dbo].[vwMIPI_PLAN_DIM]    Script PLAN: 4/13/2018 11:13:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].vwMIPI_PLAN_DIM AS 
	select 
		PLAN_KEY as PLAN_KEY
		,[CLASS_PLAN_DESC] AS [Class Plan Desc]
		,[CLASS_PLAN_ID] AS [Class Plan Id]
	from HPXR.dbo.PLAN_DIM
GO


