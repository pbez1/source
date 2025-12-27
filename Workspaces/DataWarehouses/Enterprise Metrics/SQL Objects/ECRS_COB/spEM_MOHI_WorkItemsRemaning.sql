USE [ECRS_COB]
GO

/****** Object:  StoredProcedure [dbo].[spEM_MOHI_WorkItemsRemaning]    Script Date: 9/6/2012 11:29:18 AM ******/
DROP PROCEDURE [dbo].[spEM_MOHI_WorkItemsRemaning]
GO

/****** Object:  StoredProcedure [dbo].[spEM_MOHI_WorkItemsRemaning]    Script Date: 9/6/2012 11:29:18 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [dbo].[spEM_MOHI_WorkItemsRemaning]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

   --exec [spEM_MOHI_WorkItemsRemaning]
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

select 
	mem.HIC_NUM
INTO #HPXRCOB
from [dbo].[HPXR_Member] mem
	join [HPXR_MemberCob] cob
		on mem.MEM_KEY = cob.MEM_KEY



select
	[Queue]
	,COUNT(distinct CMSOhiId) as Cnt
INTO #TotalWorkItems
from
(	
	select 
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
		,CMSOhiId
		,MspStatus
		,UserActionStatus
		,HMSActionStatus
		,COBCResponseActionStatus
	from dbo.OHI_CmsOhi	
	
	--where HICN = '519463483A'	
) foo
where
		Queue <> '?'
group by [Queue]

UNION ALL
select 'Facets COB Possible Delete' as Queue, count(*) as Cnt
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
	-- ,Cnt as ResultValue
	 ,Cnt as Numerator
	 ,1 as Denominator
	 --,'Snapshot' as SpanType
	 ,convert(datetime,convert(varchar,@currDate,112)) as PeriodDateStart
	 ,convert(datetime,convert(varchar,@currDate,112)) as PeriodDateEnd
	-- ,NULL as InsertDate
	 --,NULL as UpdateDate
	 ,0 as Deleted
	 ,'Test' as Comments
from 
(
	select Queue,sum(Cnt) as Cnt
	from
	(
		select Queue,Cnt
		from  #TotalWorkItems
		--add in a 0 for each value to make sure that something gets returned if no open items exist for said queue
		UNION
		select 'New COB' as Queue,0 as Cnt
		UNION
		select 'Verify Facets COB' as Queue,0 as Cnt
		UNION
		select 'Member Not Found in Facets' as Queue,0 as Cnt
		UNION
		select 'Requires ECRS Submission' as Queue,0 as Cnt
		UNION
		select 'Facets COB Possible Delete' as Queue,0 as Cnt
		UNION
		select 'COB Validity Indicator=N' as Queue,0 as Cnt
		UNION
		select 'COB Delete Indicator=Y' as Queue, 0 as Cnt
		UNION
		select 'MOHI Status Mismatch' as Queue,0 as Cnt
		UNION
		select 'Facets COB Possible Delete' as Queue, 0 as Cnt
		UNION
		select 'Waiting for ECRS Reponse'  as Queue, 0 as Cnt
		UNION
		select
			'TOTAL' as Queue
			,sum(Cnt) as ResultValue
		from #TotalWorkItems
		
	) fooyou
	Group by Queue
) foo



drop table #HPXRCOB
drop table #TotalWorkItems

END


GO


