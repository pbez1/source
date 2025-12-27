
-- ===================================================================
-- HPXR Schema Update script: CCS2585_EligibilityFact.SQL
-- Purpose: To add the MEPE term date to the Fact table
--
-- Update History:
--	Developer	Modify Date		Modification
-- -------------------------------------------------------------------
-- Pilsworth	9/18/2013		Created
--
-- ===================================================================


USE HPXR
GO

-- Adding New Columns
--ALTER TABLE dbo.ELIGIBILITY_FACT
--ADD SPAN_START_DT_KEY integer NULL
--GO
--ALTER TABLE dbo.ELIGIBILITY_FACT
--ADD SPAN_END_DT_KEY integer NULL
--GO
ALTER TABLE dbo.ELIGIBILITY_FACT
ADD MEM_TERM_DT_KEY integer NULL
GO
-- Updating New Columns
UPDATE dbo.ELIGIBILITY_FACT
SET --SPAN_START_DT_KEY = ELIG_DT_KEY
	--,SPAN_END_DT_KEY = REC_CNCL_DT_KEY
	MEM_TERM_DT_KEY = REC_CNCL_DT_KEY
GO
-- Resetting Nullability on new columns
--ALTER TABLE dbo.ELIGIBILITY_FACT
--ALTER SPAN_START_DT_KEY integer NOT NULL
--GO
--ALTER TABLE dbo.ELIGIBILITY_FACT
--ALTER SPAN_END_DT_KEY integer NOT NULL
--GO
ALTER TABLE dbo.ELIGIBILITY_FACT
ALTER COLUMN MEM_TERM_DT_KEY integer NOT NULL
GO
-- Adding Constraints
--ALTER TABLE [dbo].[ELIGIBILITY_FACT] ADD CONSTRAINT [ELGTYFACT_SPAN_START_DT_KEY_FK] FOREIGN KEY([SPAN_START_DT_KEY])
--REFERENCES [dbo].[DATE_DIM] ([DT_KEY])
--GO
--ALTER TABLE [dbo].[ELIGIBILITY_FACT] ADD CONSTRAINT [ELGTYFACT_SPAN_END_DT_KEY_FK] FOREIGN KEY([SPAN_END_DT_KEY])
--REFERENCES [dbo].[DATE_DIM] ([DT_KEY])
--GO
ALTER TABLE [dbo].[ELIGIBILITY_FACT] ADD CONSTRAINT [ELGTYFACT_MEM_TERM_DT_KEY_FK] FOREIGN KEY([MEM_TERM_DT_KEY])
REFERENCES [dbo].[DATE_DIM] ([DT_KEY])
GO

