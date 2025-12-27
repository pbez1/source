use HPXR
GO

--00:03:41 in Dev
UPDATE [dbo].[MEMBER_MONTH_FACT]
set HIOS_KEY = 0
where HIOS_KEY <> 0
GO

--00:00:01 in dev
UPDATE [dbo].[EXCHANGE_EMS_FACT]
set HIOS_KEY = 0
where HIOS_KEY <> 0
GO

--00:00:32 in dev
UPDATE [dbo].[ELIGIBILITY_FACT]
set HIOS_KEY = 0
where HIOS_KEY <> 0
GO

--00:00:02 in dev
delete from dbo.HIOS_DIM
where HIOS_KEY <> 0
GO

