USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToFactClaimLineTable]    Script Date: 03/18/2009 11:36:14 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToFactClaimLineTable]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimLineTable]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_ADD_IndexesToFactClaimLineTable]
	
AS

BEGIN




IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'CI_tblFactClaimLine_CalendarService')
CREATE CLUSTERED INDEX [CI_tblFactClaimLine_CalendarService] ON [dbo].[tblFactClaimLine] 
(
	[sysDimCalendarIdService] ASC
)
WITH (IGNORE_DUP_KEY = OFF)  ON  [Primary]



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Benefit')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Benefit] ON [dbo].[tblFactClaimLine] 
(
	[sysDimBenefitId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_BenefitPlan')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_BenefitPlan] ON [dbo].[tblFactClaimLine] 
(
	[sysDimBenefitPlanId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_CalendarPaid')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_CalendarPaid] ON [dbo].[tblFactClaimLine] 
(
	[sysDimCalendarIdPaid] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Diagnosis1')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Diagnosis1] ON [dbo].[tblFactClaimLine] 
(
	[sysDimDiagnosisId1] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Form')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Form] ON [dbo].[tblFactClaimLine] 
(
	[sysDimFormId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Group')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Group] ON [dbo].[tblFactClaimLine] 
(
	[sysDimGroupId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Member')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Member] ON [dbo].[tblFactClaimLine] 
(
	[sysDimMemberId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_MemberCoverage')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_MemberCoverage] ON [dbo].[tblFactClaimLine] 
(
	[sysDimMemberCoverageId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Provider')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Provider] ON [dbo].[tblFactClaimLine] 
(
	[sysDimProviderId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Service')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Service] ON [dbo].[tblFactClaimLine] 
(
	[sysDimServiceId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Source')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Source] ON [dbo].[tblFactClaimLine] 
(
	[sysDimSourceId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_SourceActual')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_SourceActual] ON [dbo].[tblFactClaimLine] 
(
	[sysDimSourceIdActual] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_txtClaimNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_txtClaimNumber] ON [dbo].[tblFactClaimLine] 
(
	[txtClaimNumber] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_txtFormattedClaimNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_txtFormattedClaimNumber] ON [dbo].[tblFactClaimLine] 
(
	[txtFormattedClaimNumber] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_txtClaimNumber_intClaimLineNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_txtClaimNumber_intClaimLineNumber] ON [dbo].[tblFactClaimLine] 
(
	[txtFormattedClaimNumber] ASC
	, [intclaimlinenumber] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_Vendor')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Vendor] ON [dbo].[tblFactClaimLine] 
(
	[sysDimVendorId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]

--added 4-27-2009 ajs
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_OriginalClaimNumber')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_OriginalClaimNumber] ON [dbo].[tblFactClaimLine] 
(
	[txtOriginalClaimNumber] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



/************************************************************************************

added 10/28/2009


***********************************************************************************/



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_FactClaimId')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_FactClaimId] ON [dbo].[tblFactClaimLine] 
(
	[sysFactClaimId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') AND name = N'AI_tblFactClaimLine_ClaimStatus')
CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_ClaimStatus] ON [dbo].[tblFactClaimLine] 
(
	[sysDimClaimStatusId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_CalendarReceive')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_CalendarReceive] ON [dbo].[tblFactClaimLine] 
(
	[sysDimCalendarIdReceive] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_CalendarCreate')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_CalendarCreate] ON [dbo].[tblFactClaimLine] 
(
	[sysDimCalendarIdCreate] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]




IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_CalendarServiceEnd')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_CalendarServiceEnd] ON [dbo].[tblFactClaimLine] 
(
	[sysDimCalendarIdServiceEnd] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_CalendarClean')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_CalendarClean] ON [dbo].[tblFactClaimLine] 
(
	[sysDimCalendarIdClean] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]




IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_Revenue')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Revenue] ON [dbo].[tblFactClaimLine] 
(
	[sysDimRevenueId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_PlaceOfService')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_PlaceOfService] ON [dbo].[tblFactClaimLine] 
(
	[sysDimPlaceOfServiceId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]




IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_BillType')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_BillType] ON [dbo].[tblFactClaimLine] 
(
	[sysDimBillTypeId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_Diagnosis2')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Diagnosis2] ON [dbo].[tblFactClaimLine] 
(
	[sysDimDiagnosisId2] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]




IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_Diagnosis3')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Diagnosis3] ON [dbo].[tblFactClaimLine] 
(
	[sysDimDiagnosisId3] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_Modifier1')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Modifier1] ON [dbo].[tblFactClaimLine] 
(
	[sysDimModifierId1] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_Modifier2')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Modifier2] ON [dbo].[tblFactClaimLine] 
(
	[sysDimModifierId2] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_Modifier3')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Modifier3] ON [dbo].[tblFactClaimLine] 
(
	[sysDimModifierId3] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]




IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_BenefitType')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_BenefitType] ON [dbo].[tblFactClaimLine] 
(
	[sysDimBenefitTypeId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]






IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_Network')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Network] ON [dbo].[tblFactClaimLine] 
(
	[sysDimNetworkId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]





IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_ApprovalStatus')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_ApprovalStatus] ON [dbo].[tblFactClaimLine] 
(
	[sysDimApprovalStatusId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_Denial')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_Denial] ON [dbo].[tblFactClaimLine] 
(
	[sysDimDenialId] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]




IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_CalendarAdmission')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_CalendarAdmission] ON [dbo].[tblFactClaimLine] 
(
	[sysDimCalendarIdAdmission] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]



IF NOT EXISTS (SELECT * FROM sys.indexes 
WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLine]') 

AND name = N'AI_tblFactClaimLine_CalendarDischarge')

CREATE NONCLUSTERED INDEX [AI_tblFactClaimLine_CalendarDischarge] ON [dbo].[tblFactClaimLine] 
(
	[sysDimCalendarIdDischarge] ASC
)
INCLUDE ( [sysId]) WITH (IGNORE_DUP_KEY = OFF)  ON  [ReportClaimIndex]


















END









