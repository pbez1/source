USE [Mephitic]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToStagingTables]    Script Date: 10/13/2009 12:49:55 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesToStagingTables]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesToStagingTables]
GO

USE [Mephitic]
GO

/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesToStagingTables]    Script Date: 10/13/2009 12:49:55 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[sp_ADD_IndexesToStagingTables]
	
AS

BEGIN



/*  Index table  */




IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'claimnumber')
CREATE NONCLUSTERED INDEX [claimnumber] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtClaimNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'formattedclaimnumber')
--CREATE NONCLUSTERED INDEX [formattedclaimnumber] ON [dbo].[tblFactClaimSTAGING] 
--(
--	[txtFormattedClaimNumber] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis1')
CREATE NONCLUSTERED INDEX [diagnosis1] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticname1] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis2')
CREATE NONCLUSTERED INDEX [diagnosis2] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticname2] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis3')
CREATE NONCLUSTERED INDEX [diagnosis3] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticname3] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis4')
CREATE NONCLUSTERED INDEX [diagnosis4] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticname4] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis5')
CREATE NONCLUSTERED INDEX [diagnosis5] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticname5] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis6')
CREATE NONCLUSTERED INDEX [diagnosis6] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticname6] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis7')
CREATE NONCLUSTERED INDEX [diagnosis7] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticname7] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis8')
CREATE NONCLUSTERED INDEX [diagnosis8] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticname8] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosis9')
CREATE NONCLUSTERED INDEX [diagnosis9] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticname9] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'diagnosisadmit')
CREATE NONCLUSTERED INDEX [diagnosisadmit] ON [dbo].[tblFactClaimSTAGING] 
(
	[txtdiagnosticnameadmit] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimSTAGING]') AND name = N'start_date')
CREATE NONCLUSTERED INDEX [start_date] ON [dbo].[tblFactClaimSTAGING] 
(
	[sysDimCalendarIdStart] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

/*  Index table  */




------------------------------------------------ClaimLineStaging


/****** Object:  Index [claimnumber_linenumber]    Script Date: 03/22/2011 10:40:24 ******/
CREATE NONCLUSTERED INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtClaimNumber] ASC,
	[intClaimLineNumber] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]


/****** Object:  Index [txtDiagnosisName1]    Script Date: 03/22/2011 10:43:58 ******/
CREATE NONCLUSTERED INDEX [txtDiagnosisName1] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtDiagnosisName1] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]


/****** Object:  Index [txtDiagnosisName2]    Script Date: 03/22/2011 10:44:14 ******/
CREATE NONCLUSTERED INDEX [txtDiagnosisName2] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtDiagnosisName2] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]

/****** Object:  Index [txtDiagnosisName3]    Script Date: 03/22/2011 10:44:29 ******/
CREATE NONCLUSTERED INDEX [txtDiagnosisName3] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtDiagnosisName3] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]

/****** Object:  Index [txtModifier1]    Script Date: 03/22/2011 10:44:39 ******/
CREATE NONCLUSTERED INDEX [txtModifier1] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtModifier1] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]

/****** Object:  Index [txtModifier2]    Script Date: 03/22/2011 10:44:57 ******/
CREATE NONCLUSTERED INDEX [txtModifier2] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtModifier2] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]

/****** Object:  Index [txtModifier3]    Script Date: 03/22/2011 10:45:14 ******/
CREATE NONCLUSTERED INDEX [txtModifier3] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtModifier3] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'claimnumber')
CREATE NONCLUSTERED INDEX [claimnumber] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtClaimNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'claimnumber_linenumber')
CREATE NONCLUSTERED INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtClaimNumber] ASC,
	[intClaimLineNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]



