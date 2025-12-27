USE [HPXR]
GO

/****** Object:  View [dbo].[vwMEDICAID_DIM]    Script Date: 12/20/2019 2:08:58 PM ******/
DROP VIEW IF EXISTS [dbo].[vwMEDICAID_DIM]
GO

/****** Object:  View [dbo].[vwMEDICAID_DIM]    Script Date: 12/20/2019 2:08:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[vwMEDICAID_DIM] AS 
	Select 
	[PHP_CD]
	,[PHP_DESC]
	,[RATE_CATEGORY_CD]
	,[RATE_CATEGORY_DESC]
	,[PERC_CD]
	,[PERC_DESC]
	,[SNRG_CD]
	,[SNRG_DESC]
	,[FOSTER_ADOPT_IND]
	,[ICCS_ENCC_IND]
	,[APD_IND]
	,[INS_AUDIT_KEY]
	,[UPD_AUDIT_KEY]
	,case left(PHP_CD,1)
		when 'A' then 'A'
		when 'E' then 'B'
		when 'J' then 'E'
		when 'N' then 'G'
		else ''
	end as CCO_TYPE_CD
	,case left(PHP_CD,1)
		when 'A' then 'Physical, Behavioral and Oral Health'
		when 'E' then 'Physical and Behavioral Health'
		when 'J' then 'Behavioral Health Only'
		when 'N' then 'Behavioral and Oral Health'
		else ''
	end as CCO_TYPE_DESC

	From HPXR.dbo.MEDICAID_DIM
GO

