USE [ReportAux];
GO

IF EXISTS(SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spEM_InTouchForEmployers]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[spEM_InTouchForEmployers]
GO

SET ANSI_NULLS OFF;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [dbo].[spEM_InTouchForEmployers]
  (@pStartDate DATETIME
  ,@pEndDate   DATETIME)
AS
--exec [spEM_InTouchForEmployers] '11/1/2017','11/30/2017'
BEGIN
-- Testing
--DECLARE @pStartDate DATETIME, @pEndDate DATETIME;
--SET @pStartDate = '01-01-2017';
--SET @pEndDate = '09-18-2017';
-- /Testing


/**************************************************************************************************
 * PROCEDURE: spEM_InTouchForEmployers
 * PURPOSE  : Enterprise Metrics InTouch for Employers (ITE) Queries.
 * CREATED  : Henderson, 09/08/2016
 *-------------------------------------------------------------------------------------------------
 * MODIFIED DATE  VERSION AUTHOR    DESCRIPTION
 *-------------------------------------------------------------------------------------------------
 *
**************************************************************************************************/

/* Constants */

DECLARE @vITEAssemblyName VARCHAR(50)= 'PacificSource.Employers.Website';


/* Metric Variables */

DECLARE
-- How many active groups have at least one active user?
@vITEActiveRegisteredGroups INT

-- Audit Total
, @vITEAllEvents INT

-- ITE User Activity Metrics
, @vITEActiveUsers INT, @vITEUserSignIns INT, @vITEUserUpdates INT, @vITEUserRegistrations INT, @vITEUserPasswordResets INT, @vITEUserPasswordChanges INT

-- ITE Enrollment Activity Metrics
, @vITENewHireFamilyEnrollments INT, @vITEFamilyTerminations INT, @vITESubscriberNameMaritalStatusUpdates INT, @vITESubscriberAddressUpdates INT, @vITEFamilyReinstates INT, @vITEDependentAdds INT, @vITEDependentTerms INT

-- ITE Other Metrics
, @vITEBulkTempIDCardDownloads INT, @vITEIndividualTempIDCardRequests INT, @vITEIndividualIDCardOrders INT, @vITEDemoSignIns INT, @vITEPlanMaterialDownloads INT, @vITEEOBDownloads INT, @vITEBillDownloads INT, @vITEDynamicReportCreations INT, @vITECustomReportDownloads INT, @vITEDynamicReportDownloads INT, @vITESubgroupPayments INT, @vITEMimicSignIns INT;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

-- Number of active groups that have at least one registered ITE user.

SELECT @vITEActiveRegisteredGroups = COUNT(DISTINCT G.GRGR_CK)
FROM ITE.dbo.ContainerClientContainerGroup AS CCCG
     INNER JOIN ITE.dbo.ContainerClient AS CC ON CCCG.ContainerClientId = CC.ContainerClientId
     INNER JOIN ITE.dbo.ContainerUser AS CU ON CC.ContainerUserId = CU.ContainerUserId
     INNER JOIN ASPNet4.dbo.aspnet_Membership AS M ON CU.UserId = M.UserId
     INNER JOIN FACETS.dbo.CMC_GRGR_GROUP AS G ON CCCG.GRGR_CK = G.GRGR_CK

-- ITE Only
WHERE(ApplicationId =
     (
         SELECT ApplicationId
         FROM ASPNet4.dbo.aspnet_Applications AS A
         WHERE(LoweredApplicationName = 'intouch for employers (ite)')
     ))
      -- Active Groups Only
     AND G.GRGR_STS = 'AC'
     AND G.GRGR_TERM_DT >= GETDATE()

      -- Active Users Only
     AND (M.IsApproved = 1)
     AND (M.EffectiveEndDate >= GETDATE())
     AND (M.EffectiveStartDate <= GETDATE());
SELECT @vITEAllEvents = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName;

-- Successfull User Sign-Ins, failed sign-in attempts are not written to audit table.
-- Distinct by username, only count one login per username.
-- Audit Location: POST: /Account/SignIn and POST: /Account/ResetPassword
-- TargetPersonId is username

SELECT @vITEActiveUsers = COUNT(DISTINCT([TargetPersonId]))
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'Login';

-- Successfull User Sign-Ins, failed sign-in attempts are not written to audit table.
-- Non-distinct, if a user successfully signs-in multiple times than every sign-in is counted.
-- Audit Location: POST: /Account/SignIn and POST: /Account/ResetPassword
-- TargetPersonId is username

SELECT @vITEUserSignIns = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'Login';

-- Successfull User Updates, failed updates are not writtent to audit table.
-- Non-distinct, if a user successfully updates their name twice then it shows up twice.
-- Audit Location: POST: /Account/Update

