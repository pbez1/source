TRUNCATE TABLE CustomerContact.dbo.ContactPreference
GO

DECLARE @PreferenceTypeKey int
SELECT @PreferenceTypeKey = PreferenceTypeKey FROM PreferenceType WHERE PreferenceTypeID='EMAIL_NOTIFY'

INSERT INTO ContactPreference (ContactKey, PreferenceTypeKey, UserValueBool, ModifyDate)
SELECT 
	ContactKey,@PreferenceTypeKey,0,GETDATE()
FROM
	CustomerContact.dbo.Contact
WHERE
	ContactKey in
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
	-- unless they already have a EMAIL_NOTIFY preference
	AND ContactKey not in
	(
		SELECT
			ContactKey
		FROM
			ContactPreference
		WHERE
			PreferenceTypeKey = @PreferenceTypeKey
	)
