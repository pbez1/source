-- ===========================================================================================================
-- Name: HPXR_Stage_TABLES.SQL
-- Auth: Stefan Estus (TriZetto)
-- Date: 10/10/2006
-- Desc: Basic DDL to create the HPXR staging tables.
--       Needs to be run by the user stage.
-- Mods:
-- Auth:        Date:       Desc:
-- Estus        10/10/2006  Creation - claim tables only.
-- Estus        11/20/2006  Added CDS_MDTL_MEMB_DTL.
-- Estus		12/18/2006	Added WRK_DISALLOW_ITEM_XWALK.
-- Frueh		04/17/2007  Added WRK_CLM_HDR_DENY_IND.
-- Pilsworth	04/16/2008	Added CMC_SESE_SERVICE
-- Pilsworth	05/21/2008	Added Facets CLDH
-- Pilsworth	06/11/2008	Added Facets PMFA
-- Pilsworth	03/13/2009	Made changes for Facets 4.5 upgrade
-- Pilsworth	07/30/2009	Added PSE related tables ClaimAdminFeeDetail and AdminFeeParm
-- Pilsworth	08/04/2009	Added stage.CAPITATION_FACT_LKP_ELIG
-- Pilsworth	08/05/2009	Deleted the PK for MDTL (CDSX_MDTL_PRIMARY)
-- Pilsworth	08/07/2009	CREATE INDEX IX_MDTL_LASTRUNDATE ON stage.CDS_MDTL_MEMB_DTL (LAST_RUN_DATE ASC)
-- Pilsworth	08/12/2009	Added stage.ClaimRx
-- Pilsworth	08/20/2009	Added stage.CMC_CLST_STATUS and stage.CMC_CSTK_TASK
-- Pilsworth	10/05/2009	Updated stage.ClaimRx (added new fields per CCS 431)
-- Pilsworth	02/09/2010	Added stage.AdminFee; Commented out stage.AdminFeeParm
-- Pilsworth	02/24/2010	Added stage.VALIDATION_CLAIM
-- Pilsworth	02/25/2010	Added stage.AdminFeeDetail
-- Pilsworth	03/27/2010	Commented out stage.AdminFeeParm
-- Pilsworth	04/14/2010	Added stage.CMC_CDMD_LI_DISALL
-- Pilsworth	06/07/2010	Added stage tables - CDC_COSS_COSM and CDC_CODE_COSM
--							Added stage.CMC_CDOR_LI_OVR
--							Added stage.CMC_CLOR_CL_OVR
-- Pilsworth	07/07/2010	Modified Stage Tables - CDDL/CDML/CLDH/CLHP/CLMD/CLMI
-- Pilsworth	08/02/2010	Added new stage tables CDDO for claim_override
-- Pilsworth	09/10/2010	Added stage table stage.CDS_PYIN_PAYEE_IND
-- Pilsworth	09/21/2010	Added new field stage.ClaimAdminFeeDetail.COBClaimInd
-- Pilsworth	09/23/2010	Added new table: stage.CAREMARK_NDC_AHFS, Added PK
-- Pilsworth	11/15/2010	Added new field DRUG_CLASS_DESC to stage.CAREMARK_NDC_AHFS
-- Pilsworth	03/04/2011	Widened ClaimRx.RxNumber to varchar(15)
-- Pilsworth	03/04/2011	Added new table stage.CMC_BLSB_SB_DETAIL
-- Pilsworth	04/05/2011	Added Medicare stage tables
--								stage.CMS_HCCMODD
--								stage.CMS_HCCMODD_SUMMARY
--								stage.CMS_MMR
-- Pilsworth	05/05/2011	Added new field - stage.CMC_BLSB_SB_DETAIL.BLSB_NEW_INVOICE_DTM datetime
--							 * Defaults to BLSB_INVOICE_DTM at load time and is then updated post ETL
-- Pilsworth	05/05/2011	Added new field - stage.CMC_BLSB_SB_DETAIL.BLSB_HASH_KEY varchar(32)
--							 * Set during record insert via Informatica
-- Pilsworth	07/07/2011	Added new field stage.ClaimRx.ProcessStatus
-- Pilsworth	11/02/2011	Added 4 new fields to stage.CMS_MMR for Oct2011 schema changes from CMS
-- Pilsworth	02/28/2011	Added HUM_EMAIL_DT to stage.ZZ_WORKING_HUM_EMAIL
-- Pilsworth	06/14/2012	Modified stage tables CDDL/CLMD/CLMI for Facets 5.01 Upgrade
-- Pilsworth	06/21/2012	Added stage.AA_CMC_SBAD_ADDR_HISTORICAL
-- Pilsworth	07/31/2012	Added three CMS MARXCOB related stage tables
-- Pilsworth	08/28/2012	Added two new HCCMODD Detail A/B stage tables
-- JHanson		04/19/2013	Added in CMS_DDPS_PAYABLE and CMS_DDPS_RECEIVABLE
-- Pilsworth	10/04/2013	Added stage.NUVIEW (nightly load from Extract file) 
--							Adding various missed stage tables:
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
-- Pilsworth	01/17/2014	Adding Dynamo Casetrakker stage table/views/index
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
-- James Hanson	2014-07-01	Added GPI to CAREMARK_NDC_AHFS
-- James Hanson	2014-10-10	Added Stage Tables to Support MMF PCP and PCPGRP loading
-- James Hanson	2014-10-29	Added Stage Tables to Support MMF Attributed PCP and Attributed PCPGRP loading
--
-- ===========================================================================================================


/*

1/17/2014 JEP:  Need to be careful about whether the tables go into HPXR or HPXR_STAGE!!!

Ultimately all stage tables should be located in HPXR_STAGE but to date only
a partial table list has been converted.

*/


-- Dynamo Casetrakker Table Creates Start:

IF  EXISTS (SELECT * FROM sys.schemas WHERE name = N'ct')
DROP SCHEMA [ct]
GO
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'ct')
EXEC sys.sp_executesql N'CREATE SCHEMA [ct] AUTHORIZATION [dbo]'
GO

CREATE TABLE [ct].[ct_tstat]
(
	[pvalue_id] [varchar](40) NOT NULL,
	[auto_sign] [bit] NOT NULL,
	[signable] [bit] NOT NULL,
	[status_type] [int] NOT NULL,
	[type_id] [varchar](40) NOT NULL,
	[no_req_valid] [bit] NOT NULL,
	[sign_level] [int] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NOT NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY]
GO

--CREATE TABLE ct.e_rstor
--(
--    source_object            int NOT NULL,
--    source_id                varchar(40) NOT NULL,
--    source_type              varchar(40),
--    rtype_id                 varchar(40) NOT NULL,
--    entity_id                varchar(40),
--    group_id                 varchar(40),
--    sort_order               int,
--    is_hidden                bit,
--    ct_id                    varchar(40) NOT NULL,
--    ct_user                  varchar(20) NOT NULL,
--    ct_user_id               varchar(40),
--    ct_create                datetime NOT NULL,
--    ct_update                datetime NOT NULL,
--    type_name                varchar(40),
--    entity_tag               varchar(40),
--    entity_name              varchar(65),
--    company                  varchar(40),
--    main_phone               varchar(30),
--    group_display            varchar(40),
--    group_sort               int,
--    default_query            varchar(40),
--    default_display_query_id varchar(40),
--    lock_to_query            bit,
--    query_group_id           varchar(40),
--    overlay_id               varchar(40),
--    header_overlay_id        varchar(40),
--    read_only                bit,
--    group_invisible          bit,
--    cfs_index_primary        varchar(40) NOT NULL,
--    cfs_index_secondary      varchar(40),
--    is_invalid               bit,
--    is_required              bit,
--    cfs_index_binding        varchar(8000)
--);


CREATE TABLE ct.cc_MEME_XWALK
(
    FAMILY_NUMBER   varchar(10),
    MEMBER_NUMBER   varchar(12),
    MEMBER_ID       varchar(2),
    MEMBER_GROUP    varchar(8),
    SBSB_ID         varchar(12),
    MEME_SFX        varchar(2),
    GRGR_ID         varchar(12),
    SUBGROUP        varchar(20),
    SBSB_CK         int,
    MEME_CK         int,
    MEME_REL        char(1),
    MEME_SHORT_NAME char(6),
    MEME_FIRST_NAME char(15),
    MEME_LAST_NAME  char(35)
);


