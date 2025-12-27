USE [CCHPREPORT]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/****** Object:  StoredProcedure [dbo].[sp_INSERT_Dimensions]    Script Date: 03/18/2009 09:58:25 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_Dimensions]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_Dimensions]


-- =============================================
-- Author:		Adam Sottosanti
-- Create date: 3/18/2009
--	Date		Author			Description of Change
--	2012-01-12	James Hanson	Removing PHTech benefit plan consolidation logic
--	2012-03-21	James Hanson	Removed references to or1sql01, all db's on or1sql01 are being move to or1sql03
--								Removed reference to or1sql01\sql2008prod1, all db's are being moved to or1sql03
--	2012-08-20	James Hanson	Added in DHS-CCO as a new Premium Type
--	2014-09-03	James Hanson	Changed ub92_bill_type_code table to bill_type_code due to db changes
--	2014-09-08	James Hanson	Trimed eob.description to 250 due to truncation error
--
-- =============================================
GO

--execute [sp_INSERT_Dimensions]

CREATE PROCEDURE [dbo].[sp_INSERT_Dimensions]
	
AS

BEGIN


/*Begin tbldimApprovalStatus*/
/*Tested 11/19/08*/
PRINT 'Inserting Approval Status'

TRUNCATE TABLE tbldimApprovalStatus

INSERT INTO tbldimApprovalStatus
    SELECT  'Approved',
			null
    UNION ALL
    SELECT  'Denied',
			null
/*End tbldimApprovalStatus*/   

/*Begin tblDimBenefit*/

PRINT 'Inserting Benefit Codes'

TRUNCATE TABLE tblDimBenefit

INSERT INTO tblDimBenefit
	--adding coi codes
	SELECT DISTINCT
		bencod,descrp,1,null,null,'COI',null,'COI'
	FROM
		 COISTEPP.dbo.benecode WITH (NOLOCK)
	WHERE bencod <> ''

	UNION
	--adding qvi codes
	SELECT DISTINCT
		bencod,descrp,1,null,null,'QVI',null,'QVI'
	FROM
		 COISTEPP.dbo.qvi_benecode_raw WITH (NOLOCK)
	WHERE bencod <> ''
	
	UNION
	--Adding in phtech exceptions as benefit codes  -- ajs 5/25/2010
	--2011-08-02 (jrh): added in max to pull in just one description... there are some duplicate codes in here
	SELECT DISTINCT
		exception_ud,max(exception_nm) as exception_nm,1,null,null,'PHT',null,'PHT'
	FROM
		PHTECHFULL.DBO.exception WITH (NOLOCK)
	WHERE exception_ud <> ''
	group by exception_ud

	UNION	--  Adding in a '' field for Foreign Key Constraints On ClaimDetail
	SELECT
		'','No Value',1,null,null,'COI',null,'COI'
	UNION	--  Adding in a '' field for Foreign Key Constraints On ClaimDetail
	SELECT
		'','No Value',1,null,null,'PHT',null,'PHT'
	UNION	--  Adding in a '' field for Foreign Key Constraints On ClaimDetail
	SELECT
		'','No Value',1,null,null,'QVI',null,'QVI'
	UNION	--  Adding in a '' field for Foreign Key Constraints On ClaimDetail
	SELECT
		'','No Value',1,null,null,'ESI',null,'ESI'
	UNION	--  Adding in a '' field for Foreign Key Constraints On ClaimDetail
	SELECT
		'','No Value',1,null,null,'QNX',null,'QNX'
	UNION	--  Adding RX benefitcodes
	SELECT
		'F','FORMULARY DRUG',1,null,null,'ESI',null,'ESI'
	UNION	
	SELECT
		'N','NON-FORMULARY DRUG',1,null,null,'ESI',null,'ESI'

/*Adding qnxt codes */

INSERT INTO tblDimBenefit

	SELECT DISTINCT
		rtrim(benefitid)+'_'+rtrim(planid) as benefitid
		,description,1,null,null,'QNX',null,'QNX'
	FROM
		 PLANDATA_cLR.DBO.benefit WITH (NOLOCK)
	WHERE benefitid <> '' AND benefitid IN (Select benefitid from PLANDATA_cLR.DBO.claimdetail)


PRINT 'Inserting Unknown BenefitCodes'

INSERT  INTO tblDimBenefit
	SELECT DISTINCT
		sysdimbenefitid,'UNKNOWN',0,null,null,sourcecode,null,sourcecode
	FROM    (	SELECT DISTINCT
					sysdimbenefitid,
					-- ADDEDD SOURCE CODE 12/4/2009 AJS
					sysdimsourceid as sourcecode
				  FROM
					mephitic.DBO.tblfactclaimlinestaging WITH (NOLOCK)
             ) asdf
    WHERE   sysdimbenefitid NOT IN	( SELECT DISTINCT
										txtBenefitCode
									 FROM
										tblDimBenefit 
									)


/*End tblDimBenefit*/

/*Begin tblDimBenefitPlan*/
PRINT 'Inserting BenefitPlans'

TRUNCATE TABLE tblDimBenefitPlan

