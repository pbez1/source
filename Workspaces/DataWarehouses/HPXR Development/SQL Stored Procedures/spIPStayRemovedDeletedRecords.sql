USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spIPStayRemovedDeletedRecords]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE [dbo].[spIPStayRemovedDeletedRecords]
GO

/****** Object:  StoredProcedure [dbo].[spIPStayRemovedDeletedRecords]    Script Date: 1/14/2016 12:50:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		James Hanson
-- Create date: 2016-07-20
-- Description:	Removes Records Removed from CaseTrakker but are in HPXR
-- Change Log
-- Date			User			Description of Change
-- 2016-07-20	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.[spIPStayRemovedDeletedRecords]
	
*/
CREATE PROCEDURE [dbo].[spIPStayRemovedDeletedRecords]
as
BEGIN
--find records in HPXR but not in CaseTrakker and delete them from the system


/********************************************************************************************************************/

--Remove from IP_STAY_FACT

DELETE HPXR.dbo.IP_STAY_FACT
from HPXR.dbo.IP_STAY_FACT ipsf 
	join HPXR.dbo.UM_SOURCE_DIM src 
		on ipsf.UM_SOURCE_KEY = src.UM_SOURCE_KEY 
where 
	src.SOURCE_CD = 'CT_IPSTAY'
	and
	IP_STAY_SRCKEY COLLATE SQL_Latin1_General_CP1_CI_AS not in
	(
		select ct_note.ct_id
		FROM CaseTrakker.dbo.e_unified_note ct_note
		WHERE	ct_note.ntype_id IN ('{82FE5869-A768-4E1E-B3C1-12438748E8E7}') --IP Stay
	)


/********************************************************************************************************************/

END

GO


