USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactAuthorizationSTAGING]    Script Date: 03/18/2009 10:07:58 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactAuthorizationSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactAuthorizationSTAGING]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--									Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
--	2012-10-08		James Hanson	Changed referral.actual_admit_date and referral.discharge_date to be NULL as they have been removed from the table. According to orig comments these were never populated anyways
--
-- =============================================
GO
--execute [sp_INSERT_tblFactAuthorizationSTAGING]
CREATE PROCEDURE [dbo].[sp_INSERT_tblFactAuthorizationSTAGING]
	
AS

BEGIN



print 'Inserting Auth Data'

TRUNCATE TABLE [MEPHITIC].[dbo].[tblFactAuthorizationSTAGING]


--  Inserting QNXT Auth Data
/*  Finding total Unit Counts per auth for header level information  */

SELECT 
	referral.referralid,
	sum(isnull(authservice.totalunits,0)) as RequestedUnits,
	sum(isnull(authservice.usedunits,0)) as usedunits,
	sum(isnull(authservice.actualunits,0)) as ApprovedUnits

INTO #tmpUnits


FROM 
			plandata_clr.dbo.referral referral
			LEFT JOIN plandata_clr.dbo.authservice authservice
				on referral.referralid = authservice.referralid
			left JOIN plandata_clr.dbo.authdiag authdiag
				ON authdiag.referralid = referral.referralid
				AND authdiag.sequence = 1
			LEFT JOIN plandata_clr.dbo.enrollkeys enrollkeys
				ON enrollkeys.enrollid = referral.enrollid 

		WHERE 
			referral.referralid <> ''


GROUP BY referral.referralid


--select * from #tmpUnits



	INSERT INTO [MEPHITIC].[dbo].[tblFactAuthorizationSTAGING]

		SELECT DISTINCT

--top 1000
			referral.referralid													AS		[txtReferralNumber],
			referral.authorizationid											AS		[txtAuthorizationNumber],
			referral.memid														AS		[sysDimMemberId],
			CASE
				WHEN referral.enrollid = '' then ''
				else 'QNX'+CAST(referral.enrollid AS VARCHAR)
			END																	AS		[sysDimMemberCoverageId],
			enrollkeys.eligibleorgid											AS		[sysDimGroupId],
			referral.referto													AS		[sysDimProviderIdReferTo],
			referral.referfrom													AS		[sysDimProviderIdReferring],
			CONVERT(VARCHAR(10),referral.effdate,101)							AS		[sysDimCalendarIdEffective],
			CONVERT(VARCHAR(10),referral.termdate,101)							AS		[sysDimCalendarIdExpiration],
			CONVERT(VARCHAR(10),referral.receiptdate,101)						AS		[sysDimCalendarIdReceive],
			CONVERT(VARCHAR(10),referral.nextreviewdate,101)					AS		[sysDimCalendarIdNextReview],
			CONVERT(VARCHAR(10),referral.referraldate,101)						AS		[sysDimCalendarIdReferral],
			CONVERT(VARCHAR(10),referral.admitdate,101)							AS		[sysDimCalendarIdAdmit],
			CONVERT(VARCHAR(10),referral.dischargedate,101)						AS		[sysDimCalendarIdDischarge],
			CONVERT(VARCHAR(10),referral.appealdate,101)						AS		[sysDimCalendarIdAppeal],
			CONVERT(VARCHAR(10),referral.lastupdate,101)						AS		[sysDimCalendarIdLastUpdateAuth],
			CONVERT(VARCHAR(10),referral.createdate,101)						AS		[sysDimCalendarIdCreateAuth],
			ISNULL(referral.createid,'')										AS		[sysDimUserIdCreateAuth],
			ISNULL(Referral.updateid,'')										AS		[sysDimUserIdUpdateAuth],
			ISNULL(referral.appealoutcome,'')									AS		[sysDimAppealOutcomeId],
			ISNULL(referral.status,'')											AS		[sysDimAuthStatusIdReferral],
			ISNULL(referral.authstatus,'')										AS		[sysDimAuthStatusIdAuthorization],
			CASE referral.appeal
				WHEN 'Y'
					THEN 1
				ELSE 0
			END																	AS		[flgIsAppeal],	
			ISNULL(referral.priority,'')										AS		[sysDimAuthorizationPriorityId],
			ISNULL(referral.servicecode,'')										AS		[sysDimAuthorizationTypeId],
			#tmpUnits.RequestedUnits																	AS		[intRequestedUnits],
			#tmpUnits.usedunits																	AS		[intUsedUnits],	
			#tmpUnits.ApprovedUnits																AS		[intApprovedUnits],
			NULL																AS		[sysDimCalendarIdEnabled],
			NULL																AS		[sysDimCalendarIdDisabled],
			'QNX'																AS		[sysDimSourceId],
			1																	AS		[flgAuthorizationValidated]


		FROM 
			plandata_clr.dbo.referral referral
			LEFT JOIN plandata_clr.dbo.authservice authservice
				on referral.referralid = authservice.referralid
			left JOIN plandata_clr.dbo.authdiag authdiag
				ON authdiag.referralid = referral.referralid
				AND authdiag.sequence = 1
			LEFT JOIN plandata_clr.dbo.enrollkeys enrollkeys
				ON enrollkeys.enrollid = referral.enrollid 
			LEFT JOIN #tmpUnits #tmpUnits
				ON #tmpUnits.referralid = referral.referralid

		WHERE 
			referral.referralid <> ''



