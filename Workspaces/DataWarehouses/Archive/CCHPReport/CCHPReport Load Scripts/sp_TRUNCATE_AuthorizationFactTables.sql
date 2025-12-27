USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_TRUNCATE_FactTables]    Script Date: 03/18/2009 11:28:44 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_TRUNCATE_AuthorizationFactTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_TRUNCATE_AuthorizationFactTables]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_TRUNCATE_AuthorizationFactTables]
	
AS

BEGIN




TRUNCATE TABLE dbo.tblFactAuthorization

TRUNCATE TABLE dbo.tblFactAuthorizationLine



END












