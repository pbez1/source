
--====================================================================
-- Script: CCS1993_CommissionDim_Additions.sql
-- Develop Date: 2/14/2013
-- Developer: Jody Pilsworth
-- 
-- Change Log:
-- Date			Developer	Description
-------------------------------------------------------------
-- 02/14/2013	JEP			Created
-- 
--====================================================================


USE HPXR
GO

-- Add additional fields to stage.CDC_CODE_COSM
--=============================================

ALTER TABLE stage.CDC_CODE_COSM
ADD CODE_SOURCE_DTM datetime not null
GO

--ALTER TABLE stage.CDC_CODE_COSM
--ALTER COLUMN CODE_SOURCE_DTM datetime not null
--GO

ALTER TABLE stage.CDC_CODE_COSM
ADD COSC_DESC varchar(70) null
GO


-- Add additional fields to dbo.COMMISSION_DIM
--=============================================

-- CODECOST_PCT AS COMM_PCT
-- CODE.COST_AMT AS COMM_FLAT_AMT

ALTER TABLE dbo.COMMISSION_DIM
ADD COMM_SCHED_PCT Decimal(18,6) NULL
GO

ALTER TABLE dbo.COMMISSION_DIM
ADD COMM_SCHED_FLAT_AMT money NULL
GO


--Select Top 500 * From dbo.COMMISSION_DIM


-- Update to new fields in dbo.COMMISSION_DIM
-- ==========================================

-- DROP TABLE #TEMP_UPDATE
SELECT DISTINCT 
	C.COAR_ID AS COAR_ID
	,C.COSC_CALC_METH AS COSC_CALC_METH
	,C.PDBL_ID AS PDBL_ID
	,C.COSC_ID AS COSC_ID
	,C.CODE_SOURCE AS CODE_SOURCE
	-- New Fields
	,A.COST_PCT AS COST_PCT
	,A.COST_AMT AS COST_AMT
	,A.COSC_DESC AS COSC_DESC
INTO #TEMP_UPDATE
FROM
	FACETS.dbo.CDS_CODE_COCE_DET AS C
		LEFT JOIN
		(
			SELECT DISTINCT 
				CODE.COSC_ID AS COSC_ID
				-- New Fields
				--,CODE.COST_FROM_AMT AS COST_FROM_AMT		--No positive entries, excluding
				,CASE WHEN CODE.COST_PCT > 0 THEN (CODE.COST_PCT*1.0)/10000 ELSE CODE.COST_PCT END AS COST_PCT
				,CODE.COST_AMT
				,COSC.COSC_DESC
			FROM 
				FACETS.dbo.CDS_CODE_COCE_DET AS CODE
					Inner Join 
					(
						Select COSC_ID,MAX(CODE_SOURCE_DTM) AS MAX_CODE_SOURCE_DTM
						From FACETS.dbo.CDS_CODE_COCE_DET
						Group By COSC_ID
					) AS MX
					ON CODE.COSC_ID = MX.COSC_ID AND CODE.CODE_SOURCE_DTM = MX.MAX_CODE_SOURCE_DTM
					Left Join FACETS.dbo.CMC_COSC_COMM_SCHD AS COSC ON CODE.COSC_ID = COSC.COSC_ID
		) AS A
		ON C.COSC_ID = A.COSC_ID
GO

UPDATE CD
SET COMM_SCHED_PCT = U.COST_PCT, COMM_SCHED_FLAT_AMT = U.COST_AMT
--SELECT CD.*,U.COST_PCT,U.COST_AMT
FROM dbo.COMMISSION_DIM AS CD
	Inner Join #TEMP_UPDATE AS U
		ON CD.ARNGMT_ID = U.COAR_ID
			AND CD.CALC_MTHD_CD = U.COSC_CALC_METH
			AND CD.BILL_COMPNT_ID = U.PDBL_ID
			AND CD.SCHED_ID = U.COSC_ID
			AND CD.COMM_SRC_CD = U.CODE_SOURCE
GO
