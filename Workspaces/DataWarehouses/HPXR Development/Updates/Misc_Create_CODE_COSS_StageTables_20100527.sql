
-- Creating stage.CDC_COSS_COSM
-- ============================
USE [HPXR]
GO
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CDC_COSS_COSM]') AND type in (N'U'))
BEGIN
DROP TABLE [stage].[CDC_COSS_COSM]
END
GO
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CDC_COSS_COSM]') AND type in (N'U'))
BEGIN
CREATE TABLE [stage].[CDC_COSS_COSM](
	[COSM_NET_AMT] [money] NOT NULL,
	[CKPY_REF_ID] [char](16) NOT NULL,
	[SYIN_INST] [int] NOT NULL,
	[LOBD_ID_COMM] [char](4) NOT NULL,
	[COCE_ID_PAYEE] [char](12) NOT NULL,
	[COSS_SEQ_NO] [int] NOT NULL,
	[COCE_ID] [char](12) NOT NULL,
	[COEC_SOURCE_AMT] [money] NOT NULL,
	[BLEI_CK] [int] NOT NULL,
	[COSS_NET_CHECK_AMT] [money] NOT NULL,
	[COAR_ID] [char](12) NOT NULL,
	[COSS_TYPE] [char](4) NOT NULL,
	[COSS_TYPE_DESC] [char](30) NOT NULL,
	[COCA_MCTR_RSN] [char](4) NOT NULL,
	[BLBL_DUE_DT] [datetime] NOT NULL,
	[COPY_PAY_DT] [datetime] NOT NULL,
	[COSS_LVS] [int] NOT NULL,
	[COSS_ADJ_AMT_PAID] [money] NOT NULL,
	[BLBL_BILLED_AMT] [money] NULL,
	[LOBD_ID] [char](4) NULL,
	[CKPY_PAYEE_TYPE] [char](1) NULL,
	[CKPY_PAYEE_PR_ID] [char](12) NULL,
	[CKPY_PAYEE_CK] [int] NULL,
	[GRGR_ID] [char](8) NOT NULL,
	[SGSG_ID] [char](4) NOT NULL,
	[SBSB_ID] [char](9) NOT NULL,
	[COSS_SOURCE_TABLE] [char](4) NOT NULL,
	 CONSTRAINT [PK_CDC_COSS_COSM] PRIMARY KEY NONCLUSTERED 
		(
			[SYIN_INST],
			[LOBD_ID_COMM],
			[COCE_ID_PAYEE],
			[COSS_SEQ_NO] 
		)
) ON [PRIMARY]
END
GO



-- Creating stage.CDC_CODE_COSM
-- ============================
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CDC_CODE_COSM]') AND type in (N'U'))
BEGIN
DROP TABLE [stage].[CDC_CODE_COSM]
END
GO
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CDC_CODE_COSM]') AND type in (N'U'))
BEGIN
CREATE TABLE [stage].[CDC_CODE_COSM](
	[SYIN_INST] [int] NOT NULL,
	[LOBD_ID_COMM] [char](4) NOT NULL,
	[COCE_ID_PAYEE] [char](12) NOT NULL,
	[CODE_SEQ_NO] [int] NOT NULL,
	[COCE_ID] [char](12) NOT NULL,
	[COSM_NET_AMT] [money] NOT NULL,
	[CKPY_REF_ID] [char](16) NOT NULL,
	[COEC_SOURCE_AMT] [money] NOT NULL,
	[BLEI_CK] [int] NOT NULL,
	[COAR_ID] [char](12) NOT NULL,
	[BLBL_DUE_DT] [datetime] NOT NULL,
	[COPY_PAY_DT] [datetime] NOT NULL,
	[COEC_COMM_AMT_PAID] [money] NOT NULL,
	[COSC_CALC_METH] [char](1) NOT NULL,
	[PDBL_ID] [char](4) NOT NULL,
	[COSC_ID] [char](4) NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[CODE_LVS_SB] [int] NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[COST_PCT] [int] NOT NULL,
	[COST_AMT] [money] NOT NULL,
	[COSD_EFF_DT] [datetime] NOT NULL,
	[COSD_DUR_START] [smallint] NOT NULL,
	[COST_FROM_AMT] [money] NOT NULL,
	[CODE_LVS_DP] [int] NOT NULL,
	[BLCT_BILLED_AMT] [money] NULL,
	[BLCO_PCT] [int] NULL,
	[CKPY_LOBD_ID] [char](4) NULL,
	[CKPY_PAYEE_TYPE] [char](1) NULL,
	[CKPY_PAYEE_PR_ID] [char](12) NULL,
	[CKPY_PAYEE_CK] [int] NULL,
	[CODE_SOURCE] [char](1) NOT NULL,
	CONSTRAINT [PK_CDC_CODE_COSM] PRIMARY KEY NONCLUSTERED 
		(
			[SYIN_INST],
			[LOBD_ID_COMM],
			[COCE_ID_PAYEE],
			[CODE_SEQ_NO],
			[COCE_ID]
		)
) ON [PRIMARY]
END
GO


