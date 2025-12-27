USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimSTAGING]    Script Date: 03/18/2009 10:44:07 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimSTAGING]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--									Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
--	2013-10-24		James Hanson	Changed PHTech to use claim_diagnosis and claim_institutional for dxs
--
-- =============================================
GO
CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimSTAGING] 
AS

--Declaring global variable to restrict claims load
DECLARE @startdate DATETIME
SELECT @startdate = (SELECT MIN(GlobalDateVariable) from CCHPREPORT.dbo.tblSysGlobalDateVariable)


TRUNCATE TABLE mephitic.DBO.tblFactClaimSTAGING


/*********************PowerStepp Load***************************/
			
		insert into mephitic.dbo.tblFactClaimSTAGING
			

			SELECT DISTINCT
				claimlin.claimno as [txtClaimNumber]
				,SUBSTRING(claimlin.claimno, 1, 2) 
					  + SUBSTRING(claimlin.claimno, 3, 1) 
					  + SUBSTRING(claimlin.claimno, 9, 2) 
					  + SUBSTRING(claimlin.claimno, 12, 2) 
					  + SUBSTRING(claimlin.claimno, 6, 2) 
					  + SUBSTRING(claimlin.claimno, 14, 1) 
					  + SUBSTRING(claimlin.claimno, 15, 3) 
					  + SUBSTRING(claimlin.claimno, 18, 1) 
					  + SUBSTRING(claimlin.claimno, 19, 2)  AS [txtFormattedClaimNumber]
				, MIN(convert(varchar(10),claimlin.svcdat,101)) AS sysdimCalendarIdStart
				, MAX(convert(varchar(10),claimlin.enddat,101)) AS sysdimCalendarIdEnd
				,CASE claimlin.formcd
					WHEN 'U' THEN ISNULL(claimext.diagcd1,'')
					ELSE ISNULL(hcfaext.diagn1,'')
				 END AS [txtDiagnosticName1]
				,CASE claimlin.formcd
					WHEN 'U' THEN ISNULL(claimext.diagcd2,'')
					ELSE ISNULL(hcfaext.diagn2,'')
				 END AS [txtDiagnosticName2]
				,CASE claimlin.formcd
					WHEN 'U' THEN ISNULL(claimext.diagcd3,'')
					ELSE ISNULL(hcfaext.diagn3,'')
				 END AS [txtDiagnosticName3]
				,CASE claimlin.formcd
					WHEN 'U' THEN ISNULL(claimext.diagcd4,'')
					ELSE ISNULL(hcfaext.diagn4,'')
				 END AS [txtDiagnosticName4]
				,isnull(claimext.diagcd5,'') AS [txtDiagnosticName5]
				,ISNULL(claimext.diagcd6,'') AS [txtDiagnosticName6]
				,ISNULL(claimext.diagcd7,'') AS [txtDiagnosticName7]
				,ISNULL(claimext.diagcd8,'') AS [txtDiagnosticName8]
				,ISNULL(claimext.diagcd9,'') AS [txtDiagnosticName9]
				,ISNULL(claimext.admcod,'') AS [txtDiagnosticNameAdmit]
		
				FROM  
					COISTEPP.DBO.claimlin claimlin WITH (NOLOCK)
					LEFT OUTER JOIN COISTEPP.DBO.claimext claimext WITH (NOLOCK) 
							ON claimlin.claimno = claimext.claimno
					LEFT OUTER JOIN COISTEPP.DBO.hcfaext  hcfaext WITH (NOLOCK)
							ON claimlin.claimno = hcfaext.claimno

					--INNER JOIN MEPHITIC.DBO.tblFactClaimLineStaging claimlinestaging
					--		ON claimlin.claimno = claimlinestaging.txtclaimnumber
	

			--/*Production Clause*/
				WHERE	
					claimlin.svcdat >= @startdate
					AND 
					claimlin.statcd not in ('a','o')  -- Omitting anything that was left open and converted to QNXT

				GROUP BY 
					claimlin.claimno 
					,SUBSTRING(claimlin.claimno, 1, 2) 
						  + SUBSTRING(claimlin.claimno, 3, 1) 
						  + SUBSTRING(claimlin.claimno, 9, 2) 
						  + SUBSTRING(claimlin.claimno, 12, 2) 
						  + SUBSTRING(claimlin.claimno, 6, 2) 
						  + SUBSTRING(claimlin.claimno, 14, 1) 
						  + SUBSTRING(claimlin.claimno, 15, 3) 
						  + SUBSTRING(claimlin.claimno, 18, 1) 
						  + SUBSTRING(claimlin.claimno, 19, 2)  
					,CASE claimlin.formcd
						WHEN 'U' THEN ISNULL(claimext.diagcd1,'')
						ELSE ISNULL(hcfaext.diagn1,'')
					 END 
					,CASE claimlin.formcd
						WHEN 'U' THEN ISNULL(claimext.diagcd2,'')
						ELSE ISNULL(hcfaext.diagn2,'')
					 END 
					,CASE claimlin.formcd
						WHEN 'U' THEN ISNULL(claimext.diagcd3,'')
						ELSE ISNULL(hcfaext.diagn3,'')
					 END 
					,CASE claimlin.formcd
						WHEN 'U' THEN ISNULL(claimext.diagcd4,'')
						ELSE ISNULL(hcfaext.diagn4,'')
					 END 
					,isnull(claimext.diagcd5,'')
					,ISNULL(claimext.diagcd6,'') 
					,ISNULL(claimext.diagcd7,'') 
					,ISNULL(claimext.diagcd8,'') 
					,ISNULL(claimext.diagcd9,'') 
					,ISNULL(claimext.admcod,'') 
		