INSERT INTO tblDimBenefitPlan
	SELECT DISTINCT
		benpkg,MAX(descrp),NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
		,1,null,null,'COI',NULL,'COI'
	FROM
		 COISTEPP.DBO.benepkg WITH (NOLOCK)
	GROUP BY 
		benpkg

	UNION
	SELECT DISTINCT
		benpkg,MAX(descrp),NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
		,1,null,null,'QVI',NULL,'QVI'
	FROM
		 COISTEPP.DBO.qvi_benepkg_raw WITH (NOLOCK)
	GROUP BY 
		benpkg

	--UNION
	--SELECT DISTINCT
	--	benpkg,MAX(descrp),NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
	--	,1,null,null,'PHT',NULL,'PHT'
	--FROM
	--	 COISTEPP.DBO.PHT_benepkg_raw WITH (NOLOCK)
	--GROUP BY 
	--	benpkg

	UNION
	--Phtech Benefit Plan Mania!
	SELECT DISTINCT
		benefitplan_ud,benefitplan_nm,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,CASE WHEN benefitplan_ud LIKE 'HKC%' THEN 1 ELSE NULL END AS flgVision 
		,CASE 
			WHEN benefitplan_ud LIKE 'HKC%' 
				THEN 1
			when benefitplan_ud like '%CCOA%'	--Medicaid CCOA coverage... always has dental
				then 1
			ELSE NULL 
		END AS flgDental
		,1,null,null,'PHT',NULL,'PHT'
	FROM PHTECHFULL.DBO.benefitplan WITH (NOLOCK)
	--where benefitplan_id not like 'CHS%' --20110314 (jrh): added (we will be adding thse in seperately
	--2012-01-12 (jrh): removing benefit plan consolidated logic
	UNION	--  Adding in a '' field for Foreign Key Constraints On ClaimDetail
	SELECT
		'','No Value',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
		,1,NULL,NULL,'',NULL,''

/* jrh, 2012-01-12: removing logic to consolidate plans for PHTech
--add in 2011 consolidated phtech benefit plans
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,','COIHS MHO - DJC (CD) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC MHO STD,CHS DJC PHY LTD,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC MHO STD,CHS DJC PHY PLS,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC MHO STD,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC PHY LTD,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC PHY PLS,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC CD STD,CHS DJC MHO STD,CHS DJC PHY LTD,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC CD STD,CHS DJC MHO STD,CHS DJC PHY PLS,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC CD STD,CHS DJC PHY LTD,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC CD STD,CHS DJC PHY PLS,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,','COIHS MHO - DJC (CD) - Plus, COIHS MHO - DJC (MH) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC MHO STD,CHS DJC PHY LTD,CHS DJC PHY PLS,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC MHO STD,CHS DJC PHY PLS,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC PHY LTD,','COIHS MHO - DJC (CD) - Plus, COIHS MHO - DJC (MH) - Plus, COIHS OHP - DJC (Phys) - Plus Limited','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC PHY LTD,CHS DJC PHY PLS,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC PHY LTD,CHS PHY CD LTD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC PHY LTD,CHS PHY CD PLS,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC PHY PLS,','COIHS MHO - DJC (CD) - Plus, COIHS MHO - DJC (MH) - Plus, COIHS OHP - DJC (Phys) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC PHY PLS,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC PHY PLS,CHS PHY CD PLS,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS DJC PHY STD,','COIHS MHO - DJC (CD) - Plus, COIHS MHO - DJC (MH) - Plus, COIHS OHP - DJC (Phys) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO PLS,CHS PHY CD PLS,','COIHS MHO - DJC (CD) - Plus, COIHS MHO - DJC (MH) - Plus, COIHS OHP - Other (Phys+CD) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO STD,CHS DJC PHY LTD,','COIHS MHO - DJC (CD) - Plus, COIHS MHO - DJC (MH) - Standard, COIHS OHP - DJC (Phys) - Plus Limited','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC MHO STD,CHS DJC PHY PLS,','COIHS MHO - DJC (CD) - Plus, COIHS MHO - DJC (MH) - Standard, COIHS OHP - DJC (Phys) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC PHY LTD,','COIHS MHO - DJC (CD) - Plus, COIHS OHP - DJC (Phys) - Plus Limited','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC PHY LTD,CHS DJC PHY PLS,','COIHS MHO - DJC (CD) - Plus, COIHS OHP - DJC (Phys) - Plus Limited, COIHS OHP - DJC (Phys) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC PHY LTD,CHS PHY CD LTD,','COIHS MHO - DJC (CD) - Plus, COIHS OHP - DJC (Phys) - Plus Limited, COIHS OHP - Other (Phys+CD) - Plus Limited','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC PHY PLS,','COIHS MHO - DJC (CD) - Plus, COIHS OHP - DJC (Phys) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC PHY PLS,CHS PHY CD PLS,','COIHS MHO - DJC (CD) - Plus, COIHS OHP - DJC (Phys) - Plus, COIHS OHP - Other (Phys+CD) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS DJC PHY STD,','COIHS MHO - DJC (CD) - Plus, COIHS OHP - DJC (Phys) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD PLS,CHS PHY CD PLS,','COIHS MHO - DJC (CD) - Plus, COIHS OHP - Other (Phys+CD) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC MHO PLS,','COIHS MHO - DJC (CD) - Standard, COIHS MHO - DJC (MH) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC PHY LTD,','COIHS MHO - DJC (CD) - Standard, COIHS MHO - DJC (MH) - Plus, COIHS OHP - DJC (Phys) - Plus Limited','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC PHY LTD,CHS DJC PHY PLS,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC PHY LTD,CHS DJC PHY STD,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC PHY PLS,','COIHS MHO - DJC (CD) - Standard, COIHS MHO - DJC (MH) - Plus, COIHS OHP - DJC (Phys) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC PHY STD,','COIHS MHO - DJC (CD) - Standard, COIHS MHO - DJC (MH) - Plus, COIHS OHP - DJC (Phys) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC MHO PLS,CHS DJC PHY STD,CHS PHY CD PLS,','COIHS - Unknown','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC MHO STD,CHS DJC PHY STD,','COIHS MHO - DJC (CD) - Standard, COIHS MHO - DJC (MH) - Standard, COIHS OHP - DJC (Phys) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC PHY LTD,CHS DJC PHY STD,','COIHS MHO - DJC (CD) - Standard, COIHS OHP - DJC (Phys) - Plus Limited, COIHS OHP - DJC (Phys) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC PHY STD,','COIHS MHO - DJC (CD) - Standard, COIHS OHP - DJC (Phys) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC CD STD,CHS DJC PHY STD,CHS PHY CD STD,','COIHS MHO - DJC (CD) - Standard, COIHS OHP - DJC (Phys) - Standard, COIHS OHP - Other (Phys+CD) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC MHO PLS,','COIHS MHO - DJC (MH) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC MHO PLS,CHS DJC MHO STD,','COIHS MHO - DJC (MH) - Plus, COIHS MHO - DJC (MH) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC MHO PLS,CHS DJC PHY LTD,','COIHS MHO - DJC (MH) - Plus, COIHS OHP - DJC (Phys) - Plus Limited','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC MHO PLS,CHS DJC PHY PLS,','COIHS MHO - DJC (MH) - Plus, COIHS OHP - DJC (Phys) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC MHO PLS,CHS DJC PHY PLS,CHS PHY CD PLS,','COIHS MHO - DJC (MH) - Plus, COIHS OHP - DJC (Phys) - Plus, COIHS OHP - Other (Phys+CD) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC MHO PLS,CHS PHY CD LTD,','COIHS MHO - DJC (MH) - Plus, COIHS OHP - Other (Phys+CD) - Plus Limited','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC MHO PLS,CHS PHY CD LTD,CHS PHY CD PLS,','COIHS MHO - DJC (MH) - Plus, COIHS OHP - Other (Phys+CD) - Plus Limited, COIHS OHP - Other (Phys+CD) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC MHO PLS,CHS PHY CD PLS,','COIHS MHO - DJC (MH) - Plus, COIHS OHP - Other (Phys+CD) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC MHO STD,','COIHS MHO - DJC (MH) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC PHY LTD,','COIHS OHP - DJC (Phys) - Plus Limited','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC PHY PLS,','COIHS OHP - DJC (Phys) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS DJC PHY STD,','COIHS OHP - DJC (Phys) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS PHY CD LTD,','COIHS OHP - Other (Phys+CD) - Plus Limited','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS PHY CD LTD,CHS PHY CD PLS,','COIHS OHP - Other (Phys+CD) - Plus Limited, COIHS OHP - Other (Phys+CD) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS PHY CD LTD,CHS PHY CD STD,','COIHS OHP - Other (Phys+CD) - Plus Limited, COIHS OHP - Other (Phys+CD) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS PHY CD PLS,','COIHS OHP - Other (Phys+CD) - Plus','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS PHY CD PLS,CHS PHY CD STD,','COIHS OHP - Other (Phys+CD) - Plus, COIHS OHP - Other (Phys+CD) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
INSERT INTO tblDimBenefitPlan SELECT 'CHS PHY CD STD,','COIHS OHP - Other (Phys+CD) - Standard','COIHS',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,1,NULL,NULL,0 AS flgVision, 0 AS flgDental
  ,1,null,null,'PHT',NULL,'PHT'
*/

--select * from tblDimBenefitPlan

--ADDING qnxt data
INSERT INTO tblDimBenefitPlan
	SELECT DISTINCT
		planid,MAX(description),NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
		,1,null,null,'QNX',NULL,'QNX'
	FROM
		 Plandata_Clr.dbo.benefitplan WITH (NOLOCK)
		
	WHERE planid <> ''
	GROUP BY 
		planid

PRINT 'Inserting Unknown BenefitPlans On Claims'

INSERT INTO tblDimBenefitPlan
	SELECT DISTINCT
		sysdimbenefitplanid,'UNKNOWN',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
		,0,NULL,NULL,'',NULL,''
				
   	FROM    (	SELECT DISTINCT
					sysdimbenefitplanid
				  FROM
					mephitic.DBO.tblfactclaimlinestaging WITH (NOLOCK)
             ) asdf
    WHERE   sysdimbenefitplanid NOT IN		( SELECT DISTINCT
													txtBenefitPlanCode
											   FROM
													dbo.tblDimBenefitPlan 
											)	

PRINT 'Inserting Unknown BenefitPlans On MemberMonths'

INSERT INTO tblDimBenefitPlan
	SELECT DISTINCT
		benpkg,'UNKNOWN',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
		,0,NULL,NULL,'',NULL,''
				
    FROM    (	
		SELECT DISTINCT
            h.benpkg
				FROM
					(
					SELECT
						disTinct txtdimbenefitplancode  as benpkg
					from 
						mephitic.dbo.tblsourceCOI_DimMemberCoverage with (nolock)
					where 
							datexpiration >= '1/1/2006' 
							and dateffective <> datexpiration
					union
						SELECT
						disTinct txtdimbenefitplancode  as benpkg
					from 
						mephitic.dbo.tblsourcePHTECH_DimMemberCoverage with (nolock)
					where 
							datexpiration >= '1/1/2006' 
							and dateffective <> datexpiration

					union
						SELECT
						disTinct txtdimbenefitplancode  as benpkg
					from 
						mephitic.dbo.tblsourceQVI_DimMemberCoverage with (nolock)
					where 
							datexpiration >= '1/1/2006' 
							and dateffective <> datexpiration


					union
						SELECT
						disTinct txtdimbenefitplancode  as benpkg
					from 
						mephitic.dbo.tblsourceQNXT_DimMemberCoverage with (nolock)
					where 
							datexpiration >= '1/1/2006' 
							and dateffective <> datexpiration
				)h

             ) asdf
	WHERE   benpkg NOT IN			(	SELECT DISTINCT
											txtBenefitPlanCode
										FROM
											dbo.tblDimBenefitPlan 
									)	

/**************Updating crosswalks that will be used to assign program and product*********/

		--update plan to program crosswalk
		INSERT INTO [Mephitic].[dbo].[tblCrossPlanCodeToProgram]
		SELECT 'QNX' AS [SourceCode]
			  ,planid AS [BenefitPlanCode]
			  ,programid AS [ProgramId]
			  ,1 as [FlgValidated]
		  FROM plandata_clr.dbo.benefitplan

		where planid collate SQL_Latin1_General_CP1_CI_AS 
					not in (
								select distinct benefitplancode
								from [Mephitic].[dbo].[tblCrossPlanCodeToProgram]
							)


		--update program to product crosswalk
		INSERT INTO [Mephitic].[dbo].[tblCrossProgramToProduct]

		SELECT programid as [ProgramId]
			  ,description AS [ProgramDescription]
			  ,'' AS [ProductCode]
			  ,'' AS [ProductDescription]
			  ,0 as [FlgValidated]

		FROM plandata_clr.dbo.program

		where programid collate SQL_Latin1_General_CP1_CI_AS 
					not in (
								select distinct programid
								from [Mephitic].[dbo].[tblCrossProgramToProduct]
							)

/**************Updating tbldimBenefitplan with program/product info*********/

	UPDATE tblDimBenefitPlan
	SET txtprogramcode = programid
	FROM MEPHITIC.dbo.tblCrossPlanCodeToProgram
	where txtbenefitplancode = benefitplancode

	UPDATE tblDimBenefitPlan
	SET txtprogramname = programdescription
		, txtproductcode = productcode
		, txtproductname = productdescription
	FROM MEPHITIC.dbo.tblCrossProgramToProduct
	where txtprogramcode = programid

	--update script for Medicaid plans
	UPDATE vsDimBenefitPlan
	set ProgramCode = 'COIHS'
		,ProgramName = 'Medicaid (OHP)'
		,ProductCode = 'OHP'
		,ProductName = 'Medicaid (OHP)'
	where
		BenefitPlanCode like 'CHS%' and SourceCode = 'PHT'

	/*Update teh Medciare PPO Plan to Product code PPO*/
	UPDATE tblDimBenefitPlan
	SET txtprogramname = programdescription
		, txtproductcode = 'PPO'
		, txtproductname = 'Preferred Provider Organization'
	FROM 
		MEPHITIC.dbo.tblCrossProgramToProduct
	where 
		txtprogramcode = programid
		and txtBenefitPlanCode = 'BPL100782'
	
 

--SELECT * FROM tblDimBenefitPlan where txtproductcode = 'unk'


/**************Updating tbldimBenefitplan with SOB Information*********/

/*  Modifierd 3/8/2010 by ajs								*/
/*  changed from mephitic sob table to use sharepoint		*/
/*	--removed... data aged off, no longer valid
UPDATE
	[CCHPReport].[dbo].[tblDimBenefitPlan]
SET   
			[flgIsHDHP] =											CASE 
																		WHEN IsHDHP = 'Y' 
																		THEN 1 
																		WHEN IsHDHP = 'n' 
																		then 0 
																		else null 
																	end
			, [numIndividualInNetworkDeductible] =					CASE 
																		WHEN ISNUMERIC([IndividualInNetworkDeductible]) = 1
																		THEN CONVERT(DECIMAL(18,2),[IndividualInNetworkDeductible])
																		ELSE NULL
																	END 
			, [numFamilyInNetworkDeductible] = 						CASE 
																		WHEN ISNUMERIC([FamilyInNetworkDeductible]) = 1
																		THEN CONVERT(DECIMAL(18,2),[FamilyInNetworkDeductible])
																		ELSE NULL
																	END 
			, [numIndividualOutOfNetworkDeductible] =				CASE 
																		WHEN ISNUMERIC([IndividualOutOfNetworkDeductible]) = 1
																		THEN CONVERT(DECIMAL(18,2),[IndividualOutOfNetworkDeductible])
																		ELSE NULL
																	END 
			, [numFamilyOutOfNetworkDeductible] =					CASE 
																		WHEN ISNUMERIC([FamilyOutOfNetworkDeductible]) = 1
																		THEN CONVERT(DECIMAL(18,2),[FamilyOutOfNetworkDeductible])
																		ELSE NULL
																	END 
			, [numIndividualInNetworkOutOfPocketMaximum] =			CASE 
																		WHEN ISNUMERIC([IndividualInNetworkOutOfPocketMaximum]) = 1
																		THEN CONVERT(DECIMAL(18,2),[IndividualInNetworkOutOfPocketMaximum])
																		ELSE NULL
																	END 
			, [numFamilyInNetworkOutOfPocketMaximum] =				CASE 
																		WHEN ISNUMERIC([FamilyInNetworkOutOfPocketMaximum]) = 1
																		THEN CONVERT(DECIMAL(18,2),[FamilyInNetworkOutOfPocketMaximum])
																		ELSE NULL
																	END 
			, [numIndividualOutOfNetworkOutOfPocketMaximum] =		CASE 
																		WHEN ISNUMERIC([IndividualOutOfNetworkOutOfPocketMaximum]) = 1
																		THEN CONVERT(DECIMAL(18,2),[IndividualOutOfNetworkOutOfPocketMaximum])
																		ELSE NULL
																	END 
			, [numFamilyOutOfNetworkOutOfPocketMaximum] =			CASE 
																		WHEN ISNUMERIC([FamilyOutOfNetworkOutOfPocketMaximum]) = 1
																		THEN CONVERT(DECIMAL(18,2),[FamilyOutOfNetworkOutOfPocketMaximum])
																		ELSE NULL
																	END 
			, [numInNetworkCoinsurancePercentage] =					CASE 
																		WHEN ISNUMERIC([InNetworkCoinsurancePercentage]) = 1
																		THEN CONVERT(DECIMAL(18,2),[InNetworkCoinsurancePercentage])
																		ELSE NULL
																	END 
			, [numOutOfNetworkCoinsurancePercentage] =				CASE 
																		WHEN ISNUMERIC([OutOfNetworkCoinsurancePercentage]) = 1
																		THEN CONVERT(DECIMAL(18,2),[OutOfNetworkCoinsurancePercentage])
																		ELSE NULL
																	END 
			, [numInNetworkPCPOfficeVisitCopay] =					CASE 
																		WHEN ISNUMERIC([InNetworkPCP-OfficeVisitCopay]) = 1
																		THEN CONVERT(DECIMAL(18,2),[InNetworkPCP-OfficeVisitCopay])
																		ELSE NULL
																	END 
			, [numInNetworkPCPOfficeVisitCoinsurancePercentage] =	CASE 
																		WHEN ISNUMERIC([InNetworkPCP-OfficeVisitCoinsurancePercentage]) = 1
																		THEN CONVERT(DECIMAL(18,2),[InNetworkPCP-OfficeVisitCoinsurancePercentage])
																		ELSE NULL
																	END 
			, [numInNetworkSpecialistCopay] =						CASE 
																		WHEN ISNUMERIC([InNetworkSpecialistCopay]) = 1
																		THEN CONVERT(DECIMAL(18,2),[InNetworkSpecialistCopay])
																		ELSE NULL
																	END 
			, [numInNetworkSpecialistCoinsurancePercentage] =		CASE 
																		WHEN ISNUMERIC([InNetworkSpecialistCoinsurancePercentage]) = 1
																		THEN CONVERT(DECIMAL(18,2),[InNetworkSpecialistCoinsurancePercentage])
																		ELSE NULL
																	END 
			, [numERCopay] =										CASE 
																		WHEN ISNUMERIC([ERCopay]) = 1
																		THEN CONVERT(DECIMAL(18,2),[ERCopay])
																		ELSE NULL
																	END 
			, [numERCoinsurancePercentage] =						CASE 
																		WHEN ISNUMERIC([ERCoinsurancePercentage]) = 1
																		THEN CONVERT(DECIMAL(18,2),[ERCoinsurancePercentage])
																		ELSE NULL
																	END 
			, [numLifetimeMaximum] =								CASE 
																		WHEN ISNUMERIC([LifetimeMaximum]) = 1
																		THEN CONVERT(DECIMAL(18,2),[LifetimeMaximum])
																		ELSE NULL
																	END 
			, [flgPharmacy] =										CASE 
																		WHEN [Pharmacy] = 'Y' 
																			THEN 1 
																		WHEN [Pharmacy] = 'n' 
																			THEN 0 
																		else null 
																	end
			, [flgAlternativeCare] =								CASE 
																		WHEN [AltCare] = 'Y' 
																			THEN 1 
																		WHEN [AltCare] = 'n' 
																			THEN 0 
																		else null 
																	end
			, [flgChiropractic] =									CASE 
																		WHEN [Chiro] = 'Y' 
																			THEN 1 
																		WHEN [Chiro] = 'n' 
																			THEN 0 
																		else null 
																	end
			, [flgVision] =											CASE 
																		WHEN [Vision] = 'Y' 
																			THEN 1 
																		WHEN [Vision] = 'n' 
																			THEN 0 
																		else null 
																	end
		--  , [flgDental] = [Dental]
	 
FROM
(

	SELECT float1                 AS [Active], 
		   nvarchar4              AS [AffiliatedNetworks], 
		   nvarchar5              AS [AltCare], 
		   nvarchar6              AS [AltCareRiderId], 
		   tp_moderationstatus    AS [ApprovalStatus], 
		   ntext1                 AS [ApproverComments], 
		   tp_hasattachment       AS [Attachments], 
		   nvarchar1              AS [BenefitPlanCode], 
		   nvarchar3              AS [BenefitPlanName], 
		   nvarchar7              AS [Chiro], 
		   tp_contenttypeid       AS [ContentTypeID], 
		   tp_ContentTypeId       AS [ContentType], 
		   tp_copysource          AS [CopySource], 
		   tp_author              AS [CreatedBy], 
		   tp_created             AS [Created], 
		   nvarchar8              AS [Deductible], 
		   nvarchar29             AS [ERCoinsurancePercentage], 
		   nvarchar35             AS [ERCopay], 
		   nvarchar9              AS [ERCopay2], 
		   nvarchar22             AS [FamilyInNetworkDeductible], 
		   nvarchar26             AS [FamilyInNetworkOutOfPocketMaximum], 
		   nvarchar24             AS [FamilyOutofNetworkDeductible], 
		   nvarchar28             AS [FamilyOutOfNetworkOutOfPocketMaximum], 
		   nvarchar2              AS [FileType], 
		   tp_guid                AS [GUID], 
		   tp_hascopydestinations AS [HasCopyDestinations], 
		   tp_id                  AS [ID], 
		   nvarchar10             AS [IdCardId], 
		   nvarchar36             AS [InNetworkCoinsurancePercentage], 
		   nvarchar32             AS [InNetworkPCP-OfficeVisitCoinsurancePercentage], 
		   nvarchar31             AS [InNetworkPCP-OfficeVisitCopay], 
		   nvarchar34             AS [InNetworkSpecialistCoinsurancePercentage], 
		   nvarchar33             AS [InNetworkSpecialistCopay], 
		   nvarchar21             AS [IndividualInNetworkDeductible], 
		   nvarchar25             AS [IndividualInNetworkOutOfPocketMaximum], 
		   nvarchar23             AS [IndividualOutOfNetworkDeductible], 
		   nvarchar27             AS [IndividualOutOfNetworkOutOfPocketMaximum], 
		   nvarchar11             AS [InitialPacketId], 
		   tp_instanceid          AS [InstanceID], 
		   tp_iscurrentversion    AS [IsCurrentVersion], 
		   nvarchar20             AS [IsHDHP], 
		   tp_level               AS [Level], 
		   nvarchar37             AS [LifetimeMaximum], 
		   tp_editor              AS [ModifiedBy], 
		   tp_modified            AS [Modified], 
		   nvarchar12             AS [OfficeCopay], 
		   tp_itemorder           AS [Order], 
		   nvarchar30             AS [OutofNetworkCoinsurancePercentage], 
		   tp_version             AS [owshiddenversion], 
		   nvarchar13             AS [PacketId], 
		   nvarchar39             AS [Pharmacy], 
		   nvarchar14             AS [RX], 
		   nvarchar15             AS [RXBin], 
		   nvarchar16             AS [RXCoverageRiderId], 
		   nvarchar17             AS [RXGroup], 
		   nvarchar18             AS [RXPcn], 
		   nvarchar19             AS [SpecialistCopay], 
		   tp_uiversion           AS [UIVersion], 
		   tp_uiversionstring     AS [Version], 
		   nvarchar38             AS [Vision], 
		   tp_workflowinstanceid  AS [WorkflowInstance ID], 
		   tp_workflowversion     AS [WorkflowVersion] 


	FROM   [spf-sv-spdb1].WSS_CONTENT_PSWeb_PRocess.dbo.userdata 
	WHERE  (tp_listid = 'DBF57DAB-B332-4F73-B5DA-7FB7F89D7870') 
)  sharepointinfo

	WHERE sharepointinfo.benefitplancode COLLATE SQL_Latin1_General_CP1_CI_AS = txtbenefitplancode

*/

UPDATE
	[CCHPReport].[dbo].[tblDimBenefitPlan]

SET 
	flgMedical =	CASE 
						WHEN txtbenefitplancode in	--set to False when Dental/Vision Only Plan
						(
							'KNPV1D1',   
							'NOSV1D1',   
							'NSDV',
							'PBVD',
							'BGRD',
							'KPDV',
							'PBCV1D1'   
						)
						THEN 0
						ELSE 1
					end


/**************INSERT benefit plans into MEPHITIC.dbo.tblCrossBenefitPlantoPBP if not currently there*********/

PRINT 'Inserting benefit plans into MEPHITIC.dbo.tblCrossBenefitPlantoPBP if not currently there'

INSERT INTO MEPHITIC.dbo.tblCrossBenefitPlantoPBP
SELECT 
	bp.txtBenefitPlanCode as BenefitPlanCode
	,NULL as Contract
	,NULL as PBP
	,0 as FlgValidated
	
from [CCHPReport].[dbo].[tblDimBenefitPlan] bp
where
	bp.txtprogramname like '%medicare%'
	and
	txtBenefitPlanCode not in
	(	
		select benefitplancode
		from mephitic.dbo.tblCrossBenefitPlantoPBP
	)

/**************Updating tbldimBenefitplan with Medicare PBP & Contract ID information*********/

PRINT 'Updating Contract Info'
--Update Contract Info
UPDATE
	[CCHPReport].[dbo].[tblDimBenefitPlan]
SET txtMedicareContract =
	isnull(
	(
		select tblCrossBenefitPlantoPBP.[Contract]
		from MEPHITIC.dbo.tblCrossBenefitPlantoPBP
		where tblCrossBenefitPlantoPBP.BenefitPlanCode = [tblDimBenefitPlan].txtBenefitPlanCode
	),'Unknown')	--if not in xwalk set to Unknown

where
	txtprogramname like '%medicare%'	--pull all medicare benefit plans
	OR
	txtprogramname like '%MA Essentials%'   --added 2011-05-13 jrh                
PRINT 'Updating PBP Info'
--Update PBP Info
UPDATE
	[CCHPReport].[dbo].[tblDimBenefitPlan]
SET txtMedicarePBP =
	isnull(
	(
		select tblCrossBenefitPlantoPBP.PBP
		from MEPHITIC.dbo.tblCrossBenefitPlantoPBP
		where tblCrossBenefitPlantoPBP.BenefitPlanCode = [tblDimBenefitPlan].txtBenefitPlanCode
	),'Unknown')	--if not in xwalk set to Unknown

where
	txtprogramname like '%medicare%'	--pull all medicare benefit plans
	OR
	txtprogramname like '%MA Essentials%'   --added 2011-05-13 jrh


/*End tblDimBenefitPlan*/

/*Begin tblDimBenefitType*/
PRINT 'Inserting tblDimBenefitType'

TRUNCATE TABLE tblDimBenefitType

INSERT INTO tblDimBenefitType

    SELECT  'HOS','Hospital',1,	NULL
    UNION ALL
    SELECT  'PRF','Professional',1,NULL
    UNION ALL
    SELECT  'CHR','Chiro / Alt Care',1,NULL
    UNION ALL
    SELECT  'VIS','Vision',1,NULL			
    UNION ALL
    SELECT  'DEN','Dental',1,NULL
    UNION ALL
    SELECT  'ORX','Outpatient Rx',1,NULL
    UNION ALL
    SELECT  'OTH','Other',1,NULL
    UNION ALL
    SELECT  'RX','Pharmacy',1,NULL

/*End tblDimBenefitType*/

/*Begin tblBillType*/

PRINT 'Inserting BillTypes'

	TRUNCATE TABLE tblDimBillType
	INSERT INTO dbo.tblDimBillType
		SELECT 
			'0'+bill_type_code_ud, bill_type_code_nm, 1, NULL, NULL, NULL
		FROM PHTECHFULL.dbo.bill_type_code

PRINT 'Inserting Missing BillTypes'

INSERT INTO dbo.tblDimBillType
	SELECT DISTINCT
		sysdimbilltypeid,'Unknown', 0, NULL, 'Unknown', NULL		
	 FROM    ( SELECT DISTINCT
						sysdimbilltypeid 
                  FROM      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
						
                ) asdf
     WHERE   sysdimbilltypeid
				 NOT IN		(	SELECT DISTINCT
                                        txtBillTypeCode
									FROM   
										dbo.tblDimBillType
								)
		
/*End tblBillType*/

/*Begin tblDimCalendar*/

PRINT 'Inserting Time Table'
--
--	truncate table tblDimCalendar
--	INSERT INTO tblDimCalendar
--
--	SELECT
--		[Day_Timestamp]
--		, [Day_Key]
--		, [Day_Name]
--		, [Day_Text]
--		, [Day_WeekdayName]
--		, [Day_IsWorkday]
--		, [Day_NumberInWeek]
--		, [Day_NumberInMonth]
--		, [Day_NumberInYear]
--		,[Day_NumberInFiscalYear]
--		,[Day_NumberSinceBeginning]
--		,[Week_Name]
--		,[Week_Text]
--		,[Week_NumberInYear]
--		,[Month_Name]
--		,[Month_Text]
--		,[Month_NumberInYear]
--		,[Month_NumberInFiscalYear]
--		,[Season_Name]
--		,[Season_Text]
--		,[Quarter_Name]
--		,[Quarter_Text]
--		,[Quarter_NumberInYear]
--		,[FiscalQuarter_Name]
--		,[FiscalQuarter_Text]
--		,[FiscalQuarter_NumberInFiscalYear]
--		,[Semester_Name]
--		,[Semester_Text]
--		,[Semester_NumberInYear]
--		,[FiscalSemester_Name]
--		,[FiscalSemester_Text]
--		,[FiscalSemester_NumberInFiscalYear]
--		,[Year_Name]
--		,[Year_Text]
--		,[FiscalYear_Name]
--		,[FiscalYear_Text]
--
--	FROM Mephitic.dbo.time
--	WHERE [Day_Name] <> ''


/*  added for CCHPReport Build 1.0.1  
	updating time dimension to 1900 - 2100 
*/
--
--drop table tempdate
--create table tempdate (mysysID bigint, mydate datetime)
--
--DROP TABLE ajstblDimCalendar
--select * into ajstblDimCalendar from tblDimCalendar 
--truncate table ajstblDimCalendar
--
--declare @date datetime
--declare @sysId bigint
--
--set @date = '1900-01-01'
--set @sysId = 1
--
--while @date <= '2100-12-31'
--      begin
--            insert into tempdate
--            select @sysId, @date 
--            set @date = dateadd(day,1,@date)
--            set @sysId = @sysId + 1
--      end
--
--
--insert into AJStblDimCalendar
--select /*sysid
--     , */datdate
--     , myyear+mymonth+myday as caldateid
--     , cast(intDayNumberInMonth as varchar)+'/'+cast(intMonthNumberInYear as varchar) txtDayName
--     , txtMonthText+' '+cast(intDayNumberInMonth as varchar) txtDayText
--     , myweekdayname as txtDayWeekdayName
--     , flgDayIsWorkday
--     , intDayNumberInWeek
--     , intDayNumberInMonth
--     , intDayNumberInYear
--       , intDayNumberInFiscalYear
--       , intDayNumberSinceBeginning
--       , txtWeekName
--       , txtWeekText
--       , intWeekNumberInYear
--       , txtMonthName
--       , txtMonthText
--       , intMonthNumberInYear
--       , intMonthNumberInFiscalYear
--       , txtSeasonName
--       , txtSeasonText
--       , txtQuarterName
--       , txtQuarterText
--       , intQuarterNumberInYear
--       , txtFiscalQuarterName
--       , txtFiscalQuarterText
--       , intFiscalQuarterNumberInFiscalYear
--       , txtSemesterName
--       , txtSemesterText
--       , intSemesterNumberInYear
--       , txtFiscalSemesterName
--       , txtFiscalSemesterText
--       , intFiscalSemesterNumberInFiscalYear
--       , txtYearName
--       , txtYearText
--       , txtFiscalYearName
--       , txtFiscalYearText
--  from (
--      select mysysID sysid
--             , mydate datdate 
--             , cast(year(mydate) as varchar) myyear
--             , right('0'+cast(month(mydate) as varchar),2) mymonth
--             , right('0'+cast(day(mydate) as varchar),2) myday
--             , datename(month,mydate) mymonthname
--             , datename(weekday,mydate) myweekdayname
--             , case when datename(weekday,mydate) in ('Monday','Tuesday','Wednesday','Thursday','Friday') then 1 else 0 end as flgDayIsWorkDay -- TBD
--             , '' intDayNumberInWeek -- TBD
--             , day(mydate) intDayNumberInMonth
--             , datename(dayofyear,mydate) intDayNumberInYear
--             , '' intDayNumberInFiscalYear
--             , '' intDayNumberSinceBeginning
--             , '' txtWeekName
--             , '' txtWeekText
--             , datename(week,mydate) intWeekNumberInYear
--             , right('0'+cast(month(mydate) as varchar),2) txtMonthName
--             , datename(month,mydate) txtMonthText
--             , month(mydate) intMonthNumberInYear
--             , '' intMonthNumberInFiscalYear
--             , '' txtSeasonName
--             , '' txtSeasonText
--             , 'Q'+cast(datename(quarter,mydate) as varchar) txtQuarterName
--             , cast(datename(quarter,mydate) as varchar)
--             + case datename(quarter,mydate) when 1 then 'st'
--                                                             when 2 then 'nd'
--                                                             when 3 then 'rd'
--                                                             when 4 then 'th' else '' end + ' Quarter' txtQuarterText
--             , datename(quarter,mydate) intQuarterNumberInYear
--             , '' txtFiscalQuarterName
--             , '' txtFiscalQuarterText
--             , '' intFiscalQuarterNumberInFiscalYear
--             , '' txtSemesterName
--             , '' txtSemesterText
--             , '' intSemesterNumberInYear
--             , '' txtFiscalSemesterName
--             , '' txtFiscalSemesterText
--             , '' intFiscalSemesterNumberInFiscalYear
--             , year(mydate) txtYearName
--             , year(mydate) txtYearText
--             , '' txtFiscalYearName
--             , '' txtFiscalYearText
--        from tempdate ) t
--
--TRUNCATE TABLE tbldimCalendar
--
--INSERT INTO tbldimCalendar
--
--SELECT [datDate]
--      ,[sysCalDateId]
--      ,[txtDayName]
--      ,[txtDayText]
--      ,[txtDayWeekdayName]
--      ,[flgDayIsWorkday]
--      ,[intDayNumberInWeek]
--      ,[intDayNumberInMonth]
--      ,[intDayNumberInYear]
--      ,[intDayNumberInFiscalYear]
--      ,[intDayNumberSinceBeginning]
--      ,[txtWeekName]
--      ,[txtWeekText]
--      ,[intWeekNumberInYear]
--      ,[txtMonthName]
--      ,[txtMonthText]
--      ,[intMonthNumberInYear]
--      ,[intMonthNumberInFiscalYear]
--      ,[txtSeasonName]
--      ,[txtSeasonText]
--      ,[txtQuarterName]
--      ,[txtQuarterText]
--      ,[intQuarterNumberInYear]
--      ,[txtFiscalQuarterName]
--      ,[txtFiscalQuarterText]
--      ,[intFiscalQuarterNumberInFiscalYear]
--      ,[txtSemesterName]
--      ,[txtSemesterText]
--      ,[intSemesterNumberInYear]
--      ,[txtFiscalSemesterName]
--      ,[txtFiscalSemesterText]
--      ,[intFiscalSemesterNumberInFiscalYear]
--      ,[txtYearName]
--      ,[txtYearText]
--      ,[txtFiscalYearName]
--      ,[txtFiscalYearText]
--FROM [CCHPReport].[dbo].[ajstblDimCalendar]


PRINT 'adding missing paid dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, pidate,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT 
						convert(varchar(10),sysDimCalendarIdPaid,112) as dateid, 
						CONVERT(VARCHAR(10),sysDimCalendarIdPaid,101) AS pidate
                  FROM      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),pidate,101) 
												NOT IN ( SELECT DISTINCT
																CONVERT(VARCHAR(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)

PRINT 'adding missing service dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, svcdat,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdService,112) as dateid, 
						CONVERT(VARCHAR(10),sysDimCalendarIdService,101) as svcdat
                  FROM      
						      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),svcdat,101) NOT IN ( SELECT DISTINCT
																CONVERT(VARCHAR(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)



PRINT 'adding missing Receive dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, recdate,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdReceive,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdReceive,101) as recdate
                  FROM mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),recdate,101)  
														NOT IN ( SELECT DISTINCT
																	convert(varchar(10),datdate,101) 
															 FROM   
																	dbo.tblDimCalendar 
															)




