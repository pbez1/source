USE [HPXR]
GO


--If Sproc Exists, Drop
IF OBJECT_ID('dbo.spInsightPGACAConditions') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.spInsightPGACAConditions
    IF OBJECT_ID('dbo.spInsightPGACAConditions') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.spInsightPGACAConditions >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.spInsightPGACAConditions >>>'
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/***********************************************************************************************************************************
Author:	James Hanson
Create Date: 2018-03-06
Description: Pulls ACA Condition Code information from ANALYTICS_DATA.
Insight Process Group: <Insight Process Group>
Insight Names, Instances:
	All ACA Conditions
		Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	ACA Disease Count
		Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	Condication Indicators: ACA Condition: Serious Mental Illness
							ACA Condition: Substance Abuse
							ACA Condition: Diabetes
							ACA Condition: Pre-Diabetes
							ACA Condition: Heart Disease
							ACA Condition: Asthma
							ACA Condition: Chronic Respiratory Disease
							ACA Condition: Chronic Kidney Disease
							ACA Condition: Chronic Liver Disease
							ACA Condition: HIV/AIDS
							ACA Condition: Obesity
							ACA Condition: Autism Sub Section
							ACA Condition: Cancer Pediatric Selected
							ACA Condition: Cancer Adult Commercial Selected
							ACA Condition: Cancer Adult Medicare Selected
							ACA Condition: Trauma
							ACA Condition: Multiple Sclerosis
							ACA Condition: Hypertension

		Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY

Change Log:
Date		User			Description of Change
2018-03-06	James Hanson	Intial creation of sproc
2018-04-11	James Hanson	Fixing date issue... YearMo shoudl reflect the End Date, not the qualifier end date.
2018-10-09	James Hanson	Adding logic to exclude Reversal records (Reversal records added as part of CAR deployment in 2018-09). This will make sure the query returns the same result as before

***********************************************************************************************************************************/

--Test Script
--exec dbo.spInsightPGACAConditions '9/1/2017','08/31/2018','8/31/2018','Rolling Year'

CREATE PROCEDURE dbo.spInsightPGACAConditions
	@incBeginDate datetime     -- Period start (incurred start)
	,@incEndDate  datetime     -- Period end (incurred end)
	,@pdEndDate   datetime     -- Period qualifier (paid through)
	,@periodCode  varchar(25)
