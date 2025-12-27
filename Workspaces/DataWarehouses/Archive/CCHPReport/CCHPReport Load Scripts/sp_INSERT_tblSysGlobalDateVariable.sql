USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblSysGlobalDateVariable]    Script Date: 10/27/2009 15:36:46 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblSysGlobalDateVariable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblSysGlobalDateVariable]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblSysGlobalDateVariable]    Script Date: 10/27/2009 15:36:46 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE  [dbo].[sp_INSERT_tblSysGlobalDateVariable]
@date datetime
as

TRUNCATE TABLE CCHPREPORT.dbo.tblSysGlobalDateVariable

INSERT INTO CCHPREPORT.dbo.tblSysGlobalDateVariable

SELECT @date
GO