PRINT 'adding missing Create dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, sysdat,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdCreate,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdCreate,101) as sysdat
                  FROM      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),sysdat,101)  
														 NOT IN ( SELECT DISTINCT
																convert(varchar(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)




PRINT 'adding missing clean dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, cleandate,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdClean,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdClean,101) as cleandate
                  FROM      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),cleandate,101)  
														 NOT IN ( SELECT DISTINCT
																convert(varchar(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)




PRINT 'adding missing EndingService dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, enddat,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdServiceEnd,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdServiceEnd,101) as enddat
                  FROM      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),enddat,101)  
												NOT IN ( SELECT DISTINCT
																convert(varchar(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)



PRINT 'adding missing Claim.Start dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, sysDimCalendarIdStart,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdStart,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdStart,101) as sysDimCalendarIdStart
                  FROM      
						mephitic.dbo.tblfactclaimstaging WITH (NOLOCK)
                ) asdf
        WHERE   convert(varchar(10),sysDimCalendarIdStart,101)
												NOT IN ( SELECT DISTINCT
																convert(varchar(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)



PRINT 'adding missing Claim.end dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, sysDimCalendarIdEnd,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdEnd,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdEnd,101) as sysDimCalendarIdEnd
                  FROM      
						mephitic.dbo.tblfactclaimstaging WITH (NOLOCK)
                ) asdf
        WHERE   convert(varchar(10),sysDimCalendarIdEnd,101)
												NOT IN ( SELECT DISTINCT
																convert(varchar(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)






----------------------------------  these were added 6-1-2009 for cchp report build 1.2.0 ajs

PRINT 'adding missing delete dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, deletedate,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdDelete,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdDelete,101) as deletedate
                  FROM      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),deletedate,101)  
												NOT IN ( SELECT DISTINCT
																convert(varchar(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)


PRINT 'adding missing enabled dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, enableddate,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdEnabled,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdEnabled,101) as enableddate
                  FROM      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),enableddate,101)  
												NOT IN ( SELECT DISTINCT
																convert(varchar(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)


PRINT 'adding missing last update dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, lastupdatedate,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdLastUpdate,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdLastUpdate,101) as lastupdatedate
                  FROM      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),lastupdatedate,101)  
												NOT IN ( SELECT DISTINCT
																convert(varchar(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)

----------------------------------


PRINT 'adding missing admission dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, admdat,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),sysDimCalendarIdAdmission,112) as dateid, 
						convert(varchar(10),sysDimCalendarIdAdmission,101) as admdat
                  FROM      
						mephitic.dbo.tblfactclaimlinestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),admdat,101) 
												 NOT IN ( SELECT DISTINCT
																convert(varchar(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)






PRINT 'adding missing claim procedure dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, datprocedure,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),datprocedure,112) as dateid, 
						CONVERT(VARCHAR(10),datprocedure,101) AS datprocedure
                  FROM      
						mephitic.dbo.tblfactclaimICD9Procedurestaging WITH (NOLOCK)
                ) asdf
        WHERE   CONVERT(VARCHAR(10),datprocedure,101) 
												NOT IN ( SELECT DISTINCT
																CONVERT(VARCHAR(10),datDate,101)
														 FROM   
																dbo.tblDimCalendar 
														)





------------------
PRINT 'adding missing BilledPremium BillDates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, BILLDATE,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),billdate,112) as dateid, 
						billdate AS BILLDATE
				 
                  FROM      
						MEPHITIC.dbo.tblFactBilledPremiumGroupSTAGING WITH (NOLOCK)

                ) asdf
        WHERE   BILLDATE  NOT IN ( SELECT DISTINCT
                                        datDate
									FROM   
										dbo.tblDimCalendar 
								)

PRINT 'adding missing BilledPremium PremiumDates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, PremiumDate,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),PREMIUMDATE,112) as dateid, 
						PREMIUMDATE AS PREMIUMDATE
				 
                  FROM      
						MEPHITIC.dbo.tblFactBilledPremiumGroupSTAGING WITH (NOLOCK)
				 
                ) asdf
        WHERE   PremiumDate  NOT IN (	SELECT DISTINCT
											datDate
										FROM   
											dbo.tblDimCalendar 
									)

PRINT 'adding missing MemberMonths daykey dates'

INSERT  INTO tblDimCalendar
        SELECT  dateid, datdate,
                '','','','','','','','','','','',
                '','','','','','','','','','','',
                '','','','','','','','','','','',
				'',''
        FROM    ( SELECT DISTINCT
						convert(varchar(10),datdate,112) as dateid, 
						datdate
				  FROM      
						mephitic.DBO.tblFactMemberMonthSTAGING
				) asdf
        WHERE   datdate  NOT IN	(	SELECT DISTINCT
												datDate
											FROM   
												dbo.tblDimCalendar 
										)

/*End tblDimCalendar*/


/*Begin tblDimClaimStatus*/
PRINT 'Inserting Status Codes'


TRUNCATE TABLE tblDimClaimStatus

INSERT INTO tblDimClaimStatus
	SELECT '','','No Value','',1,NULL,NULL,'',NULL,''
	UNION ALL 
	SELECT 'E','Estimate','Estimate','Estimate',1,NULL,NULL,'COI',NULL,'COI'
	UNION ALL 
	SELECT 'O','Open','Open','Incomplete',1,NULL,NULL,'COI',NULL,'COI'
	UNION ALL 
	SELECT 'I','Open','In Use','Incomplete',1,NULL,NULL,'COI',NULL,'COI'
	UNION ALL 
	SELECT 'P','Posted','Posted','Complete',1,NULL,NULL,'COI',NULL,'COI'
	UNION ALL 
	SELECT 'C','Cancelled','Cancelled','Complete',1,NULL,NULL,'COI',NULL,'COI'
	UNION ALL 
	SELECT 'A','Adjudicated','Adjudicated','Incomplete',1,NULL,NULL,'COI',NULL,'COI'
	UNION ALL 
	/* Adding QVI codes */
	SELECT 'A','Open','Open','Incomplete',1,NULL,NULL,'QVI',NULL,'QVI'
	UNION ALL 
	SELECT 'P','Open','Pended','Incomplete',1,NULL,NULL,'QVI',NULL,'QVI'
	UNION ALL 
	SELECT 'N','Adjudicated','Adjudicated','Incomplete',1,NULL,NULL,'QVI',NULL,'QVI'
	UNION ALL 
	SELECT 'C','Posted','Closed','Complete',1,NULL,NULL,'QVI',NULL,'QVI'
	UNION ALL 
	SELECT 'V','Cancelled','Voided','Complete',1,NULL,NULL,'QVI',NULL,'QVI'
	UNION ALL 
	/* Adding PHTECH codes */
	SELECT 'Q','Posted','Refund Request','Complete',1,NULL,NULL,'PHT',NULL,'PHT'
	UNION ALL 
	SELECT 'R','Posted','Refund Received','Complete',1,NULL,NULL,'PHT',NULL,'PHT'
	UNION ALL 
	SELECT 'A','Posted','Approved','Complete',1,NULL,NULL,'PHT',NULL,'PHT'
	UNION ALL 
	SELECT 'D','Posted','Denied','Complete',1,NULL,NULL,'PHT',NULL,'PHT'
	UNION ALL 
	SELECT 'W','Posted','Approved Review','Complete',1,NULL,NULL,'PHT',NULL,'PHT'
	UNION ALL 
	SELECT 'N','Posted','Denied Review','Complete',1,NULL,NULL,'PHT',NULL,'PHT'
	UNION ALL 
	SELECT DISTINCT 
		claim_procedure_status_ud
		,  CASE 
				WHEN claim_procedure_status_ud LIKE 'PEND%' 
					THEN 'Open'
				ELSE 'Posted'
			END as claim_status	
		, claim_procedure_status_nm
		,  CASE 
				WHEN claim_procedure_status_ud LIKE 'PEND%' 
					THEN 'Incomplete'
				ELSE 'Complete'
			END as claim_status	
		,1
		,NULL
		,NULL
		,'PHT'
		,NULL
		,'PHT'
	FROM PHTECHFULL.DBO.claim_procedure_status
	UNION ALL
	/* Adding QNXT codes */
	SELECT 'Adjudicated','Open','Adjudicated','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'	
	UNION ALL 
	SELECT 'Adjucated','Open','Adjudicated','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'	
	UNION ALL 
	SELECT 'Denied',  'Posted', 'Denied' ,'Complete',1,NULL,NULL,'QNX',NULL,'QNX'	
	UNION ALL 
	SELECT 'Deny','Open',  'Deny','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'    	
	UNION ALL 
	SELECT 'Paid', 'Posted','Paid','Complete',1,NULL,NULL,'QNX',NULL,'QNX'     	
	UNION ALL 
	SELECT 'Pay', 'Open', 'Pay','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'    	
	UNION ALL 
	SELECT 'Pend', 'Open', 'Pend','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'    	
	UNION ALL 
	SELECT 'Priced', 'Open','Priced','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'   	
	UNION ALL 
	SELECT 'Rev', 'Open', 'Rev','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'     	
	UNION ALL 
	SELECT 'Reversed', 'Posted', 'Reversed','Complete',1,NULL,NULL,'QNX',NULL,'QNX'	
	UNION ALL 
	SELECT 'Revsynch','Adjudicated','Revsynch','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'  	
	UNION ALL 
	SELECT 'Void', 'Cancelled',  'Void','Complete',1,NULL,NULL,'QNX',NULL,'QNX'   	
	UNION ALL 
	SELECT 'Waitdeny', 'Adjudicated', 'Waitdeny','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'	
	UNION ALL 
	SELECT 'Waitpay','Adjudicated','Waitpay','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'   	
	UNION ALL 
	SELECT 'Waitrev', 'Adjudicated','Waitrev','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'   	
	UNION ALL 
	SELECT 'Log', 'Open', 'Log','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'     	
	UNION ALL 
	SELECT 'Open', 'Open', 'Open','Incomplete',1,NULL,NULL,'QNX',NULL,'QNX'   
	UNION ALL 
	/* Adding ESI Codes */ 
	SELECT 'P', 'Posted', 'Posted','Complete',1 ,NULL,NULL,'ESI',NULL,'ESI'	
  


PRINT 'Adding Unknown Status Codes'


INSERT INTO tblDimClaimStatus
	SELECT  DISTINCT
			statcd,'','Unknown','',0,NULL,NULL,'',NULL,''

	FROM	(	SELECT DISTINCT
					sysdimclaimstatusid as statcd
				FROM
					mephitic.DBO.tblfactclaimlinestaging WITH (NOLOCK)
             ) asdf

    WHERE   statcd	NOT IN	(	SELECT DISTINCT
									txtClaimStatusCode
								FROM
									tblDimClaimStatus
							)

/*	End tblDimClaimStatus	*/



/*  Begin tblDimDenial  */
PRINT 'Inserting Denial Codes'


TRUNCATE TABLE tblDimDenial

INSERT INTO tblDimDenial
SELECT DISTINCT
	e.eopcod, e.descrp, 1
FROM
	coistepp.dbo.eopcode e
UNION -- Adding Blank Row for Foreign Keys Constraint
SELECT
	'', 'No Value', 1



PRINT 'Adding Unknown DenialCodes'

INSERT INTO tblDimDenial
	SELECT  deneop,
            'Unknown',
			0
	FROM	(	SELECT DISTINCT
						sysdimdenialid as deneop
					FROM
						mephitic.DBO.tblfactclaimlinestaging WITH (NOLOCK)
             ) asdf
    WHERE   deneop NOT IN		(	SELECT DISTINCT
										txtDenialCode
									FROM
										 tblDimDenial
								)

/*  End tblDimDenial  */



/* Begin dbo.tblDimDiagnosis */
PRINT 'Inserting Diagnosis Codes'

TRUNCATE TABLE tblDimDiagnosis

INSERT INTO tblDimDiagnosis
        SELECT 
			d.codeid
			,MAX(d.description)
			,1
			,''
			,NULL
			,NULL
			,NULL

        FROM
			PLANDATA_CLR.DBO.icd9 D
--			 coistepp.dbo.diagCodD d WITH (NOLOCK)
            --LEFT OUTER JOIN COISTEPP_REPORTING.dbo.DiagCodD_WithCategory dc WITH (NOLOCK) ON d.codeid collate SQL_Latin1_General_Pref_CP1_CI_AS = dc.diagcd
		WHERE 
			d.codeid <> ''  
        GROUP BY 
			d.codeid

		UNION  --  Adding Blank Code for Foreign Key Constraints
		
		SELECT
			''
			,'No Value'
			,1
			,'Unknown'
			,NULL
			,NULL
			,NULL


PRINT 'Inserting Unknown Diagnosis Codes'

INSERT  INTO tblDimDiagnosis


		SELECT DISTINCT txtdiagnosisname
				,'Unknown'
				,0
				,'Unknown'
				,NULL
				,NULL
				,NULL

		FROM
			(

			SELECT  txtDiagnosisName1 AS txtdiagnosisname
					
			FROM	(	SELECT DISTINCT
							txtDiagnosisName1
						FROM
							mephitic.DBO.tblFactClaimLineSTAGING
					) asdf
			WHERE   txtDiagnosisName1 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis 
												)

			UNION

			SELECT  txtDiagnosisName2  AS txtdiagnosisname
					
			FROM	(	SELECT DISTINCT
							txtDiagnosisName2
						FROM
							mephitic.DBO.tblFactClaimLineSTAGING
					) asdf
			WHERE   txtDiagnosisName2 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis 
												)

			UNION

			SELECT  txtDiagnosisName3  AS txtdiagnosisname
					
			FROM	(	SELECT DISTINCT
							txtDiagnosisName3
						FROM
							mephitic.DBO.tblFactClaimLineSTAGING
					) asdf
			WHERE   txtDiagnosisName3 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis 
												)

			UNION

			SELECT  txtDiagnosticName1  AS txtdiagnosisname
				   
			FROM	(	SELECT DISTINCT
							txtDiagnosticName1
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticName1 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis 
													)

			UNION

				  SELECT  txtDiagnosticName2
					
			FROM	(	SELECT DISTINCT
							txtDiagnosticName2
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticName2 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis 
												)

			UNION

				  SELECT  txtDiagnosticName3
					
			FROM	(	SELECT DISTINCT
							txtDiagnosticName3
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticName3 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis
												)

			UNION

				  SELECT  txtDiagnosticName4
					
			FROM	(	SELECT DISTINCT
							txtDiagnosticName4
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticName4 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis
												)

			UNION

				  SELECT  txtDiagnosticName5
					
			FROM	(	SELECT DISTINCT
							txtDiagnosticName5
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticName5 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis
												)

			UNION

				  SELECT  txtDiagnosticName6
					
			FROM	(	SELECT DISTINCT
							txtDiagnosticName6
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticName6 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis
												)

			UNION

				  SELECT  txtDiagnosticName7
					
			FROM	(	SELECT DISTINCT
							txtDiagnosticName7
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticName7 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis
												)

			UNION

				  SELECT  txtDiagnosticName8
					
			FROM	(	SELECT DISTINCT
							txtDiagnosticName8
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticName8 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis
												)

			UNION

				  SELECT  txtDiagnosticName9
					
			FROM	(	SELECT DISTINCT
							txtDiagnosticName9
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticName9 NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis
												)

			UNION

				  SELECT  txtDiagnosticNameAdmit
					
			FROM	(	SELECT DISTINCT
							txtDiagnosticNameAdmit
						FROM
							mephitic.DBO.tblFactClaimSTAGING
					) asdf
			WHERE   txtDiagnosticNameAdmit NOT IN	(	SELECT DISTINCT
														txtDiagnosisCode
													FROM
														tblDimDiagnosis
												)
		) tmp



