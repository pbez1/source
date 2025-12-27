USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactMemberMonthSTAGING]    Script Date: 03/18/2009 10:45:52 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactMemberMonthSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactMemberMonthSTAGING]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactMemberMonthSTAGING]
	
AS

BEGIN

PRINT 'Inserting Member Month Data'

TRUNCATE TABLE mephitic.DBO.tblFactMemberMonthSTAGING

INSERT INTO mephitic.dbo.tblFactMemberMonthSTAGING

	SELECT DISTINCT 
		CoverageNumber AS [txtCoverageNumber]
		,cast(pmonth+'/15/'+pyear as DATETIME) as [datDate]
		,MemberNumber as [txtMemberNumber]
		,MemberCardNumber AS [txtMemberCardNumber]
		,SubscriberNumber as [txtSubscriberNumber]
		,SubscriberCardNumber As [txtSubscribercardNumber]
		,HireDate as [datHireDate]
		,GroupNumber as [txtGroupNumber]
		,BenefitPlanID as [txtBenefitPlanName]
		,RelationShipCode as [txtRelationshipName]
		,TierCode as [txtTierName]
		,StudentStatus as [flgStudent]
		,NULL as [txtRefMaritalStatusName]
		,AlternateMemberNumber as [txtAlternateMemberNumber]
		,Subscriber as [flgSubscriber]
		,Medical as [flgMedical]
		,Pharmacy as [flgPharmacy]
		,Dental as [flgDental]
		,Vision as [flgVision]
		,AlternativeCare as [flgAlternative]
		,Chiropractic as [flgChiropractic]
		,1 as [flgValidated]
		,Source as [txtDimSourceCode]
		,ActualSource as [txtDimSourceCodeActual]

	FROM	(

			SELECT DISTINCT
				cast(dt.txtyearname as varchar) pyear,
				cast(dt.txtmonthname as varchar) pmonth,
				ISNULL(cast(rtrim(tbldimmembercoverageSTAGING.TXTcoverageNUMBER) as varchar(250)),'') CoverageNumber,	--20110921 (jrh): adding size of 250 to the varhchar cast as it was defaulting to 30 and triming data
				ISNULL(cast(rtrim(tbldimmembercoverageSTAGING.TXTGROUPNUMBER) as varchar(250)),'') GroupNumber,	--20110921 (jrh): adding size of 250 to the varhchar cast for good measure--20110921 (jrh): adding size of 250 to the varhchar cast
				ISNULL(cast(rtrim(tbldimmembercoverageSTAGING.txtmembernumber) as varchar(250)),'') MemberNumber,	--20110921 (jrh): adding size of 250 to the varhchar cast for good measure--20110921 (jrh): adding size of 250 to the varhchar cast
				ISNULL(cast(rtrim(tbldimmembercoverageSTAGING.txtmembercardnumber) as varchar(250)),'') MemberCardNumber,	--20110921 (jrh): adding size of 250 to the varhchar cast for good measure--20110921 (jrh): adding size of 250 to the varhchar cast
				ISNULL(tbldimmembercoverageSTAGING.txtdimsourcecode,'') as Source,
				ISNULL(tbldimmembercoverageSTAGING.txtsubscribernumber,'') as SubscriberNumber,
				ISNULL(tbldimmembercoverageSTAGING.txtsubscriberCardnumber,'') as SubscriberCardNumber,
				tbldimmembercoverageSTAGING.datHireDate as HireDate,
				ISNULL(tbldimmembercoverageSTAGING.txtdimbenefitplancode,'') as BenefitPlanID,
				ISNULL(tbldimmembercoverageSTAGING.txtdimrelationshipcode,'') as RelationShipCode,
				ISNULL(tbldimmembercoverageSTAGING.txtdimtiercode,'') as TierCode,
				tbldimmembercoverageSTAGING.flgstudent as StudentStatus,
				NULL as MaritalStatus,
				ISNULL(tbldimmembercoverageSTAGING.txtalternatemembernumber,'') as AlternateMemberNumber,
				CASE WHEN tbldimmembercoverageSTAGING.txtdimrelationshipcode = 1 THEN 1 ELSE 0 END as Subscriber	,			
				ISNULL(tbldimmembercoverageSTAGING.txtdimsourcecodeactual,'') as ActualSource,
				(tbldimmembercoverageSTAGING.flgMedical) as Medical,
				(tbldimmembercoverageSTAGING.flgPharmacy) as Pharmacy,
				(tbldimmembercoverageSTAGING.flgDental) as Dental,
				(tbldimmembercoverageSTAGING.flgVision) as Vision,
				(tbldimmembercoverageSTAGING.flgAlternativeCare) as AlternativeCare,
				(tbldimmembercoverageSTAGING.FlgChiropractic) as Chiropractic

			FROM 
				(
					SELECT DISTINCT
						TXTYEARNAME, 
						TXTMONTHNAME, 
						CAST(LEFT(SYSCALDATEID,6)AS INT) as yearmo 
					FROM 
						cchpreport.dbo.tbldimcalendar 
					WHERE 
						txtyearname BETWEEN '1996' AND year(getdate()) 	--go through current year, added 2011-01-05 jrh
				) dt 
				JOIN mephitic.dbo.tbldimmembercoverageSTAGING tbldimmembercoverageSTAGING WITH (NOLOCK)
					ON yearmo >= CAST(CAST(YEAR(tbldimmembercoverageSTAGING.dateffective) AS VARCHAR) 
									+ CAST(right('00'+CAST(month(tbldimmembercoverageSTAGING.dateffective) AS VARCHAR),2) as varchar) as int)
					and yearmo <= CAST(CAST(YEAR(tbldimmembercoverageSTAGING.datexpiration) AS VARCHAR) 
									+ CAST(right('00'+CAST(month(tbldimmembercoverageSTAGING.datexpiration) AS VARCHAR),2) as varchar) as int)
			WHERE dt.txtyearname BETWEEN '1996' AND year(getdate())	--go through current year, added 2011-01-05 jrh
				AND tbldimmembercoverageSTAGING.dateffective <> tbldimmembercoverageSTAGING.datexpiration 

	       ) report_temp 