AS
BEGIN
	SET NOCOUNT ON;

	--check to make sure this is a rolling year... this the only period that the query will work for
	IF @periodCode <> 'Rolling Year' 
		return 0
	--IF @incEndDate <> @pdEndDate
	--	return 0
	IF dateadd(yy,-1,dateadd(dd,1,@incEndDate)) <> @incBeginDate
		return 0

	/*********************************************************************************************************
	Parameter Inits
	*********************************************************************************************************/

	/*********************************************************************************************************
	Temp Tables
	*********************************************************************************************************/
			
	drop table if exists #AllACAConditions
	drop table if exists #ACAConditions

		if object_id('tempdb..#activemem') is not null drop table #activemem
	if object_id('tempdb..#activememprior') is not null drop table #activememprior

	create table #activemem
		(MEM_KEY int primary key)



	/*********************************************************************************************************
	Insight Pre Processing
	*********************************************************************************************************/
	declare @covStartDate datetime
	set @covStartDate = dateadd(mm,-1,dateadd(dd,1,eomonth(@incEndDate)))
	
	-- Members with medical coverage in date range
	insert into #activemem
		(MEM_KEY)
	exec HPXR.dbo.spInsightGetActiveMembers
		@covStartDate
		,@incEndDate
		,'M'	-- Medical Only

	
	--ACA Conditions Query (CTEs break out for ease in stepping through process for troublehsooting)
	;with claims
	as
	(
	select 
		memno,age,size,claim_no,Primary_Dx,Dx_2,Dx_3,Dx_4,Dx_5,Dx_6,rev_code,yearmonth,Level_1,Level_2,Level_3,cpt_hcpcs,service_dt,claim_type,Dx_type,proc_line

	from [ANALYTICS_DATA].dbo.[OP]
	where 
	
		isnull(substring(cpt_hcpcs,1,1),'') not in ('7','8')
		AND isnull(cpt_hcpcs,'') not in ('36415','36416')
		AND isnull(Level_1,'') not in ('Therapy','Pathology','Advanced Imaging')
		AND isnull(Level_2,'') not in ('PT/OT/ST','Maternity')
		AND isnull(Level_3,'') not in ('Acupuncture','Chiropractic Manipulations','Home Health/Hospice')
		AND substring(claim_no,11,2) = '00'
		and billed >= 0	--Exclude reversals
		and payment_dt <= @pdEndDate
		and service_dt between @incBeginDate and @incEndDate
		and(
			(
				claim_type IN ('F','O','P','V','T','D') 
				--AND STS_CD NOT IN ('81', '89')
			)
			or
			claim_type IN ('R')
		)

	UNION ALL
	select 
		memno,age,size,claim_no,Primary_Dx,Dx_2,Dx_3,Dx_4,Dx_5,Dx_6,rev_code,yearmonth,Level_1,Level_2,Level_3,cpt_hcpcs,service_dt,claim_type,Dx_type,proc_line
	from [ANALYTICS_DATA].[dbo].OTHER
	where 
	
		isnull(substring(cpt_hcpcs,1,1),'') not in ('7','8')
		AND isnull(cpt_hcpcs,'') not in ('36415','36416')
		AND isnull(Level_1,'') not in ('Therapy','Pathology','Advanced Imaging')
		AND isnull(Level_2,'') not in ('PT/OT/ST','Maternity')
		AND isnull(Level_3,'') not in ('Acupuncture','Chiropractic Manipulations','Home Health/Hospice')
		AND substring(claim_no,11,2) = '00'
		and billed >= 0	--Exclude reversals
		and payment_dt <= @pdEndDate
		and service_dt between @incBeginDate and @incEndDate
		and(
			(
				claim_type IN ('F','O','P','V','T','D') 
				--AND STS_CD NOT IN ('81', '89')
			)
			or
			claim_type IN ('R')
		)
	

	UNION ALL
	select 
		memno,age,size,claim_no,Primary_Dx,Dx_2,Dx_3,Dx_4,Dx_5,Dx_6,'',yearmonth,Level_1,Level_2,Level_3,cpt_hcpcs,service_dt,claim_type,Dx_type,proc_line
	from [ANALYTICS_DATA].[dbo].PHYS
	where 
	
		isnull(substring(cpt_hcpcs,1,1),'') not in ('7','8')
		AND isnull(cpt_hcpcs,'') not in ('36415','36416')
		AND isnull(Level_1,'') not in ('Therapy','Pathology','Advanced Imaging')
		AND isnull(Level_2,'') not in ('PT/OT/ST','Maternity')
		AND isnull(Level_3,'') not in ('Acupuncture','Chiropractic Manipulations','Home Health/Hospice')
		AND substring(claim_no,11,2) = '00'
		and billed >= 0	--Exclude reversals
		and payment_dt <= @pdEndDate
		and service_dt between @incBeginDate and @incEndDate
		and(
			(
				claim_type IN ('F','O','P','V','T','D') 
				--AND STS_CD NOT IN ('81', '89')
			)
			or
			claim_type IN ('R')
		)
	

	UNION ALL
	select 
		memno,age,size,claim_no,'','','','','','','',yearmonth,Level_1,'','','',service_dt,claim_type,'',proc_line
	from [ANALYTICS_DATA].[dbo].RX
	where 
	
		--isnull(substring(cpt_hcpcs,1,1),'') not in ('7','8')
		--AND isnull(cpt_hcpcs,'') not in ('36415','36416')
		--AND 
		isnull(Level_1,'') not in ('Therapy','Pathology','Advanced Imaging')
		--AND isnull(Level_2,'') not in ('PT/OT/ST','Maternity')
		--AND isnull(Level_3,'') not in ('Acupuncture','Chiropractic Manipulations','Home Health/Hospice')
		AND substring(claim_no,11,2) = '00'
		and billed >= 0	--Exclude reversals
		and payment_dt <= @pdEndDate
		and service_dt between @incBeginDate and @incEndDate
		and(
			--(
			--	claim_type IN ('F','O','P','V','T','D') 
			--	AND STS_CD NOT IN ('81', '89')
			--)
			--or
			claim_type IN ('R')
		)
	

	UNION ALL
	select
		memno,age,size,claim_no,Primary_Dx,Dx_2,Dx_3,Dx_4,Dx_5,Dx_6,rev_code,yearmonth,Level_1,Level_2,Level_3,cpt_hcpcs,service_dt,claim_type,Dx_type,proc_line
	from [ANALYTICS_DATA].[dbo].[IP_FINANCE]
	where 
	
		isnull(substring(cpt_hcpcs,1,1),'') not in ('7','8')
		AND isnull(cpt_hcpcs,'') not in ('36415','36416')
		AND isnull(Level_1,'') not in ('Therapy','Pathology','Advanced Imaging')
		AND isnull(Level_2,'') not in ('PT/OT/ST','Maternity')
		AND isnull(Level_3,'') not in ('Acupuncture','Chiropractic Manipulations','Home Health/Hospice')
		AND substring(claim_no,11,2) = '00'
		and billed >= 0	--Exclude reversals
		and payment_dt <= @pdEndDate
		and service_dt between @incBeginDate and @incEndDate
		and(
			(
				claim_type IN ('F','O','P','V','T','D') 
				--AND STS_CD NOT IN ('81', '89')
			)
			or
			claim_type IN ('R')
		)
	

	),
	claimsUnpivot as 
	(
	select 
		memno,age,size,claim_no,claim_type
		--only populate on Primary Dx so it only counts once per claim line
		,case when DxOrder = 'Primary_Dx' then rev_code else '' end as rev_code
		,Dx_type,DxOrder,Dx,proc_line
		,yearmonth
		,case
				--weight the diagnosis based on claim type and dx number
				when claim_type in ('P','T','O','F')	and	DxOrder = 'Primary_Dx'					then 1
				when claim_type in ('P','T','O','F')	and	DxOrder = 'Dx_2'						then .8
				when claim_type in ('P','T','O')		and	DxOrder = 'Dx_3'						then .65
				when claim_type in ('P','T','O')		and	DxOrder in ('Dx_4','Dx_5','Dx_6')		then .50
				when claim_type in ('F')				and	DxOrder = 'Dx_3'						then .70
				when claim_type in ('F')				and	DxOrder = 'Dx_4'						then .60
				when claim_type in ('F')				and	DxOrder in ('Dx_5','Dx_6')				then .50
				else 0
			end as Wght
	from
	(
		select 
			memno
			,age
			,size
			,claim_no
			,claim_type
			,rev_code
			,Dx_type
			,Primary_Dx
			,Dx_2
			,Dx_3
			,Dx_4
			,Dx_5
			,Dx_6
			,proc_line
			,yearmonth
		from claims
		where claim_type IN ('F','O','P','V','T','D','R')
	) as foo
	UNPIVOT
		(
			Dx for DxOrder in (Primary_Dx,Dx_2,Dx_3,Dx_4,Dx_5,Dx_6)
		) as unpvt
	)
	,claimsWithConditions as
	(
		select 
			*
			--Hypertension
			,case
				when substring(Dx,1,3) = '401' and Dx_type <> '0'
					then Wght
				when substring(Dx,1,3) = 'I10' and Dx_type = '0'
					then Wght
				else 0
			end as HypertensionWeight
		
			--SeriousMentalIllness
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,3) in ('295','314')
					then Wght
				when Dx_type <> '0' and substring(Dx,1,4) in ('2962', '2963', '2980', '2984', '2991',
																'2999', '2912', '2960', '2961', '2964',
										  						'2965', '2966', '2967', '2968', '3071')
					then Wght
				when Dx_type <> '0' and Dx in ('30981', '29699', '30113')
					then Wght
				when Dx_type <> '0' and Dx between '99552' and '99554'
					then Wght
				--IC10
				when Dx_type = '0' and DxOrder = 'Primary_Dx' and substring(Dx,1,3) IN ('F22','F23','F24','F28','F29','F32','F39')
					then Wght
				when Dx_type = '0' and DxOrder = 'Primary_Dx' and substring(Dx,1,4) IN ('F201','F202','F205','F209','F259','F333'
																						,'F302','F303','F304','F312','F314','F315'
											 											,'F319','F331','F332','F333','F339','F348'
											 											,'F601','F603','F930')
					then Wght
				when Dx_type = '0' and DxOrder = 'Primary_Dx' and substring(Dx,1,5) IN ('F2081','F2089','F4489','F3111','F3112','F3113'
											  											 ,'F3131','F3132','F3161','F3162','F3163','F3164'
											  											 ,'F3173','F3174','F3175','F3176','F3177','F3178'
											  											 ,'F3181','F3341','F3342','F4322','F4323')
					then Wght
				when Dx_type = '0' and DxOrder = 'Dx_2' and substring(Dx,1,3) IN ('F22','F23','F24','F28','F29','F32','F39')
					then Wght
				when Dx_type = '0' and DxOrder = 'Dx_2' and substring(Dx,1,4) IN ('F201','F202','F205','F209','F259','F333'
																				  ,'F302','F303','F304','F312','F314','F315'
																				  ,'F319','F331','F332','F333','F339','F348'
																				  ,'F601','F603','F930')
					then Wght
				when Dx_type = '0' and DxOrder = 'Dx_2' and substring(Dx,1,5) IN ('F2081','F2089','F4489','F3111','F3112','F3113'
																				   ,'F3131','F3132','F3161','F3162','F3163','F3164'
																				   ,'F3173','F3174','F3175','F3176','F3177','F3178'
																				   ,'F3181','F3341','F3342','F4322','F4323')
					then Wght
				else 0
			end as SeriousMentalIllnessWeight

			--Autism sub-section
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,4) in ('2990','2998')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,4) in ('F840')
					then Wght
				else 0
			end as AutismSubSectionWeight
			--Substance Abuse
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,3) in ('291','292','304')
					then Wght
				when Dx_type <> '0' and substring(Dx,1,4) in ('3039')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,2) in ('F1')
					then Wght
				else 0
			end as SubstanceAbuseWeight
			--Diabetes
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,3) in ('250')
					then Wght
				when Dx_type <> '0' and substring(Dx,1,4) in ('3572')
					then Wght
				when Dx_type <> '0' and substring(Dx,1,5) in ('36201','36202','36641')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,3) in ('E08','E09','E10','E11')
					then Wght
				else 0
			end as DiabetesWeight
			--HeartDisease
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,4) in ('4280','4281')
					then Wght
				when Dx_type <> '0' and substring(Dx,1,5) in ('39891','40201','40211','40291','40401','40403','40411','40413','40491','40493','42822','42832','42842')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,4) in ('I502','I503','I504')
					then Wght
				else 0
			end as HeartDiseaseWeight
			--Asthma
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,3) in ('493')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,3) in ('J45')
					then Wght
				else 0
			end as AsthmaWeight
			--Chronic Respiratory Disease
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,3) in ('491','492','496')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,3) in ('J41','J42','J43','J44')
					then Wght
				else 0
			end as ChronicRespiratoryDiseaseWeight
			--Chronic Kidney Disease
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,4) in ('5854','5855','5856')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,3) in ('N18')
					then Wght
				else 0
			end as ChronicKidneyDiseaseWeight
			--Chronic Liver Disease
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,5) in ('07044','07054','07070','07071')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,4) in ('B171','B182','B192')
					then Wght
				else 0
			end as ChronicLiverDiseaseWeight
			--HIVAIDS
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,3) in ('042')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,3) in ('B20')
					then Wght
				else 0
			end as HIVAIDSWeight
			--CancerPediatricSelected
			,case
			--need to add logic to check if member is under 18 and not size code = M
				--ICD9
				when age < 18 and substring(size,1,1) <> 'M' and Dx_type <> '0' and substring(Dx,1,3) between '140' and '209' and substring(Dx,1,4) not in ('2094','2095','2096','2097')
					then Wght
				when age < 18 and substring(size,1,1) <> 'M' and Dx_type <> '0' and substring(Dx,1,3) between '230' and '234'
					then Wght
				--ICD10
				when age < 18 and substring(size,1,1) <> 'M' and Dx_type = '0' and substring(Dx,1,1) in ('C')
					then Wght
				else 0
			end as CancerPediatricSelectedWeight
			--CancerAdultCommercialSelected
			,case
			--need to add logic to check if member is under 18 and not size code = M
				--ICD9
				when age >= 18 and substring(size,1,1) <> 'M' and Dx_type <> '0' and substring(Dx,1,3) in ('140', '141', '142', '143', '144', '145', '150', '151',
														'152', '157', '162', '170', '182', '183', '185', '191',
														'200', '201', '202', '203', '204', '205', '206', '207',
														'208')
					then Wght
			
				--ICD10
				when age >= 18 and substring(size,1,1) <> 'M' and Dx_type = '0' and substring(Dx,1,2) in ('C0', 'C8')
					then Wght
				when age >= 18 and substring(size,1,1) <> 'M' and Dx_type = '0' and substring(Dx,1,3) in ('C15','C16','C17','C25','C33','C34','C40','C54','C56','C61'
															,'C71','C73','C74','C75','C76','C77','C78','C79')
					then Wght
				else 0
			end as CancerAdultCommercialSelectedWeight

			--CancerAdultMedicareSelected
			,case
			--need to add logic to check if member is under 18 and not size code = M
				--ICD9
				when age >= 18 and substring(size,1,1) = 'M' and Dx_type <> '0' and substring(Dx,1,3) in ('153','162','174','183','185')
					then Wght
				when age >= 18 and substring(size,1,1) = 'M' and Dx_type <> '0' and substring(Dx,1,4) in ('1540','1541')
					then Wght
			
				--ICD10
				when age >= 18 and substring(size,1,1) = 'M' and Dx_type = '0' and substring(Dx,1,3) in ('C18','C19','C20','C33','C34','C50','C56','C61')
					then Wght
				else 0
			end as CancerAdultMedicareSelectedWeight
			--Obesity
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,4) in ('2780')
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,3) in ('E66')
					then Wght
				else 0
			end as ObesityWeight
			--Trauma
			--rev codes
			,case
				when rev_code between '0681' and '0689' 
					then Wght
				when rev_code = '0208' 
					then Wght
				else 0
			end
			--Diagnosis
			+ case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,5) between '34400' and '34409'
					then Wght
				when Dx_type <> '0' and substring(Dx,1,4)  in ('3441')
					then Wght
				when Dx_type <> '0' and substring(Dx,1,5)  in ('34489')
					then Wght
				when Dx_type <> '0' and substring(Dx,1,3)  in ('342','952')
					then Wght
				when Dx_type <> '0' and substring(Dx,1,4) between '9580' and '9588'
					then Wght
				when Dx_type <> '0' and substring(Dx,1,5) between '85300' and '85419'
					then Wght
				--ICD10
				when Dx_type = '0' and substring(Dx,1,3) in ('G81','G82','S06', 'S14','T79')
					then Wght
				when Dx_type = '0' and substring(Dx,1,4) in ('G839')
					then Wght
				else 0
			end as TraumaWeight
			--Multiple Sclerosis
			,case
				--ICD9
				when Dx_type <> '0' and substring(Dx,1,3) in ('340')
					then Wght
				--ICD10
				--SAS code din't have one for ICD10... need to follow up
				when Dx_type = '0' and substring(Dx,1,3) in ('G35')
					then Wght
				else 0
			end as MultipleSclerosisWeight
		--Pre Diabetes
		,case
			--ICD9 & 10
			when Dx_type <> '0' and Dx in ('2777','79021','79022','79029')
				then Wght
			--ICD10
			when Dx_type = '0' and Dx in ('E8881','R7301','R7302','R7309','R739')
				then Wght
			else 0
		end as PreDiabetesWght
		from claimsUnpivot
	)
	,claimswithConditionsOnly as
	(
		select  
			memno
			,claim_no
			,proc_line
			,yearmonth
			,HypertensionWeight
			,SeriousMentalIllnessWeight
			,AutismSubSectionWeight
			,SubstanceAbuseWeight
			,DiabetesWeight
			,HeartDiseaseWeight
			,AsthmaWeight
			,ChronicRespiratoryDiseaseWeight
			,ChronicKidneyDiseaseWeight
			,ChronicLiverDiseaseWeight
			,HIVAIDSWeight
			,CancerPediatricSelectedWeight
			,CancerAdultCommercialSelectedWeight
			,CancerAdultMedicareSelectedWeight
			,ObesityWeight
			,TraumaWeight
			,MultipleSclerosisWeight
			,PreDiabetesWght
		from claimsWithConditions
		where 
			HypertensionWeight
			+SeriousMentalIllnessWeight
			+AutismSubSectionWeight
			+SubstanceAbuseWeight
			+DiabetesWeight
			+HeartDiseaseWeight
			+AsthmaWeight
			+ChronicRespiratoryDiseaseWeight
			+ChronicKidneyDiseaseWeight
			+ChronicLiverDiseaseWeight
			+HIVAIDSWeight
			+CancerPediatricSelectedWeight
			+CancerAdultCommercialSelectedWeight
			+CancerAdultMedicareSelectedWeight
			+ObesityWeight
			+TraumaWeight
			+MultipleSclerosisWeight
			+PreDiabetesWght
			> 0	--return only claims that show a Condition (with a weight attached)
	)


	,claimswithConditionSummedByLine as
	(
	select
		memno
		,claim_no
		,yearmonth
		,proc_line
	
		,sum(HypertensionWeight) as HypertensionWeight
		,case when sum(HypertensionWeight) > 0 then 1 else 0 end as HypertensionDen
	
		,sum(SeriousMentalIllnessWeight) as SeriousMentalIllnessWeight
		,case when sum(SeriousMentalIllnessWeight) > 0 then 1 else 0 end as SeriousMentalIllnessDen
	
		,sum(AutismSubSectionWeight) as AutismSubSectionWeight
		,case when sum(AutismSubSectionWeight) > 0 then 1 else 0 end as AutismSubSectionDen
	
		,sum(SubstanceAbuseWeight ) as SubstanceAbuseWeight
		,case when sum(SubstanceAbuseWeight) > 0 then 1 else 0 end as SubstanceAbuseDen

		,sum(DiabetesWeight) as DiabetesWeight
		,case when sum(DiabetesWeight) > 0 then 1 else 0 end as DiabetesDen

		,sum(HeartDiseaseWeight) as HeartDiseaseWeight
		,case when sum(HeartDiseaseWeight) > 0 then 1 else 0 end as HeartDiseaseDen
	
		,sum(AsthmaWeight) as AsthmaWeight
		,case when sum(AsthmaWeight) > 0 then 1 else 0 end as AsthmaDen
	
		,sum(ChronicRespiratoryDiseaseWeight) as ChronicRespiratoryDiseaseWeight
		,case when sum(ChronicRespiratoryDiseaseWeight) > 0 then 1 else 0 end as ChronicRespiratoryDiseaseDen
	
		,sum(ChronicKidneyDiseaseWeight) as ChronicKidneyDiseaseWeight
		,case when sum(ChronicKidneyDiseaseWeight) > 0 then 1 else 0 end as ChronicKidneyDiseaseDen
	
		,sum(ChronicLiverDiseaseWeight) as ChronicLiverDiseaseWeight
		,case when sum(ChronicLiverDiseaseWeight) > 0 then 1 else 0 end as ChronicLiverDiseaseDen
	
		,sum(HIVAIDSWeight) as HIVAIDSWeight
		,case when sum(HIVAIDSWeight) > 0 then 1 else 0 end as HIVAIDSDen
	
		,sum(CancerPediatricSelectedWeight) as CancerPediatricSelectedWeight
		,case when sum(CancerPediatricSelectedWeight) > 0 then 1 else 0 end as CancerPediatricSelectedDen
	
		,sum(CancerAdultCommercialSelectedWeight) as CancerAdultCommercialSelectedWeight
		,case when sum(CancerAdultCommercialSelectedWeight) > 0 then 1 else 0 end as CancerAdultCommercialSelectedDen
	
		,sum(CancerAdultMedicareSelectedWeight) as CancerAdultMedicareSelectedWeight
		,case when sum(CancerAdultMedicareSelectedWeight) > 0 then 1 else 0 end as CancerAdultMedicareSelectedDen
	
		,sum(ObesityWeight) as ObesityWeight
		,case when sum(ObesityWeight) > 0 then 1 else 0 end as ObesityDen
	
		,sum(TraumaWeight) as TraumaWeight
		,case when sum(TraumaWeight) > 0 then 1 else 0 end as TraumaDen
	
		,sum(MultipleSclerosisWeight) as MultipleSclerosisWeight
		,case when sum(MultipleSclerosisWeight) > 0 then 1 else 0 end as MultipleSclerosisDen
	
		,sum(PreDiabetesWght) as PreDiabetesWght
		,case when sum(PreDiabetesWght) > 0 then 1 else 0 end as PreDiabetesDen

	
	
	from claimswithConditionsOnly

	group by 
		memno
		,claim_no
		,proc_line
		,yearmonth
	)

	,claimswithConditionDistinctbyClaim as
	(
		select distinct
			memno
			,claim_no
			,yearmonth
			,HypertensionWeight
			,HypertensionDen
			,SeriousMentalIllnessWeight
			,SeriousMentalIllnessDen
			,AutismSubSectionWeight
			,AutismSubSectionDen
			,SubstanceAbuseWeight
			,SubstanceAbuseDen
			,DiabetesWeight
			,DiabetesDen
			,HeartDiseaseWeight
			,HeartDiseaseDen
			,AsthmaWeight
			,AsthmaDen
			,ChronicRespiratoryDiseaseWeight
			,ChronicRespiratoryDiseaseDen
			,ChronicKidneyDiseaseWeight
			,ChronicKidneyDiseaseDen
			,ChronicLiverDiseaseWeight
			,ChronicLiverDiseaseDen
			,HIVAIDSWeight
			,HIVAIDSDen
			,CancerPediatricSelectedWeight
			,CancerPediatricSelectedDen
			,CancerAdultCommercialSelectedWeight
			,CancerAdultCommercialSelectedDen
			,CancerAdultMedicareSelectedWeight
			,CancerAdultMedicareSelectedDen
			,ObesityWeight
			,ObesityDen
			,TraumaWeight
			,TraumaDen
			,MultipleSclerosisWeight
			,MultipleSclerosisDen
			,PreDiabetesWght
			,PreDiabetesDen
		from claimswithConditionSummedByLine
	
	)

	,memberConditionFactors as
	(
	select
		memno
		,sum(HypertensionWeight) as HypertensionFactor
		,sum(HypertensionDen) as HypertensionDen
		,case when sum(HypertensionDen) > 1	--must have more than one claim
			then sum(HypertensionWeight)/sum(HypertensionDen) 
		else 0 end 
		as Hypertension

		,sum(SeriousMentalIllnessWeight) as SeriousMentalIllnessFactor
		,sum(SeriousMentalIllnessDen) as SeriousMentalIllnessDen
		,case when sum(SeriousMentalIllnessDen) > 1	--must have more than one claim
			then sum(SeriousMentalIllnessWeight)/sum(SeriousMentalIllnessDen)  
		else 0 end 
		as SeriousMentalIllness

		,sum(AutismSubSectionWeight) as AutismSubSectionFactor
		,sum(AutismSubSectionDen) as AutismSubSectionDen
		,case when sum(AutismSubSectionDen) > 1	--must have more than one claim
			then sum(AutismSubSectionWeight)/sum(AutismSubSectionDen)  
		else 0 end 
		as AutismSubSection

		,sum(SubstanceAbuseWeight) as SubstanceAbuseFactor
		,sum(SubstanceAbuseDen) as SubstanceAbuseDen
		,case when sum(SubstanceAbuseDen) > 1	--must have more than one claim
			then sum(SubstanceAbuseWeight)/sum(SubstanceAbuseDen)  
		else 0 end 
		as SubstanceAbuse

		,sum(DiabetesWeight) as DiabetesFactor
		,sum(DiabetesDen) as DiabetesDen
		,case when sum(DiabetesDen) > 1	--must have more than one claim
			then sum(DiabetesWeight)/sum(DiabetesDen)  
		else 0 end 
		as Diabetes

		,sum(HeartDiseaseWeight) as HeartDiseaseFactor
		,sum(HeartDiseaseDen) as HeartDiseaseDen
		,case when sum(HeartDiseaseDen) > 1	--must have more than one claim
			then sum(HeartDiseaseWeight)/sum(HeartDiseaseDen)  
		else 0 end 
		as HeartDisease

		,sum(AsthmaWeight) as AsthmaFactor
		,sum(AsthmaDen) as AsthmaDen
		,case when sum(AsthmaDen) > 1	--must have more than one claim
			then sum(AsthmaWeight)/sum(AsthmaDen)  
		else 0 end 
		as Asthma

		,sum(ChronicRespiratoryDiseaseWeight) as ChronicRespiratoryDiseaseFactor
		,sum(ChronicRespiratoryDiseaseDen) as ChronicRespiratoryDiseaseDen
		,case when sum(ChronicRespiratoryDiseaseDen) > 1	--must have more than one claim
			then sum(ChronicRespiratoryDiseaseWeight)/sum(ChronicRespiratoryDiseaseDen)  
		else 0 end 
		as ChronicRespiratoryDisease

		,sum(ChronicKidneyDiseaseWeight) as ChronicKidneyDiseaseFactor
		,sum(ChronicKidneyDiseaseDen) as ChronicKidneyDiseaseDen
		,case when sum(ChronicKidneyDiseaseDen) > 1	--must have more than one claim
			then sum(ChronicKidneyDiseaseWeight)/sum(ChronicKidneyDiseaseDen)  
		else 0 end 
		as ChronicKidneyDisease

		,sum(ChronicLiverDiseaseWeight) as ChronicLiverDiseaseFactor
		,sum(ChronicLiverDiseaseDen) as ChronicLiverDiseaseDen
		,case when sum(ChronicLiverDiseaseDen) > 1	--must have more than one claim
			then sum(ChronicLiverDiseaseWeight)/sum(ChronicLiverDiseaseDen)  
		else 0 end 
		as ChronicLiverDisease

		,sum(HIVAIDSWeight) as HIVAIDSFactor
		,sum(HIVAIDSDen) as HIVAIDSDen
		,case when sum(HIVAIDSDen) > 1	--must have more than one claim
			then sum(HIVAIDSWeight)/sum(HIVAIDSDen)  
		else 0 end 
		as HIVAIDS

		,sum(CancerPediatricSelectedWeight) as CancerPediatricSelectedFactor
		,sum(CancerPediatricSelectedDen) as CancerPediatricSelectedDen
		,case when sum(CancerPediatricSelectedDen) > 1	--must have more than one claim
			then sum(CancerPediatricSelectedWeight)/sum(CancerPediatricSelectedDen)  
		else 0 end 
		as CancerPediatricSelected

		,sum(CancerAdultCommercialSelectedWeight) as CancerAdultCommercialSelectedFactor
		,sum(CancerAdultCommercialSelectedDen) as CancerAdultCommercialSelectedDen
		,case when sum(CancerAdultCommercialSelectedDen) > 1	--must have more than one claim
			then sum(CancerAdultCommercialSelectedWeight)/sum(CancerAdultCommercialSelectedDen)  
		else 0 end 
		as CancerAdultCommercialSelected

		,sum(CancerAdultMedicareSelectedWeight) as CancerAdultMedicareSelectedFactor
		,sum(CancerAdultMedicareSelectedDen) as CancerAdultMedicareSelectedDen
		,case when sum(CancerAdultMedicareSelectedDen) > 1	--must have more than one claim
			then sum(CancerAdultMedicareSelectedWeight)/sum(CancerAdultMedicareSelectedDen)  
		else 0 end 
		as CancerAdultMedicareSelected

		,sum(ObesityWeight) as ObesityFactor
		,sum(ObesityDen) as ObesityDen
		,case when sum(ObesityDen) > 1	--must have more than one claim
			then sum(ObesityWeight)/sum(ObesityDen)  
		else 0 end 
		as Obesity

		,sum(TraumaWeight) as TraumaFactor
		,sum(TraumaDen) as TraumaDen
		,case when sum(TraumaDen) > 1	--must have more than one claim
			then sum(TraumaWeight)/sum(TraumaDen)  
		else 0 end 
		as Trauma

		,sum(MultipleSclerosisWeight) as MultipleSclerosisFactor
		,sum(MultipleSclerosisDen) as MultipleSclerosisDen
		,case when sum(MultipleSclerosisDen) > 1	--must have more than one claim
			then sum(MultipleSclerosisWeight)/sum(MultipleSclerosisDen)  
		else 0 end 
		as MultipleSclerosis

		,sum(PreDiabetesWght) as PreDiabetesFactor
		,sum(PreDiabetesDen) as PreDiabetesDen
		,case when sum(PreDiabetesDen) > 1	--must have more than one claim
			then sum(PreDiabetesWght)/sum(PreDiabetesDen)  
		else 0 end 
		as PreDiabetes

	from claimswithConditionDistinctbyClaim
	group by memno
	)
	select *
	INTO #MemberConditionWeights
	from memberConditionFactors
	
	--populate the combined conditions results
	select 
		memno
		,case when SeriousMentalIllness > .7 then 'M' else '' end +
		case when SubstanceAbuse > .7 then 'N' else '' end +
		case when Diabetes > .7 then 'D' else '' end +
		case when PreDiabetes > .7 then 'I' else '' end +
		case when HeartDisease > .7 then 'F' else '' end +
		case when Asthma > .7 then 'A' else '' end +
		case when ChronicRespiratoryDisease > .7 then 'P' else '' end +
		case when ChronicKidneyDisease > .7 then 'K' else '' end +
		case when ChronicLiverDisease > .7 then 'E' else '' end +
		case when HIVAIDS > .7 then 'V' else '' end +
		case when Obesity > .7 then 'O' else '' end +
		case when AutismSubSection > .7 then 'T' else '' end +
		case when CancerPediatricSelected > .7 then 'Q' else '' end +
		case when CancerAdultCommercialSelected > .7 then 'R' else '' end +
		case when CancerAdultMedicareSelected > .7 then 'S' else '' end +
		case when Trauma > .7 then 'X' else '' end +
		case when MultipleSclerosis > .7 then 'Y' else '' end +
		case when Hypertension > .7 then 'H' else '' end
		as ACA_Indicators
	INTO #AllACAConditions
	from #MemberConditionWeights

	--populate the condition by member temp table
	select
		memno
		,160 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'SeriousMentalIllness' as ACACondition
		,SeriousMentalIllness as Weight
	INTO #ACAConditions
	from #MemberConditionWeights
	where SeriousMentalIllness > .7
	UNION ALL
	select
		memno
		,161 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'SubstanceAbuse' as ACACondition
		,SubstanceAbuse as Weight
	from #MemberConditionWeights
	where SubstanceAbuse > .7
	UNION ALL
	select
		memno
		,162 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'Diabetes' as ACACondition
		,Diabetes as Weight
	from #MemberConditionWeights
	where Diabetes > .7
	UNION ALL
	select
		memno
		,177 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'PreDiabetes' as ACACondition
		,PreDiabetes as Weight
	from #MemberConditionWeights
	where PreDiabetes > .7
	UNION ALL
	select
		memno
		,163 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'HeartDisease' as ACACondition
		,HeartDisease as Weight
	from #MemberConditionWeights
	where HeartDisease > .7
	UNION ALL
	select
		memno
		,164 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'Asthma' as ACACondition
		,Asthma as Weight
	from #MemberConditionWeights
	where Asthma > .7
	UNION ALL
	select
		memno
		,165 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'ChronicRespiratoryDisease' as ACACondition
		,ChronicRespiratoryDisease as Weight
	from #MemberConditionWeights
	where ChronicRespiratoryDisease > .7
	UNION ALL
	select
		memno
		,166 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'ChronicKidneyDisease' as ACACondition

		,ChronicKidneyDisease as Weight
	from #MemberConditionWeights
	where ChronicKidneyDisease > .7
	UNION ALL
	select
		memno
		,167 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'ChronicLiverDisease' as ACACondition
		,ChronicLiverDisease as Weight
	from #MemberConditionWeights
	where ChronicLiverDisease > .7
	UNION ALL
	select
		memno
		,168 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'HIVAIDS' as ACACondition
		,HIVAIDS as Weight
	from #MemberConditionWeights
	where HIVAIDS > .7
	UNION ALL
	select
		memno
		,169 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'Obesity' as ACACondition
		,Obesity as Weight
	from #MemberConditionWeights
	where Obesity > .7
	UNION ALL
	select
		memno
		,170 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'AutismSubSection' as ACACondition
		,AutismSubSection as Weight
	from #MemberConditionWeights
	where AutismSubSection > .7
	UNION ALL
	select
		memno
		,171 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'CancerPediatricSelected' as ACACondition
		,CancerPediatricSelected as Weight
	from #MemberConditionWeights
	where CancerPediatricSelected > .7
	UNION ALL
	select
		memno
		,172 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'CancerAdultCommercialSelected' as ACACondition
		,CancerAdultCommercialSelected as Weight
	from #MemberConditionWeights
	where CancerAdultCommercialSelected > .7
	UNION ALL
	select
		memno
		,173 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'CancerAdultMedicareSelected' as ACACondition
		,CancerAdultMedicareSelected as Weight
	from #MemberConditionWeights
	where CancerAdultMedicareSelected > .7
	UNION ALL
	select
		memno
		,174 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'Trauma' as ACACondition
		,Trauma as Weight
	from #MemberConditionWeights
	where Trauma > .7
	UNION ALL
	select
		memno
		,175 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'MultipleSclerosis' as ACACondition
		,MultipleSclerosis as Weight
	from #MemberConditionWeights
	where MultipleSclerosis > .7
	UNION ALL
	select
		memno
		,176 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,'Hypertension' as ACACondition
		,Hypertension as Weight
	from #MemberConditionWeights
	where Hypertension > .7


		
	--select *
	--from #AllACAConditions
	
	--select *
	--from #ACAConditions


	/*********************************************************************************************************
	Begin Insight Return Results for ETL
	*********************************************************************************************************/
	
	/*********************************************************************************************
	All ACA Conditions
	*********************************************************************************************/
	/***********************************************************
	All ACA Conditions: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY

	***********************************************************/
	
	select
		158 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,6 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'Rolling Year' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as [PCP_ASS_PROV_ID]	
		,null as [PCP_ASS_GRP_PROV_ID]
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] 
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]
		,null as [RESULT_DEN]
		,ACACondAll.ACA_Indicators as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,null as [RESULT_NBR]	--use prior month if current month is null
	from #AllACAConditions ACACondAll
		join [ANALYTICS_DATA].dbo.[ALLMEM_NODUP] allMem
			on ACACondAll.memno = allMem.memno
		join HPXR.dbo.MEMBER_DIM mem
			on replace(allMem.member_no,' ','-') = mem.MEM_DERIVED_ID
		join #activemem actMem
				on mem.MEM_KEY = actMem.MEM_KEY
	where 
		allMem.yearmonth = convert(varchar(6),@incEndDate,112)
		and
		ACACondAll.ACA_Indicators <> ''	--if a member has no conditions don't load (will load in DAL via DAL processing sproc and assigned default value

	/***********************************************************
	END All ACA Conditions: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	/*********************************************************************************************
	END All ACA Conditions
	*********************************************************************************************/
	/************************************************************************************************************************/

	/*********************************************************************************************
	ACA Condition Indicators
	*********************************************************************************************/
	/***********************************************************
	ACA Condition Indicators: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY

	***********************************************************/
	UNION ALL
	select
		ACACond.INSIGHT_DEF_SYSID as INSIGHT_DEF_SYSID
		,ACACond.INSIGHT_INST_DEF_SYSID as INSIGHT_INST_DEF_SYSID
		,6 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'Rolling Year' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as [PCP_ASS_PROV_ID]	
		,null as [PCP_ASS_GRP_PROV_ID]
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] 
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]
		,null as [RESULT_DEN]
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,1 as [RESULT_NBR]	--use prior month if current month is null
	from #ACAConditions ACACond
		join [ANALYTICS_DATA].dbo.[ALLMEM_NODUP] allMem
			on ACACond.memno = allMem.memno
		join HPXR.dbo.MEMBER_DIM mem
			on replace(allMem.member_no,' ','-') = mem.MEM_DERIVED_ID
		join #activemem actMem
				on mem.MEM_KEY = actMem.MEM_KEY
	where 
		allMem.yearmonth = convert(varchar(6),@incEndDate,112)
		and
		ACACond.Weight >.70	--if a member doesn't have the condition dont' load (will get set in DAL via dal process sproc and default value that is set in the metadata)


	/***********************************************************
	END ACA Condition Indicators: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	/*********************************************************************************************
	END ACA Condition Indicators
	*********************************************************************************************/
	/************************************************************************************************************************/

	/*********************************************************************************************
	ACA Disease Count
	*********************************************************************************************/
	/***********************************************************
	ACA Disease Count: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY

	***********************************************************/
	UNION ALL
	select
		159 as INSIGHT_DEF_SYSID
		,2 as INSIGHT_INST_DEF_SYSID
		,6 as INSIGHT_DATA_SRC_SYSID
		,11 as INSIGHT_INTERMED_DATA_SRC_SYSID
		,convert(varchar(6),@incEndDate,112) as REPORT_YEARMO
		,'Rolling Year' as PERIOD_CODE
		,@incBeginDate as [PERIOD_START_DATE]
		,@incEndDate as [PERIOD_END_DATE]
		,@pdEndDate as PERIOD_QLFR_DATE
		,null as PROV_ID
		,null as PROV_GRP_ID
		,isnull(mem.MEM_SRCKEY,-1) as MEM_ID
		,null as [PCP_ASS_PROV_ID]	
		,null as [PCP_ASS_GRP_PROV_ID]
		,null as [PCP_ATT_PROV_ID]	
		,null as [PCP_ATT_GRP_PROV_ID]	
		,null as [PDP_ASS_PROV_ID]	
		,null as [PDP_ASS_GRP_PROV_ID]	
		,null as [PMHP_ASS_PROV_ID]	
		,null as [PMHP_ASS_GRP_PROV_ID] 
		,null as [PROD_ID] 
		,null as [CLASS_PLAN_ID]	
		,null as [GRP_ID]
		,null as [SUBGRP_ID]
		,null as BUS_SEG_1
		,null as BUS_SEG_2
		,null as BUS_SEG_3
		,null as BUS_SEG_4
		,null as BUS_SEG_5
		,null as SUB_CAT_1
		,null as SUB_CAT_2
		,null as SUB_CAT_3
		,null as SUB_CAT_4
		,null as SUB_CAT_5
		,null as [RESULT_NUM]
		,null as [RESULT_DEN]
		,null as [RESULT_TEXT]
		,null as [RESULT_DATE]
		,count(*) as [RESULT_NBR]	--use prior month if current month is null
	from #ACAConditions ACACond
		join [ANALYTICS_DATA].dbo.[ALLMEM_NODUP] allMem
			on ACACond.memno = allMem.memno
		join HPXR.dbo.MEMBER_DIM mem
			on replace(allMem.member_no,' ','-') = mem.MEM_DERIVED_ID
		join #activemem actMem
				on mem.MEM_KEY = actMem.MEM_KEY
	where 
		allMem.yearmonth = convert(varchar(6),@incEndDate,112)
		and
		ACACond.Weight >.70	--if a member doesn't have the condition dont' load (will get set in DAL via dal process sproc and default value that is set in the metadata)
		and
		ACACond.ACACondition not in 
		(
			'ChronicKidneyDisease'
			,'CancerAdultMedicareSelected'
			,'MultipleSclerosis'
		)
	
	group by isnull(mem.MEM_SRCKEY,-1)
	having count(*) >= 1
	
	/***********************************************************
	END ACA Disease Count: Provider Lvl = NA, Provider Role = NA, Member Lvl = Member, Period Date Name = Incurred, Period Qualifier Date Name = Paid Through, Insight Sub Categories =  -  -  -  -, Lookup Date Field = PERIOD_END_DT_KEY
	***********************************************************/

	/*********************************************************************************************
	END ACA Disease Count
	*********************************************************************************************/
	/************************************************************************************************************************/

	/*********************************************************************************************************
	Cleanup Section
	*********************************************************************************************************/


	Drop table #ACAConditions
	drop table #activemem
	drop table #MemberConditionWeights
	drop table #AllACAConditions


END
GO

 IF OBJECT_ID('dbo.spInsightPGACAConditions') IS NOT NULL
        PRINT '<<< CREATED PROCEDURE dbo.spInsightPGACAConditions>>>'
    ELSE
        PRINT '<<< FAILED CREATING PROCEDURE dbo.spInsightPGACAConditions>>>'
GO