UPDATE tblDimDiagnosis  

SET txtDiagnosisCategoryName = 

CASE 
	WHEN txtDiagnosisCode between '001' and '139' then 'Infectious and parasitic diseases' 
	WHEN txtDiagnosisCode between '140' and '239' then 'Neoplasms' 
	WHEN txtDiagnosisCode between '240' and '279' then 'Endocrine, nutritional and metabolic diseases, and immunity disorders.' 
	WHEN txtDiagnosisCode between '280' and '289' then 'Diseases of the blood and blood-forming organs.' 
	WHEN txtDiagnosisCode between '290' and '319.99' then 'Mental Disorders' 
	WHEN txtDiagnosisCode between '320' and '359.99' then 'Diseases of the nervous system' 
	WHEN txtDiagnosisCode between '360' and '389.99' then 'Diseases of the sense organs' 
	WHEN txtDiagnosisCode between '390' and '459.99' then 'Diseases of the circulatory system' 
	WHEN txtDiagnosisCode between '460' and '519.99' then 'Diseases of the respiratory system' 
	WHEN txtDiagnosisCode between '520' and '579.99' then 'Diseases of the digestive system' 
	WHEN txtDiagnosisCode between '580' and '629.99' then 'Diseases of the genitourinary system' 
	WHEN txtDiagnosisCode between '630' and '676.99' then 'Complications of pregnancy, childbirth, and the puerperium' 
	WHEN txtDiagnosisCode between '680' and '709.99' then 'Diseases of the skin and subcutaneous tissue' 
	WHEN txtDiagnosisCode between '710' and '739.99' then 'Diseases of the musculoskeletal system and connective tissue' 
	WHEN txtDiagnosisCode between '740' and '759.99' then 'Congenital anomalies' 
	WHEN txtDiagnosisCode between '760' and '779.99' then 'Certain conditions originating in the perinatal period' 
	WHEN txtDiagnosisCode between '780' and '799.99' then 'Symptoms, signs, and ill-defined conditions' 
	WHEN txtDiagnosisCode between '800' and '999.9' then 'Injury and poisoning' 
	WHEN txtDiagnosisCode = '999.99' then 'Dental Benefits (PowerStepp)' 
	WHEN txtDiagnosisCode like 'E%' or txtDiagnosisCode like 'V%' then 'External causes of injury and supplemental classification' 
	   else 'Unknown' 