DROP TABLE #tmpUnits

/*  

	Creating member coverage matching to resemble same logic that claim line uses
	FOR QNXT Data

*/   



			/*Updating Auth with expiration date prior to 7/1 with old member coverage records*/
			UPDATE  mephitic.DBO.[tblFactAuthorizationSTAGING]
			SET [sysDimMemberCoverageId] = 'COI'+CAST(membcovr.trnseq AS VARCHAR)
			FROM mephitic.dbo.TBLCROSSQNXT_PowerStepp_MembnoToMemId_Crosswalk xc
				join COISTEPP.DBO.membcovr membcovr
					ON MEMBCOVR.MEMBNO = xc.powersteppMembno1
				WHERE tblFactAuthorizationSTAGING.sysdimcalendaridexpiration < '7/1/2008'
					and [sysDimMemberId] = xc.qnxtmemid
					and sysdimcalendaridexpiration between membcovr.effdat and membcovr.expdat
					AND sysdimsourceid = 'qnx'

			UPDATE  mephitic.DBO.tblFactAuthorizationSTAGING
			SET [sysDimMemberCoverageId] = 'COI'+CAST(membcovr.trnseq AS VARCHAR)
			FROM mephitic.dbo.TBLCROSSQNXT_PowerStepp_MembnoToMemId_Crosswalk xc
				join COISTEPP.DBO.membcovr membcovr
					ON MEMBCOVR.MEMBNO = xc.powersteppMembno2
				WHERE sysdimcalendaridexpiration < '7/1/2008'
					and [sysDimMemberId] = xc.qnxtmemid
					and sysdimcalendaridexpiration between membcovr.effdat and membcovr.expdat
					AND [sysDimMemberCoverageId] LIKE 'qnxenr%'

			UPDATE  mephitic.DBO.tblFactAuthorizationSTAGING
			SET [sysDimMemberCoverageId] = 'COI'+CAST(membcovr.trnseq AS VARCHAR)
			FROM mephitic.dbo.TBLCROSSQNXT_PowerStepp_MembnoToMemId_Crosswalk xc
				join COISTEPP.DBO.membcovr membcovr
					ON MEMBCOVR.MEMBNO = xc.powersteppMembno3
				WHERE sysdimcalendaridexpiration < '7/1/2008'
					and [sysDimMemberId] = xc.qnxtmemid
					and sysdimcalendaridexpiration between membcovr.effdat and membcovr.expdat
					AND [sysDimMemberCoverageId] LIKE 'qnxenr%'

			UPDATE  mephitic.DBO.tblFactAuthorizationSTAGING
			SET [sysDimMemberCoverageId] = 'COI'+CAST(membcovr.trnseq AS VARCHAR)
			FROM mephitic.dbo.TBLCROSSQNXT_PowerStepp_MembnoToMemId_Crosswalk xc
				join COISTEPP.DBO.membcovr membcovr
					ON MEMBCOVR.MEMBNO = xc.qnxtcarriermemid
				WHERE sysdimcalendaridexpiration < '7/1/2008'
					and [sysDimMemberId] = xc.qnxtmemid
					and sysdimcalendaridexpiration between membcovr.effdat and membcovr.expdat
					AND [sysDimMemberCoverageId] LIKE 'qnxenr%'





-- Inserting PHTECH Authorization Data


