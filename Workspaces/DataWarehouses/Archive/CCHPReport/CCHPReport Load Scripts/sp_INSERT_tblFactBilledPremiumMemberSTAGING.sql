
/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactBilledPremiumMemberSTAGING]    Script Date: 10/27/2010 14:04:05 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactBilledPremiumMemberSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactBilledPremiumMemberSTAGING]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactBilledPremiumMemberSTAGING]    Script Date: 10/27/2010 14:04:05 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2010-10-27
-- Description:	Member grain premium fact table staging table insert
--	Date of Change	Name			Description
--	2012-01-31	James Hanson	Added in PremiumTypeCode to link to new dimension
--	2012-03-21	James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--	2012-08-20	James Hanson	Adding in Medicaid CCO Premiums (new source file/table)
--	2014-01-08	James Hanson	Removing all or1sql03 references due to server migration to spf-sv-sqldw01
--
-- =============================================

--execute [sp_INSERT_tblFactBilledPremiumMemberSTAGING] --test
--SELECT * FROM mephitic.DBO.tblFactBilledPremiumMemberSTAGING
CREATE PROCEDURE [dbo].[sp_INSERT_tblFactBilledPremiumMemberSTAGING]
	-- Add the parameters for the stored procedure here
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

/* Truncating mephitic.DBO.tblFactBilledPremiumMemberSTAGING */
	Print 'Truncating mephitic.DBO.tblFactBilledPremiumMemberSTAGING'
	Print getdate()
	
	truncate table mephitic.DBO.tblFactBilledPremiumMemberSTAGING

/*COI - INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING */	
	Print 'Begin COI INSERT into tblFactBilledMemberSTAGING'
	Print getdate()
	
	
	INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	select
		enbmas_Trans_Seq as [txtPremiumNumber]
		,grpnum as sysDimGroupID
		,membno as sysDimMemberID
		,acctno as sysDimMemberCoverageID
		,null as sysDimBenefitPlanID
		,null as sysFactMemberMonthID
		,CAST(SUBSTRING(agg_coi_premas.bill_month,6,2)
			+'/15/'
			+CONVERT(VARCHAR,LEFT(agg_coi_premas.bill_month,4)) as DATETIME) as [sysDimCalendarIDBill]
		,CAST(SUBSTRING(agg_coi_premas.premium_month,6,2)
			+'/15/'
			+CONVERT(VARCHAR,LEFT(agg_coi_premas.premium_month,4)) as DATETIME) [sysDimCalendarIDPremium]
		,'COI' as sysDimPremiumTypeID
		,sum(agg_coi_premas.total_premium_amt) as numMemberPremiumAmount
		,0 as numGovernmentPremiumAmount
		,sum(agg_coi_premas.total_premium_amt)as numPremiumAmount
		,0 as flgValidate	
		,'COI' as [txtDimSourcCode]
	FROM COISTEPP.dbo.agg_coi_premas agg_coi_premas
	WHERE
		agg_coi_premas.premium_month >= '2006/01'
	group by
		enbmas_Trans_Seq
		,grpnum
		,membno
		,acctno
		,CAST(SUBSTRING(agg_coi_premas.bill_month,6,2)
			+'/15/'
			+CONVERT(VARCHAR,LEFT(agg_coi_premas.bill_month,4)) as DATETIME)
		,CAST(SUBSTRING(agg_coi_premas.premium_month,6,2)
			+'/15/'
			+CONVERT(VARCHAR,LEFT(agg_coi_premas.premium_month,4)) as DATETIME)
	
	--update ids
	update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimMemberID = isnull(CASE 
					WHEN memberID1.qnxtmemid is not null 
					THEN memberID1.qnxtmemid
					ELSE 
						CASE
							WHEN memberid2.qnxtmemid IS NOT NULL
							THEN memberid2.qnxtmemid
							ELSE
								CASE
									WHEN memberid3.qnxtmemid IS NOT NULL
									THEN memberid3.qnxtmemid
									ELSE 
										CASE 
											WHEN memberid4.qnxtmemid is not null
											THEN memberid4.qnxtmemid
											--else agg_coi_premas.membno 
											else tblFactBilledPremiumMemberSTAGING.sysDimMemberID
										end
								END
						END
				  END,tblFactBilledPremiumMemberSTAGING.sysDimMemberID) 
		--pull record from dimenstion table first then from source system
		,sysDimMemberCoverageID = coalesce(mc.txtCoverageNumber,'COI'+CAST(membcovr.trnseq AS VARCHAR),'Unknown')
		,sysDimBenefitPlanID = isnull(membcovr.benpkg,'Unknown')
	from mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		--for altnum (non hicn ma membernumber)
		LEFT JOIN COISTEPP.DBO.demograp 
				on tblFactBilledPremiumMemberSTAGING.sysDimMemberID = demograp.membno
		left join COISTEPP.DBO.membcovr
			on tblFactBilledPremiumMemberSTAGING.sysDimMemberID = membcovr.membno
			and tblFactBilledPremiumMemberSTAGING.sysDimGroupID = membcovr.grpnum
			and tblFactBilledPremiumMemberSTAGING.SysDimMemberCoverageID = membcovr.acctno
			and tblFactBilledPremiumMemberSTAGING.[sysDimCalendarIDPremium] between membcovr.effdat and membcovr.expdat
			and membcovr.effdat <> membcovr.expdat
		--secondary coverage identifier (works for powerstepp to Qnxt members)
		left join tblDimMemberCoverage mc
			on mc.txtMemberCardNumber = tblFactBilledPremiumMemberSTAGING.sysDimMemberID
			and sysDimCalendarIDPremium between mc.datEffective and mc.datExpiration
			
		--left to joins to pull most current membernumber from xwalk
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk memberID1
			ON tblFactBilledPremiumMemberSTAGING.sysDimMemberID = memberID1.PowerSTEPPMembno1
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk memberID2
			ON tblFactBilledPremiumMemberSTAGING.sysDimMemberID = memberID2.PowerSTEPPMembno2
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk memberID3
			ON tblFactBilledPremiumMemberSTAGING.sysDimMemberID = memberID3.PowerSTEPPMembno3
		LEFT OUTER JOIN mephitic.dbo.tblcrossQNXT_PowerStepp_MembnoToMemId_Crosswalk memberID4
			ON tblFactBilledPremiumMemberSTAGING.sysDimMemberID = memberID4.QNXTCarriermemid	
	where
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'COI'

	Print 'END COI INSERT into tblFactBilledMemberSTAGING'
	Print getdate()



