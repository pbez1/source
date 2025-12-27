USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[spEM_MedicaidCCOCallServiceLevels]    Script Date: 3/11/2013 10:40:40 AM ******/
DROP PROCEDURE [dbo].[spEM_MedicaidCCOCallServiceLevels]
GO

/****** Object:  StoredProcedure [dbo].[spEM_MedicaidCCOCallServiceLevels]    Script Date: 3/11/2013 10:40:40 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2013-03-11
-- Description:	PHTech CCO Claims Turnaround
-- Change Log:
-- 2014-05-29		James Hanson	Modified MBR and PRV queue filtering filtering as queues have been changed
--
-- =============================================
--exec dbo.spEM_MedicaidCCOCallServiceLevels '4/1/2013','4/30/2013'
CREATE PROCEDURE [dbo].[spEM_MedicaidCCOCallServiceLevels]
	-- Add the parameters for the stored procedure here
	@beginPaidDate datetime
	,@endPaiDate datetime
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	--Medicaid
	select 
		[queue]
		,[queue type]
		,sum([total calls]) as [total calls]
		,sum([voicemail]) as [voicemail]
		,sum([abandon]) as [abandon]
		,sum([answered]) as [answered]
		,sum([under 30s]) as [under 30s]
		,sum([total hold]) as [total hold]
		,sum([total talk]) as [total talk]
	INTO #callMCD
	FROM PHTechCallCenterData.dbo.CallCenterData
	WHERE 
		[date] between @beginPaidDate and @endPaiDate
		--and
		--[queue] in 
		--(
		--	'MBR: PacificSource Comm Sol'
		--	,'PRV: PacificSource CommSol'
		--	--,'CLM: GOR: PacificSource Comm Sol'
		--)
	group by [queue],[queue type]


	--Member Abandoned
		SELECT  
			4
			,sum([abandon])
			,sum([total calls])
			,@beginPaidDate
			,@endPaiDate
			,0
			,NULL
			
		FROM	#callMCD
		where [queue type] = 'MBR'
	UNION ALL
		--Provider Abandoned
		SELECT  
			5
			,sum([abandon])
			,sum([total calls])
			,@beginPaidDate
			,@endPaiDate
			,0
			,NULL
		FROM	#callMCD
		where [queue type] = 'PRV'
	UNION ALL
	--Member Answered Under 30 seconds
		SELECT  
			3
			,sum([under 30s])
			,sum([total calls])
			,@beginPaidDate
			,@endPaiDate
			,0
			,NULL
			
		FROM	#callMCD
		where [queue type] = 'MBR'
	UNION ALL
		--Provider Answered Under 30 seconds
		SELECT  
			2
			,sum([under 30s])
			,sum([total calls])
			,@beginPaidDate
			,@endPaiDate
			,0
			,NULL
		FROM	#callMCD
		where [queue type] = 'PRV'
	UNION ALL
		--Member Call Volume
		SELECT  
			23
			,sum([total calls])
			,1
			,@beginPaidDate
			,@endPaiDate
			,0
			,NULL
		FROM	#callMCD
		where [queue type] = 'MBR'
	UNION ALL
		--Provider Call Volume
		SELECT  
			22
			,sum([total calls])
			,1
			,@beginPaidDate
			,@endPaiDate
			,0
			,NULL
		FROM	#callMCD
		where [queue type] = 'PRV'
		/*
		--Member Hold Time
		SELECT  
			44
			,sum([total hold])
			,sum([total calls])
			,@beginPaidDate
			,@endPaiDate
			,0
			,NULL
			
		FROM	#callMCD
		where [queue] = 'MBR: PacificSource Comm Sol'

		--Provider Hold Time
		SELECT  
			45
			,sum([total hold])
			,sum([total calls])
			,@beginPaidDate
			,@endPaiDate
			,0
			,NULL
		FROM	#callMCD
		where [queue] = 'PRV: PacificSource CommSol'
		*/
END

GO



GRANT EXECUTE on dbo.spEM_MedicaidCCOCallServiceLevels to PUBLIC
GO