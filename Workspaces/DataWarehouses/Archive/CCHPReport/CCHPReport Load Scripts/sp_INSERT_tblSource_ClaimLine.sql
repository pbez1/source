USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblSource_ClaimLine]    Script Date: 03/18/2009 10:48:36 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblSource_ClaimLine]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblSource_ClaimLine]

--execute [sp_INSERT_tblSource_ClaimLine] 'PHT'
-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- Updated by: James Hanson
-- Last Updated: 2010/09/14
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--									Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
--	2013-08-26		James Hanson	Changing UB92 table on PHTech to use the claim_institutional table. UB92 is being phased out
--	2014-06-27		James Hanson	Added numFFSEquivalentAmount to PHTech script
--	2014-09-03		James Hanson	Changed UB92_BILL_TYPE_CODE table to use bill_type_code due to db changes
--									Changed ub92_patient_status_code TABLE TO USE patient_status_code due to db changes
--									Changed ub92_admission_source_code table to use admission_source_code due to db changes
--									Changed UB92_admission_type_code table to use admission_type_code due to db changes
--	2015-07-08		James Hanson	Updating way to pull in provider_id and member_id due to changes made by PHTech
--
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblSource_ClaimLine] 
	@src varchar(3)

 AS

BEGIN


--Declaring global variable to restrict claims load
DECLARE @startdate DATETIME
SELECT  @startdate = (SELECT MIN(GlobalDateVariable) from CCHPREPORT.dbo.tblSysGlobalDateVariable)



/**************************************************************************

Pick your source of data and it will load it into the Staging Claim Table

	COI = PowerSTEPP
	QVI = QVI
	PHT = PHTECH
	QNX = QNXT

**************************************************************************/

	IF @src='COI'
		BEGIN 

			PRINT 'Currently this step is skipped unless there is reason to reload this table'

		/*********************PowerStepp Load***************************/


/*
			TRUNCATE TABLE mephitic.DBO.tblSourceCOI_FactClaimLine
			
			insert into mephitic.dbo.tblSourceCOI_FactClaimLine
			
			SELECT DISTINCT
				NULL AS [sysFactClaimId]
				,claimlin.claimno as [txtClaimNumber]
				,SUBSTRING(claimlin.claimno, 1, 2) 
					  + SUBSTRING(claimlin.claimno, 3, 1) 
					  + SUBSTRING(claimlin.claimno, 9, 2) 
					  + SUBSTRING(claimlin.claimno, 12, 2) 
					  + SUBSTRING(claimlin.claimno, 6, 2) 
					  + SUBSTRING(claimlin.claimno, 14, 1) 
					  + SUBSTRING(claimlin.claimno, 15, 3) 
					  + SUBSTRING(claimlin.claimno, 18, 1) 
					  + SUBSTRING(claimlin.claimno, 19, 2) AS [txtFormattedClaimNumber]
				,claimlin.[lineno] as [intClaimLineNumber]
				,( RTRIM(claimlin.claimno) + '_'	+ CAST(claimlin.[lineno] AS VARCHAR) ) as [txtClaimLineKey]
				,claimlin.claimno as [txtOriginalClaimNumber]
				,ISNULL(claimlin.statcd,'') as [sysDimClaimStatusId]
				,ISNULL(claimlin.membno,'') as [sysDimMemberId]
				--pulling member where no match to update table later
				,CASE 
					WHEN membcovr.trnseq IS NULL THEN claimlin.member
					ELSE 'COI'+CAST(membcovr.trnseq as varchar) 
				 END AS [sysDimMemberCoverageId]
				,null as [sysFactMemberMonthId]
				,ISNULL(claimlin.patnum,'') as [txtPatientAccountNumber]
				,ISNULL(claimlin.grpnum,'') as [sysDimGroupId]
				,ISNULL(claimlin.provno,'') as [sysDimProviderId]
				,ISNULL(claimlin.authno,'') as [sysFactAuthorizationId]
				,ISNULL(claimlin.vendor,'') as [sysDimVendorId]
				,ISNULL(CONVERT(VARCHAR(10),claimlin.pidate,101),'1/1/1900')	as [sysDimCalendarIdPaid]
				,ISNULL(CONVERT(VARCHAR(10),claimlin.svcdat,101),'1/1/1900')	as [sysDimCalendarIdService]
				,ISNULL(CONVERT(VARCHAR(10),claimlin.recdate,101),'1/1/1900')	as [sysDimCalendarIdReceive]
				,ISNULL(CONVERT(VARCHAR(10),claimlin.sysdat,101),'1/1/1900')	as [sysDimCalendarIdCreate]
				,ISNULL(CONVERT(VARCHAR(10),claimlin.enddat,101),'1/1/1900')	as [sysDimCalendarIdServiceEnd]
				,ISNULL(COALESCE(CONVERT(VARCHAR(10),claimlin.airdat,101),CONVERT(VARCHAR(10),claimlin.recdate,101)),'1/1/1900')	as  [sysDimCalendarIdClean]
				,CASE WHEN claimlin.formcd = 'U' 
					  THEN	CASE WHEN LEN(RTRIM(claimlin.svccod)) = 3 
								 THEN CONVERT(CHAR(1),0)+claimlin.svccod 
								 ELSE ISNULL(claimlin.svccod,'') 
							END
					  ELSE '' 
				 END as [sysDimRevenueId]
				,CASE WHEN claimlin.formcd = 'U'
					  THEN ISNULL(hcpccods.selhcp,'')
					  ELSE ISNULL(claimlin.svccod,'')
				 END  AS [sysDimServiceId]
				,ISNULL(claimlin.unitct,0) as [intUnitCount]
				,ISNULL(claimlin.formcd,'') as [sysDimFormId]
				,ISNULL(claimlin.poscod,'') as [sysDimPlaceOfServiceId]
				,ISNULL(claimlin.biltyp,'') as [sysDimBillTypeId]
				,ISNULL(claimlin.diagn1,'') as [txtDiagnosisName1]
				,ISNULL(claimlin.diagn2,'') as [txtDiagnosisName2]
				,ISNULL(claimlin.diagn3,'') as [txtDiagnosisName3]
				, CASE WHEN claimlin.formcd = 'U' 
					  THEN ISNULL(hcpccods.cptmod,'')
					  ELSE ISNULL(claimlin.modcod,'')
				  END as [txtModifier1]
				,ISNULL(claimlin.modcd2,'') as [txtModifier2]
				,ISNULL(claimlin.modcd3,'') as [txtModifier3]
				,ISNULL(claimext.drgcod,'') as [txtDrgCode]
				,ISNULL(claimlin.bencod,'') as [sysDimBenefitId]
				,ISNULL(claimlin.benpkg,'') as [sysDimBenefitPlanId]
				,CASE WHEN (benecode.alttyp = 'M')
						 THEN CASE WHEN claimlin.formcd = 'U' THEN 'HOS'
								   ELSE 'PRF'
							  END
						 WHEN benecode.alttyp = 'C' THEN 'CHR'
						 WHEN benecode.alttyp = 'V' THEN 'VIS'
						 WHEN benecode.alttyp = 'D' THEN 'DEN'
						 WHEN benecode.alttyp = 'P' THEN 'ORX'
						 ELSE 'OTH'
					END [sysDimBenefitTypeId]
				,'' as sysdimpmpmcategoryid --ISNULL(claimcategory.CategoryTwo,'') as [sysDimPMPMCategoryId]
				,CASE WHEN benecode.descrp LIKE '%oon%'
									OR benecode.descrp LIKE '%out n'
									OR benecode.descrp LIKE '%out net%'
									OR benecode.descrp LIKE '%out of net%'
									OR benecode.descrp LIKE '%outnet%'
									OR benecode.descrp LIKE '%out-of-net%'
									OR benecode.descrp LIKE '%non par%' 
									or benecode.descrp LIKE '%nonpar%'
									or benecode.descrp LIKE '%non-cont%'
							 THEN 'Out' --Out of network
							 ELSE 'In' --In Network
				 END as [sysDimNetworkId]
				/*	This was added 4/23/2009 - AJS - Build 1.0.1 CCHP Report */
				,(CASE	WHEN (claimlin.deneop IS NOT NULL AND claimlin.to_pay IS NULL AND claimlin.WHDAMT IS NULL)
						THEN 'Denied' -- Denied
						ELSE 'Approved' -- Approved
				  END) as [sysDimApprovalStatusId]
				/*			
					--This was removed 4/23/2009, replaced by above - AJS - Build 1.0.1 CCHP Report
					,(CASE	WHEN (claimlin.deneop IS NOT NULL AND claimlin.to_pay <= 0 AND claimlin.WHDAMT <= 0)
							THEN 'Denied' -- Denied
							ELSE 'Approved' -- Approved
					  END) as [sysDimApprovalStatusId]
				*/
				,ISNULL(claimlin.deneop,'') as [sysDimDenialId]
				,claimlin.chknum as [intCheckNumber]
				,ISNULL(CONVERT(VARCHAR(10),claimext.admdat,101),'1/1/1900') as [sysDimCalendarIdAdmission]
				,ISNULL(claimext.admtyp,'') as [txtAdmissionType]
				,ISNULL(claimext.admsrc,'') as [txtAdmissionSource]
				,ISNULL(claimlin.disstat,'') as [txtDischargeStatus]
				,ISNULL(CONVERT(VARCHAR(10),claimext.disdat,101),'1/1/1900') as [sysDimCalendarIdDischarge]
				,ISNULL(claimlin.claamt, 0)  as [numBilledAmount]
				,ISNULL(claimlin.alwamt, 0) as [numAllowedAmount]
				,ISNULL(claimlin.to_pay, 0) as [numPaidAmount]
				,ISNULL(claimlin.whdamt, 0) as [numWithholdAmount]
				,ISNULL(claimlin.dedamt, 0) as [numDeductibleAmount]
				,ISNULL(claimlin.copamt, 0) as [numCopayAmount]
				,ISNULL(claimlin.coiamt, 0) as [numCoinsuranceAmount]
				,ISNULL(claimlin.cobamt, 0) as [numCOBAmount]
				,ISNULL(claimlin.nonamt, 0) as [numNonCoveredAmount]
				/* Added 4-23-2009 - ajs - cchp report build 1.0.1  */
				,ISNULL(claimlin.to_pay, 0) as [numCheckAmount]
				,ISNULL(claimlin.to_pay, 0) + ISNULL(claimlin.whdamt, 0) as [numAdjudicatedAmount]
				,0 as [numRefundAmount]
				,0 AS [NumInterestAmount]

				,'COI' AS [sysDimSourceId]
				,'COI' AS [sysDimSourceIdActual]
				,NULL as sysDimCalendarIdDelete
				,NULL AS sysDimCalendarIdEnabled
				,ISNULL(CONVERT(VARCHAR(10),claimlin.sysdat,101),'1/1/1900') AS sysDimCalendarIdLastUpdate
				,case
					when claimlin.altclm like 'SCA%'
						then 'Scanned'
					when claimlin.claimno like '%-%.%.%-0%-%'
						then 'Paper'
					else 'Electronic'
				end as sysDimClaimSourceID
				FROM  
					COISTEPP.DBO.claimlin claimlin WITH (NOLOCK)
					LEFT OUTER JOIN COISTEPP.DBO.membcovr membcovr 
							ON claimlin.member = membcovr.member
							AND claimlin.svcdat BETWEEN membcovr.effdat AND membcovr.expdat
							AND membcovr.effdat <> membcovr.expdat
					LEFT OUTER JOIN COISTEPP.DBO.benecode benecode WITH (NOLOCK)
							ON claimlin.bencod = benecode.bencod
					LEFT OUTER JOIN COISTEPP.DBO.claimext claimext WITH (NOLOCK) 
							ON claimlin.claimno = claimext.claimno
					LEFT OUTER JOIN COISTEPP.DBO.HCPCCODS  hcpccods WITH (NOLOCK)
							ON claimlin.claimno = hcpccods.claimno AND claimlin.[lineno] = hcpccods.[lineno]
					LEFT OUTER JOIN COISTEPP.DBO.hcfaext  hcfaext WITH (NOLOCK)
							ON claimlin.claimno = hcfaext.claimno

			/*Production Clause*/
				WHERE	
					claimlin.svcdat >= @startdate
					AND 
					--claimlin.svcdat < '1/1/2006'
					--AND 
					claimlin.statcd not in ('a','o')  --Omitting anything that was left open and converted to QNXT
				

					CREATE NONCLUSTERED INDEX [claimno_lineno] ON MEPHITIC.[dbo].[tblSourceCOI_FactClaimLine]
					(
						[txtClaimNumber] ASC,
						[intClaimLineNumber] ASC
					)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]

					CREATE NONCLUSTERED INDEX [member] ON MEPHITIC.[dbo].[tblSourceCOI_FactClaimLine]
					(
						[sysdimmemberid] ASC

					)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]




--select count(*) from mephitic.dbo.tblSourceCOI_FactClaimLine
----9001242

--select count(*) from mephitic.dbo.tblSourceCOI_FactClaimLine
--where sysdimmembercoverageid LIKE '%.%'
--251762



/*  The main table is too large to run updates on so I am finding any claims with no membcovr match
	and loading them into a temp table, then will update the main table only once  */
	
	SELECT DISTINCT
		txtclaimnumber,
		intclaimlinenumber,
		sysdimmembercoverageid,
		sysdimmemberid,
		sysdimgroupid,
		sysdimcalendaridservice
	INTO
		#membermatch	
	FROM
		mephitic.dbo.tblSourceCOI_FactClaimLine
		
	WHERE 
		sysdimmembercoverageid LIKE '%.%'
		
		
/*  Index the table  */
	
	create index ix_1 on #membermatch (sysdimmembercoverageid )
	
	create index ix_2 on #membermatch (sysdimmemberid )
		
	create index ix_3 on #membermatch (sysdimgroupid )
		
	create index ix_4 on #membermatch (sysdimcalendaridservice )
		
	create index ix_5 on #membermatch (txtclaimnumber, intclaimlinenumber )
		
		
		
				--second tier member coverage match
				UPDATE #membermatch
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.member = sysdimmembercoverageid
					AND membcovr.grpnum = sysdimGroupId
					and membcovr.effdat <> membcovr.expdat
					and YEAR(membcovr.expdat) = year(sysdimCalendaridService)


				--third tier member coverage match
				UPDATE #membermatch
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.member = sysdimmembercoverageid
					AND membcovr.grpnum = sysdimGroupId
					and membcovr.effdat <> membcovr.expdat


				--fourth tier member coverage match on membno
				UPDATE #membermatch
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.membno = sysdimmemberid
					AND membcovr.grpnum = sysdimGroupId
					and membcovr.effdat <> membcovr.expdat
					and sysdimCalendaridService BETWEEN membcovr.effdat AND membcovr.expdat
					and sysdimmembercoverageid like '%.%'


				--fifth tier member coverage match
				UPDATE #membermatch
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.member = sysdimmembercoverageid
--					AND membcovr.grpnum = sysdimGroupId
					and membcovr.effdat <> membcovr.expdat
--					and membcovr.expdat >= '1/1/2005'


				--sixth tier member coverage match on membno
				UPDATE #membermatch
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.membno = sysdimmemberid
					AND membcovr.grpnum = sysdimGroupId
					and membcovr.effdat <> membcovr.expdat
					and YEAR(membcovr.expdat) = year(sysdimCalendaridService)
					and sysdimmembercoverageid like '%.%'


				--seventh tier member coverage match
				UPDATE #membermatch
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.member = sysdimmembercoverageid
--					AND membcovr.grpnum = sysdimGroupId
--					and membcovr.effdat <> membcovr.expdat
--					and membcovr.expdat >= '1/1/2005'


--364
				--getting rid of old member records still in sysdimmembercoverageid   
				UPDATE #membermatch
				SET sysdimmembercoverageid = ''
				--only updating rows where there wasn't a match before
				WHERE sysdimmembercoverageid like '%.%'



/*	Now perform the update on the big table  */

UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
SET sysdimmembercoverageid = tmp.sysdimmembercoverageid
from #membermatch tmp
where 
	tmp.txtclaimnumber = tblSourceCOI_FactClaimLine.txtclaimnumber
	and 
	tmp.intclaimlinenumber = tblSourceCOI_FactClaimLine.intclaimlinenumber
	
	
DROP TABLE #membermatch



----60841
--				--second tier member coverage match
--				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
--				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
--				FROM COISTEPP.DBO.membcovr membcovr
--				--only updating rows where there wasn't a match before
--				WHERE membcovr.member = sysdimmembercoverageid
--					AND membcovr.grpnum = sysdimGroupId
--					and membcovr.effdat <> membcovr.expdat
--					and YEAR(membcovr.expdat) = year(sysdimCalendaridService)


--				--third tier member coverage match
--				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
--				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
--				FROM COISTEPP.DBO.membcovr membcovr
--				--only updating rows where there wasn't a match before
--				WHERE membcovr.member = sysdimmembercoverageid
--					AND membcovr.grpnum = sysdimGroupId
--					and membcovr.effdat <> membcovr.expdat


--				--fourth tier member coverage match on membno
--				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
--				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
--				FROM COISTEPP.DBO.membcovr membcovr
--				--only updating rows where there wasn't a match before
--				WHERE membcovr.membno = sysdimmemberid
--					AND membcovr.grpnum = sysdimGroupId
--					and membcovr.effdat <> membcovr.expdat
--					and sysdimCalendaridService BETWEEN membcovr.effdat AND membcovr.expdat