end 



/* End tblDimDiagnosis */

/*Begin tblDimEdit*/


PRINT 'Inserting Edit Codes'

TRUNCATE TABLE tblDimEdit

INSERT INTO tblDimEdit
	SELECT DISTINCT
		rtrim(holdcd)
		, max(rtrim(hlddsc))
		, max(rtrim(hlddsc))
		, 1
		, null
		, 'COI'
		, null
		, 'COI'

	FROM COISTEPP.dbo.holdcode
	WHERE rtrim(holdcd) <> ''

	GROUP BY rtrim(holdcd)

	UNION 

	SELECT DISTINCT
		rtrim(holdcd)
		, max(rtrim(hlddsc))
		, max(rtrim(hlddsc))
		, 1
		, null
		, 'QVI'
		, null
		, 'QVI'

	FROM COISTEPP.dbo.qvi_holdcode_raw
	WHERE rtrim(holdcd) <> ''

	GROUP BY rtrim(holdcd)


	UNION 

	SELECT DISTINCT
		rtrim(eob.eob_ud)
		, max(rtrim(eob.eob_nm))
		, left(max(rtrim(eob.description)),250)
		, 1
		, null
		, 'PHT'
		, null
		, 'PHT'

	FROM PHTECHFULL.DBO.EOB
	WHERE rtrim(eob.eob_ud) <> ''
		and eob_id in (select distinct eob_id from PHTECHFULL.DBO.claim_procedure_eob)

	GROUP BY rtrim(eob.eob_ud)




	UNION
	SELECT 
		''
		,'No Value'
		,'No Value'
		,1
		,NULL
		,'COI'
		,NULL
		,'COI'

	UNION
	SELECT 
		''
		,'No Value'
		,'No Value'
		,1
		,NULL
		,'ESI'
		,NULL
		,'ESI'

	UNION
	SELECT 
		''
		,'No Value'
		,'No Value'
		,1
		,NULL
		,'PHT'
		,NULL
		,'PHT'

	UNION
	SELECT 
		''
		,'No Value'
		,'No Value'
		,1
		,NULL
		,'QVI'
		,NULL
		,'QVI'

	UNION
	SELECT 
		''
		,'No Value'
		,'No Value'
		,1
		,NULL
		,'QNX'
		,NULL
		,'QNX'



/*ADDING QNXT RULES*/
INSERT INTO tblDimEdit
	SELECT DISTINCT
		rtrim(ruleid)
		, max(rtrim(description))
		, max(rtrim(description))
		, 1
		, null
		, 'QNX'
		, null
		, 'QNX'

	FROM PLANDATA_CLR.DBO.QRULE
	WHERE rtrim(ruleid) <> ''
		AND ruleid in (select ruleid from plandata_clr.dbo.claimedit)

	GROUP BY rtrim(ruleid)




PRINT 'Adding unknown edit codes'


INSERT INTO tbldimEdit


			SELECT  DISTINCT 
				sysdimeditid
				, 'No Value'
				, 'No Value'
				, 0
				, null
				, ''
				, null
				, ''
				
					
			FROM	(	SELECT DISTINCT
							sysdimeditid
						FROM
							mephitic.DBO.tblFactClaimLineEditSTAGING
					) asdf
			WHERE   sysdimeditid NOT IN	(	SELECT DISTINCT
														txtEditCode
													FROM
														tblDimEdit
												)

/*End tblDimEdit*/


/*  Begin tblDimForm  */

PRINT 'Inserting FormCodes'



TRUNCATE TABLE tblDimForm

INSERT INTO tblDimForm

    SELECT  'H','Professional - HCFA',1
    UNION ALL
    SELECT  'U','Institutional - UB',1
    UNION ALL
    SELECT  '','No Value',1
    UNION ALL
    SELECT  'D','Dental Form',1
    UNION ALL
    SELECT  'P','Pharmacy Claim Form',1

PRINT 'Adding Unknown FormCodes'

INSERT INTO tblDimForm
	SELECT  sysDimFormId,'Unknown',0
	FROM	(	SELECT DISTINCT
						sysDimFormId
					FROM
						mephitic.dbo.tblFactClaimLineSTAGING
             ) asdf
    WHERE   sysDimFormId NOT IN		(	SELECT DISTINCT
											txtFormCode
										FROM
											tblDimForm 
									)




/*  Begin tblDimDiagnosisFunction  */

PRINT 'Inserting tblDimDiagnosisFunction'



TRUNCATE TABLE tblDimDiagnosisFunction

INSERT INTO tblDimDiagnosisFunction

    SELECT  'ADM','Admitting','Admitting Diagnosis', 1
    UNION ALL
    SELECT  'PRI','Primary','Primary Diagnosis', 1
    UNION ALL
    SELECT  'ADL','Additional','Additional Diagnosis', 1
  

/*  End tblDimDiagnosisFunction  */

/*	Begin 	dbo.tblDimGroup	*/


PRINT 'Inserting Groups'


EXEC dbo.sp_INSERT_tblDimGroup
			
PRINT 'Inserting Unknown Group Numbers On Claims'

INSERT  INTO tblDimGroup
        SELECT  --sysdimgroupid,
                'Unknown',
                NULL,
                NULL,
                '',
                'Unknown',
                'Unknown',
                'Unknown',
				'',
				'',
				'',
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				0,
				NULL,
				NULL,
				NULL,
				NULL,
				'',
                'Unknown',	--association group number
                'Unknown', --associationg groupname
                 NULL,	--contact
                 NULL	--phone number
						
        FROM    (	SELECT DISTINCT
                        sysdimgroupid
					FROM
						mephitic.dbo.tblFactClaimLineSTAGING
                ) asdf
        WHERE   sysdimgroupid NOT IN	(	SELECT DISTINCT
											txtGroupNumber
										FROM    
											dbo.tblDimGroup 
									)




