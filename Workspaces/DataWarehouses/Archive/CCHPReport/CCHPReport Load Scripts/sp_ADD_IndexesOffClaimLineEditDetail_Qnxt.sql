USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_ADD_IndexesOffClaimLineEditDetail_Qnxt]    Script Date: 03/18/2009 11:30:49 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_ADD_IndexesOffClaimLineEditDetail_Qnxt]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_ADD_IndexesOffClaimLineEditDetail_Qnxt]
--execute [sp_ADD_IndexesOffClaimLineEditDetail_Qnxt]
-- =============================================
-- Author:		James Hanson
-- Create date: 2011-02-17
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_ADD_IndexesOffClaimLineEditDetail_Qnxt]
	
AS

BEGIN


	CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineEditDetail_Qnxt_sysDimCalendarIDClaimReceive] ON [dbo].[tblFactClaimLineEditDetail_Qnxt] 
	(
		[sysDimCalendarIDClaimReceive] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]



	CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineEditDetail_Qnxt_sysDimCalendarIDClaimReceive_sysDimCalendarIDClaimCreate] ON [dbo].[tblFactClaimLineEditDetail_Qnxt] 
	(
		[sysDimCalendarIDClaimCreate] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]


	CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineEditDetail_Qnxt_txtClaimLineNumber] ON [dbo].[tblFactClaimLineEditDetail_Qnxt] 
	(
		[txtClaimLineNumber] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]

	CREATE NONCLUSTERED INDEX [AI_tblFactClaimLineEditDetail_Qnxt_txtClaimNumber] ON [dbo].[tblFactClaimLineEditDetail_Qnxt] 
	(
		[txtClaimNumber] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]

END