--				--fifth tier member coverage match on membno
--				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
--				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
--				FROM COISTEPP.DBO.membcovr membcovr
--				--only updating rows where there wasn't a match before
--				WHERE membcovr.membno = sysdimmemberid
--					AND membcovr.grpnum = sysdimGroupId
--					and membcovr.effdat <> membcovr.expdat
--					and YEAR(membcovr.expdat) = year(sysdimCalendaridService)


--				--sixth tier member coverage match
--				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
--				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
--				FROM COISTEPP.DBO.membcovr membcovr
--				--only updating rows where there wasn't a match before
--				WHERE membcovr.member = sysdimmembercoverageid
----					AND membcovr.grpnum = sysdimGroupId
--					and membcovr.effdat <> membcovr.expdat
----					and membcovr.expdat >= '1/1/2005'


--				--seventh tier member coverage match
--				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
--				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
--				FROM COISTEPP.DBO.membcovr membcovr
--				--only updating rows where there wasn't a match before
--				WHERE membcovr.member = sysdimmembercoverageid
----					AND membcovr.grpnum = sysdimGroupId
----					and membcovr.effdat <> membcovr.expdat
----					and membcovr.expdat >= '1/1/2005'


----364
--				--getting rid of old member records still in sysdimmembercoverageid   
--				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
--				SET sysdimmembercoverageid = ''
--				--only updating rows where there wasn't a match before
--				WHERE sysdimmembercoverageid like '%.%'



/*  Begin the membernumber conversion  */  


				--converting old member id's to new ones
				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
				SET sysdimmemberid = qmembno.qnxtmemid
				FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno
				--only updating rows where there wasn't a match before
				WHERE qmembno.powersteppmembno1 = sysdimmemberid


				--converting old member id's to new ones
				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
				SET sysdimmemberid = qmembno2.qnxtmemid
				FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno2
				--only updating rows where there wasn't a match before
				WHERE qmembno2.powersteppmembno2 = sysdimmemberid


				--converting old member id's to new ones
				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
				SET sysdimmemberid = qmembno3.qnxtmemid
				FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno3
				--only updating rows where there wasn't a match before
				WHERE qmembno3.powersteppmembno3 = sysdimmemberid


				--converting old member id's to new ones
				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
				SET sysdimmemberid = qcarriermemid.qnxtcarriermemid
				FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qcarriermemid
				--only updating rows where there wasn't a match before
				WHERE qcarriermemid.qnxtcarriermemid = sysdimmemberid


				--converting old member id's to new ones for COIHS Members
				UPDATE mephitic.dbo.tblSourceCOI_FactClaimLine
				SET sysdimmemberid = elig.member_id
				FROM PHTECHFULL.DBO.eligibility elig
				--only updating rows where there wasn't a match before
				WHERE elig.eligibility_ud = sysdimmemberid


/**/
	DROP INDEX [claimno_lineno] ON MEPHITIC.[dbo].[tblSourceCOI_FactClaimLine]
	DROP INDEX [member] ON MEPHITIC.[dbo].[tblSourceCOI_FactClaimLine]

*/
 		END

	IF @src='PHT'
		BEGIN 

			/*********************PHTECH Load***************************/


			DECLARE @maxphtdate datetime
			--SELECT @maxphtdate = (SELECT max(CAST(CONVERT(VARCHAR(10),claim_procedure.date_created,101) AS DATETIME)) from PHTECHFULL.DBO.claim_procedure)
			SET @maxphtdate = '12/31/2078'

			IF @maxphtdate <= (SELECT max(cast([sysDimCalendarIdCreate] as datetime)) FROM mephitic.dbo.tblSourcePHTECH_FactClaimLine)

				BEGIN 
					PRINT 'No New PHTECH Claims to Load Today'
				END
				
			ELSE
				
				BEGIN
					PRINT 'New Claims from PHTECH!, begin processing'

									TRUNCATE TABLE mephitic.dbo.tblSourcePHTECH_FactClaimLine
									INSERT INTO mephitic.dbo.tblSourcePHTECH_FactClaimLine

									SELECT DISTINCT
											NULL AS [sysFactClaimId]
											,claim.claim_ud as [txtClaimNumber]
											,claim.claim_ud AS [txtFormattedClaimNumber]
											,claim_procedure.claim_procedure_id as [intClaimLineNumber]
											,( RTRIM(claim.claim_ud) + '_'	+ CAST(claim_procedure.claim_procedure_id AS VARCHAR) ) as [txtClaimLineKey]
											, claim.claim_ud as [txtOriginalClaimNumber]
											,ISNULL(claim_procedure_status.claim_procedure_status_ud,'') as [sysDimClaimStatusId]
											,ISNULL(elig.member_id,'') as [sysDimMemberId]
											,'PHT'+CAST(claim.eligibility_id as varchar) AS [sysDimMemberCoverageId]
											,null as [sysFactMemberMonthId]
											,'' as [txtPatientAccountNumber]
											,CASE 
												WHEN umbrella_ud = 'COIHS' 
													THEN umbrella_ud 
												ELSE isnull(carrier.carrier_ud,'')	--jrh_21000702: added the isnull so that the group will be est to No Employer
											 END as [sysDimGroupId]
											,ISNULL(provider_id_map.provider_id,'') as [sysDimProviderId]
											-- Changed this to referral_ud vs authorization_number for build 1.7.0  AJS
											,ISNULL(referral.referral_ud,'') as [sysFactAuthorizationId]
											,ISNULL(vendor.vendor_ud,'') as [sysDimVendorId]
											,ISNULL(CONVERT(VARCHAR(10),claim_procedure.check_date,101),'1/1/1900') as [sysDimCalendarIdPaid]
											
											,ISNULL(CONVERT(VARCHAR(10),claim_procedure.from_service_date,101),'1/1/1900') as [sysDimCalendarIdService]
											,ISNULL(CONVERT(VARCHAR(10),claim.received_date,101),'1/1/1900') as [sysDimCalendarIdReceive]
											,ISNULL(CONVERT(VARCHAR(10),claim_procedure.date_created,101),'1/1/1900') as [sysDimCalendarIdCreate]
											,ISNULL(CONVERT(VARCHAR(10),claim_procedure.to_service_date,101),'1/1/1900') as [sysDimCalendarIdServiceEnd]
											,ISNULL(CONVERT(VARCHAR(10),claim.received_date,101),'1/1/1900')  as [sysDimCalendarIdClean]  --  PHT has no clean date, use receive date
											,CASE 
												WHEN LEN(RTRIM(claim_procedure.revenuecode_ud)) = 3 
												THEN CONVERT(CHAR(1),0)+claim_procedure.revenuecode_ud 
												ELSE ISNULL(claim_procedure.revenuecode_ud ,'') 
											 END as [sysDimRevenueId]
											,CASE 
												WHEN claim_procedure.procedurecode_ud LIKE 'RV%'
												THEN ''
												ELSE ISNULL(claim_procedure.procedurecode_ud,'')
											 END AS [sysDimServiceId]
											--,ISNULL(claim_procedure.units,0) as [intUnitCount]
											,ISNULL(convert(decimal(10,3),claim_procedure.units),0) as [numUnitCount]
											--,CASE 
											--	WHEN UB92.ub92_id IS NULL
											--	THEN 'H'
											--	ELSE 'U'
											-- END as [sysDimFormId]
											-- Updated to use claim_type table in phtechfull to determine form
											,CASE
												WHEN claim_type.claim_type_ud = 'I' THEN 'U'	--UB
												WHEN claim_type.claim_type_ud = 'D' THEN 'D'	--Dental
												ELSE 'H' -- Default to HCFA/Professional
											 END AS [sysDimFormID]										
											,ISNULL(place_of_service.place_of_service_ud,'') as [sysDimPlaceOfServiceId]
											,CASE 
												WHEN LEN(RTRIM(ISNULL(bill_type_code.bill_type_code_ud,''))) = 3
												THEN '0'+ISNULL(bill_type_code.bill_type_code_ud,'')
												ELSE ISNULL(bill_type_code.bill_type_code_ud,'') 
											 END as [sysDimBillTypeId]
											,ISNULL(claim_diagnosis1.diagnosiscode_ud,'') as [txtDiagnosisName1]
											,ISNULL(claim_diagnosis2.diagnosiscode_ud,'') as [txtDiagnosisName2]
											,ISNULL(claim_diagnosis3.diagnosiscode_ud,'') as [txtDiagnosisName3]
											,ISNULL(claim_procedure.modifier_1,'') AS [txtModifier1]
											,ISNULL(claim_procedure.modifier_2,'') as [txtModifier2]
											,ISNULL(claim_procedure.modifier_3,'') as [txtModifier3]
											,ISNULL(drg.drg_ud,'') as [txtDrgCode]
											--we don't currently get this and i don't know how to.   
											--,'' as [sysDimBenefitId]
											--Updated benefitid from '' to use exception_code AJS 5/25/2010
											,ISNULL(exception.exception_ud,'')  AS [sysDimBenefitId]
											,ISNULL(benefitplan.benefitplan_ud,'') as [sysDimBenefitPlanId]
											--,CASE 
											--	WHEN UB92.ub92_id IS NULL
											--	THEN 'PRF'
											--	ELSE 'HOS'
											-- END as [sysDimBenefitTypeId]
											, CASE WHEN exception.exception_nm LIKE '% VISION %'
													THEN 'VIS'
													ELSE 
														CASE
															WHEN claim_type.claim_type_ud = 'I' THEN 'HOS'	--UB
															WHEN claim_type.claim_type_ud = 'D' THEN 'DEN'	--Dental
															ELSE 'PRF' -- Default to HCFA/Professional
														 END 
											  END as [sysDimBenefitTypeId]
											,'' as sysdimpmpmcategoryid 
											--,'In' as [sysDimNetworkId] -- Without benefits, default to in.  for mediciad, only will pay for in network
											--Replaged NetworkId default value of 'In' to look at contract.par_contract flag 
											, CASE WHEN contract.par_contract = '0'
													THEN 'Out'
													ELSE 'In'
											  END AS [sysDimNetworkId]
											,(CASE	WHEN (CLAIM_PROCEDURE_STATUS.STATUS_TYPE = 'DENY')
													THEN 'Denied' -- Denied
													ELSE 'Approved' -- Approved
											  END) as [sysDimApprovalStatusId]
											--LEAVING blank for now, don't have it, there is an eob table tied to claim_procedure_eob
											--but this applies to approved claims too.  
											,'' as [sysDimDenialId]
											,CASE 
												WHEN ISNUMERIC(replace(CLAIM_PROCEDURE.check_number,'.','')) = 1
												THEN  replace(CLAIM_PROCEDURE.check_number,'.','')
												ELSE NULL
											 END as [intCheckNumber]
											,ISNULL(CONVERT(VARCHAR(10),claim_institutional.admission_date,101),'1/1/1900') as [sysDimCalendarIdAdmission]
											,ISNULL(admission_type_code.admission_type_code_ud,'') as [txtAdmissionType]
											,ISNULL(admission_source_code.admission_source_code_ud,'') as [txtAdmissionSource]
											,ISNULL(patient_status_code.patient_status_code_ud,'') as [txtDischargeStatus]
											,ISNULL(CONVERT(VARCHAR(10),claim_institutional.service_to_date,101),'1/1/1900') as [sysDimCalendarIdDischarge]
											,ISNULL(claim_procedure.charges, 0)  as [numBilledAmount]
											,ISNULL(claim_procedure.contract_amount, 0) as [numAllowedAmount]
											,ISNULL(claim_procedure.net_amount, 0) as [numPaidAmount]
											,ISNULL(claim_procedure.withhold_amount, 0) as [numWithholdAmount]
											,ISNULL(claim_procedure.deductible, 0) as [numDeductibleAmount]
											,ISNULL(claim_procedure.copay_amount, 0) as [numCopayAmount]
											,ISNULL(claim_procedure.coinsurance_amount, 0) as [numCoinsuranceAmount]
											,ISNULL(claim_procedure.cob_deducted, 0) as [numCOBAmount]
											,ISNULL(claim_procedure.ineligible_amount, 0) as [numNonCoveredAmount]

											/* Added 4-23-2009 - ajs - cchp report build 1.0.1  */
											,ISNULL(claim_procedure.net_amount, 0) as [numCheckAmount]
											,ISNULL(claim_procedure.net_amount, 0) + ISNULL(claim_procedure.withhold_amount, 0)  as [numAdjudicatedAmount]
											,0 as [numRefundAmount]
											,0 AS [NumInterestAmount]

											,'PHT' AS [sysDimSourceId]
											,'PHT' AS [sysDimSourceIdActual]
											,NULL as sysDimCalendarIdDelete
											,NULL AS sysDimCalendarIdEnabled
											,ISNULL(CONVERT(VARCHAR(10),claim_procedure.date_modified,101),'1/1/1900') AS sysDimCalendarIdLastUpdate
											,case
												when isnull(claim_submitter.claim_submitter_ud,'') like 'COMCOM%'
													then 'Scanned'
												when claim.claim_ud like '%E%'
													then 'Electronic'
												else 'Paper'
											end as sysDimClaimSourceID
											,ISNULL(claim_procedure.[ffs_equivalent_amount],0) as numFFSEquivalentAmount



										FROM  
												PHTECHFULL.DBO.claim claim
												LEFT OUTER JOIN PHTECHFULL.DBO.claim_procedure claim_procedure
													ON claim_procedure.claim_id = claim.claim_id
												LEFT OUTER JOIN PHTECHFULL.DBO.referral referral
													ON claim.referral_id = referral.referral_id
												LEFT OUTER JOIN PHTECHFULL.DBO.vendor vendor
													ON vendor.vendor_id = claim_procedure.vendor_id
												LEFT OUTER JOIN 
												(
													SELECT 
														* 
													FROM 
														PHTECHFULL.DBO.claim_institutional ub1
													WHERE 
														ub1.claim_institutional_id = (SELECT max(ub2.claim_institutional_id) FROM PHTECHFULL.DBO.claim_institutional ub2
																		WHERE ub1.claim_id = ub2.claim_id
																		)
												) claim_institutional
													ON claim.claim_id = claim_institutional.claim_id
												LEFT OUTER JOIN PHTECHFULL.DBO.place_of_service place_of_service
													ON place_of_Service.place_of_service_id = claim_procedure.place_of_service_id
												
												LEFT OUTER JOIN PHTECHFULL.DBO.bill_type_code bill_type_code
													ON bill_type_code.bill_type_code_id = claim_institutional.BILL_TYPE_CODE_id
												
												LEFT OUTER JOIN PHTECHFULL.DBO.patient_status_code patient_status_code
													ON patient_status_code.patient_status_code_ud = claim_institutional.PATIENT_STATUS_CODE_ID
												
												LEFT OUTER JOIN PHTECHFULL.DBO.CLAIM_PROCEDURE_STATUS CLAIM_PROCEDURE_STATUS
													ON CLAIM_PROCEDURE_STATUS.CLAIM_PROCEDURE_STATUS_id = claim_procedure.CLAIM_PROCEDURE_STATUS_id
												LEFT OUTER JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis1
													ON claim_procedure.claim_id = claim_diagnosis1.claim_id
													AND claim_procedure.diagnosis_1 = claim_diagnosis1.sequence
												LEFT OUTER JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis2
													ON claim_procedure.claim_id = claim_diagnosis2.claim_id
													AND claim_procedure.diagnosis_2 = claim_diagnosis2.sequence
												LEFT OUTER JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis3
													ON claim_procedure.claim_id = claim_diagnosis3.claim_id
													AND claim_procedure.diagnosis_3 = claim_diagnosis3.sequence
												LEFT OUTER JOIN PHTECHFULL.DBO.drg drg
													ON claim.drg_id = drg.drg_id
												--2011-07-25 (jhr): adding join to eligblity and updating join to benefit plan through eligiblity... per Tim Sparks (PHTECH) and Tim Hughes (AUA) this is the best way to do this
												LEFT JOIN PHTECHFULL.DBO.eligibility elig
													ON claim.eligibility_id = elig.eligibility_id
												LEFT OUTER JOIN PHTECHFULL.DBO.benefitplan benefitplan
													ON elig.benefitplan_id = benefitplan.benefitplan_id
												
												LEFT JOIN PHTECHFULL.DBO.carrier carrier 
													ON benefitplan.carrier_id = carrier.carrier_id
												LEFT JOIN PHTECHFULL.DBO.umbrella umbrella
													ON umbrella.umbrella_id = carrier.umbrella_id
												LEFT OUTER JOIN PHTECHFULL.DBO.admission_type_code admission_type_code
													ON claim_institutional.admission_type_code_id = admission_type_code.admission_type_code_id
												LEFT OUTER JOIN PHTECHFULL.DBO.admission_source_code admission_source_code
													ON claim_institutional.admission_source_code_id = admission_source_code.admission_source_code_id
													
												--Added claim_type 5/25/2010 to determine form codes AJS
												LEFT OUTER JOIN PHTECHFULL.DBO.claim_type claim_type
													ON claim_type.claim_type_id = claim.claim_type_id

												--Added exception 5/25/2010 to determine benefits and benefit types -  AJS
												LEFT OUTER JOIN PHTECHFULL.DBO.exception exception
													ON exception.exception_id = claim_procedure.exception_id

												--Added contract 5/25/2010 to determine in/out network flag -  AJS
												LEFT OUTER JOIN PHTECHFULL.DBO.contract contract
													ON contract.contract_id = claim_procedure.contract_id
												
												--changed join to use elig instead of claim (due to PHTech change)
												LEFT JOIN PHTECHFULL.DBO.member member
													on elig.member_id = member.member_id
												
												--added submitter joins on 9/9/2010 to determine claim source - JRH
												left join PHTECHFULL.dbo.claim_submitter_file
													on claim.claim_submitter_file_id = claim_submitter_file.claim_submitter_file_id
												left join PHTECHFULL.dbo.claim_submitter
													on claim_submitter_file.claim_submitter_id = claim_submitter.claim_submitter_id
										
												--ading provider_id_map to get provider_id (due to PHTech change)
												left join PHTechFull.[dbo].[provider_id_map]
													on claim.provider_id_map_id = provider_id_map.provider_id_map_id


										/*Production Clause*/
											WHERE	
												--omitting anything that would have been processed by Powerstepp
												claim.claim_ud NOT LIKE '01200%'
												and 
												(
													claim_procedure.check_date >= @startdate	--jrh, 2014-03-04: changed to check_date from service_date
													OR
													claim_procedure.check_date is null
													OR
													claim_procedure.check_date = '1900-01-01'
												)
												and
												isnull(member.first_name,'') not like 'test%' and isnull(member.last_name,'') not like 'user%'	--removes phtech test users
												--and
												--CLAIM_PROCEDURE_STATUS.claim_procedure_status_ud not in	--exclude per AUA and PHTech
												--(
												--	'VOIDED'
												--	,'APPROVED-VOID'
												--	,'REFUND VOID'
												--)
							--				and claim.claim_ud = '01022007760225'
											
							
							
							--phtech
							--update Paid Date, set to Service Date
							UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
							SET	
								sysDimCalendarIDPaid = sysDimCalendarIDService
							where
								[sysDimGroupId] like 'HKC%'	--HKC Only
								and
								sysDimBenefitTypeID in ('DEN','VIS')	--Dental or Vision claim
								AND
								sysDimClaimStatusID in	--Completed Claims Only
								(
									select ClaimStatusCode
									from cchpreport.dbo.vsDimClaimStatus (nolock)
									where
										vsDimClaimStatus.SourceCOde = 'PHT'
										and
										vsDimClaimStatus.ClaimCompletionStatusName = 'Complete'
								)

							--phtech
							--update Network, set to In Network
							UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
							SET
								sysDimNetworkID = 'In'
							where
								[sysDimGroupId] like 'HKC%'	--HKC Only
								and
								sysDimBenefitTypeID in ('DEN','VIS')	--Dental or Vision claim
							
							
							
							--55673
							select 'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
								,membcovr.effdat
								, membcovr.expdat
								, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
							INTO #tmp1
							FROM COISTEPP.DBO.membcovr membcovr
							join PHTECHFULL.dbo.eligibility elig on membcovr.membno = elig.eligibility_ud
							WHERE membcovr.expdat <> membcovr.effdat
								and membcovr.expdat >= '1/1/2006'

											--FIRST LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA
											UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
											set sysdimmembercoverageid = powerstepp.trnseq
											FROM
												#tmp1
												  powerstepp
											WHERE powerstepp.eligibility_id = tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid
												AND tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] between powerstepp.effdat and powerstepp.expdat
												and tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] < '1/1/2007'
												and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid LIKE 'PHT%'


							drop table #tmp1
							--8704
									
							select 
								'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
								, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
								, elig.eligibility_ud
								, membcovr.membno
							INTO #tmp2
							 FROM COISTEPP.DBO.membcovr membcovr
							join PHTECHFULL.dbo.eligibility elig 
								on membcovr.membno = elig.eligibility_ud
								and membcovr.effdat = elig.eff_date
								and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')

									--second LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA
											UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
											set sysdimmembercoverageid = powerstepp.trnseq
											FROM
												#tmp2

												  powerstepp
											WHERE 
												powerstepp.eligibility_id = tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid
													and tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] < '1/1/2007'
													and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid LIKE 'PHT%'
													and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid not in (
																														select txtcoveragenumber 
																														from mephitic.dbo.tbldimmembercoveragestaging
																													)

							drop table #tmp2


							select 
								'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
								, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
								, elig.eligibility_ud
								, membcovr.membno
							INTO #tmp3
							 FROM COISTEPP.DBO.membcovr membcovr
							join PHTECHFULL.dbo.eligibility elig 
								on membcovr.membno = elig.eligibility_ud
							--							and membcovr.effdat = elig.eff_date
								and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')
											


											--third LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA
											UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
											set sysdimmembercoverageid = powerstepp.trnseq
											FROM
												#tmp3
													
												  powerstepp
											WHERE 
												powerstepp.eligibility_id = tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid
													and tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] < '1/1/2007'
													and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid LIKE 'PHT%'
													and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid not in (
																														select txtcoveragenumber 
																														from mephitic.dbo.tbldimmembercoveragestaging
																												)
							drop table #tmp3


							select 
								'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
								, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
								, elig.eligibility_ud
								, membcovr.membno
							into #tmp4
							 FROM COISTEPP.DBO.membcovr membcovr
							join PHTECHFULL.dbo.eligibility elig 
								on membcovr.membno = elig.eligibility_ud
								and membcovr.effdat = elig.eff_date
							--							and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')
											--fourth LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA
											UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
											set sysdimmembercoverageid = powerstepp.trnseq
											FROM
												#tmp4

												  powerstepp
											WHERE 
												powerstepp.eligibility_id = tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid
													and tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] < '1/1/2007'
													and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid LIKE 'PHT%'
													and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid not in (
																														select txtcoveragenumber 
																														from mephitic.dbo.tbldimmembercoveragestaging
																													)
							drop table #tmp4

							--28566

							select 'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
								,membcovr.effdat
								, membcovr.expdat
								, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
							INTO #tmp5
							FROM COISTEPP.DBO.membcovr membcovr
							JOIN COISTEPP.DBO.demograp demograp ON membcovr.membno = demograp.membno
							join PHTECHFULL.dbo.eligibility elig on demograp.altnum = elig.eligibility_ud
							WHERE membcovr.tiercd = 'sngl' AND
									membcovr.expdat <> membcovr.effdat and 
									membcovr.expdat >= '1/1/2006' AND
									demograp.altnum is not null


										--FIRST LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA FOR DUALS  
											UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
											set sysdimmembercoverageid = powerstepp.trnseq
											FROM
												#tmp5
												  powerstepp
											WHERE powerstepp.eligibility_id = tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid
												AND tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] between powerstepp.effdat and powerstepp.expdat
												and tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] < '1/1/2007'
												and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid LIKE 'PHT%'

							drop table #tmp5


							select 'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
								,membcovr.effdat
								, membcovr.expdat
								, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
							into #tmp6
							FROM COISTEPP.DBO.membcovr membcovr
							JOIN COISTEPP.DBO.demograp demograp ON membcovr.membno = demograp.membno
							join PHTECHFULL.dbo.eligibility elig on demograp.altnum = elig.eligibility_ud
							WHERE membcovr.tiercd = 'sngl' 
								and membcovr.effdat = elig.eff_date
								and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')
								and	membcovr.expdat <> membcovr.effdat and 
									membcovr.expdat >= '1/1/2006' AND
									demograp.altnum is not null


										--Second LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA FOR DUALS  
											UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
											set sysdimmembercoverageid = powerstepp.trnseq
											FROM
												#tmp6
												  powerstepp
											WHERE 
												powerstepp.eligibility_id = tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid
												and tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] < '1/1/2007'
												and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid LIKE 'PHT%'
												and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid not in (
																													select txtcoveragenumber 
																													from mephitic.dbo.tbldimmembercoveragestaging
																												)

							drop table #tmp6
										

							select 'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
								,membcovr.effdat
								, membcovr.expdat
								, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
							into #tmp7
							FROM COISTEPP.DBO.membcovr membcovr
							JOIN COISTEPP.DBO.demograp demograp ON membcovr.membno = demograp.membno
							join PHTECHFULL.dbo.eligibility elig on demograp.altnum = elig.eligibility_ud
							WHERE membcovr.tiercd = 'sngl' 
							--							and membcovr.effdat = elig.eff_date
								and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')
								and	membcovr.expdat <> membcovr.effdat and 
									membcovr.expdat >= '1/1/2006' AND
									demograp.altnum is not null


											--Third LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA FOR DUALS  
											UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
											set sysdimmembercoverageid = powerstepp.trnseq
											FROM
												#tmp7
												  powerstepp
											WHERE 
												powerstepp.eligibility_id = tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid
												and tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] < '1/1/2007'
												and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid LIKE 'PHT%'
												and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid not in (
																													select txtcoveragenumber 
																													from mephitic.dbo.tbldimmembercoveragestaging
																												)

							drop table #tmp7



							select 'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
								,membcovr.effdat
								, membcovr.expdat
								, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
							INTO #tmp8
							FROM COISTEPP.DBO.membcovr membcovr
							JOIN COISTEPP.DBO.demograp demograp ON membcovr.membno = demograp.membno
							join PHTECHFULL.dbo.eligibility elig on demograp.altnum = elig.eligibility_ud
							WHERE membcovr.tiercd = 'sngl' 
								and membcovr.effdat = elig.eff_date
							--							and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')
								and	membcovr.expdat <> membcovr.effdat and 
									membcovr.expdat >= '1/1/2006' AND
									demograp.altnum is not null


											--Fourth LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA FOR DUALS  
											UPDATE mephitic.dbo.tblSourcePHTECH_FactClaimLine
											set sysdimmembercoverageid = powerstepp.trnseq
											FROM
												#tmp8
												  powerstepp
											WHERE 
												powerstepp.eligibility_id = tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid
												and tblSourcePHTECH_FactClaimLine.[sysDimCalendarIdService] < '1/1/2007'
												and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid LIKE 'PHT%'
												and tblSourcePHTECH_FactClaimLine.sysdimmembercoverageid not in (
																													select txtcoveragenumber 
																													from mephitic.dbo.tbldimmembercoveragestaging
																												)
							drop table #tmp8
									    
										/*end phtech claimdetail load*/

			END

		END


	IF @src = 'QVI'
		BEGIN 

			PRINT 'Currently this step is skipped unless there is reason to reload this table'
		END
