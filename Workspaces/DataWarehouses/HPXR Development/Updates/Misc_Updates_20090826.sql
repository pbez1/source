
-- Checking potential Updates:
Select *
From HPXR.dbo.SYSTEM_PARAMETER
Where PARAMETER_KEY IN (100,101,1000,1007,1009)
Select *
From HPXR.dbo.DATE_DIM
Where DT_KEY = 0

--PARAMETER_KEY	PARAMETER_NAME	PARAMETER_TYPE	PARAMETER_DESC	PARAMETER_VALUE
--100	HPXR_MODEL_VERSION	BASE	Current version of the HPXR data model.	431.5.23s
--101	HPXR_ETL_VERSION	BASE	Current version of the HPXR ETL.	431.5.23s
--1000	DEFAULT_DATE	BASE	Default date for default row inserts.	01/01/1753 12:00:00
--1007	DEFAULT_EFF_DATE	BASE	Default effective date for default row inserts.	01/01/1753 12:00:00
--1009	DEFAULT_TERM_DATE	BASE	Default term date for default row inserts.	01/01/2099 12:00:00

-- System Parameter Updates:
Update HPXR.dbo.SYSTEM_PARAMETER
Set PARAMETER_VALUE = '01/01/1753'
Where PARAMETER_KEY IN (1000,1007)
Update HPXR.dbo.SYSTEM_PARAMETER
Set PARAMETER_VALUE = '01/01/2099'
Where PARAMETER_KEY = 1009
Update HPXR.dbo.SYSTEM_PARAMETER
Set PARAMETER_VALUE = '451.5.30s'
Where PARAMETER_KEY IN (100,101)

-- Date_Dim Updates
Update HPXR.dbo.DATE_DIM
Set DATE_VALUE = '01/01/1753'
Where DT_KEY = 0

-- Checking Updates:
Select *
From HPXR.dbo.SYSTEM_PARAMETER
Where PARAMETER_KEY IN (100,101,1000,1007,1009)
Select *
From HPXR.dbo.DATE_DIM
Where DT_KEY = 0

-- Testing Conversion (just making sure...ok, so I'm a little OCD)
--Declare @TestDatetime table(TestVar datetime)
--Insert Into @TestDatetime
--	Select PARAMETER_VALUE
--	From HPXR.dbo.SYSTEM_PARAMETER
--	Where PARAMETER_KEY IN (1000,1007,1009)
--Select * From @TestDatetime
