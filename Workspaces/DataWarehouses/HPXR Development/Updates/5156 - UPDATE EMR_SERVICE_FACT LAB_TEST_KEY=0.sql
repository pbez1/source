--manually add LAB_TEST_KEY to table first

use HPXR
GO

update [dbo].[EMR_SERVICE_FACT]
set LAB_TEST_KEY = 0
GO

ALTER TABLE [dbo].[EMR_SERVICE_FACT]
	ALTER COLUMN [LAB_TEST_KEY] bigint NOT NULL
GO