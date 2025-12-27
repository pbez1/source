USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spUTReversalsWithIncorrectStatusCode]    Script Date: 8/4/2016 3:48:58 PM ******/
DROP PROCEDURE IF EXISTS [dbo].[spUTReversalsWithIncorrectStatusCode]
GO

/****** Object:  StoredProcedure [dbo].[spUTReversalsWithIncorrectStatusCode]    Script Date: 8/4/2016 3:48:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		James Hanson
-- Create date: 2018-10-11
-- Description:	Finds Reversal claims that do not match the status code of their counter part (if Processed then the Adjusted From claim, if not yet Processed the Adjusted To claim)
-- Change Log
-- Date			User			Description of Change
-- 2018-10-11	James Hanson	Created Sproc
-- =============================================
/*testing
	exec dbo.spUTReversalsWithIncorrectStatusCode
	
*/
CREATE PROCEDURE [dbo].[spUTReversalsWithIncorrectStatusCode]
as BEGIN


	select 
		cf.CLAIM_ID
		,cf.CLAIM_NUM
		,cd.STS_CD
		,cf.ADJSTD_CLAIM_ID
		,cf.CORRECTED_CLAIM_ID
		,cd.REVERSAL_IND
	INTO #Rev
	from CLAIM_FACT cf
		join CLAIM_DIM cd
			on cf.CLAIM_KEY = cd.CLAIM_KEY
	where
		cd.REVERSAL_IND = 'Y'
		and
		cd.SOURCE_CD = 'FACETS'

	create unique clustered index Rev_Index1 on #Rev(CLAIM_ID,CLAIM_NUM)
	create unique nonclustered index Rev_Index2 on #Rev(CORRECTED_CLAIM_ID,CLAIM_NUM)
	create  nonclustered index Rev_Index3 on #Rev(ADJSTD_CLAIM_ID,CLAIM_NUM)

	select sum(Total) as Total
	from
	(
		--Adjusted From and Reversal Still being Processed	
		select 
			count(*) as Total
		from	#Rev cf
			join CLAIM_FACT AdjToCF
				on cf.CORRECTED_CLAIM_ID = AdjToCF.CLAIM_ID
				and cf.CLAIM_NUM = AdjToCF.CLAIM_NUM
			join CLAIM_DIM AdjToCD
				on AdjToCF.CLAIM_KEY = AdjToCD.CLAIM_KEY
				and AdjToCD.REVERSAL_IND = 'N'

		where
			AdjToCD.STS_GRP <> 'Processed'
			and
			AdjToCD.STS_CD <> cf.STS_CD
		UNION ALL

		--Adjusted From and Reversal have been Processed
		select 
			count(*) as Total
		--INTO HPXR_STAGE.stage.TEMP_REVERSAL_WRONG_STATUS
		from	#Rev cf
			join CLAIM_FACT AdjToCF
				on cf.CORRECTED_CLAIM_ID = AdjToCF.CLAIM_ID
				and cf.CLAIM_NUM = AdjToCF.CLAIM_NUM
			join CLAIM_DIM AdjToCD
				on AdjToCF.CLAIM_KEY = AdjToCD.CLAIM_KEY
				and AdjToCD.REVERSAL_IND = 'N'
			join CLAIM_FACT AdjFrCF
				on cf.ADJSTD_CLAIM_ID = AdjFrCF.CLAIM_ID
				and cf.CLAIM_NUM = AdjFrCF.CLAIM_NUM
			join CLAIM_DIM AdjFrCD
				on AdjFrCF.CLAIM_KEY = AdjFrCD.CLAIM_KEY
				and AdjFrCD.REVERSAL_IND = 'N'
	
		where
			AdjToCD.STS_GRP = 'Processed'
			and
			AdjFrCD.STS_CD <> cf.STS_CD
	) foo

END
GO
