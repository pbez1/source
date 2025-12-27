use HPXR

update EXCHANGE_EMS_DIM
set STATUS_DESC = 'Ready For Extraction'
where STATUS_CODE = 'RE'