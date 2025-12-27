
IF OBJECT_ID('dbo.PR_POPULATE_ZZ_WORKING_HUM_EMAIL') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_HUM_EMAIL
    IF OBJECT_ID('dbo.PR_POPULATE_ZZ_WORKING_HUM_EMAIL') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_HUM_EMAIL >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_HUM_EMAIL >>>'
END
go

CREATE PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_HUM_EMAIL

AS 

-- ************************************************************************
-- Procedure Name:  PR_POPULATE_ZZ_WORKING_HUM_EMAIL					
-- Creation Date: 10/08/2009							
-- Copyright: PacificSource					
-- Written by: Jody Pilsworth						
--									
-- Purpose: Drop and Rebuild working stage table of HUM/HealthWeb Emails at the MEME_CK level
-- 									
-- Dependencies: <list any programming dependencies - tables, etc.>	
--									
-- Input Parameters: <list any input parameters>			
--									
-- Output Parameters: <list any output parameters>			
--									
-- Return Status: <list any return codes>				
--									
-- Usage: <a sample usage statement>					
--									
-- Local Variables/Tables: <list all local variables/tables used>	
--									
-- Called By: <what this is called by>					
--									
-- Calls: <anything this script calls>					
--									
-- Data Modifications: <any modifications to tables>			
--									
-- Last Development/Refinement Edit: 2/28/2012					
--									
-- Major Updates:							
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	10/15/2009	Jody Pilsworth	Commented out section: Dependents without own HUM accounts
--	02/28/2012	Jody Pilsworth	Added logic to pull in the HUM account min start date 
--								to be used in choosing eith the Facets or Hum emails in MEMBER_DIM ETL
--
-- ************************************************************************


-- Testing: EXEC PR_POPULATE_ZZ_WORKING_HUM_EMAIL


-- Checking for Existence of Temp Table
--IF OBJECT_ID(N'tempdb..#HUM_Email', N'U') IS NOT NULL 
--DROP TABLE #HUM_Email;
--GO

-- Checking for Existence of stage working Table
IF OBJECT_ID(N'HPXR.stage.ZZ_WORKING_HUM_EMAIL', N'U') IS NOT NULL 
DROP TABLE HPXR.stage.ZZ_WORKING_HUM_EMAIL;

-- Subscribers with HUM Account
Select Distinct
	MEME.MEME_CK AS MEME_CK
	,EXPM.EXTU_ID AS EXTU_ID
	,U.SYSUSERID
	,UPPER(M.EMAIL) AS EMAIL
	,'Subscribers  ' AS FacetsHumMatch
	,E.EFFSTARTDATE AS HUM_EMAIL_DT
Into HPXR.stage.ZZ_WORKING_HUM_EMAIL
From
	FACETS.dbo.CMC_MEME_MEMBER AS MEME
	 Inner Join FACETS.dbo.ER_TB_SYST_EXPM_XPERMISSIONS AS EXPM
		ON CONVERT(CHAR,MEME.MEME_CK) = EXPM.EXPM_DATA
	 Inner Join HUM.dbo.USERS AS U 
		ON U.EXTERNALID = EXPM.EXTU_ID
	 Inner Join HUM.dbo.MEMBERS AS M
		ON M.SYSUSERID = U.SYSUSERID
	 Left Join (Select SYSUSERID,MIN(EFFSTARTDATE) AS EFFSTARTDATE From HUM.dbo.USERS Group By SYSUSERID) AS E
		ON M.SYSUSERID = E.SYSUSERID
Where
	MEME.MEME_REL = 'M'


-- Dependents with own HUM accounts
Insert Into HPXR.stage.ZZ_WORKING_HUM_EMAIL
Select Distinct
	MEME.MEME_CK
	,EXPM.EXTU_ID
	,U.SYSUSERID
	,UPPER(M.EMAIL) AS EMAIL
	,'Dependents-A' AS FacetsHumMatch
	,E.EFFSTARTDATE AS HUM_EMAIL_DT
From
	FACETS.dbo.CMC_MEME_MEMBER AS MEME
	 Inner Join FACETS.dbo.CMC_SBAD_ADDR AS SBAD
		ON MEME.SBSB_CK = SBAD.SBSB_CK
	 Inner Join FACETS.dbo.ER_TB_SYST_EXPM_XPERMISSIONS AS EXPM
		ON CONVERT(CHAR,MEME.MEME_CK) = EXPM.EXPM_DATA
	 Left Join HUM.dbo.USERS AS U 
		ON U.EXTERNALID = EXPM.EXTU_ID
	 Left Join HUM.dbo.MEMBERS AS M
		ON M.SYSUSERID = U.SYSUSERID
	 Left Join (Select SYSUSERID,MIN(EFFSTARTDATE) AS EFFSTARTDATE From HUM.dbo.USERS Group By SYSUSERID) AS E
		ON M.SYSUSERID = E.SYSUSERID
Where
	M.EMAIL <> ''
 	AND MEME.MEME_REL <> 'M'
	--AND EXPM.EXPM_DATA IN ('1511200','1511201','860150','860151','860152')
	AND EXPM.EXTU_ID NOT IN 
		(
			Select Distinct	EXPM.EXTU_ID
			From
				FACETS.dbo.CMC_MEME_MEMBER AS MEME
				 Inner Join FACETS.dbo.ER_TB_SYST_EXPM_XPERMISSIONS AS EXPM
					ON CONVERT(CHAR,MEME.MEME_CK) = EXPM.EXPM_DATA
				 Inner Join HUM.dbo.USERS AS U 
					ON U.EXTERNALID = EXPM.EXTU_ID
				 Inner Join HUM.dbo.MEMBERS AS M
					ON M.SYSUSERID = U.SYSUSERID
			Where
				MEME.MEME_REL = 'M'
		)

