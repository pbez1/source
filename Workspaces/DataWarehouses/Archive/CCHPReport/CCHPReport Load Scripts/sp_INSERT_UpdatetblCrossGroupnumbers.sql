USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_UpdatetblCrossGroupnumbers]    Script Date: 03/18/2009 10:51:16 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_UpdatetblCrossGroupnumbers]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_UpdatetblCrossGroupnumbers]

-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_UpdatetblCrossGroupnumbers] 

AS

--Adding new groups to group number crosswalk
INSERT INTO mephitic.dbo.tblCrossGroupNumber

select distinct
	'QNX' as SourceCode
	, eo.eligibleorgid  as SourceGroupNumber
	, eo.eligibleorgid as SourceParentGroupNumber
	, eo.eligibleorgid as TargetGroupNumber
	, eo.eligibleorgid as TargetParentGroupNumber
	, NULL as TargetAssociationGroupNumber
	, NULL as TargetLineOfBusiness
	, null as TargetEffectiveDate
	, null as TargetTerminationDate
	, 0 as flgValidated
FROM Plandata_clr.dbo.eligibilityorg eo
WHERE eo.eligibleorgid NOT IN (
								SELECT sourcegroupnumber collate SQL_Latin1_General_Pref_CP1_CI_AS
								from mephitic.dbo.tblCrossGroupNumber
							 )










