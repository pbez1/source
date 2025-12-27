
USE HPXR
GO

-- Logic:
-- * Run at set time (e.g. 7 or 8 am)
-- * Scenario 1 (ETL refresh started but not completed):  Input records IF dbo.SYSTEM_PARAMETER TMP_LAST_RUN_DATE > LAST_RUN_DATE AND TMP_LAST_RUN_DATE = Current Date
-- * Scenario 2 (ETL refresh has not started):  Input records IF TMP_LAST_RUN_DATE = LAST_RUN_DATE AND TMP_LAST_RUN_DATE < Current Date

IF OBJECT_ID('stage.ETL_STATUS_NOTIFICATION') IS NOT NULL
DROP TABLE stage.ETL_STATUS_NOTIFICATION
GO
Create Table stage.ETL_STATUS_NOTIFICATION
(
	ETL_REFRESH_STATUS_DT datetime not null			-- Date that the status was queried
	,ETL_REFRESH_STATUS_CD smallint not null		-- 1 = In Progress, 2 = Not Started, 3 = Completed
	,ETL_REFRESH_STATUS_DESC varchar(100) not null	-- "In Progress","Not Started","Completed"
	,ETL_REFRESH_START_DT datetime not null			-- Pulled from HPXR.dbo.SYSTEM_PARAMETERS.TMP_LAST_RUN_DATE
	,ETL_REFRESH_EST_END_DT datetime not null		-- DateAdd(hour,4,ETL_REFRESH_START_DT)
	,EMAIL_NOTIFICATION_LIST varchar(8000) not null	-- Populated from SSRS sp (Thomas) and MDS
)
GO

-- Testing:
-- Select * From stage.ETL_STATUS_NOTIFICATION

-- ===========================================================

--Select *
--From dbo.SYSTEM_PARAMETER
--Where PARAMETER_NAME = 'LAST_RUN_DATE'

--Select *
--From dbo.SYSTEM_PARAMETER
--Where PARAMETER_NAME = 'START_LOAD'

--Select *
--From dbo.SYSTEM_PARAMETER
--Where PARAMETER_NAME = 'TMP_LAST_RUN_DATE'

-- ====================================================================

-- Infa SQ
--Select 
--	max( case PARAMETER_NAME when 'LAST_RUN_DATE' then PARAMETER_VALUE end ) as LAST_RUN_DATE,
--	max( case PARAMETER_NAME when 'TMP_LAST_RUN_DATE' then PARAMETER_VALUE end ) as TMP_LAST_RUN_DATE,
--	max( case PARAMETER_NAME when 'START_LOAD' then PARAMETER_VALUE end ) as START_LOAD
--From dbo.SYSTEM_PARAMETER 



