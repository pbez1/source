USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spStAlphonsusRemoveBridgeDiagPreLoad]    Script Date: 3/24/2014 3:24:29 PM ******/
IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'spStAlphonsusRemoveBridgeDiagPreLoad')
	DROP PROCEDURE [dbo].[spStAlphonsusRemoveBridgeDiagPreLoad]
GO

/****** Object:  StoredProcedure [dbo].[spStAlphonsusRemoveBridgeDiagPreLoad]    Script Date: 3/24/2014 3:24:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 2015-12-18
-- Description:	Removes records from Dx Bridge table, used prior to Dx Bridge load, this ensures any deletes are dropped, any updates\new records will be added
-- Change Log
-- Date			User			Description of Change
-- 2015-12-18	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.spStAlphonsusRemoveBridgeDiagPreLoad
	
*/
CREATE PROCEDURE [dbo].[spStAlphonsusRemoveBridgeDiagPreLoad]
	
as
BEGIN
--Remove records for Dx Bridge that are going to be reloaded (used to handle deletes)
delete EMR_DIAG_BRIDGE
from dbo.EMR_DIAG_BRIDGE
	join EMR_DIAG_GROUP_DIM
		on EMR_DIAG_BRIDGE.DIAG_GROUP_KEY = EMR_DIAG_GROUP_DIM.DIAG_GROUP_KEY
where
	EMR_SOURCE_CD = 'ALHCC'
	and
	EMR_SRCKEY in
	(
		select ENCOUNTER_NUMBER
		from HPXR_STAGE.stage.STALPHONSUS_HCC
	)


END
GO


IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spStAlphonsusRemoveBridgeDiagPreLoad]'))
GRANT EXECUTE ON [HPXR].[dbo].[spStAlphonsusRemoveBridgeDiagPreLoad] to stage
GO
