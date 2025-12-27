USE Casetrakker
 GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetPRISMPer1000]    Script Date: 08/10/2012 14:38:46 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[aaspCTEMGetPRISMPer1000]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[aaspCTEMGetPRISMPer1000]
GO

USE Casetrakker
GO

/****** Object:  StoredProcedure [dbo].[aaspCTEMGetPRISMPer1000]    Script Date: 08/10/2012 14:38:46 ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON--GO

 /*=============================================
 Author:		James Hanson 
 Create date:   2013-05-20
 Description:	Returns Hospital Days per 1000 members results. This sproc will be used to insert data into the Enterprise Metrics Data Warehouse. 
				Original code obtained from Laurie Stewart. Requirements defined by Jim Riopelle
 Change Log: 
 Date			Developer		Change Description
 2013-05-20		James Hanson	Created Stored Proc
 =============================================*/
 --exec aaspCTEMGetPRISMPer1000 '1/1/2013','1/31/2013'
CREATE PROCEDURE [dbo].[aaspCTEMGetPRISMPer1000]
	@InputStartDate DATETIME,
	@InputEndDate   DATETIME
AS
BEGIN
	SET NOCOUNT ON;

		--===== Declare and preset some obviously named variables
	
	 --SELECT @InputStartDate = '2013-01-01', --We'll get the month for both of these 
		--	@InputEndDate   = '2013-05-16'  --dates and everything in between
	

	-- IPs that count as 1:
	Declare @InpatientHospital As Integer;
	Declare @PsychiatricFacility As Integer;
	Declare @SubstanceAbuseIP As Integer;

	--IPs that count as 1/3:
	Declare @Hospice As Integer;
	Declare @LTAC As Integer;
	Declare @MHPartialDayIOP As Integer;
	Declare @MilitaryTreatment As Integer;
	Declare @PsychiatricPartial As Integer;
	Declare @PsychResidential As Integer;
	Declare @Rehabilitation As Integer;
	Declare @SNF As Integer;
	Declare @SubstanceAbuseRes As Integer;
	Declare @Other As Integer;

	--Counting/Math Variables
	Declare @SumIPthirds As real;
	Declare @SumIP As real;
	Declare @SumMembers As real;
	Declare @TotalSum as real;
	Declare @PerThousand as Integer;
	Declare @DaysInMonth as real;

	Declare @StartDate as Date;
	Declare @EndDate as Date;




	WITH
	cteDates AS
	(--==== Creates a "Tally Table" structure for months to add to start date
		 -- calulated by the difference in months between the start and end date.
		 -- Then adds those numbers to the start of the month of the start date.
	 SELECT TOP (DATEDIFF(mm,@InputStartDate,@InputEndDate) + 1)
			MonthDate = DATEADD(mm,DATEDIFF(mm,0,@InputStartDate) 
					  + (ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) -1),0)
	   FROM sys.all_columns ac1
	  CROSS JOIN sys.all_columns ac2
	)
	--===== Slice each "whole month" date into the desired display values.
	 SELECT RowNum = ROW_NUMBER() OVER(ORDER BY CAST(DATEADD(m,DATEDIFF(m,0,CAST(CAST(YEAR(MonthDate) as varchar(4)) + '-' + CAST(MONTH(MonthDate) as varchar(4)) + '-01' AS date)),0) AS DATE)),
			[First Day] = CAST(DATEADD(m,DATEDIFF(m,0,CAST(CAST(YEAR(MonthDate) as varchar(4)) + '-' + CAST(MONTH(MonthDate) as varchar(4)) + '-01' AS date)),0) AS DATE),
			[Last Day] = CAST(DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,CAST(CAST(YEAR(MonthDate) as varchar(4)) + '-' + CAST(MONTH(MonthDate) as varchar(4)) + '-01' AS date))+1,0)) AS DATE)
	   INTO #DATETEMP
	   FROM cteDates;

	DECLARE @MaxRownum INT
	SET @MaxRownum = (SELECT MAX(RowNum) FROM #DATETEMP)

	DECLARE @Iter INT
	SET @Iter = (SELECT MIN(RowNum) FROM #DATETEMP);

	CREATE TABLE #RESULT (
	ReportRunDate datetime,
	ReportedStartDate date,
	ReportedEndDate date,
	CalculatedMultiplier real,
	PerThousandEstimate int,
	SumIPones real,
	SumIPthrees real,
	OneThird real,
	TotalSum real,
	MemberCount real,
	Inpatient int,
	PsychFacility int,
	SubstanceAbuseIP int,
	Hospice int,
	LTAC int,
	MHPartialDayIOP int, 
	MilitaryTreatment int,
	PsychPartial int,
	PsychResidential int, 
	Rehabilitation int,
	SNF int, 
	SubstanceAbuseRes int,
	Other int
	)

	WHILE @Iter <= @MaxRownum
	BEGIN
		SET @StartDate = (SELECT [First Day] FROM #DATETEMP WHERE RowNum = @Iter);
		SET @EndDate = (SELECT [Last Day] FROM #DATETEMP WHERE RowNum = @Iter);

		WITH AdmitCount_CTE AS (
			SELECT admit_type.pak_value as AdmitType, SUM(		
			CASE WHEN IsDate(admit_date.pak_value) = 0 THEN 0
				 WHEN e_note.ntype_id = '{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}' THEN
					CASE
						WHEN ccr_discharged.pak_value <> 'Y'
							AND (CAST(admit_date.pak_value AS date) >=  CAST(@StartDate AS date)) 
							AND (CAST(admit_date.pak_value AS date) <=  CAST(@EndDate AS date)) 
							THEN  datediff(d, CAST(admit_date.pak_value AS date) , Cast(GetDate() as date))
						WHEN ccr_discharged.pak_value = 'Y'  AND  IsDate(ccr_discharged.description) = 0 
							AND (CAST(admit_date.pak_value AS date) >=  CAST(@StartDate AS date)) 
							AND (CAST(admit_date.pak_value AS date) <=  CAST(@EndDate AS date))   
							THEN  datediff(d, CAST(admit_date.pak_value AS date) , Cast(GetDate() as date))
						WHEN ccr_discharged.pak_value = 'Y' 
							AND (CAST(admit_date.pak_value AS date) >=  CAST(@StartDate AS date)) 
							AND (CAST(admit_date.pak_value AS date) <=  CAST(@EndDate AS date)) 
						   THEN datediff(d, CAST(admit_date.pak_value AS date) ,CAST(ccr_discharged.description AS date))
						ELSE 0
					END
				 ELSE CASE
					WHEN disch.pak_value = 'N' 
							AND (CAST(admit_date.pak_value AS date) >=  CAST(@StartDate AS date)) 
							AND (CAST(admit_date.pak_value AS date) <=  CAST(@EndDate AS date)) 
							THEN  datediff(d, CAST(admit_date.pak_value AS date) , Cast(GetDate() as date))
					WHEN disch.pak_value = 'Y'  AND  IsDate(discharge_date.pak_value) = 0 
							AND (CAST(admit_date.pak_value AS date) >=  CAST(@StartDate AS date)) 
							AND (CAST(admit_date.pak_value AS date) <=  CAST(@EndDate AS date))   
							THEN  datediff(d, CAST(admit_date.pak_value AS date) , Cast(GetDate() as date))
				 
					WHEN disch.pak_value = 'Y' 
							AND (CAST(admit_date.pak_value AS date) >=  CAST(@StartDate AS date)) 
							AND (CAST(admit_date.pak_value AS date) <=  CAST(@EndDate AS date)) 
						   THEN datediff(d, CAST(admit_date.pak_value AS date) ,CAST(discharge_date.pak_value AS date))
					ELSE 0
					END
				 END ) AS ct, 'IndividualAdmitType' as TypeOfData 
			FROM ct_note E_note WITH (NOLOCK) 
				   INNER JOIN ct_entit WITH (NOLOCK) ON ct_entit.ct_id = e_note.contact_id
				   INNER JOIN ct_pstor admit_type WITH (NOLOCK) ON admit_type.source_id = e_note.ct_id
						 AND admit_type.ptype_id =  '{DEBDC011-B0EE-49F0-9469-7A7465FFA29A}'         /*  Admit Type code  */
				   INNER JOIN ct_pstor admit_date WITH (NOLOCK) ON admit_date.source_id = e_note.ct_id
						 AND admit_date.ptype_id =  '{FC2B3D48-531B-4FE1-A4C6-55DEAD66E21A}'        /*  Admit Date code  */
				   LEFT OUTER JOIN ct_pstor disch WITH (NOLOCK) ON (disch.source_id = e_note.ct_id          
						 AND disch.ptype_id = '{1597A290-339C-49A7-904E-54E499E92D01}')                    /*  Code: Discharged?  */
				   LEFT OUTER JOIN ct_pstor discharge_date WITH (NOLOCK) ON (discharge_date.source_id = e_note.ct_id                                                      
						 AND discharge_date.ptype_id = '{D8BA314F-8B80-4760-8618-8FB111557E9E}')    /* Discharge Date */
				   LEFT OUTER JOIN ct_pstor ccr_discharged WITH (NOLOCK) ON ccr_discharged.source_id = e_note.ct_id
						 AND ccr_discharged.ptype_id = '{dcda6299-45cc-4318-a13b-c1d60fd1fc4f}'
			WHERE E_note.ntype_id in ('{82FE5869-A768-4E1E-B3C1-12438748E8E7}','{FA35F0A9-2164-419B-869A-7D70EAD42B8C}', '{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}') /*  IP Stay contact event, CCR   */
			AND E_NOTE.STATUS_VALUE <> 'Cancelled'
			AND admit_type.pak_value <> 'Medicare Home Health'
			-- AND disch.pak_value = 'N'
			AND ct_entit.company <> 'Medicare'
			AND ct_entit.company <> 'Medicaid'
			AND e_note.ct_create >= @StartDate
			group by admit_type.pak_value
			)
			SELECT  @InpatientHospital =  ISNULL(InpatientHospital.ct,0), @PsychiatricFacility = ISNULL(PsychiatricFacility.ct,0),
			@SubstanceAbuseIP = ISNULL(SubstanceAbuseIP.ct,0) , @Hospice = ISNULL(Hospice.ct, 0),
			@LTAC = ISNULL(LTAC.ct,0), @MHPartialDayIOP = ISNULL(MHPartialDayIOP.ct,0),
			@MilitaryTreatment = ISNULL(MilitaryTreatment.ct,0), @PsychiatricPartial = ISNULL(PsychiatricPartial.ct,0), 
			@PsychResidential = ISNULL(PsychResidential.ct,0), @Rehabilitation = ISNULL(Rehabilitation.ct,0), 
			@SNF = ISNULL(SNF.ct,0), @SubstanceAbuseRes = ISNULL(SubstanceAbuseRes.ct,0), @Other = ISNULL(Other.ct,0)
			FROM AdmitCount_CTE InpatientHospital
			LEFT OUTER JOIN AdmitCount_CTE PsychiatricFacility ON PsychiatricFacility.AdmitType = 'Psychiatric Facility'
			LEFT OUTER JOIN AdmitCount_CTE SubstanceAbuseIP ON SubstanceAbuseIP.AdmitType = 'Substance Abuse IP'
			LEFT OUTER JOIN AdmitCount_CTE Hospice ON Hospice.AdmitType = 'Hospice'
			LEFT OUTER JOIN AdmitCount_CTE LTAC ON LTAC.AdmitType = 'LTAC'
			LEFT  OUTER JOIN AdmitCount_CTE MHPartialDayIOP ON MHPartialDayIOP.AdmitType = 'MH Partial Day/IOP' 
			LEFT OUTER JOIN AdmitCount_CTE MilitaryTreatment ON MilitaryTreatment.AdmitType =  'Military Treatment' 
			LEFT OUTER JOIN AdmitCount_CTE PsychiatricPartial ON PsychiatricPartial.AdmitType = 'Psychiatric Partial' 
			LEFT OUTER JOIN AdmitCount_CTE PsychResidential ON PsychResidential.AdmitType = 'Psych. Residential' 
			LEFT OUTER JOIN AdmitCount_CTE Rehabilitation ON Rehabilitation.AdmitType =  'Rehabilitation'
			LEFT OUTER JOIN AdmitCount_CTE SNF ON SNF.AdmitType = 'SNF'
			LEFT OUTER JOIN AdmitCount_CTE SubstanceAbuseRes ON SubstanceAbuseRes.AdmitType = 'Substance Abuse Res' 
			LEFT OUTER JOIN AdmitCount_CTE Other ON Other.AdmitType = 'Other' 
			WHERE  InpatientHospital.AdmitType = 'Inpatient Hospital'

			set @SumMembers = 0;
			set @SumMembers = (select COUNT(1) from aaFacMember inner join aaFacMemberCover on 
			aaFacMember.MEMBER_ID = aaFacMemberCover.MEMBER_ID
			where aaFacMemberCover.mepe_eff_dt <= @EndDate 
			and (aaFacMemberCover.MEPE_TERM_DT >= @StartDate or aaFacMemberCover.MEPE_TERM_DT is null) and aaFacMember.CompanyID <>  'Medicare');

			set @SumIPthirds = 0;
			set @SumIPthirds = @Hospice +  @LTAC + @MHPartialDayIOP + @MilitaryTreatment + @PsychiatricPartial + @PsychResidential + @Rehabilitation + @SNF + @SubstanceAbuseRes + @Other;

			set @SumIP = 0;
			set @SumIP = @InpatientHospital + @PsychiatricFacility + @SubstanceAbuseIP;

			set @TotalSum = 0;
			set @TotalSum = @SumIP +  (@SumIPthirds/3);

			set @DaysInMonth = 30; 
			select @DaysInMonth = DateDiff(Day,@StartDate,@EndDate);
			set @DaysInMonth =  @DaysInMonth + 1; 
			set @DaysInMonth = 365 / @DaysInMonth;

			set @PerThousand = 0;
			set @PerThousand = (@TotalSum *1000*@DaysInMonth) / (@SumMembers);
			-- DEV ONLY members were doubled so / 2
			set @PerThousand = (@TotalSum *1000*@DaysInMonth) / (@SumMembers);


			/*SELECT GetDate() as ReportRunDate, @StartDate as ReportedStartDate,  @EndDate as ReportedEndDate, @DaysInMonth AS CalculatedMultiplier,
			@PerThousand AS PerThousandEstimate, @SumIP as SumIPones, @SumIPthirds AS SumIPthrees, (@SumIPthirds/3) as OneThird, @TotalSum AS TotalSum,
			@SumMembers AS MemberCount, @InpatientHospital AS Inpatient, @PsychiatricFacility AS PsychFacility, @SubstanceAbuseIP AS SubstanceAbuseIP, @Hospice AS Hospice,
			@LTAC AS LTAC, @MHPartialDayIOP AS MHPartialDayIOP, @MilitaryTreatment AS MilitaryTreatment,@PsychiatricPartial AS PsychPartial ,
			@PsychResidential AS PsychResidential, @Rehabilitation AS Rehabilitation,@SNF AS SNF, @SubstanceAbuseRes AS SubstanceAbuseRes,
			@Other AS Other ;*/
		
		
    
		SET @Iter = @Iter + 1;
    
	END

	select
		8 as MeasureID
		,@TotalSum *1000*@DaysInMonth as NumeratorValue
		,@SumMembers as DenonimatorValue
		,@InputStartDate as PeriodDateStart
		,@InputEndDate as PerioDateEnd
		,0 as Deleted
		,NULL as Comments
	
	DROP TABLE #RESULT
	DROP TABLE #DATETEMP
END
