USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spEMRGenericRemoveBridgeDiagPreLoad]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE [dbo].[spEMRGenericRemoveBridgeDiagPreLoad]
GO

/****** Object:  StoredProcedure [dbo].[spEMRGenericRemoveBridgeDiagPreLoad]    Script Date: 1/14/2016 12:50:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-01-12
-- Description:	Removes Deleted Records
-- Change Log
-- Date			User			Description of Change
-- 2016-01-12	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.spEMRGenericRemoveBridgeDiagPreLoad
	
*/
CREATE PROCEDURE [dbo].[spEMRGenericRemoveBridgeDiagPreLoad]
as
BEGIN
--Remove Deleted records
delete HPXR.dbo.EMR_DIAG_BRIDGE
from HPXR.dbo.EMR_DIAG_BRIDGE br
	join HPXR.dbo.EMR_DIAG_GROUP_DIM g
		on br.DIAG_GROUP_KEY = g.DIAG_GROUP_KEY
where
	exists
	(
		select *
		from [HPXR_STAGE].stage.[EMR_GENERIC] generic
		where
			g.EMR_SRCKEY = generic.RecordID
			and 
			g.EMR_RECORD_NUM = generic.RecordNumber
			and
			g.EMR_SOURCE_CD = generic.SourceCode
			and
			generic.RecordAction in ('Delete')
	)

END

GO


