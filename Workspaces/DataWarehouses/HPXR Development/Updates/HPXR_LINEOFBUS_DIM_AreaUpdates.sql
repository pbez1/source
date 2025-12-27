-- ===================================================================================
-- Updates to dbo.LINEOFBUS_DIM:
--		Add Derived Area fields:   
--			AREA_CD varchar(10) NULL
--			AREA_DESC varchar(100) NULL
--			BUS_TYPE varchar(100) NULL
--			BUS_LINE varchar(100) NULL
--			BUS_CLIENT varchar(100) NULL
--			CLIENT_ID char(2) NULL
-- ===================================================================================

-- Adding Derived Area fields
ALTER TABLE dbo.LINEOFBUS_DIM
ADD AREA_CD varchar(10) NULL
	,AREA_DESC varchar(100) NULL
	,BUS_TYPE varchar(100) NULL
	,BUS_LINE varchar(100) NULL
	,BUS_CLIENT varchar(100) NULL
	,CLIENT_ID char(2) NULL
GO

--ALTER TABLE dbo.LINEOFBUS_DIM
--ADD CLIENT_ID char(2) NULL
--GO

Update dbo.LINEOFBUS_DIM
Set 
	AREA_CD = '',
	AREA_DESC = '',
	BUS_TYPE = '',
	BUS_LINE = '',
	BUS_CLIENT = '',
	CLIENT_ID = ''
Where LOB_KEY = 0
GO

-- Lookup Override SQL for Derived Area Fields
--SELECT 
--	CF.LOB_KEY AS LOB_KEY
--	,CASE GSD.CLIENT_ID WHEN 'PS' THEN 'EI' ELSE GSD.CLIENT_ID END AS CLIENT_ID
--	,GSD.AREA_CD AS AREA_CD
--	,ISNULL(GSD.AREA_DESC,'') AS AREA_DESC
--	,GSD.BUS_TYPE AS BUS_TYPE
--	,GSD.BUS_LINE AS BUS_LINE
--	,GSD.BUS_CLIENT AS BUS_CLIENT
--	,GSD.BUS_LINE + ' ' + ISNULL(GSD.AREA_DESC,'') AS BUS_LINE_AREA
--	,COUNT(CF.LOB_KEY) AS RECORD_COUNT
--FROM
--	dbo.CLAIM_FACT CF
--	  INNER JOIN dbo.GROUP_SUBGRP_DIM GSD 
--		ON CF.GRP_SUBGRP_KEY = GSD.GRP_SUBGRP_KEY
--WHERE 
--	CF.GRP_SUBGRP_KEY > 0 AND CF.LOB_KEY > 0
--GROUP BY
--	CF.LOB_KEY
--	,CASE GSD.CLIENT_ID WHEN 'PS' THEN 'EI' ELSE GSD.CLIENT_ID END
--	,GSD.AREA_CD
--	,ISNULL(GSD.AREA_DESC,'')
--	,GSD.BUS_TYPE
--	,GSD.BUS_LINE
--	,GSD.BUS_CLIENT
--	,GSD.BUS_LINE + ' ' + ISNULL(GSD.AREA_DESC,'')
--ORDER BY
--	CF.LOB_KEY
--	,COUNT(CF.LOB_KEY) DESC

	
-- Testing:
--Select * From HPXR.dbo.LINEOFBUS_DIM