CREATE TABLE [ct].[cs_obj](
	[object_id] [int] NOT NULL,
	[object_name] [varchar](40) NOT NULL,
	[is_case_attachment] [bit] NULL,
	[is_entity_attachment] [bit] NULL,
	[has_types] [bit] NULL,
	[file_name] [varchar](50) NOT NULL,
	[file_view] [varchar](50) NULL,
	[local_table] [varchar](50) NULL,
	[display_order] [int] NULL,
	[has_relation] [bit] NOT NULL,
	[has_datapak] [bit] NOT NULL,
	[has_unique_key] [bit] NOT NULL,
	[type_id_field] [varchar](40) NULL,
	[case_id_field] [varchar](40) NULL,
	[entity_id_field] [varchar](40) NULL,
	[status_id_field] [varchar](40) NULL,
	[secured] [bit] NOT NULL,
	[can_search] [bit] NOT NULL,
	[can_customize] [bit] NULL,
	[has_status] [bit] NULL,
	[can_sign] [bit] NULL,
	[can_print] [bit] NOT NULL,
	[has_specific_templates] [bit] NULL,
	[template_object] [bit] NULL,
	[template_object_id] [int] NULL,
	[workflow_object] [bit] NULL,
	[workflow_status_field] [varchar](40) NULL,
	[workflow_type_field] [varchar](40) NULL,
	[autocreate_object] [bit] NULL,
	[view_sec_clause] [text] NULL,
	[omni_view_sec_clause] [text] NULL,
	[master_view_sec_clause] [text] NULL,
	[query_field] [varchar](254) NULL,
	[query_field_clause] [text] NULL,
	[query_orde] [varchar](200) NULL,
	[query_table] [varchar](50) NULL,
	[query_filter] [text] NULL,
	[query_join] [text] NULL,
	[query_type_field] [varchar](40) NULL,
	[allow_web] [bit] NOT NULL,
	[allow_pda] [int] NOT NULL,
	[merge_packet_def] [xml] NULL,
	[fetch_case_sql] [text] NULL,
	[fetch_entity_sql] [text] NULL,
	[default_query_sql] [text] NULL,
	[title_parent_field] [varchar](40) NULL,
	[title_display_field] [varchar](40) NULL,
	[model_name] [varchar](50) NULL,
	[main_field_name] [varchar](50) NULL,
	[type_resource_list_id] [varchar](40) NULL,
	[template_resource_list_id] [varchar](40) NULL,
	[binary_xml] [varbinary](max) NULL,
	[ct_id] [varchar](40) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

CREATE TABLE [ct].[ct_case](
	[case_tag] [varchar](40) NOT NULL,
	[description] [varchar](40) NULL,
	[ctype_id] [varchar](40) NOT NULL,
	[status_value] [varchar](500) NULL,
	[status_description] [varchar](500) NULL,
	[status_id] [varchar](40) NOT NULL,
	[add_ref1] [varchar](40) NULL,
	[add_ref2] [varchar](40) NULL,
	[add_ref3] [varchar](40) NULL,
	[add_refdate1] [datetime] NULL,
	[open_date] [datetime] NULL,
	[close_date] [datetime] NULL,
	[status_change] [datetime] NULL,
	[comment] [text] NULL,
	[unique_key] [varchar](40) NULL,
	[external_id] [varchar](40) NULL,
	[external_id2] [varchar](50) NULL,
	[external_id3] [varchar](50) NULL,
	[parent_link_id] [varchar](40) NULL,
	[grandparent_link_id] [varchar](40) NULL,
	[provisional_save] [bit] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

CREATE TABLE [ct].[ct_entit](
	[entity_tag] [varchar](40) NOT NULL,
	[etype_id] [varchar](40) NULL,
	[name] [varchar](65) NULL,
	[first_name] [varchar](25) NULL,
	[last_name] [varchar](25) NULL,
	[middle_initial] [varchar](25) NULL,
	[honorific] [varchar](10) NULL,
	[suffix] [varchar](10) NULL,
	[company] [varchar](40) NULL,
	[title] [varchar](40) NULL,
	[salutation] [varchar](40) NULL,
	[address1] [varchar](40) NULL,
	[address2] [varchar](40) NULL,
	[city] [varchar](30) NULL,
	[state] [varchar](20) NULL,
	[zip] [varchar](20) NULL,
	[country] [varchar](40) NULL,
	[main_phone] [varchar](30) NULL,
	[main_fax] [varchar](20) NULL,
	[personal_phone] [varchar](30) NULL,
	[personal_fax] [varchar](20) NULL,
	[e_mail] [varchar](255) NULL,
	[prof_comment] [text] NULL,
	[other_comment] [text] NULL,
	[default_rate] [varchar](40) NULL,
	[default_feeschedule] [varchar](40) NULL,
	[default_service] [varchar](40) NULL,
	[default_invoice] [varchar](40) NULL,
	[default_tax] [varchar](40) NULL,
	[unique_key] [varchar](40) NULL,
	[is_root_node] [bit] NULL,
	[external_id] [varchar](40) NULL,
	[external_id2] [varchar](50) NULL,
	[external_id3] [varchar](50) NULL,
	[parent_link_id] [varchar](40) NULL,
	[grandparent_link_id] [varchar](40) NULL,
	[provisional_save] [bit] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

CREATE TABLE [ct].[ct_group](
	[group_type] [varchar](40) NOT NULL,
	[group_name] [varchar](40) NOT NULL,
	[description] [varchar](100) NOT NULL,
	[sort_order] [int] NOT NULL,
	[pak_link] [bit] NOT NULL,
	[rel_link] [bit] NOT NULL,
	[is_invisible] [bit] NOT NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL,
	[minimum_edit_version] [varchar](20) NULL
) ON [PRIMARY]

CREATE TABLE [ct].[ct_note](
	[case_id] [varchar](40) NOT NULL,
	[ntype_id] [varchar](40) NOT NULL,
	[description] [varchar](100) NULL,
	[consultant_id] [varchar](40) NULL,
	[contact_id] [varchar](40) NULL,
	[item_when] [datetime] NULL,
	[status_value] [varchar](500) NULL,
	[status_description] [varchar](500) NULL,
	[status_id] [varchar](40) NULL,
	[co_confidential] [bit] NOT NULL,
	[signed] [bit] NOT NULL,
	[signed_by] [varchar](40) NULL,
	[signed_by_display] [varchar](75) NULL,
	[signed_when] [datetime] NULL,
	[text] [text] NULL,
	[amended] [bit] NOT NULL,
	[isevent] [bit] NOT NULL,
	[unique_key] [varchar](40) NULL,
	[external_id] [varchar](40) NULL,
	[external_id2] [varchar](50) NULL,
	[external_id3] [varchar](50) NULL,
	[record_parent_id] [varchar](40) NULL,
	[record_parent_type] [varchar](40) NULL,
	[parent_link_id] [varchar](40) NULL,
	[grandparent_link_id] [varchar](40) NULL,
	[provisional_save] [bit] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

CREATE TABLE [ct].[ct_pak](
	[ptype_id] [varchar](40) NOT NULL,
	[score] [int] NULL,
	[pak_value] [varchar](2000) NULL,
	[description] [varchar](2000) NULL,
	[hide_description] [bit] NULL,
	[sort_order] [int] NULL,
	[man_entry] [bit] NOT NULL,
	[man_type] [int] NULL,
	[man_datatype] [varchar](10) NULL,
	[man_prompt] [varchar](40) NULL,
	[man_mask] [varchar](40) NULL,
	[man_default] [varchar](500) NULL,
	[man_required_level] [varchar](10) NULL,
	[is_default] [bit] NOT NULL,
	[linked_item_id] [varchar](40) NULL,
	[obsolete] [bit] NULL,
	[create_rev] [int] NULL,
	[delete_rev] [int] NULL,
	[group_header] [varchar](100) NULL,
	[filter_source] [varchar](500) NULL,
	[filter_target] [varchar](500) NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY]

CREATE TABLE [ct].[ct_phist](
	[pstor_id] [varchar](40) NOT NULL,
	[source_object] [int] NOT NULL,
	[source_id] [varchar](40) NOT NULL,
	[source_type] [varchar](40) NULL,
	[ptype_id] [varchar](40) NOT NULL,
	[pvalue_id] [varchar](40) NOT NULL,
	[sort_order] [int] NULL,
	[pak_value] [varchar](500) NULL,
	[description] [varchar](500) NULL,
	[change_date] [datetime] NOT NULL,
	[change_user] [varchar](20) NULL,
	[change_user_id] [varchar](40) NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL,
	[code_text] [varchar](max) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

CREATE TABLE [ct].[ct_plink](
	[source] [int] NOT NULL,
	[source_id] [varchar](40) NOT NULL,
	[clear_when_hidden] [bit] NOT NULL,
	[is_derived] [bit] NULL,
	[sort_order] [int] NOT NULL,
	[ptype_id] [varchar](40) NOT NULL,
	[read_only] [bit] NOT NULL,
	[is_required] [bit] NOT NULL,
	[req_level] [int] NOT NULL,
	[required_level] [varchar](10) NULL,
	[require_description] [bit] NULL,
	[require_description_level] [varchar](10) NULL,
	[keep_history] [bit] NOT NULL,
	[group_id] [varchar](40) NULL,
	[complex_defaults] [bit] NOT NULL,
	[value_source] [int] NULL,
	[value_paktype_id] [varchar](40) NULL,
	[value_usedesc] [bit] NOT NULL,
	[desc_source] [int] NULL,
	[desc_paktype_id] [varchar](40) NULL,
	[desc_usedesc] [bit] NOT NULL,
	[source_paktype_id] [varchar](40) NULL,
	[display_behavior] [varchar](30) NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL,
	[signed_behavior] [varchar](20) NULL
) ON [PRIMARY]

CREATE TABLE [ct].[ct_pstor](
	[source_object] [int] NOT NULL,
	[source_id] [varchar](40) NOT NULL,
	[source_type] [varchar](40) NULL,
	[ptype_id] [varchar](40) NOT NULL,
	[pvalue_id] [varchar](40) NOT NULL,
	[group_id] [varchar](40) NULL,
	[sort_order] [int] NULL,
	[pak_value] [varchar](500) NULL,
	[description] [varchar](500) NULL,
	[code_text] [varchar](max) NULL,
	[is_hidden] [bit] NOT NULL,
	[multipick_order] [int] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

CREATE TABLE [ct].[ct_ptype](
	[name] [varchar](100) NOT NULL,
	[group_id] [varchar](40) NULL,
	[spec_type] [int] NOT NULL,
	[status_type] [bit] NOT NULL,
	[short_name] [varchar](7) NULL,
	[instructions] [text] NULL,
	[multiselect] [bit] NOT NULL,
	[f_prompt] [text] NULL,
	[vq_prompt] [text] NULL,
	[dq_prompt] [text] NULL,
	[fromlist_title] [varchar](100) NULL,
	[tolist_title] [varchar](100) NULL,
	[man_ctype] [int] NULL,
	[man_code_datatype] [varchar](10) NULL,
	[man_cpromp] [varchar](40) NULL,
	[man_cmask] [varchar](40) NULL,
	[man_cdefault] [varchar](20) NULL,
	[man_dtype] [int] NULL,
	[man_desc_datatype] [varchar](10) NULL,
	[man_dpromp] [varchar](40) NULL,
	[man_dmask] [varchar](40) NULL,
	[man_ddefault] [varchar](40) NULL,
	[set_id] [varchar](40) NULL,
	[header_row_sql] [text] NULL,
	[value_field_name] [varchar](50) NULL,
	[display_field_name] [varchar](50) NULL,
	[id_field_name] [varchar](50) NULL,
	[default_value_query_id] [varchar](40) NULL,
	[default_display_query_id] [varchar](40) NULL,
	[lock_to_query] [bit] NULL,
	[query_group_id] [varchar](40) NULL,
	[overlay_id] [varchar](40) NULL,
	[header_overlay_id] [varchar](40) NULL,
	[auto_lookup_sql] [text] NULL,
	[auto_lookup_field] [text] NULL,
	[include_value] [bit] NULL,
	[include_description] [bit] NULL,
	[include_text] [bit] NULL,
	[text_label] [varchar](100) NULL,
	[linked_type] [bit] NULL,
	[linked_type_id] [varchar](40) NULL,
	[filtered_list] [bit] NULL,
	[filter_type_id] [varchar](40) NULL,
	[default_required_level] [varchar](10) NULL,
	[default_require_description] [bit] NULL,
	[default_require_description_level] [varchar](10) NULL,
	[default_display_behavior] [varchar](30) NULL,
	[current_rev] [int] NULL,
	[been_deleted] [bit] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL,
	[display_name] [varchar](100) NULL,
	[filter_source_type] [varchar](20) NULL,
	[filter_source_merge] [varchar](500) NULL,
	[minimum_edit_version] [varchar](20) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

CREATE TABLE [ct].[ct_rhist](
	[rstor_id] [varchar](40) NOT NULL,
	[source_object] [int] NOT NULL,
	[source_id] [varchar](40) NOT NULL,
	[source_type] [varchar](40) NULL,
	[rtype_id] [varchar](40) NOT NULL,
	[entity_id] [varchar](40) NOT NULL,
	[group_id] [varchar](40) NULL,
	[sort_order] [int] NOT NULL,
	[change_date] [datetime] NOT NULL,
	[change_user] [varchar](20) NULL,
	[change_user_id] [varchar](40) NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY]

CREATE TABLE [ct].[ct_rlink](
	[source] [int] NULL,
	[source_id] [varchar](40) NULL,
	[sort_order] [int] NULL,
	[rtype_id] [varchar](40) NULL,
	[read_only] [bit] NULL,
	[req_level] [int] NULL,
	[required_level] [varchar](10) NULL,
	[default_query] [varchar](40) NULL,
	[default_display_query_id] [varchar](40) NULL,
	[lock_to_query] [bit] NULL,
	[query_group_id] [varchar](40) NULL,
	[overlay_id] [varchar](40) NULL,
	[header_overlay_id] [varchar](40) NULL,
	[keep_history] [bit] NULL,
	[is_required] [bit] NULL,
	[group_id] [varchar](40) NULL,
	[preview_block] [text] NULL,
	[filter_lookup_by_types] [bit] NULL,
	[filter_lookup_type_list] [text] NULL,
	[display_behavior] [varchar](30) NULL,
	[is_derived] [bit] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NULL,
	[ct_update] [datetime] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

CREATE TABLE [ct].[ct_rstor](
	[source_object] [int] NOT NULL,
	[source_id] [varchar](40) NOT NULL,
	[source_type] [varchar](40) NULL,
	[rtype_id] [varchar](40) NOT NULL,
	[entity_id] [varchar](40) NULL,
	[group_id] [varchar](40) NULL,
	[sort_order] [int] NULL,
	[is_hidden] [bit] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY]

CREATE TABLE [ct].[ct_sched](
	[case_id] [varchar](40) NULL,
	[contact_id] [varchar](40) NULL,
	[cons_id] [varchar](40) NULL,
	[author_id] [varchar](40) NULL,
	[stype_id] [varchar](40) NULL,
	[item_occurs] [datetime] NULL,
	[item_priority] [varchar](40) NULL,
	[item_status] [int] NULL,
	[status_text] [varchar](12) NULL,
	[resched_to] [datetime] NULL,
	[description] [varchar](200) NULL,
	[item_text] [text] NULL,
	[cur_priority] [int] NULL,
	[chain_id] [varchar](40) NULL,
	[agent_line_id] [varchar](40) NULL,
	[has_link] [bit] NOT NULL,
	[is_read] [bit] NOT NULL,
	[read_when] [datetime] NULL,
	[completed_when] [datetime] NULL,
	[end_time] [datetime] NULL,
	[answer_type] [varchar](40) NULL,
	[answer] [varchar](40) NULL,
	[answer_text] [varchar](100) NULL,
	[item_type] [int] NULL,
	[autoreply] [bit] NOT NULL,
	[auto_update] [bit] NOT NULL,
	[forwarded] [bit] NULL,
	[update_source] [varchar](40) NULL,
	[external_id] [varchar](40) NULL,
	[external_id2] [varchar](50) NULL,
	[external_id3] [varchar](50) NULL,
	[record_parent_id] [varchar](40) NULL,
	[record_parent_type] [varchar](40) NULL,
	[parent_link_id] [varchar](40) NULL,
	[grandparent_link_id] [varchar](40) NULL,
	[provisional_save] [bit] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

CREATE TABLE [ct].[ct_shist](
	[source_object] [int] NULL,
	[source_id] [varchar](40) NULL,
	[ptype_id] [varchar](40) NULL,
	[pvalue_id] [varchar](40) NULL,
	[sort_order] [int] NULL,
	[pak_value] [varchar](500) NULL,
	[description] [varchar](500) NULL,
	[change_date] [datetime] NULL,
	[change_user] [varchar](20) NULL,
	[change_user_id] [varchar](40) NULL,
	[end_date] [datetime] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NOT NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NOT NULL,
	[ct_update] [datetime] NOT NULL
) ON [PRIMARY]

CREATE TABLE [ct].[ct_type](
	[name] [varchar](40) NULL,
	[description] [varchar](100) NULL,
	[short_name] [varchar](7) NULL,
	[sort_order] [int] NULL,
	[object_type] [int] NULL,
	[disp_group_id] [varchar](40) NULL,
	[statustype_id] [varchar](40) NULL,
	[bitmap_id] [int] NULL,
	[icon_id] [int] NULL,
	[image_id] [varchar](40) NULL,
	[image_use_default_color] [bit] NULL,
	[image_override_color] [bigint] NULL,
	[auto_sign] [bit] NULL,
	[misc_type_id] [varchar](40) NULL,
	[doc_temp_id] [int] NULL,
	[unique_id] [varchar](40) NULL,
	[group_id] [varchar](40) NULL,
	[def_followup] [text] NULL,
	[def_stdtext_id] [varchar](40) NULL,
	[is_process_head] [bit] NULL,
	[afternew_script_language] [varchar](10) NULL,
	[afternew_script] [text] NULL,
	[afterload_script_language] [varchar](10) NULL,
	[afterload_script] [text] NULL,
	[beforesave_script_language] [varchar](10) NULL,
	[beforesave_script] [text] NULL,
	[dontsave_script_language] [varchar](10) NULL,
	[dontsave_script] [text] NULL,
	[aftersave_script_language] [varchar](10) NULL,
	[aftersave_script] [text] NULL,
	[dontdelete_script_language] [varchar](10) NULL,
	[dontdelete_script] [text] NULL,
	[afterdelete_script_language] [varchar](10) NULL,
	[afterdelete_script] [text] NULL,
	[dontload_script_language] [varchar](10) NULL,
	[dontload_script] [text] NULL,
	[dontnew_script_language] [varchar](10) NULL,
	[dontnew_script] [text] NULL,
	[custom_workbook] [text] NULL,
	[journal_preview] [text] NULL,
	[been_deleted] [bit] NULL,
	[exclude_from_journal] [bit] NULL,
	[custom_help_path] [text] NULL,
	[custom_module_code] [text] NULL,
	[journal_banner_overlay_id] [varchar](40) NULL,
	[journal_preview_overlay_id] [varchar](40) NULL,
	[filter_lookup_by_types] [bit] NULL,
	[filter_lookup_type_list] [text] NULL,
	[auto_lookup_sql] [text] NULL,
	[auto_lookup_field] [text] NULL,
	[linked_type] [bit] NULL,
	[linked_type_id] [varchar](40) NULL,
	[default_required_level] [varchar](10) NULL,
	[default_query_id] [varchar](40) NULL,
	[default_display_query_id] [varchar](40) NULL,
	[default_lock_to_query] [bit] NULL,
	[default_query_group_id] [varchar](40) NULL,
	[default_overlay_id] [varchar](40) NULL,
	[default_header_overlay_id] [varchar](40) NULL,
	[default_display_behavior] [varchar](30) NULL,
	[allow_ad_hoc_relations] [bit] NULL,
	[override_workflow_message] [varchar](200) NULL,
	[auto_archive] [bit] NULL,
	[archive_type] [varchar](10) NULL,
	[archive_period] [int] NULL,
	[archive_status_values] [text] NULL,
	[archive_sql] [text] NULL,
	[ct_id] [varchar](40) NOT NULL,
	[ct_user] [varchar](20) NULL,
	[ct_user_id] [varchar](40) NULL,
	[ct_create] [datetime] NULL,
	[ct_update] [datetime] NULL,
	[add_info] [xml] NULL,
	[set_initial_values] [xml] NULL,
	[schema_xml] [xml] NULL,
	[exclude_from_recent_list] [bit] NULL,
	[use_new_object_format] [bit] NULL,
	[minimum_edit_version] [varchar](20) NULL,
	[disable_afternew_script] [bit] NULL,
	[disable_afterload_script] [bit] NULL,
	[disable_beforesave_script] [bit] NULL,
	[disable_dontsave_script] [bit] NULL,
	[disable_aftersave_script] [bit] NULL,
	[disable_dontdelete_script] [bit] NULL,
	[disable_afterdelete_script] [bit] NULL,
	[disable_dontload_script] [bit] NULL,
	[disable_dontnew_script] [bit] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

CREATE VIEW [ct].[vwct_entit] 
AS
SELECT
	[entity_tag]
    ,[etype_id]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [name]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [name]
			END
	END AS [name]
	,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [first_name]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [first_name]
			END
	END AS [first_name]
	,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [last_name]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [last_name]
			END
	END AS [last_name]
	,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [middle_initial]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [middle_initial]
			END
	END AS [middle_initial]
	,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [honorific]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [honorific]
			END
	END AS [honorific]  --gender for members
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [suffix]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [suffix]
			END
	END AS [suffix]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [company]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [company]
			END
	END AS [company]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [title]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [title]
			END
	END AS [title] --Marital Status for members
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [salutation]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [salutation]
			END
	END AS [salutation] --SSN for Members
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [address1]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [address1]
			END
	END AS [address1]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [address2]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [address2]
			END
	END AS [address2]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [city]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [city]
			END
	END AS [city]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [state]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [state]
			END
	END AS [state]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [zip]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [zip]
			END
	END AS [zip]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [country]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [country]
			END
	END AS [country]  --County for Members
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [main_phone]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [main_phone]
			END
	END AS [main_phone]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [main_fax]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [main_fax]
			END
	END AS [main_fax]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [personal_phone]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [personal_phone]
			END
	END AS [personal_phone]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [personal_fax]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [personal_fax]
			END
	END AS [personal_fax]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [e_mail]
		ELSE CASE
				WHEN etype_id = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [e_mail]
			END
	END AS [e_mail]
    ,[prof_comment]
    ,[other_comment]
    ,[default_rate]
    ,[default_feeschedule]
    ,[default_service]
    ,[default_invoice]
    ,[default_tax]
    ,[unique_key]
    ,[is_root_node]
    ,[external_id]
    ,[external_id2]
    ,[external_id3]
    ,[parent_link_id]
    ,[grandparent_link_id]
    ,[provisional_save]
    ,[ct_id]
    ,[ct_user]
    ,[ct_user_id]
    ,[ct_create]
    ,[ct_update]
FROM [HPXR_STAGE].[ct].[ct_entit]
GO

CREATE VIEW [ct].[vwct_pstor] 
AS
SELECT
	[source_object]
	,[source_id]
	,[source_type]
	,[ptype_id]
	,[pvalue_id]
	,[group_id]
	,[sort_order]
    ,CASE 
		WHEN IS_MEMBER('PACIFICSOURCE\Report_ViewPHIEmployee') = 1 THEN [pak_value]
		ELSE CASE
				WHEN ptype_id = '{2A64F9EA-405E-41BF-9A11-08DF379A27C8}'
					AND source_type = '{4A149905-23E8-429F-81AD-B46C2FFC022A}' THEN '***phi***'
				ELSE [pak_value]
			END
	END AS [pak_value]
	,[description]
	,[code_text]
	,[is_hidden]
	,[multipick_order]
	,[ct_id]
	,[ct_user]
	,[ct_user_id]
	,[ct_create]
	,[ct_update]
FROM [HPXR_STAGE].[ct].[ct_pstor]
GO

CREATE VIEW [ct].[e_tstat]
AS
SELECT     ct.ct_tstat.*,  ct.ct_pak.pak_value, ct.ct_pak.sort_order,
             CASE WHEN status_type = 0 THEN 'OPEN' WHEN status_type = 1 THEN 'CLOSED' WHEN status_type = '3' THEN 'OTHER' ELSE 'UNKNOWN' END AS status_type_display
FROM         ct.ct_tstat
	LEFT OUTER JOIN ct.ct_pak ON ct.ct_tstat.pvalue_id = ct.ct_pak.ct_id
GO

CREATE VIEW [ct].[e_case]
AS
SELECT     ct.ct_case.*, ct.ct_type.name AS type_name, ct.ct_type.statustype_id AS statustype_id, ct.ct_case.ctype_id AS record_type_id, 
                      1 AS record_object_id, ct.ct_case.ct_id AS record_parent_id, ct.ct_case.ctype_id AS record_parent_type, ct.e_tstat.status_type AS tstat_type, 
                      ct.e_tstat.status_type_display AS tstat_type_display, ct.e_tstat.auto_sign AS tstat_auto_sign, ct.e_tstat.signable AS tstat_signable, 
                      ct.e_tstat.no_req_valid AS tstat_no_req_valid
FROM         ct.ct_case INNER JOIN
                      ct.ct_type ON ct.ct_case.ctype_id = ct.ct_type.ct_id LEFT OUTER JOIN
                      ct.e_tstat ON ct.e_tstat.pvalue_id = ct.ct_case.status_id AND ct.e_tstat.type_id = ct.ct_type.ct_id
GO

CREATE VIEW [ct].[e_note]
AS
SELECT     ct.ct_note.*, c.case_tag AS case_tag, c.description AS case_description, ECons.entity_tag AS cons_tag, ECons.name AS cons_name, 
                      ECons.company AS cons_company, ECons.main_phone AS cons_phone, Econt.entity_tag AS cont_tag, Econt.name AS cont_name, 
                      Econt.company AS cont_company, Econt.main_phone AS cont_phone, t.name AS type_name, ESign.name AS signer_name, 
                      t.statustype_id AS statustype_id, ct.ct_note.ntype_id AS record_type_id, CASE WHEN isevent = 1 THEN CASE WHEN case_id IS NULL OR
                      case_id = '' THEN 110 ELSE 102 END ELSE CASE WHEN case_id IS NULL OR
                      case_id = '' THEN 109 ELSE 101 END END AS record_object_id, ct.e_tstat.status_type AS tstat_type, 
                      ct.e_tstat.status_type_display AS tstat_type_display, ct.e_tstat.auto_sign AS tstat_auto_sign, ct.e_tstat.signable AS tstat_signable, 
                      ct.e_tstat.no_req_valid AS tstat_no_req_valid
FROM         ct.ct_note LEFT OUTER JOIN
                      ct.vwct_entit ECons ON ct.ct_note.consultant_id = ECons.ct_id LEFT OUTER JOIN
                      ct.vwct_entit Econt ON ct.ct_note.contact_id = Econt.ct_id LEFT OUTER JOIN
                      ct.vwct_entit ESign ON ct.ct_note.signed_by = ESign.ct_id LEFT OUTER JOIN
                      ct.ct_case c ON ct.ct_note.case_id = c.ct_id INNER JOIN
                      ct.ct_type t ON ct.ct_note.ntype_id = t.ct_id LEFT OUTER JOIN
                      ct.e_tstat ON ct.e_tstat.pvalue_id = ct.ct_note.status_id AND ct.e_tstat.type_id = t.ct_id
GO

CREATE VIEW [ct].[e_pstor]
AS
SELECT     ct.vwct_pstor.*, ct.ct_ptype.name AS ptype_name, ct.ct_ptype.display_name AS ptype_display_name, 
                      ct.ct_group.group_name AS group_display, ct.ct_group.sort_order AS group_sort, ct.ct_pak.score AS current_score, CAST(0 AS bit) AS read_only, 
                      ct.ct_plink.keep_history, ct.ct_group.is_invisible AS group_invisible, CAST(0 AS bit) AS is_invalid, CAST(0 AS bit) AS is_required,  
					  ct.vwct_pstor.ptype_id AS cfs_index_primary, ct.ct_ptype.name AS cfs_index_secondary,
					  LOWER('code_' + REPLACE(REPLACE(REPLACE(ct.vwct_pstor.ptype_id, '{', ''), '}', ''), '-', '_')) AS cfs_index_binding
FROM         ct.vwct_pstor INNER JOIN
                      ct.ct_ptype ON ct.vwct_pstor.ptype_id = ct.ct_ptype.ct_id LEFT OUTER JOIN
                      ct.ct_plink ON ct.vwct_pstor.ptype_id = ct.ct_plink.ptype_id AND ct.vwct_pstor.source_type = ct.ct_plink.source_id LEFT OUTER JOIN
                      ct.ct_group ON ct.vwct_pstor.group_id = ct.ct_group.ct_id LEFT OUTER JOIN
                      ct.ct_pak ON ct.vwct_pstor.pvalue_id = ct.ct_pak.ct_id
GO

CREATE VIEW [ct].[e_rstor]
AS
SELECT     ct.ct_rstor.*, 
                      ct.ct_type.name AS type_name, ct.vwct_entit.entity_tag, ct.vwct_entit.name AS entity_name, ct.vwct_entit.company, ct.vwct_entit.main_phone, 
                      ct.ct_group.group_name AS group_display, ct.ct_group.sort_order AS group_sort, ct.ct_rlink.default_query, 
						ct.ct_rlink.default_display_query_id AS default_display_query_id, ct.ct_rlink.lock_to_query AS lock_to_query, ct.ct_rlink.query_group_id AS query_group_id, 
						ct.ct_rlink.overlay_id AS overlay_id, ct.ct_rlink.header_overlay_id AS header_overlay_id, 
                      CAST(0 AS bit) AS read_only, ct.ct_group.is_invisible AS group_invisible, ct.ct_rstor.rtype_id AS cfs_index_primary, ct.ct_type.name AS cfs_index_secondary, 
                      CAST(0 AS bit) AS is_invalid, CAST(0 AS bit) AS is_required, 
					LOWER('relation_' + REPLACE(REPLACE(REPLACE(ct_rstor.rtype_id, '{', ''), '}', ''), '-', '_')) AS cfs_index_binding
FROM         ct.ct_rstor LEFT OUTER JOIN
                      ct.ct_rlink ON ct.ct_rlink.source_id = ct.ct_rstor.source_type AND ct.ct_rstor.rtype_id = ct.ct_rlink.rtype_id INNER JOIN
                      ct.ct_type ON ct.ct_rstor.rtype_id = ct.ct_type.ct_id LEFT OUTER JOIN
                      ct.vwct_entit ON ct.ct_rstor.entity_id = ct.vwct_entit.ct_id LEFT OUTER JOIN
                      ct.ct_group ON ct.ct_rstor.group_id = ct.ct_group.ct_id

GO

-- Drop Code for ETL
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_case') DROP INDEX XIF1_ct_case ON ct.ct_case;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_entit') DROP INDEX XIF1_ct_entit ON ct.ct_entit;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_entit') DROP INDEX XIF2_ct_entit ON ct.ct_entit;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3_ct_entit') DROP INDEX XIF3_ct_entit ON ct.ct_entit;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_note') DROP INDEX XIF1_ct_note ON ct.ct_note;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_note') DROP INDEX XIF2_ct_note ON ct.ct_note;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3_ct_note') DROP INDEX XIF3_ct_note ON ct.ct_note;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_pstor') DROP INDEX XIF1_ct_pstor ON ct.ct_pstor;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_pstor') DROP INDEX XIF2_ct_pstor ON ct.ct_pstor;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_rstor') DROP INDEX XIF1_ct_rstor ON ct.ct_rstor;
IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_rstor') DROP INDEX XIF2_ct_rstor ON ct.ct_rstor;

-- Add Code for ETL
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_case') CREATE NONCLUSTERED INDEX XIF1_ct_case ON ct.ct_case (ctype_id ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_entit') CREATE NONCLUSTERED INDEX XIF1_ct_entit ON ct.ct_entit (ct_id ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_entit') CREATE NONCLUSTERED INDEX XIF2_ct_entit ON ct.ct_entit (entity_tag ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3_ct_entit') CREATE NONCLUSTERED INDEX XIF3_ct_entit ON ct.ct_entit (etype_id ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_note') CREATE NONCLUSTERED INDEX XIF1_ct_note ON ct.ct_note (contact_id ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_note') CREATE NONCLUSTERED INDEX XIF2_ct_note ON ct.ct_note (item_when ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3_ct_note') CREATE NONCLUSTERED INDEX XIF3_ct_note ON ct.ct_note (ntype_id ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_pstor') CREATE NONCLUSTERED INDEX XIF1_ct_pstor ON ct.ct_pstor (ptype_id ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_pstor') CREATE NONCLUSTERED INDEX XIF2_ct_pstor ON ct.ct_pstor (source_id ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_rstor') CREATE NONCLUSTERED INDEX XIF1_ct_rstor ON ct.ct_rstor (source_id ASC);
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_rstor') CREATE NONCLUSTERED INDEX XIF2_ct_rstor ON ct.ct_rstor (rtype_id ASC);


-- Dynamo Casetrakker Table Creates End:



CREATE TABLE [stage].[CMS_DBC_CONTRACT_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[FILE_ID] [varchar](16) NOT NULL,
	[PROCESS_TYPE] [varchar](4) NOT NULL,
	[AS_OF_YEAR] [char](4) NULL,
	[AS_OF_MONTH] [char](2) NULL,
	[FILE_CREATE_DT] [datetime] NOT NULL,
	[FILE_CREATE_TIME] [varchar](8) NULL,
	[REPORT_ID] [varchar](5) NOT NULL,
	[RX_COVERAGE_CD] [varchar](1) NULL,
	[BENEFICIARY_CNT] [int] NULL,
	[RX_CNT] [int] NULL,
	[NET_ING_COST_AMT] [decimal](18, 6) NULL,
	[NET_DISPENSE_FEE_AMT] [decimal](18, 6) NULL,
	[NET_SALES_TAX_AMT] [decimal](18, 6) NULL,
	[NET_GDCB_AMT] [decimal](18, 6) NULL,
	[NET_GDCA_AMT] [decimal](18, 6) NULL,
	[NET_GROSS_RX_COST_AMT] [decimal](18, 6) NULL,
	[NET_PATIENT_PAY_AMT] [decimal](18, 6) NULL,
	[NET_OTHER_TROOP_AMT] [decimal](18, 6) NULL,
	[NET_LICS_AMT] [decimal](18, 6) NULL,
	[NET_PLRO_AMT] [decimal](18, 6) NULL,
	[NET_CPP_AMT] [decimal](18, 6) NULL,
	[NET_NPP_AMT] [decimal](18, 6) NULL,
	[ORIG_PDE_CNT] [int] NULL,
	[ADJ_PDE_CNT] [int] NULL,
	[DEL_PDE_CNT] [int] NULL,
	[NET_CATASTROPHIC_PDE_CNT] [int] NULL,
	[NET_ATTACHMENT_PDE_CNT] [int] NULL,
	[NET_NON_CATASTROPHIC_PDE_CNT] [int] NULL,
	[NET_NON_STD_CODE_PDE_CNT] [int] NULL,
	[NET_OON_PDE_CNT] [int] NULL,
	[DET_RECORD_CNT] [int] NULL,
	[NET_TROOP_AMT] [decimal](18, 6) NULL,
	[NET_EST_POS_REBATE_AMT] [decimal](18, 6) NULL,
	[NET_VACCINE_ADMIN_FEE_AMT] [decimal](18, 6) NULL,
	[NET_RPTD_GAP_DISCOUNT_AMT] [decimal](18, 6) NULL,
	[NET_RPTD_GAP_DISCOUNT_PDE_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [PK_CMS_DBC_CONTRACT_SUMMARY] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SEQUENCE_NUM] ASC,
	[CONTRACT_NUM] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_DBC_PACKAGE_DETAIL](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [varchar](7) NOT NULL,
	[RX_COVERAGE_CD] [varchar](1) NOT NULL,
	[HICN] [varchar](20) NOT NULL,
	[LAST_SUBMITTED_HICN] [varchar](20) NOT NULL,
	[LAST_SUBMITTED_CARDHOLDER_ID] [varchar](20) NOT NULL,
	[PDE_ATTACHMENT_POINT_DT] [datetime] NULL,
	[RX_CNT] [int] NULL,
	[NET_ING_COST_AMT] [decimal](18, 6) NULL,
	[NET_DISPENSE_FEE_AMT] [decimal](18, 6) NULL,
	[NET_SALES_TAX_AMT] [decimal](18, 6) NULL,
	[NET_GDCB_AMT] [decimal](18, 6) NULL,
	[NET_GDCA_AMT] [decimal](18, 6) NULL,
	[NET_GROSS_RX_COST_AMT] [decimal](18, 6) NULL,
	[NET_PATIENT_PAY_AMT] [decimal](18, 6) NULL,
	[NET_OTHER_TROOP_AMT] [decimal](18, 6) NULL,
	[NET_LICS_AMT] [decimal](18, 6) NULL,
	[NET_TROOP_AMT] [decimal](18, 6) NULL,
	[NET_PLRO_AMT] [decimal](18, 6) NULL,
	[NET_CPP_AMT] [decimal](18, 6) NULL,
	[NET_NPP_AMT] [decimal](18, 6) NULL,
	[ORIG_PDE_CNT] [int] NULL,
	[ADJ_PDE_CNT] [int] NULL,
	[DEL_PDE_CNT] [int] NULL,
	[NET_CATASTROPHIC_PDE_CNT] [int] NULL,
	[NET_ATTACHMENT_PDE_CNT] [int] NULL,
	[NET_NON_CATASTROPHIC_PDE_CNT] [int] NULL,
	[NET_NON_STD_CODE_PDE_CNT] [int] NULL,
	[NET_OON_PDE_CNT] [int] NULL,
	[NET_EST_POS_REBATE_AMT] [decimal](18, 6) NULL,
	[NET_VACCINE_ADMIN_FEE_AMT] [decimal](18, 6) NULL,
	[NET_RPTD_GAP_DISCOUNT_AMT] [decimal](18, 6) NULL,
	[NET_RPTD_GAP_DISCOUNT_PDE_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
	[PACKAGE_SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[PBP_ID] [varchar](3) NOT NULL
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_DBC_PACKAGE_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[PBP_ID] [varchar](3) NOT NULL,
	[FILE_ID] [varchar](16) NOT NULL,
	[PROCESS_TYPE] [varchar](4) NOT NULL,
	[AS_OF_YEAR] [char](4) NULL,
	[AS_OF_MONTH] [char](2) NULL,
	[FILE_CREATE_DT] [datetime] NOT NULL,
	[FILE_CREATE_TIME] [varchar](8) NULL,
	[REPORT_ID] [varchar](5) NOT NULL,
	[RX_COVERAGE_CD] [varchar](1) NULL,
	[BENEFICIARY_CNT] [int] NULL,
	[RX_CNT] [int] NULL,
	[NET_ING_COST_AMT] [decimal](18, 6) NULL,
	[NET_DISPENSE_FEE_AMT] [decimal](18, 6) NULL,
	[NET_SALES_TAX_AMT] [decimal](18, 6) NULL,
	[NET_GDCB_AMT] [decimal](18, 6) NULL,
	[NET_GDCA_AMT] [decimal](18, 6) NULL,
	[NET_GROSS_RX_COST_AMT] [decimal](18, 6) NULL,
	[NET_PATIENT_PAY_AMT] [decimal](18, 6) NULL,
	[NET_OTHER_TROOP_AMT] [decimal](18, 6) NULL,
	[NET_LICS_AMT] [decimal](18, 6) NULL,
	[NET_PLRO_AMT] [decimal](18, 6) NULL,
	[NET_CPP_AMT] [decimal](18, 6) NULL,
	[NET_NPP_AMT] [decimal](18, 6) NULL,
	[ORIG_PDE_CNT] [int] NULL,
	[ADJ_PDE_CNT] [int] NULL,
	[DEL_PDE_CNT] [int] NULL,
	[NET_CATASTROPHIC_PDE_CNT] [int] NULL,
	[NET_ATTACHMENT_PDE_CNT] [int] NULL,
	[NET_NON_CATASTROPHIC_PDE_CNT] [int] NULL,
	[NET_NON_STD_CODE_PDE_CNT] [int] NULL,
	[NET_OON_PDE_CNT] [int] NULL,
	[DET_RECORD_CNT] [int] NULL,
	[NET_TROOP_AMT] [decimal](18, 6) NULL,
	[NET_EST_POS_REBATE_AMT] [decimal](18, 6) NULL,
	[NET_VACCINE_ADMIN_FEE_AMT] [decimal](18, 6) NULL,
	[NET_RPTD_GAP_DISCOUNT_AMT] [decimal](18, 6) NULL,
	[NET_RPTD_GAP_DISCOUNT_PDE_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [PK_CMS_DBC_PACKAGE_SUMMARY] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SEQUENCE_NUM] ASC,
	[CONTRACT_NUM] ASC,
	[PBP_ID] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_DDPS_RF_BATCH_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[PBP_ID] [varchar](3) NOT NULL,
	[FILE_CREATE_DT] [datetime] NOT NULL,
	[FILE_CREATE_TIME] [varchar](8) NULL,
	[REPORT_ID] [varchar](5) NOT NULL,
	[DET_RECORD_CNT] [int] NULL,
	[DET_RECORD_ACCEPT_CNT] [int] NULL,
	[DET_RECORD_INFO_CNT] [int] NULL,
	[DET_RECORD_REJECT_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [PK_CMS_DDPS_RF_BATCH_SUMMARY] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SEQUENCE_NUM] ASC,
	[CONTRACT_NUM] ASC,
	[PBP_ID] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_DDPS_RF_DETAIL](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CLAIM_CONTROL_NUM] [varchar](40) NULL,
	[HICN] [varchar](20) NOT NULL,
	[CARDHOLDER_ID] [varchar](20) NOT NULL,
	[BIRTH_DT] [datetime] NULL,
	[SEX] [char](1) NOT NULL,
	[SERVICE_DT] [datetime] NOT NULL,
	[PAID_DT] [datetime] NULL,
	[NCPDP_ID] [varchar](12) NOT NULL,
	[NDC] [varchar](19) NOT NULL,
	[SVC_PROVIDER_TYPE_CD] [char](2) NOT NULL,
	[SVC_PROVIDER_ID] [varchar](15) NOT NULL,
	[FILL_NUM] [int] NOT NULL,
	[DISP_STS_CD] [char](1) NULL,
	[COMPOUND_CD] [char](1) NULL,
	[DAW_CD] [char](1) NULL,
	[DISP_QTY] [decimal](18, 6) NULL,
	[DAYS_SUPPLY] [int] NULL,
	[PRESCRIBER_TYPE_CD] [char](2) NOT NULL,
	[PRESCRIBER_ID] [varchar](15) NULL,
	[DRUG_COVERAGE_CD] [char](1) NULL,
	[ADJ_DELETE_CD] [char](1) NULL,
	[NON_STD_FORMAT_CD] [char](1) NULL,
	[PRICING_EXCEPTION_CD] [char](1) NULL,
	[CATASTROPHIC_COVERAGE_CD] [char](1) NULL,
	[ING_PAID_AMT] [decimal](18, 6) NULL,
	[DISP_FEE_AMT] [decimal](18, 6) NULL,
	[SALES_TAX_AMT] [decimal](18, 6) NULL,
	[GDCB_OOP_AMT] [decimal](18, 6) NULL,
	[GDCA_OOP_AMT] [decimal](18, 6) NULL,
	[PATIENT_PAID_AMT] [decimal](18, 6) NULL,
	[OTHER_TROOP_AMT] [decimal](18, 6) NULL,
	[LICS_AMT] [decimal](18, 6) NULL,
	[OTHER_PAYOR_REDUCTION_AMT] [decimal](18, 6) NULL,
	[PART_D_PLAN_PAID_AMT] [decimal](18, 6) NULL,
	[NONCOVERED_PLAN_PAID_AMT] [decimal](18, 6) NULL,
	[EST_REBATE_AMT] [decimal](18, 6) NULL,
	[VACCINE_ADMIN_FEE_AMT] [decimal](18, 6) NULL,
	[RX_ORIGIN_CD] [char](1) NULL,
	[CLAIM_RECEIVE_DT] [datetime] NULL,
	[CLAIM_ADJUDICATION_DT] [datetime] NULL,
	[COVERED_RX_COST_ACCUM_AMT] [decimal](18, 6) NULL,
	[OOP_ACCUM_AMT] [decimal](18, 6) NULL,
	[BRAND_GENERIC_CD] [char](1) NULL,
	[BEG_BENEFIT_PHASE_CD] [char](1) NULL,
	[END_BENEFIT_PHASE_CD] [char](1) NULL,
	[RPT_GAP_DISCOUNT_AMT] [decimal](18, 6) NULL,
	[TIER] [char](1) NULL,
	[FORMULARY_CD] [char](1) NULL,
	[GAP_DISCOUNT_OVERRIDE_CD] [char](1) NULL,
	[CALC_GAP_DISCOUNT_AMT] [decimal](18, 6) NULL,
	[PBP_OF_RECORD] [varchar](3) NULL,
	[ALT_SVC_PROVIDER_TYPE_CD] [char](2) NOT NULL,
	[ALT_SVC_PROVIDER_ID] [varchar](15) NOT NULL,
	[ORIG_SUBMIT_CONTRACT] [varchar](15) NULL,
	[CONTRACT_OF_RECORD] [varchar](5) NULL,
	[CORRECTED_HICN] [varchar](20) NULL,
	[ERROR_CNT] [int] NULL,
	[ERROR_1] [varchar](3) NULL,
	[ERROR_2] [varchar](3) NULL,
	[ERROR_3] [varchar](3) NULL,
	[ERROR_4] [varchar](3) NULL,
	[ERROR_5] [varchar](3) NULL,
	[ERROR_6] [varchar](3) NULL,
	[ERROR_7] [varchar](3) NULL,
	[ERROR_8] [varchar](3) NULL,
	[ERROR_9] [varchar](3) NULL,
	[ERROR_10] [varchar](3) NULL,
	[EXCLUSION_REASON_CD] [varchar](3) NULL,
	[DUPLICATE_ID] [varchar](32) NOT NULL,
	[DUPLICATE_FLAG] [char](1) NOT NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
	[BATCH_SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[PBP_ID] [varchar](3) NOT NULL,
	[ADJUSTMENT_FLAG] [char](1) NOT NULL,
	[CLAIM_CONTROL_NUM_TRIM] [varchar](40) NOT NULL
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_DDPS_RF_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SUBMITTER_ID] [varchar](6) NOT NULL,
	[SUBMITTER_FILE_ID] [varchar](10) NOT NULL,
	[TRANSMISSION_DT] [datetime] NOT NULL,
	[PROCESS_TYPE] [varchar](4) NOT NULL,
	[FILE_CREATE_DT] [datetime] NOT NULL,
	[FILE_CREATE_TIME] [varchar](8) NULL,
	[REPORT_ID] [varchar](5) NOT NULL,
	[BHD_RECORD_CNT] [int] NULL,
	[DET_RECORD_CNT] [int] NULL,
	[DET_RECORD_ACCEPT_CNT] [int] NULL,
	[DET_RECORD_INFO_CNT] [int] NULL,
	[DET_RECORD_REJECT_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [PK_CMS_DDPS_RF_SUMMARY] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SUBMITTER_ID] ASC,
	[SUBMITTER_FILE_ID] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_DDPS_SF_BATCH_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[PBP_ID] [varchar](3) NOT NULL,
	[DET_RECORD_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [PK_CMS_DDPS_SF_BATCH_SUMMARY] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SEQUENCE_NUM] ASC,
	[CONTRACT_NUM] ASC,
	[PBP_ID] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_DDPS_SF_DETAIL](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CLAIM_CONTROL_NUM] [varchar](40) NULL,
	[HICN] [varchar](20) NOT NULL,
	[CARDHOLDER_ID] [varchar](20) NOT NULL,
	[BIRTH_DT] [datetime] NULL,
	[SEX] [char](1) NOT NULL,
	[SERVICE_DT] [datetime] NOT NULL,
	[PAID_DT] [datetime] NULL,
	[NCPDP_ID] [varchar](12) NOT NULL,
	[NDC] [varchar](19) NOT NULL,
	[SVC_PROVIDER_TYPE_CD] [char](2) NOT NULL,
	[SVC_PROVIDER_ID] [varchar](15) NOT NULL,
	[FILL_NUM] [int] NOT NULL,
	[DISP_STS_CD] [char](1) NULL,
	[COMPOUND_CD] [char](1) NULL,
	[DAW_CD] [char](1) NULL,
	[DISP_QTY] [decimal](18, 6) NULL,
	[DAYS_SUPPLY] [int] NULL,
	[PRESCRIBER_TYPE_CD] [char](2) NOT NULL,
	[PRESCRIBER_ID] [varchar](15) NULL,
	[DRUG_COVERAGE_CD] [char](1) NULL,
	[ADJ_DELETE_CD] [char](1) NULL,
	[NON_STD_FORMAT_CD] [char](1) NULL,
	[PRICING_EXCEPTION_CD] [char](1) NULL,
	[CATASTROPHIC_COVERAGE_CD] [char](1) NULL,
	[ING_PAID_AMT] [decimal](18, 6) NULL,
	[DISP_FEE_AMT] [decimal](18, 6) NULL,
	[SALES_TAX_AMT] [decimal](18, 6) NULL,
	[GDCB_OOP_AMT] [decimal](18, 6) NULL,
	[GDCA_OOP_AMT] [decimal](18, 6) NULL,
	[PATIENT_PAID_AMT] [decimal](18, 6) NULL,
	[OTHER_TROOP_AMT] [decimal](18, 6) NULL,
	[LICS_AMT] [decimal](18, 6) NULL,
	[OTHER_PAYOR_REDUCTION_AMT] [decimal](18, 6) NULL,
	[PART_D_PLAN_PAID_AMT] [decimal](18, 6) NULL,
	[NONCOVERED_PLAN_PAID_AMT] [decimal](18, 6) NULL,
	[EST_REBATE_AMT] [decimal](18, 6) NULL,
	[VACCINE_ADMIN_FEE_AMT] [decimal](18, 6) NULL,
	[RX_ORIGIN_CD] [char](1) NULL,
	[CLAIM_RECEIVE_DT] [datetime] NULL,
	[CLAIM_ADJUDICATION_DT] [datetime] NULL,
	[COVERED_RX_COST_ACCUM_AMT] [decimal](18, 6) NULL,
	[OOP_ACCUM_AMT] [decimal](18, 6) NULL,
	[BRAND_GENERIC_CD] [char](1) NULL,
	[BEG_BENEFIT_PHASE_CD] [char](1) NULL,
	[END_BENEFIT_PHASE_CD] [char](1) NULL,
	[RPT_GAP_DISCOUNT_AMT] [decimal](18, 6) NULL,
	[TIER] [char](1) NULL,
	[FORMULARY_CD] [char](1) NULL,
	[GAP_DISCOUNT_OVERRIDE_CD] [char](1) NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
	[BATCH_SEQUENCE_NUM] [varchar](7) NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[PBP_ID] [varchar](3) NOT NULL
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_DDPS_SF_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SUBMITTER_ID] [varchar](6) NOT NULL,
	[SUBMITTER_FILE_ID] [varchar](10) NOT NULL,
	[TRANSMISSION_DT] [datetime] NOT NULL,
	[PROCESS_TYPE] [varchar](4) NOT NULL,
	[BHD_RECORD_CNT] [int] NULL,
	[DET_RECORD_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [PK_CMS_DDPS_SF_SUMMARY] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SUBMITTER_ID] ASC,
	[SUBMITTER_FILE_ID] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_FERAS_DETAIL](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [int] NOT NULL,
	[SEQUENCE_ERROR_CD] [varchar](3) NULL,
	[PATIENT_CONTROL_NUM] [varchar](40) NULL,
	[HICN] [varchar](25) NOT NULL,
	[HIC_ERROR_CD] [varchar](3) NULL,
	[BIRTH_DT] [datetime] NULL,
	[BIRTH_DT_ERROR_CD] [varchar](3) NULL,
	[DX_CLUSTER1_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER1_FROM_DT] [datetime] NULL,
	[DX_CLUSTER1_THRU_DT] [datetime] NULL,
	[DX_CLUSTER1_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER1_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER1_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER1_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER2_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER2_FROM_DT] [datetime] NULL,
	[DX_CLUSTER2_THRU_DT] [datetime] NULL,
	[DX_CLUSTER2_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER2_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER2_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER2_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER3_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER3_FROM_DT] [datetime] NULL,
	[DX_CLUSTER3_THRU_DT] [datetime] NULL,
	[DX_CLUSTER3_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER3_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER3_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER3_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER4_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER4_FROM_DT] [datetime] NULL,
	[DX_CLUSTER4_THRU_DT] [datetime] NULL,
	[DX_CLUSTER4_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER4_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER4_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER4_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER5_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER5_FROM_DT] [datetime] NULL,
	[DX_CLUSTER5_THRU_DT] [datetime] NULL,
	[DX_CLUSTER5_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER5_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER5_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER5_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER6_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER6_FROM_DT] [datetime] NULL,
	[DX_CLUSTER6_THRU_DT] [datetime] NULL,
	[DX_CLUSTER6_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER6_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER6_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER6_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER7_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER7_FROM_DT] [datetime] NULL,
	[DX_CLUSTER7_THRU_DT] [datetime] NULL,
	[DX_CLUSTER7_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER7_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER7_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER7_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER8_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER8_FROM_DT] [datetime] NULL,
	[DX_CLUSTER8_THRU_DT] [datetime] NULL,
	[DX_CLUSTER8_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER8_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER8_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER8_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER9_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER9_FROM_DT] [datetime] NULL,
	[DX_CLUSTER9_THRU_DT] [datetime] NULL,
	[DX_CLUSTER9_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER9_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER9_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER9_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER10_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER10_FROM_DT] [datetime] NULL,
	[DX_CLUSTER10_THRU_DT] [datetime] NULL,
	[DX_CLUSTER10_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER10_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER10_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER10_ERROR_CD2] [varchar](3) NULL,
	[CORRECTED_HICN] [varchar](25) NULL,
	[DUPLICATE_ID] [varchar](32) NOT NULL,
	[DUPLICATE_FLAG] [char](1) NOT NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [CMS_FERAS_DETAIL_PK] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SEQUENCE_NUM] ASC,
	[HICN] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_FERAS_FILE_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SUBMITTER_ID] [varchar](6) NOT NULL,
	[SUBMITTER_FILE_ID] [varchar](10) NOT NULL,
	[TRANSACTION_DT] [datetime] NOT NULL,
	[PROCESS_TYPE] [varchar](4) NOT NULL,
	[ICD_VERSION] [varchar](5) NULL,
	[CONTRACT_RECORD_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [CMS_FERAS_FILE_SUMMARY_PK] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SUBMITTER_ID] ASC,
	[SUBMITTER_FILE_ID] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_FERAS_PLAN_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [int] NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[DETAIL_RECORD_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [CMS_FERAS_PLAN_SUMMARY_PK] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SEQUENCE_NUM] ASC,
	[CONTRACT_NUM] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_RAPS_SUB_DETAIL](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [int] NOT NULL,
	[SEQUENCE_ERROR_CD] [varchar](3) NULL,
	[PATIENT_CONTROL_NUM] [varchar](40) NULL,
	[HICN] [varchar](25) NOT NULL,
	[HIC_ERROR_CD] [varchar](3) NULL,
	[BIRTH_DT] [datetime] NULL,
	[BIRTH_DT_ERROR_CD] [varchar](3) NULL,
	[DX_CLUSTER1_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER1_FROM_DT] [datetime] NULL,
	[DX_CLUSTER1_THRU_DT] [datetime] NULL,
	[DX_CLUSTER1_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER1_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER1_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER1_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER2_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER2_FROM_DT] [datetime] NULL,
	[DX_CLUSTER2_THRU_DT] [datetime] NULL,
	[DX_CLUSTER2_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER2_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER2_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER2_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER3_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER3_FROM_DT] [datetime] NULL,
	[DX_CLUSTER3_THRU_DT] [datetime] NULL,
	[DX_CLUSTER3_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER3_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER3_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER3_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER4_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER4_FROM_DT] [datetime] NULL,
	[DX_CLUSTER4_THRU_DT] [datetime] NULL,
	[DX_CLUSTER4_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER4_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER4_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER4_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER5_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER5_FROM_DT] [datetime] NULL,
	[DX_CLUSTER5_THRU_DT] [datetime] NULL,
	[DX_CLUSTER5_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER5_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER5_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER5_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER6_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER6_FROM_DT] [datetime] NULL,
	[DX_CLUSTER6_THRU_DT] [datetime] NULL,
	[DX_CLUSTER6_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER6_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER6_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER6_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER7_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER7_FROM_DT] [datetime] NULL,
	[DX_CLUSTER7_THRU_DT] [datetime] NULL,
	[DX_CLUSTER7_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER7_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER7_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER7_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER8_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER8_FROM_DT] [datetime] NULL,
	[DX_CLUSTER8_THRU_DT] [datetime] NULL,
	[DX_CLUSTER8_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER8_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER8_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER8_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER9_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER9_FROM_DT] [datetime] NULL,
	[DX_CLUSTER9_THRU_DT] [datetime] NULL,
	[DX_CLUSTER9_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER9_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER9_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER9_ERROR_CD2] [varchar](3) NULL,
	[DX_CLUSTER10_PROVIDER_TYPE_CD] [char](2) NULL,
	[DX_CLUSTER10_FROM_DT] [datetime] NULL,
	[DX_CLUSTER10_THRU_DT] [datetime] NULL,
	[DX_CLUSTER10_DELETE_IND] [char](1) NULL,
	[DX_CLUSTER10_DIAGNOSIS_CD] [varchar](7) NULL,
	[DX_CLUSTER10_ERROR_CD1] [varchar](3) NULL,
	[DX_CLUSTER10_ERROR_CD2] [varchar](3) NULL,
	[CORRECTED_HICN] [varchar](25) NULL,
	[DUPLICATE_ID] [varchar](32) NOT NULL,
	[DUPLICATE_FLAG] [char](1) NOT NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [CMS_RAPS_SUB_DETAIL_PK] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SEQUENCE_NUM] ASC,
	[HICN] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_RAPS_SUB_FILE_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SUBMITTER_ID] [varchar](6) NOT NULL,
	[SUBMITTER_FILE_ID] [varchar](10) NOT NULL,
	[TRANSACTION_DT] [datetime] NOT NULL,
	[PROCESS_TYPE] [varchar](4) NOT NULL,
	[ICD_VERSION] [varchar](5) NULL,
	[CONTRACT_RECORD_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [CMS_RAPS_SUB_FILE_SUMMARY_PK] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SUBMITTER_ID] ASC,
	[SUBMITTER_FILE_ID] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_RAPS_SUB_PLAN_SUMMARY](
	[RECORD_TYPE] [varchar](3) NOT NULL,
	[SEQUENCE_NUM] [int] NOT NULL,
	[CONTRACT_NUM] [varchar](5) NOT NULL,
	[DETAIL_RECORD_CNT] [int] NULL,
	[LOAD_DT] [datetime] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [CMS_RAPS_SUB_PLAN_SUMMARY_PK] PRIMARY KEY CLUSTERED 
(
	[RECORD_TYPE] ASC,
	[SEQUENCE_NUM] ASC,
	[CONTRACT_NUM] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CDC_SEDS_SCAT](
	[SERV_CD] [varchar](10) NOT NULL,
	[SERV_DESC] [varchar](100) NULL,
	[SERV_CLM_TYPE_CD] [varchar](10) NULL,
	[SERV_CLM_TYPE_DESC] [varchar](100) NULL,
	[SERV_CAT_CD] [varchar](10) NOT NULL,
	[SERV_CAT_DESC] [varchar](100) NULL,
	[SERV_SUBCAT_CD] [varchar](10) NOT NULL,
	[SERV_SUBCAT_DESC] [varchar](100) NULL,
	[START_DT] [datetime] NOT NULL,
	[END_DT] [datetime] NOT NULL,
	[MODIFY_DT] [datetime] NOT NULL,
	[CURRENT_IND] [char](1) NOT NULL,
	[ORIG_SERV_CAT_CD] [varchar](10) NOT NULL,
	[ORIG_SERV_CAT_DESC] [varchar](100) NULL,
	[ORIG_SERV_SUBCAT_CD] [varchar](10) NOT NULL,
	[ORIG_SERV_SUBCAT_DESC] [varchar](100) NULL,
 CONSTRAINT [PK_CDC_SEDS_SCAT] PRIMARY KEY CLUSTERED 
(
	[SERV_CD] ASC,
	[START_DT] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CAREMARK_PHARMACY_STORE](
	[PHARMACY_ID] [varchar](20) NOT NULL,
	[PHARMACY_LONG_ID] [varchar](20) NULL,
	[NCPDP_ID] [varchar](20) NULL,
	[PHARMACY_NPI] [varchar](20) NULL,
	[PHARMACY_CHAIN_ID] [varchar](20) NULL,
	[PHARMACY_CHAIN_NAME] [varchar](100) NULL,
	[PHARMACY_INTERNAL_ID] [varchar](20) NULL,
	[PHARMACY_NAME] [varchar](100) NULL,
	[PHARMACY_ADDRESS_1] [varchar](100) NULL,
	[PHARMACY_ADDRESS_2] [varchar](100) NULL,
	[PHARMACY_CITY] [varchar](50) NULL,
	[PHARMACY_STATE] [varchar](2) NULL,
	[PHARMACY_ZIP] [varchar](20) NULL,
	[PHARMACY_COUNTY] [varchar](100) NULL,
	[PHARMACY_PHONE] [varchar](20) NULL,
 CONSTRAINT [PK_CAREMARK_PHARMACY_STORE] PRIMARY KEY CLUSTERED 
(
	[PHARMACY_ID] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CAREMARK_CLAIMS_DAILY](
	[CarrierNumber] [varchar](4) NULL,
	[GroupNumber] [varchar](4) NULL,
	[PharmacyNumber] [varchar](6) NULL,
	[RecapPharmacyIndicator] [varchar](1) NULL,
	[CardHolderID] [varchar](12) NOT NULL,
	[InsuredLastName] [varchar](19) NULL,
	[InsuredFirstName] [varchar](12) NULL,
	[InsuredMiddleInitial] [varchar](1) NULL,
	[FrontEndDeductibleClaimIndicator] [varchar](1) NULL,
	[PriceSourceIndicator] [varchar](1) NULL,
	[COBIndicator] [varchar](1) NULL,
	[GeneralPurpose1] [varchar](9) NULL,
	[GeneralPurpose2] [varchar](4) NULL,
	[GeneralPurpose3] [varchar](5) NULL,
	[GeneralPurpose4] [varchar](2) NULL,
	[SpecialBenefitPlansCoverageIndicator] [varchar](1) NULL,
	[DependentCoverageCode] [varchar](3) NULL,
	[PatientAge] [int] NULL,
	[PatientBirthDate] [datetime] NULL,
	[PatientSex] [varchar](1) NULL,
	[PatientRelationship] [varchar](1) NULL,
	[RxNumber] [varchar](7) NOT NULL,
	[DateFilled] [datetime] NULL,
	[NDC] [varchar](12) NULL,
	[CompoundIndicator] [varchar](1) NULL,
	[MaintenanceDrugIndicator] [varchar](1) NULL,
	[MACReducedIndicator] [varchar](1) NULL,
	[OriginalQuantity] [int] NULL,
	[PaidQuantity] [int] NULL,
	[IngredientCostPaidAmount] [money] NULL,
	[DispensingFeePaidAmount] [money] NULL,
	[SalesTaxPaidAmount] [money] NULL,
	[CopayUsedAmount] [money] NULL,
	[StopLossCopayUsedAmount] [money] NULL,
	[FrontEndDeductibleAmount] [money] NULL,
	[AfterMaxAmount] [money] NULL,
	[PaidAmount] [money] NULL,
	[DocumentNumber] [varchar](15) NOT NULL,
	[ValidPaidDenialCode] [varchar](2) NULL,
	[ClaimType] [varchar](2) NULL,
	[PolicyNumber] [varchar](12) NULL,
	[AdjustmentDate] [datetime] NULL,
	[AdjustmentType] [int] NULL,
	[AdjustmentAmount] [money] NULL,
	[AdjustmentReason] [varchar](2) NULL,
	[DrugName] [varchar](27) NULL,
	[UniversalSystemClassificationCode] [varchar](5) NULL,
	[DrugDosageForm] [varchar](2) NULL,
	[DrugStrength] [varchar](5) NULL,
	[LegalStatus] [varchar](3) NULL,
	[DoctorNumber] [varchar](9) NULL,
	[NewRefillCode] [varchar](2) NULL,
	[BillingAccountNumber] [varchar](5) NULL,
	[AdministrativeFeeAmount] [money] NULL,
	[PerformanceFeePaidAmount] [money] NULL,
	[Filler2] [money] NULL,
	[OutdatedCardActivityIndicator] [varchar](1) NULL,
	[OriginalDaysSupply] [int] NULL,
	[PaidDaysSupply] [int] NULL,
	[GenericClass] [varchar](5) NULL,
	[GenericBrandStepTherapyIndicator] [varchar](1) NULL,
	[MultiSingleSourceIndicator] [varchar](1) NULL,
	[FormularyComplianceCode] [varchar](1) NULL,
	[DAWIndicator] [varchar](1) NULL,
	[RecapProcessDate] [datetime] NULL,
	[IngredientCostClaimedAmount] [money] NULL,
	[Filler3] [varchar](20) NULL,
	[CardHolderCopayDifferentialAmount] [money] NULL,
	[CopayCalculatedFromAmount] [money] NULL,
	[ProcessingOptionIndicator] [varchar](1) NULL,
	[ManagedAccessCode] [varchar](1) NULL,
	[ManagedAccessClaimLockinCode] [varchar](1) NULL,
	[Filler4] [varchar](14) NULL,
	[RetailPriceAmount] [money] NULL,
	[DrugUtilizationReviewCode] [varchar](1) NULL,
	[MailOrderClaimIndicator] [varchar](1) NULL,
	[ManagedInfusionCareIndicator] [varchar](1) NULL,
	[DiagnosisCode] [varchar](6) NULL,
	[NetworkID] [varchar](5) NULL,
	[MedicaidWelfareIndicator] [varchar](2) NULL,
	[Filler5] [varchar](2) NULL,
	[CopaySourceCode] [varchar](1) NULL,
	[SpecialtyRcClaimCode] [varchar](1) NULL,
	[PharmacyMedicalIndicator] [varchar](1) NULL,
	[Filler6] [varchar](4) NULL,
	[AvgWholesaleUnitPriceAmount] [money] NULL,
	[ServiceProviderIDQualifierCode] [varchar](2) NULL,
	[ServiceProviderID] [varchar](15) NULL,
	[PrescriberIDQualifierCode] [varchar](2) NULL,
	[PrescriberID] [varchar](15) NULL,
	[ExpandedRxNumber] [varchar](15) NOT NULL,
	[Filler7] [varchar](7) NULL,
	[FileName] [varchar](500) NULL,
	[CLCL_ID] [varchar](12) NULL,
 CONSTRAINT [PK_CAREMARK_CLAIMS_DAILY] PRIMARY KEY CLUSTERED 
(
	[DocumentNumber] ASC,
	[CardHolderID] ASC,
	[ExpandedRxNumber] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[BILLING_MEMBER_FACT](
	[BILLENT_KEY] [int] NOT NULL,
	[PLAN_KEY] [int] NOT NULL,
	[PROD_KEY] [int] NOT NULL,
	[SUB_KEY] [int] NOT NULL,
	[SUBSB_COV_DUE_DT_KEY] [int] NOT NULL,
	[GRP_SUBGRP_KEY] [int] NOT NULL,
	[CLASS_KEY] [int] NOT NULL,
	[SUB_CNT] [int] NULL,
	[DPNDT_CNT] [int] NULL,
	[SUBSB_SUB_PREM_AMT] [money] NULL,
	[SUBSB_DPNDT_PREM_AMT] [money] NULL,
	[CLASS_PLAN_ID] [varchar](20) NULL,
	[PROD_ID] [varchar](20) NULL,
	[PROD_CAT_CD] [varchar](10) NULL,
	[MEM_KEY] [int] NOT NULL,
	[TIER4_KEY] [int] NULL,
	[TIER_RELATIVITY_FACTOR] [decimal](10, 4) NULL,
	[TIER_RELATIVITY_SPOUSE_PROPORTION] [decimal](10, 4) NULL,
	[DEP_SPOUSE_CNT] [int] NULL,
	[DEP_CHILD_CNT] [int] NULL,
	[DEP_SPOUSE_PREM_AMT] [money] NULL,
	[DEP_CHILD_PREM_AMT] [money] NULL,
	[FINAL_PREM_AMT] [money] NULL,
	[UPDATE_SOURCE] [varchar](50) NULL
) ON [PRIMARY]
GO

CREATE TABLE [stage].[ETL_STATUS_NOTIFICATION](
	[ETL_REFRESH_STATUS_DT] [datetime] NOT NULL,
	[ETL_REFRESH_STATUS_CD] [smallint] NOT NULL,
	[ETL_REFRESH_STATUS_DESC] [varchar](100) NOT NULL,
	[ETL_REFRESH_START_DT] [datetime] NOT NULL,
	[ETL_REFRESH_EST_END_DT] [datetime] NOT NULL,
	[EMAIL_NOTIFICATION_LIST] [varchar](max) NOT NULL
) ON [PRIMARY]
GO

CREATE TABLE [stage].[MASTER_MEMBER_MATCH](
	[MATCH_MEM_SRCKEY1] [varchar](20) NOT NULL,
	[MATCH_MEM_SRCKEY2] [varchar](20) NOT NULL,
	[MASTER_MEM_ID] [varchar](20) NOT NULL,
	[MATCH_TYPE_CD] [varchar](20) NOT NULL,
	[MATCH_TYPE_DESC] [varchar](100) NOT NULL,
	[MATCH_VALID_FLAG] [char](1) NOT NULL,
	[MATCH_DATE] [datetime] NOT NULL,
 CONSTRAINT [PK_MASTER_MEMBER_MATCH] PRIMARY KEY CLUSTERED 
(
	[MATCH_MEM_SRCKEY1] ASC,
	[MATCH_MEM_SRCKEY2] ASC,
	[MATCH_TYPE_CD] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_PTDMODD_DETAIL](
	[RECORD_TYPE] [char](1) NOT NULL,
	[HICN] [varchar](12) NOT NULL,
	[LAST_NAME] [varchar](12) NULL,
	[FIRST_NAME] [varchar](7) NULL,
	[INITIAL_FLD] [char](1) NULL,
	[DATE_OF_BIRTH] [varchar](8) NULL,
	[SEX] [char](1) NULL,
	[SSN] [varchar](9) NULL,
	[AGE_FEMALE_0034] [char](1) NULL,
	[AGE_FEMALE_3544] [char](1) NULL,
	[AGE_FEMALE_4554] [char](1) NULL,
	[AGE_FEMALE_5559] [char](1) NULL,
	[AGE_FEMALE_6064] [char](1) NULL,
	[AGE_FEMALE_6569] [char](1) NULL,
	[AGE_FEMALE_7074] [char](1) NULL,
	[AGE_FEMALE_7579] [char](1) NULL,
	[AGE_FEMALE_8084] [char](1) NULL,
	[AGE_FEMALE_8589] [char](1) NULL,
	[AGE_FEMALE_9094] [char](1) NULL,
	[AGE_FEMALE_GT95] [char](1) NULL,
	[AGE_MALE_0034] [char](1) NULL,
	[AGE_MALE_3544] [char](1) NULL,
	[AGE_MALE_4554] [char](1) NULL,
	[AGE_MALE_5559] [char](1) NULL,
	[AGE_MALE_6064] [char](1) NULL,
	[AGE_MALE_6569] [char](1) NULL,
	[AGE_MALE_7074] [char](1) NULL,
	[AGE_MALE_7579] [char](1) NULL,
	[AGE_MALE_8084] [char](1) NULL,
	[AGE_MALE_8589] [char](1) NULL,
	[AGE_MALE_9094] [char](1) NULL,
	[AGE_MALE_GT95] [char](1) NULL,
	[ORIGINALLY_DISABLED_FEMALE] [char](1) NULL,
	[ORIGINALLY_DISABLED_MALE] [char](1) NULL,
	[RXHCC1] [char](1) NULL,
	[RXHCC2] [char](1) NULL,
	[RXHCC3] [char](1) NULL,
	[RXHCC5] [char](1) NULL,
	[RXHCC8] [char](1) NULL,
	[RXHCC9] [char](1) NULL,
	[RXHCC10] [char](1) NULL,
	[RXHCC11] [char](1) NULL,
	[RXHCC14] [char](1) NULL,
	[RXHCC15] [char](1) NULL,
	[RXHCC17] [char](1) NULL,
	[RXHCC18] [char](1) NULL,
	[RXHCC19] [char](1) NULL,
	[RXHCC20] [char](1) NULL,
	[RXHCC21] [char](1) NULL,
	[RXHCC23] [char](1) NULL,
	[RXHCC24] [char](1) NULL,
	[RXHCC25] [char](1) NULL,
	[RXHCC30] [char](1) NULL,
	[RXHCC31] [char](1) NULL,
	[RXHCC32] [char](1) NULL,
	[RXHCC33] [char](1) NULL,
	[RXHCC34] [char](1) NULL,
	[RXHCC37] [char](1) NULL,
	[RXHCC38] [char](1) NULL,
	[RXHCC39] [char](1) NULL,
	[RXHCC40] [char](1) NULL,
	[RXHCC41] [char](1) NULL,
	[RXHCC42] [char](1) NULL,
	[RXHCC43] [char](1) NULL,
	[RXHCC44] [char](1) NULL,
	[RXHCC45] [char](1) NULL,
	[RXHCC47] [char](1) NULL,
	[RXHCC48] [char](1) NULL,
	[RXHCC49] [char](1) NULL,
	[RXHCC50] [char](1) NULL,
	[RXHCC51] [char](1) NULL,
	[RXHCC52] [char](1) NULL,
	[RXHCC54] [char](1) NULL,
	[RXHCC55] [char](1) NULL,
	[RXHCC57] [char](1) NULL,
	[RXHCC58] [char](1) NULL,
	[RXHCC59] [char](1) NULL,
	[RXHCC60] [char](1) NULL,
	[RXHCC61] [char](1) NULL,
	[RXHCC62] [char](1) NULL,
	[RXHCC63] [char](1) NULL,
	[RXHCC65] [char](1) NULL,
	[RXHCC66] [char](1) NULL,
	[RXHCC67] [char](1) NULL,
	[RXHCC68] [char](1) NULL,
	[RXHCC71] [char](1) NULL,
	[RXHCC72] [char](1) NULL,
	[RXHCC74] [char](1) NULL,
	[RXHCC75] [char](1) NULL,
	[RXHCC76] [char](1) NULL,
	[RXHCC78] [char](1) NULL,
	[RXHCC79] [char](1) NULL,
	[RXHCC80] [char](1) NULL,
	[RXHCC81] [char](1) NULL,
	[RXHCC82] [char](1) NULL,
	[RXHCC83] [char](1) NULL,
	[RXHCC85] [char](1) NULL,
	[RXHCC86] [char](1) NULL,
	[RXHCC87] [char](1) NULL,
	[RXHCC88] [char](1) NULL,
	[RXHCC89] [char](1) NULL,
	[RXHCC91] [char](1) NULL,
	[RXHCC92] [char](1) NULL,
	[RXHCC93] [char](1) NULL,
	[RXHCC97] [char](1) NULL,
	[RXHCC98] [char](1) NULL,
	[RXHCC99] [char](1) NULL,
	[RXHCC100] [char](1) NULL,
	[RXHCC101] [char](1) NULL,
	[RXHCC102] [char](1) NULL,
	[RXHCC103] [char](1) NULL,
	[RXHCC104] [char](1) NULL,
	[RXHCC105] [char](1) NULL,
	[RXHCC106] [char](1) NULL,
	[RXHCC108] [char](1) NULL,
	[RXHCC109] [char](1) NULL,
	[RXHCC110] [char](1) NULL,
	[RXHCC111] [char](1) NULL,
	[RXHCC112] [char](1) NULL,
	[RXHCC113] [char](1) NULL,
	[RXHCC120] [char](1) NULL,
	[RXHCC121] [char](1) NULL,
	[RXHCC122] [char](1) NULL,
	[RXHCC123] [char](1) NULL,
	[RXHCC124] [char](1) NULL,
	[RXHCC125] [char](1) NULL,
	[RXHCC126] [char](1) NULL,
	[RXHCC129] [char](1) NULL,
	[RXHCC130] [char](1) NULL,
	[RXHCC132] [char](1) NULL,
	[RXHCC134] [char](1) NULL,
	[RXHCC135] [char](1) NULL,
	[RXHCC137] [char](1) NULL,
	[RXHCC138] [char](1) NULL,
	[RXHCC139] [char](1) NULL,
	[RXHCC140] [char](1) NULL,
	[RXHCC142] [char](1) NULL,
	[RXHCC144] [char](1) NULL,
	[RXHCC145] [char](1) NULL,
	[RXHCC147] [char](1) NULL,
	[RXHCC156] [char](1) NULL,
	[RXHCC157] [char](1) NULL,
	[RXHCC158] [char](1) NULL,
	[RXHCC159] [char](1) NULL,
	[RXHCC160] [char](1) NULL,
	[RXHCC165] [char](1) NULL,
	[RXHCC166] [char](1) NULL,
	[RXHCC167] [char](1) NULL,
	[RXHCC168] [char](1) NULL,
	[RXHCC186] [char](1) NULL,
	[RXHCC187] [char](1) NULL,
	[ORIGINALLY_DISABLED] [char](1) NULL,
	[NONAGED_RXHCC1] [char](1) NULL,
	[NONAGED_RXHCC58] [char](1) NULL,
	[NONAGED_RXHCC59] [char](1) NULL,
	[NONAGED_RXHCC60] [char](1) NULL,
	[NONAGED_RXHCC61] [char](1) NULL,
	[NONAGED_RXHCC62] [char](1) NULL,
	[NONAGED_RXHCC63] [char](1) NULL,
	[NONAGED_RXHCC65] [char](1) NULL,
	[NONAGED_RXHCC75] [char](1) NULL,
	[NONAGED_RXHCC78] [char](1) NULL,
	[NONAGED_RXHCC79] [char](1) NULL,
	[NONAGED_RXHCC80] [char](1) NULL,
	[DD_RXHCC65] [char](1) NULL,
	[DD_RXHCC66] [char](1) NULL,
	[DD_RXHCC108] [char](1) NULL,
	[CMS_VERSION] [smallint] NOT NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [CMS_PTDMODD_DETAIL_PK] PRIMARY KEY CLUSTERED 
(
	[HICN] ASC,
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMS_PTDMODD_SUMMARY](
	[CONTRACT_NUM] [varchar](5) NULL,
	[RUN_DT] [datetime] NULL,
	[PAYMENT_YRMO] [varchar](6) NULL,
	[RECORD_COUNT] [int] NULL,
	[CMS_FILE_NAME] [varchar](256) NOT NULL,
 CONSTRAINT [CMS_PTDMODD_SUMMARY_PK] PRIMARY KEY CLUSTERED 
(
	[CMS_FILE_NAME] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMC_MEPE_PRCS_ELIG](
	[MEME_CK] [int] NOT NULL,
	[CSPD_CAT] [char](1) NOT NULL,
	[MEPE_EFF_DT] [datetime] NOT NULL,
	[MEPE_TERM_DT] [datetime] NOT NULL,
	[MEPE_CREATE_DTM] [datetime] NOT NULL,
	[CSCS_ID] [char](4) NOT NULL,
	[GRGR_CK] [int] NOT NULL,
	[SGSG_CK] [int] NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[MEPE_ELIG_IND] [char](1) NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[MEPE_MCTR_RSN] [char](4) NOT NULL,
	[MEPE_SYS_INEL_CD] [char](4) NOT NULL,
	[MEPE_FI] [char](1) NOT NULL,
	[MEPE_ELIG_OVR_IND] [char](1) NOT NULL,
	[MEPE_HAS_MEDX_IND] [char](1) NOT NULL,
	[MEPE_HAS_WARN_CD] [char](1) NOT NULL,
	[MEPE_PRCS_STS] [char](2) NOT NULL,
	[MEPE_SOURCE] [char](1) NOT NULL,
	[MEPE_PLAN_ENTRY_DT] [datetime] NOT NULL,
	[MEPE_LOCK_TOKEN] [smallint] NOT NULL,
	[HPXR_LOAD_DT] [datetime] NOT NULL,
	[HPXR_MODIFY_DT] [datetime] NOT NULL,
	[FACETS_DELETE_IND] [char](1) NOT NULL,
	[FACETS_DELETE_DT] [datetime] NULL,
 CONSTRAINT [PK_CMC_MEPE_PRCS_ELIG] PRIMARY KEY CLUSTERED 
(
	[MEME_CK] ASC,
	[CSPD_CAT] ASC,
	[MEPE_EFF_DT] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 80) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN](
	[F_BLEI_CK] [int] NULL,
	[F_BLBL_DUE_DT] [datetime] NULL,
	[F_CSPI_ID] [char](8) NULL,
	[F_PDPD_ID] [char](8) NULL,
	[F_PDBL_ID] [char](4) NULL,
	[F_BLSB_COV_DUE_DT] [datetime] NULL,
	[F_BLSB_COV_FROM_DT] [datetime] NULL,
	[F_BLSB_PREM_TYPE] [char](1) NULL,
	[F_SBSB_CK] [int] NULL,
	[F_MEME_CK] [int] NULL,
	[F_BLSB_CREATE_DTM] [datetime] NULL,
	[F_BLSB_COV_THRU_DT] [datetime] NULL,
	[F_BLEI_BILL_LEVEL] [char](1) NULL,
	[F_SGSG_CK] [int] NULL,
	[F_BLSB_DISP_CD] [char](1) NULL,
	[F_BLSB_RESOLVE_IND] [char](1) NULL,
	[F_BLSB_INVOICE_DTM] [datetime] NULL,
	[F_BLSB_PREM_IND] [char](1) NULL,
	[F_BLSB_MODE] [smallint] NULL,
	[F_BLSB_LVS_SB] [smallint] NULL,
	[F_BLSB_LVS_DEP] [smallint] NULL,
	[F_BLSB_VOL] [money] NULL,
	[F_BLSB_PREM_SB] [money] NULL,
	[F_BLSB_PREM_DEP] [money] NULL,
	[F_BLSB_LOAD_AMT_SB] [money] NULL,
	[F_BLSB_LOAD_AMT_DEP] [money] NULL,
	[F_BLSB_CONV_PREM_SB] [money] NULL,
	[F_BLSB_CONV_PREM_DEP] [money] NULL,
	[F_BLSB_ANNL_PREM_SB] [money] NULL,
	[F_BLSB_ANNL_PREM_DEP] [money] NULL,
	[F_BLSB_LIAB_LMT_SB] [money] NULL,
	[F_BLSB_LIAB_LMT_DEP] [money] NULL
) ON [PRIMARY]
SET ANSI_PADDING ON
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_COL_STRUCT] [char](1) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_COUNT_1] [smallint] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_COUNT_2] [smallint] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_COUNT_3] [smallint] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_COUNT_4] [smallint] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_COUNT_5] [smallint] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_COUNT_6] [smallint] NULL
SET ANSI_PADDING OFF
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_BONW_ROW_IND] [char](1) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_MCRE_CRCR_ID] [char](9) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_CSCS_ID] [char](4) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_FI] [char](1) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_RT_ST] [char](2) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_RT_CNTY] [char](3) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_RT_AREA] [char](8) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_RT_SIC] [char](8) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_PDBL_TYPE] [char](1) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_MR_ENTL_CD] [char](1) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_PDPD_CAP_POP_LVL] [char](1) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_PDBC_PFX] [char](4) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [F_BLSB_LOCK_TOKEN] [smallint] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_BLEI_CK] [int] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_BLBL_DUE_DT] [datetime] NULL
SET ANSI_PADDING ON
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_CSPI_ID] [char](8) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_PDPD_ID] [char](8) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_PDBL_ID] [char](4) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_BLSB_COV_DUE_DT] [datetime] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_BLSB_COV_FROM_DT] [datetime] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_BLSB_PREM_TYPE] [char](1) NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_SBSB_CK] [int] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_MEME_CK] [int] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [H_BLSB_CREATE_DTM] [datetime] NULL
ALTER TABLE [stage].[ZZ_BLSB_INSERT_ORPHAN] ADD [INSERT_ORPHAN] [varchar](7) NOT NULL
GO