PRINT 'Inserting Unknown Group Numbers On MemberMonths'

INSERT  INTO tblDimGroup
        SELECT  txtGroupNumber,
                'Unknown',
                NULL,
                NULL,
                '',
                'Unknown',
                'Unknown',
                'Unknown',
				'',
				'',
				'',
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				0,
				NULL,
				NULL,
				NULL,
				NULL,
				'Unknown',	--association group number
                'Unknown', --associationg groupname
                 NULL,	--contact
                 NULL	--phone number
						
        FROM    (	SELECT DISTINCT
                        txtGroupNumber
					FROM
						mephitic.dbo.tblFactMemberMonthSTAGING
                ) asdf
        WHERE   txtGroupNumber NOT IN	(	SELECT DISTINCT
											txtGroupNumber
										FROM    
											dbo.tblDimGroup 
									)




/*  All this removed for CCHPREPORT build 1.5.1  AJS  */

/*

		PRINT 'Inserting Unknown Group Numbers On Authorizations'

		INSERT  INTO tblDimGroup
				SELECT  txtGroupNumber,
						'Unknown',
						NULL,
						NULL,
						'',
						'Unknown',
						'Unknown',
						'Unknown',
						'',
						'',
						'',
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						NULL,
						0,
						NULL,
						NULL,
						NULL,
						NULL
								
				FROM    (	SELECT DISTINCT
								txtGroupNumber
							FROM
								mephitic.dbo.tblFactAuthorizationSTAGING
						) asdf
				WHERE   txtGroupNumber NOT IN	(	SELECT DISTINCT
													txtGroupNumber
												FROM    
													dbo.tblDimGroup 
				
												)

*/


/*End dbo.tblDimGroup*/

PRINT 'inserting unknown ICD9PROC CODES'

INSERT INTO dbo.tblDimICD9Procedure

SELECT distinct txtProcedureCode
      ,'Unknown'
      ,0
  FROM MEPHITIC.dbo.tblFactClaimICD9ProcedureSTAGING

WHERE txtProcedureCode NOT IN (
								SELECT DISTINCT 
									txtICD9ProcedureCode
								FROM 
									dbo.tblDimICD9Procedure
								)



PRINT 'inserting unknown modifiers!'
INSERT  INTO tblDimModifier
        SELECT  DISTINCT 
				txtModifier1,
                'Unknown',
                'Unknown',
                0
                					
        FROM    (	SELECT DISTINCT
                        txtModifier1
					FROM
						mephitic.dbo.tblFactClaimlineSTAGING
                ) asdf
        WHERE   txtModifier1 NOT IN	(	SELECT DISTINCT
											txtModifierCode
										FROM    
											dbo.tblDimModifier 
									)


INSERT  INTO tblDimModifier
        SELECT  DISTINCT 
				txtModifier2,
                'Unknown',
                'Unknown',
                0
                					
        FROM    (	SELECT DISTINCT
                        txtModifier2
					FROM
						mephitic.dbo.tblFactClaimlineSTAGING
                ) asdf
        WHERE   txtModifier2 NOT IN	(	SELECT DISTINCT
											txtModifierCode
										FROM    
											dbo.tblDimModifier 
									)

INSERT  INTO tblDimModifier
        SELECT  DISTINCT 
				txtModifier3,
                'Unknown',
                'Unknown',
                0
                					
        FROM    (	SELECT DISTINCT
                        txtModifier3
					FROM
						mephitic.dbo.tblFactClaimlineSTAGING
                ) asdf
        WHERE   txtModifier3 NOT IN	(	SELECT DISTINCT
											txtModifierCode
										FROM    
											dbo.tblDimModifier 
									)

/*  End dbo.tblDimModifier   */



/*  Begin dbo.tblDimProvider  */


EXEC  dbo.sp_INSERT_tblDimProvider

--
--PRINT 'Inserting providers'
--
--TRUNCATE TABLE tblDimProvider
--
--
--INSERT INTO tblDimProvider
--
--   SELECT DISTINCT
--
--	Provider.provno AS [txtProviderCode]
--      ,max(provider.formatted_provider_name) AS [txtProviderName]
--      ,NULL AS [txtProviderDescription]
--      ,max(provider.formatted_provider_name) AS [txtFullName]
--      ,max(rtrim(provider.lstnam)) AS [txtLastName]
--      ,max(rtrim(provider.fstnam)) AS [txtFirstName]
--      ,max(rtrim(provider.midnam)) AS [txtMiddleName]
--      ,NULL AS [sysOrganizationId]
--      ,NULL AS [sysPersonId]
--      ,NULL AS [txtRefNamePrefix]
--      ,NULL AS [sysRefNamePrefixId]
--      ,NULL AS [sysGeoGeographyIdMailing]
--      ,max(provider.adrln1) AS [txtMailingAddress1]
--      ,max(provider.adrln2) AS [txtMailingAddress2]
--      ,max(provider.citycd) AS [txtMailingCityName]
--      ,max(provider.stacod) AS [txtMailingStateName]
--      ,max(provider.zipcod) AS [txtMailingZipCodeName]
--      ,max(rtrim(provider.citycd)+', '+rtrim(provider.stacod)+' '+rtrim(provider.zipcod)) AS [txtMailingCityStateZipName]
--      ,null --max(geo.County) AS [txtMailingCountyName]
--      ,NULL AS [sysGeoGeographyIdPhysical]
--      ,max(provider.adrln1) AS [txtPhysicalAddress1]
--      ,max(provider.adrln2) AS [txtPhysicalddress2]
--      ,max(provider.citycd) AS [txtPhysicalCityName]
--      ,max(provider.stacod) AS [txtPhysicalStateName]
--      ,max(provider.zipcod) AS [txtPhysicalZipCodeName]
--      ,max(rtrim(provider.citycd)+', '+rtrim(provider.stacod)+' '+rtrim(provider.zipcod)) AS [txtPhysicalCityStateZipName]
--      ,null --max(geo.County) AS [txtPhysicalCountyName]
--      ,max(npi.npi) AS [txtNPI]
--      ,max(provider.fednum) AS [txtFederalTaxID]
--	  ,MAX(provider.prvupn) as [txtUPIN]
--	  ,MAX(provider.liceno) as [txtLicenseNumber]
--	  ,MAX(provider.fdanum) as [txtFDANumber]
--	  ,max(provider.prvtyp) as [txtProviderTypeCode]
--	  ,max(provtype.descrp) as [txtProviderTypeName]
--	  ,max(provider.specd1) as [txtProviderSpecialtyCode1]
--	  ,max(primaryspecialty.descrp) as [txtProviderSpecialtyName1]
--	  ,max(provider.specd2) as [txtProviderSpecialtyCode2]
--	  ,max(secondaryspecialty.descrp) as [txtProviderSpecialtyName2]
--      ,1 AS [flgProviderValidated]
--      ,NULL AS [sysDimSourceId]
--      ,max(provider.vw_src) AS [txtDimSourceCode]
--      ,NULL AS [sysDimSourceIdActual]
--      ,max(provider.actual_Vw_src) AS [txtDimSourceCodeActual]
--
--	FROM
--		COISTEPP_REPORTING.dbo.vw_all_Provider provider WITH (NOLOCK)
--		LEFT OUTER JOIN COISTEPP_REPORTING.dbo.vw_all_providerNPI npi WITH (NOLOCK)
--			ON npi.provno = provider.provno AND npi.vw_src = provider.vw_src
--		LEFT OUTER JOIN COISTEPP_REPORTING.dbo.vw_all_spectype primaryspecialty WITH (NOLOCK)
--			ON primaryspecialty.speccd = provider.specd1 AND primaryspecialty.vw_src = provider.vw_src
--		LEFT OUTER JOIN COISTEPP_REPORTING.dbo.vw_all_spectype secondaryspecialty WITH (NOLOCK)
--			ON secondaryspecialty.speccd = provider.specd2 AND secondaryspecialty.vw_src = provider.vw_src
--	--	LEFT OUTER JOIN OR1SQL02.ClearChoiceV2.dbo.vw_geoinformation geo  WITH (NOLOCK)
--	--		ON geo.zipcode = provider.zipcod
--		LEFT OUTER JOIN COISTEPP_REPORTING.dbo.provtype provtype WITH (NOLOCK)
--			ON provtype.prvtyp = provider.prvtyp 
--
--	WHERE provider.provno <> ''
--
--
--	GROUP BY provider.provno
--
--	UNION
--
--	SELECT
--		'' AS [txtProviderCode]
--		,'No Value' AS [txtProviderName]
--		,NULL AS [txtProviderDescription]
--		,'No Value' AS [txtFullName]
--		,'No Value' AS [txtLastName]
--		,'' AS [txtFirstName]
--		,'' AS [txtMiddleName]
--		,NULL AS [sysOrganizationId]
--		,NULL AS [sysPersonId]
--		,NULL AS [txtRefNamePrefix]
--		,NULL AS [sysRefNamePrefixId]
--		,NULL AS [sysGeoGeographyIdMailing]
--		,'' AS [txtMailingAddress1]
--		,'' AS [txtMailingAddress2]
--		,'' AS [txtMailingCityName]
--		,'' AS [txtMailingStateName]
--		,'' AS [txtMailingZipCodeName]
--		,'' AS [txtMailingCityStateZipName]
--		,null --max(geo.County) AS [txtMailingCountyName]
--		,NULL AS [sysGeoGeographyIdPhysical]
--		,'' AS [txtPhysicalAddress1]
--		,'' AS [txtPhysicalddress2]
--		,'' AS [txtPhysicalCityName]
--		,'' AS [txtPhysicalStateName]
--		,'' AS [txtPhysicalZipCodeName]
--		,'' AS [txtPhysicalCityStateZipName]
--		,null --max(geo.County) AS [txtPhysicalCountyName]
--		,'' AS [txtNPI]
--		,'' AS [txtFederalTaxID]
--	    ,'' as [txtUPIN]
--	    ,'' as [txtLicenseNumber]
--	    ,'' as [txtFDANumber]
--		,'' as [txtProviderTypeCode]
--		,'' as [txtProviderTypeName]
--		, '' as [txtProviderSpecialtyCode1]
--		,'' as [txtProviderSpecialtyName1]
--		,'' as [txtProviderSpecialtyCode2]
--		,'' as [txtProviderSpecialtyName2]
--		,1 AS [flgProviderValidated]
--		,NULL AS [sysDimSourceId]
--		,'' AS [txtDimSourceCode]
--		,NULL AS [sysDimSourceIdActual]
--		,'' AS [txtDimSourceCodeActual]
--
--
----
----
----
----
----/*Begin Adding Pharmacy Providers */
----INSERT  INTO tblDimProvider
----
----	SELECT
----	esi.pharmacynumber AS [txtProviderCode]
----      ,MAX(esi.pharmacyname) AS [txtProviderName]
----      ,NULL AS [txtProviderDescription]
----      ,MAX(esi.pharmacyname) AS [txtFullName]
----      ,MAX(esi.pharmacyname) AS [txtLastName]
----      ,''   AS [txtFirstName]
----      ,''   AS [txtMiddleName]
----      ,NULL AS [sysOrganizationId]
----      ,NULL AS [sysPersonId]
----      ,NULL AS [txtRefNamePrefix]
----      ,NULL AS [sysRefNamePrefixId]
----      ,NULL AS [sysGeoGeographyIdMailing]
----      ,MAX(esi.PharmacyAddress) AS [txtMailingAddress1]
----      ,'' AS [txtMailingAddress2]
----      ,MAX(esi.PharmacyLocationCity) AS [txtMailingCityName]
----      ,MAX(esi.PharmacyLocationState) AS [txtMailingStateName]
----      ,MAX(esi.PharmacyZipCode) AS [txtMailingZipCodeName]
----      ,MAX(rtrim(esi.PharmacyLocationCity)+', '+rtrim(esi.PharmacyLocationState)+' '+rtrim(esi.PharmacyZipCode)) AS [txtMailingCityStateZipName]
----      ,null -- MAX(geo.County) AS [txtMailingCountyName]
----      ,NULL AS [sysGeoGeographyIdPhysical]
----      ,MAX(esi.PharmacyAddress) AS [txtPhysicalAddress1]
----      ,'' AS [txtPhysicalddress2]
----      ,MAX(esi.PharmacyLocationCity) AS [txtPhysicalCityName]
----      ,MAX(esi.PharmacyLocationState) AS [txtPhysicalStateName]
----      ,MAX(esi.PharmacyZipCode) AS [txtPhysicalZipCodeName]
----      ,MAX(rtrim(esi.PharmacyLocationCity)+', '+rtrim(esi.PharmacyLocationState)+' '+rtrim(esi.PharmacyZipCode)) AS [txtPhysicalCityStateZipName]
----      ,null --MAX(geo.County) AS [txtPhysicalCountyName]
----      ,NULL AS [txtNPI]
----      ,MAX(esi.providerfederaltaxid) AS [txtFederalTaxID]
----	  ,'' as [txtUPIN]
----	  ,'' as [txtLicenseNumber]
----	  ,'' as [txtFDANumber]
----	  ,'PH' as [txtProviderTypeCode]
----	  ,'PHARMACY' as [txtProviderTypeName]
----	  ,'RX' as [txtProviderSpecialtyCode1]
----	  ,'PHARMACY' as [txtProviderSpecialtyName1]
----	  ,'RX' as [txtProviderSpecialtyCode2]
----	  ,'PHARMACY' as [txtProviderSpecialtyName2]
----      ,1 AS [flgProviderValidated]
----      ,NULL AS [sysDimSourceId]
----      ,'ESI' AS [txtDimSourceCode]
----      ,NULL AS [sysDimSourceIdActual]
----      ,'ESI' AS [txtDimSourceCodeActual]
----
----		FROM
----			COISTEPP_REPORTING.dbo.vw_all_ESI_Pharmacyclaimrecord esi WITH (NOLOCK)
------			LEFT OUTER JOIN OR1SQL02.ClearChoiceV2.dbo.vw_geoinformation geo  WITH (NOLOCK)
------				ON geo.zipcode = esi.PharmacyZipCode
----		where 
----			esi.pharmacynumber <> ''
----
----		GROUP BY
----			esi.pharmacynumber
--
--
--UPDATE tbldimProvider
--set [txtMailingCountyName] = geo.county
--from OR1SQL02.CLEARCHOICEV2.dbo.vw_geoinformation geo
--where left(tbldimprovider.txtMailingZipcodename,5) = geo.zipcode
--
--UPDATE tbldimProvider
--set [txtPhysicalCountyName] = geo.county
--from OR1SQL02.CLEARCHOICEV2.dbo.vw_geoinformation geo
--where left(tbldimprovider.txtPhysicalZipCodename,5) = geo.zipcode
--
--PRINT 'Inserting Unknown Providers From Claims'
--
--
--INSERT  INTO tblDimProvider
--        SELECT  sysdimproviderid,'','','','','','','','','','','','','','','','','','','','','','',
--					'','','','','','','','','','','','','','','',0 AS validated,'','','',''
--               
--        FROM    (  SELECT DISTINCT
--                        sysdimproviderid
--					FROM
--						mephitic.dbo.tblFactClaimLineSTAGING
--                ) asdf
--        WHERE   sysdimproviderid  NOT IN	(	SELECT DISTINCT
--													txtProviderCode
--												FROM
--													dbo.tblDimProvider
--											)
--
--
--
--PRINT 'Inserting Unknown Providers From Rx Claims'
--
--
--INSERT  INTO tblDimProvider
--        SELECT  sysdimproviderid,'','','','','','','','','','','','','','','','','','','','','','',
--					'','','','','','','','','','','','','','','',0 AS validated,'','','',''
--               
--        FROM    (  SELECT DISTINCT
--                        sysdimproviderid
--					FROM
--						mephitic.dbo.tblFactPharmacyClaimSTAGING
--                ) asdf
--        WHERE   sysdimproviderid  NOT IN	(	SELECT DISTINCT
--													txtProviderCode
--												FROM
--													dbo.tblDimProvider
--											)
--
--
--
--
--
--PRINT 'Inserting Unknown Providers From Referto authorizations'
--
--
--INSERT  INTO tblDimProvider
--        SELECT  txtProviderNameReferTo,'','','','','','','','','','','','','','','','','','','','','','',
--					'','','','','','','','','','','','','','','',0 AS validated,'','','',''
--               
--        FROM    (  SELECT DISTINCT
--                        txtProviderNameReferTo
--					FROM
--						mephitic.dbo.tblFactAuthorizationSTAGING
--                ) asdf
--        WHERE   txtProviderNameReferTo NOT IN	(	SELECT DISTINCT
--														txtProviderCode
--													FROM
--														dbo.tblDimProvider
--												)
--
--PRINT 'Inserting Unknown Providers From Referring Providers on authorizations'
--
--
--INSERT  INTO tblDimProvider
--        SELECT  txtProviderNameReferring,'','','','','','','','','','','','','','','','','','','','','','',
--					'','','','','','','','','','','','','','','',0 AS validated,'','','',''
--               
--        FROM    (  SELECT DISTINCT
--                        txtProviderNameReferring
--					FROM
--						mephitic.dbo.tblFactAuthorizationSTAGING
--                ) asdf
--        WHERE   txtProviderNameReferring NOT IN	(	SELECT DISTINCT
--														txtProviderCode
--													FROM
--														dbo.tblDimProvider
--												)

