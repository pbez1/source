USE AUX_STAGE 
GO

ALTER TABLE hedis.OPTUM_HQPAF
ALTER COLUMN [CHART_ID] VARCHAR(34) NOT NULL
GO

ALTER TABLE hedis.OPTUM_HQPAF
DROP COLUMN ReadyforEMR
GO

CREATE NONCLUSTERED INDEX [IX_OPTUM_HQPAF_FILENAME]
    ON [hedis].[OPTUM_HQPAF]([FILE_NAME] ASC);
GO



CREATE TABLE [hedis].[OPTUM_HQPAF_FILE_READY_FOR_EMR]
(
	[Filename] [varchar](256) NOT NULL,
	[ReadyForEMR] [bit] NOT NULL,

	CONSTRAINT [PK_OPTUM_HQPAF_READY_FOR_EMR_FILE] PRIMARY KEY CLUSTERED 
	(
		[Filename] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [hedis].[OPTUM_HQPAF_FILE_READY_FOR_EMR] ADD  CONSTRAINT [DF_OPTUM_HQPAF_READY_FOR_EMR_FILE_ReadyForEMR]  DEFAULT ((0)) FOR [ReadyForEMR]
GO



CREATE VIEW hedis.vwOPTUM_HQPAF AS

	SELECT
		 A.[MEMBER_ID]
		,A.[MEMBER_MEDICAID_ID]
		,A.[MEMBER_HICN]
		,A.[MEMBER_LAST_NAME]
		,A.[MEMBER_FIRST_NAME]
		,A.[MEMBER_M_INITIAL]
		,A.[MEMBER_BIRTH_DATE]
		,A.[MEMBER_GENDER]
		,A.[RENDERING_PROV_NAME]
		,A.[RENDERING_NPI]
		,A.[RENDERING_MPIN]
		,A.[RENDERING_PROV_SPECIALTY]
		,A.[PROV_TAX_ID_NUMBER]
		,A.[DATE_OF_SERVICE]
		,A.[ICDDXPRI]
		,A.[ICDDX2]
		,A.[ICDDX3]
		,A.[ICD_PX_CODE]
		,A.[PROC_CODE]
		,A.[LOINC_CODE]
		,A.[LAB_VALUE]
		,A.[LAB_RESULT_TXT]
		,A.[HCPCS]
		,A.[PLACE_OF_SERVICE_CODE]
		,A.[SYSTOLIC_BP]
		,A.[DIASTOLIC_BP]
		,A.[BMI]
		,A.[WEIGHT]
		,A.[PLAN]
		,A.[CHART_ID]
		,A.[CONTRACT]
		,A.[PBP]
		,A.[MEASURE]
		,A.[PROVIDER_SPECIALTY_TYPE]
		,A.[SOURCE]
		,A.[ADDL_INFO1]
		,A.[ADDL_INFO2]
		,A.[ICD_VER_CD]
		,A.[SOURCE_PROV_ID]
		,A.[AUDITED]
		,A.[FILE_NAME]
		,ISNULL(B.[ReadyForEMR], 0) AS [ReadyForEMR] -- if a file is not found, set it to 0 so it doesn't load
		,A.[OPTUM_HQPAF_KEY]
		FROM hedis.OPTUM_HQPAF A
			LEFT OUTER JOIN hedis.OPTUM_HQPAF_FILE_READY_FOR_EMR B
				ON A.[FILE_NAME] = B.[Filename]
GO




USE HPXR 
GO

DROP PROCEDURE dbo.spOptumHQPAFUpdateReadyForEMR
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2015-12-18
-- Description:	Removes records from Dx Bridge table, used prior to Dx Bridge load, this ensures any deletes are dropped, any updates\new records will be added
-- Change Log
-- Date			User			Description of Change
-- 2015-12-18	James Hanson	Created Sproc
-- 2019-01-31   Bill Vernon		Pointed at AUX_STAGE.hedis.OPTUM_HQPAF instead of HPXR_STAGE.stage.OPTUM_HQPAF
-- =============================================
/* testing
	exec dbo.spOptumHQPAFRemoveBridgeDiagPreLoad
*/
ALTER PROCEDURE [dbo].[spOptumHQPAFRemoveBridgeDiagPreLoad]
AS
BEGIN
	--Remove records for Dx Bridge that are going to be reloaded (used to handle deletes)
	DELETE EMR_DIAG_BRIDGE
	FROM dbo.EMR_DIAG_BRIDGE
		JOIN EMR_DIAG_GROUP_DIM
			ON EMR_DIAG_BRIDGE.DIAG_GROUP_KEY = EMR_DIAG_GROUP_DIM.DIAG_GROUP_KEY
	WHERE
		EMR_SOURCE_CD = 'HQPAF'
		AND EMR_SRCKEY IN
		(
			SELECT CHART_ID
			FROM AUX_STAGE.hedis.OPTUM_HQPAF
		)

END
GO

USE HPXR_STAGE
GO

DROP TABLE stage.[OPTUM_HQPAF]
GO