CREATE TABLE [stage].[ZZ_MEPE_ACTION](
	[F_MEME_CK] [int] NULL,
	[F_CSPD_CAT] [char](1) NULL,
	[F_MEPE_EFF_DT] [datetime] NULL,
	[F_MEPE_TERM_DT] [datetime] NULL,
	[F_MEPE_CREATE_DTM] [datetime] NULL,
	[F_CSCS_ID] [char](4) NULL,
	[F_GRGR_CK] [int] NULL,
	[F_SGSG_CK] [int] NULL,
	[F_CSPI_ID] [char](8) NULL,
	[F_PDPD_ID] [char](8) NULL,
	[F_MEPE_ELIG_IND] [char](1) NULL,
	[F_EXCD_ID] [char](3) NULL,
	[F_MEPE_MCTR_RSN] [char](4) NULL,
	[F_MEPE_SYS_INEL_CD] [char](4) NULL,
	[F_MEPE_FI] [char](1) NULL,
	[F_MEPE_ELIG_OVR_IND] [char](1) NULL,
	[F_MEPE_HAS_MEDX_IND] [char](1) NULL,
	[F_MEPE_HAS_WARN_CD] [char](1) NULL,
	[F_MEPE_PRCS_STS] [char](2) NULL,
	[F_MEPE_SOURCE] [char](1) NULL,
	[F_MEPE_PLAN_ENTRY_DT] [datetime] NULL,
	[F_MEPE_LOCK_TOKEN] [smallint] NULL,
	[H_MEME_CK] [int] NULL,
	[H_CSPD_CAT] [char](1) NULL,
	[H_MEPE_EFF_DT] [datetime] NULL,
	[H_MEPE_CREATE_DTM] [datetime] NULL,
	[H_ACTION_CD] [varchar](7) NOT NULL,
	[H_ACTION_DT] [datetime] NOT NULL
) ON [PRIMARY]
GO

