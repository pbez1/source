
/*

Script:  CCS4139_STAGE_CDML_NewField.sql
Developer:  Jody Pilsworth
Date: 1/15/2015

Description: Script for adding new field to stage CDML HPXR table

Ticket:  CCS#4139

Update Log:
Change Date		Developer			Change description
-------------------------------------------------------------------------------
01/15/2015		Jody Pilsworth		Created


*/

USE HPXR
GO

ALTER TABLE HPXR.stage.CMC_CDML_CL_LINE
ADD EHBD_ID_NVL CHAR(4) NULL
GO


