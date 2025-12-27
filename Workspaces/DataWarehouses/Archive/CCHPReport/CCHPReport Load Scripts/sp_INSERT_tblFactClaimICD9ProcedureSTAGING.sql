USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimICD9ProcedureSTAGING]    Script Date: 03/18/2009 10:21:58 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimICD9ProcedureSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimICD9ProcedureSTAGING]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--									Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
--	2013-08-26		James Hanson	Replaced refernce to ub92 table with claim_institutional, ub92 is being phased out
--
-- =============================================
GO
--exec [sp_INSERT_tblFactClaimICD9ProcedureSTAGING]
CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimICD9ProcedureSTAGING] 

AS 

TRUNCATE TABLE mephitic.DBO.tblFactClaimICD9ProcedureSTAGING
			
	insert into mephitic.DBO.tblFactClaimICD9ProcedureSTAGING

		SELECT DISTINCT
			claimext.claimno AS [ClaimNumber]
			,1 AS [intProcedureSequence]
			,REPLACE(claimext.prccod1,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claimext.prcdat1,101) AS [datProcedure]
		FROM COISTEPP.DBO.Claimext
		WHERE claimext.prccod1 IS NOT NULL AND 
			 claimext.prccod1 <> ''
			and len(REPLACE(claimext.prccod1,'.','')) < 5


		union

		SELECT DISTINCT
			claimext.claimno AS [ClaimNumber]
			,2 AS [intProcedureSequence]
			,REPLACE(claimext.prccod2,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claimext.prcdat2,101) AS [datProcedure]
		FROM COISTEPP.DBO.Claimext
		WHERE claimext.prccod2 IS NOT NULL AND 
			 claimext.prccod2 <> ''
			and len(REPLACE(claimext.prccod2,'.','')) < 5

		UNION



		SELECT DISTINCT
			claimext.claimno AS [ClaimNumber]
			,3 AS [intProcedureSequence]
			,REPLACE(claimext.prccod3,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claimext.prcdat3,101) AS [datProcedure]
		FROM COISTEPP.DBO.Claimext
		WHERE claimext.prccod3 IS NOT NULL AND 
			 claimext.prccod3 <> ''
			and len(REPLACE(claimext.prccod3,'.','')) < 5


		UNION


		SELECT DISTINCT
			claimext.claimno AS [ClaimNumber]
			,4 AS [intProcedureSequence]
			,REPLACE(claimext.prccod4,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claimext.prcdat4,101) AS [datProcedure]
		FROM COISTEPP.DBO.Claimext
		WHERE claimext.prccod4 IS NOT NULL AND 
			 claimext.prccod4 <> ''
			and len(REPLACE(claimext.prccod4,'.','')) < 5

		UNION

		SELECT DISTINCT
			claimext.claimno AS [ClaimNumber]
			,5 AS [intProcedureSequence]
			,REPLACE(claimext.prccod5,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claimext.prcdat5,101) AS [datProcedure]
		FROM COISTEPP.DBO.Claimext
		WHERE claimext.prccod5 IS NOT NULL AND 
			 claimext.prccod5 <> ''
			and len(REPLACE(claimext.prccod5,'.','')) < 5

		UNION

		SELECT DISTINCT
			claimext.claimno AS [ClaimNumber]
			,6 AS [intProcedureSequence]
			,REPLACE(claimext.prccod6,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claimext.prcdat6,101) AS [datProcedure]
		FROM COISTEPP.DBO.Claimext
		WHERE claimext.prccod6 IS NOT NULL AND 
			 claimext.prccod6 <> ''
			and len(REPLACE(claimext.prccod6,'.','')) < 5


insert into mephitic.DBO.tblFactClaimICD9ProcedureSTAGING

		SELECT DISTINCT
			claim.documentnum AS [ClaimNumber]
			,1 AS [intProcedureSequence]
			,REPLACE(claim.proccd1,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claim.procdt1,101) AS [datProcedure]

		FROM  
		COISTEPP.DBO.qvi_claims_raw claim WITH (NOLOCK)
		WHERE claim.proccd1 IS NOT NULL AND 
			 claim.proccd1 <> ''
		and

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
			and len(REPLACE(claim.proccd1,'.','')) < 5

		union

		SELECT DISTINCT
				claim.documentnum AS [ClaimNumber]
				,2 AS [intProcedureSequence]
				,REPLACE(claim.proccd2,'.','') AS [txtProcedureCode]
				,CONVERT(VARCHAR(10),claim.procdt2,101) AS [datProcedure]
			FROM  
			COISTEPP.DBO.qvi_claims_raw claim WITH (NOLOCK)
			WHERE claim.proccd2 IS NOT NULL AND 
				 claim.proccd2 <> ''
			and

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
			and len(REPLACE(claim.proccd2,'.','')) < 5


		union

			SELECT DISTINCT
					claim.documentnum AS [ClaimNumber]
					,3 AS [intProcedureSequence]
					,REPLACE(claim.proccd3,'.','') AS [txtProcedureCode]
					,CONVERT(VARCHAR(10),claim.procdt3,101) AS [datProcedure]
				FROM  
				COISTEPP.DBO.qvi_claims_raw claim WITH (NOLOCK)
				WHERE claim.proccd3 IS NOT NULL AND 
					 claim.proccd3 <> ''
				and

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
			and len(REPLACE(claim.proccd3,'.','')) < 5


