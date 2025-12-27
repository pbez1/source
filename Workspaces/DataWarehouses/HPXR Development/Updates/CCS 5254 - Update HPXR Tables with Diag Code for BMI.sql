/***********************************************************************************************/
use HPXR
/***********************************************************************************************/


--ICD 10 codes
SELECT 
       ESF.EMR_SRCKEY,
	   ESF.EMR_RECORD_NUM,
       'ICD-10' AS DIAG_TYPE_DESC,
       CASE
             WHEN CAST(EBD.BMI AS FLOAT) < 20 THEN 'Z681'
             WHEN CAST(EBD.BMI AS FLOAT) Between 20.00 and 20.99 THEN 'Z6820'
             WHEN CAST(EBD.BMI AS FLOAT) Between 21.00 and 21.99 THEN 'Z6821'
             WHEN CAST(EBD.BMI AS FLOAT) Between 22.00 and 22.99 THEN 'Z6822'
             WHEN CAST(EBD.BMI AS FLOAT) Between 23.00 and 23.99 THEN 'Z6823'
             WHEN CAST(EBD.BMI AS FLOAT) Between 24.00 and 24.99 THEN 'Z6824'
             WHEN CAST(EBD.BMI AS FLOAT) Between 25.00 and 25.99 THEN 'Z6825'
             WHEN CAST(EBD.BMI AS FLOAT) Between 26.00 and 26.99 THEN 'Z6826'
             WHEN CAST(EBD.BMI AS FLOAT) Between 27.00 and 27.99 THEN 'Z6827'
             WHEN CAST(EBD.BMI AS FLOAT) Between 28.00 and 28.99 THEN 'Z6828'
             WHEN CAST(EBD.BMI AS FLOAT) Between 29.00 and 29.99 THEN 'Z6829'
             WHEN CAST(EBD.BMI AS FLOAT) Between 30.00 and 30.99 THEN 'Z6830'
             WHEN CAST(EBD.BMI AS FLOAT) Between 31.00 and 31.99 THEN 'Z6831'
             WHEN CAST(EBD.BMI AS FLOAT) Between 32.00 and 32.99 THEN 'Z6832'
             WHEN CAST(EBD.BMI AS FLOAT) Between 33.00 and 33.99 THEN 'Z6833'
             WHEN CAST(EBD.BMI AS FLOAT) Between 34.00 and 34.99 THEN 'Z6834'
             WHEN CAST(EBD.BMI AS FLOAT) Between 35.00 and 35.99 THEN 'Z6835'
             WHEN CAST(EBD.BMI AS FLOAT) Between 36.00 and 36.99 THEN 'Z6836'
             WHEN CAST(EBD.BMI AS FLOAT) Between 37.00 and 37.99 THEN 'Z6837'
             WHEN CAST(EBD.BMI AS FLOAT) Between 38.00 and 38.99 THEN 'Z6838'
             WHEN CAST(EBD.BMI AS FLOAT) Between 39.00 and 39.99 THEN 'Z6839'
             WHEN CAST(EBD.BMI AS FLOAT) Between 40.00 and 44.99 THEN 'Z6841'
             WHEN CAST(EBD.BMI AS FLOAT) Between 45.00 and 49.99 THEN 'Z6842'
             WHEN CAST(EBD.BMI AS FLOAT) Between 50.00 and 59.99 THEN 'Z6843'
             WHEN CAST(EBD.BMI AS FLOAT) Between 60.00 and 69.99 THEN 'Z6844'
             WHEN CAST(EBD.BMI AS FLOAT) >= 70 THEN 'Z6845'
             ELSE ''
       END AS DIAG_CD
INTO #Diags
FROM HPXR.dbo.vwEMR_SERVICE_FACT ESF
       INNER JOIN HPXR.dbo.vwEMR_BIO_DIM EBD ON ESF.EMR_BIO_KEY = EBD.EMR_BIO_KEY
       INNER JOIN HPXR.dbo.vwEMR_SOURCE_DIM ESD ON ESF.EMR_SOURCE_KEY = ESD.EMR_SOURCE_KEY
             AND ESD.SOURCE_CD = 'OMGBMI'
WHERE 
	ESF.SERVICE_DT_KEY >= 20151001
	and BMI is not null
	and BMI <> 0

/***********************************************************************************************/

