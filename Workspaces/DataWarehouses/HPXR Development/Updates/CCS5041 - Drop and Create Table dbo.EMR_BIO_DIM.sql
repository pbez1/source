USE [HPXR]
GO

/****** Object:  Table [dbo].[EMR_BIO_DIM]    Script Date: 11/2/2015 10:37:51 AM ******/
IF OBJECT_ID('dbo.EMR_BIO_DIM', 'U') IS NOT NULL
	DROP TABLE [dbo].[EMR_BIO_DIM]
GO

/****** Object:  Table [dbo].[EMR_BIO_DIM]    Script Date: 11/2/2015 10:37:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[EMR_BIO_DIM](
	[EMR_BIO_KEY] [bigint] NOT NULL,
	[HEIGHT] [varchar](10) NULL,
	[WEIGHT] [decimal](6, 2) NULL,
	[BMI] [decimal](5, 2) NULL,
	[BMI_PERCENTILE] [decimal](3, 2) NULL,
	[SYSTOLIC_BP] [decimal](4, 1) NULL,
	[DIASTOLIC_BP] [decimal](4, 1) NULL,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
 CONSTRAINT [EMR_DIM_BIO_PK] PRIMARY KEY CLUSTERED 
(
	[EMR_BIO_KEY] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 95) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


IF (SELECT COUNT(*) FROM [dbo].[EMR_BIO_DIM] WHERE [EMR_BIO_KEY] = 0) = 0
	BEGIN
		INSERT INTO [dbo].[EMR_BIO_DIM]
				   (
					   [EMR_BIO_KEY]
					   ,[HEIGHT]
					   ,[WEIGHT]
					   ,[BMI]
					   ,[BMI_PERCENTILE]
					   ,[SYSTOLIC_BP]
					   ,[DIASTOLIC_BP]
					   ,[INS_AUDIT_KEY]
					   ,[UPD_AUDIT_KEY]
				   )
			 VALUES
				   (
					   0				--[EMR_BIO_KEY]
					   ,''				--[HEIGHT]
					   ,0				--[WEIGHT]
					   ,0				--[BMI]
					   ,0				--[BMI_PERCENTILE]
					   ,0				--[SYSTOLIC_BP]
					   ,0				--[DIASTOLIC_BP]
					   ,0				--[INS_AUDIT_KEY]
					   ,0				--[UPD_AUDIT_KEY]
				   )
	END 
GO