-- Dependents without own HUM accounts
----Insert Into #HUM_Email
--Insert Into HPXR.stage.ZZ_WORKING_HUM_EMAIL
--Select Distinct
--	MEME.MEME_CK
--	,EXPM.EXTU_ID
--	,U.SYSUSERID
--	,UPPER(M.EMAIL) AS EMAIL
--	,'Dependents-B' AS FacetsHumMatch
--From
--	FACETS.dbo.CMC_MEME_MEMBER AS MEME
--	 Inner Join FACETS.dbo.CMC_SBAD_ADDR AS SBAD
--		ON MEME.SBSB_CK = SBAD.SBSB_CK
--	 Inner Join FACETS.dbo.ER_TB_SYST_EXPM_XPERMISSIONS AS EXPM
--		ON CONVERT(CHAR,MEME.MEME_CK) = EXPM.EXPM_DATA
--	 Left Join HUM.dbo.USERS AS U 
--		ON U.EXTERNALID = EXPM.EXTU_ID
--	 Left Join HUM.dbo.MEMBERS AS M
--		ON M.SYSUSERID = U.SYSUSERID
--Where
--	M.EMAIL <> ''
-- 	AND MEME.MEME_REL <> 'M'
--	--AND EXPM.EXPM_DATA IN ('1511200','1511201','860150','860151','860152')
--	AND MEME.MEME_CK NOT IN 
--		(
--			Select Distinct MEME.MEME_CK
--			From
--				FACETS.dbo.CMC_MEME_MEMBER AS MEME
--				 Inner Join FACETS.dbo.CMC_SBAD_ADDR AS SBAD
--					ON MEME.SBSB_CK = SBAD.SBSB_CK
--				 Inner Join FACETS.dbo.ER_TB_SYST_EXPM_XPERMISSIONS AS EXPM
--					ON CONVERT(CHAR,MEME.MEME_CK) = EXPM.EXPM_DATA
--				 Left Join HUM.dbo.USERS AS U 
--					ON U.EXTERNALID = EXPM.EXTU_ID
--				 Left Join HUM.dbo.MEMBERS AS M
--					ON M.SYSUSERID = U.SYSUSERID
--			Where
--				M.EMAIL <> ''
-- 				AND MEME.MEME_REL <> 'M'
--				AND EXPM.EXTU_ID NOT IN 
--					(
--						Select Distinct	EXPM.EXTU_ID
--						From
--							FACETS.dbo.CMC_MEME_MEMBER AS MEME
--							 Inner Join FACETS.dbo.ER_TB_SYST_EXPM_XPERMISSIONS AS EXPM
--								ON CONVERT(CHAR,MEME.MEME_CK) = EXPM.EXPM_DATA
--							 Inner Join HUM.dbo.USERS AS U 
--								ON U.EXTERNALID = EXPM.EXTU_ID
--							 Inner Join HUM.dbo.MEMBERS AS M
--								ON M.SYSUSERID = U.SYSUSERID
--						Where
--							MEME.MEME_REL = 'M'
--					)
--		)
--	AND MEME.MEME_CK NOT IN 
--		(
--			Select Distinct	MEME.MEME_CK
--			From
--				FACETS.dbo.CMC_MEME_MEMBER AS MEME
--				 Inner Join FACETS.dbo.ER_TB_SYST_EXPM_XPERMISSIONS AS EXPM
--					ON CONVERT(CHAR,MEME.MEME_CK) = EXPM.EXPM_DATA
--				 Inner Join HUM.dbo.USERS AS U 
--					ON U.EXTERNALID = EXPM.EXTU_ID
--				 Inner Join HUM.dbo.MEMBERS AS M
--					ON M.SYSUSERID = U.SYSUSERID
--			Where
--				MEME.MEME_REL = 'M'
--		)


-- Deleting all but the latest record
-- ==================================

--Delete #HUM_Email
Delete HPXR.stage.ZZ_WORKING_HUM_EMAIL
--Select E.*,K.MEME_CK
From 
	--#HUM_Email AS E
	HPXR.stage.ZZ_WORKING_HUM_EMAIL AS E
	  Left Join
		(
			Select MEME_CK,EXTU_ID,MAX(SYSUSERID) AS SYSUSERID
			--From #HUM_Email
			From HPXR.stage.ZZ_WORKING_HUM_EMAIL
			Group By MEME_CK,EXTU_ID
		) K	--Keepers
		ON E.MEME_CK = K.MEME_CK
			AND E.EXTU_ID = K.EXTU_ID
			AND E.SYSUSERID = K.SYSUSERID
Where
	--E.MEME_CK = 7730751 AND
	K.MEME_CK IS NULL



-- ===================================================

-- Testing:

--Select *
--From #HUM_Email
--Where MEME_CK = 7822600	--7730751
--
--Select *
--From #HUM_Email
--Where MEME_CK = 7730751
--
--Select MEME_CK,FacetsHumMatch,Count(*)
--From #HUM_Email
--Group By MEME_CK,FacetsHumMatch
--Having Count(*) > 1
--
--Select Sum(DupCount)
--From 
--(
--Select MEME_CK,FacetsHumMatch,Count(*) AS DupCount
--From #HUM_Email
--Group By MEME_CK,FacetsHumMatch
--Having Count(*) > 1
--) AS T1

--======================================================


-- Final Select for SP return
-- ==========================
Select *
--From #HUM_Email
From HPXR.stage.ZZ_WORKING_HUM_EMAIL

GO

IF OBJECT_ID('dbo.PR_POPULATE_ZZ_WORKING_HUM_EMAIL') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_HUM_EMAIL >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_ZZ_WORKING_HUM_EMAIL >>>'
go