--ICD 9 codes
INSERT INTO #Diags
SELECT 
       ESF.EMR_SRCKEY,
	   ESF.EMR_RECORD_NUM,
       'ICD-9' AS DIAG_TYPE_DESC,
       CASE
             WHEN CAST(EBD.BMI AS FLOAT) < 19 THEN 'V850'
             WHEN CAST(EBD.BMI AS FLOAT) Between 19.00 and 24.99 THEN 'V851'
             WHEN CAST(EBD.BMI AS FLOAT) Between 25.00 and 25.99 THEN 'V8521'
             WHEN CAST(EBD.BMI AS FLOAT) Between 26.00 and 26.99 THEN 'V8522'
             WHEN CAST(EBD.BMI AS FLOAT) Between 27.00 and 27.99 THEN 'V8523'
             WHEN CAST(EBD.BMI AS FLOAT) Between 28.00 and 28.99 THEN 'V8524'
             WHEN CAST(EBD.BMI AS FLOAT) Between 29.00 and 29.99 THEN 'V8525'
             WHEN CAST(EBD.BMI AS FLOAT) Between 30.00 and 30.99 THEN 'V8530'
             WHEN CAST(EBD.BMI AS FLOAT) Between 31.00 and 31.99 THEN 'V8531'
             WHEN CAST(EBD.BMI AS FLOAT) Between 32.00 and 32.99 THEN 'V8532'
             WHEN CAST(EBD.BMI AS FLOAT) Between 33.00 and 33.99 THEN 'V8533'
             WHEN CAST(EBD.BMI AS FLOAT) Between 34.00 and 34.99 THEN 'V8534'
             WHEN CAST(EBD.BMI AS FLOAT) Between 35.00 and 35.99 THEN 'V8535'
             WHEN CAST(EBD.BMI AS FLOAT) Between 36.00 and 36.99 THEN 'V8536'
             WHEN CAST(EBD.BMI AS FLOAT) Between 37.00 and 37.99 THEN 'V8537'
             WHEN CAST(EBD.BMI AS FLOAT) Between 38.00 and 38.99 THEN 'V8538'
             WHEN CAST(EBD.BMI AS FLOAT) Between 39.00 and 39.99 THEN 'V8539'
             WHEN CAST(EBD.BMI AS FLOAT) Between 40.00 and 44.99 THEN 'V8541'
             WHEN CAST(EBD.BMI AS FLOAT) Between 45.00 and 49.99 THEN 'V8542'
             WHEN CAST(EBD.BMI AS FLOAT) Between 50.00 and 59.99 THEN 'V8543'
             WHEN CAST(EBD.BMI AS FLOAT) Between 60.00 and 69.99 THEN 'V8544'
             WHEN CAST(EBD.BMI AS FLOAT) >= 70 THEN 'V8545'
             ELSE ''
       END AS DIAG_CD
FROM HPXR.dbo.vwEMR_SERVICE_FACT ESF
       INNER JOIN HPXR.dbo.vwEMR_BIO_DIM EBD ON ESF.EMR_BIO_KEY = EBD.EMR_BIO_KEY
       INNER JOIN HPXR.dbo.vwEMR_SOURCE_DIM ESD ON ESF.EMR_SOURCE_KEY = ESD.EMR_SOURCE_KEY
             AND ESD.SOURCE_CD = 'OMGBMI'
WHERE 
	ESF.SERVICE_DT_KEY < 20151001
	and BMI is not null
	and BMI <> 0

/***********************************************************************************************/

 --load necessary data into final data set   
SELECT DISTINCT	
	DD2.EMR_SRCKEY
	,DD2.EMR_RECORD_NUM
	,ESF.DIAG_GROUP_KEY
	,DD.DIAG_KEY
	,DD2.DIAG_CD
	,DD.DIAG_CD_DESC
	,EBD.BMI
	,ESF.EMR_SOURCE_KEY
INTO #final
FROM HPXR.dbo.vwDIAGNOSIS_DIM DD
	INNER JOIN #Diags DD2 
		ON DD.DIAG_CD = DD2.DIAG_CD
		AND DD2.DIAG_TYPE_DESC = DD.DIAG_TYPE_DESC
	INNER JOIN HPXR.dbo.vwEMR_SERVICE_FACT ESF 
		ON DD2.EMR_SRCKEY = ESF.EMR_SRCKEY
		AND DD2.EMR_RECORD_NUM = ESF.EMR_RECORD_NUM
	INNER JOIN HPXR.dbo.vwEMR_BIO_DIM EBD 
		ON ESF.EMR_BIO_KEY = EBD.EMR_BIO_KEY
	INNER JOIN HPXR.dbo.vwEMR_SOURCE_DIM ESD 
		ON ESF.EMR_SOURCE_KEY = ESD.EMR_SOURCE_KEY
		AND ESD.SOURCE_CD = 'OMGBMI'

--select * from #final
/***********************************************************************************************/

--Update Primary Diag Key on EMR_SERVICE_FACT

begin tran foo

UPDATE EMR_SERVICE_FACT
set DIAG_PRIM_KEY = final.DIAG_KEY
from #final final
where
	EMR_SERVICE_FACT.EMR_SRCKEY = final.EMR_SRCKEY
	and
	EMR_SERVICE_FACT.EMR_RECORD_NUM = final.EMR_RECORD_NUM
	and 
	EMR_SERVICE_FACT.EMR_SOURCE_KEY = final.EMR_SOURCE_KEY

--rollback tran foo
commit tran foo
/***********************************************************************************************/

--Update DIAG_KEY on EMR_DIAG_BRIDGE

begin tran foo

UPDATE EMR_DIAG_BRIDGE
set DIAG_CD = final.DIAG_CD
	,DIAG_KEY = final.DIAG_KEY
from #final final
where EMR_DIAG_BRIDGE.DIAG_GROUP_KEY = final.DIAG_GROUP_KEY

--rollback tran foo
commit tran foo

/***********************************************************************************************/
DROP TABLE #Diags
DROP TABLE #final
/***********************************************************************************************/