SELECT @vITEUserUpdates = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'UpdateUser';

-- Successfull User Registration, failed registrations are not written to audit table.
-- Self-Registration (SelfReg) or Representative Registration (RepReg).
-- Distinct by username
-- Audit Location: POST: /Account/Register
-- TargetPersonId is username

SELECT @vITEUserRegistrations = COUNT(DISTINCT([TargetPersonId]))
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND (ActionType = 'SelfReg'
           OR ActionType = 'RepReg');

-- Successfull User Password Resets, failed password resets are not written to audit table.
-- Non-distinct, if a user successfully resets their password multiple times in the target timeframe then every reset is counted.
-- Audit Location: POST: /Account/ResetPassword

SELECT @vITEUserPasswordResets = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'ResetPW';

-- Succesfull User Password Changes
-- Only logs on success
-- Non-distinct
-- Audit Location: POST: /Account/ChangePassword

SELECT @vITEUserPasswordChanges = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'ChangePW';

-- Successfull New Hire Enrollments
-- Only logs on success
-- Not Distinct
-- Audit Location: POST: /Employee/AddCOnfirmation

SELECT @vITENewHireFamilyEnrollments = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'NewHire';

-- Successfull Terminations
-- Only logs on success
-- Not Distinct
-- Audit Location: POST: /Employee/Terminate

SELECT @vITEFamilyTerminations = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND (ActionType = 'Terminate'
           OR ActionType = 'TermSub');

-- Successfull Subscriber Update
-- Only logs on success
-- Not Distinct
-- Audit Location: POST: /Employee/UpdateNameOrMaritalStatus/

SELECT @vITESubscriberNameMaritalStatusUpdates = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND (ActionType = 'Update Sub'
           OR ActionType = 'UpdateSub');

-- Successfull Subscriber Address Updates
-- Only logs on success
-- Not Distinct
-- Audit Location: POST: /Address/Update

SELECT @vITESubscriberAddressUpdates = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'SubAddUpd';

-- Successfull Subscriber Reinstate
-- Only successes are logged
-- Not distinct
-- Audit Location: POST: /Employee/Reinstate

SELECT @vITEFamilyReinstates = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND (ActionType = 'Reinstate'
           OR ActionType = 'ReinSub');

-- Successfull Dependent Adds
-- Only logs if transaction is posted sucsessfully to transaction db.
-- Not Distinct
-- Audit Location: GET: /Dependent/AddConfirmation/

SELECT @vITEDependentAdds = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'AddDep';

-- Successfull Dependent Terminations
-- Only logs if transaction posts successfully to transaction db.
-- Not Distinct
-- Audit Location: POST: /Dependent/Terminate

SELECT @vITEDependentTerms = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'TermDep';

-- Bulk Temp ID Card File Downloads - By Subgroup - Created by Exstream
-- Non-distinct
-- Audit Location: POST: /Card/Print

SELECT @vITEBulkTempIDCardDownloads = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'TempIDSG'; --Subgroup

-- Individual Temp ID Card Print Page Requests
-- Only logs successfull page loads. If the information needed for ID card couldn't be pulled from database this doesn't log.
-- Not Distinct
-- Audit Location: GET: /Card/PrintForm/5

SELECT @vITEIndividualTempIDCardRequests = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'TempIDInd';

-- Successfull ID Card Orders
-- Only logs successfull ID Card orders. If the order fails then there is no audit record.
-- Not Distinct.
-- Audit Location: POST: /Card/Order/

SELECT @vITEIndividualIDCardOrders = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'OrderIdInd';

-- Successfull DemoTouch Sign-Ins
-- Only logs successfull sign-ins. If login fails, then there is no audit record.
-- Not Distinct
-- Audit Locations: POST: /Demo/Login (DemoTouch Auto Logins),  POST: /Account/SignIn (Direct Demo Login)

SELECT @vITEDemoSignIns = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'DemoLogin';

-- Successfull Plan Materials Document Download
-- Only logs successfull document retrievals
-- Not Distinct
-- Audit Location: GET: /Document/Download/11111/1/PDF/VisionBenefits

SELECT @vITEPlanMaterialDownloads = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'GetDoc';

-- Successfull EOB Document Download
-- Only logs successfull eob document donwnloads
-- Not distinct
-- Audit Location: GET: /Document/DownloadExplanationOfBenefits/123123/123123123

SELECT @vITEEOBDownloads = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'GetEOBDoc';

-- Successfull Bill Downloads
-- Only logs successfull bill donwloads
-- Not distinct
-- Audit Location: GET: /Statement/Download/1001/P001

SELECT @vITEBillDownloads = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'GetBill';

