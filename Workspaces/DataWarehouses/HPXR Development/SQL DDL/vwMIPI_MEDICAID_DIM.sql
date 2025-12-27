USE [HPXR]
GO

/****** Object:  View [dbo].[vwMIPI_MEDICAID_DIM]    Script MEDICAID: 4/13/2018 11:13:51 AM ******/
DROP VIEW IF EXISTS [dbo].vwMIPI_MEDICAID_DIM
GO

/****** Object:  View [dbo].[vwMIPI_MEDICAID_DIM]    Script MEDICAID: 4/13/2018 11:13:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].vwMIPI_MEDICAID_DIM AS 
	select 
		MEDICAID_KEY as MEDICAID_KEY
		,[APD_IND] AS [APD Indicator]
		,[FOSTER_ADOPT_IND] AS [Foster/Adopt Indicator]
		,[ICCS_ENCC_IND] AS [ICCS/ENCC Indicator]
		,[PERC_CD] AS [PERC Code]
		,[PERC_DESC] AS [PERC Description]
		,[PHP_CD] AS [PHP Code]
		,[PHP_DESC] AS [PHP Description]
		,[RATE_CATEGORY_CD] AS [Rate Category Code]
		,[RATE_CATEGORY_DESC] AS [Rate Category Description]
		,[SNRG_CD] AS [SNRG Code]
		,[SNRG_DESC] AS [SNRG Description]
	from HPXR.dbo.MEDICAID_DIM
GO


