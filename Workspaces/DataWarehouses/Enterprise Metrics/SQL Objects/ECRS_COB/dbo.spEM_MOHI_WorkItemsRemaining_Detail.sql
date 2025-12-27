USE [ECRS_COB]
GO

/****** Object:  StoredProcedure [dbo].[[spEM_MOHI_WorkItemsRemaining_Detail]]    Script Date: 11/13/2012 4:06:47 PM ******/
DROP PROCEDURE [dbo].[spEM_MOHI_WorkItemsRemaining_Detail]
GO

/****** Object:  StoredProcedure [dbo].[[spEM_MOHI_WorkItemsRemaining_Detail]]    Script Date: 11/13/2012 4:06:47 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE procedure [dbo].[spEM_MOHI_WorkItemsRemaining_Detail]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

   --exec [spEM_MOHI_WorkItemsRemaining_Detail]
/*
Letters to Print = 257 (haven't added yet)
xNEW COB = 256 (I show 256)
xVerify Facets COB = 32 (I show 32)
Member Not Found in Facets = 56 (haven't added yet), status flag
xRequires ECRS Submission = 0 (I show 0)
xWaiting for ECRS Response = 245 (I show 245)
Waiting for Members Reponse = 328 (I show 71)
Facets COB Possible = 24 (I show 0)	--HICN compare, count distinct members in Facets COB but not in MOHI
MOHI Status Mismatches = 95 (I show 87)
xCOB Validity Indicator = N = 0 (I show 0)
xCOB Validity Indicator = Y = 0(I show 0)
*/

select distinct
	mem.HIC_NUM
INTO #HPXRCOB
from [dbo].[HPXR_Member] mem
	join [HPXR_MemberCob] cob
		on mem.MEM_KEY = cob.MEM_KEY



select
	*
