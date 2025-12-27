-- =============================================
-- Steve Thompson 2012-10-17
-- Update procedure for ContactMember due to new fields
-- New procedure to find contact by email address
-- =============================================
USE [CustomerContact]
GO
/****** Object:  StoredProcedure [dbo].[usp_ContactFindByEmailAddress]    Script Date: 10/17/2012 12:08:35 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_ContactFindByEmailAddress]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[usp_ContactFindByEmailAddress]
GO
/****** Object:  StoredProcedure [dbo].[usp_ContactMemberSelect]    Script Date: 10/17/2012 12:08:35 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_ContactMemberSelect]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[usp_ContactMemberSelect]
GO
/****** Object:  StoredProcedure [dbo].[usp_ContactMemberSelect]    Script Date: 10/17/2012 12:08:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_ContactMemberSelect]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'CREATE PROC [dbo].[usp_ContactMemberSelect] 
	@ContactKey INT
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  

	BEGIN TRAN

	SELECT [ContactKey], [MedicareFlag], [BusinessLine], [RelationCode], [RelationDescription], [LanguageCode], [LanguageDescription], [PrimaryMedicalCoverage], [PrimaryDentalCoverage], [MemberID1], [MemberID1Type], [MemberID2], [MemberID2Type], [ModifyDate], [GroupID], [HICN] 
	FROM   [dbo].[ContactMember] 
	WHERE  ([ContactKey] = @ContactKey OR @ContactKey IS NULL) 

	COMMIT
' 
END
GO
/****** Object:  StoredProcedure [dbo].[usp_ContactFindByEmailAddress]    Script Date: 10/17/2012 12:08:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[usp_ContactFindByEmailAddress]') AND type in (N'P', N'PC'))
BEGIN
EXEC dbo.sp_executesql @statement = N'
CREATE PROC [dbo].[usp_ContactFindByEmailAddress] 
	@Email varchar(50)
AS 
	SET NOCOUNT ON 
	SET XACT_ABORT ON  

	BEGIN TRAN

	SELECT [ContactKey], [ContactMasterKey], [ContactTypeKey], [SourceSystemTypeKey], [SourceSystemID], [UniversalID], [ContactName], [ContactStatus], [FirstName], [LastName], [MiddleName], [BirthDate], [Gender], [Prefix], [Suffix], [Credentials], [Phone], [MobilePhone], [Fax], [Email], [PreferredLanguage], [ModifyDate] 
	FROM   [dbo].[Contact] 
	WHERE  
		UPPER(Email) = UPPER(@Email)
		OR ContactKey in 
		(
			SELECT ContactKey 
			FROM 
				ContactPreference cp
				INNER JOIN PreferenceType pt on cp.PreferenceTypeKey = pt.PreferenceTypeKey
			WHERE
				pt.PreferenceTypeID=''RECV_EMAIL_ADDR''
				AND UPPER(cp.UserValueText) = UPPER(@Email)
		)
	COMMIT

' 
END
GO
