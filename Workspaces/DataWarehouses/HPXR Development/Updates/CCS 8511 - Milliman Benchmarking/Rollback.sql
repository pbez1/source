USE AUX_STAGE
GO

DROP TABLE IF EXISTS [bi].[MillimanBenchmarkingCensusData]
DROP TABLE IF EXISTS [bi].[MillimanBMMedicaidPayerTypeXWalk]
DROP TABLE IF EXISTS [bi].[MillimanCohort]
DROP TABLE IF EXISTS [bi].[MillimanCohortMember]
DROP TABLE IF EXISTS [bi].[MillimanHCGInputClaims]
DROP TABLE IF EXISTS [bi].[MillimanHCGInputMemberMonths]
DROP TABLE IF EXISTS [bi].[MillimanHCGInputPharmacy]
DROP TABLE IF EXISTS [bi].[MillimanHCGOutputAdmits]
DROP TABLE IF EXISTS [bi].[MillimanHCGOutputClaims]
DROP TABLE IF EXISTS [bi].[MillimanHCGOutputMemberMonths]
DROP TABLE IF EXISTS [bi].[MillimanHCGOutputPharmacy]

DROP PROCEDURE IF EXISTS [bi].[spMillimanHCGExtractMemberMonths]
DROP PROCEDURE IF EXISTS [bi].[spMillimanHCGExtractClaims]
DROP PROCEDURE IF EXISTS [bi].[spMillimanHCGExtractRx] 
DROP PROCEDURE IF EXISTS [bi].[spMillimanBenchmarkingStageCensusData]
DROP PROCEDURE IF EXISTS [bi].[spMillimanGetCohortData]