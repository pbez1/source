
--====================================================================
-- Script: RAPS_FERAS_New_Stage_Tables.sql
-- Develop Date: 11/8/2012
-- Developer: Jody Pilsworth
-- 
-- Change Log:
-- Date			Developer	Description
-------------------------------------------------------------
-- 11/08/2012	JEP			Created
-- 11/09/2012	JEP			Added Duplicate Fields
-- 11/13/2012	JEP			Added Index on Dup ID
-- 11/16/2012	JEP			Added "SUB" to RAPS file names to denote 
--							Submittal as there will likely be more 
--							flavors of RAPS files loaded in the future
-- 11/16/2012	JEP			Split out FERAS and RAPS build
-- 
--====================================================================

--USE HPXR
--GO

-- Dropping old tables if exist:
IF OBJECT_ID('stage.CMS_RAPS_FILE_SUMMARY') IS NOT NULL
DROP TABLE stage.CMS_RAPS_FILE_SUMMARY
GO
IF OBJECT_ID('stage.CMS_RAPS_PLAN_SUMMARY') IS NOT NULL
DROP TABLE stage.CMS_RAPS_PLAN_SUMMARY
GO
IF OBJECT_ID('stage.CMS_RAPS_DETAIL') IS NOT NULL
DROP TABLE stage.CMS_RAPS_DETAIL
GO


-- CMS_RAPS_SUB_FILE_SUMMARY 
-- ================================================

IF OBJECT_ID('stage.CMS_RAPS_SUB_FILE_SUMMARY') IS NOT NULL
DROP TABLE stage.CMS_RAPS_SUB_FILE_SUMMARY
GO
CREATE TABLE stage.CMS_RAPS_SUB_FILE_SUMMARY
(
	RECORD_TYPE varchar(3) Not Null,
	SUBMITTER_ID varchar(6) Not Null,
	SUBMITTER_FILE_ID varchar(10) Not Null,
	TRANSACTION_DT datetime Not Null,
	PROCESS_TYPE varchar(4) Not Null,
	ICD_VERSION varchar(5) Null,
	CONTRACT_RECORD_CNT integer Null,
	LOAD_DT datetime Not Null,
	CMS_FILE_NAME varchar(256) Not Null,
 CONSTRAINT CMS_RAPS_SUB_FILE_SUMMARY_PK PRIMARY KEY CLUSTERED 
	(
		RECORD_TYPE,
		SUBMITTER_ID,
		SUBMITTER_FILE_ID,
		CMS_FILE_NAME
	)
)
GO


-- CMS_RAPS_SUB_PLAN_SUMMARY
-- ================================================

IF OBJECT_ID('stage.CMS_RAPS_SUB_PLAN_SUMMARY') IS NOT NULL
DROP TABLE stage.CMS_RAPS_SUB_PLAN_SUMMARY
GO
CREATE TABLE stage.CMS_RAPS_SUB_PLAN_SUMMARY
(
	RECORD_TYPE varchar(3) Not Null,
	SEQUENCE_NUM integer Not Null,
	CONTRACT_NUM varchar(5) Not Null,
	DETAIL_RECORD_CNT integer Null,
	LOAD_DT datetime Not Null,
	CMS_FILE_NAME varchar(256) Not Null,
 CONSTRAINT CMS_RAPS_SUB_PLAN_SUMMARY_PK PRIMARY KEY CLUSTERED 
	(
		RECORD_TYPE,
		SEQUENCE_NUM,
		CONTRACT_NUM,
		CMS_FILE_NAME
	)
)
GO


-- CMS_RAPS_SUB_DETAIL
-- ====================================