/*********************PHTECH Load***************************/
			
			insert into mephitic.dbo.tblFactClaimSTAGING
			
			SELECT DISTINCT
				claim.claim_ud as [txtClaimNumber]
				,claim.claim_ud  AS [txtFormattedClaimNumber]
				,MIN(convert(varchar(10),claim_procedure.from_service_date,101)) AS sysdimCalendarIdStart
				,MAX(convert(varchar(10),claim_procedure.to_service_date,101)) AS sysdimCalendarIdEnd
				,MAX(ISNULL(claim_diagnosis1.diagnosiscode_ud,'')) AS [txtDiagnosticName1]
				,MAX(ISNULL(claim_diagnosis2.diagnosiscode_ud,''))AS [txtDiagnosticName2]
				,MAX(ISNULL(claim_diagnosis3.diagnosiscode_ud,''))AS [txtDiagnosticName3]
				,MAX(ISNULL(claim_diagnosis4.diagnosiscode_ud,''))AS [txtDiagnosticName4]
				,MAX(isnull(claim_diagnosis5.diagnosiscode_ud,'')) AS [txtDiagnosticName5]
				,MAX(ISNULL(claim_diagnosis6.diagnosiscode_ud,'')) AS [txtDiagnosticName6]
				,MAX(ISNULL(claim_diagnosis7.diagnosiscode_ud,''))AS [txtDiagnosticName7]
				,MAX(ISNULL(claim_diagnosis8.diagnosiscode_ud,'')) AS [txtDiagnosticName8]
				,MAX(ISNULL(claim_diagnosis9.diagnosiscode_ud,'')) AS [txtDiagnosticName9]
				,MAX(ISNULL(claim_institutional.admitting_diag_ud,'')) AS [txtDiagnosticNameAdmit]

			FROM PHTECHFULL.DBO.claim claim
			LEFT JOIN PHTECHFULL.dbo.claim_institutional 
				ON claim.claim_id = claim_institutional.claim_id
			LEFT JOIN PHTECHFULL.DBO.claim_procedure claim_procedure
				ON claim_procedure.claim_id = claim.claim_id
			LEFT JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis1
				ON claim.claim_id = claim_diagnosis1.CLAIM_ID
				and claim_diagnosis1.sequence = 1
			LEFT JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis2
				ON claim.claim_id = claim_diagnosis2.CLAIM_ID
				and claim_diagnosis2.sequence = 2	--2010-07-21 (jrh): updated to = 2 (was showing = 3 in error)
			LEFT JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis3
				ON claim.claim_id = claim_diagnosis3.CLAIM_ID
				and claim_diagnosis3.sequence = 3
			LEFT JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis4
				ON claim.claim_id = claim_diagnosis4.CLAIM_ID
				and claim_diagnosis4.sequence = 4
			LEFT JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis5
				ON claim.claim_id = claim_diagnosis5.CLAIM_ID
				and claim_diagnosis5.sequence = 5
			LEFT JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis6
				ON claim.claim_id = claim_diagnosis6.CLAIM_ID
				and claim_diagnosis6.sequence = 6
			LEFT JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis7
				ON claim.claim_id = claim_diagnosis7.CLAIM_ID
				and claim_diagnosis7.sequence = 7
			LEFT JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis8
				ON claim.claim_id = claim_diagnosis8.CLAIM_ID
				and claim_diagnosis8.sequence = 8
			LEFT JOIN PHTECHFULL.DBO.claim_diagnosis claim_diagnosis9
				ON claim.claim_id = claim_diagnosis9.CLAIM_ID
				and claim_diagnosis9.sequence = 9	

			WHERE	
				--omitting anything that would have been processed by Powerstepp
				claim.claim_ud NOT LIKE '01200%' and 
				(
					claim_procedure.check_date >= @startdate
					OR
					claim_procedure.check_date is null
					OR
					claim_procedure.check_date = '1900-01-01'

				)


			GROUP BY 
				claim.claim_ud 
				,claim.claim_ud  
				--,ISNULL(claim_diagnosis1.diagnosiscode_ud,'') 
				--,ISNULL(claim_diagnosis2.diagnosiscode_ud,'')
				--,ISNULL(claim_diagnosis3.diagnosiscode_ud,'')
				--,ISNULL(claim_diagnosis4.diagnosiscode_ud,'')
				--,isnull(ub92_5.other_71_diag_ud,'') 
				--,ISNULL(ub92_5.other_72_diag_ud,'') 
				----no known diags below here, but leaving the code in case there ever are any
				--,ISNULL(ub92_5.other_68_diag_ud,'') 
				--,ISNULL(ub92_5.other_69_diag_ud,'') 
				--,ISNULL(ub92_5.other_70_diag_ud,'') 
				--,ISNULL(ub92_5.admitting_diag_ud,'') 




