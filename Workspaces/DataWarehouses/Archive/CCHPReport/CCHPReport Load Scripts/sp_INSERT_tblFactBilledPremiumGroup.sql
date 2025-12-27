USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactBilledPremiumGroup]    Script Date: 03/18/2009 11:39:40 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactBilledPremiumGroup]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactBilledPremiumGroup]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactBilledPremiumGroup]
	
AS

BEGIN



/*  Begin dbo.tblFactBilledPremiumGroup  */
print 'Inserting BilledPremiumGroup Data'

INSERT INTO tblFactBilledPremiumGroup
	SELECT DISTINCT
		dimgroup.[sysId]
		,DimBillDate.[sysid]
		,DimPremiumDate.[sysId]
		,SUM(factpremium.[numPremiumAmount])
		,factpremium.[flgValidated]
	FROM 
		mephitic.[dbo].[tblFactBilledPremiumGroupSTAGING] factpremium
		LEFT JOIN tbldimGroup dimgroup WITH (NOLOCK)
				ON dimgroup.txtGroupNumber = factpremium.[group]
		LEFT JOIN tblDimCalendar DimBillDate WITH (NOLOCK)
				ON DimBillDate.datDate = factpremium.billdate
		LEFT JOIN tblDimCalendar DimPremiumDate WITH (NOLOCK)
				ON DimPremiumDate.datDate = factpremium.premiumdate 

	GROUP BY 
		dimgroup.[sysId]
		,DimBillDate.[sysid]
		,DimPremiumDate.[sysId]
		,factpremium.[flgValidated]

/*End tblFactBilledPremiumGroup*/




END