--IF OBJECT_ID('stage.NUVIEW') IS NOT NULL Drop Table stage.NUVIEW;
--GO
CREATE TABLE stage.NUVIEW
(
    EmployeeID              varchar(10) NOT NULL,
    EmployeeLastName         varchar(50),
    EmployeeFirstName        varchar(50),
    EmployeeMiddleInitial            varchar(50),
    EmployeeNickname         varchar(50),
    PSAStatus        varchar(50),
    HireDate           datetime,
    DepartmentCode              varchar(20),
    DepartmentName          varchar(100),
    DepartmentDesc          varchar(200),
    UnitCode              varchar(20),
    UnitName          varchar(100),
    DivisionCode              varchar(50),
    DivisionName          varchar(100),
    JobCode              varchar(50),
    JobTitle         varchar(100),
    JobEffectiveDate         datetime,
    CompanyCode              varchar(20),
    CompanyName          varchar(100),
    LocationCode              varchar(50),
    LocationName          varchar(100),
    Supervisor              varchar(20),
    SupervisorName          varchar(100),
    Extension        varchar(20),
    EmailWork        varchar(200),
    NetworkLogin  varchar(20),
    EmailName     varchar(50),
    CellPhone        varchar(20),
    WorkPhone        varchar(20),
    WorkStatus           varchar(50),
    OriginalHireDate datetime,
    ExemptionStatus  varchar(20),
    WorkHours           varchar(20),
    EmployeeSec              varchar(20),
    EmployeeRole           varchar(20),
    EmployeeGender           varchar(20),
    --USER_KEY integer NOT NULL,
    CONSTRAINT [NUVIEW_PK] PRIMARY KEY CLUSTERED 
	(
		EmployeeID ASC
	)
)
GO


--IF OBJECT_ID('stage.CMS_HCCMODD_DETAIL_A') IS NOT NULL
--DROP TABLE stage.CMS_HCCMODD_DETAIL_A
--GO

CREATE TABLE stage.CMS_HCCMODD_DETAIL_A
(
    RECORD_TYPE   char(1) NOT NULL,
    HICN          varchar(12) NOT NULL,
    LAST_NAME     varchar(12),
    FIRST_NAME    varchar(7),
    INITIAL_FLD   char(1),
    DATE_OF_BIRTH varchar(8),
    SEX           char(1),
    SSN           varchar(9),
    AGE_FEMALE_0034 char(1),
    AGE_FEMALE_3544 char(1),
    AGE_FEMALE_4554 char(1),
    AGE_FEMALE_5559 char(1),
    AGE_FEMALE_6064 char(1),
    AGE_FEMALE_6569 char(1),
    AGE_FEMALE_7074 char(1),
    AGE_FEMALE_7579 char(1),
    AGE_FEMALE_8084 char(1),
    AGE_FEMALE_8589 char(1),
    AGE_FEMALE_9094 char(1),
    AGE_FEMALE_GT95 char(1),
    AGE_MALE_0034 char(1),
    AGE_MALE_3544 char(1),
    AGE_MALE_4554 char(1),
    AGE_MALE_5559 char(1),
    AGE_MALE_6064 char(1),
    AGE_MALE_6569 char(1),
    AGE_MALE_7074 char(1),
    AGE_MALE_7579 char(1),
    AGE_MALE_8084 char(1),
    AGE_MALE_8589 char(1),
    AGE_MALE_9094 char(1),
    AGE_MALE_GT95 char(1),
	MEDICAID_FEMALE_DISABLED char(1),
	MEDICAID_FEMALE_AGED char(1),
	MEDICAID_MALE_DISABLED char(1),
	MEDICAID_MALE_AGED char(1),
	ORIGINALLY_DISABLED_FEMALE char(1),
	ORIGINALLY_DISABLED_MALE char(1),
    HCC1          char(1),
    HCC2          char(1),
    HCC5          char(1),
    HCC7          char(1),
    HCC8          char(1),
    HCC9          char(1),
    HCC10         char(1),
    HCC15         char(1),
    HCC16         char(1),
    HCC17         char(1),
    HCC18         char(1),
    HCC19         char(1),
    HCC21         char(1),
    HCC25         char(1),
    HCC26         char(1),
    HCC27         char(1),
    HCC31         char(1),
    HCC32         char(1),
    HCC33         char(1),
    HCC37         char(1),
    HCC38         char(1),
    HCC44         char(1),
    HCC45         char(1),
    HCC51         char(1),
    HCC52         char(1),
    HCC54         char(1),
    HCC55         char(1),
    HCC67         char(1),
    HCC68         char(1),
    HCC69         char(1),
    HCC70         char(1),
    HCC71         char(1),
    HCC72         char(1),
    HCC73         char(1),
    HCC74         char(1),
    HCC75         char(1),
    HCC77         char(1),
    HCC78         char(1),
    HCC79         char(1),
    HCC80         char(1),
    HCC81         char(1),
    HCC82         char(1),
    HCC83         char(1),
    HCC92         char(1),
    HCC95         char(1),
    HCC96         char(1),
    HCC100        char(1),
    HCC101        char(1),
    HCC104        char(1),
    HCC105        char(1),
    HCC107        char(1),
    HCC108        char(1),
    HCC111        char(1),
    HCC112        char(1),
    HCC119        char(1),
    HCC130        char(1),
    HCC131        char(1),
    HCC132        char(1),
    HCC148        char(1),
    HCC149        char(1),
    HCC150        char(1),
    HCC154        char(1),
    HCC155        char(1),
    HCC157        char(1),
    HCC158        char(1),
    HCC161        char(1),
    HCC164        char(1),
    HCC174        char(1),
    HCC176        char(1),
    HCC177        char(1),
    DD_HCC5        char(1),
    DD_HCC44        char(1),
    DD_HCC51        char(1),
    DD_HCC52        char(1),
    DD_HCC107        char(1),
    DI_INT1        char(1),
    DI_INT2        char(1),
    DI_INT3        char(1),
    DI_INT4        char(1),
    DI_INT5        char(1),
    DI_INT6        char(1),
    CMS_FILE_NAME varchar(256) NOT NULL,
    CONSTRAINT CMS_HCCMODD_DETAIL_A_PK PRIMARY KEY (HICN ASC, CMS_FILE_NAME ASC)
)
GO


--IF OBJECT_ID('stage.CMS_HCCMODD_DETAIL_B') IS NOT NULL
--DROP TABLE stage.CMS_HCCMODD_DETAIL_B
--GO

CREATE TABLE stage.CMS_HCCMODD_DETAIL_B
(
    RECORD_TYPE   char(1) NOT NULL,
    HICN          varchar(12) NOT NULL,
    LAST_NAME     varchar(12),
    FIRST_NAME    varchar(7),
    INITIAL_FLD   char(1),
    DATE_OF_BIRTH varchar(8),
    SEX           char(1),
    SSN           varchar(9),
    RAS_ESRD_IND  char(1),
    AGE_FEMALE_0034 char(1),
    AGE_FEMALE_3544 char(1),
    AGE_FEMALE_4554 char(1),
    AGE_FEMALE_5559 char(1),
    AGE_FEMALE_6064 char(1),
    AGE_FEMALE_6569 char(1),
    AGE_FEMALE_7074 char(1),
    AGE_FEMALE_7579 char(1),
    AGE_FEMALE_8084 char(1),
    AGE_FEMALE_8589 char(1),
    AGE_FEMALE_9094 char(1),
    AGE_FEMALE_GT95 char(1),
    AGE_MALE_0034 char(1),
    AGE_MALE_3544 char(1),
    AGE_MALE_4554 char(1),
    AGE_MALE_5559 char(1),
    AGE_MALE_6064 char(1),
    AGE_MALE_6569 char(1),
    AGE_MALE_7074 char(1),
    AGE_MALE_7579 char(1),
    AGE_MALE_8084 char(1),
    AGE_MALE_8589 char(1),
    AGE_MALE_9094 char(1),
    AGE_MALE_GT95 char(1),
	MEDICAID_FEMALE_DISABLED char(1),
	MEDICAID_FEMALE_AGED char(1),
	MEDICAID_MALE_DISABLED char(1),
	MEDICAID_MALE_AGED char(1),
	ORIGINALLY_DISABLED_FEMALE char(1),
	ORIGINALLY_DISABLED_MALE char(1),
    HCC001          char(1),
    HCC002          char(1),
    HCC006          char(1),
    HCC009          char(1),
    HCC010          char(1),
    HCC011          char(1),
    HCC012         char(1),
    HCC017         char(1),
    HCC018         char(1),
    HCC019         char(1),
    HCC021         char(1),
    HCC023         char(1),
    HCC027         char(1),
    HCC028         char(1),
    HCC029         char(1),
    HCC033         char(1),
    HCC034         char(1),
    HCC035         char(1),
    HCC039         char(1),
    HCC040         char(1),
    HCC046         char(1),
    HCC047         char(1),
    HCC048         char(1),
    HCC051         char(1),
    HCC052         char(1),
    HCC054         char(1),
    HCC055         char(1),
    HCC057         char(1),
    HCC058         char(1),
    HCC070         char(1),
    HCC071         char(1),
    HCC072         char(1),
    HCC073         char(1),
    HCC074         char(1),
    HCC075         char(1),
    HCC076         char(1),
    HCC077         char(1),
    HCC078         char(1),
    HCC079         char(1),
    HCC080         char(1),
    HCC082         char(1),
    HCC083         char(1),
    HCC084         char(1),
    HCC085         char(1),
    HCC086        char(1),
    HCC087        char(1),
    HCC088        char(1),
    HCC096        char(1),
    HCC099        char(1),
    HCC100        char(1),
    HCC103        char(1),
    HCC104        char(1),
    HCC106        char(1),
    HCC107        char(1),
    HCC108        char(1),
    HCC110        char(1),
    HCC111        char(1),
    HCC112        char(1),
    HCC114        char(1),
    HCC115        char(1),
    HCC122        char(1),
    HCC124        char(1),
    HCC134        char(1),
    HCC135        char(1),
    HCC136        char(1),
    HCC137        char(1),
    HCC138        char(1),
    HCC139        char(1),
    HCC140        char(1),
    HCC141        char(1),
    HCC157        char(1),
    HCC158        char(1),
    HCC159        char(1),
    HCC160        char(1),
    HCC161        char(1),
    HCC162        char(1),
    HCC166        char(1),
    HCC167        char(1),
    HCC169        char(1),
    HCC170        char(1),
    HCC173        char(1),
    HCC176        char(1),
    HCC186        char(1),
    HCC188        char(1),
    HCC189        char(1),
    DD_HCC006        char(1),
    DD_HCC034        char(1),
    DD_HCC039        char(1),
    DD_HCC046        char(1),
    DD_HCC054        char(1),
    DD_HCC055        char(1),
    DD_HCC077        char(1),
    DD_HCC085        char(1),
    DD_HCC110        char(1),
    DD_HCC161        char(1),
    DD_HCC176        char(1),
    DI_INT1        char(1),
    DI_INT2        char(1),
    DI_INT3        char(1),
    DI_INT4        char(1),
    DI_INT5        char(1),
    DI_INT6        char(1),
    DI_INT7        char(1),
    DI_INT8        char(1),
    DI_INT9        char(1),
    DI_INT10        char(1),
    DI_INT11        char(1),
    DI_INT12        char(1),
    DI_INT13        char(1),
    DI_INT14        char(1),
    DI_INT15        char(1),
    DI_INT16        char(1),
    AI_MCAID        char(1),
    AI_ORIG_DISABLED    char(1),
    CMS_FILE_NAME varchar(256) NOT NULL,
    CONSTRAINT CMS_HCCMODD_DETAIL_B_PK PRIMARY KEY (HICN ASC, CMS_FILE_NAME ASC)
)


-- CMS MARXCOB Stage Tables (DTL/PRM/SUP)

--IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_MARXCOB_DTL]') AND type in (N'U'))
--DROP TABLE [stage].[CMS_MARXCOB_DTL]
--GO

