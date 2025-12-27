USE [ReportAux]
GO

/****** Object:  StoredProcedure [dbo].[spEM_ITPMeasures]    Script Date: 7/15/2015 4:33:19 PM ******/
DROP PROCEDURE [dbo].[spEM_ITPMeasures]
GO

/****** Object:  StoredProcedure [dbo].[spEM_ITPMeasures]    Script Date: 7/15/2015 4:33:19 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



/***************************************************************************************************
 * Procedure       : spEM_ITPMeasures
 * Purpose         : Pulls in various In Touch for Providers data for Enteprise Metrics
 * Notes           : This sp should be deployed in ReportAux db
 * Created         : James Hanson, 12/5/2016
 *--------------------------------------------------------------------------------------------------
 * Modified     Author			Description
 *--------------------------------------------------------------------------------------------------
 * 2016-12-05	James Hanson	Original creation of sproc
 * 2018-02-05	James Hanson	Changes made by Venkatesh Rajkumar due to changes in how the data is stored starting 2/1/2018

 ********************************************************************************************************/

 --exec spEM_ITPMeasures '2/1/2018 00:00:00','2/28/2018 23:59:59.997'

CREATE PROCEDURE [dbo].[spEM_ITPMeasures]
	@beginDate Datetime
	,@endDate Datetime

AS
BEGIN

	declare @currDate datetime
	set @currDate = getdate()
	
DECLARE @MeasureResults AS TABLE
(
	MeasureID INT,
	Numerator INT,
	Denominator INT,
	StartDate DATETIME,
	EndDate DATETIME,
	Deleted INT,
	DeletedReason VARCHAR(100) NULL
)

IF @beginDate < '2/1/2018' 
BEGIN
	--ITP Total Registered Providers, 600
	INSERT INTO @MeasureResults
	select 
		600 as MeasureID
		,COUNT(DISTINCT U.UserName)  as Numerator
		,1 as Denominator
		,@currDate as StartDate
		,@currDate as EndDate
		,0 as Deleted
		,NULL as DeletedReason	
	FROM [ASPNet4].dbo.aspnet_Membership M
		INNER JOIN [ASPNet4].dbo.aspnet_Users U
			ON M.UserId = U.UserId
	WHERE 
		TaxId IS NULL
		AND 
		Healthplan= 'OHP_USER' 
		AND 
		U.ApplicationId='C1981DF7-C489-449C-94A7-C922D94EEF34'

	UNION

	--ITP OHP New Registration, 601
	select 
		601 as MeasureID
		,COUNT(*)  as Numerator
		,1 as Denominator
		,@beginDate
		,@endDate
		,0
		,NULL 
	FROM [ASPNet4].dbo.aspnet_Membership M
		INNER JOIN [ASPNet4].dbo.aspnet_Users U
			ON M.UserId = U.UserId
	WHERE 
		M.TaxId IS NULL
		AND 
		Healthplan= 'OHP_USER' 
		AND 
		U.ApplicationId='C1981DF7-C489-449C-94A7-C922D94EEF34'
		AND 
		(
			U.CreateDate >= @beginDate 
			AND 
			U.CreateDate  <= @endDate
		)

		UNION

	--ITP OHP Authorization Count, 602
	select 
		602 as MeasureID
		,COUNT(DISTINCT SESSIONID)  as Numerator
		,1 as Denominator
		,@beginDate
		,@endDate
		,0
		,NULL
	FROM HUM.dbo.InTouchlogs 
	WHERE 
		APP = 'OHP' 
		AND 
		CONSTITUENT ='P PROVIDER' 
		AND 
		VISITDATE >= @beginDate 
		AND 
		VISITDATE  <= @endDate

		UNION

	--ITP Total Active Users, 603
	select 
		603 as MeasureID
		,COUNT(DISTINCT USERID)  as Numerator
		,1 as Denominator
		,@beginDate
		,@endDate
		,0
		,NULL
	FROM HUM.dbo.InTouchlogs 
	WHERE 
		APP = 'OHP' 
		AND 
		CONSTITUENT ='P PROVIDER' 
		AND 
		VISITDATE >= @beginDate 
		AND 
		VISITDATE  <= @endDate

	UNION

