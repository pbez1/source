

USE [HPXR]
GO


/****** Object:  StoredProcedure [dbo].[spMemberAddressSoftDelete]    Script Date: 3/24/2014 3:24:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 
-- Description:	Flags member address records that are no longer valid as deletes (they will get deleted later after the fact tables are updated with correct assignments)
-- Change Log
-- Date			User			Description of Change
-- 2019-11-11	James Hanson	Initial Creation
-- =============================================

--exec spMemberAddressSoftDelete

CREATE OR ALTER PROCEDURE [dbo].[spMemberAddressSoftDelete] 
	 
as
BEGIN

	set nocount on;
	
	UPDATE addy
	set DELETED = 'Y'
	from MEMBER_ADDRESS addy
		join MEMBER_DIM mem
			on addy.MEM_KEY = mem.MEM_KEY
		left join HPXR_STAGE.stage.AA_CMC_SBAD_ADDR_HISTORICAL_CLEAN_wRatingArea stg
			on mem.MEM_SRCKEY = stg.MEME_CK
			and addy.ADDRESS_GEO_HASH = stg.UniqueAddressGeoRatingAreaId
	where
		stg.MEME_CK is null
		and
		addy.DELETED <> 'Y'

	
END
GO