/*  End dbo.tblDimProvider  */




/* tblDimNetwork  was moved inside of sp_INSERT_tbldimProvider due to foreign key contraints on 5/7/2009 by AJS */



/*  Begin dbo.tblDimPlaceOfService  */

PRINT 'inserting place of service codes'



TRUNCATE TABLE tblDimPlaceOfService

INSERT INTO tblDimPlaceOfService

        SELECT DISTINCT
			poscod,
			descrp,
            1
        FROM
			coistepp.dbo.placserv
		WHERE 
			poscod <> ''
		
		UNION

		SELECT 
        	'',
			'No Value',
            1
	

PRINT 'Inserting Unknown Place Of Service Codes'

INSERT INTO tblDimPlaceOfService
SELECT
		sysdimplaceofserviceid,
		'Unknown',
		0
		
    FROM    (	SELECT DISTINCT
					sysdimplaceofserviceid
				FROM
					mephitic.dbo.tblFactClaimLineSTAGING
            ) asdf
    WHERE   sysdimplaceofserviceid NOT IN	(	SELECT DISTINCT
													txtPlaceOfServiceCode
												FROM
													tblDimPlaceOfService
											)
/*  End dbo.tblDimPlaceOfService  */

/*  Begin dbo.tblDimPMPMCategory  */


PRINT 'inserting pmpmcategories'



TRUNCATE TABLE tblDimPMPMCategory

INSERT INTO tblDimPMPMCategory

	SELECT  'MLR_CAT2_AMB_AIR','Ambulance - Air','Ambulance Air Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_AMB_GROUND', 'Ambulance - Ground','Ambulance Ground Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_CHIRO_ALT_CARE_OTHER','Chiro/Alt Care - Other','Chiropractic and Alternative Care claims not falling in another Chiro/Altcare category',1
	UNION ALL
	SELECT  'MLR_CAT2_CHIROPRACTOR','Chiro/Alt Care - Chiropractic','Chiropractic Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_HOSP_IP_MEDICAL','Inpatient - Medical','Inpatient Medical Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_HOSP_IP_REHAB','Inpatient - Rehab','Inpatient Rehabillitation Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_HOSP_IP_SNF','Inpatient - Skilled Nursing','Inpatient Skilled Nursing Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_HOSP_IP_SURGICAL','Inpatient - Surgical','Inpatient Surgical Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_HOSP_OP_ASC','Outpatient - ASC','Outpatient Ambulatory Surgical Center Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_HOSP_OP_ER','Outpatient - Emergency Room','Outpatient Hospital Emergency room claims',1
	UNION ALL
	SELECT  'MLR_CAT2_HOSP_OP_REHAB','Outpatient - Rehab','Outpatient Hospital Rehabillitation Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_HOSP_OP_SURGERY','Outpatient - Surgery','Outpatient Hospital Surgical Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_HOSP_OP_URGENT_CARE','Outpatient - Urgent Care','Outpatient Urgent Care Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_PHARM_REIMBURSED','Pharmacy - Reimbursement','Pharmacy Reimbursement Claims',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_ANES_IP','Professional - Inpatient Anesthesia','Professional - Inpatient Anesthesia',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_ANES_OP','Professional - Outpatient Anesthesia','Professional - Inpatient Anesthesia',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_CONSULT_IP_OP','Professional - Consultation, Inpatient and Outpatient','Professional - Consultation, Inpatient and Outpatient',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_DME_PROSTHETICS','Professional - DME Prosthetics','Professional - DME Prosthetics',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_ER_VISITS','Professional - ER Visits','Professional - ER Visits',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_IMMUNIZATIONS','Professional - Immunizations','Professional - Immunizations',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_IP_VISITS','Professional - Inpatient Visits','Professional - Inpatient Visits',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_OFFICE_VISIT_CONSULT','Professional - Office Visit Consultation','Professional - Office Visit Consultation',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_PATHOLOGY_&_LAB','Professional - Pathology and Labratory','Professional - Pathology and Labratory',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_RAD_COMBINED','Professional - Radiology Combined','Professional - Radiology Combined',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_RAD_TECH_SVCS','Professional - Radiology Tech Services','Professional - Radiology Tech Services',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_RADIOLOGY','Professional - Radiology','Professional - Radiology',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_SNF_VISITS','Professional - Skilled Nursing Visits','Professional - Skilled Nursing Visits',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_SURGERY_IP','Professional - Inpatient Surgery','Professional - Inpatient Surgery',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_SURGERY_LAB_PATH','Professional - Surgery Labratory','Professional - Surgery Labratory',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_SURGERY_OFFICE','Professional - Surgery Office Visit','Professional - Surgery Office Visit',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_SURGERY_OP','Professional - Surgery Outpatient','Professional - Surgery Outpatient',1
	UNION ALL
	SELECT  'MLR_CAT2_PROF_THERAPY_PT_OT_ST','Professional - Therapy, PT/OT/ST','Professional - Therapy, PT/OT/ST',1
	UNION ALL
	SELECT  'MLR_CAT2_VIS_AUD_GLASSES_CONTACTS','Vision/Audiology - Glasses and Contacts','Vision/Audiology - Glasses and Contacts',1
	UNION ALL
	SELECT  'MLR_CAT2_VIS_AUD_HEARING_EXAM','Vision/Audiology - Hearing Exams','Vision/Audiology - Hearing Exams',1
	UNION ALL
	SELECT  'MLR_CAT2_VIS_AUD_OTHER','Vision/Audiology - Other','Vision/Audiology Claims that do not fall in another Vision/Audiology category',1
	UNION ALL
	SELECT  'OTHER','Other','Cliams that do not fall in another category',1
	UNION ALL
	SELECT  'PHARMACY','Pharmacy Claims','Pharmacy Claims',1



PRINT 'Inserting Unknown Categories'

INSERT  INTO tblDimPMPMCategory
        SELECT  sysdimPMPMCategoryid,
                'Unknown',
                'Unknown',
				0
        FROM    ( SELECT DISTINCT
                         sysdimPMPMCategoryid
                  FROM      
						mephitic.dbo.tblFactClaimLineSTAGING
                ) asdf
        WHERE   sysdimPMPMCategoryid NOT IN	( SELECT DISTINCT
											    txtPMPMCategoryCode
											  FROM
												dbo.tblDimPMPMCategory
											)


/*  End dbo.tblDimPMPMCategory  */


/*  Begin dbo.tblDimRelationship  */

PRINT 'inserting relationship codes'

TRUNCATE TABLE tblDimRelationship
INSERT INTO tblDimRelationship
	SELECT
		'1', 'Self',1
	UNION
	SELECT
		'2', 'Spouse',1
	UNION
	SELECT
		'3', 'Child',1 
	UNION
	SELECT 
		'','No Value',1
	
	


/*  End dbo.tblDimRelationship  */

/*  Begin dbo.tblDimRevenue  */

print 'INSERTING revenue codes'

TRUNCATE TABLE tblDimRevenue

INSERT INTO tblDimRevenue
    SELECT  CASE WHEN LEN(RTRIM(svccod)) = 3 THEN CONVERT(CHAR(1),0)+svccod 
				ELSE svccod END AS RevenueCode,
            MAX(desctn) AS Description,
			1,
			'',
			null
			
    FROM    COISTEPP.dbo.servCodd WITH (NOLOCK)
	WHERE	typcod IN ('rc','AC')
			AND svccod <> ''
    GROUP BY CASE WHEN LEN(RTRIM(svccod)) = 3 THEN CONVERT(CHAR(1),0)+svccod 
				ELSE svccod END 

	UNION 
	SELECT 
		''
		,'No Value'
		,1
		,''
		,null



PRINT 'Inserting Unknown RevenueCodes'

INSERT  INTO dbo.tblDimRevenue
        SELECT  sysDimRevenueId,
                'Unknown',
				0,
				'',
				null
        FROM    ( SELECT DISTINCT
                        sysDimRevenueId
                  FROM
						mephitic.dbo.tblFactClaimLineSTAGING
                ) asdf
		WHERE   sysDimRevenueId NOT IN	(	SELECT DISTINCT
												txtRevenueCode
											FROM
												dbo.tblDimRevenue
										)
	

/*  End dbo.tblDimRevenue  */



/*  Begin  dbo.tblDimService */

print 'Inserting Service codes'



TRUNCATE TABLE tblDimService

