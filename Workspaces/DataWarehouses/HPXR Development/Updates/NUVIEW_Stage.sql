/*

Script: NUVIEW_Stage.SQL
Developer:  Jody Pilsworth
Date:  10/4/2013

Purpose:  Script Create the Nuview Stage Table in HPXR

*/

Use HPXR
GO

IF OBJECT_ID('stage.NUVIEW') IS NOT NULL Drop Table stage.NUVIEW;
GO

CREATE TABLE stage.NUVIEW
(
    EmployeeID              varchar(10) NOT NULL,
    EmployeeLastName         varchar(50),
    EmployeeFirstName        varchar(50),
    EmployeeMiddleInitial            varchar(50),
    EmployeeNickname         varchar(50),
    PSAStatus        varchar(50),
    HireDate           datetime,
    DepartmentCode              varchar(20),
    DepartmentName          varchar(100),
    DepartmentDesc          varchar(200),
    UnitCode              varchar(20),
    UnitName          varchar(100),
    DivisionCode              varchar(50),
    DivisionName          varchar(100),
    JobCode              varchar(50),
    JobTitle         varchar(100),
    JobEffectiveDate         datetime,
    CompanyCode              varchar(20),
    CompanyName          varchar(100),
    LocationCode              varchar(50),
    LocationName          varchar(100),
    Supervisor              varchar(20),
    SupervisorName          varchar(100),
    Extension        varchar(20),
    EmailWork        varchar(200),
    NetworkLogin  varchar(20),
    EmailName     varchar(50),
    CellPhone        varchar(20),
    WorkPhone        varchar(20),
    WorkStatus           varchar(50),
    OriginalHireDate datetime,
    ExemptionStatus  varchar(20),
    WorkHours           varchar(20),
    EmployeeSec              varchar(20),
    EmployeeRole           varchar(20),
    EmployeeGender           varchar(20),
    --USER_KEY integer NOT NULL,
    CONSTRAINT [NUVIEW_PK] PRIMARY KEY CLUSTERED 
	(
		EmployeeID ASC
	)
);
GO

-- ======================================================

/*

-- Testing:
Select * From stage.NUVIEW 
Select * From stage.NUVIEW Where EmployeeSec = 'e0943'
Select * From USER_DIM Where USER_ID = 'e0943' OR UPPER(USER_NAME) Like '%LATHROP%'


SELECT 
USER_DIM.USER_KEY as USER_KEY
,USER_DIM.USER_NAME as USER_NAME
--, USER_DIM.USER_GRP_ID as USER_GRP_ID, USER_DIM.USER_GRP_NAME as USER_GRP_NAME, USER_DIM.USER_SITE_CD as USER_SITE_CD, USER_DIM.INS_AUDIT_KEY as INS_AUDIT_KEY, USER_DIM.UPD_AUDIT_KEY as UPD_AUDIT_KEY, USER_DIM.USER_DEPT_ID as USER_DEPT_ID
, USER_DIM.USER_ID as USER_ID 
FROM USER_DIM
ORDER BY USER_DIM.USER_NAME

Select * From USER_DIM Where USER_ID = 'e1215'

SELECT DISTINCT CER_USGU_USERGRP_U.USGR_USUS_ID, CER_USGU_USERGRP_U.USGU_DESC, CER_USUS_USER_D.USUS_ID, CER_USUS_USER_D.USUS_DESC, CER_USUS_USER_D.USUS_SITE_CODE, CER_USIN_USER_T.USIN_DEPT_ID 
FROM
	CER_USUS_USER_D 
		LEFT JOIN CER_USGU_USERGRP_U 
			ON CER_USGU_USERGRP_U.USUS_ID=CER_USUS_USER_D.USUS_ID
		LEFT JOIN CER_USIN_USER_T
			ON CER_USIN_USER_T.USUS_ID = CER_USUS_USER_D.USUS_ID
Where CER_USUS_USER_D.USUS_ID = 'e1215'

*/