--ITP Usage by Benefits/EOP/Claims/Dynamo, 604 - 618

	select 
		CASE APP 
			WHEN 'OHP' THEN 604	--'User Login Count'
			WHEN 'Member Search' THEN 605	--'Member Benefits - Search'
			WHEN 'Member Detail' THEN 606	--'Member Benefits - Detail'
			WHEN 'POS' THEN 607	--'POS - Online Claim Submission'
			WHEN 'Dynamo' THEN 608	--'Dynamo Portal Access Count'
			WHEN 'EOP' THEN 609	--'Explanation of Payments - Search'		
			WHEN 'EOP Detail' THEN 610	--'Explanation of Payments - Detail'		
			WHEN 'EOPByClaimId' THEN 611	--'EOP Document Access from Claim Detail'
			WHEN 'Claims Search' THEN 612	--'Claims - Search'
			WHEN 'Claim Detail' THEN 613	--'Claims - Detail'			
			WHEN 'Documents' THEN 614	--'Total Document Access'
			WHEN 'Create Report' THEN 615	--'Total Report Generation'
			WHEN 'Report History' THEN 616	--'Report History Access'			
			WHEN 'SecureFiles_Upload' THEN 617	--'ETF File Uploads'
			WHEN 'Predetermination Search' THEN 618	--'Dental Claims Predetermination Search'			
		END as MeasureID
		,COUNT(8)  as Numerator
		,1 as Denominator
		,@beginDate
		,@endDate
		,0
		,NULL
	FROM HUM.dbo.InTouchlogs
	WHERE
		CONSTITUENT ='P PROVIDER' 
		AND
		APP IN
		(
			'OHP'
			,'Member Search'
			,'Member Detail'
			,'POS'
			,'Dynamo'
			,'EOP'
			,'EOP Detail'
			,'EOPByClaimId'
			,'Claims Search'
			,'Claim Detail'
			,'Documents'
			,'Create Report'
			,'Report History'
			,'SecureFiles_Upload'
			,'Predetermination Search'
		)
		AND
		VISITDATE between @beginDate and @endDate
	GROUP BY 
		CASE APP 
			WHEN 'OHP' THEN 604	--'User Login Count'
			WHEN 'Member Search' THEN 605	--'Member Benefits - Search'
			WHEN 'Member Detail' THEN 606	--'Member Benefits - Detail'
			WHEN 'POS' THEN 607	--'POS - Online Claim Submission'
			WHEN 'Dynamo' THEN 608	--'Dynamo Portal Access Count'
			WHEN 'EOP' THEN 609	--'Explanation of Payments - Search'		
			WHEN 'EOP Detail' THEN 610	--'Explanation of Payments - Detail'		
			WHEN 'EOPByClaimId' THEN 611	--'EOP Document Access from Claim Detail'
			WHEN 'Claims Search' THEN 612	--'Claims - Search'
			WHEN 'Claim Detail' THEN 613	--'Claims - Detail'			
			WHEN 'Documents' THEN 614	--'Total Document Access'
			WHEN 'Create Report' THEN 615	--'Total Report Generation'
			WHEN 'Report History' THEN 616	--'Report History Access'			
			WHEN 'SecureFiles_Upload' THEN 617	--'ETF File Uploads'
			WHEN 'Predetermination Search' THEN 618	--'Dental Claims Predetermination Search'			
		END
	
	END
ELSE
BEGIN
--ITP Total Registered Providers, 600
	INSERT INTO @MeasureResults
	SELECT 
		600 as MeasureID
		,COUNT(DISTINCT U.UserName)  as Numerator
		,1 as Denominator
		,@currDate as StartDate
		,@currDate as EndDate
		,0 as Deleted
		,NULL as DeletedReason
	
	FROM [ASPNet4].dbo.aspnet_Membership M
		INNER JOIN [ASPNet4].dbo.aspnet_Users U
			ON M.UserId = U.UserId
	WHERE 
		TaxId IS NULL
		AND 
		Healthplan= 'OHP_USER' 
		AND 
		U.ApplicationId='C1981DF7-C489-449C-94A7-C922D94EEF34'

	UNION

	--ITP OHP New Registration, 601
	SELECT 
		601 as MeasureID
		,COUNT(*)  as Numerator
		,1 as Denominator
		,@beginDate
		,@endDate
		,0
		,NULL 
	FROM [ASPNet4].dbo.aspnet_Membership M
		INNER JOIN [ASPNet4].dbo.aspnet_Users U
			ON M.UserId = U.UserId
	WHERE 
		M.TaxId IS NULL
		AND 
		Healthplan= 'OHP_USER' 
		AND 
		U.ApplicationId='C1981DF7-C489-449C-94A7-C922D94EEF34'
		AND 
		(
			U.CreateDate >= @beginDate 
			AND 
			U.CreateDate  <= @endDate
		)

		UNION
--ITP OHP Authorization Count, 602
	select 
		602 as MeasureID
		,COUNT(DISTINCT DataType)  as Numerator
		,1 as Denominator
		,@beginDate
		,@endDate
		,0
		,NULL
	FROM [WebAudit].[dbo].[audit_Event]
	WHERE 
		Module = 'OHP Login' 
		AND 
		AssemblyName  IN('ITP','PacificSource.Providers.Website') 
		AND 
		EventDateTime  >= @beginDate 
		AND 
		EventDateTime  <= @endDate

		UNION

	--ITP Total Active Users, 603
	select 
		603 as MeasureID
		,COUNT(DISTINCT CallingUserName)  as Numerator
		,1 as Denominator
		,@beginDate
		,@endDate
		,0
		,NULL
	FROM [WebAudit].[dbo].[audit_Event]
	WHERE 
		Module = 'OHP Login' 
		AND 
		AssemblyName  IN('ITP','PacificSource.Providers.Website') 
		AND 
		EventDateTime  >= @beginDate 
		AND 
		EventDateTime  <= @endDate

	UNION

