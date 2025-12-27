
-- Add_stage_ClaimAdminFeeDetail_DeniedClaimInd.sql
-- Script to add new column to align source and target
-- 2/2/2013 JEP

USE HPXR
GO

ALTER TABLE stage.ClaimAdminFeeDetail
ADD DeniedClaimInd char(1) NULL
GO


-- 2/25/2013 JEP - Resetting Validation Test definitions

--Select * From dbo.TEST_LIBRARY Where QUERY_CMD_01 like '%AdminFee%'

Update dbo.TEST_LIBRARY
Set DATA_SOURCE_KEY = 1, PRIMARY_TABLE = 'aaClaimAdminFeeDetail', QUERY_CMD_01 = 'Select Count(*) From dbo.aaClaimAdminFeeDetail AS C Inner Join dbo.aaAdminFee AS A ON C.AdminFeeScheduleID = A.AdminFeeScheduleID AND C.AdminFeeFundID = A.AdminFeeFundID'
Where TEST_LIBRARY_KEY = 2030

Update dbo.TEST_LIBRARY
Set DATA_SOURCE_KEY = 1, PRIMARY_TABLE = 'aaClaimAdminFeeDetail', QUERY_CMD_01 = 'Select Sum(PaidAmt) From dbo.aaClaimAdminFeeDetail AS C Inner Join dbo.aaAdminFee AS A ON C.AdminFeeScheduleID = A.AdminFeeScheduleID AND C.AdminFeeFundID = A.AdminFeeFundID'
Where TEST_LIBRARY_KEY = 2032

Update dbo.TEST_LIBRARY
Set DATA_SOURCE_KEY = 1, PRIMARY_TABLE = 'aaAdminFeeDetail', QUERY_CMD_01 = 'SELECT Count(*) FROM dbo.aaAdminFee AS AdminFee Inner Join dbo.aaAdminFeeDetail AS AdminFeeDetail ON AdminFeeDetail.AdminFeeScheduleID = AdminFee.AdminFeeScheduleID AND AdminFeeDetail.AdminFeeFundID = AdminFee.AdminFeeFundID'
Where TEST_LIBRARY_KEY = 2040

Update dbo.TEST_LIBRARY
Set DATA_SOURCE_KEY = 1, PRIMARY_TABLE = 'aaAdminFeeDetail', QUERY_CMD_01 = 'SELECT Sum(AdminFeeAmount) FROM dbo.aaAdminFee AS AdminFee Inner Join dbo.aaAdminFeeDetail AS AdminFeeDetail ON AdminFeeDetail.AdminFeeScheduleID = AdminFee.AdminFeeScheduleID AND AdminFeeDetail.AdminFeeFundID = AdminFee.AdminFeeFundID'
Where TEST_LIBRARY_KEY = 2042