/*QNX - INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING */	
	Print 'Begin QNXT INSERT into tblFactBilledMemberSTAGING'
	Print getdate()
	
	INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		SELECT DISTINCT
			premiuminvoicesubdetail.invoicesubdetailid as [txtPremiumNumber]
			,isnull(CASE 
						WHEN enrollkeys.programid = 'PGM1000046' THEN 'ELG1006191-PPO'
						WHEN enrollkeys.programid = 'PGM1000047' THEN 'ELG1006191-HMO'
						ELSE enrollkeys.eligibleorgid
			end,'Unknown') as sysDimGroupID
			,isnull(enrollkeys.memid,'Unknown') as sysDimMemberID
			,isnull('QNX'+CAST(enrollkeys.enrollid AS VARCHAR),'Unknown') as sysDimMemberCoverageID
			,isnull(enrollkeys.planid,'Unknown') as sysDimBenefitPlanID
			,null as sysFactMemberMonthID
			,Premiuminvoicesubdetail.BilledStart as [sysDimCalendarIDBill]
			, Premiuminvoicesubdetail.PeriodStart as [sysDimCalendarIDPremium]
			,'QNX' as sysDimPremiumTypeID
			,SUM(Premiuminvoicesubdetail.PremiumAmt) as numMemberPremiumAmount
			,0 as numGovernmentPremiumAmount
			, SUM(Premiuminvoicesubdetail.PremiumAmt) as numpremiumamount
			,0 as flgValidate	
			,'QNX' as [txtDimSourcCode]
		FROM 
			plandata_clr.dbo.premiuminvoicesubdetail premiuminvoicesubdetail
			JOIN plandata_clr.dbo.enrollkeys enrollkeys
				ON premiuminvoicesubdetail.enrollid = enrollkeys.enrollid
				
		WHERE premiuminvoicesubdetail.status <> 'void'
		GROUP BY 
			premiuminvoicesubdetail.invoicesubdetailid
			,isnull(CASE 
						WHEN enrollkeys.programid = 'PGM1000046' THEN 'ELG1006191-PPO'
						WHEN enrollkeys.programid = 'PGM1000047' THEN 'ELG1006191-HMO'
						ELSE enrollkeys.eligibleorgid
			end,'Unknown')
			,enrollkeys.memid
			,'QNX'+CAST(enrollkeys.enrollid AS VARCHAR)
			,enrollkeys.planid
			,Premiuminvoicesubdetail.BilledStart 
			, Premiuminvoicesubdetail.PeriodStart 


	


	Print 'END QNXT INSERT into tblFactBilledMemberSTAGING'
	Print getdate()


/*MMR - INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING */	
	Print 'Begin MMR INSERT into tblFactBilledMemberSTAGING'
	Print getdate()

	INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		select --distinct
			'HCG_MMR_'+rtrim(inpMMR_OUT.HIC) as [txtPremiumNumber]
			,null as sysDimGroupID
			,null as sysDimMemberID
			,inpMMR_OUT.HIC as sysDimMemberCoverageID
			,null as sysDimBenefitPlanID
			,null as sysFactMemberMonthID
			,enr_mo as [sysDimCalendarIDBill]
			,enr_mo as [sysDimCalendarIDPremium]
			,'MMR' as sysDimPremiumTypeID
			,0 as numMemberPremiumAmount
			,coalesce(inpMMR_OUT.final_pmt_ma_tot, 0) + 
				coalesce(inpMMR_OUT.final_pmt_d, 0) as numGovernmentPremiumAmount
			,coalesce(inpMMR_OUT.final_pmt_ma_tot, 0) + 
				coalesce(inpMMR_OUT.final_pmt_d, 0) as numpremiumamount
			,0 as flgValidate	
			,'MMR' as [sysDimSourceID]
	from hcg.dbo.inpMMR_OUT inpMMR_OUT	  
	where
		inpMMR_OUT.enr_mo between '1/1/2006' and '9/30/2011'

--update mmr data in mephitic.DBO.tblFactBilledPremiumMemberSTAGING: set DimMemberID based off of HICN
	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberID = tblDimMember.txtMemberNumber
	from cchpreport.dbo.tblDimMember
	where 
		tbldimMember.txtMedicareHICNNumber = tblFactBilledPremiumMemberSTAGING.sysDimMemberCoverageID
		and sysDimMemberCoverageID <> ''
		and tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'MMR'

--update mmr data in mephitic.DBO.tblFactBilledPremiumMemberSTAGING based off of matching data found in the tblDimMemberCoverage dimension
	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberCoverageID = tblDimMemberCoverage.txtCoverageNumber
		--,sysDimMemberID = tblDimMemberCoverage.txtMemberNumber	--memberid already set...
		,sysDimGroupID = tblDimMemberCoverage.txtGroupNumber
		,sysDimBenefitPlanID = tblDimMemberCoverage.txtDimBenefitPlanCode
	from cchpreport.dbo.tblDimMember
		join cchpreport.dbo.tbldimMemberCoverage
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--Source HICN = Dimension HICN
		tblFactBilledPremiumMemberSTAGING.sysDimMemberCoverageID = tblDimMember.txtMedicareHICNNumber	
		and
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.[sysDimCalendarIDPremium] between tblDimMemberCoverage.datEffective and tblDimMemberCoverage.datExpiration
		and
		tblDimGroup.txtLineofBusinessName = 'Medicare'	--only applies to Medicare
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'MMR'
		

