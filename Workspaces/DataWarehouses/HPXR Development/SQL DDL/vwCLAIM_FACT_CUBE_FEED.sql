USE [HPXR]
GO

/****** Object:  View [dbo].[vwCLAIM_FACT_CUBE_FEED]    Script Date: 9/22/2018 9:03:38 AM ******/
DROP VIEW [dbo].[vwCLAIM_FACT_CUBE_FEED]
GO

/****** Object:  View [dbo].[vwCLAIM_FACT_CUBE_FEED]    Script Date: 9/22/2018 9:03:38 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[vwCLAIM_FACT_CUBE_FEED]
AS
/******************************************************************************************************
Created by: Carol Rucker
Created on: 12/15/2015
Purpose:	View to feed the Enterprise Cube that filters for the 
			required SERV_FROM_DT_KEY and adds the keys used in the cube.
Edits:
*******************************************************************************************************
02/19/2016 car: Changed view to use new CLAIM_FACT_KEY that was added to the CLAIM_FACT table.
04/26/2016 car: Added cross join to get the Max EndDate from the DAYS_AGED_CUBE_FEED table to use
				when PD_DT_KEY is zero or 17530101 in the case statement that populates PaidCurrDt. 
				Cross join provided the best perfomance. See detailed comments in line with the join.
				This was needed after we started processing the cube against the standby server because
				there were times when the view ran the day after DAYS_AGED_CUBE_FEED was populated in 
				prod.  That happens if cube claims measures are processing after 11:59 pm.  It caused
				and attribute key error because the date in the Days Aged dimension populated from the
				DAYS_AGED_CUBE_FEED had a date value that was a day older than the view which used getdate()
				to populate PaidCurrDt. There will be a performance hit on cube processing because of this
				change There are 8 partitions, each querying this view for Claims, Claim Lines and 
				Claim Line - Distinct Member measure groups. 
01/01/2017 jrh: Erroneous future date is causing issues with returning the date for unpaid claims. The 
				erroneous date is 2017-11-12. Adding in temporary fix to resolve the issue as it is 
				causing Cube processing failure. We will need to return and validate this fix will work
				long term or find a new one.
2018-09-20	jrh	Added in ROOT_CLAIM_ID
2020-01-11  JEP Added reference to [vwCLAIM_FACT_ALL] instead of CLAIM_FACT

*******************************************************************************************************/

