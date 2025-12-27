-- Adding BRAND_GENERIC_CD and BRAND_GENERIC_DESC to RXCLAIMLINE_DIM
Alter Table dbo.RXCLAIMLINE_DIM
Add GENERIC_CD varchar(20) NULL, GENERIC_DESC varchar(100) NULL, BRAND_GENERIC varchar(20) NULL
GO

-- Mapping:
-- GENERIC_CD >>>> PSE.dbo.ClaimRx.GenericBrandTherapy
-- GENERIC_DESC >>>> :LKP.LKP_CODE('GenericBrandTherapy', 'ClaimRx', GenericBrandTherapy, SYSDATE)
-- BRAND_GENERIC >>>> 
--		IIF 
--			( 
--				GenericBrandTherapy IN ('1','3') AND SpecialtyRx IN ('N',' '))
--				,'Generic'
--				,IIF
--					(
--						GenericBrandTherapy IN ('2','4') AND SpecialtyRx NOT IN ('N',' ')
--						,'Brand'
--						,'Undetermined'
--					)
--			) 

-- Temporarily dropping CLAIM_FACT Constraint to RXCLAIMLINE_DIM
--ALTER TABLE dbo.CLAIM_FACT DROP CONSTRAINT CLMLNFACT_RXCLAIMLINE_DIM_FK
--GO

--Truncate Table RXCLAIMLINE_FACT; Delete RXCLAIMLINE_DIM Where RXCLAIMLINE_KEY <> 0

-- Adding New RXCLAIMLINE_DIM link Field and Index to CLAIM_FACT
--ALTER TABLE dbo.CLAIM_FACT
--	ADD CONSTRAINT CLMLNFACT_RXCLAIMLINE_DIM_FK FOREIGN KEY (RXCLAIMLINE_KEY) REFERENCES RXCLAIMLINE_DIM(RXCLAIMLINE_KEY)
--		ON DELETE NO ACTION
--		ON UPDATE NO ACTION
--GO



-- =======================================================================

-- Testing:
--SELECT DISTINCT 
--	ClaimRx.NDC
--	, ClaimRx.MaintenanceDrug
--	, ClaimRx.DrugName
--	, ClaimRx.UniversalSystemClassification
--	, ClaimRx.DrugDosageForm
--	, ClaimRx.DrugStrength
--	, ClaimRx.LegalStatus
--	, ClaimRx.GenericClass
--	, ClaimRx.GenericBrandTherapy
--	, ClaimRx.MutiSingleSource
--FROM
--	PSE.dbo.ClaimRx AS ClaimRx
--	  Inner Join (Select NDC, MAX(RecapProcessDate) AS RecapProcessDate From PSE.dbo.ClaimRx GROUP BY NDC) AS R
--		ON ClaimRx.NDC = R.NDC AND ClaimRx.RecapProcessDate = R.RecapProcessDate

--Select Distinct GENERIC_CD, GENERIC_DESC, GENERIC_CLASS
--From HPXR.dbo.DRUG_DIM

--Select RD.*,RF.*
--From HPXR.dbo.RXCLAIMLINE_FACT AS RF
--	Inner Join HPXR.dbo.RXCLAIMLINE_DIM AS RD
--		ON RF.RXCLAIMLINE_KEY = RD.RXCLAIMLINE_KEY
