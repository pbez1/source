USE ReportAux
GO

/****** Object:  StoredProcedure [dbo].[spEM_AutoAdjudication]    Script Date: 12/06/2011 10:47:45 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spEM_AutoAdjudication]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[spEM_AutoAdjudication]
GO

USE ReportAux
GO

/****** Object:  StoredProcedure [dbo].[spEM_AutoAdjudication]    Script Date: 12/06/2011 10:47:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[spEM_AutoAdjudication]
	-- Add the parameters for the stored procedure here
	@startdate datetime
	,@enddate datetime
AS
--execute [dbo].[spEM_AutoAdjudication] '9/1/2014','9/30/2014'
-- ************************************************************************
-- Procedure Name: dbo.spEM_AutoAdjudication		
-- Creation Date: 2013-08-14					
-- Copyright: PacificSource					
-- Written by: James Hanson				

--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	2013-08-14	James Hanson	Intial creation of sproc.
--	2015-07-09	James Hanson	Added GK LOB (Medicaid)
--	2015-07-16	James Hanson	Adding in filter for Dental DCO claims
--	2015-08-06	James Hanson	Updated logic for determining OCR claims
--
-- ************************************************************************


BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	set nocount on

	declare 
		@currDateTime datetime
		,@currShortDate datetime
			
		set @currDateTime = getdate()
		set @currShortDate = convert(datetime,convert(varchar,@currDateTime,112))

		
	SELECT 
		Claims_with_Auto_Indicator15.Reporting_Business_Line AS Reporting_Business_Line, 
		Claims_with_Auto_Indicator15.Category                AS Category, 
		Claims_with_Auto_Indicator15.Claim_Type              AS Claim_Type, 
		Claims_with_Auto_Indicator15.Media                   AS Media, 
		Claims_with_Auto_Indicator15.Processed_Date_Header   AS Processed_Date_Header, 
		CASE 
			WHEN Claims_with_Auto_Indicator15.Status = 'DENIED' THEN 1 
			ELSE 0 
		END                                                      AS Status, 
		Claims_with_Auto_Indicator15.L_CLAIM_ID              AS L_CLAIM_ID, 
		CASE 
			WHEN Claims_with_Auto_Indicator15.Status = 'PAID' THEN 1 
			ELSE 0 
		END                                                      AS Paid, 
		Claims_with_Auto_Indicator15.Total_Auto              AS Total_Auto, 
		Claims_with_Auto_Indicator15.Total_Auto_Denied       AS Total_Auto_Denied, 
		Claims_with_Auto_Indicator15.Total_Auto_Paid         AS Total_Auto_Paid,
		Claims_with_Auto_Indicator15.CLIENT_ID as CLIENT_ID
	INTO #autoadj_test
	FROM   
	(
		SELECT DISTINCT 
			All_Claims13.Category AS Category, 
			All_Claims13.Medical___Dental AS Medical___Dental, 
			All_Claims13.Claim_Type AS Claim_Type, 
			All_Claims13.Media AS Media, 
			All_Claims13.L_CLAIM_ID AS L_CLAIM_ID, 
			CASE 
				WHEN All_Claims13.Claim_Allow = 0 THEN 'DENIED' 
				WHEN All_Claims13.Claim_Allow <> 0 THEN 'PAID' 
			END AS Status, 
			CASE 
				WHEN 
					( T.RCLAIM_ID IS NULL OR All_Claims13.Auto_Adjudication_Indicator = 'Y') 
						AND CASE 
							WHEN ( All_Claims13.Claim_Allow = 0 ) 
								THEN 
								'DENIED' 
							WHEN ( All_Claims13.Claim_Allow <> 0 ) 
								THEN 'PAID' 
							END = 'PAID' 
					THEN 1 
				ELSE 0 
			END AS Total_Auto_Paid, 
			CASE 
				WHEN ( T.RCLAIM_ID IS NULL OR  All_Claims13.Auto_Adjudication_Indicator = 'Y' ) 
						AND CASE 
								WHEN ( All_Claims13.Claim_Allow = 0 ) 
									THEN 'DENIED' 
								WHEN ( All_Claims13.Claim_Allow <> 0 ) 
									THEN 'PAID' 
							END = 'DENIED' 
					THEN 1 
				ELSE 0 
			END AS Total_Auto_Denied, 
			CASE 
				WHEN T.RCLAIM_ID IS NULL OR All_Claims13.Auto_Adjudication_Indicator = 'Y' 
					THEN 1 
				ELSE 0 
			END AS Total_Auto, 
			CAST(Datepart(MONTH, All_Claims13.Processed_Date) AS VARCHAR(200)) + '/' + 
				CAST(Datepart(YEAR, All_Claims13.Processed_Date) AS VARCHAR (200)) AS Processed_Date_Header, 
			All_Claims13.Processed_Date AS Process_Date, 
			Datepart(MONTH, All_Claims13.Processed_Date) AS month12, 
			Datepart(YEAR, All_Claims13.Processed_Date) AS year13, 
			All_Claims13.Auto_Adjudication_Indicator AS Auto_Adjudication_Indicator, 
			All_Claims13.Reporting_Business_Line 	AS Reporting_Business_Line ,
			All_Claims13.CLIENT_ID as CLIENT_ID
			FROM   
			(
				SELECT 
					CASE 
						WHEN NOT coguda00.HDR_COB_AMT IS NULL 
							THEN 'COB CLAIMS' 
						ELSE 'REGULAR CLAIMS' 
					END AS Category, 
					CASE 
						WHEN CLAIM_DIM.CLAIM_TYPE_CD = 'D' AND CLAIM_DIM.SUBTYPE_CD = 'D' 
							THEN 'DENTAL' 
						ELSE 'MEDICAL' 
					END AS Medical___Dental, 
					CASE 
						WHEN CLAIM_DIM.CLAIM_TYPE_CD = 'D' 
							AND CLAIM_DIM.SUBTYPE_CD = 'D' THEN 'DENTAL' 
						WHEN CLAIM_DIM.CLAIM_TYPE_CD = 'M' 
							AND CLAIM_DIM.SUBTYPE_CD = 'M' THEN 
						'PROFESSIONAL' 
						ELSE 'HOSPITAL' 
					END                                 AS Claim_Type, 
					CASE 
						WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) IN ( '4', '7' ) AND ( Coalesce(coguda00."MICRFLM_ID", '') ) = '' 
							THEN 'ELECTRONIC' 
						WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) IN ( '4', '7' ) AND ( Coalesce(coguda00."MICRFLM_ID", '') ) <> '' 
							THEN 'OCR' 
						WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1)  IN ( '6') 
							THEN 'OCR' 
						WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) NOT IN ( '4', '7','6' ) 
							THEN 'MANUAL' 
					ELSE 'OTHER' 
					END AS Media,
					CLAIM_DIM.CLAIM_ID AS L_CLAIM_ID, 
					SUM(coguda00.CLAIM_ALWD_AMT) AS Claim_Allow, 
					CLAIM_DIM.AUTO_ADJUDICATION_IND AS Auto_Adjudication_Indicator, 
					PD_DT_Dimension.DATE_VALUE AS Processed_Date, 
					Group_Dimension.CLIENT_ID as CLIENT_ID,
					CASE 
						WHEN Group_Dimension.CLIENT_ID = 'SB' 
							THEN 'SB' 
						ELSE 'PS' 
					END AS ClientType, 
					Group_Dimension.BUS_LINE AS 	Reporting_Business_Line 
				FROM   HPXR.dbo.CLAIM_FACT coguda00, 
						HPXR.dbo.DATE_DIM coguda01, 
						HPXR.dbo.DATE_DIM coguda02, 
						HPXR.dbo.DATE_DIM coguda03, 
						HPXR.dbo.DATE_DIM coguda04, 
						HPXR.dbo.DATE_DIM coguda05, 
						HPXR.dbo.DATE_DIM coguda06, 
						HPXR.dbo.DATE_DIM coguda07, 
						HPXR.dbo.DATE_DIM coguda08, 
						HPXR.dbo.DATE_DIM coguda09, 
						HPXR.dbo.DATE_DIM coguda010, 
						HPXR.dbo.DATE_DIM coguda011, 
						HPXR.dbo.DATE_DIM coguda012, 
						HPXR.dbo.CLAIM_DIM CLAIM_DIM, 
						HPXR.dbo.DATE_DIM PD_DT_Dimension, 
						HPXR.dbo.GROUP_SUBGRP_DIM Group_Dimension, 
						HPXR.dbo.GROUP_SUBGRP_DIM GROUP_SUBGRP_DIM11 
				WHERE  CLAIM_DIM.STS_CD IN ( '02', '91' ) 
						AND coguda00.HDR_IND = 'Y' 
						AND ( Coalesce(coguda00.ADJSTD_CLAIM_ID, '') ) = '' 
						AND PD_DT_Dimension.DATE_VALUE BETWEEN 
							@startdate AND 
							@enddate
						AND coguda00.RXCLAIMLINE_KEY = 0 
						AND ( Coalesce(coguda00.CREATED_FROM_CLAIM_ID, '') ) 
							= '' 
						AND Group_Dimension.GRP_ID NOT IN ( 
							'G9999999', 'GS999999', 'G999998', 'G9999998' ) 
						and CLAIM_DIM.SOURCE_CD not in ('ADV','WD','CD','ODS')	--Exclude DCO Claims
						AND CLAIM_DIM.PYMT_OVERRIDE_IND = 'N' 
						--AND Group_Dimension.BUS_LINE = 'Medicare' 
						AND GROUP_SUBGRP_DIM11.GRP_SUBGRP_KEY = 
							coguda00.GRP_SUBGRP_KEY 
						AND Group_Dimension.GRP_SRCKEY = 
							GROUP_SUBGRP_DIM11.GRP_SRCKEY 
						AND PD_DT_Dimension.DT_KEY = coguda00.PD_DT_KEY 
						AND CLAIM_DIM.CLAIM_KEY = coguda00.CLAIM_KEY 
						AND Group_Dimension.SUBGRP_ID IS NULL 
						AND coguda06.DT_KEY = coguda00.LST_ACTN_DT_KEY 
						AND coguda05.DT_KEY = coguda00.STS_DT_KEY 
						AND coguda012.DT_KEY = coguda00.SERV_FROM_DT_KEY 
						AND coguda011.DT_KEY = coguda00.PD_DT_KEY 
						AND coguda010.DT_KEY = coguda00.HI_SERV_DT_KEY 
						AND coguda03.DT_KEY = coguda00.FST_01_STS_DT_KEY 
						AND coguda09.DT_KEY = coguda00.LO_SERV_DT_KEY 
						AND coguda02.DT_KEY = 
							coguda00.LATST_WORKFLOW_DT_KEY 
						AND coguda00.INPUT_DT_KEY = coguda01.DT_KEY 
						AND coguda04.DT_KEY = coguda00.CLEAN_CLAIM_DT_KEY 
						AND coguda07.DT_KEY = coguda00.RCVD_DT_KEY 
						AND coguda08.DT_KEY = coguda00.ADJST_DT_KEY 
				GROUP  BY 
					CASE 
						WHEN NOT coguda00.HDR_COB_AMT IS NULL 
							THEN 'COB CLAIMS' 
						ELSE 'REGULAR CLAIMS' 
					END, 
					CASE 
						WHEN CLAIM_DIM.CLAIM_TYPE_CD = 'D' AND CLAIM_DIM.SUBTYPE_CD = 'D' 
							THEN 'DENTAL' 
						ELSE 'MEDICAL' 
					END, 
					CASE 
						WHEN CLAIM_DIM.CLAIM_TYPE_CD = 'D' 
							AND CLAIM_DIM.SUBTYPE_CD = 'D' THEN 'DENTAL' 
						WHEN CLAIM_DIM.CLAIM_TYPE_CD = 'M' 
							AND CLAIM_DIM.SUBTYPE_CD = 'M' THEN 
						'PROFESSIONAL' 
						ELSE 'HOSPITAL' 
					END                             , 
					CASE 
						WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) IN ( '4', '7' ) AND ( Coalesce(coguda00."MICRFLM_ID", '') ) = '' 
							THEN 'ELECTRONIC' 
						WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) IN ( '4', '7' ) AND ( Coalesce(coguda00."MICRFLM_ID", '') ) <> '' 
							THEN 'OCR' 
						WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1)  IN ( '6') 
							THEN 'OCR' 
						WHEN Substring(CLAIM_DIM.CLAIM_ID, 3, 1) NOT IN ( '4', '7','6' ) 
							THEN 'MANUAL' 
					ELSE 'OTHER' 
					END , 
					CLAIM_DIM.CLAIM_ID, 
					CLAIM_DIM.AUTO_ADJUDICATION_IND , 
					PD_DT_Dimension.DATE_VALUE , 
					Group_Dimension.CLIENT_ID,
					CASE 
						WHEN Group_Dimension.CLIENT_ID = 'SB' 
							THEN 'SB' 
						ELSE 'PS' 
					END , 
					Group_Dimension.BUS_LINE  
				) All_Claims13 
			LEFT OUTER JOIN 
			(
				SELECT DISTINCT CLAIM_DIM.CLAIM_ID AS RCLAIM_ID 
				FROM HPXR.dbo.CLAIM_DIM CLAIM_DIM, 
						HPXR.dbo.CLAIM_STATUS CLAIM_STATUS12 
				WHERE  
					CLAIM_STATUS12.STS_CD IN ( '11', '15', '16' ) 
					AND CLAIM_STATUS12.CLAIM_KEY = CLAIM_DIM.CLAIM_KEY
					and CLAIM_DIM.SOURCE_CD not in ('ADV','WD','CD','ODS')	--Exclude DCO Claims
			) T 
				ON All_Claims13.L_CLAIM_ID = T.RCLAIM_ID
		) Claims_with_Auto_Indicator15  
	       
/* testing
	select 
		Reporting_Business_Line
		--,Category
		,Claim_Type
		,Media
		,sum(Total_Auto) as Total_Auto_Adj
		,count(L_CLAIM_ID) as Total_Claims
		,convert(float,sum(Total_Auto))/convert(float,count(L_CLAIM_ID)) as Auto_Adj
	from #autoadj_test
	group by
		Reporting_Business_Line
		--,Category
		,Claim_Type
		,Media
	order by
		Reporting_Business_Line
		--,Category
		,Claim_Type
		,Media
*/

	--declare @spantype varchar(255)
	--set @spantype = 'Month'

	--	declare 
	--		@currDateTime datetime
	--		,@currShortDate datetime

	--	set @currDateTime = getdate()
	--	set @currShortDate = convert(datetime,convert(varchar,@currDateTime,112))

	--Return Results

	--EI/BI
	select 
		'140' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		CLIENT_ID in ('EI','BI')
	UNION ALL
	select 
		'147' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Claim_Type = 'PROFESSIONAL'
		and
		CLIENT_ID in ('EI','BI')
	UNION ALL
	select 
		'148' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Claim_Type = 'HOSPITAL'
		and
		CLIENT_ID in ('EI','BI')
	UNION ALL
	select 
		'149' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'ELECTRONIC'
		and
		CLIENT_ID in ('EI','BI')
	UNION ALL
	select 
		'150' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'OCR'
		and
		CLIENT_ID in ('EI','BI')
	UNION ALL
	select 
		'151' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'MANUAL'
		and
		CLIENT_ID in ('EI','BI')

	UNION
	--SB
	select 
		'141' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		CLIENT_ID in ('SB')
	UNION ALL
	select 
		'142' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Claim_Type = 'PROFESSIONAL'
		and
		CLIENT_ID in ('SB')
	UNION ALL
	select 
		'143' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Claim_Type = 'HOSPITAL'
		and
		CLIENT_ID in ('SB')
	UNION ALL
	select 
		'144' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'ELECTRONIC'
		and
		CLIENT_ID in ('SB')
	UNION ALL
	select 
		'145' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'OCR'
		and
		CLIENT_ID in ('SB')
	UNION ALL
	select 
		'146' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'MANUAL'
		and
		CLIENT_ID in ('SB')
	UNION

	--GA
	select 
		'189' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		CLIENT_ID in ('GA')
	UNION ALL
	select 
		'184' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Claim_Type = 'PROFESSIONAL'
		and
		CLIENT_ID in ('GA')
	UNION ALL
	select 
		'185' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Claim_Type = 'HOSPITAL'
		and
		CLIENT_ID in ('GA')
	UNION ALL
	select 
		'186' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'ELECTRONIC'
		and
		CLIENT_ID in ('GA')
	UNION ALL
	select 
		'187' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'OCR'
		and
		CLIENT_ID in ('SB')
	UNION ALL
	select 
		'188' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'MANUAL'
		and
		CLIENT_ID in ('SB')
	
	UNION
	
	--GK Medicaid
	select 
		'339' as MetricID	--Total 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		CLIENT_ID in ('GK')
	UNION ALL
	select 
		'334' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Claim_Type = 'PROFESSIONAL'
		and
		CLIENT_ID in ('GK')
	UNION ALL
	select 
		'335' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Claim_Type = 'HOSPITAL'
		and
		CLIENT_ID in ('GK')
	UNION ALL
	select 
		'336' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'ELECTRONIC'
		and
		CLIENT_ID in ('GK')
	UNION ALL
	select 
		'337' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'OCR'
		and
		CLIENT_ID in ('GK')
	UNION ALL
	select 
		'338' as MetricID	--Professional 
		,sum(Total_Auto) as NumeratorValue
		,count(L_CLAIM_ID) as DenominatorValue
		,@startdate as PeriodDateStart
		,@enddate as PeriodDateEnd
		,0 as Deleted
		,NULL as Comments
	from #autoadj_test
	where
		Media = 'MANUAL'
		and
		CLIENT_ID in ('GK')


	
END


GO