/*
	INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		select distinct
			isnull(tblDimMemberCoverage.txtGroupNumber,'Unknown') as sysDimGroupID
			,isnull(mmr_prem.sysDimMemberID,'Unknown')
			,isnull(tblDimMemberCoverage.txtCoverageNumber,'Unknown') as sysDimMemberCoverageID
			,isnull(tblDimBenefitPlan.txtBenefitPlanCode,'Unknown') as sysDimBenefitPlanID
			,sysFactMemberMonthID
			,[sysDimCalendarIDBill]
			,[sysDimCalendarIDPremium]
			,numMemberPremiumAmount
			,numGovernmentPremiumAmount
			,numpremiumamount
			,flgValidate
			,[txtDimSourcCode]
		from
		(
			SELECT DISTINCT
				'' as sysDimGroupID
				,isnull(case 
					when tblCrossQNXT_PowerSTEPPMemberIds.QnxtMemID is not null
						then tblCrossQNXT_PowerSTEPPMemberIds.QnxtMemID
					when Hicn.memid is not null 
						then Hicn.memid COLLATE Latin1_General_CI_AS
					when enrollkeys.memid is not null
						then enrollkeys.memid COLLATE Latin1_General_CI_AS
					--else inpMMR_OUT.HIC 
					else 'Unknown'
				end,'Unknown') as sysDimMemberID
				,isnull(case 
					when tblCrossQNXT_PowerSTEPPMemberIds.Qnxtcarriermemid is not null
						then tblCrossQNXT_PowerSTEPPMemberIds.Qnxtcarriermemid
					when enrollkeys.carriermemid is not null
						then enrollkeys.carriermemid COLLATE Latin1_General_CI_AS
					--else inpMMR_OUT.HIC 
					else 'Unknown'
				end,'Unknown') as sysDimMemberCoverageID
				,'' as sysCoverageID
				,'' as sysDimBenefitPlanID
				,null as sysFactMemberMonthID
				,convert(datetime,convert(char(4),year(enr_mo)) + '/' + convert(char(2),month(enr_mo)) + '/15')  as [sysDimCalendarIDBill]
				,convert(datetime,convert(char(4),year(enr_mo)) + '/' + convert(char(2),month(enr_mo)) + '/15') as [sysDimCalendarIDPremium]
				,0 as numMemberPremiumAmount
				,coalesce(inpMMR_OUT.final_pmt_ma_tot, 0) + 
					coalesce(inpMMR_OUT.final_pmt_d, 0) as numGovernmentPremiumAmount
				,coalesce(inpMMR_OUT.final_pmt_ma_tot, 0) + 
					coalesce(inpMMR_OUT.final_pmt_d, 0) as numpremiumamount
				,0 as flgValidate	
				,'MMR' as [txtDimSourcCode]
			from hcg.dbo.inpMMR_OUT inpMMR_OUT	  	
				left join mephitic.dbo.tblCrossQNXT_PowerSTEPPMemberIds
					on inpMMR_OUT.HIC = tblCrossQNXT_PowerSTEPPMemberIds.PowerSteppMembno
					and inpMMR_OUT.enr_mo between tblCrossQNXT_PowerSTEPPMemberIds.QNXTeffdate and tblCrossQNXT_PowerSTEPPMemberIds.QNXTtermdate
				LEFT JOIN 
					(

						SELECT distinct
							hicn.memid
							,max(thevalue) as thevalue
							,hicn.effdate as ATTeffdate
							,hicn.termdate as ATTtermdate
							,enrollkeys.effdate as EKeffdate
							,enrollkeys.termdate as EKtermdate
						from [PLANDATA_CLR].DBO.MEMBERATTRIBUTE hicn 
							join [PLANDATA_CLR].DBO.enrollkeys enrollkeys
								on hicn.memid = enrollkeys.memid		
						where 
							attributeid = 'C01100904'
							and thevalue <> ''
							and thevalue is not null
						group by 
							hicn.memid
							,hicn.effdate
							,hicn.termdate
							,enrollkeys.effdate 
							,enrollkeys.termdate
						union
						--picking up hicns as membno from convesion not converted as hicns
						select DISTINCT
							hicn.memid
							,max(thevalue) as thevalue
							,hicn.effdate as ATTeffdate
							,hicn.termdate as ATTtermdate
							,enrollkeys.effdate as EKeffdate
							,enrollkeys.termdate as EKtermdate
						from [PLANDATA_CLR].DBO.memberattribute hicn
							join [PLANDATA_CLR].DBO.enrollkeys enrollkeys
								on hicn.memid = enrollkeys.memid
						where attributeid = 'C01076154' 
							and hicn.memid not in (	select memid 
												from [PLANDATA_CLR].DBO.memberattribute 
												where attributeid = 'C01100904'
											 )
							--format of hicn 9digits folled by a-z
							and hicn.thevalue like '_________[a-z]%'
						group by 
							hicn.memid
							,hicn.effdate
							,hicn.termdate
							,enrollkeys.effdate 
							,enrollkeys.termdate
					) hicn
						on hicn.thevalue = inpMMR_OUT.HIC COLLATE Latin1_General_CI_AS
						and inpMMR_OUT.enr_mo between hicn.ATTeffdate and hicn.ATTtermdate	--attribute is valid for given month
						and inpMMR_OUT.enr_mo between hicn.EKeffdate and hicn.EKtermdate	--has an enrollment record for current month
				LEFT join [PLANDATA_CLR].DBO.enrollkeys 
					on hicn.memid = enrollkeys.memid 
					and inpMMR_OUT.enr_mo between enrollkeys.effdate and enrollkeys.termdate
					and enrollkeys.segtype = 'INT'
			where
				inpMMR_OUT.enr_mo >= '2006-01-01'

) mmr_prem
	left join cchpreport.dbo.tblDimMemberCoverage
		on mmr_prem.sysDimMemberCoverageID = tblDimMemberCoverage.txtmembercardnumber
		and mmr_prem.sysDimMemberID = tblDimMemberCoverage.txtmembernumber
		and mmr_prem.[sysDimCalendarIDPremium] between tblDimMemberCoverage.datEffective and datExpiration
	left join cchpreport.dbo.tblDimBenefitPlan 
		on tblDimMemberCoverage.sysDimBenefitPlanID = tblDimBenefitPlan.sysid
*/
	Print 'END MMR INSERT into tblFactBilledMemberSTAGING'
	Print getdate()