IF OBJECT_ID('stage.CMS_RAPS_SUB_DETAIL') IS NOT NULL
DROP TABLE stage.CMS_RAPS_SUB_DETAIL
GO
CREATE TABLE stage.CMS_RAPS_SUB_DETAIL
(
	RECORD_TYPE varchar(3) Not Null,
	SEQUENCE_NUM integer Not Null,
	SEQUENCE_ERROR_CD varchar(3) Null,
	PATIENT_CONTROL_NUM varchar(40) Null,
	HICN varchar(25) Not Null,
	HIC_ERROR_CD varchar(3) Null,
	BIRTH_DT datetime Null,
	BIRTH_DT_ERROR_CD varchar(3) Null,
	DX_CLUSTER1_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER1_FROM_DT datetime Null,
	DX_CLUSTER1_THRU_DT datetime Null,
	DX_CLUSTER1_DELETE_IND char(1) Null,
	DX_CLUSTER1_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER1_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER1_ERROR_CD2 varchar(3) Null,
	DX_CLUSTER2_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER2_FROM_DT datetime Null,
	DX_CLUSTER2_THRU_DT datetime Null,
	DX_CLUSTER2_DELETE_IND char(1) Null,
	DX_CLUSTER2_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER2_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER2_ERROR_CD2 varchar(3) Null,
	DX_CLUSTER3_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER3_FROM_DT datetime Null,
	DX_CLUSTER3_THRU_DT datetime Null,
	DX_CLUSTER3_DELETE_IND char(1) Null,
	DX_CLUSTER3_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER3_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER3_ERROR_CD2 varchar(3) Null,
	DX_CLUSTER4_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER4_FROM_DT datetime Null,
	DX_CLUSTER4_THRU_DT datetime Null,
	DX_CLUSTER4_DELETE_IND char(1) Null,
	DX_CLUSTER4_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER4_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER4_ERROR_CD2 varchar(3) Null,
	DX_CLUSTER5_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER5_FROM_DT datetime Null,
	DX_CLUSTER5_THRU_DT datetime Null,
	DX_CLUSTER5_DELETE_IND char(1) Null,
	DX_CLUSTER5_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER5_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER5_ERROR_CD2 varchar(3) Null,
	DX_CLUSTER6_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER6_FROM_DT datetime Null,
	DX_CLUSTER6_THRU_DT datetime Null,
	DX_CLUSTER6_DELETE_IND char(1) Null,
	DX_CLUSTER6_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER6_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER6_ERROR_CD2 varchar(3) Null,
	DX_CLUSTER7_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER7_FROM_DT datetime Null,
	DX_CLUSTER7_THRU_DT datetime Null,
	DX_CLUSTER7_DELETE_IND char(1) Null,
	DX_CLUSTER7_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER7_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER7_ERROR_CD2 varchar(3) Null,
	DX_CLUSTER8_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER8_FROM_DT datetime Null,
	DX_CLUSTER8_THRU_DT datetime Null,
	DX_CLUSTER8_DELETE_IND char(1) Null,
	DX_CLUSTER8_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER8_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER8_ERROR_CD2 varchar(3) Null,
	DX_CLUSTER9_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER9_FROM_DT datetime Null,
	DX_CLUSTER9_THRU_DT datetime Null,
	DX_CLUSTER9_DELETE_IND char(1) Null,
	DX_CLUSTER9_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER9_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER9_ERROR_CD2 varchar(3) Null,
	DX_CLUSTER10_PROVIDER_TYPE_CD char(2) Null,
	DX_CLUSTER10_FROM_DT datetime Null,
	DX_CLUSTER10_THRU_DT datetime Null,
	DX_CLUSTER10_DELETE_IND char(1) Null,
	DX_CLUSTER10_DIAGNOSIS_CD varchar(7) Null,
	DX_CLUSTER10_ERROR_CD1 varchar(3) Null,
	DX_CLUSTER10_ERROR_CD2 varchar(3) Null,
	CORRECTED_HICN varchar(25) Null,
	DUPLICATE_ID varchar(32) NOT NULL,
	DUPLICATE_FLAG char(1) NOT NULL,
	LOAD_DT datetime Not Null,
	CMS_FILE_NAME varchar(256) Not Null,
    CONSTRAINT CMS_RAPS_SUB_DETAIL_PK PRIMARY KEY 
    (
		RECORD_TYPE
		,SEQUENCE_NUM
		,HICN
		,CMS_FILE_NAME
	)
)
GO


-- Create index to help lookup!
IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[stage].[CMS_RAPS_SUB_DETAIL]') AND name = N'XIF1_CMS_RAPS_SUB_DETAIL_DUPLICATE_ID')
DROP INDEX [XIF1_CMS_RAPS_SUB_DETAIL_DUPLICATE_ID] ON [stage].[CMS_RAPS_SUB_DETAIL] WITH ( ONLINE = OFF )
GO
CREATE INDEX XIF1_CMS_RAPS_SUB_DETAIL_DUPLICATE_ID ON stage.CMS_RAPS_SUB_DETAIL (DUPLICATE_ID)
GO


