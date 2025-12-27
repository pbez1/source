if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PR_POST_LOAD_COMMISSION_FACT_UPDATE]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PR_POST_LOAD_COMMISSION_FACT_UPDATE]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE Procedure PR_POST_LOAD_COMMISSION_FACT_UPDATE

AS 

-- =====================================================
-- Procedure Name: PR_POST_LOAD_COMMISSION_FACT_UPDATE
-- Date Created: 7/14/2008
-- Created By: Jody Pilsworth
--
-- Purpose: Temporary SP to update COMMSSION_FACT when
--			it is not truncated and reloaded; resets
--			several key fields - COMM_KEY, BAT_KEY, COMMENT_KEY
-- ** Currently as post sql on m_COMM_ENTITY_DIM
--
-- Change Log:
-- 08/06/2008	Jody Pilsworth	Added update to COMM_PAYEE_KEY
--
-- =====================================================


--Select * 
--Into dbo.COMMISSION_FACT_Backup_20080806
--From dbo.COMMISSION_FACT

-- Checking
--Select * From HPXR.dbo.BAT_DIM Where BAT_ID IN ('505688','2342337')
--Select * From HPXR.stage.BAT_DIM_LOOKUP Where BAT_KEY = 13351
--Select * From HPXR.stage.COMMENT_DIM_LOOKUP
--Select * From HPXR.stage.COMMISSION_DIM_LOOKUP
--Select Min(PAYEE_KEY), Max(PAYEE_KEY) From HPXR.dbo.PAYEE_DIM Where PAYEE_KEY <> 0
--Select Min(CF.COMM_PAYEE_KEY), Max(CF.COMM_PAYEE_KEY) From HPXR.dbo.COMMISSION_FACT AS CF
--Select INS_AUDIT_KEY, UPD_AUDIT_KEY, count(*) From HPXR.dbo.PAYEE_DIM Group By INS_AUDIT_KEY, UPD_AUDIT_KEY

-- Commission_Fact Updates: BAT_KEY
Update HPXR.dbo.COMMISSION_FACT
Set BAT_KEY = BD.BAT_KEY
--Select
--	CF.BAT_KEY
--	,L.BAT_ID
--	,BD.BAT_KEY
From 
	HPXR.dbo.COMMISSION_FACT AS CF
	  Inner Join HPXR.stage.BAT_DIM_LOOKUP AS L
		ON CF.BAT_KEY = L.BAT_KEY
	  Inner Join HPXR.dbo.BAT_DIM AS BD
		ON L.BAT_ID = BD.BAT_ID

-- Checking for Dups
--Select
--	CF.COMM_FACETS_LOB_KEY
--	,CF.COMM_PAYEE_KEY
--	,CF.BAT_KEY
--	,CF.COMMENT_KEY
--	,CF.COMM_SEQ_NUM
--	,CF.FACETS_SRC_CD
--	,Count(*)
----	,CF.BAT_KEY
----	,L.BAT_ID
----	,BD.BAT_KEY
--From 
--	HPXR.dbo.COMMISSION_FACT AS CF
--	  Inner Join HPXR.stage.BAT_DIM_LOOKUP AS L
--		ON CF.BAT_KEY = L.BAT_KEY
--	  Inner Join HPXR.dbo.BAT_DIM AS BD
--		ON L.BAT_ID = BD.BAT_ID
----Where
----	CF.COMM_FACETS_LOB_KEY = 1163
----	And CF.COMM_PAYEE_KEY = 153312
----	And CF.BAT_KEY = 13351
----	And CF.COMMENT_KEY = 155996
----	And CF.COMM_SEQ_NUM = 91
----	And CF.FACETS_SRC_CD = 'CODE'
--Group By
--	CF.COMM_FACETS_LOB_KEY
--	,CF.COMM_PAYEE_KEY
--	,CF.BAT_KEY
--	,CF.COMMENT_KEY
--	,CF.COMM_SEQ_NUM
--	,CF.FACETS_SRC_CD
--Having Count(*) > 1


-- Commission_Fact Updates: COMMENT_KEY
Update HPXR.dbo.COMMISSION_FACT
Set COMMENT_KEY = CD.COMMENT_KEY
--Select
--	CF.COMMENT_KEY
--	,L.COMMENT_SRCKEY
--	,L.COMMENT_ID
--	,CD.COMMENT_KEY
From 
	HPXR.dbo.COMMISSION_FACT AS CF
	  Inner Join HPXR.stage.COMMENT_DIM_LOOKUP AS L
		ON CF.COMMENT_KEY = L.COMMENT_KEY
	  Inner Join HPXR.dbo.COMMENT_DIM AS CD
		ON L.COMMENT_ID = CD.COMMENT_ID

-- Commission_Fact Updates: COMM_PAYEE_KEY
Update HPXR.dbo.COMMISSION_FACT
Set COMM_PAYEE_KEY = CD.COMMENT_KEY
--Select
--	CF.COMMENT_KEY
--	,L.COMMENT_SRCKEY
--	,L.COMMENT_ID
--	,CD.COMMENT_KEY
From 
	HPXR.dbo.COMMISSION_FACT AS CF
	  Inner Join HPXR.stage.COMMENT_DIM_LOOKUP AS L
		ON CF.COMM_PAYEE_KEY = L.COMMENT_KEY
	  Inner Join HPXR.dbo.COMMENT_DIM AS CD
		ON L.COMMENT_ID = CD.COMMENT_ID


-- Commission_Fact Updates: COMM_KEY from COSS Grain
Update HPXR.dbo.COMMISSION_FACT
Set COMM_KEY = CD.COMM_KEY
--Select
--	CF.COMM_KEY
--	,CD.COMM_KEY
From 
	HPXR.dbo.COMMISSION_FACT AS CF
	  Inner Join HPXR.stage.COMMISSION_DIM_LOOKUP AS L
		ON CF.COMM_KEY = L.COMM_KEY
	  Inner Join HPXR.dbo.COMMISSION_DIM AS CD
		ON L.ARNGMT_ID = CD.ARNGMT_ID
			AND L.COMM_TYPE_CD = CD.COMM_TYPE_CD
			AND L.COMM_RSN_CD = CD.COMM_RSN_CD
Where CF.FACETS_SRC_CD = 'COSS'

-- Commission_Fact Updates: COMM_KEY from CODE Grain
Update HPXR.dbo.COMMISSION_FACT
Set COMM_KEY = CD.COMM_KEY
--Select
--	CF.COMM_KEY
--	,CD.COMM_KEY
From 
	HPXR.dbo.COMMISSION_FACT AS CF
	  Inner Join HPXR.stage.COMMISSION_DIM_LOOKUP AS L
		ON CF.COMM_KEY = L.COMM_KEY
	  Inner Join HPXR.dbo.COMMISSION_DIM AS CD
		ON L.ARNGMT_ID = CD.ARNGMT_ID
			AND L.SCHED_ID = CD.SCHED_ID
			AND L.BILL_COMPNT_ID = CD.BILL_COMPNT_ID
			AND L.CALC_MTHD_CD = CD.CALC_MTHD_CD
			AND L.COMM_TYPE_CD = CD.COMM_TYPE_CD
Where CF.FACETS_SRC_CD = 'CODE'
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