/* 2012-01-25 (jrh): commenting out qvi load as this data is static

		BEGIN
			/*********************QVI Medical Claims Load***************************/


				/***********	
						First thing this will do is identify duplicate claim lines to omit   
						Do this by loading all claims into a temp table, finding the dupes, then 
						omitting them from the main claims load, then inserting the top 1 for each
						based on a hiearchy 

				*********/

			DECLARE @maxqvidate datetime
			DECLARE @maxqvidatePRINT datetime
			SELECT @maxqvidate = (SELECT max(CAST(CONVERT(VARCHAR(10),claim.receive_dt,101) AS DATETIME)) FROM COISTEPP.DBO.qvi_claims_raw claim WITH (NOLOCK))
			SELECT @maxqvidatePRINT = (SELECT max(CAST(CONVERT(VARCHAR(10),claim.print_dt,101) AS DATETIME)) FROM COISTEPP.DBO.qvi_claims_raw claim WITH (NOLOCK))
			--set @maxqvidate = '12/31/2078'	--test only

			IF @maxqvidate <= (SELECT max(cast([sysDimCalendarIdCreate] as datetime)) FROM mephitic.dbo.tblSourceQVI_FactClaimLine)
				AND @maxqvidatePRINT <= (SELECT max(cast([sysDimCalendarIdPaid] as datetime)) FROM mephitic.dbo.tblSourceQVI_FactClaimLine)

				BEGIN 
					PRINT 'No New QVI Claims to Load Today'
				END
				
				ELSE
				
				BEGIN
					PRINT 'New Claims from QVI!, begin processing'
	


					SELECT DISTINCT
						NULL AS [sysFactClaimId]
						,claim.documentnum as [txtClaimNumber]
						,claim.documentnum AS [txtFormattedClaimNumber]
						,claim.dtl_charge_seq_num as [intClaimLineNumber]
						,( RTRIM(claim.documentnum) + '_'	+ CAST(claim.dtl_charge_seq_num AS VARCHAR) ) as [txtclaimlineKey]
						, claim.documentnum as [txtOriginalClaimNumber]
						,ISNULL(claim.status,'') as [sysDimClaimStatusId]
						,ISNULL(claim.membno,'') as [sysDimMemberId]
						,CASE 
							WHEN membcovr.trnseq is null
							then  'QVI'+CAST(vision.trnseq AS VARCHAR)
							else  'COI'+CAST(membcovr.trnseq AS VARCHAR)
						 end AS [sysDimMemberCoverageId]
						,null as [sysFactMemberMonthId]
						,'' as [txtPatientAccountNumber]
						,ISNULL(claim.grpnum,'') as [sysDimGroupId]
						,ISNULL(claim.provno,'') as [sysDimProviderId]
						,'' as [sysFactAuthorizationId]
						,ISNULL(CASE WHEN substring(vendor,1,1) = '0' THEN substring(vendor,2,len(rtrim(ltrim(vendor))))
									  ELSE vendor
								  END,'') as [sysDimVendorId]
						,ISNULL(CONVERT(VARCHAR(10),claim.print_dt,101),'1/1/1900') as [sysDimCalendarIdPaid]
						,ISNULL(CONVERT(VARCHAR(10),claim.initial_dt,101),'1/1/1900') as [sysDimCalendarIdService]
						,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdReceive]
						,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdCreate]
						,ISNULL(CONVERT(VARCHAR(10),claim.final_dt,101),'1/1/1900') as [sysDimCalendarIdServiceEnd]
						,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdClean]
						,CASE 
							WHEN claim.type_of_billing <> 'U'
							THEN ''
							ELSE
								CASE 
									WHEN claimdetail.documentnum is null
									THEN	
										CASE claim.proc_type
											WHEN 'REV' THEN claim.proc_code
											WHEN 'DRG' THEN 'DG'+rtrim(ltrim(claim.proc_code)) 
											ELSE
												CASE 
													WHEN LEN(rtrim(claim.proc_code)) > 4
													THEN ''
													ELSE ISNULL(claim.proc_code,'') 
												END
										END
									ELSE claimdetail.rev_proc_type	
								END		 
						 END as [sysDimRevenueId]
						,CASE WHEN claim.type_of_billing = 'U'
							  THEN ISNULL(claimdetail.cpt_proc_code,'')
							  ELSE ISNULL(claim.proc_code,'')
						 END  AS [sysDimServiceId]
						,ISNULL(claim.num_units,0) as [intUnitCount]
						, CASE type_of_billing 
							WHEN 'O' 
							THEN 'H' 
							ELSE ISNULL(type_of_billing,'')
						  END as [sysDimFormId]
						,ISNULL(claim.dtl_place_of_service,'') as [sysDimPlaceOfServiceId]
						--DON'T currently get this 
						,'' as [sysDimBillTypeId]
						,ISNULL(claim.diag1,'') as [txtDiagnosisName1]
						,ISNULL(claim.diag2,'') as [txtDiagnosisName2]
						,ISNULL(claim.diag3,'') as [txtDiagnosisName3]
						,ISNULL(claim.proc_mod1,'') as [txtModifier1]
						,ISNULL(claim.proc_mod2,'') as [txtModifier2]
						,ISNULL(claim.proc_mod3,'') as [txtModifier3]
						,ISNULL(claim.drgcod,'') as [txtDrgCode]
						,ISNULL(claim.charge_type,'') as [sysDimBenefitId]
						,ISNULL(claim.claim_policy_num,'') as [sysDimBenefitPlanId]
						,CASE WHEN (benecode.alttyp = 'M')
								 THEN CASE WHEN claim.type_of_billing = 'U' THEN 'HOS'
										   ELSE 'PRF'
									  END
								 WHEN benecode.alttyp = 'C' THEN 'CHR'
								 WHEN benecode.alttyp = 'V' THEN 'VIS'
								 WHEN benecode.alttyp = 'D' THEN 'DEN'
								 WHEN benecode.alttyp = 'P' THEN 'ORX'
								 ELSE 'OTH'
							END [sysDimBenefitTypeId]
						,'' as sysdimpmpmcategoryid --ISNULL(claimcategory.CategoryTwo,'') as [sysDimPMPMCategoryId]
						,CASE 
							WHEN claim.contract_table is null
									AND claim.dtl_place_of_service NOT IN ('20','23','41','42') 
							THEN 'Out' --Out of network
							ELSE 'In' --In Network
						 END as [sysDimNetworkId]
						,(CASE	WHEN (claim.inel = claim.fee_amount AND inel_code <> '' and paid_by_us = 0)
								THEN 'Denied' -- Denied
								ELSE 'Approved' -- Approved
						  END) as [sysDimApprovalStatusId]
						--there is room to expand and use the claim.inel_code field on this but would need the ref data first.  
						,'' as [sysDimDenialId]

						--probably need this!
						,null as [intCheckNumber]
						,ISNULL(CONVERT(VARCHAR(10),claim.admit,101),'1/1/1900') as [sysDimCalendarIdAdmission]
						,'' as [txtAdmissionType]
						,'' as [txtAdmissionSource]
						,'' as [txtDischargeStatus]
						,ISNULL(CONVERT(VARCHAR(10),claim.disdat,101),'1/1/1900') as [sysDimCalendarIdDischarge]
						,ISNULL(claim.original_charge, 0)  as [numBilledAmount]
						,ISNULL(claim.charge, 0) as [numAllowedAmount]

						/*Changed 4-23-09 AJS */
						, ISNULL(claim.paid_by_us,0) - ISNULL(claim.withhold_amt, 0) as [numPaidAmount]
					--				, CASE 
					--					WHEN claim.paid_by_us > 0 -- Corrections to to_pay amount: 
					--					THEN ISNULL((claim.paid_by_us - (claim.withhold_amt + claim.dtl_copay + claim.ded)),0) -- Filter withhold_amt added 7/28/2008 
					--																											-- Filter dtl_copay & ded added 7/30/2008 
					--					when claim.paid_by_us < 0
					--					THEN ISNULL((claim.paid_by_us + (claim.withhold_amt + claim.dtl_copay + claim.ded)),0)  --figuring in negatives should accumlate as well - ajs 2/6/09
					--					ELSE ISNULL(paid_by_us,0)															 
					--				  END as [numPaidAmount]

						,ISNULL(claim.withhold_amt, 0) as [numWithholdAmount]
						,ISNULL(claim.ded, 0) as [numDeductibleAmount]
						,ISNULL(claim.dtl_copay, 0) as [numCopayAmount]

						/*Changed 4-23-09 AJS */
						, ISNULL(
									(
										claim.charge 
										- claim.ded 
										- claim.dtl_copay 
										- claim.inel 
										- claim.paid_other_carrier
									) 
									* 
									(	1	-
												(	
													claim.major_medical_pct * .01
												)
									)
							,0	) as [numCoinsuranceAmount]
					--				,ISNULL(claim.charge,0) 
					--					- ISNULL(claim.paid_by_us,0) 
					--					- ISNULL(claim.inel,0) 
					--					- ISNULL(claim.ded,0) 
					--					- ISNULL(claim.dtl_copay,0)  as [numCoinsuranceAmount]
					--				,0 as [numCoinsuranceAmount]
					--				,0 as [numCoinsuranceAmount]

						/*Changed 4-23-09 AJS */
					--				,0 as [numCOBAmount]
						,ISNULL(claim.paid_other_carrier, 0)  as [numCOBAmount]
						,ISNULL(claim.inel, 0) as [numNonCoveredAmount]
						/* Added 4-23-2009 - ajs - cchp report build 1.0.1  */
						,ISNULL(claim.paid_by_us,0) - ISNULL(claim.withhold_amt, 0) as [numCheckAmount]
						, ISNULL(claim.paid_by_us,0)  as [numAdjudicatedAmount]
						,0 as [numRefundAmount]
						,0 AS [NumInterestAmount]
						,'QVI' AS [sysDimSourceId]
						,'QVI' AS [sysDimSourceIdActual]
						,NULL as sysDimCalendarIdDelete
						,NULL AS sysDimCalendarIdEnabled
						,ISNULL(CONVERT(VARCHAR(10),claim.qvi_raw_recd,101),'1/1/1900') AS sysDimCalendarIdLastUpdate
						,case --2010-09-09 - added by jrh
							when claim.documentnum like 'tpsc%' then
								'Paper'	--all tpsc claims received via paper per Geoff B
							else 'Unknown' 
						end as sysDimClaimSourceID	-- QVI claim Source is unknown
					into 
						#QVIclaimtable1

					FROM  
						COISTEPP.DBO.qvi_claims_raw claim WITH (NOLOCK)
						LEFT OUTER JOIN COISTEPP.DBO.qvi_claims_detail_raw claimdetail 
								ON claimdetail.documentnum = claim.documentnum
								AND claimdetail.dtl_charge_seq_num = claim.dtl_charge_seq_num
								and claimdetail.seq_num = 0001
						LEFT OUTER JOIN COISTEPP.DBO.qvi_benecode_raw benecode 
								ON benecode.bencod = claim.charge_type
						left outer join COISTEPP.DBO.QVI_COI_Member_CrossWalk XC
								ON claim.membno = xc.qvi_id
						LEFT OUTER JOIN COISTEPP.DBO.membcovr membcovr
								ON xc.coi_id = membcovr.membno
								and claim.initial_dt BETWEEN membcovr.effdat and membcovr.expdat
						--adding this join to pick up any nulls for coverage records just to be safe
						LEFT OUTER JOIN COISTEPP.DBO.agg_qvi_membcovr_vision vision
								ON claim.membno = vision.membno
								and claim.initial_dt BETWEEN vision.effdat and vision.expdat


					/*Production Clause*/
					WHERE
							claim.qvi_raw_recd = (
													SELECT MAX(qvi_raw_recd)
													FROM COISTEPP.DBO.qvi_claims_raw
													WHERE documentnum=claim.documentnum AND dtl_charge_seq_num = claim.dtl_charge_seq_num
												)
						AND dtl_gbas_claim_num =	(
													SELECT MAX(dtl_gbas_claim_num) 
													FROM COISTEPP.DBO.qvi_claims_raw
													WHERE documentnum=claim.documentnum 
															AND dtl_charge_seq_num=claim.dtl_charge_Seq_num
															AND qvi_raw_recd=claim.qvi_raw_recd
												)

						AND 
							(
									(
										claim.grpnum  LIKE 'CSKAR%'
										OR claim.grpnum  LIKE 'CSNOS%'
										OR claim.grpnum  LIKE 'CSPEN%'
									)
									AND claim.initial_dt < '7/1/2008'
							)



			/*********************QVI Medical Claims Load***************************/
					insert into #QVIclaimtable1


						SELECT DISTINCT
						NULL AS [sysFactClaimId]
						,claim.documentnum as [txtClaimNumber]
						,claim.documentnum AS [txtFormattedClaimNumber]
						,claim.dtl_charge_seq_num as [intClaimLineNumber]
						,( RTRIM(claim.documentnum) + '_'	+ CAST(claim.dtl_charge_seq_num AS VARCHAR) ) as [txtclaimlineKey]
						, claim.documentnum as [txtOriginalClaimNumber]
						,ISNULL(claim.status,'') as [sysDimClaimStatusId]
						,ISNULL(claim.membno,'') as [sysDimMemberId]
						--				,CASE 
						--					WHEN membcovr.trnseq is NOT null
						--					THEN 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
						--					ELSE
						--						CASE
						--							WHEN vision.trnseq IS NOT NULL
						--							THEN 'QVI'+CAST(vision.trnseq AS VARCHAR)
						--							ELSE ''
						--						END
						--				 END 
						, '' AS [sysDimMemberCoverageId]
						,null as [sysFactMemberMonthId]
						,'' as [txtPatientAccountNumber]
						,ISNULL(claim.grpnum,'') as [sysDimGroupId]
						,ISNULL(claim.provno,'') as [sysDimProviderId]
						,'' as [sysFactAuthorizationId]
						,ISNULL(CASE WHEN substring(vendor,1,1) = '0' THEN substring(vendor,2,len(rtrim(ltrim(vendor))))
									  ELSE vendor
								  END,'') as [sysDimVendorId]
						,ISNULL(CONVERT(VARCHAR(10),claim.print_dt,101),'1/1/1900') as [sysDimCalendarIdPaid]
						,ISNULL(CONVERT(VARCHAR(10),claim.initial_dt,101),'1/1/1900') as [sysDimCalendarIdService]
						,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdReceive]
						,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdCreate]
						,ISNULL(CONVERT(VARCHAR(10),claim.final_dt,101),'1/1/1900') as [sysDimCalendarIdServiceEnd]
						,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdClean]
						,CASE 
							WHEN claim.type_of_billing <> 'U'
							THEN ''
							ELSE
								CASE 
									WHEN claimdetail.documentnum is null
									THEN	
										CASE claim.proc_type
											WHEN 'REV' THEN claim.proc_code
											WHEN 'DRG' THEN 'DG'+rtrim(ltrim(claim.proc_code)) 
											ELSE
												CASE 
													WHEN LEN(rtrim(claim.proc_code)) > 4
													THEN ''
													ELSE ISNULL(claim.proc_code,'') 
												END
										END
									ELSE claimdetail.rev_proc_code	
								END		 
						 END as [sysDimRevenueId]
						,CASE WHEN claim.type_of_billing = 'U'
							  THEN ISNULL(claimdetail.cpt_proc_code,'')
							  ELSE ISNULL(claim.proc_code,'')
						 END  AS [sysDimServiceId]
						,ISNULL(claim.num_units,0) as [intUnitCount]
						, CASE type_of_billing 
							WHEN 'O' 
							THEN 'H' 
							ELSE ISNULL(type_of_billing,'')
						  END as [sysDimFormId]
						,ISNULL(claim.dtl_place_of_service,'') as [sysDimPlaceOfServiceId]
						--DON'T currently get this 
						,'' as [sysDimBillTypeId]
						,ISNULL(claim.diag1,'') as [txtDiagnosisName1]
						,ISNULL(claim.diag2,'') as [txtDiagnosisName2]
						,ISNULL(claim.diag3,'') as [txtDiagnosisName3]
						,ISNULL(claim.proc_mod1,'') as [txtModifier1]
						,ISNULL(claim.proc_mod2,'') as [txtModifier2]
						,ISNULL(claim.proc_mod3,'') as [txtModifier3]
						,ISNULL(claim.drgcod,'') as [txtDrgCode]
						,ISNULL(claim.charge_type,'') as [sysDimBenefitId]
						,ISNULL(claim.claim_policy_num,'') as [sysDimBenefitPlanId]
						,CASE WHEN (benecode.alttyp = 'M')
								 THEN CASE WHEN claim.type_of_billing = 'U' THEN 'HOS'
										   ELSE 'PRF'
									  END
								 WHEN benecode.alttyp = 'C' THEN 'CHR'
								 WHEN benecode.alttyp = 'V' THEN 'VIS'
								 WHEN benecode.alttyp = 'D' THEN 'DEN'
								 WHEN benecode.alttyp = 'P' THEN 'ORX'
								 ELSE 'OTH'
							END [sysDimBenefitTypeId]
						,'' as sysdimpmpmcategoryid --ISNULL(claimcategory.CategoryTwo,'') as [sysDimPMPMCategoryId]
						,CASE 
							WHEN claim.contract_table is null
									AND claim.dtl_place_of_service NOT IN ('20','23','41','42') 
							THEN 'Out' --Out of network
							ELSE 'In' --In Network
						 END as [sysDimNetworkId]
						,(CASE	WHEN (claim.inel = claim.fee_amount AND inel_code <> '' and paid_by_us = 0)
								THEN 'Denied' -- Denied
								ELSE 'Approved' -- Approved
						  END) as [sysDimApprovalStatusId]
						--there is room to expand and use the claim.inel_code field on this but would need the ref data first.  
						,'' as [sysDimDenialId]

						--probably need this!
						,null as [intCheckNumber]
						,ISNULL(CONVERT(VARCHAR(10),claim.admit,101),'1/1/1900') as [sysDimCalendarIdAdmission]
						,'' as [txtAdmissionType]
						,'' as [txtAdmissionSource]
						,'' as [txtDischargeStatus]
						,ISNULL(CONVERT(VARCHAR(10),claim.disdat,101),'1/1/1900') as [sysDimCalendarIdDischarge]
						,ISNULL(claim.original_charge, 0)  as [numBilledAmount]
						,ISNULL(claim.charge, 0) as [numAllowedAmount]

						/*Changed 4-23-09 AJS */
						, ISNULL(claim.paid_by_us,0) - ISNULL(claim.withhold_amt, 0) as [numPaidAmount]
						--				, CASE 
						--					WHEN claim.paid_by_us > 0 -- Corrections to to_pay amount: 
						--					THEN ISNULL((claim.paid_by_us - (claim.withhold_amt + claim.dtl_copay + claim.ded)),0) -- Filter withhold_amt added 7/28/2008 
						--																											-- Filter dtl_copay & ded added 7/30/2008 
						--					when claim.paid_by_us < 0
						--					THEN ISNULL((claim.paid_by_us + (claim.withhold_amt + claim.dtl_copay + claim.ded)),0)  --figuring in negatives should accumlate as well - ajs 2/6/09
						--					ELSE ISNULL(paid_by_us,0)															 
						--				  END as [numPaidAmount]

						,ISNULL(claim.withhold_amt, 0) as [numWithholdAmount]
						,ISNULL(claim.ded, 0) as [numDeductibleAmount]
						,ISNULL(claim.dtl_copay, 0) as [numCopayAmount]

						/*Changed 4-23-09 AJS */
						, ISNULL(
									(
										claim.charge 
										- claim.ded 
										- claim.dtl_copay 
										- claim.inel 
										- claim.paid_other_carrier
									) 
									* 
									(	1	-
												(	
													claim.major_medical_pct * .01
												)
									)
							,0	) as [numCoinsuranceAmount]
						--				,ISNULL(claim.charge,0) 
						--					- ISNULL(claim.paid_by_us,0) 
						--					- ISNULL(claim.inel,0) 
						--					- ISNULL(claim.ded,0) 
						--					- ISNULL(claim.dtl_copay,0)  as [numCoinsuranceAmount]
						--				,0 as [numCoinsuranceAmount]

						/*Changed 4-23-09 AJS */
						--				,0 as [numCOBAmount]
						,ISNULL(claim.paid_other_carrier, 0)  as [numCOBAmount]
						,ISNULL(claim.inel, 0) as [numNonCoveredAmount]
						/* Added 4-23-2009 - ajs - cchp report build 1.0.1  */
						,ISNULL(claim.paid_by_us,0) - ISNULL(claim.withhold_amt, 0) as [numCheckAmount]
						, ISNULL(claim.paid_by_us,0)  as [numAdjudicatedAmount]
						,0 as [numRefundAmount]
						,0 AS [NumInterestAmount]
						,'QVI' AS [sysDimSourceId]
						,'QVI' AS [sysDimSourceIdActual]
						,NULL as sysDimCalendarIdDelete
						,NULL AS sysDimCalendarIdEnabled
						,ISNULL(CONVERT(VARCHAR(10),claim.qvi_raw_recd,101),'1/1/1900') AS sysDimCalendarIdLastUpdate
						,case --2010-09-09 - added by jrh
							when claim.documentnum like 'tpsc%' then
								'Paper'	--all tpsc claims received via paper per Geoff B
							else 'Unknown' 
						end as sysDimClaimSourceID	-- QVI claim Source is unknown
						
						FROM  
							COISTEPP.DBO.qvi_claims_raw claim 
							LEFT OUTER JOIN COISTEPP.DBO.qvi_claims_detail_raw claimdetail 
									ON claimdetail.documentnum = claim.documentnum
									AND claimdetail.dtl_charge_seq_num = claim.dtl_charge_seq_num
									and claimdetail.seq_num = 0001
							LEFT OUTER JOIN COISTEPP.DBO.qvi_benecode_raw benecode 
									ON benecode.bencod = claim.charge_type
						--					LEFT OUTER JOIN COISTEPP.DBO.AGG_QVI_membcovr_health membcovr
						--							ON claim.membno = membcovr.membno
						--							and claim.initial_dt BETWEEN membcovr.effdat and membcovr.expdat
						--					LEFT OUTER JOIN COISTEPP.DBO.AGG_QVI_membcovr_vision vision
						--							ON claim.membno = vision.membno
						--							and claim.initial_dt BETWEEN vision.effdat and vision.expdat
						--					Left Outer Join COISTEPP.dbo.QVI_COI_Member_CrossWalk xw WITH (NOLOCK) 
						--							ON claim.Membno = xw.QVI_ID
							


						/*Production Clause*/
						WHERE
							claim.qvi_raw_recd = (
														SELECT MAX(qvi_raw_recd)
														FROM COISTEPP.DBO.qvi_claims_raw
														WHERE documentnum=claim.documentnum AND dtl_charge_seq_num = claim.dtl_charge_seq_num
													)
							AND dtl_gbas_claim_num =	(
														SELECT MAX(dtl_gbas_claim_num) 
														FROM COISTEPP.DBO.qvi_claims_raw
														WHERE documentnum=claim.documentnum 
																AND dtl_charge_seq_num=claim.dtl_charge_Seq_num
																AND qvi_raw_recd=claim.qvi_raw_recd
													)


							AND 
								(
										(
											claim.grpnum NOT LIKE 'CSKAR%'
											AND claim.grpnum NOT LIKE 'CSNOS%'
											AND claim.grpnum NOT LIKE 'CSPEN%'
										)
									OR
										(
											claim.grpnum  LIKE 'CSKAR%'
											OR claim.grpnum  LIKE 'CSNOS%'
											OR claim.grpnum  LIKE 'CSPEN%'
										)
										AND claim.initial_dt >= '7/1/2008'
								)

							AND claim.initial_dt >= @startdate



						/***********************

						Identify Duplicate Claims and identify top claim to load and which to omit

						***********************/

						SELECT DISTINCT
							row_number()
									over (
										partition by 
											txtclaimlinekey
										order by 
											-- always choose c over status v
											sysdimclaimstatusid asc,
											-- order by most paid
											numpaidamount DESC,
											-- then order by most billed
											numbilledamount desc
										) as seq,
								*

						INTO
							#QVIdupetable2
						FROM
							#QVIclaimtable1
						WHERE 
							txtclaimlinekey IN 
							(
								SELECT DISTINCT
									txtclaimlinekey
								FROM
									#QVIclaimtable1
								GROUP BY 
									txtclaimlinekey
								HAVING count(*) > 1
							)
						ORDER BY 
							txtclaimlinekey, 
							seq



				--MEMBER coverage matching  for DUPE Table
				UPDATE #QVIdupetable2
				SET sysdimmembercoverageid = 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.AGG_QVI_membcovr_health membcovr
				WHERE sysdimmemberid = membcovr.membno
					  and sysdimcalendaridservice BETWEEN membcovr.effdat and membcovr.expdat

				--next level MEMBER coverage matching
				UPDATE #QVIdupetable2
				SET sysdimmembercoverageid = 'QVI'+CAST(vision.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.AGG_QVI_membcovr_vision vision
				WHERE sysdimmemberid = vision.membno
					  and sysdimcalendaridservice BETWEEN vision.effdat and vision.expdat
					AND sysdimmembercoverageid = ''

				--third level coverage matching
				UPDATE #QVIdupetable2
				SET sysdimmembercoverageid = 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.AGG_QVI_membcovr_health membcovr
				WHERE sysdimmemberid = membcovr.membno
					and sysdimgroupid = membcovr.grpnum
					AND sysdimmembercoverageid = ''


				--fourth level coverage matching
				UPDATE #QVIdupetable2
				SET sysdimmembercoverageid = 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.AGG_QVI_membcovr_health membcovr
				WHERE sysdimmemberid = membcovr.membno
					AND sysdimmembercoverageid = ''


				--second tier member match
				UPDATE #QVIdupetable2
				SET sysdimmembercoverageid = 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.agg_qvi_membcovr_vision membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.membno = sysdimmemberid
					and sysdimmembercoverageid is null
					AND 

								(
									sysdimgroupid  LIKE 'CSKAR%'
									OR sysdimgroupid  LIKE 'CSNOS%'
									OR sysdimgroupid LIKE 'CSPEN%'
								)



			/******  Starting actual table load now that dupes have been identified  *******/

			TRUNCATE TABLE mephitic.dbo.tblSourceQVI_FactClaimLine

			INSERT INTO mephitic.dbo.tblSourceQVI_FactClaimLine

			SELECT DISTINCT
				NULL AS [sysFactClaimId]
				,claim.documentnum as [txtClaimNumber]
				,claim.documentnum AS [txtFormattedClaimNumber]
				,claim.dtl_charge_seq_num as [intClaimLineNumber]
				,( RTRIM(claim.documentnum) + '_'	+ CAST(claim.dtl_charge_seq_num AS VARCHAR) ) as [txtclaimeKey]
				, claim.documentnum as [txtOriginalClaimNumber]
				,ISNULL(claim.status,'') as [sysDimClaimStatusId]
				,ISNULL(claim.membno,'') as [sysDimMemberId]
--				,CASE 
--					WHEN membcovr.trnseq is NOT null
--					THEN 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
--					ELSE
--						CASE
--							WHEN vision.trnseq IS NOT NULL
--							THEN 'QVI'+CAST(vision.trnseq AS VARCHAR)
--							ELSE ''
--						END
--				 END 
				, '' AS [sysDimMemberCoverageId]
				,null as [sysFactMemberMonthId]
				,'' as [txtPatientAccountNumber]
				,ISNULL(claim.grpnum,'') as [sysDimGroupId]
				,ISNULL(claim.provno,'') as [sysDimProviderId]
				,'' as [sysFactAuthorizationId]
				,ISNULL(CASE WHEN substring(vendor,1,1) = '0' THEN substring(vendor,2,len(rtrim(ltrim(vendor))))
							  ELSE vendor
						  END,'') as [sysDimVendorId]
				,ISNULL(CONVERT(VARCHAR(10),claim.print_dt,101),'1/1/1900') as [sysDimCalendarIdPaid]
				,ISNULL(CONVERT(VARCHAR(10),claim.initial_dt,101),'1/1/1900') as [sysDimCalendarIdService]
				,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdReceive]
				,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdCreate]
				,ISNULL(CONVERT(VARCHAR(10),claim.final_dt,101),'1/1/1900') as [sysDimCalendarIdServiceEnd]
				,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdClean]
				,CASE 
					WHEN claim.type_of_billing <> 'U'
					THEN ''
					ELSE
						CASE 
							WHEN claimdetail.documentnum is null
							THEN	
								CASE claim.proc_type
									WHEN 'REV' THEN claim.proc_code
									WHEN 'DRG' THEN 'DG'+rtrim(ltrim(claim.proc_code)) 
									ELSE
										CASE 
											WHEN LEN(rtrim(claim.proc_code)) > 4
											THEN ''
											ELSE ISNULL(claim.proc_code,'') 
										END
								END
							ELSE claimdetail.rev_proc_code	
						END		 
				 END as [sysDimRevenueId]
				,CASE WHEN claim.type_of_billing = 'U'
					  THEN ISNULL(claimdetail.cpt_proc_code,'')
					  ELSE ISNULL(claim.proc_code,'')
				 END  AS [sysDimServiceId]
				,ISNULL(claim.num_units,0) as [intUnitCount]
				, CASE type_of_billing 
					WHEN 'O' 
					THEN 'H' 
					ELSE ISNULL(type_of_billing,'')
				  END as [sysDimFormId]
				,ISNULL(claim.dtl_place_of_service,'') as [sysDimPlaceOfServiceId]
				--DON'T currently get this 
				,'' as [sysDimBillTypeId]
				,ISNULL(claim.diag1,'') as [txtDiagnosisName1]
				,ISNULL(claim.diag2,'') as [txtDiagnosisName2]
				,ISNULL(claim.diag3,'') as [txtDiagnosisName3]
				,ISNULL(claim.proc_mod1,'') as [txtModifier1]
				,ISNULL(claim.proc_mod2,'') as [txtModifier2]
				,ISNULL(claim.proc_mod3,'') as [txtModifier3]
				,ISNULL(claim.drgcod,'') as [txtDrgCode]
				,ISNULL(claim.charge_type,'') as [sysDimBenefitId]
				,ISNULL(claim.claim_policy_num,'') as [sysDimBenefitPlanId]
				,CASE WHEN (benecode.alttyp = 'M')
						 THEN CASE WHEN claim.type_of_billing = 'U' THEN 'HOS'
								   ELSE 'PRF'
							  END
						 WHEN benecode.alttyp = 'C' THEN 'CHR'
						 WHEN benecode.alttyp = 'V' THEN 'VIS'
						 WHEN benecode.alttyp = 'D' THEN 'DEN'
						 WHEN benecode.alttyp = 'P' THEN 'ORX'
						 ELSE 'OTH'
					END [sysDimBenefitTypeId]
				,'' as sysdimpmpmcategoryid --ISNULL(claimcategory.CategoryTwo,'') as [sysDimPMPMCategoryId]
				,CASE 
					WHEN claim.contract_table is null
							AND claim.dtl_place_of_service NOT IN ('20','23','41','42') 
					THEN 'Out' --Out of network
					ELSE 'In' --In Network
				 END as [sysDimNetworkId]
				,(CASE	WHEN (claim.inel = claim.fee_amount AND inel_code <> '' and paid_by_us = 0)
						THEN 'Denied' -- Denied
						ELSE 'Approved' -- Approved
				  END) as [sysDimApprovalStatusId]
				--there is room to expand and use the claim.inel_code field on this but would need the ref data first.  
				,'' as [sysDimDenialId]

				--probably need this!
				,null as [intCheckNumber]
				,ISNULL(CONVERT(VARCHAR(10),claim.admit,101),'1/1/1900') as [sysDimCalendarIdAdmission]
				,'' as [txtAdmissionType]
				,'' as [txtAdmissionSource]
				,'' as [txtDischargeStatus]
				,ISNULL(CONVERT(VARCHAR(10),claim.disdat,101),'1/1/1900') as [sysDimCalendarIdDischarge]
				,ISNULL(claim.original_charge, 0)  as [numBilledAmount]
				,ISNULL(claim.charge, 0) as [numAllowedAmount]

				/*Changed 4-23-09 AJS */
				, ISNULL(claim.paid_by_us,0) - ISNULL(claim.withhold_amt, 0) as [numPaidAmount]
