
-- Updates
Alter Table HPXR.dbo.CLAIM_DIM
Add AUTO_ADJUDICATION_IND char(1) NULL


-- Testing:
--Select *
--From FACETS.dbo.CMC_CLST_STATUS
--Where CLCL_ID = '071860024400'
--
--Select *
--From FACETS.dbo.CMC_CLST_STATUS
--Where CLCL_ID = '072560002900'
--
--Select *
--From HPXR.dbo.CLAIM_DIM
--Where CLAIM_ID IN ('071860024400','072560002900')


