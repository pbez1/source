USE OnBaseInterface
GO

/****** Object:  StoredProcedure [dbo].[aaspEM_ProviderAuditSevenDays]    Script Date: 12/06/2011 10:47:45 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[aaspEM_ProviderAuditSevenDays]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[aaspEM_ProviderAuditSevenDays]
GO


/****** Object:  StoredProcedure [dbo].[aaspEM_ProviderAuditSevenDays]    Script Date: 12/06/2011 10:47:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[aaspEM_ProviderAuditSevenDays]
	-- Add the parameters for the stored procedure here
	@startdate datetime
	,@enddate datetime
AS
--execute [dbo].[aaspEM_ProviderAuditSevenDays] '1/1/2013 00:00:00','12/31/2013 23:59:59'
-- ************************************************************************
-- Procedure Name: dbo.aaspEM_ProviderAuditSevenDays	
-- Description: Pulls in results that reflect the number of audits and if they were completed in seven days. 
--				This will be inserted into to be put into the Enterprise Metrics DW. 	
-- Creation Date: 2013-11-26
-- Copyright: PacificSource					
-- Written by: James Hanson				
--									
-- Change Log:						
-- Date: 		Author: 		Purpose:			
-- ==========================================================================
--	2013-11-26	James Hanson	Intial creation of sproc. 
--	2013-11-26	James Hanson	Replaced OnBaseDV with OnBaseQA so it works in QA
--
-- ************************************************************************


BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	set nocount on

;with CM3 AS
(
	SELECT distinct 
		t2.keyvalue as [CM: Contract ID]
		,t10.keyvalue as [CM: IW Form ID]
		,t6.keyvalue as [CM: IW Form Description]
		,t8.keyvalue as [CM: Service Rep]
		,convert(varchar(10),t9.keyvalue,110) as [CM: Proposal Effective Date]
		,t11.keyvalue as [CM: MA Proposal Effective Date]
		, t12.keyvalue as [CM: MC Proposal Effective Date]
		,t3.entrytime as EntryTime
		,t7.entrytime as ClosedTime
		,convert(varchar(10),t3.entrytime,110)  AS [CM: IW Audit (Agreement) Entry Time]
		,convert(varchar(10),t7.entrytime,110) AS [CM: IW Process Complete Entry Time]
		,CAST(CAST(DATEDIFF(hh, t3.entrytime, t7.entrytime) AS Decimal(9, 0))/ 24 AS Decimal(9, 0)) AS [Days to complete]
		,CASE 
			WHEN (CAST(CAST(DATEDIFF(hh, t3.entrytime, t7.entrytime) AS Decimal(9, 0)) / 24 AS Decimal(9, 0))) > 7 
				THEN 0
				ELSE 1
			END AS [Within Due Date (<= 7 Days)]
		,case 
			when (t4.entrytime > t3.entrytime) and (t4.entrytime < t7.entrytime) 
				then convert(varchar(10),t4.entrytime,110)  
			end as [Entered CM: IW Contract Questions Between Audit (Agreement) and Complete Date]
		,case 
			when (t5.entrytime > t3.entrytime) and (t5.entrytime < t7.entrytime) 
				then convert(varchar(10),t5.entrytime,110)  
			end as [Entered CM: IW Agreement Set Up Between Audit (Agreement) and Complete Date]
		,useraccount.realname AS [Completed By]

	FROM OnBaseQA.hsi.doctype AS t0 
		INNER JOIN OnBaseQA.hsi.itemdata AS t1 ON t0.itemtypenum = t1.itemtypenum 
		INNER JOIN
			(SELECT     itemnum, entrytime
			FROM          OnBaseQA.hsi.wflog
			WHERE      (statenum = 1297)) AS t3 
			ON t1.itemnum = t3.itemnum 
		inner JOIN
			(SELECT     itemnum, entrytime
			FROM          OnBaseQA.hsi.wflog AS wflog_1
			WHERE      (statenum = 713)) AS t4 
			ON t1.itemnum = t4.itemnum 
		INNER JOIN
			(SELECT     itemnum, entrytime
			FROM          OnBaseQA.hsi.wflog AS wflog_1
			WHERE      (statenum = 709)) AS t5 
			ON t1.itemnum = t5.itemnum 
		INNER JOIN
			(SELECT     itemnum, entrytime, usernum
			FROM          OnBaseQA.hsi.wflog AS wflog_2
			WHERE      (statenum = 568)) AS t7 
			ON t1.itemnum = t7.itemnum 
		INNER JOIN [OnBaseQA].hsi.useraccount 
			ON t7.usernum = useraccount.usernum 
		inner JOIN
			(SELECT     keytypenum, itemnum, keyvalue
			FROM          (SELECT     236 AS keytypenum, itemnum, keyvaluesmall AS keyvalue
									FROM          OnBaseQA.hsi.keyitem236) AS t0_1) AS t2 
			ON t1.itemnum = t2.itemnum
		inner JOIN
			(SELECT     keytypenum, itemnum, keyvalue
			FROM          (SELECT     362 AS keytypenum, itemnum, keyvaluechar AS keyvalue
									FROM          OnBaseQA.hsi.keyitem362) AS t0_2) AS t6 
			ON t1.itemnum = t6.itemnum 
		inner JOIN
			(SELECT     keytypenum, itemnum, keyvalue
			FROM          (SELECT     263 AS keytypenum, itemnum, keyvaluechar AS keyvalue
									FROM          OnBaseQA.hsi.keyitem263) AS t0_3) AS t8 
			ON t1.itemnum = t8.itemnum 
		left outer JOIN
			(SELECT     keytypenum, itemnum, keyvalue
			FROM          (SELECT     317 AS keytypenum, itemnum, keyvaluedate AS keyvalue
									FROM          OnBaseQA.hsi.keyitem317) AS t0_4) AS t9 
			ON t1.itemnum = t9.itemnum 
		left outer JOIN
			(SELECT     keytypenum, itemnum, keyvalue
			FROM          (SELECT     309 AS keytypenum, itemnum, keyvaluesmall AS keyvalue
									FROM          OnBaseQA.hsi.keyitem309) AS t0_4) AS t10 
			ON t1.itemnum = t10.itemnum 
		left outer JOIN
			(SELECT     keytypenum, itemnum, keyvalue
			FROM          (SELECT     476 AS keytypenum, itemnum, keyvaluedate AS keyvalue
									FROM          OnBaseQA.hsi.keyitem476) AS t0_4) AS t11 
			ON t1.itemnum = t11.itemnum 
		left outer JOIN
			(SELECT     keytypenum, itemnum, keyvalue
			FROM          (SELECT     614 AS keytypenum, itemnum, keyvaluedate AS keyvalue
									FROM          OnBaseQA.hsi.keyitem614) AS t0_4) AS t12 
			ON t1.itemnum = t12.itemnum 
	WHERE     
		(t0.itemtypenum = 252) 
		AND (t1.status + 0 = 0) 
		AND (t3.entrytime  between @startdate and  @enddate)
)
select 
	256 as MeasureID
	,sum([Within Due Date (<= 7 Days)]) as NumeratorValue
	,count(*) as DenominatorValue
	,'Service Rep' as [AttributeName1]	--name of field to display (e.g. Member Name)
	,'72' as [AttributeSourceInfo1]	--use the code reference from MDS
	,[CM: Service Rep] as [AttributeValue1] 	--actual vaule of attribute (e.g. "John Dough")
	
	,'Entry DateTime' as [AttributeName2]	--name of field to display (e.g. Member Name)
	,'73' as [AttributeSourceInfo2]	--use the code reference from MDS
	,convert(varchar(255),EntryTime,121) as [AttributeValue2] 	--actual vaule of attribute (e.g. "John Dough")

	,'Closed DateTime' as [AttributeName3]	--name of field to display (e.g. Member Name)
	,'74' as [AttributeSourceInfo3]	--use the code reference from MDS
	,convert(varchar(255),ClosedTime,121) as [AttributeValue3] 	--actual vaule of attribute (e.g. "John Dough")

	,'Days to Complete' as [AttributeName4]	--name of field to display (e.g. Member Name)
	,'0' as [AttributeSourceInfo4]	--use the code reference from MDS
	,[Days to complete] as [AttributeValue4] 	--actual vaule of attribute (e.g. "John Dough")


	
	,@startdate as [PeriodDateStart]
	,@enddate as [PeriodDateEnd]
	,0 as Deleted
	,null as Comments
from CM3
group by [CM: Service Rep],EntryTime,ClosedTime,[Days to complete]

	
END


GO