--				, CASE 
--					WHEN claim.paid_by_us > 0 -- Corrections to to_pay amount: 
--					THEN ISNULL((claim.paid_by_us - (claim.withhold_amt + claim.dtl_copay + claim.ded)),0) -- Filter withhold_amt added 7/28/2008 
--																											-- Filter dtl_copay & ded added 7/30/2008 
--					when claim.paid_by_us < 0
--					THEN ISNULL((claim.paid_by_us + (claim.withhold_amt + claim.dtl_copay + claim.ded)),0)  --figuring in negatives should accumlate as well - ajs 2/6/09
--					ELSE ISNULL(paid_by_us,0)															 
--				  END as [numPaidAmount]

				,ISNULL(claim.withhold_amt, 0) as [numWithholdAmount]
				,ISNULL(claim.ded, 0) as [numDeductibleAmount]
				,ISNULL(claim.dtl_copay, 0) as [numCopayAmount]

				/*Changed 4-23-09 AJS */
				, ISNULL(
							(
								claim.charge 
								- claim.ded 
								- claim.dtl_copay 
								- claim.inel 
								- claim.paid_other_carrier
							) 
							* 
							(	1	-
										(	
											claim.major_medical_pct * .01
										)
							)
					,0	) as [numCoinsuranceAmount]
