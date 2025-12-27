
-- Tasks to follow column additions
-- 1. Modify/Promote F45_HPXR_Base_TABLES.SQL
-- 2. Modify/Promote PR_LOAD_DEFAULT_ROWS.SQL
-- 3. Modify/Promote m_MEMBER_DIM ETL


-- Misc Code
--ALTER TABLE dbo.MEMBER_DIM 
--DROP COLUMN EMAIL
--GO
--ALTER TABLE dbo.MEMBER_DIM 
--DROP COLUMN PRIVACY_IND
--GO


ALTER TABLE dbo.MEMBER_DIM
ADD EMAIL varchar(50) NULL, PRIVACY_IND char(1) NULL
GO


