USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLineEditSTAGING]    Script Date: 03/18/2009 10:41:38 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimLineEditSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineEditSTAGING]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--									Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineEditSTAGING] 
AS

TRUNCATE TABLE mephitic.DBO.tblFactClaimLineEDITSTAGING


/*********************PowerStepp Load***************************/
			
	insert into mephitic.DBO.tblFactClaimLineEDITSTAGING
			
	select DISTINCT 
		rtrim(h.claimno) claim
		, h.[lineno] as claimline
		, 1 as editsequence
		, h.holdcd as edit
		, staging.sysdimgroupid as groupid
		,  staging.sysdimmemberid as memberid
		,  staging.sysdimvendorid as vendorid
		,  staging.sysdimproviderid as providerid
		, 'COI' as sourceid 

	from COISTEPP.DBO.claimhld h with(nolock) 
	--LEFT JOIN COISTEPP.DBO.claimlin c 
	--	ON h.claimno = c.claimno AND h.[lineno] = c.[lineno]

	inner join mephitic.dbo.tblfactclaimlinestaging staging
			on staging.txtclaimnumber = H.claimno
			and staging.intclaimlinenumber = H.[lineno]


	WHERE 
		--c.svcdat >= '1/1/2006' 
		--AND 
		--c.statcd NOT IN ('a','o')
		-- and 
		h.holdcd <> '' AND h.holdcd IS NOT NULL
					

/*********************PHTECH Load***************************/

		insert into mephitic.DBO.tblFactClaimLineEDITSTAGING
		
		select DISTINCT 
			claim.claim_ud
			, claim_procedure.claim_procedure_id as claimline
			, 1 as editsequence
			, eob.eob_ud as edit
			, staging.sysdimgroupid as groupid
			,  staging.sysdimmemberid as memberid
			,  staging.sysdimvendorid as vendorid
			,  staging.sysdimproviderid as providerid
			, 'PHT' as sourceid 

		FROM PHTECHFULL.dbo.claim_procedure_eob claim_procedure_eob
		JOIN PHTECHFULL.dbo.claim_procedure claim_procedure
			on claim_procedure_eob.claim_procedure_id = claim_procedure.claim_procedure_id
		JOIN PHTECHFULL.dbo.claim claim
			ON claim_procedure.claim_id = claim.claim_id
		LEFT JOIN PHTECHFULL.dbo.eob eob
			ON claim_procedure_eob.eob_id = eob.eob_id

		inner join mephitic.dbo.tblfactclaimlinestaging staging
				on staging.txtclaimnumber = claim.claim_ud
				and staging.intclaimlinenumber = claim_procedure.claim_procedure_id



		WHERE	
			--omitting anything that would have been processed by Powerstepp
			claim.claim_ud NOT LIKE '01200%' and 
			claim_procedure.from_service_date >= '1/1/2006'

		
/*********************QVI Medical Claims Load***************************/


			insert into mephitic.DBO.tblFactClaimLineEDITSTAGING
			
			select DISTINCT 
				rtrim(h.claimno) claim
				, h.[lineno] as claimline
				, 1 as editsequence
				, h.holdcd as edit
				, staging.sysdimgroupid as groupid
				,  staging.sysdimmemberid as memberid
				,  staging.sysdimvendorid as vendorid
				,  staging.sysdimproviderid as providerid
				, 'QVI' as sourceid 

			from COISTEPP.DBO.QVI_claimhld_RAW h with(nolock) 
			inner join mephitic.dbo.tblfactclaimlinestaging staging
				on staging.txtclaimnumber = h.claimno
				and staging.intclaimlinenumber = h.[lineno]


/*********************QNXT Claims Load***************************/

			insert into mephitic.DBO.tblFactClaimLineEDITSTAGING
			
			select DISTINCT 
				claimedit.claimid claim
				, claimedit.claimline as claimline
				, 1 as editsequence
				, claimedit.ruleid as edit
				, staging.sysdimgroupid as groupid
				, staging.sysdimmemberid as memberid
				, staging.sysdimvendorid as vendorid
				, staging.sysdimproviderid as providerid
				, 'QNX' as sourceid 
		
			FROM
				PLANDATA_CLR.DBO.claimedit claimedit WITH (NOLOCK)
			inner join mephitic.dbo.tblfactclaimlinestaging staging
				on staging.txtclaimnumber COLLATE SQL_Latin1_General_Pref_CP1_CI_AS = claimedit.claimid 
				and staging.intclaimlinenumber  = claimedit.claimline 

			where 
				claimedit.claimline <> 0

			union
			--this will add any claim level hold code to every claim line
			select DISTINCT 
				claim.claimid claim
				, claimdetail.claimline as claimline
				, 1 as editsequence
				, claimedit.ruleid as edit
				, staging.sysdimgroupid as groupid
				,  staging.sysdimmemberid as memberid
				,  staging.sysdimvendorid as vendorid
				,  staging.sysdimproviderid as providerid
				, 'QNX' as sourceid 
		

			FROM
				PLANDATA_CLR.DBO.claimedit claimedit WITH (NOLOCK)
			JOIN 
				PLANDATA_CLR.DBO.claim claim
					on claim.claimid = claimedit.claimid
			JOIN 
				PLANDATA_CLR.DBO.claimdetail claimdetail
					on claim.claimid = claimdetail.claimid

			inner join mephitic.dbo.tblfactclaimlinestaging staging
				on staging.txtclaimnumber COLLATE SQL_Latin1_General_Pref_CP1_CI_AS = claimdetail.claimid 
				and staging.intclaimlinenumber  = claimdetail.claimline 

			where 
				claimedit.claimline = 0



--UPDATE mephitic.DBO.tblFactClaimLineEDITSTAGING
--SET [sysDimGroupId] = cl.sysdimgroupid
-- , [sysDimMemberId] = cl.sysdimmemberid
-- , [sysDimVendorId] = cl.sysdimvendorid
-- , [sysDimProviderId] = cl.sysdimproviderid

--FROM mephitic.DBO.tblFactClaimLineSTAGING cl
--WHERE tblFactClaimLineEDITSTAGING.[FactClaimID] = cl.txtclaimnumber
--	and tblFactClaimLineEDITSTAGING.[ClaimLineNumber] = cl.[intClaimLineNumber]


							






							






















