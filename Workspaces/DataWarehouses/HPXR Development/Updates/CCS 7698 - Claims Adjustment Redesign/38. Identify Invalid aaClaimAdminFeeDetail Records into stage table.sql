use HPXR

Select ClaimID,ClaimLineNo,SequenceNo
INTO #temp
From FACETS.dbo.aaClaimAdminFeeDetail AS C Inner Join FACETS.dbo.aaAdminFee AS A ON C.AdminFeeScheduleID = A.AdminFeeScheduleID AND C.AdminFeeFundID = A.AdminFeeFundID

EXCEPT

Select CLAIM_ID,CLAIM_NUM,CRME_SEQ_NO From dbo.CAPITATION_FACT AS CF Left Join dbo.CAPITATION_DIM AS CD ON CF.CAP_KEY = CD.CAP_KEY Where CRBD_BAT_ID = 'CLMADMBATCH'
order by ClaimID,ClaimLineNo,SequenceNo



select *
INTO HPXR_STAGE.stage.InvalidClaimAdminFeeDetailRecords
from #temp