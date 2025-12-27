USE [HPXR]
GO

/****** Object:  View [dbo].[vwMIPI_GROUP_SUBGRP_DIM]    Script GROUP_SUBGRP: 4/13/2018 11:13:51 AM ******/
DROP VIEW IF EXISTS [dbo].vwMIPI_GROUP_SUBGRP_DIM
GO

/****** Object:  View [dbo].[vwMIPI_GROUP_SUBGRP_DIM]    Script GROUP_SUBGRP: 4/13/2018 11:13:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].vwMIPI_GROUP_SUBGRP_DIM AS 
	select 
		GRP_SUBGRP_KEY as GRP_SUBGRP_KEY
		 ,[AREA_CD] AS [Area Cd]
		,[AREA_DESC] AS [Area Desc]
		,[GRP_ID] AS [Grp Id (Group)]
		,replace(replace(replace([GRP_NAME],'&','and'),')',''),'(','') AS [Grp Name]
		,replace(replace(replace([GRP_POLICY_NAME],'&','and'),')',''),'(','') AS [Grp Policy Name]
		,[SUBGRP_ID] AS [Subgrp Id]
		,[SUBGRP_NAME] AS [Subgrp Name]
		,[GRP_POLICY_NAME] as [Policy Name]
		,[POLICY_NUM] as [Policy Number]
		,replace(replace(replace([GRP_NAME],'&','and'),')',''),'(','') + ' - ' + [GRP_ID] as [Group Name - ID]
		,replace(replace(replace([GRP_POLICY_NAME],'&','and'),')',''),'(','') + ' - ' + [POLICY_NUM] as [Policy Name - Number]
	from HPXR.dbo.GROUP_SUBGRP_DIM
	
GO