SELECT DISTINCT
	referral_id,
	max_visits

INTO 
	#TMP

FROM 
	[PHTechFull].[dbo].[referral_audit] r

WHERE 
	modification_date = 
	(
		SELECT 
			MIN(modification_date) 
		FROM 
			[PHTechFull].[dbo].[referral_audit] r2 
		WHERE 
			r2.referral_id = r.referral_id
	)




INSERT INTO [MEPHITIC].[dbo].[tblFactAuthorizationSTAGING]

	SELECT DISTINCT

--top 1000
		referral.referral_ud											AS		[txtReferralNumber],
		ISNULL(referral.authorization_number,'')						AS		[txtAuthorizationNumber],
		ISNULL(eligibility.member_id,'')								AS		[sysDimMemberId],
		'PHT'+CAST(referral.eligibility_id as varchar)					AS		[sysDimMemberCoverageId],
		CASE 
			WHEN umbrella_ud = 'COIHS' 
				THEN umbrella_ud 
			ELSE carrier.carrier_ud 
		END																AS		[sysDimGroupid],
		ISNULL(provider_referral.provider_id,'')						AS		[sysDimProviderIdReferTo],
		ISNULL(referral.referring_provider_id,'')						AS		[sysDimProviderIdReferring],
		CONVERT(VARCHAR(10),referral.eff_date,101)						AS		[sysDimCalendarIdEffective],
		CONVERT(VARCHAR(10),referral.term_date,101)						AS		[sysDimCalendarIdExpiration],
		CONVERT(VARCHAR(10),referral.submital_date,101)					AS		[sysDimCalendarIdReceive],
		NULL															AS		[sysDimCalendarIdNextReview],		-- NOT SURE WHERE TO FIND THIS
		NULL															AS		[sysDimCalendarIdReferral],			-- USE eff_Date again?
		NULL/*CONVERT(VARCHAR(10),referral.actual_admit_date,101)*/		AS		[sysDimCalendarIdAdmit],			-- actual and estimated admit date always null
		NULL/*CONVERT(VARCHAR(10),referral.discharge_date,101)*/				AS		[sysDimCalendarIdDischarge],		-- This is always null
		NULL															AS		[sysDimCalendarIdAppeal],			-- Not sure where to find this
		CONVERT(VARCHAR(10),referral.last_modified_date,101)			AS		[sysDimCalendarIdLastUpdateAuth],
		CONVERT(VARCHAR(10),referral.date_time,101)						AS		[sysDimCalendarIdCreateAuth],
		ISNULL(referral.user_name,'')									AS		[sysDimUserIdCreateAuth],
		ISNULL(referral.last_modified_by,'')							AS		[sysDimUserIdUpdateAuth],
		''																AS		[sysDimAppealOutcomeId],			-- Not sure where to find this
		ISNULL(referral_status.referral_status_ud,'')					AS		[sysdimAuthorizationStatusIdReferral],
		ISNULL(referral_status.referral_status_ud,'')					AS		[sysdimAuthorizationStatusIdAuthorization],
		NULL															AS		[flgIsAppeal],
		ISNULL(referral_urgency.referral_urgency_ud,'')					AS		[sysDimAuthorizationPriorityId],
		ISNULL(CODEGROUP_COLLECTION.CODEGROUP_COLLECTION_UD,'')			AS		[sysDimAuthorizationTypeId],
		isnull(requested.max_visits,0)																AS		[intRequestedUnits],
		NULL															AS		[intUsedUnits],
		ISNULL(referral.max_visits,0)									AS		[intApprovedUnits], 
		NULL															AS		[sysDimCalendarIdDisabled],
		NULL															AS		[sysDimCalendarIdEnabled],
		'PHT'															AS		[sysDimSourceId],
		1																AS		[flgAuthorizationValidated]

	FROM 
		PHTECHFULL.dbo.referral referral
		LEFT JOIN  PHTECHFULL.dbo.provider_referral provider_referral
			ON referral.referral_id = provider_referral.referral_id
			and provider_referral.last_modified_date = (Select Max(referral1.last_modified_date)		--modified 4/27/2011(dib) to remove duplicate provider referrals
														From PHTECHFULL.dbo.provider_referral referral1
														Where provider_referral.referral_id = referral1.referral_id)
		LEFT JOIN PHTECHFULL.dbo.eligibility eligibility
			ON referral.eligibility_id = eligibility.eligibility_id
		LEFT JOIN PHTECHFULL.dbo.referral_urgency referral_urgency
			ON referral.referral_urgency_id = referral_urgency.referral_urgency_id
		LEFT JOIN PHTECHFULL.dbo.referral_status referral_status
			ON referral.referral_status_id = referral_status.referral_status_id


		LEFT JOIN PHTECHFULL.dbo.CODEGROUP_COLLECTION CODEGROUP_COLLECTION
			ON referral.CODEGROUP_COLLECTION_id = CODEGROUP_COLLECTION.CODEGROUP_COLLECTION_id

		LEFT JOIN #TMP requested
			ON requested.referral_id = referral.referral_id

				LEFT JOIN 
					PHTECHFULL.DBO.benefitplan benefitplan
					on eligibility.benefitplan_id = benefitplan.benefitplan_id
				LEFT JOIN PHTECHFULL.DBO.carrier carrier 
					ON benefitplan.carrier_id = carrier.carrier_id
				LEFT JOIN PHTECHFULL.DBO.umbrella umbrella
					ON umbrella.umbrella_id = carrier.umbrella_id



	where
		--This excludes the case management data from Phtech
		CODEGROUP_COLLECTION.CODEGROUP_COLLECTION_UD <> 'C140'

	--WHERE 
	--	referral.date_time	> '2006-12-31'


