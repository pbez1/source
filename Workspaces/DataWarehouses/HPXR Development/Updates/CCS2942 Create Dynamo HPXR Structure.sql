
/*

Script: CCS942 Create Dynamo HPXR Structure.SQL
Developer:  Mikael Stadden/Jody Pilsworth
Date:  1/14/2014

Purpose:  Script to create the HPXR_STAGE Dynamo tables for reporting

Change Log:
1/14/2014	JEP	Created
1/16/2014	JEP	Added additional tables (one populated from Dynamo view e_pstore);
				Added additional views;
				Added indexes

*/


USE [HPXR_STAGE]
GO


/*********************************************
	STEP 1: Drop tables/views if they exist
**********************************************/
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


/*********************************************
	STEP 1.1: Prep - create required schema
**********************************************/

IF  EXISTS (SELECT * FROM sys.schemas WHERE name = N'ct')
DROP SCHEMA [ct]
GO
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'ct')
EXEC sys.sp_executesql N'CREATE SCHEMA [ct] AUTHORIZATION [dbo]'
GO



/*********************************************
	STEP 2: Create CaseTrakker Tables
**********************************************/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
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

SET ANSI_PADDING OFF
GO

/*********************************************
	STEP 3: Create CaseTrakker Views
**********************************************/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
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


/*********************************************
	STEP 4: Creating Table Indexes
**********************************************/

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


----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_case') AND NAME ='ix_case_ctype_id')
----    DROP INDEX ix_case_ctype_id ON ct.ct_case;
----GO
----CREATE NONCLUSTERED INDEX [ix_case_ctype_id] ON [ct].[ct_case]
----(
----	[ctype_id] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_case') DROP INDEX XIF1_ct_case ON ct.ct_case;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_case') CREATE NONCLUSTERED INDEX XIF1_ct_case ON ct.ct_case (ctype_id ASC);


---- ct_entit Indexes
---- ================

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_entit') AND NAME ='id_entit')
----    DROP INDEX id_entit ON ct.ct_entit;
----GO
----CREATE UNIQUE CLUSTERED INDEX [id_entit] ON [ct].[ct_entit]
----(
----	[ct_id] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_entit') DROP INDEX XIF1_ct_entit ON ct.ct_entit;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_entit') CREATE NONCLUSTERED INDEX XIF1_ct_entit ON ct.ct_entit (ct_id ASC);

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_entit') AND NAME ='ix_entit_entity_tag')
----    DROP INDEX ix_entit_entity_tag ON ct.ct_entit;
----GO
----CREATE NONCLUSTERED INDEX [ix_entit_entity_tag] ON [ct].[ct_entit]
----(
----	[entity_tag] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_entit') DROP INDEX XIF2_ct_entit ON ct.ct_entit;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_entit') CREATE NONCLUSTERED INDEX XIF2_ct_entit ON ct.ct_entit (entity_tag ASC);

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_entit') AND NAME ='ix_entit_etype_id')
----    DROP INDEX ix_entit_etype_id ON ct.ct_entit;
----GO
----CREATE NONCLUSTERED INDEX [ix_entit_etype_id] ON [ct].[ct_entit]
----(
----	[etype_id] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3_ct_entit') DROP INDEX XIF3_ct_entit ON ct.ct_entit;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3_ct_entit') CREATE NONCLUSTERED INDEX XIF3_ct_entit ON ct.ct_entit (etype_id ASC);

---- ct_note Indexes
---- ===============

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_note') AND NAME ='ix_contact_id')
----    DROP INDEX ix_contact_id ON ct.ct_note;
----GO
----CREATE NONCLUSTERED INDEX [ix_contact_id] ON [ct].[ct_note]
----(
----	[contact_id] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_note') DROP INDEX XIF1_ct_note ON ct.ct_note;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_note') CREATE NONCLUSTERED INDEX XIF1_ct_note ON ct.ct_note (contact_id ASC);

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_note') AND NAME ='ix_note_item_when')
----    DROP INDEX ix_note_item_when ON ct.ct_note;
----GO
----CREATE NONCLUSTERED INDEX [ix_note_item_when] ON [ct].[ct_note]
----(
----	[item_when] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_note') DROP INDEX XIF2_ct_note ON ct.ct_note;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_note') CREATE NONCLUSTERED INDEX XIF2_ct_note ON ct.ct_note (item_when ASC);

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_note') AND NAME ='ix_note_ntype_id')
----    DROP INDEX ix_note_ntype_id ON ct.ct_note;
----GO
----CREATE NONCLUSTERED INDEX [ix_note_ntype_id] ON [ct].[ct_note]
----(
----	[ntype_id] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3_ct_note') DROP INDEX XIF3_ct_note ON ct.ct_note;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF3_ct_note') CREATE NONCLUSTERED INDEX XIF3_ct_note ON ct.ct_note (ntype_id ASC);


