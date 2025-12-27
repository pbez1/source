use HPXR_STAGE

ALTER TABLE stage.aaRxNCPDPFormatted
	ADD SOURCE_CD varchar(10)
	, SOURCE_DESC varchar(100)
GO

UPDATE stage.aaRxNCPDPFormatted
set SOURCE_CD = 'MEDIMPACT'
	,SOURCE_DESC = 'Medimpact PBM'
GO

ALTER TABLE stage.aaRxNCPDPFormatted
	ALTER COLUMN SOURCE_CD varchar(10) not null
GO

ALTER TABLE stage.aaRxNCPDPFormatted
	ALTER COLUMN SOURCE_DESC varchar(100) not null
GO

/****** Object:  Index [PK_aaRxNCPDPFormatted]    Script Date: 1/12/2018 3:04:15 PM ******/
ALTER TABLE [stage].[aaRxNCPDPFormatted] DROP CONSTRAINT [PK_aaRxNCPDPFormatted] WITH ( ONLINE = OFF )
GO

/****** Object:  Index [PK_aaRxNCPDPFormatted]    Script Date: 1/12/2018 3:04:15 PM ******/
ALTER TABLE [stage].[aaRxNCPDPFormatted] ADD  CONSTRAINT [PK_aaRxNCPDPFormatted] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
	,SOURCE_CD asc
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