DROP TABLE 
	#TMP


/*  

	Creating member coverage matching to resemble same logic that claim line uses
	FOR PHTECH Data

*/   

			select 'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
				,membcovr.effdat
				, membcovr.expdat
				, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
			into #tmpAuthMatch0
			FROM COISTEPP.DBO.membcovr membcovr
			join PHTECHFULL.dbo.eligibility elig on membcovr.membno = elig.eligibility_ud
			WHERE membcovr.expdat <> membcovr.effdat
				and membcovr.expdat >= '1/1/2006'

			--FIRST LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA
			UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
			set sysdimmembercoverageid = powerstepp.trnseq
			FROM
				#tmpAuthMatch0 powerstepp
			WHERE powerstepp.eligibility_id = tblFactAuthorizationSTAGING.sysdimmembercoverageid
				AND tblFactAuthorizationSTAGING.sysdimcalendaridexpiration between powerstepp.effdat and powerstepp.expdat
				and tblFactAuthorizationSTAGING.sysdimcalendaridexpiration < '1/1/2007'
				and tblFactAuthorizationSTAGING.sysdimmembercoverageid LIKE 'PHT%'

			DROP TABLE  #tmpAuthMatch0

	--8704
	--second LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA

			select 
				'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
				, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
				, elig.eligibility_ud
				, membcovr.membno
			INTO #tmpAuthMatch1
			 FROM COISTEPP.DBO.membcovr membcovr
			join PHTECHFULL.dbo.eligibility elig 
				on membcovr.membno = elig.eligibility_ud
				and membcovr.effdat = elig.eff_date
				and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')


			UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
			set sysdimmembercoverageid = powerstepp.trnseq
			FROM
				#tmpAuthMatch1  powerstepp
			WHERE 
				powerstepp.eligibility_id = tblFactAuthorizationSTAGING.sysdimmembercoverageid
					and tblFactAuthorizationSTAGING.sysdimmembercoverageid LIKE 'PHT%'
					and tblFactAuthorizationSTAGING.sysdimmembercoverageid not in (
																						select txtcoveragenumber 
																						from mephitic.dbo.tbldimmembercoveragestaging
																					)

			DROP TABLE #tmpAuthMatch1





	--third LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA
			select 
				'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
				, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
				, elig.eligibility_ud
				, membcovr.membno
			INTO 	#tmpAuthMatch2
			 FROM COISTEPP.DBO.membcovr membcovr
			join PHTECHFULL.dbo.eligibility elig 
				on membcovr.membno = elig.eligibility_ud
	--							and membcovr.effdat = elig.eff_date
				and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')




			UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
			set sysdimmembercoverageid = powerstepp.trnseq
			FROM
			 #tmpAuthMatch2  powerstepp
			WHERE 
				powerstepp.eligibility_id = tblFactAuthorizationSTAGING.sysdimmembercoverageid
					and tblFactAuthorizationSTAGING.sysdimmembercoverageid LIKE 'PHT%'
					and tblFactAuthorizationSTAGING.sysdimmembercoverageid not in (
																						select txtcoveragenumber 
																						from mephitic.dbo.tbldimmembercoveragestaging
																					)


			DROP TABLE #tmpAuthMatch2


	--fourth LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA


			select 
				'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
				, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
				, elig.eligibility_ud
				, membcovr.membno

			INTO #tmpAuthMatch3
			 FROM COISTEPP.DBO.membcovr membcovr
			join PHTECHFULL.dbo.eligibility elig 
				on membcovr.membno = elig.eligibility_ud
				and membcovr.effdat = elig.eff_date
	--							and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')

			UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
			set sysdimmembercoverageid = powerstepp.trnseq
			FROM
				#tmpAuthMatch3 powerstepp
			WHERE 
				powerstepp.eligibility_id = tblFactAuthorizationSTAGING.sysdimmembercoverageid
					and tblFactAuthorizationSTAGING.sysdimmembercoverageid LIKE 'PHT%'
					and tblFactAuthorizationSTAGING.sysdimmembercoverageid not in (
																						select txtcoveragenumber 
																						from mephitic.dbo.tbldimmembercoveragestaging
																					)

			DROP TABLE #tmpAuthMatch3


	--28566
	--FIRST LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA FOR DUALS  

			select 
				'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
				,membcovr.effdat
				, membcovr.expdat
				, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
			INTO 
				#tmpAuthMatch4 
			FROM 
				COISTEPP.DBO.membcovr membcovr
				JOIN COISTEPP.DBO.demograp demograp ON membcovr.membno = demograp.membno
				join PHTECHFULL.dbo.eligibility elig on demograp.altnum = elig.eligibility_ud
			WHERE 
				membcovr.tiercd = 'sngl' AND
				membcovr.expdat <> membcovr.effdat and 
				membcovr.expdat >= '1/1/2006' AND
				demograp.altnum is not null

			UPDATE 
				mephitic.dbo.tblFactAuthorizationSTAGING
			set 
				sysdimmembercoverageid = powerstepp.trnseq
			FROM
				#tmpAuthMatch4 powerstepp
			WHERE 
				powerstepp.eligibility_id = tblFactAuthorizationSTAGING.sysdimmembercoverageid
				AND tblFactAuthorizationSTAGING.[sysDimCalendarIdEffective] between powerstepp.effdat and powerstepp.expdat
				and tblFactAuthorizationSTAGING.[sysDimCalendarIdEffective] < '1/1/2007'
				and tblFactAuthorizationSTAGING.sysdimmembercoverageid LIKE 'PHT%'

			DROP TABLE #tmpAuthMatch4

	--Second LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA FOR DUALS  

			select 
				'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
				,membcovr.effdat
				, membcovr.expdat
				, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
			INTO 
				#tmpAuthMatch5
			FROM 
				COISTEPP.DBO.membcovr membcovr
				JOIN COISTEPP.DBO.demograp demograp ON membcovr.membno = demograp.membno
				join PHTECHFULL.dbo.eligibility elig on demograp.altnum = elig.eligibility_ud
			WHERE 
				membcovr.tiercd = 'sngl' 
				and membcovr.effdat = elig.eff_date
				and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')
				and	membcovr.expdat <> membcovr.effdat and 
					membcovr.expdat >= '1/1/2006' AND
					demograp.altnum is not null


			UPDATE 
				mephitic.dbo.tblFactAuthorizationSTAGING
			set 
				sysdimmembercoverageid = powerstepp.trnseq
			FROM
				#tmpAuthMatch5 powerstepp
			WHERE 
				powerstepp.eligibility_id = tblFactAuthorizationSTAGING.sysdimmembercoverageid
				and tblFactAuthorizationSTAGING.sysdimmembercoverageid LIKE 'PHT%'
				and tblFactAuthorizationSTAGING.sysdimmembercoverageid not in (
																					select txtcoveragenumber 
																					from mephitic.dbo.tbldimmembercoveragestaging
																				)

			drop table #tmpAuthMatch5