insert into mephitic.DBO.tblFactClaimICD9ProcedureSTAGING

		SELECT DISTINCT
			claim_institutional.claim_institutional_ud AS [ClaimNumber]
			,1 AS [intProcedureSequence]
			,REPLACE(claim_institutional.principal_proc_ud,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claim_institutional.principal_proc_date,101) AS [datProcedure]
		FROM  
		PHTECHFULL.DBO.claim_institutional claim_institutional WITH (NOLOCK)
		WHERE claim_institutional.principal_proc_ud IS NOT NULL AND 
			 claim_institutional.principal_proc_ud <> ''
			and len(REPLACE(claim_institutional.principal_proc_ud,'.','')) < 5


		UNION


		SELECT DISTINCT
		claim_institutional.claim_institutional_ud AS [ClaimNumber]
			,2 AS [intProcedureSequence]
			,REPLACE(claim_institutional.other_a_proc_ud,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claim_institutional.other_a_proc_date,101) AS [datProcedure]
		FROM  
		PHTECHFULL.DBO.claim_institutional claim_institutional WITH (NOLOCK)
		WHERE claim_institutional.other_a_proc_ud IS NOT NULL AND 
			 claim_institutional.other_a_proc_ud <> ''
			and len(REPLACE(claim_institutional.other_a_proc_ud,'.','')) < 5


		UNION


			SELECT DISTINCT
		claim_institutional.claim_institutional_ud AS [ClaimNumber]
			,3 AS [intProcedureSequence]
			,REPLACE(claim_institutional.other_b_proc_ud,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claim_institutional.other_b_proc_date,101) AS [datProcedure]
		FROM  
		PHTECHFULL.DBO.claim_institutional claim_institutional WITH (NOLOCK)
		WHERE claim_institutional.other_b_proc_ud IS NOT NULL AND 
			 claim_institutional.other_b_proc_ud <> ''
			and len(REPLACE(claim_institutional.other_b_proc_ud,'.','')) < 5


		UNION


			SELECT DISTINCT
		claim_institutional.claim_institutional_ud AS [ClaimNumber]
			,4 AS [intProcedureSequence]
			,REPLACE(claim_institutional.other_c_proc_ud,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claim_institutional.other_c_proc_date,101) AS [datProcedure]
		FROM  
		PHTECHFULL.DBO.claim_institutional claim_institutional WITH (NOLOCK)
		WHERE claim_institutional.other_c_proc_ud IS NOT NULL AND 
			 claim_institutional.other_c_proc_ud <> ''
			and len(REPLACE(claim_institutional.other_c_proc_ud,'.','')) < 5


		UNION


			SELECT DISTINCT
		claim_institutional.claim_institutional_ud AS [ClaimNumber]
			,5 AS [intProcedureSequence]
			,REPLACE(claim_institutional.other_d_proc_ud,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claim_institutional.other_d_proc_date,101) AS [datProcedure]
		FROM  
		PHTECHFULL.DBO.claim_institutional claim_institutional WITH (NOLOCK)
		WHERE claim_institutional.other_d_proc_ud IS NOT NULL AND 
			 claim_institutional.other_d_proc_ud <> ''
			and len(REPLACE(claim_institutional.other_d_proc_ud,'.','')) < 5


		UNION


		SELECT DISTINCT
		claim_institutional.claim_institutional_ud AS [ClaimNumber]
			,6 AS [intProcedureSequence]
			,REPLACE(claim_institutional.other_e_proc_ud,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),claim_institutional.other_e_proc_date,101) AS [datProcedure]
		FROM  
		PHTECHFULL.DBO.claim_institutional claim_institutional WITH (NOLOCK)
		WHERE claim_institutional.other_e_proc_ud IS NOT NULL AND 
			 claim_institutional.other_e_proc_ud <> ''
			and len(REPLACE(claim_institutional.other_e_proc_ud,'.','')) < 5




insert into mephitic.DBO.tblFactClaimICD9ProcedureSTAGING

		SELECT DISTINCT
			claimid AS [ClaimNumber]
			,1 AS [intProcedureSequence]
			,REPLACE(pcode,'.','') AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),procdate,101) AS [datProcedure]
		FROM  
			PLANDATA_cLR.DBO.CLAIMPROC
		where 
			proctype = 'primary'
			and len(REPLACE(pcode,'.','') ) < 5


		UNION

		SELECT DISTINCT
			claimid AS [ClaimNumber]
			, ROW_NUMBER() 
				OVER( 
						partition by 
							claimid 
						order by 
							claimid 		
					)+1 AS [intProcedureSequence]

			,REPLACE(pcode ,'.','')AS [txtProcedureCode]
			,CONVERT(VARCHAR(10),procdate,101) AS [datProcedure]
		FROM  
			PLANDATA_cLR.DBO.CLAIMPROC
		where 
			proctype <> 'primary'
			and len(REPLACE(pcode,'.','') ) < 5


/*Removed the following 4-23-2009 - ajs CCHP Report build 1.0.1



----MAKING ALL CODES 4 DIGITS, ADDING LEADING ZEROS TO ALL
--UPDATE mephitic.DBO.tblFactClaimICD9ProcedureSTAGING
--SET txtprocedurecode = '0'+txtprocedurecode
--WHERE len([txtProcedureCode]) = 3
--
--
--UPDATE mephitic.DBO.tblFactClaimICD9ProcedureSTAGING
--SET txtprocedurecode = '00'+txtprocedurecode
--WHERE len([txtProcedureCode]) = 2
--
--
--UPDATE mephitic.DBO.tblFactClaimICD9ProcedureSTAGING
--SET txtprocedurecode = '000'+txtprocedurecode
--WHERE len([txtProcedureCode]) = 1



*/









