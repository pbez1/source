
----------------------------------------------------------
-- dbo.GROUP_SUBGRP_DIM Changes due to Area Code Addition:
----------------------------------------------------------

-- DDL: Adding New Fields:
ALTER TABLE dbo.GROUP_SUBGRP_DIM
ADD
	AREA_CD			varchar(10) NULL,		-- Source = Facets.GRGR.MCAR_AREA_ID
	AREA_DESC		varchar(100) NULL,
	BUS_TYPE		varchar(100) NULL,
	BUS_LINE		varchar(100) NULL,
	BUS_CLIENT		varchar(100) NULL
GO

-- Logic:
------------------------------------------------------------
--AREA_DESC:
--	IF AREA_CD = 'OR/ID/WA/MT/etc.' THEN Lookup to CODE_MGT for State Description
--BUS_TYPE:
--	IF CICI_ID IN ('EI','BI','WI','PS','SB') THEN 'Commercial'
--	IF CICI_ID IN ('GA') THEN 'Government'
--BUS_LINE:
--	IF CICI_ID IN ('EI','BI','WI','PS') THEN 'PacificSource'
--	IF CICI_ID IN ('SB') THEN 'PacificSource Administrators (PSA)'
--	IF CICI_ID IN ('GA') THEN 'Medicare'
--BUS_CLIENT:
--	IF CICI_ID IN ('EI','BI','WI') THEN 'PacificSource'
--	IF CICI_ID IN ('PS') THEN 'PacificSource Employees'
--	IF CICI_ID IN ('SB') THEN 'PacificSource Administrators (PSA)'
--	IF CICI_ID IN ('GA') THEN 'Medicare'