CREATE TABLE stage.CMS_MARXCOB_DTL
(
	RECORD_TYPE VARCHAR(3) NOT NULL,
	HICN VARCHAR(12) NOT NULL,
	SSN VARCHAR(9) NULL,
	DATE_OF_BIRTH VARCHAR(8) NULL,
	SEX VARCHAR(1) NULL,
	CONTRACT_NUM VARCHAR(5) NOT NULL,
	PLAN_BENEFIT_PKG VARCHAR(3) NULL,
	ACTION_TYPE VARCHAR(1) NULL,
	LOAD_DT DATETIME NOT NULL,
	CMS_FILE_RUN_DT DATETIME NOT NULL,
	CMS_FILE_NAME VARCHAR(256) NOT NULL
)
GO

--IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_MARXCOB_PRM]') AND type in (N'U'))
--DROP TABLE [stage].[CMS_MARXCOB_PRM]
--GO

CREATE TABLE stage.CMS_MARXCOB_PRM
(
	RECORD_TYPE VARCHAR(3) NOT NULL,
	HICN VARCHAR(12) NOT NULL,
	SSN VARCHAR(9) NULL,
	DATE_OF_BIRTH VARCHAR(8) NULL,
	SEX VARCHAR(1) NULL,
	RX_ID_NUM VARCHAR(20) NULL,
	RX_GROUP_NUM VARCHAR(15) NULL,
	RX_BIN_NUM VARCHAR(6) NULL,
	RX_PCN_NUM VARCHAR(10) NULL,
	RX_PLAN_TOLLFREE_NUM VARCHAR(18) NULL,
	SEQ_NUM VARCHAR(3) NULL,
	COB_SOURCE_CD VARCHAR(5) NULL,
	MSP_REASON_CD VARCHAR(1) NULL,
	COVERAGE_CD VARCHAR(1) NULL,
	INS_NAME VARCHAR(32) NULL,
	INS_ADDR1 VARCHAR(32) NULL,
	INS_ADDR2 VARCHAR(32) NULL,
	INS_CITY VARCHAR(15) NULL,
	INS_STATE VARCHAR(2) NULL,
	INS_ZIP VARCHAR(9) NULL,
	INS_TIN VARCHAR(10) NULL,
	IND_POLICY_NUM VARCHAR(17) NULL,
	GROUP_POLICY_NUM VARCHAR(20) NULL,
	EFF_DT VARCHAR(8) NULL,
	TERM_DT VARCHAR(8) NULL,
	RELATIONSHIP_CD VARCHAR(2) NULL,
	PAYER_ID VARCHAR(10) NULL,
	PERSON_CD VARCHAR(3) NULL,
	PAYER_ORDER VARCHAR(3) NULL,
	POLICY_HOLDER_FIRSTNAME VARCHAR(9) NULL,
	POLICY_HOLDER_LASTNAME VARCHAR(16) NULL,
	POLICY_HOLDER_SSN VARCHAR(12) NULL,
	EMP_INFO_CD VARCHAR(1) NULL,
	EMP_NAME VARCHAR(32) NULL,
	EMP_ADDR1 VARCHAR(32) NULL,
	EMP_ADDR2 VARCHAR(32) NULL,
	EMP_CITY VARCHAR(15) NULL,
	EMP_STATE VARCHAR(2) NULL,
	EMP_ZIP VARCHAR(9) NULL,
	FILLER1 VARCHAR(20) NULL,
	EMP_TIN VARCHAR(10) NULL,
	FILLER2 VARCHAR(20) NULL,
	CLAIM_DX_CD1 VARCHAR(10) NULL,
	CLAIM_DX_CD2 VARCHAR(10) NULL,
	CLAIM_DX_CD3 VARCHAR(10) NULL,
	CLAIM_DX_CD4 VARCHAR(10) NULL,
	CLAIM_DX_CD5 VARCHAR(10) NULL,
	ATT_NAME VARCHAR(32) NULL,
	ATT_ADDR1 VARCHAR(32) NULL,
	ATT_ADDR2 VARCHAR(32) NULL,
	ATT_CITY VARCHAR(15) NULL,
	ATT_STATE VARCHAR(2) NULL,
	ATT_ZIP VARCHAR(9) NULL,
	LEAD_CONTRACTOR VARCHAR(9) NULL,
	CLASS_ACTION_TYPE VARCHAR(2) NULL,
	ADMIN_NAME VARCHAR(32) NULL,
	ADMIN_ADDR1 VARCHAR(32) NULL,
	ADMIN_ADDR2 VARCHAR(32) NULL,
	ADMIN_CITY VARCHAR(15) NULL,
	ADMIN_STATE VARCHAR(2) NULL,
	ADMIN_ZIP VARCHAR(9) NULL,
	WCSA_AMT VARCHAR(11) NULL,
	WCSA_IND VARCHAR(2) NULL,
	WCMSA_SETTLEMENT_DT VARCHAR(8) NULL,
	ADMIN_PHONE VARCHAR(18) NULL,
	TOTAL_RX_SETTLEMENT_AMT VARCHAR(12) NULL,
	WCMSA_SETTLEMENT_RX_IND VARCHAR(1) NULL,
	LOAD_DT DATETIME NOT NULL,
	CMS_FILE_RUN_DT DATETIME NOT NULL,
	CMS_FILE_NAME VARCHAR(256) NOT NULL
)
GO

--IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[stage].[CMS_MARXCOB_SUP]') AND type in (N'U'))
--DROP TABLE [stage].[CMS_MARXCOB_SUP]
--GO

CREATE TABLE stage.CMS_MARXCOB_SUP
(
	RECORD_TYPE VARCHAR(3) NOT NULL,
	HICN VARCHAR(12) NOT NULL,
	SSN VARCHAR(9) NULL,
	DATE_OF_BIRTH VARCHAR(8) NULL,
	SEX VARCHAR(1) NULL,
	RX_ID_NUM VARCHAR(20) NULL,
	RX_GROUP_NUM VARCHAR(15) NULL,
	RX_BIN_NUM VARCHAR(6) NULL,
	RX_PCN_NUM VARCHAR(10) NULL,
	RX_PLAN_TOLLFREE_NUM VARCHAR(18) NULL,
	SEQ_NUM VARCHAR(3) NULL,
	COB_SOURCE_CD VARCHAR(5) NULL,
	SUP_TYPE_CD VARCHAR(1) NULL,
	COVERAGE_CD VARCHAR(1) NULL,
	INS_NAME VARCHAR(32) NULL,
	INS_ADDR1 VARCHAR(32) NULL,
	INS_ADDR2 VARCHAR(32) NULL,
	INS_CITY VARCHAR(15) NULL,
	INS_STATE VARCHAR(2) NULL,
	INS_ZIP VARCHAR(9) NULL,
	FILLER1 VARCHAR(10) NULL,
	IND_POLICY_NUM VARCHAR(17) NULL,
	GROUP_POLICY_NUM VARCHAR(20) NULL,
	EFF_DT VARCHAR(8) NULL,
	TERM_DT VARCHAR(8) NULL,
	RELATIONSHIP_CD VARCHAR(2) NULL,
	PAYER_ID VARCHAR(10) NULL,
	PERSON_CD VARCHAR(3) NULL,
	PAYER_ORDER VARCHAR(3) NULL,
	LOAD_DT DATETIME NOT NULL,
	CMS_FILE_RUN_DT DATETIME NOT NULL,
	CMS_FILE_NAME VARCHAR(256) NOT NULL
)
GO


--IF OBJECT_ID('stage.CMS_MMR') IS NOT NULL DROP TABLE stage.CMS_MMR
--IF OBJECT_ID('stage.CMS_HCCMODD') IS NOT NULL DROP TABLE stage.CMS_HCCMODD
--IF OBJECT_ID('stage.CMS_HCCMODD_SUMMARY') IS NOT NULL DROP TABLE stage.CMS_HCCMODD_SUMMARY

CREATE TABLE stage.CMS_MMR
(
    MCO_CONTRACT_NUMBER              varchar(5),
    RUN_DATE                         varchar(8),
    PAYMENT_DATE                     varchar(6),
    HIC                              varchar(12),
    SURNAME                          varchar(7),
    FIRST_INITIAL                    char(1),
    SEX                              char(1),
    DATE_OF_BIRTH                    varchar(8),
    AGE_GROUP                        varchar(4),
    STATE_COUNTY_CODE                varchar(5),
    OUT_OF_AREA_IND                  char(1),
    PART_A_ENTITLEMENT               char(1),
    PART_B_ENTITLEMENT               char(1),
    HOSPICE                          char(1),
    ESRD                             char(1),
    AGED_DISABLED_MSP                char(1),
    INSTITUTIONAL                    char(1),
    NHC                              char(1),
    NEW_MEDICARE_STATUS_FLAG         char(1),
    LTI_FLAG                         char(1),
    MEDICAID_IND                     char(1),
    PIP_DCG                          varchar(2),
    DEFAULT_RISK_FACTOR_CODE         char(1),
    RISK_ADJ_FACTOR_A                varchar(7),
    RISK_ADJ_FACTOR_B                varchar(7),
    NUM_PAY_ADJ_MNTHS_A              varchar(2),
    NUM_PAY_ADJ_MNTHS_B              varchar(2),
    ADJ_REASON_CODE                  varchar(2),
    PAY_ADJ_MSA_START_DATE           varchar(8),
    PAY_ADJ_MSA_END_DATE             varchar(8),
    DEMO_PAY_ADJ_RATE_A              varchar(9),
    DEMO_PAY_ADJ_RATE_B              varchar(9),
    RISK_ADJUSTER_RATE_A             varchar(9),
    RISK_ADJUSTER_RATE_B             varchar(9),
    LIS_PREM_SUBSIDY                 varchar(8),
    ESRD_MSP_FLAG                    char(1),
    MSA_PART_A_DEP_AMT               varchar(8),
    MSA_PART_B_DEP_AMT               varchar(8),
    MSA_DEP_MONTHS                   varchar(2),
    CURR_MEDICAID_STATUS             char(1),
    RAAG                             varchar(4),
    PRDIB                            varchar(7),
    DE_MINIMUS                       char(1),
    DUAL_PART_D_ENROLL_STS_FLAG      char(1),
    PLAN_BENEFIT_PACKAGE_ID          varchar(3),
    RACE_CODE                        char(1),
    RA_FACTOR_TYPE_CODE              varchar(2),
    FRAILTY_IND                      char(1),
    OREC                             char(1),
    LAG_IND                          char(1),
    SEGMENT_ID                       varchar(3),
    ENROLLMENT_SOURCE                char(1),
    EGHP_FLAG                        char(1),
    PART_C_BASIC_PREM_PART_A_AMT     varchar(8),
    PART_C_BASIC_PREM_PART_B_AMT     varchar(8),
    REBATE_PART_A                    varchar(8),
    REBATE_PART_B                    varchar(8),
    REBATE_OTHER_PART_A              varchar(8),
    REBATE_OTHER_PART_B              varchar(8),
    REBATE_PART_B_PART_A_AMT         varchar(8),
    REBATE_PART_B_PART_B_AMT         varchar(8),
    REBATE_PART_D_PART_A_AMT         varchar(8),
    REBATE_PART_D_PART_B_AMT         varchar(8),
    TOTAL_PART_A_MA_PAYMENT          varchar(10),
    TOTAL_PART_B_MA_PAYMENT          varchar(10),
    TOTAL_MA_PAYMENT_AMT             varchar(11),
    PART_D_RA_FACTOR                 varchar(7),
    PART_D_LOW_INCOME_IND            char(1),
    PART_D_LOW_INCOME_MULTIPLIER     varchar(7),
    PART_D_LONG_TERM_INST_IND        char(1),
    PART_D_LONG_TERM_INST_MULTIPLIER varchar(7),
    REBATE_PART_D_BASIC_PREM_REDUCT  varchar(8),
    PART_D_BASIC_PREM_AMT            varchar(8),
    PART_D_DIRECT_SUBSIDY_PAY_AMT    varchar(10),
    REINSURANCE_SUBSIDY_AMT          varchar(10),
    LOW_INCOME_COST_SHARE_AMT        varchar(10),
    TOTAL_PART_D_PAYMENT             varchar(11),
    PART_D_PAY_ADJ_MONTHS            varchar(2),
    PACE_PREM_ADD_ON                 varchar(10),
    PACE_COST_SHARING_ADD_ON         varchar(10),
    PART_C_FRAILTY_SCORE_FACTOR      varchar(7),
    MSP_FACTOR                       varchar(7),
    PART_A_MSP_RED_ADJ_AMT           varchar(10),
    PART_B_MSP_RED_ADJ_AMT           varchar(10),
    MEDICAID_DUAL_STATUS_CODE        varchar(2),
    PART_D_COVERAGE_GAP_DISC_AMT     varchar(8),
    PART_D_RA_FACTOR_TYPE            varchar(2),
    PART_D_DEFAULT_RISK_FACTOR_CODE  char(1),
    PART_A_MONTHLY_PAYMENT_RATE		 varchar(9),
    PART_B_MONTHLY_PAYMENT_RATE		 varchar(9),
    PART_D_MONTHLY_PAYMENT_RATE		 varchar(9),
    CLEANUP_ID						 varchar(10),
    CMS_FILE_NAME					 varchar(256)
)
GO

CREATE TABLE stage.CMS_HCCMODD
(
    RECORD_TYPE   char(1) NOT NULL,
    HICN          varchar(12) NOT NULL,
    LAST_NAME     varchar(12),
    FIRST_NAME    varchar(7),
    INITIAL_FLD   char(1),
    DATE_OF_BIRTH varchar(8),
    SEX           char(1),
    SSN           varchar(9),
    --PLACE_HOLDER  varchar(30),
    AGE_FEMALE_0034 char(1),
    AGE_FEMALE_3544 char(1),
    AGE_FEMALE_4554 char(1),
    AGE_FEMALE_5559 char(1),
    AGE_FEMALE_6064 char(1),
    AGE_FEMALE_6569 char(1),
    AGE_FEMALE_7074 char(1),
    AGE_FEMALE_7579 char(1),
    AGE_FEMALE_8084 char(1),
    AGE_FEMALE_8589 char(1),
    AGE_FEMALE_9094 char(1),
    AGE_FEMALE_GT95 char(1),
    AGE_MALE_0034 char(1),
    AGE_MALE_3544 char(1),
    AGE_MALE_4554 char(1),
    AGE_MALE_5559 char(1),
    AGE_MALE_6064 char(1),
    AGE_MALE_6569 char(1),
    AGE_MALE_7074 char(1),
    AGE_MALE_7579 char(1),
    AGE_MALE_8084 char(1),
    AGE_MALE_8589 char(1),
    AGE_MALE_9094 char(1),
    AGE_MALE_GT95 char(1),
	MEDICAID_FEMALE_DISABLED char(1),
	MEDICAID_FEMALE_AGED char(1),
	MEDICAID_MALE_DISABLED char(1),
	MEDICAID_MALE_AGED char(1),
	ORIGINALLY_DISABLED_FEMALE char(1),
	ORIGINALLY_DISABLED_MALE char(1),
    HCC1          char(1),
    HCC2          char(1),
    HCC5          char(1),
    HCC7          char(1),
    HCC8          char(1),
    HCC9          char(1),
    HCC10         char(1),
    HCC15         char(1),
    HCC16         char(1),
    HCC17         char(1),
    HCC18         char(1),
    HCC19         char(1),
    HCC21         char(1),
    HCC25         char(1),
    HCC26         char(1),
    HCC27         char(1),
    HCC31         char(1),
    HCC32         char(1),
    HCC33         char(1),
    HCC37         char(1),
    HCC38         char(1),
    HCC44         char(1),
    HCC45         char(1),
    HCC51         char(1),
    HCC52         char(1),
    HCC54         char(1),
    HCC55         char(1),
    HCC67         char(1),
    HCC68         char(1),
    HCC69         char(1),
    HCC70         char(1),
    HCC71         char(1),
    HCC72         char(1),
    HCC73         char(1),
    HCC74         char(1),
    HCC75         char(1),
    HCC77         char(1),
    HCC78         char(1),
    HCC79         char(1),
    HCC80         char(1),
    HCC81         char(1),
    HCC82         char(1),
    HCC83         char(1),
    HCC92         char(1),
    HCC95         char(1),
    HCC96         char(1),
    HCC100        char(1),
    HCC101        char(1),
    HCC104        char(1),
    HCC105        char(1),
    HCC107        char(1),
    HCC108        char(1),
    HCC111        char(1),
    HCC112        char(1),
    HCC119        char(1),
    HCC130        char(1),
    HCC131        char(1),
    HCC132        char(1),
    HCC148        char(1),
    HCC149        char(1),
    HCC150        char(1),
    HCC154        char(1),
    HCC155        char(1),
    HCC157        char(1),
    HCC158        char(1),
    HCC161        char(1),
    HCC164        char(1),
    HCC174        char(1),
    HCC176        char(1),
    HCC177        char(1),
    DD_HCC5        char(1),
    DD_HCC44        char(1),
    DD_HCC51        char(1),
    DD_HCC52        char(1),
    DD_HCC107        char(1),
    DI_INT1        char(1),
    DI_INT2        char(1),
    DI_INT3        char(1),
    DI_INT4        char(1),
    DI_INT5        char(1),
    DI_INT6        char(1),
    CMS_FILE_NAME varchar(256) NOT NULL,
    CONSTRAINT CMS_HCCMODD_PK PRIMARY KEY (HICN ASC, CMS_FILE_NAME ASC)
)
GO

CREATE TABLE stage.CMS_HCCMODD_SUMMARY
(
	CONTRACT_NUM	varchar(5)
	,RUN_DT			datetime
	,PAYMENT_YRMO	varchar(6)
	,RECORD_COUNT	integer
    ,CMS_FILE_NAME varchar(256)
    ,CONSTRAINT CMS_HCCMODD_SUMMARY_PK PRIMARY KEY (CMS_FILE_NAME ASC)
)
GO






--IF OBJECT_ID('stage.CMC_BLSB_SB_DETAIL') IS NOT NULL
--DROP TABLE stage.CMC_BLSB_SB_DETAIL
--GO
CREATE TABLE stage.CMC_BLSB_SB_DETAIL
(
	BLEI_CK int NOT NULL,
	BLBL_DUE_DT datetime NOT NULL,
	CSPI_ID char(8) NOT NULL,
	PDPD_ID char(8) NOT NULL,
	PDBL_ID char(4) NOT NULL,
	BLSB_COV_DUE_DT datetime NOT NULL,
	BLSB_COV_FROM_DT datetime NOT NULL,
	BLSB_PREM_TYPE char(1) NOT NULL,
	SBSB_CK int NOT NULL,
	MEME_CK int NOT NULL,
	BLSB_CREATE_DTM datetime NOT NULL,
	BLSB_COV_THRU_DT datetime NOT NULL,
	BLEI_BILL_LEVEL char(1) NOT NULL,
	SGSG_CK int NOT NULL,
	BLSB_DISP_CD char(1) NOT NULL,
	BLSB_RESOLVE_IND char(1) NOT NULL,
	BLSB_INVOICE_DTM datetime NOT NULL,
	BLSB_PREM_IND char(1) NOT NULL,
	BLSB_MODE smallint NOT NULL,
	BLSB_LVS_SB smallint NOT NULL,
	BLSB_LVS_DEP smallint NOT NULL,
	BLSB_VOL money NOT NULL,
	BLSB_PREM_SB money NOT NULL,
	BLSB_PREM_DEP money NOT NULL,
	BLSB_LOAD_AMT_SB money NOT NULL,
	BLSB_LOAD_AMT_DEP money NOT NULL,
	BLSB_CONV_PREM_SB money NOT NULL,
	BLSB_CONV_PREM_DEP money NOT NULL,
	BLSB_ANNL_PREM_SB money NOT NULL,
	BLSB_ANNL_PREM_DEP money NOT NULL,
	BLSB_LIAB_LMT_SB money NOT NULL,
	BLSB_LIAB_LMT_DEP money NOT NULL,
	BLSB_COL_STRUCT char(1) NOT NULL,
	BLSB_COUNT_1 smallint NOT NULL,
	BLSB_COUNT_2 smallint NOT NULL,
	BLSB_COUNT_3 smallint NOT NULL,
	BLSB_COUNT_4 smallint NOT NULL,
	BLSB_COUNT_5 smallint NOT NULL,
	BLSB_COUNT_6 smallint NOT NULL,
	BLSB_BONW_ROW_IND char(1) NOT NULL,
	MCRE_CRCR_ID char(9) NOT NULL,
	CSCS_ID char(4) NOT NULL,
	BLSB_FI char(1) NOT NULL,
	BLSB_RT_ST char(2) NOT NULL,
	BLSB_RT_CNTY char(3) NOT NULL,
	BLSB_RT_AREA char(8) NOT NULL,
	BLSB_RT_SIC char(8) NOT NULL,
	PDBL_TYPE char(1) NOT NULL,
	BLSB_MR_ENTL_CD char(1) NOT NULL,
	PDPD_CAP_POP_LVL char(1) NOT NULL,
	PDBC_PFX char(4) NOT NULL,
	BLSB_LOCK_TOKEN smallint NOT NULL,
	HPXR_LOAD_DT datetime NOT NULL,
	FACETS_DELETE_IND char(1) NOT NULL,
	FACETS_DELETE_DT datetime NULL,
	BLSB_NEW_INVOICE_DTM datetime NULL,
	BLSB_HASH_KEY varchar(32) NULL,
	CONSTRAINT CMCX_BLSB_PRIMARY PRIMARY KEY CLUSTERED 
		(
			BLEI_CK ASC,
			BLBL_DUE_DT ASC,
			CSPI_ID ASC,
			PDPD_ID ASC,
			PDBL_ID ASC,
			BLSB_COV_DUE_DT ASC,
			BLSB_COV_FROM_DT ASC,
			BLSB_PREM_TYPE ASC,
			SBSB_CK ASC,
			MEME_CK ASC,
			BLSB_CREATE_DTM ASC
		)
)
GO


-- stage.CAREMARK_NDC_AHFS
--DROP TABLE stage.CAREMARK_NDC_AHFS
CREATE TABLE stage.CAREMARK_NDC_AHFS
(
--NDC	Text	11
	NDC_CODE varchar(20) NOT NULL
--drug_name	Text	50
	,NDC_DESC varchar(100) NULL
--generic_brand	Text	1
	,BRAND_GENERIC char(1) NULL
--AHFS_code	Text	6
	,AHFS_CD varchar(10) NULL
--AHFS_name	Text	50
	,AHFS_DESC varchar(100) NULL
--GC3_code	Text	10
	,GENERIC_CLASS_CD varchar(10) NULL
--GC3_name	Text	50
	,GENERIC_CLASS_DESC varchar(100) NULL
--GCN	Text	5
	,GENERIC_CLASS varchar(10) NULL
--USC_cd	Text	5
	,USC_CD varchar(10) NULL
--USC_desc	Text	50
	,USC_DESC varchar(100) NULL
--G_ther_class_cd	Text	10
	,GENERIC_THERAPY_CD varchar(10) NULL
--G_ther_class_desc	Text	50
	,GENERIC_THERAPY_DESC varchar(100) NULL
--S_ther_class_cd	Text	2
	,SPECIFIC_THERAPY_CD varchar(10) NULL
--S_ther_class_desc	Text	50
	,SPECIFIC_THERAPY_DESC varchar(100) NULL
--drug_st_unit_desc	Text	20
	,DRUG_STD_UNIT_DESC varchar(100) NULL
--j_level Text 50				-- !!New Field added 11/12/2010 by AUA/Patrick
	,DRUG_CLASS_DESC varchar(100) NULL
	,LOAD_DT datetime NULL
	,GPI varchar(14) null
	,CONSTRAINT PK_CAREMARK_NDC_AHFS PRIMARY KEY 
		(
			NDC_CODE
		)
)
GO


-- stage.CDS_PYIN_PAYEE_IND
--DROP stage.CDS_PYIN_PAYEE_IND
CREATE TABLE [stage].[CDS_PYIN_PAYEE_IND]
(
	[CKPY_REF_ID] [char](16) NOT NULL,
	[PYIN_PAY_DT] [datetime] NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[CRME_PAYEE_PR_ID] [char](12) NOT NULL,
	[CRBD_BAT_ID] [char](8) NOT NULL,
	[CRME_CR_PR_TYPE] [char](1) NOT NULL,
	[CRME_PYMT_METH_IND] [char](1) NOT NULL,
	[CRME_CR_PR_ID] [char](12) NOT NULL,
	[PYIN_CR_NAME] [char](50) NOT NULL,
	[PYIN_CR_MCTR_TYPE] [char](4) NOT NULL,
	[PYIN_CR_MCTR_SPEC] [char](4) NOT NULL,
	[PYIN_CR_ADDR1] [char](40) NOT NULL,
	[PYIN_CR_ADDR2] [char](40) NOT NULL,
	[PYIN_CR_ADDR3] [char](40) NOT NULL,
	[PYIN_CR_CITY] [char](19) NOT NULL,
	[PYIN_CR_STATE] [char](2) NOT NULL,
	[PYIN_CR_ZIP] [char](11) NOT NULL,
	[PYIN_CR_COUNTY] [char](20) NOT NULL,
	[PYIN_CR_CTRY_CD] [char](4) NOT NULL,
	[PYIN_CR_PHONE] [char](20) NOT NULL,
	[PYIN_CR_PHON_EXT] [char](4) NOT NULL,
	[PYIN_CR_FAX] [char](20) NOT NULL,
	[PYIN_CR_FAX_EXT] [char](4) NOT NULL,
	[PYIN_CR_EMAIL] [char](40) NOT NULL,
	[PYIN_PY_NAME] [char](50) NOT NULL,
	[PYIN_PY_MCTR_TYPE] [char](4) NOT NULL,
	[PYIN_PY_MCTR_SPEC] [char](4) NOT NULL,
	[PYIN_PY_ADDR1] [char](40) NOT NULL,
	[PYIN_PY_ADDR2] [char](40) NOT NULL,
	[PYIN_PY_ADDR3] [char](40) NOT NULL,
	[PYIN_PY_CITY] [char](19) NOT NULL,
	[PYIN_PY_STATE] [char](2) NOT NULL,
	[PYIN_PY_ZIP] [char](11) NOT NULL,
	[PYIN_PY_COUNTY] [char](20) NOT NULL,
	[PYIN_PY_CTRY_CD] [char](4) NOT NULL,
	[PYIN_PY_PHONE] [char](20) NOT NULL,
	[PYIN_PY_PHON_EXT] [char](4) NOT NULL,
	[PYIN_PY_FAX] [char](20) NOT NULL,
	[PYIN_PY_FAX_EXT] [char](4) NOT NULL,
	[PYIN_PY_EMAIL] [char](40) NOT NULL,
	[CRPR_CURR_AMT] [money] NOT NULL,
	[CRPR_AUTO_ADJ_AMT] [money] NOT NULL,
	[CRPR_MAN_ADJ_AMT] [money] NOT NULL,
	[CRPR_CLM_RED_AMT] [money] NOT NULL,
	[CRPR_NET_AMT] [money] NOT NULL,
	[CRPR_CURR_ME_M] [money] NOT NULL,
	[CRPR_AUTO_ADJ_ME_M] [money] NOT NULL,
	[CRPR_MAN_ADJ_ME_M] [money] NOT NULL,
	[CRPR_MEMBERS] [int] NOT NULL,
	[LOBD_NAME] [char](50) NOT NULL,
	[BPID_TYPE] [char](4) NOT NULL,
	[PYIN_CR_PR_NPI] [char](10) NOT NULL,
	[PYIN_PAYEE_PR_NPI] [char](10) NOT NULL,
	[PYIN_LOCK_TOKEN] [smallint] NOT NULL,
 CONSTRAINT [CDSX_PYIN_PRIMARY] PRIMARY KEY NONCLUSTERED 
	(
		[CKPY_REF_ID] ASC,
		[PYIN_PAY_DT] ASC,
		[LOBD_ID] ASC,
		[CRME_PAYEE_PR_ID] ASC,
		[CRBD_BAT_ID] ASC,
		[CRME_CR_PR_TYPE] ASC,
		[CRME_PYMT_METH_IND] ASC,
		[CRME_CR_PR_ID] ASC
	)
)
GO