--Third LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA FOR DUALS  
-- Need to use temp table for this due to speed of sub query
	select 'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
					,membcovr.effdat
					, membcovr.expdat
					, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
	INTO 
		#tmpMemberMatch1
	FROM 
		COISTEPP.DBO.membcovr membcovr
		JOIN COISTEPP.DBO.demograp demograp ON membcovr.membno = demograp.membno
		join PHTECHFULL.dbo.eligibility elig on demograp.altnum = elig.eligibility_ud
	WHERE 
		membcovr.tiercd = 'sngl' 
	--	and membcovr.effdat = elig.eff_date
		and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')
		and	membcovr.expdat <> membcovr.effdat and 
			membcovr.expdat >= '1/1/2006' AND
			demograp.altnum is not null



	--Third LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA FOR DUALS  
	UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
	set sysdimmembercoverageid = powerstepp.trnseq
	FROM
		#tmpMemberMatch1 powerstepp
	WHERE 
		powerstepp.eligibility_id = tblFactAuthorizationSTAGING.sysdimmembercoverageid
		and tblFactAuthorizationSTAGING.sysdimmembercoverageid LIKE 'PHT%'
		and tblFactAuthorizationSTAGING.sysdimmembercoverageid not in (
																			select txtcoveragenumber 
																			from mephitic.dbo.tbldimmembercoveragestaging
																		)


