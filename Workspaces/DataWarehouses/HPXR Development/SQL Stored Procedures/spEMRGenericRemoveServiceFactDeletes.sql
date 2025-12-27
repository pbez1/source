USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spEMRGenericRemoveServiceFactDeletes]    Script Date: 3/24/2014 3:24:29 PM ******/
IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'spEMRGenericRemoveServiceFactDeletes')
	DROP PROCEDURE [dbo].[spEMRGenericRemoveServiceFactDeletes]
GO

/****** Object:  StoredProcedure [dbo].[spEMRGenericRemoveServiceFactDeletes]    Script Date: 3/24/2014 3:24:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 2016-01-12
-- Description:	Removes Service Fact records being deleted
-- Change Log
-- Date			User			Description of Change
-- 2016-01-12	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.spEMRGenericRemoveServiceFactDeletes
		
*/
CREATE PROCEDURE [dbo].[spEMRGenericRemoveServiceFactDeletes]
as
BEGIN
--Remove records for Dx Bridge that are going to be reloaded (used to handle deletes)
delete HPXR.dbo.EMR_SERVICE_FACT
from HPXR.dbo.EMR_SERVICE_FACT emsf
	join HPXR.dbo.EMR_SOURCE_DIM src
		on emsf.EMR_SOURCE_KEY = src.EMR_SOURCE_KEY
where
	exists
	(
		select *
		from [HPXR_STAGE].stage.[EMR_GENERIC] generic
		where
			emsf.EMR_SRCKEY = generic.RecordID
			and 
			emsf.EMR_RECORD_NUM = generic.RecordNumber
			and
			src.SOURCE_CD = generic.SourceCode
			and
			generic.RecordAction in ('Delete')
	)

END
GO


IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spEMRGenericRemoveServiceFactDeletes]'))
GRANT EXECUTE ON [HPXR].[dbo].[spEMRGenericRemoveServiceFactDeletes] to stage
GO
