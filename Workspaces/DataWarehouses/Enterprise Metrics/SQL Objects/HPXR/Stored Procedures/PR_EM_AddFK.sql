USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[PR_EM_AddFK]    Script Date: 11/15/2012 1:24:56 PM ******/
DROP PROCEDURE [dbo].[PR_EM_AddFK]
GO

/****** Object:  StoredProcedure [dbo].[PR_EM_AddFK]    Script Date: 11/15/2012 1:24:56 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2012-11-15
-- Description:	Add FKs 
-- Change Log:
-- Change Date		Change User			Change Description
-- 2013-10-07		James Hanson		Created new sproc from PR_EM_AddFKIndex to just create the FKs. Indexes will be in a seperate sproc.
--
-- =============================================
--exec PR_EM_AddFK
CREATE PROCEDURE [dbo].[PR_EM_AddFK]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

--Foreign Keys
--EM_MeasureResultFact
	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_DATE_PERIOD_END')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultFact_DATE_PERIOD_END] FOREIGN KEY([PeriodDateEndKey])
		REFERENCES [dbo].[DATE_DIM] ([DT_KEY])
	

		ALTER TABLE [dbo].[EM_MeasureResultFact] CHECK CONSTRAINT [FK_EM_MeasureResultFact_DATE_PERIOD_END]
	END
	
	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_DATE_PERIOD_START')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultFact_DATE_PERIOD_START] FOREIGN KEY([PeriodDateStartKey])
		REFERENCES [dbo].[DATE_DIM] ([DT_KEY])
	

		ALTER TABLE [dbo].[EM_MeasureResultFact] CHECK CONSTRAINT [FK_EM_MeasureResultFact_DATE_PERIOD_START]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_EM_INDEX_DEFINITION_DIM')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
		)	
	BEGIN

		ALTER TABLE [dbo].[EM_MeasureResultFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultFact_EM_INDEX_DEFINITION_DIM] FOREIGN KEY(IndexDefinitionKey)
		REFERENCES [dbo].[EM_IndexDefinitionDim] (IndexDefinitionKey)
	

		ALTER TABLE [dbo].[EM_MeasureResultFact] CHECK CONSTRAINT [FK_EM_MeasureResultFact_EM_INDEX_DEFINITION_DIM]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_EM_MEASURE_DEFINITION_DIM')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultFact_EM_MEASURE_DEFINITION_DIM] FOREIGN KEY(MeasureDefinitionKey)
		REFERENCES [dbo].[EM_MeasureDefinitionDim] (MeasureDefinitionKey)
	

		ALTER TABLE [dbo].[EM_MeasureResultFact] CHECK CONSTRAINT [FK_EM_MeasureResultFact_EM_MEASURE_DEFINITION_DIM]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_EM_METRIC_DEFINITION_DIM')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultFact_EM_METRIC_DEFINITION_DIM] FOREIGN KEY(MetricDefinitionKey)
		REFERENCES [dbo].[EM_MetricDefinitionDim] (MetricDefinitionKey)
	

		ALTER TABLE [dbo].[EM_MeasureResultFact] CHECK CONSTRAINT [FK_EM_MeasureResultFact_EM_METRIC_DEFINITION_DIM]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_EM_SPAN_DIM')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultFact_EM_SPAN_DIM] FOREIGN KEY(SpanKey)
		REFERENCES [dbo].[EM_SpanDim] (SpanKey)
	

		ALTER TABLE [dbo].[EM_MeasureResultFact] CHECK CONSTRAINT [FK_EM_MeasureResultFact_EM_SPAN_DIM]
	END
	
	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_TimeDim_END')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultFact_TimeDim_END] FOREIGN KEY([PeriodTimeEndKey])
		REFERENCES [dbo].[TimeDim] ([TimeKey])
	
		ALTER TABLE [dbo].[EM_MeasureResultFact] CHECK CONSTRAINT [FK_EM_MeasureResultFact_TimeDim_END]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_TimeDim_START')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultFact_TimeDim_START] FOREIGN KEY([PeriodTimeStartKey])
		REFERENCES [dbo].[TimeDim] ([TimeKey])

		ALTER TABLE [dbo].[EM_MeasureResultFact] CHECK CONSTRAINT [FK_EM_MeasureResultFact_TimeDim_START]
	END

	--EM_MeasureResultDetailFact

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_DATE_DIM_END')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_DATE_DIM_END] FOREIGN KEY([PeriodDateEndKey])
		REFERENCES [dbo].[DATE_DIM] ([DT_KEY])


		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_DATE_DIM_END]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_DATE_DIM_START')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_DATE_DIM_START] FOREIGN KEY([PeriodDateStartKey])
		REFERENCES [dbo].[DATE_DIM] ([DT_KEY])


		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_DATE_DIM_START]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureDefinitionDim')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureDefinitionDim] FOREIGN KEY([MeasureDefinitionKey])
		REFERENCES [dbo].[EM_MeasureDefinitionDim] ([MeasureDefinitionKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureDefinitionDim]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim] FOREIGN KEY([MeasureResultAttributesKey1])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim2')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim2] FOREIGN KEY([MeasureResultAttributesKey2])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim2]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim3')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim3] FOREIGN KEY([MeasureResultAttributesKey3])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim3]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim4')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim4] FOREIGN KEY([MeasureResultAttributesKey4])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim4]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim5')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim5] FOREIGN KEY([MeasureResultAttributesKey5])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim5]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim6')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim6] FOREIGN KEY([MeasureResultAttributesKey6])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim6]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim7')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim7] FOREIGN KEY([MeasureResultAttributesKey7])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim7]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim8')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim8] FOREIGN KEY([MeasureResultAttributesKey8])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim8]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim9')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim9] FOREIGN KEY([MeasureResultAttributesKey9])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim9]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim10')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim10] FOREIGN KEY([MeasureResultAttributesKey10])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim10]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim11')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim11] FOREIGN KEY([MeasureResultAttributesKey11])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim11]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim12')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim12] FOREIGN KEY([MeasureResultAttributesKey12])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim12]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim13')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim13] FOREIGN KEY([MeasureResultAttributesKey13])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim13]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim14')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim14] FOREIGN KEY([MeasureResultAttributesKey14])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim14]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim15')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim15] FOREIGN KEY([MeasureResultAttributesKey15])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim15]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim16')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim16] FOREIGN KEY([MeasureResultAttributesKey16])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim16]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim17')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim17] FOREIGN KEY([MeasureResultAttributesKey17])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim17]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim18')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim18] FOREIGN KEY([MeasureResultAttributesKey18])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim18]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim19')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim19] FOREIGN KEY([MeasureResultAttributesKey19])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim19]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim20')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim20] FOREIGN KEY([MeasureResultAttributesKey20])
		REFERENCES [dbo].[EM_MeasureResultAttributeDim] ([MeasureResultAttributesKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim20]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailtFact_TimeDim_START')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailtFact_TimeDim_START] FOREIGN KEY([PeriodTimeStartKey])
		REFERENCES [dbo].[TimeDim] ([TimeKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailtFact_TimeDim_START]
	END

	IF NOT EXISTS 
		(	SELECT * 
			FROM sys.foreign_keys 
			WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailtFact_TimeDim_END')
			AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
		)	
	BEGIN
		ALTER TABLE [dbo].[EM_MeasureResultDetailFact]  WITH CHECK ADD  CONSTRAINT [FK_EM_MeasureResultDetailtFact_TimeDim_END] FOREIGN KEY([PeriodTimeEndKey])
		REFERENCES [dbo].[TimeDim] ([TimeKey])

		ALTER TABLE [dbo].[EM_MeasureResultDetailFact] CHECK CONSTRAINT [FK_EM_MeasureResultDetailtFact_TimeDim_END]
	END

	

END
GO