--				,ISNULL(claim.charge,0) 
--					- ISNULL(claim.paid_by_us,0) 
--					- ISNULL(claim.inel,0) 
--					- ISNULL(claim.ded,0) 
--					- ISNULL(claim.dtl_copay,0)  as [numCoinsuranceAmount]
--				,0 as [numCoinsuranceAmount]

				/*Changed 4-23-09 AJS */
--				,0 as [numCOBAmount]
				,ISNULL(claim.paid_other_carrier, 0)  as [numCOBAmount]
				,ISNULL(claim.inel, 0) as [numNonCoveredAmount]
				/* Added 4-23-2009 - ajs - cchp report build 1.0.1  */
				,ISNULL(claim.paid_by_us,0) - ISNULL(claim.withhold_amt, 0) as [numCheckAmount]
				, ISNULL(claim.paid_by_us,0)  as [numAdjudicatedAmount]
				,0 as [numRefundAmount]
				,0 AS [NumInterestAmount]
				,'QVI' AS [sysDimSourceId]
				,'QVI' AS [sysDimSourceIdActual]
				,NULL as sysDimCalendarIdDelete
				,NULL AS sysDimCalendarIdEnabled
				,ISNULL(CONVERT(VARCHAR(10),claim.qvi_raw_recd,101),'1/1/1900') AS sysDimCalendarIdLastUpdate
				,case --2010-09-09 - added by jrh
							when claim.documentnum like 'tpsc%' then
								'Paper'	--all tpsc claims received via paper per Geoff B
							else 'Unknown' 
						end as sysDimClaimSourceID	-- QVI claim Source is unknown

				FROM  
					COISTEPP.DBO.qvi_claims_raw claim WITH (NOLOCK)
					LEFT OUTER JOIN COISTEPP.DBO.qvi_claims_detail_raw claimdetail 
							ON claimdetail.documentnum = claim.documentnum
							AND claimdetail.dtl_charge_seq_num = claim.dtl_charge_seq_num
							and claimdetail.seq_num = 0001
					LEFT OUTER JOIN COISTEPP.DBO.qvi_benecode_raw benecode 
							ON benecode.bencod = claim.charge_type
--					LEFT OUTER JOIN COISTEPP.DBO.AGG_QVI_membcovr_health membcovr
--							ON claim.membno = membcovr.membno
--							and claim.initial_dt BETWEEN membcovr.effdat and membcovr.expdat
--					LEFT OUTER JOIN COISTEPP.DBO.AGG_QVI_membcovr_vision vision
--							ON claim.membno = vision.membno
--							and claim.initial_dt BETWEEN vision.effdat and vision.expdat
--					Left Outer Join COISTEPP.dbo.QVI_COI_Member_CrossWalk xw WITH (NOLOCK) 
--							ON claim.Membno = xw.QVI_ID

					left outer join #QVIdupetable2 #QVIdupetable2
							on #QVIdupetable2.txtclaimlinekey = ( RTRIM(claim.documentnum) + '_'	+ CAST(claim.dtl_charge_seq_num AS VARCHAR) ) 
					


			/*Production Clause*/
				WHERE
					claim.qvi_raw_recd = (
												SELECT MAX(qvi_raw_recd)
												FROM COISTEPP.DBO.qvi_claims_raw
												WHERE documentnum=claim.documentnum AND dtl_charge_seq_num = claim.dtl_charge_seq_num
											)
					AND dtl_gbas_claim_num =	(
												SELECT MAX(dtl_gbas_claim_num) 
												FROM COISTEPP.DBO.qvi_claims_raw
												WHERE documentnum=claim.documentnum 
														AND dtl_charge_seq_num=claim.dtl_charge_Seq_num
														AND qvi_raw_recd=claim.qvi_raw_recd
											)

					AND 
						(
								(
									claim.grpnum NOT LIKE 'CSKAR%'
									AND claim.grpnum NOT LIKE 'CSNOS%'
									AND claim.grpnum NOT LIKE 'CSPEN%'
								)
							OR
								(
									claim.grpnum  LIKE 'CSKAR%'
									OR claim.grpnum  LIKE 'CSNOS%'
									OR claim.grpnum  LIKE 'CSPEN%'
								)
								AND claim.initial_dt >= '7/1/2008'
						)

					AND claim.initial_dt >= @startdate

					-- oMIT ANYTHING FOUND IN DUPE TABLE
					and #QVIdupetable2.txtclaimlinekey IS NULL


				--MEMBER coverage matching
				UPDATE mephitic.dbo.tblSourceQVI_FactClaimLine
				SET sysdimmembercoverageid = 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.AGG_QVI_membcovr_health membcovr
				WHERE sysdimmemberid = membcovr.membno
					  and sysdimcalendaridservice BETWEEN membcovr.effdat and membcovr.expdat

				--next level MEMBER coverage matching
				UPDATE mephitic.dbo.tblSourceQVI_FactClaimLine
				SET sysdimmembercoverageid = 'QVI'+CAST(vision.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.AGG_QVI_membcovr_vision vision
				WHERE sysdimmemberid = vision.membno
					  and sysdimcalendaridservice BETWEEN vision.effdat and vision.expdat
					AND sysdimmembercoverageid = ''

				--third level coverage matching
				UPDATE mephitic.dbo.tblSourceQVI_FactClaimLine
				SET sysdimmembercoverageid = 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.AGG_QVI_membcovr_health membcovr
				WHERE sysdimmemberid = membcovr.membno
					and sysdimgroupid = membcovr.grpnum
					AND sysdimmembercoverageid = ''


				--fourth level coverage matching
				UPDATE mephitic.dbo.tblSourceQVI_FactClaimLine
				SET sysdimmembercoverageid = 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.AGG_QVI_membcovr_health membcovr
				WHERE sysdimmemberid = membcovr.membno
					AND sysdimmembercoverageid = ''


			/*********************QVI Dental/Vision Claims Load***************************/
			/************Canging Back to PowerSTEPP ID's prior to 7/1 dos******************/

			INSERT INTO mephitic.dbo.tblSourceQVI_FactClaimLine

			SELECT DISTINCT
				NULL AS [sysFactClaimId]
				,claim.documentnum as [txtClaimNumber]
				,claim.documentnum AS [txtFormattedClaimNumber]
				,claim.dtl_charge_seq_num as [intClaimLineNumber]
				,( RTRIM(claim.documentnum) + '_'	+ CAST(claim.dtl_charge_seq_num AS VARCHAR) ) as [txtclaimeKey]
				, claim.documentnum as [txtOriginalClaimNumber]
				,ISNULL(claim.status,'') as [sysDimClaimStatusId]
				,ISNULL(claim.membno,'') as [sysDimMemberId]
				,CASE 
					WHEN membcovr.trnseq is null
					then  'QVI'+CAST(vision.trnseq AS VARCHAR)
					else  'COI'+CAST(membcovr.trnseq AS VARCHAR)
				 end AS [sysDimMemberCoverageId]
				,null as [sysFactMemberMonthId]
				,'' as [txtPatientAccountNumber]
				,ISNULL(claim.grpnum,'') as [sysDimGroupId]
				,ISNULL(claim.provno,'') as [sysDimProviderId]
				,'' as [sysFactAuthorizationId]
				,ISNULL(CASE WHEN substring(vendor,1,1) = '0' THEN substring(vendor,2,len(rtrim(ltrim(vendor))))
							  ELSE vendor
						  END,'') as [sysDimVendorId]
				,ISNULL(CONVERT(VARCHAR(10),claim.print_dt,101),'1/1/1900') as [sysDimCalendarIdPaid]
				,ISNULL(CONVERT(VARCHAR(10),claim.initial_dt,101),'1/1/1900') as [sysDimCalendarIdService]
				,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdReceive]
				,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdCreate]
				,ISNULL(CONVERT(VARCHAR(10),claim.final_dt,101),'1/1/1900') as [sysDimCalendarIdServiceEnd]
				,ISNULL(CONVERT(VARCHAR(10),claim.receive_dt,101),'1/1/1900') as [sysDimCalendarIdClean]
				,CASE 
					WHEN claim.type_of_billing <> 'U'
					THEN ''
					ELSE
						CASE 
							WHEN claimdetail.documentnum is null
							THEN	
								CASE claim.proc_type
									WHEN 'REV' THEN claim.proc_code
									WHEN 'DRG' THEN 'DG'+rtrim(ltrim(claim.proc_code)) 
									ELSE
										CASE 
											WHEN LEN(rtrim(claim.proc_code)) > 4
											THEN ''
											ELSE ISNULL(claim.proc_code,'') 
										END
								END
							ELSE claimdetail.rev_proc_type	
						END		 
				 END as [sysDimRevenueId]
				,CASE WHEN claim.type_of_billing = 'U'
					  THEN ISNULL(claimdetail.cpt_proc_code,'')
					  ELSE ISNULL(claim.proc_code,'')
				 END  AS [sysDimServiceId]
				,ISNULL(claim.num_units,0) as [intUnitCount]
				, CASE type_of_billing 
					WHEN 'O' 
					THEN 'H' 
					ELSE ISNULL(type_of_billing,'')
				  END as [sysDimFormId]
				,ISNULL(claim.dtl_place_of_service,'') as [sysDimPlaceOfServiceId]
				--DON'T currently get this 
				,'' as [sysDimBillTypeId]
				,ISNULL(claim.diag1,'') as [txtDiagnosisName1]
				,ISNULL(claim.diag2,'') as [txtDiagnosisName2]
				,ISNULL(claim.diag3,'') as [txtDiagnosisName3]
				,ISNULL(claim.proc_mod1,'') as [txtModifier1]
				,ISNULL(claim.proc_mod2,'') as [txtModifier2]
				,ISNULL(claim.proc_mod3,'') as [txtModifier3]
				,ISNULL(claim.drgcod,'') as [txtDrgCode]
				,ISNULL(claim.charge_type,'') as [sysDimBenefitId]
				,ISNULL(claim.claim_policy_num,'') as [sysDimBenefitPlanId]
				,CASE WHEN (benecode.alttyp = 'M')
						 THEN CASE WHEN claim.type_of_billing = 'U' THEN 'HOS'
								   ELSE 'PRF'
							  END
						 WHEN benecode.alttyp = 'C' THEN 'CHR'
						 WHEN benecode.alttyp = 'V' THEN 'VIS'
						 WHEN benecode.alttyp = 'D' THEN 'DEN'
						 WHEN benecode.alttyp = 'P' THEN 'ORX'
						 ELSE 'OTH'
					END [sysDimBenefitTypeId]
				,'' as sysdimpmpmcategoryid --ISNULL(claimcategory.CategoryTwo,'') as [sysDimPMPMCategoryId]
				,CASE 
					WHEN claim.contract_table is null
							AND claim.dtl_place_of_service NOT IN ('20','23','41','42') 
					THEN 'Out' --Out of network
					ELSE 'In' --In Network
				 END as [sysDimNetworkId]
				,(CASE	WHEN (claim.inel = claim.fee_amount AND inel_code <> '' and paid_by_us = 0)
						THEN 'Denied' -- Denied
						ELSE 'Approved' -- Approved
				  END) as [sysDimApprovalStatusId]
				--there is room to expand and use the claim.inel_code field on this but would need the ref data first.  
				,'' as [sysDimDenialId]

				--probably need this!
				,null as [intCheckNumber]
				,ISNULL(CONVERT(VARCHAR(10),claim.admit,101),'1/1/1900') as [sysDimCalendarIdAdmission]
				,'' as [txtAdmissionType]
				,'' as [txtAdmissionSource]
				,'' as [txtDischargeStatus]
				,ISNULL(CONVERT(VARCHAR(10),claim.disdat,101),'1/1/1900') as [sysDimCalendarIdDischarge]
				,ISNULL(claim.original_charge, 0)  as [numBilledAmount]
				,ISNULL(claim.charge, 0) as [numAllowedAmount]

				/*Changed 4-23-09 AJS */
				, ISNULL(claim.paid_by_us,0) - ISNULL(claim.withhold_amt, 0) as [numPaidAmount]
