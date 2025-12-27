USE [ReportAux]
GO


/****** Object:  Table [dbo].[EM_MeasureResult]    Script Date: 9/6/2012 10:45:45 AM ******/
if object_id('dbo.EM_MeasureResult') is not null
DROP TABLE [dbo].[EM_MeasureResult]
GO

/****** Object:  Table [dbo].[EM_MeasureResult]    Script Date: 9/6/2012 10:45:45 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EM_MeasureResult](
	[Measure_Result_sysid] [bigint] IDENTITY(1,1) NOT NULL,
	[Measure_Definition_Code] [bigint] NOT NULL,
	--[ResultValue] [decimal](18, 5) NULL,
	[NumeratorValue] [decimal](18, 5) NULL,
	[DenominatorValue] [decimal](18, 5) NULL,
	--[SpanType] [nvarchar](50) NULL,
	[PeriodDateStart] [datetime] NULL,
	[PeriodDateEnd] [datetime] NULL,
	[InsertDateTime] [datetime] NULL,
	[UpdateDateTime] [datetime] NULL,
	[Deleted] [tinyint] NULL,
	[Comments] [varchar](max) NULL,
 CONSTRAINT [PK_EM_MeasureResult] PRIMARY KEY CLUSTERED 
(
	[Measure_Result_sysid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[EM_MeasureResult] 
WITH CHECK ADD CONSTRAINT [UK_EM_MeasureResult_UniqueKey] 
	UNIQUE( Measure_Definition_Code, PeriodDateStart,PeriodDateEnd,Deleted )
GO

CREATE TRIGGER [dbo].[Insert_EM_MeasureResult]
   ON  [dbo].[EM_MeasureResult]
   AFTER INSERT 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	declare @currDateTime datetime
	set @currDateTime = getdate()

    -- Insert statements for trigger here
	UPDATE [dbo].EM_MeasureResult
	set UpdateDateTime = @currDateTime
		,InsertDateTime = @currDateTime
	WHERE
		Measure_Result_sysid in
		(
			SELECT Inserted.Measure_Result_sysid
			FROM Inserted 
		)


END

GO

CREATE TRIGGER [dbo].[Update_EM_MeasureResult]
   ON  [dbo].[EM_MeasureResult]
   AFTER UPDATE 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	declare @currDateTime datetime
	set @currDateTime = getdate()

    -- Insert statements for trigger here
	UPDATE [dbo].EM_MeasureResult
	set UpdateDateTime = @currDateTime
	WHERE
		Measure_Result_sysid in
		(
			SELECT Inserted.Measure_Result_sysid
			FROM Inserted
				LEFT JOIN Deleted 
					ON Inserted.Measure_Result_sysid = Deleted.Measure_Result_sysid 
		)


END

GO
