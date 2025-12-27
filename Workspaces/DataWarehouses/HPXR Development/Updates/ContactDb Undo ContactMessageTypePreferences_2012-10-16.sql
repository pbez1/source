-- =============================================
-- Steve Thompson 2012-10-16
-- Undo ContactMessageTypePreferences set during
-- employee only trial of Email EOBs
-- =============================================

DELETE ContactMessageTypePreference
WHERE
	MessageTypeCode='EOB'
	AND ContactKey NOT IN
	(
		SELECT ContactKey from CustomerContact.dbo.Contact where
		SourceSystemID IN
		(
			-- PS employees
			select MEM_DERIVED_ID from HPXR.dbo.MEMBER_DIM
			where GRP_SRCKEY=5498 and RELAT_CD='M' 
		)
	)
