USE [OnBasePreLoad]
GO

/****** Object:  StoredProcedure [dbo].[spExtractEOBInfo]    Script Date: 04/27/2012 14:24:29 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spExtractEOBInfo]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[spExtractEOBInfo]
GO

USE [OnBasePreLoad]
GO

/****** Object:  StoredProcedure [dbo].[spExtractEOBInfo]    Script Date: 04/27/2012 14:24:29 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


create proc [dbo].[spExtractEOBInfo] 
AS

DECLARE @PrevRunDateTime DATETIME
DECLARE @CurrRunDateTime DATETIME

SELECT @PrevRunDateTime = LastRunDate FROM dbo.EOBFixLastRunDate
SET @CurrRunDateTime = GETDATE()

SELECT	itemdata.itemnum as OBDocID, 
		doctype.itemtypename AS [Document Type], 
		cast(substring(keyitem103.keyvaluechar,1,9) as char(9)) AS MemberID, 
		cast(substring(keyitem104.keyvaluechar,1,12) as char(12)) AS ClaimNumber,
		keyitem121.keyvaluedate AS PaymentDate, 
		keyitem108.keyvaluechar AS GroupNumber, 
		itemdata.datestored, 
		keyitem120.keyvaluechar AS CheckNumber
FROM    OnBase.hsi.itemdata as itemdata
INNER JOIN	OnBase.hsi.doctype as doctype ON itemdata.itemtypenum = doctype.itemtypenum 
FULL OUTER JOIN OnBase.hsi.keyitem104 as keyitem104 ON itemdata.itemnum = keyitem104.itemnum 
FULL OUTER JOIN OnBase.hsi.keyitem103 as keyitem103 ON itemdata.itemnum = keyitem103.itemnum 
FULL OUTER JOIN OnBase.hsi.keyitem121 as keyitem121 ON itemdata.itemnum = keyitem121.itemnum 
FULL OUTER JOIN OnBase.hsi.keyitem108 as keyitem108 ON itemdata.itemnum = keyitem108.itemnum 
FULL OUTER JOIN OnBase.hsi.keyitem120 as keyitem120 ON itemdata.itemnum = keyitem120.itemnum
WHERE (doctype.itemtypename LIKE 'CLM: EOB%') 
AND (itemdata.datestored >= @PrevRunDateTime)
AND (itemdata.datestored <= @CurrRunDateTime)
--ORDER BY itemdata.itemnum, claimnumber

UPDATE dbo.EOBFixLastRunDate
SET LastRunDate = @CurrRunDateTime




GO


