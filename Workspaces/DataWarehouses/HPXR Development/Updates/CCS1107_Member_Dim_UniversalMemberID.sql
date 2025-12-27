
USE HPXR
GO

-- Adding New Universal member ID field MEMBER_DIM
ALTER TABLE dbo.MEMBER_DIM
ADD MASTER_MEM_ID varchar(20) NULL
GO

-- Initial population of new field
UPDATE dbo.MEMBER_DIM
SET MASTER_MEM_ID = 'M' + LTRIM(RTRIM(MEM_SRCKEY))
WHERE MEM_KEY <> 0
GO
UPDATE dbo.MEMBER_DIM
SET MASTER_MEM_ID = ''
WHERE MEM_KEY = 0
GO

CREATE INDEX XIF7MEMBER_DIM_MASTER_MEM_ID ON dbo.MEMBER_DIM(MASTER_MEM_ID  ASC)
GO

-- Setting MEMBER_DIM.MASTER_MEM_ID to NOT NULL
--ALTER TABLE dbo.MEMBER_DIM
--ALTER COLUMN MASTER_MEM_ID varchar(20) NOT NULL
--GO

--ALTER TABLE dbo.MEMBER_DIM
--ALTER COLUMN MASTER_MEM_ID varchar(20) NULL
--GO

-- Testing:
--Select Top 5000 * From dbo.MEMBER_DIM


--============================================================================================

-- Creating Member Match table to hold the Universal member ID
-- *  Source is Facets MEME
-- *  Assigned as a varchar(20) and typically choose the smallest of the MEME_CKs but this depends on the timing of the match and an adhoc update might assign differently
-- *  MASTER_MEM_ID will be set to "M"+MATCH_MEM_SRCKEY,  example = "M1000000"

--DROP TABLE stage.MEMBER_MATCH

IF OBJECT_ID('stage.MASTER_MEMBER_MATCH') IS NOT NULL
	DROP TABLE stage.MASTER_MEMBER_MATCH
GO
CREATE TABLE stage.MASTER_MEMBER_MATCH
(
	MATCH_MEM_SRCKEY1 varchar(20) NOT NULL
	,MATCH_MEM_SRCKEY2 varchar(20) NOT NULL
	,MASTER_MEM_ID varchar(20) NOT NULL		
	,MATCH_TYPE_CD varchar(20) NOT NULL	-- Based on stored proc match algorithms
	,MATCH_TYPE_DESC varchar(100) NOT NULL	-- Based on stored proc match algorithms
	,MATCH_VALID_FLAG char(1) NOT NULL	-- Default to 'Y'
	,MATCH_DATE datetime NOT NULL		-- Set to GetDate()
	,CONSTRAINT PK_MASTER_MEMBER_MATCH PRIMARY KEY CLUSTERED (MATCH_MEM_SRCKEY1 ASC, MATCH_MEM_SRCKEY2 ASC, MATCH_TYPE_CD ASC)
)
GO

-- Create stage table to hold Patrick's AUA Universal Member IDs
--IF OBJECT_ID('stage.AUA_MASTER_MEMBER') IS NOT NULL
--	DROP TABLE stage.AUA_MASTER_MEMBER
--GO
--CREATE TABLE stage.AUA_MASTER_MEMBER
--(
--	MEM_DERIVED_ID varchar(20) NOT NULL
--	,UNIVERSAL_MEMBER_ID varchar(20) NOT NULL
--	,CONSTRAINT PK_AUA_MASTER_MEMBER PRIMARY KEY CLUSTERED (MEM_DERIVED_ID ASC)
--)
--GO
 
