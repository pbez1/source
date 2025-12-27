USE [HPXR_STAGE]
GO

/****** Object:  Table [dbo].[OPTUM_HQPAF]    Script Date: 10/15/2015 9:19:39 AM ******/
if object_id('stage.OPTUM_HQPAF') is not null
	DROP TABLE [stage].[OPTUM_HQPAF]
GO

/****** Object:  Table [dbo].[OPTUM_HQPAF]    Script Date: 10/15/2015 9:19:39 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE stage.[OPTUM_HQPAF](
	[MEMBER_ID] [varchar](20) NULL,
	[MEMBER_MEDICAID_ID] [varchar](20) NULL,
	[MEMBER_HICN] [varchar](10) NULL,
	[MEMBER_LAST_NAME] [varchar](50) NULL,
	[MEMBER_FIRST_NAME] [varchar](50) NULL,
	[MEMBER_M_INITIAL] [varchar](1) NULL,
	[MEMBER_BIRTH_DATE] [datetime] NULL,
	[MEMBER_GENDER] [varchar](1) NULL,
	[RENDERING_PROV_NAME] [varchar](100) NULL,
	[RENDERING_NPI] [varchar](10) NULL,
	[RENDERING_MPIN] [varchar](10) NULL,
	[RENDERING_PROV_SPECIALTY] [varchar](50) NULL,
	[PROV_TAX_ID_NUMBER] [varchar](9) NULL,
	[DATE_OF_SERVICE] [datetime] NULL,
	[ICDDXPRI] [varchar](6) NULL,
	[ICDDX2] [varchar](6) NULL,
	[ICDDX3] [varchar](6) NULL,
	[ICD_PX_CODE] [varchar](5) NULL,
	[PROC_CODE] [varchar](5) NULL,
	[LOINC_CODE] [varchar](10) NULL,
	[LAB_VALUE] [varchar](255) NULL,
	[LAB_RESULT_TXT] [varchar](255) NULL,
	[HCPCS] [varchar](5) NULL,
	[PLACE_OF_SERVICE_CODE] [varchar](2) NULL,
	[SYSTOLIC_BP] [varchar](3) NULL,
	[DIASTOLIC_BP] [varchar](3) NULL,
	[BMI] [decimal](4, 2) NULL,
	[WEIGHT] [decimal](5, 2) NULL,
	[PLAN] [varchar](50) NULL,
	[CHART_ID] [varchar](20) NULL,
	[CONTRACT] [varchar](50) NULL,
	[PBP] [varchar](3) NULL,
	[MEASURE] [varchar](50) NULL,
	[PROVIDER_SPECIALTY_TYPE] [varchar](3) NULL,
	[SOURCE] [varchar](20) NULL,
	[ADDL_INFO1] [varchar](255) NULL,
	[ADDL_INFO2] [varchar](255) NULL,
	[ICD_VER_CD] [smallint] NULL,
	[FILE_NAME] varchar(255) NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