DROP TABLE #tmpMemberMatch1




	--Fourth LEVEL MEMBER COVERAGE MATCH BACK TO COISTEPP DATA FOR DUALS  

			select 'COI'+CAST(membcovr.trnseq AS VARCHAR) as trnseq
				,membcovr.effdat
				, membcovr.expdat
				, 'PHT'+CAST(elig.eligibility_id AS VARCHAR) AS eligibility_id
			INTO #tmpAuthMatch6
			FROM COISTEPP.DBO.membcovr membcovr
			JOIN COISTEPP.DBO.demograp demograp ON membcovr.membno = demograp.membno
			join PHTECHFULL.dbo.eligibility elig on demograp.altnum = elig.eligibility_ud
			WHERE membcovr.tiercd = 'sngl' 
				and membcovr.effdat = elig.eff_date
	--							and membcovr.expdat = ISNULL(elig.term_date,'12/31/2006')
				and	membcovr.expdat <> membcovr.effdat and 
					membcovr.expdat >= '1/1/2006' AND
					demograp.altnum is not null


			UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
			set sysdimmembercoverageid = powerstepp.trnseq
			FROM #tmpAuthMatch6 powerstepp
			WHERE 
				powerstepp.eligibility_id = tblFactAuthorizationSTAGING.sysdimmembercoverageid
				and tblFactAuthorizationSTAGING.sysdimmembercoverageid LIKE 'PHT%'
				and tblFactAuthorizationSTAGING.sysdimmembercoverageid not in (
																					select txtcoveragenumber 
																					from mephitic.dbo.tbldimmembercoveragestaging
																				)

			DROP TABLE #tmpAuthMatch6





/* Create a summary table for unit counts per header record level by summing line level detail */

SELECT 
	authline.authno,
	sum(isnull(aprunt,0)) as approvedunits,
	sum(isnull(actunt,0)) as usedunits

INTO 
	#tmpCOIUnits

FROM
	COISTEPP.DBO.authline

GROUP BY 
	authline.authno

CREATE INDEX ix_1 ON #tmpCOIUnits (authno)



/* Coi data load starting at 1/1/2006 and forward  */

