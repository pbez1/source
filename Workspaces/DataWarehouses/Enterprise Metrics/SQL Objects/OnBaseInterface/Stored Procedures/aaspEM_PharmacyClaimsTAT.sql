USE OnBaseInterface
GO

/****** Object:  StoredProcedure [dbo].[aaspEM_PharmacyClaimsTAT]    Script Date: 12/06/2011 10:47:45 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[aaspEM_PharmacyClaimsTAT]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[aaspEM_PharmacyClaimsTAT]
GO


/****** Object:  StoredProcedure [dbo].[aaspEM_PharmacyClaimsTAT]    Script Date: 12/06/2011 10:47:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[aaspEM_PharmacyClaimsTAT]
	-- Add the parameters for the stored procedure here
	@startDateTime datetime
	,@endDateTime datetime
AS
--execute [dbo].[aaspEM_PharmacyClaimsTAT] '7/1/2013 00:00:00','7/31/2013 23:59:59'
-- ************************************************************************
-- Procedure Name: dbo.aaspEM_PharmacyClaimsTAT	
-- Description: Pulls in results that reflect the average turn around time for Member Submitted Pharmacy Claims 
--				This will be inserted into to be put into the Enterprise Metrics DW. 	
-- Creation Date: 2014-01-10
-- Copyright: PacificSource					
-- Written by: James Hanson				
--									
-- Change Log:						
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
-- 2014-01-10	James Hanson	Intial creation of sproc. 
-- 2014-01-13	James Hanson	Added aa prefix to sproc named, updated to point to QA database.
-- 2014-02-03	James Hanson	Updated db reference to be Prod, not QA
--
-- ************************************************************************


BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	set nocount on

select
	7 as MeasureID
	,sum(DaysToComplete) as NumeratorValue
	,count(*) as DenominatorValue
	,@startDateTime as [PeriodDateStart]
	,@endDateTime as [PeriodDateEnd]
	,0 as Deleted
	,null as Comments

from
(
	SELECT distinct
		isnull(
			convert(datetime,t2.keyvalue)	--Received Date
			,convert(datetime,itemdata.datestored)	--If Received Date is null then use Date Stored (some OnBaseQA docs that are manually entered (RJ) will not have Received Dates)
		) AS [Received Date]	
		,rtrim(t3.keyvalue) AS Claim#
		,convert(datetime,itemdata.datestored) as DateStored
		,convert(datetime,t5.entrytime) AS CompletedDate
		,rtrim(t4.keyvalue) as Queue
		,CASE WHEN t5.statenum = 109 THEN 'CLM:  Complete  (CO, PSA)' WHEN t5.statenum = 296 THEN 'CLM:  Complete  (CO, EMP)' END AS [To Queue]
		,rtrim(itemdata.itemnum) as ItemNum
		,CAST(CAST(DATEDIFF(hh, itemdata.datestored, t5.entrytime) AS Decimal(9, 0)) 
						  / 24 AS Decimal(9, 0)) AS DaysToComplete

		--,rtrim(CardHolderNumber.keyvalue) as CardHolderID
	FROM OnBase.hsi.itemdata with (nolock)
		LEFT OUTER JOIN
		(
			SELECT     keytypenum, itemnum, keyvalue
			FROM          
			(
				SELECT     102 AS keytypenum, itemnum, keyvaluedate AS keyvalue
				FROM          OnBase.hsi.keyitem102 with (nolock)
			) AS k0_2
		) AS t2 ON itemdata.itemnum = t2.itemnum 
		LEFT OUTER JOIN
		(
			SELECT     keytypenum, itemnum, keyvalue
			FROM          
			(
				SELECT     104 AS keytypenum, itemnum, keyvaluechar AS keyvalue
				FROM          OnBase.hsi.keyitem104 with (nolock)
			) AS k0_1
		) AS t3 ON itemdata.itemnum = t3.itemnum 
		LEFT OUTER JOIN
		(
			SELECT     keytypenum, itemnum, keyvalue
			FROM          
			(
				SELECT     149 AS keytypenum, itemnum, keyvaluechar AS keyvalue
				FROM          OnBase.hsi.keyitem149 with (nolock)
			) AS k0_2_1
		) AS t4 ON itemdata.itemnum = t4.itemnum 
		LEFT OUTER JOIN
		(
			SELECT     keytypenum, itemnum, keyvalue
			FROM          
			(
				SELECT     103 AS keytypenum, itemnum, keyvaluechar AS keyvalue
				FROM          OnBase.hsi.keyitem103 with (nolock)
			) AS ki103
		) AS CardHolderNumber ON itemdata.itemnum = CardHolderNumber.itemnum 
		LEFT OUTER JOIN
		(
			SELECT     itemnum, entrytime, statenum
			FROM          OnBase.hsi.wflog AS wflog_1 with (nolock)
			WHERE      (statenum IN (296, 109))
		) AS t5 ON itemdata.itemnum = t5.itemnum
	WHERE     
		convert(datetime,t5.entrytime) between @startDateTime and @endDateTime --Date Paid
		AND (t5.statenum IN (296, 109)) 
		AND (t4.keyvalue IN ('RA', 'RB', 'RJ', 'RD', 'RE', 'RH', 'RC', 'CH')) 
		and len(rtrim(t3.keyvalue)) = 12	--Needs to be a 12 digit ID (represent CLAIM_ID in Facets). This gets rid of all the extra junk data
		and rtrim(t3.keyvalue) like '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'	--All Digits

) foo



	
END


GO