/*  Below was replaced with above for build 1.8.0 for speed improve from around 40 mins to 4 mins 





TRUNCATE TABLE mephitic.DBO.tblFactMemberMonthSTAGING


INSERT INTO mephitic.dbo.tblFactMemberMonthSTAGING

	SELECT DISTINCT 
		CoverageNumber AS [txtCoverageNumber]
		,cast(pmonth+'/15/'+pyear as DATETIME) as [datDate]
		,MemberNumber as [txtMemberNumber]
		,MemberCardNumber AS [txtMemberCardNumber]
		,SubscriberNumber as [txtSubscriberNumber]
		,SubscriberCardNumber As [txtSubscribercardNumber]
		,HireDate as [datHireDate]
		,GroupNumber as [txtGroupNumber]
		,BenefitPlanID as [txtBenefitPlanName]
		,RelationShipCode as [txtRelationshipName]
		,TierCode as [txtTierName]
		,StudentStatus as [flgStudent]
		,NULL as [txtRefMaritalStatusName]
		,AlternateMemberNumber as [txtAlternateMemberNumber]
		,Subscriber as [flgSubscriber]
		,Medical as [flgMedical]
		,Pharmacy as [flgPharmacy]
		,Dental as [flgDental]
		,Vision as [flgVision]
		,AlternativeCare as [flgAlternative]
		,Chiropractic as [flgChiropractic]
		,1 as [flgValidated]
		,Source as [txtDimSourceCode]
		,ActualSource as [txtDimSourceCodeActual]

	FROM	(

			SELECT DISTINCT
				cast(dt.txtyearname as varchar) pyear,
				cast(dt.txtmonthname as varchar) pmonth,
				ISNULL(cast(rtrim(tbldimmembercoverageSTAGING.TXTcoverageNUMBER) as varchar),'') CoverageNumber,
				ISNULL(cast(rtrim(tbldimmembercoverageSTAGING.TXTGROUPNUMBER) as varchar),'') GroupNumber,
				ISNULL(cast(rtrim(tbldimmembercoverageSTAGING.txtmembernumber) as varchar),'') MemberNumber,
				ISNULL(cast(rtrim(tbldimmembercoverageSTAGING.txtmembercardnumber) as varchar),'') MemberCardNumber,
				ISNULL(tbldimmembercoverageSTAGING.txtdimsourcecode,'') as Source,
				ISNULL(tbldimmembercoverageSTAGING.txtsubscribernumber,'') as SubscriberNumber,
				ISNULL(tbldimmembercoverageSTAGING.txtsubscriberCardnumber,'') as SubscriberCardNumber,
				tbldimmembercoverageSTAGING.datHireDate as HireDate,
				ISNULL(tbldimmembercoverageSTAGING.txtdimbenefitplancode,'') as BenefitPlanID,
				ISNULL(tbldimmembercoverageSTAGING.txtdimrelationshipcode,'') as RelationShipCode,
				ISNULL(tbldimmembercoverageSTAGING.txtdimtiercode,'') as TierCode,
				tbldimmembercoverageSTAGING.flgstudent as StudentStatus,
				NULL as MaritalStatus,
				ISNULL(tbldimmembercoverageSTAGING.txtalternatemembernumber,'') as AlternateMemberNumber,
				CASE WHEN tbldimmembercoverageSTAGING.txtdimrelationshipcode = 1 THEN 1 ELSE 0 END as Subscriber	,			
				ISNULL(tbldimmembercoverageSTAGING.txtdimsourcecodeactual,'') as ActualSource,
				(tbldimmembercoverageSTAGING.flgMedical) as Medical,
				(tbldimmembercoverageSTAGING.flgPharmacy) as Pharmacy,
				(tbldimmembercoverageSTAGING.flgDental) as Dental,
				(tbldimmembercoverageSTAGING.flgVision) as Vision,
				(tbldimmembercoverageSTAGING.flgAlternativeCare) as AlternativeCare,
				(tbldimmembercoverageSTAGING.FlgChiropractic) as Chiropractic

			FROM cchpreport.dbo.tbldimcalendar dt WITH (NOLOCK)
			JOIN mephitic.dbo.tbldimmembercoverageSTAGING tbldimmembercoverageSTAGING WITH (NOLOCK)
					ON datdate >= tbldimmembercoverageSTAGING.dateffective 
					and datdate <= tbldimmembercoverageSTAGING.datexpiration 
			WHERE dt.txtyearname BETWEEN '1996' AND '2010' 
				AND tbldimmembercoverageSTAGING.dateffective <> tbldimmembercoverageSTAGING.datexpiration 

				
	       )report_temp 
--
--	ORDER BY
--		membernumber,
--		datdate


 */


END












