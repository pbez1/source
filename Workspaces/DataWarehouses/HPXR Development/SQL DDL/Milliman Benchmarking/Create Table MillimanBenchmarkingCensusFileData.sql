USE [HPXR]
GO

/****** Object:  Table [stage].[MillimanBenchmarkingCensusFileData]    Script Date: 10/17/2018 9:57:16 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [stage].[MillimanBenchmarkingCensusFileData](
	[MillimanBenchmarkingCensusFileDataID] [int] IDENTITY(1,1) NOT NULL,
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
	[BENEFIT_ID] [varchar](30) NOT NULL,
 CONSTRAINT [PK_MillimanBenchmarkingCensusFileData] PRIMARY KEY CLUSTERED 
(
	[MillimanBenchmarkingCensusFileDataID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [stage].[MillimanBenchmarkingCensusFileData]  WITH CHECK ADD  CONSTRAINT [FK_MillimanBenchmarkingCensusFileData_MillimanBenchmarkingCensusFileDataConfig] FOREIGN KEY([MillimanBenchmarkingCensusFileDataConfigID])
REFERENCES [stage].[MillimanBenchmarkingCensusFileDataConfig] ([MillimanBenchmarkingCensusFileDataConfigID])
GO

ALTER TABLE [stage].[MillimanBenchmarkingCensusFileData] CHECK CONSTRAINT [FK_MillimanBenchmarkingCensusFileData_MillimanBenchmarkingCensusFileDataConfig]
GO


