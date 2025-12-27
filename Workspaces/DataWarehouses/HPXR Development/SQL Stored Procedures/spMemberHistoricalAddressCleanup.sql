

USE [HPXR]
GO


/****** Object:  StoredProcedure [dbo].[spMemberHistoaricalAddressCleanup]    Script Date: 3/24/2014 3:24:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hansona
-- Create date: 
-- Description:	Returns a distinct set of Member eligibility across products\plans\etc for use in the Group YearMo fact table
-- Change Log
-- Date			User			Description of Change
-- 2019-09-19	James Hanson	Initial Creation
-- 2019-10-02	James Hanson	Added Rating Areas (Member)
-- 2019-10-19	James Hanson	Added logic to break out spans based on where an address is assigned to (home or mail)
-- 2019-12-11	James Hanson	Added logic to take the state from SBAD if the State is not found when Geocoding. ALso added logic to make FIPS code a StateCounty one instead of just a County one when pulling from Facets when alteryx cannot determine
--
-- =============================================
--exec spMemberHistoricalAddressCleanup

CREATE OR ALTER PROCEDURE [dbo].[spMemberHistoricalAddressCleanup] 
	 
as
BEGIN

	set nocount on;
	

	/*************************************************************************************************************************************/
	--this query will determine date spans for SBAD_TYPE_HOME and then roll them up so that if they are continuous they flow as such
	--This One Does Home address (next will do mail address)
	Drop Table If Exists #HomeAddressAssHistory

	SELECT 
		SBSB_CK
		,MEME_CK
		,SBAD_TYPE_HOME
		,AddyEffDate
		,AddyTermDate
	INTO #HomeAddressAssHistory
	FROM
	(
		SELECT SBSB_CK,MEME_CK,SBAD_TYPE_HOME,
		CASE 
			WHEN AddyEffDate1 IS NOT NULL THEN AddyEffDate1
			ELSE LAG(AddyEffDate1, 1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_HOME ORDER BY RowNum) END AddyEffDate, 
			AddyTermDate1 AS AddyTermDate
		FROM
		(
			SELECT  SBSB_CK,MEME_CK,SBAD_TYPE_HOME,AddyEffDate1,AddyTermDate1,RowNum
			FROM
			(
				SELECT SBSB_CK,MEME_CK,SBAD_TYPE_HOME
				,ROW_NUMBER() OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_HOME ORDER BY AddyEffDate,AddyTermDate) RowNum
				,CASE 
					WHEN LAG(AddyTermDate,1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_HOME ORDER BY AddyEffDate,AddyTermDate) IS NOT NULL 
						AND DATEDIFF(D, LAG(AddyTermDate, 1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_HOME ORDER BY AddyEffDate,AddyTermDate),AddyEffDate) <= 1 THEN NULL 
					ELSE AddyEffDate 
				END AddyEffDate1
				,CASE 
					WHEN LEAD(AddyTermDate,1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_HOME ORDER BY AddyEffDate,AddyTermDate) IS NOT NULL 
						AND DATEDIFF(D,AddyTermDate, LEAD(AddyEffDate, 1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_HOME ORDER BY AddyEffDate,AddyTermDate)) <= 1 THEN NULL 
					ELSE AddyTermDate 
				END AddyTermDate1
				FROM 
				(
					select
						case
							when lag(HIST_CREATE_DTM,1,null) OVER (PARTITION BY MEME_CK,SBSB_CK ORDER BY HIST_CREATE_DTM ASC) is null
								then '1/1/1900'
							else convert(date,HIST_CREATE_DTM) 
						end as AddyEffDate
						,isnull(Lead(dateadd(dd,-1,convert(date,HIST_CREATE_DTM)),1,null) OVER (PARTITION BY MEME_CK,SBSB_CK ORDER BY HIST_CREATE_DTM ASC),'12/31/9999') as AddyTermDate
						,HIST_IMAGE_CD,MEME_CK,SBSB_CK,SBAD_TYPE_HOME
					--INTO #HomeAddressHistory
					from  FACETS.audit.CMC_MEME_MEMBER
					where 
						HIST_IMAGE_CD = 'A'
					--order by CMC_MEME_MEMBER.HIST_CREATE_DTM,CMC_MEME_MEMBER.HIST_IMAGE_CD
				) foo
			) a WHERE 
					--SBSB_CK = 8659200
					--and 
					(AddyEffDate1 IS NOT NULL OR AddyTermDate1 IS NOT NULL)
		) b 
	) c WHERE AddyTermDate IS NOT NULL
	UNION
	select 
		SBSB_CK
		,MEME_CK
		,SBAD_TYPE_HOME
		,'1/1/1900' as AddyEffDate
		,'12/31/9999' as AddyTermDate
	from FACETS.dbo.CMC_MEME_MEMBER
	where MEME_CK not in
	(
		select MEME_CK
		from FACETS.audit.CMC_MEME_MEMBER
	)
	

	CREATE UNIQUE CLUSTERED INDEX  PK_HomeAddressAssHistory on #HomeAddressAssHistory(MEME_CK,SBSB_CK,AddyEffDate,AddyTermDate,SBAD_TYPE_HOME)

	/*************************************************************************************************************************************/
	--this query will determine date spans for SBAD_TYPE_HOME and then roll them up so that if they are continuous they flow as such
	--This One Does Mailing address (
	Drop Table If Exists #MailAddressAssHistory

	SELECT 
		SBSB_CK
		,MEME_CK
		,SBAD_TYPE_MAIL
		,AddyEffDate
		,AddyTermDate
	INTO #MailAddressAssHistory
	FROM
	(
		SELECT SBSB_CK,MEME_CK,SBAD_TYPE_MAIL,
		CASE 
			WHEN AddyEffDate1 IS NOT NULL THEN AddyEffDate1
			ELSE LAG(AddyEffDate1, 1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_MAIL ORDER BY RowNum) END AddyEffDate, 
			AddyTermDate1 AS AddyTermDate
		FROM
		(
			SELECT  SBSB_CK,MEME_CK,SBAD_TYPE_MAIL,AddyEffDate1,AddyTermDate1,RowNum
			FROM
			(
				SELECT SBSB_CK,MEME_CK,SBAD_TYPE_MAIL
				,ROW_NUMBER() OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_MAIL ORDER BY AddyEffDate,AddyTermDate) RowNum
				,CASE 
					WHEN LAG(AddyTermDate,1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_MAIL ORDER BY AddyEffDate,AddyTermDate) IS NOT NULL 
						AND DATEDIFF(D, LAG(AddyTermDate, 1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_MAIL ORDER BY AddyEffDate,AddyTermDate),AddyEffDate) <= 1 THEN NULL 
					ELSE AddyEffDate 
				END AddyEffDate1
				,CASE 
					WHEN LEAD(AddyTermDate,1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_MAIL ORDER BY AddyEffDate,AddyTermDate) IS NOT NULL 
						AND DATEDIFF(D,AddyTermDate, LEAD(AddyEffDate, 1) OVER(PARTITION BY SBSB_CK,MEME_CK,SBAD_TYPE_MAIL ORDER BY AddyEffDate,AddyTermDate)) <= 1 THEN NULL 
					ELSE AddyTermDate 
				END AddyTermDate1
				FROM 
				(
					select
						case
							when lag(HIST_CREATE_DTM,1,null) OVER (PARTITION BY MEME_CK,SBSB_CK ORDER BY HIST_CREATE_DTM ASC) is null
								then '1/1/1900'
							else convert(date,HIST_CREATE_DTM) 
						end as AddyEffDate
						,isnull(Lead(dateadd(dd,-1,convert(date,HIST_CREATE_DTM)),1,null) OVER (PARTITION BY MEME_CK,SBSB_CK ORDER BY HIST_CREATE_DTM ASC),'12/31/9999') as AddyTermDate
						,HIST_IMAGE_CD,MEME_CK,SBSB_CK,SBAD_TYPE_MAIL
					--INTO #HomeAddressHistory
					from  FACETS.audit.CMC_MEME_MEMBER
					where 
						HIST_IMAGE_CD = 'A'
					--order by CMC_MEME_MEMBER.HIST_CREATE_DTM,CMC_MEME_MEMBER.HIST_IMAGE_CD
				) foo
			) a WHERE 
					--SBSB_CK = 8659200
					--and 
					(AddyEffDate1 IS NOT NULL OR AddyTermDate1 IS NOT NULL)
		) b 
	) c WHERE AddyTermDate IS NOT NULL
	UNION
	select 
		SBSB_CK
		,MEME_CK
		,SBAD_TYPE_MAIL
		,'1/1/1900' as AddyEffDate
		,'12/31/9999' as AddyTermDate
	from FACETS.dbo.CMC_MEME_MEMBER
	where MEME_CK not in
	(
		select MEME_CK
		from FACETS.audit.CMC_MEME_MEMBER
	)

	CREATE UNIQUE CLUSTERED INDEX  PK_MailAddressAssHistory on #MailAddressAssHistory(MEME_CK,SBSB_CK,AddyEffDate,AddyTermDate,SBAD_TYPE_MAIL)

	/*************************************************************************************************************************************/


	--drop table if exists #memberSBAD_TYPE_Combinations
	--select distinct
	--	SBSB_CK
	--	,MEME_CK
	--	,SBAD_TYPE_HOME as SBAD_TYPE
	--INTO #memberSBAD_TYPE_Combinations
	--from FACETS.dbo.CMC_MEME_MEMBER
	--UNION
	--select
	--	SBSB_CK
	--	,MEME_CK
	--	,SBAD_TYPE_MAIL
	--from FACETS.dbo.CMC_MEME_MEMBER
	--UNION
	--select
	--	SBSB_CK
	--	,MEME_CK
	--	,SBAD_TYPE_HOME as SBAD_TYPE
	--from FACETS.audit.CMC_MEME_MEMBER
	--UNION
	--select
	--	SBSB_CK
	--	,MEME_CK
	--	,SBAD_TYPE_MAIL
	--from FACETS.audit.CMC_MEME_MEMBER
	
	--create unique clustered index memberSBAD_TYPE_Combinations_PK on #memberSBAD_TYPE_Combinations(SBSB_CK,SBAD_TYPE,MEME_CK)

	drop table if exists #AA_CMC_SBAD_ADDR_HISTORICAL_GEO_CountyCorrect
	select  
		SBSB_CK
		,SBAD_TYPE
		,CASS_AddressPlusSuite
		,CASS_Address2
		,CASS_City
		,case
			when isnull(CASS_State,'') = ''
				then SBAD_STATE
			else CASS_State
		end as CASS_State
		,CASS_CountyFIPS
		,case
			when isnull(CASS_CountyName,'') = ''
				then SBAD_COUNTY
			else CASS_CountyName
		end CASS_CountyName
		,CASS_ZIP
		,CASS_Plus4
		,GeoLevel
		,Lat
		,Lon
		,MatchStatus
		,Score
		,SBAD_EFF_DT
		,SBAD_TERM_DT
	INTO #AA_CMC_SBAD_ADDR_HISTORICAL_GEO_CountyCorrect
	from HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_GEO	


	--State FIPS Codes
	Drop Table If Exists #StateFIPS

	select 'AL' as StateCode ,'01' as StateFIPS 
	INTO #StateFIPS
	UNION
	select 'AK','02' UNION
	select 'AZ','04' UNION
	select 'AR','05' UNION
	select 'CA','06' UNION
	select 'CO','08' UNION
	select 'CT','09' UNION
	select 'DE','10' UNION
	select 'FL','12' UNION
	select 'GA','13' UNION
	select 'HI','15' UNION
	select 'ID','16' UNION
	select 'IL','17' UNION
	select 'IN','18' UNION
	select 'IA','19' UNION
	select 'KS','20' UNION
	select 'KY','21' UNION
	select 'LA','22' UNION
	select 'ME','23' UNION
	select 'MD','24' UNION
	select 'MA','25' UNION
	select 'MI','26' UNION
	select 'MN','27' UNION
	select 'MS','28' UNION
	select 'MO','29' UNION
	select 'MT','30' UNION
	select 'NE','31' UNION
	select 'NV','32' UNION
	select 'NH','33' UNION
	select 'NJ','34' UNION
	select 'NM','35' UNION
	select 'NY','36' UNION
	select 'NC','37' UNION
	select 'ND','38' UNION
	select 'OH','39' UNION
	select 'OK','40' UNION
	select 'OR','41' UNION
	select 'PA','42' UNION
	select 'RI','44' UNION
	select 'SC','45' UNION
	select 'SD','46' UNION
	select 'TN','47' UNION
	select 'TX','48' UNION
	select 'UT','49' UNION
	select 'VT','50' UNION
	select 'VA','51' UNION
	select 'WA','53' UNION
	select 'WV','54' UNION
	select 'WI','55' UNION
	select 'WY','56' UNION
	select 'AS','60' UNION
	select 'GU','66' UNION
	select 'MP','69' UNION
	select 'PR','72' UNION
	select 'VI','78' 


	--Update County Code
	UPDATE cc
	set CASS_CountyFIPS = sf.StateFIPS+mds.CountyCode
	from #AA_CMC_SBAD_ADDR_HISTORICAL_GEO_CountyCorrect cc
		join MDS.mdm.vwStateCounty mds
			on upper(cc.CASS_State) = upper(mds.StateCode) Collate SQL_Latin1_General_CP1_CI_AS 
			and lower(cc.CASS_CountyName) = lower(mds.CountyName) Collate SQL_Latin1_General_CP1_CI_AS 
		join #StateFIPS sf
			on cc.CASS_State = sf.StateCode
	where
		isnull(cc.CASS_CountyFIPS,'') = ''

	drop table if exists  #AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea
	drop table if exists  HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea

	--Merge Records Together
	SELECT SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyFIPS,CASS_CountyName,CASS_ZIP,CASS_Plus4 , SBAD_EFF_DT, SBAD_TERM_DT, GeoLevel ,Lat ,Lon ,MatchStatus, Score
	INTO #AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea
	FROM
	(
		SELECT SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyFIPS,CASS_CountyName,CASS_ZIP,CASS_Plus4,
		CASE 
			WHEN SBAD_EFF_DT1 IS NOT NULL THEN SBAD_EFF_DT1
			ELSE LAG(SBAD_EFF_DT1, 1) OVER(PARTITION BY SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyFIPS,CASS_CountyName,CASS_ZIP,CASS_Plus4, GeoLevel ,Lat ,Lon ,MatchStatus, Score ORDER BY RowNum) END SBAD_EFF_DT, 
			SBAD_TERM_DT1 AS SBAD_TERM_DT
		, GeoLevel ,Lat ,Lon ,MatchStatus, Score
		FROM
		(
			SELECT  SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyFIPS,CASS_CountyName,CASS_ZIP,CASS_Plus4, SBAD_EFF_DT1, SBAD_TERM_DT1, GeoLevel ,Lat ,Lon ,MatchStatus, Score, RowNum
			FROM
			(
				SELECT SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyFIPS,CASS_CountyName,CASS_ZIP,CASS_Plus4, SBAD_EFF_DT, SBAD_TERM_DT, GeoLevel ,Lat ,Lon ,MatchStatus, Score, ROW_NUMBER() OVER(PARTITION BY SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyFIPS,CASS_CountyFIPS,CASS_ZIP,CASS_Plus4, GeoLevel ,Lat ,Lon ,MatchStatus, Score ORDER BY SBAD_EFF_DT,SBAD_TERM_DT) RowNum,
				CASE 
					WHEN LAG(SBAD_TERM_DT,1) OVER(PARTITION BY SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyFIPS,CASS_CountyName,CASS_ZIP,CASS_Plus4, GeoLevel ,Lat ,Lon ,MatchStatus, Score ORDER BY SBAD_EFF_DT,SBAD_TERM_DT) IS NOT NULL 
						AND DATEDIFF(D, LAG(SBAD_TERM_DT, 1) OVER(PARTITION BY SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyName,CASS_CountyFIPS,CASS_ZIP,CASS_Plus4, GeoLevel ,Lat ,Lon ,MatchStatus, Score ORDER BY SBAD_EFF_DT,SBAD_TERM_DT),SBAD_EFF_DT) <= 1 THEN NULL 
					ELSE SBAD_EFF_DT 
				END SBAD_EFF_DT1,
				CASE 
					WHEN LEAD(SBAD_TERM_DT,1) OVER(PARTITION BY SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyFIPS,CASS_CountyName,CASS_ZIP,CASS_Plus4, GeoLevel ,Lat ,Lon ,MatchStatus, Score ORDER BY SBAD_EFF_DT,SBAD_TERM_DT) IS NOT NULL 
						AND DATEDIFF(D,SBAD_TERM_DT, LEAD(SBAD_EFF_DT, 1) OVER(PARTITION BY SBSB_CK,SBAD_TYPE,CASS_AddressPlusSuite,CASS_Address2,CASS_City,CASS_State,CASS_CountyFIPS,CASS_CountyName,CASS_ZIP,CASS_Plus4, GeoLevel ,Lat ,Lon ,MatchStatus, Score ORDER BY SBAD_EFF_DT,SBAD_TERM_DT)) <= 1 THEN NULL 
					ELSE SBAD_TERM_DT 
				END SBAD_TERM_DT1
				FROM #AA_CMC_SBAD_ADDR_HISTORICAL_GEO_CountyCorrect	
			) a WHERE 
					--SBSB_CK = 8659200
					--and 
					(SBAD_EFF_DT1 IS NOT NULL OR SBAD_TERM_DT1 IS NOT NULL)
		) b 
	) c WHERE SBAD_TERM_DT IS NOT NULL
	order by SBAD_TYPE,SBAD_EFF_DT


	--Remove overlapped records
	delete sub
	from #AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea	sub
		join #AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea	 par
			on par.SBSB_CK = sub.SBSB_CK
			and par.SBAD_TYPE = sub.SBAD_TYPE
			and sub.SBAD_EFF_DT between par.SBAD_EFF_DT and par.SBAD_TERM_DT
			and sub.SBAD_TERM_DT between par.SBAD_EFF_DT and par.SBAD_TERM_DT
			and NOT	--Not the same Record
			(
				sub.SBAD_EFF_DT = par.SBAD_EFF_DT
				AND
				sub.SBAD_TERM_DT = par.SBAD_TERM_DT
			)



	--update records where the Term Date is the same as the Effective Date of the next record, set Term Date to Term Date - 1 Day
	update fir
	set fir.SBAD_TERM_DT = dateadd(dd,-1,fir.SBAD_TERM_DT)
	from #AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea	fir
		join #AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea	 sec
			on fir.SBSB_CK = sec.SBSB_CK
			and fir.SBAD_TYPE = sec.SBAD_TYPE
			and fir.SBAD_TERM_DT = sec.SBAD_EFF_DT
			and NOT	--Not the same Record
			(
				fir.SBAD_EFF_DT = sec.SBAD_EFF_DT
				AND
				fir.SBAD_TERM_DT = sec.SBAD_TERM_DT
			)

	--select * from #AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea

/***************************************************************************************************************************/
	drop table if exists #AddressHistoryAndAssignment

	select distinct
		SBAD.*
		,HomeAddressAssHistory.MEME_CK
		,HomeAddressAssHistory.AddyEffDate
		,HomeAddressAssHistory.AddyTermDate
		,'HOME' as AddressAssignment
	INTO #AddressHistoryAndAssignment
	from #AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea SBAD
		join #HomeAddressAssHistory HomeAddressAssHistory
			on SBAD.SBSB_CK = HomeAddressAssHistory.SBSB_CK
			and SBAD.SBAD_TYPE = HomeAddressAssHistory.SBAD_TYPE_HOME
			and 
			(
				SBAD.SBAD_EFF_DT between HomeAddressAssHistory.AddyEffDate and HomeAddressAssHistory.AddyTermDate
				OR
				SBAD.SBAD_TERM_DT between HomeAddressAssHistory.AddyEffDate and HomeAddressAssHistory.AddyTermDate
				OR
				HomeAddressAssHistory.AddyEffDate between SBAD.SBAD_EFF_DT and SBAD.SBAD_TERM_DT
				OR
				HomeAddressAssHistory.AddyTermDate between SBAD.SBAD_EFF_DT and SBAD.SBAD_TERM_DT
			)
	UNION ALL
	select distinct
		SBAD.*
		,MailAddressAssHistory.MEME_CK
		,MailAddressAssHistory.AddyEffDate
		,MailAddressAssHistory.AddyTermDate
		,'MAIL' as AddressAssignment
	from #AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_NoRatingArea SBAD
		join #MailAddressAssHistory MailAddressAssHistory
			on SBAD.SBSB_CK = MailAddressAssHistory.SBSB_CK
			and SBAD.SBAD_TYPE = MailAddressAssHistory.SBAD_TYPE_MAIL
			and 
			(
				SBAD.SBAD_EFF_DT between MailAddressAssHistory.AddyEffDate and MailAddressAssHistory.AddyTermDate
				OR
				SBAD.SBAD_TERM_DT between MailAddressAssHistory.AddyEffDate and MailAddressAssHistory.AddyTermDate
				OR
				MailAddressAssHistory.AddyEffDate between SBAD.SBAD_EFF_DT and SBAD.SBAD_TERM_DT
				OR
				MailAddressAssHistory.AddyTermDate between SBAD.SBAD_EFF_DT and SBAD.SBAD_TERM_DT
			)
	/*************************************************************************************************************************************/

	--Roll up Member addresses with Rating Area Spans and address assignment history
	drop table if exists #FinalAddyAlmost

	;with ValidDatesAddy as 
		(	

		--Address dates
		select distinct
			MEME_CK
			,SBSB_CK
			,AddressAssignment
			,SBAD_EFF_DT as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from #AddressHistoryAndAssignment AddressHistoryAndAssignment
		UNION
		select 
			MEME_CK
			,SBSB_CK
			,AddressAssignment
			,SBAD_TERM_DT as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from #AddressHistoryAndAssignment AddressHistoryAndAssignment

		UNION

		--Address dates
			select 
			MEME_CK
			,SBSB_CK
			,AddressAssignment
			,AddyEffDate as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from #AddressHistoryAndAssignment AddressHistoryAndAssignment
		UNION
		select 
			MEME_CK
			,SBSB_CK
			,AddressAssignment
			,AddyTermDate as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from #AddressHistoryAndAssignment AddressHistoryAndAssignment

		UNION
	
		--Rating Areas (PSE, excluding Idaho <= 12/31/2017)
		select distinct
			MEME_CK
			,SBSB_CK
			,AddressAssignment
			,CR.EffectiveDate as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from #AddressHistoryAndAssignment addy
			join PSE.dbo.RatingAreaByCounty CR
				on UPPER(addy.CASS_CountyName) = UPPER(CR.CountyName)
				AND NOT
				(
					CR.StateID = 'ID'
					AND
					year(CR.TermDate) > 2017
				)
		UNION
		select distinct
			MEME_CK
			,SBSB_CK
			,AddressAssignment
			,CR.TermDate as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from #AddressHistoryAndAssignment addy
			join PSE.dbo.RatingAreaByCounty CR
				on UPPER(addy.CASS_CountyName) = UPPER(CR.CountyName)
				AND NOT
				(
					CR.StateID = 'ID'
					AND
					year(CR.TermDate) > 2017
				)

		
		UNION
	
		--Rating Areas (PSE, only including Idaho <= 12/31/2017)
		select distinct
			MEME_CK
			,SBSB_CK
			,AddressAssignment
			,CR.EffectiveDate as SpanDate
			,convert(varchar(255),'1-Eff') as DateComp
		from #AddressHistoryAndAssignment addy
			join PSE.dbo.RatingAreaByCounty CR
				on left(addy.CASS_ZIP,3) = CR.ZipPrefix
				and addy.CASS_State = CR.StateID
				AND 
				(
					CR.StateID = 'ID'
					AND
					year(CR.TermDate) <= 2017
				)
		UNION
		select distinct
			MEME_CK
			,SBSB_CK
			,AddressAssignment
			,CR.TermDate as SpanDate
			,convert(varchar(255),'3-Term') as DateComp
		from #AddressHistoryAndAssignment addy
			join PSE.dbo.RatingAreaByCounty CR
				on left(addy.CASS_ZIP,3) = CR.ZipPrefix
				and addy.CASS_State = CR.StateID
				AND
				(
					CR.StateID = 'ID'
					AND
					year(CR.TermDate) <= 2017
				)

		)
		,ValidDatesWBreaksAddy as
		(
			--existing eff and term dates
			select 
				MEME_CK
				,SBSB_CK
				,AddressAssignment
				,SpanDate
				,DateComp
			from ValidDatesAddy
	
			UNION
			--add new term dates (to avoid overlapping records) and to ensure eff to term flow works
			select 
				MEME_CK
				,SBSB_CK
				,AddressAssignment
				,case 
					when 
							lag(SpanDate,1) over (partition by MEME_CK,SBSB_CK,AddressAssignment order by SpanDate,DateComp) 
								= case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
							--next check to make sure the prior date is a term, if so don't add record
							and lag(DateComp,1) over (partition by MEME_CK,SBSB_CK,AddressAssignment order by SpanDate,DateComp) = '3-Term'
							and DateComp = '1-Eff'	--current record is an effective date
						then null
					when 
							DateComp = '1-Eff'
							--make sure the prior date is not a term (since we are adding a new term)
							--and isnull(lag(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp),'') <> '3-Term'
						then case when SpanDate = '1900/01/01' then SpanDate else dateadd(dd,-1,SpanDate) end
					else null
				end as SpanDate
				--,Source
				,'4-NewTerm' as DateComp
			
			from ValidDatesAddy
	
			UNION
			--add new eff dates (to avoid overlapping records) and to ensure eff to term flow works
			select 
				MEME_CK
				,SBSB_CK
				,AddressAssignment
				,case 
					when 
							lead(SpanDate,1) over (partition by MEME_CK,SBSB_CK,AddressAssignment order by SpanDate,DateComp) = 
								case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
							--next check to see if next date is an effective date, if so do not add a new record
							and isnull(lead(DateComp,1) over (partition by MEME_CK,SBSB_CK,AddressAssignment  order by SpanDate,DateComp),'') = '1-Eff'
							and DateComp = '3-Term'	--current record is a term
						then null
					when 
							DateComp = '3-Term'
							--check to make sure prior date is not an effective date (since we are adding an effective date)
							--and lead(DateComp,1) over (partition by MEME_CK,GRGR_CK,CSPD_CAT order by SpanDate,DateComp) <> '1-Eff'
						then case when SpanDate = '9999/12/31' then SpanDate else dateadd(dd,1,SpanDate) end
					else null
				end as SpanDate
				--,Source
				,'2-NewEff' as DateComp
			
			from ValidDatesAddy
		)
	
		--order the rows so we can pull in only the correct records (use even rows and pull the next (lead) row for the term date
		,ValidDatesOrderedAddy as
		(
			select  
				ROW_NUMBER() OVER (Partition by MEME_CK, SBSB_CK,AddressAssignment order by SpanDate,DateComp) as ID
				,MEME_CK
				,SBSB_CK
				,AddressAssignment
				,SpanDate/*,Source*/
				,DateComp
			from ValidDatesWBreaksAddy
			where SpanDate is not null
		)
		--Pull in the current valid from and the next (lead) date as term
		,ValidDatesFinalAddy as
		(
			Select 
				ID
				,MEME_CK
				,SBSB_CK
				,AddressAssignment
				,SpanDate as ValidFrom
				,lead(SpanDate,1) over (partition by MEME_CK,SBSB_CK,AddressAssignment Order by SpanDate,DateComp) ValidTo	--use lead Window function to pull in the the next date
				from ValidDatesOrderedAddy
		)
			select distinct 
				addy.MEME_CK
				,addy.SBSB_CK
				,addy.AddressAssignment
				,addy.SBAD_TYPE
				,addy.CASS_AddressPlusSuite
				,addy.CASS_Address2
				,addy.CASS_City
				,addy.CASS_State
				,addy.CASS_CountyFIPS
				,addy.CASS_CountyName
				,addy.CASS_ZIP
				,addy.CASS_Plus4
				,addy.GeoLevel
				,addy.Lat
				,addy.Lon
				,addy.MatchStatus
				,addy.Score
				,ValidDatesFinalAddy.ValidFrom
				,ValidDatesFinalAddy.ValidTo
				,isnull(analCounties.RA_eff2018,'') as PS_RatingArea
				,coalesce(convert(varchar(10),CR.RatingAreaID),convert(varchar(10),CR_IdahoZip.RatingAreaID),'') as PSE_RatingArea
				,coalesce(CR.CMSRatingArea,CR_IdahoZip.CMSRatingArea,'') as CMS_RatingArea
				,coalesce(CR.ACARatingArea,CR_IdahoZip.ACARatingArea,'') as ACA_RatingArea
		
			INTO #FinalAddyAlmost
			from ValidDatesFinalAddy
			
				join #AddressHistoryAndAssignment addy	
					on ValidDatesFinalAddy.SBSB_CK = addy.SBSB_CK
					and ValidDatesFinalAddy.MEME_CK = addy.MEME_CK
					and ValidDatesFinalAddy.AddressAssignment = addy.AddressAssignment
					and addy.SBAD_TERM_DT >= ValidDatesFinalAddy.ValidFrom
					and addy.SBAD_EFF_DT <= ValidDatesFinalAddy.ValidTo
					and addy.AddyTermDate >= ValidDatesFinalAddy.ValidFrom
					and addy.AddyEffDate <= ValidDatesFinalAddy.ValidTo
				--join #memberSBAD_TYPE_Combinations combos
				--	on addy.SBSB_CK = combos.SBSB_CK
				--	and addy.SBAD_TYPE = combos.SBAD_TYPE
				left join PSE.dbo.RatingAreaByCounty CR
					on UPPER(addy.CASS_CountyName) = UPPER(CR.CountyName)
					and addy.CASS_State = CR.StateID
					AND NOT
					(
						CR.StateID = 'ID'
						AND
						year(CR.TermDate) > 2017
					)
					and CR.TermDate >= ValidDatesFinalAddy.ValidFrom
					and CR.EffectiveDate <= ValidDatesFinalAddy.ValidTo
			
				left join PSE.dbo.RatingAreaByCounty CR_IdahoZip
					on left(addy.CASS_ZIP,3) = CR_IdahoZip.ZipPrefix
					and addy.CASS_State = CR_IdahoZip.StateID
					AND
					(
						CR_IdahoZip.StateID = 'ID'
						AND
						year(CR_IdahoZip.TermDate) <= 2017
					)
					and CR_IdahoZip.TermDate >= ValidDatesFinalAddy.ValidFrom
					and CR_IdahoZip.EffectiveDate <= ValidDatesFinalAddy.ValidTo
		
				left join MDS.mdm.vwAnalyticsMDMCounties analCounties
					on UPPER(addy.CASS_CountyName) = UPPER(analCounties.Name) collate SQL_Latin1_General_CP1_CI_AS
					and UPPER(addy.CASS_State) = UPPER(analCounties.State_Code) collate SQL_Latin1_General_CP1_CI_AS


			where 	
				ValidDatesFinalAddy.ID % 2 = 0	--pull in even numbers only and use next record (lead) to obtain the term date
	

			create clustered index IX01_FinalAddyAlmost on #FinalAddyAlmost(MEME_CK,SBSB_CK,AddressAssignment,ValidFrom,ValidTo)

			--If this is the first address for the member and addressassignment then set valid from to 1/1/900 (there are many cases where the address is not logged in the audit table until after the eligiblity has began - think retro enrollments)
			UPDATE upd
			set ValidFrom = '1/1/1900'
			from  #FinalAddyAlmost upd
			join (
					select *
					from
					(
						select 
							MEME_CK
							,SBSB_CK
							,AddressAssignment
							,ValidFrom
							,ValidTo
							,lag(ValidTo,1,null) OVER (Partition by MEME_CK,SBSB_CK,AddressAssignment order by ValidFrom) as PriorValidTo
						from #FinalAddyAlmost
						--where MEME_CK = '35491151'
					) fooooooo
					where
						PriorValidTo is null
				) foo
				on upd.MEME_CK = foo.MEME_CK
				and upd.SBSB_CK = foo.SBSB_CK
				and upd.AddressAssignment = foo.AddressAssignment
				and upd.ValidFrom = foo.ValidFrom
				and upd.ValidTo = foo.ValidTo

		truncate table HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea
		
		INSERT INTO HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea
		select 
			*
			,HASHBYTES('SHA2_512',convert(varchar(10),MEME_CK)+convert(varchar(10),SBSB_CK)+AddressAssignment+SBAD_TYPE+convert(varchar(8),ValidFrom,112)+convert(varchar(8),ValidTo,112)+CASS_AddressPlusSuite+CASS_Address2+CASS_City+isnull(CASS_CountyFIPS,'')+CASS_CountyName+isnull(CASS_Plus4,'')+CASS_State+CASS_ZIP+ACA_RatingArea+CMS_RatingArea+GeoLevel+isnull(convert(varchar(25),Lat),'')+isnull(convert(varchar(25),Lon),'')+MatchStatus+PS_RatingArea+convert(varchar(10),PSE_RatingArea)+isnull(convert(varchar(6),Score),'')) as UniqueAddressGeoRatingAreaId
	
		from #FinalAddyAlmost
		order by 
			MEME_CK,SBSB_CK,AddressAssignment,ValidTo,ValidFrom

		/*
		Msg 2601, Level 14, State 1, Procedure spMemberHistoricalAddressCleanup, Line 339 [Batch Start Line 24]
		Cannot insert duplicate key row in object 'stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea' with unique index 'AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea_PK'. The duplicate key value is (1300, HOME, H, Dec 31 9999 12:00AM, Dec 31 2013 12:00AM).
		The statement has been terminated.

		*/


END
GO


--select *
--from HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea
--where MEME_CK = 1300
--order by AddressAssginment,ValidFrom

----select *
----from FACETS.audit.CMC_SBAD_ADDR
----where SBSB_CK = 1300
----and HIST_IMAGE_CD = 'A'
----order by HIST_CREATE_DTM


--CREATE UNIQUE CLUSTERED INDEX AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea_PK on HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea(MEME_CK,AddressAssginment,SBAD_TYPE,ValidTo,ValidFrom)
--CREATE UNIQUE NONCLUSTERED INDEX AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea_AK on HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea(UniqueAddressGeoRatingAreaId)