-- [stage].[CMC_CDDO_DNLI_OVR]
-- DROP TABLE [stage].[CMC_CDDO_DNLI_OVR]
CREATE TABLE [stage].[CMC_CDDO_DNLI_OVR]
(
	[CLCL_ID] [char](12) NOT NULL,
	[CDDL_SEQ_NO] [smallint] NOT NULL,
	[CDDO_OR_ID] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CDDO_OR_AMT] [money] NOT NULL,
	[CDDO_OR_VALUE] [varchar](30) NOT NULL,
	[CDDO_OR_DT] [datetime] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[CDDO_OR_USID] [char](10) NOT NULL,
	[CDDO_AUTO_GEN] [char](1) NOT NULL,
	[CDDO_LOCK_TOKEN] [smallint] NOT NULL
) 
GO


-- [stage].[CMC_CDOR_LI_OVR]
-- DROP TABLE [stage].[CMC_CDOR_LI_OVR]
CREATE TABLE [stage].[CMC_CDOR_LI_OVR](
	[CLCL_ID] [char](12) NOT NULL,
	[CDML_SEQ_NO] [smallint] NOT NULL,
	[CDOR_OR_ID] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CDOR_OR_AMT] [money] NOT NULL,
	[CDOR_OR_VALUE] [varchar](30) NOT NULL,
	[CDOR_OR_DT] [datetime] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[CDOR_OR_USID] [char](10) NOT NULL,
	[CDOR_AUTO_GEN] [char](1) NOT NULL,
	[CDOR_LOCK_TOKEN] [smallint] NOT NULL
) 
GO


-- [stage].[CMC_CLOR_CL_OVR]
--DROP TABLE [stage].[CMC_CLOR_CL_OVR]
CREATE TABLE [stage].[CMC_CLOR_CL_OVR](
	[CLCL_ID] [char](12) NOT NULL,
	[CLOR_OR_ID] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLOR_OR_AMOUNT] [money] NOT NULL,
	[CLOR_OR_VALUE] [varchar](30) NOT NULL,
	[CLOR_OR_DT] [datetime] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[CLOR_OR_USID] [char](10) NOT NULL,
	[CLOR_AUTO_GEN] [char](1) NOT NULL,
	[CLOR_LOCK_TOKEN] [smallint] NOT NULL
)
GO


-- Creating stage.CDC_COSS_COSM
--DROP TABLE [stage].[CDC_COSS_COSM]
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
) 
GO


-- Creating stage.CDC_CODE_COSM
--DROP TABLE [stage].[CDC_CODE_COSM]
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
)
GO


-- DROP TABLE stage.CMC_CDMD_LI_DISALL
CREATE TABLE [stage].[CMC_CDMD_LI_DISALL](
	[CLCL_ID] [char](12) NOT NULL,
	[CDML_SEQ_NO] [smallint] NOT NULL,
	[CDMD_TYPE] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CDMD_DISALL_AMT] [money] NOT NULL,
	[EXCD_ID] [char](3) NOT NULL,
	[CDMD_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CDMD_PRIMARY] PRIMARY KEY NONCLUSTERED 
	(
		[CLCL_ID] ASC,
		[CDML_SEQ_NO] ASC,
		[CDMD_TYPE] ASC
	)
)
GO

-- DROP TABLE [stage].[AdminFeeDetail]
CREATE TABLE [stage].[AdminFeeDetail]
	(
		[MemberKey] [int] NOT NULL,
		[AdminFeeScheduleID] [char](12) NOT NULL,
		[AdminFeeFundID] [char](4) NOT NULL,
		[ProductCategory] [char](1) NOT NULL,
		[ForDate] [datetime] NOT NULL,
		[SequenceNo] [smallint] NOT NULL,
		[AdminFeePoolID] [char](12) NULL,
		[PaymentDate] [datetime] NULL,
		[CoverageEffectiveDate] [datetime] NULL,
		[CoverageTermDate] [datetime] NULL,
		[FundRateIndicator] [char](1) NULL,
		[AdminFeeRate] [money] NULL,
		[AdminFeePct] [int] NULL,
		[AdminFeeAmount] [money] NULL,
		[GroupKey] [int] NULL,
		[SubgroupKey] [int] NULL,
		[LineOfBusinessID] [char](4) NULL,
		[ClassPlanID] [char](8) NULL,
		[ProductID] [char](8) NULL,
		[PayeeProviderID] [char](12) NULL,
		[ProviderID] [char](12) NULL,
		[PaymentMethod] [char](1) NULL,
		[CreatedBy] [char](20) NULL,
		[CreatedDate] [datetime] NULL,
		[ModifiedBy] [char](20) NULL,
		[ModifiedDate] [datetime] NULL
	)
GO

--DROP TABLE [stage].[VALIDATION_CLAIM]
CREATE TABLE [stage].[VALIDATION_CLAIM]
(
	[ClaimType] [varchar](1) NOT NULL,
	[FacetsChargeAmt] [money] NULL,
	[HpxrChargeAmt] [money] NULL,
	[FacetsPaidAmt] [money] NULL,
	[HpxrPaidAmt] [money] NULL,
	[FacetsAllowAmt] [money] NULL,
	[HpxrAllowAmt] [money] NULL,
	[FacetsDisallowAmt] [money] NULL,
	[HpxrDisallowAmt] [money] NULL,
	[FacetsCopayAmt] [money] NULL,
	[HpxrCopayAmt] [money] NULL,
	[FacetsCoinsAmt] [money] NULL,
	[HpxrCoinsAmt] [money] NULL,
	[FacetsRiskWithholdAmt] [money] NULL,
	[HpxrRiskWithholdAmt] [money] NULL,
	[FacetsDiscountAmt] [money] NULL,
	[HpxrDiscountAmt] [money] NULL,
	[FacetsDeductibleAmt] [money] NULL,
	[HpxrDeductibleAmt] [money] NULL,
	[RunDate] [datetime] NOT NULL
) 
GO


--DROP TABLE stage.AdminFee
CREATE TABLE [stage].[AdminFee]
(
	[AdminFeeScheduleID] [char](12) NOT NULL,
	[AdminFeeFundID] [char](4) NOT NULL,
	[EffectiveDate] [datetime] NOT NULL,
	[AdminFeeDesc] [char](40) NULL,
	[AdminFeePoolID] [char](12) NULL,
	[TermDate] [datetime] NULL,
	[PayeeProviderID] [char](12) NULL,
	[ProviderID] [char](12) NULL,
	[PaymentMethod] [char](1) NULL,
	[ProductCategory] [char](1) NULL,
	[CreatedBy] [char](20) NULL,
	[CreatedDate] [datetime] NULL,
	[ModifiedBy] [char](20) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [pkAdminFee_AdminFeeScheduleID_AdminFeeFundID_EffectiveDate] PRIMARY KEY CLUSTERED 
	(
		[AdminFeeScheduleID] ASC,
		[AdminFeeFundID] ASC,
		[EffectiveDate] ASC
	)
)
GO


CREATE TABLE stage.CMC_CSTK_TASK
(
	CSSC_ID char(12) NOT NULL,
	CSTK_SEQ_NO smallint NOT NULL,
	CSTK_CUSTOMER char(12) NOT NULL,
	CSTK_CUST_IND char(1) NOT NULL,
	CSPD_CAT char(1) NOT NULL,
	CSTK_ABOUT_TYPE char(1) NOT NULL,
	CSTK_ASSIGN_USID char(10) NOT NULL,
	CSTK_ASSIGN_UDEPT char(10) NOT NULL,
	CSTK_COMP_IND char(1) NOT NULL,
	CSTK_INPUT_DTM datetime NOT NULL,
	CSTK_INPUT_IND char(1) NOT NULL,
	CSTK_INPUT_UDEPT char(10) NOT NULL,
	CSTK_INPUT_USID char(10) NOT NULL,
	CSTK_FINAL_DTM datetime NOT NULL,
	CSTK_LAST_UPD_DTM datetime NOT NULL,
	CSTK_LAST_UPD_USID char(10) NOT NULL,
	CSTK_MCTR_CATG char(4) NOT NULL,
	CSTK_MCTR_POC char(4) NOT NULL,
	CSTK_MCTR_PRTY char(4) NOT NULL,
	CSTK_MCTR_REAS char(4) NOT NULL,
	CSTK_MCTR_SUBJ char(4) NOT NULL,
	CSTK_NEXT_REV_INT smallint NOT NULL,
	CSTK_NEXT_REV_DT datetime NOT NULL,
	CSTK_PRIM_USID char(10) NOT NULL,
	CSTK_RECD_DT datetime NOT NULL,
	CSTK_STS char(2) NOT NULL,
	CSTK_SUMMARY varchar(255) NOT NULL,
	CSTK_TASKNOTES varchar(255) NOT NULL,
	CSTK_PAGE_TYPE char(4) NOT NULL,
	GRGR_CK int NOT NULL,
	MEME_CK int NOT NULL,
	MEME_FAM_LINK_ID char(12) NOT NULL,
	PRPR_ID char(12) NOT NULL,
	SBSB_CK int NOT NULL,
	SGSG_CK int NOT NULL,
	USUS_SITE_CODE char(2) NOT NULL,
	CSTK_LOCK_TOKEN smallint NOT NULL,
	ATXR_SOURCE_ID datetime NOT NULL,
 CONSTRAINT CMCX_CSTK_PRIMARY PRIMARY KEY CLUSTERED (CSSC_ID ASC, CSTK_SEQ_NO ASC)
)
GO


CREATE TABLE stage.CMC_CSSC_CUSTOMER
(
	CSSC_ID char(12) NOT NULL,
	CSSC_MCTR_CALL char(4) NOT NULL,
	CSSC_CALLIN_METHOD char(1) NOT NULL,
	CSSC_MCTR_SATS char(4) NOT NULL,
	CSSC_DISCLAIM_IND char(1) NOT NULL,
	CSSC_RESPONSE varchar(255) NOT NULL,
	CSSC_LOCK_TOKEN smallint NOT NULL,
	ATXR_SOURCE_ID datetime NOT NULL,
 CONSTRAINT CMCX_CSSC_PRIMARY PRIMARY KEY CLUSTERED (CSSC_ID ASC)
)
GO


--DROP TABLE [stage].[ClaimRx]
CREATE TABLE [stage].[ClaimRx]
(
	[CLCL_ID] [varchar](50) NULL,
	[CarrierNumber] [varchar](4) NULL,
	[GroupNumber] [varchar](4) NULL,
	[PharmacyNumber] [varchar](6) NULL,
	[RecapPharmacy] [varchar](1) NULL,
	[CardholderID] [varchar](12) NULL,
	[LastName] [varchar](19) NULL,
	[FirstName] [varchar](12) NULL,
	[MiddleInitial] [varchar](1) NULL,
	[FrontEndDeductibleClaim] [varchar](1) NULL,
	[PriceSource] [varchar](1) NULL,
	[CoordinationOfBenefits] [varchar](1) NULL,
	[GeneralPurpose1] [varchar](9) NULL,
	[GeneralPurpose2] [varchar](4) NULL,
	[GeneralPurpose3] [varchar](5) NULL,
	[GeneralPurpose4] [varchar](2) NULL,
	[FrontEndDeductibleCoverage] [varchar](1) NULL,
	[DependentCoverage] [varchar](3) NULL,
	[PatientAge] [int] NULL,
	[PatientBirthDate] [datetime] NULL,
	[PatientSex] [varchar](1) NULL,
	[PatientRelationship] [varchar](1) NULL,
	[RxNumber] [varchar](15) NULL,
	[DateFilled] [datetime] NULL,
	[NDC] [varchar](12) NULL,
	[CompoundDrug] [varchar](1) NULL,
	[MaintenanceDrug] [varchar](1) NULL,
	[MACReduced] [varchar](1) NULL,
	[OriginalQuantity] [int] NULL,
	[PaidQuantity] [int] NULL,
	[IngredientCost] [money] NULL,
	[DispensingFee] [money] NULL,
	[SalesTax] [money] NULL,
	[Copay] [money] NULL,
	[StopLossCopay] [money] NULL,
	[FrontEndDeductible] [money] NULL,
	[AfterMaxAmount] [money] NULL,
	[AmountPaid] [money] NULL,
	[DocumentNumber] [varchar](15) NULL,
	[PaidDenialCode] [varchar](2) NULL,
	[ClaimType] [varchar](2) NULL,
	[PolicyNumber] [varchar](12) NULL,
	[AdjustmentDate] [datetime] NULL,
	[AdjustmentType] [varchar](1) NULL,
	[AdjustmentAmount] [money] NULL,
	[AdjustmentReason] [varchar](2) NULL,
	[DrugName] [varchar](27) NULL,
	[UniversalSystemClassification] [varchar](5) NULL,
	[DrugDosageForm] [varchar](2) NULL,
	[DrugStrength] [varchar](5) NULL,
	[LegalStatus] [varchar](3) NULL,
	[DoctorNumber] [varchar](9) NULL,
	[NewRefill] [varchar](2) NULL,
	[BillingAccountNumber] [varchar](5) NULL,
	[AdministrativeFee] [money] NULL,
	[PerformanceFee] [money] NULL,
	[OutdatedCard] [varchar](1) NULL,
	[OrigninalDaysSupply] [int] NULL,
	[PaidDaysSupply] [int] NULL,
	[GenericClass] [varchar](5) NULL,
	[GenericBrandTherapy] [varchar](1) NULL,
	[MutiSingleSource] [varchar](1) NULL,
	[FormularyCompliance] [varchar](1) NULL,
	[DispensedAsWritten] [varchar](1) NULL,
	[RecapProcessDate] [datetime] NULL,
	[IngredientCostClaimed] [money] NULL,
	[SponsorPaid] [money] NULL,
	[ExcludeHAS] [varchar](1) NULL,
	[ExcludeDED] [varchar](1) NULL,
	[ExcudeStoploss] [varchar](1) NULL,
	[ExcludeMaxBenefit] [varchar](1) NULL,
	[ExcludeLifetimeMax] [varchar](1) NULL,
	[CopayDifferential] [money] NULL,
	[CopayCalcAmt] [money] NULL,
	[ProcessingOption] [varchar](1) NULL,
	[ManagedAccess] [varchar](1) NULL,
	[ManagedAccessLockin] [varchar](1) NULL,
	[RetailPrice] [money] NULL,
	[DrugUtilizationReview] [varchar](1) NULL,
	[MailOrderClaim] [varchar](1) NULL,
	[ManagedInfusionCare] [varchar](1) NULL,
	[ICD9] [varchar](6) NULL,
	[NetworkID] [varchar](5) NULL,
	[MedicaidWelfare] [varchar](2) NULL,
	[CopaySource] [varchar](1) NULL,
	[SpecialtyRx] [varchar](1) NULL,
	[PharmacyMedical] [varchar](1) NULL,
	[RunDate] [datetime] NULL,
	[AverageWholesalePrice] [money] NULL,
	[PharmacyIDCode] [varchar](2) NULL,
	[PharmacyID] [varchar](15) NULL,
	[PrescriberQualifier] [varchar](2) NULL,
	[PrescriberNumber] [varchar](15) NULL,
	[ProcessStatus] [char](2) NULL
) 
GO


--DROP TABLE [stage].[CAPITATION_FACT_LKP_ELIG]
CREATE TABLE [stage].[CAPITATION_FACT_LKP_ELIG]
(
	[MEM_SRCKEY] [varchar](20) NOT NULL,
	[SCHEDULE_ID] [varchar](20) NOT NULL,
	[FUND_ID] [varchar](20) NOT NULL,
	[PROD_CAT_CD] [varchar](10) NOT NULL,
	[PROD_ID] [varchar](20) NOT NULL,
	[MDTL_EARNED_DT_KEY] [int] NOT NULL,
	[MDTL_EARNED_DT] [datetime] NOT NULL,
	[CRME_SEQ_NO] [int] NOT NULL,
 CONSTRAINT [PK_CAPITATION_FACT_LKP_ELIG] PRIMARY KEY CLUSTERED 
	(
		[MEM_SRCKEY],
		[SCHEDULE_ID],
		[FUND_ID],
		[PROD_ID],
		[MDTL_EARNED_DT],
		[CRME_SEQ_NO]
	)
)
GO


--DROP TABLE stage.AdminFeeParm
--CREATE TABLE [stage].[AdminFeeParm](
--	[AdminFeeScheduleID] [char](12) NOT NULL,
--	[AdminFeeFundID] [char](4) NOT NULL,
--	[EffectiveDate] [datetime] NOT NULL,
--	[AdminFeeDesc] [char](40) NULL,
--	[AdminFeePoolID] [char](12) NULL,
--	[TermDate] [datetime] NULL,
--	[AdminFeeRate] [money] NULL,
--	[AdminFeePct] [int] NULL,
--	[RetroMonths] [int] NULL,
--	[PayeeProviderID] [char](12) NULL,
--	[ProviderID] [char](12) NULL,
--	[PaymentMethod] [char](1) NULL,
--	[ProductCategory] [char](1) NULL,
--	[CreatedBy] [char](20) NULL,
--	[CreatedDate] [datetime] NULL,
--	[ModifiedBy] [char](20) NULL,
--	[ModifiedDate] [datetime] NULL,
-- CONSTRAINT [pkAdminFeeParm_AdminFeeScheduleID_AdminFeeFundID_EffectiveDate] PRIMARY KEY NONCLUSTERED 
--(
--	[AdminFeeScheduleID] ASC,
--	[AdminFeeFundID] ASC,
--	[EffectiveDate] ASC
--)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 90) 
--)
--GO


-- DROP [stage].[ClaimAdminFeeDetail]
CREATE TABLE [stage].[ClaimAdminFeeDetail]
(
	[ClaimID] [char](12) NOT NULL,
	[ClaimLineNo] [int] NOT NULL,
	[SequenceNo] [smallint] NOT NULL,
	[AdminFeeScheduleID] [char](12) NULL,
	[AdminFeeFundID] [char](4) NULL,
	[AdminFeePoolID] [char](12) NULL,
	[PaymentDate] [datetime] NULL,
	[ChargeAmt] [money] NULL,
	[ConsiderChargeAmt] [money] NULL,
	[Allowed] [money] NULL,
	[PaidAmt] [money] NULL,
	[ProviderWriteOff] [money] NULL,
	[PatientResponsibility] [money] NULL,
	[PayeeProviderID] [char](12) NULL,
	[ProviderID] [char](12) NULL,
	[AdminFeeRate] [money] NULL,
	[AdminFeePct] [int] NULL,
	[CreatedBy] [char](20) NULL,
	[CreatedDate] [datetime] NULL,
	[ModifiedBy] [char](20) NULL,
	[ModifiedDate] [datetime] NULL,
	[COBClaimInd] [char](1) NULL,
 CONSTRAINT [pkClaimAdminFeeDetail_ClaimID_ClaimLineNo_SequenceNo] PRIMARY KEY NONCLUSTERED 
	(
		[ClaimID] ASC,
		[ClaimLineNo] ASC,
		[SequenceNo] ASC
	)
)
GO


--DROP TABLE stage.CMC_PMFA_FD_ACCTS
CREATE TABLE stage.CMC_PMFA_FD_ACCTS
(
	[PMFA_ID] [char](2) NOT NULL,
	[PMFA_FEE_DISC_IND] [char](1) NOT NULL,
	[PMFA_DESC] [char](70) NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[PMFA_ACCT_CAT] [char](4) NOT NULL,
	[PMFA_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
	[SYS_LAST_UPD_DTM] [datetime] NULL,
	[SYS_USUS_ID] [varchar](48) NULL,
	[SYS_DBUSER_ID] [varchar](48) NULL,
 CONSTRAINT CMCX_PMFA_PRIMARY PRIMARY KEY CLUSTERED (PMFA_ID ASC)
)
GO


CREATE TABLE [stage].[CMC_CLDH_DEN_HIST](
	[CLCL_ID] [char](12) NOT NULL,
	[CLDH_SEQ_NO] [smallint] NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLDH_INPUT_DT] [datetime] NOT NULL,
	[CLDH_FROM_DT] [datetime] NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[CGCG_ID] [char](2) NOT NULL,
	[PSDC_ID] [char](2) NOT NULL,
	[DPTC_CD] [char](1) NOT NULL,
	[UTUT_CD] [char](3) NOT NULL,
	[CLDH_SURF] [char](6) NOT NULL,
	[CLDH_CL_NTWK_IND] [char](1) NOT NULL,
	[CLDH_REF_IND] [char](1) NOT NULL,
	[CLDH_INPUT_METH] [char](1) NOT NULL,
	[DPDP_ID] [char](5) NOT NULL,
	[DPCG_DP_ID_ALT] [char](5) NOT NULL,
	[CLDH_TOOTH_BEG] [char](2) NOT NULL,
	[CLDH_TOOTH_END] [char](2) NOT NULL,
	[CLDH_CHG_AMT] [money] NOT NULL,
	[CLDH_ALLOW] [money] NOT NULL,
	[CLDH_UNITS_ALLOW] [smallint] NOT NULL,
	[CLDH_DED_AMT] [money] NOT NULL,
	[CLDH_DED_AC_NO] [smallint] NOT NULL,
	[CLDH_COPAY_AMT] [money] NOT NULL,
	[CLDH_COINS_AMT] [money] NOT NULL,
	[CLDH_PAID_AMT] [money] NOT NULL,
	[CLDH_ELIG_EXCD] [char](3) NOT NULL,
	[CLDH_ERR_IND] [char](1) NOT NULL,
	[DEDE_PFX] [char](4) NOT NULL,
	[LTLT_PFX] [char](4) NOT NULL,
	[CLDH_PAID_DT] [datetime] NOT NULL,
	[CLDH_STS] [char](2) NOT NULL,
	[CLCL_ID_ADJ_TO] [char](12) NOT NULL,
	[IDCD_ID] [varchar](10) NOT NULL,
	[CLDH_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CLDH_PRIMARY] PRIMARY KEY NONCLUSTERED 
		(
			[CLCL_ID] ASC,
			[CLDH_SEQ_NO] ASC
		)
) ON [PRIMARY]
GO


