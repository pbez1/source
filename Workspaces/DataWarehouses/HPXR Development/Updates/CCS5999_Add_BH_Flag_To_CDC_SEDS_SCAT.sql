
/*

Script:  CCS5999_Add_BH_Flag_To_CDC_SEDS_SCAT.sql
Developer:  Jody Pilsworth
Date: 9/22/2016

Description: Script for adding Behavioral Health indicator from MDS Service entity to CDC_SEDS_SCAT

Ticket:  CCS#5999

Update Log:
Change Date		Developer			Change description
-------------------------------------------------------------------------------
09/22/2016		Jody Pilsworth		Created

*/

USE HPXR
GO

-- Adding BEHAVIORAL_HEALTH_IND column
ALTER TABLE HPXR.stage.CDC_SEDS_SCAT
ADD BEHAVIORAL_HEALTH_IND CHAR(1) NULL;
GO
UPDATE HPXR.stage.CDC_SEDS_SCAT
SET BEHAVIORAL_HEALTH_IND = 'N';
GO
ALTER TABLE HPXR.stage.CDC_SEDS_SCAT
ALTER COLUMN BEHAVIORAL_HEALTH_IND CHAR(1) NOT NULL;
GO

ALTER TABLE HPXR.stage.CDC_SEDS_SCAT
ADD ORIG_BEHAVIORAL_HEALTH_IND CHAR(1) NULL;
GO
UPDATE HPXR.stage.CDC_SEDS_SCAT
SET ORIG_BEHAVIORAL_HEALTH_IND = 'N';
GO
ALTER TABLE HPXR.stage.CDC_SEDS_SCAT
ALTER COLUMN ORIG_BEHAVIORAL_HEALTH_IND CHAR(1) NOT NULL;
GO


/*

Select * From HPXR.stage.CDC_SEDS_SCAT

Select * Into HPXR.stage.CDC_SEDS_SCAT_Backup20160922 From HPXR.stage.CDC_SEDS_SCAT

Truncate Table HPXR.stage.CDC_SEDS_SCAT


-- Detecting Differences
Select S.BEHAVIORAL_HEALTH_IND, SD.*
FROM HPXR.dbo.SERVICE_DIM AS SD
	INNER JOIN HPXR.stage.CDC_SEDS_SCAT AS S
		ON S.SERV_CD = SD.SERV_CD
			AND S.CURRENT_IND = 'Y'
			AND S.BEHAVIORAL_HEALTH_IND <> SD.BEHAVIORAL_HEALTH_IND;

-- Updating SERVICE_DIM Where BH Ind flag differs
UPDATE SD
SET BEHAVIORAL_HEALTH_IND = S.BEHAVIORAL_HEALTH_IND
FROM HPXR.dbo.SERVICE_DIM AS SD
	INNER JOIN HPXR.stage.CDC_SEDS_SCAT AS S
		ON S.SERV_CD = SD.SERV_CD
			AND S.CURRENT_IND = 'Y'
			AND S.BEHAVIORAL_HEALTH_IND <> SD.BEHAVIORAL_HEALTH_IND;

-- Testing:
Select Distinct SERV_CD,BEHAVIORAL_HEALTH_IND
From HPXR.dbo.SERVICE_DIM
Where BEHAVIORAL_HEALTH_IND = 'Y'
Order By SERV_CD

Select Top 5 * 
From HPXR.dbo.SERVICE_DIM
Where SERV_CLAIM_TYPE_CD = 'MEDICAL'

Select SERV_CLAIM_TYPE_CD, Count(*)
From HPXR.dbo.SERVICE_DIM
Group By SERV_CLAIM_TYPE_CD
Order by SERV_CLAIM_TYPE_CD


!! Ones that changed !!
SESE/Service Code	DESCRIPTION
8123	ABA Therapy OP MD/DO
8124	Mental professional child OP Bereavement MD/DO
8125	Mental professional adult OP Bereavement MD/DO
8126	Mental professional adult OP MD/DO
8127	Mental professional child OP MD/DO
8128	Behavioral Health Assessment
8143	Mental professional adult OP Primary Care Setting
8144	Mental professional child OP Primary Care Setting
8252	Mental professional OP PA req
8253	Mental professional IP PA req
8254	Mental professional residential PA req
8304	Chemical hospital visit IP-Non Physician
8305	Chemical hospital visit residential-Non Physician
8306	Chemical professional adult OP Primary Care Setting
8307	Chemical professional child OP Primary Care Setting
8308	MH/CD Office Visit Primary Care Setting
8313	Chemical office-Non Physician
8322	Chemical professional OP PA req 
8323	Chemical professional IP PA req 
8324	Chemical professional Res PA req 
8350	Drug Screen
8410	Chemical Detox
9814	Mental health/chemical internal use only (Mod AG)



*/