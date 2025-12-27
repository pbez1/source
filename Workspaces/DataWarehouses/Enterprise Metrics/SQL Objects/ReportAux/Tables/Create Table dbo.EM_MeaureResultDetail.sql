USE [ReportAux]
GO

/****** Object:  Table [dbo].[EM_MeasureResultDetail]    Script Date: 9/4/2012 3:02:08 PM ******/
if object_id('[dbo].[EM_MeasureResultDetail]') is not null
	DROP TABLE [dbo].[EM_MeasureResultDetail]
GO

/****** Object:  Table [dbo].[EM_MeasureResultDetail]    Script Date: 9/4/2012 3:02:08 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EM_MeasureResultDetail](
	[Measure_Result_Detail_sysid] [bigint] IDENTITY(1,1) NOT NULL,
	[Measure_Result_sysid] [bigint] NULL,
	[Measure_Definition_Code] [bigint] NULL,
	--[ResultValue] [decimal](18, 5) NULL,
	[NumeratorValue] [decimal](18, 5) NULL,
	[DenominatorValue] [decimal](18, 5) NULL,
	
	[AttributeName1] varchar(255) NULL,	--name of field to display (e.g. Member Name)
	[AttributeSourceInfo1] bigint,	--use the code reference from MDS
	[AttributeValue1] varchar(255) NULL,	--actual vaule of attribute (e.g. "John Dough")
	
	[AttributeName2] varchar(255) NULL,
	[AttributeSourceInfo2] bigint,
	[AttributeValue2] varchar(255) NULL,
	[AttributeName3] varchar(255) NULL,
	[AttributeSourceInfo3] bigint,
	[AttributeValue3] varchar(255) NULL,
	[AttributeName4] varchar(255) NULL,
	[AttributeSourceInfo4] bigint,
	[AttributeValue4] varchar(255) NULL,
	[AttributeName5] varchar(255) NULL,
	[AttributeSourceInfo5] bigint,
	[AttributeValue5] varchar(255) NULL,
	[AttributeName6] varchar(255) NULL,
	[AttributeSourceInfo6] bigint,
	[AttributeValue6] varchar(255) NULL,
	[AttributeName7] varchar(255) NULL,
	[AttributeSourceInfo7] bigint,
	[AttributeValue7] varchar(255) NULL,
	[AttributeName8] varchar(255) NULL,
	[AttributeSourceInfo8] bigint,
	[AttributeValue8] varchar(255) NULL,
	[AttributeName9] varchar(255) NULL,
	[AttributeSourceInfo9] bigint,
	[AttributeValue9] varchar(255) NULL,
	[AttributeName10] varchar(255) NULL,
	[AttributeSourceInfo10] bigint,
	[AttributeValue10] varchar(255) NULL,
	[AttributeName11] varchar(255) NULL,
	[AttributeSourceInfo11] bigint,
	[AttributeValue11] varchar(255) NULL,
	[AttributeName12] varchar(255) NULL,
	[AttributeSourceInfo12] bigint,
	[AttributeValue12] varchar(255) NULL,
	[AttributeName13] varchar(255) NULL,
	[AttributeSourceInfo13] bigint,
	[AttributeValue13] varchar(255) NULL,
	[AttributeName14] varchar(255) NULL,
	[AttributeSourceInfo14] bigint,
	[AttributeValue14] varchar(255) NULL,
	[AttributeName15] varchar(255) NULL,
	[AttributeSourceInfo15] bigint,
	[AttributeValue15] varchar(255) NULL,
	[AttributeName16] varchar(255) NULL,
	[AttributeSourceInfo16] bigint,
	[AttributeValue16] varchar(255) NULL,
	[AttributeName17] varchar(255) NULL,
	[AttributeSourceInfo17] bigint,
	[AttributeValue17] varchar(255) NULL,
	[AttributeName18] varchar(255) NULL,
	[AttributeSourceInfo18] bigint,
	[AttributeValue18] varchar(255) NULL,
	[AttributeName19] varchar(255) NULL,
	[AttributeSourceInfo19] bigint,
	[AttributeValue19] varchar(255) NULL,
	[AttributeName20] varchar(255) NULL,
	[AttributeSourceInfo20] bigint,
	[AttributeValue20] varchar(255) NULL,




	[PeriodDateStart] [datetime] NULL,
	[PeriodDateEnd] [datetime] NULL,
	[InsertDateTime] [datetime] NULL,
	[UpdateDateTime] [datetime] NULL,
	[Deleted] [tinyint] NULL,
	[Comments] [varchar](max) NULL,
	
 CONSTRAINT [PK_EM_MeasureResultDetail] PRIMARY KEY CLUSTERED 
(
	[Measure_Result_Detail_sysid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO



CREATE TRIGGER [dbo].[Insert_EM_MeasureResultDetail]
   ON  [dbo].[EM_MeasureResultDetail]
   AFTER INSERT 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	declare @currDateTime datetime
	set @currDateTime = getdate()

    -- Insert statements for trigger here
	UPDATE [dbo].EM_MeasureResultDetail
	set UpdateDateTime = @currDateTime
		,InsertDateTime = @currDateTime
	WHERE
		Measure_Result_Detail_sysid in
		(
			SELECT Inserted.Measure_Result_Detail_sysid
			FROM Inserted 
		)


END

GO

CREATE TRIGGER [dbo].[Update_EM_MeasureResultDetail]
   ON  [dbo].EM_MeasureResultDetail
   AFTER UPDATE 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	declare @currDateTime datetime
	set @currDateTime = getdate()

    -- Insert statements for trigger here
	UPDATE [dbo].EM_MeasureResultDetail
	set UpdateDateTime = @currDateTime
	WHERE
		Measure_Result_Detail_sysid in
		(
			SELECT Inserted.Measure_Result_Detail_sysid
			FROM Inserted
				LEFT JOIN Deleted 
					ON Inserted.Measure_Result_Detail_sysid = Deleted.Measure_Result_Detail_sysid 
		)


END

GO
--ALTER TABLE [dbo].[EM_MeasureResultDetail] 
--WITH CHECK ADD CONSTRAINT [UK_EM_MEASURE_RESULT_Unique] 
--	UNIQUE( Measure_Definition_sysid, PeriodDateStart,PeriodDateEnd,Deleted )
--GO