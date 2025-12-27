USE HPXR
GO

IF EXISTS (select * from dbo.sysobjects where id = object_id(N'[dbo].[PROVIDER_ADDRESS]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
DROP TABLE [dbo].[PROVIDER_ADDRESS]
GO

CREATE TABLE [dbo].[PROVIDER_ADDRESS] 
(
	[PROV_ADDR_KEY] [int] NOT NULL,				-- Primary Key 
	[PROV_KEY] [int] NOT NULL,					-- Foreign Key to PROVIDER_DIM
	[PROV_ADDR_SRCKEY] [varchar] (12) ,			-- PRAD_ID
	[ADDR_TYPE_CD] [varchar] (3) ,				-- PRAD_TYPE
	[ADDR_TYPE_DESC] [varchar] (100) ,			-- Lookup from PRAD_TYPE
	[ADDR_EFF_DT] [datetime]  ,					-- PRAD_EFF_DT
	[ADDR_TERM_DT] [datetime]  ,				-- PRAD_TERM_DT
	[ADDR_LN_1] [varchar] (40) ,				-- PRAD_ADDR1
	[ADDR_LN_2] [varchar] (40) ,				-- PRAD_ADDR2
	[ADDR_LN_3] [varchar] (40) ,				-- PRAD_ADDR3
	[ADDR_CITY] [varchar] (19) ,				-- PRAD_CITY
	[ADDR_STATE] [varchar] (2) ,				-- PRAD_STATE
	[ADDR_POSTAL_CD] [varchar] (11) ,			-- PRAD_ZIP
	[ADDR_COUNTY] [varchar] (20) ,				-- PRAD_COUNTY
	[PHONE_NUM] [varchar] (20) ,				-- PRAD_PHONE
	[PHONE_EXT] [varchar] (4) ,					-- PRAD_PHONE_EXT
	[FAX_NUM] [varchar] (20) ,					-- PRAD_FAX
	[FAX_EXT] [varchar] (4) ,					-- PRAD_FAX_EXT
	[EMAIL] [varchar] (40) ,					-- PRAD_EMAIL
	[PRACTICE_IND] [char] (1) ,					-- PRAD_PRACTICE_IND: Y/N
	[MAIL_TYPE_CD] [varchar] (3) ,				-- PRAD_TYPE_MAIL
	[TERM_RSN_CD] [varchar] (4) ,				-- PRAD_MCTR_TRSN
	[TERM_RSN_DESC] [varchar] (100) ,			-- Address Term Reason derived from PRAD_MCTR_TRSN
	[PROVIDER_DIRECTORY_IND] [char] (1) ,		-- PRAD_DIRECTORY_IND
	[PROVIDER_DIRECTORY_DESC] [varchar] (50) ,	-- Derived from PRAD_DIRECTORY_IND
	[ADDR_LONGITUDE] [int] ,					-- PRAD_LONG
	[ADDR_LATITUDE] [int] ,						-- PRAD_LAT
	[GEOACCESS_RTRN_CD] [varchar] (3) ,			-- PRAD_GEO_RTRN_CD
	[GEOACCESS_RTRN_DESC] [varchar] (100) ,		-- Derived from PRAD_GEO_RTRN_CD
	[AUDIT_KEY] [int] 						    
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[PROVIDER_ADDRESS] ADD 
	CONSTRAINT [PK_PROVIDER_ADDRESS] PRIMARY KEY  CLUSTERED 
	(
		[PROV_ADDR_KEY]
	)  ON [PRIMARY] 
GO



-- Testing:
--Select Top 10 * From FACETS.dbo.CMC_PRAD_ADDRESS