/*PHTech-Medicaid (DHS) - INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING */	
	Print 'Begin PHTech-Medicaid (DHS) INSERT into tblFactBilledMemberSTAGING'
	Print getdate()

	INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		select --distinct
			tblPHT_PremiumExtract.sysid as [txtPremiumNumber]
			,'COIHS' as sysDimGroupID	--all dhs data is for medicaid
			,tblPHT_PremiumExtract.omap_id as sysDimMemberID
			,null as sysDimMemberCoverageID
			,null as sysDimBenefitPlanID
			,null as sysFactMemberMonthID
			,tblPHT_PremiumExtract.cvg_begin_date  as [sysDimCalendarIDBill]
			,tblPHT_PremiumExtract.cvg_begin_date as [sysDimCalendarIDPremium]
			,'DHS-PHY' as sysDimPremiumTypeID
			,0 as numMemberPremiumAmount
			,tblPHT_PremiumExtract.premium as numGovernmentPremiumAmount
			,tblPHT_PremiumExtract.premium as numpremiumamount
			,0 as flgValidate	
			,'DHS' as [sysDimSourceID]
	from [CCHPInputRepository].[dbo].[tblPHT_PremiumExtract]
	where
		tblPHT_PremiumExtract.cvg_begin_date >= '1/1/2006'

	--update membercoverage, memberid, group, benefitplan
	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberCoverageID = tblDimMemberCoverage.txtCoverageNumber
		,sysDimMemberID = tblDimMemberCoverage.txtMemberNumber
		,sysDimGroupID = tblDimMemberCoverage.txtGroupNumber
		,sysDimBenefitPlanID = tblDimMemberCoverage.txtDimBenefitPlanCode
	from cchpreport.dbo.tbldimMemberCoverage
		join cchpreport.dbo.tblDimMember
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--Source HICN = Dimension HICN
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.sysDimMemberID = tbldimMemberCoverage.txtMemberCardNumber
		and
		tblFactBilledPremiumMemberSTAGING.[sysDimCalendarIDPremium] between tblDimMemberCoverage.datEffective and tblDimMemberCoverage.datExpiration
		and
		tblDimGroup.txtLineofBusinessName = 'Medicaid (OHP)'	--only applies to Medicare
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'DHS'

	--set member if no member coverage record is found within date but one if oudn outside dates (don't match member coverage though)
	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberID = tblDimMemberCoverage.txtMemberNumber
	from cchpreport.dbo.tbldimMemberCoverage
		join cchpreport.dbo.tblDimMember
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--Source HICN = Dimension HICN
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.sysDimMemberID = tbldimMemberCoverage.txtMemberCardNumber
		and
		tblDimGroup.txtLineofBusinessName = 'Medicaid (OHP)'	--only applies to Medicare
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'DHS'
		and
		tblFactBilledPremiumMemberSTAGING.sysDimMemberCoverageID is null --hasn't been updated yet
	
	--update sysdimmemberid if not id'd yet. match to phtech eligility data (includes termed data records)
	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberID = eligibility.member_id
	from phtechfull.dbo.eligibility 
		
	where
		--Source HICN = Dimension HICN
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.sysDimMemberID = eligibility.eligibility_ud
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'DHS'
		and
		tblFactBilledPremiumMemberSTAGING.sysDimMemberCoverageID is null --hasn't been updated yet
		and
		ISNUMERIC(sysDimMemberID) = 0
		
	Print 'END PHTech-Medicaid (DHS) INSERT into tblFactBilledMemberSTAGING'
	Print getdate()

/*PHTech-Medicaid MHO (DHS) - INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING */	
	Print 'Begin PHTech-Medicaid MHO (DHS) INSERT into tblFactBilledMemberSTAGING'
	Print getdate()

	INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		select --distinct
			tblPHT_PremiumExtract_MHO.sysid as [txtPremiumNumber]
			,'COIHS' as sysDimGroupID	--all dhs data is for medicaid
			,tblPHT_PremiumExtract_MHO.omap_id as sysDimMemberID
			,null as sysDimMemberCoverageID
			,null as sysDimBenefitPlanID
			,null as sysFactMemberMonthID
			,tblPHT_PremiumExtract_MHO.cvg_begin_date  as [sysDimCalendarIDBill]
			,tblPHT_PremiumExtract_MHO.cvg_begin_date as [sysDimCalendarIDPremium]
			,'DHS-MHO' as sysDimPremiumTypeID
			,0 as numMemberPremiumAmount
			,tblPHT_PremiumExtract_MHO.premium as numGovernmentPremiumAmount
			,tblPHT_PremiumExtract_MHO.premium as numpremiumamount
			,0 as flgValidate	
			,'DHS' as [sysDimSourceID]
	from [CCHPInputRepository].[dbo].[tblPHT_PremiumExtract_MHO]
	where
		tblPHT_PremiumExtract_MHO.cvg_begin_date >= '1/1/2010'

	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberCoverageID = tblDimMemberCoverage.txtCoverageNumber
		,sysDimMemberID = tblDimMemberCoverage.txtMemberNumber
		,sysDimGroupID = tblDimMemberCoverage.txtGroupNumber
		,sysDimBenefitPlanID = tblDimMemberCoverage.txtDimBenefitPlanCode
	from cchpreport.dbo.tbldimMemberCoverage
		join cchpreport.dbo.tblDimMember
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--Source HICN = Dimension HICN
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.sysDimMemberID = tbldimMemberCoverage.txtMemberCardNumber
		and
		tblFactBilledPremiumMemberSTAGING.[sysDimCalendarIDPremium] between tblDimMemberCoverage.datEffective and tblDimMemberCoverage.datExpiration
		and
		tblDimGroup.txtLineofBusinessName = 'Medicaid (OHP)'	--only applies to Medicare
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'DHS'
		and
		sysDimPremiumTypeID = 'DHS-MHO'

	
	--set member if no member coverage record is found within date but one if oudn outside dates (don't match member coverage though)
	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberID = tblDimMemberCoverage.txtMemberNumber
	from cchpreport.dbo.tbldimMemberCoverage
		join cchpreport.dbo.tblDimMember
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--Source HICN = Dimension HICN
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.sysDimMemberID = tbldimMemberCoverage.txtMemberCardNumber
		and
		tblDimGroup.txtLineofBusinessName = 'Medicaid (OHP)'	--only applies to Medicare
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'DHS'
		and
		tblFactBilledPremiumMemberSTAGING.sysDimMemberCoverageID is null --hasn't been updated yet
		and
		sysDimPremiumTypeID = 'DHS-MHO'

	--update sysdimmemberid if not id'd yet. match to phtech eligility data (includes termed data records)
	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberID = eligibility.member_id
	from phtechfull.dbo.eligibility 
		
	where
		--Source HICN = Dimension HICN
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.sysDimMemberID = eligibility.eligibility_ud
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'DHS'
		and
		tblFactBilledPremiumMemberSTAGING.sysDimMemberCoverageID is null --hasn't been updated yet
		and
		sysDimPremiumTypeID = 'DHS-MHO'
		and
		ISNUMERIC(sysDimMemberID) = 0

	Print 'END PHTech-Medicaid (DHS) INSERT into tblFactBilledMemberSTAGING'
	Print getdate()

/*PHTech-Medicaid CCO  - INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING */	
	Print 'Begin PHTech-Medicaid CCO  INSERT into tblFactBilledMemberSTAGING'
	Print getdate()

	INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		select --distinct
			tblPHT_PremiumExtract_CCO.sysid as [txtPremiumNumber]
			,'COIHS' as sysDimGroupID	--all dhs data is for medicaid
			,tblPHT_PremiumExtract_CCO.omap_id as sysDimMemberID
			,null as sysDimMemberCoverageID
			,null as sysDimBenefitPlanID
			,null as sysFactMemberMonthID
			,tblPHT_PremiumExtract_CCO.cvg_begin_date  as [sysDimCalendarIDBill]
			,tblPHT_PremiumExtract_CCO.cvg_begin_date as [sysDimCalendarIDPremium]
			,'DHS-CCO' as sysDimPremiumTypeID
			,0 as numMemberPremiumAmount
			,tblPHT_PremiumExtract_CCO.premium as numGovernmentPremiumAmount
			,tblPHT_PremiumExtract_CCO.premium as numpremiumamount
			,0 as flgValidate	
			,'DHS' as [sysDimSourceID]
	from [CCHPInputRepository].[dbo].[tblPHT_PremiumExtract_CCO]
	--where
		--tblPHT_PremiumExtract_MHO.cvg_begin_date >= '1/1/2010'

	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberCoverageID = tblDimMemberCoverage.txtCoverageNumber
		,sysDimMemberID = tblDimMemberCoverage.txtMemberNumber
		,sysDimGroupID = tblDimMemberCoverage.txtGroupNumber
		,sysDimBenefitPlanID = tblDimMemberCoverage.txtDimBenefitPlanCode
	from cchpreport.dbo.tbldimMemberCoverage
		join cchpreport.dbo.tblDimMember
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--Source HICN = Dimension HICN
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.sysDimMemberID = tbldimMemberCoverage.txtMemberCardNumber
		and
		tblFactBilledPremiumMemberSTAGING.[sysDimCalendarIDPremium] between tblDimMemberCoverage.datEffective and tblDimMemberCoverage.datExpiration
		and
		tblDimGroup.txtLineofBusinessName = 'Medicaid (OHP)'	--only applies to Medicare
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'DHS'
		and
		sysDimPremiumTypeID = 'DHS-CCO'
	
	--set member if no member coverage record is found within date but one if oudn outside dates (don't match member coverage though)
	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberID = tblDimMemberCoverage.txtMemberNumber
	from cchpreport.dbo.tbldimMemberCoverage
		join cchpreport.dbo.tblDimMember
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--Source HICN = Dimension HICN
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.sysDimMemberID = tbldimMemberCoverage.txtMemberCardNumber
		and
		tblDimGroup.txtLineofBusinessName = 'Medicaid (OHP)'	--only applies to Medicare
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'DHS'
		and
		tblFactBilledPremiumMemberSTAGING.sysDimMemberCoverageID is null --hasn't been updated yet
		and
		sysDimPremiumTypeID = 'DHS-CCO'

	--update sysdimmemberid if not id'd yet. match to phtech eligility data (includes termed data records)
	UPDATE mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberID = eligibility.member_id
	from phtechfull.dbo.eligibility 
		
	where
		--Source HICN = Dimension HICN
		--premium date is between the enrollment dates
		tblFactBilledPremiumMemberSTAGING.sysDimMemberID = eligibility.eligibility_ud
		and
		tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'DHS'
		and
		tblFactBilledPremiumMemberSTAGING.sysDimMemberCoverageID is null --hasn't been updated yet
		and
		sysDimPremiumTypeID = 'DHS-CCO'
		and
		ISNUMERIC(sysDimMemberID) = 0
		
	Print 'END PHTech-Medicaid CCO INSERT into tblFactBilledMemberSTAGING'
	Print getdate()
	
/*PHTech-HKC (OPH) - INSERT INTO #temp */	
	Print 'Begin PHTech-HKC (OPH) INSERT into tblFactBilledMemberSTAGING'
	Print getdate()

	select 
		sysid as [txtPremiumNumber]
		,convert(varchar,null) as sysDimGroupID
		,carrier_contract_id+convert(char(2),carrier_MemberCode) as sysDimMemberID
		,convert(varchar,null) as sysDimMemberCoverageID
		,convert(varchar,null) as sysDimBenefitPlanID
		,convert(varchar,null) as sysFactMemberMonthID
		,paid_date as [sysDimCalendarIDBill]
		,period_date as [sysDimCalendarIDPremium]
		,'OPH' as sysDimPremiumTypeID
		,amount_paid as numMemberPremiumAmount
		,0 as numGovernmentPremiumAmount
		,amount_paid as numPremiumAmount
		,0 as flgValidate	
		,'OPH' as sysDimSourceID
		,tblPHT_HKCCLO_PAY.case_id
		,tblPHT_HKCCLO_PAY.enrollee_id
	INTO #temp
	from [CCHPInputRepository].[dbo].[tblPHT_HKCCLO_PAY]

--first pass... based on member number
	UPDATE #temp
		set sysDimMemberCoverageID = tblDimMemberCoverage.txtCoverageNumber
		,sysDimMemberID = tblDimMemberCoverage.txtMemberNumber
		,sysDimGroupID = tblDimMemberCoverage.txtGroupNumber
		,sysDimBenefitPlanID = tblDimMemberCoverage.txtDimBenefitPlanCode
	from cchpreport.dbo.tbldimMemberCoverage
		join cchpreport.dbo.tblDimMember
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--premium date is between the enrollment dates
		#temp.sysDimMemberID = tbldimMemberCoverage.txtMemberCardNumber
		and
		#temp.[sysDimCalendarIDPremium] between tblDimMemberCoverage.datEffective and tblDimMemberCoverage.datExpiration
		and
		tblDimGroup.txtLineofBusinessSubCategoryName = 'Oregon Healthy Kids Connect'
		and
		#temp.sysDimSourceID = 'OPH'
-- select * from #temp where sysdimmemberid like 'HKC%'

--second pass... based on ssn, case id and enrollee id
	UPDATE #temp
		set sysDimMemberCoverageID = tblDimMemberCoverage.txtCoverageNumber
		,sysDimMemberID = tblDimMemberCoverage.txtMemberNumber
		,sysDimGroupID = tblDimMemberCoverage.txtGroupNumber
		,sysDimBenefitPlanID = tblDimMemberCoverage.txtDimBenefitPlanCode
	from [CCHPInputRepository].[dbo].[tbl_PHT_HKCCLO_AUD]
		join cchpreport.dbo.tblDimMember tblDimMember
			on tbl_PHT_HKCCLO_AUD.ssn = replace(tblDimMember.txtSocialSecurityNumber,'-','')	--match on ssn
			and tbl_PHT_HKCCLO_AUD.ssn <> ''	--not blank
			--get most current audit record
			and tbl_PHT_HKCCLO_AUD.File_load_Date =
			(
				select max(t.File_load_Date)
				from [CCHPInputRepository].[dbo].[tbl_PHT_HKCCLO_AUD] t
				where t.case_id = tbl_PHT_HKCCLO_AUD.case_id
				and t.enrollee_id = tbl_PHT_HKCCLO_AUD.enrollee_id
			)
		join cchpreport.dbo.tbldimMemberCoverage tbldimMemberCoverage
			on tblDimMember.sysid = tbldimMemberCoverage.sysDimMemberID	
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--premium date is between the enrollment dates	
		#temp.[sysDimCalendarIDPremium] between tblDimMemberCoverage.datEffective and tblDimMemberCoverage.datExpiration
		--match up case id from #temp to audit table
		and
		#temp.case_id  = tbl_PHT_HKCCLO_AUD.case_id
		and 
		#temp.enrollee_id  = tbl_PHT_HKCCLO_AUD.enrollee_id
		--source, group, etc		
		and
		tblDimGroup.txtLineofBusinessSubCategoryName = 'Oregon Healthy Kids Connect'
		and
		#temp.sysDimSourceID = 'OPH'
		and
		sysDimMemberCoverageID is null	--only pull records not updated previously
		
--(jrh) added third pass on 2/14/2011
--second pass... based on ssn, and first part of member number
	UPDATE #temp
		set sysDimMemberCoverageID = tblDimMemberCoverage.txtCoverageNumber
		,sysDimMemberID = tblDimMemberCoverage.txtMemberNumber
		,sysDimGroupID = tblDimMemberCoverage.txtGroupNumber
		,sysDimBenefitPlanID = tblDimMemberCoverage.txtDimBenefitPlanCode
	from [CCHPInputRepository].[dbo].[tbl_PHT_HKCCLO_AUD]
		join cchpreport.dbo.tblDimMember tblDimMember
			on tbl_PHT_HKCCLO_AUD.ssn = replace(tblDimMember.txtSocialSecurityNumber,'-','')	--match on ssn
			and tbl_PHT_HKCCLO_AUD.ssn <> ''	--not blank
			--get most current audit record
			and tbl_PHT_HKCCLO_AUD.File_load_Date =
			(
				select max(t.File_load_Date)
				from [CCHPInputRepository].[dbo].[tbl_PHT_HKCCLO_AUD] t
				where t.case_id = tbl_PHT_HKCCLO_AUD.case_id
				and t.enrollee_id = tbl_PHT_HKCCLO_AUD.enrollee_id
			)
		join cchpreport.dbo.tbldimMemberCoverage tbldimMemberCoverage
			on tblDimMember.sysid = tbldimMemberCoverage.sysDimMemberID	
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--premium date is between the enrollment dates	
		#temp.[sysDimCalendarIDPremium] between tblDimMemberCoverage.datEffective and tblDimMemberCoverage.datExpiration
		--match up case id from #temp to audit table
		and
		left(#temp.sysDimMemberID,len(rtrim(#temp.sysDimMemberID))-2) = left(tbldimMemberCoverage.txtMemberCardNumber,len(rtrim(tbldimMemberCoverage.txtMemberCardNumber))-2)
		--source, group, etc		
		and
		tblDimGroup.txtLineofBusinessSubCategoryName = 'Oregon Healthy Kids Connect'
		and
		#temp.sysDimSourceID = 'OPH'
		and
		sysDimMemberCoverageID is null	--only pull records not updated previously



	--update just member number if it couldn't find in prior query: based on member cardnumber
	UPDATE #temp 
		set sysDimMemberID = tblDimMember.txtMemberNumber
	from cchpreport.dbo.tbldimMemberCoverage
		join cchpreport.dbo.tblDimMember
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--just trying to find a member number now... 
		#temp.sysDimMemberID = tbldimMemberCoverage.txtMemberCardNumber
		and
		tblDimGroup.txtLineofBusinessSubCategoryName = 'Oregon Healthy Kids Connect'
		and
		#temp.sysdimsourceid = 'OPH'
		and 
		sysDimMemberCoverageID is null	--only pull records not updated previously


--update just member number if it couldn't find in prior query: based on ssn
	UPDATE #temp
		set sysDimMemberID = tblDimMember.txtMemberNumber
	from [CCHPInputRepository].[dbo].[tbl_PHT_HKCCLO_AUD]
		join cchpreport.dbo.tblDimMember tblDimMember
			on tbl_PHT_HKCCLO_AUD.ssn = replace(tblDimMember.txtSocialSecurityNumber,'-','')	--match on ssn
			and tbl_PHT_HKCCLO_AUD.ssn <> ''	--not blank
			--get most current audit record
			and tbl_PHT_HKCCLO_AUD.File_load_Date =
			(
				select max(t.File_load_Date)
				from [CCHPInputRepository].[dbo].[tbl_PHT_HKCCLO_AUD] t
				where t.case_id = tbl_PHT_HKCCLO_AUD.case_id
				and t.enrollee_id = tbl_PHT_HKCCLO_AUD.enrollee_id
			)
		join cchpreport.dbo.tblDimMemberCoverage
			on tbldimMemberCoverage.sysDimMemberID = tblDimMember.sysid
		join cchpreport.dbo.tblDimGroup
			on tbldimMemberCoverage.sysDimGroupID = tblDimGroup.sysid
	where
		--match up case id from #temp to audit table
		#temp.case_id  = tbl_PHT_HKCCLO_AUD.case_id
		and 
		#temp.enrollee_id  = tbl_PHT_HKCCLO_AUD.enrollee_id
		--source, group, etc		
		and
		tblDimGroup.txtLineofBusinessSubCategoryName = 'Oregon Healthy Kids Connect'
		and
		#temp.sysDimSourceID = 'OPH'
		and
		#temp.sysDimMemberID is null	--only pull records not updated previously


	--set group for unknowns
	update #temp
		set sysDimGroupID = 'COHKC'
	where
		sysDimGroupID is null

	
	INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	select
		[txtPremiumNumber]
		,sysDimGroupID
		,sysDimMemberID
		,sysDimMemberCoverageID
		,sysDimBenefitPlanID
		,sysFactMemberMonthID
		,[sysDimCalendarIDBill]
		,[sysDimCalendarIDPremium]
		,[sysDimPremiumTypeID]
		,numMemberPremiumAmount
		,numGovernmentPremiumAmount
		,numPremiumAmount
		,flgValidate	
		,sysDimSourceID
	from #temp

	
	drop table #temp

	Print 'END PHTech-HKC (OPH) INSERT into tblFactBilledMemberSTAGING'
	Print getdate()



/*QVI - INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING */	
	Print 'Begin QVI INSERT into tblFactBilledMemberSTAGING'
	Print getdate()
	
	--only have data at group level... so member and member coverage set to unknown members
	INSERT INTO mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	select 
		' mephitic.tblSourceQVI_GroupPremium' as [txtPremiumNumber]
		,txtGroupNumber as sysDimGroupID
		,null as sysDimMemberID
		,null as sysDimMemberCoverageID
		,null as sysDimBenefitPlanID
		,null as sysFactMemberMonthID
		,BillingDate as [sysDimCalendarIDBill]
		,PremiumDate as [sysDimCalendarIDPremium]
		,'QVI' as sysDimPremiumTypeID
		,PremiumAmount as numMemberPremiumAmount
		,0 as numGovernmentPremiumAmount
		,PremiumAmount as numPremiumAmount
		,0 as flgValidate	
		,'QVI' as [txtDimSourcCode]
	from mephitic.DBO.tblSourceQVI_GroupPremium
	
	Print 'END QVI INSERT into tblFactBilledMemberSTAGING'
	Print getdate()

/*ALL - Standardize Group Numbers (xwalk) */	
	Print 'Begin Group Number Standardization'
	Print getdate()

	--Standardize GroupNumbers
	update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	SET sysDimGroupID = X.TARGETGROUPNUMBER
	FROM mephitic.dbo.tblCrossGroupNumber X
	WHERE sysDimGroupID = X.SOURCEGROUPNUMBER
		
	Print 'End Group Number Standardization'
	Print getdate()

	
/*ALL - Update sysDimMemberCoverageID when one doesn't exist in dimension table*/		

	Print 'Begin ID Cleanup'
	Print getdate()
	
	--set when member coverage record was not found for MMR load
	update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberCoverageID = ''
			,sysDimMemberID = ''
			,sysDimGroupID = 'Unknown'
			,sysDimBenefitPlanID = ''
	where
		sysDimMemberID is null
		and
		[sysDimSourceID] = 'MMR'

	
	
	--set sysDimMemberCoverageID to '' where the coverage record does not exist (qnx only)
	update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberCoverageID = ''
		from cchpreport.dbo.tblDimMemberCOverage (nolock)
		where sysDimMemberCoverageID not in
		(
			select txtCoverageNumber
			from cchpreport.dbo.tblDimMemberCOverage
			where
				tblFactBilledPremiumMemberSTAGING.sysDimMemberCOverageID = tblDimMemberCOverage.txtCoverageNumber
		)
		and tblFactBilledPremiumMemberSTAGING.sysDimSourceiD  =	'Qnx'
		

	--set sysDimMemberCoverageID to '' where the coverage record does not exist (non Qnxt)
	update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberCoverageID = ''
		from cchpreport.dbo.tblDimMemberCOverage (nolock)
		where sysDimMemberCoverageID not in
		(
			select txtCoverageNumber
			from cchpreport.dbo.tblDimMemberCOverage
			where
				tblFactBilledPremiumMemberSTAGING.sysDimMemberCOverageID = tblDimMemberCOverage.txtCoverageNumber
				and
				tblFactBilledPremiumMemberSTAGING.[sysDimCalendarIDPremium] between tblDimMemberCOverage.datEffective and tblDimMemberCOverage.datExpiration
		)
		and tblFactBilledPremiumMemberSTAGING.sysDimSourceiD <>	'Qnx'


/*ALL - Update sysDimMemberID when one doesn't exist in dimension table*/		

	--set sysDimMemberID to '' where the coverage record does not exist
	update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberID = ''
		from mephitic.DBO.tblFactBilledPremiumMemberSTAGING (nolock)
		where sysDimMemberID not in
		(
			select txtmembernumber
			from cchpreport.dbo.tblDimMember
		)

/*ALL - Update sysDimBenefitPlanID when one doesn't exist in dimension table*/		

	--set sysDimMemberID to '' where the coverage record does not exist
	update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimBenefitPlanID = ''
		from mephitic.DBO.tblFactBilledPremiumMemberSTAGING (nolock)
		where sysDimBenefitPlanID not in
		(
			select txtBenefitPlanCode
			from cchpreport.dbo.tblDimBenefitPlan
		)
		
	Print 'End ID Cleanup'
	Print getdate()

--update member id based on data in phtechs system


--set sysDimMemberCoverageID for Qnxt (not date sensitive... coverage number is foreign key)
	update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
		set sysDimMemberCoverageID = isnull(tblDimMemberCoverage.sysid,'')
		from cchpreport.dbo.tblDimMemberCoverage (nolock)
		where 
			tblFactBilledPremiumMemberSTAGING.[sysDimMemberCoverageID] = tblDimMemberCoverage.txtCoverageNumber
			and
			tblFactBilledPremiumMemberSTAGING.sysDimSourceID = 'QNX'

--set sysDimMemberCoverageID (for all non Qnxt sources)
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimMemberCoverageID = isnull(tblDimMemberCoverage.sysid,'')
	from cchpreport.dbo.tblDimMemberCoverage (nolock)
	where 
		tblFactBilledPremiumMemberSTAGING.[sysDimMemberCoverageID] = tblDimMemberCoverage.txtCoverageNumber
		and tblFactBilledPremiumMemberSTAGING.sysDimCalendarIDPremium between tblDimMemberCoverage.dateffective and datexpiration
		and tblFactBilledPremiumMemberSTAGING.sysDimSourceiD <>	'Qnx'
		
		
declare @DimMemberCoverageIDNoValue int
set @DimMemberCoverageIDNoValue = (select sysid from tblDimMemberCoverage where txtCoverageNumber = '')

--set sysDimMemberCoverageID where value is blank
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimMemberCoverageID = @DimMemberCoverageIDNoValue
	from cchpreport.dbo.tblDimMemberCoverage (nolock)
	where 
		tblFactBilledPremiumMemberSTAGING.[sysDimMemberCoverageID] = ''

--set sysDimBenefitPlanID
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimBenefitPlanID = isnull(tblDimBenefitPlan.sysid,'')
	from cchpreport.dbo.tblDimBenefitPlan (nolock)
	where
		tblFactBilledPremiumMemberSTAGING.sysDimBenefitPlanID = tblDimBenefitPlan.txtbenefitplancode

--set sysDimGroupID
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimGroupID = isnull(tblDimGroup.sysid,'')
	from cchpreport.dbo.tblDimGroup with (nolock)
	where tblFactBilledPremiumMemberSTAGING.sysDimGroupID = tblDimGroup.txtGroupNumber
	
--set sysDimMemberID
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
   set [sysDimMemberID] = ISNULL(tbldimMember.sysid,'')
    from cchpreport.dbo.tbldimMember with (nolock)
	where tblFactBilledPremiumMemberSTAGING.[sysDimMemberID] = tbldimMember.txtmembernumber

--change all dates to reflect the 15th of the month
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimCalendarIDBill = convert(datetime,convert(char(4),year(sysDimCalendarIDBill)) + '/' + convert(char(2),month(sysDimCalendarIDBill)) + convert(char(3),'/15'))
	,sysDimCalendarIDPremium = convert(datetime,convert(char(4),year(sysDimCalendarIDPremium)) + '/' + convert(char(2),month(sysDimCalendarIDPremium)) + convert(char(3),'/15'))
	
--update NULL GroupIDs 
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimGroupID =  (select min(sysid) from tblDimGroup where txtGroupNumber = 'Unknown')
where
	sysDimGroupID is null

--update NULL BenefitPlanIDs 
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimBenefitPlanID =  (select min(sysid) from tblDimBenefitPlan where txtBenefitPlanCode = '')
where
	sysDimBenefitPlanID is null
	
--set the source code
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimSourceID = tbldimsource.sysid
from cchpreport.dbo.tbldimsource 
where tblFactBilledPremiumMemberSTAGING.sysDimSourceID = tblDimSource.txtSourceCode

--set the premium type code to the sysid of the dimension table
update mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	set sysDimPremiumTypeID = tblDimPremiumType.sysid
from cchpreport.dbo.tblDimPremiumType
where tblFactBilledPremiumMemberSTAGING.sysDimPremiumTypeID = tblDimPremiumType.txtPremiumTypeCode

END

GO

