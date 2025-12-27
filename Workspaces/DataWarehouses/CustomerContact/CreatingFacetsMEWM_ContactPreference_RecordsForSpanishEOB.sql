
USE CustomerContact
GO

-- ====================================================================
-- Inserting Spanish Language ContactPreference Record from FACETS MEWM
-- ====================================================================

Insert Into dbo.ContactPreference 
(
	ContactKey
	,PreferenceTypeKey
	,UserValueText
	,UserValueBool
	,UserValueNumeric
	,UserValueDate
	,UserValueBinary
	,ModifyDate
)
Select
	C.ContactKey
	,(Select PreferenceTypeKey From dbo.PreferenceType Where PreferenceTypeID = 'MSSG_LANG_ES') AS PreferenceTypeKey
	,NULL AS UserValueText
	,1 AS UserValueBool
	,NULL AS UserValueNumeric
	,NULL AS UserValueDate
	,NULL AS UserValueBinary
	,GetDate() ModifyDate
From 
	dbo.Contact AS C
		Inner Join dbo.ContactMember AS CM
			ON C.ContactKey = CM.ContactKey
Where
	CM.MemberID1 IN
		(
			Select 
				MEWM.MEME_CK
			From 
				FACETS.dbo.CMC_MEWM_ME_MSG AS MEWM 
					Inner Join FACETS.dbo.CMC_WMDS_DESC AS WMDS 
						ON MEWM.WMDS_SEQ_NO = WMDS.WMDS_SEQ_NO 
							AND WMDS.WMDS_REC_TYPE = 'MEME'
			Where
				MEWM.MEWM_TERM_DT ='12/31/9999'
				AND MEWM.WMDS_SEQ_NO = '5021'		--MEME-05021: Spanish EOB requested by member                           
		)
GO



-- Spanish EOB MEWM Detail
---------------------------

--Select 
--	MEWM.MEME_CK
--	,MEWM.WMDS_SEQ_NO
--	,MEWM.MEWM_EFF_DT
--	,MEWM.MEWM_TERM_DT
--	,AMEWM.HIST_CREATE_DTM
--	--,AMEWM.HIST_PHYS_ACT_CD
--	--,MEWM.MEWM_MCTR_TRSN
--	--,MCTR.MCTR_DESC
--	,MEWM.GRGR_CK
--	--,WMDS.WMDS_TEXT1
--	--,WMDS.WMDS_TEXT2
--	,RTRIM(WMDS.WMDS_TEXT1) + ' ' + RTRIM(WMDS.WMDS_TEXT2) AS WMDS_TEXT
--	,AMEWM.MEWM_TERM_DT
--	,AMEWM.GRGR_CK
--From 
--	FACETS.dbo.CMC_MEWM_ME_MSG AS MEWM 
--		Inner Join FACETS.dbo.CMC_WMDS_DESC AS WMDS 
--			ON MEWM.WMDS_SEQ_NO = WMDS.WMDS_SEQ_NO 
--				AND WMDS.WMDS_REC_TYPE = 'MEME'
--		--Left Join FACETS.dbo.CMC_MCTR_CD_TRANS AS MCTR
--		--	ON MEWM.MEWM_MCTR_TRSN = MCTR.MCTR_VALUE
--		--		AND MCTR.MCTR_ENTITY = 'MEWM' 
--		--		AND MCTR.MCTR_TYPE = 'TRSN'
--		Inner Join FACETS.audit.CMC_MEWM_ME_MSG AS AMEWM
--			ON MEWM.MEME_CK = AMEWM.MEME_CK
--				AND MEWM.MEWM_EFF_DT = AMEWM.MEWM_EFF_DT
--				AND MEWM.WMDS_SEQ_NO = AMEWM.WMDS_SEQ_NO
--Where
--	MEWM.MEWM_TERM_DT ='12/31/9999'
--	AND AMEWM.HIST_PHYS_ACT_CD = 'I'
--	AND MEWM.WMDS_SEQ_NO = '5021'		--MEME-05021: Spanish EOB requested by member                           
--Order By
--	MEWM.MEME_CK
--	,MEWM.WMDS_SEQ_NO
--	,MEWM.MEWM_EFF_DT


