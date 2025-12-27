USE HPXR 
GO
IF OBJECT_ID('dbo.RiskPoolPlanFactorCrosswalk') IS NOT NULL
BEGIN
    DROP TABLE dbo.RiskPoolPlanFactorCrosswalk
    IF OBJECT_ID('dbo.RiskPoolPlanFactorCrosswalk') IS NOT NULL
        PRINT '<<< FAILED DROPPING TABLE dbo.RiskPoolPlanFactorCrosswalk >>>'
    ELSE
        PRINT '<<< DROPPED TABLE dbo.RiskPoolPlanFactorCrosswalk >>>'
END
GO
CREATE TABLE dbo.RiskPoolPlanFactorCrosswalk
(
	PDPD_ID char(8) NOT NULL,
	Description varchar(70) NULL,
	OfficeVisit varchar(20) NULL,
	HospitalVisit varchar(20) NULL,
 CONSTRAINT PK_PDPD_ID PRIMARY KEY CLUSTERED 
	(
		PDPD_ID ASC
	)
)
GO
IF OBJECT_ID('dbo.RiskPoolPlanFactorCrosswalk') IS NOT NULL
    PRINT '<<< CREATED TABLE dbo.RiskPoolPlanFactorCrosswalk >>>'
ELSE
    PRINT '<<< FAILED TO CREATED TABLE dbo.RiskPoolPlanFactorCrosswalk >>>'
GO
