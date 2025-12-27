USE [HPXR]
GO

/****** Object:  Table [stage].[MillimanBenchmarkingCensusFileDataConfig]    Script Date: 10/17/2018 9:57:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[MillimanBenchmarkingCensusFileDataConfig](
	[MillimanBenchmarkingCensusFileDataConfigID] [smallint] NOT NULL,
	[CohortDescription] [varchar](500) NOT NULL,
	[StartYearMonth] [int] NOT NULL,
	[EndYearMonth] [int] NOT NULL,
	[SeparateFilesByYear] [bit] NOT NULL,
	[Active] [bit] NOT NULL,
 CONSTRAINT [PK__Milliman__B2DFE13D19F4E7E2] PRIMARY KEY CLUSTERED 
(
	[MillimanBenchmarkingCensusFileDataConfigID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [stage].[MillimanBenchmarkingCensusFileDataConfig]  WITH CHECK ADD  CONSTRAINT [CHK_IsValidDateRange] CHECK  (([StartYearMonth]<=[EndYearMonth] AND TRY_CAST(CONVERT([varchar](10),[StartYearMonth])+'01' AS [date]) IS NOT NULL AND TRY_CAST(CONVERT([varchar](10),[EndYearMonth])+'01' AS [date]) IS NOT NULL))
GO

ALTER TABLE [stage].[MillimanBenchmarkingCensusFileDataConfig] CHECK CONSTRAINT [CHK_IsValidDateRange]
GO

EXEC sys.sp_addextendedproperty @name=N'Description', @value=N'Describes particular cohort' , @level0type=N'SCHEMA',@level0name=N'stage', @level1type=N'TABLE',@level1name=N'MillimanBenchmarkingCensusFileDataConfig', @level2type=N'COLUMN',@level2name=N'CohortDescription'
GO

EXEC sys.sp_addextendedproperty @name=N'Description', @value=N'The first year and month to get data for.' , @level0type=N'SCHEMA',@level0name=N'stage', @level1type=N'TABLE',@level1name=N'MillimanBenchmarkingCensusFileDataConfig', @level2type=N'COLUMN',@level2name=N'StartYearMonth'
GO

EXEC sys.sp_addextendedproperty @name=N'Description', @value=N'The last year and month to get data for.' , @level0type=N'SCHEMA',@level0name=N'stage', @level1type=N'TABLE',@level1name=N'MillimanBenchmarkingCensusFileDataConfig', @level2type=N'COLUMN',@level2name=N'EndYearMonth'
GO

EXEC sys.sp_addextendedproperty @name=N'Description', @value=N'Set whether or not this cohort data should be generated or not.' , @level0type=N'SCHEMA',@level0name=N'stage', @level1type=N'TABLE',@level1name=N'MillimanBenchmarkingCensusFileDataConfig', @level2type=N'COLUMN',@level2name=N'Active'
GO

EXEC sys.sp_addextendedproperty @name=N'Description', @value=N'Used to set parameters used in generating the various Milliman benchmarking cohorts.' , @level0type=N'SCHEMA',@level0name=N'stage', @level1type=N'TABLE',@level1name=N'MillimanBenchmarkingCensusFileDataConfig'
GO


