USE [HPXR]
GO

/****** Object:  StoredProcedure [stage].[spMillimanBenchmarkingStageCensusFileData]    Script Date: 10/17/2018 9:59:23 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		Bill Vernon
-- Create date: 10/12/2018
-- Description:	Stage data for the Milliman Benchmarking census file based on the 
--				parameters in HPXR.stage.MillimanBenchmarkingCensusFileDataConfig
-- =============================================
CREATE PROCEDURE [stage].[spMillimanBenchmarkingStageCensusFileData]
AS
BEGIN

	SET NOCOUNT ON;

	IF OBJECT_ID('HPXR.stage.MillimanBenchmarkingCensusFileData') IS NULL
	BEGIN

		CREATE TABLE [stage].[MillimanBenchmarkingCensusFileData]
		(
			[MillimanBenchmarkingCensusFileDataID] [int] IDENTITY(1,1) NOT NULL PRIMARY KEY,
			[MillimanBenchmarkingCensusFileDataConfigID] [smallint] NOT NULL,
			[UserDefField1] [varchar](100) NOT NULL,
			[UserDefField2] [varchar](100) NOT NULL,
			[UserDefField3] [varchar](100) NOT NULL,
			[LOB] [varchar](10) NOT NULL,
			[PayerType] [varchar](3) NOT NULL,
			[BENCH_YM] [varchar](10) NOT NULL,
			[ZIP3] [varchar](3) NOT NULL,
			[GENDER] [varchar](1) NOT NULL,
			[AGE] [varchar](3) NOT NULL,
			[MM_UNITS] [int] NOT NULL,
			[BENEFIT_ID] [varchar](30) NOT NULL
		)

		ALTER TABLE [stage].[MillimanBenchmarkingCensusFileData]  WITH CHECK ADD  CONSTRAINT [FK_MillimanBenchmarkingCensusFileData_MillimanBenchmarkingCensusFileDataConfig] FOREIGN KEY([MillimanBenchmarkingCensusFileDataConfigID])
		REFERENCES [stage].[MillimanBenchmarkingCensusFileDataConfig] ([MillimanBenchmarkingCensusFileDataConfigID])

		ALTER TABLE [stage].[MillimanBenchmarkingCensusFileData] CHECK CONSTRAINT [FK_MillimanBenchmarkingCensusFileData_MillimanBenchmarkingCensusFileDataConfig]

	END

	TRUNCATE TABLE stage.MillimanBenchmarkingCensusFileData

	-- reset identity field
	DBCC CHECKIDENT ('stage.MillimanBenchmarkingCensusFileData', RESEED, 1)

	DECLARE curs CURSOR FOR 
	SELECT 
		MillimanBenchmarkingCensusFileDataConfigID
	FROM stage.MillimanBenchmarkingCensusFileDataConfig
	WHERE 
		Active = 1

	OPEN curs

	DECLARE @MillimanBenchmarkingCensusFileDataConfigID SMALLINT

	FETCH NEXT FROM curs INTO @MillimanBenchmarkingCensusFileDataConfigID

	WHILE @@FETCH_STATUS = 0
	BEGIN

		INSERT INTO stage.MillimanBenchmarkingCensusFileData
		(
			MillimanBenchmarkingCensusFileDataConfigID,
			UserDefField1,
			UserDefField2,
			UserDefField3,
			LOB,
			PayerType,
			BENCH_YM,
			ZIP3,
			GENDER,
			AGE,
			MM_UNITS,
			BENEFIT_ID
		)
		EXEC stage.spMillimanBenchmarkingGetDataForCohort @MillimanBenchmarkingCensusFileDataConfigID
		
		FETCH NEXT FROM curs INTO @MillimanBenchmarkingCensusFileDataConfigID

	END

	CLOSE curs

	DEALLOCATE curs

END
GO


