USE [HPXR]
GO

/****** Object:  View [dbo].[vwMIPI_PROVIDER_DIM]    Script Date: 4/13/2018 11:13:51 AM ******/
DROP VIEW IF EXISTS [dbo].vwMIPI_PROVIDER_DIM
GO

/****** Object:  View [dbo].[vwMIPI_PROVIDER_DIM]    Script Date: 4/13/2018 11:13:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].vwMIPI_PROVIDER_DIM AS 
	select 
		[PROV_KEY] as [PROV_KEY]
		,[PROV_SRCKEY] as [Prov Srckey]
		,replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace(
		replace([PROV_NAME]
		,'/',' ')
		,'\',' ')
		,'-',' ')
		,'*',' ')
		,'!',' ')
		,'%',' ')
		,'#',' ')
		,'(',' ')
		,')',' ')
		,';',' ')
		,':',' ')
		,'&',' ')
		,'?',' ')
		,'$',' ')
		,'[',' ')
		,']',' ')
		,'+',' ') as [Prov Name]
		,[PRIM_SPEC_CD]	 as [Prim Spec Cd]
		,[PRIM_SPEC_DESC] as [Prim Spec Desc]
		,[PRIM_SPEC2_CD] as [Prim Spec2 Cd]
		,[PRIM_SPEC2_DESC] as [Prim Spec2 Desc]
		,[NATL_PROV_ID] as [Natl Prov Id]
		,[TAX_ID] as [Tax ID]
		,[PRIM_CITY_NAME] as [Prim City Name]
		,[PRIM_COUNTY] as [Prim County]
		,[PRIM_STATE_CD] as [Prim State Cd]
	from HPXR.dbo.PROVIDER_DIM
GO