--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'group')
--CREATE NONCLUSTERED INDEX [group] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimGroupId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'membercoverageid')
CREATE NONCLUSTERED INDEX [membercoverageid] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysDimMemberCoverageId] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'memberid')
CREATE NONCLUSTERED INDEX [memberid] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysDimMemberId] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'status')
--CREATE NONCLUSTERED INDEX [status] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimClaimStatusId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimApprovalStatusId')
--CREATE NONCLUSTERED INDEX [sysDimApprovalStatusId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimApprovalStatusId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimBenefitId')
--CREATE NONCLUSTERED INDEX [sysDimBenefitId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimBenefitId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimBenefitPlanId')
--CREATE NONCLUSTERED INDEX [sysDimBenefitPlanId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimBenefitPlanId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimBenefitTypeId')
--CREATE NONCLUSTERED INDEX [sysDimBenefitTypeId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimBenefitTypeId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]
--
--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimBillTypeId')
--CREATE NONCLUSTERED INDEX [sysDimBillTypeId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimBillTypeId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]
--
--
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdAdmission')
CREATE NONCLUSTERED INDEX [sysDimCalendarIdAdmission] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysDimCalendarIdAdmission] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdCreate')
CREATE NONCLUSTERED INDEX [sysDimCalendarIdCreate] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysDimCalendarIdCreate] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdDischarge')
CREATE NONCLUSTERED INDEX [sysDimCalendarIdDischarge] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysDimCalendarIdDischarge] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdPaid')
CREATE NONCLUSTERED INDEX [sysDimCalendarIdPaid] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysDimCalendarIdPaid] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdReceive')
CREATE NONCLUSTERED INDEX [sysDimCalendarIdReceive] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysDimCalendarIdReceive] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdService')
CREATE NONCLUSTERED INDEX [sysDimCalendarIdService] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysDimCalendarIdService] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimCalendarIdServiceEnd')
CREATE NONCLUSTERED INDEX [sysDimCalendarIdServiceEnd] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysDimCalendarIdServiceEnd] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimDenialId')
--CREATE NONCLUSTERED INDEX [sysDimDenialId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimDenialId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimFormId')
--CREATE NONCLUSTERED INDEX [sysDimFormId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimFormId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimNetworkId')
--CREATE NONCLUSTERED INDEX [sysDimNetworkId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimNetworkId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]
--
--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimPlaceOfServiceId')
--CREATE NONCLUSTERED INDEX [sysDimPlaceOfServiceId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimPlaceOfServiceId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]
--
--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimPMPMCategoryId')
--CREATE NONCLUSTERED INDEX [sysDimPMPMCategoryId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimPMPMCategoryId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimProviderId')
--CREATE NONCLUSTERED INDEX [sysDimProviderId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimProviderId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimRevenueId')
--CREATE NONCLUSTERED INDEX [sysDimRevenueId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimRevenueId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimServiceId')
--CREATE NONCLUSTERED INDEX [sysDimServiceId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimServiceId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]
--
--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimSourceId')
--CREATE NONCLUSTERED INDEX [sysDimSourceId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimSourceId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimSourceIdActual')
--CREATE NONCLUSTERED INDEX [sysDimSourceIdActual] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimSourceIdActual] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]
--
--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysDimVendorId')
--CREATE NONCLUSTERED INDEX [sysDimVendorId] ON [dbo].[tblFactClaimLineSTAGING] 
--(
--	[sysDimVendorId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'sysFactAuthorizationId')
CREATE NONCLUSTERED INDEX [sysFactAuthorizationId] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[sysFactAuthorizationId] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtDiagnosisName1')
CREATE NONCLUSTERED INDEX [txtDiagnosisName1] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtDiagnosisName1] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtDiagnosisName2')
CREATE NONCLUSTERED INDEX [txtDiagnosisName2] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtDiagnosisName2] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtDiagnosisName3')
CREATE NONCLUSTERED INDEX [txtDiagnosisName3] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtDiagnosisName3] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtModifier1')
CREATE NONCLUSTERED INDEX [txtModifier1] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtModifier1] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtModifier2')
CREATE NONCLUSTERED INDEX [txtModifier2] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtModifier2] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineSTAGING]') AND name = N'txtModifier3')
CREATE NONCLUSTERED INDEX [txtModifier3] ON [dbo].[tblFactClaimLineSTAGING] 
(
	[txtModifier3] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroupSTAGING]') AND name = N'billdate')