/*********************QVI Medical Claims Load***************************/


			insert into mephitic.dbo.tblFactClaimSTAGING
			
			SELECT DISTINCT

				claim.documentnum as [txtClaimNumber]
				,claim.documentnum  AS [txtFormattedClaimNumber]
				,MIN(convert(varchar(10),claim.initial_dt,101)) AS sysdimCalendarIdStart
				,MAX(convert(varchar(10),claim.final_dt,101)) AS sysdimCalendarIdEnd
				,MAX(ISNULL(claim.diag1,'')) AS [txtDiagnosticName1]
				,MAX(ISNULL(claim.diag2,''))AS [txtDiagnosticName2]
				,MAX(ISNULL(claim.diag3,''))AS [txtDiagnosticName3]
				,MAX(ISNULL(claim.diag4,''))AS [txtDiagnosticName4]
				,MAX(isnull(claim.diag5,'')) AS [txtDiagnosticName5]
				,MAX(ISNULL(claim.diag6,'')) AS [txtDiagnosticName6]
				,'' AS [txtDiagnosticName7]
				,'' AS [txtDiagnosticName8]
				,'' AS [txtDiagnosticName9]
				,MAX(ISNULL(claim.admit_icd_code,'')) AS [txtDiagnosticNameAdmit]



				FROM  
					COISTEPP.DBO.qvi_claims_raw claim WITH (NOLOCK)
								
					


			/*Production Clause*/
				WHERE
					claim.qvi_raw_recd = (
												SELECT MAX(qvi_raw_recd)
												FROM COISTEPP.DBO.qvi_claims_raw c2
													left join mephitic.DBO.TBLFACTCLAIMLINeSTAGING T2
													ON c2.documentnum = t2.txtclaimnumber
												WHERE c2.documentnum=claim.documentnum AND c2.dtl_charge_seq_num = claim.dtl_charge_seq_num
											)
					AND dtl_gbas_claim_num =	(
												SELECT MAX(dtl_gbas_claim_num) 
												FROM COISTEPP.DBO.qvi_claims_raw c3
													left join mephitic.DBO.TBLFACTCLAIMLINeSTAGING T3
													ON c3.documentnum = t3.txtclaimnumber
												WHERE c3.documentnum=claim.documentnum 
														AND c3.dtl_charge_seq_num=claim.dtl_charge_Seq_num
														AND c3.qvi_raw_recd=claim.qvi_raw_recd
											)

					AND claim.initial_dt >= @startdate


		GROUP BY claim.documentnum 



