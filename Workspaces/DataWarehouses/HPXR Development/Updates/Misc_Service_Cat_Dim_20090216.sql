
USE HPXR
go

-- Section to Backup table, drop FK, and delete Dental records
-- ===========================================================

-- Drop FK constraint
ALTER TABLE dbo.CLAIM_FACT DROP CONSTRAINT CLMLNFACT_SCAT_FK
go

-- Create Backup Table
Select *
Into dbo.SERVICE_CAT_DIM_Backup_20090216
From dbo.SERVICE_CAT_DIM
Where MAJOR_SRVC_CAT_DESC = 'Dental Services'
go

-- Delete Dental
Delete dbo.SERVICE_CAT_DIM
Where MAJOR_SRVC_CAT_DESC = 'Dental Services'
go


-- Section to Unwind temp changes!
-- ===========================================================

-- Reinserting Dental records
Insert Into dbo.SERVICE_CAT_DIM
Select *
From dbo.SERVICE_CAT_DIM_Backup_20090216
go

-- Readding FK
ALTER TABLE dbo.CLAIM_FACT
	ADD CONSTRAINT CLMLNFACT_SCAT_FK FOREIGN KEY (SRVC_CAT_KEY) REFERENCES SERVICE_CAT_DIM(SRVC_CAT_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go

-- Dental: Update Statement
Update HPXR.dbo.CLAIM_FACT
Set SRVC_CAT_KEY = SCD1.SRVC_CAT_KEY
From 
	HPXR.dbo.CLAIM_FACT AS CF
	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD
		ON CF.SRVC_CAT_KEY = SCD.SRVC_CAT_KEY
	 Inner Join FACETS.dbo.CMC_CDDL_CL_LINE AS CDDL
		ON CF.CLAIM_ID = CDDL.CLCL_ID AND CF.CLAIM_NUM = CDDL.CDDL_SEQ_NO
	 Inner Join HPXR.dbo.SERVICE_CAT_DIM AS SCD1
		ON CDDL.CGCG_ID = SCD1.SRVC_CAT_CD
Where
	CF.SRVC_CAT_KEY <> SCD1.SRVC_CAT_KEY
GO