---- ct_pstor Indexes
---- ================

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_pstor') AND NAME ='ix_pstor_ptype_id')
----    DROP INDEX ix_pstor_ptype_id ON ct.ct_pstor;
----GO
----CREATE NONCLUSTERED INDEX [ix_pstor_ptype_id] ON [ct].[ct_pstor]
----(
----	[ptype_id] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_pstor') DROP INDEX XIF1_ct_pstor ON ct.ct_pstor;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_pstor') CREATE NONCLUSTERED INDEX XIF1_ct_pstor ON ct.ct_pstor (ptype_id ASC);

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_pstor') AND NAME ='ix_pstor_source_id')
----    DROP INDEX ix_pstor_source_id ON ct.ct_pstor;
----GO
----CREATE CLUSTERED INDEX [ix_pstor_source_id] ON [ct].[ct_pstor]
----(
----	[source_id] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_pstor') DROP INDEX XIF2_ct_pstor ON ct.ct_pstor;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_pstor') CREATE NONCLUSTERED INDEX XIF2_ct_pstor ON ct.ct_pstor (source_id ASC);


---- ct_rstor Indexes
---- ================

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_rstor') AND NAME ='ix_rstor_source_id')
----    DROP INDEX ix_rstor_source_id ON ct.ct_rstor;
----GO
----CREATE CLUSTERED INDEX [ix_rstor_source_id] ON [ct].[ct_rstor]
----(
----	[source_id] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_rstor') DROP INDEX XIF1_ct_rstor ON ct.ct_rstor;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF1_ct_rstor') CREATE NONCLUSTERED INDEX XIF1_ct_rstor ON ct.ct_rstor (source_id ASC);

----IF EXISTS(SELECT * FROM sys.indexes WHERE object_id = object_id('ct.ct_rstor') AND NAME ='ix_rstor_rtype_id')
----    DROP INDEX ix_rstor_rtype_id ON ct.ct_rstor;
----GO
----CREATE NONCLUSTERED INDEX [ix_rstor_rtype_id] ON [ct].[ct_rstor]
----(
----	[rtype_id] ASC
----)
----GO
--IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_rstor') DROP INDEX XIF2_ct_rstor ON ct.ct_rstor;
--IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'XIF2_ct_rstor') CREATE NONCLUSTERED INDEX XIF2_ct_rstor ON ct.ct_rstor (rtype_id ASC);



/* 1/15 JEP Commenting out for the moment


/*********************************************
	STEP 5: Grant security to tables and views
**********************************************/
DECLARE @objs TABLE (RowID int not null primary key identity(1,1), obj_name varchar(100))
INSERT INTO @objs (obj_name) SELECT 'ct.cs_obj'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_case'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_group'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_note'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_pak'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_phist'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_plink'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_ptype'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_rhist'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_rlink'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_rstor'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_sched'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_shist'
INSERT INTO @objs (obj_name) SELECT 'ct.ct_type'
INSERT INTO @objs (obj_name) SELECT 'ct.vwct_entit'
INSERT INTO @objs (obj_name) SELECT 'ct.vwct_pstor'

DECLARE @counter int;
DECLARE @SQL varchar(1000)
SET @counter = 1;

WHILE (@counter < (SELECT MAX(RowID) FROM @objs))
BEGIN
    DECLARE @obj varchar(100)
    SELECT @obj = obj_name FROM @objs WHERE RowID = @counter

	--Grant DEV security
	IF UPPER(@@SERVERNAME) = 'SPF-SV-BIDEVDB1'
	BEGIN
		SELECT @SQL = 'GRANT SELECT ON ' + @obj + ' TO [PACIFICSOURCE\e0020]'
		EXEC (@SQL)
		SELECT @SQL = 'GRANT SELECT ON ' + @obj + ' TO [PACIFICSOURCE\e0698]'
		EXEC (@SQL)
		SELECT @SQL = 'GRANT SELECT ON ' + @obj + ' TO [PACIFICSOURCE\e1004]'
		EXEC (@SQL)
		SELECT @SQL = 'GRANT SELECT ON ' + @obj + ' TO [PACIFICSOURCE\e1366]'
		EXEC (@SQL)
	END

	--Grant QA security
	IF UPPER(@@SERVERNAME) = 'SPF-SV-BIQADB1'
	BEGIN
		SELECT @SQL = 'GRANT SELECT ON ' + @obj + ' TO [PACIFICSOURCE\e0020]'
		EXEC (@SQL)
		SELECT @SQL = 'GRANT SELECT ON ' + @obj + ' TO [PACIFICSOURCE\e0698]'
		EXEC (@SQL)
		SELECT @SQL = 'GRANT SELECT ON ' + @obj + ' TO [PACIFICSOURCE\e1004]'
		EXEC (@SQL)
		SELECT @SQL = 'GRANT SELECT ON ' + @obj + ' TO [PACIFICSOURCE\e1366]'
		EXEC (@SQL)
	END

	--Grant PROD security
	IF UPPER(@@SERVERNAME) = 'ASPEN\REPORTING'
	BEGIN
		SELECT @SQL = 'GRANT SELECT ON ' + @obj + ' TO [PACIFICSOURCE\e0698]'
		--EXEC (@SQL)
	END
 
    SET @counter = @counter + 1
END


/*GRANT SELECT ON ct.cs_obj TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_case TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_group TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_note TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_pak TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_phist TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_plink TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_ptype TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_rhist TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_rlink TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_rstor TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_sched TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_shist TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON ct.ct_type TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON [vwct_entit] TO [PACIFICSOURCE\PSReports];
GO
GRANT SELECT ON [vwct_pstor] TO [PACIFICSOURCE\PSReports];
GO*/



1/15 JEP End of comment */