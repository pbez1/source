
/*

DDL Script for Analytics Completion Factors Reporting Data

Edit History:
Date		Developer			Change
-------------------------------------------------------
05/13/2016	Jody Pilsworth		Created

-------------------------------------------------------

 */

USE HPXR
GO

IF OBJECT_ID('RPT_COMPLETION_FACTORS') IS NOT NULL
BEGIN
    DROP TABLE dbo.RPT_COMPLETION_FACTORS
    PRINT '<<< DROPPED TABLE RPT_COMPLETION_FACTORS >>>'
END
go

CREATE TABLE dbo.RPT_COMPLETION_FACTORS
(
	SERVICE_YRMO			INTEGER			NOT NULL	--Service Year/Month YYYYMM
	,PAID_THROUGH_YRMO		INTEGER			NOT NULL	--Paid Through Year/Month YYYYMM
	,LOB					VARCHAR(50)		NOT NULL	--Line Of Business
	,FACTOR_TYPE			VARCHAR(50)		NOT NULL	--Completion Factor Type
	,UNIT_TYPE				VARCHAR(50)		NOT NULL	--Completion Factor Unit Type
	,ACTUAL_AMT				MONEY			NOT NULL	--Actual Amount
	,ESTIMATED_AMT			MONEY			NOT NULL	--Estimated Amount
	,ACTIVE_IND				CHAR(1)			NOT NULL	--Active or Most current Record indicator Y/N
	,LOAD_DT				DATETIME		NOT NULL	--Derived at Load Time
	,CONSTRAINT RPT_COMPLETION_FACTORS_PK PRIMARY KEY CLUSTERED 
		(
			SERVICE_YRMO
			,PAID_THROUGH_YRMO
			,LOB
			,FACTOR_TYPE
			,UNIT_TYPE
		)
);
GO

-- Creating Indexes
--CREATE INDEX RPT_COMPLETION_FACTORS_IX1 ON dbo.RPT_COMPLETION_FACTORS (#######);

IF OBJECT_ID('RPT_COMPLETION_FACTORS') IS NOT NULL
    PRINT '<<< CREATED TABLE RPT_COMPLETION_FACTORS >>>'
ELSE
    PRINT '<<< FAILED CREATING TABLE RPT_COMPLETION_FACTORS >>>'
go

-- Create Foreign Keys:

--ALTER TABLE RPT_COMPLETION_FACTORS ADD CONSTRAINT RPT_COMPLETION_FACTORS_FK1
--    FOREIGN KEY ()
--    REFERENCES <tableName>()
--go


/*************************************************************************************/

/*

-- Testing:
Select * From dbo.RPT_COMPLETION_FACTORS


*/