USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spStAlphonsusRemoveDuplicatesStage]    Script Date: 3/24/2014 3:24:29 PM ******/
IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'spStAlphonsusRemoveDuplicatesStage')
	DROP PROCEDURE [dbo].[spStAlphonsusRemoveDuplicatesStage]
GO

/****** Object:  StoredProcedure [dbo].[spStAlphonsusRemoveDuplicatesStage]    Script Date: 3/24/2014 3:24:29 PM ******/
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
--
-- =============================================
/*testing
	exec dbo.spStAlphonsusRemoveDuplicatesStage
	
*/
CREATE PROCEDURE [dbo].[spStAlphonsusRemoveDuplicatesStage]
	
as
BEGIN
--Remove Encounters previously sent (no need to load since we just keep the most recent information)
DELETE HPXR_STAGE.stage.STALPHONSUS_HCC
where 
(
	--find records where a newer record for same encounter exists
	[ENCOUNTER_NUMBER] IN
	(
		select hccSub.[ENCOUNTER_NUMBER]
		from HPXR_STAGE.stage.STALPHONSUS_HCC hccSub
		where 
			STALPHONSUS_HCC.ENCOUNTER_NUMBER = hccSub.ENCOUNTER_NUMBER
			and
			convert(int,substring(STALPHONSUS_HCC.[FILE_NAME],len(STALPHONSUS_HCC.[FILE_NAME])-11,8))
			<
			convert(int,substring(hccSub.[FILE_NAME],len(hccSub.[FILE_NAME])-11,8))
		
	)
	OR
	--find records with same file date but different span (keep the most recent spanned records)
	[ENCOUNTER_NUMBER] IN
	(
		select hccSub.[ENCOUNTER_NUMBER]
		from HPXR_STAGE.stage.STALPHONSUS_HCC hccSub
		where 
			STALPHONSUS_HCC.ENCOUNTER_NUMBER = hccSub.ENCOUNTER_NUMBER
			and
			convert(int,substring(STALPHONSUS_HCC.[FILE_NAME],len(STALPHONSUS_HCC.[FILE_NAME])-20,8))
			<
			convert(int,substring(hccSub.[FILE_NAME],len(hccSub.[FILE_NAME])-20,8))
		
	)
)


END
GO


IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spStAlphonsusRemoveDuplicatesStage]'))
GRANT EXECUTE ON [HPXR].[dbo].[spStAlphonsusRemoveDuplicatesStage] to stage
GO