INSERT INTO [MEPHITIC].[dbo].[tblFactAuthorizationSTAGING]

		SELECT DISTINCT
			author.authno													AS		[txtReferralNumber],
			author.authno													AS		[txtAuthorizationNumber],
			author.membno													AS		[sysDimMemberId],
			CASE 
				WHEN membcovr.trnseq IS NULL THEN author.member
				ELSE 'COI'+CAST(membcovr.trnseq as varchar) 
			 END															AS		[sysDimMemberCoverageId],
			author.grpnum													AS		[sysDimGroupId],
			author.provto													AS		[sysDimProviderIdReferTo],
			author.provfr													AS		[sysDimProviderIdReferring],
			CONVERT(VARCHAR(10),author.effdat,101)							AS		[sysDimCalendarIdEffective],
			CONVERT(VARCHAR(10),author.expdat,101)							AS		[sysDimCalendarIdExpiration],
			CONVERT(VARCHAR(10),author.athdat,101)							AS		[sysDimCalendarIdReceive],
			null															AS		[sysDimCalendarIdNextReview],
			CONVERT(VARCHAR(10),author.athdat,101)							AS		[sysDimCalendarIdReferral],
			CONVERT(VARCHAR(10),author.admdat,101)							AS		[sysDimCalendarIdAdmit],
			CONVERT(VARCHAR(10),author.disdat,101)							AS		[sysDimCalendarIdDischarge],
			NULL															AS		[sysDimCalendarIdAppeal],
			CONVERT(VARCHAR(10),author.lstchg,101) 							AS		[sysDimCalendarIdLastUpdateAuth],
			CONVERT(VARCHAR(10),author.sysdat,101)							AS		[sysDimCalendarIdCreateAuth],
			COALESCE(createuser.newcode,author.respcd,'')										AS		[sysDimUserIdCreateAuth],
			COALESCE(updateuser.newcode,author.userid,'')										AS		[sysDimUserIdUpdateAuth],
			''																AS		[sysDimAppealOutcomeId],
			ISNULL(author.aprcod,'')										AS		[sysDimAuthStatusIdReferral],
			ISNULL(author.aprcod,'')										AS		[sysDimAuthStatusIdAuthorization],
			NULL															AS		[flgIsAppeal],	
			''																AS		[sysDimAuthorizationPriorityId],
			ISNULL(author.typcod,'')										AS		[sysDimAuthorizationTypeId],
			NULL															AS		[intRequestedUnits], --NOT CURRENTLY AVAILABLE 
			ISNULL(units.usedunits,0)										AS		[intUsedUnits],	
			ISNULL(units.approvedunits,0)									AS		[intApprovedUnits],
			NULL															AS		[sysDimCalendarIdEnabled],
			NULL															AS		[sysDimCalendarIdDisabled],
			'COI'															AS		[sysDimSourceId],
			1																AS		[flgAuthorizationValidated]

		FROM 
			COISTEPP.DBO.author author

		LEFT OUTER JOIN 
			COISTEPP.DBO.membcovr membcovr 
				ON author.member = membcovr.member
				AND author.effdat BETWEEN membcovr.effdat AND membcovr.expdat
				AND membcovr.effdat <> membcovr.expdat
		
		--These joins will crosswalk the old coi users with the new ones, sometime 
		--in 2007 or 2008 user id's were convered from 5 to 6 digits with no auditible way to distinguish between the two

		LEFT OUTER JOIN 
			MEPHITIC.DBO.tblSourceCOI_dimuser createuser
				ON createuser.legacycode = author.respcd

		LEFT OUTER JOIN 
			MEPHITIC.DBO.tblSourceCOI_dimuser updateuser
				ON updateuser.legacycode = author.respcd
	
		LEFT OUTER JOIN 
			#tmpCOIUnits units
				ON units.authno = author.authno



		WHERE 
			author.authno <> ''

DROP TABLE #tmpCOIUnits
/*  Perform the same member conversion steps taken on claims data  */


				--second tier member coverage match
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.member = sysdimmembercoverageid
					AND membcovr.grpnum = sysdimGroupId
					and membcovr.effdat <> membcovr.expdat
					and YEAR(membcovr.expdat) = YEAR(sysDimcalendarIdEffective)



				--third tier member coverage match
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.member = sysdimmembercoverageid
					AND membcovr.grpnum = sysdimGroupId
					and membcovr.effdat <> membcovr.expdat




				--fourth tier member coverage match
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE 
					sysdimmembercoverageid LIKE '%.%'
					and membcovr.membno = sysdimmemberid
					and SYSDIMCALENDARIDEFFECTIVE BETWEEN membcovr.effdat AND membcovr.expdat
					AND membcovr.grpnum = sysdimGroupId
					and membcovr.effdat <> membcovr.expdat




				--fifth tier member coverage match
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.member = sysdimmembercoverageid
					and membcovr.effdat <> membcovr.expdat


				--SIXTH tier member coverage match
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmembercoverageid = 'COI'+CAST(membcovr.trnseq as varchar)
				FROM COISTEPP.DBO.membcovr membcovr
				--only updating rows where there wasn't a match before
				WHERE membcovr.member = sysdimmembercoverageid


				--getting rid of old member records still in sysdimmembercoverageid   
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmembercoverageid = ''
				--only updating rows where there wasn't a match before
				WHERE sysdimmembercoverageid like '%.%'




				--converting old member id's to new ones
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmemberid = qmembno.qnxtmemid
				FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno
				--only updating rows where there wasn't a match before
				WHERE qmembno.powersteppmembno1 = sysdimmemberid

				--converting old member id's to new ones
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmemberid = qmembno2.qnxtmemid
				FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno2
				--only updating rows where there wasn't a match before
				WHERE qmembno2.powersteppmembno2 = sysdimmemberid

				--converting old member id's to new ones
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmemberid = qmembno3.qnxtmemid
				FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno3
				--only updating rows where there wasn't a match before
				WHERE qmembno3.powersteppmembno3 = sysdimmemberid

				--converting old member id's to new ones
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmemberid = qcarriermemid.qnxtcarriermemid
				FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qcarriermemid
				--only updating rows where there wasn't a match before
				WHERE qcarriermemid.qnxtcarriermemid = sysdimmemberid


				--converting old member id's to new ones for COIHS Members
				UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
				SET sysdimmemberid = elig.member_id
				FROM PHTECHFULL.DBO.eligibility elig
				--only updating rows where there wasn't a match before
				WHERE elig.eligibility_ud = sysdimmemberid






