USE [HPXR]
GO

/****** Object:  Table [dbo].[TimeDim]    Script Date: 11/20/2012 1:49:00 PM ******/
if object_id('[dbo].[TimeDim]') is not null
	DROP TABLE [dbo].[TimeDim]
GO

/****** Object:  Table [dbo].[TimeDim]    Script Date: 11/20/2012 1:49:00 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[TimeDim](
	[TimeKey] [int] NOT NULL,
	[Time] [varchar](11) NOT NULL,
	[Time24] [varchar](8) NOT NULL,
	[HourName] [varchar](5) NOT NULL,
	[MinuteName] [varchar](8) NOT NULL,
	[HourNumber] [tinyint] NOT NULL,
	[Hour24] [tinyint] NOT NULL,
	[MinuteNumber] [tinyint] NOT NULL,
	[SecondNumber] [tinyint] NOT NULL,
	[AMPM] [char](2) NOT NULL,
	[ElapsedSeconds] [int] NOT NULL,
 CONSTRAINT [PK_TimeDim] PRIMARY KEY CLUSTERED 
(
	[TimeKey] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

--populate table

DECLARE @ElapsedSeconds int
     , @MaxElapsedSeconds int
     , @Date datetime
     , @AMPM char(2)
     , @Hour24 tinyint
     , @hour tinyint
     , @minute tinyint
     , @second int

SET @ElapsedSeconds = 0
SET @MaxElapsedSeconds = 60 * 60 * 24

truncate table TimeDim

WHILE @ElapsedSeconds < @MaxElapsedSeconds
BEGIN
     SET @Date = DATEADD(second, @ElapsedSeconds, CONVERT(DATETIME, '20100101'))
     SET @AMPM = RIGHT(CONVERT(varchar, @Date, 109), 2)
     SET @Hour24 = LEFT(CONVERT(TIME, @Date), 2)
     SET @hour = CASE
          WHEN @AMPM = 'PM'
          THEN @Hour24 - 12
          ELSE @Hour24
          END
     SET @minute = DATEPART(minute, @Date)
     SET @second = DATEPART(second, @Date)

     INSERT INTO dbo.TimeDim([TimeKey]
          , [Time]
          , [Time24]
          , [HourName]
          , [MinuteName]
          , [HourNumber]
          , [Hour24]
          , [MinuteNumber]
          , [SecondNumber]
          , [AMPM]
          , [ElapsedSeconds] ) 
     SELECT 
			right('00'+convert(varchar(2),datepart(hh,@Date)),2)
			+right('00'+convert(varchar(2),datepart(mi,@Date)),2)
			+right('00'+convert(varchar(2),datepart(ss,@Date)),2) AS [TimeKey]
          , RIGHT('0'+ CONVERT(varchar(2), @hour), 2) + ':' + RIGHT('0'+ CONVERT(varchar(2), @minute), 2) + ':' + RIGHT('0'+ CONVERT(varchar(2), @second), 2) + ' ' + @AMPM AS [Time]
          , CONVERT(varchar(8), @Date, 108) AS [Time24]
          , RIGHT('0' + CONVERT(varchar(2), @hour), 2) + ' ' + @AMPM AS [HourName]
          , RIGHT('0' + CONVERT(varchar(2), @hour), 2) + ':' + RIGHT('0' + CONVERT(varchar(2), @minute), 2)+ ' ' + @AMPM AS [MinuteName]
          , @hour AS [HourNumber]
          , @Hour24 AS [Hour24]
          , @minute AS [MinuteNumber]
          , @second AS [SecondNumber]
          , @AMPM AS [AMPM]
          , @ElapsedSeconds AS [ElapsedSeconds]
     SET @ElapsedSeconds = @ElapsedSeconds + 1
END