-- Successfull Report Creations
-- Only logs on success
-- Not Distinct
-- Audit Location: GET: /Report/Generate

SELECT @vITEDynamicReportCreations = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'GetReport';

-- Successfull Custom Report Downloads
-- Only logs on success
-- Not Distinct
-- Audit Location: GET: /Report/DownloadCustom/

SELECT @vITECustomReportDownloads = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'GetCReport';

-- Successfull Report Re-Downloads (Downloading previously generate dynamic reports)
-- Only logs on success
-- Not Distinct

SELECT @vITEDynamicReportDownloads = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'DLReport';

-- Successfull Payment Submits
-- only logs on success
-- Not Distinct
-- Audit Location: POST: /Payment/Submit

SELECT @vITESubgroupPayments = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND (ActionType = 'Payment Su'
           OR ActionType = 'PaySubmit');

-- Successfull Mimic Sign Ins
-- Only logs on success
-- Not distinct
-- Audit Location: POST: /Mimic/Index

SELECT @vITEMimicSignIns = COUNT(*)
FROM [WebAudit].[dbo].[audit_Event]
WHERE EventDateTime >= @pStartDate
      AND EventDateTime <= @pEndDate
      AND AssemblyName = @vITEAssemblyName
      AND ActionType = 'Mimic';

/**************************************************************************************************
 * RETURN RESULTS
 **************************************************************************************************/

--ITE Active Registered Groups

SELECT 700 AS MetricID,
      @vITEActiveRegisteredGroups AS Numerator,
      1 AS Denominator,
      GETDATE() AS StartDate,
      GETDATE() AS EndDate,
      0 AS Deleted,
      'Snapshot' AS Comments
UNION ALL

-- ITE Usage - Total Events

SELECT 701 AS MetricID,
      @vITEAllEvents AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Active Users

SELECT 702 AS MetricID,
      @vITEActiveUsers AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - User - Sign Ins

SELECT 703 AS MetricID,
      @vITEUserSignIns AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL
     
-- ITE Usage - User - Updates

SELECT 704 AS MetricID,
      @vITEUserUpdates AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL
     
-- ITE Usage - User - Registrations

SELECT 705 AS MetricID,
      @vITEUserRegistrations AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - User - Password Resets

SELECT 706 AS MetricID,
      @vITEUserPasswordResets AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - User - Password Changes

SELECT 707 AS MetricID,
      @vITEUserPasswordChanges AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - New Hire Family Enrollments

SELECT 708 AS MetricID,
      @vITENewHireFamilyEnrollments AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Family Terminations

SELECT 709 AS MetricID,
      @vITEFamilyTerminations AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Subscriber Name/Marital Status Updates

SELECT 710 AS MetricID,
      @vITESubscriberNameMaritalStatusUpdates AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Subscriber Address Updates

SELECT 711 AS MetricID,
      @vITESubscriberAddressUpdates AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Family Reinstates

SELECT 712 AS MetricID,
      @vITEFamilyReinstates AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Dependent Adds

SELECT 713 AS MetricID,
      @vITEDependentAdds AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Dependent Terms

SELECT 714 AS MetricID,
      @vITEDependentTerms AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Bulk Temp ID Card Downloads

SELECT 715 AS MetricID,
      @vITEBulkTempIDCardDownloads AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Individual Temp ID Card Requests

SELECT 716 AS MetricID,
      @vITEIndividualTempIDCardRequests AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Individual ID Card Orders

SELECT 717 AS MetricID,
      @vITEIndividualIDCardOrders AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- DemoTouch Usage - Demo Sign Ins

SELECT 718 AS MetricID,
      @vITEDemoSignIns AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Plan Materials Document Downloads

SELECT 719 AS MetricID,
      @vITEPlanMaterialDownloads AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - EOB Downloads

SELECT 720 AS MetricID,
      @vITEEOBDownloads AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Bill Downloads

SELECT 721 AS MetricID,
      @vITEBillDownloads AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Dynamic Report Creations (and download)

SELECT 722 AS MetricID,
      @vITEDynamicReportCreations AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Custom Report Downloads

SELECT 723 AS MetricID,
      @vITECustomReportDownloads AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Dynamic Report Downloads (Re-download allready created dynamic report)

SELECT 724 AS MetricID,
      @vITEDynamicReportDownloads AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- ITE Usage - Subgroup Payment Submits

SELECT 725 AS MetricID,
      @vITESubgroupPayments AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments
UNION ALL

-- WAM Usage - ITE Mimic Sign Ins

SELECT 726 AS MetricID,
      @vITEMimicSignIns AS Numerator,
      1 AS Denominator,
      @pStartDate AS StartDate,
      @pEndDate AS EndDate,
      0 AS Deleted,
      NULL AS Comments;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END