--DROP TABLE stage.CMC_SESE_SERVICE 
CREATE TABLE stage.CMC_SESE_SERVICE 
(
	[SESE_ID] [char](4) NOT NULL,
	[SESE_RULE] [char](3) NOT NULL,
	[SESE_DESC] [char](70) NOT NULL,
	[SESE_CM_IND] [char](1) NOT NULL,
	[SESE_PA_AMT_REQ] [char](1) NOT NULL,
	[SESE_PA_UNIT_REQ] [char](1) NOT NULL,
	[SESE_PA_PROC_REQ] [char](1) NOT NULL,
	[SESE_VALID_SEX] [char](1) NOT NULL,
	[SESE_SEX_EXCD_ID] [char](3) NOT NULL,
	[SESE_MIN_AGE] [smallint] NOT NULL,
	[SESE_MAX_AGE] [smallint] NOT NULL,
	[SESE_AGE_EXCD_ID] [char](3) NOT NULL,
	[SESE_COV_TYPE] [char](1) NOT NULL,
	[SESE_COV_EXCD_ID] [char](3) NOT NULL,
	[SESE_RULE_TYPE] [char](1) NOT NULL,
	[SESE_CALC_IND] [char](1) NOT NULL,
	[SERL_REL_ID] [char](4) NOT NULL,
	[SESE_OPTS] [char](8) NOT NULL,
	[WMDS_SEQ_NO] [smallint] NOT NULL,
	[SESE_ID_XLOW] [char](4) NOT NULL,
	[SESE_DESC_XLOW] [char](8) NOT NULL,
	[SESE_DIS_EXCD_ID] [char](3) NOT NULL,
	[SESE_MAX_CPAY_PCT] [money] NOT NULL,
	[SESE_FSA_REIMB_IND] [char](1) NOT NULL,
	[SESE_HSA_REIMB_IND] [char](1) NOT NULL,
	[SESE_HRA_DED_IND] [char](1) NOT NULL,
	[SESE_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
	[SYS_LAST_UPD_DTM] [datetime] NULL,
	[SYS_USUS_ID] [varchar](48) NULL,
	[SYS_DBUSER_ID] [varchar](48) NULL,
	CONSTRAINT CMC_SESE_SERVICE_PK PRIMARY KEY (SESE_ID,SESE_RULE)
) 
GO

CREATE TABLE stage.WRK_CLM_HDR_DENY_IND (
 CLCL_ID char (12)  NOT NULL ,
 CLM_HDR_DENY_IND char (1) NOT NULL ,
 CONSTRAINT WRK_CLM_HDR_DENY_IND_PK PRIMARY KEY (CLCL_ID)  
)
GO

CREATE TABLE stage.WRK_DISALLOW_ITEM_XWALK
(
	CLCL_ID char(12) NOT NULL,
        CDML_SEQ_NO smallint NOT NULL,
        DISALLOW_ITEM_KEY  integer  NOT NULL,
	CONSTRAINT  WRK_DISALLOW_ITEM_XWALK_PK PRIMARY KEY (CLCL_ID,CDML_SEQ_NO  ASC)
)
GO

CREATE TABLE stage.CLAIM_ID_CDC ( 
    CLAIM_ID   	char(12) NULL,
    LAST_ACT_DT	datetime NULL 
    )
GO

CREATE TABLE [stage].[CMC_CDDL_CL_LINE](
	[CLCL_ID] [char](12) NOT NULL,
	[CDDL_SEQ_NO] [smallint] NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[PDVC_LOBD_PTR] [char](1) NOT NULL,
	[CRPL_POOL_ID] [char](12) NOT NULL,
	[CRFD_FUND_ID] [char](4) NOT NULL,
	[CDDL_CUR_STS] [char](2) NOT NULL,
	[DPPY_PFX] [char](4) NOT NULL,
	[CGPY_PFX] [char](4) NOT NULL,
	[LTLT_PFX] [char](4) NOT NULL,
	[DEDE_PFX] [char](4) NOT NULL,
	[DPPC_PRICE_ID] [char](4) NOT NULL,
	[DPDP_ID] [char](5) NOT NULL,
	[DPCG_DP_ID_ALT] [char](5) NOT NULL,
	[CDDL_ALTDP_EXCD_ID] [char](3) NOT NULL,
	[PSDC_ID] [char](2) NOT NULL,
	[CGCG_ID] [char](2) NOT NULL,
	[CGCG_RULE] [char](3) NOT NULL,
	[CDDL_FROM_DT] [datetime] NOT NULL,
	[CDDL_CHG_AMT] [money] NOT NULL,
	[CDDL_CONSIDER_CHG] [money] NOT NULL,
	[CDDL_ALLOW] [money] NOT NULL,
	[CDDL_TOOTH_NO] [char](2) NOT NULL,
	[CDDL_TOOTH_BEG] [char](2) NOT NULL,
	[CDDL_TOOTH_END] [char](2) NOT NULL,
	[CDDL_SURF] [char](6) NOT NULL,
	[CDDL_UNITS] [smallint] NOT NULL,
	[CDDL_UNITS_ALLOW] [smallint] NOT NULL,
	[CDDL_DED_AMT] [money] NOT NULL,
	[CDDL_DED_AC_NO] [smallint] NOT NULL,
	[CDDL_COPAY_AMT] [money] NOT NULL,
	[CDDL_COINS_AMT] [money] NOT NULL,
	[CDDL_RISK_WH_AMT] [money] NOT NULL,
	[CDDL_PAID_AMT] [money] NOT NULL,
	[CDDL_DISALL_AMT] [money] NOT NULL,
	[CDDL_DISALL_EXCD] [char](3) NOT NULL,
	[CDDL_AG_PRICE] [money] NOT NULL,
	[CDDL_PF_PRICE] [money] NOT NULL,
	[CDDL_DP_PRICE] [money] NOT NULL,
	[CDDL_IP_PRICE] [money] NOT NULL,
	[CDDL_DISC_AMT] [money] NOT NULL,
	[CDDL_PRICE_IND] [char](1) NOT NULL,
	[CDDL_CL_NTWK_IND] [char](1) NOT NULL,
	[CDDL_REF_IND] [char](1) NOT NULL,
	[CDDL_CAP_IND] [char](1) NOT NULL,
	[CDDL_SB_PYMT_AMT] [money] NOT NULL,
	[CDDL_PR_PYMT_AMT] [money] NOT NULL,
	[CDDL_EOB_EXCD] [char](3) NOT NULL,
	[DPTC_CD] [char](1) NOT NULL,
	[UTUT_CD] [char](3) NOT NULL,
	[RPTC_RPT_CAT] [char](4) NOT NULL,
	[CDDL_CGPY_EXP_CAT] [char](4) NOT NULL,
	[CDDL_CGPY_ACCT_CAT] [char](4) NOT NULL,
	[CDDL_UMREF_ID] [char](9) NOT NULL,
	[CDDL_REFSV_SEQ_NO] [smallint] NOT NULL,
	[CDDL_EXT_LINE_NO] [smallint] NOT NULL,
	[CDDL_OOP_CALC_BASE] [money] NOT NULL,
	[CDDL_GWID] [varchar](32) NOT NULL,
	[CDDL_TOT_PA_LIAB] [money] NOT NULL,
	[CDDL_DIS_PA_LIAB] [money] NOT NULL,
	[CDDL_PRED_CLCL_ID] [char](12) NOT NULL,
	[VBBD_RULE] [char](4) NOT NULL,
	[CDDL_VBB_EXCD_ID] [char](3) NOT NULL,
	[IDCD_ID] [varchar](10) NOT NULL,
	[IDCD_ID_REL] [varchar](10) NOT NULL,
	[IDCD_ID_SUB] [varchar](10) NOT NULL,
	[IDCD_ID_SUB_REL] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS_REL] [varchar](10) NOT NULL,
	[CDDL_CLMD_TYPE2] [char](2) NOT NULL,
	[CDDL_CLMD_TYPE3] [char](2) NOT NULL,
	[CDDL_CLMD_TYPE4] [char](2) NOT NULL,
	[CDDL_FAM_IND] [char](1) NOT NULL,
	[CDDL_PRPG_IND] [char](1) NOT NULL,
	[CDDL_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CDDL_PRIMARY] PRIMARY KEY NONCLUSTERED 
(
	[CLCL_ID] ASC,
	[CDDL_SEQ_NO] ASC
)
) ON [PRIMARY]
GO

CREATE TABLE [stage].[CMC_CDML_CL_LINE](
	[CLCL_ID] [char](12) NOT NULL,
	[CDML_SEQ_NO] [smallint] NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[PDVC_LOBD_PTR] [char](1) NOT NULL,
	[CRPL_POOL_ID] [char](12) NOT NULL,
	[CRFD_FUND_ID] [char](4) NOT NULL,
	[CDML_CUR_STS] [char](2) NOT NULL,
	[SEPY_PFX] [char](4) NOT NULL,
	[LTLT_PFX] [char](4) NOT NULL,
	[DEDE_PFX] [char](4) NOT NULL,
	[SEPC_PRICE_ID] [char](4) NOT NULL,
	[RCRC_ID] [char](4) NOT NULL,
	[SESE_ID] [char](4) NOT NULL,
	[SESE_RULE] [char](3) NOT NULL,
	[PSCD_ID] [char](2) NOT NULL,
	[IPCD_ID] [char](7) NOT NULL,
	[IDCD_ID] [varchar](10) NOT NULL,
	[IDCD_ID_REL] [varchar](10) NOT NULL,
	[CDML_FROM_DT] [datetime] NOT NULL,
	[CDML_TO_DT] [datetime] NOT NULL,
	[CDML_ROOM_TYPE] [char](2) NOT NULL,
	[CDML_CHG_AMT] [money] NOT NULL,
	[CDML_ANES_PHY_STAT] [char](1) NOT NULL,
	[CDML_HCPCS_AMT] [money] NOT NULL,
	[CDML_CONSIDER_CHG] [money] NOT NULL,
	[CDML_ALLOW] [money] NOT NULL,
	[CDML_UNITS] [smallint] NOT NULL,
	[CDML_UNITS_ALLOW] [smallint] NOT NULL,
	[CDML_DED_AMT] [money] NOT NULL,
	[CDML_DED_ACC_NO] [smallint] NOT NULL,
	[CDML_COPAY_AMT] [money] NOT NULL,
	[CDML_COINS_AMT] [money] NOT NULL,
	[CDML_RISK_WH_AMT] [money] NOT NULL,
	[CDML_PAID_AMT] [money] NOT NULL,
	[CDML_DISALL_AMT] [money] NOT NULL,
	[CDML_DISALL_EXCD] [char](3) NOT NULL,
	[CDML_AG_PRICE] [money] NOT NULL,
	[CDML_PF_PRICE] [money] NOT NULL,
	[CDML_IP_PRICE] [money] NOT NULL,
	[CDML_SE_PRICE] [money] NOT NULL,
	[CDML_DISC_AMT] [money] NOT NULL,
	[CDML_SUP_DISC_AMT] [money] NOT NULL,
	[CDML_ITS_DISC_AMT] [money] NOT NULL,
	[CDML_PRICE_IND] [char](1) NOT NULL,
	[CDML_CL_NTWK_IND] [char](1) NOT NULL,
	[CDML_REF_IND] [char](1) NOT NULL,
	[CDML_PC_IND] [char](1) NOT NULL,
	[CDML_CAP_IND] [char](1) NOT NULL,
	[CDML_SB_PYMT_AMT] [money] NOT NULL,
	[CDML_PR_PYMT_AMT] [money] NOT NULL,
	[CDML_PRE_PAID_AMT] [money] NOT NULL,
	[RPTC_RPT_CAT] [char](4) NOT NULL,
	[CDML_SEPY_EXP_CAT] [char](4) NOT NULL,
	[CDML_SEPY_ACCT_CAT] [char](4) NOT NULL,
	[CDML_UMREF_ID] [char](9) NOT NULL,
	[CDML_REFSV_SEQ_NO] [smallint] NOT NULL,
	[CDML_UMAUTH_ID] [char](9) NOT NULL,
	[CDML_AUTHSV_SEQ_NO] [smallint] NOT NULL,
	[CDML_PRE_AUTH_IND] [char](1) NOT NULL,
	[CDML_POS_IND] [char](1) NOT NULL,
	[CDML_EOB_EXCD] [char](3) NOT NULL,
	[CDML_OOP_CALC_BASE] [money] NOT NULL,
	[CDML_IPCD_MOD2] [char](2) NOT NULL,
	[CDML_IPCD_MOD3] [char](2) NOT NULL,
	[CDML_IPCD_MOD4] [char](2) NOT NULL,
	[CDML_CLMD_TYPE2] [char](2) NOT NULL,
	[CDML_CLMD_TYPE3] [char](2) NOT NULL,
	[CDML_CLMD_TYPE4] [char](2) NOT NULL,
	[CDML_CLMD_TYPE5] [char](2) NOT NULL,
	[CDML_CLMD_TYPE6] [char](2) NOT NULL,
	[CDML_CLMD_TYPE7] [char](2) NOT NULL,
	[CDML_CLMD_TYPE8] [char](2) NOT NULL,
	[APCD_ID] [char](4) NOT NULL,
	[APSI_STS_IND] [char](2) NOT NULL,
	[CDML_EXT_LINE_NO] [smallint] NOT NULL,
	[CDML_MU_EDIT_IND] [char](1) NOT NULL,
	[CDML_GWID] [varchar](32) NOT NULL,
	[CDML_TOT_PA_LIAB] [money] NOT NULL,
	[CDML_DIS_PA_LIAB] [money] NOT NULL,
	[IDCD_ID_SUB] [varchar](10) NOT NULL,
	[IDCD_ID_SUB_REL] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS_REL] [varchar](10) NOT NULL,
	[PRCF_MCTR_SPEC] [char](4) NOT NULL,
	[CDML_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CDML_PRIMARY] PRIMARY KEY NONCLUSTERED 
		(
			[CLCL_ID] ASC,
			[CDML_SEQ_NO] ASC
		)
) ON [PRIMARY]
GO

CREATE TABLE stage.CMC_CLCB_CL_COB ( 
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLCB_COB_TYPE] [char](1) NOT NULL,
	[CLCB_COB_AMT] [money] NOT NULL,
	[CLCB_COB_DISALLOW] [money] NOT NULL,
	[CLCB_COB_ALLOW] [money] NOT NULL,
	[CLCB_COB_SANCTION] [money] NOT NULL,
	[CLCB_COB_DED_AMT] [money] NOT NULL,
	[CLCB_COB_COPAY_AMT] [money] NOT NULL,
	[CLCB_COB_COINS_AMT] [money] NOT NULL,
	[CLCB_COB_REAS_CD] [char](4) NOT NULL,
	[CLCB_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
    CONSTRAINT CMCX_CLCB_PRIMARY PRIMARY KEY(CLCL_ID)
)
GO


CREATE TABLE stage.CMC_CLCL_CLAIM ( 
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[GRGR_CK] [int] NOT NULL,
	[SBSB_CK] [int] NOT NULL,
	[SGSG_CK] [int] NOT NULL,
	[CLCL_CL_TYPE] [char](1) NOT NULL,
	[CLCL_CL_SUB_TYPE] [char](1) NOT NULL,
	[CLCL_PRE_PRICE_IND] [char](1) NOT NULL,
	[CLCL_CUR_STS] [char](2) NOT NULL,
	[CLST_MCTR_REAS] [char](4) NOT NULL,
	[CLST_SEQ_NO] [smallint] NOT NULL,
	[CLCL_SITE] [char](2) NOT NULL,
	[CLCL_LAST_ACT_DTM] [datetime] NOT NULL,
	[CLCL_INPUT_DT] [datetime] NOT NULL,
	[CLCL_RECD_DT] [datetime] NOT NULL,
	[CLCL_ACPT_DTM] [datetime] NOT NULL,
	[CLCL_PAID_DT] [datetime] NOT NULL,
	[CLCL_NEXT_REV_DT] [datetime] NOT NULL,
	[CLCL_LOW_SVC_DT] [datetime] NOT NULL,
	[CLCL_HIGH_SVC_DT] [datetime] NOT NULL,
	[CLCL_ID_ADJ_TO] [char](12) NOT NULL,
	[CLCL_ID_ADJ_FROM] [char](12) NOT NULL,
	[CLCL_ID_CRTE_FROM] [char](12) NOT NULL,
	[CSPD_CAT] [char](1) NOT NULL,
	[PZAP_ID] [char](4) NOT NULL,
	[CSCS_ID] [char](4) NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[MEPE_FI] [char](1) NOT NULL,
	[MEPE_PLAN_ENTRY_DT] [datetime] NOT NULL,
	[CLCL_COBRA_IND] [char](1) NOT NULL,
	[CLCL_ME_AGE] [smallint] NOT NULL,
	[MEME_REL] [char](1) NOT NULL,
	[MEME_SEX] [char](1) NOT NULL,
	[MEME_RECORD_NO] [char](11) NOT NULL,
	[MEME_HICN] [char](12) NOT NULL,
	[NWPE_PFX] [char](4) NOT NULL,
	[NWPR_PFX] [char](4) NOT NULL,
	[NWCR_PFX] [char](4) NOT NULL,
	[PDBC_PFX_NPPR] [char](4) NOT NULL,
	[PDBC_PFX_SEDF] [char](4) NOT NULL,
	[PRAC_PFX] [char](4) NOT NULL,
	[PCAG_PFX] [char](4) NOT NULL,
	[MDPC_PFX] [char](4) NOT NULL,
	[NWNW_ID] [char](12) NOT NULL,
	[AGAG_ID] [char](12) NOT NULL,
	[CLCL_MED_ASSGN_IND] [char](1) NOT NULL,
	[CLCL_PAY_PR_IND] [char](1) NOT NULL,
	[CLCL_PAYEE_PR_ID] [char](12) NOT NULL,
	[CLCL_REL_INFO_IND] [char](1) NOT NULL,
	[CLCL_OTHER_BN_IND] [char](1) NOT NULL,
	[CLCL_ACD_IND] [char](1) NOT NULL,
	[CLCL_ACD_STATE] [char](2) NOT NULL,
	[CLCL_ACD_DT] [datetime] NOT NULL,
	[CLCL_ACD_AMT] [money] NOT NULL,
	[CLCL_CURR_ILL_DT] [datetime] NOT NULL,
	[CLCL_SIMI_ILL_DT] [datetime] NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[CLCL_PR_SS_EIN_IND] [char](1) NOT NULL,
	[CLCL_NTWK_IND] [char](1) NOT NULL,
	[CLCL_PCP_IND] [char](1) NOT NULL,
	[CLCL_PRPR_ID_PCP] [char](12) NOT NULL,
	[CLCL_PRPR_ID_REF] [char](12) NOT NULL,
	[CLCL_PA_ACCT_NO] [varchar](35) NOT NULL,
	[CLCL_EXT_AUTH_NO] [char](18) NOT NULL,
	[CLCL_PA_PAID_AMT] [money] NOT NULL,
	[CLCL_TOT_CHG] [money] NOT NULL,
	[CLCL_TOT_PAYABLE] [money] NOT NULL,
	[CLCL_DRAG_OR_IND] [char](1) NOT NULL,
	[CLCL_DRAG_DT] [datetime] NOT NULL,
	[CLCL_INPUT_METH] [char](1) NOT NULL,
	[CLCL_AIAI_EOB_IND] [char](1) NOT NULL,
	[CLCL_EOB_EXCD_ID] [char](3) NOT NULL,
	[CLCL_BATCH_ID] [char](8) NOT NULL,
	[CLCL_BATCH_ACTION] [char](1) NOT NULL,
	[CLCL_CE_IND] [char](1) NOT NULL,
	[CLCL_CAP_IND] [char](1) NOT NULL,
	[CLCL_AG_SOURCE] [char](1) NOT NULL,
	[PDDS_PROD_TYPE] [char](1) NOT NULL,
	[PDDS_MCTR_BCAT] [char](4) NOT NULL,
	[CLCL_MICRO_ID] [char](18) NOT NULL,
	[CLCL_UNABL_FROM_DT] [datetime] NOT NULL,
	[CLCL_UNABL_TO_DT] [datetime] NOT NULL,
	[CLCL_RELHP_FROM_DT] [datetime] NOT NULL,
	[CLCL_RELHP_TO_DT] [datetime] NOT NULL,
	[CLCL_OUT_LAB_IND] [char](1) NOT NULL,
	[CLCL_MECD_RESUB_NO] [char](15) NOT NULL,
	[PRAD_TYPE] [char](3) NOT NULL,
	[CLCL_PCA_IND] [char](1) NOT NULL,
	[CLCL_OOA_IND] [char](1) NOT NULL,
	[CLCL_EXT_REF_IND] [char](1) NOT NULL,
	[CLCL_RAD_ENC_IND] [char](1) NOT NULL,
	[CLCL_REC_ENC_IND] [char](1) NOT NULL,
	[CLCL_COB_EOB_IND] [char](1) NOT NULL,
	[CLCL_PAP_EOB_IND] [char](1) NOT NULL,
	[CLCL_HSA_IND] [char](1) NOT NULL,
	[CLCL_REL_CLCL_ID] [varchar](12) NOT NULL,
	[USUS_ID] [char](10) NOT NULL,
	[CLCL_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
    CONSTRAINT CMCX_CLCL_PRIMARY PRIMARY KEY(CLCL_ID)
)
GO


CREATE TABLE stage.CMC_CLDN_CLM_DEN ( 
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[DPDF_PFX] [char](4) NOT NULL,
	[DPCG_PFX] [char](4) NOT NULL,
	[UTED_PFX] [char](4) NOT NULL,
	[CLDN_FVD_CUR_SER] [datetime] NOT NULL,
	[CLDN_MODEL_ENC_IND] [char](1) NOT NULL,
	[CLDN_PHOTO_ENC_IND] [char](1) NOT NULL,
	[CLDN_ENC_NO] [smallint] NOT NULL,
	[CLDN_OCC_ILL_IND] [char](1) NOT NULL,
	[CLDN_OCC_ILL_DT] [datetime] NOT NULL,
	[CLDN_ACD_DESC] [char](70) NOT NULL,
	[CLDN_INI_PROS_IND] [char](1) NOT NULL,
	[CLDN_PRI_PROS_IND] [char](1) NOT NULL,
	[CLDN_INI_PROS_DESC] [char](70) NOT NULL,
	[CLDN_PRI_PROS_DT] [datetime] NOT NULL,
	[CLDN_ORTHO_TX_IND] [char](1) NOT NULL,
	[CLDN_ORTHO_APP_DT] [datetime] NOT NULL,
	[CLDN_ORTHO_REM_APP] [smallint] NOT NULL,
	[CLDN_ORTHO_REM_CHG] [money] NOT NULL,
	[CLDN_PERIO_CHT_IND] [char](1) NOT NULL,
	[CLDN_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL
    )
GO


CREATE TABLE stage.CMC_CLEB_EOB_AMTS ( 
	[CLCL_ID] [char](12) NOT NULL,
	[EBCL_TYPE] [char](1) NOT NULL,
	[EBCL_YEAR_IND] [char](1) NOT NULL,
	[ACAC_ACC_NO] [smallint] NOT NULL,
	[EBCL_PFX_MAX] [char](4) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLEB_CUR_YEAR] [datetime] NOT NULL,
	[CLEB_MEAC_AMT1] [money] NOT NULL,
	[CLEB_MEAC_AMT2] [money] NOT NULL,
	[CLEB_FAAC_AMT1] [money] NOT NULL,
	[CLEB_FAAC_AMT2] [money] NOT NULL,
	[CLEB_FAAC_CTR1] [smallint] NOT NULL,
	[CLEB_LOCK_TOKEN] [smallint] NOT NULL,
 CONSTRAINT [CMCX_CLEB_PRIMARY] PRIMARY KEY CLUSTERED 
	(
		[CLCL_ID] ASC,
		[EBCL_TYPE] ASC,
		[EBCL_YEAR_IND] ASC,
		[ACAC_ACC_NO] ASC,
		[EBCL_PFX_MAX] ASC
	)
)
GO


CREATE TABLE [stage].[CMC_CLHP_HOSP](
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLHP_FAC_TYPE] [char](2) NOT NULL,
	[CLHP_BILL_CLASS] [char](1) NOT NULL,
	[CLHP_FREQUENCY] [char](1) NOT NULL,
	[CLHP_PRPR_ID_ADM] [char](12) NOT NULL,
	[CLHP_PRPR_ID_OTH1] [char](12) NOT NULL,
	[CLHP_PRPR_ID_OTH2] [char](12) NOT NULL,
	[CLHP_PRPR_ID_OPER] [char](12) NOT NULL,
	[CLHP_ADM_TYP] [char](2) NOT NULL,
	[CLHP_ADM_DT] [datetime] NOT NULL,
	[CLHP_DC_STAT] [char](2) NOT NULL,
	[CLHP_DC_DT] [datetime] NOT NULL,
	[CLHP_STAMENT_FR_DT] [datetime] NOT NULL,
	[CLHP_STAMENT_TO_DT] [datetime] NOT NULL,
	[CLHP_MED_REC_NO] [char](17) NOT NULL,
	[CLHP_IPCD_METH] [char](1) NOT NULL,
	[AGRG_ID] [char](4) NOT NULL,
	[CLHP_INPUT_AGRG_ID] [char](4) NOT NULL,
	[CLHP_ADM_HOUR_CD] [char](2) NOT NULL,
	[CLHP_ADM_SOURCE] [char](1) NOT NULL,
	[CLHP_DC_HOUR_CD] [char](2) NOT NULL,
	[CLHP_BIRTH_WGT] [smallint] NOT NULL,
	[CLHP_COVD_DAYS] [smallint] NOT NULL,
	[CLHP_ICD_QUAL_IND] [char](1) NOT NULL,
	[CLHP_PRPR_AD_NPI] [varchar](10) NOT NULL,
	[CLHP_PRPR_AD_TAX] [varchar](9) NOT NULL,
	[CLHP_PRPR_OP_NPI] [varchar](10) NOT NULL,
	[CLHP_PRPR_OP_TAX] [varchar](9) NOT NULL,
	[CLHP_PRPR_O1_NPI] [varchar](10) NOT NULL,
	[CLHP_PRPR_O1_TAX] [varchar](9) NOT NULL,
	[CLHP_PRPR_O2_NPI] [varchar](10) NOT NULL,
	[CLHP_PRPR_O2_TAX] [varchar](9) NOT NULL,
	[CLHP_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
	[SYS_LAST_UPD_DTM] [datetime] NULL,
	[SYS_USUS_ID] [varchar](48) NULL,
	[SYS_DBUSER_ID] [varchar](48) NULL,
 CONSTRAINT [CMCX_CLHP_PRIMARY] PRIMARY KEY NONCLUSTERED 
		(
			[CLCL_ID] ASC
		)
) ON [PRIMARY]
GO


CREATE TABLE [stage].[CMC_CLMD_DIAG](
	[CLCL_ID] [char](12) NOT NULL,
	[CLMD_TYPE] [char](2) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[IDCD_ID] [varchar](10) NOT NULL,
	[CLMD_POA_IND] [char](1) NOT NULL,
	[IDCD_ID_SUB] [varchar](10) NOT NULL,
	[IDCD_ID_TRANS] [varchar](10) NOT NULL,
	[CLMD_IDCD_MAN_IND] [char](1) NOT NULL,
	[CLMD_LOCK_TOKEN] [smallint] NOT NULL,
 CONSTRAINT [CMCX_CLMD_PRIMARY] PRIMARY KEY NONCLUSTERED 
(
	[CLCL_ID] ASC,
	[CLMD_TYPE] ASC
)
) ON [PRIMARY]
GO


CREATE TABLE [stage].[CMC_CLMI_MISC](
	[CLCL_ID] [char](12) NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLMI_ITS_SCCF_NO] [char](17) NOT NULL,
	[CLMI_ITS_FEE] [money] NOT NULL,
	[CLMI_ITS_AMT] [money] NOT NULL,
	[CLMI_ITS_CLM_ID] [char](2) NOT NULL,
	[CLMI_ITS_ADM_AMT] [money] NOT NULL,
	[CLMI_ITS_SUB_TYPE] [char](1) NOT NULL,
	[CLMI_ITS_CUR_STS] [char](2) NOT NULL,
	[CLMI_ITS_SB_ID_ACT] [char](17) NOT NULL,
	[CLMI_ITS_NPOS_IND] [char](1) NOT NULL,
	[CLMI_OUTLAB_AMT] [money] NOT NULL,
	[CLMI_ITS_FUNC_CD] [char](2) NOT NULL,
	[CLMI_XREF_SCCF_NO] [char](17) NOT NULL,
	[CLMI_ADJ_RECD_DT] [datetime] NOT NULL,
	[CLMI_ADJ_RSN_CD] [char](3) NOT NULL,
	[CLMI_ITS_SBSB_ID] [char](17) NOT NULL,
	[CLMI_HOST_PLAN_CD] [char](3) NOT NULL,
	[CLMI_LOCAL_PLAN_CD] [char](3) NOT NULL,
	[CLMI_PRCS_SITE_CD] [char](3) NOT NULL,
	[CLMI_PLAN_PAYER_CD] [char](1) NOT NULL,
	[CLMI_PRCE_METH] [char](2) NOT NULL,
	[CLMI_PRCE_PRI_RULE] [char](6) NOT NULL,
	[CLMI_PRCE_SEC_RULE] [char](6) NOT NULL,
	[CLMI_DELIVERY_METH] [char](1) NOT NULL,
	[CLMI_PROGRAM_CODE] [char](1) NOT NULL,
	[CLMI_SUPP_DISC_AMT] [money] NOT NULL,
	[ITPC_ID] [char](8) NOT NULL,
	[CLMI_HOME_PLAN_CD] [char](3) NOT NULL,
	[CLMI_INVEST_IND] [char](1) NOT NULL,
	[CLMI_INVEST_DAYS] [smallint] NOT NULL,
	[CLMI_CARVEOUT_IND] [char](1) NOT NULL,
	[CLMI_CARVEOUT_DAYS] [smallint] NOT NULL,
	[CLMI_INTL_CD] [char](1) NOT NULL,
	[CLMI_SURCHG_AMT] [money] NOT NULL,
	[CLMI_NAT_OOA_CD] [char](1) NOT NULL,
	[CLMI_PMT_RSTRC_IND] [char](1) NOT NULL,
	[CLMI_ADJ_SF_IND] [char](1) NOT NULL,
	[CLMI_SP_ROOM_RATE] [money] NOT NULL,
	[CLMI_PVT_ROOM_RATE] [money] NOT NULL,
	[CLMI_PER_DIEM_RATE] [money] NOT NULL,
	[CLMI_CASE_ALLW_AMT] [money] NOT NULL,
	[CLMI_ASSIGN_BN_IND] [char](1) NOT NULL,
	[CLMI_CFA_DISP_DT] [datetime] NOT NULL,
	[CLMI_PCT_FCTR] [money] NOT NULL,
	[CLMI_ITS_CL_TYPE] [char](2) NOT NULL,
	[CLMI_ATTACH_IND] [char](1) NOT NULL,
	[CLMI_INVEST_BEG_DT] [datetime] NOT NULL,
	[CLMI_INVEST_END_DT] [datetime] NOT NULL,
	[CLMI_CARVE_BEG_DT] [datetime] NOT NULL,
	[CLMI_CARVE_END_DT] [datetime] NOT NULL,
	[CLMI_SPPQ_IND] [char](1) NOT NULL,
	[CLMI_PERF_POS_IND] [char](1) NOT NULL,
	[CLMI_ICALC_DIS_AMT] [money] NOT NULL,
	[CLMI_POS_PRC_IND] [char](3) NOT NULL,
	[CLMI_LINE_BUS_CD] [char](1) NOT NULL,
	[CLMI_ECR_CD] [char](1) NOT NULL,
	[CLMI_835_IND] [char](1) NOT NULL,
	[CLMI_MPPQ_ASGN] [char](1) NOT NULL,
	[CLMI_MPPQ_UNASGN] [char](1) NOT NULL,
	[CLMI_ASO_IND] [char](1) NOT NULL,
	[CLMI_WORK_COMP_IND] [char](1) NOT NULL,
	[CLMI_OPL_PR_ARG_CD] [char](1) NOT NULL,
	[CLMI_STRLN_ADJ_IND] [char](1) NOT NULL,
	[CLMI_DF_CHK_DT] [datetime] NOT NULL,
	[CLMI_DF_CHK_NUM] [char](10) NOT NULL,
	[CLMI_ESTIMATE_IND] [char](1) NOT NULL,
	[CLMI_BOID] [char](4) NOT NULL,
	[CLMI_PROF_BILL_TYP] [char](3) NOT NULL,
	[CLMI_PAT_SIGN_SRCE] [char](1) NOT NULL,
	[CLMI_ADDL_DATA] [varchar](255) NOT NULL,
	[CLMI_LOCK_TOKEN] [smallint] NOT NULL,
	[ATXR_SOURCE_ID] [datetime] NOT NULL,
 CONSTRAINT [CMCX_CLMI_PRIMARY] PRIMARY KEY NONCLUSTERED 
(
	[CLCL_ID] ASC
)
) ON [PRIMARY]
GO


