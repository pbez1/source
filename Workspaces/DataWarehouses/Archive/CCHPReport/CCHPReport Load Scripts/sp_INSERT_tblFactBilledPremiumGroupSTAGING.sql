USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactBilledPremiumGroupSTAGING]    Script Date: 03/18/2009 10:08:51 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactBilledPremiumGroupSTAGING]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactBilledPremiumGroupSTAGING]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date of Change	Name			Description
--	2012-03-21		James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
-- =============================================
GO

CREATE PROCEDURE [dbo].[sp_INSERT_tblFactBilledPremiumGroupSTAGING]
	
AS

BEGIN

print 'Inserting BilledPremiumGroup Data'

TRUNCATE TABLE mephitic.DBO.tblFactBilledPremiumGroupSTAGING


INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING


	SELECT DISTINCT
		grpnum,
		CAST(SUBSTRING(bill_month,6,2)
			+'/15/'
			+CONVERT(VARCHAR,LEFT(bill_month,4)) as DATETIME) as datbilled,
		CAST(SUBSTRING(premium_month,6,2)
			+'/15/'
			+CONVERT(VARCHAR,LEFT(premium_month,4)) as DATETIME) as datpremium,
		sum(total_premium_amt),
		1

/*		
	Removed 4-23-2009 - AJS - CCHPReport Build 1.0.1
	FROM
	 COISTEPP.dbo.vw_premas WITH (NOLOCK)
*/

/*  ADDED 4-23-2009 - AJS - CCHPReport Build 1.0.1  */
	FROM
	 COISTEPP.dbo.agg_coi_premas WITH (NOLOCK)

	--WHERE
	--	LEFT(bill_month,4) >= '2006'
	--	AND LEFT(premium_month,4) >= '2006'
	GROUP BY
		grpnum,
		CAST(SUBSTRING(bill_month,6,2)
			+'/15/'
			+CONVERT(VARCHAR,LEFT(bill_month,4)) as DATETIME) ,
		CAST(SUBSTRING(premium_month,6,2)
			+'/15/'
			+CONVERT(VARCHAR,LEFT(premium_month,4)) as DATETIME)



/*Adding QVI data*/

--New way of doing things as of CCHP Report Build 1.4.1 AJS
--Just make sure to keep this table up to date 
INSERT INTO 
	mephitic.DBO.tblFactBilledPremiumGroupSTAGING
SELECT DISTINCT
	txtGroupNumber AS [Group],
	BillingDate as BillDate,
	PremiumDate as PremiumDate,
	PremiumAmount as NumPremiumAmount,
	1
FROM
	mephitic.DBO.tblSourceQVI_GroupPremium

/*Adding QVI data*/
--Old way of doing things,  removed for build 1.4.1 AJS