/*********************QNXT Claims Load***************************/

			insert into mephitic.dbo.tblFactClaimSTAGING
			
			SELECT DISTINCT
				claim.claimid as [txtClaimNumber]
				,claim.claimid  AS [txtFormattedClaimNumber]
				,convert(varchar(10),claim.startdate,101) AS sysdimCalendarIdStart
				,convert(varchar(10),claim.enddate,101) AS sysdimCalendarIdEnd
				,ISNULL(claimdiag1.codeid,'') AS [txtDiagnosticName1]
				,ISNULL(claimdiag2.codeid,'')AS [txtDiagnosticName2]
				,ISNULL(claimdiag3.codeid,'')AS [txtDiagnosticName3]
				,ISNULL(claimdiag4.codeid,'')AS [txtDiagnosticName4]
				,isnull(claimdiag5.codeid,'') AS [txtDiagnosticName5]
				,ISNULL(claimdiag6.codeid,'') AS [txtDiagnosticName6]
				,ISNULL(claimdiag7.codeid,'') AS [txtDiagnosticName7]
				,ISNULL(claimdiag8.codeid,'') AS [txtDiagnosticName8]
				,ISNULL(claimdiag9.codeid,'') AS [txtDiagnosticName9]
				,ISNULL(claimdiagadmit.codeid,'') AS [txtDiagnosticNameAdmit]

			FROM
				PLANDATA_CLR.DBO.claim claim WITH (NOLOCK)
			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where sequence = 1
					group by claimid
				) claimdiag1
				ON claim.claimid = claimdiag1.claimid



			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where sequence = 2
					group by claimid
				) claimdiag2
				ON claim.claimid = claimdiag2.claimid


			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where sequence = 3
					group by claimid
				) claimdiag3
				ON claim.claimid = claimdiag3.claimid



			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where sequence = 4
					group by claimid
				) claimdiag4
				ON claim.claimid = claimdiag4.claimid



			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where sequence = 5
					group by claimid
				) claimdiag5
				ON claim.claimid = claimdiag5.claimid



			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where sequence = 6
					group by claimid
				) claimdiag6
				ON claim.claimid = claimdiag6.claimid



			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where sequence = 7
					group by claimid
				) claimdiag7
				ON claim.claimid = claimdiag7.claimid



			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where sequence = 8
					group by claimid
				) claimdiag8
				ON claim.claimid = claimdiag8.claimid


			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where sequence = 9
					group by claimid
				) claimdiag9
				ON claim.claimid = claimdiag9.claimid


--			LEFT OUTER JOIN PLANDATA_CLR.DBO.claimdiag claimdiag2 
--				ON claim.claimid = claimdiag2.claimid
--				AND claimdiag2.sequence = 2

			LEFT OUTER JOIN 
				(

					SELECT claimid, max(codeid) codeid
					from PLANDATA_CLR.DBO.claimdiag claimdiag1 
					where diagtype = 'ADMIT'
					group by claimid
				) claimdiagadmit
				ON claim.claimid = claimdiagadmit.claimid

			where claim.startdate >= @startdate
		




