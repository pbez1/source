USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spUpdateCoverAllKidsGroupRecord]    Script Date: 2/5/2016 1:24:02 PM ******/
DROP PROCEDURE IF EXISTS [dbo].[spUpdateCoverAllKidsGroupRecord]
GO

/****** Object:  StoredProcedure [dbo].[spUpdateCoverAllKidsGroupRecord]    Script Date: 2/5/2016 1:24:02 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2018-03-01
-- Description:	This updates the Cover All Kids subgroups on GROUP_SUBGRP_DIM to reflect their own Client ID, Name, Bus Client and Bus Line
--
-- Change Log
-- Date			User			Description of Change
-- 2018-03-01	James Hanson	Created Sproc
-- 2020-02-05	James Hanson	Added new CAK subgroups (Lane, Marion Polk and Legacy HealthShare) 
--
-- =============================================
/*testing
	exec spUpdateCoverAllKidsGroupRecord
*/
CREATE PROCEDURE [dbo].[spUpdateCoverAllKidsGroupRecord]
	
as
BEGIN
	--exec [spUpdateCoverAllKidsGroupRecord]
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	UPDATE GROUP_SUBGRP_DIM
	SET CLIENT_ID= 'GC'
		,CLIENT_NAME = 'Cover All Kids'
		,BUS_CLIENT = 'Cover All Kids'
		,BUS_LINE = 'Cover All Kids' 
	where CLIENT_ID = 'GK'
	and SUBGRP_ID in 
	(
		'K003'
		,'K004'
		,'K008'
		,'K010'
		,'K009'
	)

END





GO


