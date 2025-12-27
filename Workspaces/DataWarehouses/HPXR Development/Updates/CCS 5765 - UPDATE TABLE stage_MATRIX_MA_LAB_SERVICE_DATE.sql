USE HPXR
GO
/*
Created on: 06/30/2016
Created by: Milob
Purpose: Update SERVICE_DATE to the correct value. The fix was also made in 
		 the SSIS package: Matrix_File_Import.dtsx
*/
UPDATE ML
SET SERVICE_DATE = CONVERT(Date,cast(COLLECTION_DATE as char(8)),112)
FROM stage.MATRIX_MA_LAB ML