--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','10/15/2006','10/15/2006',450714.17,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','11/15/2006','11/15/2006',477612.41,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','12/15/2006','12/15/2006',478784.62,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','01/15/2007','01/15/2007',482980.30,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','02/15/2007','02/15/2007',483451.13,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','03/15/2007','03/15/2007',487745.45,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','04/15/2007','04/15/2007',484904.98,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','05/15/2007','05/15/2007',486818.45,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','06/15/2007','06/15/2007',482337.19,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','07/15/2007','07/15/2007',484526.58,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','08/15/2007','08/15/2007',479558.87,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','09/15/2007','09/15/2007',479558.87,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','10/15/2007','10/15/2007',480026.19,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','11/15/2007','11/15/2007',479034.41,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','12/15/2007','12/15/2007',490544.66,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','01/15/2008','01/15/2008',585081.51,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','02/15/2008','02/15/2008',581605.26,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','03/15/2008','03/15/2008',579108.20,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','04/15/2008','04/15/2008',584462.89,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','05/15/2008','05/15/2008',580454.73,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','06/15/2008','06/15/2008',579952.89,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','07/15/2008','07/15/2008',582866.00,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','08/15/2008','08/15/2008',584633.01,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('CFBLSD1','09/15/2008','09/15/2008',583284.55,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','10/15/2006','10/15/2006',193279.24,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','11/15/2006','11/15/2006',448206.04,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','12/15/2006','12/15/2006',460175.29,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','01/15/2007','01/15/2007',461402.37,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','02/15/2007','02/15/2007',447520.26,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','03/15/2007','03/15/2007',449010.61,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','04/15/2007','04/15/2007',453149.68,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','05/15/2007','05/15/2007',453881.88,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','06/15/2007','06/15/2007',452709.52,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','07/15/2007','07/15/2007',450145.53,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','08/15/2007','08/15/2007',446820.90,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','09/15/2007','09/15/2007',454844.62,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','10/15/2007','10/15/2007',495755.54,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','11/15/2007','11/15/2007',475233.69,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','12/15/2007','12/15/2007',478504.22,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','01/15/2008','01/15/2008',231858.51,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','02/15/2008','02/15/2008',234439.50,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','03/15/2008','03/15/2008',236709.29,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','04/15/2008','04/15/2008',234335.77,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','05/15/2008','05/15/2008',235356.36,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','06/15/2008','06/15/2008',234396.58,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','07/15/2008','07/15/2008',231330.40,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','08/15/2008','08/15/2008',229557.10,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','09/15/2008','09/15/2008',228726.20,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','10/15/2008','10/15/2008',197799.51,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','11/15/2008','11/15/2008',200354.84,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','12/15/2008','12/15/2008',200255.97,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','01/15/2009','01/15/2009',201581.63,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('SSD','01/15/2009','01/15/2009',152427.74,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('SSD','02/15/2009','02/15/2009',152210.89,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','02/15/2009','02/15/2009',199919.71,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('SSD','03/15/2009','03/15/2009',151127.35,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','03/15/2009','03/15/2009',201594.12,1)
----these two lines added 4/10/2009 - ajs
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('SSD','04/15/2009','04/15/2009',152487.76,1)
--INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING values ('QHDD','04/15/2009','04/15/2009',200814.36,1)





/*adding QNXT data */

INSERT INTO mephitic.DBO.tblFactBilledPremiumGroupSTAGING
SELECT DISTINCT

	CASE 
		WHEN enrollkeys.programid = 'PGM1000046' THEN 'ELG1006191-PPO'	--medicare ppo
		WHEN enrollkeys.programid = 'PGM1000047' THEN 'ELG1006191-HMO'	--medicare essentials
		ELSE enrollkeys.eligibleorgid
	end as grpnum
	,Premiuminvoicesubdetail.BilledStart as datbilled
	, Premiuminvoicesubdetail.PeriodStart as datpremium
	, SUM(Premiuminvoicesubdetail.PremiumAmt) as numpremiumamount
	, 1
FROM 
	plandata_clr.dbo.premiuminvoicesubdetail premiuminvoicesubdetail
	JOIN plandata_clr.dbo.enrollkeys enrollkeys
		ON premiuminvoicesubdetail.enrollid = enrollkeys.enrollid

WHERE premiuminvoicesubdetail.status <> 'void'
GROUP BY 
	CASE 
			WHEN enrollkeys.programid = 'PGM1000046' THEN 'ELG1006191-PPO'
		WHEN enrollkeys.programid = 'PGM1000047' THEN 'ELG1006191-HMO'
		ELSE enrollkeys.eligibleorgid
	end
	,Premiuminvoicesubdetail.BilledStart 
	, Premiuminvoicesubdetail.PeriodStart 



--Standardize GroupNumbers
update mephitic.DBO.tblFactBilledPremiumGroupSTAGING
SET [group] = X.TARGETGROUPNUMBER
FROM mephitic.dbo.tblCrossGroupNumber X
WHERE [group] = X.SOURCEGROUPNUMBER






END












