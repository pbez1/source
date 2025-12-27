use HPXR
GO

ALTER TABLE HOSPITAL_DIM
	ADD ADM_HR varchar(2)
		,DISCH_HR varchar(2)
		,STMNT_FROM_DT datetime
		,STMNT_TO_DT datetime
GO