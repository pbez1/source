USE [ReportAux]
GO

/****** Object:  StoredProcedure [dbo].[spEM_PercentElectronic]    Script Date: 12/06/2011 10:47:45 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spEM_PercentElectronic]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[spEM_PercentElectronic]
GO

USE [ReportAux]
GO

/****** Object:  StoredProcedure [dbo].[spEM_PercentElectronic]    Script Date: 12/06/2011 10:47:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ************************************************************************
-- Procedure Name: dbo.spEM_PercentElectronic		
-- Creation Date: 2012-02-08						
-- Copyright: PacificSource					
-- Written by: James Hanson				

--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	2011-10-28	James Hanson	Intial creation of sproc.
--	2015-07-09	James Hanson	Modifying to include Medicaid and to return formatting in line with Enterprise Metrics
--	2015-09-02	James Hanson	Fixed issue with the measure ids for hopsital and professional being reversed
--	2015-11-09	James Hanson	Adding in measure results for % Electronic CLaims Received for Medicare and for Medicaid (not broken out by Hospital\Professional)
--	2016-02-11	Jeff Stevens	Added trading partner 943207296 for Medicaid OCR claims
--	2016-02-15	Jeff Stevens	Per Thomas:  Removed trading partners, and replaced CLCL_RECD_DT with CLCL_INPUT_DT
-- ************************************************************************

CREATE PROCEDURE [dbo].[spEM_PercentElectronic]
	@startdate datetime,
	@enddate datetime
AS
BEGIN

	set nocount on

	--declare 
	--	@currDateTime datetime,
	--	@currShortDate datetime
			
	--	set @currDateTime = getdate()
	--	set @currShortDate = convert(datetime,convert(varchar,@currDateTime,112))


	SELECT DISTINCT
		Business.CICI_ID AS CLIENT_ID,
		T1.ClaimMonth,
		T1.ClaimYear,
		SUM(ISNULL(T2.HospitalClaimCount,0)) AS ElecHospitalClaimCount,
		SUM(ISNULL(T2.HospitalClaimCount,0)) + SUM(ISNULL(T3.HospitalClaimCount,0))+ SUM(ISNULL(T4.HospitalClaimCount,0)) as TotalHospitalClaimCount,
		SUM(ISNULL(T2.PhysicianClaimCount,0)) AS ElecProfessionalClaimCount,
		SUM(ISNULL(T2.PhysicianClaimCount,0)) + SUM(ISNULL(T3.PhysicianClaimCount,0))+ SUM(ISNULL(T4.PhysicianClaimCount,0)) as TotalProfessionalClaimCount
		
		--SUM(ISNULL(T2.DentalClaimCount,0)) AS ElecDentalClaimCount,
		--SUM(ISNULL(T3.DentalClaimCount,0)) AS ManualDentalClaimCount,
		--SUM(ISNULL(T4.DentalClaimCount,0)) AS OCRDentalClaimCount,
		--SUM(ISNULL(T2.HospitalClaimCount,0)) AS ElecHospitalClaimCount,
		--SUM(ISNULL(T3.HospitalClaimCount,0)) AS ManualHospitalClaimCount,
		--SUM(ISNULL(T4.HospitalClaimCount,0)) AS OCRHospitalClaimCount,
		--SUM(ISNULL(T2.PhysicianClaimCount,0)) AS ElecPhysicianClaimCount,
		--SUM(ISNULL(T3.PhysicianClaimCount,0)) AS ManualPhysicianClaimCount,
		--SUM(ISNULL(T4.PhysicianClaimCount,0)) AS OCRPhysicianClaimCount
	INTO #ClaimSource
	FROM
		(
			SELECT DISTINCT
				GRP.CICI_ID,
				month(CLM.CLCL_INPUT_DT) AS ClaimMonth,
				year(CLM.CLCL_INPUT_DT) AS ClaimYear
			FROM
				FACETS.dbo.CMC_GRGR_GROUP GRP
				INNER JOIN FACETS.dbo.CMC_CLCL_CLAIM CLM ON CLM.GRGR_CK = GRP.GRGR_CK
			WHERE
				SUBSTRING(CLM.CLCL_ID,3,1) = '7'
				AND CLM.CLCL_CUR_STS <> '81'
				AND CLM.CLCL_CUR_STS <> '89'
				AND CLM.CLCL_ID LIKE '%00'
				AND CLM.CLCL_INPUT_DT BETWEEN @startdate AND @enddate
		) T1
		INNER JOIN (
			SELECT DISTINCT
				GSD.CLIENT_ID AS CICI_ID,
				BUS_LINE AS REPORT_BUS_LINE
			FROM
				HPXR.dbo.GROUP_SUBGRP_DIM GSD
			WHERE GSD.CLIENT_ID in ('GA','GK')
		) Business ON T1.CICI_ID = Business.CICI_ID
		LEFT JOIN (
			SELECT
				GRP.CICI_ID,
				month(CLM.CLCL_INPUT_DT) AS ClaimMonth,
				year(CLM.CLCL_INPUT_DT) AS ClaimYear,
				SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'D' THEN 1 ELSE 0 END) AS DentalClaimCount,
				SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'H' THEN 1 ELSE 0 END) AS HospitalClaimCount,
				SUM(CASE CLM.CLCL_CL_SUB_TYPE WHEN 'M' THEN 1 ELSE 0 END) AS PhysicianClaimCount
			FROM
				FACETS.dbo.CMC_GRGR_GROUP GRP
				INNER JOIN FACETS.dbo.CMC_CLCL_CLAIM CLM ON CLM.GRGR_CK = GRP.GRGR_CK
			WHERE 
				SUBSTRING(CLM.CLCL_ID,3,1) = '7'
				AND CLM.CLCL_MICRO_ID = ''
				AND CLM.CLCL_CUR_STS <> '81'
				AND CLM.CLCL_CUR_STS <> '89'
				AND CLM.CLCL_ID LIKE '%00'
				AND CLM.CLCL_INPUT_DT BETWEEN @startdate AND @enddate
			GROUP BY
				GRP.CICI_ID,
				month(CLM.CLCL_INPUT_DT),
				year(CLM.CLCL_INPUT_DT)
		) T2 ON T1.ClaimMonth = T2.ClaimMonth
				AND T1.ClaimYear = T2.ClaimYear
				AND T1.CICI_ID = T2.CICI_ID
		LEFT JOIN (
			SELECT
				GRP.CICI_ID,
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
				AND CLM.CLCL_INPUT_DT BETWEEN @startdate AND @enddate
			GROUP BY
				GRP.CICI_ID,
				month(CLM.CLCL_INPUT_DT),
				year(CLM.CLCL_INPUT_DT)
		) T3 ON T1.ClaimMonth = T3.ClaimMonth
				AND T1.ClaimYear = T3.ClaimYear
				AND T1.CICI_ID = T3.CICI_ID
		LEFT JOIN (
			SELECT
				GRP.CICI_ID,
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
				AND CLM.CLCL_INPUT_DT BETWEEN @startdate AND @enddate
			GROUP BY
				GRP.CICI_ID,
				month(CLM.CLCL_INPUT_DT),
				year(CLM.CLCL_INPUT_DT)
		) T4 ON T1.ClaimMonth = T4.ClaimMonth
				AND T1.ClaimYear = T4.ClaimYear
				AND T1.CICI_ID = T4.CICI_ID

	GROUP BY
		Business.CICI_ID,
		T1.ClaimMonth,
		T1.ClaimYear
	ORDER BY
		Business.CICI_ID,
		T1.ClaimYear,
		T1.ClaimMonth
		
		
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

	
	--GA (Medicare)
	select 
		'343' as MetricID	--Hospital
		,ElecHospitalClaimCount as NumeratorValue
		,TotalHospitalClaimCount as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ClaimSource
	WHERE CLIENT_ID = 'GA'
	UNION
	select 
		'342' as MetricID	--Professional  
		,ElecProfessionalClaimCount as NumeratorValue
		,TotalProfessionalClaimCount as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ClaimSource
	WHERE CLIENT_ID = 'GA'
	UNION
	--Both Prof and Hosp
	select 
		'372' as MetricID	--Total  
		,ElecProfessionalClaimCount+ElecHospitalClaimCount as NumeratorValue
		,TotalProfessionalClaimCount+TotalHospitalClaimCount as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ClaimSource
	WHERE CLIENT_ID = 'GA'

	UNION

	--GK (Medicaid)
	select 
		'345' as MetricID	--Hospital
		,ElecHospitalClaimCount as NumeratorValue
		,TotalHospitalClaimCount as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ClaimSource
	WHERE CLIENT_ID = 'GK'
	UNION
	select 
		'344' as MetricID	--Professional  
		,ElecProfessionalClaimCount as NumeratorValue
		,TotalProfessionalClaimCount as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ClaimSource
	WHERE CLIENT_ID = 'GK'
	UNION
	--Both Prof and Hosp
	select 
		'371' as MetricID	--Total  
		,ElecProfessionalClaimCount+ElecHospitalClaimCount as NumeratorValue
		,TotalProfessionalClaimCount+TotalHospitalClaimCount as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #ClaimSource
	WHERE CLIENT_ID = 'GK'
	
END
GO
