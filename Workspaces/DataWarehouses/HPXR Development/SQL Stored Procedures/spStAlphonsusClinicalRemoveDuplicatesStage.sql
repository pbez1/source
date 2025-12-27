USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spStAlphonsusClinicalRemoveDuplicatesStage]    Script Date: 3/24/2014 3:24:29 PM ******/
IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'spStAlphonsusClinicalRemoveDuplicatesStage')
	DROP PROCEDURE [dbo].[spStAlphonsusClinicalRemoveDuplicatesStage]
GO

/****** Object:  StoredProcedure [dbo].[spStAlphonsusClinicalRemoveDuplicatesStage]    Script Date: 3/24/2014 3:24:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 2015-03-17
-- Description:	Removes Encounters previously sent (no need to load since we just keep the most recent information)
-- Change Log
-- Date			User			Description of Change
-- 2015-12-17	James Hanson	Created Sproc
-- 2016-01-12	James Hanson	Updated second part of delete script: added in check to make sure file date is the same, change comparison to and exists statement
--
-- =============================================
/*testing
	exec dbo.spStAlphonsusClinicalRemoveDuplicatesStage
	
*/
CREATE PROCEDURE [dbo].[spStAlphonsusClinicalRemoveDuplicatesStage]
	
as
BEGIN
--Remove Encounters previously sent (no need to load since we just keep the most recent information)
DELETE HPXR_STAGE.stage.STALPHONSUS_CLINICAL
where 
(
	--find records where a newer record for same encounter exists
	EXISTS
	(
		select clinicalSub.[ENCOUNTER_NUMBER]
		from HPXR_STAGE.stage.STALPHONSUS_CLINICAL clinicalSub
		where 
			STALPHONSUS_CLINICAL.ENCOUNTER_NUMBER = clinicalSub.ENCOUNTER_NUMBER
			and
			STALPHONSUS_CLINICAL.SERVICE_DATE = clinicalSub.SERVICE_DATE
			and
			convert(int,substring(STALPHONSUS_CLINICAL.[FILE_NAME],len(STALPHONSUS_CLINICAL.[FILE_NAME])-11,8))
			<
			convert(int,substring(clinicalSub.[FILE_NAME],len(clinicalSub.[FILE_NAME])-11,8))
		
	)
	OR
	--find records with same file date but different span (keep the most recent spanned records)
	EXISTS
	(
		select clinicalSub.[ENCOUNTER_NUMBER]
		from HPXR_STAGE.stage.STALPHONSUS_CLINICAL clinicalSub

		where 
			STALPHONSUS_CLINICAL.ENCOUNTER_NUMBER = clinicalSub.ENCOUNTER_NUMBER
			and
			STALPHONSUS_CLINICAL.SERVICE_DATE = clinicalSub.SERVICE_DATE
			
			and
			
			convert(int,substring(STALPHONSUS_CLINICAL.[FILE_NAME],len(STALPHONSUS_CLINICAL.[FILE_NAME])-11,8))
			=
			convert(int,substring(clinicalSub.[FILE_NAME],len(clinicalSub.[FILE_NAME])-11,8))	--same file date
			
			and
			
			convert(int,substring(STALPHONSUS_CLINICAL.[FILE_NAME],len(STALPHONSUS_CLINICAL.[FILE_NAME])-20,8))
			<
			convert(int,substring(clinicalSub.[FILE_NAME],len(clinicalSub.[FILE_NAME])-20,8))	--different end date range
	)
)


END
GO


IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spStAlphonsusClinicalRemoveDuplicatesStage]'))
GRANT EXECUTE ON [HPXR].[dbo].[spStAlphonsusClinicalRemoveDuplicatesStage] to stage
GO