CREATE TABLE stage.CMC_CLST_STATUS ( 
	[CLCL_ID] [char](12) NOT NULL,
	[CLST_SEQ_NO] [smallint] NOT NULL,
	[MEME_CK] [int] NOT NULL,
	[CLST_STS] [char](2) NOT NULL,
	[CLMI_ITS_CUR_STS] [char](2) NOT NULL,
	[USUS_ID] [char](10) NOT NULL,
	[CLST_STS_DTM] [datetime] NOT NULL,
	[CLST_MCTR_REAS] [char](4) NOT NULL,
	[CLST_USID_ROUTE] [char](10) NOT NULL,
	[CLST_LOCK_TOKEN] [smallint] NOT NULL
    )
GO

--DROP TABLE stage.CDS_MDTL_MEMB_DTL
CREATE TABLE stage.CDS_MDTL_MEMB_DTL ( 
	[MEME_CK] [int] NOT NULL,
	[MDTL_EARN_DT] [datetime] NOT NULL,
	[CRBD_BAT_ID] [char](8) NOT NULL,
	[CRME_CR_PR_ID] [char](12) NOT NULL,
	[CRPL_POOL_ID] [char](12) NOT NULL,
	[CRFD_FUND_ID] [char](4) NOT NULL,
	[CRME_SEQ_NO] [smallint] NOT NULL,
	[LOBD_ID] [char](4) NOT NULL,
	[CRME_CR_PR_TYPE] [char](1) NOT NULL,
	[CRME_FUND_AMT] [money] NOT NULL,
	[CRME_COV_FROM_DT] [datetime] NOT NULL,
	[CRME_ADJ_PER] [smallint] NOT NULL,
	[CRME_FUND_RATE] [money] NOT NULL,
	[CRME_FUND_PCT] [int] NOT NULL,
	[CRME_CELL_RATE] [money] NOT NULL,
	[CRME_ME_MONTHS] [money] NOT NULL,
	[CRFS_SCHD_ID] [char](12) NOT NULL,
	[CRFD_DESC] [char](70) NOT NULL,
	[MDTL_PERIOD_IND] [char](1) NOT NULL,
	[MDTL_PAY_DT] [datetime] NOT NULL,
	[CRME_PYMT_METH_IND] [char](1) NOT NULL,
	[CRME_PRORATE_RULE] [char](1) NOT NULL,
	[CRME_PAYEE_PR_ID] [char](12) NOT NULL,
	[CRME_PRPR_ID] [char](12) NOT NULL,
	[MDTL_PRPR_NAME] [varchar](55) NOT NULL,
	[MDTL_PRPR_ADDR1] [varchar](40) NOT NULL,
	[MDTL_PRPR_ADDR2] [varchar](40) NOT NULL,
	[MDTL_PRPR_ADDR3] [varchar](40) NOT NULL,
	[MDTL_PRPR_CITY] [varchar](19) NOT NULL,
	[MDTL_PRPR_STATE] [char](2) NOT NULL,
	[MDTL_PRPR_ZIP] [char](11) NOT NULL,
	[MDTL_PRPR_CTRY_CD] [char](4) NOT NULL,
	[MDTL_PRPR_PHONE] [char](20) NOT NULL,
	[MDTL_PRPR_PHON_EXT] [char](4) NOT NULL,
	[NWNW_ID] [char](12) NOT NULL,
	[CSPI_ID] [char](8) NOT NULL,
	[PDPD_ID] [char](8) NOT NULL,
	[PDDS_MCTR_BCAT] [char](4) NOT NULL,
	[MEME_FIRST_NAME] [varchar](15) NOT NULL,
	[MEME_LAST_NAME] [varchar](35) NOT NULL,
	[MEME_MID_INIT] [char](1) NOT NULL,
	[MDTL_MEME_ADDR1] [varchar](40) NOT NULL,
	[MDTL_MEME_ADDR2] [varchar](40) NOT NULL,
	[MDTL_MEME_ADDR3] [varchar](40) NOT NULL,
	[MDTL_MEME_CITY] [varchar](19) NOT NULL,
	[MDTL_MEME_STATE] [char](2) NOT NULL,
	[MDTL_MEME_ZIP] [char](11) NOT NULL,
	[MDTL_MEME_CTRY_CD] [char](4) NOT NULL,
	[MDTL_MEME_PHONE] [char](20) NOT NULL,
	[MDTL_MEME_PHON_EXT] [char](4) NOT NULL,
	[MEME_ORIG_EFF_DT] [datetime] NOT NULL,
	[MEME_BIRTH_DT] [datetime] NOT NULL,
	[MEME_REL] [char](1) NOT NULL,
	[MEME_SFX] [smallint] NOT NULL,
	[MEME_SEX] [char](1) NOT NULL,
	[MEME_SSN] [char](9) NOT NULL,
	[MEME_HICN] [char](12) NOT NULL,
	[SBSB_ID] [char](9) NOT NULL,
	[SBSB_FIRST_NAME] [varchar](15) NOT NULL,
	[SBSB_LAST_NAME] [varchar](35) NOT NULL,
	[SBSB_MID_INIT] [char](1) NOT NULL,
	[MEPR_PRPR_ID] [char](12) NOT NULL,
	[PRPR_NAME] [varchar](55) NOT NULL,
	[MEPR_EFF_DT] [datetime] NOT NULL,
	[GRGR_CK] [int] NOT NULL,
	[GRGR_ID] [char](8) NOT NULL,
	[GRGR_NAME] [varchar](50) NOT NULL,
	[SGSG_ID] [char](4) NOT NULL,
	[SGSG_NAME] [varchar](50) NOT NULL,
	[CKPY_REF_ID] [char](16) NOT NULL,
	[SBIH_SBSB_ID_ORIG] [char](9) NOT NULL,
	[MDTL_CR_PR_NPI] [char](10) NOT NULL,
	[MDTL_PAYEE_PR_NPI] [char](10) NOT NULL,
	[MDTL_PRPR_NPI] [char](10) NOT NULL,
	[MCRL_MEME_CREL_CD] [char](2) NOT NULL,
	[MCRL_CREL_DESC] [varchar](30) NOT NULL,
	[MDTL_LOCK_TOKEN] [smallint] NOT NULL,
	[LAST_RUN_DATE] [datetime] NOT NULL
--, 
-- CONSTRAINT [CDSX_MDTL_PRIMARY] PRIMARY KEY CLUSTERED 
--	(
--		[MEME_CK] ASC,
--		[MDTL_EARN_DT] ASC,
--		[CRBD_BAT_ID] ASC,
--		[CRME_CR_PR_ID] ASC,
--		[CRPL_POOL_ID] ASC,
--		[CRFD_FUND_ID] ASC,
--		[CRME_SEQ_NO] ASC,
--		[LAST_RUN_DATE] ASC
--	)
)
GO

CREATE INDEX IX_MDTL_LASTRUNDATE ON stage.CDS_MDTL_MEMB_DTL (LAST_RUN_DATE ASC)
GO


--DROP TABLE stage.ZZ_WORKING_HUM_EMAIL
CREATE TABLE stage.ZZ_WORKING_HUM_EMAIL
(
	MEME_CK int NOT NULL,
	EXTU_ID char(15) NOT NULL,
	SYSUSERID int NOT NULL,
	EMAIL varchar(50) NULL,
	FacetsHumMatch varchar(13) NOT NULL,
	HUM_EMAIL_DT datetime NULL
)
GO

CREATE INDEX IX_ZZ_WORKING_HUM_EMAIL_MEME_CK ON stage.ZZ_WORKING_HUM_EMAIL (MEME_CK ASC)
GO

--DROP TABLE stage.AA_CMC_SBAD_ADDR_HISTORICAL
CREATE TABLE stage.AA_CMC_SBAD_ADDR_HISTORICAL
(
	SBSB_CK int NULL,
	SBAD_TYPE char(1) NULL,
	GRGR_CK int NULL,
	SBAD_ADDR1 char(40) NULL,
	SBAD_ADDR2 char(40) NULL,
	SBAD_ADDR3 char(40) NULL,
	SBAD_CITY char(19) NULL,
	SBAD_STATE char(2) NULL,
	SBAD_ZIP char(11) NULL,
	SBAD_COUNTY char(20) NULL,
	SBAD_CTRY_CD char(4) NULL,
	SBAD_PHONE char(20) NULL,
	SBAD_PHONE_EXT char(4) NULL,
	SBAD_FAX char(20) NULL,
	SBAD_FAX_EXT char(4) NULL,
	SBAD_EMAIL char(40) NULL,
	SBAD_CITY_XLOW char(8) NULL,
	SBAD_LOCK_TOKEN smallint NULL,
	ATXR_SOURCE_ID datetime NULL,
	SYS_LAST_UPD_DTM datetime NULL,
	SYS_USUS_ID varchar(48) NULL,
	SYS_DBUSER_ID varchar(48) NULL,
	SBAD_EFF_DT datetime NULL,
	SBAD_TERM_DT datetime NULL,
	LAST_UPDATE_DTM datetime NULL
) 
GO


CREATE TABLE [stage].[CMS_DDPS_P2P_PAYABLE_ContractOfRecord](
	[CMS_DDPS_P2P_PAYABLE_ContractOfRecordID] [bigint] NOT NULL,
	[RecordIDHeader] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[ContractNo] [nvarchar](5) NULL,
	[FileID] [nvarchar](16) NULL,
	[ProdTestInd] [nvarchar](4) NULL,
	[AsOfYear] [nvarchar](4) NULL,
	[AsOfMonth] [nvarchar](2) NULL,
	[DDPSSystemDateTime] [datetime] NULL,
	[DDPSReportID] [nvarchar](5) NULL,
	[Filler1Header] [nvarchar](452) NULL,
	[DurgCoverageStatusCode] [nvarchar](1) NULL,
	[BeneficiaryCount] [bigint] NULL,
	[Filler1Trailer] [nvarchar](9) NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCPPAmount] [money] NULL,
	[DetRecordTotal] [nchar](10) NULL,
	[CurrentMonthP2PAmountDueToAllSubmittingContracts] [money] NULL,
	[Filler2Trailer] [nvarchar](384) NULL,
	[LoadDate] [datetime] NULL,
	[CMSFileName] [nvarchar](255) NULL,
	[RecordIDTrailer] [nvarchar](3) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_PAYABLE_ContractOfRecord] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_PAYABLE_ContractOfRecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE TABLE [stage].[CMS_DDPS_P2P_PAYABLE_SubmittingContract](
	[CMS_DDPS_P2P_PAYABLE_SubmittingContractID] [bigint] NOT NULL,
	[CMS_DDPS_P2P_PAYABLE_ContractOfRecordID] [bigint] NULL,
	[RecordIDHeader] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[ContractNo] [nvarchar](5) NULL,
	[Filler1Header] [nvarchar](3) NULL,
	[FileID] [nvarchar](16) NULL,
	[ProdTestInd] [nvarchar](4) NULL,
	[AsOfYear] [nvarchar](4) NULL,
	[AsOfMonth] [nvarchar](2) NULL,
	[DDPSSystemDateTime] [datetime] NULL,
	[DDPSReportID] [nvarchar](5) NULL,
	[Filler2Header] [nvarchar](449) NULL,
	[RecordIDTrailer] [nvarchar](3) NULL,
	[Filler1Trailer] [nvarchar](3) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[BeneficiaryCount] [bigint] NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCPPAmount] [money] NULL,
	[DetRecordTotal] [nchar](10) NULL,
	[CurrentMonthP2PAmountDueToAllSubmittingContracts] [money] NULL,
	[Filler2Trailer] [nvarchar](390) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_PAYABLE_SubmittingContract] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_PAYABLE_SubmittingContractID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_SubmittingContract]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_SubmittingContract_CMS_DDPS_P2P_PAYABLE_ContractOfRecord] FOREIGN KEY([CMS_DDPS_P2P_PAYABLE_ContractOfRecordID])
REFERENCES [stage].[CMS_DDPS_P2P_PAYABLE_ContractOfRecord] ([CMS_DDPS_P2P_PAYABLE_ContractOfRecordID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_SubmittingContract] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_SubmittingContract_CMS_DDPS_P2P_PAYABLE_ContractOfRecord]
GO

CREATE TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail](
	[CMS_DDPS_P2P_PAYABLE_DetailID] [bigint] NOT NULL,
	[CMS_DDPS_P2P_PAYABLE_SubmittingContractID] [bigint] NULL,
	[CMS_DDPS_P2P_PAYABLE_ContractOfRecordID] [bigint] NULL,
	[RecordID] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[CurrentCMSHICN] [nvarchar](20) NULL,
	[LastSubmittedHICN] [nvarchar](20) NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCCPPAmount] [money] NULL,
	[P2PContract] [nvarchar](5) NULL,
	[CurrentMonthP2PAmount] [money] NULL,
	[Filler1] [nvarchar](372) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_PAYABLE_Detail] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_PAYABLE_DetailID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_Detail_CMS_DDPS_P2P_PAYABLE_ContractOfRecord] FOREIGN KEY([CMS_DDPS_P2P_PAYABLE_ContractOfRecordID])
REFERENCES [stage].[CMS_DDPS_P2P_PAYABLE_ContractOfRecord] ([CMS_DDPS_P2P_PAYABLE_ContractOfRecordID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_Detail_CMS_DDPS_P2P_PAYABLE_ContractOfRecord]
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_Detail_CMS_DDPS_P2P_PAYABLE_SubmittingContract] FOREIGN KEY([CMS_DDPS_P2P_PAYABLE_SubmittingContractID])
REFERENCES [stage].[CMS_DDPS_P2P_PAYABLE_SubmittingContract] ([CMS_DDPS_P2P_PAYABLE_SubmittingContractID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_PAYABLE_Detail] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_PAYABLE_Detail_CMS_DDPS_P2P_PAYABLE_SubmittingContract]
GO




CREATE TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_SubmittingContract](
	[CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID] [bigint] NOT NULL,
	[RecordIDHeader] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[ContractNo] [nvarchar](5) NULL,
	[FileID] [nvarchar](16) NULL,
	[ProdTestInd] [nvarchar](4) NULL,
	[AsOfYear] [nvarchar](4) NULL,
	[AsOfMonth] [nvarchar](2) NULL,
	[DDPSSystemDateTime] [datetime] NULL,
	[DDPSReportID] [nvarchar](5) NULL,
	[Filler1Header] [nvarchar](452) NULL,
	[RecordIDTrailer] [nvarchar](3) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[BeneficiaryCount] [bigint] NULL,
	[Filler1Trailer] [nvarchar](3) NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCPPAmount] [money] NULL,
	[DetRecordTotal] [nchar](10) NULL,
	[CurrentMonthP2PAmountDueToAllSubmittingContracts] [money] NULL,
	[Filler2Trailer] [nvarchar](390) NULL,
	[LoadDate] [datetime] NULL,
	[CMSFileName] [nvarchar](255) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO



CREATE TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord](
	[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID] [bigint] NOT NULL,
	[CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID] [bigint] NOT NULL,
	[RecordIDHeader] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[ContractNo] [nvarchar](5) NULL,
	[Filler1Header] [nvarchar](3) NULL,
	[FileID] [nvarchar](16) NULL,
	[ProdTestInd] [nvarchar](4) NULL,
	[AsOfYear] [nvarchar](4) NULL,
	[AsOfMonth] [nvarchar](2) NULL,
	[DDPSSystemDateTime] [datetime] NULL,
	[DDPSReportID] [nvarchar](5) NULL,
	[Filler2Header] [nvarchar](452) NULL,
	[RecordIDTrailer] [nvarchar](3) NULL,
	[Filler1Trailer] [nvarchar](9) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[BeneficiaryCount] [bigint] NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCPPAmount] [money] NULL,
	[DetRecordTotal] [nchar](10) NULL,
	[CurrentMonthP2PAmountDueFromAllSubmittingPlansOfRecord] [money] NULL,
	[Filler2Trailer] [nvarchar](384) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] FOREIGN KEY([CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID])
REFERENCES [stage].[CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] ([CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract]
GO


CREATE TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail](
	[CMS_DDPS_P2P_RECEIVABLE_DetailID] [bigint] NOT NULL,
	[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID] [bigint] NULL,
	[CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID] [bigint] NULL,
	[RecordID] [nvarchar](3) NULL,
	[SequenceNo] [nvarchar](7) NULL,
	[DrugCoverageStatusCode] [nvarchar](1) NULL,
	[CurrentCMSHICN] [nvarchar](20) NULL,
	[LastSubmittedHICN] [nvarchar](20) NULL,
	[LastSubmittedCardholderID] [nvarchar](20) NULL,
	[CurrentMonthGDCBAmount] [money] NULL,
	[CurrentMonthGDCAAmount] [money] NULL,
	[CurrentMonthTotalGrossDrugCost] [money] NULL,
	[CurrentMonthLICSAmount] [money] NULL,
	[CurrentMonthCCPPAmount] [money] NULL,
	[CurrentMonthP2PAmount] [money] NULL,
	[Filler1] [nvarchar](372) NULL,
 CONSTRAINT [PK_CMS_DDPS_P2P_RECEIVABLE_Detail] PRIMARY KEY CLUSTERED 
(
	[CMS_DDPS_P2P_RECEIVABLE_DetailID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_Detail_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord] FOREIGN KEY([CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID])
REFERENCES [stage].[CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord] ([CMS_DDPS_P2P_RECEIVABLE_ContractOfRecordID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_Detail_CMS_DDPS_P2P_RECEIVABLE_ContractOfRecord]
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail]  WITH CHECK ADD  CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_Detail_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] FOREIGN KEY([CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID])
REFERENCES [stage].[CMS_DDPS_P2P_RECEIVABLE_SubmittingContract] ([CMS_DDPS_P2P_RECEIVABLE_SubmittingContractID])
GO

ALTER TABLE [stage].[CMS_DDPS_P2P_RECEIVABLE_Detail] CHECK CONSTRAINT [FK_CMS_DDPS_P2P_RECEIVABLE_Detail_CMS_DDPS_P2P_RECEIVABLE_SubmittingContract]
GO



IF OBJECT_ID('HPXR_STAGE.[stage].[CMC_MEPR_PRIM_PROV_MMF_ACTION]', 'U') IS NOT NULL
	DROP TABLE HPXR_STAGE.[stage].[CMC_MEPR_PRIM_PROV_MMF_ACTION]
GO

CREATE TABLE HPXR_STAGE.[stage].[CMC_MEPR_PRIM_PROV_MMF_ACTION](
	[MEME_CK] [int] NOT NULL,
	[MEPR_PCP_TYPE] [char](2) NOT NULL,
	[MEPR_EFF_DT] [datetime] NOT NULL,
	[MEPR_TERM_DT] [datetime] NOT NULL,
	[GRGR_CK] [int] NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[H_ACTION_CD] [varchar](7) NOT NULL,
	[H_ACTION_DT] [datetime] NOT NULL
) ON [PRIMARY]
GO


IF OBJECT_ID('HPXR_STAGE.[stage].[CMC_PRER_RELATION_MMF_ACTION]', 'U') IS NOT NULL
	DROP TABLE HPXR_STAGE.[stage].[CMC_PRER_RELATION_MMF_ACTION]
GO

CREATE TABLE HPXR_STAGE.[stage].[CMC_PRER_RELATION_MMF_ACTION](
	[PRPR_ID] [char](12) NOT NULL,
	[PRER_PRPR_ENTITY] [char](1) NOT NULL,
	[PRER_EFF_DT] [datetime] NOT NULL,
	[PRER_TERM_DT] [datetime] NOT NULL,
	--[PRER_MCTR_TRSN] [char](4) NOT NULL,
	[PRER_PRPR_ID] [char](12) NOT NULL,
	--[MCRV_REL_VALUE_CD] [char](2) NOT NULL,
	--[PRER_REL_VAL_IND] [char](1) NOT NULL,
	--[PRER_LOCK_TOKEN] [smallint] NOT NULL,
	--[ATXR_SOURCE_ID] [datetime] NOT NULL,
	--[SYS_LAST_UPD_DTM] [datetime] NULL,
	--[SYS_USUS_ID] [varchar](48) NULL,
	--[SYS_DBUSER_ID] [varchar](48) NULL,
	[H_ACTION_CD] [varchar](7) NOT NULL,
	[H_ACTION_DT] [datetime] NOT NULL
) ON [PRIMARY]
GO


IF OBJECT_ID('HPXR_STAGE.[stage].[MEPR_MMF_NEW]', 'U') IS NOT NULL
	DROP TABLE HPXR_STAGE.[stage].[MEPR_MMF_NEW]
GO

CREATE TABLE HPXR_STAGE.[stage].[MEPR_MMF_NEW](
	[YEARMONTH] integer NOT NULL,
	[MEM_KEY] integer NOT NULL,
	[GRP_SUBGRP_KEY] integer NOT NULL,
	[PROV_KEY_PCP] integer NOT NULL,
	[PROV_KEY_PCPGROUP] integer NOT NULL
	
) ON [PRIMARY]
GO

IF OBJECT_ID('HPXR_STAGE.[stage].[MEPR_MMF_ORPHAN]', 'U') IS NOT NULL
	DROP TABLE HPXR_STAGE.[stage].[MEPR_MMF_ORPHAN]
GO

CREATE TABLE HPXR_STAGE.[stage].[MEPR_MMF_ORPHAN](
	[YEARMONTH] integer NOT NULL,
	[MEM_KEY] integer NOT NULL,
	[GRP_SUBGRP_KEY] integer NOT NULL
	
) ON [PRIMARY]
GO


IF OBJECT_ID('HPXR_STAGE.[stage].[PRER_MMF_NEW]', 'U') IS NOT NULL
	DROP TABLE HPXR_STAGE.[stage].[PRER_MMF_NEW]
GO

CREATE TABLE HPXR_STAGE.[stage].[PRER_MMF_NEW](
	[YEARMONTH] integer NOT NULL,
	[PROV_KEY_PCP] integer NOT NULL,
	[PROV_KEY_PCPGROUP] integer NOT NULL
	
) ON [PRIMARY]
GO


IF OBJECT_ID('HPXR_STAGE.[stage].[PRER_MMF_ORHPAN]', 'U') IS NOT NULL
	DROP TABLE HPXR_STAGE.[stage].[PRER_MMF_ORHPAN]
GO

CREATE TABLE HPXR_STAGE.[stage].[PRER_MMF_ORHPAN](
	[YEARMONTH] integer NOT NULL,
	[PROV_KEY_PCP] integer NOT NULL,
	[PROV_KEY_PCPGROUP] integer NOT NULL
	
) ON [PRIMARY]
GO

IF OBJECT_ID('[stage].[CMC_MEPV_PROV_MMF_ACTION]', 'U') IS NOT NULL
	DROP TABLE [stage].[CMC_MEPV_PROV_MMF_ACTION]
GO

CREATE TABLE [stage].[CMC_MEPV_PROV_MMF_ACTION](
	[MEME_CK] [int] NOT NULL,
	[MEPV_MCTR_PTYP] [char](4) NOT NULL,
	[MEPV_EFF_DT] [datetime] NOT NULL,
	[MEPV_TERM_DT] [datetime] NOT NULL,
	[GRGR_CK] [int] NOT NULL,
	[PRPR_ID] [char](12) NOT NULL,
	[H_ACTION_CD] [varchar](7) NOT NULL,
	[H_ACTION_DT] [datetime] NOT NULL
) ON [PRIMARY]
GO

IF OBJECT_ID('[stage].[MEPV_MMF_NEW]', 'U') IS NOT NULL
	DROP TABLE [stage].[MEPV_MMF_NEW]
GO

CREATE TABLE [stage].[MEPV_MMF_NEW](
	[YEARMONTH] integer NOT NULL,
	[MEM_KEY] integer NOT NULL,
	[GRP_SUBGRP_KEY] integer NOT NULL,
	[ATTRIB_PROV_KEY_PCP] integer NOT NULL,
	[ATTRIB_PROV_KEY_PCPGROUP] integer NOT NULL
	
) ON [PRIMARY]
GO

IF OBJECT_ID('[stage].[MEPV_MMF_ORPHAN]', 'U') IS NOT NULL
	DROP TABLE [stage].[MEPV_MMF_ORPHAN]
GO

CREATE TABLE [stage].[MEPV_MMF_ORPHAN](
	[YEARMONTH] integer NOT NULL,
	[MEM_KEY] integer NOT NULL,
	[GRP_SUBGRP_KEY] integer NOT NULL
	
) ON [PRIMARY]
GO