SELECT 
	   cf.[CLAIM_ID]
      ,cf.[CLAIM_NUM]
	  ,cf.[CLAIM_FACT_KEY]
	  --- Keeping the column name so there are fewer edits
	  --- needed in the cube
	  ,CLAIM_ID_CLAIM_NUM_INT = cf.[CLAIM_FACT_KEY] 
	  ,CLAIM_ID_CLAIM_KEY_INT = CAST(HASHBYTES('SHA1', CONVERT (varchar,cf.CLAIM_ID) + CONVERT (varchar,cf.CLAIM_KEY)) AS BIGINT)
      ,cf.[MEM_KEY]
      ,cf.[SUB_KEY]
      ,cf.[GRP_SUBGRP_KEY]
      ,cf.[PROD_KEY]
      ,cf.[DIAG_KEY]
      ,cf.[PROC_KEY]
      ,cf.[SERV_FROM_DT_KEY]
      ,cf.[SERV_TO_DT_KEY] 
      ,cf.[PD_DT_KEY]
      ,cf.[LO_SERV_DT_KEY]
      ,cf.[HI_SERV_DT_KEY]
      ,cf.[RCVD_DT_KEY]
      ,cf.[LST_ACTN_DT_KEY]
      ,cf.[INPUT_DT_KEY]
      ,cf.[STS_DT_KEY]
      ,cf.[CLEAN_CLAIM_DT_KEY]
      ,cf.[ADJST_DT_KEY]
      ,cf.[FST_01_STS_DT_KEY]
      ,cf.[LATST_WORKFLOW_DT_KEY]
      ,cf.[ACCIDENT_DT_KEY]
      ,cf.[PROCESSED_DT_KEY]
      ,cf.[CLAIM_KEY]
      ,cf.[PAYEE_PROV_KEY]
      ,cf.[SERV_PROV_KEY]
      ,cf.[PCP_PROV_KEY]
      ,cf.[REF_PROV_KEY]
      ,cf.[SERV_KEY]
      ,cf.[PLAN_KEY]
      ,cf.[HOSPITAL_KEY]
      ,cf.[CLASS_KEY]
      ,cf.[REV_KEY]
      ,cf.[LOB_KEY]
      ,cf.[CLAIM_IND_KEY]
      ,cf.[CLAIM_LINE_KEY]
      ,cf.[DRUG_KEY]
      ,cf.[DRG_KEY]
      ,cf.[TRADG_PARTNR_KEY]
      ,cf.[USER_KEY]
      ,cf.[PRICING_KEY]
      ,cf.[SRVC_CAT_KEY]
      ,cf.[CLAIM_CNT]
      ,cf.[HDR_IND]
      ,cf.[PAT_PD_AMT]
      ,cf.[PROV_PD_AMT]
      ,cf.[CORRECTED_CLAIM_ID]
      ,cf.[ADJSTD_CLAIM_ID]
      ,cf.[CREATED_FROM_CLAIM_ID]
      ,cf.[DED_AMT]
      ,cf.[PROV_NTWK_ID]
      ,cf.[MICRFLM_ID]
      ,cf.[CLAIM_PD_AMT]
      ,cf.[CLAIM_COPAY_AMT]
      ,cf.[CLAIM_COIN_AMT]
      ,cf.[CLAIM_CHRGD_AMT]
      ,cf.[HDR_COB_AMT]
      ,cf.[HDR_LOS_DAYS_NUM]
      ,cf.[HDR_TOT_CHRGD_AMT]
      ,cf.[HDR_TOT_PAYBL_AMT]
      ,cf.[CLAIM_BAT_ID]
      ,cf.[COB_AMT]
      ,cf.[CNSDR_CHRG_AMT]
      ,cf.[DISC_AMT]
      ,cf.[RSK_WTHD_AMT]
      ,cf.[SPLS_DISC_AMT]
      ,cf.[PROV_ADDR_TYPE_CD]
      ,cf.[PAT_ACCT_NUM]
      ,cf.[OTH_INS_PD_AMT]
      ,cf.[ALWD_UNITS_OF_SERV_NUM]
      ,cf.[UNITS_OF_SERV_NUM]
      ,cf.[CLAIM_DSALWD_AMT]
      ,cf.[CLAIM_ALWD_AMT]
      ,cf.[RISK_POOL_ID]
      ,cf.[EDI_REF_NUM]
      ,cf.[EOB_OTH_ADDR_COUNT]
      ,cf.[ADMIN_FEE_AMT]
      ,cf.[ADJ_PD_DT_KEY]
      ,cf.[ADJ_CLAIM_ALWD_AMT]
      ,cf.[ADJ_CLAIM_CHRGD_AMT]
      ,cf.[ADJ_CLAIM_COIN_AMT]
      ,cf.[ADJ_CLAIM_COPAY_AMT]
      ,cf.[ADJ_CLAIM_DSALWD_AMT]
      ,cf.[ADJ_CLAIM_PD_AMT]
      ,cf.[ADJ_CNSDR_CHRG_AMT]
      ,cf.[ADJ_DED_AMT]
      ,cf.[ADJ_DISC_AMT]
      ,cf.[ADJ_PAT_PD_AMT]
      ,cf.[ADJ_PROV_PD_AMT]
      ,cf.[ADJ_RSK_WTHD_AMT]
      ,cf.[ADJ_UNITS_OF_SERV_NUM]
      ,cf.[INS_AUDIT_KEY]
      ,cf.[UPD_AUDIT_KEY]
      ,cf.[ADJ_ALWD_UNITS_OF_SERV_NUM]
      ,cf.[PAT_TOT_LIAB_AMT]
      ,cf.[PAT_LIAB_DSALWD_AMT]
      ,cf.[ADJ_PAT_TOT_LIAB_AMT]
      ,cf.[ADJ_PAT_LIAB_DSALWD_AMT]
      ,cf.[RXCLAIMLINE_KEY]
      ,cf.[ORIG_CLAIM_PD_AMT]
      ,cf.[ADJ_ORIG_CLAIM_PD_AMT]
      ,cf.[ADJ_COB_AMT]
      ,cf.[ORIG_SRVC_CAT_KEY]
      ,cf.[COB_CHG_AMT]
      ,cf.[ADJ_COB_CHG_AMT]
      ,cf.[ORIG_RSK_WTHD_AMT]
      ,cf.[ADJ_ORIG_RSK_WTHD_AMT]
      ,cf.[BUS_SEG_KEY]
      ,cf.[MEDICAID_KEY]
	  ,Incurred_DT_KEY = cf.[SERV_FROM_DT_KEY]
	  ,PaidCurrDate = 
                  CASE WHEN cf.PD_DT_KEY = 0 
				  THEN dt.PaidCurrDate
				  WHEN cf.PD_DT_KEY = 17530101 
				  THEN dt.PaidCurrDate
                  ELSE cf.PD_DT_KEY END 
	  ,CLAIM_ID_10 = LEFT(cf.CLAIM_ID, 10)
	  ,cf.ROOT_CLAIM_ID
  FROM [HPXR].[dbo].[vwCLAIM_FACT_ALL] cf WITH (NOLOCK)
  -- The cross join here only returns one row for each row in claim_fact.
  -- It performs significantly better than a left join. Execution plan
  -- cost is 46% for the original query compared with 54% with the cross join.
  -- Using a left join has a 95% cost compared with 2% for the original
  -- query and 3% for the cross join. Embedding the select max query in the 
  -- case statement has a 97% cost compared with 2% cost for the cross join.
  CROSS JOIN
  (
	/*	--2017-01-01: removing old query
	SELECT MAX(EndDate) PaidCurrDate
	FROM [HPXR].[dbo].[DAYS_AGED_CUBE_FEED]
	-- Need <= for the case where the year
	-- has changed since the cutover to
	-- the standby server and the time the
	-- view runs
	WHERE LEFT(EndDate,4) <= YEAR(GETDATE())
	*/
	--2017-01-01: adding new query. This adds in a simple check to support the validity of the date we are returning
	--			  Some future Paid Dates exist and are erroneous - currently the max count(*) = 2 for erronous paid date - StartDate Combos
	select max(EndDate) PaidCurrDate
	from
	(
		SELECT EndDate
		FROM [HPXR].[dbo].[DAYS_AGED_CUBE_FEED]
		WHERE EndDate <= convert(varchar(8),getdate(),112)	--another safety check, fails if erroneous date is today and the Cube began processing yesterday
		GROUP BY EndDate
		HAVING count(*) >= 5	--safety check to ensure the date are pulling it not due to data issue (e.g. future paid dates)
	) ValidPaidDates
  )dt
  WHERE cf.[SERV_FROM_DT_KEY] >= 20090101


GO


