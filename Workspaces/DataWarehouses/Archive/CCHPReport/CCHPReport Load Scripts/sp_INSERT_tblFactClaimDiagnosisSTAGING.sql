USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimDiagnosisSTAGING]    Script Date: 03/18/2009 10:09:46 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimDiagnosisSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimDiagnosisSTAGING]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO


CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimDiagnosisSTAGING] 

AS 


TRUNCATE TABLE mephitic.DBO.tblFactClaimDiagnosisSTAGING
			
	insert into mephitic.DBO.tblFactClaimDiagnosisSTAGING
				
		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,1 AS [intDiagnosisSequence]
			,txtDiagnosticName1 AS [DiagnosisCode]
			,'PRI' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticName1 <> ''
			and txtDiagnosticName1 is not null

		UNION


		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,2 AS [intDiagnosisSequence]
			,txtDiagnosticName2 AS [DiagnosisCode]
			,'ADL' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticName2 <> ''
			and txtDiagnosticName2 is not null

		UNION

		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,3 AS [intDiagnosisSequence]
			,txtDiagnosticName3 AS [DiagnosisCode]
			,'ADL' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticName3 <> ''
			and txtDiagnosticName3 is not null

		UNION


		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,4 AS [intDiagnosisSequence]
			,txtDiagnosticName4 AS [DiagnosisCode]
			,'ADL' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticName4 <> ''
			and txtDiagnosticName4 is not null

		UNION

		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,5 AS [intDiagnosisSequence]
			,txtDiagnosticName5 AS [DiagnosisCode]
			,'ADL' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticName5 <> ''
			and txtDiagnosticName5 is not null

		UNION


		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,6 AS [intDiagnosisSequence]
			,txtDiagnosticName6 AS [DiagnosisCode]
			,'ADL' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticName6 <> ''
			and txtDiagnosticName6 is not null

		UNION


		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,7 AS [intDiagnosisSequence]
			,txtDiagnosticName7 AS [DiagnosisCode]
			,'ADL' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticName7 <> ''
			and txtDiagnosticName7 is not null

		UNION

		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,8 AS [intDiagnosisSequence]
			,txtDiagnosticName8 AS [DiagnosisCode]
			,'ADL' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticName8 <> ''
			and txtDiagnosticName8 is not null

		UNION

		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,9 AS [intDiagnosisSequence]
			,txtDiagnosticName9 AS [DiagnosisCode]
			,'ADL' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticName9 <> ''
			and txtDiagnosticName9 is not null

		UNION

		SELECT DISTINCT 
			txtClaimNumber AS [ClaimNumber]
			,0 AS [intDiagnosisSequence]
			,txtDiagnosticNameAdmit AS [DiagnosisCode]
			,'ADM' AS [DiagnosisFunction]
			,'' AS [Group]
			,'' AS [Member]
			,'' AS [Vendor]
			,'' AS [Provider]
		FROM [mephitic].[dbo].[tblFactClaimSTAGING]


		WHERE txtDiagnosticNameAdmit <> ''
			and txtDiagnosticNameAdmit is not null





UPDATE mephitic.DBO.tblFactClaimDiagnosisSTAGING
SET [Group] = cl.sysdimgroupid
 , [Member] = cl.sysdimmemberid
 , [Vendor] = cl.sysdimvendorid
 , [Provider] = cl.sysdimproviderid

FROM mephitic.DBO.tblFactClaimLineSTAGING cl
WHERE tblFactClaimDiagnosisSTAGING.[ClaimNumber] = cl.txtclaimnumber















		


















