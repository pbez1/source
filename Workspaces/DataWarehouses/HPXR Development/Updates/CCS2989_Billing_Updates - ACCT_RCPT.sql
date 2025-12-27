
/*

Script: CCS2989_Billing_Updates_AACT_RCPT.SQL
Developer:  Jody Pilsworth
Date:  1/30/2014

Purpose:  Script to add BILLING_GRP_KEY to ACCOUNTING_FACT and RECEIPT_FACT in HPXR

Modification Log:
Date		Developer	Change
--------------------------------------------------------------------------------
01/30/2014	JEP			Created

--------------------------------------------------------------------------------

*/

Use HPXR
GO


-- Add Billing_Grp_Key to HPXR.dbo.ACCOUNTING_FACT
-- ===============================================

ALTER TABLE dbo.ACCOUNTING_FACT
ADD BILLING_GRP_KEY integer null
GO

UPDATE dbo.ACCOUNTING_FACT
SET BILLING_GRP_KEY = 0
GO

ALTER TABLE dbo.ACCOUNTING_FACT
ALTER COLUMN BILLING_GRP_KEY integer not null
GO

ALTER TABLE dbo.ACCOUNTING_FACT
	ADD CONSTRAINT  ACTGFACT_BILLINGGRP_FK FOREIGN KEY (BILLING_GRP_KEY) REFERENCES BILLING_GRP_DIM(BILLING_GRP_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go


-- Add Billing_Grp_Key to HPXR.dbo.RECEIPT_FACT
-- ===============================================

ALTER TABLE dbo.RECEIPT_FACT
ADD BILLING_GRP_KEY integer null
GO

UPDATE dbo.RECEIPT_FACT
SET BILLING_GRP_KEY = 0
GO

ALTER TABLE dbo.RECEIPT_FACT
ALTER COLUMN BILLING_GRP_KEY integer not null
GO

ALTER TABLE dbo.RECEIPT_FACT
	ADD CONSTRAINT  RECEIPTPMT_BILLINGGRP_FK FOREIGN KEY (BILLING_GRP_KEY) REFERENCES BILLING_GRP_DIM(BILLING_GRP_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go


/*
Testing:

 

*/