--				, CASE 
--					WHEN claim.paid_by_us > 0 -- Corrections to to_pay amount: 
--					THEN ISNULL((claim.paid_by_us - (claim.withhold_amt + claim.dtl_copay + claim.ded)),0) -- Filter withhold_amt added 7/28/2008 
--																											-- Filter dtl_copay & ded added 7/30/2008 
--					when claim.paid_by_us < 0
--					THEN ISNULL((claim.paid_by_us + (claim.withhold_amt + claim.dtl_copay + claim.ded)),0)  --figuring in negatives should accumlate as well - ajs 2/6/09
--					ELSE ISNULL(paid_by_us,0)															 
--				  END as [numPaidAmount]

				,ISNULL(claim.withhold_amt, 0) as [numWithholdAmount]
				,ISNULL(claim.ded, 0) as [numDeductibleAmount]
				,ISNULL(claim.dtl_copay, 0) as [numCopayAmount]

				/*Changed 4-23-09 AJS */
				, ISNULL(
							(
								claim.charge 
								- claim.ded 
								- claim.dtl_copay 
								- claim.inel 
								- claim.paid_other_carrier
							) 
							* 
							(	1	-
										(	
											claim.major_medical_pct * .01
										)
							)
					,0	) as [numCoinsuranceAmount]
--				,ISNULL(claim.charge,0) 
--					- ISNULL(claim.paid_by_us,0) 
--					- ISNULL(claim.inel,0) 
--					- ISNULL(claim.ded,0) 
--					- ISNULL(claim.dtl_copay,0)  as [numCoinsuranceAmount]
--				,0 as [numCoinsuranceAmount]
--				,0 as [numCoinsuranceAmount]

				/*Changed 4-23-09 AJS */
--				,0 as [numCOBAmount]
				,ISNULL(claim.paid_other_carrier, 0)  as [numCOBAmount]
				,ISNULL(claim.inel, 0) as [numNonCoveredAmount]
				/* Added 4-23-2009 - ajs - cchp report build 1.0.1  */
				,ISNULL(claim.paid_by_us,0) - ISNULL(claim.withhold_amt, 0) as [numCheckAmount]
				, ISNULL(claim.paid_by_us,0)  as [numAdjudicatedAmount]
				,0 as [numRefundAmount]
				,0 AS [NumInterestAmount]
				,'QVI' AS [sysDimSourceId]
				,'QVI' AS [sysDimSourceIdActual]
				,NULL as sysDimCalendarIdDelete
				,NULL AS sysDimCalendarIdEnabled
				,ISNULL(CONVERT(VARCHAR(10),claim.qvi_raw_recd,101),'1/1/1900') AS sysDimCalendarIdLastUpdate
				,case --2010-09-09 - added by jrh
							when claim.documentnum like 'tpsc%' then
								'Paper'	--all tpsc claims received via paper per Geoff B
							else 'Unknown' 
						end as sysDimClaimSourceID	-- QVI claim Source is unknown

				FROM  
					COISTEPP.DBO.qvi_claims_raw claim WITH (NOLOCK)
					LEFT OUTER JOIN COISTEPP.DBO.qvi_claims_detail_raw claimdetail 
							ON claimdetail.documentnum = claim.documentnum
							AND claimdetail.dtl_charge_seq_num = claim.dtl_charge_seq_num
							and claimdetail.seq_num = 0001
					LEFT OUTER JOIN COISTEPP.DBO.qvi_benecode_raw benecode 
							ON benecode.bencod = claim.charge_type
					left outer join COISTEPP.DBO.QVI_COI_Member_CrossWalk XC
							ON claim.membno = xc.qvi_id
					LEFT OUTER JOIN COISTEPP.DBO.membcovr membcovr
							ON xc.coi_id = membcovr.membno
							and claim.initial_dt BETWEEN membcovr.effdat and membcovr.expdat
					--adding this join to pick up any nulls for coverage records just to be safe
					LEFT OUTER JOIN COISTEPP.DBO.agg_qvi_membcovr_vision vision
							ON claim.membno = vision.membno
							and claim.initial_dt BETWEEN vision.effdat and vision.expdat
					left outer join #QVIdupetable2 #QVIdupetable2
							on #QVIdupetable2.txtclaimlinekey = ( RTRIM(claim.documentnum) + '_'	+ CAST(claim.dtl_charge_seq_num AS VARCHAR) ) 
					


			/*Production Clause*/
				WHERE
						claim.qvi_raw_recd = (
												SELECT MAX(qvi_raw_recd)
												FROM COISTEPP.DBO.qvi_claims_raw
												WHERE documentnum=claim.documentnum AND dtl_charge_seq_num = claim.dtl_charge_seq_num
											)
					AND dtl_gbas_claim_num =	(
												SELECT MAX(dtl_gbas_claim_num) 
												FROM COISTEPP.DBO.qvi_claims_raw
												WHERE documentnum=claim.documentnum 
														AND dtl_charge_seq_num=claim.dtl_charge_Seq_num
														AND qvi_raw_recd=claim.qvi_raw_recd
											)

					AND 
						(
								(
									claim.grpnum  LIKE 'CSKAR%'
									OR claim.grpnum  LIKE 'CSNOS%'
									OR claim.grpnum  LIKE 'CSPEN%'
								)
								AND claim.initial_dt < '7/1/2008'
						)

					-- oMIT ANYTHING FOUND IN DUPE TABLE
					and #QVIdupetable2.txtclaimlinekey IS NULL





				--second tier member match
				UPDATE mephitic.dbo.tblSourceQVI_FactClaimLine
				SET sysdimmembercoverageid = 'QVI'+CAST(membcovr.trnseq AS VARCHAR)
				FROM COISTEPP.DBO.agg_qvi_membcovr_vision membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.membno = sysdimmemberid
					and sysdimmembercoverageid is null
					AND 

								(
									sysdimgroupid  LIKE 'CSKAR%'
									OR sysdimgroupid  LIKE 'CSNOS%'
									OR sysdimgroupid LIKE 'CSPEN%'
								)



			/**************  Now we will insert the claims which have a duplicate line  **********/


				INSERT INTO mephitic.dbo.tblSourceQVI_FactClaimLine

				SELECT 
					[sysFactClaimId]
					,[txtClaimNumber]
					,[txtFormattedClaimNumber]
					,[intClaimLineNumber]
					,[txtClaimlineKey]
					,[txtOriginalClaimNumber]
					,[sysDimClaimStatusId]
					,[sysDimMemberId]
					,[sysDimMemberCoverageId]
					,[sysFactMemberMonthId]
					,[txtPatientAccountNumber]
					,[sysDimGroupId]
					,[sysDimProviderId]
					,[sysFactAuthorizationId]
					,[sysDimVendorId]
					,[sysDimCalendarIdPaid]
					,[sysDimCalendarIdService]
					,[sysDimCalendarIdReceive]
					,[sysDimCalendarIdCreate]
					,[sysDimCalendarIdServiceEnd]
					,[sysDimCalendarIdClean]
					,[sysDimRevenueId]
					,[sysDimServiceId]
					,[intUnitCount]
					,[sysDimFormId]
					,[sysDimPlaceOfServiceId]
					,[sysDimBillTypeId]
					,[txtDiagnosisName1]
					,[txtDiagnosisName2]
					,[txtDiagnosisName3]
					,[txtModifier1]
					,[txtModifier2]
					,[txtModifier3]
					,[txtDrgCode]
					,[sysDimBenefitId]
					,[sysDimBenefitPlanId]
					,[sysDimBenefitTypeId]
					,[sysDimPMPMCategoryId]
					,[sysDimNetworkId]
					,[sysDimApprovalStatusId]
					,[sysDimDenialId]
					,[intCheckNumber]
					,[sysDimCalendarIdAdmission]
					,[txtAdmissionType]
					,[txtAdmissionSource]
					,[txtDischargeStatus]
					,[sysDimCalendarIdDischarge]
					,[numBilledAmount]
					,[numAllowedAmount]
					,[numPaidAmount]
					,[numWithholdAmount]
					,[numDeductibleAmount]
					,[numCopayAmount]
					,[numCoinsuranceAmount]
					,[numCOBAmount]
					,[numNonCoveredAmount]
					,[numCheckAmount]
					,[numAdjudicatedAmount]
					,[numRefundAmount]
					,[numInterestAmount]
					,[sysDimSourceId]
					,[sysDimSourceIdActual]
					,[sysDimCalendarIdDelete]
					,[sysDimCalendarIdEnabled]
					,[sysDimCalendarIdLastUpdate]
					,[sysDimClaimSourceID]	--2010-09-09 - added... QVI claim Source is uknown (JRH)
				 FROM
					#QVIdupetable2
				WHERE 
					-- only choose the #1 in the sequence as defined in partioning schema - To avoid dupes
					seq = 1
				
				--remove any claims that have been identified by QVI as having been "deleted", build 1.14.0
				--20100826 jrh
				--2011-02-25 (jrh): modified to remove all open and pended QVI claims... QVI no longer processes calism for this... these woudl ahve all been deleted 
				/*1 second to run*/ 
				DELETE FROM mephitic.dbo.tblSourceQVI_FactClaimLine
				where 
				--txtClaimNumber in
				--(
				--	select Claimnumber
				--	from mephitic.dbo.tblQVIDeletedClaims
				--)
				--and 
				sysDimClaimStatusId in	--only remove claims that are shown as being open... (a little a safety net)
				(
					'A'	--open
					,'P'	--pended
				)
				and txtClaimNumber not like 'tpsc%'	--no tpsc claims!
				

				DROP TABLE #QVIclaimtable1, #QVIdupetable2

			/*end claimdetail load*/


			end
		END

*/

	--2012-01-25(jrh): final qnxt db being received shortly. preparing to turn off this import and make the source load static
	--2012-01-30 (jrh): final has been received
	IF @src = 'QNX'
		BEGIN 
			PRINT 'Currently this step is skipped unless there is reason to reload this table'
		END
/*
		BEGIN

			/*********************QNXT Claims Load***************************/
			/************Claims with dos past 7/1 will automatically tie to qnxt records **************/

		/*Find claims with multiple check numbers */	--2010-12-15 (jrh)
		--find claims that have multiple check numbers (qnxt only)
		select distinct
			payvoucher.claimid as claimid
			,paycheck.checknbr as checknbr
		INTO #dupChecksQnxt
		FROM PLANDATA_CLR.DBO.payvoucher payvoucher WITH (NOLOCK)
			left JOIN PLANDATA_CLR.DBO.payment payment WITH (NOLOCK)
				ON payment.paymentid = payvoucher.paymentid
			left JOIN PLANDATA_CLR.DBO.paycheck paycheck WITH (NOLOCK)
				ON paycheck.paymentid = payment.paymentid
		WHERE payment.status <> 'void'
			AND paycheck.checknbr is not null
			and paycheck.checknbr <> ''
			and claimid in
			(
				select payvoucherSUB.claimid
				from PLANDATA_CLR.DBO.payvoucher payvoucherSUB WITH (NOLOCK)
					left JOIN PLANDATA_CLR.DBO.payment paymentSUB WITH (NOLOCK)
						ON paymentSUB.paymentid = payvoucherSUB.paymentid
					left JOIN PLANDATA_CLR.DBO.paycheck paycheckSUB WITH (NOLOCK)
						ON paycheckSUB.paymentid = paymentSUB.paymentid
				where 
					payvoucher.claimid = payvoucherSUB.claimid 
					and paycheckSUB.checknbr is not null
					and paycheckSUB.checknbr <> ''
					and paymentSub.status <> 'void'
				group by payvoucherSUB.claimid
				having count(distinct paycheckSUB.checknbr) > 1
			)
		order by claimid, checknbr

		--contactenate the checknumbers together
		select distinct
			claimid
			,left(CheckNbr,len(CheckNbr)-1) as CheckNbr
		INTO #dupChecksQnxtConcat
		from
		(
			select 
				claimid
				,(
					select convert(varchar,rtrim(sub.CheckNbr)) + ','
					from #dupChecksQnxt sub
					where sub.claimid = dupChecksQnxt.claimid
					order by sub.CheckNbr
					FOR XML PATH('')
				) as CheckNbr
			from #dupChecksQnxt dupChecksQnxt
		) foo


		
		
	TRUNCATE TABLE mephitic.DBO.tblSourceQNXT_FactClaimLine

			--load claims (except for the ones with multiple check numbers)
			INSERT INTO mephitic.DBO.tblSourceQNXT_FactClaimLine

			SELECT DISTINCT
				NULL AS [sysFactClaimId]
				,claim.claimid as [txtClaimNumber]
				,claim.claimid AS [txtFormattedClaimNumber]
				,claimdetail.claimline as [intClaimLineNumber]
				,( RTRIM(claimdetail.claimid) + '_'	+ CAST(claimdetail.claimline AS VARCHAR) ) as [txtclaimeKey]
				--added 4-27-2009 AJS Original Claim ID
				, CASE WHEN claim.orgclaimid  = '' OR claim.orgclaimid IS NULL
						THEN claim.claimid
						ELSE claim.orgclaimid
				  END as [txtOriginalClaimNumber]
				,ISNULL(claim.status,'') as [sysDimClaimStatusId]
				,ISNULL(claim.memid,'') as [sysDimMemberId]
				,CASE
					WHEN claim.enrollid = '' then ''
					else 'QNX'+CAST(claim.enrollid AS VARCHAR)
				 END as [sysDimMemberCoverageId]
