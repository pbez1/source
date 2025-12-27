
/*

Script:  CCS4772_RECEIPT.sql
Developer:  Jody Pilsworth
Date: 8/17/2015

Description: Script for changing the RECEIPT model data load to Incremental in HPXR

Ticket:  CCS#4772

Update Log:
Change Date		Developer			Change description
-------------------------------------------------------------------------------
08/17/2015		Jody Pilsworth		Created




Notes: 
-------------------------------------------------------------------------------
RECEIPT_FACT PK:
RCPT_ID = RCPT.RCPT_ID  (Note that this is the PK for RCPT table in Facets)
PMT_SEQ_NO = BLRC.BLRC_SEQ_NO (note that the PK for BLRC includes BLEI_CK)
BILL_DUE_DT_KEY = BLRC.BLBL_DUE_DATE
RCPT_CREAT_DT_KEY = RCPT.RCPT_CREATE_DTM (Note that the ms are currently getting stripped off due to infa) 

RECEIPT_DIM PK:



-------------------------------------------------------------------------------



*/