--ITP Usage by Benefits/EOP/Claims/Dynamo, 604 - 618

	select 
		CASE Module 
			WHEN 'OHP' THEN 604	--'User Login Count'
			WHEN 'Member Search' THEN 605	--'Member Benefits - Search'
			WHEN 'Member Detail' THEN 606	--'Member Benefits - Detail'
			WHEN 'POS' THEN 607	--'POS - Online Claim Submission'
			WHEN 'Dynamo' THEN 608	--'Dynamo Portal Access Count'
			WHEN 'EOP' THEN 609	--'Explanation of Payments - Search'		
			WHEN 'EOP Detail' THEN 610	--'Explanation of Payments - Detail'		
			WHEN 'EOPByClaimId' THEN 611	--'EOP Document Access from Claim Detail'
			WHEN 'Claims Search' THEN 612	--'Claims - Search'
			WHEN 'Claim Detail' THEN 613	--'Claims - Detail'			
			WHEN 'Documents' THEN 614	--'Total Document Access'
			WHEN 'Create Report' THEN 615	--'Total Report Generation'
			WHEN 'Report History' THEN 616	--'Report History Access'			
			WHEN 'SecureFiles_Upload' THEN 617	--'ETF File Uploads'
			WHEN 'Predetermination Search' THEN 618	--'Dental Claims Predetermination Search'			
		END as MeasureID
		,COUNT(8)  as Numerator
		,1 as Denominator
		,@beginDate
		,@endDate
		,0
		,NULL
	FROM [WebAudit].[dbo].[audit_Event]
	WHERE 
		AssemblyName  IN('ITP','PacificSource.Providers.Website') 
		AND 
		EventDateTime  >= @beginDate 
		AND 
		EventDateTime  <= @endDate
		AND
		Module IN
		(
			'OHP'
			,'Member Search'
			,'Member Detail'
			,'POS'
			,'Dynamo'
			,'EOP'
			,'EOP Detail'
			,'EOPByClaimId'
			,'Claims Search'
			,'Claim Detail'
			,'Documents'
			,'Create Report'
			,'Report History'
			,'SecureFiles_Upload'
			,'Predetermination Search'
		)
		
	GROUP BY 
		CASE Module 
			WHEN 'OHP' THEN 604	--'User Login Count'
			WHEN 'Member Search' THEN 605	--'Member Benefits - Search'
			WHEN 'Member Detail' THEN 606	--'Member Benefits - Detail'
			WHEN 'POS' THEN 607	--'POS - Online Claim Submission'
			WHEN 'Dynamo' THEN 608	--'Dynamo Portal Access Count'
			WHEN 'EOP' THEN 609	--'Explanation of Payments - Search'		
			WHEN 'EOP Detail' THEN 610	--'Explanation of Payments - Detail'		
			WHEN 'EOPByClaimId' THEN 611	--'EOP Document Access from Claim Detail'
			WHEN 'Claims Search' THEN 612	--'Claims - Search'
			WHEN 'Claim Detail' THEN 613	--'Claims - Detail'			
			WHEN 'Documents' THEN 614	--'Total Document Access'
			WHEN 'Create Report' THEN 615	--'Total Report Generation'
			WHEN 'Report History' THEN 616	--'Report History Access'			
			WHEN 'SecureFiles_Upload' THEN 617	--'ETF File Uploads'
			WHEN 'Predetermination Search' THEN 618	--'Dental Claims Predetermination Search'			
		END
END		
		--Insert records for measures with no results (ensures that the fact that there are 0 records for that month\snap is tracked)
		INSERT INTO @MeasureResults
			select
				MeasureIDList.MeasureID as MeasureID
				,0  as Numerator
				,1 as Denominator
				,@beginDate
				,@endDate
				,0
				,NULL
			from
			(
				select 600 as MeasureID
				UNION select 601 
				UNION select 602 
				UNION select 603 
				UNION select 604 
				UNION select 605 
				UNION select 606 
				UNION select 607 
				UNION select 608 
				UNION select 609 
				UNION select 610 
				UNION select 611 
				UNION select 612 
				UNION select 613 
				UNION select 614 
				UNION select 615 
				UNION select 616 
				UNION select 617 
				UNION select 618 
			) MeasureIDList
				left join @MeasureResults mr
					on MeasureIDList.MeasureID = mr.MeasureID
			where
				mr.MeasureID is null
select *
	from @MeasureResults

END