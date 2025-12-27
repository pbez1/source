use HPXR

--Total Time: 00:38:14 on Dev

/**************************************************************/
--Add BUS_SEG_KEY Column to MEMBER_MONTH_FACT
use HPXR
ALTER TABLE dbo.MEMBER_MONTH_FACT 
	ADD BUS_SEG_KEY int null
GO

--set values to 0
use HPXR
UPDATE dbo.MEMBER_MONTH_FACT 
	set BUS_SEG_KEY = 0
GO

--set BUS_SEG_KEY column to NOT NULL
use HPXR
ALTER TABLE dbo.MEMBER_MONTH_FACT  
	ALTER COLUMN BUS_SEG_KEY int NOT NULL
GO
/**************************************************************/

/**************************************************************/
--Add BUS_SEG_KEY Column to CLAIM_FACT
use HPXR
ALTER TABLE dbo.CLAIM_FACT 
	ADD BUS_SEG_KEY int NULL
GO
--set values to 0

use HPXR
UPDATE dbo.CLAIM_FACT 
	set BUS_SEG_KEY = 0
GO
--set BUS_SEG_KEY column to NOT NULL

use HPXR
ALTER TABLE dbo.CLAIM_FACT  
	ALTER COLUMN BUS_SEG_KEY int NOT NULL
GO

/**************************************************************/


/**************************************************************/
use HPXR
--Add BUS_SEG_KEY Column to RXCLAIMLINE_FACT
ALTER TABLE dbo.RXCLAIMLINE_FACT 
	ADD BUS_SEG_KEY int NULL
GO

use HPXR
--set values to 0
UPDATE dbo.RXCLAIMLINE_FACT 
	set BUS_SEG_KEY = 0
GO

--set BUS_SEG_KEY column to NOT NULL
use HPXR
ALTER TABLE dbo.RXCLAIMLINE_FACT  
	ALTER COLUMN BUS_SEG_KEY int NOT NULL
GO
/**************************************************************/
