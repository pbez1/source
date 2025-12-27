USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactClaimLineModifierSTAGING]    Script Date: 03/18/2009 10:42:21 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactClaimLineModifierSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineModifierSTAGING]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactClaimLineModifierSTAGING] 

AS 

TRUNCATE TABLE mephitic.DBO.tblFactClaimLineModifierSTAGING
			
			insert into mephitic.DBO.tblFactClaimLineModifierSTAGING
					
			select DISTINCT 
				txtClaimNumber as [FactClaim]
				,intClaimLineNumber as [ClaimLine]
				,1 as [intModifierSequence]
				,txtModifier1 as [sysDimModifierId]
				,sysdimgroupid as [sysDimGroupId]
				,sysdimmemberid as [sysDimMemberId]
				,sysdimvendorid as [sysDimVendorId]
				,sysdimproviderid as [sysDimProviderId]

			from mephitic.DBO.tblfactclaimlineSTAGING
			
			WHERE txtModifier1 is not null AND txtModifier1 <> ''

			UNION

			select DISTINCT 
				txtClaimNumber as [FactClaim]
				,intClaimLineNumber as [ClaimLine]
				,2 as [intModifierSequence]
				,txtModifier2 as [sysDimModifierId]
				,sysdimgroupid as [sysDimGroupId]
				,sysdimmemberid as [sysDimMemberId]
				,sysdimvendorid as [sysDimVendorId]
				,sysdimproviderid as [sysDimProviderId]

			from mephitic.DBO.tblfactclaimlineSTAGING
			
			WHERE txtModifier2 is not null AND txtModifier2 <> ''

			union

			select DISTINCT 
				txtClaimNumber as [FactClaim]
				,intClaimLineNumber as [ClaimLine]
				,3 as [intModifierSequence]
				,txtModifier3 as [sysDimModifierId]
				,sysdimgroupid as [sysDimGroupId]
				,sysdimmemberid as [sysDimMemberId]
				,sysdimvendorid as [sysDimVendorId]
				,sysdimproviderid as [sysDimProviderId]

			from mephitic.DBO.tblfactclaimlineSTAGING
			
			WHERE txtModifier3 is not null AND txtModifier3 <> ''

				











