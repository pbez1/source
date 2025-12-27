USE AUX_DATA
GO

DROP TABLE IF EXISTS [bi].[MillimanBenchmarkingInput]
GO



USE AUX_STAGE
GO

DROP TABLE IF EXISTS [bi].[MillimanBenchmarkingInputStaging]
GO

DROP TABLE IF EXISTS [bi].[MillimanBMMedicaidPayerTypeXWalk]
GO

DROP TABLE IF EXISTS [bi].[MillimanBenchmarkingCensusFileDataConfig]
GO

DROP TABLE IF EXISTS [bi].[MillimanBenchmarkingCensusFileData]
GO

DROP VIEW IF EXISTS [bi].[vwMillimanCohortMembers]
GO

DROP PROCEDURE IF EXISTS [bi].[spMillimanBenchmarkingGetDataForCohort]
GO

DROP PROCEDURE IF EXISTS [bi].[spMillimanBenchmarkingStageCensusFileData]
GO

DROP PROCEDURE IF EXISTS [bi].[spMillimanBenchmarkingLoadStagedOutputData]
GO