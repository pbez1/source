USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spIPStayCCRRemovedDeletedRecords]    Script Date: 1/14/2016 12:50:36 PM ******/
DROP PROCEDURE [dbo].[spIPStayCCRRemovedDeletedRecords]
GO

/****** Object:  StoredProcedure [dbo].[spIPStayCCRRemovedDeletedRecords]    Script Date: 1/14/2016 12:50:36 PM ******/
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
-- 2016-08-10	James Hanson	Created Sproc
--
-- =============================================
/*testing
	exec dbo.[spIPStayCCRRemovedDeletedRecords]
	
*/
CREATE PROCEDURE [dbo].[spIPStayCCRRemovedDeletedRecords]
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
	src.SOURCE_CD = 'CT_IPSTAY_CCR'
	and
	IP_STAY_SRCKEY+'-'+convert(varchar,IP_REVIEW_NUM) COLLATE SQL_Latin1_General_CP1_CI_AS not in
	(
		SELECT ct_note.ct_id+'-'+ip_stay_number.description 
		FROM CaseTrakker.dbo.[e_unified_note] ct_note 
	
			LEFT OUTER JOIN CaseTrakker.dbo.[e_unified_note] concurrent_review 
				ON concurrent_review.parent_link_id = ct_note.ct_id 
				AND concurrent_review.ntype_id = '{40e9192a-8d20-4ffb-b16a-3689e2873f6f}' 
	
			LEFT OUTER JOIN CaseTrakker.dbo.ct_pstor ip_stay_number 
				ON ip_stay_number.source_id = concurrent_review.ct_id 
				AND ip_stay_number.ptype_id = '{835ac3cf-45f0-4ca5-9ba3-b11ec2084dae}' 

		WHERE ct_note.ntype_id IN ('{5f70c7b8-2a17-4deb-b2aa-9fa9a3d9def2}') 
			and ip_stay_number.description is not null	
	)


/********************************************************************************************************************/

END

GO