--				,ISNULL(claim.enrollid,'') as [sysDimMemberCoverageId]
				,null as [sysFactMemberMonthId]
				,'' as [txtPatientAccountNumber]
				,ISNULL(enrollkeys.eligibleorgid,'') as [sysDimGroupId]
				,ISNULL(claim.provid,'') as [sysDimProviderId]
				,ISNULL(referral.referralid,'') as [sysFactAuthorizationId]
				,ISNULL(affiliation.affiliateid,'') as [sysDimVendorId]
				,ISNULL(CONVERT(VARCHAR(10),claim.paiddate,101),'1/1/1900') as [sysDimCalendarIdPaid]
				,ISNULL(CONVERT(VARCHAR(10),claimdetail.dosfrom,101),'1/1/1900') as [sysDimCalendarIdService]
				,ISNULL(CONVERT(VARCHAR(10),COALESCE(vs_Claim_Receipt_Date.Bolt_Receipt_Date,vs_Claim_Receipt_Date.ClaimAttribute_Receipt_Date,vs_Claim_Receipt_Date.Claim_Clean_Date,'1/1/1900'),101),'1/1/1900') as [sysDimCalendarIdReceive]
				,ISNULL(CONVERT(VARCHAR(10),claimdetail.createdate,101),'1/1/1900') as [sysDimCalendarIdCreate]
				,ISNULL(CONVERT(VARCHAR(10),claimdetail.dosto,101),'1/1/1900') as [sysDimCalendarIdServiceEnd]
				,ISNULL(CONVERT(VARCHAR(10),claim.cleandate,101),'1/1/1900') as [sysDimCalendarIdClean]
				,isnull(claimdetail.revcode,'') as [sysDimRevenueId]
				,ISNULL(claimdetail.servcode,'')AS [sysDimServiceId]
				,ISNULL(claimdetail.servunits,0) as [intUnitCount]
				, CASE WHEN claim.formtype LIKE 'UB%'
					THEN 'U' 
					ELSE 'H'
				  END as [sysDimFormId]
				,ISNULL(claimdetail.location,'') as [sysDimPlaceOfServiceId]
				,CASE
					WHEN claim.formtype LIKE 'UB%'
					THEN '0'+ 
							CAST(Claim.Facilitycode as CHAR(1)) +
							CAST(Claim.Billclasscode as CHAR(1)) +
							CAST(Claim.Frequencycode as CHAR(1))
					ELSE ''
				 END AS [sysDimBillTypeId]
				,CASE
					WHEN claim.formtype LIKE 'UB%'
					THEN ISNULL(ubclaimdiag1.codeid,'')
					ELSE ISNULL(hcfaclaimdiag1.codeid,'')
				 END as [txtDiagnosisName1]
				,CASE
					WHEN claim.formtype LIKE 'UB%'
					THEN ISNULL(ubclaimdiag2.codeid,'')
					ELSE ISNULL(hcfaclaimdiag2.codeid,'')
				 END as [txtDiagnosisName2]
				,CASE
					WHEN claim.formtype LIKE 'UB%'
					THEN ISNULL(ubclaimdiag3.codeid,'')
					ELSE ISNULL(hcfaclaimdiag3.codeid,'')
				 END as [txtDiagnosisName3]
				,ISNULL(claimdetail.modcode,'') as [txtModifier1]
				,ISNULL(claimdetail.modcode2,'') as [txtModifier2]
				,ISNULL(claimdetail.modcode3,'') as [txtModifier3]
				,ISNULL(claim.drg,'') as [txtDrgCode]
				--jrh: 2011-02-16 - updating benefitid to inlcude bpl as benefitid alone can be dupped
				--,ISNULL(claimdetail.benefitid,'') as [sysDimBenefitId]
				,case 
					when ISNULL(rtrim(claimdetail.benefitid),'') <> ''
					 then ISNULL(rtrim(claimdetail.benefitid),'')+'_'+ISNULL(rtrim(claim.planid),'')
					else ''
				end as [sysDimBenefitId]
				,ISNULL(claim.planid,'') as [sysDimBenefitPlanId]
				,CASE 
					WHEN claim.formtype LIKE 'UB%'
						THEN 'HOS'
						ELSE
							CASE
								WHEN benefit.description LIKE '%vision%' THEN 'VIS'
								ELSE
									CASE
										WHEN benefit.description LIKE '%naturo%'
											or benefit.description LIKE 'ACUPUN%'
											OR benefit.description LIKE '%chiro%' 
										THEN 'CHR'
										ELSE 'PRF'
									END
							END
				 END AS [sysDimBenefitTypeId]
				,'' as sysdimpmpmcategoryid --ISNULL(claimcategory.CategoryTwo,'') as [sysDimPMPMCategoryId]
				,CASE 
					WHEN benefit.contractedprovider = 'n'
					THEN 'Out' --Out of network
					ELSE 'In' --In Network
				 END as [sysDimNetworkId]
				,(CASE	WHEN claim.status IN ('DENIED','DENY','WAITDENY')
						THEN 'Denied' -- Denied
						ELSE 'Approved' -- Approved
				  END) as [sysDimApprovalStatusId]
				--THEY CAN HAVE MORE THAN ONE FOR THIS SO LEAVING BLANK
				,'' as [sysDimDenialId]
				,checknumber.checknbr as [txtCheckNumber]
				,ISNULL(CONVERT(VARCHAR(10),claim.admitdate,101),'1/1/1900') as [sysDimCalendarIdAdmission]
				,isnull(claim.admittype,'') as [txtAdmissionType]
				,isnull(claim.admitsource,'') as [txtAdmissionSource]
				,ISNULL(claim.patientstatus,'') as [txtDischargeStatus]
				,ISNULL(CONVERT(VARCHAR(10),claim.dischargedate,101),'1/1/1900') as [sysDimCalendarIdDischarge]
				,ISNULL(claimdetail.claimamt, 0)  as [numBilledAmount]
				,ISNULL(claimdetail.contractpaid, 0) as [numAllowedAmount]

				/* Changed 4-23-2009 - ajs - cchp report build 1.0.1  */
				,ISNULL(claimdetail.amountpaid,0) - ISNULL(claimdetail.Ffspoolamt, 0) as [numPaidAmount]
--				,ISNULL(claimdetail.amountpaid,0) as [numPaidAmount]

				,ISNULL(claimdetail.Ffspoolamt, 0) as [numWithholdAmount]
				,ISNULL(claimdetail.Benededuct, 0) as [numDeductibleAmount]
				,CASE
					WHEN ISNULL(claimdetail.Copay, 0) = 0
					THEN ISNULL(claimdetail.Copayperdiemamt,0)
					ELSE ISNULL(claimdetail.Copay, 0)
				 END as [numCopayAmount]
				,ISNULL(claimdetail.Coinsuranceamt, 0) as [numCoinsuranceAmount]

				/* Changed 4-23-2009 - ajs - cchp report build 1.0.1  */
				,ISNULL(claimdetail.extpaidamt, 0)  as [numCOBAmount]
--				,ISNULL(claimdetail.Cobamt, 0)  as [numCOBAmount]

				,ISNULL(claimdetail.Ineligibleamt, 0) as [numNonCoveredAmount]

				/* Added 4-23-2009 - ajs - cchp report build 1.0.1  */
				,ISNULL(claimdetail.amountpaid - claimdetail.ffspoolamt - claimdetail.paydiscount, 0) as [numCheckAmount]
				,ISNULL(claimdetail.amountpaid,0) as [numAdjudicatedAmount]
				,ISNULL(claimdetail.refundamt, 0) as [numRefundAmount]
				--convert to a positive number
				,ISNULL(-1*claimdetail.paydiscount, 0) AS [NumInterestAmount]
				,'QNX' AS [sysDimSourceId]
				,'QNX' AS [sysDimSourceIdActual]
				,NULL as sysDimCalendarIdDelete
				,NULL AS sysDimCalendarIdEnabled
				,ISNULL(CONVERT(VARCHAR(10),claimdetail.lastupdate,101),'1/1/1900') AS sysDimCalendarIdLastUpdate
				,case
					when claimdetail.createdate >= '12/1/2009' AND len(rtrim(claim.reason)) = 12	--post adaptis (trizetto)
						then 'Scanned'
					when claimdetail.createdate < '12/1/2009' AND DCN_attribute.thevalue is not null	--adaptis
						then 'Scanned'
					when claim.claimid like '%E%'
						then 'Electronic'
					else 'Paper'
				end as sysDimClaimSourceID
			FROM
				PLANDATA_CLR.DBO.claim claim WITH (NOLOCK)
				LEFT OUTER JOIN PLANDATA_CLR.DBO.claimdetail claimdetail WITH (NOLOCK)
					ON claim.claimid = claimdetail.claimid
						--LEFT OUTER JOIN PLANDATA_CLR.DBO.referral referral WITH (NOLOCK)
						--	ON claimdetail.referralid = referral.referralid
				/* This replaced the above for build 1.7.0  AJS  */
				LEFT OUTER JOIN PLANDATA_CLR.DBO.referral referral WITH (NOLOCK)
					ON claimdetail.referralid = referral.authorizationid


				LEFT OUTER JOIN PLANDATA_CLR.DBO.affiliation affiliation WITH (NOLOCK)
					ON claim.affiliationid = affiliation.affiliationid
				LEFT OUTER JOIN PLANDATA_BOLT_CLR.DBO.aux_subject aux_subject WITH (NOLOCK)
					ON claim.claimid = aux_subject.aux_subject_id_txt 
					AND aux_subject.aux_subject_nm = 'CLAIM'
				LEFT OUTER JOIN PLANDATA_BOLT_CLR.DBO.aux_subject_attribute aux_subject_attribute WITH (NOLOCK)
					ON aux_subject_attribute.aux_subject_id = aux_subject.aux_subject_id
					AND aux_subject_attribute.attribute_nm = 'CLAIM.RECEIPT_DATE'
					AND substring(aux_subject_attribute.attribute_value_txt,7,1) = '2'
				LEFT OUTER JOIN 
					(
						SELECT claimid
							, MAX(codeid) as codeid
						FROM PLANDATA_CLR.DBO.claimdiag
						where SEQUENCE = 1
						GROUP BY claimid			
					) UBclaimDiag1 

					ON claimdetail.claimid = UBclaimDiag1.claimid

				LEFT OUTER JOIN 
					(
						SELECT claimid
							, MAX(codeid) as codeid
						FROM PLANDATA_CLR.DBO.claimdiag
						where SEQUENCE = 2
						GROUP BY claimid						
					) UBclaimDiag2 

					ON claimdetail.claimid = UBclaimDiag2.claimid


				LEFT OUTER JOIN 
					(
						SELECT claimid
							, MAX(codeid) as codeid
						FROM PLANDATA_CLR.DBO.claimdiag
						where SEQUENCE = 3
						GROUP BY claimid			
					) UBclaimDiag3 

					ON claimdetail.claimid = UBclaimDiag3.claimid
				LEFT OUTER JOIN PLANDATA_CLR.DBO.claimdiag HCFAclaimDiag1 WITH (NOLOCK)
					ON claimdetail.claimid = HCFAclaimDiag1.claimid
					AND claimdetail.diag1 = HCFAclaimDiag1.sequence
				LEFT OUTER JOIN PLANDATA_CLR.DBO.claimdiag HCFAclaimDiag2 WITH (NOLOCK)
					ON claimdetail.claimid = HCFAclaimDiag2.claimid
					AND claimdetail.diag2 = HCFAclaimDiag2.sequence
				LEFT OUTER JOIN PLANDATA_CLR.DBO.claimdiag HCFAclaimDiag3 WITH (NOLOCK)
					ON claimdetail.claimid = HCFAclaimDiag3.claimid
					AND claimdetail.diag3 = HCFAclaimDiag3.sequence
				LEFT OUTER JOIN PLANDATA_CLR.DBO.benefit benefit WITH (NOLOCK)
					ON claimdetail.benefitid = benefit.benefitid
				LEFT OUTER JOIN 
					(
						SELECT DISTINCT

							payvoucher.claimid as claimid
							, paycheck.checknbr as checknbr

						FROM PLANDATA_CLR.DBO.payvoucher payvoucher WITH (NOLOCK)
						left JOIN PLANDATA_CLR.DBO.payment payment WITH (NOLOCK)
							ON payment.paymentid = payvoucher.paymentid
						left JOIN PLANDATA_CLR.DBO.paycheck paycheck WITH (NOLOCK)
							ON paycheck.paymentid = payment.paymentid


						WHERE payment.status <> 'void'
							AND paycheck.checknbr is not null
							and paycheck.checknbr <> ''

						) checknumber
					ON	claim.claimid = checknumber.claimid
				LEFT OUTER JOIN PLANDATA_CLR.DBO.enrollkeys enrollkeys WITH (NOLOCK)
					ON claim.enrollid = enrollkeys.enrollid

				LEFT OUTER JOIN  [PlanData_cchpCommon].[dbo].[vs_Claim_Receipt_Date] vs_Claim_Receipt_Date
					ON claim.claimid = vs_Claim_Receipt_Date.claimid
				--added to pull in the DCN number (JRH) to determine scanned claims for pre 12/1/2009 claims (Adaptis)
				LEFT JOIN plandata_Clr.dbo.claimattribute DCN_attribute
					ON claim.claimid = DCN_attribute.claimid
					and attributeid= 'C01078326'	--Original Reference Number (ICN/DCN)    
					and DCN_attribute.effdate <> DCN_attribute.termdate
					and DCN_attribute.thevalue <> ''
				--2010-12-15 (jrh): join to #dupChecksQnxtConcat so we can exclude at this point in time
				LEFT JOIN #dupChecksQnxtConcat
					on claim.claimid = #dupChecksQnxtConcat.claimid
			where
				#dupChecksQnxtConcat.claimid is null
			
			
			
			--load claims with multiple check numbers
			INSERT INTO mephitic.DBO.tblSourceQNXT_FactClaimLine

			SELECT DISTINCT
				NULL AS [sysFactClaimId]
				,claim.claimid as [txtClaimNumber]
				,claim.claimid AS [txtFormattedClaimNumber]
				,claimdetail.claimline as [intClaimLineNumber]
				,( RTRIM(claimdetail.claimid) + '_'	+ CAST(claimdetail.claimline AS VARCHAR) ) as [txtclaimeKey]
				--added 4-27-2009 AJS Original Claim ID
				, CASE WHEN claim.orgclaimid  = '' OR claim.orgclaimid IS NULL
						THEN claim.claimid
						ELSE claim.orgclaimid
				  END as [txtOriginalClaimNumber]
				,ISNULL(claim.status,'') as [sysDimClaimStatusId]
				,ISNULL(claim.memid,'') as [sysDimMemberId]
				,CASE
					WHEN claim.enrollid = '' then ''
					else 'QNX'+CAST(claim.enrollid AS VARCHAR)
				 END as [sysDimMemberCoverageId]