-- Creating stage.CDS_CODE_COCE_DET
-- ================================

--USE HPXR
--GO
--IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CDS_CODE_COCE_DET]') AND type in (N'U'))
--BEGIN
--CREATE TABLE [stage].[CDS_CODE_COCE_DET](
--	[SYIN_INST] [int] NOT NULL,
--	[LOBD_ID_COMM] [char](4) NOT NULL,
--	[COCE_ID_PAYEE] [char](12) NOT NULL,
--	[CODE_SEQ_NO] [int] NOT NULL,
--	[COCE_ID] [char](12) NOT NULL,
--	[CODE_CURR_PREV_IND] [char](1) NOT NULL,
--	[COAR_ID] [char](12) NOT NULL,
--	[COCP_COMM_PER] [smallint] NOT NULL,
--	[COAG_EFF_DT] [datetime] NOT NULL,
--	[LOBD_ID] [char](4) NOT NULL,
--	[COCP_BEG_DT] [datetime] NOT NULL,
--	[COCP_END_DT] [datetime] NOT NULL,
--	[COEC_SOURCE_AMT] [money] NOT NULL,
--	[COCE_OVRD_ID] [char](12) NOT NULL,
--	[COEC_OVRD_AMT] [money] NOT NULL,
--	[COEC_COMM_AMT_EARN] [money] NOT NULL,
--	[COEC_COMM_AMT_PAID] [money] NOT NULL,
--	[COEC_ADV_AMT_EARN] [money] NOT NULL,
--	[COEC_RETN_AMT_EARN] [money] NOT NULL,
--	[COEC_HLD_FOR_RECON] [money] NOT NULL,
--	[COEC_FORGO_AMT] [money] NOT NULL,
--	[CODE_PRIM_LOB_IND] [char](1) NOT NULL,
--	[COBL_PER_BILL_CTR] [smallint] NOT NULL,
--	[CODE_LVS_SB] [int] NOT NULL,
--	[CODE_LVS_DP] [int] NOT NULL,
--	[BLEI_CK] [int] NOT NULL,
--	[BLBL_DUE_DT] [datetime] NOT NULL,
--	[CSPI_ID] [char](8) NOT NULL,
--	[PDPD_ID] [char](8) NOT NULL,
--	[PDBL_ID] [char](4) NOT NULL,
--	[PMFA_ID] [char](2) NOT NULL,
--	[CODE_DISP_CD] [char](1) NOT NULL,
--	[CODE_PREM_TYPE] [char](1) NOT NULL,
--	[CODE_SOURCE] [char](1) NOT NULL,
--	[CODE_SOURCE_DTM] [datetime] NOT NULL,
--	[COSC_ID] [char](4) NOT NULL,
--	[COSD_EFF_DT] [datetime] NOT NULL,
--	[COSD_DUR_START] [smallint] NOT NULL,
--	[COST_FROM_AMT] [money] NOT NULL,
--	[COSC_CALC_METH] [char](1) NOT NULL,
--	[COST_PCT] [int] NOT NULL,
--	[COST_AMT] [money] NOT NULL,
--	[COAG_SCHD_FCTR] [int] NOT NULL,
--	[COAG_OVRD_FCTR] [int] NOT NULL,
--	[COAG_NET_COMM_IND] [char](1) NOT NULL,
--	[COBL_SOURCE_CD] [char](1) NOT NULL,
--	[COBL_SOURCE_CK] [int] NOT NULL,
--	[BLCN_ID] [char](12) NOT NULL,
--	[BLCT_YR1_PCT] [int] NOT NULL,
--	[CODE_ACCT_CAT] [char](4) NOT NULL,
--	[COCC_BASIS] [money] NOT NULL,
--	[COCC_SOURCE_AMT] [money] NOT NULL,
--	[CODE_LOCK_TOKEN] [smallint] NOT NULL
--) ON [PRIMARY]
--END
--GO