PRINT 'Inserting Unknown AuthorizationNumbers'

INSERT  INTO mephitic.DBO.tblFactAuthorizationSTAGING
	SELECT DISTINCT
				sysFactAuthorizationId,
				sysFactAuthorizationId,
				'','','','','','','','','',
				'','','','','','','','','','',
				'','','','',0,0,0,'','','',0
				
	FROM    (	SELECT DISTINCT
					sysFactAuthorizationId
				FROM
					mephitic.dbo.tblFactClaimLineSTAGING WITH (NOLOCK)
				
             ) asdf

    WHERE   sysFactAuthorizationId NOT IN	( SELECT DISTINCT
													txtReferralNumber
											   FROM
													mephitic.dbo.tblFactAuthorizationSTAGING
											)	



--Standardize GroupNumbers
update mephitic.DBO.tblFactAuthorizationSTAGING
SET [sysDimGroupId] = X.TARGETGROUPNUMBER
FROM mephitic.dbo.tblCrossGroupNumber X
WHERE [sysDimGroupId] = X.SOURCEGROUPNUMBER




------converting old member id's to new ones
----UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
----SET [sysDimMemberId] = qmembno.qnxtmemid
----FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno
------only updating rows where there wasn't a match before
----WHERE qmembno.powersteppmembno1 = [sysDimMemberId]


------converting old member id's to new ones
----UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
----SET [sysDimMemberId] = qmembno2.qnxtmemid
----FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno2
------only updating rows where there wasn't a match before
----WHERE qmembno2.powersteppmembno2 = [sysDimMemberId]


------converting old member id's to new ones
----UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
----SET [sysDimMemberId] = qmembno3.qnxtmemid
----FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qmembno3
------only updating rows where there wasn't a match before
----WHERE qmembno3.powersteppmembno3 = [sysDimMemberId]


------converting old member id's to new ones
----UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
----SET [sysDimMemberId] = qcarriermemid.qnxtcarriermemid
----FROM mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk qcarriermemid
------only updating rows where there wasn't a match before
----WHERE qcarriermemid.qnxtcarriermemid = [sysDimMemberId]


------converting old member id's to new ones
----UPDATE mephitic.dbo.tblFactAuthorizationSTAGING
----SET [sysDimMemberId] = PHTECHmembers.member_id
----FROM 
----	(
----		SELECT DISTINCT
----			m.member_id member_id
----			, e.eligibility_ud eligibility_ud
----		from PHTECHFULL.DBO.member m
----		JOIN PHTECHFULL.DBO.eligibility e 
----			ON m.member_id = e.member_id
----	) PHTECHmembers
----WHERE PHTECHmembers.eligibility_ud = [sysDimMemberId]






/*  End tblFactAuthorizationSTAGING  */





PRINT '**************FIND all medicare PPO members and update their records with correct group  **********'

select DISTINCT
	'QNX'+CAST(enrollid AS VARCHAR) AS coverageid
INTO 
	#tmpMedicarePPOMembers
from 
	PLANDATA_CLR.DBO.enrollkeys 
WHERE 
	PLANID = 'BPL100782'


update [MEPHITIC].[dbo].[tblFactAuthorizationSTAGING]
SET [sysDimGroupId] = 'ELG1006191-PPO'
FROM #tmpMedicarePPOMembers #tmpMedicarePPOMembers
WHERE [sysDimMemberCoverageId] collate SQL_Latin1_General_Pref_CP1_CI_AS = coverageid



DROP TABLE 
	#tmpMedicarePPOMembers






END










