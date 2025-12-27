use HPXR
GO


delete dbo.TIME_ZONE_DIM
GO

--Populate Time Zone table with time zones currently in use
INSERT INTO dbo.TIME_ZONE_DIM
select 
	0 AS TIME_ZONE_KEY
	,'UNK' as TIME_ZONE_CD
	,'Unknown' as TIME_ZONE_DESC
	,0 as INS_AUDIT_KEY
	,0 as UPD_AUDIT_KEY
UNION
select 
	1 AS TIME_ZONE_KEY
	,'PST' as TIME_ZONE_CD
	,'Pacific Standard Time' as TIME_ZONE_DESC
	,0 as INS_AUDIT_KEY
	,0 as UPD_AUDIT_KEY
UNION
select 
	2 AS TIME_ZONE_KEY
	,'PDT' as TIME_ZONE_CD
	,'Pacific Daylight Time' as TIME_ZONE_DESC
	,0 as INS_AUDIT_KEY
	,0 as UPD_AUDIT_KEY
UNION
select 
	3 AS TIME_ZONE_KEY
	,'MST' as TIME_ZONE_CD
	,'Mountain Standard Time' as TIME_ZONE_DESC
	,0 as INS_AUDIT_KEY
	,0 as UPD_AUDIT_KEY
UNION
select 
	4 AS TIME_ZONE_KEY
	,'MDT' as TIME_ZONE_CD
	,'Mountain Daylight Time' as TIME_ZONE_DESC
	,0 as INS_AUDIT_KEY
	,0 as UPD_AUDIT_KEY
GO