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
-- ==================================================================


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