--				,ISNULL(claim.enrollid,'') as [sysDimMemberCoverageId]
				,null as [sysFactMemberMonthId]
				,'' as [txtPatientAccountNumber]
				,ISNULL(enrollkeys.eligibleorgid,'') as [sysDimGroupId]
				,ISNULL(claim.provid,'') as [sysDimProviderId]
				,ISNULL(referral.referralid,'') as [sysFactAuthorizationId]
				,ISNULL(affiliation.affiliateid,'') as [sysDimVendorId]
				,ISNULL(CONVERT(VARCHAR(10),claim.paiddate,101),'1/1/1900') as [sysDimCalendarIdPaid]
				,ISNULL(CONVERT(VARCHAR(10),claimdetail.dosfrom,101),'1/1/1900') as [sysDimCalendarIdService]
				,ISNULL(CONVERT(VARCHAR(10),COALESCE(vs_Claim_Receipt_Date.Bolt_Receipt_Date,vs_Claim_Receipt_Date.ClaimAttribute_Receipt_Date,vs_Claim_Receipt_Date.Claim_Clean_Date,'1/1/1900'),101),'1/1/1900') as [sysDimCalendarIdReceive]
				,ISNULL(CONVERT(VARCHAR(10),claimdetail.createdate,101),'1/1/1900') as [sysDimCalendarIdCreate]
				,ISNULL(CONVERT(VARCHAR(10),claimdetail.dosto,101),'1/1/1900') as [sysDimCalendarIdServiceEnd]
				,ISNULL(CONVERT(VARCHAR(10),claim.cleandate,101),'1/1/1900') as [sysDimCalendarIdClean]
				,isnull(claimdetail.revcode,'') as [sysDimRevenueId]
				,ISNULL(claimdetail.servcode,'')AS [sysDimServiceId]
				,ISNULL(claimdetail.servunits,0) as [intUnitCount]
				, CASE WHEN claim.formtype LIKE 'UB%'
					THEN 'U' 
					ELSE 'H'
				  END as [sysDimFormId]
				,ISNULL(claimdetail.location,'') as [sysDimPlaceOfServiceId]
				,CASE
					WHEN claim.formtype LIKE 'UB%'
					THEN '0'+ 
							CAST(Claim.Facilitycode as CHAR(1)) +
							CAST(Claim.Billclasscode as CHAR(1)) +
							CAST(Claim.Frequencycode as CHAR(1))
					ELSE ''
				 END AS [sysDimBillTypeId]
				,CASE
					WHEN claim.formtype LIKE 'UB%'
					THEN ISNULL(ubclaimdiag1.codeid,'')
					ELSE ISNULL(hcfaclaimdiag1.codeid,'')
				 END as [txtDiagnosisName1]
				,CASE
					WHEN claim.formtype LIKE 'UB%'
					THEN ISNULL(ubclaimdiag2.codeid,'')
					ELSE ISNULL(hcfaclaimdiag2.codeid,'')
				 END as [txtDiagnosisName2]
				,CASE
					WHEN claim.formtype LIKE 'UB%'
					THEN ISNULL(ubclaimdiag3.codeid,'')
					ELSE ISNULL(hcfaclaimdiag3.codeid,'')
				 END as [txtDiagnosisName3]
				,ISNULL(claimdetail.modcode,'') as [txtModifier1]
				,ISNULL(claimdetail.modcode2,'') as [txtModifier2]
				,ISNULL(claimdetail.modcode3,'') as [txtModifier3]
				,ISNULL(claim.drg,'') as [txtDrgCode]
				,ISNULL(claimdetail.benefitid,'') as [sysDimBenefitId]
				,ISNULL(claim.planid,'') as [sysDimBenefitPlanId]
				,CASE 
					WHEN claim.formtype LIKE 'UB%'
						THEN 'HOS'
						ELSE
							CASE
								WHEN benefit.description LIKE '%vision%' THEN 'VIS'
								ELSE
									CASE
										WHEN benefit.description LIKE '%naturo%'
											or benefit.description LIKE 'ACUPUN%'
											OR benefit.description LIKE '%chiro%' 
										THEN 'CHR'
										ELSE 'PRF'
									END
							END
				 END AS [sysDimBenefitTypeId]
				,'' as sysdimpmpmcategoryid --ISNULL(claimcategory.CategoryTwo,'') as [sysDimPMPMCategoryId]
				,CASE 
					WHEN benefit.contractedprovider = 'n'
					THEN 'Out' --Out of network
					ELSE 'In' --In Network
				 END as [sysDimNetworkId]
				,(CASE	WHEN claim.status IN ('DENIED','DENY','WAITDENY')
						THEN 'Denied' -- Denied
						ELSE 'Approved' -- Approved
				  END) as [sysDimApprovalStatusId]
				--THEY CAN HAVE MORE THAN ONE FOR THIS SO LEAVING BLANK
				,'' as [sysDimDenialId]
				,#dupChecksQnxtConcat.checknbr as [txtCheckNumber]
				,ISNULL(CONVERT(VARCHAR(10),claim.admitdate,101),'1/1/1900') as [sysDimCalendarIdAdmission]
				,isnull(claim.admittype,'') as [txtAdmissionType]
				,isnull(claim.admitsource,'') as [txtAdmissionSource]
				,ISNULL(claim.patientstatus,'') as [txtDischargeStatus]
				,ISNULL(CONVERT(VARCHAR(10),claim.dischargedate,101),'1/1/1900') as [sysDimCalendarIdDischarge]
				,ISNULL(claimdetail.claimamt, 0)  as [numBilledAmount]
				,ISNULL(claimdetail.contractpaid, 0) as [numAllowedAmount]

				/* Changed 4-23-2009 - ajs - cchp report build 1.0.1  */
				,ISNULL(claimdetail.amountpaid,0) - ISNULL(claimdetail.Ffspoolamt, 0) as [numPaidAmount]
--				,ISNULL(claimdetail.amountpaid,0) as [numPaidAmount]

				,ISNULL(claimdetail.Ffspoolamt, 0) as [numWithholdAmount]
				,ISNULL(claimdetail.Benededuct, 0) as [numDeductibleAmount]
				,CASE
					WHEN ISNULL(claimdetail.Copay, 0) = 0
					THEN ISNULL(claimdetail.Copayperdiemamt,0)
					ELSE ISNULL(claimdetail.Copay, 0)
				 END as [numCopayAmount]
				,ISNULL(claimdetail.Coinsuranceamt, 0) as [numCoinsuranceAmount]

				/* Changed 4-23-2009 - ajs - cchp report build 1.0.1  */
				,ISNULL(claimdetail.extpaidamt, 0)  as [numCOBAmount]
--				,ISNULL(claimdetail.Cobamt, 0)  as [numCOBAmount]

				,ISNULL(claimdetail.Ineligibleamt, 0) as [numNonCoveredAmount]

				/* Added 4-23-2009 - ajs - cchp report build 1.0.1  */
				,ISNULL(claimdetail.amountpaid - claimdetail.ffspoolamt - claimdetail.paydiscount, 0) as [numCheckAmount]
				,ISNULL(claimdetail.amountpaid,0) as [numAdjudicatedAmount]
				,ISNULL(claimdetail.refundamt, 0) as [numRefundAmount]
				--convert to a positive number
				,ISNULL(-1*claimdetail.paydiscount, 0) AS [NumInterestAmount]
				,'QNX' AS [sysDimSourceId]
				,'QNX' AS [sysDimSourceIdActual]
				,NULL as sysDimCalendarIdDelete
				,NULL AS sysDimCalendarIdEnabled
				,ISNULL(CONVERT(VARCHAR(10),claimdetail.lastupdate,101),'1/1/1900') AS sysDimCalendarIdLastUpdate
				,case
					when claimdetail.createdate >= '12/1/2009' AND len(rtrim(claim.reason)) = 12	--post adaptis (trizetto)
						then 'Scanned'
					when claimdetail.createdate < '12/1/2009' AND DCN_attribute.thevalue is not null	--adaptis
						then 'Scanned'
					when claim.claimid like '%E%'
						then 'Electronic'
					else 'Paper'
				end as sysDimClaimSourceID
			FROM
				PLANDATA_CLR.DBO.claim claim WITH (NOLOCK)
				LEFT OUTER JOIN PLANDATA_CLR.DBO.claimdetail claimdetail WITH (NOLOCK)
					ON claim.claimid = claimdetail.claimid
						--LEFT OUTER JOIN PLANDATA_CLR.DBO.referral referral WITH (NOLOCK)
						--	ON claimdetail.referralid = referral.referralid
				/* This replaced the above for build 1.7.0  AJS  */
				LEFT OUTER JOIN PLANDATA_CLR.DBO.referral referral WITH (NOLOCK)
					ON claimdetail.referralid = referral.authorizationid


				LEFT OUTER JOIN PLANDATA_CLR.DBO.affiliation affiliation WITH (NOLOCK)
					ON claim.affiliationid = affiliation.affiliationid
				LEFT OUTER JOIN PLANDATA_BOLT_CLR.DBO.aux_subject aux_subject WITH (NOLOCK)
					ON claim.claimid = aux_subject.aux_subject_id_txt 
					AND aux_subject.aux_subject_nm = 'CLAIM'
				LEFT OUTER JOIN PLANDATA_BOLT_CLR.DBO.aux_subject_attribute aux_subject_attribute WITH (NOLOCK)
					ON aux_subject_attribute.aux_subject_id = aux_subject.aux_subject_id
					AND aux_subject_attribute.attribute_nm = 'CLAIM.RECEIPT_DATE'
					AND substring(aux_subject_attribute.attribute_value_txt,7,1) = '2'
				LEFT OUTER JOIN 
					(
						SELECT claimid
							, MAX(codeid) as codeid
						FROM PLANDATA_CLR.DBO.claimdiag
						where SEQUENCE = 1
						GROUP BY claimid			
					) UBclaimDiag1 

					ON claimdetail.claimid = UBclaimDiag1.claimid

				LEFT OUTER JOIN 
					(
						SELECT claimid
							, MAX(codeid) as codeid
						FROM PLANDATA_CLR.DBO.claimdiag
						where SEQUENCE = 2
						GROUP BY claimid						
					) UBclaimDiag2 

					ON claimdetail.claimid = UBclaimDiag2.claimid


				LEFT OUTER JOIN 
					(
						SELECT claimid
							, MAX(codeid) as codeid
						FROM PLANDATA_CLR.DBO.claimdiag
						where SEQUENCE = 3
						GROUP BY claimid			
					) UBclaimDiag3 

					ON claimdetail.claimid = UBclaimDiag3.claimid
				LEFT OUTER JOIN PLANDATA_CLR.DBO.claimdiag HCFAclaimDiag1 WITH (NOLOCK)
					ON claimdetail.claimid = HCFAclaimDiag1.claimid
					AND claimdetail.diag1 = HCFAclaimDiag1.sequence
				LEFT OUTER JOIN PLANDATA_CLR.DBO.claimdiag HCFAclaimDiag2 WITH (NOLOCK)
					ON claimdetail.claimid = HCFAclaimDiag2.claimid
					AND claimdetail.diag2 = HCFAclaimDiag2.sequence
				LEFT OUTER JOIN PLANDATA_CLR.DBO.claimdiag HCFAclaimDiag3 WITH (NOLOCK)
					ON claimdetail.claimid = HCFAclaimDiag3.claimid
					AND claimdetail.diag3 = HCFAclaimDiag3.sequence
				LEFT OUTER JOIN PLANDATA_CLR.DBO.benefit benefit WITH (NOLOCK)
					ON claimdetail.benefitid = benefit.benefitid
				--this will cause dups for claims showing more than one check number
				--LEFT OUTER JOIN 
				--	(
				--		SELECT DISTINCT

				--			payvoucher.claimid as claimid
				--			, paycheck.checknbr as checknbr

				--		FROM PLANDATA_CLR.DBO.payvoucher payvoucher WITH (NOLOCK)
				--		left JOIN PLANDATA_CLR.DBO.payment payment WITH (NOLOCK)
				--			ON payment.paymentid = payvoucher.paymentid
				--		left JOIN PLANDATA_CLR.DBO.paycheck paycheck WITH (NOLOCK)
				--			ON paycheck.paymentid = payment.paymentid


				--		WHERE payment.status <> 'void'
				--			AND paycheck.checknbr is not null
				--			and paycheck.checknbr <> ''

				--		) checknumber
				--	ON	claim.claimid = checknumber.claimid
				LEFT OUTER JOIN PLANDATA_CLR.DBO.enrollkeys enrollkeys WITH (NOLOCK)
					ON claim.enrollid = enrollkeys.enrollid

				LEFT OUTER JOIN  [PlanData_cchpCommon].[dbo].[vs_Claim_Receipt_Date] vs_Claim_Receipt_Date
					ON claim.claimid = vs_Claim_Receipt_Date.claimid
				--added to pull in the DCN number (JRH) to determine scanned claims for pre 12/1/2009 claims (Adaptis)
				LEFT JOIN plandata_Clr.dbo.claimattribute DCN_attribute
					ON claim.claimid = DCN_attribute.claimid
					and attributeid= 'C01078326'	--Original Reference Number (ICN/DCN)    
					and DCN_attribute.effdate <> DCN_attribute.termdate
					and DCN_attribute.thevalue <> ''
				--2010-12-15 (jrh): join to #dupChecksQnxtConcat so we can load in the concatented check number
				JOIN #dupChecksQnxtConcat
					on claim.claimid = #dupChecksQnxtConcat.claimid
		
				
				
				
			drop table #dupChecksQnxt
			drop table #dupChecksQnxtConcat
				
			/*Updating claims with DOS prior to 7/1 with old member coverage records*/
			UPDATE  mephitic.DBO.tblSourceQNXT_FactClaimLine
			SET [sysDimMemberCoverageId] = 'COI'+CAST(membcovr.trnseq AS VARCHAR)
			FROM mephitic.dbo.TBLCROSSQNXT_PowerStepp_MembnoToMemId_Crosswalk xc
				join COISTEPP.DBO.membcovr membcovr
					ON MEMBCOVR.MEMBNO = xc.powersteppMembno1
				WHERE sysdimcalendaridservice < '7/1/2008'
					and [sysDimMemberId] = xc.qnxtmemid
					and [sysDimCalendarIdService] between membcovr.effdat and membcovr.expdat

			UPDATE  mephitic.DBO.tblSourceQNXT_FactClaimLine
			SET [sysDimMemberCoverageId] = 'COI'+CAST(membcovr.trnseq AS VARCHAR)
			FROM mephitic.dbo.TBLCROSSQNXT_PowerStepp_MembnoToMemId_Crosswalk xc
				join COISTEPP.DBO.membcovr membcovr
					ON MEMBCOVR.MEMBNO = xc.powersteppMembno2
				WHERE sysdimcalendaridservice < '7/1/2008'
					and [sysDimMemberId] = xc.qnxtmemid
					and [sysDimCalendarIdService] between membcovr.effdat and membcovr.expdat
					AND [sysDimMemberCoverageId] LIKE 'qnxenr%'

			UPDATE  mephitic.DBO.tblSourceQNXT_FactClaimLine
			SET [sysDimMemberCoverageId] = 'COI'+CAST(membcovr.trnseq AS VARCHAR)
			FROM mephitic.dbo.TBLCROSSQNXT_PowerStepp_MembnoToMemId_Crosswalk xc
				join COISTEPP.DBO.membcovr membcovr
					ON MEMBCOVR.MEMBNO = xc.powersteppMembno3
				WHERE sysdimcalendaridservice < '7/1/2008'
					and [sysDimMemberId] = xc.qnxtmemid
					and [sysDimCalendarIdService] between membcovr.effdat and membcovr.expdat
					AND [sysDimMemberCoverageId] LIKE 'qnxenr%'

			UPDATE  mephitic.DBO.tblSourceQNXT_FactClaimLine
			SET [sysDimMemberCoverageId] = 'COI'+CAST(membcovr.trnseq AS VARCHAR)
			FROM mephitic.dbo.TBLCROSSQNXT_PowerStepp_MembnoToMemId_Crosswalk xc
				join COISTEPP.DBO.membcovr membcovr
					ON MEMBCOVR.MEMBNO = xc.qnxtcarriermemid
				WHERE sysdimcalendaridservice < '7/1/2008'
					and [sysDimMemberId] = xc.qnxtmemid
					and [sysDimCalendarIdService] between membcovr.effdat and membcovr.expdat
					AND [sysDimMemberCoverageId] LIKE 'qnxenr%'


			--When discharge date is null, set it to the max(enddate) from the claim record 
			--for inpatient claims, qnxt does not have dischargedate for ub's
			--added build 1.4.0 ajs
			SELECT DISTINCT
				claim.claimid 
				, claim.enddate 
			INTO #inpatientenddate
			FROM PLANDATA_CLR.DBO.claim  claim 
			JOIN PLANDATA_CLR.dbo.claimdetail claimdetail 
				ON claim.claimid = claimdetail.claimid
			WHERE claimdetail.revcode between '0100' and '0219'
				and claim.dischargedate is null
				

			UPDATE  mephitic.DBO.tblSourceQNXT_FactClaimLine
			SET sysDimCalendarIdDischarge = inpatient.enddate
			FROM #inpatientenddate inpatient
			WHERE tblSourceQNXT_FactClaimLine.txtclaimnumber = inpatient.claimid COLLATE SQL_Latin1_General_CP1_CI_AS

			DROP TABLE #inpatientenddate
			
			

			--added 2010-12-07 (jrh): better way to id MA PPO members (removed old way which was based on BenefitPlan which change a lot)
			PRINT '**************FIND all medicare PPO members and update their records with correct group  **********'

					select DISTINCT
						'QNX'+CAST(enrollid AS VARCHAR) AS coverageid
					INTO 
						#tmpMedicarePPOMembers
					from 
						PLANDATA_CLR.DBO.enrollkeys 
					WHERE 
						programid  = 'PGM1000046'	--Medicare PPO                                                


					update mephitic.DBO.tblSourceQNXT_FactClaimLine
					SET [sysDimGroupId] = 'ELG1006191-PPO'
					FROM #tmpMedicarePPOMembers #tmpMedicarePPOMembers
					WHERE [sysDimMemberCoverageId] collate SQL_Latin1_General_Pref_CP1_CI_AS = coverageid


					DROP TABLE 
						#tmpMedicarePPOMembers


			--added 2010-12-07 (jrh): ID MA Essentials HMO members
			PRINT '**************FIND all medicare Essentials HMO members and update their records with correct group  **********'

					select DISTINCT
						'QNX'+CAST(enrollid AS VARCHAR) AS coverageid
					INTO 
						#tmpMedicareHMOMembers
					from 
						PLANDATA_CLR.DBO.enrollkeys 
					WHERE 
						programid  = 'PGM1000047'	--MA Essentials HMO + RX                                                                                   

					update mephitic.DBO.tblSourceQNXT_FactClaimLine
					SET [sysDimGroupId] = 'ELG1006191-HMO'
					FROM #tmpMedicareHMOMembers #tmpMedicareHMOMembers
					WHERE [sysDimMemberCoverageId] collate SQL_Latin1_General_Pref_CP1_CI_AS = coverageid


					DROP TABLE 
						#tmpMedicareHMOMembers


		END

--end qnxt load
*/

--UPDATE tblfactclaimlinestaging
--SET [sysDimPMPMCategoryId] = ISNULL(claimcategory.CategoryTwo,'')
--FROM COISTEPP_REPORTING.dbo.ClaimsResearchCategory claimcategory WITH (NOLOCK)
--WHERE ( [txtClaimNumber] = claimcategory.claimno )





END

