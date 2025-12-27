USE [HPXR]
GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[PR_POPULATE_DAYS_AGED_CUBE_FEED ]') AND type in (N'P', N'PC'))
DROP PROCEDURE dbo.PR_POPULATE_DAYS_AGED_CUBE_FEED 
GO

CREATE PROCEDURE dbo.PR_POPULATE_DAYS_AGED_CUBE_FEED 
AS

/***************************************************************************************************
Created by: Carol Rucker
Created on: 12/31/2015
Purpose: Populate the DAYS_AGED_CUBE_FEED table so the work is done before cube load
		 DEV time 673273 1:44
NOTE:	 Change WHERE  (SERV_FROM_DT_KEY >= 20090101) to the new value whenever it is changed in
		 vwCLAIM_FACT_CUBE_FEED 
****************************************************************************************************/

TRUNCATE TABLE dbo.DAYS_AGED_CUBE_FEED

INSERT dbo.DAYS_AGED_CUBE_FEED
(
	EndDate,
	StartDate,
	DaysAged,
	DaysAgedRange
)
-- This query runs twice as fast as the query going against the cube feed view so using it.
-- Will require an update when we change the SERV_FROM_DT_KEY value in the view
SELECT EndDate, StartDate, DaysAged, CASE WHEN DaysAged BETWEEN 0 AND 10 THEN '0-10' WHEN DaysAged BETWEEN 11 AND 20 THEN '11-20' WHEN DaysAged BETWEEN 
                  21 AND 30 THEN '21-30' WHEN DaysAged BETWEEN 31 AND 45 THEN '31-45' WHEN DaysAged BETWEEN 46 AND 60 THEN '46-60' WHEN DaysAged BETWEEN 61 AND 
                  90 THEN '61-90' WHEN DaysAged > 90 THEN '91+' ELSE NULL END AS DaysAgedRange
FROM     (SELECT DISTINCT 
                                    PD_DT_KEY AS EndDate, INPUT_DT_KEY AS StartDate, CASE WHEN PD_DT_KEY = 0 THEN NULL WHEN PD_DT_KEY = 17530101 THEN NULL 
                                    WHEN PD_DT_KEY < INPUT_DT_KEY THEN NULL WHEN INPUT_DT_KEY = 0 THEN NULL WHEN INPUT_DT_KEY = 17530101 THEN NULL 
                                    WHEN INPUT_DT_KEY < INPUT_DT_KEY THEN NULL ELSE DATEDIFF(dd, CONVERT(datetime, CONVERT(char(8), INPUT_DT_KEY)), CONVERT(datetime, 
                                    CONVERT(char(8), PD_DT_KEY))) END AS DaysAged
                  FROM      dbo.vwCLAIM_FACT
                  WHERE   (SERV_FROM_DT_KEY >= 20090101)
                  UNION
                  SELECT DISTINCT 
                                    RCVD_DT_KEY AS EndDate, SERV_TO_DT_KEY AS StartDate, DATEDIFF(dd, CONVERT(datetime, CONVERT(char(8), SERV_TO_DT_KEY)), 
                                    CASE WHEN RCVD_DT_KEY < SERV_TO_DT_KEY THEN NULL WHEN RCVD_DT_KEY = 0 THEN NULL WHEN RCVD_DT_KEY = 17530101 THEN NULL 
                                    ELSE CONVERT(datetime, CONVERT(char(8), RCVD_DT_KEY)) END) AS DaysAged
                  FROM     dbo.vwCLAIM_FACT AS VW_CLAIM_FACT_1
                  WHERE  (SERV_FROM_DT_KEY >= 20090101)
                  UNION
                  SELECT DISTINCT 
                                    CASE WHEN PD_DT_KEY = 0 THEN CONVERT(varchar(8), getdate(), 112) WHEN PD_DT_KEY = 17530101 THEN CONVERT(varchar(8), getdate(), 112) 
                                    ELSE PD_DT_KEY END AS EndDate, RCVD_DT_KEY AS StartDate, CASE WHEN RCVD_DT_KEY > CASE WHEN PD_DT_KEY = 0 THEN CONVERT(varchar(8), getdate(), 
                                    112) WHEN PD_DT_KEY = 17530101 THEN CONVERT(varchar(8), getdate(), 112) ELSE PD_DT_KEY END THEN NULL WHEN RCVD_DT_KEY = 0 THEN NULL 
                                    WHEN RCVD_DT_KEY = 17530101 THEN NULL ELSE DATEDIFF(dd, CONVERT(datetime, CONVERT(char(8), RCVD_DT_KEY)), 
                                    CASE WHEN PD_DT_KEY = '0' THEN getdate() WHEN PD_DT_KEY = '17530101' THEN getdate() WHEN PD_DT_KEY < RCVD_DT_KEY THEN NULL 
                                    ELSE CONVERT(datetime, CONVERT(char(8), PD_DT_KEY)) END) END AS DaysAged
                  FROM     dbo.vwCLAIM_FACT AS VW_CLAIM_FACT_1
                  WHERE  (SERV_FROM_DT_KEY >= 20090101)) AS foo