CREATE NONCLUSTERED INDEX [billdate] ON [dbo].[tblFactBilledPremiumGroupSTAGING] 
(
	[BillDate] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroupSTAGING]') AND name = N'group')
CREATE NONCLUSTERED INDEX [group] ON [dbo].[tblFactBilledPremiumGroupSTAGING] 
(
	[Group] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumGroupSTAGING]') AND name = N'premiumdate')
CREATE NONCLUSTERED INDEX [premiumdate] ON [dbo].[tblFactBilledPremiumGroupSTAGING] 
(
	[PremiumDate] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]






--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'actualsource')
--CREATE NONCLUSTERED INDEX [actualsource] ON [dbo].[tblFactMemberMonthSTAGING] 
--(
--	[txtDimSourceCodeActual] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'benefitplan')
CREATE NONCLUSTERED INDEX [benefitplan] ON [dbo].[tblFactMemberMonthSTAGING] 
(
	[txtBenefitPlanName] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'DATE')
CREATE NONCLUSTERED INDEX [DATE] ON [dbo].[tblFactMemberMonthSTAGING] 
(
	[datDate] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'DATE_MEMBER')
--CREATE NONCLUSTERED INDEX [DATE_MEMBER] ON [dbo].[tblFactMemberMonthSTAGING] 
--(
--	[datDate] ASC,
--	[txtMemberNumber] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'group')
CREATE NONCLUSTERED INDEX [group] ON [dbo].[tblFactMemberMonthSTAGING] 
(
	[txtGroupNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'hiredate')
--CREATE NONCLUSTERED INDEX [hiredate] ON [dbo].[tblFactMemberMonthSTAGING] 
--(
--	[datHireDate] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'relationshipcode')
--CREATE NONCLUSTERED INDEX [relationshipcode] ON [dbo].[tblFactMemberMonthSTAGING] 
--(
--	[txtRelationshipName] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]
--
--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'source')
--CREATE NONCLUSTERED INDEX [source] ON [dbo].[tblFactMemberMonthSTAGING] 
--(
--	[txtDimSourceCode] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'subscribernumber')
--CREATE NONCLUSTERED INDEX [subscribernumber] ON [dbo].[tblFactMemberMonthSTAGING] 
--(
--	[txtSubscriberNumber] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactMemberMonthSTAGING]') AND name = N'tier')
--CREATE NONCLUSTERED INDEX [tier] ON [dbo].[tblFactMemberMonthSTAGING] 
--(
--	[txtTierName] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]



--------------------------------------------------ClaimDiagnosis



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'claimnumber')
CREATE NONCLUSTERED INDEX [claimnumber] ON [dbo].[tblFactClaimDiagnosisSTAGING] 
(
	[ClaimNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'diagcode')
--CREATE NONCLUSTERED INDEX [diagcode] ON [dbo].[tblFactClaimDiagnosisSTAGING] 
--(
--	[DiagnosisCode] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


----IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'diagfunction')
----CREATE NONCLUSTERED INDEX [diagfunction] ON [dbo].[tblFactClaimDiagnosisSTAGING] 
----(
----	[DiagnosisFunction] ASC
----)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'group')
--CREATE NONCLUSTERED INDEX [group] ON [dbo].[tblFactClaimDiagnosisSTAGING] 
--(
--	[Group] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'member')
--CREATE NONCLUSTERED INDEX [member] ON [dbo].[tblFactClaimDiagnosisSTAGING] 
--(
--	[Member] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'provider')
--CREATE NONCLUSTERED INDEX [provider] ON [dbo].[tblFactClaimDiagnosisSTAGING] 
--(
--	[Provider] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimDiagnosisSTAGING]') AND name = N'vendor')
--CREATE NONCLUSTERED INDEX [vendor] ON [dbo].[tblFactClaimDiagnosisSTAGING] 
--(
--	[Vendor] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]






IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'claimnumber_linenumber')
CREATE NONCLUSTERED INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] 
(
	[sysFactClaimID] ASC,
	[intClaimLineNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'diagcode')
--CREATE NONCLUSTERED INDEX [diagcode] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] 
--(
--	[sysDimDiagnosisId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]

--
--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'diagfunction')
--CREATE NONCLUSTERED INDEX [diagfunction] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] 
--(
--	[sysDimDiagnosisFunctionId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'group')
--CREATE NONCLUSTERED INDEX [group] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] 
--(
--	[sysDimGroupId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'member')
--CREATE NONCLUSTERED INDEX [member] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] 
--(
--	[sysDimMemberId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'provider')
--CREATE NONCLUSTERED INDEX [provider] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] 
--(
--	[sysDimProviderId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineDiagnosisSTAGING]') AND name = N'vendor')
--CREATE NONCLUSTERED INDEX [vendor] ON [dbo].[tblFactClaimLineDiagnosisSTAGING] 
--(
--	[sysDimVendorId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]



-----------------------------------------------------ClaimlineModifier



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'claimnumber_linenumber')
CREATE NONCLUSTERED INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineModifierSTAGING] 
(
	[FactClaim] ASC,
	[ClaimLine] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'group')
--CREATE NONCLUSTERED INDEX [group] ON [dbo].[tblFactClaimLineModifierSTAGING] 
--(
--	[sysDimGroupId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'member')
--CREATE NONCLUSTERED INDEX [member] ON [dbo].[tblFactClaimLineModifierSTAGING] 
--(
--	[sysDimMemberId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'modifiercode')
--CREATE NONCLUSTERED INDEX [modifiercode] ON [dbo].[tblFactClaimLineModifierSTAGING] 
--(
--	[sysDimModifierId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'provider')
--CREATE NONCLUSTERED INDEX [provider] ON [dbo].[tblFactClaimLineModifierSTAGING] 
--(
--	[sysDimProviderId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineModifierSTAGING]') AND name = N'vendor')
--CREATE NONCLUSTERED INDEX [vendor] ON [dbo].[tblFactClaimLineModifierSTAGING] 
--(
--	[sysDimVendorId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]



---------------------------------------------ClaimlineEdit



IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'claimnumber_linenumber')
CREATE NONCLUSTERED INDEX [claimnumber_linenumber] ON [dbo].[tblFactClaimLineEditSTAGING] 
(
	[FactClaimId] ASC,
	[ClaimLineNumber] ASC
)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'editcode')
--CREATE NONCLUSTERED INDEX [editcode] ON [dbo].[tblFactClaimLineEditSTAGING] 
--(
--	[sysDimEditId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'group')
--CREATE NONCLUSTERED INDEX [group] ON [dbo].[tblFactClaimLineEditSTAGING] 
--(
--	[sysDimGroupId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'member')
--CREATE NONCLUSTERED INDEX [member] ON [dbo].[tblFactClaimLineEditSTAGING] 
--(
--	[sysDimMemberId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'provider')
--CREATE NONCLUSTERED INDEX [provider] ON [dbo].[tblFactClaimLineEditSTAGING] 
--(
--	[sysDimProviderId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]


--IF NOT EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactClaimLineEditSTAGING]') AND name = N'vendor')
--CREATE NONCLUSTERED INDEX [vendor] ON [dbo].[tblFactClaimLineEditSTAGING] 
--(
--	[sysDimVendorId] ASC
--)WITH (IGNORE_DUP_KEY = OFF) ON [PRIMARY]







END




GO


