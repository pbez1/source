
USE CustomerContact
GO

-- =============================================
-- Steve Thompson 2012-08-03
-- One time operation to roll back ContactPreferences
-- that automatically black list all non-ps employess
-- =============================================
DECLARE @PreferenceTypeKey int
SELECT @PreferenceTypeKey = PreferenceTypeKey FROM PreferenceType WHERE PreferenceTypeID='EMAIL_NOTIFY'

DELETE ContactPreference
WHERE
	PreferenceTypeKey = @PreferenceTypeKey
	AND ContactKey in
	(
		-- get all contacts that are not a PS employee or inactive
		SELECT distinct ContactKey
		FROM
		(
			SELECT ContactKey from CustomerContact.dbo.Contact where
			SourceSystemID NOT IN
			(
				-- PS employees
				select MEM_DERIVED_ID from HPXR.dbo.MEMBER_DIM
				where GRP_SRCKEY=5498 and RELAT_CD='M' 
			)
			UNION ALL
			SELECT ContactKey from CustomerContact.dbo.Contact WHERE ContactStatus='Inactive'
		) as t1	
	)
GO