INTO #TotalWorkItems
from
(	
	select distinct
		case 
			--when MemberActionStatus = 'WaitingResponse'
			--	then 'Waiting for Member Response'
			when MspStatus = 'NewCob' and UserActionStatus = 'NotReviewed'
				then 'New COB'
			when MspStatus = 'VerifyHMSCob' and UserActionStatus = 'NotReviewed'
				then 'Verify Facets COB'
			when MspStatus = 'MemberNotInHMS'
				then 'Member Not Found in Facets'
			when UserActionStatus = 'RequiresECRSSubmission'
				then 'Requires ECRS Submission'
			when UserActionStatus = 'SubmittedtoEcrsbyPhone' OR UserActionStatus = 'SubmittedtowebEcrs'
				then 'Waiting for ECRS Reponse'
			
			when MspStatus = 'COBnotValid'
				then 'COB Validity Indicator=N'
			when MspStatus = 'COBdelete'
				then 'COB Delete Indicator=Y'
			--MOHI Status Mismatch
			when UserActionStatus = 'NotReviewed' and HMSActionStatus = 'AddedToHMS'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'NotReviewed' and HMSActionStatus = 'ModifiedInHMS'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'NotReviewed' and HMSActionStatus = 'TermedInHMS'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'NotReviewed' and COBCResponseActionStatus = 'InProgress'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'NotReviewed' and COBCResponseActionStatus = 'COBCApproved'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'NotReviewed' and COBCResponseActionStatus = 'COBCDenied'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'Accepted' and HMSActionStatus = 'NoAction'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'Ignored' and HMSActionStatus = 'AddedToHMS'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'Ignored' and HMSActionStatus = 'ModifiedInHMS'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'Ignored' and HMSActionStatus = 'TermedInHMS'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'RequireECRSSubmission' and COBCResponseActionStatus = 'InProgress'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'RequireECRSSubmission' and COBCResponseActionStatus = 'COBCApproved'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'RequireECRSSubmission'  and COBCResponseActionStatus = 'COBCDenied'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'SubmittedToECRSbyPhone' and COBCResponseActionStatus = 'COBCApproved'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'SubmittedToECRSbyPhone' and COBCResponseActionStatus = 'COBCDenied'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'SubmittedToWebECRS' and COBCResponseActionStatus = 'COBCApproved'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'SubmittedToWebECRS' and COBCResponseActionStatus = 'COBCDenied'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'ECRSTransactionComplete' and COBCResponseActionStatus = 'InProgress'
				then 'MOHI Status Mismatch'
			when UserActionStatus = 'ECRSTransactionComplete' and COBCResponseActionStatus = 'COBCNoResponse'
				then 'MOHI Status Mismatch'
			--when exists (select 1 from #HPXRCOB hpxrCob where OHI_CmsOhi.HICN = hpxrCOB.HIC_NUM) and MSPStatus <> 'Duplicate' then 'Facets COB Possible Delete'
				
		else '?'
		end as Queue
		,OHI_CmsOhi.HICN
		,CMSOhiId
		--,MspStatus
		--,UserActionStatus
		--,HMSActionStatus
		--,COBCResponseActionStatus
	from dbo.OHI_CmsOhi	
	
	--where HICN = '519463483A'	
) foo
where
		Queue <> '?'

UNION ALL
select 'Facets COB Possible Delete' as Queue, HIC_NUM as HICN,NULL as CMSOhiId
from #HPXRCOB hpxrCOB
where HIC_NUM not in
(
	select HICN
	from OHI_CmsOhi
)
order by [Queue]

declare @currDate datetime
set @currDate = getdate()


select 
	 case Queue
		when 'New COB' then 9
		when 'Verify Facets COB' then 10
		when 'Member Not Found in Facets' then 11
		when 'Requires ECRS Submission' then 12
		when 'Facets COB Possible Delete' then 13
		when 'COB Validity Indicator=N' then 14
		when 'COB Delete Indicator=Y' then 15
		when 'MOHI Status Mismatch' then 16
		when 'TOTAL'  then 17
		when 'Waiting for ECRS Reponse' then 18
	end as Measure_Definition_sysid
	 ,1 as Numerator
	 ,Null as Denominator
	 ,'HICN' as AttributeName1
	 ,1 as AttributeSourceInfo1
	 ,rtrim(HICN) as AttributeValue1
	,'CMS OHI ID:' as AttributeName2
	 ,2 as AttributeSourceInfo2
	 ,rtrim(CMSOhiId) as AttributeValue2
	 --,'Snapshot' as SpanType
	 ,@currDate as PeriodDateStart
	 ,@currDate as PeriodDateEnd
	 --,convert(datetime,convert(varchar,@currDate,112)) as PeriodDateStart
	 --,convert(datetime,convert(varchar,@currDate,112)) as PeriodDateEnd
	 --,convert(time,@currDate,112) as PeriodDateStart
	 --,convert(time,@currDate,112) as PeriodDateEnd
	 ,0 as Deleted
	 ,'Test' as Comments
INTO #WorkItemsDetails
from #TotalWorkItems
UNION ALL

select 
	 17 as Measure_Definition_sysid	--Total
	 ,1 as Numerator
	 ,Null as Denominator
	 ,'HICN' as AttributeName1
	 ,1 as AttributeSourceInfo1
	 ,rtrim(HICN) as AttributeValue1
	,'CMS OHI ID:' as AttributeName2
	 ,2 as AttributeSourceInfo2
	 ,rtrim(CMSOhiId) as AttributeValue2
	 --,'Snapshot' as SpanType
	 ,@currDate as PeriodDateStart
	 ,@currDate as PeriodDateEnd
	
	 ,0 as Deleted
	 ,'Test' as Comments
from #TotalWorkItems

select *
from #WorkItemsDetails
UNION ALL
--add blank record if no data exists for measure
--1
select 
	foo.Measure_ID
	,	0
	,NULL
	,'No Data for Measure' as AttributeName1
	,0 AttributeSourceInfo1
	,'No Data for Measure' as AttributeValue1
	,NULL as AttributeName2
	,NULL AttributeSourceInfo2
	,NULL AttributeValue2

	,@currDate as PeriodDateStart
	,@currDate as PeriodDateEnd
	 ,0 as Deleted
	 ,'Test' as Comments
from 
	(
		select 9 as Measure_ID
		UNION
		select 10 as Measure_ID
		UNION
		select 11 as Measure_ID
		UNION
		select 12 as Measure_ID
		UNION
		select 13 as Measure_ID
		UNION
		select 14 as Measure_ID
		UNION
		select 15 as Measure_ID
		UNION
		select 16 as Measure_ID
		UNION
		select 17 as Measure_ID
		UNION 
		select 18 as Measure_ID
	) foo
where Measure_ID not in (select distinct isnull(Measure_Definition_sysid,-1) from #WorkItemsDetails)
order by Measure_Definition_sysid


drop table #HPXRCOB
drop table #TotalWorkItems
drop table #WorkItemsDetails

END



GO


