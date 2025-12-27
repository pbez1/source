USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLineDiagnosisSTAGING]    Script Date: 03/18/2009 10:27:53 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimLineDiagnosisSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineDiagnosisSTAGING]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineDiagnosisSTAGING] 

AS 


TRUNCATE TABLE mephitic.DBO.tblFactClaimLineDiagnosisSTAGING
			
	insert into mephitic.DBO.tblFactClaimLineDiagnosisSTAGING
				
		SELECT DISTINCT 
			txtClaimNumber as  [sysFactClaimID]
			,intClaimLineNumber as [intClaimLineNumber]
			,1 as [intDiagnosticSequence]
			,txtDiagnosisName1 as [sysDimDiagnosisId]
			,'PRI' as [sysDimDiagnosisFunctionId]
			,sysDimGroupId as [sysDimGroupId]
			,sysDimMemberId as [sysDimMemberId]
			,sysDimVendorId as [sysDimVendorId]
			,sysDimProviderId as [sysDimProviderId]

		FROM [mephitic].[dbo].[tblFactClaimLineSTAGING]	

		WHERE txtDiagnosisName1 <> ''
			and txtDiagnosisName1 is not null

		UNION

		SELECT DISTINCT 
			txtClaimNumber as  [sysFactClaimID]
			,intClaimLineNumber as [intClaimLineNumber]
			,2 as [intDiagnosticSequence]
			,txtDiagnosisName2 as [sysDimDiagnosisId]
			,'ADL' as [sysDimDiagnosisFunctionId]
			,sysDimGroupId as [sysDimGroupId]
			,sysDimMemberId as [sysDimMemberId]
			,sysDimVendorId as [sysDimVendorId]
			,sysDimProviderId as [sysDimProviderId]

		FROM [mephitic].[dbo].[tblFactClaimLineSTAGING]	

		WHERE txtDiagnosisName2 <> ''
			and txtDiagnosisName2 is not null

		UNION

		SELECT DISTINCT 
			txtClaimNumber as  [sysFactClaimID]
			,intClaimLineNumber as [intClaimLineNumber]
			,3 as [intDiagnosticSequence]
			,txtDiagnosisName3 as [sysDimDiagnosisId]	--20100721 (jrh):updating from txtDiagnosisName2 to txtDiagnosisName3 (listed as 2 in error!)
			,'ADL' as [sysDimDiagnosisFunctionId]
			,sysDimGroupId as [sysDimGroupId]
			,sysDimMemberId as [sysDimMemberId]
			,sysDimVendorId as [sysDimVendorId]
			,sysDimProviderId as [sysDimProviderId]

		FROM [mephitic].[dbo].[tblFactClaimLineSTAGING]	

		WHERE txtDiagnosisName3 <> ''
			and txtDiagnosisName3 is not null




--UPDATE mephitic.DBO.tblFactClaimLineDiagnosisSTAGING
--SET [sysDimGroupId] = cl.sysdimgroupid
-- , [sysDimMemberId] = cl.sysdimmemberid
-- , [sysDimVendorId] = cl.sysdimvendorid
-- , [sysDimProviderId] = cl.sysdimproviderid

--FROM mephitic.DBO.tblFactClaimLineSTAGING cl
--WHERE tblFactClaimLineDiagnosisSTAGING.[sysFactClaimID] = cl.txtclaimnumber
--	and tblFactClaimLineDiagnosisSTAGING.[intClaimLineNumber] = cl.[intClaimLineNumber]





















