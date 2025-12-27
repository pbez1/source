

-- CLAIM_OVERRIDE Modifications:
-- =============================

-- Creating stage CDDO
IF OBJECT_ID (N'stage.CMC_CDDO_DNLI_OVR', N'U') IS NOT NULL
    DROP TABLE stage.CMC_CDDO_DNLI_OVR;
GO
CREATE TABLE [stage].[CMC_CDDO_DNLI_OVR]
(
	[CLCL_ID] [char](12) NOT NULL,
	[CDDL_SEQ_NO] [smallint] NOT NULL,
	[CDDO_OR_ID] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CDDO_OR_AMT] [money] NOT NULL,
	[CDDO_OR_VALUE] [varchar](30) NOT NULL,
	[CDDO_OR_DT] [datetime] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[CDDO_OR_USID] [char](10) NOT NULL,
	[CDDO_AUTO_GEN] [char](1) NOT NULL,
	[CDDO_LOCK_TOKEN] [smallint] NOT NULL
) 
GO


-- HPXR.dbo.CLAIM_OVERRIDE Orphaned Record Deletes
-- ** Add to s_m_CLAIM_OVERRIDE postSQL **
-- ===============================================

---- CDDO
--Delete HPXR.dbo.CLAIM_OVERRIDE
--From
--	HPXR.dbo.CLAIM_OVERRIDE AS H
--	Left Join FACETS.dbo.CMC_CDDO_DNLI_OVR AS F	
--		ON H.CLAIM_ID = F.CLCL_ID
--			AND H.CLAIM_NUM = F.CDDL_SEQ_NO
--			AND H.OVERRIDE_CD = F.CDDO_OR_ID
--Where
--	H.OVERRIDE_TYPE = 'CDDO'
--	AND F.CLCL_ID IS NULL
--
---- CDOR
--Delete HPXR.dbo.CLAIM_OVERRIDE
--From
--	HPXR.dbo.CLAIM_OVERRIDE AS H
--	Left Join FACETS.dbo.CMC_CDOR_LI_OVR AS F
--		ON H.CLAIM_ID = F.CLCL_ID
--			AND H.CLAIM_NUM = F.CDML_SEQ_NO
--			AND H.OVERRIDE_CD = F.CDOR_OR_ID
--Where
--	H.OVERRIDE_TYPE = 'CDOR'
--	AND F.CLCL_ID IS NULL
--
---- CLOR
--Delete HPXR.dbo.CLAIM_OVERRIDE
--From
--	HPXR.dbo.CLAIM_OVERRIDE AS H
--	Left Join FACETS.dbo.CMC_CLOR_CL_OVR AS F
--		ON H.CLAIM_ID = F.CLCL_ID
--			AND H.OVERRIDE_CD = F.CLOR_OR_ID
--Where
--	H.OVERRIDE_TYPE = 'CLOR'
--	AND F.CLCL_ID IS NULL