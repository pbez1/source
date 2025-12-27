USE [HPXR]
GO

/****** Object:  View [dbo].[vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE]    Script Date: 3/5/2018 10:47:40 AM ******/
DROP VIEW [dbo].[vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE]
GO

/****** Object:  View [dbo].[vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE]    Script Date: 3/5/2018 10:47:40 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--select top 1000 * from [vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE]
CREATE VIEW [dbo].[vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE] AS 
	select 
			INSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE.* 
			,ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) as MemberAge
			,case 
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 0 and 17
					then '00-17'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 18 and 64
					then '18-64'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) >= 65
					then '65+'
				else 'Unkown'
			end as AGE_GRP_CHILD_ADULT_ELDER
			,case
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) = 0
					then '00'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 1 and 4
					then '01-04'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 5 and 9
					then '05-09'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 10 and 14
					then '10-14'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 15 and 19
					then '15-19'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 20 and 24
					then '20-24'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 25 and 29
					then '25-29'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 30 and 34
					then '30-34'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 35 and 39
					then '35-39'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 40 and 44
					then '40-44'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 45 and 49
					then '45-49'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 50 and 54
					then '50-54'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 55 and 59
					then '55-59'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 60 and 64
					then '60-64'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 65 and 69
					then '65-69'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 70 and 74
					then '70-74'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 75 and 79
					then '75-79'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 80 and 84
					then '80-84'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) >= 85
					then '85+'
				else 'Unkown'
			end as AGE_GRP_STD_CENSUS_19
	from HPXR.dbo.INSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE
		join HPXR.dbo.MEMBER_DIM 
			on INSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE.MEM_KEY = MEMBER_DIM.MEM_KEY
		join HPXR.dbo.DATE_DIM
			on INSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE.PERIOD_END_DT_KEY = DATE_DIM.DT_KEY

GO


USE [HPXR]
GO

/****** Object:  View [dbo].[vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE]    Script Date: 3/5/2018 10:47:40 AM ******/
DROP VIEW [dbo].[vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE]
GO

/****** Object:  View [dbo].[vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE]    Script Date: 3/5/2018 10:47:40 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--select top 1000 * from [vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE]
CREATE VIEW [dbo].[vwINSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE] AS 
	select 
			INSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE.* 
			,ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) as MemberAge
			,case 
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 0 and 17
					then '00-17'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 18 and 64
					then '18-64'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) >= 65
					then '65+'
				else 'Unkown'
			end as AGE_GRP_CHILD_ADULT_ELDER
			,case
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) = 0
					then '00'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 1 and 4
					then '01-04'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 5 and 9
					then '05-09'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 10 and 14
					then '10-14'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 15 and 19
					then '15-19'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 20 and 24
					then '20-24'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 25 and 29
					then '25-29'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 30 and 34
					then '30-34'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 35 and 39
					then '35-39'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 40 and 44
					then '40-44'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 45 and 49
					then '45-49'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 50 and 54
					then '50-54'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 55 and 59
					then '55-59'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 60 and 64
					then '60-64'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 65 and 69
					then '65-69'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 70 and 74
					then '70-74'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 75 and 79
					then '75-79'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) between 80 and 84
					then '80-84'
				when ReportAux.dbo.fnAgeYears(MEMBER_DIM.BIRTH_DT,DATE_DIM.DATE_VALUE) >= 85
					then '85+'
				else 'Unkown'
			end as AGE_GRP_STD_CENSUS_19
	from HPXR.dbo.INSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE
		join HPXR.dbo.MEMBER_DIM 
			on INSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE.MEM_KEY = MEMBER_DIM.MEM_KEY
		join HPXR.dbo.DATE_DIM
			on INSIGHT_FACT_DAL_ONE_PAGE_ARCHIVE.PERIOD_END_DT_KEY = DATE_DIM.DT_KEY

GO


