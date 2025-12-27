USE [ReportAux]
GO

/****** Object:  StoredProcedure [dbo].[spEM_PercentElectronicByMedia]    Script Date: 12/06/2011 10:47:45 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spEM_PercentElectronicByMedia]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[spEM_PercentElectronicByMedia]
GO

USE [ReportAux]
GO

/****** Object:  StoredProcedure [dbo].[spEM_PercentElectronicByMedia]    Script Date: 12/06/2011 10:47:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ************************************************************************
-- Procedure Name: dbo.spEM_PercentElectronicByMedia		
-- Creation Date: 2012-02-08						
-- Copyright: PacificSource					
-- Written by: James Hanson				

--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	2016-09-02	James Hanson	Intial creation of sproc.
--	2016-09-02	James Hanson	Based off of sproc named spElectronicAndPaperClaimCounts
--								Tweaked to pull in LOBs requested
--								
--								
-- ************************************************************************
--exec spEM_PercentElectronicByMedia '1/1/2016','1/31/2016'
CREATE PROCEDURE [dbo].[spEM_PercentElectronicByMedia]
	@pBeginDate datetime,
	@pEndDate datetime
AS
BEGIN

	set nocount on

	SELECT DISTINCT
             Business.CICI_ID,
             T1.ClaimMonth,
             T1.ClaimYear,
             SUM(ISNULL(T2.DentalClaimCount,0)) AS ElecDentalClaimCount,
             SUM(ISNULL(T3.DentalClaimCount,0)) AS ManualDentalClaimCount,
             SUM(ISNULL(T4.DentalClaimCount,0)) AS OCRDentalClaimCount,
             SUM(ISNULL(T2.HospitalClaimCount,0)) AS ElecHospitalClaimCount,
             SUM(ISNULL(T3.HospitalClaimCount,0)) AS ManualHospitalClaimCount,
             SUM(ISNULL(T4.HospitalClaimCount,0)) AS OCRHospitalClaimCount,
             SUM(ISNULL(T2.PhysicianClaimCount,0)) AS ElecPhysicianClaimCount,
             SUM(ISNULL(T3.PhysicianClaimCount,0)) AS ManualPhysicianClaimCount,
             SUM(ISNULL(T4.PhysicianClaimCount,0)) AS OCRPhysicianClaimCount,
			 SUM(T2.DentalClaimCount+T3.DentalClaimCount+T4.DentalClaimCount
				+ T2.HospitalClaimCount+T3.HospitalClaimCount+T4.HospitalClaimCount
				+ T2.PhysicianClaimCount+T3.PhysicianClaimCount+T4.PhysicianClaimCount
				) as TotalClaimCount

	INTO #ElecClaims
       FROM
             (
                    SELECT DISTINCT
                           CASE
                                 WHEN GRP.GRGR_ID = 'N0010008' THEN 'Clear One Portability'
                                 ELSE GRP.CICI_ID
                           END AS CICI_ID,
						   
                           month(CLM.CLCL_INPUT_DT) AS ClaimMonth,
                           year(CLM.CLCL_INPUT_DT) AS ClaimYear
                    FROM
                           FACETS.dbo.CMC_GRGR_GROUP GRP
                           INNER JOIN FACETS.dbo.CMC_CLCL_CLAIM CLM ON CLM.GRGR_CK = GRP.GRGR_CK
                    WHERE
                           CLM.CLCL_ID LIKE '%00'
                           AND CLM.CLCL_INPUT_DT BETWEEN @pBeginDate AND @pEndDate
             ) T1
             INNER JOIN (
                    SELECT DISTINCT
                           CASE
                                 WHEN BUS_LINE = 'Clear One Portability'
                                 THEN 'Clear One Portability'
                                 ELSE GSD.CLIENT_ID
                           END AS CICI_ID,
                           CASE WHEN BUS_LINE = 'Exchange' THEN 'PacificSource' ELSE BUS_LINE END AS REPORT_BUS_LINE
                    FROM
                           HPXR.dbo.GROUP_SUBGRP_DIM GSD
             ) Business ON T1.CICI_ID = Business.CICI_ID
             LEFT JOIN (
                    SELECT
                           CASE
                                 WHEN GRP.GRGR_ID = 'N0010008' THEN 'Clear One Portability'
                                 ELSE GRP.CICI_ID
                           END AS CICI_ID,
                           month(CLM.CLCL_INPUT_DT) AS ClaimMonth,
                           year(CLM.CLCL_INPUT_DT) AS ClaimYear,
                           SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'D' THEN 1 ELSE 0 END) AS DentalClaimCount,
                           SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'H' THEN 1 ELSE 0 END) AS HospitalClaimCount,
                           SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'M' THEN 1 ELSE 0 END) AS PhysicianClaimCount
                    FROM
                           FACETS.dbo.CMC_GRGR_GROUP GRP
                           INNER JOIN FACETS.dbo.CMC_CLCL_CLAIM CLM ON CLM.GRGR_CK = GRP.GRGR_CK
                    WHERE 
                           SUBSTRING(CLM.CLCL_ID,3,1)  = '7'
                           AND CLM.CLCL_MICRO_ID = ''
                           AND CLM.CLCL_CUR_STS <> '81'
									AND CLM.CLCL_CUR_STS <> '89'
                           AND CLM.CLCL_ID LIKE '%00'
                           AND CLM.CLCL_INPUT_DT BETWEEN @pBeginDate AND @pEndDate
                    GROUP BY
                           CASE
                                 WHEN GRP.GRGR_ID = 'N0010008' THEN 'Clear One Portability'
                                 ELSE GRP.CICI_ID
                           END,
                           month(CLM.CLCL_INPUT_DT),
                           year(CLM.CLCL_INPUT_DT)
             ) T2 ON T1.ClaimMonth = T2.ClaimMonth
                           AND T1.ClaimYear = T2.ClaimYear
                           AND T1.CICI_ID = T2.CICI_ID
             LEFT JOIN (
                    SELECT
                           CASE
                                 WHEN GRP.GRGR_ID = 'N0010008' THEN 'Clear One Portability'
                                 ELSE GRP.CICI_ID
                           END AS CICI_ID,
                           month(CLM.CLCL_INPUT_DT) AS ClaimMonth,
                           year(CLM.CLCL_INPUT_DT) AS ClaimYear,
                           SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'D' THEN 1 ELSE 0 END) AS DentalClaimCount,
                           SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'H' THEN 1 ELSE 0 END) AS HospitalClaimCount,
                           SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'M' THEN 1 ELSE 0 END) AS PhysicianClaimCount
                    FROM
                           FACETS.dbo.CMC_GRGR_GROUP GRP
                           INNER JOIN FACETS.dbo.CMC_CLCL_CLAIM CLM ON CLM.GRGR_CK = GRP.GRGR_CK
                    WHERE 
                           SUBSTRING(CLM.CLCL_ID,3,1) IN ('0','1','2','3','5')
                           AND CLM.CLCL_CUR_STS <> '81'
									AND CLM.CLCL_CUR_STS <> '89'
                           AND CLM.CLCL_ID LIKE '%00'
                           AND CLM.CLCL_INPUT_DT BETWEEN @pBeginDate AND @pEndDate
                    GROUP BY
                           CASE
                                 WHEN GRP.GRGR_ID = 'N0010008' THEN 'Clear One Portability'
                                 ELSE GRP.CICI_ID
                           END,
                           month(CLM.CLCL_INPUT_DT),
                           year(CLM.CLCL_INPUT_DT)
             ) T3 ON T1.ClaimMonth = T3.ClaimMonth
                           AND T1.ClaimYear = T3.ClaimYear
                           AND T1.CICI_ID = T3.CICI_ID
             LEFT JOIN (
                    SELECT
                           CASE
                                 WHEN GRP.GRGR_ID = 'N0010008' THEN 'Clear One Portability'
                                 ELSE GRP.CICI_ID
                           END AS CICI_ID,
                           month(CLM.CLCL_INPUT_DT) AS ClaimMonth,
                           year(CLM.CLCL_INPUT_DT) AS ClaimYear,
                           SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'D' THEN 1 ELSE 0 END) AS DentalClaimCount,
                           SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'H' THEN 1 ELSE 0 END) AS HospitalClaimCount,
                           SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'M' THEN 1 ELSE 0 END) AS PhysicianClaimCount
                    FROM
                           FACETS.dbo.CMC_GRGR_GROUP GRP
                           INNER JOIN FACETS.dbo.CMC_CLCL_CLAIM CLM ON CLM.GRGR_CK = GRP.GRGR_CK
                    WHERE
                           ((SUBSTRING(CLM.CLCL_ID,3,1) = '7' AND CLM.CLCL_MICRO_ID <> '')
                                 OR SUBSTRING(CLM.CLCL_ID,3,1) = '6')
                           AND CLM.CLCL_CUR_STS <> '81' 
									AND CLM.CLCL_CUR_STS <> '89'
                           AND CLM.CLCL_ID LIKE '%00'
                           AND CLM.CLCL_INPUT_DT BETWEEN @pBeginDate AND @pEndDate
                    GROUP BY
                           CASE
                                 WHEN GRP.GRGR_ID = 'N0010008' THEN 'Clear One Portability'
                                 ELSE GRP.CICI_ID
                           END,
                           month(CLM.CLCL_INPUT_DT),
                           year(CLM.CLCL_INPUT_DT)
             ) T4 ON T1.ClaimMonth = T4.ClaimMonth
                           AND T1.ClaimYear = T4.ClaimYear
                           AND T1.CICI_ID = T4.CICI_ID
       GROUP BY
              Business.CICI_ID,
             T1.ClaimMonth,
             T1.ClaimYear
		
		
	--select 
	--	convert(float,ElecHospitalClaimCount)/convert(float,TotalHospitalClaimCount) as PercentElectronicHospital
	--	,convert(float,ElecProfessionalClaimCount)/convert(float,TotalProfessionalClaimCount) as PercentElectronicProfessional
	--from #ClaimSource


	--declare @spantype varchar(255)
	--set @spantype = 'Month'

		--declare 
		--	@currDateTime datetime
		--	,@currShortDate datetime

		--set @currDateTime = getdate()
		--set @currShortDate = convert(datetime,convert(varchar,@currDateTime,112))

	--% of claims electronic

	--Commercial - Oregon
	--% of Claims Received that are Electronic - Commercial - Oregon - OCR
	select 
		'482' as MetricID	--Hospital
		,OCRDentalClaimCount+OCRHospitalClaimCount+OCRPhysicianClaimCount as NumeratorValue
		,TotalClaimCount as DenominatorValue
		,@pBeginDate as PeriodDateStart
		,@pEndDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ElecClaims
	WHERE CICI_ID = 'EI'	--Commercial Oregon

	UNION

	--% of Claims Received that are Electronic - Commercial - Oregon - Manual
	select 
		'483' as MetricID	--Hospital
		,ManualDentalClaimCount+ManualHospitalClaimCount+ManualPhysicianClaimCount as NumeratorValue
		,TotalClaimCount as DenominatorValue
		,@pBeginDate as PeriodDateStart
		,@pEndDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ElecClaims
	WHERE CICI_ID = 'EI'	--Commercial Oregon

	UNION
	--% of Commercial Oregon Claims Received as Electronic
	select 
		'484' as MetricID	--Hospital
		,ElecDentalClaimCount+ElecHospitalClaimCount+ElecPhysicianClaimCount as NumeratorValue
		,TotalClaimCount as DenominatorValue
		,@pBeginDate as PeriodDateStart
		,@pEndDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ElecClaims
	WHERE CICI_ID = 'EI'	--Commercial Oregon

	UNION

	--Commercial PSA
	--% of Claims Received that are Electronic - Commercial - PSA - OCR
	select 
		'485' as MetricID	--Hospital
		,OCRDentalClaimCount+OCRHospitalClaimCount+OCRPhysicianClaimCount as NumeratorValue
		,TotalClaimCount as DenominatorValue
		,@pBeginDate as PeriodDateStart
		,@pEndDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ElecClaims
	WHERE CICI_ID = 'SB'	--Commercial Oregon

	UNION

	--% of Commercial PSA Claims Received as Manual
	select 
		'486' as MetricID	--Hospital
		,ManualDentalClaimCount+ManualHospitalClaimCount+ManualPhysicianClaimCount as NumeratorValue
		,TotalClaimCount as DenominatorValue
		,@pBeginDate as PeriodDateStart
		,@pEndDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ElecClaims
	WHERE CICI_ID = 'SB'	--Commercial Oregon

	UNION
	--% of Commercial PSA Claims Received as Electronic
	select 
		'487' as MetricID	--Hospital
		,ElecDentalClaimCount+ElecHospitalClaimCount+ElecPhysicianClaimCount as NumeratorValue
		,TotalClaimCount as DenominatorValue
		,@pBeginDate as PeriodDateStart
		,@pEndDate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ElecClaims
	WHERE CICI_ID = 'SB'	--Commercial Oregon
END
GO
