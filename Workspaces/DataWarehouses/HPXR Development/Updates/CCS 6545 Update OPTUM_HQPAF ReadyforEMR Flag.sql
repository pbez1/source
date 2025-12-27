/**************************************************************************************************
Created on: 2/28/2016
Created by: Kelsang Milob
Purpose:	Update stage.OPTUM_HQPAF ReadyforEMR flag to 1 for Final files:
			OPT_PAC_PSEUDCLAIM_20160125.txt
			OPT_PAC_PSEUDCLAIM_20170208.txt

****************************************************************************************************/
USE HPXR_STAGE
GO

SELECT ReadyforEMR, FILE_NAME, COUNT(*)
FROM stage.OPTUM_HQPAF
GROUP BY
ReadyforEMR, FILE_NAME
ORDER BY FILE_NAME

BEGIN TRAN
UPDATE stage.OPTUM_HQPAF
SET ReadyforEMR = 1
WHERE FILE_NAME IN('D:\Informatica\Files\OPTUM\HQPAF\OPT_PAC_PSEUDCLAIM_20160125.txt'
					,'D:\Informatica\Files\OPTUM\HQPAF\OPT_PAC_PSEUDCLAIM_20170208.txt'
					)


SELECT ReadyforEMR, FILE_NAME, COUNT(*)
FROM stage.OPTUM_HQPAF
GROUP BY
ReadyforEMR, FILE_NAME
ORDER BY FILE_NAME

-- ROLLBACK TRAN
-- COMMIT TRAN