-- Creating stage.CDS_COSS_SUMM_STMT
-- =================================
--IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CDS_COSS_SUMM_STMT]') AND type in (N'U'))
--BEGIN
--CREATE TABLE [stage].[CDS_COSS_SUMM_STMT](
--	[SYIN_INST] [int] NOT NULL,
--	[LOBD_ID_COMM] [char](4) NOT NULL,
--	[COCE_ID_PAYEE] [char](12) NOT NULL,
--	[COSS_SEQ_NO] [int] NOT NULL,
--	[COPY_PAY_DT] [datetime] NOT NULL,
--	[COCE_PAY_CO_METH] [char](1) NOT NULL,
--	[COCE_ID] [char](12) NOT NULL,
--	[COAR_ID] [char](12) NOT NULL,
--	[COCP_COMM_PER] [smallint] NOT NULL,
--	[COSS_CURR_PREV_IND] [char](1) NOT NULL,
--	[BLEI_CK] [int] NOT NULL,
--	[BLBL_DUE_DT] [datetime] NOT NULL,
--	[COSS_TYPE] [char](4) NOT NULL,
--	[COSS_SOURCE_TABLE] [char](4) NOT NULL,
--	[COSS_SOURCE_SEQ_NO] [smallint] NOT NULL,
--	[COSS_LOBD_ID] [char](4) NOT NULL,
--	[COSS_LVS] [int] NOT NULL,
--	[COSS_PER_BILL_CTR] [smallint] NOT NULL,
--	[COEC_SOURCE_AMT] [money] NOT NULL,
--	[COEC_OVRD_AMT] [money] NOT NULL,
--	[COEC_COMM_AMT_EARN] [money] NOT NULL,
--	[COEC_COMM_AMT_PAID] [money] NOT NULL,
--	[COEC_ADV_AMT_EARN] [money] NOT NULL,
--	[COEC_RETN_AMT_EARN] [money] NOT NULL,
--	[COEC_HLD_FOR_RECON] [money] NOT NULL,
--	[COEC_FORGO_AMT] [money] NOT NULL,
--	[COAE_ADV_OVPYMT_WO] [money] NOT NULL,
--	[COSS_ADV_AMT] [money] NOT NULL,
--	[COSS_ADV_AMT_PAID] [money] NOT NULL,
--	[COSS_ADJ_AMT_PAID] [money] NOT NULL,
--	[COSS_NET_CHECK_AMT] [money] NOT NULL,
--	[COAG_NET_COMM_IND] [char](1) NOT NULL,
--	[COAG_EFF_DT] [datetime] NOT NULL,
--	[COCP_BEG_DT] [datetime] NOT NULL,
--	[COCP_END_DT] [datetime] NOT NULL,
--	[COSS_COCE_SFX] [char](2) NOT NULL,
--	[COSS_TYPE_DESC] [char](30) NOT NULL,
--	[COCA_PYMT_DESC] [char](70) NOT NULL,
--	[COSS_DESC] [char](50) NOT NULL,
--	[COCA_MCTR_RSN] [char](4) NOT NULL,
--	[COSS_SORT_TYPE] [char](2) NOT NULL,
--	[COSS_SORT_DT] [datetime] NOT NULL,
--	[COCE_NAME] [char](55) NOT NULL,
--	[COCE_STMT_FROM_DT] [datetime] NOT NULL,
--	[COCE_STMT_THRU_DT] [datetime] NOT NULL,
--	[COSS_BLEI_ID] [char](12) NOT NULL,
--	[COSS_BLEI_NAME] [char](50) NOT NULL,
--	[BLEI_BILL_LEVEL_CK] [int] NOT NULL,
--	[BLEI_BILL_LEVEL] [char](1) NOT NULL,
--	[GRGR_ID] [char](8) NOT NULL,
--	[BGBG_ID] [char](8) NOT NULL,
--	[SGSG_ID] [char](4) NOT NULL,
--	[SBSB_ID] [char](9) NOT NULL,
--	[USUS_ID] [char](10) NOT NULL,
--	[AFAI_ID] [char](12) NOT NULL,
--	[COSS_LOCK_TOKEN] [smallint] NOT NULL,
--	[ATXR_SOURCE_ID] [datetime] NOT NULL
--) ON [PRIMARY]
--END
--GO

-- Creating stage.CDS_COSM_COMM_STMT
-- =================================
--IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CDS_COSM_COMM_STMT]') AND type in (N'U'))
--BEGIN
--CREATE TABLE [stage].[CDS_COSM_COMM_STMT](
--	[SYIN_INST] [int] NOT NULL,
--	[LOBD_ID_COMM] [char](4) NOT NULL,
--	[COCE_ID_PAYEE] [char](12) NOT NULL,
--	[COPY_PAY_DT] [datetime] NOT NULL,
--	[SYIN_CREATE_DTM] [datetime] NOT NULL,
--	[COCE_PAY_CO_METH] [char](1) NOT NULL,
--	[CKPY_REF_ID] [char](16) NOT NULL,
--	[COSM_NET_AMT] [money] NOT NULL,
--	[LOBD_NAME] [char](50) NOT NULL,
--	[COSM_LOCK_TOKEN] [smallint] NOT NULL
--) ON [PRIMARY]
--END
--GO
