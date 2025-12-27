
-- Adding New Fields to HPXR.stage.BLSB
Alter Table stage.CMC_BLSB_SB_DETAIL
Add BLSB_NEW_INVOICE_DTM datetime NULL
GO
Alter Table stage.CMC_BLSB_SB_DETAIL
Add BLSB_HASH_KEY varchar(32) NULL
GO

-- Defaulting new invoice date field to old date
--Update stage.CMC_BLSB_SB_DETAIL
--Set BLSB_NEW_INVOICE_DTM = BLSB_INVOICE_DTM
--GO
