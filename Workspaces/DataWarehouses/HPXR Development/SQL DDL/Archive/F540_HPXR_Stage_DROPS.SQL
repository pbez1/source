-- ==================================================================
-- Name: HPXR_Stage_DROPS.SQL
-- Auth: Stefan Estus (TriZetto)
-- Date: 12/19/2006
-- Desc: Basic DDL to drop the HPXR stage tables.
--      
-- Mods:
-- Auth:        Date:       Desc:
-- Pilsworth	04/16/2008	Dropping table stage.CMC_SESE_SERVICE
-- Pilsworth	05/21/2008	Dropping table stage.CMC_CLDH_DEN_HIST
-- Pilsworth	06/11/2008	Dropping table stage.CMC_PMFA_FD_ACCTS
-- Pilsworth	07/30/2009	Dropping table stage.AdminFeeParm
-- Pilsworth	07/30/2009	Dropping table stage.ClaimAdminFeeDetail
-- Pilsworth	08/12/2009	Dropping table stage.ClaimRx
-- Pilsworth	02/09/2010	Dropping table stage.AdminFee; Commented out AdminFeeParm drop
-- Pilsworth	02/24/2010	Dropping table stage.VALIDATION_CLAIM
-- Pilsworth	02/25/2010	Dropping table stage.AdminFeeDetail
-- Pilsworth	03/27/2010	Commented out Dropping Table stage.AdminFeeParm
-- Pilsworth	04/14/2010	Dropping table stage.CMC_CDMD_LI_DISALL
-- Pilsworth	06/07/2010	Added Drops for	stage tables:
--							 - CDC_COSS_COSM 
--							 - CDC_CODE_COSM
--							 - CMC_CDOR_LI_OVR
--							 - CMC_CLOR_CL_OVR
-- Pilsworth	09/10/2010	Added Drop of stage.CDS_PYIN_PAYEE_IND
-- Pilsworth	09/23/2010	Added Drop of stage.CAREMARK_NDC_AHFS
-- Pilsworth	03/04/2011	Added Drop of stage.CMC_BLSB_SB_DETAIL
-- Pilsworth	04/05/2011	Added Drop of Medicare stage tables
--								stage.CMS_HCCMODD
--								stage.CMS_HCCMODD_SUMMARY
--								stage.CMS_MMR
-- Pilsworth	06/21/2012	Added Drop of stage.AA_CMC_SBAD_ADDR_HISTORICAL
-- Pilsworth	07/31/2012	Added Drop of three CMS MARXCOB related stage tables
-- Pilsworth	08/28/2012	Added Drop of two new HCCMODD Detail A/B stage tables
-- Pilsworth	10/04/2013	Added stage.NUVIEW (nightly load from Extract file) 
-- Pilsworth	10/04/2013	Adding various missed stage table drops:
--							  - stage.CMS_DBC_CONTRACT_SUMMARY
--							  - stage.CMS_DBC_PACKAGE_DETAIL
--							  - stage.CMS_DBC_PACKAGE_SUMMARY
--							  - stage.CMS_DDPS_RF_BATCH_SUMMARY
--							  - stage.CMS_DDPS_RF_DETAIL
--							  - stage.CMS_DDPS_RF_SUMMARY
--							  - stage.CMS_DDPS_SF_BATCH_SUMMARY
--							  - stage.CMS_DDPS_SF_DETAIL
--							  - stage.CMS_DDPS_SF_SUMMARY
--							  - stage.CMS_FERAS_DETAIL
--							  - stage.CMS_FERAS_FILE_SUMMARY
--							  - stage.CMS_FERAS_PLAN_SUMMARY
--							  - stage.CMS_RAPS_SUB_DETAIL
--							  - stage.CMS_RAPS_SUB_FILE_SUMMARY
--							  - stage.CMS_RAPS_SUB_PLAN_SUMMARY
--							  - stage.CDC_SEDS_SCAT
--							  - stage.CAREMARK_PHARMACY_STORE
--							  - stage.CAREMARK_CLAIMS_DAILY
--							  - stage.BILLING_MEMBER_FACT
--							  - stage.ETL_STATUS_NOTIFICATION
--							  - stage.MASTER_MEMBER_MATCH
--							  - stage.CMS_PTDMODD_DETAIL
--							  - stage.CMS_PTDMODD_SUMMARY
--							  - stage.CMC_MEPE_PRCS_ELIG
--							  - stage.ZZ_BLSB_INSERT_ORPHAN
--							  - stage.ZZ_MEPE_ACTION
-- Pilsworth	01/17/2014	Adding Dynamo Casetrakker stage table/views
--							  - [ct].[cc_MEME_XWALK]
--							  - [ct].[cs_obj]
--							  - [ct].[ct_case]
--							  - [ct].[ct_entit]
--							  - [ct].[ct_group]
--							  - [ct].[ct_note]
--							  - [ct].[ct_pak]
--							  - [ct].[ct_phist]
--							  - [ct].[ct_plink]
--							  - [ct].[ct_pstor]
--							  - [ct].[ct_ptype]
--							  - [ct].[ct_rhist]
--							  - [ct].[ct_rlink]
--							  - [ct].[ct_rstor]
--							  - [ct].[ct_sched]
--							  - [ct].[ct_shist]
--							  - [ct].[ct_tstat]
--							  - [ct].[ct_type]
--							  - [ct].[e_case]
--							  - [ct].[e_note]
--							  - [ct].[e_pstor]
--							  - [ct].[e_rstor]
--							  - [ct].[e_tstat]
--							  - [ct].[vwct_entit]
--							  - [ct].[vwct_pstor]
-- ==================================================================