INSERT INTO tblDimService

 SELECT  DISTINCT
		svccod,
		MAX(desctn),
		1 as validated,
		MAX(CASE WHEN len(svccod) = 5 AND ((isnumeric(svccod) = 1) or (isnumeric(substring(svccod,1,4))=1)) 
			THEN 'CPT'
			ELSE
				CASE WHEN len(svccod) = 5 AND isnumeric(substring(svccod,2,4)) = 1 AND isnumeric(substring(svccod,1,1)) = 0		
				THEN 'HCPCS'
				ELSE
					CASE WHEN (substring(svccod,1,2) = 'DG') or (substring(svccod,1,3)='DRG' and isnumeric(substring(svccod,4,3))=1)  
					THEN 'DRG'
					ELSE
						CASE WHEN (len(svccod) = 3 AND isnumeric(svccod) = 1) or (substring(svccod,1,2)='RV' and isnumeric(substring(svccod,3,3))=1)  
						THEN 'REV'
						ELSE
							'UN'
						END
					END
				END
		END) as txtServiceCodeTypeCode,
		MAX(CASE WHEN len(svccod) = 5 AND ((isnumeric(svccod) = 1) or (isnumeric(substring(svccod,1,4))=1)) 
			 THEN 'Current Procedural Terminology Code (CPT)'
			 ELSE
				CASE WHEN len(svccod) = 5 AND isnumeric(substring(svccod,2,4)) = 1 AND isnumeric(substring(svccod,1,1)) = 0		
				THEN 'Healthcare Common Procedure Coding System Code (HCPCS)'
				ELSE
					CASE WHEN (substring(svccod,1,2) = 'DG') or (substring(svccod,1,3)='DRG' and isnumeric(substring(svccod,4,3))=1)  
					THEN 'DRG Code (DRG)'
					ELSE
						CASE WHEN (len(svccod) = 3 AND isnumeric(svccod) = 1) or (substring(svccod,1,2)='RV' and isnumeric(substring(svccod,3,3))=1)  
						THEN 'Revenue Code (REV)'
						ELSE
							'Unknown'
						END
					END
				END
		END) as txtServiceCodeTypeName,
		 '',
		NULL,
		MAX(CASE WHEN svccod BETWEEN '00100' AND '01999' THEN 'Anesthesia'
			WHEN svccod BETWEEN '10021' AND '69990' THEN 'Surgery'
			WHEN svccod BETWEEN '70010' AND '76536' THEN 'Diagnostic Radiology'
			WHEN svccod BETWEEN '76506' AND '76999' THEN 'Diagnostic Ultrasound'
			WHEN svccod BETWEEN '77261' AND '77799' THEN 'Radiation Oncology'
			WHEN svccod BETWEEN '78000' AND '79999' THEN 'Nuclear Medicine (Diagnostic)'
			WHEN svccod BETWEEN '80048' AND '89399' THEN 'Pathology and Laboratory'
			WHEN svccod BETWEEN '90281' AND '99600' THEN 'Medicine'
			WHEN svccod BETWEEN 'A0021' AND 'A0999' THEN 'Transportation Services'
			WHEN svccod BETWEEN 'A4206' AND 'A7527' THEN 'Medical and Surgical Supplies'
			WHEN svccod BETWEEN 'A9150' AND 'A9999' THEN 'Administrative, Miscellaneous and Investigational'
			WHEN svccod BETWEEN 'B4034' AND 'B9999' THEN 'Enteral and Parenteral Therapy'
			WHEN svccod BETWEEN 'C1178' AND 'C9726' THEN 'Outpatient PPS'
			WHEN svccod BETWEEN 'D0120' AND 'D9999' THEN 'Dental Procedures'
			WHEN svccod BETWEEN 'E0100' AND 'E8002' THEN 'Durable Medical Equipment'
			WHEN svccod BETWEEN 'G0008' AND 'G9130' THEN 'Procedures & Professional Services'
			WHEN svccod BETWEEN 'H0001' AND 'H2037' THEN 'Alcohol and Drug Abuse Treatment Services'
			WHEN svccod BETWEEN 'J0120' AND 'J8999' THEN 'Drugs Administered Other Than Oral Method'
			WHEN svccod BETWEEN 'J9000' AND 'J9999' THEN 'Chemotherapy Drugs'
			WHEN svccod BETWEEN 'K0001' AND 'K0730' THEN 'For DMERCS Use Only – Temporary Codes'
			WHEN svccod BETWEEN 'L0100' AND 'L4398' THEN 'Orthotic Procedures'
			WHEN svccod BETWEEN 'L5000' AND 'L9900' THEN 'Prosthetic Procedures'
			WHEN svccod BETWEEN 'M0064' AND 'M0301' THEN 'Medical Services'
			WHEN svccod BETWEEN 'P2028' AND 'P9615' THEN 'Pathology and Laboratory'
			WHEN svccod BETWEEN 'Q0035' AND 'Q9964' THEN 'Temporary Codes'
			WHEN svccod BETWEEN 'R0070' AND 'R0076' THEN 'Diagnostic Radiology Services'
			WHEN svccod BETWEEN 'S0012' AND 'S9999' THEN 'Temporary National Codes (non-Medicare)'
			WHEN svccod BETWEEN 'T1000' AND 'T5999' THEN 'National T Codes'
			WHEN svccod BETWEEN 'V2020' AND 'V2799' THEN 'Vision Services'
			WHEN svccod BETWEEN 'V5008' AND 'V5364' THEN 'Hearing Services'
			ELSE 'Other'
		END),
		NULL
    FROM
		coistepp.dbo.servCodd WITH (NOLOCK)
	WHERE
		typcod NOT IN ('rc','AC','ic')
		and svccod <> ''
    GROUP BY
		svccod 

	UNION 

	SELECT  DISTINCT
		'',
		'No Value',
		1 as validated,
		'UN',
		'Unknown',
		 '',
		NULL,
		'',
		NULL
   
--
--/*Begin Adding Pharmacy Service Codes */
--
--
--INSERT  INTO tblDimService
--        SELECT  DISTINCT
--			esi.ndcnumber ,
--			MAX(esi.DrugDescription) ,
--			1,
--			'NDC',
--			'National Drug Code (NDC)',
--			'',
--			null,
--			'Prescriptions',
--			null
--        FROM
--			COISTEPP_REPORTING.dbo.vw_all_esi_pharmacyclaimrecord esi
--		WHERE
--			esi.ndcnumber <> ''
--		
--        GROUP BY
--			esi.ndcnumber


PRINT 'Inserting Unknown Service Codes'

INSERT  INTO tblDimService
        SELECT DISTINCT
                sysdimserviceid,
                'Unknown',
				0,
				'UN',
				'Unknown',
				'',
				null,
				'',
				null
        FROM    ( SELECT DISTINCT
                         sysdimserviceid 
                  FROM      
						mephitic.dbo.tblFactClaimLineSTAGING
                ) asdf
        WHERE   sysdimserviceid NOT IN	(		SELECT DISTINCT
													txtServiceCode
												FROM   
													dbo.tblDimService
										)

/*  End  dbo.tblDimService  */





PRINT 'Inserting Unknown Source Codes from Claims'

INSERT  INTO tblDimSource
        SELECT DISTINCT
                SYSDIMSOURCEID,
                'Unknown',
				0
        FROM    ( SELECT DISTINCT
                         SYSDIMSOURCEID
                  FROM      
						mephitic.dbo.tblFactClaimLineSTAGING
                ) asdf
        WHERE   SYSDIMSOURCEID NOT IN	(	SELECT DISTINCT
												txtSourceCode
											FROM   
												DBO.tblDimSource
										)


PRINT 'Inserting Unknown AcutualSource Codes from Claims'

INSERT  INTO tblDimSource
        SELECT DISTINCT
                SYSDIMSOURCEIDACTUAL,
                'Unknown',
				0
        FROM    ( SELECT DISTINCT
                         SYSDIMSOURCEIDACTUAL
                  FROM      
						mephitic.dbo.tblFactClaimLineSTAGING
                ) asdf
        WHERE   SYSDIMSOURCEIDACTUAL NOT IN	(	SELECT DISTINCT
														txtSourceCode
													FROM   
														DBO.tblDimSource
												)



/*  All this removed for CCHPREPORT build 1.5.1  AJS  */

/*

		PRINT 'Inserting Unknown Source Codes from Authorizations'

		INSERT  INTO tblDimSource
				SELECT DISTINCT
						vw_src,
						'Unknown',
						0
				FROM    ( SELECT DISTINCT
								 vw_src
						  FROM      
								COISTEPP_REPORTING.dbo.vw_all_author
						) asdf
				WHERE   vw_src NOT IN	(	SELECT DISTINCT
														txtSourceCode
													FROM   
														DBO.tblDimSource
												)

*/



/*  End DBO.tblDimSource  */

/*  Begin dbo.tblDimTier  */

print 'Inserting tier codes'

TRUNCATE TABLE tblDimTier

INSERT INTO tblDimTier
	SELECT  DISTINCT
		tiercd,
		MAX(descsh),
		MAX(descrp),
		1
    FROM
		COISTEPP.dbo.vw_all_tiercodes WITH (NOLOCK)
	WHERE
		tiercd <> ''
	GROUP BY
		tiercd

	UNION
	SELECT
		''
		,'No Value'
		,'No Value'
		,1


--adding qvi dental/vision tiers
INSERT INTO tblDimTier
	SELECT  DISTINCT
		'VE',
		'Employee Only',
		'Employee Only tier from QVI vision records',
		1

	UNION
	SELECT
		'VC'
		,'Employee + Child(ren)'
		,'Employee + Child(ren) tier from QVI vision records'
		,1

	UNION
	SELECT
		'VF'
		,'Employee + Family'
		,'Employee + Family tier from QVI vision records'
		,1

	UNION
	SELECT
		'VS'
		,'Employee + Spouse'
		,'Employee + Spouse tier from QVI vision records'
		,1



PRINT 'Inserting Unknown Tier Codes'

INSERT  INTO tblDimTier
        SELECT DISTINCT
                tiercd,
                'Unknown',
				'Unknown',
				0
        FROM    ( SELECT DISTINCT
                         TXTDIMTIERCODE AS tiercd
                  FROM      
						MEPHITIC.DBO.TBLDIMMEMBERCOVERAGESTAGING  with (nolock)
						
                ) asdf
        WHERE   tiercd NOT IN	(	SELECT DISTINCT
										txtTierCode
									FROM   
										dbo.tblDimTier
								)



/*  End dbo.tblDimTier  */



/* tblDimVendor  was moved inside of sp_INSERT_tbldimProvider due to foreign key contraints on 5/7/2009 by AJS */



/*Begin dbo.tblDimMember*/
PRINT 'Inserting Member Records'

	EXEC dbo.sp_INSERT_tblDimMember


/*End dbo.tblDimMember*/

/*Begin dbo.tblDimMemberCoverage*/

PRINT 'Inserting MemberCoverage Records'

	EXEC dbo.sp_INSERT_tblDimMemberCoverage

/*End dbo.tblDimMemberCoverage*/


/*Begin dbo.tblDimClaimSource*/


PRINT 'Inserting Claim Source records'

Truncate Table dbo.tblDimClaimSource

Insert INTO dbo.tblDimClaimSource

	select 
		'Scanned' as txtClaimSourceName
		,1 as flgClaimSourceValidated
	UNION
	select 
		'Paper' as txtClaimSourceName
		,1 as flgClaimSourceValidated
	UNION
	select 
		'Electronic' as txtClaimSourceName
		,1 as flgClaimSourceValidated
	UNION
	select 
		'Unknown' as txtClaimSourceName
		,1 as flgClaimSourceValidated

/*End dbo.tblDimClaimSource*/


--2011-02-17 (jrh): added in CCHPReport Build 3.0.0
PRINT 'Inserting Qnxt Claim Edit Reason and Edit Status Codes'

truncate table [CCHPReport].[dbo].[tblDimEditReason]

INSERT INTO [CCHPReport].[dbo].[tblDimEditReason]
select 
	reasonid as [txtReasonID]
	,reasontype as [txtReasonType]
	,reporttext as [txtReasonDescription]
	,1 as flgReasonValidated
	,(select top 1 sysid from [CCHPReport].[dbo].tblDimSource where txtsourcecode = 'QNX') as [sysDimSourceId]
	,'QNX' as [txtDimSourceCode]
from plandata_clr.dbo.rulereason


truncate table [dbo].[tblDimEditStatus]

INSERT INTO [dbo].[tblDimEditStatus]
select distinct 
	status as [txtEditStatusCode]
	,status as [txtEditStatusName]
	,1 as [flgEditStatusValidated]
from plandata_clr.dbo.claimedit


--2012-01-31 (jrh): adding new dimension for premium type, populate:
truncate table dbo.tblDimPremiumType

INSERT INTO dbo.tblDimPremiumType
select
	'COI'
	,'Powerstepp Premium'
	,'Member'
	,'COI'
UNION
select
	'QNX'
	,'Qnxt Premium'
	,'Member'
	,'QNX'
UNION
select
	'MMR'
	,'MMR Premium'
	,'Government'
	,'MMR'
UNION
select
	'DHS-PHY'
	,'DHS (Medicaid) Physical Health Premium'
	,'Government'
	,'DHS'
UNION
select
	'DHS-MHO'
	,'DHS (Medicaid) Mental Health Premium'
	,'Government'
	,'DHS'
UNION
select
	'OPH'
	,'HKC Premium'
	,'Unknown'
	,'OPH'
UNION
select
	'QVI'
	,'QVI Premium'
	,'Member'
	,'QVI'
UNION
select
	'DHS-CCO'
	,'CCO (Medicaid) Premium'
	,'Government'
	,'DHS'

END