/*

1/17/2014 JEP:  Need to be careful about whether the tables go into HPXR or HPXR_STAGE!!!

Ultimately all stage tables should be located in HPXR_STAGE but to date only
a partial table list has been converted.

*/


-- Dynamo Casetrakker Drops Start:

IF OBJECT_ID('ct.cs_obj', 'U') IS NOT NULL
DROP TABLE [ct].[cs_obj]
GO
IF OBJECT_ID('ct.ct_case', 'U') IS NOT NULL
DROP TABLE [ct].[ct_case]
GO
IF OBJECT_ID('ct.ct_entit', 'U') IS NOT NULL
DROP TABLE [ct].[ct_entit]
GO
IF OBJECT_ID('ct.ct_group', 'U') IS NOT NULL
DROP TABLE [ct].[ct_group]
GO
IF OBJECT_ID('ct.ct_note', 'U') IS NOT NULL
DROP TABLE [ct].[ct_note]
GO
IF OBJECT_ID('ct.ct_pak', 'U') IS NOT NULL
DROP TABLE [ct].[ct_pak]
GO
IF OBJECT_ID('ct.ct_phist', 'U') IS NOT NULL
DROP TABLE [ct].[ct_phist]
GO
IF OBJECT_ID('ct.ct_plink', 'U') IS NOT NULL
DROP TABLE [ct].[ct_plink]
GO
IF OBJECT_ID('ct.ct_pstor', 'U') IS NOT NULL
DROP TABLE [ct].[ct_pstor]
GO
IF OBJECT_ID('ct.ct_ptype', 'U') IS NOT NULL
DROP TABLE [ct].[ct_ptype]
GO
IF OBJECT_ID('ct.ct_rhist', 'U') IS NOT NULL
DROP TABLE [ct].[ct_rhist]
GO
IF OBJECT_ID('ct.ct_rlink', 'U') IS NOT NULL
DROP TABLE [ct].[ct_rlink]
GO
IF OBJECT_ID('ct.ct_rstor', 'U') IS NOT NULL
DROP TABLE [ct].[ct_rstor]
GO
IF OBJECT_ID('ct.ct_sched', 'U') IS NOT NULL
DROP TABLE [ct].[ct_sched]
GO
IF OBJECT_ID('ct.ct_shist', 'U') IS NOT NULL
DROP TABLE [ct].[ct_shist]
GO
IF OBJECT_ID('ct.ct_type', 'U') IS NOT NULL
DROP TABLE [ct].[ct_type]
GO
IF OBJECT_ID('ct.cc_MEME_XWALK', 'U') IS NOT NULL
DROP TABLE ct.cc_MEME_XWALK
GO
IF OBJECT_ID('ct.ct_tstat', 'U') IS NOT NULL
DROP TABLE ct.ct_tstat
GO
IF EXISTS(select * FROM sys.views where name = 'vwct_entit')
DROP VIEW [ct].[vwct_entit]
GO
IF EXISTS(select * FROM sys.views where name = 'vwct_pstor')
DROP VIEW [ct].[vwct_pstor]
GO
IF EXISTS(select * FROM sys.views where name = 'e_tstat')
DROP VIEW [ct].[e_tstat]
GO
IF EXISTS(select * FROM sys.views where name = 'e_case')
DROP VIEW [ct].[e_case]
GO
IF EXISTS(select * FROM sys.views where name = 'e_note')
DROP VIEW [ct].[e_note]
GO
IF EXISTS(select * FROM sys.views where name = 'e_pstor')
DROP VIEW [ct].[e_pstor]
GO
IF EXISTS(select * FROM sys.views where name = 'e_rstor')
DROP VIEW [ct].[e_rstor]
GO

-- Dynamo Casetrakker Drops End:

DROP TABLE stage.CMS_DBC_CONTRACT_SUMMARY
GO
DROP TABLE stage.CMS_DBC_PACKAGE_DETAIL
GO
DROP TABLE stage.CMS_DBC_PACKAGE_SUMMARY
GO
DROP TABLE stage.CMS_DDPS_RF_BATCH_SUMMARY
GO
DROP TABLE stage.CMS_DDPS_RF_DETAIL
GO
DROP TABLE stage.CMS_DDPS_RF_SUMMARY
GO
DROP TABLE stage.CMS_DDPS_SF_BATCH_SUMMARY
GO
DROP TABLE stage.CMS_DDPS_SF_DETAIL
GO
DROP TABLE stage.CMS_DDPS_SF_SUMMARY
GO
DROP TABLE stage.CMS_FERAS_DETAIL
GO
DROP TABLE stage.CMS_FERAS_FILE_SUMMARY
GO
DROP TABLE stage.CMS_FERAS_PLAN_SUMMARY
GO
DROP TABLE stage.CMS_RAPS_SUB_DETAIL
GO
DROP TABLE stage.CMS_RAPS_SUB_FILE_SUMMARY
GO
DROP TABLE stage.CMS_RAPS_SUB_PLAN_SUMMARY
GO
DROP TABLE stage.CDC_SEDS_SCAT
GO
DROP TABLE stage.CAREMARK_PHARMACY_STORE
GO
DROP TABLE stage.CAREMARK_CLAIMS_DAILY
GO
DROP TABLE stage.BILLING_MEMBER_FACT
GO
DROP TABLE stage.ETL_STATUS_NOTIFICATION
GO
DROP TABLE stage.MASTER_MEMBER_MATCH
GO
DROP TABLE stage.CMS_PTDMODD_DETAIL
GO
DROP TABLE stage.CMS_PTDMODD_SUMMARY
GO
DROP TABLE stage.CMC_MEPE_PRCS_ELIG
GO
DROP TABLE stage.ZZ_BLSB_INSERT_ORPHAN
GO
DROP TABLE stage.ZZ_MEPE_ACTION
GO
DROP TABLE stage.NUVIEW
GO
DROP TABLE stage.CMS_HCCMODD_DETAIL_A
GO
DROP TABLE stage.CMS_HCCMODD_DETAIL_B
GO
DROP TABLE stage.CMS_MARXCOB_DTL
GO
DROP TABLE stage.CMS_MARXCOB_PRM
GO
DROP TABLE stage.CMS_MARXCOB_SUP
GO
DROP TABLE stage.AA_CMC_SBAD_ADDR_HISTORICAL
GO
DROP TABLE stage.CMS_HCCMODD
GO
DROP TABLE stage.CMS_HCCMODD_SUMMARY
GO
DROP TABLE stage.CMS_MMR
GO
DROP TABLE stage.CMC_BLSB_SB_DETAIL
GO
DROP TABLE stage.CAREMARK_NDC_AHFS
GO
DROP TABLE stage.CDS_PYIN_PAYEE_IND
GO
DROP TABLE stage.CDC_COSS_COSM
GO
DROP TABLE stage.CDC_CODE_COSM
GO
DROP TABLE stage.CMC_CDOR_LI_OVR
GO
DROP TABLE stage.CMC_CLOR_CL_OVR
GO
DROP TABLE stage.CMC_CDMD_LI_DISALL
GO
DROP TABLE stage.AdminFeeDetail
GO
DROP TABLE stage.VALIDATION_CLAIM
GO
DROP TABLE stage.AdminFee
GO
DROP TABLE stage.CMC_PMFA_FD_ACCTS
GO
DROP TABLE stage.CMC_CLDH_DEN_HIST
GO
DROP TABLE stage.CMC_SESE_SERVICE
GO
DROP TABLE stage.CDS_MDTL_MEMB_DTL
GO
DROP TABLE stage.CLAIM_ID_CDC
GO
DROP TABLE stage.CMC_CDDL_CL_LINE
GO
DROP TABLE stage.CMC_CDML_CL_LINE
GO
DROP TABLE stage.CMC_CLCB_CL_COB
GO
DROP TABLE stage.CMC_CLCL_CLAIM
GO
DROP TABLE stage.CMC_CLDN_CLM_DEN
GO
DROP TABLE stage.CMC_CLEB_EOB_AMTS
GO
DROP TABLE stage.CMC_CLHP_HOSP
GO
DROP TABLE stage.CMC_CLMD_DIAG
GO
DROP TABLE stage.CMC_CLMI_MISC
GO
DROP TABLE stage.CMC_CLOR_CL_OVR
GO
DROP TABLE stage.CMC_CLST_STATUS
GO
DROP TABLE stage.WRK_DISALLOW_ITEM_XWALK
GO
DROP TABLE stage.WRK_CLM_HDR_DENY_IND
GO
--DROP TABLE stage.AdminFeeParm
--GO
DROP TABLE stage.ClaimAdminFeeDetail
GO
DROP TABLE stage.ClaimRx
GO
